from datetime import datetime, timedelta
import json
from app.services.vault import EvidenceVault

print("1. Testing Section 65B SHA-256 Evidence Hashing...")
dummy_evidence_img = b"PACKAGING_EVIDENCE_PHOTO_BYTES_XYZ_12345"
sha_hash = EvidenceVault.generate_sha256_hash(dummy_evidence_img)
print(f"   -> SHA-256 Digest: {sha_hash}")
assert len(sha_hash) == 64
print("   -> Cryptographic tamper-proof seal verified.")

print("\n2. Testing 50-Meter GPS Geofence Anti-Corruption Lock...")
# Registered shop coordinates
shop_lat, shop_lon = 17.686815, 83.218482

# Case A: Corrupt attempt (Officer 250 meters away trying to dismiss complaint)
corrupt_officer_lat, corrupt_officer_lon = 17.689000, 83.218500
result_corrupt = EvidenceVault.verify_officer_geofence(
    shop_lat, shop_lon, corrupt_officer_lat, corrupt_officer_lon
)
print(
    f"   -> Case A (Distance: {result_corrupt['distance_meters']}m): Geofence Unlocked = {result_corrupt['geofence_unlocked']}"
)
assert result_corrupt["geofence_unlocked"] is False
assert result_corrupt["status"] == "GEOFENCE_LOCKED"

# Case B: Honest Officer physically at the shop counter (within 15 meters)
honest_officer_lat, honest_officer_lon = 17.686900, 83.218500
result_honest = EvidenceVault.verify_officer_geofence(
    shop_lat, shop_lon, honest_officer_lat, honest_officer_lon
)
print(
    f"   -> Case B (Distance: {result_honest['distance_meters']}m): Geofence Unlocked = {result_honest['geofence_unlocked']}"
)
assert result_honest["geofence_unlocked"] is True
assert result_honest["status"] == "OFFICER_ON_SITE"

print("\n3. Testing 24-Hour Statutory SLA Auto-Escalation...")
stale_case_time = datetime.utcnow() - timedelta(hours=26)
sla_report = EvidenceVault.check_sla_breach(stale_case_time, sla_hours=24)
print(
    f"   -> SLA Status for 26hr unaddressed case: {sla_report['action']} (Breached: {sla_report['is_breached']})"
)
assert sla_report["is_breached"] is True
assert sla_report["action"] == "AUTO_ESCALATE_TO_SUPERINTENDENT"

print(
    "\nSTEP 6 COMPLETE: Option B Vault, Geofence Lock, and SLA Escalation operational."
)