"""Dò hòm của lớp game đứng không vững: lơ lửng, chìm, hay thò khỏi mặt đỡ (bàn, sàn, đất). Có lỗi thì thoát với mã 1.

    MAP_KIT_BLEND=<thư mục .blend> python3 -I do_hom.py

Mỗi hòm (và mẫu cấp 4 ở chỗ ứng viên hòm cấp 4) bắn tia thẳng xuống từ 5 điểm của đáy; mặt đỡ là đất phẳng y = 0 hoặc món đồ ngay dưới.
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import do_xuyen as dx  # noqa: E402
import numpy as np  # noqa: E402
from mathutils.bvhtree import BVHTree  # noqa: E402

LECH = 0.2  # đáy hòm cách mặt đỡ quá chừng này là lơ lửng hay chìm


def main():
    s = dx.nap()
    j = json.load(open(os.path.join(HERE, "..", "dung", "du-lieu", "dung.json")))
    mon = [m for ds in j["phan"].values() for m in ds]
    R = {n: float(np.hypot(v[:, 0], v[:, 1]).max()) for n, (v, _) in s.items()}
    cay = {}

    def bvh(i):
        if i not in cay:
            n, x, z, rot, y = mon[i][:5]
            v, t = s[n]
            v = v * j["co"].get(n, 1)
            c, k = math.cos(math.radians(rot)), math.sin(math.radians(rot))
            cay[i] = BVHTree.FromPolygons(np.stack([x + v[:, 0] * c - v[:, 1] * k, -z + v[:, 0] * k + v[:, 1] * c, y + v[:, 2]], 1).tolist(), t.tolist())
        return cay[i]

    loi = so = 0
    for ten, ds in dx.lop_game():
        if not ten.startswith("hòm"):
            continue
        for n, x, z, rot, y in ds:
            so += 1
            v = s[n][0][:8]  # thân hòm, bỏ nắp lúc mở (hom_mau.khoi)
            day = v[:, 2].min()
            p = v[v[:, 2] < day + 0.15]
            (x0, y0), (x1, y1) = p[:, :2].min(0) + 0.15, p[:, :2].max(0) - 0.15
            c, k = math.cos(math.radians(rot)), math.sin(math.radians(rot))
            gan = [i for i, m in enumerate(mon) if math.hypot(m[1] - x, m[2] - z) < R[m[0]] + 3]
            khe = []
            for a, b in ((0, 0), (x0, y0), (x0, y1), (x1, y0), (x1, y1)):
                q = (x + a * c - b * k, -z + a * k + b * c, y + 0.6)
                cao = [0.0] + [h[0][2] for h in (bvh(i).ray_cast(q, (0, 0, -1), 20) for i in gan) if h[0]]
                khe.append(y - max(cao))
            xau = [round(g, 2) for g in khe if abs(g) > LECH]
            if len(xau) > 1:  # một điểm trúng khe ván hay mép luống thì vẫn vững
                loi += 1
                print("%s %s (%.1f, %.1f) cao %.2f: khe %s" % (ten, n, x, z, y, xau))
    print("hòm đứng không vững: %d trong %d" % (loi, so))
    return loi > 0


if __name__ == "__main__":
    sys.exit(main())
