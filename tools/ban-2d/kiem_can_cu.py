"""Kiểm độc lập bản 2D của căn cứ: khung lưới đọc từ place có khớp mô hình gốc của bàn quy hoạch đặt đúng chỗ không.

    python3 tools/ban-2d/kiem_can_cu.py <Quy-hoach-Cua-Ham.html> <đọc-studio.json>

Mỗi món: lấy đỉnh mô hình GLB, đặt theo vị trí và góc của bản 2D, rồi so hộp bao với hộp bao các khối lưới của món trong place.
"""
import base64
import collections
import gzip
import json
import math
import os
import struct
import sys

import numpy as np
from scipy.spatial import ConvexHull

from tao_can_cu import lay

RA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "docs", "design", "map-moi", "ban-2d", "can-cu.json")
KIEU = {5126: "<f4", 5123: "<u2", 5125: "<u4", 5122: "<i2", 5121: "u1", 5120: "i1"}


def ma_tran(n):
    if "matrix" in n:
        return np.array(n["matrix"]).reshape(4, 4).T
    M = np.eye(4)
    if "rotation" in n:
        x, y, z, w = n["rotation"]
        M[:3, :3] = [[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]]
    M[:3, :3] = M[:3, :3] * np.array(n.get("scale", [1, 1, 1]))
    M[:3, 3] = n.get("translation", [0, 0, 0])
    return M


def bao_loi(d):
    """Bao lồi mặt bằng (x, z) của một mô hình GLB."""
    b = base64.b64decode(d)
    b = gzip.decompress(b) if b[:2] == b"\x1f\x8b" else b
    n = struct.unpack("<I", b[12:16])[0]
    j, B, o = json.loads(b[20:20 + n]), b[28 + n:], []

    def dinh(i):
        a = j["accessors"][i]
        v = j["bufferViews"][a["bufferView"]]
        k, t = v.get("byteOffset", 0) + a.get("byteOffset", 0), np.dtype(KIEU[a["componentType"]])
        r = np.ndarray((a["count"], 3), t, B, k, (v.get("byteStride") or t.itemsize * 3, t.itemsize)).astype(float)
        return r * ({5122: 1 / 32767, 5123: 1 / 65535}.get(a["componentType"], 1) if a.get("normalized") else 1)

    def di(i, M):
        n = j["nodes"][i]
        M = M @ ma_tran(n)
        for p in j["meshes"][n["mesh"]]["primitives"] if "mesh" in n else []:
            o.append(((M[:3, :3] @ dinh(p["attributes"]["POSITION"]).T).T + M[:3, 3])[:, [0, 2]])
        for c in n.get("children", []):
            di(c, M)

    for r in j["scenes"][0]["nodes"]:
        di(r, np.eye(4))
    v = np.concatenate(o)
    return v[ConvexHull(v).vertices]


def quay(v, a):
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    return np.stack([v[:, 0] * c - v[:, 1] * s, v[:, 0] * s + v[:, 1] * c], 1)


def main(ban, doc):
    mau = {k: v if isinstance(v, str) else v.get("glb") or v.get("data") or next(iter(v.values())) for k, v in lay(open(ban, encoding="utf8").read(), "models").items()}
    P, nhom, co, kq = json.load(open(RA)), collections.defaultdict(list), {}, []
    for r in json.load(open(doc))["khoi"]:
        if r[0] and r[1] != "Lighting" and not r[10]:
            nhom[r[0]].append(r)
    for m in P["mon"]:
        if m[0] not in co:
            co[m[0]] = bao_loi(mau[m[0]])
        tot = None
        # lưới nướng theo trục map, theo trục món hoặc theo trục của món gốc đã nhân bản: thử từng trục có mặt
        for goc in {0, m[3]} | {round(r[6] % 90, 3) for r in nhom[m[6]]}:
            hop = [(quay(np.array([[r[3], r[5]]]), -goc)[0], (r[7], r[9]) if round((r[6] - goc) / 90) % 2 == 0 else (r[9], r[7]))
                   for r in nhom[m[6]] if min((r[6] - goc) % 90, 90 - (r[6] - goc) % 90) < 0.01]
            if not hop:
                continue
            v = quay(co[m[0]], m[3] - goc) + quay(np.array([[m[1], m[2]]]), -goc)[0]
            q = [*np.min([c - np.array(s) / 2 for c, s in hop], 0), *np.max([c + np.array(s) / 2 for c, s in hop], 0)]
            e = [float(a - b) for a, b in zip(q, [*v.min(0), *v.max(0)])]
            if tot is None or max(map(abs, e)) < tot[0]:
                tot = (max(map(abs, e)), m[0], e)
        kq.append(tot)
    assert all(kq), "có món không có khối lưới nào để so"
    # món bị dời thì hai cạnh đối nhau cùng lệch một chiều; chỉ một cạnh lệch là hình bị gọt bớt, không phải bị dời
    doi = [(m, round((e[0] + e[2]) / 2, 3), round((e[1] + e[3]) / 2, 3)) for s, m, e in kq if any(e[k] * e[k + 2] > 0 and min(abs(e[k]), abs(e[k + 2])) > 0.02 for k in (0, 1))]
    print("món", len(kq), "| khung khớp dưới 0,001 stud:", sum(k[0] < 0.001 for k in kq), "| bị dời:", doi)
    for s, m, e in sorted(kq, reverse=True)[:12]:
        print("%-22s %s" % (m, [round(v, 3) for v in e]))


if __name__ == "__main__":
    main(*sys.argv[1:3])
