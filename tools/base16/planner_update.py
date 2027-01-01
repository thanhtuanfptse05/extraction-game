"""Update only the requested HTML, keeping the user's previous planner and storage."""
import hashlib
import os
import shutil
import sys

from playwright.sync_api import sync_playwright
from terrain import ROOT, QH, read

sys.path.insert(0, str(ROOT / "tools/quy-hoach-16"))
from meshes import PLANNER

target = PLANNER / "Quy-hoach-Cua-Ham.html"
backup = PLANNER / "Quy-hoach-Cua-Ham-truoc-16B.html"
source = QH / "Cua-Ham-16B.html"


def digest(path):
    with path.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()


def check(path):
    with sync_playwright() as api:
        browser = api.chromium.launch()
        page = browser.new_page(viewport={"width": 1600, "height": 920})
        page.context.set_offline(True)
        page.goto(path.as_uri())
        assert page.evaluate("tab===3 && analysis.issues.length===0 && callouts.length===11")
        assert page.evaluate("plan().items") == read(QH / "bo-cuc-B.json")["plans"][3]["items"]
        assert page.evaluate("plan().roads") == read(QH / "bo-cuc-B.json")["plans"][3]["roads"]
        print(path.name, page.evaluate("[storeKey,analysis.routes.surface,plan().roads.length]"))
        page.reload()
        assert page.evaluate("plan().roads.length===30 && !showPower")
        browser.close()


if __name__ == "__main__":
    check(source)
    if not backup.exists():
        assert digest(target) != digest(source)
        shutil.copy2(target, backup)
    if digest(target) != digest(source):
        assert digest(target) == digest(backup), "The planner has newer edits"
        tmp = target.with_suffix(".16B.tmp")
        shutil.copy2(source, tmp)
        assert digest(tmp) == digest(source)
        os.replace(tmp, target)
    check(target)
    print(digest(target), digest(backup))
