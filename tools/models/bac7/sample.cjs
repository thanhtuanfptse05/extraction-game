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
const out={};
for(const [id,D] of Object.entries(DIEN)){
 const m=rig(id),right=rig("tay"),left=rig("tay"),vat=m.goc;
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
  May.datTay(right,D.P,t,vat.matrix,1);May.datTay(left,D.T,t,vat.matrix,-1);
  const fx=[],noop=()=>{};
  const A={vat,diem:p=>new THREE.Vector3(...p).applyMatrix4(vat.matrix).toArray(),
   den:noop,nen:noop,man:noop,sang:noop,sangPhan:noop,
   hat:(p,s,color,alpha=1)=>{if(alpha>.1&&s>.025)fx.push([p,s,color,alpha])},
   tia:(a,b,s,color,alpha=1)=>{if(alpha>.1)fx.unshift([a,s,color,alpha,b])},
   vatRieng:(key,f)=>tmp[key]||(tmp[key]=f(THREE))};
  if(D.them)D.them(t,A,m,false);
  const transforms=[];
  for(const [model,tag] of [[m,""],[right,"R"],[left,"L"]]){
   model.goc.updateMatrixWorld(true);
   for(const [n,v] of Object.entries(model.k)){
    const mat=v.matrixWorld.clone();
    if(tag==="L")mat.scale(new THREE.Vector3(-1,1,1));
    const p=new THREE.Vector3(),q=new THREE.Quaternion(),s=new THREE.Vector3();
    mat.decompose(p,q,s);
    if(!mat.elements.every(Number.isFinite))throw Error([id,t,tag,n,v.position.toArray(),v.quaternion.toArray(),v.scale.toArray()].join(" ")); transforms.push([...p.toArray(),...q.toArray(),...s.toArray()])
   }
  }
  frames.push({c,transforms,fx:fx.slice(0,10)});
 }
 out[id]={duration:D.dai,frames}
}
process.stdout.write(JSON.stringify(out));
