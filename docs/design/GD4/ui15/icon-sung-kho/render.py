"""Render the original vector art on a transparent browser canvas, measure the results."""
import base64
from pathlib import Path
from playwright.sync_api import sync_playwright
from PIL import Image

here=Path(__file__).resolve().parent
with sync_playwright() as pw:
    browser=pw.chromium.launch(channel='chrome',headless=True)
    p=browser.new_page()
    for script in ['contours.js','draw.js']:
        p.add_script_tag(path=here/script)
    for key in ['ak_47','m4a1','awm','glock_17']:
        for v in 'ABC':
            f=here.parent/'icon92'/('wpn_'+key+'.png')
            if v!='A':
                f=here/(v+'-'+key+'.png')
                url=p.evaluate('([k,v])=>paint(k,v).toDataURL()', [key,v])
                f.write_bytes(base64.b64decode(url.split(',')[1]))
            with Image.open(f) as im:
                assert im.size==(512,512)
                a=im.getchannel('A')
                x,y,r,b=a.getbbox()
                assert min(x,y,512-r,512-b)>0
                print(key,v,r-x,b-y,round(sum(i*n for i,n in enumerate(a.histogram()))/255/512**2*100,2))
    browser.close()
