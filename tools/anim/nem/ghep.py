"""Ghép trang xem hoạt ảnh và hiệu ứng đồ ném, cận chiến thành một thư mục mở được bằng máy chủ tĩnh.

  python tools/anim/nem/ghep.py --model THU_MUC --three three.min.js --ra THU_MUC

--model: nơi `tools/models/nem/chay.py --ra` ghi 11 món. --three: three.min.js r128 (gói npm three@0.128; trang chính tự tải
từ cdnjs, trang kiểm thu.html mới cần). Mở: python -m http.server 8124 trong thư mục ra, rồi chạy kiem/chup.js hoặc kiem/trang.js.
"""

import argparse
import json
import os
import shutil

from PIL import Image

DAY = os.path.dirname(os.path.abspath(__file__))
XUAT = os.path.join(DAY, "..", "..", "..", "assets", "export")
MON = [f"nm{i}" for i in range(1, 9)] + ["cc1", "cc2", "cc3"]


def main():
    p = argparse.ArgumentParser()
    for k in ("model", "three", "ra"):
        p.add_argument("--" + k, required=True)
    a = p.parse_args()
    for t in ("icon", "mon"):
        os.makedirs(os.path.join(a.ra, t), exist_ok=True)
    for t in os.listdir(os.path.join(DAY, "xem")):
        shutil.copy(os.path.join(DAY, "xem", t), a.ra)
    shutil.copy(a.three, os.path.join(a.ra, "three.min.js"))
    with open(os.path.join(DAY, "dang.json"), encoding="utf-8") as f:
        dang = json.load(f)
    # đưa góc về trong khoảng 180 độ để hai dáng nối nhau theo đường ngắn
    dang = {k: [round((x + 180) % 360 - 180, 1) for x in v] for k, v in dang.items()}
    with open(os.path.join(a.ra, "dang.js"), "w", encoding="utf-8") as f:
        f.write("const DANG=" + json.dumps(dang))
    for t in ("hat", "vet", "vong"):
        Image.open(os.path.join(XUAT, "textures", "do-nem", t + ".png")).save(os.path.join(a.ra, t + ".webp"), quality=88, exact=True)
    for ma in MON:
        shutil.copy(os.path.join(a.model, ma + ".json"), os.path.join(a.ra, "mon"))
        for x in ("mau", "chat"):
            Image.open(os.path.join(a.model, f"{ma}-{x}.png")).convert("RGB").save(os.path.join(a.ra, "mon", f"{ma}-{x}.webp"), quality=90)
        Image.open(os.path.join(XUAT, "icons", "do-nem", ma + ".png")).resize((128, 128), Image.LANCZOS).save(os.path.join(a.ra, "icon", ma + ".webp"), quality=90)


if __name__ == "__main__":
    main()
