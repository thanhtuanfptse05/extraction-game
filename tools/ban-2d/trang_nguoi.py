"""Trang xem 161 người ngoại cảnh trên bản 2D căn cứ: phóng to, bấm vào từng người, xem người đi lại.

    python3 tools/ban-2d/trang_nguoi.py THU_MUC_RA THU_MUC_ANH...     ảnh <mã>-truoc.png do tools/models/npc/chup.py chụp

Ra index.html, du-lieu.json, mat.webp. Dữ liệu người: nguoi-can-cu.json (xep_nguoi.py)."""

import json
import math
import os
import sys

from nguoi_luoi import GOC, doc, hop_the_gioi
from PIL import Image

TEN = {
    12: "Chỉ huy", 13: "Sĩ quan tham mưu", 14: "Lính thông tin", 15: "Lính gác cổng", 16: "Lính tuần tra", 17: "Lính gác tháp", 18: "Huấn luyện viên bắn",
    19: "Đầu bếp", 20: "Bán rau quả", 21: "Bán cá", 22: "Bán vải, đồ đi đường", 23: "Sửa đồ điện", 24: "Nông dân", 25: "Bà cụ", 26: "Khuân vác", 27: "Trẻ em",
    28: "Người giặt đồ", 29: "Thợ máy", 30: "Nhạc công", 31: "Phi công", 32: "Bố cõng con", 33: "Mẹ bế em bé", 34: "Bé gái ôm gấu", 35: "Học sinh",
    36: "Bé tập đi", 37: "Ông cụ", 38: "Thanh niên", 39: "Cô gái trẻ", 40: "Cô đi chợ", 41: "Chú hàng xóm",
}
NPC = {"weapons": "Vũ khí", "gear": "Trang bị", "medic_trader": "Y tế", "supplies": "Nhu yếu phẩm", "materials": "Vật liệu", "misc": "Linh tinh", "buyer": "Thu mua", "healer": "Chữa trị", "starter": "Nhiệm vụ", "tavern_keeper": "Chủ quán rượu", "event": "Sự kiện"}
KHU = [(0, -62, "Hầm"), (-222, 88, "Khu chỉ huy"), (-92, 141, "Quán rượu"), (-430, 96, "Vườn, ao cá"), (-400, 250, "Chuồng trại"), (-190, 262, "Xóm dân cư"), (0, 345, "Cổng Nam"), (134, 318, "Bãi xe"), (230, 120, "Chợ"), (390, -60, "Trường bắn"), (455, 118, "Bến hàng"), (430, 201, "Trinh sát"), (287, 287, "Bãi đáp"), (0, 62, "Quảng trường")]
DAY = os.path.dirname(os.path.abspath(__file__))


def goc4(h):
    x, z, w, d, g = h[:5]
    c, s = math.cos(math.radians(g)), math.sin(math.radians(g))
    return [round(v, 1) for a, e in ((-1, -1), (1, -1), (1, 1), (-1, 1)) for v in (x + a * w / 2 * c - e * d / 2 * s, z + a * w / 2 * s + e * d / 2 * c)]


def main(ra, *anh):
    d = doc()
    n = json.load(open(os.path.join(GOC, "docs/design/map-moi/ban-2d/nguoi-can-cu.json"), encoding="utf8"))
    nha = {i for i, m in enumerate(d["mon"]) if m[0] in ("shelter", "tavern", "command", "range04", "gate") or m[0].startswith("market")}
    hop = hop_the_gioi(d)
    thap = lambda goc, chon: [[1 if h[6] > goc + 4.5 else 0, *goc4(h)] for h in sorted(hop, key=lambda h: h[6]) if chon(h) and h[6] > goc + 0.6 and h[5] < goc + 4 and max(h[2], h[3]) > 0.7 and h[2] * h[3] > 0.35]
    dat = thap(0, lambda h: h[7] in nha)
    lau = thap(15.45, lambda h: d["mon"][h[7]][0] == "shelter")
    mon = []
    for i, m in enumerate(d["mon"]):
        if i in nha and not m[0].startswith("market"):
            k = d["mau"][m[0]]["khung"]
            o = [[k[0], k[1], k[2], k[1], k[2], k[3], k[0], k[3]]]
            loai = 1
        else:
            o, loai = d["mau"][m[0]]["hinh"], 0
        if m[0].startswith("market"):
            continue
        c, s = math.cos(math.radians(m[3])), math.sin(math.radians(m[3]))
        for h in o:
            mon.append([loai, *[round(v, 1) for j in range(0, len(h), 2) for v in (m[1] + h[j] * c - h[j + 1] * s, m[2] + h[j] * s + h[j + 1] * c)]])
    ma = sorted({p["mau"] for p in n["dung"]} | {q["mau"] for w in n["di"] for q in w["nguoi"]}, key=lambda t: (int("".join(c for c in t if c.isdigit())), t))
    O, W = 168, 9
    tam = Image.new("RGBA", (O * W, O * math.ceil(len(ma) / W)))
    for i, t in enumerate(ma):
        f = next(os.path.join(a, t + "-truoc.png") for a in anh if os.path.exists(os.path.join(a, t + "-truoc.png")))
        a = Image.open(f).convert("RGBA")
        x0, y0, x1, y1 = a.getbbox()
        c = max(x1 - x0, y1 - y0) * 1.04
        tx, ty = (x0 + x1) / 2, (y0 + y1) / 2
        a = a.crop((int(tx - c / 2), int(ty - c / 2), int(tx + c / 2), int(ty + c / 2))).resize((O, O), Image.LANCZOS)
        tam.paste(a, (i % W * O, i // W * O), a)
    os.makedirs(ra, exist_ok=True)
    tam.save(os.path.join(ra, "mat.webp"), quality=86)
    dl = {"vung": d["vung"], "duong": [{"rong": q["rong"], "diem": q["diem"]} for q in d["duong"]], "mon": mon, "dat": dat, "lau": lau, "ma": ma, "ten": TEN, "khu": KHU,
          "npc": [[p["x"], p["z"], p["yaw"], NPC[p["ma"]]] for p in d["npc"]], "dung": n["dung"], "di": n["di"]}
    with open(os.path.join(ra, "du-lieu.json"), "w", encoding="utf8") as f:
        json.dump([dl], f, ensure_ascii=False, separators=(",", ":"))
    with open(os.path.join(DAY, "trang_nguoi.html"), encoding="utf8") as f, open(os.path.join(ra, "index.html"), "w", encoding="utf8") as g:
        g.write(f.read())
    print(len(ma), "kiểu", len(mon), "món", len(dat), "khối tầng dưới", len(lau), "khối tầng trên", os.path.getsize(os.path.join(ra, "du-lieu.json")) // 1024, "KB")


if __name__ == "__main__":
    main(*sys.argv[1:])
