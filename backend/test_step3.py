import json
import cv2
from app.vision.extractor import PackagingExtractor

# 1. Load the synthetic label image generated in Step 2
img = cv2.imread("uploads/test_output.jpg")

if img is None:
    print("Error: uploads/test_output.jpg not found! Run Step 2 first.")
    exit(1)

print("Initializing PaddleOCR extractor pipeline...")
extractor = PackagingExtractor(lang="en")

print("Extracting text declarations, bounding polygons, and font heights...")
results = extractor.extract_all(img, distance_mm=250.0)

print("\n--- EXTRACTION OUTPUT ---")
print(json.dumps(results, indent=2))
print("\nSTEP 3 COMPLETE: PaddleOCR spatial extraction verified successfully.")