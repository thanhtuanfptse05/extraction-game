"""Check layout, alpha clearance, asset identity and capture the local web mockups."""
from pathlib import Path
from playwright.sync_api import sync_playwright
from PIL import Image
from functools import lru_cache

@lru_cache(None)
def bounds(file):
    path=dest/file if not file.startswith('wpn_') else dest.parent/'icon92'/file
    with Image.open(path) as im:
        return [x/512 for x in im.getchannel('A').getbbox()]

dest=Path(__file__).resolve().parent
url=(dest/'index.html').as_uri()
with sync_playwright() as pw:
    browser=pw.chromium.launch(channel='chrome',headless=True)
    p=browser.new_page(viewport={'width':1536,'height':900},device_scale_factor=1)
    p.on('pageerror',lambda x:print(x))
    p.on('requestfailed',lambda req:print(req.url))
    p.goto(url)
    def check(name=None):
        p.evaluate("Promise.all([...document.images].map(im=>im.decode()))")
        result=p.evaluate("""()=>{
        const issues=[],slots=[...document.querySelectorAll('.slot')],bar=document.querySelector('nav')
        const rect=el=>el.getBoundingClientRect()
        const panel=rect(document.querySelector('article'))
        if(panel.top<bar.offsetHeight||panel.bottom>innerHeight+.1||panel.left<0||panel.right>innerWidth+.1)issues.push('out of view')
        for(const e of document.querySelectorAll('header,button,.caption,.info')){
           if(e.scrollWidth>e.clientWidth+1||e.scrollHeight>e.clientHeight+1)issues.push(e.textContent)
        }
        if(mode!=='full'){
          const lists=[...document.querySelectorAll('section')].map(s=>[...s.querySelectorAll('.slot:not(.gun) img')].map(x=>x.src).join())
          if(new Set(lists).size>1)issues.push('other items changed')
        }
        return {issues,n:slots.length,zoom:document.querySelector('article').style.getPropertyValue('--zoom'),geometry:slots.filter(x=>x.matches('.gun')&&x.getClientRects().length).map(e=>{
           const im=e.querySelector('img'),qty=e.querySelector('span'),a=rect(im),b=rect(e)
           return [im.src.split('/').pop(),(a.x-b.x)/b.width,(a.y-b.y)/b.height,a.width/b.width,a.height/b.height,qty?(rect(qty).top-b.top)/b.height:1,b.width,b.height,e.matches('.wide'),qty?(rect(qty).left-b.left)/b.width:1]
        })}
        }""")
        assert not result["issues"],result
        for file,x,y,w,h,top,bw,bh,wide,left in result["geometry"]:
            l,t,r,b=bounds(file)
            edges=[(x+l*w)*bw,(y+t*h)*bh,(1-x-r*w)*bw,(1-y-b*h)*bh]
            gaps=[(top-y-b*h)*bh,(left-x-r*w)*bw]
            assert min(edges)>0 and max(gaps)>0,(file,edges,gaps,name)
        if name:
            print(name,result['n'],result['zoom'],flush=True)
            p.screenshot(path=dest/(name+'.png'))
        return result
    cases=0
    for width,height in [(1536,900),(896,414),(844,390),(667,375)]:
        p.set_viewport_size({'width':width,'height':height})
        for lang in ['vi','en']:
            for bg in ['light','dark']:
                for variant in ['comp','zoom','A','B','C']:
                    p.evaluate("args=>{[vi,dark,small]=args.slice(0,3);choose(args[3])}",
                               [lang=='vi',bg=='dark',width<1000,variant])
                    file=None
                    if width==1536 and lang=='vi' and bg=='light':
                        file={'comp':'kho','zoom':'gan'}.get(variant,'pc-'+variant)
                    if width==1536 and lang=='vi' and bg=='dark' and variant=='comp':
                        file='nen-toi'
                    if width==896 and lang=='vi' and bg=='light' and variant in ['A','B','C']:
                        file='dt-'+variant
                    if width==844 and lang=='en' and bg=='light' and variant=='C':
                        file='phone-en'
                    check(file)
                    cases+=1
    p.set_viewport_size({'width':1100,'height':540})
    p.evaluate("vi=true;dark=false;small=true;choose('comp')")
    check('nho')
    p.keyboard.press('a')
    assert p.evaluate("mode==='full'&&v==='A'")
    p.locator('.slot.gun').first.click()
    assert p.evaluate("mode==='zoom'")
    p.keyboard.press('Escape')
    assert p.evaluate("mode==='comp'")
    assert (dest/'B-glock_17.png').read_bytes()==(dest/'C-glock_17.png').read_bytes()
    print(cases,'checks passed')
    browser.close()
