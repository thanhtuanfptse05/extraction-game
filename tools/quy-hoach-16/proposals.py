"""Cửa Hầm 04. Two scored alternatives that can be imported into the offline planner."""
import copy
import json
from playwright.sync_api import sync_playwright

from layout import source
from meshes import OUT, PLANNER

YARD = [89, 292]
SQUARE = [0, 80]
SOUTH = [-5, 357]
OLD_PAINT = [YARD, [76, 282], [55, 264]]
# A free detour instead of timing a line through the stack on the 04U road.
CLEAR_EXIT = [YARD, [67, 292], [57, 283], [55, 264]]
OLD_CARS = [[0, 329], [12, 341], [36, 350], [65, 354], [92, 354], [108, 349], [113, 339]]
OLD_GATE = [YARD, [88, 312], [88, 339], *OLD_CARS[4::-1], SOUTH]
SHORT = [YARD, [61, 309], [54, 318], [41, 333], [17, 336], SOUTH]
SEPARATE = [YARD, [58, 304], [31, 310], [2, 310], [-6, 326], SOUTH]
CARS_B = [[8, 352], [8, 349], [16, 344], *OLD_CARS[2:]]
REAR = [103, 228 + 2 * 21 / 74]
BYPASS = [[-55, 141], [-56, 166], [-29, 172], [-7, 200], [16, 195], [23 + 32*21/53, 207]]
MARKET = [YARD, [97, 276], [97.75, 246], REAR]


def midpoint(route, index, ratio):
    a, b = route[index:index+2]
    return [x + (y-x)*ratio for x, y in zip(a, b)]


def option(label):
    doc = copy.deepcopy(source()[0])
    doc["tab"] = 3
    plan = doc["plans"][3]
    plan["view"] = dict(x=0, y=0, z=0)
    if label == "04":
        return doc
    roads = plan["roads"]
    assert roads[4]["points"][0] == CLEAR_EXIT[-1]
    roads[4]["points"][-2:-2] = [BYPASS[-1]]
    roads[19]["points"][3:] = [[55, 264]]
    roads[21]["points"].insert(1, REAR)
    roads[2]["points"] = [SQUARE, [63, 70], [231, 65], [349, 82], [390, 74], [390, 19]]
    roads[19]["points"][0] = [77, 70 - 14*5/168]
    roads[18]["points"][0] = [231, 65]
    # The painted yard is already surfaced. End the paving at its approaches.
    roads[5]["points"] = OLD_CARS[:-1]
    if label == "B":
        south = next(parent for parent in plan["items"] if parent.get("name") == "Sân tiếp tế cổng Nam")
        cistern = next(c for c in south["kids"] if c["k"] == "unit_cistern")
        cistern["y"] -= 6
        # Fork before the closed gate. Avoid a third paint layer underneath the two lanes.
        roads[0]["points"][:2] = [SEPARATE[-2]]
        roads[5]["points"] = CARS_B[:-1]
        roads[16]["points"][2:4] = [[-456, 193], [-401, 199]]
    south_path = SHORT if label == "A" else SEPARATE
    for name, points, width in [
        ("Lối ra sân tập kết", [midpoint(CLEAR_EXIT, 1, .5), *CLEAR_EXIT[2:]], 8),
        ("Lối sau kho", [midpoint(MARKET, 1, .36), *MARKET[2:]], 7),
        ("Lối tổ đội", BYPASS, 8),
        ("Lối đi bộ cổng Nam", [midpoint(south_path, 0, .8), *south_path[1:]], 6 if label == "A" else 8),
    ]:
        roads.append(dict(name=name, type="walk", width=width, points=points))
    return doc


def planner_check(files, template=PLANNER / "Quy-hoach-Cua-Ham.html"):
    with sync_playwright() as api:
        browser = api.chromium.launch()
        page = browser.new_page(viewport={"width": 1600, "height": 920})
        page.context.set_offline(True)
        page.on("dialog", lambda d: d.accept())
        page.goto(template.as_uri())
        result = {}
        for name, file in files.items():
            page.evaluate("window.originalPlan = plan()")
            page.set_input_files("#file", file)
            page.wait_for_function("plan() !== window.originalPlan", timeout=6000)
            data = page.evaluate("""() => ({
                plan: plan(), routes: analysis.routes.length, surface: analysis.routes.surface,
                free: analysis.free, issues: report(plan(), 3).issues, labels:callouts.length
            })""")
            expected = json.loads(file.read_bytes())["plans"][3]
            active = data.pop("plan")
            for k in ["roads", "items", "boundary", "power", "guides"]:
                assert expected[k] == active[k], (name, k)
            print(name, str(data)[:900])
            result[name] = data
        browser.close()
        return result


if __name__ == "__main__":
    files = {}
    for name in ("04", "A", "B"):
        file = OUT / f"bo-cuc-{name}.json"
        file.write_text(json.dumps(option(name), ensure_ascii=False), encoding="utf8")
        files[name] = file
    result = planner_check(files)
    assert all(not r["issues"] for r in result.values())
    (OUT / "checks.json").write_text(json.dumps(result, ensure_ascii=False), encoding="utf8")
