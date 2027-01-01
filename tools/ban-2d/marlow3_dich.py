"""Hồ Marlow 3, lớp địch ngoài khu: đặt lại 8 trại lính, 7 hang quái, 10 nhóm quái rừng, 8 toán trên đường.

Gọi từ tao_marlow3.py. Số lượng chỗ, số lính, số hòm và cấp hòm giữ nguyên (Tuán chốt câu 51 đến 56); chỉ đổi vị trí.
Luật và lý do của từng số: docs/design/map-moi/ban-2d/ho-marlow-3.md. Mọi số là đề xuất (TẠM).
"""
import math

import numpy as np
import shapely
from scipy import ndimage as ndi
from scipy.optimize import linear_sum_assignment
from shapely.affinity import rotate, translate
from shapely.geometry import Point, Polygon
from shapely.ops import unary_union

S = 4  # ô lưới chọn chỗ, stud
HUONG = ["đông", "đông nam", "nam", "tây nam", "tây", "tây bắc", "bắc", "đông bắc"]  # +x là đông, +z là nam


class Luoi:
    def __init__(self, B):
        P = B.P
        self.x0, self.z0, x1, z1 = P["khung"]
        xs, zs = np.arange(self.x0 + S / 2, x1, S), np.arange(self.z0 + S / 2, z1, S)
        self.X, self.Z = np.meshgrid(xs, zs)
        m = lambda g: shapely.contains_xy(g, self.X, self.Z)
        self.doi, self.nuoc, self.duong = m(B.doi), m(B.nuoc), m(B.duong)
        self.poi = m(unary_union([B.khu[i] for i, c in enumerate(P["cum"]) if c["loai"] == "khu"]))
        self.d_doi, self.i_doi = ndi.distance_transform_edt(~self.doi, return_indices=True)
        self.d_duong, self.i_duong = ndi.distance_transform_edt(~self.duong, return_indices=True)
        self.d_doi, self.d_duong = self.d_doi * S, self.d_duong * S
        self.d_nuoc = ndi.distance_transform_edt(~self.nuoc) * S
        self.d_poi = ndi.distance_transform_edt(~self.poi) * S
        xa = lambda ds: np.min([np.hypot(self.X - d["x"], self.Z - d["z"]) for d in ds], axis=0)
        self.d_vao = xa([d for d in P["diem"] if d["loai"] == "vao"])
        self.d_rut = xa([d for d in P["diem"] if d["loai"] == "rut"])
        self.d_bien = np.minimum.reduce([self.X - self.x0, x1 - self.X, self.Z - self.z0, z1 - self.Z])
        self.thap = ~self.doi & ~self.nuoc

    def o(self, x, z):
        return int((z - self.z0) // S), int((x - self.x0) // S)

    def huong(self, idx, j, i):  # hướng (độ) từ ô (j, i) tới ô gần nhất của một lớp
        return math.degrees(math.atan2(idx[0][j, i] - j, idx[1][j, i] - i))


def lech(a, b):
    return abs((a - b + 180) % 360 - 180)


def chon(B, G, L):
    """Chọn 33 chỗ: mỗi lượt lấy ô có khoảng cách nhỏ nhất tới mọi thứ khác (chỗ địch đã chọn, điểm vào, điểm rút, khu) lớn nhất."""
    P = B.P
    nen = G.thap & (G.d_vao >= L["vao_dich"]) & (G.d_rut >= L["rut_dich"])
    lo, hi = L["dich_duong"]
    trai = nen & (G.d_poi >= L["dich_khu"]) & (G.d_doi >= 34) & (G.d_nuoc >= 34) & (G.d_duong >= lo) & (G.d_duong <= hi) & (G.d_bien >= 45)
    hang = nen & (G.d_poi >= L["dich_khu"]) & (G.d_doi >= 28) & (G.d_doi <= 34) & (G.d_nuoc >= 34) & (G.d_duong >= lo) & (G.d_duong <= hi) & (G.d_bien >= 45)
    quai = nen & (G.d_poi >= L["quai_khu"]) & (G.d_duong >= L["quai_duong"]) & (G.d_doi >= 16) & (G.d_nuoc >= 16) & (G.d_bien >= 24)
    ung = {}
    ung["trai"] = [(G.X[j, i], G.Z[j, i], dict(goc=G.huong(G.i_duong, j, i))) for j, i in zip(*np.nonzero(trai))]
    ung["hang"] = []
    for j, i in zip(*np.nonzero(hang)):
        a, b = G.huong(G.i_doi, j, i), G.huong(G.i_duong, j, i)
        if lech(a, b) >= 110:  # miệng hang quay lưng vào đồi, đường ở phía trước
            ung["hang"].append((G.X[j, i], G.Z[j, i], dict(goc=a)))
    ung["quai"] = [(G.X[j, i], G.Z[j, i], {}) for j, i in zip(*np.nonzero(quai))]
    # toán trên đường: đứng ở một chốt chắn so le có sẵn (vật chắn là chỗ nấp của cả hai bên), xa cầu
    ung["toan"] = []
    co_san = [(k, s, a, b) for k, s, a, b in B.cho_so_le]
    for k, t in enumerate(B.tim):  # mọi điểm dọc đường, cách nhau 12 stud; chỗ nào đã có chốt chắn so le thì dùng luôn chốt đó
        for s in np.arange(30, t.length - 30, 12):
            gan = min(co_san, key=lambda q: abs(q[1] - s) if q[0] == k else 1e9, default=None)
            cap = None
            if gan and gan[0] == k and abs(gan[1] - s) < 6:
                s, cap = gan[1], (gan[2], gan[3])
            elif gan and gan[0] == k and abs(gan[1] - s) < 45:  # sát một chốt khác: hai chốt chồng nhau sẽ bịt đường
                continue
            g = t.interpolate(s)
            j, i = G.o(g.x, g.y)
            if not (G.d_vao[j, i] >= L["vao_dich"] and G.d_rut[j, i] >= L["rut_dich"] and G.d_poi[j, i] >= L["dich_khu"]):
                continue
            if any(math.hypot(g.x - c["x"], g.y - c["z"]) < c["dai"] / 2 + L["toan_cau"] for c in P["cau"]):
                continue
            if sum(q.distance(g) < 25 for q in B.tim) > 1:  # không đứng ngay ngã ba: ngã ba là chỗ người chơi chọn hướng
                continue
            ung["toan"].append((g.x, g.y, dict(k=k, s=float(s), cap=cap)))
    can = dict(trai=8, hang=7, quai=10, toan=8)
    A = {t: np.array([[u[0], u[1]] for u in ung[t]]) for t in ung}
    nen_diem = {}
    for t in ung:  # điểm nền của từng ô: xa điểm vào, điểm rút và khu
        jj = ((A[t][:, 1] - G.z0) // S).astype(int)
        ii = ((A[t][:, 0] - G.x0) // S).astype(int)
        nen_diem[t] = np.minimum.reduce([G.d_vao[jj, ii], G.d_rut[jj, ii], G.d_poi[jj, ii] * 1.5, np.full(len(jj), 600.0)])
    da = []  # (loại, chỉ số ô)

    def diem(t, bo=None):
        f = nen_diem[t].copy()
        for n, (t2, q) in enumerate(da):
            if n != bo:
                f = np.minimum(f, np.hypot(A[t][:, 0] - A[t2][q, 0], A[t][:, 1] - A[t2][q, 1]))
        return f

    for t in ("hang", "trai", "toan", "quai"):  # loại ít chỗ đặt được chọn trước
        for _ in range(can[t]):
            da.append((t, int(np.argmax(diem(t)))))
    # nới bằng tôi luyện mô phỏng: điểm của một chỗ = khoảng cách nhỏ nhất tới mọi thứ khác (tối đa 300); tối đa tổng điểm cộng 40 lần điểm thấp nhất
    rng = np.random.default_rng(7)
    loai = [t for t, _ in da]
    vt = [q for _, q in da]

    # hai chỗ cùng loại tính như gần gấp đôi: trại rải đều với trại, hang với hang, để vùng nào cũng có cả lính lẫn quái
    cung = np.array([[L["cung_loai"] if a == b else 1.0 for b in loai] for a in loai])

    def tinh(vt):
        xy = np.array([A[t][q] for t, q in zip(loai, vt)])
        d = np.hypot(xy[:, None, 0] - xy[None, :, 0], xy[:, None, 1] - xy[None, :, 1])
        np.fill_diagonal(d, 1e9)
        nen = np.array([nen_diem[t][q] for t, q in zip(loai, vt)])
        that = np.minimum(d.min(axis=1), nen)  # khoảng cách thật
        rai = np.minimum(np.minimum((d * cung).min(axis=1), nen), 300)  # khoảng cách dùng để rải đều
        return rai.sum() + 40 * that.min(), that.min()

    tot, _ = tinh(vt)
    nhat, nhat_vt = tot, list(vt)
    N = 150000
    for buoc in range(N):
        n = int(rng.integers(len(vt)))
        t = loai[n]
        if rng.random() < 0.5:  # bước gần: ô trong 60 stud
            gan = np.nonzero(np.hypot(A[t][:, 0] - A[t][vt[n], 0], A[t][:, 1] - A[t][vt[n], 1]) < 60)[0]
            k = int(rng.choice(gan))
        else:
            k = int(rng.integers(len(A[t])))
        cu, vt[n] = vt[n], k
        moi, _ = tinh(vt)
        nhiet = 30 * (1 - buoc / N) + 0.5
        if moi >= tot or rng.random() < math.exp((moi - tot) / nhiet):
            tot = moi
            if tot > nhat:
                nhat, nhat_vt = tot, list(vt)
        else:
            vt[n] = cu
    da = list(zip(loai, nhat_vt))
    cach = [min(math.hypot(A[t][q][0] - A[t2][q2][0], A[t][q][1] - A[t2][q2][1]) for m, (t2, q2) in enumerate(da) if m != n) for n, (t, q) in enumerate(da)]
    print("chỗ địch: số ô ứng viên", {t: len(ung[t]) for t in ung}, "| hai chỗ gần nhau nhất %.0f stud" % min(cach))
    return {t: [ung[t][q] for t2, q in da if t2 == t] for t in ung}


def xoay(p, tam, moi, a):
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    x, z = p[0] - tam[0], p[1] - tam[1]
    return [round(moi[0] + x * c - z * s, 2), round(moi[1] + x * s + z * c, 2)]


def ten_moi(P, loai, x, z, da_co):
    khu = min((d for d in P["diem"] if d["loai"] == "khu"), key=lambda d: math.hypot(d["x"] - x, d["z"] - z))
    h = HUONG[int(((math.degrees(math.atan2(z - khu["z"], x - khu["x"])) + 22.5) % 360) // 45)]
    ten = "%s phía %s %s" % (loai, h, khu["ten"])
    n, goc = 2, ten
    while ten in da_co:
        ten, n = "%s %d" % (goc, n), n + 1
    da_co.add(ten)
    return ten


def dat_lai(B, L):
    """Chạy sau bước dọn sân và ven đường, trước bước rừng và đá."""
    P = B.P
    G = Luoi(B)
    cho = chon(B, G, L)
    ci = {c["ma"]: i for i, c in enumerate(P["cum"])}
    D = {d["ma"]: d for d in P["diem"]}
    nhom = dict(trai=[d for d in P["diem"] if d["loai"] == "trai"], hang=[d for d in P["diem"] if d["loai"] == "hang"],
                quai=[d for d in P["diem"] if d["ma"][0] == "Q"], toan=[d for d in P["diem"] if d["ma"][0] == "D"])
    ten_co, doi_cho, cu = set(), [], []
    for t in ("trai", "hang", "quai", "toan"):
        ds, moi = nhom[t], cho[t]
        gia = np.array([[math.hypot(d["x"] - m[0], d["z"] - m[1]) for m in moi] for d in ds])
        hang_, cot = linear_sum_assignment(gia)  # chỗ nào gần chỗ cũ thì giữ mã cũ
        for r, c in zip(hang_, cot):
            d, (nx, nz, them) = ds[r], moi[c]
            k = ci[d["ma"]]
            mon = [i for i, m in enumerate(B.mon) if m[5] == k]
            tam = (d["x"], d["z"])
            a = 0.0
            if t == "trai":  # vòng vật chắn của trại quay ra đường
                chan = [B.mon[i] for i in mon if B.mon[i][0] in ("log_pile", "stone_block", "hay_stack", "car_wreck", "van")]
                a = them["goc"] - math.degrees(math.atan2(sum(m[2] for m in chan) / len(chan) - tam[1], sum(m[1] for m in chan) / len(chan) - tam[0]))
            elif t == "hang":  # miệng hang quay lưng vào đồi
                mieng = next(B.mon[i] for i in mon if B.mon[i][0] == "den_mouth")
                a = them["goc"] - math.degrees(math.atan2(mieng[2] - tam[1], mieng[1] - tam[0]))
            elif t == "toan":  # đứng ở lề, cạnh chốt chắn
                tim, r = B.tim[them["k"]], P["duong"][them["k"]]["rong"] / 2
                g, g2 = tim.interpolate(them["s"]), tim.interpolate(them["s"] + 1)
                tx, tz = g2.x - g.x, g2.y - g.y
                n = math.hypot(tx, tz) or 1
                for dau in (1, -1):
                    nx, nz = g.x - tz / n * dau * (r + 5), g.y + tx / n * dau * (r + 5)
                    j, i = G.o(nx, nz)
                    if G.thap[j, i] and G.d_doi[j, i] > 4 and G.d_nuoc[j, i] > 4:
                        break
                if not them["cap"]:  # chưa có chốt chắn: dựng một cặp bao cát so le
                    them["cap"] = B.so_le(B, them["k"], them["s"], [], ci["V"], "sandbags")
                    B.ly_do["ven đường: thêm món cho cặp vật chắn so le (thêm)"] -= 2
                    B.ly_do["địch: chốt bao cát so le cho toán trên đường (thêm)"] += 2
                for i in them["cap"]:  # chốt chắn của toán luôn được giữ
                    if not B.song[i]:
                        B.song[i], B.phuc[i] = True, 0
                        B.ly_do[B.vi[i]] -= 1
                        B.ly_do["ven đường: chốt chắn so le có toán lính đứng (giữ)"] += 1
            moi_tam = (round(float(nx), 2), round(float(nz), 2))
            for i in mon:
                m = B.mon[i]
                x, z = xoay((m[1], m[2]), tam, moi_tam, a)
                B.dat(i, x, z, m[3] + a if B.q(m)["nhom"] not in ("linh", "quai") else 0)
            c = P["cum"][k]
            if c.get("vung"):
                c["vung"] = [[v for p in zip(q[0::2], q[1::2]) for v in xoay(p, tam, moi_tam, a)] for q in c["vung"]]
                B.khu[k] = unary_union([Polygon(list(zip(q[0::2], q[1::2]))) for q in c["vung"]])
            cu.append((t, tam, moi_tam))
            ten_cu = d["ten"]
            if t in ("trai", "hang"):
                d["ten"] = c["ten"] = ten_moi(P, "Trại" if t == "trai" else "Hang", moi_tam[0], moi_tam[1], ten_co)
                for mo in P["moc"]:
                    if mo["ten"] == ten_cu and not mo["chinh"]:
                        mo["ten"] = d["ten"]
                        mo["x"], mo["z"] = xoay((mo["x"], mo["z"]), tam, moi_tam, a)
                for tu in P["tuan"]:
                    if tu["ten"].startswith(d["ma"] + " "):
                        tu["diem"] = [xoay(p, tam, moi_tam, a) for p in tu["diem"]]
            d["hom"] = [xoay(h, tam, moi_tam, a) + [h[2]] for h in d["hom"]]
            d["linh"] = [xoay(h, tam, moi_tam, a) for h in d["linh"]]
            d["x"], d["z"] = moi_tam
            doi_cho.append((d["ma"], round(math.hypot(moi_tam[0] - tam[0], moi_tam[1] - tam[1]))))
            B.ly_do["địch: %s đặt lại theo luật khoảng cách (dời)" % dict(trai="trại lính", hang="hang quái", quai="nhóm quái rừng", toan="toán trên đường")[t]] += 1
    # dọn chỗ cho trại và hang mới: món của cụm khác nằm đè lên thì bỏ; món của trại, hang rơi vào đường hay nước thì bỏ
    cua_dich = {i for i, m in enumerate(B.mon) if P["cum"][m[5]]["loai"] in ("trai", "hang", "toan")}
    vung = unary_union([B.khu[ci[d["ma"]]] for d in nhom["trai"] + nhom["hang"]])
    de = unary_union([B.hinh[i] for i in cua_dich if B.q(B.mon[i])["chan"]]).buffer(1.5)
    for i, m in enumerate(B.mon):
        if i in cua_dich or B.q(m).get("lop") or B.q(m)["nhom"] not in ("do", "da", "cay"):
            continue
        if B.hinh[i].intersects(de) or vung.contains(Point(m[1], m[2])):
            if B.song[i]:
                B.bo(i, "địch: dọn chỗ cho trại hoặc hang mới")
            else:
                B.phuc[i] = 0
    le = B.duong.buffer(2)
    for i in cua_dich:
        m = B.mon[i]
        if not B.song[i] or B.q(m)["nhom"] not in ("do", "da", "cay") or P["cum"][m[5]]["loai"] == "toan":
            continue
        d = D[P["cum"][m[5]]["ma"]]
        if B.hinh[i].intersects(le) or B.hinh[i].intersects(B.nuoc):
            B.bo(i, "địch: món của trại hoặc hang rơi vào đường hay nước")
        elif math.hypot(m[1] - d["x"], m[2] - d["z"]) > 30 and B.hinh[i].distance(B.doi) < 8:
            B.bo(i, "địch: vật chắn vòng ngoài của trại, hang sát mép đồi, bịt lối sau lưng")
    # chỗ trại, hang cũ: trồng một lùm ba cây để không thành bãi trống
    cay = [i for i, m in enumerate(B.mon) if B.q(m)["nhom"] == "cay" and P["cum"][m[5]]["loai"] == "rung"]
    for t, tam, moi_tam in cu:
        if t not in ("trai", "hang") or any(math.hypot(tam[0] - n[0], tam[1] - n[1]) < 70 for _, _, n in cu):
            continue
        gan = min(cay, key=lambda i: math.hypot(B.mon[i][1] - tam[0], B.mon[i][2] - tam[1]))
        for n, (mau, r, g) in enumerate((("pine_a", 0, 0), ("pine_b", 15, 100), ("pine_c", 12, 230))):
            x, z = tam[0] + r * math.cos(math.radians(g)), tam[1] + r * math.sin(math.radians(g))
            B.them(mau if mau in B.M else B.mon[gan][0], x, z, (n * 127) % 360, B.mon[gan][5], "địch: lùm cây thay chỗ trại, hang cũ (thêm)")
    B.doi_cho = doi_cho
    return G


def cho_dung(B):
    """Sau khi mọi vật đã yên: lính, quái và hòm của các chỗ địch ngoài khu không đứng trong vật chắn, trên đồi hay dưới nước."""
    from shapely import STRtree
    P = B.P
    chan = [i for i, m in enumerate(B.mon) if B.song[i] and B.q(m)["chan"] and B.q(m)["nhom"] in ("do", "da", "cay", "hom")]
    cay = STRtree([B.hinh[i] for i in chan])
    cam = unary_union([B.doi, B.nuoc]).buffer(1.5)

    def trong(h, bo):
        return not cam.intersects(h) and all(chan[j] == bo or B.hinh[chan[j]].distance(h) >= 0.3 for j in cay.query(h.buffer(0.3)))

    n = 0
    for i, m in enumerate(B.mon):
        if not B.song[i] or B.q(m)["nhom"] not in ("linh", "quai", "hom") or P["cum"][m[5]]["loai"] not in ("trai", "hang", "toan"):
            continue
        hinh = (lambda x, z: Point(x, z).buffer(1.3)) if B.q(m)["nhom"] != "hom" else (lambda x, z: translate(B.hinh[i], x - m[1], z - m[2]))
        if trong(hinh(m[1], m[2]), i):
            continue
        for r in np.arange(1, 14.5, 1):  # ô trống gần nhất
            ung = [(m[1] + r * math.cos(a), m[2] + r * math.sin(a)) for a in np.arange(0, 2 * math.pi, math.pi / 8)]
            ung = [q for q in ung if trong(hinh(*q), i) and (P["cum"][m[5]]["ma"][0] == "D" or not B.duong.buffer(1).contains(Point(q)))]
            if ung:
                B.dat(i, *ung[0])
                n += 1
                break
        else:
            print("không tìm được chỗ trống cho", P["cum"][m[5]]["ma"], m[:3])
    B.ly_do["địch: lính, quái, hòm dịch ra khỏi vật chắn (dời)"] += n
    for d in P["diem"]:  # ghi lại hòm và tâm toán theo vị trí cuối
        if d["loai"] not in ("trai", "hang", "toan"):
            continue
        k = next(i for i, c in enumerate(P["cum"]) if c["ma"] == d["ma"])
        mon = [m for i, m in enumerate(B.mon) if m[5] == k and B.song[i]]
        d["hom"] = [[m[1], m[2], m[7]["cap"]] for m in mon if B.q(m)["nhom"] == "hom"]
        if d["loai"] == "toan":
            ds = [m for m in mon if B.q(m)["nhom"] in ("linh", "quai")]
            d["linh"] = [[round(sum(m[1] for m in ds) / len(ds), 1), round(sum(m[2] for m in ds) / len(ds), 1)]]
