from datetime import datetime
import re
from typing import Any, Dict, List, Optional


class LegalMetrologyRuleEngine:

    BANNED_UNITS = ["gm", "gms", "g.m.", "ml.", "kilo", "kgs"]
    VALID_UNITS = ["g", "kg", "ml", "l", "m", "cm", "mm", "u", "n"]

    @staticmethod
    def parse_net_quantity(text: str) -> Optional[Dict[str, Any]]:
        """Extracts numerical quantity and unit from text like 'Net Wt: 200 g'."""
        pattern = r"(?:net\s*(?:wt\.?|weight|qty\.?|quantity)?[:\s]*)(\d+(?:\.\d+)?)\s*([a-zA-Z\.]+)"
        match = re.search(pattern, text, re.IGNORECASE)
        if match:
            value = float(match.group(1))
            unit = match.group(2).lower().strip()
            return {"value": value, "unit": unit}
        return None

    @staticmethod
    def parse_mrp(text: str) -> Optional[Dict[str, Any]]:
        """Extracts MRP price and checks for mandatory 'inclusive of all taxes' declaration."""
        price_match = re.search(
            r"(?:mrp|rs\.?|₹)\s*:?\s*(\d+(?:\.\d+)?)", text, re.IGNORECASE
        )
        tax_match = re.search(
            r"(incl\.?\s+of\s+all\s+taxes|inclusive\s+of\s+all\s+taxes)",
            text,
            re.IGNORECASE,
        )

        if price_match:
            return {
                "price": float(price_match.group(1)),
                "has_tax_declaration": bool(tax_match),
            }
        return None

    @classmethod
    def evaluate(
        cls,
        extracted_data: Dict[str, Any],
        master_registry_record: Optional[Dict[str, Any]] = None,
    ) -> Dict[str, Any]:
        """
        Executes deterministic checks across all extracted label lines
        and cross-references with the barcode registry.
        """
        violations: List[Dict[str, Any]] = []
        compliant_checks: List[Dict[str, Any]] = []

        declarations = extracted_data.get("declarations", [])
        combined_text = " ".join([d["text"] for d in declarations])

        detected_mrp: Optional[float] = None
        has_tax_phrase = False
        detected_qty: Optional[float] = None
        detected_unit: Optional[str] = None
        qty_font_height_mm = 0.0

        # 1. Parse fields from declarations
        for item in declarations:
            text = item["text"]
            font_h = item.get("measured_font_height_mm", 0.0)

            # Check MRP
            mrp_info = cls.parse_mrp(text)
            if mrp_info and detected_mrp is None:
                detected_mrp = mrp_info["price"]
                if mrp_info["has_tax_declaration"]:
                    has_tax_phrase = True

            # Check Net Quantity
            qty_info = cls.parse_net_quantity(text)
            if qty_info and detected_qty is None:
                detected_qty = qty_info["value"]
                detected_unit = qty_info["unit"]
                qty_font_height_mm = font_h

        # Fallback check for tax phrase across the combined label text
        if re.search(
            r"(incl\.?\s+of\s+all\s+taxes|inclusive\s+of\s+all\s+taxes)",
            combined_text,
            re.IGNORECASE,
        ):
            has_tax_phrase = True

        # --- RULE 6(1)(c): Legal Unit Check ---
        if detected_unit:
            if detected_unit in cls.BANNED_UNITS:
                violations.append(
                    {
                        "rule": "Rule 6(1)(c)",
                        "severity": "CRITICAL",
                        "message": f"Illegal non-standard unit '{detected_unit}' used. Must use legal metric units (g, kg, ml, l).",
                    }
                )
            elif detected_unit in cls.VALID_UNITS:
                compliant_checks.append(
                    {
                        "rule": "Rule 6(1)(c)",
                        "message": f"Standard metric unit '{detected_unit}' declared correctly.",
                    }
                )
        else:
            violations.append(
                {
                    "rule": "Rule 6(1)(c)",
                    "severity": "CRITICAL",
                    "message": "Net quantity declaration missing or unreadable.",
                }
            )

        # --- RULE 6(1)(e): MRP & Tax Inclusion Check ---
        if detected_mrp is not None:
            if not has_tax_phrase:
                violations.append(
                    {
                        "rule": "Rule 6(1)(e)",
                        "severity": "HIGH",
                        "message": "MRP declared without mandatory 'inclusive of all taxes' statutory wording.",
                    }
                )
            else:
                compliant_checks.append(
                    {
                        "rule": "Rule 6(1)(e)",
                        "message": f"MRP declared properly with tax declaration (Rs. {detected_mrp}).",
                    }
                )
        else:
            violations.append(
                {
                    "rule": "Rule 6(1)(e)",
                    "severity": "CRITICAL",
                    "message": "Maximum Retail Price (MRP) declaration missing.",
                }
            )

        # --- RULE 7: Physical Font Height Check ---
        if detected_qty and detected_unit in ["g", "ml"]:
            # Minimum height requirements under Rule 7 Table 1:
            required_min_h = 1.0
            if detected_qty > 1000:
                required_min_h = 6.0
            elif detected_qty > 200:
                required_min_h = 4.0
            elif detected_qty > 50:
                required_min_h = 2.0

            if qty_font_height_mm < required_min_h:
                violations.append(
                    {
                        "rule": "Rule 7 (Table 1)",
                        "severity": "MEDIUM",
                        "message": f"Measured font height ({qty_font_height_mm} mm) is below statutory minimum ({required_min_h} mm).",
                    }
                )
            else:
                compliant_checks.append(
                    {
                        "rule": "Rule 7 (Table 1)",
                        "message": f"Font height ({qty_font_height_mm} mm) complies with minimum requirement ({required_min_h} mm).",
                    }
                )

        # --- DUAL CROSS-VERIFICATION (BARCODE REGISTRY VS OCR) ---
        if master_registry_record:
            reg_price = master_registry_record.get("registered_mrp")
            reg_name = master_registry_record.get("product_name")

            # Section 18: Overpricing check
            if (
                detected_mrp is not None
                and reg_price is not None
                and detected_mrp > reg_price
            ):
                overcharge = round(detected_mrp - reg_price, 2)
                violations.append(
                    {
                        "rule": "Section 18 (Dual Pricing / Overcharging)",
                        "severity": "CRITICAL",
                        "message": f"Retail shelf price (Rs. {detected_mrp}) exceeds registered factory MRP (Rs. {reg_price}) by Rs. {overcharge}.",
                    }
                )
            elif (
                detected_mrp is not None
                and reg_price is not None
                and detected_mrp == reg_price
            ):
                compliant_checks.append(
                    {
                        "rule": "Section 18",
                        "message": f"Shelf price matches registered factory base MRP (Rs. {reg_price}).",
                    }
                )

        is_compliant = len(violations) == 0

        return {
            "status": "COMPLIANT" if is_compliant else "NON_COMPLIANT",
            "detected_values": {
                "mrp": detected_mrp,
                "net_quantity": detected_qty,
                "unit": detected_unit,
                "has_tax_phrase": has_tax_phrase,
                "measured_font_height_mm": qty_font_height_mm,
            },
            "violations_count": len(violations),
            "violations": violations,
            "compliant_checks": compliant_checks,
        }