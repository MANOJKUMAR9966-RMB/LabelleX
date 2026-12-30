import io
import cv2
from fastapi.testclient import TestClient
import numpy as np
from app.main import app

client = TestClient(app)

print("1. Testing Backend Root Health Endpoint...")
res_health = client.get("/")
assert res_health.status_code == 200
print(f"   -> Health response: {res_health.json()}")

print("\n2. Testing End-to-End Image Scan & Statutory Compliance Endpoint...")
# Read synthetic label image created in earlier steps
img = cv2.imread("uploads/test_output.jpg")
_, img_encoded = cv2.imencode(".jpg", img)
img_bytes = img_encoded.tobytes()

files = {"file": ("test_label.jpg", img_bytes, "image/jpeg")}
data = {"barcode_override": "8901030383748", "distance_mm": "250.0"}

response = client.post("/api/v1/scan", files=files, data=data)
assert response.status_code == 200
scan_body = response.json()
print(f"   -> SHA-256 Registered: {scan_body['evidence_sha256'][:32]}...")
print(
    f"   -> Detected Compliance Status: {scan_body['compliance_report']['status']}"
)

print("\n3. Testing Automated Legal Notice PDF Generation Endpoint...")
files = {"file": ("test_label.jpg", img_bytes, "image/jpeg")}
form_data = {
    "shop_name": "Sri Krishna Mart",
    "officer_name": "Senior Inspector K. Naidu",
    "barcode_override": "8901030383748",
}

pdf_response = client.post(
    "/api/v1/inspect/generate-challan", files=files, data=form_data
)
assert pdf_response.status_code == 200
assert pdf_response.headers["content-type"] == "application/pdf"
print(
    f"   -> PDF Inspection Notice Stream Received ({len(pdf_response.content)} bytes)"
)

print("\n4. Testing 50m Geofence Lock API...")
geofence_resp = client.post(
    "/api/v1/officer/verify-location",
    data={
        "shop_lat": 17.686815,
        "shop_lon": 83.218482,
        "officer_lat": 17.686820,
        "officer_lon": 83.218490,
    },
)
assert geofence_resp.status_code == 200
print(f"   -> Geofence Status: {geofence_resp.json()['status']}")

print("\nSTEP 8 COMPLETE: FastAPI server and REST endpoints fully operational.")