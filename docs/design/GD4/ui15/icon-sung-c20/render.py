"""Compile the 16 illustrations from model paths. Four references are always read-only."""
import base64, json, re
from pathlib import Path
from playwright.sync_api import sync_playwright

dest=Path(__file__).resolve().parent
root=dest.parents[4]
defs=(root/'src/Shared/Data/GunDefs.luau').read_text(encoding='utf8')
counts={k:int(v) for k,v in re.findall(r'id = "wpn_(\w+)",.*?magazine = (\d+)',defs,flags=re.S)}
assert len(counts)==20
(dest/'counts.js').write_text('const ammo='+json.dumps(counts)+';\n')
with sync_playwright() as pw:
    b=pw.chromium.launch(channel='chrome',headless=True)
    p=b.new_page()
    for file in ('contours','style','paint'):
        p.add_script_tag(path=dest/(file+'.js'))
    keys=p.evaluate('Object.keys(mesh)')
    assert set(keys)==set(counts)-{'ak_47','m4a1','awm','glock_17'}
    for key in keys:
        url=p.evaluate("k=>paint(k,'C').toDataURL()",key)
        (dest/f'C-{key}.png').write_bytes(base64.b64decode(url.split(',')[1]))
    b.close()
