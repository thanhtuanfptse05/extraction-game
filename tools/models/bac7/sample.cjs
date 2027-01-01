// Run from the project root after installing three@0.128.0 locally.
const fs=require("fs"), THREE=require("three");
const read=name=>fs.readFileSync(__dirname+"/xem/"+name+".js","utf8");
const {May,DIEN}=new Function("THREE",read("may").split("const HieuUng")[0]+"\n"+read("dien")+"\nreturn {May,DIEN}")(THREE);
const rigs=JSON.parse(fs.readFileSync(0,"utf8"));
function rig(id) {
 const goc=new THREE.Group(), k={};
 for(const [name,j] of Object.entries(rigs[id])) {
  const e=k[name]=new THREE.Group();
  e.position.set(...j.pos);e.g0=e.position.clone();e.truc=new THREE.Vector3(...j.axis).normalize();
 }
 for(const [name,j] of Object.entries(rigs[id]))(k[j.parent]||goc).add(k[name]);
 return {goc,k};
}
const {createCanvas}=require("@napi-rs/canvas");
const document={createElement:()=>createCanvas(128,128)};
const shapes=new Function("THREE","document",read("may").split("const HieuUng = (() => {")[1].split("  const dan =")[0]+"return {cham,sao,khoi,vong}")(THREE,document);
const atlas=createCanvas(256,192), ctx=atlas.getContext("2d");
ctx.fillStyle="white";ctx.fillRect(0,128,256,64);
ctx.clearRect(224,128,32,64);ctx.globalAlpha=.13;ctx.fillRect(224,128,32,64);
for(const [row,shape] of Object.values(shapes).entries())for(let i=0;i<8;i++){
 ctx.globalAlpha=(i+1)/8;ctx.drawImage(shape.image,32*i+1,32*row+1,30,30);
}
for(let i=0;i<8;i++){
 ctx.clearRect(104+i*7,132,7,8);ctx.globalAlpha=(i+1)/8;ctx.fillRect(104+i*7,132,7,8);
}
const pixels=(ctx,w,h)=>Buffer.from(ctx.getImageData(0,0,w,h).data).toString("base64");
const out={atlas:pixels(ctx,256,192)};
const screen=createCanvas(96,64),pen=screen.getContext("2d");
const ratio={bando:1.5,nhip:.9/.64,muc:1.8,mat:4,quet:1};
for(const [id,D] of Object.entries(DIEN)){
 const m=rig(id),vat=m.goc;
 // Measured handle centres in the exported DC31 body space. The R15
 // GripAttachment is inside the fist, unlike the reference palm pivot.
 if(id==="dc31"){
   for(const key of D.P)key[2]=[.57,.011,-.28];
   for(const key of D.T)if(key[4]==="nam")key[2]=[-.06,.011,-.25];
 }
 // Mixed scalar and per-axis scale keys (NL26) must be interpolated in the same dimension.
 for(const joint of Object.values(D.khop)){
   if(joint.s?.some(key=>Array.isArray(key[1])))for(const key of joint.s){
     if(typeof key[1]==="number")key[1]=Array(3).fill(key[1]);
   }
 }
 const frames=[],tmp={};
 for(let i=0;i<=Math.ceil(D.dai*15);i++){
  const t=Math.min(D.dai,i/15),c=May.doc(D.may,t),d=May.doc(D.vat.d,t),r=May.doc(D.vat.r,t);
  vat.matrix.copy(May.mtr(d,r,D.vat.s?May.doc(D.vat.s,t):1));
  vat.matrix.decompose(vat.position,vat.quaternion,vat.scale);
  May.datKhop(m,D.khop,t);
  // Transfer only the two authored contact frames, never the preview gloves.
  function contact(keys,side){
    function at(key){
      const [,space,p,r]=key;
      const frame=May.mtr([side*p[0],p[1],p[2]],[r[0],side*r[1],side*r[2]]);
      if(space==="v")frame.premultiply(vat.matrix);
      const pos=new THREE.Vector3(),rot=new THREE.Quaternion();
      frame.decompose(pos,rot,new THREE.Vector3());
      return {pos,rot};
    }
    const next=keys.findIndex(q=>q[0]>t);
    const end=next<0?keys.length:next;
    const a=keys[Math.max(0,end-1)],b=keys[Math.min(end,keys.length-1)];
    const u=a===b?0:May.EM[b[5]||"m"]((t-a[0])/(b[0]-a[0]));
    const first=at(a),last=at(b);
    return [...first.pos.lerp(last.pos,u).toArray(),...first.rot.slerp(last.rot,u).toArray(),1,1,1];
  }
  const grips=[contact(D.P,1),contact(D.T,-1)];
  const fx=[], glow={},targets=[];
  let light=[[0,0,0],"#000000",0],dim=1,display=null;
  const A={vat,diem:p=>new THREE.Vector3(...p).applyMatrix4(vat.matrix).toArray(),
   den:(p,color,power)=>light=[A.diem(p),color,power],nen:k=>dim=k,
   man:(key,paint)=>{
    const h=Math.round(512/ratio[key]);
    pen.save();pen.scale(96/512,64/h);paint(pen,512,h);pen.restore();
    display=pixels(pen,96,64);
   },
   sang:(key,k,color)=>glow[key]=[k,color],
   sangPhan:(key,k,color)=>glow[key+"_Sang"]=[k,color],
   hat:(p,s,color,alpha=1,kind="cham",gain=1.4,angle=0)=>{
    if(alpha>.03&&s>.01)fx.push([p,s,color,alpha,Object.keys(shapes).indexOf(kind),angle,gain])
   },
   tia:(a,b,s,color,alpha=1,gain=2.2)=>{if(alpha>.025)fx.push([a,s,color,alpha,4,0,gain,b])},
   vatRieng:(key,f)=>tmp[key]||(tmp[key]=f(THREE))};
  if(D.them)D.them(t,A,m,false);
  const transforms=[];
  m.goc.updateMatrixWorld(true);
  for(const v of Object.values(m.k)){
    const p=new THREE.Vector3(),q=new THREE.Quaternion(),s=new THREE.Vector3();
    v.matrixWorld.decompose(p,q,s);
    transforms.push([...p.toArray(),...q.toArray(),...s.toArray()]);
  }
  transforms.push(...grips);
  if(!transforms.flat().every(Number.isFinite))throw Error(id+" at "+t);
  for(const key of ["tren","duoi"]){
    const plate=tmp[key];
    if(plate?.visible)targets.push([key==="tren",...plate.position.toArray(),...plate.quaternion.toArray()]);
  }
  frames.push({c,transforms,fx,glow,dim,light,display,targets});
 }
 out[id]={duration:D.dai,frames}
}
process.stdout.write(JSON.stringify(out));
