# LabelleX (formerly METRIFY)

**Intelligent Packaged-Commodity Compliance & Enforcement Platform**  
Built for **Smart India Hackathon (SIH) 2026** (Problem Statement ID: **26034**) by **Team Gravity Coders X**.

LabelleX is a **product-label-first** compliance verification and enforcement platform designed around the **Legal Metrology (Packaged Commodities) Rules, 2011**. It combines **OCR**, **Computer Vision (CV)**, **optional Barcode/QR lookup**, **Rule-Based Cross-Verification**, and **Role-Based Enforcement Workflows** across three tiers: **Customer**, **Inspector**, and **Senior Officer**.

---

## Core Design Principles

1. **Product-Label-First:** Barcode/QR lookup is supplementary—never the core dependency.
2. **Three Inputs, One Pipeline:** Live Camera Scan, Uploaded Product Image, and Product Information/Listing flow through the exact same verification pipeline and produce the same standardized result model.
3. **Barcode Optional:** Absence of a barcode does not automatically mean non-compliance.
4. **OCR + CV + Rules:** Legal-declaration assessment runs independently of barcode availability.
5. **Trusted Reference Cross-Verification:** Registry/product master data is used for cross-verification, not treated blindly as absolute truth.
6. **Dedicated Visual Analysis:** Readability, placement, declaration visibility, and font-size checks are evaluated separately from basic OCR.
7. **Explicit Uncertainty:** Unsupported automated conclusions are marked as **`REVIEW`** rather than fabricated `PASS`/`FAIL` verdicts.
8. **Strict Role Separation & Privacy:** Customer personal scan history remains separate from government enforcement dossiers, and sensitive case data is never broadcast publicly.
9. **Complete Audit Trail:** Every verification records date, time, method, image/evidence, declarations, findings, score, risk, confidence, and result.

---

## System Architecture & Workflow

```text
                       AUTHENTICATION & RBAC
                 (Secure Login • Roles • Authorization)
                                  │
        ┌─────────────────────────┼─────────────────────────┐
        ▼                         ▼                         ▼
    CUSTOMER                  INSPECTOR              SENIOR OFFICER
  (Mobile / Web)             (Web / Field)          (Supervisory Web)
        └─────────────────────────┼─────────────────────────┘
                                  ▼
                       COMMON INPUT / INGESTION
       • Camera / Product Scan  • Uploaded Image  • Product Listing
                 • Barcode / QR / 2D Code (optional)
                                  │
                                  ▼
                      IMAGE & LABEL PROCESSING
       Pre-processing • Text Region Detection • CV • OCR • Spatial Evidence
                                  │
                 ┌────────────────┴────────────────┐
                 ▼                                 ▼
        DECLARATION PARSER                 BARCODE / QR PROCESSING
   (OCR → Structured Declarations)      (Identity Signal + Reference Lookup)
                 └────────────────┬────────────────┘
                                  ▼
                       TRUSTED REFERENCE LAYER
          (Product Master / Registry Data & Reference Attributes)
                                  │
                                  ▼
                        LEGAL METROLOGY ENGINE
     (Legal Metrology (Packaged Commodities) Rules, 2011 — Completeness,
       Correctness, Applicability, MRP/Quantity/Date, Consumer-Care)
                                  │
                                  ▼
                      VISUAL / READABILITY ENGINE
    (Readability, Visibility, Placement, Font-Size, Spatial Evidence)
                                  │
                                  ▼
                       CROSS-VERIFICATION ENGINE
                  (OCR ↔ CV ↔ Barcode/QR ↔ Reference)
       (Identity / Quantity / MRP Mismatches & Reference Inconsistencies)
                                  │
                                  ▼
                          COMPLIANCE RESULT
      PASS  |  REVIEW  |  NON-COMPLIANT  |  NOT APPLICABLE
              (Score • Risk • Confidence • Findings)
                                  │
        ┌─────────────────────────┼─────────────────────────┐
        ▼                         ▼                         ▼
 REPORTING ENGINE          EVIDENCE ENGINE           HISTORY / REPO
• Compliance Report       • Original Images        • Verification Records
• Violation Summary       • Supporting Photos      • Product Records
• Inspection Report       • OCR / CV Evidence      • Dates / Times / Methods
• PDF & Editable Formats  • Metadata & Audit Hash  • Search & Retrieval
        └─────────────────────────┼─────────────────────────┘
                                  ▼
                         CASE / ENFORCEMENT
   Flag → Assign → Inspect → Evidence → Review → Resolve → Escalate
                                  │
                                  ▼
                    GLOBAL NEWS / NOTIFICATIONS
     • Customer: Public-safe updates
     • Inspector: Operational updates
     • Senior Officer: Supervisory updates
```

---

## Role-Based Modules

### 1. Customer (Mobile / Web)
- Scan products via camera, upload product label images, or submit product information/listings.
- View standardized compliance reports (`PASS`, `REVIEW`, `NON-COMPLIANT`, `NOT APPLICABLE`) with score, risk level, and findings.
- Track personal scan history (isolated from government enforcement dossiers).
- Receive public-safe consumer alerts and resolved-case notifications.

### 2. Inspector (Web / Field)
- **Dashboard & Cases/Alerts:** Manage assigned cases and flagged products.
- **New Inspection:** Run the full OCR + CV + Rules verification pipeline in the field.
- **Case Detail & Evidence:** Capture/attach supporting photographs, OCR/CV evidence, and metadata.
- **Inspection History & Reports:** Access complete historical records and export PDF/editable reports.

### 3. Senior Officer (Supervisory Web)
- **Supervisory Dashboard & Regional View:** Monitor inspection circles, inspector activity, and regional compliance analytics.
- **Case Assignments & Escalations:** Assign cases to inspection circles, review flagged/uncertain (`REVIEW`) cases, and handle escalations.
- **Search, Repository & Audit:** Full search/retrieval across product records, verification histories, evidence vaults, and audit trails.
- **Reports:** Export supervisory compliance reports in PDF and editable formats.

---

## Project Structure

```text
LabelleX/
├── customer_app/               # Flutter multi-role frontend (Customer, Inspector, Officer)
│   ├── lib/
│   │   ├── main.dart
│   │   ├── role_selection_page.dart
│   │   ├── home_page.dart
│   │   ├── scanner_page.dart
│   │   ├── upload_page.dart
│   │   ├── compliance_report_page.dart
│   │   ├── inspector/          # Inspector dashboard, cases, evidence, actions, alerts
│   │   ├── officer/            # Senior Officer dashboard, analytics, assignments, escalations
│   │   ├── services/           # OCR, barcode resolver, compliance engine, vision & history services
│   │   ├── models/             # Standardized compliance & verification history models
│   │   └── rules/              # Packaged commodity rule definitions
│   └── pubspec.yaml
├── backend/                    # Python FastAPI + PaddleOCR backend
│   ├── app/
│   │   ├── main.py
│   │   ├── core/database.py
│   │   ├── rules/engine.py
│   │   ├── services/           # Evidence vault & PDF/editable report generator
│   │   └── vision/             # Preprocessor, extractor & HUD renderer
│   └── requirements.txt
└── .gitignore
```

---

## Tech Stack

- **Frontend:** Flutter (Dart), Cross-platform Mobile & Web
- **Backend:** Python, FastAPI, Uvicorn
- **OCR & Computer Vision:** PaddleOCR, OpenCV, TFLite
- **Reporting:** Automated PDF & editable report generation

---

## Getting Started

### Backend (FastAPI + PaddleOCR)
```bash
cd backend
python -m venv venv
.\venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

### Frontend (Flutter App)
```bash
cd customer_app
flutter pub get
flutter run
```
