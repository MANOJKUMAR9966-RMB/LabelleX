import cv2
from app.rules.engine import LegalMetrologyRuleEngine
from app.services.vault import EvidenceVault
from app.vision.extractor import PackagingExtractor
from app.vision.hud_renderer import EnforcementHUDRenderer

print("Generating Tactical AR HUD Frame...")

# 1. Load the sample packaging image
img = cv2.imread("uploads/test_output.jpg")
if img is None:
    print("Error: uploads/test_output.jpg missing. Run Step 2 first.")
    exit(1)

# 2. Extract OCR data
extractor = PackagingExtractor(lang="en")
extracted_data = extractor.extract_all(img, distance_mm=250.0)

# 3. Evaluate Compliance
mock_registry = {
    "product_name": "Tea",
    "registered_mrp": 50.0,
    "registered_net_weight": 200,
}
compliance_report = LegalMetrologyRuleEngine.evaluate(
    extracted_data, master_registry_record=mock_registry
)

# 4. Generate Evidence Hash
with open("uploads/test_output.jpg", "rb") as f:
    evidence_hash = EvidenceVault.generate_sha256_hash(f.read())

# 5. Render AR HUD
hud_img = EnforcementHUDRenderer.draw_hud_overlay(
    image=img,
    extracted_data=extracted_data,
    compliance_report=compliance_report,
    evidence_hash=evidence_hash,
)

# 6. Save image
output_path = "uploads/hud_inspection_preview.jpg"
cv2.imwrite(output_path, hud_img)

print(f"HUD image saved to: {output_path}")
print("Open this image to view the AR overlay.")