"""Sáu ảnh bầu trời không có mây: chỉ một dải màu theo góc cao, nên sáu mặt khớp nhau và quay hướng nào cũng như nhau.

python3 -I anh_troi.py <thư mục ra> [--diem 1024]
Màu ở đây không phải màu thấy trong game: không khí và chỉnh màu của map đổi màu ảnh trời. Bảng MOC đã pha ngược để trong game
ra đúng xanh của ảnh trời cũ (#229BEC trên cao, #A6D1E7 gần chân trời), theo số đo ở Map Test 1. Đổi Atmosphere hay
ColorCorrection thì phải đo và pha lại. Dưới chân trời giữ màu chân trời.
"""
import os
import sys

import numpy as np
from PIL import Image

ra = sys.argv[1]
N = int(sys.argv[sys.argv.index("--diem") + 1]) if "--diem" in sys.argv else 1024
os.makedirs(ra, exist_ok=True)
MOC = [(-90, "#A8D5FF"), (0, "#A8D5FF"), (6.5, "#A0D0FF"), (10, "#92C6FF"), (14.5, "#7CB8FE"), (18, "#6AAAFE"), (23, "#5B9EFB"), (31, "#4F92FA"), (37, "#478AF5"), (43, "#4488F4"), (90, "#4488F4")]
goc = np.array([m[0] for m in MOC], float)
mau = np.array([[int(m[1][i:i + 2], 16) for i in (1, 3, 5)] for m in MOC], float)
u = (np.arange(N) + 0.5) / N * 2 - 1
X, Y = np.meshgrid(u, -u)
rng = np.random.default_rng(1)
for ten in ("Ft", "Bk", "Rt", "Lf", "Up", "Dn"):
    if ten in ("Up", "Dn"):
        cao = np.degrees(np.arctan2(1.0, np.hypot(X, Y))) * (1 if ten == "Up" else -1)
    else:
        cao = np.degrees(np.arctan2(Y, np.hypot(X, 1.0)))
    a = np.stack([np.interp(cao, goc, mau[:, k]) for k in range(3)], -1)
    a += rng.uniform(-0.5, 0.5, a.shape[:2])[..., None]  # rải hạt nửa mức để dải màu không thành vạch
    Image.fromarray(np.clip(np.round(a), 0, 255).astype(np.uint8)).save(os.path.join(ra, "troi_%s.png" % ten.lower()))
print("đã vẽ 6 ảnh trời", N)
