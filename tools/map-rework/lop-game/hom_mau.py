"""Chọn mẫu hòm (tools/models/hom, Tuán duyệt 26/12) cho từng chỗ đặt hòm: đúng cấp, vừa chỗ, các mẫu của một cấp chia đều.

    python3 lop-game/hom_mau.py tong.pkl lop_game.json      (chạy ngay sau dat_linh.py, ghi đè lop_game.json)

dat_linh.py đặt hòm theo món giữ chỗ trên mặt bằng (loot_*); tệp này đổi `mon` sang mẫu thật và giữ nguyên chỗ, chỉ đẩy
theo chiều sâu để hòm trong nhà vẫn gần tường mà nắp mở ra không đâm vào tường. Chỗ ứng viên hòm cấp 4 có thêm `ketmon`: mẫu cấp 4 khi trúng.
"""
import collections
import json
import math
import os
import pickle
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "..", "bo-cuc"), os.path.join(HERE, "..", "bo-cuc", "poi"), HERE]
import lib  # noqa: E402

TRONG_NHA = {"hom_D4"}  # tủ có bánh xe chỉ hợp trong nhà
CAP_TOP = 4
XE = {("P04", 2890, -722): (2890, -720, 0.25)}  # hòm đứng trên luống cày: xê vào lòng rãnh cho khỏi đội lên giữa luống


def doc():
    """Cỡ từng mẫu từ Config/CrateLooks.luau, theo cách ghi của kit.json (y ngược với z của Roblox)."""
    s = open(os.path.join(HERE, "..", "..", "..", "src", "Shared", "Config", "CrateLooks.luau"), encoding="utf-8").read()
    ra = {}
    for ten, than in re.findall(r"\n\t(hom_\w+) = \{(.*?)\n\t\},", s, re.S):
        so = lambda k: [float(v) for v in re.search(r"\n\t\t%s = \{ (.*?) \}," % k, than).group(1).split(",")]
        (w, h, d), (x, y, z) = so("size"), so("center")
        ra[ten] = dict(cap=int(re.search(r"tier = (\d)", than).group(1)), h=y + h / 2, x0=x - w / 2, x1=x + w / 2, y0=-z - d / 2, y1=-z + d / 2)
    return ra


def khoi(m):
    """Khối bao của mẫu và của nắp lúc mở, làm lưới (đỉnh, tam giác) theo trục của tệp .blend, cho các phép dò va chạm. Tám đỉnh đầu là thân hòm."""
    q = MAU[m]
    v, t = [], []
    for h in [(q["x0"], q["x1"], q["y0"], q["y1"], 0, q["h"])] + NAP[m]:
        t += [[len(v) + i for i in f] for f in HOP]
        v += [(h[i & 1], h[2 + (i >> 1 & 1)], max(h[4 + (i >> 2)], 0)) for i in range(8)]  # chốt buông thõng chạm sàn thì thôi
    return v, t


HOP = [(0, 2, 3), (0, 3, 1), (4, 5, 7), (4, 7, 6), (0, 1, 5), (0, 5, 4), (2, 6, 7), (2, 7, 3), (0, 4, 6), (0, 6, 2), (1, 3, 7), (1, 7, 5)]


MAU = doc()
NAP = json.load(open(os.path.join(HERE, "hom_mo.json")))  # tools/models/hom/xuat.py
lib.KIT.update(MAU)
# chân đế kể cả chỗ nắp ngả ra khi mở
MO = {m: dict(q, **{k: f([q[k]] + [h[i] for h in NAP[m]]) for i, (k, f) in enumerate(zip(("x0", "x1", "y0", "y1"), (min, max, min, max)))}) for m, q in MAU.items()}
lib.KIT.update({m + "+mo": q for m, q in MO.items()})


def main(pkl, tep):
    import dat_linh

    L = dat_linh.Luoi(pickle.load(open(pkl, "rb")))
    G = json.load(open(tep))
    chung, loi, day = collections.Counter(), [], 0

    def chon(noi, h, cap, x, z, rieng):
        """Mẫu cấp `cap` vừa ở (x, z): thử tại chỗ rồi xê dọc tường, ưu tiên mẫu ít gặp trong nơi này."""
        cu = lib.KIT[h["mon"]]
        bo = min((i for i in L.mon if i["name"] in lib.LOOT), key=lambda i: math.dist((i["x"], i["z"]), (x, z)))
        bo = bo if math.dist((bo["x"], bo["z"]), (x, z)) < 4.5 else None
        f = lib.Frame(x, z, h["rot"])
        ds = sorted((m for m in MAU if MAU[m]["cap"] == cap and (h["trong"] or m not in TRONG_NHA)), key=lambda m: (rieng[m], chung[m], m))
        if h["y"] > 2.4:  # hòm nằm trên mặt bàn: mẫu hẹp nhất, để nguyên chỗ (kiem/do_hom.py dò chuyện thò mép bàn)
            m = min(ds, key=lambda m: MAU[m]["y1"] - MAU[m]["y0"])
            return m, x, z
        for le, ra_truoc in sorted(((a, b) for a in (0, 0.3, -0.3, 0.6, -0.6, 1, -1, 1.5, -1.5) for b in (0, 0.3, 0.6, 0.9, 1.2, 1.6)), key=lambda q: abs(q[0]) + q[1]):
            for m in ds:
                # trong nhà: lưng (y1 của kit, -z của Roblox) lúc mở nắp ở đúng chỗ lưng món cũ
                ra = f.pt(le, ra_truoc + (MO[m]["y1"] - cu["y1"] if h["trong"] else 0))
                if dat_linh.vua(L, m + "+mo", dict(h, x=ra[0], z=ra[1]), bo):
                    rieng[m] += 1
                    chung[m] += 1
                    return m, round(ra[0], 2), round(ra[1], 2)
        loi.append("%s: chỗ (%.1f, %.1f) không vừa mẫu cấp %d nào" % (noi["ma"], x, z, cap))
        return ds[0], x, z

    for noi in G["noi"]:
        rieng = collections.Counter()
        for h in noi["hom"]:
            h["x"], h["z"], h["y"] = XE.get((noi["ma"], h["x"], h["z"]), (h["x"], h["z"], h["y"]))
            if h.get("ung"):
                m, x, z = chon(noi, dict(h, mon="loot_safe"), CAP_TOP, *h["ket"], rieng)
                h["ketmon"], h["ket"] = m, [x, z]
            h["mon"], h["x"], h["z"] = chon(noi, h, h["cap"], h["x"], h["z"], rieng)
            day += 1
    json.dump(G, open(tep, "w"), ensure_ascii=False, separators=(",", ":"))
    print("hòm:", day, dict(sorted(chung.items(), key=lambda q: (MAU[q[0]]["cap"], q[0]))))
    print("lỗi:", loi or "không")


if __name__ == "__main__":
    main(*sys.argv[1:3])
