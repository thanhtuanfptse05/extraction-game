from playwright.sync_api import sync_playwright
from pathlib import Path
import base64
folder=Path('assets/export/icons/cx074')
out=Path("docs/design/GD4/ui15/icon79")
names=sorted(folder.glob("*.png"),key=lambda p:("item_att" in p.name,not p.name.startswith("wpn"),p.name))
html="""<!doctype html><html lang="vi"><meta charset=utf-8><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Extraction • CX-074</title><style>body{font:14px system-ui;background:#f1eee7;color:#272d3c;margin:12px}header{display:flex;align-items:center;gap:12px;flex-wrap:wrap;margin-bottom:10px}main{display:grid;gap:5px;grid-template-columns:repeat(auto-fill,minmax(var(--s,92px),1fr))}
button,input{border:0;border-radius:7px;background:#fff;padding:5px;font:inherit;color:inherit}header button{background:#ffbc38;color:#202638}
img{display:block;width:100%;margin:auto}span{display:block;font-size:11px;overflow-wrap:anywhere}
.dark{background:#151922;color:white}.dark main button,.dark dialog{background:#354256}
dialog{border:none;border-radius:14px;padding:0}dialog img{width:min(80vh,90vw,512px)}input{color:black}
</style><header><b>EXTRACTION　/　CX-074</b><input placeholder="Tìm AK, M134, sight…" oninput="for (const b of document.querySelectorAll('main button'))b.hidden=!b.title.includes(this.value.toLowerCase().replaceAll('-','_'))">
<button onclick="document.body.classList.toggle('dark')">Sáng / tối</button><input type=range min=48 max=220 value=92 oninput="document.body.style.setProperty('--s',this.value+'px')"></header><main>"""
for p in names:
 label=p.stem.replace('item_att_','').replace('wpn_','').replace('item_','').replace('_',' ')
 html+=f'<button title="{p.stem}" onclick="let d=document.querySelector(\'dialog\');d.firstChild.src=this.firstChild.src;d.showModal()"><img src="data:image/png;base64,{base64.b64encode(p.read_bytes()).decode()}"><span>{label}</span></button>'
html+='</main><dialog onclick="this.close()"><img></dialog></html>'
t=Path("build/review79.html")
t.write_text(html,encoding='utf8')
with sync_playwright() as pw:
 b=pw.chromium.launch(channel="chrome")
 page=b.new_page(viewport={"width":1086,"height":480})
 page.goto(t.resolve().as_uri())
 page.add_style_tag(content='main{grid-template-columns:repeat(12,1fr)} span{display:none}')
 page.screenshot(path="build/review79.png",full_page=True)
 b.close()