import json
from pathlib import Path
import icon
from PIL import Image

out = Path("docs/design/GD4/ui15/icon79")
out.mkdir(parents=True, exist_ok=True)
items = json.loads(Path("build/sample79.json").read_text())
import base64
labels = {
    "wpn_ak_47": "AK-47", "wpn_glock_17": "Glock 17", "wpn_m134": "M134",
    "item_att_sight_long_scope": "Ống ngắm dài",
    "item_att_magazine_drum_60_wpn_m4a1": "Băng trống M4A1",
    "item_att_muzzle_suppressor": "Ống giảm thanh", "item_bone": "Xương",
    "wpn_ak_47_wide": "AK-47 · ngang", "wpn_m134_wide": "M134 · ngang"
}
assert set(labels) == set(items) | {"item_bone", "wpn_ak_47_wide", "wpn_m134_wide"}
cards = ""
for name, label in labels.items():
    target = out / (name + ".png")
    icon.compose(str(Path("build/icons79", name)), str(target))
    with Image.open(target) as png:
        l,t,r,b = png.getchannel("A").getbbox()
        assert png.size == (512,512) and min(l,t,512-r,512-b)>0
        print(name,l,t,r,b)
    wide = name.endswith("_wide")
    encoded = base64.b64encode(target.read_bytes()).decode()
    cards += f'<button class="{"wide" if wide else "square"}"><img alt="{label}" src="data:image/png;base64,{encoded}"><span>{label}</span></button>'
html = """<!doctype html><html lang="vi"><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Extraction • Mẫu icon</title>
<style>
*{box-sizing:border-box}body{margin:auto;max-width:950px;background:#f5f2e9;color:#25293c;font:15px system-ui;padding:18px;--size:128px;--paper:white}
body.dark{background:#151a25;color:white;--paper:#31394a}
header,main,footer{display:flex;align-items:center;flex-wrap:wrap;gap:10px}header{justify-content:space-between;margin-bottom:18px}
b{font-size:20px}button,select{font:inherit;border:0;color:inherit;background:none;cursor:pointer}
select,header button{background:#ffc44b;padding:8px;color:#171d28;border-radius:7px;font-weight:bold}
main{justify-content:center;align-items:stretch}main button{display:grid;grid-template-rows:1fr auto;place-items:center;background:var(--paper);border-radius:12px;padding:8px;box-shadow:0 2px 0 #89909a55;max-width:100%}
img{display:block;width:var(--size);max-width:100%;align-self:center}span{font-size:13px;font-weight:bold;padding:6px}
.wide img{width:min(calc(var(--size)*2),78vw);margin-block:max(calc(var(--size)*-0.40),-15.6vw)}
footer{justify-content:space-between;font-size:13px;margin-top:18px}
dialog{padding:0;background:var(--paper);border:none;border-radius:16px}dialog img{width:min(512px,88vw,82vh)}
</style><body><header><b>EXTRACTION　/　7 mẫu</b><div>
<select aria-label="Cỡ ô" onchange="resizeIcons(this.value)">""" + "".join(
    f'<option {"selected" if size == 128 else ""} value="{size}">{size} px</option>' for size in (40,48,62,96,128,192)
) + """</select> <button onclick="document.body.classList.toggle('dark')">Sáng / tối</button></div></header>
<main>""" + cards + """</main>
<footer><div>Chạm ảnh để xem lớn, chạm lại để đóng.</div><output></output></footer>
<dialog onclick="this.close()"><img alt="Chi tiết"></dialog>
<script>
const dialog=document.querySelector('dialog')
for(const card of document.querySelectorAll('main button'))card.onclick=()=>{
 dialog.firstChild.src=card.firstChild.src
 dialog.showModal()
}
function resizeIcons(s){
 document.body.style.setProperty('--size',s+'px')
 const px=Math.ceil(Math.max(...Array.from(document.querySelectorAll('main img'),i=>i.width))*devicePixelRatio)
 document.querySelector('output').textContent='PNG 512 × 512 · Màn hình ×'+devicePixelRatio+' · '+(px>512?'Ô lớn nhất đang phóng ảnh':'Ô lớn nhất dùng '+px+' px')
}
resizeIcons(128)
window.onresize=()=>resizeIcons(document.querySelector('select').value)
</script></body></html>"""
(out / "index.html").write_text(html,encoding="utf8")
