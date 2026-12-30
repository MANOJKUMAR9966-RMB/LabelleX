from app.core.database import SCHEMA_SQL, ScanRecord, SecurityContext

print("1. Validating SQL DDL Definitions...")
assert "ALTER TABLE scans ENABLE ROW LEVEL SECURITY;" in SCHEMA_SQL
assert "USING (auth.uid() = user_id);" in SCHEMA_SQL
print("   -> SQL Schema and RLS policies defined successfully.")

print("2. Testing Row-Level Security (RLS) Isolation...")

# User A scans
user_a_id = "user-111-aaa"
scan_a = ScanRecord(
    user_id=user_a_id,
    barcode="8901030383748",
    ocr_extracted_text="MRP Rs. 50.00 Net Wt: 200 g",
    compliance_status="COMPLIANT",
    violations=[],
    latitude=17.6868,
    longitude=83.2185,
)

# User B scans
user_b_id = "user-222-bbb"
scan_b = ScanRecord(
    user_id=user_b_id,
    barcode="8902040494859",
    ocr_extracted_text="MRP Rs. 70.00 Net Wt: 200 gms",
    compliance_status="NON_COMPLIANT",
    violations=["Illegal unit: gms"],
    latitude=17.7000,
    longitude=83.3000,
)

mock_db = [scan_a, scan_b]

# Authenticate as User A
accessible_by_user_a = SecurityContext.filter_scans_for_user(
    mock_db, active_user_id=user_a_id
)

assert len(accessible_by_user_a) == 1
assert accessible_by_user_a[0].user_id == user_a_id
assert all(s.user_id != user_b_id for s in accessible_by_user_a)
print("   -> RLS successfully isolated User A's data from User B.")

print("\nSTEP 5 COMPLETE: Data models and RLS privacy engine verified.")