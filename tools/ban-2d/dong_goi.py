"""Gói bản 2D thành một thư mục tự chạy để đặt trên máy: trang, tệp thay đổi chung, hướng dẫn cho AI, công cụ, dữ liệu. Không cần repo.

    python3 tools/ban-2d/dong_goi.py <thư mục ra> [bàn.html]
"""
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
RA = os.path.join(HERE, "..", "..", "docs", "design", "map-moi", "ban-2d")


def main(ra, ban=None):
    for d in ("cong-cu", "du-lieu"):
        os.makedirs(os.path.join(ra, d), exist_ok=True)
    shutil.copy(os.path.join(HERE, "HUONG-DAN-AI.md"), ra)
    if not os.path.exists(os.path.join(ra, "thay-doi.js")):  # đã có thì giữ: trong đó là thay đổi của mọi người
        shutil.copy(os.path.join(HERE, "thay-doi.js"), ra)
    for f in ("do.js", "phuong_an.js", "vung.js"):
        shutil.copy(os.path.join(HERE, f), os.path.join(ra, "cong-cu"))
    for ma in ("can-cu", "ho-marlow", "ho-marlow-3"):
        for f in (ma + ".json", ma + "-do.json"):
            shutil.copy(os.path.join(RA, f), os.path.join(ra, "du-lieu"))
    if ban:
        shutil.copy(ban, os.path.join(ra, "Ban-quy-hoach-2D.html"))
    print(ra)


if __name__ == "__main__":
    main(*sys.argv[1:])
