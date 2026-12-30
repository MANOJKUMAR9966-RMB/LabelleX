import os
import uuid
from typing import Optional
import cv2
from fastapi import FastAPI, File, Form, HTTPException, UploadFile
from fastapi.responses import FileResponse, Response
import numpy as np

from app.rules.engine import LegalMetrologyRuleEngine
from app.services.report_generator import LegalNoticeGenerator
from app.services.vault import EvidenceVault
from app.vision.extractor import PackagingExtractor
from app.vision.hud_renderer import EnforcementHUDRenderer
from app.vision.preprocessor import ImagePreprocessor

app = FastAPI(
    title="Legal Metrology Automated Compliance Engine",
    description="Backend API for scanning packaged commodity labels, checking statutory rules, and generating legal notices.",
    version="1.0.0",
)

extractor = PackagingExtractor(lang="en")

MOCK_REGISTRY = {
    "8901030383748": {
        "product_name": "Premium CTC Tea",
        "registered_mrp": 50.00,
        "registered_net_weight": 200.0,
    }
}


@app.get("/")
def health_check():
    return {
        "status": "ONLINE",
        "service": "Legal Metrology Compliance API",
        "version": "1.0.0",
    }


@app.post("/api/v1/scan")
async def scan_packaging(
    file: UploadFile = File(...),
    barcode_override: Optional[str] = Form(None),
    distance_mm: float = Form(250.0),
):
    contents = await file.read()
    if not contents:
        raise HTTPException(status_code=400, detail="Empty file uploaded.")

    evidence_hash = EvidenceVault.generate_sha256_hash(contents)
    nparr = np.frombuffer(contents, np.uint8)
    image = cv2.imdecode(nparr, cv2.IMREAD_COLOR)
    if image is None:
        raise HTTPException(
            status_code=400, detail="Invalid image file format."
        )

    enhanced = ImagePreprocessor.enhance_contrast_clahe(image)
    unrolled = ImagePreprocessor.cylindrical_unroll(enhanced, radius_scale=1.2)
    extracted_data = extractor.extract_all(unrolled, distance_mm=distance_mm)

    detected_barcode = None
    if extracted_data.get("barcodes_detected"):
        detected_barcode = extracted_data["barcodes_detected"][0]["data"]
    elif barcode_override:
        detected_barcode = barcode_override

    registry_record = (
        MOCK_REGISTRY.get(detected_barcode) if detected_barcode else None
    )
    compliance_report = LegalMetrologyRuleEngine.evaluate(
        extracted_data=extracted_data, master_registry_record=registry_record
    )

    return {
        "evidence_sha256": evidence_hash,
        "barcode_detected": detected_barcode,
        "registry_cross_check": bool(registry_record),
        "extraction_summary": extracted_data,
        "compliance_report": compliance_report,
    }


@app.post("/api/v1/scan/hud")
async def scan_packaging_hud_preview(
    file: UploadFile = File(...),
    barcode_override: Optional[str] = Form(None),
    distance_mm: float = Form(250.0),
):
    """Processes packaging label and streams back the AR Inspector HUD image directly."""
    contents = await file.read()
    if not contents:
        raise HTTPException(status_code=400, detail="Empty file uploaded.")

    evidence_hash = EvidenceVault.generate_sha256_hash(contents)
    nparr = np.frombuffer(contents, np.uint8)
    image = cv2.imdecode(nparr, cv2.IMREAD_COLOR)
    if image is None:
        raise HTTPException(
            status_code=400, detail="Invalid image file format."
        )

    enhanced = ImagePreprocessor.enhance_contrast_clahe(image)
    unrolled = ImagePreprocessor.cylindrical_unroll(enhanced, radius_scale=1.2)
    extracted_data = extractor.extract_all(unrolled, distance_mm=distance_mm)

    detected_barcode = (
        extracted_data["barcodes_detected"][0]["data"]
        if extracted_data.get("barcodes_detected")
        else barcode_override
    )
    registry_record = (
        MOCK_REGISTRY.get(detected_barcode) if detected_barcode else None
    )
    compliance_report = LegalMetrologyRuleEngine.evaluate(
        extracted_data=extracted_data, master_registry_record=registry_record
    )

    # Render AR HUD
    hud_frame = EnforcementHUDRenderer.draw_hud_overlay(
        image=image,
        extracted_data=extracted_data,
        compliance_report=compliance_report,
        evidence_hash=evidence_hash,
    )

    _, encoded_img = cv2.imencode(
        ".jpg", hud_frame, [int(cv2.IMWRITE_JPEG_QUALITY), 90]
    )
    return Response(content=encoded_img.tobytes(), media_type="image/jpeg")


@app.post("/api/v1/inspect/generate-challan")
async def generate_challan(
    file: UploadFile = File(...),
    shop_name: str = Form(...),
    officer_name: str = Form(...),
    barcode_override: Optional[str] = Form("8901030383748"),
):
    contents = await file.read()
    evidence_hash = EvidenceVault.generate_sha256_hash(contents)

    nparr = np.frombuffer(contents, np.uint8)
    image = cv2.imdecode(nparr, cv2.IMREAD_COLOR)

    enhanced = ImagePreprocessor.enhance_contrast_clahe(image)
    extracted_data = extractor.extract_all(enhanced, distance_mm=250.0)

    registry_record = MOCK_REGISTRY.get(barcode_override)
    compliance_report = LegalMetrologyRuleEngine.evaluate(
        extracted_data=extracted_data, master_registry_record=registry_record
    )

    docket_no = f"DLM-2026-WZ-{uuid.uuid4().hex[:6].upper()}"
    pdf_path = f"uploads/{docket_no}_inspection_notice.pdf"

    LegalNoticeGenerator.generate_inspection_pdf(
        output_filepath=pdf_path,
        docket_no=docket_no,
        shop_name=shop_name,
        officer_name=officer_name,
        compliance_result=compliance_report,
        evidence_hash=evidence_hash,
    )

    return FileResponse(
        pdf_path,
        media_type="application/pdf",
        filename=os.path.basename(pdf_path),
    )


@app.post("/api/v1/officer/verify-location")
def verify_officer_location(
    shop_lat: float = Form(...),
    shop_lon: float = Form(...),
    officer_lat: float = Form(...),
    officer_lon: float = Form(...),
):
    return EvidenceVault.verify_officer_geofence(
        shop_lat=shop_lat,
        shop_lon=shop_lon,
        officer_lat=officer_lat,
        officer_lon=officer_lon,
        allowed_radius_meters=50.0,
    )