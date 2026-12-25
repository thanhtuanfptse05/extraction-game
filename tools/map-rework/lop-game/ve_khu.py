"""Vẽ chỗ đứng và hòm lên ảnh từng khu của anh_khu.py.

    python3 lop-game/ve_khu.py lop_game.json <thư mục ảnh> <thư mục ra> [P01 ...]
"""
import glob
import json
import os
import sys

from PIL import Image, ImageDraw, ImageFont

F = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
chu = lambda n: ImageFont.truetype(F, n)  # noqa: E731
CAP = {4: (255, 176, 32), 3: (166, 92, 240), 2: (52, 132, 240), 1: (150, 160, 170)}
NHOM = {"trong": (214, 48, 48), "ngoai": (240, 120, 20)}
TREN = 118


def ve(n, khung, anh, ra):
    im0 = Image.open(anh).convert("RGB")
    W = im0.size[0]
    im = Image.new("RGB", (W, W + TREN), (24, 29, 36))
    im.paste(im0, (0, TREN))
    lop = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(lop)
    x0, z0, c = khung
    P = lambda x, z: ((x - x0) / c * W + W / 2, (z - z0) / c * W + W / 2 + TREN)  # noqa: E731
    k = W / c
    nhan = []
    for g_i, g in enumerate(n["nhom"]):
        mau = NHOM.get(g["ten"], (150, 60, 200) if n["loai"] == "o" else (240, 120, 20))
        for i, q in enumerate(g["cho"], 1):
            ps = [P(*p) for p in q["diem"]]
            for a in range(len(ps)):
                for b in range(a):
                    d.line([ps[a], ps[b]], fill=mau + (130,), width=int(min(4.2 * k, 34)))
            for p in ps:
                r = min(max(1.6 * k, 8), 13)
                d.ellipse([p[0] - r, p[1] - r, p[0] + r, p[1] + r], fill=mau + (255,), outline=(255, 255, 255, 255), width=3)
            t = ("N%d" if g["ten"] == "trong" else "S%d" if g["ten"] == "ngoai" else "%d") % (i if len(g["cho"]) > 1 else g_i + 1)
            nhan.append((t, ps, mau))
    for h in n["hom"]:
        cap = 4 if h.get("ung") else h["cap"]
        x, y = P(*(h["ket"] if h.get("ung") else (h["x"], h["z"])))
        r = 15 if cap == 4 else 11
        d.rectangle([x - r, y - r, x + r, y + r], fill=CAP[cap] + (255,), outline=(255, 255, 255, 255), width=2)
        f = chu(20 if cap == 4 else 16)
        w = d.textlength(str(cap), font=f)
        d.text((x - w / 2, y - f.size * 0.6), str(cap), font=f, fill="white")
    f = chu(24)
    ne = [P(*(h["ket"] if h.get("ung") else (h["x"], h["z"]))) for h in n["hom"]]
    ne += [p for _, ps, _ in nhan for p in ps]
    r = min(max(1.6 * k, 8), 13) + 19
    for t, ps, mau in nhan:  # nhãn nằm sát một điểm của toán, tránh che hòm và điểm khác
        w = d.textlength(t, font=f) / 2 + 7
        cho = [(x + a, y + b) for x, y in sorted(ps, key=lambda p: p[1]) for a, b in ((0, -r), (0, r), (w + r - 19 + 4, 0), (-w - r + 19 - 4, 0))]
        dung = lambda c: sum(abs(c[0] - q[0]) < w + 11 and abs(c[1] - q[1]) < 27 for q in ne)  # noqa: E731
        cx, cy = min(cho, key=dung)
        ne.append((cx, cy))
        d.rounded_rectangle([cx - w, cy - 16, cx + w, cy + 16], 7, fill=(20, 24, 30, 235), outline=mau + (255,), width=3)
        d.text((cx - w + 7, cy - 14), t, font=f, fill="white")
    im.paste(lop, (0, 0), lop)
    d = ImageDraw.Draw(im)
    nguoi = sum(sum(g["toan"]) for g in n["nhom"])
    d.text((20, 10), "%s %s" % (n["ma"], n["ten"]) + ("   POI NÓNG" if n.get("nong") else ""), font=chu(38), fill=(255, 170, 60) if n.get("nong") else "white")
    if n["loai"] == "poi":
        t, s = n["nhom"]
        dong = "%d lính mỗi trận: %d toán trong nhà bốc %d trong %d chỗ N, %d toán ngoài sân bốc %d trong %d chỗ S. %d hòm." % (nguoi, len(t["toan"]), len(t["toan"]), len(t["cho"]), len(s["toan"]), len(s["toan"]), len(s["cho"]), len(n["hom"]))
    else:
        dong = "%d %s khi được mở. %d hòm." % (nguoi, "quái" if n["loai"] == "o" else "lính", len(n["hom"]))
    d.text((20, 60), dong, font=chu(21), fill=(220, 226, 232))
    x = 20
    for cap, t in ((4, "chỗ ứng viên cấp 4"), (3, "cấp 3"), (2, "cấp 2"), (1, "cấp 1")):
        d.rectangle([x, 91, x + 18, 109], fill=CAP[cap], outline="white")
        d.text((x + 26, 89), t, font=chu(18), fill="white")
        x += 50 + d.textlength(t, font=chu(18))
    im.save(ra, quality=88)


if __name__ == "__main__":
    lop, vao, ra = sys.argv[1:4]
    os.makedirs(ra, exist_ok=True)
    kh = {}
    for f in glob.glob(os.path.join(vao, "khung_*.json")):
        kh.update(json.load(open(f)))
    for n in json.load(open(lop))["noi"]:
        if n["ma"] in kh and (not sys.argv[4:] or n["ma"] in sys.argv[4:]):
            ve(n, kh[n["ma"]], os.path.join(vao, n["ma"] + ".png"), os.path.join(ra, n["ma"] + ".jpg"))
