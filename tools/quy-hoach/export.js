const encoder=new TextEncoder(),decoder=new TextDecoder()
const pristine=document.documentElement.outerHTML
const jsonText=data=>JSON.stringify(data,null,2)
function download(name,data,mime){
 let url=URL.createObjectURL(data instanceof Blob?data:new Blob([data],{type:mime||'application/octet-stream'}))
 let a=document.createElement('a');a.href=url;a.download=name;document.body.append(a);a.click();a.remove()
 setTimeout(()=>URL.revokeObjectURL(url),30000)
}
function png(p,idx){
 let c=document.createElement('canvas');c.width=3600;c.height=2400
 let g=c.getContext('2d');g.scale(2,2)
 let v=fitted(p,1800,1200)
 drawPlan(g,p,1800,1200,v,analyze(p),false,idx)
 return new Promise(resolve=>c.toBlob(resolve,'image/png'))
}
function portable(){
 const seedData=JSON.stringify({...pack(),session:uid()}).replaceAll('<','\\u003c')
 return '<!doctype html>'+pristine.replace(/(<script type="application\/json" id="seed">)[^<]*/,(_,prefix)=>prefix+seedData)
}
function readModels(){
 let pool=JSON.parse($('models').textContent),dict={}
 for(let [id,data] of Object.entries(pool)){
  let s=atob(data),bytes=new Uint8Array(s.length)
  for(let j=0;j<s.length;j++)bytes[j]=s.charCodeAt(j)
  dict[id]=fflate.gunzipSync(bytes)
 }
 return dict
}
function sceneGLB(p,models){
 const doc={asset:{version:'2.0',extras:{unit:'stud',axes:'X east Y up Z south'}},scene:0,scenes:[{nodes:[]}],nodes:[],buffers:[{byteLength:0}],bufferViews:[],accessors:[],meshes:[],materials:[{doubleSided:true,pbrMetallicRoughness:{metallicFactor:0,roughnessFactor:.9}}]}
 let cache=new Map(),chunks=[],offset=0
 for(const parent of p.items)for(let n of leaves(parent)){
  if(pin(n))continue
  if(!cache.has(n.k)){
   let bytes=models[n.k],len=new DataView(bytes.buffer,bytes.byteOffset).getUint32(12,true),raw=JSON.parse(decoder.decode(bytes.subarray(20,20+len))),buf=bytes.subarray(28+len)
   let ai=doc.accessors.length,bi=doc.bufferViews.length
   doc.bufferViews.push(...raw.bufferViews.map(v=>({...v,byteOffset:v.byteOffset+offset})))
   doc.accessors.push(...raw.accessors.map(a=>({...a,bufferView:a.bufferView+bi})))
   let mesh=raw.meshes[0],prim=mesh.primitives[0]
   prim.indices+=ai
   for(let k in prim.attributes)prim.attributes[k]+=ai
   cache.set(n.k,doc.meshes.length);doc.meshes.push(mesh)
   chunks.push(buf);offset+=buf.length
  }
  doc.scenes[0].nodes.push(doc.nodes.length)
  doc.nodes.push({name:title(n),mesh:cache.get(n.k),translation:[n.x,0,n.y],rotation:[0,-Math.sin(rad(n.a)/2),0,Math.cos(rad(n.a)/2)],extras:{id:n.id,group:parent.id,hiddenInPlan:parent.hidden}})
 }
 offset=roadMeshes(p,doc,chunks,offset)
 if(!chunks.length){
  for(let k of ['buffers','meshes','materials','bufferViews','accessors'])delete doc[k]
  doc.nodes=[{name:'Empty plan'}];doc.scenes[0].nodes=[0]
 }else doc.buffers[0].byteLength=offset
 let data=encoder.encode(JSON.stringify(doc)),len=Math.ceil(data.length/4)*4
 let out=new Uint8Array(20+len+(chunks.length?8+offset:0))
 let dv=new DataView(out.buffer)
 ;[0x46546c67,2,out.length,len,0x4e4f534a].forEach((v,i)=>dv.setUint32(i*4,v,true))
 out.fill(32,20,20+len);out.set(data,20)
 if(chunks.length){
  dv.setUint32(20+len,offset,true);dv.setUint32(24+len,0x004e4942,true)
  let pos=28+len;for(let b of chunks){out.set(b,pos);pos+=b.length}
 }
 return out
}
function csv(rows){
 return '\uFEFF'+rows.map(r=>r.map(v=>{
  let s=v==null?'':String(v)
  if(typeof v==='string'&&/^[=+@\-\t\r]/.test(s))s="'"+s
  return '"'+s.replaceAll('"','""')+'"'
 }).join(',')).join('\r\n')
}
function report(p,i){
 let {total,used,free,inside,issues}=analyze(p)
 return {layout:i+1,warning:i===1?warning:null,roads:roadStats(p).routes,total:total||null,used,inside:total?inside:null,free:total?free:null,
  issues:issues.map(({shape,...r})=>({...r,intersection:shape.map(path=>path.map(v=>[v.X/unit,v.Y/unit]))})),
  markers:p.items.flatMap(leaves).filter(pin).map(n=>({...n,label:title(n)}))}
}
async function archive(){
 const status=$('progress'),wait=async s=>{status.textContent=s;await new Promise(r=>setTimeout(r,30))}
 let files={},enc=s=>encoder.encode(s)
 await wait('Đang đóng gói trang và danh mục…')
 files['Cua-Ham.html']=enc(portable())
 files['bo-cuc.json']=enc(jsonText(pack()))
 files['thu-vien.json']=enc(jsonText(C))
 files['danh-muc.csv']=enc(csv([['ID','Tên','Nhóm','Dài X','Rộng Z','Cao Y','Tam giác','Tệp nguồn','Mô tả'],...Object.values(C).map(c=>[c.id,c.name,c.cat,c.w,c.d,c.h,c.tris,c.source,c.note])]))
 let rows=[['Bản','ID nhóm','Tên nhóm','ID khối','Model','Tên','X','Z','Góc độ','Dài','Rộng','Ẩn','Khóa']]
 for(let [i,p] of plans.entries())for(let n of p.items)for(let o of leaves(n))rows.push([i+1,n.id,title(n),o.id,o.k,title(o),o.x,o.y,o.a,C[o.k]?.w,C[o.k]?.d,n.hidden,n.locked])
 files['vi-tri.csv']=enc(csv(rows))
 let reports=plans.map(report)
 files['kiem-tra.json']=enc(jsonText(reports))
 files['bao-cao.md']=enc(reports.map(r=>['# Bản '+r.layout,r.warning||(r.layout===4?'Khu định cư chân núi':r.layout===3?'Phương án mở rộng đề xuất':'Tự quy hoạch'),'Diện tích đã dùng '+fmt(r.used)+' stud². '+(r.total?'Còn trống trong ranh '+fmt(r.free)+' stud².':'Chưa có ranh giới.'),'## Cảnh báo',...r.issues.map(x=>'- '+x.what+' · '+x.name+' · '+fmt(x.area)+' stud²'),'## Chưa có model',...r.markers.map(o=>'- '+o.label)].join('\n\n')).join('\n\n'))
 files['DOC-TRUOC.md']=enc(['# Cửa Hầm · Gói phân tích quy hoạch','Mở Cua-Ham.html ngoại tuyến. Chỉnh sửa trên bản sao. bo-cuc.json lưu được cả bốn bản. Dùng Nhập JSON để quay lại dữ liệu lúc xuất.',warning,'Ưu tiên bản 04. Mặt vách dự kiến tại Z = 0, toàn bộ phía bắc là núi. Cửa hầm và hầm đo từ nguồn 09. Bản 04 mặc định đặt cửa trường bắn tại Z = −3, sảnh chờ và bảy làn ở trong núi. Đường chạm mép sân tại Z = 19. Vùng ngoài trời tính riêng. Chỉ đường và sân là mặt phẳng trong GLB. Xem sơ đồ và duong-di.json để biết hướng tuyến ống nước và rào mềm. Dãy núi mới chưa dựng 3D. Không cộng hầm vào model núi 09 lần nữa.','Bản 03 là phương án chữ nhật cũ. Kích thước mô hình giữ nguyên. Lớp đường và sân quảng trường là hình học quy hoạch dạng mặt phẳng, không phải model đã dựng trong Studio. Các tâm nối cùng vị trí trên tường là mối ghép có chủ đích. Cổng là hình tĩnh. Dữ liệu tuyến trong duong-di.json và vi-tri.csv cho biết từng nhịp tường.', 'Trò chơi Roblox extraction góc nhìn thứ ba. Ảnh tham khảo cũ hướng tới 20 người. Đây là bản phân khu, không phải map đang chạy. Bản 01 tự xếp. Bản 02 giữ tâm ước từ ảnh cũ, ranh được số hóa gần đúng. Kích cỡ thật có thể vượt khuôn cũ nhiều lần. Cụm dân cư và chợ mặc định là bố trí đề xuất của các model rời. Bản cũ có thể đã được người gửi chỉnh tiếp.','Mỗi đơn vị là 1 stud. Mặt phẳng X,Z với Bắc là -Z, trục đứng +Y. Tâm khối ở giữa hộp bao XZ. Trong bo-cuc.json, x là X, y là Z, a là góc độ theo chiều kim đồng hồ. kids dùng tọa độ tương đối. vi-tri.csv đã chuyển sang thế giới. thu-vien.json có đường viền poly cục bộ, gồm vòng ngoài và lỗ. Dữ liệu model giữ nguyên cao độ gốc. Không thay đổi tỉ lệ.', 'Số đo tính từ tam giác đã biến đổi, gồm cả mái. Đường viền làm tròn 0,001 stud và đơn giản hóa 0,012 stud. Phép giao hình chiếu không xét độ cao. Cột chung có thể lồng nhau có chủ đích. Khối ẩn vẫn tính trong thống kê, CSV và GLB. PNG chỉ hiển thị khối đang hiện. Ghim thiếu model không tham gia đo. Cửa hầm nằm trong núi. Sân chỉ huy đã đúng bản 85%, không nhân thêm hệ số.', 'models/ chứa các GLB tĩnh đã gộp mesh theo cụm, màu đỉnh gần đúng, không có script hay va chạm. Bản GLB phân tích giữ tam giác gốc, dùng màu đỉnh thay vật liệu Blender. Không dùng như lưới kín để đo thể tích hoặc in 3D. Mỗi thư mục bản có GLB đặt đúng tọa độ, kể cả khi chưa có khối. Không cộng dồn các phiên bản mô-đun con với cụm cha.', '## Danh mục',...Object.values(C).map(c=>'- '+c.name+' · '+dim(c)+' · '+c.note)].join('\n\n'))
 files['PHAN-TICH-AI.md']=enc(aiPrompt)
 files['dien-va-sanh.json']=enc(jsonText(plans.map(p=>({power:distribution(p),plazas:p.items.filter(n=>n.k==='se_plaza').map(n=>meadow(p,n))}))))
 files['duong-di.json']=enc(jsonText(reports.map(r=>({layout:r.layout,routes:r.roads,guides:plans[r.layout-1].guides||[]}))))
 await wait('Đang chuẩn bị '+Object.keys(C).length+' model 3D…')
 let models=readModels()
 for(let [k,m] of Object.entries(models))files['models/'+k+'.glb']=m
 for(let [i,p] of plans.entries()){
  await wait('Đang dựng ảnh và cảnh 3D bản 0'+(i+1)+'…')
  let prefix=['01-tu-quy-hoach/','02-bo-cuc-cu/','03-quy-hoach-moi/','04-chan-nui/'][i]
  files[prefix+'mat-bang.png']=new Uint8Array(await (await png(p,i)).arrayBuffer())
  files[prefix+'tong-the.glb']=sceneGLB(p,models)
 }
 await wait('Đang nén ZIP. Giữ trang mở trong lúc xuất…')
 let data=fflate.zipSync(files,{level:1})
 download('Cua-Ham-Phan-Tich.zip',data,'application/zip')
 status.textContent='Đã tạo ZIP · '+fmt(data.length/1048576)+' MB'
}
function showExport(){
 dialog('Xuất dự án','<p>JSON lưu cả bốn bản. Ảnh PNG và cảnh GLB dùng bản đang mở. ZIP có cả bốn bản, trang tương tác và toàn bộ hình học.</p><button id="json">Tải bố cục JSON</button><button id="png">Ảnh mặt bằng PNG · 3600 × 2400</button><button id="scene">Cảnh 3D GLB</button><button id="prompt">Tải prompt phân tích cho AI</button><button id="zip" class="accent">Gói phân tích đầy đủ · ZIP</button><p id="progress"></p>')
 $('prompt').onclick=()=>download('PHAN-TICH-AI.md',aiPrompt,'text/markdown;charset=utf-8')
 $('json').onclick=()=>download('bo-cuc.json',jsonText(pack()),'application/json')
 $('png').onclick=async()=>download('mat-bang-'+(tab+1)+'.png',await png(plan(),tab))
 $('scene').onclick=()=>download('tong-the-'+(tab+1)+'.glb',sceneGLB(plan(),readModels()),'model/gltf-binary')
 $('zip').onclick=async()=>{
  $('zip').disabled=$('close').disabled=true;$('dialog').oncancel=e=>e.preventDefault()
  try{await archive()}catch(e){$('progress').textContent='Lỗi xuất: '+e.message;console.error(e)}
  finally{$('zip').disabled=$('close').disabled=false;$('dialog').oncancel=null}
 }
}
