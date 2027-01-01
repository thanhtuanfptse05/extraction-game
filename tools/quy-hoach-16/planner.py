"""Build the editable offline planner from the original template, no write to source."""
import base64
import gzip
import json
import zipfile
from pathlib import Path

from playwright.sync_api import sync_playwright

from layout import source
from meshes import OUT, PLANNER, REPORT, unpack

TARGET = OUT / "Cua-Ham-16B.html"


def compact(obj):
    return json.dumps(obj, ensure_ascii=False, separators=(",", ":")).replace("<", r"\u003c")


def embed(page, kind, obj):
    marker = f'<script type="application/json" id="{kind}">'
    start = page.index(marker) + len(marker)
    return page[:start] + compact(obj) + page[page.index("</script>", start):]


def build():
    REPORT.mkdir(parents=True, exist_ok=True)
    page = (PLANNER / "Quy-hoach-Cua-Ham.html").read_text(encoding="utf8")
    _, catalog = source()
    pool = {}
    for key, spec in catalog.items():
        raw = (OUT / "models" / f"{key}.glb").read_bytes()
        header, _ = unpack(raw)
        assert header["meshes"][0]["name"] == key
        spec["tris"] = header["accessors"][2]["count"] // 3
        pool[key] = base64.b64encode(gzip.compress(raw, compresslevel=4, mtime=0)).decode()
    seed = json.loads((OUT / "bo-cuc-B.json").read_bytes())
    seed["session"] = "16.01-B-f50059e0"
    for key, obj in [("models", pool), ("catalog", catalog), ("seed", seed)]:
        page = embed(page, key, obj)

    # Compact overview, dimensions on selection and zoom. Preserve all engineering layers.
    overview = """
  const overview = interactive && p.cliff && z < 1.55 && !sel
  let caption
  if (overview) {
    caption = {
      cars04t: 'Bãi xe', command: 'Chỉ huy', se_plaza: 'Quảng trường',
      shelter: 'Cửa hầm', range04: 'Trường bắn', tavern: 'Quán rượu',
      se_dock: 'Bến hàng'
    }[n.k]
    if (n.hall) caption = n.name.includes('01') ? 'Chợ thực phẩm' : 'Chợ vật tư'
    if (n.k === 'homes' && n.kids?.length === 18) caption = 'Xóm dân cư'
    if (n.name === 'Vườn ươm & bể cá') caption = 'Vườn ươm'
    if (!caption) continue
    if (n.k === 'shelter') y = pt([n.x, n.y - 42])[1]
    if (n.k === 'range04') y = pt([n.x, n.y + 65])[1]
  }
  const sz=interactive?11:15
  let name=caption || (n.locked?'◆ ':'')+title(n)"""
    helpers = Path(__file__).with_name("roads.js").read_text(encoding="utf8")
    # A join is pavement only. It contributes zero to the centreline length.
    joins = """
   const joint=q=>p.roads.some(s=>s!==r && s.type===r.type &&
     [s.points[0],s.points.at(-1)].some(t=>q[0]===t[0] && q[1]===t[1]))
   const ends=[]
   if(i>1 || joint(a)) ends.push(a)
   if(i===r.points.length-1 && joint(b)) ends.push(b)
   for(const center of ends){
    const ring=Array.from({length:24},(_,j)=>{
      const angle=2*Math.PI*j/24
      return [center[0]+Math.cos(angle)*r.width/2, center[1]+Math.sin(angle)*r.width/2]
    })
    parts.push({r,ring,length:0,join:true})
   }
   """
    edits = [
        ("function roadMeshes(", helpers+"\nfunction roadMeshes("),
        ("for(let {ring} of parts){", "for(let {ring} of strips(parts)){"),
        ("parts.push({r,a,b,length,ring:", joins+"parts.push({r,a,b,length,ring:"),
        ("for(let part of roadParts(p)){", "const pieces=roadParts(p)\n drawPavement(g,pieces,pt)\n for(let part of pieces){"),
        ("pathOf(g,[ring],pt);g.fillStyle=col+'77';g.fill()", "if(part.join)continue\n  pathOf(g,[ring],pt)"),
        ("BÀN QUY HOẠCH", "QUY HOẠCH 16B"),
        ("if(i===3)return foothill()", "if(i===3)return JSON.parse($('seed').textContent).plans[3]"),
        ("let showPower=true", "let showPower=false"),
        ('class="on" id="power"', 'id="power"'),
        ("  const sz=interactive?11:15\n  let name=(n.locked?'◆ ':'')+title(n)", overview),
        ("  tag(name,x,y-sz*.85", "  if(overview){tag(name,x,y,c,sz);continue}\n  tag(name,x,y-sz*.85"),
    ]
    for old, new in edits:
        assert page.count(old) == 1, old
        page = page.replace(old, new)
    TARGET.write_text(page, encoding="utf8", newline="\n")


def verify(archive=False):
    errors = []
    with sync_playwright() as api:
        browser = api.chromium.launch()
        page = browser.new_page(viewport=dict(width=1600, height=920), accept_downloads=True)
        page.context.set_offline(True)
        page.on("pageerror", lambda e: errors.append(str(e)))
        page.on("dialog", lambda d: d.accept())
        page.set_default_timeout(10000)
        page.goto(TARGET.as_uri())
        assert not errors, errors
        assert page.evaluate("tab===3 && !showPower && analysis.issues.length===0 && list().length===38")
        labels = page.evaluate("callouts.map(l=>list().find(n=>n.id===l.id).name || list().find(n=>n.id===l.id).k)")
        print("overview", labels)
        assert 8 <= len(labels) <= 11
        print("pavement", page.evaluate("[analysis.routes.surface,analysis.free,analysis.issues.length]"))
        page.screenshot(path=REPORT / "Ban-16B.png")
        page.click("#power")
        assert page.evaluate("showPower && distribution(plan()).poles.length===82")
        page.click("#power")
        page.click("[data-focus=market]")
        assert page.evaluate("view().z > 1.55")
        page.click("#fit")
        page.click("#export")
        with page.expect_download(timeout=120000) as download:
            page.click("#json")
        download.value.save_as(OUT / "reexport.json")
        doc = json.loads((OUT / "reexport.json").read_bytes())
        expected = json.loads((OUT / "bo-cuc-B.json").read_bytes())
        for k in ["roads", "items", "boundary", "power", "guides"]:
            assert doc["plans"][3][k] == expected["plans"][3][k]
        if archive:
            with page.expect_download(timeout=180000) as dl:
                page.click("#zip")
            exported = OUT / "Cua-Ham-16B.zip"
            dl.value.save_as(exported)
            with zipfile.ZipFile(exported) as z:
                assert z.testzip() is None
                assert json.loads(z.read("kiem-tra.json"))[3]["issues"] == []
                catalog = json.loads(z.read("thu-vien.json"))
                assert len(catalog) == 130
                for key, spec in catalog.items():
                    blob = z.read(f"models/{key}.glb")
                    assert blob == (OUT / "models" / f"{key}.glb").read_bytes()
                    assert unpack(blob)[0]["accessors"][2]["count"] == spec["tris"]*3
                scene = z.read("04-chan-nui/tong-the.glb")
                nodes = unpack(scene)[0]["nodes"]
                assert len([n for n in nodes if "id" in n["extras"]]) == 282
                (OUT / "Can-cu-16B.glb").write_bytes(scene)
                print(len(nodes), "nodes", len(scene), "bytes")
        assert not errors, errors
        browser.close()


if __name__ == "__main__":
    import sys
    build()
    verify("--archive" in sys.argv)
