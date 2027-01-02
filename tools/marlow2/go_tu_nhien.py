"""Bẻ sống gò Marlow 2 trong biên đã duyệt. Chạy từ gốc sau dia_hinh.py."""
import json
import os
from pathlib import Path

os.environ["OPENBLAS_NUM_THREADS"] = "1"
import numpy as np
import shapely as sh
from scipy.optimize import minimize
from scipy.spatial import Delaunay, distance

from mau_dia_hinh import ROOT, color, grass, mix, native, rgb, load

LIMIT = .317  # Chừa sai số lắp WedgePart dưới 18 độ.
PLAN = Path("../Ban-2D/Ho-Marlow-2-Dia-hinh/kiem-tra/go.json")


def grade(points, faces):
    edges = points[faces[:, 1:]] - points[faces[:, 0], None]
    return np.linalg.inv(edges) @ np.array([[-1, 1, 0], [-1, 0, 1]])


def fit(points, faces, target, fixed, top, height):
    """Giữ nguyên chân và đỉnh, hiệu chỉnh ít nhất để hãm dốc từng mặt."""
    g = grade(points, faces)

    def gradient(y):
        return np.einsum("ijk,ik->ij", g, y[faces])

    def margin(y):
        return LIMIT**2 - (gradient(y)**2).sum(axis=1)

    def jac(y):
        d = np.zeros((len(g), len(y)))
        d[np.arange(len(g))[:, None], faces] = -2*np.einsum("ij,ijk->ik", gradient(y), g)
        return d

    bounds = [(0, 0) if i in fixed else (.035*height, .966*height) for i in range(len(points))]
    bounds[top] = (height, height)
    result = minimize(lambda y: ((y-target)**2).sum(), target, jac=lambda y: 2*(y-target),
                      method="SLSQP", bounds=bounds, options={"maxiter": 65, "ftol": 1e-8},
                      constraints={"type": "ineq", "fun": margin, "jac": jac})
    if result.success and min(margin(result.x)) > -1e-6:
        return result.x


def form(h, seed):
    rng = np.random.default_rng(seed)
    rand = rng.uniform
    center = np.array([h["x"], h["z"]])
    axes = np.array([h["a"], h["b"]])
    H = h["h"]
    theta = np.radians(h["yaw"])
    rotate = np.array([[np.cos(theta), np.sin(theta)], [-np.sin(theta), np.cos(theta)]])
    frame = np.diag(axes) @ rotate
    contour = np.array(h["shape"])
    original = sh.Polygon(contour)
    n = int(rng.integers(14, 18))
    # Chừa mũi đất vươn ra ở giữa các vết lõm, không chia múi đều.
    ix = np.rint((np.arange(n)+rand(-.23, .23, n))*len(contour)/n).astype(int)
    ix = (ix+rng.integers(len(contour))) % len(contour)
    radial = rand(.93, .997, n)
    for k in (0, n//3, 2*n//3):
        radial[k] -= rand(.12, .255)
        radial[k+1] -= rand(.015, .08)
    boundary = center + (contour[ix]-center)*radial[:, None]
    poly = sh.Polygon(boundary)
    if not original.covers(poly) or not poly.is_valid:
        return
    # Sống uốn qua một yên thấp, đầu kia tách thành gò phụ và thềm ngang.
    sign = rng.choice([-1, 1], 2)
    spine = np.array([[rand(.19, .41), rand(-.16, .15)], [rand(-.13, .00), rand(.09, .24)],
                      [rand(-.54, -.33), rand(.00, .28)], [rand(-.36, .21), rand(-.60, -.37)]])
    spine *= sign
    anchors = center + spine @ frame
    if not sh.contains_xy(poly, *anchors.T).all() or poly.boundary.distance(sh.Point(anchors[0])) < H/LIMIT:
        return
    points = np.vstack((boundary, anchors))
    choices = center + rand(-1.1, 1.1, (480, 2)) @ frame
    choices = choices[sh.contains_xy(poly, *choices.T)]
    # Rải điểm bên trong cách nhau, không xếp thành vành.
    candidates = choices[sh.distance(sh.points(choices), poly.boundary) > axes[1]*.138]
    gaps = distance.cdist(candidates, points).min(axis=1)
    for _ in range(int(rng.integers(16, 20))):
        p = candidates[np.argmax(gaps*rand(.68, 1.03, len(gaps)))]
        points = np.vstack((points, p))
        gaps = np.minimum(gaps, np.linalg.norm(candidates-p, axis=1))
    points = np.round(points, 4)
    surface = sh.Polygon(points[:n])
    if not original.covers(surface):
        return
    faces = Delaunay(points).simplices
    faces = faces[sh.covers(surface, sh.polygons(points[faces]))]
    if len(faces) != 2*len(points)-n-2:
        return
    p = (points-center) @ np.linalg.inv(frame)
    widths = [[rand(.37, .62), rand(.37, .61)], [.35, .43],
              [rand(.25, .43), rand(.28, .44)], [.37, .30]]
    strengths = [1., rand(.43, .77), rand(.59, .89), rand(.29, .55)]
    lobes = [s*np.exp(-(((p-u)/w)**2).sum(axis=1)) for u,w,s in zip(spine, widths, strengths)]
    y = np.max(lobes, axis=0)
    y = H*np.clip(y + rand(-.095, .095, len(y)), .055, 1.)
    y[:n], y[n:n+4] = 0, np.array(strengths)*H
    y = fit(points, faces, y, range(n), n, H)
    if y is None:
        return
    faces = faces[y[faces].max(axis=1) > 0]
    y = np.round(y, 4)
    slope = np.linalg.norm(np.einsum("ijk,ik->ij", grade(points, faces), y[faces]), axis=1)
    assert max(slope) < np.tan(np.radians(18))
    assert np.isclose(y.max(), H) and (y >= 0).all()
    verts = np.column_stack((points[:,0], np.round(y-.11, 4), points[:,1]))
    # Không nhận tam giác có nửa nêm mảnh dưới giới hạn kích thước của Studio.
    t = verts[faces]
    lengths = np.sort(np.linalg.norm(t-np.roll(t, 1, axis=1), axis=2), axis=1)
    lo, mid, hi = lengths.T
    if min((lo**2+hi**2-mid**2)/(2*hi)) < .03:
        return
    return verts, faces, n, np.degrees(np.arctan(max(slope)))


def paint(verts, faces, n, H):
    ground = []
    coast = []
    for p, q in zip(verts[:n], np.roll(verts[:n], -1, axis=0)):
        samples = [grass(x,z) for x,_,z in (mix(p,q,u) for u in (.09, .33, .50, .67, .91))]
        ground.append(np.mean([c if native(c) else color("co_dam") for c in samples], axis=0))
        coast.append(np.mean(samples, axis=0))
    mean = np.mean(ground, axis=0)
    pine = mix(color("thong_dam"), color("thong_sang"), .34)
    centers = verts[faces].mean(axis=1)
    edges = (verts[:n]+np.roll(verts[:n], -1, axis=0))/2
    nearest = np.argmin(distance.cdist(centers, edges), axis=1)
    out = []
    for f, pos, j in zip(faces, centers, nearest):
        u = np.clip(((pos[1]+.11)/H-.05)/.93, 0, 1)
        w = (.64+.13*(H-2)/1.2)*u
        turf = mix(ground[j], mean, .65*u)
        # Chân chạm cát lấy đúng màu mép đó. Rút dần màu cát lên sườn.
        d = np.linalg.norm((edges-pos)[:, [0,2]], axis=1)
        edge = np.average(np.array(coast)-ground, weights=1/(1+d**3), axis=0)
        if np.count_nonzero(f < n) == 2:
            i, k = f[f < n]
            boundary = i if (i+1) % n == k else k
            edge = coast[boundary]-ground[boundary]
        turf += edge*max(0, 1-(u/.56)**1.4)
        shade = mix(turf, pine, w)*(1-.014*u)
        out.append([*(f+1).tolist(), rgb(shade)])
    luma = np.array([np.dot(list(bytes.fromhex(a[-1])), [.2126,.7152,.0722]) for a in out])
    assert luma[centers[:,1].argsort()[-6:]].mean() < luma[centers[:,1].argsort()[:6]].mean()
    return out


def build():
    hills = []
    plan = json.loads(PLAN.read_text(encoding="utf-8-sig"))
    assert len(plan) == 87
    for h, row in zip(plan, load("hills"), strict=True):
        assert row[:3] == [h["id"], h["x"], h["z"]] and row[-1] == h["h"]
        for attempt in range(250):
            result = form(h, 20270102+int(h["id"][1:])*1000+attempt)
            if result is not None:
                break
        assert result is not None, h["id"]
        v, f, n, slope = result
        # Các hộp bao nêm gặp nhau ở cạnh chéo. Kiểm trực tiếp hình chiếu
        # và chân gò để phân biệt giao hộp với chồng mặt thật.
        faces = sh.polygons(v[f][:, :, [0, 2]])
        outline = sh.union_all(faces)
        assert outline.geom_type == "Polygon" and not outline.interiors, h["id"]
        assert abs(outline.area - sh.area(faces).sum()) < .0001, h["id"]
        assert sh.Polygon(h["shape"]).covers(outline), h["id"]
        rim = set(outline.exterior.coords)
        assert all(y == -.11 for x,y,z in v if (x,z) in rim), h["id"]
        hills.append(dict(id=h["id"], verts=v.tolist(), peak=v[n].tolist(),
                          faces=paint(v, f, n, h["h"]), slope=round(float(slope), 3)))
    print(len(hills), "hills", sum(2*len(h["faces"]) for h in hills), "wedges",
          max(h["slope"] for h in hills), "degrees")
    (ROOT/"organic.json").write_text(json.dumps(hills, separators=(",", ":")), encoding="utf8")


if __name__ == "__main__":
    build()
