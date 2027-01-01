"""Phần dùng chung của các script tạo dữ liệu bản 2D."""
import json
import math
import os

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
RA = os.path.join(HERE, "..", "..", "docs", "design", "map-moi", "ban-2d")

# Thân người và tốc độ. r: nửa bề ngang lối đi tối thiểu (tools/map-rework/bo-cuc/don.py); cao: đỉnh đầu (lib.CAO_DAU);
# buoc: src/Shared/Config/Movement ground.step; mat: mắt khi đứng (don.MAT); mat_ngoi: trừ crouch.drop 1,1; di, chay: walkSpeed, sprintSpeed.
NGUOI = dict(r=1.6, cao=5.3, buoc=0.5, mat=4.5, mat_ngoi=3.4, di=12, chay=20)


def tron(a, n):
    """Làm tròn số trong mảng lồng nhau, bỏ đuôi .0 cho tệp gọn."""
    if isinstance(a, np.ndarray):
        a = a.tolist()
    if isinstance(a, (list, tuple)):
        return [tron(v, n) for v in a]
    a = round(float(a), n)
    return int(a) if a == int(a) else a


def gian(p, eps):
    """Giản lược Douglas-Peucker, giữ hai đầu."""
    p = np.asarray(p, float)
    if len(p) < 3:
        return p
    d = p[-1] - p[0]
    n = math.hypot(*d)
    k = np.abs(d[0] * (p[:, 1] - p[0, 1]) - d[1] * (p[:, 0] - p[0, 0])) / n if n > 1e-6 else np.hypot(*(p - p[0]).T)
    i = int(k.argmax())
    return np.array([p[0], p[-1]]) if k[i] <= eps else np.concatenate([gian(p[:i + 1], eps)[:-1], gian(p[i:], eps)])


def ghi(ma, d):
    """Mỗi khóa một dòng để git so được từng phần."""
    os.makedirs(RA, exist_ok=True)
    with open(os.path.join(RA, ma + ".json"), "w", encoding="utf-8", newline="\n") as f:
        f.write("{\n" + ",\n".join(json.dumps(k) + ":" + json.dumps(v, ensure_ascii=False, separators=(",", ":"), default=float) for k, v in d.items()) + "\n}\n")
    print(ma, os.path.getsize(os.path.join(RA, ma + ".json")) // 1024, "KB")
