"""Standalone local review of QS12. The original PNG and GLB remain untouched."""
import base64
import json
from pathlib import Path

from kit import OUT, ICONS, KEYS

PROOF=Path('docs/demos/bang-chung/GD4-giap-mu')
ART=Path('docs/design/model/quan-su-kinh-mu')
TIERS=['Tân binh','Trinh sát rừng','Bộ binh sa mạc','Lính thủy đánh bộ','Xung kích','Chống khủng bố','Đặc chủng']
COLORS=['#FFFFFF','#5BBF62','#4C9BF0','#A66BF0','#F5C518','#FF3B3B',
        'linear-gradient(to right,#FF3B3B,#FF8A2A,#F5C518,#5BBF62,#4C9BF0,#A66BF0)']


def png(path):
    return 'data:image/png;base64,'+base64.b64encode(path.read_bytes()).decode()


def row(i,key):
    tier=int(key[1])
    version={'a':'Nhẹ','b':'Nặng'}.get(key[-1],'')
    return dict(tier=tier,version=version,label=TIERS[tier-1],paint=COLORS[tier-1],
                armor=png(ICONS/('giap-'+key+'.png')),helmet=png(ICONS/('mu-'+key+'.png')),
                key=key,id=i+1)


views={'Cận cấp 3':'qs12-can3','Cận cấp 7':'qs12-can7','Studio':'qs12-truoc','Nghiêng':'qs12-nghieng','Lưng':'qs12-sau',
       'Mẫu trước':'da-duyet-truoc','Mẫu sau':'da-duyet-sau',
       'Cấp 3':'qs12-cap3','Cấp 7':'qs12-cap7','Cầm súng':'qs12-cam-sung',
       'Cấp 3 cũ':'qs10-cap3','Cấp 7 cũ':'qs10-cap7','Icon cũ':'qs10-icons',
       'Vai cấp 3':'qs12-vai3','Vai cấp 7':'qs12-vai7','Inspect':'qs12-inspect'}
sources={k:png((ART if v.startswith('da-duyet') else PROOF)/(v+'.png')) for k,v in views.items()}
rows=[row(i,key) for i,key in enumerate(KEYS)]
page="""<!doctype html><html lang="vi"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1"><title>Extraction Game · 12 bộ quân sự</title>
<style>
*{box-sizing:border-box}body{color:#f2f5f5;background:#101518;font:16px/1.45 "Segoe UI",sans-serif;margin:0}
main{max-width:1450px;margin:auto;padding:26px 3vw 36px}
h1{font-size:clamp(25px,3.2vw,44px);line-height:1.17;margin:.25em 0 .57em;letter-spacing:-.04em}
small{color:#b8c7cf;font-weight:700;letter-spacing:.12em}nav{display:flex;gap:6px;flex-wrap:wrap;margin-bottom:15px}
button,a{background:#252e34;color:white;font:inherit;font-weight:600;font-size:14px;display:inline-block;border:0;
cursor:pointer;padding:9px 14px;border-radius:7px;text-decoration:none}button[aria-pressed=true],a{background:#e7f492;color:#141e25}
button:hover{box-shadow:inset 0 0 0 2px #d8ed66}img{display:block;max-width:100%;object-fit:contain}
#board{width:auto;margin:auto;border-radius:10px}section{display:grid;grid-template-columns:repeat(4,1fr);gap:14px}
article{background:#222a30;border-radius:10px;overflow:hidden;min-width:0}
h2{font-size:17px;line-height:1.25;margin:6px 0}footer{padding:12px 14px;min-height:88px}em{float:right;
font-size:13px;background:#364148;padding:2px 6px;border-radius:4px;font-style:normal}
aside{display:flex;align-items:center;background:white;justify-content:space-evenly;min-height:93px}
aside button{width:50%;padding:6px;border-radius:0;background:none}aside img{margin:auto}
.dark aside{background:#394450}.compact aside img{width:62px}p{color:#bfcbd0;font-size:14px;max-width:85ch}
dialog{background:#222a30;color:white;padding:18px;border:none;border-radius:12px;max-width:min(94vw,560px)}
dialog::backdrop{background:#06090bd9}dialog img{background:#fff;border-radius:6px;margin-bottom:10px;width:100%}
dialog button{float:right}[hidden]{display:none!important} @media(max-width:1000px){section{grid-template-columns:repeat(3,1fr)}}
@media(max-width:730px){section{grid-template-columns:repeat(2,1fr);gap:8px}h2{font-size:14px}small{font-size:11px}footer{padding:8px}}
.compare{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:12px}
.compare figure{margin:0;background:#20292f;border-radius:10px;overflow:hidden}
.compare figure>div{position:relative;overflow:hidden;aspect-ratio:1/1.02}
.compare img{position:absolute;max-width:none;left:50%;top:50%;height:100%;transform:translate(-50%,-50%)}
.compare .sample>div{background:#e6dfe1}
.compare .sample img{width:421.53%;height:auto;transform:none;top:-27.25%;clip-path:inset(13.4% 34.4% 52.6% 50.6%)}
.compare .sample7 img{top:-131.4%;left:-331.03%;clip-path:inset(55.98% 2.1% 9.93% 82.9%)}
.compare .sample3 img{left:-194.83%}
.compare figcaption{padding:11px 14px;font-size:14px;font-weight:600}
@media(max-width:700px){.compare{grid-template-columns:repeat(2,minmax(0,1fr));gap:8px}.compare .sample{display:none}.compare figcaption{font-size:13px;padding:8px}}
</style>
<main><small>EXTRACTION GAME　 /　 QS12　 ·　 07 CẤP　 ·　 12 BỘ</small>
<h1>Giáp và mũ tác chiến · Sơn lì</h1><nav id="tabs"></nav>
<div id="compare" class="compare" hidden></div><img id="board" alt="Bảng đối chiếu"><section id="grid" hidden></section><p id="caption"></p>
<dialog><img alt="Icon gốc"><a download>Tải PNG</a><button>Đóng</button></dialog></main>
<script>
const data=ROWS, src=IMAGES, tabs=document.querySelector('#tabs'),board=document.querySelector('#board'),
grid=document.querySelector('#grid'),note=document.querySelector('#caption'),dialog=document.querySelector('dialog')
dialog.querySelector('button').onclick=()=>dialog.close()
const buttons=['Đối chiếu','Cận cấp 3','Cận cấp 7','Cấp 3','Cấp 3 cũ','Vai cấp 3','Cấp 7','Cấp 7 cũ','Vai cấp 7','Cầm súng','Inspect',
  'Icon','Ô đồ 62 px','Icon cũ','Studio','Nghiêng','Lưng','Mẫu trước','Mẫu sau']
const compare=document.querySelector('#compare')
for(const tier of [3,7]){
  for(const [k,label] of [['Mẫu trước','Mẫu đã duyệt'],['Cấp '+tier+' cũ','Trước · QS10'],['Cấp '+tier,'Hiện tại · QS12']]){
    const fig=document.createElement('figure'),wrap=document.createElement('div')
    const im=new Image(),cap=document.createElement('figcaption')
    if(k==='Mẫu trước')fig.className='sample sample'+tier
    im.src=src[k]
    im.alt=cap.textContent='Cấp '+tier+' · '+label
    wrap.append(im);fig.append(wrap,cap);compare.append(fig)
  }
}
function show(k){
  for(const b of tabs.children)b.setAttribute('aria-pressed',String(b.textContent===k))
  compare.hidden=k!=='Đối chiếu'
  const sheet=!!src[k]
  board.hidden=!sheet
  grid.hidden=sheet||!compare.hidden
  if(sheet)board.src=src[k]
  grid.className=k==='Ô đồ 62 px'?'compact dark':''
  note.textContent=!compare.hidden?'Hai ảnh trong game dùng nhân vật R15 của cùng người chơi. Mở Cận cấp 3 hoặc Cận cấp 7 để xem trên nền trơn.':sheet?(k.endsWith('cũ')?'Bản QS10 dùng để so sánh.':
    ['Cận cấp 3','Cận cấp 7','Cấp 3','Cấp 7','Vai cấp 3','Vai cấp 7','Cầm súng','Inspect'].includes(k)?'Ảnh chụp trong Play của Roblox Studio, bản QS12.':
    'Hàng trên gồm cấp 1, 2, 3 và 4. Hàng dưới gồm cấp 5, 6 và 7. Trong mỗi cặp, bản nhẹ ở trái và bản nặng ở phải.'):
    'Bấm vào giáp hoặc mũ để xem và tải từng PNG 512 × 512 nền trong suốt.'
}
for(const k of buttons){
  const b=document.createElement('button')
  b.textContent=k
  b.onclick=()=>show(k)
  tabs.append(b)
}
for(const d of data){
  const a=document.createElement('article')
  a.innerHTML='<aside></aside><div style="height:4px;background:'+d.paint+'"></div><footer><em>'+d.version+
  '</em><small>CẤP '+d.tier+' · '+d.key.toUpperCase()+'</small><h2>'+d.label+'</h2></footer>'
  if(!d.version)a.querySelector('em').remove()
  for(const key of ['armor','helmet']){
    const b=document.createElement('button'),im=new Image()
    const file=(key==='armor'?'giap-':'mu-')+d.key+'.png'
    im.src=d[key]
    im.alt=file
    b.append(im)
    b.onclick=()=>{
      const link=dialog.querySelector('a')
      dialog.querySelector('img').src=im.src
      link.href=im.src
      link.download=file
      link.textContent='Tải '+file
      dialog.showModal()
    }
    a.querySelector('aside').append(b)
  }
  grid.append(a)
}
show('Đối chiếu')
</script></html>"""
(OUT/'Giap-va-mu-QS12.html').write_text(page.replace('ROWS',json.dumps(rows)).replace('IMAGES',json.dumps(sources)),encoding='utf8')
