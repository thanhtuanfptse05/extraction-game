"""Keep 16B layout, user saves and the original V3 files. Align only the export of the perimeter."""
import base64
import gzip
import json
import os
import shutil
import sys
import zipfile
from pathlib import Path

import numpy as np
import trimesh
from playwright.sync_api import sync_playwright
from scipy.spatial import cKDTree

ROOT = Path(__file__).resolve().parents[3]
sys.path[:0] = [str(ROOT / "tools/base16"), str(ROOT / "tools/quy-hoach-16")]
from meshes import OUT, PLANNER, BASE, arrays, pack, unpack, quality
from planner import embed
from planner_update import check, digest

STEM = "Cua-Ham-16B-16.03"
TARGET = PLANNER / "Quy-hoach-Cua-Ham.html"
OLD = PLANNER / "Quy-hoach-Cua-Ham-truoc-16.03.html"
PREVIOUS = "76cfb1ab13c42e9d19abf34db4b115cf6bbb780386af232fe01ac840a30f7dc3"


def field(page, key):
    marker = f'<script type="application/json" id="{key}">'
    first = page.index(marker) + len(marker)
    return json.loads(page[first:page.index("</script>", first)])


def align(key, blob):
    d, b = unpack(blob)
    a, f = arrays(d, b, 0)
    v = a["POSITION"].copy()
    if key == "tower":
        # Only the two light brackets differ from 04M. Preserve planner colours.
        brackets = ((abs(abs(v[:, 0] + 3.805) - 1.19) < .121)
                    & (abs(v[:, 1] - 18.07) < .771) & (abs(v[:, 2] - 5.12) < .186))
        assert brackets.sum() == 16
        v[brackets, 2] += .103
        doc, data = unpack((BASE / "assets/export/environment/prop_04m/Can-Cu-04M.glb").read_bytes())
        m, t = arrays(doc, data, doc["nodes"][44]["mesh"])
        original = m["POSITION"][t].mean(1)
        new = v[f].mean(1)
        assert len(new) == len(original) == 3628
        for x, y in ((new, original), (original, new)):
            assert cKDTree(x).query(y)[0].max() < .002
        a["POSITION"] = v
    else:
        assert key == "gate" and len(f) == 1840
        # Same recessed backing strip as the Studio Part, in the centred planner frame.
        bar = trimesh.creation.box(extents=(.18, 12, .5))
        bar.apply_translation([0, 6, -.59])
        a["POSITION"] = np.vstack([v, bar.vertices]).astype("<f4")
        color = np.rint((np.array([54, 57, 59]) / 255) ** 2.2 * 255)
        a["COLOR_0"] = np.vstack([a["COLOR_0"], np.tile([*color, 255], (8, 1))]).astype("u1")
        f = np.vstack([f, bar.faces + len(v)]).astype("<u4")
    result = pack(d, [(a, f)])
    doc, data = unpack(result)
    attr, faces = arrays(doc, data, 0)
    report = quality(attr, faces)
    assert report["zero"] == report["boundary"] == report["shared_over_2"] == 0
    assert np.allclose(np.ptp(v, 0), np.ptp(attr["POSITION"], 0))
    print(key, len(faces), report)
    return result, len(faces)

def export(path, changes):
    with sync_playwright() as api:
        browser = api.chromium.launch()
        p = browser.new_page(viewport={"width": 1600, "height": 920}, accept_downloads=True)
        p.context.set_offline(True)
        p.on("dialog", lambda d: d.accept())
        p.goto(path.as_uri())
        p.click("#export")
        with p.expect_download(timeout=180000) as dl:
            p.click("#zip")
        archive = OUT / (STEM + ".zip")
        dl.value.save_as(archive)
        browser.close()
    with zipfile.ZipFile(archive) as z:
        assert z.testzip() is None
        spec = json.loads(z.read("thu-vien.json"))
        assert len(spec) == 130 and not json.loads(z.read("kiem-tra.json"))[3]["issues"]
        for key in spec:
            assert z.read("models/" + key + ".glb") == (changes[key] if key in changes else
                                                       (OUT / "models" / (key + ".glb")).read_bytes())
        scene = z.read("04-chan-nui/tong-the.glb")
        doc, data = unpack(scene)
        nodes = doc["nodes"]
        assert len([n for n in nodes if "id" in n["extras"]]) == 282
        for i, count in ((44, 3628), (46, 1852)):
            _, faces = arrays(doc, data, nodes[i]["mesh"])
            assert len(faces) == count
        (OUT / (STEM + ".glb")).write_bytes(scene)


def main():
    baseline = OUT / "Cua-Ham-16B.html"
    assert digest(baseline) == PREVIOUS
    page = baseline.read_text(encoding="utf8")
    models, catalog = field(page, "models"), field(page, "catalog")
    changes = {}
    for key in ("gate", "tower"):
        data = gzip.decompress(base64.b64decode(models[key]))
        assert data == (OUT / "models" / (key + ".glb")).read_bytes()
        changes[key], catalog[key]["tris"] = align(key, data)
        models[key] = base64.b64encode(gzip.compress(changes[key], compresslevel=4, mtime=0)).decode()
    path = OUT / (STEM + ".html")
    path.write_bytes(embed(embed(page, "models", models), "catalog", catalog).encode())
    check(path)
    export(path, changes)
    if digest(TARGET) != digest(path):
        assert digest(TARGET) == PREVIOUS, "The planner has newer edits"
        if not OLD.exists():
            shutil.copy2(TARGET, OLD)
        assert digest(OLD) == PREVIOUS
        tmp = TARGET.with_suffix(".1603.tmp")
        shutil.copy2(path, tmp)
        assert digest(tmp) == digest(path)
        os.replace(tmp, TARGET)
    check(TARGET)
    print("sha256", digest(TARGET))


if __name__ == "__main__":
    main()
