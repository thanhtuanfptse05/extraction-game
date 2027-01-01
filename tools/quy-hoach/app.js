'use strict'
const $=id=>document.getElementById(id), C=JSON.parse($('catalog').textContent),seed=JSON.parse($('seed').textContent)
const storeKey='cua-ham.v3.'+(seed?.session||'yard04T'),map=$('map'),ctx=map.getContext('2d'),CL=ClipperLib, PI=Math.PI
const copy=structuredClone,uid=()=>crypto.randomUUID(),rad=a=>a*PI/180,norm=a=>(a%360+360)%360
const fmt=x=>Number(x.toFixed(2)).toLocaleString('vi-VN',{maximumFractionDigits:2}),dim=b=>b.zone?'Vòng Ø '+b.zone+' stud':fmt(b.w)+' × '+fmt(b.d)+' stud'
const esc=s=>String(s).replace(/[&<>"']/g,k=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[k]))
const clr={'Cụm chính':'#86addb','Nhà dân':'#dfb180','Phố chợ':'#eab558','Hạ tầng':'#60ceb7','Vành đai':'#dd8580','Chỉ huy':'#ed985a'}
const tint={command:'#fa9856',mountain:'#a5bddc',cars04t:'#ecc659',cars:'#ecc659',range04:'#94b0d8',range:'#94b0d8',tavern:'#fba757',farm:'#66d89a',infra:'#6ad7c4',homes:'#e3b083',shops:'#f4b94d'}
const color=n=>tint[n.k]||clr[C[n.k]?.cat]||'#6fdfcd'
const missing={helipad:'Bãi đáp trực thăng cũ',burner:'Lò đốt dự kiến',plaza:'Quảng trường trung tâm',dock:'Bến hàng'}
const title=n=>n.name||C[n.k]?.name||missing[n.k]||'Nhóm'
const warning='BỐ CỤC CŨ · ĐÃ LỖI THỜI TỪ LÂU. Mẫu gốc chưa được chỉnh sửa theo model hiện tại. Không dùng làm thiết kế chính thức.'
function rot([x,y],a){let c=Math.cos(rad(a)),s=Math.sin(rad(a));return [x*c-y*s,x*s+y*c]}
function move(p,n){let [x,y]=rot(p,n.a);return [x+n.x,y+n.y]}
function combine(n,p){let [x,y]=move([n.x,n.y],p);return {...n,x,y,a:norm(n.a+p.a)}}
function leaves(n){return n.kids?n.kids.flatMap(o=>leaves(combine(o,n))):[n]}
function node(k,x=0,y=0,a=0){return {id:uid(),k,x,y,a,hidden:false,locked:false}}
function box(pts){
 let l=Infinity,t=Infinity,r=-Infinity,b=-Infinity
 for(let [x,y] of pts){l=Math.min(l,x);r=Math.max(r,x);t=Math.min(t,y);b=Math.max(b,y)}
 return {l,r,t,b,w:r-l,d:b-t,x:(l+r)/2,y:(t+b)/2}
}
function polygons(n,roads=false){return leaves(n).flatMap(o=>(roads&&C[o.k]?.obstacles||C[o.k]?.poly)?.flatMap(p=>p.map(r=>r.map(v=>move(v,o))))||[])}
function bounds(n){return box(polygons(n).flat().concat([[n.x,n.y]]))}
function size(n){return C[n.k]||bounds({...n,a:0,x:0,y:0})}
const pin=n=>Object.hasOwn(missing,n.k)
function group(items,name,k='group'){
 let b=box(items.flatMap(n=>{let a=bounds(n);return [[a.l,a.t],[a.r,a.b]]}))
 return {...node(k,b.x,b.y),name,kids:items.map(n=>({...n,x:n.x-b.x,y:n.y-b.y}))}
}
function family(k,legacy=false){
 let homes=k==='homes',a=[]
 if(legacy&&homes){
  let spots=[[-120,0],[-120,14],[-126,29],[-127,46],[-126,60],[-119,76],[-108,84],[-106,15],[-106,35],[-105,55],[-102,71],[-87,12],[-89,30],[-86,48],[-81,62],[-119,-14],[124,-17],[129,0],[128,16],[127,32]]
  spots.forEach(([x,y],i)=>a.push(node('res'+(i+1),x,y,i<16?90:270)))
 }else{
  let cols=homes?4:6
  for(let i=0;i<(homes?20:18);i++){
   let j=i%cols,r=Math.floor(i/cols)
   a.push(node((homes?'res':'market')+(i+1),legacy?56+j*10:(j-(cols-1)/2)*(homes?39:41),legacy?-9+r*16:(r-1)*38,r===1?180:0))
  }
 }
 return group(a,homes?'Khu dân cư · 20 nhà':'Phố chợ · 18 quầy',k)
}
function preset(k){
 let c=C[k],ids=k==='command'?['yard','hq10','hq11','hq12','hq13']:Array.from({length:6},(_,i)=>'infra'+(i+1))
 return ids.map(id=>node(id,C[id].cx-c.cx,C[id].cy-c.cy))
}
function initial(i){
 if(i===3)return foothill()
 if(i===2)return expanded()
 let items=i?[node('mountain',0,-55),node('command',-93,-59),node('range',96,-59),node('cars',84,70),node('tavern',-60,20),node('farm',-65,82),node('perimeter',0,95),family('homes',true),family('shops',true),node('plaza',0,22),node('dock',105,10)]:[]
 let boundary=i?[[-137,-1],[-133,-50],[-124,-70],[-107,-82],[-89,-87],[-78,-83],[-59,-94],[-44,-94],[-38,-99],[36,-100],[46,-94],[70,-91],[81,-99],[110,-99],[121,-89],[127,-45],[135,-29],[139,6],[136,39],[138,80],[130,95],[76,100],[56,95],[19,101],[-12,102],[-25,97],[-59,97],[-77,94],[-105,95],[-128,86],[-137,55]]:[]
 return {items,boundary,view:{x:0,y:0,z:0}}
}
let callouts=[],warnings=true
let plans=[initial(0),initial(1),initial(2),initial(3)],tab=3,hist=[[],[],[],[]],future=[[],[],[],[]],selected=new Set(),placed=false,tool='pick',drag=null,space=false,grid=false,snap=true,labels=true,draft=[],measure=[],cursor=[0,0],W,H,analysis,seq=0,toastId,opts={}
const plan=()=>plans[tab],list=()=>plan().items,view=()=>plan().view,chosen=()=>list().filter(n=>selected.has(n.id)),one=()=>chosen()[0]
function toast(s){$('toast').textContent=s;$('toast').hidden=false;clearTimeout(toastId);toastId=setTimeout(()=>$('toast').hidden=true,3300)}
function pack(){return {version:3,unit:'stud',axes:'X east, Z south (y in items), Y up, clockwise degrees, children relative',warning,plans,tab}}
function save(){
 try{localStorage.setItem(storeKey,JSON.stringify(pack()));$('saved').textContent='✓ Đã lưu'}catch{ $('saved').textContent='Cần xuất JSON';toast('Trình duyệt chặn lưu. Hãy xuất JSON trước khi đóng.') }
}
function undoMark(){
 hist[tab].push(copy(plan()));if(hist[tab].length>75)hist[tab].shift()
 future[tab]=[]
}
function change(fn){undoMark();fn();refresh()}
function rewind(fwd){
 if(drag)return
 let from=fwd?future:hist,to=fwd?hist:future
 if(!from[tab].length)return
 to[tab].push(plan());plans[tab]=from[tab].pop();selected.clear();mode('pick');refresh()
}
function fromDoc(d){
 if(d.version!==3||!Array.isArray(d.plans)||![2,3,4].includes(d.plans.length))throw Error('Cần tệp bo-cuc.json phiên bản 3.')
 const num=v=>Number.isFinite(v)&&Math.abs(v)<=1e6, point=p=>Array.isArray(p)&&p.length===2&&p.every(num)
 let seen=new Set()
 function check(n,depth){
  if(depth>20||typeof n.id!=='string'||!/^[a-z0-9-]{1,64}$/i.test(n.id)||seen.has(n.id)||![n.x,n.y,n.a].every(num)||typeof n.k!=='string'||(n.name!=null&&typeof n.name!=='string'))throw Error('Khối không hợp lệ')
  seen.add(n.id)
  if(n.kids){if(!['group','homes','shops'].includes(n.k)||!Array.isArray(n.kids)||!n.kids.length)throw Error('Nhóm không hợp lệ');n.kids.forEach(x=>check(x,depth+1))}
  else if(!Object.hasOwn(C,n.k)&&!pin(n))throw Error('Thiếu model '+n.k)
 }
 for(let p of d.plans){
  if(!Array.isArray(p.items)||!Array.isArray(p.boundary)||!p.boundary.every(point)||![p.view.x,p.view.y,p.view.z].every(num)||p.view.z<0||(p.view.z>0&&p.view.z<.01)||p.view.z>150)throw Error('Mặt bằng không hợp lệ')
  if(p.roads!=null&&(!Array.isArray(p.roads)||p.roads.some(r=>typeof r.name!=='string'||!['main','walk','vehicle','service'].includes(r.type)||!num(r.width)||r.width<=0||!Array.isArray(r.points)||r.points.length<2||!r.points.every(point))))throw Error('Đường không hợp lệ')
  if(p.power&&(!Array.isArray(p.power.poles)||!p.power.poles.every(point)||!Array.isArray(p.power.lines)||!p.power.lines.every(pair=>Array.isArray(pair)&&pair.length===2&&pair.every(i=>Number.isInteger(i)&&p.power.poles[i]))))throw Error('Tuyến điện không hợp lệ')
  if(p.guides!=null&&(!Array.isArray(p.guides)||p.guides.some(g=>!['pipe','fence'].includes(g.type)||!Array.isArray(g.points)||!g.points.every(point))))throw Error('Lỗi tuyến ống hoặc hàng rào')
  function keepNode(n,level=0){
   if(level>20)throw Error('Nhóm quá sâu')
   if(['arena','arrival','checkpoint'].includes(n.k))return false
   if(n.k==='cars04t'){n.returnPoint=true;n.name='Bãi tập kết xe · Điểm trở về'}
   if(Array.isArray(n.kids)){n.kids=n.kids.filter(k=>keepNode(k,level+1));return n.kids.length>0}
   return true
  }
  p.items=p.items.filter(n=>keepNode(n))
  if(p.roads)p.roads=p.roads.filter(r=>r.name!=='Trạm kiểm soát')
  p.items.forEach(x=>check(x,0))
 }
 if(d.plans.length<4){
  let old=d.plans.length
  while(d.plans.length<4)d.plans.push(plans[d.plans.length]||initial(d.plans.length))
  d.tab=3
 }
 plans=d.plans;tab=[0,1,2,3].includes(d.tab)?d.tab:0;hist=[[],[],[],[]];future=[[],[],[],[]];selected.clear()
}
const unit=1000
function paths(rings){return rings.map(r=>r.map(([x,y])=>({X:Math.round(x*unit),Y:Math.round(y*unit)})))}
function clip(a,b=[],op=CL.ClipType.ctUnion){
 if(!a.length)return []
 let c=new CL.Clipper(),out=[]
 c.AddPaths(a,CL.PolyType.ptSubject,true)
 if(b.length)c.AddPaths(b,CL.PolyType.ptClip,true)
 c.Execute(op,out,CL.PolyFillType.pftNonZero,CL.PolyFillType.pftNonZero)
 return out
}
const area=a=>Math.abs(a.reduce((s,p)=>s+CL.Clipper.Area(p),0))/1e6
function analyze(p){
 let boundsPath=p.boundary.length?paths([p.boundary]):[],all=[],issues=[],shapes=[],clash=new Set()
 function warn(a,b,shape,kind){
  let v=area(shape)
  if(v<.0005)return
  if(b&&v<12&&sockets(a).some(e=>sockets(b).some(f=>near(e,f)<.001)))kind='Phần giao tại đầu nối'
  issues.push({id:a.id,other:b?.id,what:kind,name:title(a)+(b?' ↔ '+title(b):''),area:v,shape})
  clash.add(a.id);if(b)clash.add(b.id)
 }
 for(const n of p.items){
  if(pin(n))continue
  let rings=polygons(n),bbox=box(rings.flat()),path=clip(paths(rings))
  all.push(...path)
  if(boundsPath.length){
   const surface=p.cliff&&['shelter','range','range04'].includes(n.k)?clip(path,paths([[[-1e6,0],[1e6,0],[1e6,1e6],[-1e6,1e6]]]),CL.ClipType.ctIntersection):path
   warn(n,null,clip(surface,boundsPath,CL.ClipType.ctDifference),'Vượt ranh')
  }
  for(let o of shapes){
   if(o.b.r<=bbox.l||o.b.l>=bbox.r||o.b.b<=bbox.t||o.b.t>=bbox.b)continue
   warn(n,o.n,clip(path,o.path,CL.ClipType.ctIntersection),'Chồng lấn')
  }
  if(n.kids){
   const parts=n.kids.filter(v=>!pin(v)).map(v=>combine(v,n)).map(v=>({n:v,b:bounds(v),path:paths(polygons(v))}))
   let clashes=[]
   parts.forEach((a,i)=>{for(let b of parts.slice(0,i))if(a.b.r>b.b.l&&a.b.l<b.b.r&&a.b.b>b.b.t&&a.b.t<b.b.b){
    const overlap=clip(a.path,b.path,CL.ClipType.ctIntersection)
    if(area(overlap)<12&&sockets(a.n).some(e=>sockets(b.n).some(f=>near(e,f)<.002)))continue
    clashes.push(...overlap)
   }})
   if(clashes.length)warn(n,null,clip(clashes),'Chồng trong nhóm')
  }
  shapes.push({n,b:bbox,path})
 }
 const routes=roadStats(p)
 if(routes.foot.length){
  const road={id:'network',name:'Đường & sân'}
  for(let o of shapes)warn(o.n,road,clip(leaves(o.n).some(v=>C[v.k]?.obstacles)?paths(polygons(o.n,true)):o.path,routes.foot,CL.ClipType.ctIntersection),'Đường giao công trình')
  if(boundsPath.length)warn(road,null,clip(routes.foot,boundsPath,CL.ClipType.ctDifference),'Đường vượt ranh')
  all.push(...routes.foot)
 }
 let union=clip(all),total=area(boundsPath),used=area(union),inside=total?area(clip(union,boundsPath,CL.ClipType.ctIntersection)):used
 return {routes,issues,clash,total,used,inside,free:Math.max(0,total-inside)}
}
function segments(n){
 let a=[]
 for(const ring of polygons(n))for(let i=1;i<ring.length;i++)a.push([ring[i-1],ring[i]])
 if(!a.length)a.push([[n.x,n.y],[n.x,n.y]])
 return a
}
function distance(n,m){
 if(area(clip(paths(polygons(n)),paths(polygons(m)),CL.ClipType.ctIntersection))>0)return 0
 let best=Infinity
 function test([x,y],[a,b],[c,d]){
  let u=c-a,v=d-b,t=Math.max(0,Math.min(1,((x-a)*u+(y-b)*v)/(u*u+v*v||1)))
  best=Math.min(best,(x-a-u*t)**2+(y-b-v*t)**2)
 }
 let aa=segments(n),bb=segments(m)
 for(let [a,b] of aa)for(let [c,d] of bb){test(a,c,d);test(b,c,d);test(c,a,b);test(d,a,b)}
 return Math.sqrt(best)
}
function fitted(p,w,h,only){
 let pts=only?only.flatMap(n=>polygons(n).flat().concat([[n.x,n.y]])):[...p.boundary,...(p.roads||[]).flatMap(r=>r.points),...p.items.filter(n=>!n.hidden).flatMap(n=>polygons(n).flat().concat([[n.x,n.y]]))]
 let b=pts.length?box(pts):{w:280,d:220,x:0,y:0}
 return {x:b.x,y:b.y,z:Math.max(.01,Math.min(32,(w-104)/(b.w||24),(h-116)/(b.d||24)))}
}
function fit(nodes){plan().view=fitted(plan(),W,H,nodes);draw();save()}
function screen([x,y],v=view(),w=W,h=H){return [(x-v.x)*v.z+w/2,(y-v.y)*v.z+h/2]}
function world([x,y]){return [(x-W/2)/view().z+view().x,(y-H/2)/view().z+view().y]}
function zoom(f,at=[W/2,H/2]){
 let b=world(at),v=view()
 v.z=Math.max(.01,Math.min(150,v.z*f))
 let a=world(at);v.x+=b[0]-a[0];v.y+=b[1]-a[1]
 draw();save()
}
function pathOf(g,rings,project){
 g.beginPath()
 for(const r of rings){
  r.forEach((v,i)=>{let a=project(v);if(i)g.lineTo(...a);else g.moveTo(...a)})
  g.closePath()
 }
}
function drawPlan(g,p,w,h,v,res,interactive=false,idx=tab){
 const pt=o=>screen(o,v,w,h),z=v.z
 let gridUnit=10**Math.floor(Math.log10(90/z))
 if(gridUnit*z<35)gridUnit*=5
 else if(gridUnit*z<70)gridUnit*=2
 function line(a,b,col,width=1){
  g.strokeStyle=col;g.lineWidth=width;g.beginPath();g.moveTo(...a);g.lineTo(...b);g.stroke()
 }
 function text(s,x,y,col='#eef6ff',sz=12,align='center'){
  g.fillStyle=col;g.font='600 '+sz+'px Segoe UI,Arial';g.textAlign=align;g.textBaseline='middle';g.fillText(s,x,y)
 }
 function tag(s,x,y,col='#d9ebff',sz=11){
  g.font='600 '+sz+'px Segoe UI,Arial'
  let ww=g.measureText(s).width+12
  g.fillStyle='#07121ff0';g.beginPath();g.roundRect(x-ww/2,y-sz*.83,ww,sz*1.7,4);g.fill();text(s,x,y,col,sz)
 }
 g.save();g.fillStyle='#102538';g.fillRect(0,0,w,h)
 for(let axis of [0,1]){
  let mid=axis?v.y:v.x,dim=axis?h:w,step=gridUnit/5
  for(let j=Math.floor((mid-dim/2/z)/step);j<=(mid+dim/2/z)/step;j++){
   let x=Math.round(dim/2+(j*step-mid)*z)+.5
   line(axis?[0,x]:[x,0],axis?[w,x]:[x,h],j===0?'#508299':j%5?'#172f43':'#234258')
   if(j%5===0&&x>9&&x<dim-7)text(String(+(j*step).toFixed(3)),axis?18:x,axis?x:12,'#90acbf',10)
  }
 }
 if(p.cliff)drawCliff(g,pt,z,w,h,text)
 if(p.boundary.length){
  pathOf(g,[p.boundary],pt);g.fillStyle='#98d4f00b';g.fill();g.setLineDash([7,5]);g.strokeStyle='#9eb5cc';g.lineWidth=1.6;g.stroke();g.setLineDash([])
 }
 drawRoutes(g,p,pt,z,line,tag,interactive)
 const visible=p.items.filter(n=>!n.hidden)
 const order=interactive?[...visible.filter(n=>!selected.has(n.id)),...visible.filter(n=>selected.has(n.id))]:visible
 const names=[]
 for(let n of order){
  let [x,y]=pt([n.x,n.y]),sel=interactive&&selected.has(n.id),c=color(n)
  if(pin(n)){names.push({n,x,y,c:'#ffce92',sel,marker:true});continue}
  const b=size(n)
  if(n.k==='se_plaza')drawMeadow(g,p,n,pt,z)
  let rings=polygons(n)
  pathOf(g,rings,pt);g.fillStyle=c+(sel?'99':n.daily?'aa':p.cliff&&['homes','shops'].includes(n.k)?'a1':'51');g.fill('nonzero')
  g.strokeStyle=sel?'#fff':c;g.lineWidth=sel?2.4:1.25;g.stroke()
  if(C[n.k]?.obstacles){
   pathOf(g,polygons(n,true),pt);g.fillStyle=c+'bb';g.fill('nonzero')
  }
  if(p.cliff&&['range','range04'].includes(n.k))drawRangeEntry(n,pt,z,line,text,!interactive||labels)
  if((n.kids&&!n.ring&&!p.cliff)||sel){
   let a=bounds(n);g.strokeStyle=sel?'#fff9':'#dbeaff66';g.lineWidth=1;g.setLineDash([4,5]);g.strokeRect(...pt([a.l,a.t]),a.w*z,a.d*z);g.setLineDash([])
  }
  if(n.hall&&z>1.45&&(!interactive||labels)){
   for(const o of leaves(n)){
    if(!C[o.k])continue
    const q=pt(move([0,C[o.k].d/2+1.7],o))
    g.save();g.translate(...q);g.rotate(rad(o.a))
    g.beginPath();g.moveTo(0,4);g.lineTo(-4,-2);g.lineTo(4,-2);g.closePath()
    g.fillStyle='#ffefb2';g.strokeStyle='#614315';g.lineWidth=1;g.stroke();g.fill();g.restore()
   }
  }
  if(!n.ring||sel)names.push({n,x,y,c,b,sel})
  if(n.ring){
   for(let o of leaves(n)){
    let q=pt([o.x,o.y])
    if(o.k==='tower'){g.fillStyle='#ffe5a5';g.fillRect(q[0]-3.2,q[1]-3.2,6.4,6.4)}
    if(o.k==='gate')tag(o.y<0?'CỔNG HẬU CẦN':'CỔNG NAM',q[0],q[1]+(o.y<0?-14:14),'#ffd398',11)
   }
  }
 }
 drawGuides(g,p,pt,line)
 drawDistribution(g,p,pt,z,line,text,interactive)
 if(!interactive||warnings&&(!drag||drag.kind!=='move')){
  for(const issue of res.issues){
   let ids=[issue.id,issue.other].filter(id=>id&&id!=='network')
   if(ids.some(id=>!visible.some(n=>n.id===id)))continue
   pathOf(g,issue.shape,o=>pt([o.X/unit,o.Y/unit]))
   g.fillStyle=issue.other?'#ff3a4533':'#ff655014';g.fill('evenodd')
   g.strokeStyle=issue.other?'#ff7476':'#e58579';g.lineWidth=1;g.stroke()
  }
 }
 if(p.boundary.length){
  pathOf(g,[p.boundary],pt);g.setLineDash([6,5]);g.strokeStyle='#f5deaa';g.lineWidth=1.8;g.stroke();g.setLineDash([])
 }
 if(interactive)callouts=[]
 const taken=[]
 for(let {n,x,y,c,b,sel,marker} of names.reverse()){
  if(p.cliff&&!n.hall&&!sel&&n.kids?.length>=15&&['homes','shops'].includes(n.k)){
   if(interactive&&z>1.8)continue
   y=pt([n.x,bounds(n).t])[1]-26
  }
  if(n.east&&interactive&&!sel&&z<1.35&&n.name==='Rào bãi đáp cũ')continue
  if(n.daily&&interactive&&!sel&&z<1.35&&(n.minor||n.kids.length<9))continue
  if(n.k==='helipad'&&!sel)y-=24*z
  const origin=[x,y]
  if(marker&&n.k!=='helipad'){g.fillStyle=c;g.beginPath();g.arc(x,y,5,0,PI*2);g.fill();y-=14}
  if(!sel&&interactive&&!labels)continue
  if(!p.cliff&&!sel&&interactive&&!marker&&visible.length>15&&Math.max(b.w,b.d)*z<39)continue
  if(p.cliff&&interactive&&!sel&&z<1.35&&((marker&&!['plaza'].includes(n.k))||n.k.startsWith('market')||n.k==='shops'&&n.kids?.length<3||n.k==='homes'&&n.kids?.length<3))continue
  const sz=interactive?11:15
  let name=(n.locked?'◆ ':'')+title(n)
  g.font='600 '+sz+'px Segoe UI,Arial'
  let ww=Math.max(95,g.measureText(name).width)+10
  if(!sel&&(x<0||x>w||y<0||y>h))continue
  function free(X,Y){
   return X>ww/2+10&&X<w-ww/2-10&&Y>38&&Y<h-30&&!taken.some(q=>Math.abs(q.x-X)<(ww+q.w)/2&&Math.abs(q.y-Y)<sz*3.9)
  }
  if(n.daily&&!sel&&interactive&&z>=1.8&&free(x,y)){
   const edge=x<w/2?ww/2+16:w-ww/2-16
   if(free(edge,y)&&Math.abs(edge-x)<w*.4){
    x=edge;line(origin,[x,y],c,1)
   }
  }
  if(!sel&&!free(x,y)){
   let best=Infinity,pos=null
   for(let r=1;r<=10;r++)for(let j=0;j<16;j++){
    let a=PI*j/8,dx=Math.round(78*r*Math.cos(a)),dy=Math.round(sz*4*r*Math.sin(a))
    if(free(x+dx,y+dy)&&Math.hypot(dx,dy)<best){best=Math.hypot(dx,dy);pos=[x+dx,y+dy]}
   }
   if(!pos||best>Math.min(w*.44,sz*23))continue
   ;[x,y]=pos
   line(origin,pos,c,1.25)
   g.beginPath();g.arc(...origin,3,0,PI*2);g.fillStyle=c;g.fill()
  }
  if(sel){x=Math.min(w-ww/2-4,Math.max(ww/2+4,x));y=Math.min(h-35,Math.max(36,y))}
  taken.push({x,y,w:ww})
  if(interactive)callouts.push({x,y,w:ww,id:n.id})
  tag(name,x,y-sz*.85,sel?'#fff':c,sz)
  tag(marker?(n.k==='helipad'?'Sân dự kiến Ø 60 stud':p.roads&&n.k==='plaza'?'Sân dự kiến Ø 80 stud':'Chưa có model'):dim(b),x,y+sz*.93,'#e6f0fa',sz-1)
 }
 if(interactive&&chosen().length===1&&!one().locked&&!pin(one())&&!one().hidden&&tool==='pick'){
  let n=one(),a=handle(n),o=pt([n.x,n.y])
  line(o,a,'#fffd');g.beginPath();g.arc(...a,10,0,PI*2);g.fillStyle='#6fdfcd';g.fill();text('↻',...a,'#0b1c23',15)
 }
 if(interactive){
  if(tool==='boundary'||tool==='rule'){
   let a=tool==='boundary'?draft:measure
   if(a.length){
    let pts=a.map(pt)
    if(tool==='rule'&&a.length===1)pts.push(pt(cursor))
    for(let j=1;j<pts.length;j++)line(pts[j-1],pts[j],'#ffdb83',2)
    if(tool==='boundary'&&pts.length>2)line(pts.at(-1),pts[0],'#ffdb83',2)
    for(let q of pts){g.beginPath();g.arc(...q,5,0,PI*2);g.fillStyle='#ffda79';g.fill()}
    if(tool==='rule'){let [a,b]=pts;tag(fmt(Math.hypot(a[0]-b[0],a[1]-b[1])/z)+' stud',(a[0]+b[0])/2,(a[1]+b[1])/2-13,'#ffdb83')}
   }
  }
  $('factor').textContent=fmt(z)+' px/stud'
  $('scale').textContent='Ô lớn '+fmt(gridUnit)+' stud'
 }else{
  tag(idx===3?'04   /   CỬA HẦM    •    KHU ĐỊNH CƯ CHÂN NÚI':idx===2?'CỬA HẦM  /  03   •   PHƯƠNG ÁN ĐỀ XUẤT':idx===1?warning:'CỬA HẦM  /  BẢN TỰ QUY HOẠCH',w/2,32,idx===1?'#ffb689':'#72e3d1',16)
  if(p.roads?.length)tag(p.cliff?'Vàng · phố chính    /    Xanh ngọc · đi bộ    /    Cam · xe    /    Lam · ống nước    /    Xanh lá · rào mềm    /    Ô vuông · tháp':'Vàng · trục chính     /     Xanh ngọc · đi bộ     /     Cam · xe     /     Xanh lam · hậu cần     /     Ô vuông · tháp canh',w/2,h-46,'#d8e6ef',13)
  tag('X sang phải · Bắc ↑ · Ô lớn '+fmt(gridUnit)+' stud · '+p.items.length+' khối',w/2,h-19,'#bde0f4',14)
 }
 text('B ↑',w-24,32,'#a9c6dc',12);g.restore()
}
function draw(){
 if(!analysis||W<10||H<10)return
 $('intro').hidden=!!list().length||!!plan().boundary.length||tool!=='pick'
 drawPlan(ctx,plan(),W,H,view(),analysis,true)
}
function resize(){
 let box=map.getBoundingClientRect(),d=Math.min(devicePixelRatio,2)
 W=box.width;H=box.height;map.width=W*d;map.height=H*d;ctx.setTransform(d,0,0,d,0,0)
 if(!view().z)plan().view=fitted(plan(),W,H)
 draw()
}
function handle(n){
 let q=screen([n.x,n.y]),p=rot([0,-Math.max(50,Math.min(115,size(n).d/2*view().z+26))],n.a)
 return [q[0]+p[0],q[1]+p[1]]
}
function hit(q){
 let label=callouts.find(l=>Math.abs(l.x-q[0])<=l.w/2&&Math.abs(l.y-q[1])<19)
 if(label)return list().find(n=>n.id===label.id)
 let candidates=list().filter(n=>!n.hidden).reverse()
 return candidates.find(n=>{let a=screen([n.x,n.y]);return !n.ring&&Math.abs(a[0]-q[0])<17&&Math.abs(a[1]-q[1])<13})||candidates.find(n=>{
  if(pin(n))return false
  pathOf(ctx,polygons(n),v=>screen(v))
  return ctx.isPointInPath(q[0]*map.width/W,q[1]*map.height/H)
 })
}
function model(k){
 if(k==='homes'||k==='shops')return family(k)
 return node(k)
}
const keys=['homes','shops',...Object.keys(C),...Object.keys(missing)]
function mini(canvas,n){
 let g=canvas.getContext('2d'),b=size(n),z=70/Math.max(b.w,b.d,1)
 if(pin(n)){g.fillStyle='#ffa06e';g.font='bold 40px Arial';g.fillText('?',27,55);return}
 pathOf(g,polygons(n),([x,y])=>[40+(x-n.x)*z,40+(y-n.y)*z])
 g.fillStyle=color(n)+'75';g.fill();g.strokeStyle=color(n);g.lineWidth=1.8;g.stroke()
}
const templates=keys.map(model)
const category=n=>C[n.k]?.cat||(pin(n)?'Chưa có model':'Cụm chính')
const cats=[...new Set(templates.map(category))]
function cards(){
 let q=$('search').value.toLowerCase(),cat=$('category').value,root=$('cards'),scroll=root.scrollTop
 root.replaceChildren()
 let filtered=(placed?list():templates).filter(n=>(!cat||category(n)===cat)&&(title(n)+' '+n.k).toLowerCase().includes(q))
 $('count').textContent=filtered.length+' mục'
 for(let name of cats){
  let group=filtered.filter(n=>category(n)===name)
  if(!group.length)continue
  let h=document.createElement('h3');h.textContent=name+' · '+group.length;root.append(h)
  for(let n of group){
   let div=document.createElement('div')
   div.className='card'+(selected.has(n.id)?' selected':'')+(n.hidden?' off':'')
   let d=pin(n)?'Chưa có model':dim(size(n))
   div.innerHTML='<canvas width="80" height="80"></canvas><div class="spacer"><b>'+esc(title(n))+'</b><small>'+d+'</small></div><button title="'+(placed?'Ẩn hoặc hiện':'Thêm vào tâm')+'">'+(placed?(n.hidden?'○':'◉'):'+')+'</button>'
   mini(div.firstChild,n)
   div.title=C[n.k]?.note||title(n)
   if(!placed){
    div.draggable=true
    div.ondragstart=e=>{e.dataTransfer.setData('text/plain',n.k);e.dataTransfer.effectAllowed='copy'}
    div.onclick=()=>add(n.k,[view().x,view().y])
   }else{
    div.onclick=e=>{if(e.target.closest('button')){change(()=>n.hidden=!n.hidden);return}
     if(e.shiftKey)toggle(n);else selected=new Set([n.id])
     if(n.hidden)n.hidden=false
     refresh(false);fit(chosen().length?chosen():null)}
   }
   root.append(div)
  }
 }
 if(!filtered.length)root.innerHTML='<p>Không có khối phù hợp.</p>'
 root.scrollTop=scroll
}
function toggle(n){if(selected.has(n.id))selected.delete(n.id);else selected.add(n.id)}
function unique(n){
 n.id=uid()
 if(n.kids)n.kids.forEach(unique)
 return n
}
function add(k,[x,y]){
 if(!keys.includes(k))return
 let n=model(k);n.x=x;n.y=y
 place([n],0,0)
 mode('pick');change(()=>{list().push(n);selected=new Set([n.id])})
 if(Math.max(size(n).w*view().z/W,size(n).d*view().z/H)>.93)fit()
}
function sockets(n){
 return leaves(n).flatMap(o=>(C[o.k]?.ports||[]).map(v=>move(v,o)))
}
function place(items,dx,dy){
 let a=items[0];if(!a)return
 if(grid){dx=Math.round(a.x+dx)-a.x;dy=Math.round(a.y+dy)-a.y}
 let target=12/view().z,correction
 if(snap){
  let ends=items.flatMap(sockets)
  if(ends.length)for(let n of list()){
   if(items.includes(n)||n.hidden)continue
   for(let [x,y] of sockets(n))for(let [p,q] of ends){
    let d=Math.hypot(x-p-dx,y-q-dy)
    if(d<target){target=d;correction=[x-p,y-q]}
   }
  }
 }
 if(correction)[dx,dy]=correction
 for(let n of items){n.x+=dx;n.y+=dy}
}
function split(n){
 let kids=n.kids||preset(n.k)
 let parts=kids.map(c=>combine(c,n))
 plan().items=list().filter(v=>v!==n).concat(parts)
 selected=new Set(parts.map(v=>v.id))
}
function action(k){
 let a=chosen(),n=a[0],locked=a.some(v=>v.locked)
 if(!n)return
 if(locked&&!['lock','hide','focus','dup'].includes(k)){toast('Mở khóa trước khi sửa');return}
 if(k==='focus'){fit(a);return}
 change(()=>{
  if(k==='lock')a.forEach(v=>v.locked=!locked)
  if(k==='hide'){let state=!a.every(o=>o.hidden);a.forEach(v=>v.hidden=state)}
  if(k==='dup'){
   let b=copy(a).map(unique)
   for(let o of b){o.x+=12/view().z;o.y+=12/view().z;o.locked=o.hidden=false}
   list().push(...b);selected=new Set(b.map(o=>o.id))
  }
  if(k==='del'){plan().items=list().filter(v=>!selected.has(v.id));selected.clear()}
  if(k==='group'&&a.length>1){
   if(a.some(pin)){toast('Ghim chưa có model chỉ dùng để đánh dấu.');return}
   let z=group(a,'Nhóm '+(list().filter(x=>x.k==='group').length+1))
   plan().items=list().filter(v=>!selected.has(v.id)).concat(z);selected=new Set([z.id])
  }
  if(k==='split'&&a.length===1&&(n.kids||['command','infra'].includes(n.k)))split(n)
  if(k==='turn'){
   let b=a.length===1?a[0]:bounds(group(a,''))
   for(let o of a){let [x,y]=rot([o.x-b.x,o.y-b.y],90);o.x=x+b.x;o.y=y+b.y;o.a=norm(o.a+90)}
  }
 })
}
function detail(){
 let a=chosen(),n=a[0],el=$('detail')
 if(!n){
  el.innerHTML='<h2>Thông tin khu</h2><p>Chọn một khối để xem số đo thật, vị trí và góc xoay. Chọn hai khối để đo khoảng cách gần nhất.</p><small>Kích thước theo trục gốc của model. Diện tích tính theo hình chiếu nhìn từ trên.</small>'
  if(tab===3)el.innerHTML='<h2>04 · Dưới chân núi</h2><p>Vách đá chạy ngang ở Z = 0. Hầm, sảnh chờ và 7 làn bắn nằm trong núi. Sân trước trường bắn nối đường từ chợ. Hai đầu tường tựa vào chân vách.</p><small>Vách đá, ống nước, rào mềm và đường là lớp quy hoạch. Chọn cụm rồi bấm Tách cụm để chỉnh từng phần.</small>'
  if(tab===3){
   const shortcuts=document.createElement('p')
   for(const [prefix,label] of [['res','Xem xóm dân'],['market','Xem chợ'],['daily','Góc sản xuất & sinh hoạt'],['range','Trường bắn'],['east','Góc Đông Nam']]){
    const parts=prefix==="east"?list().filter(o=>o.east&&!o.hidden):prefix==="daily"?list().filter(o=>o.daily&&!o.hidden&&o.x< -275):list().filter(o=>!o.hidden).flatMap(leaves).filter(o=>(prefix==='range'?o.k==='range04':o.k.startsWith(prefix))&&(prefix!=='res'||o.x<0))
    if(!parts.length)continue
    const btn=document.createElement('button')
    btn.dataset.focus=prefix;btn.textContent=label;btn.onclick=()=>fit(parts)
    shortcuts.append(btn,' ')
   }
   el.querySelector('h2').after(shortcuts)
  }
  if(tab===2)el.innerHTML='<h2>03 · Cửa Hầm</h2><p>Tháp canh được đánh dấu bằng ô vàng. Chọn Đường để chỉnh các nút. Mở khóa nhóm tường để tách từng nhịp.</p><small>Phương án đề xuất theo model thật. Sân trung tâm và đường là phần quy hoạch.</small>'
  return
 }
 let single=a.length===1,locked=a.some(o=>o.locked),b=single?size(n):bounds(group(a,'')),html=''
 html+='<h2>'+esc(single?title(n):a.length+' khối đang chọn')+'</h2>'
 html+=single&&n.k==='helipad'?'<strong>Ø 60 stud · dự kiến</strong><p>Sân phẳng tính vào diện tích đường và sân. Chưa có model trực thăng.</p>':single&&pin(n)?'<strong>Chưa có model</strong><p>Chỉ đánh dấu vị trí. Không tính diện tích hay va chạm.</p>':'<strong>'+dim(b)+'</strong>'
 if(single){
  if(!pin(n))html+='<small>'+fmt(area(clip(paths(polygons(n)))))+' stud²'+(b.h?' · Cao '+fmt(b.h)+' stud':' · '+leaves(n).length+' phần')+'</small>'
  if(C[n.k])html+='<p>'+esc(C[n.k].note)+'</p>'
  let disabled=locked?' disabled':''
  html+='<div class="num">'+['x','y','a'].map((k,i)=>'<label>'+['X · Đông (+)','Z · Nam (+)','Góc (°)'][i]+'<input type="number" step="any" id="v'+k+'" value="'+Number(n[k].toFixed(3))+'"'+disabled+'></label>').join('')+'<label>Hướng<input type="range" min="0" max="360" step=".1" id="angle" value="'+n.a+'"'+disabled+'></label></div>'
  if(n.kids)html+='<input id="rename" aria-label="Tên nhóm" maxlength="50" value="'+esc(n.name)+'"'+disabled+'>'
  if(C[n.k])html+='<small>Nguồn · '+esc(C[n.k].source)+'</small>'
 }
 if(a.length===2&&!a.some(pin))html+='<p>Khoảng cách mép gần nhất <b>'+fmt(distance(...a))+' stud</b></p>'
 let actions={focus:'Định vị',dup:'Nhân bản',lock:locked?'Mở khóa':'Khóa',hide:a.every(o=>o.hidden)?'Hiện':'Ẩn',turn:'Xoay 90°',del:'Xóa'}
 if(!single&&!a.some(pin))actions.group='Nhóm'
 else if(n.kids||['command','infra'].includes(n.k))actions.split='Tách cụm'
 html+='<div class="actions">'+Object.entries(actions).map(([k,t])=>'<button data-act="'+k+'">'+t+'</button>').join('')+'</div>'
 el.innerHTML=html
 if(single&&n.hall&&plan().power)tradePanel(el)
 if(single){
  for(let k of ['x','y','a'])$('v'+k).onchange=e=>{let v=e.target.valueAsNumber;if(Number.isFinite(v)&&Math.abs(v)<1e6)change(()=>n[k]=k==='a'?norm(v):v);else detail()}
  let old=n.a
  $('angle').oninput=e=>{n.a=+e.target.value;$('va').value=n.a;draw()}
  $('angle').onchange=e=>{let v=+e.target.value;n.a=old;change(()=>n.a=norm(v))}
  if($('rename'))$('rename').onchange=e=>change(()=>n.name=e.target.value.trim()||'Nhóm')
 }
 el.querySelectorAll('button[data-act]').forEach(b=>b.onclick=()=>action(b.dataset.act))
}
function refresh(full=true){
 if(full||!analysis)analysis=analyze(plan())
 $('undo').disabled=!hist[tab].length;$('redo').disabled=!future[tab].length
 $('tab0').classList.toggle('on',!tab);$('tab1').classList.toggle('on',tab===1);$('tab2').classList.toggle('on',tab===2);$('tab3').classList.toggle('on',tab===3);$('pipeKey').hidden=$('fenceKey').hidden=!plan().cliff;$('warning').hidden=tab!==1
$('power').hidden=$('hub').hidden=!plan().power
 $('powerKey').hidden=!plan().power||!showPower
 $('legend').hidden=$('routes').hidden=!plan().roads?.length
 if(!view().z)plan().view=fitted(plan(),W,H)
 let {total,used,inside,free,issues}=analysis
 let rows=[['Khối đã đặt',list().length],['Diện tích ranh',total?fmt(total):'Chưa vẽ'],[plan().cliff?'Gồm cả phần ngầm':'Đã dùng',fmt(used)],[plan().cliff?'Khu ngoài trời':'Trong ranh',total?fmt(inside):'—'],['Còn trống',total?fmt(free):'—']]
 if(plan().roads?.length)rows.push(['Khung quy hoạch',dim(box(plan().boundary.length?plan().boundary:[[0,0]]))],['Mạng đường',fmt(analysis.routes.length)+' stud'],['Đường và sân',fmt(analysis.routes.surface)])
 $('summary').innerHTML='<div class="row"><h2>Mặt bằng</h2><small>stud²</small></div>'+rows.map(([k,v])=>'<div class="row"><span>'+k+'</span><b>'+v+'</b></div>').join('')+'<small>Không đếm trùng diện tích. Khối ẩn vẫn được tính.</small>'
 $('total').textContent=issues.length
 $('alerts').innerHTML=issues.map((a,i)=>'<button data-i="'+i+'">'+esc(a.name)+'<br>'+a.what+' · '+fmt(a.area)+' stud²</button>').join('')||'<p>Không có chồng lấn hay vượt ranh.</p>'
 $('alerts').querySelectorAll('button').forEach(b=>b.onclick=()=>{
  let u=issues[b.dataset.i];selected=new Set([u.id,u.other].filter(id=>id&&id!=='network'));chosen().forEach(n=>n.hidden=false);refresh(false);fit(chosen().length?chosen():null)
 })
 cards();detail();draw();save()
}
function mode(k){
 tool=k;draft=k==='boundary'?copy(plan().boundary):[];measure=[]
 for(let id of ['pick','pan','rule','boundary','routes'])$(id).classList.toggle('on',k===id)
 map.style.cursor=k==='pick'?'default':k==='pan'?'grab':'crosshair'
 let hint=$('hint');hint.hidden=['pick','pan'].includes(k)
 if(k==='routes')hint.innerHTML='Kéo nút để sửa đường · Esc để kết thúc'
 if(k==='rule')hint.textContent='Chọn hai điểm để đo · Esc thoát'
 if(k==='boundary'){
  hint.innerHTML='Kéo đỉnh · Bấm cạnh để chèn · Chuột phải bỏ đỉnh<br><button id="accept">Áp dụng</button> <button id="redraw">Vẽ lại</button> <button id="unbound">Bỏ ranh</button> <button id="cancel">Hủy</button>'
  $('redraw').onclick=()=>{draft=[];draw()}
  $('unbound').onclick=()=>{change(()=>plan().boundary=[]);mode('pick')}
  $('cancel').onclick=()=>mode('pick')
  $('accept').onclick=()=>{
   let a=paths([draft])
   if(draft.length<3||area(a)<.01||CL.Clipper.SimplifyPolygon(a[0],CL.PolyFillType.pftEvenOdd).length!==1){toast('Cần ít nhất ba đỉnh, đường bao không tự cắt.');return}
   change(()=>plan().boundary=draft);mode('pick')
  }
 }
 draw()
}
function local(e){let b=map.getBoundingClientRect();return [e.clientX-b.left,e.clientY-b.top]}
function near(p,q){return Math.hypot(p[0]-q[0],p[1]-q[1])}
function rounded(p){return grid?p.map(Math.round):p}
function down(e){
 if(e.button===2)return
 map.focus();map.setPointerCapture(e.pointerId)
 let q=local(e),a=world(q);cursor=a
 if(space||tool==='pan'||e.button===1){drag={kind:'pan',q,v:{...view()}};return}
if(tool==='pick'&&showPower&&plan().power){
  const pole=plan().power.poles.find(o=>near(screen(o),q)<8)
  if(pole){drag={kind:'road',a,nodes:[pole]};return}
 }
 if(tool==='routes'){
  const points=plan().roads.flatMap(r=>r.points)
  const best=points.map(o=>[near(screen(o),q),o]).sort((a,b)=>a[0]-b[0])[0]
  if(best&&best[0]<11)drag={kind:'road',a,nodes:points.filter(o=>near(o,best[1])<.001)}
  else drag={kind:'pan',q,v:{...view()}}
  return
 }
 if(tool==='rule'){if(measure.length===2)measure=[];measure.push(rounded(a));draw();return}
 if(tool==='boundary'){
  let j=draft.findIndex(v=>near(screen(v),q)<10)
  if(j<0){
   j=draft.length
   if(j>2)for(let i=0;i<draft.length;i++){
    let u=screen(draft[i]),v=screen(draft[(i+1)%draft.length])
    if(near(u,q)+near(q,v)-near(u,v)<.6){j=i+1;break}
   }
   draft.splice(j,0,rounded(a))
  }
  drag={kind:'vertex',j};draw();return
 }
 let n=one()
 if(chosen().length===1&&!pin(n)&&!n.locked&&!n.hidden&&near(q,handle(n))<15){
  drag={kind:'rotate',n,a};return
 }
 n=hit(q)
 if(!n){selected.clear();refresh(false);drag={kind:'pan',q,v:{...view()}};return}
 if(e.shiftKey||e.ctrlKey){toggle(n);refresh(false);return}
 if(!selected.has(n.id))selected=new Set([n.id])
 refresh(false)
 let items=chosen()
 if(items.some(n=>n.locked))return
 drag={kind:'move',a,items,base:items.map(n=>[n.x,n.y])}
}
function motion(e){
 let q=local(e),a=world(q);cursor=rounded(a)
 $('xy').textContent='X '+fmt(a[0])+' · Z '+fmt(a[1])
 if(!drag){if(tool==='rule')draw();return}
 let d=drag
 if(d.kind==='pan'){view().x=d.v.x-(q[0]-d.q[0])/view().z;view().y=d.v.y-(q[1]-d.q[1])/view().z}
 else if(d.kind==='vertex')draft[d.j]=rounded(a)
 else{
  if(!d.mark){if(near(d.a,a)*view().z<2)return;undoMark();d.mark=true}
  if(d.kind==='road'){for(let point of d.nodes)[point[0],point[1]]=cursor}
  else if(d.kind==='rotate'){
   d.n.a=norm(Math.atan2(a[1]-d.n.y,a[0]-d.n.x)*180/PI+90)
   if(e.shiftKey)d.n.a=norm(Math.round(d.n.a/15)*15)
  }else{
   d.items.forEach((n,i)=>[n.x,n.y]=d.base[i])
   place(d.items,a[0]-d.a[0],a[1]-d.a[1])
  }
  if(one()&&$('vx'))for(let k of ['x','y','a'])$('v'+k).value=one()[k].toFixed(2)
 }
 draw()
}
function up(){
 if(!drag)return
 let d=drag;drag=null
 if(d.mark)refresh();else save()
}
function dialog(title,html){
 $('dlgTitle').textContent=title;$('content').innerHTML=html;$('dialog').showModal()
}
function start(){
 try{let stored=localStorage.getItem(storeKey);if(stored||seed)fromDoc(stored?JSON.parse(stored):seed)}catch(e){if(seed)fromDoc(seed);toast('Không dùng được bản lưu cục bộ.')}
 for(let cat of cats)$('category').add(new Option(cat,cat))
 $('category').onchange=$('search').oninput=cards
 for(let id of ['inventory','placed'])$(id).onclick=()=>{placed=id==='placed';$('inventory').classList.toggle('on',!placed);$('placed').classList.toggle('on',placed);$('category').value=$('search').value='';cards()}
 for(let i=0;i<4;i++)$('tab'+i).onclick=()=>{tab=i;selected.clear();$('warning').hidden=tab!==1;resize();mode('pick');refresh();resize()}
 for(let k of ['pick','pan','rule','boundary','routes'])$(k).onclick=()=>mode(k)
 for(let k of ['snap','grid','labels'])$(k).onclick=()=>{
  if(k==='snap')snap=!snap;if(k==='grid')grid=!grid;if(k==='labels')labels=!labels
  $(k).classList.toggle('on');draw()
 }
 $('warnings').onclick=()=>{warnings=!warnings;$('warnings').classList.toggle('on',warnings);draw()}
$('power').onclick=()=>{showPower=!showPower;$('power').classList.toggle('on',showPower);$('powerKey').hidden=!showPower;draw()}
 $('hub').onclick=()=>{
  const n=list().find(o=>o.k==='se_plaza')
  if(n){Object.assign(view(),{x:n.x,y:n.y,z:Math.min(W/180,H/130)});draw();save()}
 }
 $('fit').onclick=()=>fit();$('plus').onclick=()=>zoom(1.3);$('minus').onclick=()=>zoom(1/1.3)
 $('undo').onclick=()=>rewind(false);$('redo').onclick=()=>rewind(true)
 $('reset').onclick=()=>{if(confirm('Khôi phục bản đang mở về trạng thái ban đầu?')){mode('pick');change(()=>{plans[tab]=initial(tab);selected.clear()})}}
 map.onpointerdown=down;map.onpointermove=motion;map.onpointerup=map.onpointercancel=up
 map.onwheel=e=>{e.preventDefault();zoom(Math.exp(-e.deltaY*.0012),local(e))}
 map.oncontextmenu=e=>{e.preventDefault();if(tool==='boundary'){let i=draft.findIndex(p=>near(screen(p),local(e))<11);if(i>=0)draft.splice(i,1);draw()}}
 map.ondragover=e=>e.preventDefault()
 map.ondrop=e=>{e.preventDefault();add(e.dataTransfer.getData('text/plain'),world(local(e)))}
 window.onkeydown=e=>{
  if($('dialog').open||e.target.closest('input,select,textarea'))return
  let k=e.key.toLowerCase(),mod=e.ctrlKey||e.metaKey
  if(k===' '){e.preventDefault();space=true}
  else if(k==='escape'){selected.clear();mode('pick');refresh(false)}
  else if(mod&&['z','y'].includes(k)){e.preventDefault();rewind(k==='y'||e.shiftKey)}
  else if(k==='delete'||k==='backspace')action('del')
  else if(k==='r'&&!mod)action('turn')
  else if(mod&&k==='d'){e.preventDefault();action('dup')}
  else if(mod&&k==='g'){e.preventDefault();action(e.shiftKey?'split':'group')}
  else if(k==='enter'&&tool==='boundary')$('accept').click()
 }
 window.onkeyup=e=>{if(e.key===' ')space=false};window.onblur=()=>{space=false;up()}
 $('close').onclick=()=>$('dialog').close()
 $('help').onclick=()=>dialog('Cách dùng & số đo','<p>Mũi tên vàng nhạt khi xem gần chợ chỉ mặt bán hàng. 04 dùng hầm và cửa thật, vách núi chỉ biểu diễn trên sơ đồ. Đường nét đứt xanh lam chỉ ống nổi, nét chấm xanh lá chỉ hàng rào mềm. Hai lớp này là hướng tuyến cố định. Bãi tập kết xe là điểm trở về. 03 là bản chữ nhật cũ. Chọn Đường để kéo các nút tim đường, Esc để kết thúc. Tường bao được khóa thành nhóm, có thể mở khóa và tách. Ô vàng nhỏ là tháp canh. Đường giao nhau được tính diện tích một lần.</p><p>Kéo từ thư viện, hoặc bấm + để đặt tại tâm. Chọn trong Đã đặt để tìm khối bị che. Shift + bấm để chọn nhiều. Kéo nút ↻ để xoay, giữ Shift để xoay theo bước 15°. Ctrl + D nhân bản, Ctrl + G nhóm, Ctrl + Shift + G tách.</p><p>Lưới 1 làm tròn tâm về stud nguyên. Nối tường hút các điểm nối trong 12 pixel. Vẽ ranh bằng cách bấm lần lượt các đỉnh rồi Áp dụng. Đo bằng hai lần bấm.</p><p>Trục X sang phải, Z xuống dưới. Dài × rộng đo theo trục gốc từ mesh, không đổi khi xoay. Báo đỏ theo hình chiếu cả mái, không phân biệt cao độ. Mép cột lồng vào tường có thể hiện cảnh báo.</p><p>Núi 09 gắn hầm 04F. Khu chỉ huy lấy từ Can-Cu-85-Bao-Duong.zip. Cửa hầm thuộc núi. Các ghim chưa có model chỉ để tham khảo. Tọa độ mẫu cũ ước theo ảnh, không thu nhỏ công trình.</p><p>Dữ liệu lưu riêng trên máy. Xuất JSON để sao lưu, ZIP để gửi toàn bộ cho người khác.</p>')
 $('export').onclick=showExport;$('load').onclick=()=>$('file').click()
 $('file').onchange=async e=>{
  try{let d=JSON.parse(await e.target.files[0].text());if(confirm('Nhập các bản trong tệp? Các bản không có trong tệp sẽ được giữ lại.')){fromDoc(d);mode('pick');refresh();resize()}}catch(err){toast(err.message)}
  e.target.value=''
 }
 resize();refresh();new ResizeObserver(resize).observe($('surface'))
}








