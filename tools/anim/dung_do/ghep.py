"""Ghép trang xem 4 hoạt ảnh dùng đồ thành một thư mục mở được bằng máy chủ tĩnh.

  python tools/anim/dung_do/ghep.py --ong THU_MUC --mon mon.json --three three.min.js --ra THU_MUC

--ong: nơi `tools/models/ong_tiem/chay.py` ghi 13 ống. --mon: tệp do `mon.py` xuất. --three: three.min.js r128
(gói npm three@0.128; trang chính tự tải từ cdnjs, chỉ trang kiểm thu.html cần). Mở: python -m http.server 8123 trong thư mục ra.
"""

import argparse
import base64
import io
import json
import os
import re
import shutil

from PIL import Image

DAY = os.path.dirname(os.path.abspath(__file__))
ICON = os.path.join(DAY, "..", "..", "..", "assets", "export", "icons", "do-tieu-hao")


def anh(tep, co):
    f = io.BytesIO()
    Image.open(tep).convert("RGB").resize((co, co), Image.BOX).save(f, "WEBP", quality=88)
    return base64.b64encode(f.getvalue()).decode()


def main():
    p = argparse.ArgumentParser()
    for k in ("ong", "mon", "three", "ra"):
        p.add_argument("--" + k, required=True)
    a = p.parse_args()
    os.makedirs(os.path.join(a.ra, "icon"), exist_ok=True)
    for t in os.listdir(os.path.join(DAY, "xem")):
        shutil.copy(os.path.join(DAY, "xem", t), a.ra)
    shutil.copy(a.mon, os.path.join(a.ra, "mon.json"))
    shutil.copy(a.three, os.path.join(a.ra, "three.min.js"))
    with open(os.path.join(DAY, "dang.json"), encoding="utf-8") as f, open(os.path.join(a.ra, "dang.js"), "w", encoding="utf-8") as g:
        g.write("const DANG=" + f.read())
    ong = {}
    for ma in [f"cn{i}" for i in range(1, 5)] + [f"ts{i}" for i in range(1, 10)]:
        with open(os.path.join(a.ong, ma + ".json"), encoding="utf-8") as f:
            d = json.load(f)
        ong[ma] = {k: d[k] for k in ("co", "khop", "manh")}
        ong[ma]["anh"] = anh(os.path.join(a.ong, ma + "-mau.png"), 512)
        ong[ma]["chat"] = anh(os.path.join(a.ong, ma + "-chat.png"), 256)
    with open(os.path.join(a.ra, "ong.json"), "w", encoding="utf-8") as f:
        json.dump(ong, f, separators=(",", ":"))
    with open(os.path.join(DAY, "xem", "dien.js"), encoding="utf-8") as f:
        mon = re.findall(r"\b((?:ct|cn|ts|da|nu)\d+): \['", f.read())
    for ma in mon:
        Image.open(os.path.join(ICON, ma + ".png")).resize((128, 128), Image.LANCZOS).save(os.path.join(a.ra, "icon", ma + ".webp"), quality=90)


if __name__ == "__main__":
    main()
