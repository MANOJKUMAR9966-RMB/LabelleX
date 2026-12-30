import os
from reportlab.lib.pagesizes import letter
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib import colors

class LegalNoticeGenerator:

    @staticmethod
    def generate_inspection_pdf(
        output_filepath: str,
        docket_no: str,
        shop_name: str,
        officer_name: str,
        compliance_result: dict,
        evidence_hash: str
    ) -> str:
        """
        Builds an official Legal Metrology Non-Compliance Challan / Inspection Notice in PDF format.
        """
        os.makedirs(os.path.dirname(output_filepath), exist_ok=True)
        doc = SimpleDocTemplate(
            output_filepath,
            pagesize=letter,
            rightMargin=36,
            leftMargin=36,
            topMargin=36,
            bottomMargin=36
        )

        story = []
        styles = getSampleStyleSheet()

        # Custom Styles
        title_style = ParagraphStyle(
            'HeaderTitle',
            parent=styles['Heading1'],
            fontSize=16,
            alignment=1, # Center
            spaceAfter=6,
            textColor=colors.HexColor("#8B0000") if compliance_result.get("status") == "NON_COMPLIANT" else colors.HexColor("#006400")
        )
        
        meta_style = ParagraphStyle(
            'MetaText',
            parent=styles['Normal'],
            fontSize=9,
            leading=12,
            textColor=colors.HexColor("#333333")
        )

        # Header Banner
        story.append(Paragraph("LEGAL METROLOGY ENFORCEMENT DIRECTORATE", title_style))
        story.append(Paragraph("STATUTORY INSPECTION REPORT & EVIDENCE DOCKET", styles['Heading3']))
        story.append(Spacer(1, 10))

        # Metadata Table
        meta_data = [
            [Paragraph(f"<b>Docket No:</b> {docket_no}", meta_style), Paragraph(f"<b>Date:</b> 2026-09-02", meta_style)],
            [Paragraph(f"<b>Inspected Entity:</b> {shop_name}", meta_style), Paragraph(f"<b>Officer:</b> {officer_name}", meta_style)],
            [Paragraph(f"<b>Evidence SHA-256:</b> {evidence_hash[:32]}...", meta_style), 
             Paragraph(f"<b>Status:</b> <b>{compliance_result.get('status')}</b>", meta_style)]
        ]
        meta_table = Table(meta_data, colWidths=[270, 270])
        meta_table.setStyle(TableStyle([
            ('BACKGROUND', (0,0), (-1,-1), colors.HexColor("#F8F9FA")),
            ('BOX', (0,0), (-1,-1), 1, colors.HexColor("#CCCCCC")),
            ('VALIGN', (0,0), (-1,-1), 'MIDDLE'),
            ('PADDING', (0,0), (-1,-1), 6),
        ]))
        story.append(meta_table)
        story.append(Spacer(1, 15))

        # Section Heading
        story.append(Paragraph("<b>SUMMARY OF DETECTED ATTRIBUTES</b>", styles['Heading4']))
        story.append(Spacer(1, 5))

        # Detected Attributes Table
        vals = compliance_result.get("detected_values", {})
        attr_data = [
            ["Attribute", "Scanned Value", "Statutory Rule"],
            ["MRP", f"Rs. {vals.get('mrp', 'N/A')}", "Rule 6(1)(e) - Mandatory Declaration"],
            ["Net Quantity", f"{vals.get('net_quantity', 'N/A')} {vals.get('unit', '')}", "Rule 6(1)(c) - Standard Metric Units"],
            ["Tax Statement", "Declared" if vals.get("has_tax_phrase") else "Missing / Not Found", "Rule 6(1)(e) - Inclusive of All Taxes"],
            ["Font Height", f"{vals.get('measured_font_height_mm', 'N/A')} mm", "Rule 7 - Minimum Metric Height"]
        ]
        attr_table = Table(attr_data, colWidths=[150, 190, 200])
        attr_table.setStyle(TableStyle([
            ('BACKGROUND', (0,0), (-1,0), colors.HexColor("#2C3E50")),
            ('TEXTCOLOR', (0,0), (-1,0), colors.whitesmoke),
            ('ALIGN', (0,0), (-1,-1), 'LEFT'),
            ('FONTNAME', (0,0), (-1,0), 'Helvetica-Bold'),
            ('BOTTOMPADDING', (0,0), (-1,0), 6),
            ('GRID', (0,0), (-1,-1), 0.5, colors.HexColor("#DDDDDD")),
            ('PADDING', (0,0), (-1,-1), 5),
        ]))
        story.append(attr_table)
        story.append(Spacer(1, 15))

        # Violations Table (if any)
        violations = compliance_result.get("violations", [])
        if violations:
            story.append(Paragraph("<b>STATUTORY VIOLATIONS DETECTED (SECTION 18 / RULES 2011)</b>", styles['Heading4']))
            story.append(Spacer(1, 5))
            
            v_rows = [["Rule Infraction", "Severity", "Details"]]
            for v in violations:
                v_rows.append([
                    Paragraph(v.get("rule", ""), meta_style),
                    Paragraph(f"<b>{v.get('severity', '')}</b>", meta_style),
                    Paragraph(v.get("message", ""), meta_style)
                ])
            
            v_table = Table(v_rows, colWidths=[130, 80, 330])
            v_table.setStyle(TableStyle([
                ('BACKGROUND', (0,0), (-1,0), colors.HexColor("#C0392B")),
                ('TEXTCOLOR', (0,0), (-1,0), colors.whitesmoke),
                ('GRID', (0,0), (-1,-1), 0.5, colors.HexColor("#E74C3C")),
                ('PADDING', (0,0), (-1,-1), 5),
            ]))
            story.append(v_table)
        else:
            story.append(Paragraph("<b>COMPLIANCE VERDICT:</b> All attributes meet statutory standards.", styles['Heading4']))

        # Section 65B Admissibility Notice
        story.append(Spacer(1, 25))
        legal_cert = (
            "<i>Digital Certificate under Section 65B of the Indian Evidence Act: "
            "This document is an electronically generated compliance inspection record. "
            "The authenticity of the source images and inspection timestamps are cryptographically "
            f"preserved with SHA-256 hash: {evidence_hash}.</i>"
        )
        story.append(Paragraph(legal_cert, meta_style))

        # Build document
        doc.build(story)
        return output_filepath