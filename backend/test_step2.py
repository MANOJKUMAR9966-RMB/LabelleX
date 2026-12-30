import os
import cv2
import numpy as np
from app.vision.preprocessor import ImagePreprocessor

# 1. Create a dummy synthetic image representing a packaging label
canvas = np.ones((400, 600, 3), dtype=np.uint8) * 240
cv2.putText(
    canvas,
    "MRP Rs. 50.00",
    (100, 150),
    cv2.FONT_HERSHEY_SIMPLEX,
    1.2,
    (0, 0, 0),
    2,
)
cv2.putText(
    canvas,
    "Net Wt: 200 g",
    (100, 250),
    cv2.FONT_HERSHEY_SIMPLEX,
    1.0,
    (0, 0, 0),
    2,
)

# 2. Test CLAHE enhancement
enhanced = ImagePreprocessor.enhance_contrast_clahe(canvas)

# 3. Test Cylindrical Unrolling
unrolled = ImagePreprocessor.cylindrical_unroll(enhanced, radius_scale=1.2)

# 4. Save output to verify
os.makedirs("uploads", exist_ok=True)
cv2.imwrite("uploads/test_output.jpg", unrolled)

print("STEP 2 COMPLETE: Vision preprocessor executed cleanly.")
print("Output preview written to: uploads/test_output.jpg")