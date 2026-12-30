import cv2
import numpy as np


class ImagePreprocessor:

    @staticmethod
    def order_points(pts: np.ndarray) -> np.ndarray:
        """Orders 4 coordinates: top-left, top-right, bottom-right, bottom-left."""
        rect = np.zeros((4, 2), dtype="float32")
        s = pts.sum(axis=1)
        rect[0] = pts[np.argmin(s)]  # Top-left has smallest sum
        rect[2] = pts[np.argmax(s)]  # Bottom-right has largest sum

        diff = np.diff(pts, axis=1)
        rect[1] = pts[np.argmin(diff)]  # Top-right has smallest difference
        rect[3] = pts[np.argmax(diff)]  # Bottom-left has largest difference
        return rect

    @classmethod
    def four_point_transform(
        cls, image: np.ndarray, pts: np.ndarray
    ) -> np.ndarray:
        """Applies perspective warp to produce a flattened, top-down rectangular view."""
        rect = cls.order_points(pts)
        (tl, tr, br, bl) = rect

        # Compute width of the new image
        width_a = np.linalg.norm(br - bl)
        width_b = np.linalg.norm(tr - tl)
        max_width = max(int(width_a), int(width_b))

        # Compute height of the new image
        height_a = np.linalg.norm(tr - br)
        height_b = np.linalg.norm(tl - bl)
        max_height = max(int(height_a), int(height_b))

        dst = np.array(
            [
                [0, 0],
                [max_width - 1, 0],
                [max_width - 1, max_height - 1],
                [0, max_height - 1],
            ],
            dtype="float32",
        )

        matrix = cv2.getPerspectiveTransform(rect, dst)
        warped = cv2.warpPerspective(image, matrix, (max_width, max_height))
        return warped

    @staticmethod
    def enhance_contrast_clahe(image: np.ndarray) -> np.ndarray:
        """Normalizes harsh lighting and glare using CLAHE on the luminance channel."""
        lab = cv2.cvtColor(image, cv2.COLOR_BGR2LAB)
        l_channel, a_channel, b_channel = cv2.split(lab)

        clahe = cv2.createCLAHE(clipLimit=2.5, tileGridSize=(8, 8))
        cl = clahe.apply(l_channel)

        merged = cv2.merge((cl, a_channel, b_channel))
        return cv2.cvtColor(merged, cv2.COLOR_LAB2BGR)

    @staticmethod
    def cylindrical_unroll(image: np.ndarray, radius_scale: float = 1.0) -> np.ndarray:
        """
        Unrolls horizontal curvature on cylindrical packaging (cans, bottles)
        so text characters do not compress near the margins.
        """
        h, w = image.shape[:2]
        r = w * radius_scale
        map_x = np.zeros((h, w), dtype=np.float32)
        map_y = np.zeros((h, w), dtype=np.float32)

        x_c = w / 2.0
        for y in range(h):
            for x in range(w):
                theta = (x - x_c) / r
                source_x = x_c + r * np.sin(theta)
                source_y = y
                map_x[y, x] = source_x
                map_y[y, x] = source_y

        unrolled = cv2.remap(
            image,
            map_x,
            map_y,
            interpolation=cv2.INTER_CUBIC,
            borderMode=cv2.BORDER_REFLECT_101,
        )
        return unrolled

    @classmethod
    def auto_rectify_panel(cls, image: np.ndarray) -> np.ndarray:
        """
        Finds the largest quadrilateral label boundary on the package
        and applies the 4-point perspective warp.
        """
        gray = cv2.cvtColor(image, cv2.COLOR_BGR2GRAY)
        blurred = cv2.GaussianBlur(gray, (5, 5), 0)
        edged = cv2.Canny(blurred, 50, 200)

        contours, _ = cv2.findContours(
            edged, cv2.RETR_LIST, cv2.CHAIN_APPROX_SIMPLE
        )
        contours = sorted(contours, key=cv2.contourArea, reverse=True)[:5]

        for c in contours:
            peri = cv2.arcLength(c, True)
            approx = cv2.approxPolyDP(c, 0.02 * peri, True)
            if len(approx) == 4:
                return cls.four_point_transform(image, approx.reshape(4, 2))

        # Fallback to contrast-enhanced original if no quadrilateral contour is isolated
        return cls.enhance_contrast_clahe(image)