// Plan-only overhead network. A service point follows the host when it moves.
let showPower=true
function distribution(p){
 if(!p.power)return null
 const {poles,lines}=p.power,feeds=[],drops=[]
 const terminal=(o,q,forced)=>{
  let target=forced??poles.reduce((a,b,j)=>near(b,q)<near(poles[a],q)?j:a,0)
  const end=poles[target],dx=end[0]-q[0],dy=end[1]-q[1]
  const [u,v]=rot([dx,dy],-o.a),c=C[o.k]
  const f=Math.min(.88,.42*c.w/Math.max(.1,Math.abs(u)),.42*c.d/Math.max(.1,Math.abs(v)))
  const tip=[q[0]+f*dx,q[1]+f*dy]
  drops.push({host:o.id,asset:o.k,pole:target,tip})
 }
 for(const n of p.items){
  if(n.hidden)continue
  for(const o of leaves(n)){
   const k=o.k
   if(k==='shelter'){
    for(let [pole,x] of [[0,-55],[35,56]])feeds.push({host:o.id,pole,tip:move([x,14.00544],o)})
   }else if(k==='range04'){
    drops.push({host:o.id,asset:k,pole:42,tip:move([-19,C.range04.d/2-2],o)})
   }else if(k==='se_plaza'){
    // Last connection to the bulletin board runs below the paths.
    drops.push({host:o.id,asset:k,pole:35,tip:move([19,-18],o),buried:true})
   }else if(/^res\d+$|^market\d+$/.test(k)||['tower','gate','range04','tavern','command','cars','cars04t','se_recon','se_relief','se_dock','se_burner','unit_tower_main','unit_pump_skid','unit_communal_kitchen','unit_filter_rack','unit_wash_house','unit_repair_shop','unit_diesel_station','unit_battery_rack','unit_digester','unit_grey_sump','unit_solar_rack','unit_waste_station'].includes(k)){
    terminal(o,[o.x,o.y])
   }
  }
 }
 return {poles,lines,feeds,drops,unit:'stud',status:'04U · Bản bố trí trụ và dây trong ExtractionDemo',poleHeight:24,mainSag:1.5}
}
function drawDistribution(g,p,pt,z,line,text,interactive){
 if(!p.power||interactive&&!showPower)return
 const {poles,lines,feeds,drops}=distribution(p)
 g.save();g.lineCap='round'
 for(const d of drops){
  g.setLineDash(d.buried?[3,4]:[])
  line(pt(poles[d.pole]),pt(d.tip),d.buried?'#96e9ff':'#ffdea1d4',z>2?1.65:1)
  g.fillStyle='#ffeab9';g.beginPath();g.arc(...pt(d.tip),Math.min(3,z+1),0,2*PI);g.fill()
 }
 g.setLineDash([])
 for(const [a,b] of lines.concat(feeds.map(f=>[f.pole,f.tip]))){
  const start=pt(poles[a]),end=pt(Array.isArray(b)?b:poles[b])
  line(start,end,'#29182f',3.4);line(start,end,'#fdac55',1.8)
 }
 poles.forEach((q,i)=>{
  let [x,y]=pt(q),r=Math.max(3.5,Math.min(6,z*1.9))
  g.fillStyle='#271a2b';g.strokeStyle='#ffb557';g.lineWidth=1.7;g.beginPath();g.arc(x,y,r,0,2*PI);g.fill();g.stroke()
  line([x-r-2,y],[x+r+2,y],'#ffe4a8',1.8)
  if(z>2.2)text('T'+String(i+1).padStart(2,'0'),x,y-14,'#ffca82',11)
 })
 g.restore()
}
function meadow(p,n){
 const routes=roadParts(p),plots=[],bits=[]
 // Five open mouths. Test the actual widths rather than cutting fixed angular gaps.
 for(let i=0;i<110;i++){
  const a=i*2*PI/110,r=36.8+1.12*Math.sin(i*11)
  const at=(d,t=0)=>move([d*Math.cos(a)-t*Math.sin(a),d*Math.sin(a)+t*Math.cos(a)],n)
  const point=at(r)
  if(routes.some(s=>{
   if(!s.a)return false
   let [x,y]=s.a,dx=s.b[0]-x,dy=s.b[1]-y
   let t=Math.max(0,Math.min(1,((point[0]-x)*dx+(point[1]-y)*dy)/(dx*dx+dy*dy)))
   return near(point,[x+t*dx,y+t*dy])<s.r.width/2+3.4
  }))continue
  const h=2.6+.65*Math.sin(i*4.3)
  plots.push([at(r-h,-1.3),at(r-.7,-1.72),at(39.7,-.6),at(39.3,1.3),at(r-h+.75,1.56)])
  bits.push({kind:'grass',point:at(r-.42,.13)})
  if(i%3!==1)bits.push({kind:'stone',point:at(r+1,-.68)})
 }
 return {center:[n.x,n.y],diameter:80,plots,bits}
}
function drawMeadow(g,p,n,pt,z){
 const m=meadow(p,n)
 g.save()
 m.plots.forEach((r,i)=>{pathOf(g,[r],pt);g.fillStyle=['#577f53','#72a965','#659966'][i%3];g.fill()})
 for(const b of m.bits){
  let [x,y]=pt(b.point)
  g.beginPath()
  if(b.kind==='stone'){
   g.fillStyle='#c9c5a9';g.ellipse(x,y,.81*z,.57*z,.38,0,PI*2)
  }else{
   g.fillStyle='#c1dc87';g.moveTo(x-z,y+.6*z);g.lineTo(x-.96*z,y-.8*z);g.lineTo(x,y);g.lineTo(x+.48*z,y-1.25*z);g.lineTo(x+.66*z,y+.55*z)
  }
  g.fill()
 }
 g.restore()
}
function exchangeTrade(first,second){
 const halls=list().filter(h=>h.hall),cells=halls.flatMap(h=>h.kids)
 const a=cells[first],b=cells[second]
 if(!a||!b||a===b||halls.some(h=>h.locked))return false
 const before=[[a.k,a.y],[b.k,b.y]]
 const shift=(n,k)=>{n.y+=(n.a===180?-1:1)*(C[n.k].d-C[k].d)/2;n.k=k}
 shift(a,b.k);shift(b,before[0][0])
 const batch=halls.flatMap(h=>leaves(h))
 const bad=batch.some((v,i)=>{
  if(i!==first&&i!==second)return false
  const hit=(x,y,w,d)=>Math.abs(v.x-x)<(C[v.k].w+w)/2+.45&&Math.abs(v.y-y)<(C[v.k].d+d)/2+.45
  return batch.some((o,j)=>j!==i&&hit(o.x,o.y,C[o.k].w,C[o.k].d))||plan().power.poles.some(([x,y])=>hit(x,y,1.6,1.6))||[[120,106],[154,104],[272,107],[115,213]].some(([x,y])=>hit(x,y,1.2,1.2))
 })
 ;[a.k,a.y]=before[0];[b.k,b.y]=before[1]
 if(bad)return false
 change(()=>{shift(a,b.k);shift(b,before[0][0])})
 return true
}
function tradePanel(el){
 const cells=list().filter(h=>h.hall).flatMap(h=>h.kids)
 if(cells.length!==32)return
 const options=cells.map((o,j)=>'<option value="'+j+'">'+(j+222)+' · '+esc(title(o))+'</option>').join('')
 el.insertAdjacentHTML('beforeend','<h2>Đổi quầy · 04U</h2><select style="width:100%" aria-label="Quầy đầu" id="tradeFrom">'+options+'</select><select style="width:100%" aria-label="Quầy sau" id="tradeTo">'+options+'</select><button id="tradeSwap">Đổi vị trí hai quầy</button><p>Giữ mặt quầy theo đường. Chỉ đổi trên bản đồ 2D.</p>')
 $('tradeFrom').value=1;$('tradeTo').value=3
 $('tradeSwap').onclick=()=>toast(exchangeTrade(+$('tradeFrom').value,+$('tradeTo').value)?'Đã đổi hai quầy':'Kiểm tra khoảng trống, khóa và hai vị trí đã chọn')
}
