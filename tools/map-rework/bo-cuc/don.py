"""Dọn mặt bằng sau khi rải: cây không mọc trong đá, không còn túi đất kín, cắt tầm nhìn dài dọc đường, trồng thêm cây thấp.

Mọi phép ở đây chạy trên dữ liệu của nen.tong(), kết quả cố định, không đổi hình nền. Số nào cũng là số tạm.
"""
import itertools
import json
import math
import os

import numpy as np
from scipy import ndimage as nd

import base
import lib

NGUOI = 1.6  # nửa bề ngang lối đi tối thiểu: người và địch đi lọt thoải mái
TUI = 30  # túi đất từ cỡ này (stud vuông) thì phải thông ra vùng chính
XA = 300  # đường nhìn thẳng dọc đường dài hơn mức này thì phải cắt (Tuán 25/12, câu 48 B)
MAT = 4.5  # độ cao mắt
XA_NHIN = 260  # địch xa hơn thì coi như không thấy điểm vào
TRONG_CAY = ("tree_", "pine_", "bamboo")


def cao_dat(shape):
    """Độ cao mặt đất đã chốt, mỗi ô 1 stud."""
    c = np.load(os.path.join(base.HERE, "cao-chot.npz"))["cao"].astype(np.float32) / 4
    c = c.repeat(2, 0).repeat(2, 1)
    return np.pad(c, ((0, shape[0] - c.shape[0]), (0, shape[1] - c.shape[1])), mode="edge")


def o(x, z):
    return int(z - base.OZ), int(x - base.OX)


def tron(m, x, z, r, v=True):
    """Tô hình tròn vào mặt nạ 1 stud."""
    i, j = z - base.OZ, x - base.OX
    a0, a1, b0, b1 = max(0, int(i - r)), int(i + r) + 2, max(0, int(j - r)), int(j + r) + 2
    s = m[a0:a1, b0:b1]
    zz, xx = np.mgrid[a0:a0 + s.shape[0], b0:b0 + s.shape[1]] + 0.5
    s[np.hypot(zz - i, xx - j) <= r] = v


# ---------- cây, bụi trong đá
def tach_da(T, D, flat):
    """Cây và bụi có gốc nằm trong chân đá thì dịch ra ngoài, không có chỗ thì bỏ. Trả về danh sách cây mới."""
    da = [i for i in T + D if i["name"].startswith(("rock_", "cliff_"))]
    xy = np.array([(i["x"], i["z"]) for i in da])
    sat = nd.distance_transform_edt(flat)
    ra, doi, bo = [], 0, 0

    def vuong(x, z, le):
        for k in np.nonzero(np.hypot(xy[:, 0] - x, xy[:, 1] - z) < 18)[0]:
            q = da[k]
            f = lib.Frame(q["x"], q["z"], q["rot"])
            dx, dz = x - f.x, z - f.z
            lx, ly = dx * f.c - dz * f.s, -(dx * f.s + dz * f.c)
            h = lib.KIT[q["name"]]
            if h["x0"] - le < lx < h["x1"] + le and h["y0"] - le < ly < h["y1"] + le:
                return True
        return False

    for t in T:
        n = t["name"]
        bui = n.startswith("bush")
        if n.startswith(("rock_", "cliff_")):
            ra.append(t)
            continue
        i, j = o(t["x"], t["z"])
        phang = flat[i, j]
        if bui and phang and sat[i, j] < 4:  # sát chân dốc thì bụi hở hoặc chìm
            bo += 1
            continue
        if n == "log" and phang and sat[i, j] < 8:  # khúc gỗ thò ra mép dốc hay mép nước
            bo += 1
            continue
        le = 1.2 if bui else 1.6 if n != "log" else 5.0
        if not vuong(t["x"], t["z"], le):
            ra.append(t)
            continue
        for r in (3, 5, 7, 9, 11):
            for k in range(12):
                x, z = t["x"] + r * math.cos(k * math.pi / 6), t["z"] + r * math.sin(k * math.pi / 6)
                a, b = o(x, z)
                if 0 <= a < flat.shape[0] and 0 <= b < flat.shape[1] and flat[a, b] == phang and not vuong(x, z, le) and (phang or not flat[max(0, a - 4):a + 5, max(0, b - 4):b + 5].any()):
                    if all(math.dist((x, z), (q["x"], q["z"])) > 6 for q in ra[-400:]):
                        ra.append(dict(t, x=round(x, 1), z=round(z, 1)))
                        doi += 1
                        break
            else:
                continue
            break
        else:
            bo += 1
    khuc = [i for i in ra if i["name"] == "log"]  # khúc gỗ nằm dài 12 stud: cây mọc xuyên qua thì bỏ khúc gỗ
    for g in khuc:
        f = lib.Frame(g["x"], g["z"], g["rot"])
        for i in ra:
            if i["name"].startswith("tree_") and math.dist((g["x"], g["z"]), (i["x"], i["z"])) < 9:
                dx, dz = i["x"] - f.x, i["z"] - f.z
                if abs(dx * f.c - dz * f.s) < 8 and abs(dx * f.s + dz * f.c) < 2.6:
                    ra.remove(g)
                    bo += 1
                    break
    return ra, dict(cay_doi_cho=doi, cay_bo=bo)


def thong_be(T, flat):
    """Thông bé có tán chạm đất: trên dốc thì chôn bớt gốc cho mép dưới dốc không hở; dốc quá, hay mép tán chìa ra chỗ đi được,
    thì thay bằng thông tán cao."""
    cao, thay_, r = cao_dat(flat.shape), 0, 4.7
    zz, xx = np.mgrid[-5:6, -5:6]
    q = np.hypot(zz, xx) <= r
    for i in T:
        a, b = o(i["x"], i["z"])
        if i["name"] != "pine_c" or flat[a, b]:
            continue
        s = np.s_[a - 5:a + 6, b - 5:b + 6]
        if flat[s].shape != q.shape or flat[s][q].any() or cao[s][q].max() - cao[s][q].min() > 4.5:
            i["name"] = "pine_b"
            thay_ += 1
        else:
            i["y"] = -round(min(1.8, 0.7 * float(cao[a, b] - cao[s][q].min())), 2)
    return thay_


# ---------- túi đất
def thong(flat, items, S=2):
    """Bản đồ khoảng cách tới vật chặn gần nhất (stud), lưới S ô mỗi stud, có tính tán thông."""
    f = flat.repeat(S, 0).repeat(S, 1)
    occ = base.poly_mask(f.shape, [r for i in items for r in lib.rects(i)], s=S)
    zz, xx = np.mgrid[-20:21, -20:21] / S
    for i in items:
        t = lib.TAN.get(i["name"])
        if t:
            a, b = int((i["z"] - base.OZ) * S), int((i["x"] - base.OX) * S)
            if 20 <= a < f.shape[0] - 21 and 20 <= b < f.shape[1] - 21:
                occ[a - 20:a + 21, b - 20:b + 21] |= np.hypot(zz, xx) <= t[1]
    return nd.distance_transform_edt(f & ~occ) / S


def tui(d, S=2):
    """Các túi đất không thông ra vùng chính với bề ngang 2 x NGUOI: [(mặt nạ con, khung, diện tích, x, z)]."""
    L, _ = nd.label(d > NGUOI)
    n = np.bincount(L.ravel())
    n[0] = 0
    m = int(n.argmax())
    ob = nd.find_objects(L)
    ra = []
    for k in np.nonzero(n >= TUI * S * S)[0]:
        if k != m:
            c = nd.center_of_mass(L[ob[k - 1]] == k)
            ra.append((k, ob[k - 1], int(n[k] / S / S), round((c[1] + ob[k - 1][1].start) / S + base.OX), round((c[0] + ob[k - 1][0].start) / S + base.OZ)))
    return L, m, sorted(ra, key=lambda q: -q[2])


def mo_tui(flat, co_dinh, roi, vong=6):
    """Bỏ ít cây đá rời nhất để mọi túi đất thông ra ngoài. co_dinh: món không đụng tới; roi: cây, đá, cụm nấp."""
    bo = []
    for _ in range(vong):
        d = thong(flat, co_dinh + roi)
        L, m, ds = tui(d)
        if not ds:
            break
        co = False
        for k, khung, dt, x, z in ds:
            a0, a1 = max(0, khung[0].start - 44), khung[0].stop + 44
            b0, b1 = max(0, khung[1].start - 44), khung[1].stop + 44
            sub = np.s_[a0:a1, b0:b1]
            hop = (b0 / 2 + base.OX, a0 / 2 + base.OZ, b1 / 2 + base.OX, a1 / 2 + base.OZ)
            gan = [i for i in roi if hop[0] - 9 < i["x"] < hop[2] + 9 and hop[1] - 9 < i["z"] < hop[3] + 9]
            cd = [i for i in co_dinh if hop[0] - 20 < i["x"] < hop[2] + 20 and hop[1] - 20 < i["z"] < hop[3] + 20]
            f = flat.repeat(2, 0).repeat(2, 1)[sub]
            la, chinh = L[sub] == k, (L[sub] > 0) & (L[sub] != k)  # thông được sang túi bên cạnh cũng tính, vòng sau mở tiếp
            if not chinh.any():
                continue

            def mat(ds_):
                oc = np.zeros(f.shape, bool)
                q = [r for i in ds_ for r in lib.rects(i)]
                if q:
                    oc |= base.poly_mask(f.shape, q, base.OX + b0 / 2, base.OZ + a0 / 2, 2)
                zz, xx = np.mgrid[:f.shape[0], :f.shape[1]] / 2
                for i in ds_:
                    t = lib.TAN.get(i["name"])
                    if t:
                        oc |= np.hypot(xx + b0 / 2 + base.OX - i["x"], zz + a0 / 2 + base.OZ - i["z"]) <= t[1]
                return oc

            nen_ = mat(cd)
            rieng = [mat([i]) for i in gan]
            tong = nen_.astype(np.int16) + sum(q.astype(np.int16) for q in rieng) if gan else nen_.astype(np.int16)

            def noi(tru):
                t = tong - sum(rieng[q].astype(np.int16) for q in tru)
                D = nd.distance_transform_edt(np.pad(f & (t == 0), 1))[1:-1, 1:-1] / 2 > NGUOI
                l2, _ = nd.label(D)
                a, b = np.unique(l2[la & D]), np.unique(l2[chinh & D])
                return len(np.intersect1d(a[a > 0], b[b > 0])) > 0

            cx, cz = x, z
            thu = sorted(range(len(gan)), key=lambda q: math.dist((gan[q]["x"], gan[q]["z"]), (cx, cz)))
            ung = [q for q in thu if (nd.binary_dilation(la, iterations=9) & rieng[q]).any()]
            chon = next(((q,) for q in ung if noi((q,))), None)
            if chon is None:
                chon = next(((q, r) for n, q in enumerate(ung) for r in ung[:n] if noi((q, r))), None)
            if chon is None and ung and noi(tuple(ung)):  # bỏ dần từ cả vòng
                giu = list(ung)
                for q in list(ung):
                    con = [r for r in giu if r != q]
                    if con and noi(tuple(con)):
                        giu = con
                chon = tuple(giu)
            if chon:
                for q in chon:
                    if gan[q] in roi:
                        roi.remove(gan[q])
                        bo.append((gan[q]["name"], gan[q]["x"], gan[q]["z"]))
                        co = True
        if not co:
            break
    _, _, con = tui(thong(flat, co_dinh + roi))
    return bo, [(q[2], q[3], q[4]) for q in con]


# ---------- tầm nhìn dọc đường
def chan_nhin(flat, items):
    """Mặt nạ 1 stud của mọi thứ chắn đường nhìn ngang tầm mắt."""
    m = cao_dat(flat.shape) > MAT + 0.5
    ps = []
    for i in items:
        n, y = i["name"], i["y"]
        if n in lib.TAN:
            tron(m, i["x"], i["z"], lib.TAN[n][1] - 1)
        elif y < 3 and y + lib.KIT[n]["h"] * lib.CO.get(n, 1) >= MAT + 0.4 and (lib.rects(i) or n in ("awning",)):
            ps += lib.rects(i)
    return m | base.poly_mask(flat.shape, ps)


def tia(B, chan, buoc=20, goc=72):
    """Đường nhìn thẳng từ mặt đường; bỏ đường nhìn qua mặt nước. Trả về mảng (x, z, góc, dài)."""
    from nen import road_points
    ra = []
    t = np.arange(3, 640, 1.5)
    nuoc = B["water"]
    for x, z, *_ in road_points(B, buoc):
        for k in range(goc):
            a = 2 * math.pi * k / goc
            p, q = (z - base.OZ + t * math.sin(a)).astype(int), (x - base.OX + t * math.cos(a)).astype(int)
            ok = (p >= 0) & (q >= 0) & (p < chan.shape[0]) & (q < chan.shape[1])
            h = np.ones(len(t), bool)
            h[ok] = chan[p[ok], q[ok]]
            n = int(h.argmax()) if h.any() else len(t) - 1
            L = float(t[n])
            if L > XA:
                w = nuoc[p[:n], q[:n]].sum() * 1.5
                if w > 25:
                    continue
            ra.append((x, z, a, L))
    return np.array(ra)


NGOAI = [("rock_c", 7.0), ("hay_stack", 6.0)]  # món chắn đặt ngoài lề: (tên, cách mép đường)
TREN = ["van", "log_pile", "hay_stack", "log_pile"]  # món chắn đặt lấn nửa mặt đường, chừa làn bên kia


def _da_giac(it, bot=1):
    if it["name"] in lib.TAN:
        r = lib.TAN[it["name"]][1] - bot
        return [(it["x"] + r * math.cos(k * math.pi / 4), it["z"] + r * math.sin(k * math.pi / 4)) for k in range(8)]
    return lib.full_rect(it)


def cat_nhin(B, flat, co_dinh, cam, toi_da=115):
    """Đặt thêm vật chắn dọc đường tới khi không còn đường nhìn thẳng nào trên mặt đất dài quá XA.

    cam: mặt nạ nơi không được đặt (khu, trại, quanh điểm vào và điểm rút). Trả về các món thêm và số đường nhìn dài trước, sau.
    """
    from nen import road_points
    occ = base.poly_mask(flat.shape, [r for i in co_dinh for r in lib.rects(i)])
    for i in co_dinh:
        if i["name"] in lib.TAN:
            tron(occ, i["x"], i["z"], lib.TAN[i["name"]][1])
    chan = chan_nhin(flat, co_dinh)
    duong = B["road"] > 0
    cau = np.zeros(flat.shape, bool)
    for c in B["frame"]["cau"]:
        a, b = o(c["x"], c["z"])
        cau[a - 24:a + 24, int(b - c["dai"] / 2 - 12):int(b + c["dai"] / 2 + 12)] = True
    ung = []
    for n, (x, z, ux, uz, w, _) in enumerate(road_points(B, 7)):
        for s in (-1, 1):
            nx, nz = -uz * s, ux * s
            doc = math.degrees(math.atan2(-uz, ux))
            for t, le in NGOAI:
                for them in (0, 9):
                    ung.append((dict(name=t, x=round(x + nx * (w / 2 + le + them), 1), z=round(z + nz * (w / 2 + le + them), 1), rot=round((doc + 90 * (t != "hay_stack") + n * 37 % 40) % 360), y=0.0, zone="N"), None))
            t = TREN[n % len(TREN)]
            ung.append((dict(name=t, x=round(x + nx * (w / 2 - 1.6), 1), z=round(z + nz * (w / 2 - 1.6), 1), rot=round((doc + s * 28) % 360), y=0.0, zone="N"), (x, z, nx, nz, w)))
    them, dau = [], None
    for vong in range(12):
        r = tia(B, chan)
        dai = r[r[:, 3] > XA]
        if dau is None:
            dau = len(dai)
        if not len(dai) or len(them) >= toi_da:
            break
        x, z, a, L = dai.T
        c, s = np.cos(a), np.sin(a)
        song = np.ones(len(dai), bool)
        phu, hop_le, con = [], [], []
        vat = nd.distance_transform_edt(flat & ~occ)
        for it, lan in ung:  # chỗ đã hỏng thì vòng sau không xét lại
            p = np.array(_da_giac(it, 0))
            i, j = (p[:, 1] - base.OZ).astype(int), (p[:, 0] - base.OX).astype(int)
            if (i < 1).any() or (j < 1).any() or (i >= flat.shape[0] - 1).any() or (j >= flat.shape[1] - 1).any():
                continue
            a0, a1, b0, b1 = i.min(), i.max() + 1, j.min(), j.max() + 1
            m = base.poly_mask((a1 - a0, b1 - b0), [p.tolist()], base.OX + b0, base.OZ + a0)
            v = np.s_[a0:a1, b0:b1]
            if (vat[v][m] < 3.6).any() or cam[v][m].any() or cau[v][m].any():
                continue
            if lan is None:
                if duong[v][m].any():
                    continue
            else:  # làn bên kia phải trống ít nhất 6
                xx, zz, nx, nz, w = lan
                trong_ = min(float(((p - (xx, zz)) @ (nx, nz)).min()), 0.0)
                if not all(vat[o(xx + nx * (trong_ - q), zz + nz * (trong_ - q))] > 0.9 for q in np.arange(1, 7.6, 1)):
                    continue
            con.append((it, lan))
            q1 = np.outer(p[:, 0], -s) + np.outer(p[:, 1], c) - (x * -s + z * c)
            d = (it["x"] - x) * c + (it["z"] - z) * s
            ct = (q1.min(0) < 0) & (q1.max(0) > 0) & (d > 8) & (d < L - 8)
            if ct.any():
                phu.append(ct)
                hop_le.append(it)
        ung = con
        if not phu:
            break
        phu = np.array(phu)
        chon = []
        while song.any() and len(chon) < 14 and len(them) + len(chon) < toi_da:
            k = phu[:, song].sum(1)
            for q, it in enumerate(hop_le):  # các món mới cách nhau
                if k[q] and any(math.dist((it["x"], it["z"]), (u["x"], u["z"])) < (26 if u["name"] != it["name"] or vong > 3 else 260 if it["name"] == "van" else 90) for u in them + chon):
                    k[q] = 0
            q = int(k.argmax())
            if k[q] < 1:
                break
            chon.append(hop_le[q])
            song &= ~phu[q]
        if not chon:
            break
        them += chon
        occ |= base.poly_mask(flat.shape, [_da_giac(i, 0) for i in chon])
        chan |= chan_nhin(flat, chon)
    r = tia(B, chan)
    dai = r[r[:, 3] > XA]
    return them, dict(truoc=dau, sau=len(dai), them=len(them), dai_nhat=float(r[:, 3].max())), dai


def thay(chan, a, b):
    """Số chỗ địch b nhìn thấy điểm a trong XA_NHIN."""
    n = 0
    for x, z in b:
        L = math.dist(a, (x, z))
        if L < XA_NHIN:
            t = np.linspace(0.02, 0.98, int(L))
            p, q = (a[1] + (z - a[1]) * t - base.OZ).astype(int), (a[0] + (x - a[0]) * t - base.OX).astype(int)
            n += not chan[p, q].any()
    return n


def che_vao(flat, vat, vao, rut, duong):
    """Điểm vào đã duyệt phải khuất mọi chỗ địch đứng của POI, trại, ổ (lop_game.json): đặt thêm tảng đá giữa đường nhìn, tránh mặt đường."""
    with open(os.path.join(base.HERE, "..", "lop-game", "lop_game.json")) as f:
        noi = json.load(f)["noi"]
    dich = [d for n in noi if n["loai"] not in ("duong", "rung") for g in n["nhom"] for c in g["cho"] for d in c["diem"]]
    vat = [i for i in vat if all(math.dist((i["x"], i["z"]), (r["x"], r["z"])) > 30 for r in rut)]  # trạm rút còn dọn bớt cây quanh nó
    them, chan = [], chan_nhin(flat, vat)
    trong = nd.distance_transform_edt(flat & ~base.poly_mask(flat.shape, [r for i in vat for r in lib.rects(i)]))
    for v in vao:
        for x, z, *_ in dich:
            dx, dz = x - v["x"], z - v["z"]
            L = math.hypot(dx, dz)
            if not thay(chan, (v["x"], v["z"]), [(x, z)]):
                continue
            for ten, d in itertools.product(("rock_c", "hay_stack"), sorted(np.arange(16, L - 20, 2), key=lambda q: abs(q - 30))):
                it = dict(name=ten, x=round(v["x"] + dx * d / L, 1), z=round(v["z"] + dz * d / L, 1), rot=round(math.degrees(math.atan2(-dz, dx)) + 90) % 360, y=0.0, zone="R")
                m = base.poly_mask(flat.shape, [lib.full_rect(it)])
                if (trong[m] > 2 * NGUOI).all() and not (duong[m] > 0).any():
                    them.append(it)
                    chan |= chan_nhin(flat, [it])
                    trong = np.minimum(trong, nd.distance_transform_edt(~m))
                    break
    return them


# ---------- đường biên không có dốc che
def vien_tran(flat, nuoc, items, rng):
    """Chỗ tường biên đứng trước bãi phẳng: rải đá, bụi sát phía ngoài để người chơi thấy là hết đường."""
    cao = cao_dat(flat.shape)
    d = nd.distance_transform_edt(~flat)
    phang = ~flat & ~nd.binary_dilation(nuoc, iterations=5) & (d <= 9) & (cao < 1.2)
    tran = ~flat & ~nuoc & (d > 3) & (d <= 4.6) & (nd.uniform_filter(phang.astype(np.float32), 7) > 0.75)
    che = np.zeros(flat.shape, bool)
    for i in items:
        if lib.rects(i) or i["name"].startswith("bush"):
            tron(che, i["x"], i["z"], 6)
    ra = []
    for i, j in np.argwhere(tran & ~che)[rng.permutation(int((tran & ~che).sum()))]:
        x, z = float(j + base.OX), float(i + base.OZ)
        if all(math.dist((x, z), (q["x"], q["z"])) > 7.5 for q in ra):
            ra.append(dict(name=("rock_a", "rock_flat", "bush_b", "rock_a", "rock_b")[len(ra) % 5], x=x, z=z, rot=int(rng.integers(0, 360)), y=0.0, zone="R"))
    return ra


# ---------- cây thấp không va chạm
def phu(flat, nuoc, items, trong, rng, duong):
    """Dương xỉ quanh gốc cây, luống cây trồng ở mép ruộng, lá súng trên mặt nước gần bờ. Không món nào chặn người."""
    from nen import poisson
    ra = []
    goc = [i for i in items if i["name"].startswith(("tree_", "pine_", "rock_"))]
    rng.shuffle(goc)
    vat = nd.distance_transform_edt(~base.poly_mask(flat.shape, [r for i in items for r in lib.rects(i)]))
    dd = nd.distance_transform_edt(duong == 0)
    m = lambda n, x, z, r, y: ra.append(dict(name=n, x=round(float(x), 1), z=round(float(z), 1), rot=int(r) % 360, y=y, zone="PHU"))  # noqa: E731
    for g in goc:
        if len(ra) >= 120:
            break
        a = rng.uniform(0, 2 * math.pi)
        x, z = g["x"] + 5.5 * math.cos(a), g["z"] + 5.5 * math.sin(a)
        i, j = o(x, z)
        if 3 <= i < flat.shape[0] - 3 and 3 <= j < flat.shape[1] - 3 and flat[i - 3:i + 4, j - 3:j + 4].all() and vat[i, j] > 3.4 and dd[i, j] > 4 and not trong[i, j]:
            m("fern", x, z, rng.integers(0, 360), 0.0)
    ruong = base.poly_mask(flat.shape, [lib.full_rect(i) for i in items if i["name"] == "field_rows"])
    for r in items:
        if r["name"] == "field_rows":
            f = lib.Frame(r["x"], r["z"], r["rot"])
            for u in (-6.3, 6.3):
                for v in (-14.2, 14.2):  # một luống ở mép ruộng, chỗ còn trống
                    x, z = f.pt(u, v)
                    i, j = o(x, z)
                    q = base.poly_mask((17, 17), [lib.full_rect(dict(name="crop", x=x, z=z, rot=r["rot"]))], base.OX + j - 8, base.OZ + i - 8)
                    v = np.s_[i - 8:i + 9, j - 8:j + 9]
                    if flat[v][q].all() and (vat[v][q] > 1).all() and (dd[v][q] > 2).all() and not ruong[v][q].any():
                        m("crop", x, z, r["rot"], 0.0)
    bo = nuoc & (nd.distance_transform_edt(nuoc) > 5) & (nd.distance_transform_edt(nuoc) < 26)
    for i in items:  # thuyền, phao, bến
        if i["y"] < 0 or i["name"].startswith("dock"):
            tron(bo, i["x"], i["z"], 14, False)
    for i, j in poisson(rng, bo, 42)[:40]:
        m("lily", j + base.OX, i + base.OZ, rng.integers(0, 360), -0.64)  # lá nằm ngay trên mặt nước (-0,7)
    return ra


def don(M, polys):
    """Làm lần lượt mọi phép ở trên trên dữ liệu của nen.tong(). Trả về số liệu để in ra."""
    B, flat = M["B"], M["flat"]
    rng = np.random.default_rng(20261226)
    co = [i for p in M["P"] + M["C"] for i in p.items] + [i for v in M["V"] for i in v["mon"]]
    T, so = tach_da(M["cay"], M["da"], flat)
    so["thong_be_thay"] = thong_be(T, flat)
    roi = T + M["da"]
    bo, _ = mo_tui(flat, co, roi)
    vien = vien_tran(flat, B["water"], co + roi, rng)
    trong = nd.binary_dilation(base.poly_mask(flat.shape, polys), iterations=3)
    cam = trong | nd.binary_dilation(M["mon"], iterations=4)
    with open(os.path.join(base.HERE, "..", "lop-game", "vao_rut.json")) as f:  # điểm vào, điểm rút Tuán đã duyệt (câu 57)
        vr = json.load(f)
    for v in vr["vao"]:
        tron(cam, v["x"], v["z"], 18)
    for v in vr["rut"]:  # cả đoàn xe đứng quanh vòng rút
        tron(cam, v["x"], v["z"], 30)
    chan, sn, dai = cat_nhin(B, flat, co + roi + vien, cam)
    che = che_vao(flat, co + roi + vien + chan, vr["vao"], vr["rut"], B["road"])
    roi += che
    het = roi + vien
    bo += mo_tui(flat, co + chan, het)[0]  # đá rải thêm có thể lại bịt một góc
    roi, vien = [i for i in roi if i in het], [i for i in vien if i in het]
    for q in tui(thong(flat, co + roi + vien + chan))[2]:  # góc nhỏ do chính mép đồi thắt lại: lấp bằng một tảng đá
        if q[2] < 60:
            roi = [i for i in roi if math.dist((i["x"], i["z"]), q[3:5]) > 7] + [dict(name="rock_c", x=float(q[3]), z=float(q[4]), rot=0, y=0.0, zone="R")]
    _, _, con = tui(thong(flat, co + roi + vien + chan))
    la_da = lambda i: i["name"].startswith(("rock_", "cliff_"))  # noqa: E731
    M["cay"] = [i for i in roi + vien if not la_da(i)] + [i for i in chan if i["name"].startswith("pine")]
    M["da"] = [i for i in roi + vien if la_da(i)]
    M["V"] += [dict(ma="N%d" % n, x=round(i["x"]), z=round(i["z"]), duong="", cau=False, mon=[i]) for n, i in enumerate([i for i in chan if not i["name"].startswith("pine")], 1)]
    M["phu"] = phu(flat, B["water"], co + M["cay"] + M["da"] + chan, base.poly_mask(flat.shape, [r for p in M["P"] for i in p.items for r in lib.rects(i)]), rng, B["road"])
    return dict(so, che_vao=len(che), mo_tui=len(bo), tui_con=[(q[2], q[3], q[4]) for q in con], vien=len(vien), nhin=sn, nhin_con=dai[:, :4].round(1).tolist(), phu=len(M["phu"]))
