"""Build the self-contained 2D comparison with actual Blender renders and measured trips."""
import base64
import json
from pathlib import Path

from playwright.sync_api import sync_playwright

from meshes import OUT, REPORT

REPORT.mkdir(exist_ok=True, parents=True)
data = json.loads((OUT / "measure.json").read_bytes())
for opt, result in data.items():
    plan = json.loads((OUT / f"bo-cuc-{opt}.json").read_bytes())["plans"][3]
    result.update(boundary=plan["boundary"], roads=plan["roads"])
page = Path(__file__).with_name("review.html").read_text(encoding="utf8")
for key, name in [("TOP", "top"), ("TANK", "cistern")]:
    page = page.replace(f"__{key}__", base64.b64encode((OUT / f"{name}.png").read_bytes()).decode())
target = REPORT / "So-sanh.html"
target.write_text(page.replace("__DATA__", json.dumps(data, ensure_ascii=False).replace("<", r"\u003c")),
                  encoding="utf8", newline="\n")
for key, name in [("yard", "San-xe"), ("market", "Cho"), ("plaza", "Quang-truong"),
                  ("view-fork", "Re-cong"), ("view-exit", "Loi-ra"),
                  ("view-square", "Nhin-ham"), ("view-rear", "Sau-cho")]:
    (REPORT / (name + ".png")).write_bytes((OUT / (key + ".png")).read_bytes())

with sync_playwright() as api:
    browser = api.chromium.launch()
    page = browser.new_page(viewport={"width": 1440, "height": 940})
    page.context.set_offline(True)
    errors = []
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.goto(target.as_uri())
    page.wait_for_function("window.ready", timeout=5000)
    page.screenshot(path=REPORT / "Tong-the.png", full_page=True)
    for idx in range(6):
        page.locator(".trip button").nth(idx).click()
        for opt in ("04", "A", "B"):
            page.click(f'button[data-plan="{opt}"]')
            assert page.evaluate("variant") == opt and page.evaluate("selected") == idx
            assert page.evaluate("document.body.scrollWidth<=innerWidth")
    page.screenshot(path=REPORT / "Cong-Nam.png", full_page=True)
    page.set_viewport_size(dict(width=390, height=844))
    page.click("#reset")
    assert page.evaluate("document.body.scrollWidth<=innerWidth && selected===-1")
    page.screenshot(path=OUT / "phone.png", full_page=True)
    page.click("summary")
    page.wait_for_function("Array.from(document.images).every(m=>m.naturalWidth>0)", timeout=5000)
    assert not errors, errors
    print("OK · 18 comparisons, desktop + mobile, offline")
    browser.close()
