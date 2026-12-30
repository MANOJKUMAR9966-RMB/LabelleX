from datetime import datetime
from typing import Any, Dict, List
import cv2
import numpy as np


class EnforcementHUDRenderer:

    @staticmethod
    def draw_hud_overlay(
        image: np.ndarray,
        extracted_data: Dict[str, Any],
        compliance_report: Dict[str, Any],
        evidence_hash: str,
    ) -> np.ndarray:
        """Draws an AR-style compliance HUD over the scanned packaging image."""
        canvas = image.copy()
        h, w = canvas.shape[:2]

        # Colors (BGR)
        neon_green = (57, 255, 20)
        neon_red = (36, 36, 255)
        dark_bg = (20, 20, 20)
        cyan = (255, 240, 0)

        is_compliant = compliance_report.get("status") == "COMPLIANT"
        status_color = neon_green if is_compliant else neon_red

        # 1. Top HUD Status Bar
        bar_h = 75
        overlay = canvas.copy()
        cv2.rectangle(overlay, (0, 0), (w, bar_h), dark_bg, -1)
        cv2.addWeighted(overlay, 0.75, canvas, 0.25, 0, canvas)

        # Border separator line
        cv2.line(canvas, (0, bar_h), (w, bar_h), status_color, 2)

        # Text labels on HUD header
        title_text = "LEGAL METROLOGY AI RADAR // ENFORCEMENT HUD"
        cv2.putText(
            canvas,
            title_text,
            (15, 25),
            cv2.FONT_HERSHEY_SIMPLEX,
            0.55,
            (200, 200, 200),
            1,
            cv2.LINE_AA,
        )

        status_text = (
            "STATUS: COMPLIANT"
            if is_compliant
            else f"ALERT: {compliance_report.get('violations_count', 1)} VIOLATION(S)"
        )
        cv2.putText(
            canvas,
            status_text,
            (15, 55),
            cv2.FONT_HERSHEY_SIMPLEX,
            0.8,
            status_color,
            2,
            cv2.LINE_AA,
        )

        # Evidence Hash & Timestamp (Right Aligned)
        time_str = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
        cv2.putText(
            canvas,
            f"SEC-65B HASH: {evidence_hash[:16]}...",
            (w - 320, 25),
            cv2.FONT_HERSHEY_SIMPLEX,
            0.4,
            cyan,
            1,
            cv2.LINE_AA,
        )
        cv2.putText(
            canvas,
            f"TIME: {time_str}",
            (w - 320, 48),
            cv2.FONT_HERSHEY_SIMPLEX,
            0.4,
            (180, 180, 180),
            1,
            cv2.LINE_AA,
        )

        # 2. Draw Target Polygons on Detected Text Declarations
        declarations = extracted_data.get("declarations", [])
        for item in declarations:
            pts = np.array(item["box"], dtype=np.int32).reshape((-1, 1, 2))
            text = item["text"]
            font_mm = item.get("measured_font_height_mm", 0.0)

            # Determine whether this specific text has an infraction
            is_violator = False
            for v in compliance_report.get("violations", []):
                # If violation text or rule matches
                if (
                    "gms" in text.lower()
                    or "mrp" in text.lower()
                    and not compliance_report.get("detected_values", {}).get(
                        "has_tax_phrase"
                    )
                ):
                    is_violator = True
                    break

            box_color = neon_red if is_violator else neon_green

            # Draw outer polygon
            cv2.polylines(canvas, [pts], True, box_color, 2, cv2.LINE_AA)

            # Draw tactical corner accents
            for corner in pts:
                cx, cy = corner[0]
                cv2.circle(canvas, (cx, cy), 3, (255, 255, 255), -1)

            # Target tag label
            tag = f"{text} [{font_mm}mm]"
            tag_pos = (pts[0][0][0], max(pts[0][0][1] - 8, 90))
            cv2.putText(
                canvas,
                tag,
                tag_pos,
                cv2.FONT_HERSHEY_SIMPLEX,
                0.45,
                box_color,
                1,
                cv2.LINE_AA,
            )

        # 3. Bottom Screen Cyber Watermark
        cv2.putText(
            canvas,
            "[ANTI-TAMPER CRYPTOGRAPHIC VAULT ACTIVE]",
            (15, h - 15),
            cv2.FONT_HERSHEY_SIMPLEX,
            0.4,
            (100, 255, 100),
            1,
            cv2.LINE_AA,
        )

        return canvas