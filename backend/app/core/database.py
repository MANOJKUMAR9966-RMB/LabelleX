import uuid
from datetime import datetime
from typing import List, Optional
from pydantic import BaseModel, Field


# ---------------------------------------------------------------------------
# PostgreSQL / Supabase Migration DDL (Enforcing Row-Level Security)
# ---------------------------------------------------------------------------
SCHEMA_SQL = """
-- 1. Enable UUID Extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 2. Users Table
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email TEXT UNIQUE NOT NULL,
    role TEXT CHECK (role IN ('CONSUMER', 'INSPECTOR', 'SUPERVISORY_OFFICER')) DEFAULT 'CONSUMER',
    assigned_zone TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Scans Table (Strict Private User Vault)
CREATE TABLE IF NOT EXISTS scans (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    barcode VARCHAR(14),
    ocr_extracted_text TEXT,
    compliance_status TEXT CHECK (compliance_status IN ('COMPLIANT', 'NON_COMPLIANT')),
    violations JSONB,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable Row Level Security (RLS) for Personal Privacy (DPDP Act Compliance)
ALTER TABLE scans ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can only access their own scans" ON scans;
CREATE POLICY "Users can only access their own scans"
ON scans FOR ALL
USING (auth.uid() = user_id);

-- 4. Complaints & Anti-Corruption Evidence Vault
CREATE TABLE IF NOT EXISTS complaints (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    docket_number TEXT UNIQUE NOT NULL,
    consumer_id UUID REFERENCES users(id),
    shop_name TEXT NOT NULL,
    shop_lat DOUBLE PRECISION NOT NULL,
    shop_long DOUBLE PRECISION NOT NULL,
    postal_code VARCHAR(10) NOT NULL,
    jurisdiction_zone TEXT NOT NULL,
    assigned_officer_id UUID REFERENCES users(id),
    evidence_image_url TEXT NOT NULL,
    receipt_image_url TEXT,
    storefront_image_url TEXT,
    sha256_hash CHAR(64) NOT NULL,
    status TEXT CHECK (status IN ('DISPATCHED', 'OFFICER_ON_SITE', 'RESOLVED_CHALLAN', 'RESOLVED_COMPOUNDED', 'ESCALATED')) DEFAULT 'DISPATCHED',
    sla_deadline TIMESTAMPTZ NOT NULL,
    is_escalated BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);
"""


# ---------------------------------------------------------------------------
# Pydantic Schemas for Validation
# ---------------------------------------------------------------------------
class ScanRecord(BaseModel):
    id: str = Field(default_factory=lambda: str(uuid.uuid4()))
    user_id: str
    barcode: Optional[str] = None
    ocr_extracted_text: str
    compliance_status: str
    violations: list = []
    latitude: float
    longitude: float
    created_at: datetime = Field(default_factory=datetime.utcnow)


class SecurityContext:
    """Simulates database-level Row-Level Security (RLS) enforcement."""

    @staticmethod
    def filter_scans_for_user(
        scans: List[ScanRecord], active_user_id: str
    ) -> List[ScanRecord]:
        # Drops any scan not belonging to the authenticated user ID
        return [scan for scan in scans if scan.user_id == active_user_id]