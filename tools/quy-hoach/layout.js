// X east, Z south. All dimensions below are proposal values in studs.
// Start each side on a corner. All connection points come from the measured kit.
function enclosure(){
 const pieces=[]
 function side(x,z,a,length,gateAt,towers){
  let travel=0
  function attach(k,angle=a,span=16){
   const [dx,dz]=rot([travel,0],a),[px,pz]=rot(C[k].ports[0],angle)
   pieces.push(node(k,x+dx-px,z+dz-pz,angle))
   travel+=span
  }
  attach('turnwall',norm(a+90))
  while(travel<length){
   if(travel===gateAt){attach('post',a,0);attach('gate',a,24);continue}
   let j=travel-(travel>gateAt?24:0)
   let type=towers.includes(travel)?'tower':j%144===32?'repair':j%176===64?'canvas':j%128===96?'power':'wall'
   attach(type)
  }
  if(travel!==length)throw Error('Sai số nhịp tường')
 }
 side(-444,256,0,888,432,[48,240,416,456,664,824])
 side(444,256,270,704,Infinity,[80,288,512,656])
 side(444,-448,180,888,96,[48,136,808])
 side(-444,-448,90,704,Infinity,[32,272,464,640])
 let ring=group(pieces,'Tường bao & hai cổng')
 ring.ring=true;ring.locked=true
 return ring
}
function expanded(){
 const homes=[],shops=[]
 for(let j=0;j<20;j++){
  let east=j>=16
  homes.push(node('res'+(j+1),east?396:-414+44*(j%4),east?44+47*(j-16):45+47*Math.floor(j/4),east?90:(j%2?90:270)))
 }
 for(let j=0;j<18;j++)shops.push(node('market'+(j+1),86+42*(j%6),42+37*Math.floor(j/6),j>=6&&j<12?180:0))
 const items=[enclosure(),node('mountain',-3.5,-218),node('command',-346,-92),
  node('infra',-345,-301,90),node('range',355,-170),node('tavern',-137,88,270),
  node('farm',-182,187),node('cars',155,190),group(homes.slice(0,16),'Xóm Tây · 16 nhà','homes'),
  group(homes.slice(16),'Xóm Đông · 4 nhà','homes'),group(shops,'Phố chợ · 18 quầy','shops'),
  node('plaza',0,88),node('dock',331,141)]
 const roads=[]
 const road=(name,type,width,...points)=>roads.push({name,type,width,points})
 road('Cửa hầm – quảng trường – cổng Nam','main',18,[0,-7],[0,88],[0,252])
 road('Đại lộ chân núi','main',16,[-346,-24],[-346,7],[355,7],[355,-30])
 road('Quán rượu – quảng trường – chợ','main',14,[-106,88],[0,88],[55,88])
 road('Đường xe từ cổng Nam','vehicle',14,[0,237],[134,237],[134,230])
 road('Làn vòng bãi xe','vehicle',14,[134,237],[253,237],[253,190])
 road('Bãi xe – bến hàng','vehicle',14,[232.1,190],[331,190],[331,141])
 road('Bến hàng – cổng hậu cần','vehicle',12,[331,141],[331,18],[427,18],[427,-351],[336,-351],[336,-444])
 road('Tuyến hậu cần phía bắc','service',7,[336,-433],[-345,-433],[-345,-401.5])
 road('Lối vận hành phía tây','service',6,[-345,-417],[-430,-417],[-430,-181],[-346,-181],[-346,-160])
 road('Đường nội khu chỉ huy','service',6,[-430,-181],[-430,7],[-346,7])
 road('Trục xóm Tây','walk',10,[-348,7],[-348,228],[-182,228],[-182,222])
 road('Nông trại – quảng trường','walk',12,[-137,128.1],[-137,141],[0,141],[55,141])
 road('Lối vào nông trại','walk',10,[-182,152.5],[-182,141],[-240,141],[-240,7])
 road('Đường sân chung','walk',10,[-182,141],[-137,141])
 for(let x of [-392,-304])road('Hẻm nhà dân '+Math.abs(x),'walk',6,[x,7],[x,209])
 for(let z of [68,115,162,209])road('Ngõ Tây '+z,'walk',8,[-417,z],[-240,z])
 road('Lối xóm Đông','walk',10,[355,7],[355,210],[396,210])
 for(let z of [68,115,162])road('Ngõ Đông '+z,'walk',8,[355,z],[396,z])
 road('Hành lang chợ','walk',12,[55,7],[55,141],[174,141],[174,150])
 for(let z of [60,98])road('Phố chợ '+z,'walk',10,[55,z],[331,z])
 road('Lối đi bộ vào bãi xe','walk',10,[0,188],[77.9,188])

 return {items,roads,boundary:[[-448,-452],[448,-452],[448,260],[-448,260]],view:{x:0,y:0,z:0}}
}
const roadColors={main:'#f5ca80',walk:'#9ad6c5',vehicle:'#ed9157',service:'#91b1ce',square:'#e9bb70'}
function roadParts(p){
 const parts=[]
 for(const r of p.roads||[]){
  for(let i=1;i<r.points.length;i++){
   let a=r.points[i-1],b=r.points[i],dx=b[0]-a[0],dy=b[1]-a[1],length=Math.hypot(dx,dy)
   if(!length)continue
   let normal=[-dy*r.width/2/length,dx*r.width/2/length]
   let offset=(q,s)=>[q[0]+normal[0]*s,q[1]+normal[1]*s]
   parts.push({r,a,b,length,ring:[offset(a,-1),offset(b,-1),offset(b,1),offset(a,1)]})
  }
 }
 for(const pad of p.items.filter(n=>n.k==='helipad')){
  parts.push({r:{name:'Bãi đáp cũ dự kiến',width:60,type:'square'},pad,ring:Array.from({length:48},(_,i)=>[pad.x+30*Math.cos(PI*i/24),pad.y+30*Math.sin(PI*i/24)])})
 }
 const center=p.items.find(n=>n.k==='plaza')
 if(center&&p.roads?.length)parts.push({r:{name:'Sân quảng trường dự kiến',width:80,type:'square'},ring:Array.from({length:48},(_,i)=>[center.x+40*Math.cos(PI*i/24),center.y+40*Math.sin(PI*i/24)])})
 return parts
}
function roadStats(p){
 const parts=roadParts(p),foot=clip(paths(parts.map(s=>s.ring)))
 const routes=(p.roads||[]).map(r=>({...r,length:parts.filter(v=>v.r===r).reduce((s,v)=>s+v.length,0)}))
 return {foot,routes,length:routes.reduce((s,r)=>s+r.length,0),surface:area(foot)}
}
function drawRoutes(g,p,pt,z,line,tag,interactive){
 for(let part of roadParts(p)){
  const {r,a,b,ring}=part,col=roadColors[r.type]
  if(part.pad?.hidden)continue
  pathOf(g,[ring],pt);g.fillStyle=col+'77';g.fill()
  if(part.pad){
   const {x,y}=part.pad
   for(const dx of [-7,7])line(pt([x+dx,y-11]),pt([x+dx,y+11]),'#eadfb6',3*z)
   line(pt([x-7,y]),pt([x+7,y]),'#eadfb6',3*z)
  }
  if(a){
   g.setLineDash(r.type==='vehicle'?[6,4]:[])
   line(pt(a),pt(b),col,r.type==='main'?2:1.2)
   g.setLineDash([])
   if(z>2.6&&part.length*z>175&&!r.name.startsWith('Sân giao dịch'))tag(r.width+' stud',...pt([(a[0]+b[0])/2,(a[1]+b[1])/2]),col,10)
  }else{g.strokeStyle=col;g.lineWidth=1.8;g.stroke()}
 }
 if(p.cliff&&(!interactive||z>1.5)){
  for(const r of p.roads||[]){
   const code=r.name.match(/^P[123] ·/)?.[0]
   if(code)tag(code.slice(0,2),...pt(r.points[Math.floor(r.points.length/2)]),'#aaffdf',interactive?12:16)
  }
 }
 if(interactive&&tool==='routes')for(const r of p.roads||[])for(const point of r.points){
  g.beginPath();g.arc(...pt(point),4,0,PI*2);g.fillStyle='#fff3cd';g.fill()
 }
}
function roadMeshes(p,doc,chunks,offset){
 for(let type of Object.keys(roadColors)){
  const parts=roadParts(p).filter(s=>s.r.type===type)
  if(!parts.length)continue
  let vs=[],ts=[],min=[Infinity,Infinity,Infinity],max=[-Infinity,-Infinity,-Infinity]
  for(let {ring} of parts){
   let start=vs.length/3
   ring.forEach(([x,z],j)=>{
    let v=[x,-.06+Object.keys(roadColors).indexOf(type)*.01,z]
    vs.push(...v);v.forEach((c,k)=>{min[k]=Math.min(min[k],Math.fround(c));max[k]=Math.max(max[k],Math.fround(c))})
    if(j>1)ts.push(start,start+j,start+j-1)
   })
  }
  let ai=doc.accessors.length
  for(let [j,arr] of [new Float32Array(vs),new Uint32Array(ts)].entries()){
   doc.accessors.push({bufferView:doc.bufferViews.length,componentType:j?5125:5126,count:j?ts.length:vs.length/3,type:j?'SCALAR':'VEC3',...(j?{}:{min,max})})
   doc.bufferViews.push({buffer:0,byteOffset:offset,byteLength:arr.byteLength,target:j?34963:34962})
   offset+=arr.byteLength;chunks.push(new Uint8Array(arr.buffer))
  }
  let rgb=roadColors[type].slice(1).match(/../g).map(s=>Math.pow(parseInt(s,16)/255,2.2))
  doc.scenes[0].nodes.push(doc.nodes.length)
  doc.nodes.push({mesh:doc.meshes.length,name:'Plan · '+type,extras:{planningOverlay:true}})
  doc.meshes.push({primitives:[{attributes:{POSITION:ai},indices:ai+1,material:doc.materials.length}]})
  doc.materials.push({doubleSided:true,pbrMetallicRoughness:{baseColorFactor:[...rgb,1],metallicFactor:0,roughnessFactor:1}})
 }
 return offset
}
