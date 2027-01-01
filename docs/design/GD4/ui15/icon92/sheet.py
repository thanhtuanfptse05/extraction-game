from pathlib import Path
from PIL import Image
dest=Path(__file__).parent
html="""<!doctype html><meta charset=utf-8><style>
body{margin:0;padding:5px;background:#252936;display:grid;grid-template-columns:repeat(5,1fr);gap:5px}
div{height:97.75px;overflow:hidden;border-radius:8px;background:#fffefa;display:grid;place-items:center;position:relative}
img{position:absolute;left:50%;top:50%;transform:translate(-50%,-50%)}
</style>"""
paths=sorted(dest.glob('wpn_*.png'))
assert len(paths)==20
for p in paths:
    with Image.open(p) as im:
        l,t,r,b=im.getchannel('A').getbbox()
        width=min(224/(r-l),81/(b-t))*512
        html+=f'<div><img width="{round(width)}" alt="{p.stem}" src="{p.name}"></div>\n'
(dest/'proof.html').write_text(html,encoding='utf8')
import re
small=html.replace("padding:5px","padding:3px").replace("gap:5px","gap:3px").replace("97.75px","52.25px").replace("8px;","5px;")
small=re.sub(r'width="(\d+)"',lambda m:f'width="{round(int(m[1])*.46)}"',small)
(dest/'compact.html').write_text(small,encoding='utf8')
