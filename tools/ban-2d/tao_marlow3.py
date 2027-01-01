"""Dựng bản 2D "Hồ Marlow 3" từ bản Hồ Marlow đang chạy: giữ khung (hồ, sông, đồi, cầu, đường, nhà),
xếp lại mọi thứ đặt trên đó theo luật ghi ở docs/design/map-moi/ban-2d/ho-marlow-3.md.

    python3 tools/ban-2d/tao_marlow3.py [thư mục ghi nhật ký]

Đọc docs/design/map-moi/ban-2d/ho-marlow.json, ghi ho-marlow-3.json cạnh nó. Chạy lại ra đúng tệp đó.
Cần numpy, scipy, shapely. Mọi số trong tệp này là đề xuất (TẠM) cho tới khi Tuán chốt.
"""
import collections
import json
import math
import os
import sys

import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import dijkstra
from shapely import STRtree
from shapely.geometry import LineString, Point, Polygon, box
from shapely.ops import unary_union

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import marlow3_dich  # noqa: E402
RA = os.path.join(HERE, "..", "..", "docs", "design", "map-moi", "ban-2d")

# ---------------------------------------------------------------- luật (TẠM)
LUAT = dict(
    # sân khu
    lon_dt=45, lon_cao=8,          # món từ 45 stud² hoặc cao từ 8 stud là khối lớn, giữ nguyên
    nho_dt=12, nho_cao=2.4,        # nhỏ hơn thế là đồ vụn
    neo=2.5,                       # cách khối lớn hay tường trong 2,5 stud là "dựa vào"
    dao_cach=24,                   # hai cụm vật nấp đứng riêng cách nhau từ 24 stud
    dao_mon=2,                     # mỗi cụm đứng riêng giữ nhiều nhất 2 món
    loi_cua=12, le_duong=2,        # trước mỗi cửa trống 12 stud; đường trống thêm 2 stud mỗi bên
    # ven đường
    tram_cach=60,                  # chỗ nấp ven đường cách nhau từ 60 stud dọc đường
    tram_mon=2,
    lan_trong=6,                   # vật chắn tầm nhìn trên đường chừa một làn từ 6 stud (ngưỡng hành lang), đường rộng thì nửa lòng đường
    so_le=18,                      # hai vật chắn so le cách nhau 18 stud dọc đường
    linh_nap=12,                   # chỗ lính đứng ngoài trời có vật nấp trong 12 stud (địch tìm chỗ nấp từ 12 stud, Config/Enemies.coverSearchMin)
    hom_dua=3,                     # hòm ngoài trời đang dựa vào một vật trong 3 stud thì vật đó ở lại
    nap_xa=40,                     # không chỗ đi được nào cách vật che quá 40 stud (chạy 2 giây)
    # rừng
    cay_duong=14,                  # gốc cây cách mép đường từ 14 stud (tán không che đường)
    cay_khu=14,                    # gốc cây cách ranh khu từ 14 stud
    cay_sau=(35, 90),              # cây trên đồi: sâu hơn 35 stud giữ 60%, sâu hơn 90 giữ 35%
    cay_sau_giu=(0.6, 0.35),
    lum=20, lum_it=3,              # cây ở đất thấp phải thuộc lùm từ 3 cây (cách nhau trong 20 stud)
    cay_sat=0.62,                  # hai gốc cây không gần hơn 0,62 × tổng bán kính tán
    bui=7,                         # bụi, dương xỉ chỉ giữ khi cách cây hay đá trong 7 stud
    # đá
    da_mep=12,                     # đá cách mép đồi trong 12 stud là viền đồi, giữ
    da_cach=45,                    # mỏm đá đứng riêng ở đất thấp cách nhau từ 45 stud
    # địch
    vao_dich=180,                  # điểm vào cách mọi chỗ địch ngoài khu từ 180 stud (tiếng súng to nhất địch nghe được là 180)
    rut_dich=150,                  # điểm rút cách mọi chỗ địch ngoài khu từ 150 stud (trại rộng 45 + đi tuần 18 + tầm nhìn 60, thêm 27)
    dich_khu=100,                  # trại, hang, toán cách ranh khu từ 100 stud (45 + tầm nhìn 55)
    dich_duong=(40, 70),           # trại, hang cách mép đường 40 đến 70 stud (Tuán chốt, câu 39)
    quai_duong=70, quai_khu=80,    # nhóm quái rừng cách đường từ 70 stud, cách khu từ 80: đi đường gặp lính, rời đường gặp quái
    cung_loai=0.5,                 # khi rải, hai chỗ cùng loại tính như gần gấp đôi (trại với trại, hang với hang)
    toan_cau=80,                   # toán trên đường cách đầu cầu từ 80 stud (cầu là chỗ không có lối vòng)
)
GIU = set("rail_bed rail_track rail_buffer field_rows crop dock_deck dock_rail dock_post awning gate_sign gate_post gate_farm lily bridge bridge_rail "
          "fence_metal fence_wood fence_tre lamp pole flag_camp sign_board sign_gas well campfire nest bones den_mouth".split())
VUN = set("bush_a bush_b fern stump basket trash stool buoy pallet rubble valve pipe_leg gas_cylinder pipe_elbow cement_bags".split())


def doc(ten):
    with open(os.path.join(RA, ten), encoding="utf8") as f:
        return json.load(f)


def vong(r):
    p = Polygon(r)
    return p if p.is_valid else p.buffer(0)


class Ban:
    def __init__(self, P):
        self.P, self.M, self.mon = P, P["mau"], [list(m) for m in P["mon"]]
        self.song = [True] * len(self.mon)
        self.phuc = [0] * len(self.mon)  # bị bỏ nhưng được để lại nếu nó đang cắt đường nhìn hay là chỗ nấp duy nhất
        self.vi = [None] * len(self.mon)
        self.ly_do = collections.Counter()
        self.doi = unary_union([vong(r) for r in P["doi_vung"]])
        self.nuoc = unary_union([vong(r) for r in P["nuoc"]])
        self.khung = box(*P["khung"])
        self.thap = self.khung.difference(self.doi).difference(self.nuoc)
        self.tim = [LineString(r["diem"]) for r in P["duong"]]
        self.duong = unary_union([t.buffer(r["rong"] / 2) for t, r in zip(self.tim, P["duong"])])
        self.tim_chung = unary_union(self.tim)
        self.phong = unary_union([vong(list(zip(p["vong"][0::2], p["vong"][1::2]))) for p in P["phong"]])
        self.khu = []
        for c in P["cum"]:
            v = c.get("vung") or []
            self.khu.append(unary_union([vong(list(zip(q[0::2], q[1::2]))) for q in v]) if v else None)
        self.hinh = [self.khoi(m) for m in self.mon]

    def q(self, m):
        return self.M[m[0]]

    def khoi(self, m):
        k, a = self.q(m)["khung"], math.radians(m[3])
        c, s, co = math.cos(a), math.sin(a), (m[6] if len(m) > 6 and m[6] else 1)
        return Polygon([(m[1] + x * c - z * co * s, m[2] + x * s + z * co * c) for x, z in ((k[0], k[1]), (k[2], k[1]), (k[2], k[3]), (k[0], k[3]))])

    def dt(self, m):
        k = self.q(m)["khung"]
        return (k[2] - k[0]) * (k[3] - k[1])

    def loai(self, m):
        q = self.q(m)
        if m[0] in GIU or (not q["chan"] and m[0] not in VUN):
            return "giu"
        if m[0] in VUN or self.dt(m) < LUAT["nho_dt"] or q["cao"] < LUAT["nho_cao"]:
            return "vun"
        if self.dt(m) >= LUAT["lon_dt"] or q["cao"] >= LUAT["lon_cao"]:
            return "lon"
        return "vua"

    def bo(self, i, vi, phuc=False):
        if self.song[i]:
            self.song[i], self.phuc[i], self.vi[i] = False, 1 if phuc else 0, vi
            self.ly_do[vi] += 1

    def them(self, mau, x, z, goc, cum, vi):
        self.mon.append([mau, round(x, 2), round(z, 2), round(goc % 360, 1), 0.0, cum])
        self.song.append(True)
        self.phuc.append(0)
        self.vi.append(None)
        self.hinh.append(self.khoi(self.mon[-1]))
        self.ly_do[vi] += 1
        return len(self.mon) - 1

    def dat(self, i, x, z, goc=None):
        m = self.mon[i]
        m[1], m[2] = round(x, 2), round(z, 2)
        if goc is not None:
            m[3] = round(goc % 360, 1)
        self.hinh[i] = self.khoi(m)


# ---------------------------------------------------------------- 1. sân của 17 khu
def san_khu(B):
    P, L = B.P, LUAT
    tuong = [i for i, m in enumerate(B.mon) if B.q(m)["nhom"] == "nha" and B.q(m)["chan"]]
    cua = []
    for c in P["cua"]:  # lối trước cửa: hình chữ nhật thò ra phía ngoài nhà
        a, b = np.array(c["a"]), np.array(c["b"])
        g, t = (a + b) / 2, (b - a) / (np.linalg.norm(b - a) or 1)
        n = np.array([-t[1], t[0]])
        for dau in (1, -1):
            if not B.phong.contains(Point(*(g + n * dau * 3))):
                w = np.linalg.norm(b - a) / 2 + 1.5
                cua.append(Polygon([g - t * w, g + t * w, g + t * w + n * dau * L["loi_cua"], g - t * w + n * dau * L["loi_cua"]]))
    loi = unary_union(cua + [t.buffer(r["rong"] / 2 + L["le_duong"]) for t, r in zip(B.tim, P["duong"])])
    for ci, c in enumerate(P["cum"]):
        if c["loai"] != "khu":
            continue
        ds = [i for i, m in enumerate(B.mon) if m[5] == ci and B.q(m)["nhom"] == "do" and not B.phong.buffer(1).contains(Point(m[1], m[2]))]
        lo = {i: B.loai(B.mon[i]) for i in ds}
        neo = [i for i in ds if lo[i] in ("lon", "giu")] + [i for i in tuong if B.mon[i][5] == ci]
        cay_neo = STRtree([B.hinh[i] for i in neo]) if neo else None
        dung = collections.Counter()

        def gan(i):
            if not cay_neo:
                return None
            k = cay_neo.nearest(B.hinh[i])
            return neo[k] if B.hinh[neo[k]].distance(B.hinh[i]) <= L["neo"] else None

        # a) lối cửa và lòng đường: không để vật nấp vừa và đồ vụn
        for i in ds:
            if lo[i] in ("vua", "vun") and B.hinh[i].intersects(loi):
                B.bo(i, "khu: nằm trên lối cửa hay lòng đường")
        # b) đồ vụn: chỉ giữ một món dựa vào khối lớn
        for i in ds:
            if B.song[i] and lo[i] == "vun":
                n = gan(i)
                B.bo(i, "khu: đồ vụn rải rác")
        # c) vật nấp vừa: dựa vào khối lớn thì giữ tối đa 2 món mỗi khối; đứng riêng thì gom thành cụm thưa
        rieng = []
        for i in sorted((i for i in ds if B.song[i] and lo[i] == "vua"), key=lambda i: -B.dt(B.mon[i])):
            n = gan(i)
            if n is None:
                rieng.append(i)
            elif dung[n] >= 1:
                B.bo(i, "khu: quá một món dựa vào một khối", True)
            else:
                dung[n] += 1
        giu = []  # [tâm cụm, các món]
        for i in rieng:
            p = B.hinh[i].centroid
            ganh = [g for g in giu if g[0].distance(p) < L["dao_cach"]]
            if not ganh:
                giu.append([p, [i]])
            elif len(ganh) == 1 and len(ganh[0][1]) < L["dao_mon"] and min(B.hinh[j].distance(B.hinh[i]) for j in ganh[0][1]) <= 4:
                ganh[0][1].append(i)
            else:
                B.bo(i, "khu: vật nấp đứng riêng quá dày", True)


# ---------------------------------------------------------------- 2. chỗ nấp ven đường
def so_le(B, k, s, ds, ci, mau0="hay_stack"):
    """Đặt một cặp vật chắn so le trên đường k tại vị trí s: mỗi món chắn một bên, chừa một làn đi. Trả về hai chỉ số món."""
    P, L = B.P, LUAT
    t, rong = B.tim[k], P["duong"][k]["rong"]
    r, lan = rong / 2, max(L["lan_trong"], rong / 2)
    cap = []
    for thu, dau in ((0, 1), (1, -1)):
        s2 = min(t.length - 2, max(2, s + (thu - 0.5) * L["so_le"]))
        g, a, b = t.interpolate(s2), t.interpolate(s2 - 1), t.interpolate(s2 + 1)
        tx, tz = b.x - a.x, b.y - a.y
        d = math.hypot(tx, tz) or 1
        nx, nz = -tz / d * dau, tx / d * dau
        mau = B.mon[ds[thu]][0] if thu < len(ds) else B.mon[ds[0]][0] if ds else mau0
        kh = B.M[mau]["khung"]
        ngang = kh[2] - kh[0] >= kh[3] - kh[1]
        nua = max(kh[2] - kh[0], kh[3] - kh[1]) / 2
        goc = math.degrees(math.atan2(nz, nx)) - (0 if ngang else 90)
        u = -r + lan + nua  # mép trong cách mép đường bên kia đúng một làn
        x, z = g.x + nx * u, g.y + nz * u
        if thu < len(ds):
            B.dat(ds[thu], x, z, goc)
            cap.append(ds[thu])
        else:
            cap.append(B.them(mau, x, z, goc, ci, "ven đường: thêm món cho cặp vật chắn so le (thêm)"))
    return cap


def ven_duong(B):
    P, L = B.P, LUAT
    ci = next(i for i, c in enumerate(P["cum"]) if c["ma"] == "V")
    ds = [i for i, m in enumerate(B.mon) if m[5] == ci]
    thong, trong = [], []  # (đường, vị trí dọc đường, món)
    for i in ds:
        m, p = B.mon[i], Point(B.mon[i][1], B.mon[i][2])
        k = min(range(len(B.tim)), key=lambda j: B.tim[j].distance(p))
        t, r = B.tim[k], P["duong"][k]["rong"] / 2
        s = t.project(p)
        a, b = t.interpolate(max(0, s - 1)), t.interpolate(min(t.length, s + 1))
        tx, tz = b.x - a.x, b.y - a.y
        d = math.hypot(tx, tz) or 1
        nx, nz = -tz / d, tx / d
        g = t.interpolate(s)
        lech = (p.x - g.x) * nx + (p.y - g.y) * nz
        nua = max(abs((x - p.x) * nx + (z - p.y) * nz) for x, z in B.hinh[i].exterior.coords)
        if abs(lech) - nua < r:  # lấn vào lòng đường: đây là vật cắt đường nhìn
            if B.loai(m) == "vun":
                B.bo(i, "ven đường: đồ vụn trong lòng đường")
                continue
            if abs(lech) - nua < r - 3:  # lấn sâu: vật cắt đường nhìn thật
                trong.append((k, s, i))
                continue
            dau = 1 if lech >= 0 else -1  # chỉ chờm mép: đẩy hẳn ra lề
            B.dat(i, g.x + nx * dau * (r + 1 + nua), g.y + nz * dau * (r + 1 + nua))
            B.ly_do["ven đường: đẩy món chờm mép đường ra lề (dời)"] += 1
        thong.append((k, s, i))
    # vật cắt đường nhìn: mỗi chỗ thành một cặp so le, mỗi món chắn một bên và chừa một làn đi
    trong.sort()
    cho = []
    B.cap = {}
    B.cho_so_le = []
    for k, s, i in trong:
        if cho and cho[-1][0] == k and s - cho[-1][1] < 40:
            cho[-1][2].append(i)
        else:
            cho.append([k, s, [i]])
    for k, s, ds in cho:
        ds.sort(key=lambda i: -B.dt(B.mon[i]))
        for i in ds[2:]:
            B.bo(i, "ven đường: thừa ở chỗ cắt đường nhìn")
        a, b = so_le(B, k, s, ds[:2], ci)
        # cặp nào không còn cắt đường nhìn dài nào thì bước giữ lại sẽ không lấy lại
        B.cap[a], B.cap[b] = b, a
        B.cho_so_le.append((k, s, a, b))
        B.bo(a, "ven đường: vật chắn trong lòng đường không còn cắt đường nhìn nào", True)
        B.bo(b, "ven đường: vật chắn trong lòng đường không còn cắt đường nhìn nào", True)
    giu = []
    for k, s, i in sorted(thong, key=lambda q: (B.loai(B.mon[q[2]]) == "vun", -B.dt(B.mon[q[2]]), q[2])):
        if B.loai(B.mon[i]) == "vun":
            B.bo(i, "ven đường: đồ vụn")
            continue
        gan = [g for g in giu if (g[0] == k and abs(g[1] - s) < L["tram_cach"]) or B.hinh[g[2][0]].distance(B.hinh[i]) < L["tram_cach"] * 0.6]
        if not gan:
            giu.append((k, s, [i]))
        elif len(gan) == 1 and len(gan[0][2]) < L["tram_mon"] and B.hinh[gan[0][2][0]].distance(B.hinh[i]) <= 5:
            gan[0][2].append(i)
        else:
            B.bo(i, "ven đường: chỗ nấp quá dày", True)


# ---------------------------------------------------------------- 3. rừng
def rung(B):
    P, L = B.P, LUAT
    import random
    rng = random.Random(3)
    mep = B.doi.boundary
    khu = unary_union([B.khu[i] for i, c in enumerate(P["cum"]) if c["loai"] in ("khu", "trai", "hang") and B.khu[i] is not None])
    vr = [Point(d["x"], d["z"]) for d in P["diem"] if d["loai"] in ("vao", "rut")]
    cay = [i for i, m in enumerate(B.mon) if B.q(m)["nhom"] == "cay" and P["cum"][m[5]]["loai"] == "rung"]
    tan = lambda i: min(B.q(B.mon[i])["khung"][2] - B.q(B.mon[i])["khung"][0], B.q(B.mon[i])["khung"][3] - B.q(B.mon[i])["khung"][1]) / 2
    pt = {i: Point(B.mon[i][1], B.mon[i][2]) for i in cay}
    tren = {i: B.doi.contains(pt[i]) for i in cay}
    sau = {i: mep.distance(pt[i]) if tren[i] else 0 for i in cay}
    giu_nguyen = {i for i in cay if min(p.distance(pt[i]) for p in vr) < 45}  # cây che điểm vào, điểm rút: không đụng
    for i in cay:
        if i in giu_nguyen:
            continue
        if tren[i]:
            g = L["cay_sau_giu"][1] if sau[i] > L["cay_sau"][1] else L["cay_sau_giu"][0] if sau[i] > L["cay_sau"][0] else 1
            if rng.random() > g:
                B.bo(i, "rừng: thưa bớt cây sâu trong đồi, không ai tới và khó thấy")
        elif B.duong.distance(pt[i]) < L["cay_duong"]:
            B.bo(i, "rừng: cây sát đường, tán che đường đi")
            B.phuc[i] = 2
        elif khu.distance(pt[i]) < L["cay_khu"]:
            B.bo(i, "rừng: cây sát ranh khu, che mất khu khi nhìn từ xa")
            B.phuc[i] = 2
    # tán chồng nhau: bỏ cây nhỏ hơn
    song = [i for i in cay if B.song[i]]
    tr = STRtree([pt[i] for i in song])
    for a in sorted(song, key=lambda i: (tan(i), i)):
        if not B.song[a] or a in giu_nguyen or sau[a] > L["cay_sau"][0]:
            continue
        for k in tr.query(pt[a].buffer(20)):
            b = song[k]
            if b != a and B.song[b] and pt[a].distance(pt[b]) < L["cay_sat"] * (tan(a) + tan(b)):
                B.bo(a, "rừng: hai tán cây chồng lên nhau")
                B.phuc[a] = 2
                break
    # cây lẻ ở đất thấp: phải thuộc một lùm
    for vong_lap in range(3):
        song = [i for i in cay if B.song[i]]
        tr = STRtree([pt[i] for i in song])
        for a in song:
            if tren[a] or a in giu_nguyen:
                continue
            n = sum(1 for k in tr.query(pt[a].buffer(L["lum"])) if song[k] != a and B.song[song[k]] and pt[a].distance(pt[song[k]]) <= L["lum"])
            if n < L["lum_it"] - 1:
                B.bo(a, "rừng: cây lẻ giữa lối đi, không thuộc lùm nào", True)


def bui_co(B):
    L = LUAT
    chu = [i for i, m in enumerate(B.mon) if B.song[i] and B.q(m)["nhom"] in ("cay", "da")]
    tr = STRtree([B.hinh[i].centroid if B.q(B.mon[i])["nhom"] == "cay" else B.hinh[i] for i in chu])
    dung = collections.Counter()
    for i, m in enumerate(B.mon):
        if not B.song[i] or m[0] not in ("bush_a", "bush_b", "fern") or B.P["cum"][m[5]]["loai"] not in ("rung", "duong"):
            continue
        p = Point(m[1], m[2])
        k = tr.nearest(p)
        if tr.geometries[k].distance(p) > L["bui"] or dung[k] >= 1 or B.duong.distance(p) < 4:
            B.bo(i, "rừng: bụi cỏ rải giữa đất trống")
        else:
            dung[k] += 1


# ---------------------------------------------------------------- 4. đá
def da(B):
    P, L = B.P, LUAT
    ds = [i for i, m in enumerate(B.mon) if B.q(m)["nhom"] == "da" and P["cum"][m[5]]["loai"] in ("rung", "duong")]
    lon = [i for i in ds if B.mon[i][0] in ("rock_c", "cliff_low", "cliff_quarry")]
    vr = [Point(d["x"], d["z"]) for d in P["diem"] if d["loai"] in ("vao", "rut")]
    for i in lon:  # đá viền đồi lấn vào lòng đường: đẩy ra khỏi đường
        if B.hinh[i].intersection(B.duong).area > 1:
            p = B.hinh[i].centroid
            k = min(range(len(B.tim)), key=lambda j: B.tim[j].distance(p))
            g = B.tim[k].interpolate(B.tim[k].project(p))
            d = math.hypot(p.x - g.x, p.y - g.y) or 1
            for buoc in range(1, 40):
                B.dat(i, B.mon[i][1] + (p.x - g.x) / d, B.mon[i][2] + (p.y - g.y) / d)
                if B.hinh[i].distance(B.duong) >= 1:
                    break
            B.ly_do["đá: đẩy đá lấn lòng đường ra lề (dời)"] += 1
    giu = []
    for i in sorted(lon, key=lambda i: (-B.dt(B.mon[i]), i)):
        h = B.hinh[i]
        if not B.song[i]:
            continue
        if B.doi.distance(h) <= L["da_mep"] or min(p.distance(h) for p in vr) < 45 or P["cum"][B.mon[i][5]]["loai"] == "duong":
            giu.append(i)
        elif all(B.hinh[j].distance(h) >= L["da_cach"] for j in giu):
            giu.append(i)
        else:
            B.bo(i, "đá: mỏm đá đứng riêng quá dày", True)
    tr = STRtree([B.hinh[i] for i in giu])
    dung = collections.Counter()
    for i in ds:
        if i in lon or not B.song[i]:
            continue
        if B.mon[i][0] == "rock_flat":
            B.bo(i, "đá: đá phẳng chặn người dù trông như bước qua được")
            continue
        k = tr.nearest(B.hinh[i])
        if B.hinh[giu[k]].distance(B.hinh[i]) > 8 or dung[k] >= 2:
            B.bo(i, "đá: đá nhỏ rải rác, không thuộc mỏm đá nào", True)
        else:
            dung[k] += 1


# ---------------------------------------------------------------- 5. để lại món đang làm việc
def giu_lai(B, im=False):
    import subprocess
    import tempfile
    P = dict(B.P, mon=B.mon)
    with tempfile.TemporaryDirectory() as d:
        vao, ra = os.path.join(d, "vao.json"), os.path.join(d, "ra.json")
        with open(vao, "w", encoding="utf8") as f:
            json.dump(dict(P=P, song=[int(x) for x in B.song], phuc=B.phuc, nap_xa=LUAT["nap_xa"], ban=LUAT["lum"], cap=[B.cap.get(i, -1) for i in range(len(B.mon))]), f)
        kq = subprocess.run(["node", os.path.join(HERE, "marlow3_giu.js"), vao, ra], check=True, capture_output=True, text=True).stdout.strip()
        if not im:
            print(kq)
        kq = json.load(open(ra))
    for i in kq["them"]:
        B.song[i] = True
        B.ly_do[B.vi[i]] -= 1
        B.ly_do["để lại: đang cắt đường nhìn dài hoặc là chỗ nấp duy nhất quanh đó"] += 1
    B.tia_con = kq["tia_con"]
    return kq


def linh_hom(B):
    """Món bị bỏ mà đang là chỗ nấp của một chỗ lính đứng ngoài trời (trong 12 stud), hoặc là vật một cái hòm dựa vào (trong 3 stud): để lại."""
    P, L = B.P, LUAT
    nap = lambda m: any(c[1] < 1 and c[2] >= 3.4 for c in B.q(m)["chan"])
    bo = [i for i, m in enumerate(B.mon) if not B.song[i] and B.q(m)["chan"] and B.vi[i] and B.vi[i].startswith("khu:") and "lối cửa" not in B.vi[i]]
    if not bo:
        return
    for nhom, xa, loc, vi in (("linh", L["linh_nap"], nap, "để lại: chỗ nấp của một chỗ lính đứng"), ("hom", L["hom_dua"], lambda m: True, "để lại: vật có hòm dựa vào")):
        for i, m in enumerate(B.mon):
            if B.q(m)["nhom"] != nhom or P["cum"][m[5]]["loai"] != "khu" or B.phong.contains(Point(m[1], m[2])):
                continue
            h = Point(m[1], m[2]) if nhom == "linh" else B.hinh[i]
            gan = [j for j in range(len(B.mon)) if j != i and B.q(B.mon[j])["chan"] and B.q(B.mon[j])["nhom"] != "hom" and loc(B.mon[j])
                   and abs(B.mon[j][1] - m[1]) < 40 and abs(B.mon[j][2] - m[2]) < 40 and B.hinh[j].distance(h) <= xa]
            if not gan or any(B.song[j] for j in gan):
                continue
            ung = [j for j in gan if j in bo]
            if ung:
                j = min(ung, key=lambda j: B.hinh[j].distance(h))
                B.song[j] = True
                B.ly_do[B.vi[j]] -= 1
                B.ly_do[vi] += 1


def cat_tia(B):
    """Đường nhìn dài còn sót sau bước giữ lại: đặt một mỏm đá chắn ngang ở chỗ đất trống gần giữa tia; tia chạy trong lòng đường thì đặt cặp so le."""
    P, L = B.P, LUAT
    ci_v = next(i for i, c in enumerate(P["cum"]) if c["ma"] == "V")
    ci_r = next(i for i, c in enumerate(P["cum"]) if c["ma"] == "R1")
    khu = unary_union([k for k in B.khu if k is not None])
    vr = [Point(d["x"], d["z"]) for d in P["diem"] if d["loai"] in ("vao", "rut")]
    cua = unary_union([LineString([c["a"], c["b"]]).buffer(L["loi_cua"]) for c in P["cua"]])
    dich = unary_union([Point(m[1], m[2]) for m in B.mon if B.q(m)["nhom"] in ("linh", "quai", "hom")]).buffer(4)  # không đặt đá lên chỗ lính, quái, hòm
    for vong_lap in range(40):
        if not B.tia_con:
            return
        song = [i for i in range(len(B.mon)) if B.song[i] and B.q(B.mon[i])["chan"]]
        tr = STRtree([B.hinh[i] for i in song])
        x, z, a, r = max(B.tia_con, key=lambda t: t[3])
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        dat = False
        for t in sorted(range(50, int(r) - 40, 4), key=lambda t: abs(t - r / 2)):
            px, pz = x + c * t, z + s * t
            m = ["rock_c", round(px, 1), round(pz, 1), round((a + 90) % 360, 1), 0.0, ci_r]
            h = B.khoi(m)
            if not B.thap.contains(h) or h.distance(B.duong) < 1.5 or khu.distance(h) < 6 or cua.intersects(h) or dich.intersects(h) or min(p.distance(h) for p in vr) < 40:
                continue
            if any(B.hinh[song[j]].distance(h) < 3 for j in tr.query(h.buffer(3))):
                continue
            B.them(*m[:4], ci_r, "đường nhìn: thêm mỏm đá cắt đường nhìn dài (thêm)")
            dat = True
            break
        if not dat:  # tia nằm trong lòng đường
            for t in sorted(range(50, int(r) - 40, 4), key=lambda t: abs(t - r / 2)):
                p = Point(x + c * t, z + s * t)
                k = min(range(len(B.tim)), key=lambda j: B.tim[j].distance(p))
                if B.tim[k].distance(p) < P["duong"][k]["rong"] / 2 and khu.distance(p) > 10:
                    so_le(B, k, B.tim[k].project(p), [], ci_v)
                    dat = True
                    break
        if not dat:
            B.tia_sot = getattr(B, "tia_sot", []) + [[x, z, a, r]]
            B.tia_con = [q for q in B.tia_con if q != [x, z, a, r]]
            continue
        if not hasattr(B, "phuc_goc"):
            B.phuc_goc = list(B.phuc)
        for i in range(len(B.phuc)):
            B.phuc[i] = 0
        giu_lai(B, im=True)


def nap_bu(B):
    """Sau mọi bước: chỗ nào còn xa vật che quá ngưỡng thì để lại món đã bỏ gần đó; không có món nào thì đặt một mỏm đá."""
    P, L = B.P, LUAT
    goc = getattr(B, "phuc_goc", B.phuc)
    for i in range(len(goc)):
        B.phuc[i] = goc[i] if not B.song[i] and i not in B.cap else 0
    khu = unary_union([k for k in B.khu if k is not None])
    cua = unary_union([LineString([c["a"], c["b"]]).buffer(L["loi_cua"]) for c in P["cua"]])
    dich = unary_union([Point(m[1], m[2]) for m in B.mon if B.q(m)["nhom"] in ("linh", "quai", "hom")]).buffer(4)
    ci_r = next(i for i, c in enumerate(P["cum"]) if c["ma"] == "R1")
    for lan in range(6):
        kq = giu_lai(B, im=True)
        if not kq["nap_thieu"]:
            break
        song = [i for i in range(len(B.mon)) if B.song[i] and B.q(B.mon[i])["chan"]]
        tr = STRtree([B.hinh[i] for i in song])
        dat = []
        for x, z, xa in sorted(kq["nap_thieu"], key=lambda t: -t[2]):
            if any(math.hypot(x - a, z - b) < L["nap_xa"] for a, b in dat):
                continue
            for r, g in sorted(((r, g) for r in range(0, 21, 4) for g in range(0, 360, 45)), key=lambda q: q[0]):
                m = ["rock_c", round(x + r * math.cos(math.radians(g)), 1), round(z + r * math.sin(math.radians(g)), 1), float((lan * 37 + g) % 180), 0.0, ci_r]
                h = B.khoi(m)
                if not B.thap.contains(h) or h.distance(B.duong) < 2 or khu.distance(h) < 6 or cua.intersects(h) or dich.intersects(h):
                    continue
                if any(B.hinh[song[j]].distance(h) < 3 for j in tr.query(h.buffer(3))):
                    continue
                B.them(*m[:4], ci_r, "chỗ nấp: thêm mỏm đá ở chỗ xa vật che quá ngưỡng (thêm)")
                dat.append((x, z))
                break
        if not dat:
            break
    print("xa chỗ nấp nhất sau khi bù:", kq["nap_xa_nhat"], "còn thiếu", len(kq["nap_thieu"]))


# ---------------------------------------------------------------- ghi
def ghi(B, ten="ho-marlow-3"):
    P = dict(B.P)
    P["ma"], P["ten"] = ten, "Hồ Marlow 3"
    P["mon"] = [m for i, m in enumerate(B.mon) if B.song[i]]
    P["nguon"] = "tools/ban-2d/tao_marlow3.py từ ho-marlow.json (place trận bản 85)"
    with open(os.path.join(RA, ten + ".json"), "w", encoding="utf8") as f:
        json.dump(P, f, ensure_ascii=False, separators=(",", ":"))
        f.write("\n")
    return P


def main(nhat_ky=None):
    B = Ban(doc("ho-marlow.json"))
    san_khu(B)
    ven_duong(B)
    B.so_le = so_le
    marlow3_dich.dat_lai(B, LUAT)
    rung(B)
    da(B)
    giu_lai(B)
    linh_hom(B)
    cat_tia(B)
    nap_bu(B)
    marlow3_dich.cho_dung(B)
    print('đường nhìn dài còn lại:', len(B.tia_con), getattr(B, 'tia_sot', []))
    bui_co(B)
    P = ghi(B)
    dem = lambda Q: collections.Counter(Q["mau"][m[0]]["nhom"] for m in Q["mon"])
    print("trước", dict(dem(B.P)), len(B.P["mon"]))
    print("sau  ", dict(dem(P)), len(P["mon"]))
    for k, v in sorted(B.ly_do.items()):
        print("%5d  %s" % (v, k))
    if nhat_ky:
        with open(os.path.join(nhat_ky, "ly-do.json"), "w", encoding="utf8") as f:
            json.dump(dict(B.ly_do), f, ensure_ascii=False, indent=1)


if __name__ == "__main__":
    main(*sys.argv[1:2])
