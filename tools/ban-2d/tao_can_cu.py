"""Xuất bản 2D của căn cứ Cửa Hầm theo định dạng chung.

    python3 tools/ban-2d/tao_can_cu.py <Quy-hoach-Cua-Ham.html> <đọc-studio.json>

Vị trí, góc, cỡ và hình chiếu lấy từ bàn quy hoạch (bản 04). Khối chặn người lấy từ tệp đọc Studio, gắn vào từng món theo PlanId
và ghi theo trục của món, để khi dời món trên bản 2D thì khối chặn đi theo.
"""
import collections
import json
import math
import re
import sys

import numpy as np

from chung import NGUOI, ghi, tron


def quay(x, z, a):
    a = math.radians(a)
    return x * math.cos(a) - z * math.sin(a), x * math.sin(a) + z * math.cos(a)


def lay(html, ma):
    m = re.search(r'<script type="application/json" id="%s">' % ma, html)
    return json.loads(html[m.end():html.index("</script>", m.end())])


def trong(vong, x, z):
    co = False
    for (a, b), (c, d) in zip(vong, vong[1:] + vong[:1]):
        if (b > z) != (d > z) and x < (c - a) * (z - b) / (d - b) + a:
            co = not co
    return co


# Người chơi tới đây để làm gì. Tên khóa là tên khối trong BaseMap/Interaction.
DICH = {
    "Npc_starter": "Người phát đồ tân thủ", "Npc_quest_board": "Bảng nhiệm vụ", "Npc_healer": "Người hồi máu", "Npc_medic_trader": "Bán đồ y tế",
    "Npc_tavern_keeper": "Chủ quán rượu", "Npc_trade_table": "Bàn giao dịch", "Npc_weapons": "Bán súng", "Npc_misc": "Tạp hóa", "Npc_materials": "Bán vật liệu",
    "Npc_supplies": "Bán nhu yếu phẩm", "Npc_gear": "Bán trang bị", "Npc_buyer": "Người thu mua", "Npc_event": "Sự kiện", "Lift": "Thang máy về phòng",
}


# Món mà place đặt khác bàn quy hoạch, đo bằng kiem_can_cu.py: (x, z) place trừ bàn. Trừ ra để bước so thấy đúng chỗ lệch này.
DA_LECH = {"boot_wash": (0.001, -0.14)}

# Phần trong nhà nằm ngoài vành đai: thân hầm 04H, hai buồng thang cuối hầm, phòng máy phía sau, trường bắn
TRONG_NHA = ((-167.5, -97, 167.5, 2), (-189.5, -74, 189.5, -51), (-25, -108.5, 25, 0), (331, -257, 449, 2))


def main(ban, doc):
    html = open(ban, encoding="utf-8").read()
    cat, plan = lay(html, "catalog"), lay(html, "seed")["plans"][3]
    kh = json.load(open(doc))["khoi"]

    mon, cum = [], []

    def la(n, x0=0.0, z0=0.0, a0=0.0, c=0):
        x, z = quay(n["x"], n["y"], a0)
        x, z, a = x + x0, z + z0, (n["a"] + a0) % 360
        for k in n.get("kids") or []:
            la(k, x, z, a, c)
        if not n.get("kids") and n["k"] in cat:
            mon.append([n["k"], round(x, 4), round(z, 4), round(a, 3), 0, c, n["id"]])

    for n in plan["items"]:
        cum.append(dict(ma="C%02d" % (len(cum) + 1), ten=n.get("name") or cat[n["k"]]["name"], loai="khu"))
        la(n, c=len(cum) - 1)
    mau = {}
    for k in sorted({m[0] for m in mon}):
        c = cat[k]
        mau[k] = dict(ten=c["name"], khung=tron([-c["w"] / 2, -c["d"] / 2, c["w"] / 2, c["d"] / 2], 3), cao=round(c["h"], 2),
                      hinh=[tron([v for q in p[0] for v in q], 2) for p in c["poly"]], nhom={"Nhà dân": "nha", "Vành đai": "tuong"}.get(c["cat"], "do"))

    # khối chặn: [x, z, rộng, sâu, góc, đáy, đỉnh] theo trục của món; khối không thuộc món nào gắn vào món chứa nó, còn lại là nền
    theo = {m[6]: i for i, m in enumerate(mon)}
    khung = []
    for i, m in enumerate(mon):
        v = [[(quay(p[j], p[j + 1], m[3])[0] + m[1], quay(p[j], p[j + 1], m[3])[1] + m[2]) for j in range(0, len(p), 2)] for p in mau[m[0]]["hinh"]]
        q = np.array([t for p in v for t in p])
        khung.append((*q.min(0), *q.max(0), v, i, float(np.prod(np.ptp(q, 0)))))
    khung.sort(key=lambda q: q[6])
    chan, nen, gan = [[] for _ in mon], [], 0
    for khoa, phan, ten, x, y, z, a, w, cao, l, co in kh:
        if not co or phan == "Interaction" or ten == "Underlay" or y > 300 or y + cao / 2 < 0.05:
            continue
        i = theo.get(khoa)
        if i is None and phan != "Surface":
            i = next((q[5] for q in khung if q[0] <= x <= q[2] and q[1] <= z <= q[3] and any(trong(p, x, z) for p in q[4])), None)
            gan += i is not None
        b = [x, z, w, l, a, y - cao / 2, y + cao / 2]
        if i is None:
            nen.append(tron(b, 2))
        else:
            m = mon[i]
            u, v = quay(x - m[1], z - m[2], -m[3])
            chan[i].append(tron([u, v, w, l, (a - m[3]) % 180, b[5], b[6]], 2))
    # neo để so với Studio: tối đa 3 khối cách xa nhau, tên không trùng trong món, vị trí và góc theo trục của món
    cua = [[] for _ in mon]
    for khoa, phan, ten, x, y, z, a, *_ in kh:
        if khoa in theo and phan != "Lighting":
            cua[theo[khoa]].append((ten, x, z, a))
    neo = []
    for m, ds in zip(mon, cua):
        so = collections.Counter(d[0] for d in ds)
        ds = sorted((d for d in ds if so[d[0]] == 1), key=lambda d: d[0])
        chon = ds[:1]
        while ds and len(chon) < 3:
            q = max(ds, key=lambda d: min(math.dist(d[1:3], c[1:3]) for c in chon))
            if q in chon:
                break
            chon.append(q)
        u, v = DA_LECH.get(m[0], (0, 0))
        neo.append([[c[0], *tron(quay(c[1] - m[1] - u, c[2] - m[2] - v, -m[3]), 4), round((c[3] - m[3]) % 360, 3)] for c in chon])
    print("món không có neo", sum(not n for n in neo))
    print("khối chặn theo món", sum(map(len, chan)), "gán theo hình chiếu", gan, "nền", len(nen))

    diem = []
    for khoa, phan, ten, x, y, z, *_ in kh:
        if phan != "Interaction":
            continue
        if ten.startswith("Spawn_"):
            diem.append(dict(ma=ten, ten={"Spawn_carpark": "Điểm vào bãi xe", "Spawn_starter": "Điểm vào quảng trường"}[ten], loai="vao", x=x, z=z))
        elif ten == "Convoy":
            diem.append(dict(ma=ten, ten="Xe ra trận", loai="rut", x=x, z=z))
        elif ten in DICH:
            diem.append(dict(ma=ten, ten=DICH[ten], loai="khu", x=x, z=z))
        elif ten == "range":
            diem.append(dict(ma="range", ten="Trường bắn", loai="khu", x=390, z=3))
    moc = []
    for i, m in enumerate(mon):
        if m[0] in ("tower", "shelter", "range04", "command", "tavern", "se_recon", "se_burner", "unit_tower_main"):
            moc.append(dict(ten=mau[m[0]]["ten"], x=m[1], z=m[2] if m[2] > 0 and m[0] not in ("shelter", "range04") else 1, cao=mau[m[0]]["cao"], mon=i, chinh=m[0] != "tower"))
    b = np.array(plan["boundary"])
    ra = dict(
        phien_ban=1, ma="can-cu", ten="Sảnh game (căn cứ Cửa Hầm)", vai="can-cu", goc_map="BaseMap",
        khung=[int(b[:, 0].min()) - 12, -262, int(b[:, 0].max()) + 12, int(b[:, 1].max()) + 12], san=0, o=0.5, nguoi=NGUOI, goc=[0, 50],
        mau=mau, cum=cum, mon=mon, khoi=chan, nen=nen, neo=neo, ranh=tron(plan["boundary"], 2),
        vung=[tron([v for q in plan["boundary"] for v in q], 2), *([v for x, z in ((x0, z0), (x1, z0), (x1, z1), (x0, z1)) for v in (x, z)] for x0, z0, x1, z1 in TRONG_NHA)],
        duong=[dict(ten=r["name"], loai=r["type"], rong=r["width"], diem=tron(r["points"], 2)) for r in plan["roads"]],
        diem=diem, moc=moc, nguong={}, cach_phan_tich=dict(tuyen="can-cu", ghe=3, lap=400, hat=1, xa_diem=45, suc_vong=250),
        nguon="Bàn quy hoạch Cửa Hầm, bản 04 (16B, nẹp cổng 16.03); khối chặn đọc từ place căn cứ bản 153",
    )
    ghi("can-cu", ra)
    print("món", len(mon), "cụm", len(cum), "điểm", len(diem), "mốc", len(moc))


if __name__ == "__main__":
    main(*sys.argv[1:3])
