import os
from app.services.report_generator import LegalNoticeGenerator

print("Testing PDF Notice & Challan Generation...")

# Mock compliance evaluation output
mock_evaluation = {
    "status": "NON_COMPLIANT",
    "detected_values": {
        "mrp": 70.0,
        "net_quantity": 200.0,
        "unit": "gms",
        "has_tax_phrase": False,
        "measured_font_height_mm": 2.5
    },
    "violations_count": 3,
    "violations": [
        {
            "rule": "Rule 6(1)(c)",
            "severity": "CRITICAL",
            "message": "Illegal non-standard unit 'gms' used. Must use legal metric units (g, kg, ml, l)."
        },
        {
            "rule": "Rule 6(1)(e)",
            "severity": "HIGH",
            "message": "MRP declared without mandatory 'inclusive of all taxes' statutory wording."
        },
        {
            "rule": "Section 18",
            "severity": "CRITICAL",
            "message": "Retail shelf price (Rs. 70.0) exceeds registered factory MRP (Rs. 50.0) by Rs. 20.0."
        }
    ]
}

dummy_hash = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
pdf_path = "uploads/inspection_notice_sample.pdf"

generated_file = LegalNoticeGenerator.generate_inspection_pdf(
    output_filepath=pdf_path,
    docket_no="DLM-2026-WZ-0089",
    shop_name="Balaji Supermarket & Retail",
    officer_name="Inspector R. K. Sharma",
    compliance_result=mock_evaluation,
    evidence_hash=dummy_hash
)

print(f"   -> PDF successfully generated at: {generated_file}")
assert os.path.exists(generated_file)
assert os.path.getsize(generated_file) > 1000

print("\nSTEP 7 COMPLETE: PDF Legal Report Generator operational.")