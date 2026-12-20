import os

os.environ["NUMBA_NUM_THREADS"] = "5"
os.environ["OPENBLAS_NUM_THREADS"] = "1"
import numpy as np, cv2, math, json
from numba import njit, prange
from pathlib import Path

cv2.setNumThreads(3)


@njit(cache=True, fastmath=True)
def raster(P, T, tex, colors, s, shadow):
    depth = np.ones((s, s), np.float32) * (-1.0e5)
    rgb = np.zeros((s, s, 3), np.uint8)
    faces = np.zeros((s, s), np.int32) - 1
    for i in range(len(P)):
        a, b, c = P[i]
        vx = b[0] - a[0]
        vy = b[1] - a[1]
        wx = c[0] - a[0]
        wy = c[1] - a[1]
        det = vx * wy - vy * wx
        if det >= -1.0e-8:
            continue
        left = max(0, math.ceil(min(a[0], b[0], c[0])))
        right = min(s - 1, math.floor(max(a[0], b[0], c[0])))
        top = max(0, math.ceil(min(a[1], b[1], c[1])))
        bot = min(s - 1, math.floor(max(a[1], b[1], c[1])))
        for y in range(top, bot + 1):
            for x in range(left, right + 1):
                u = ((x - a[0]) * wy - (y - a[1]) * wx) / det
                v = (vx * (y - a[1]) - vy * (x - a[0])) / det
                if u < -0.00002 or v < -0.00002 or v + u > 1.00002:
                    continue
                t = 1 - u - v
                z = t * a[2] + u * b[2] + v * c[2]
                if z <= depth[y, x]:
                    continue
                depth[y, x] = z
                if shadow:
                    continue
                faces[y, x] = i
                tx = int(tex.shape[1] * (T[i, 0, 0] * t + T[i, 1, 0] * u + T[i, 2, 0] * v))
                ty = 1023 - int(1024 * (T[i, 0, 1] * t + T[i, 1, 1] * u + T[i, 2, 1] * v))
                for j in range(3):
                    val = tex[ty, tx, j] * colors[i, j] + colors[i, 3]
                    rgb[y, x, j] = min(255, max(0, int(val + 0.5)))
    return depth, faces, rgb


@njit(cache=True, fastmath=True, parallel=True)
def ambient(z, ids, n, rays):
    s = len(z)
    ao = np.ones((s, s), np.float32)
    for y in prange(s):
        for x in range(s):
            i = ids[y, x]
            if i < 0:
                continue
            X, Y, Z = n[i]
            acc = 0.0
            center = z[y, x]
            for q in range(16):
                a = 0.0
                for l in range(6):
                    dx, dy = rays[q, l]
                    xx = dx + x
                    yy = dy + y
                    if xx >= s or xx < 0 or yy >= s or yy < 0:
                        continue
                    dz = z[yy, xx] - center
                    val = dx * X + dy * Y + dz * Z - 0.18
                    if val <= 0:
                        continue
                    r = math.sqrt(dx * dx + dy * dy + dz * dz)
                    f = max(0.0, 1 - r / (s * 0.21))
                    a = max(a, (val / r - 0.045) * f)
                acc += a
            ao[y, x] = max(0.46, 1 - acc / 16 * 1.14)
    return ao


@njit(cache=True, fastmath=True, parallel=True)
def finish(rgb, ao, ids, shadow):
    h = len(ids)
    s = len(ao)
    for y in prange(h):
        for x in range(h):
            for j in range(3):
                if ids[y, x] < 0:
                    rgb[y, x, j] = int(shadow[y, x])
                else:
                    rgb[y, x, j] = int(rgb[y, x, j] * ao[y, x] + 0.5)


def unit(x):
    return np.array(x) / np.linalg.norm(x)


def shadowmap(p, uv, tex, c, M, k, s, off):
    # Soft ground contact from the bottom-facing depth map, composited in linear order.
    L = 384
    sc = L / 1.52
    R = M[0]
    D = M[2]
    B = unit([D[0], D[1], 0])
    pos = p @ np.array([R, B, [0, 0, -1.0]]).T * sc
    pos[:, :, 0:2] += L / 2
    h = raster(pos, uv, tex, c, L, True)[0]
    mn = h.max()
    m = np.zeros((L, L), "f")
    for sr, ht, v in [(0.022, 0.052, 0.42), (0.051, 0.112, 0.27), (0.112, 0.23, 0.14)]:
        a = np.clip(1 - (mn - h) / (ht * sc), 0, 1)
        m += cv2.GaussianBlur(a, (0, 0), max(sr * sc, 1.0)) * v
    fz = -mn / sc - off
    mat = np.array(
        [
            [k / sc, 0, s / 2 - L / 2 * k / sc],
            [0, D[2] * k / sc, s * 0.49 - (D[2] * L / 2 / sc - fz * M[1, 2]) * k],
        ]
    )
    return 255.0 - cv2.warpAffine(m, mat, (s, s)) * 255.0


def shot(i, view="hero", size=384, aa=2, save=False):
    path = root / meta[i]["path"]
    data = np.load(cache / (i + ".npz"))
    bag = False
    p = data["pos"].astype("d")
    uv = data["uv"]
    n = data["nrm"][:, 0, :]
    tex = cv2.imread(str(path / "palette.png"))[:, :, ::-1].copy()
    az, el = {
        "hero": (20, 11),
        "front": (0, 7),
        "rear": (160, 14),
        "side": (80, 6),
        "top": (-8, 75),
    }[view]
    az, el = map(math.radians, (az, el))
    D = unit([math.sin(az) * math.cos(el), (1 if bag else -1) * math.cos(az) * math.cos(el), math.sin(el)])
    R = unit(np.cross([0, 0, 1], D))
    U = np.cross(D, R)
    M = np.array([R, -U, D])
    a = p @ M.T
    dims = np.ptp(a.reshape(-1, 3), axis=0)
    center = (a.min((0, 1)) + a.max((0, 1))) * 0.5 @ M
    p = (p - center) / max(dims[:2])
    s = size * aa
    k = s * 0.861
    a = p @ M.T * k
    a += np.array([(s - 1) * 0.5, (s - 1) * 0.49, 0])
    # hemispheric two-tone ambient with broad soft-box key and pale edge
    key = unit(-0.9 * R + 1.24 * D + np.array([0, 0, 1.32]))
    fill = unit(1.25 * R + 0.53 * D + np.array([0, 0, 0.35]))
    rim = unit(0.8 * R - 1.32 * D + np.array([0, 0, 1.22]))
    c = np.clip(n @ key, 0, 1)
    f = np.clip(n @ fill, 0, 1)
    r = np.clip(n @ rim, 0, 1)
    val = np.sqrt(0.39 + 0.127 * n[:, 2] + c * 0.92 + f * 0.29 + r * 0.87)
    spec = 6 * np.maximum(0, n @ unit(D + key)) ** 14 + 14 * r**4 + 3.0 * f**5
    colors = np.stack([val + c * 0.024, val, val + 0.034 * f + 0.038 * r - 0.025 * c, spec], 1).astype("f")
    z, ids, rgb = raster(a, uv, tex, colors, s, False)
    ss = min(730, s)
    Z = cv2.resize(z, (ss, ss), interpolation=cv2.INTER_NEAREST) * (ss / s)
    ID = cv2.resize(ids, (ss, ss), interpolation=cv2.INTER_NEAREST)
    rays = np.array(
        [
            [
                np.rint(unit([math.cos(q * math.pi / 8), math.sin(q * math.pi / 8)]) * max(1.45, l * ss))
                for l in [0.003, 0.008, 0.016, 0.029, 0.055, 0.095]
            ]
            for q in range(16)
        ],
        dtype="i",
    )
    oc = ambient(Z, ID, (n @ M.T).astype("f"), rays)
    oc = cv2.bilateralFilter(oc, 7, 0.095, 2)
    oc = cv2.resize(oc, (s, s), interpolation=cv2.INTER_LINEAR)
    floor = (
        shadowmap(p, uv, tex, colors, M, k, s, 0.027)
        if view in ("hero", "rear", "side", "front")
        else np.full((s, s), 255.0, "f")
    )
    finish(rgb, oc, ids, floor)
    out = cv2.resize(rgb, (size, size), interpolation=cv2.INTER_AREA)
    out = out[:, :, ::-1]
    dest = review / view
    dest.mkdir(exist_ok=True, parents=True)
    cv2.imwrite(str(dest / (i + ".png")), out, [cv2.IMWRITE_PNG_COMPRESSION, 4])
    if save:
        cv2.imwrite(str(path / "preview.png"), out, [cv2.IMWRITE_PNG_COMPRESSION, 5])


if __name__ == "__main__":
    import argparse

    parser = argparse.ArgumentParser()
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--cache", type=Path, required=True)
    parser.add_argument("--review", type=Path, required=True)
    parser.add_argument("--views", default="front,hero,rear,side,top")
    parser.add_argument("--size", type=int, default=420)
    parser.add_argument("--save", action="store_true")
    args = parser.parse_args()
    root = args.out
    cache = args.cache
    review = args.review
    meta = {f.stem: json.loads(f.read_text()) for f in sorted(cache.glob("A*.json"))}
    for i in meta:
        for view in args.views.split(","):
            save = args.save and view == "hero"
            shot(i, view, 1152 if save else args.size, 2, save)
        print(i, flush=True)
