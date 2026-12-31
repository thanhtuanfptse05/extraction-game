from pathlib import Path
from hashlib import sha256
import re, json
from PIL import Image
from playwright.sync_api import sync_playwright

dest=Path(__file__).resolve().parent
ref=dest.parent/'icon-sung-kho'
ticket=(dest.parents[3]/'demos/GD4-tich-hop-15.03-Icon-Sung-Kho.md').read_text(encoding='utf8')
expected=dict(re.findall(r'\[C-(\w+)\.png\].*?\| ([0-9a-f]{64})',ticket))
assert len(expected)==4
bounds={}
hashes=set()
counts=json.loads((dest/'counts.js').read_text().split('=',1)[1].strip().rstrip(';'))
assert len(counts)==20
for k in counts:
    for old in [False,True]:
        file=(dest.parent/'icon92'/f'wpn_{k}.png' if old else (ref if k in expected else dest)/f'C-{k}.png')
        with Image.open(file) as im:
            assert im.size==(512,512) and im.mode=='RGBA'
            x,y,r,b=im.getchannel('A').getbbox()
            assert min(x,y,512-r,512-b)>0
            bounds[file.name]=[p/512 for p in (x,y,r,b)]
        h=sha256(file.read_bytes()).hexdigest()
        if not old:
            hashes.add(h)
            if k in expected: assert h==expected[k]
assert len(hashes)==20
print('20 unique, 4 exact references')
with sync_playwright() as pw:
    b=pw.chromium.launch(channel='chrome')
    p=b.new_page()
    p.on('requestfailed',lambda req: print(req.url))
    p.on('pageerror',lambda err: print(err))
    p.goto((dest/'index.html').as_uri())
    def check():
        p.evaluate('Promise.all([...document.images].map(i=>i.decode()))')
        return p.evaluate("""bounds=>{
          const rect=e=>e.getBoundingClientRect()
          const err=[]
          const guns=[...document.querySelectorAll('.gun')]
          if(new Set(guns.map(x=>x.dataset.k)).size!==20)err.push('ids')
          const slots=[...document.querySelectorAll('.slot')]
          if(slots.length!==(large?20:40))err.push('count')
          for(let e of slots){
            const i=e.querySelector('img'),q=e.querySelector('.qty'),s=rect(e),a=rect(i)
            let [l,t,r,b]=bounds[i.src.split('/').pop()]||[0,0,1,1]
            const txt=q?rect(q).top:s.bottom
            const gap=Math.min(a.left+a.width*l-s.left,s.right-a.left-a.width*r,a.top+a.height*t-s.top,txt-a.top-a.height*b)
            if(gap<0)err.push([i.alt,gap])
            if(q&&q.scrollWidth>e.clientWidth)err.push(q.innerText)
          }
          if(document.documentElement.scrollWidth>innerWidth+1)err.push('horizontal')
          if(rect($('header')).top<rect($('nav')).bottom-1)err.push('nav')
          return err
        }""",bounds)
    p.set_viewport_size({'width':760,'height':580})
    p.evaluate("act('62')")
    assert not check()
    assert p.locator('.slot').first.bounding_box()['width']==62
    p.screenshot(path=dest/'kho-62.png')
    n=0
    for w,h in [(1280,1100),(1080,755),(844,390),(667,375),(390,844)]:
        p.set_viewport_size({'width':w,'height':h})
        for size in ['96','62','large']:
            for en in [False,True]:
                for dark in [False,True]:
                    for latest in [True,False]:
                        p.evaluate('a=>{vi=!a[0];dark=a[1];latest=a[2];act(a[3])}',[en,dark,latest,size])
                        name=None
                        if not en and not dark and latest:
                            name={(1280,'large'):'chi-tiet',(1080,'96'):'kho',(844,'62'):'dien-thoai'}.get((w,size))
                        if not en and w==1080 and size=='96' and dark and latest:name='nen-toi'
                        if not en and w==1080 and size=='96' and not dark and not latest:name='hien-tai'
                        err=check()
                        if name:
                            p.screenshot(path=dest/(name+'.png'),full_page=True)
                            print(name,err[:6],flush=True)
                        if err:print('issue',w,size,err[:3]);break
                        n+=1
    p.set_viewport_size({'width':1080,'height':755})
    p.evaluate("vi=true;dark=false;latest=true;act('96')")
    p.locator('.gun').first.click()
    for i in range(20):
        p.evaluate('Promise.all([...document.querySelectorAll("figure img")].map(i=>i.decode()))')
        assert p.evaluate('focus')==i
        assert p.evaluate("""bounds=>[...document.querySelectorAll('figure img')].every(im=>{
            const [l,t,r,b]=bounds[im.src.split('/').pop()], a=im.getBoundingClientRect(),
                parent=im.parentElement.getBoundingClientRect(),label=im.nextSibling.getBoundingClientRect()
            return a.top+a.height*t>=parent.top && a.top+a.height*b<=label.top
        })""",bounds)
        p.keyboard.press('ArrowRight')
    p.keyboard.press('Escape')
    assert not p.evaluate('dialog.open')
    b.close()
    print('passed',n)
    assert n==120
