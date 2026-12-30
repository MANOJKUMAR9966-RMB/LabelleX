import json
from app.rules.engine import LegalMetrologyRuleEngine

# 1. OCR output containing infractions (MRP without tax phrase, and overcharged)
extracted_ocr_data = {
    "declarations": [
        {
            "text": "MRP Rs. 70.00",  # Overpriced by Rs. 20 compared to factory registry
            "measured_font_height_mm": 16.68,
        },
        {
            "text": "Net Wt: 200 gms",  # Uses banned abbreviation 'gms'
            "measured_font_height_mm": 2.5,  # Valid height (>= 2.0 mm)
        },
    ]
}

# 2. Master Registry record returned by the EAN-13 barcode
mock_registry_data = {
    "barcode": "8901030383748",
    "product_name": "Premium Tea",
    "registered_mrp": 50.00,  # Base factory price is Rs. 50
    "registered_net_weight": 200,
}

print("Executing Legal Metrology Rule Engine Evaluation...")
result = LegalMetrologyRuleEngine.evaluate(
    extracted_data=extracted_ocr_data,
    master_registry_record=mock_registry_data,
)

print("\n--- COMPLIANCE VERDICT ---")
print(json.dumps(result, indent=2))
print(
    "\nSTEP 4 COMPLETE: Rule engine & registry cross-verification operational."
)