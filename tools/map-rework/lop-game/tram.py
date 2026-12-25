"""Trạm rút: chỗ dừng của đoàn thợ săn ở 6 điểm rút (Tuán duyệt 25/12, câu 58 và 59). Bố cục, chỗ đặt và tự kiểm.

    python3 lop-game/tram.py TONG.pkl lop-game/vao_rut.json lop-game/tram.json

Tọa độ của trạm: gốc ở tâm khoảng trống, x sang phải, y về phía sau; phía -y mở ra đường, vòng rút ở VONG.
Bên có điểm rút thấy RIENG và cột sáng. Người khác thấy KHAC (đá, bụi rậm) đúng chỗ hai chiếc xe. DAC là khối va chạm
dùng chung cho cả hai bên, nên chỗ nấp như nhau.
"""
import json
import math
import os
import pickle
import sys

HERE = os.path.dirname(os.path.abspath(__file__))

# (tên, x, y, góc quay, cao, chắn người của mình)
RIENG = [("san_dat", 0, 0, 0, 0, 0), ("xe_san", -1, 11.2, 0, 0, 0), ("mai_bat", -3, 7.4, 0, 0, 0), ("ban_do_san", -3.4, 3.6, 4, 0, 1),
         ("jeep", 11.6, -0.6, -98, 0, 0), ("gia_da", -14.2, 2.6, 38, 0, 1), ("campfire", -11, -5, 0, 0, 1), ("noi_treo", -11, -5, 0, 0, 0),
         ("stool", -14.3, -6.5, 20, 0, 1), ("stool", -8.4, -1.6, 70, 0, 1), ("vong_rut", 0, -7, 0, 0.1, 0), ("den_hieu", 5.6, 0.2, 0, 0, 1)]
KHAC = [("lum_xe", -1, 11.2, 0, 0, 0), ("lum_jeep", 11.6, -0.6, -98, 0, 0)]
DAC = [(-1, 11.2, 0, 16.4, 6.6, 7.6), (11.6, -0.6, -98, 11.4, 5.8, 4.8)]  # x, y, góc, dài, rộng, cao
VONG = (0, -7)
BAN_KINH = 6
DEN = (5.6, 0.2, 5.6)  # gốc cột sáng
DON = 19  # cây, đá rời quanh tâm chừng này thì dọn (khớp BE + 2 của dat_vao_rut.py)


def ra_map(t, x, y):
    """Điểm (x, y) của trạm t ra tọa độ map (x, z)."""
    a = math.radians(t["quay"])
    return t["x"] + math.cos(a) * x - math.sin(a) * y, t["z"] - math.sin(a) * x - math.cos(a) * y


def bi_don(tram, x, z):
    return any(math.dist((t["x"], t["z"]), (x, z)) < DON or any(math.dist(p, (x, z)) < 0.05 for p in t["bo"]) for t in tram)


def main(pkl, vr, ra):
    sys.path[:0] = [HERE, os.path.join(HERE, "..", "bo-cuc")]
    import numpy as np
    from PIL import Image, ImageDraw
    from scipy import ndimage as nd
    import base
    import dat_linh as dl
    import don
    import lib

    M, J = pickle.load(open(pkl, "rb")), json.load(open(vr))
    khu = [i for p in M["P"] + M["C"] for i in p.items] + [i for v in M["V"] for i in v["mon"]]
    roi = M["cay"] + M["da"]
    N, S = 40, 4  # cửa sổ kiểm 80 x 80 stud, 4 điểm ảnh một stud

    def ve(cx, cz, ds):
        im = Image.new("L", (2 * N * S,) * 2, 0)
        d = ImageDraw.Draw(im)
        for p in ds:
            d.polygon([((x - cx + N) * S, (z - cz + N) * S) for x, z in p], fill=1)
        return np.array(im) > 0

    def hop(t, x, y, g, dai, rong):
        a = math.radians(g)
        return [ra_map(t, x + math.cos(a) * u - math.sin(a) * v, y + math.sin(a) * u + math.cos(a) * v)
                for u, v in ((-dai / 2, -rong / 2), (dai / 2, -rong / 2), (dai / 2, rong / 2), (-dai / 2, rong / 2))]

    def tan(i, muc=0.85):  # hình tròn của tán cây hay tảng đá rời
        k = lib.KIT[i["name"]]
        r = min(k["x1"] - k["x0"], k["y1"] - k["y0"]) / 2 * lib.CO.get(i["name"], 1) * muc
        return [(i["x"] + r * math.cos(a), i["z"] + r * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 16, endpoint=False)]

    tram = []
    for r in J["rut"]:
        cx, cz = r["x"], r["z"]
        gan = lambda ds: [i for i in ds if math.dist((i["x"], i["z"]), (cx, cz)) < 60]  # noqa: E731
        co_dinh = ve(cx, cz, [lib.full_rect(i) for i in gan(khu)])
        i0, j0 = int(cz - base.OZ) - N, int(cx - base.OX) - N
        dat = np.pad(M["flat"], 60)[i0 + 60:i0 + 60 + 2 * N, j0 + 60:j0 + 60 + 2 * N].repeat(S, 0).repeat(S, 1)
        vao = min((p for v in J["vao"] for d in v["duong"] for p in d), key=lambda p: abs(math.dist(p, (cx, cz)) - 60))
        g0 = math.degrees(math.atan2(-(vao[1] - cz), vao[0] - cx)) + 90
        chon = None
        for lech in sorted(range(-60, 61, 5), key=abs):
            t = dict(ma=r["ma"], x=cx, z=cz, quay=round(g0 + lech, 1) % 360, bo=[])
            xe = [hop(t, *k[:5]) for k in DAC]
            khac = [hop(t, -11.5, -2, 0, 9, 13), hop(t, -3, 3.5, 0, 11, 9), [ra_map(t, VONG[0] + 7 * math.cos(a), VONG[1] + 7 * math.sin(a)) for a in np.linspace(0, 6.28, 24)], hop(t, 11, -16, 7, 8, 14)]
            m = ve(cx, cz, xe + khac)
            m_xe = ve(cx, cz, [hop(t, *k[:3], k[3] + 3.4, k[4] + 1.2) for k in DAC])  # xe dài hơn khối va chạm: cản trước, cần ăng-ten
            loi = int((m & (co_dinh | ~dat)).sum()) / S ** 2
            vuong = [i for i in gan(roi) if math.dist((i["x"], i["z"]), (cx, cz)) >= DON
                     and ((ve(cx, cz, [tan(i)]) & m).sum() / S ** 2 > 2 or (i["name"] in lib.TAN and (ve(cx, cz, [tan(i, 1)]) & m_xe).any()))]  # tán thông thấp không được chạm xe
            diem = loi * 100 + len(vuong) * 8 + abs(lech) * 0.2
            if chon is None or diem < chon[0]:
                chon = (diem, loi, lech, vuong, t)
        _, loi, lech, vuong, t = chon
        t["bo"] = [[round(i["x"], 2), round(i["z"], 2)] for i in vuong]
        t["vong"] = [round(c, 2) for c in ra_map(t, *VONG)]
        tram.append(t)
        print(t["ma"], "quay", t["quay"], "lệch", lech, "| đụng đồ cố định hay ngoài mặt đất %.1f stud2" % loi, "| bỏ thêm", [i["name"] for i in vuong])
        assert loi == 0, t["ma"]

    # đi bộ được từ đường tới giữa vòng khi hai khối xe đã chắn, và quanh vòng còn trống
    con = [i for i in roi if not bi_don(tram, i["x"], i["z"])]
    cam = [n for n in range(len(roi)) if bi_don(tram, roi[n]["x"], roi[n]["z"])]
    L = dl.Luoi({**M, "cay": [i for i in M["cay"] if not bi_don(tram, i["x"], i["z"])], "da": [i for i in M["da"] if not bi_don(tram, i["x"], i["z"])]})
    s = dl.S
    chan = base.poly_mask(M["flat"].shape, [hop(t, *k[:5]) for t in tram for k in DAC]).repeat(s, 0).repeat(s, 1)
    di = L.toi & ~nd.binary_dilation(chan, iterations=2 * s)[:L.toi.shape[0], :L.toi.shape[1]]
    lab, _ = nd.label(di)
    chinh = np.bincount(lab[lab > 0]).argmax()
    for t in tram:
        a, b = int((t["vong"][1] - base.OZ) * s), int((t["vong"][0] - base.OX) * s)
        y, x = np.ogrid[-5 * s:5 * s + 1, -5 * s:5 * s + 1]
        o = (lab[a - 5 * s:a + 5 * s + 1, b - 5 * s:b + 5 * s + 1] == chinh)[x * x + y * y <= 25 * s * s]
        print(t["ma"], "vòng", t["vong"], "đi tới được %.0f%%" % (100 * o.mean()))
        assert o.mean() > 0.97, t["ma"]
    # dọn cây xong thì điểm vào vẫn khuất mọi chỗ địch
    from dat_vao_rut import thay
    G = json.load(open(os.path.join(HERE, "lop_game.json")))["noi"]
    dich = np.array([d for n in G for g in n["nhom"] for c in g["cho"] for d in c["diem"]])
    nhin = don.chan_nhin(L.flat, khu + con)
    lo = {v["ma"]: thay(nhin, (v["x"], v["z"]), dich) for v in J["vao"]}
    print("dọn", len(cam), "cây, đá rời; điểm vào bị địch thấy:", lo)
    assert not any(lo.values())
    with open(ra, "w") as f:
        f.write("[\n" + ",\n".join(json.dumps(t, ensure_ascii=False) for t in tram) + "\n]\n")


if __name__ == "__main__":
    main(*sys.argv[1:4])
