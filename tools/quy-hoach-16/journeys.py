"""Screen the same landmark journeys on the current 04 layout and both alternatives."""
import json
import math
from collections import Counter

import numpy as np
from shapely import LineString
from skimage.graph import route_through_array

from layout import SCALE, clearance, placed, px, rotation, screen, source, world
from meshes import OUT, write_csv
from proposals import BYPASS, CARS_B, CLEAR_EXIT, MARKET, OLD_CARS, OLD_GATE, OLD_PAINT, REAR, SEPARATE, SHORT, SOUTH, YARD

WALK_SPEED = 12
RADII = (1.5, 2.0)


def trips(label, plan):
    roads = [r["points"] for r in plan["roads"]]
    arrival = CLEAR_EXIT[:-1] + roads[4] + [[0, 80]]
    to_hall = arrival + [[0, 24]]
    to_shops = arrival + roads[2][1:2] + [roads[19][0], [79, 147]]
    to_range = roads[1] + roads[1][::-1][1:] + roads[2][1:]
    if label == "04":
        to_rear = CLEAR_EXIT[:-1] + roads[19][::-1][:3] + [REAR]
        rally = roads[3][::-1] + arrival[::-1][1:]
        gate = OLD_GATE
    else:
        to_rear = MARKET
        rally = BYPASS + [[55, 239]] + CLEAR_EXIT[::-1]
        gate = SHORT if label == "A" else SEPARATE
    return {"Sân xe → quảng trường → hầm": to_hall,
            "Sân xe → quảng trường → chợ": to_shops,
            "Sân xe → sau chợ": to_rear,
            "Quảng trường → chỉ huy → trường bắn": to_range,
            "Quán rượu → sân xe": rally,
            "Sân xe → cổng Nam": gate}


def sample(path, step):
    points = []
    directions = []
    for a, b in zip(path, path[1:]):
        length = math.dist(a, b)
        if not length:
            continue
        n = math.ceil(length / step)
        points.append(np.linspace(a, b, n+1))
        directions.append(np.tile((np.array(b) - a) / length, (n+1, 1)))
    return np.vstack(points), np.vstack(directions)


def values(field, pts):
    coords = px(pts)
    return field[coords[..., 1], coords[..., 0]]


def view_test(path, eye):
    # Sample the game's 4-stud boom with a 1.25-stud right shoulder.
    # Level camera, right shoulder in both travel directions and +/- 30 degrees.
    pos, forward = sample(path, 2)
    blocked = count = 0
    for heading in (0, 30, -30, 180, 150, 210):
        direction = forward @ rotation(heading).T
        right = direction @ rotation(90).T
        offset = right*1.25 - direction*4
        ray = pos[:, None, :] + np.linspace(0, 1, 20)[None, :, None]*offset[:, None, :]
        blocked += int((values(eye, ray).min(axis=1) < .4).sum())
        count += len(pos)
    return blocked, count


def stats(path, body, eye, lane):
    samples, _ = sample(path, .25)
    distances = values(body, samples)
    blocked, count = view_test(path, eye)
    line = LineString(path)
    return dict(length=round(line.length, 2), seconds=round(line.length/WALK_SPEED, 2),
                clearance=round(float(distances.min()), 2), camera_blocked=blocked, camera_samples=count,
                lane=round(line.intersection(lane).length, 2), points=path)


def grid_distance(field, start, end):
    # A control independent of road markings. Half-stud grid, walkable cells only.
    lo = px([-40, 222])
    hi = px([160, 370])
    cost = np.where(field[lo[1]:hi[1]:2, lo[0]:hi[0]:2] >= 2., 1., np.inf)
    endpoints = [tuple(((px(pt)-lo)//2)[::-1]) for pt in (start, end)]
    chain, total = route_through_array(cost, *endpoints, fully_connected=True, geometric=True)
    points = world(np.asarray(chain)[:, ::-1]*2+lo)
    assert values(field, points).min() >= 2
    return round(total * 2 / SCALE, 2)


def tables(plan, base):
    lib = source()[1]
    old = {i["id"]: i for i in placed(base)}
    rows, sockets = [], []
    for item in placed(plan):
        key = item["k"]
        spec = lib[key]
        prev = old[item["id"]]
        moved = prev["y"] != item["y"]
        rows.append(dict(id=item["id"], model=key, name=spec["name"], X=item["x"], Z=item["y"],
                         yaw=item["a"], width=spec["w"], depth=spec["d"], height=spec["h"],
                         reason="Dịch bồn 6 stud về bắc để mở lối cổng" if moved else "Giữ bố cục 04"))
        if "ports" in spec and key != "post":
            ends = np.asarray(spec["ports"]) @ rotation(item["a"]).T + [item["x"], item["y"]]
            sockets.append(dict(id=item["id"], model=key, startX=ends[0, 0], startZ=ends[0, 1],
                                endX=ends[1, 0], endZ=ends[1, 1], length=math.dist(*ends)))
    assert len(rows) == len(old) == 282
    assert len(sockets) == 91
    ends = Counter((round(r[x], 3), round(r[z], 3)) for r in sockets for x, z in
                   (("startX","startZ"), ("endX","endZ")))
    assert len(ends) == 92 and all(n == (1 if z == 0 else 2) for (_, z), n in ends.items())
    write_csv(OUT / "vi-tri-B.csv", rows)
    write_csv(OUT / "tuong.csv", sockets)


def run():
    checks = json.loads((OUT / "checks.json").read_bytes())
    summary, routes, roads, visits = {}, [], [], []
    base = source()[0]["plans"][3]
    for label in ("04", "A", "B"):
        plan = json.loads((OUT / f"bo-cuc-{label}.json").read_bytes())["plans"][3]
        assert not checks[label]["issues"]
        nodes = list(placed(plan))
        assert sum(i["k"] == "unit_raised_bed" for i in nodes) == 9
        assert [len(h["kids"]) for h in plan["items"] if h.get("hall")] == [16, 16]
        assert [i["k"] for i in nodes if i.get("returnPoint")] == ["cars04t"]
        if label != "A":
            body, eye = map(clearance, screen(plan))
        if label == "B":
            tables(plan, base)
        car_path = CARS_B if label == "B" else OLD_CARS
        lane = LineString(car_path).buffer(plan["roads"][5]["width"]/2)
        result = {}
        for name, path in trips(label, plan).items():
            row = stats(path, body, eye, lane)
            result[name] = row
            routes.append(dict(plan=label, journey=name, **row))
        for road in plan["roads"]:
            path = road["points"]
            record = stats(path, body, eye, lane)
            roads.append(dict(plan=label, name=road["name"], type=road["type"], width=road["width"], **record))
        print(label, "critical", min(row["clearance"] for row in roads if row["plan"] == label))
        print("vehicle clearance", LineString(car_path).distance(LineString(list(result.values())[-1]["points"])))
        gate = list(result.values())[-1]
        for name, row in result.items():
            print(name, row["length"], row["clearance"], row["camera_blocked"], row["lane"])
        summary[label] = dict(trips=result, gate_grid=grid_distance(body, YARD, SOUTH),
                              rear_grid=grid_distance(body, YARD, REAR), lane=car_path)
        for name, path in (("04U", OLD_PAINT), ("Sân xe", CLEAR_EXIT), ("Cổng", SEPARATE)):
            visits.append(dict(plan=label, path=name, **stats(path, body, eye, lane)))
        assert min(r["clearance"] for r in result.values()) >= max(RADII)
        assert all(r["clearance"] >= max(RADII) for r in roads if r["plan"] == label)
        if label == "B":
            assert gate["lane"] == 0
            assert LineString(car_path).distance(LineString(gate["points"])) >= 12
            assert not any(row["camera_blocked"] for row in result.values())
            for row in roads:
                if row["plan"] == label:
                    assert not row["camera_blocked"], row
                    assert row["clearance"] >= row["width"]/2, row
    write_csv(OUT / "hanh-trinh.csv", routes)
    write_csv(OUT / "tim-duong.csv", roads)
    write_csv(OUT / "loi-ra.csv", visits)
    (OUT / "measure.json").write_text(json.dumps(summary, ensure_ascii=False), encoding="utf8")


if __name__ == "__main__":
    run()
