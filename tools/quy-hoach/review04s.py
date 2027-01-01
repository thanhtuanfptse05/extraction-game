"""Capture the offline planning sheet and verify exported branches and drag persistence."""
from playwright.sync_api import sync_playwright
from pathlib import Path
from collections import Counter
import json,math
folder=Path('docs/design/luoi-dien-04s')
with sync_playwright() as api:
 b=api.chromium.launch()
 p=b.new_page(viewport={'width':1890,'height':920})
 p.context.set_offline(True)
 p.goto(Path('build/Quy-hoach-Cua-Ham.html').resolve().as_uri())
 p.wait_for_timeout(300)
 go=p.evaluate
 p.click('#labels')
 for key,x,y,z in [('luoi',0,189,1.24),('xom',-190,275,3.35),('sanh',0,80,5.3),('cho',214,127,3.4)]:
  go(f'Object.assign(view(),{{x:{x},y:{y},z:{z}}});draw()')
  p.locator('#map').screenshot(path=folder/(key+'.png'))
 d=go('distribution(plan())')
 Path('build/qh/network-04t.json').write_text(json.dumps(dict(power=d,meadow=go("meadow(plan(),list().find(n=>n.k==='se_plaza'))"),stalls=go("list().filter(n=>n.hall).flatMap(n=>leaves(n))"))))
 print(Counter(v['asset'] for v in d['drops']))
 print('longest',sorted([(round(math.dist(v['tip'],d['poles'][v['pole']])),v['asset']) for v in d['drops']])[-5:])
 print('feeds',d['feeds'],len(d['drops']))
 data=go('({p:plan(),rings:list().flatMap(n=>leaves(n).filter(o=>C[o.k]).map(o=>[o.k,polygons(o)]))})')
 Path('build/qh/current-04t.json').write_text(json.dumps(data,ensure_ascii=False),encoding='utf-8')
 assert not go('analysis.issues.length')
 assert len(data['rings'])==282 and len(d['drops'])==102
 print(go('[Object.keys(C).length,templates.length]'))
 go("selected=new Set([list().find(n=>n.hall).id]);refresh()")
 key="list().find(n=>n.hall).kids[1].k"
 old=go(key)
 p.click('#tradeSwap',timeout=3000)
 assert go(key)!=old and not go('analysis.issues.length')
 p.reload();p.wait_for_timeout(250)
 assert go(key)!=old
 assert go("exchangeTrade(1,3)") and go(key)==old
 go("rewind(false)")
 assert go(key)!=old
 go("rewind(true)")
 assert go(key)==old
 print('swap, reload, undo, redo OK')
 go("Object.assign(view(),{x:-55,y:31,z:4});draw()")
 box=p.locator('#map').bounding_box()
 x=box['x']+box['width']/2;y=box['y']+box['height']/2
 p.mouse.move(x,y);p.mouse.down();p.mouse.move(x+24,y+16,steps=6);p.mouse.up()
 assert go('plan().power.poles[0][0]')==-49
 p.reload();p.wait_for_timeout(300)
 assert go('plan().power.poles[0][0]')==-49
 print('drag and reload OK')
 b.close()
