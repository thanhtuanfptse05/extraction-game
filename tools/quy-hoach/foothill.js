// North edge along Z=0. The wall follows two broken arcs in a single chain.
// Geometry is positioned by its measured sockets, never by stretching a bay.
function cliffWall(){
 const spans=[[3,0],[3,-7],[10,12],[5,19],[5,30],[4,44],[4,61],[4,77],[7,88]]
 const gateZ=spans.reduce((z,[n,a])=>z+16*n*Math.sin(rad(a)),0)
 function half(sign){
  const points=[[sign*12,gateZ]]
  for(let [n,a] of spans)for(let j=0;j<n;j++){
   let [x,z]=points.at(-1)
   points.push([x+sign*16*Math.cos(rad(a)),z-16*Math.sin(rad(a))])
  }
  return points
 }
 const west=half(-1),east=half(1),chain=[...west.reverse(),...east]
 const halfCount=west.length-1,pieces=[]
 function attach(k,[x,y],a){
  let [dx,dy]=rot(C[k].ports[0],a)
  pieces.push(node(k,x-dx,y-dy,norm(a)))
 }
 for(let j=0;j<chain.length-1;j++){
  const a=chain[j],b=chain[j+1],angle=Math.atan2(b[1]-a[1],b[0]-a[0])*180/PI
  if(j===halfCount){attach('post',a,0);attach('gate',a,0);continue}
  let k=[3,10,20,29,37,44,46,53,61,70,78,87].includes(j)?'tower':j%9===5?'repair':j%11===6?'power':j%13===1?'canvas':'wall'
  attach(k,a,angle)
 }
 attach('post',chain.at(-1),270)
 let ring=group(pieces,'Tường chân núi · cổng Nam')

 ring.ring=true;ring.locked=true
 // Four studs of clearance for the buttress feet. The cliff closes the back.
 let boundary=chain.map(([x,z])=>[x+Math.sign(x)*4,z+4*Math.min(1,z/75)])
 // Allow the two anchor feet to engage the rock by two studs.
 boundary[0][1]=boundary.at(-1)[1]=-2
 boundary.push([499,-2],[499,0],[-499,0],[-499,-2])
 return {ring,boundary,gateZ}
}
function foothill(){
 let {ring,boundary,gateZ}=cliffWall()
 const batch=(name,rows,k='group')=>group(rows.map(r=>node(...r)),name,k)
 const works=(name,rows)=>batch(name,rows.map(([key,...p])=>['unit_'+key,...p]))
 const daily=(name,rows,minor=false)=>({...works(name,rows),daily:true,minor})
 // prop_range local Y=0 is the doorway. The 22-stud apron extends south.
 const rangeGate=-3,rangeX=390,rangeZ=C.range04.cy+rangeGate
 // The two rows face away from their shared back edge. Use the measured
 // depths rather than a constant offset so differently sized stalls fit.
 function hall(name,west,aisles){
  const stalls=[]
  for(const [backs,top,bottom] of aisles){
   for(const [i,id] of top.entries()){
    const z=Array.isArray(backs)?backs[i]:backs
    const x=west+i*34,up='market'+id,down='market'+bottom[i]
    const mid=147-2*Math.max(0,Math.min(1,(x-151)/79))+3*Math.max(0,Math.min(1,(x-230)/82))+3*Math.max(0,(x-312)/74)
   const north=z-C[up].d/2-.5,south=z+C[down].d/2+.5
   stalls.push(node(up,x,z<mid?north:Math.min(north,mid+14+C[up].d/2),180),
               node(down,x,z>mid?south:Math.max(south,mid-14-C[down].d/2)))
   }
  }
  return {...group(stalls,name,'shops'),hall:true}
 }
 const items=[ring,
  {...node('shelter',0,0),locked:true},
  {...node('range04',rangeX,rangeZ),locked:true},
  node('command',-222,88,270),node('tavern',-92,141,268),
  {...node('cars04t',134,304),name:'Bãi tập kết xe · Điểm trở về',returnPoint:true},
  works('Tháp nước & lắng thô',[
   ['tower_main',-366,26,354],['raw_intake',-340,13],['settling_train',-331,31],
   ['filter_rack',-308,32],['pump_skid',-307,18]]),
  // The kitchen faces the lane between the gardens and the south-west homes.
  daily('Bếp & sân ăn chung',[
   ['communal_kitchen',-330,195,4],['prep_station',-341,214,90],
   ['rest_shade',-338,233,355],['rest_shade',-322,232,3],['rest_shade',-272,200,354],
   ['wash_bench',-308,193,90],['water_tap',-308,203,90],['utility_drop',-346,235]]),
  daily('Sân nghỉ sau quán',[
   ['rest_shade',-41,149,342],['rest_shade',-29,135,352],['rest_shade',-23,151,7],
   ['water_tap',-47,161],['utility_drop',-16,129]],true),
  daily('Giặt, phơi & nước chung',[
   ['wash_house',-336,136,355],['cistern',-349,125],['wash_bench',-320,125,2],
   ['wash_bench',-310,126,5],['water_tap',-314,138,88],['rain_harvest',-349,139],
   ['drying_yard',-336,165,358],['drying_yard',-316,164,357],['utility_drop',-348,164]]),
  daily('Sơ chế & kho nông cụ',[
   ['prep_station',-443,151,355],['prep_station',-423,150,2],['shed',-400,152,4],
   ['drying_yard',-380,154,4],['garden_tools',-396,164],['wheelbarrow',-411,164,11],
   ['wash_bench',-444,165],['cistern',-457,163],['utility_drop',-378,166]],true),
  daily('Vườn rau ngoài trời',[
   ['terraces',-459,42,8],['terraces',-408,55,5],['tower_irrigation',-419,27],
   ['cold_frame',-397,27,5],['cold_frame',-386,28,5],['rain_harvest',-432,26]]),
  daily('Vườn ươm & bể cá',[
   ['fish_basin',-388,121,185],['fish_basin',-388,99,184],['pump_skid',-411,121,180],
   ['shed',-412,100,180],['raised_bed',-434,120,184],['raised_bed',-445,119,184],
   ['raised_bed',-456,118,184],['raised_bed',-467,117,184],['raised_bed',-478,116,184],
   ['cold_frame',-433,106,180],['cold_frame',-444,105,180],['cold_frame',-455,104,180],
   ['garden_tools',-473,103,180],['wheelbarrow',-424,114,192],['tower_irrigation',-486,98,180]]),
  daily('Xưởng dụng cụ & điện mặt trời',[
   ['repair_shop',-337,64,355],['shed',-317,62,356],['garden_tools',-351,60,90],
   ['solar_rack',-340,80,356],['solar_rack',-321,76,356],
   ['solar_rack',-342,98,356],['solar_rack',-322,97,356],['battery_rack',-350,70,90]],true),
  daily('Điểm nước & nghỉ chân',[
   ['cistern',43,102],['water_tap',43,114],['rest_shade',43,131,7],
   ['rest_shade',46,147,9],['wash_bench',46,160],['utility_drop',22,135]],true),
  daily('Sân sửa đồ ven bãi',[
   ['repair_shop',25,254,89],['shed',42,250,91],['rain_harvest',42,262],
   ['rest_shade',25,286,92],['rest_shade',42,286,86],['water_tap',38,300],
   ['utility_drop',15,298]],true),
  daily('Nhà vệ sinh & bồn rửa',[
   ['dry_latrine',-435,179,350],['dry_latrine',-419,178,350],
   ['wash_bench',-433,188,350],['water_tap',-420,187],['utility_drop',-445,181]],true),
  works('Chuồng trại & biogas',[
   ['poultry_house',-419,224,9],['hoof_shelter',-388,226,355],['rabbit_hutches',-364,219],
   ['feed_silos',-363,231],['digester',-405,248],['grey_sump',-384,249],['wetland',-358,250]]),
  {...works('Điện dự phòng & xưởng',[
   ['repair_shop',327,259,13],['diesel_station',352,247],['fuel_tank',377,241,346],
   ['battery_rack',347,267],['waste_station',393,224]]),east:true},
  {...node('se_recon',425,201,180),east:true},
  {...node('se_relief',231,300,270),east:true},
  {...node('se_pad',287,287,180),east:true},
  batch('Xóm dân cư · cung tường Nam',[
   // The outer row faces inward, the next two rows flank the curved lanes.
   ['res2',-332,294,204],['res6',-289,312,199],['res7',-244,319,193],
   ['res1',-198,335,192],['res9',-151,342,191],['res11',-102,349,181],['res12',-56,347,173],
   ['res4',-290,256,24],['res10',-247,273,16],['res14',-203,284,12],
   ['res15',-157,294,12],['res19',-110,299,3],['res20',-62,295,352],
   ['res3',-245,221,197],['res8',-200,234,194],['res5',-155,245,188],
   ['res13',-107,250,181],['res16',-63,245,169]],'homes'),
  batch('Nhà ven bến',[['res17',465,92,96],['res18',453,147,71]],'homes'),
  batch('Phố ăn uống',[
   ['market1',73,34,8],['market2',109,39,5],['market6',146,41,359],
   ['market9',186,40,352],['market3',237,34,357],['market7',279,37,8]],'shops'),
  hall('Gian 01 · Thực phẩm',103,[
   [[98.5,94.5,93.5,98.5],[1,2,6,3],[4,9,7,8]],
   [188,[10,12,5,11],[9,3,1,6]]]),
  hall('Gian 02 · Vật tư',255,[
   [[95.5,101,108,104.5],[14,15,16,17],[13,18,5,16]],
   [182,[17,18,15,14],[5,16,13,17]]]),
  node('se_plaza',0,80),{...node('se_dock',414,127,90),east:true},
  {...node('se_burner',415,234,90),east:true},
  node('range_kiosk',448.9925,48.9798),node('tea_court',-133,30.8126),node('boot_wash',39.06,321.48),
  batch('Nhà ven trường bắn',[['res1',319,39,354],['res12',416,40,5]],'homes'),
  works('Xưởng bia & tiếp tế',[['repair_shop',350,43,6],['shed',366,38,353],['wheelbarrow',339,50,72],['garden_tools',353,53,8]]),
  works('Vườn cạnh trạm nước',[['raised_bed',59,130,355],['raised_bed',68,131,356],['prep_station',54,191,4],['wheelbarrow',64,194,14],['raised_bed',59,165,355],['raised_bed',68,166,353]]),
  works('Sân tiếp tế cổng Nam',[['prep_station',23,216,8],['garden_tools',28,226,14],['wheelbarrow',28,237,30],['cistern',23,307],['wash_bench',24,319,6]]),
  works('Dãy kho sau chợ',[['shed',87,248,354],['prep_station',118,248,4],['wheelbarrow',145,252,55],['shed',178,248,2],['garden_tools',190,248,356]])]
 const roads=[]
 function road(name,type,width,...points){roads.push({name,type,width,points})}
 road('Phố Cửa Hầm','main',17,[0,gateZ-4],[0,gateZ-35],[-10,280],[-7,192],[8,153],[8,120],[0,80],[0,24])
 road('Sân hầm – chỉ huy','main',14,[0,80],[-152.95,87.84318])
 road('Sân hầm – phố chợ – trường bắn','main',14,[0,80],[60,72],[114,69],[169,67],[231,65],[280,74],[349,82],[390,74],[rangeX,rangeZ+C.range04.d/2])
 road('Sân hầm – quán rượu','walk',10,[0,80],[-27,110],[-55,141])
 road('Bãi xe – sân hầm','walk',12,[55,264],[55,239],[23,186],[8,120])
 road('Làn xe vào bãi','vehicle',16,[0,gateZ-28],[26,345],[52,354],[108,355],[108,344])
 road('Ngõ sát tường Nam','walk',9,[-353,272],[-315,272],[-272,289],[-223,301],[-174,313],[-126,323],[-83,323],[-39,318],[-5,318])
 road('Ngõ sân chung','walk',9,[-301,236],[-272,237],[-226,253],[-178,264],[-132,271],[-85,273],[-37,265],[-9,264])
 road('Phố đầu xóm','walk',10,[-300,181],[-258,189],[-206,197],[-159,204],[-112,206],[-71,201],[-7,200])
 road('Đầu ngõ phía tây','walk',8,[-315,272],[-315,252],[-301,237],[-294,214],[-300,181])
 road('P1 · Dãy giữa phía tây','walk',6,[-223,301],[-225,278],[-226,253])
 road('P2 · Dãy giữa phía đông','walk',6,[-83,323],[-86,295],[-85,273])
 road('P3 · Dãy trong ra quán rượu','walk',6,[-132,271],[-131,236],[-134,203])
 road('Phố sinh hoạt','main',14,[-300,181],[-362,177],[-362,44])
 road('Lối vườn rau','walk',7,[-488,81],[-362,81])
 road('Lối sơ chế','walk',7,[-485,139],[-362,139])
 road('Lối chuồng trại','walk',7,[-468,139],[-468,171],[-456,192],[-401,198],[-375,178],[-362,177])
 road('Ngõ quán rượu','walk',8,[-141,87.23],[-141,153],[-134,203])
 road('Trục giữa hai gian','main',15,[230,65],[230,145],[230,213],[222,230])
 road('Lối tây chợ','walk',9,[77,72-17*3/54],[79,147],[82,228],[82,235],[55,259])
 road('Lối xuyên chợ','walk',15,[79,147],[151,147],[230,145],[312,148],[386,151])
 road('Lối sau chợ','walk',12,[82,228],[156,230],[222,230],[315,214],[374,211])
 road('Phố bến hàng','walk',12,[374,211],[386,151],[390,74])
 road('Lối trinh sát','walk',8,[386,151],[427,163],[448,174])
 road('Xưởng – bãi xe','service',9,[207,264],[207,256],[250,256],[289,237],[315,214])
 road('Lối bếp chung','walk',6,[-375,178],[-352,204],[-352,239],[-315,252])
 const guides=[
  {type:'pipe',points:[[-366,26],[-331,31],[-308,32],[-301,18],[-298,6],[-42,6],[-42,-10]]},
  {type:'pipe',points:[[-366,26],[-362,46],[-362,81],[-362,111],[-349,111],[-349,125]]},
  {type:'pipe',points:[[-362,81],[-419,81],[-419,27]]},
  {type:'pipe',points:[[-419,81],[-411,81],[-411,121],[-388,121]]},
  {type:'pipe',points:[[-362,111],[-362,177],[-300,181],[-308,203]]},
  {type:'pipe',points:[[-300,181],[-294,214],[-301,236],[-272,237],[-226,253],[-178,264],[-132,271],[-131,236],[-134,203]]},
  {type:'fence',points:[[-487,74],[-488,13],[-389,12],[-385,73]]},
  {type:'fence',points:[[-387,42],[-363,47],[-350,44],[-337,47],[-297,44],[-296,14]]},
  {type:'fence',points:[[-440,244],[-440,205],[-410,207],[-380,204],[-356,211],[-356,238],[-341,240],[-341,258],[-385,261]]},
  {type:'fence',points:[[-493,92],[-493,133],[-376,133],[-376,125]]},
  {type:'fence',points:[[320,275],[351,278],[382,260],[409,241]]}
 ]
 return {items,roads,boundary,guides,power:copy(gridSeed),cliff:true,view:{x:0,y:0,z:0}}
}
// Plan symbols follow the local coordinates of prop_range even after rotation.
function drawRangeEntry(n,pt,z,line,text,showLabels){
 const at=(x,depth)=>pt(move([x,-C[n.k].cy-depth],n))
 const segment=(x1,y1,x2,y2,col,width)=>line(at(x1,y1),at(x2,y2),col,width)
 segment(-61,-11,61,-11,'#acbed780',22*z)
 for(const x of [-25,25])segment(x-11,-9,x+11,-9,'#243b51',18*z)
 segment(0,0,0,-22,'#ebbe72',18*z)
 segment(-57,0,-9,0,'#b5d1df',Math.max(2,2*z))
 segment(9,0,57,0,'#b5d1df',Math.max(2,2*z))
 segment(-9,0,9,0,'#ffe3a2',Math.max(3,2*z))
 segment(-56,36,56,36,'#b9d6ec99',1.4)
 for(let i=0;i<=7;i++)segment(-56+i*16,28,-56+i*16,44,'#c4def2bb',1.5)
 if(showLabels&&z>1.4&&n.a===0){
  text('SẢNH CHỜ',...at(0,15),'#e0eefc',11)
  for(let i=0;i<7;i++)text(String(i+1),...at(-48+i*16,51),'#c1dbef',11)
 }
}
function drawCliff(g,pt,z,w,h,text){
 const edge=pt([0,0])[1]
 if(edge<0)return
 g.save()
 g.fillStyle='#1c3041';g.fillRect(0,0,w,edge)
 g.beginPath();g.rect(0,0,w,edge);g.clip()
 for(let j=0;j<13;j++){
  g.beginPath()
  for(let i=-110;i<=110;i++){
   let q=pt([i*13,-14-30*j+Math.sin(i*.61+j*.5)*(4+j*1.8)+Math.cos(i*.39)*5+Math.sin(i*13.7)*3])
   g.lineTo(...q)
  }
  g.strokeStyle='#52667766';g.lineWidth=1.4;g.stroke()
 }
 g.strokeStyle='#b5c5c5';g.lineWidth=4
 g.beginPath();g.moveTo(0,edge-2);g.lineTo(w,edge-2);g.stroke()
 if(edge>90&&edge<h+200)text('DÃY NÚI   /   VÁCH ĐÁ DỰ KIẾN',w*.19,Math.min(edge*.53,h*.45),'#a0b9c9',12)
 g.restore()
}
function drawGuides(g,p,pt,line){
 for(const v of p.guides||[]){
  g.setLineDash(v.type==='pipe'?[6,3]:[2,3])
  for(let j=1;j<v.points.length;j++)line(pt(v.points[j-1]),pt(v.points[j]),v.type==='pipe'?'#6de2ff':'#b5d68a',2)
  g.setLineDash([])
 }
}
