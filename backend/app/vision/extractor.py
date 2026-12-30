from typing import Any, Dict, List
import cv2
import numpy as np
from paddleocr import PaddleOCR


class PackagingExtractor:

    def __init__(self, lang: str = "en"):
        # Initialize PaddleOCR with angle classification enabled
        self.ocr = PaddleOCR(use_angle_cls=True, lang=lang)
        # Built-in native OpenCV barcode detector (no external DLLs required)
        self.barcode_detector = cv2.barcode.BarcodeDetector()

    def decode_barcodes(self, image: np.ndarray) -> List[Dict[str, Any]]:
        """Extracts 1D/2D barcodes using OpenCV's native barcode engine."""
        barcodes = []
        try:
            ok, decoded_info, decoded_type, corners = (
                self.barcode_detector.detectAndDecode(image)
            )
            if ok:
                for info, b_type, corner in zip(
                    decoded_info, decoded_type, corners
                ):
                    if info:
                        pts = corner.astype(int)
                        x, y, w, h = cv2.boundingRect(pts)
                        barcodes.append(
                            {
                                "data": info,
                                "type": str(b_type),
                                "box": {"x": x, "y": y, "width": w, "height": h},
                            }
                        )
        except Exception:
            pass

        # Fallback to OpenCV QR detector if not caught by 1D engine
        if not barcodes:
            qr_detector = cv2.QRCodeDetector()
            data, points, _ = qr_detector.detectAndDecode(image)
            if data and points is not None:
                pts = points[0].astype(int)
                x, y, w, h = cv2.boundingRect(pts)
                barcodes.append(
                    {
                        "data": data,
                        "type": "QRCODE",
                        "box": {"x": x, "y": y, "width": w, "height": h},
                    }
                )

        return barcodes

    @staticmethod
    def calculate_physical_font_height_mm(
        box_coords: List[List[float]],
        distance_mm: float = 300.0,
        focal_length_mm: float = 4.5,
        sensor_height_mm: float = 4.29,
        image_height_px: int = 1080,
    ) -> float:
        """Converts bounding box pixel height into real-world millimeters using camera geometry."""
        pts = np.array(box_coords, dtype=np.float32)
        height_left = np.linalg.norm(pts[0] - pts[3])
        height_right = np.linalg.norm(pts[1] - pts[2])
        pixel_height = float(max(height_left, height_right))

        physical_height_mm = (
            pixel_height * sensor_height_mm * distance_mm
        ) / (focal_length_mm * image_height_px)
        return round(physical_height_mm, 2)

    def extract_all(
        self, image: np.ndarray, distance_mm: float = 300.0
    ) -> Dict[str, Any]:
        """Runs simultaneous barcode extraction and PaddleOCR text extraction."""
        img_h, img_w = image.shape[:2]

        # 1. Barcode extraction
        barcodes = self.decode_barcodes(image)

        # 2. Text extraction via PaddleOCR
        ocr_result = self.ocr.ocr(image, cls=True)
        declarations = []

        if ocr_result and ocr_result[0]:
            for line in ocr_result[0]:
                box_coords = line[0]  # 4 corners
                text, confidence = line[1]

                font_height_mm = self.calculate_physical_font_height_mm(
                    box_coords=box_coords,
                    distance_mm=distance_mm,
                    image_height_px=img_h,
                )

                declarations.append(
                    {
                        "text": text.strip(),
                        "confidence": round(float(confidence), 3),
                        "box": box_coords,
                        "measured_font_height_mm": font_height_mm,
                    }
                )

        return {
            "image_dimensions": {"width": img_w, "height": img_h},
            "barcodes_detected": barcodes,
            "declarations": declarations,
        }