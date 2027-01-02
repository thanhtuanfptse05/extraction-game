"""Lưới đứng được của căn cứ Cửa Hầm theo bản 2D, dùng khi xếp người ngoại cảnh (xep_nguoi.py).
Mỗi tầng một lưới 0,5 stud: sàn cao bao nhiêu và cách vật chắn gần nhất bao xa. Chỉ đọc dữ liệu, không sửa gì."""

import json
import math
import os
import re

import numpy as np
from scipy import ndimage as nd

GOC = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
O = 0.5  # stud một ô
TANG = {"dat": (0.0, 1.9), "lau": (15.45, 0.4)}  # cao độ gốc, bậc cao nhất còn coi là sàn
CAO = 5.3


def doc():
    """Dữ liệu căn cứ sau khi dời các quầy của 11 NPC có chức năng (tools/base16/npc_places.luau)."""
    d = json.load(open(os.path.join(GOC, "docs/design/map-moi/ban-2d/can-cu.json"), encoding="utf8"))
    s = open(os.path.join(GOC, "tools/base16/npc_places.luau"), encoding="utf8").read()
    quay, npc = s.split("local NPCS = {")
    for m in re.finditer(r'id = "([0-9a-f-]+)".*?\n\t\tx = ([-\d.]+),\n\t\tz = ([-\d.]+),\n\t\tyaw = ([-\d.]+)', quay, re.S):
        mon = next(k for k in d["mon"] if k[6] == m[1])
        mon[1:4] = [float(m[i]) for i in (2, 3, 4)]
    d["npc"] = []
    for k in re.split(r"\n\t(?=\w+ = \{)", npc.split("\n}")[0])[1:]:
        so = {c: float(v) for c, v in re.findall(r"\b(x|z|floor|step|yaw) = ([-\d.]+)", k)}
        so["ma"], so["chan"] = k.split(" ")[0], [float(v) for v in re.search(r"block = \{([^}]*)\}", k)[1].split(",") if v.strip()]
        d["npc"].append(so)
    return d


def hop_the_gioi(d):
    """Mọi khối chặn theo trục của map: x, z, rộng, sâu, góc (độ), đáy, đỉnh, số món."""
    ra = []
    for i, (m, ks) in enumerate(zip(d["mon"], d["khoi"])):
        g = math.radians(m[3])
        c, s = math.cos(g), math.sin(g)
        for x, z, w, h, gg, lo, hi in ks:
            ra.append((m[1] + x * c - z * s, m[2] + x * s + z * c, w, h, m[3] + gg, lo + m[4], hi + m[4], i))
    return ra


def o_trong(hop, khung, noi=0.0):
    """Các ô có tâm nằm trong một khối (nới thêm `noi`)."""
    x, z, w, h, g = hop[:5]
    g = math.radians(g)
    c, s = abs(math.cos(g)), abs(math.sin(g))
    rx, rz = (w * c + h * s) / 2 + noi, (w * s + h * c) / 2 + noi
    x0, z0, nx, nz = khung
    a0, a1 = max(0, int((x - rx - x0) / O)), min(nx, int((x + rx - x0) / O) + 2)
    b0, b1 = max(0, int((z - rz - z0) / O)), min(nz, int((z + rz - z0) / O) + 2)
    if a0 >= a1 or b0 >= b1:
        return None
    X, Z = np.meshgrid(x0 + (np.arange(a0, a1) + 0.5) * O - x, z0 + (np.arange(b0, b1) + 0.5) * O - z)
    c, s = math.cos(g), math.sin(g)
    return slice(b0, b1), slice(a0, a1), (np.abs(X * c + Z * s) <= w / 2 + noi) & (np.abs(-X * s + Z * c) <= h / 2 + noi)


def luoi(d, tang, khung=(-530, -110, 530, 400)):
    """Trả về (khung lưới, sàn, khoảng trống tới vật chắn). Sàn là nan ở chỗ không có sàn (tầng lầu)."""
    goc, bac = TANG[tang]
    k = (khung[0], khung[1], int((khung[2] - khung[0]) / O), int((khung[3] - khung[1]) / O))
    hop = [h for h in hop_the_gioi(d) if h[5] < goc + CAO + bac and h[6] > goc - 1]
    for n in d["npc"]:
        x, z, w, h, g, cao = n["chan"]
        hop.append((x, z, w, h, g, 0, cao, -1))
    san = np.full((k[3], k[2]), 0.0 if tang == "dat" else np.nan)
    for h in hop:
        if h[6] <= goc + bac and h[7] >= 0:
            q = o_trong(h, k)
            if q:
                o = san[q[0], q[1]]
                o[q[2]] = np.fmax(o[q[2]], h[6])
    chan = np.isnan(san)
    for h in hop:
        q = o_trong(h, k)
        if q:
            f = np.nan_to_num(san[q[0], q[1]], nan=goc)
            chan[q[0], q[1]] |= q[2] & (h[6] > f + 0.5) & (h[5] < f + CAO)
    return k, san, nd.distance_transform_edt(~chan) * O


def o_cua(k, x, z):
    return int((z - k[1]) / O), int((x - k[0]) / O)
