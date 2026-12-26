"""Vẽ dấu người chơi trên bản đồ (mũi tên kiểu dẫn đường, có quạt sáng phía trước) và bảng so sánh.

    python3 ve.py <thư mục ra> [bảng so sánh .png]

Ra player_a.png (trắng) và player_b.png (xanh dương), 256 x 256, nền trong; tâm ảnh là chỗ đứng, mũi chỉ lên trên.
"""
import math
import os
import sys

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
N, S = 256, 4
# mũi tên quanh tâm ảnh, y xuống dưới, đơn vị là px của ảnh 256
MUI = [(0, -50), (40, 42), (0, 22), (-40, 42)]
QUAT, GOC = 122, 32  # bán kính và nửa góc của quạt sáng
DAM = (11, 26, 16)


def hinh(ds, no=0):
    """Mặt nạ của đa giác bo góc nhẹ, nới ra `no` px."""
    im = Image.new("L", (N * S, N * S), 0)
    d = ImageDraw.Draw(im)
    p = [((x + N / 2) * S, (y + N / 2) * S) for x, y in ds]
    d.polygon(p, fill=255)
    r = (no + 2.5) * S
    d.line(p + p[:2], fill=255, width=int(2 * r), joint="curve")
    for x, y in p:
        d.ellipse((x - r, y - r, x + r, y + r), fill=255)
    return im.resize((N, N), Image.LANCZOS)


def mui_ten(trai, phai, vien, vien_ngoai, quat):
    y, x = np.mgrid[0:N, 0:N] + 0.5 - N / 2
    r, g = np.hypot(x, y), np.degrees(np.arctan2(np.abs(x), -y))
    a = np.clip(1 - r / QUAT, 0, 1) ** 0.8 * np.clip((GOC - g) / 2 + 0.5, 0, 1) * 215
    ra = Image.merge("RGBA", [Image.new("L", (N, N), c) for c in quat] + [Image.fromarray(a.astype(np.uint8))])

    def lop(mau, mat):
        ra.alpha_composite(Image.merge("RGBA", [Image.new("L", (N, N), c) for c in mau] + [mat]))

    lop(vien_ngoai, hinh(MUI, 11))
    lop(vien, hinh(MUI, 7.5))
    trong = hinh(MUI)
    nua = Image.new("L", (N, N), 0)
    ImageDraw.Draw(nua).rectangle((N // 2, 0, N, N), fill=255)
    lop(trai, trong)
    lop(phai, ImageChops.multiply(trong, nua))
    return ra


def bang(ra, anh):
    net = os.path.join(HERE, "..", "ban-do")
    G = Image.new("RGB", (2048, 2048))
    for i in (1, 2):
        for j in (1, 2):
            G.paste(Image.open(os.path.join(net, "map08_%d_%d.png" % (i, j))).convert("RGB").resize((1024, 1024)), ((j - 1) * 1024, (i - 1) * 1024))
    k = 2048 / 2100
    chu = lambda c: ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", c)  # noqa: E731
    cho = [((2374, -650), 20), ((1900, -190), 125), ((2990, 560), 250)]
    Z = 3  # phóng to để xem
    W = Image.new("RGB", (1680, 1690), (24, 32, 28))
    d = ImageDraw.Draw(W)
    d.text((40, 24), "Dấu người chơi trên bản đồ nhỏ (máy tính, phóng to 3 lần)", font=chu(30), fill="white")
    cot = [("Đang dùng", None, 28), ("A. Trắng viền đậm", anh[0], 78), ("B. Xanh kiểu Google Maps", anh[1], 78)]
    for c, (ten, im, co) in enumerate(cot):
        d.text((40 + c * 545, 84), ten, font=chu(26), fill=(150, 240, 190))
        for h, ((x, z), g) in enumerate(cho):
            for cx, cy, dk, tl in ((40 + c * 545, 130 + h * 430, 136, 1), (40 + c * 545 + 422, 130 + h * 430 + 292, 84, 28 / 22)):
                if dk == 84 and h:
                    continue
                zz = Z if dk == 136 else 1.35
                px = int(dk * zz)
                v = 192 * k / 2
                u, w = (x - 1350) * k, (z + 1050) * k
                o = G.crop((int(u - v), int(w - v), int(u + v), int(w + v))).resize((px, px), Image.LANCZOS).convert("RGBA")
                D = ImageDraw.Draw(o)
                for dx, dz, mau in ((-34, 26, (59, 130, 246)), (30, -40, (239, 59, 59))):
                    e = 5 * zz
                    X, Y = px / 2 + dx * zz * dk / 136, px / 2 + dz * zz * dk / 136
                    D.ellipse((X - e - 2 * zz, Y - e - 2 * zz, X + e + 2 * zz, Y + e + 2 * zz), fill="white")
                    D.ellipse((X - e, Y - e, X + e, Y + e), fill=mau)
                q = int(co / tl * zz)
                if im is None:
                    m = Image.new("RGBA", (q * 4, q * 4))
                    M = ImageDraw.Draw(m)
                    for s, yy, mau in ((1, 0.5, DAM), (0.68, 0.56, (255, 255, 255))):
                        a = q * 4 * s * 0.76
                        M.polygon([(q * 2, q * 4 * yy - a / 2), (q * 2 + a / 2, q * 4 * yy + a / 2), (q * 2 - a / 2, q * 4 * yy + a / 2)], fill=mau)
                    m = m.resize((q, q), Image.LANCZOS)
                else:
                    m = im.resize((q, q), Image.LANCZOS)
                m = m.rotate(-g, Image.BICUBIC)
                o.alpha_composite(m, ((px - q) // 2, (px - q) // 2))
                mat = Image.new("L", (px * 2, px * 2), 0)
                ImageDraw.Draw(mat).ellipse((0, 0, px * 2, px * 2), fill=255)
                b = int(4 * zz)
                d.ellipse((cx - b, cy - b, cx + px + b, cy + px + b), fill=(58, 64, 76))
                W.paste(o.convert("RGB"), (cx, cy), mat.resize((px, px), Image.LANCZOS))
    d.text((40, 1440), "Vòng nhỏ ở hàng đầu: cỡ trên điện thoại. Chấm xanh dương: đồng đội. Chấm đỏ: địch.", font=chu(24), fill=(200, 210, 205))
    d.text((40, 1490), "Tám hướng, đúng cỡ trên máy tính:", font=chu(24), fill=(200, 210, 205))
    for r, im in enumerate(anh):
        for i in range(8):
            u, w = int((2100 - 1350) * k) + i * 60, int((-420 + 1050) * k)
            o = G.crop((u, w, u + 50, w + 50)).resize((90, 90)).convert("RGBA")
            m = im.resize((78, 78), Image.LANCZOS).rotate(-45 * i, Image.BICUBIC)
            o.alpha_composite(m, (6, 6))
            W.paste(o.convert("RGB"), (40 + r * 820 + i * 98, 1550))
    W.save(ra)


if __name__ == "__main__":
    os.makedirs(sys.argv[1], exist_ok=True)
    A = mui_ten((255, 255, 255), (214, 222, 220), DAM, DAM, (255, 255, 255))
    B = mui_ten((66, 133, 244), (44, 104, 214), (255, 255, 255), (30, 50, 80), (66, 133, 244))
    A.save(os.path.join(sys.argv[1], "player_a.png"))
    B.save(os.path.join(sys.argv[1], "player_b.png"))
    if len(sys.argv) > 2:
        bang(sys.argv[2], (A, B))
