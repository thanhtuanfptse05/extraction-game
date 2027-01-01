const fs=require('fs'),zlib=require('zlib')
const guns=JSON.parse(fs.readFileSync('build/guns85.js','utf8').split('const guns=')[1])
const W=2080,H=760,Z=new Float32Array(W*H).fill(-1e5),C=new Uint32Array(W*H),ids=new Uint8Array(W*H),parts=guns.ak_47
const ramps=[
[0x383d47,0x474f5b,0x626b76,0x747d8a,0x939ba5,0xc6cbd1],
[0x62381e,0x885025,0xb4743a,0xc48446,0xd69754,0xe5b57e],
[0x252934,0x2d313a,0x383d47,0x565c66,0x747d8a,0x9ea6b2],
[0x2d313a,0x383d47,0x4b515e,0x565c66,0x747d8a,0x949da7]]
let idx=0
function material(key,m){
 idx++
 let name=m.split('.')[0]
 if(['op_go','bang_go','tay_cam'].includes(name))return 1
 if(name==='dan_thep')return 3
 return ['than_may','nap','khoa_nong'].includes(name)?0:2
}
let key='ak_47'
let l=1e6,r=-l,t=l,b=-l
for(let [,v] of parts)for(let [z,x,y] of v){l=Math.min(l,x);r=Math.max(r,x);t=Math.min(t,-y);b=Math.max(b,-y)}
let scale=Math.min((W-140)/(r-l),(H-70)/(b-t))
for(let [mesh,vs,tris] of parts){const mat=material(key,mesh);
let V=vs.map(([z,x,y])=>[(x-(l+r)/2)*scale+W/2,(-y-(t+b)/2)*scale+H/2,z*scale])
for(let [i,j,k] of tris){
let [a,d,g]=V[i],[u,v,w]=V[j],[q,s,h]=V[k],bx=u-a,by=v-d,bz=w-g,cx=q-a,cy=s-d,cz=h-g
let D=bx*cy-by*cx;if(Math.abs(D)<.001)continue
let nx=by*cz-bz*cy,ny=bz*cx-bx*cz,shade=(-.33*nx-.86*ny+.32*D)*Math.sign(D)/Math.hypot(nx,ny,D)
let color=ramps[mat][shade<-.38?0:shade<.09?1:shade<.46?2:shade<.74?3:shade<.91?4:5]
for(let y=Math.ceil(Math.min(d,v,s));y<=Math.max(d,v,s);y++)for(let x=Math.ceil(Math.min(a,u,q));x<=Math.max(a,u,q);x++){
let f=((x-a)*cy-(y-d)*cx)/D,e=((y-d)*bx-(x-a)*by)/D;if(f<-.00001||e<-.00001||e+f>1.00001)continue
let z=g+bz*f+cz*e,p=y*W+x;if(z>Z[p]){Z[p]=z;C[p]=color;ids[p]=idx}
}
}}


let ring=new Uint8Array(W*H)
for(let p=0;p<C.length;p++)if(C[p]&&(!C[p+1]||!C[p-1]||!C[p-W]||!C[p+W]))for(let y=-11;y<=11;y++)for(let x=-11;x<=11;x++)if(x*x+y*y<=121)ring[p+y*W+x]=1
const data=Buffer.alloc(W*H*4)
for(let p=0;p<C.length;p++){
 let c=C[p],id=ids[p],x=p%W,y=p/W|0
 if(!c&&!ring[p])continue
 let gain=1
 if(!c)c=0x1a1c22
 else {

 const bell=(v,w)=>Math.exp(-(v*v)/(w*w))
 const base=c>>16
 if([10,11,15].includes(id)){
   const stock=id===11,grip=id===10
   const u=grip?y-260:stock?x-70:x-1232
   const h=stock?Math.max(76,230-.365*u):grip?79:82
   const v=stock?y-174-25*bell(u-262,65):grip?x+.34*(y-260)-588:y-(y<159?86:160)
   const q=v/h
   c=0xae703a
   gain=1.075-.19*q+.116*bell(q-.14,.13)-.17*bell(q-.96,.115)+.04*(base-180)/40
   const w=stock?(y-274+.098*u+6*Math.sin(u*.019))*(1+.0013*u):v+3*Math.sin(u*.029)
   const stripe=stock?Math.hypot(.32*u,w):w
   gain-=.14*bell(Math.sin(.103*stripe+.4*Math.sin(stripe*.029)),.17)
   gain+=.052*bell(Math.sin(.103*stripe+.4*Math.sin(stripe*.029)-.36),.28)
   if(stock&&u<21){c=0x383d47;gain=1}
   if(!stock&&!grip&&y>149&&y<166){c=0x452f26;gain=1}
 } else if(id===12){
   const rib=x-.00105*(y-255)**2-.052*(y-255)
   c=0x565c66
   gain=.78+.39*bell(rib-948,62)-.18*bell(y-273,55)
   const d=(rib-889+380)%38
   if(rib>879&&rib<1011&&y>293&&y+.70*(x-1050)<586)
     gain+=-.41*bell(d-8,4)+.23*bell(d-16,4)
   if(y+.70*(x-1050)>586)gain=.67+.52*bell(y+.70*(x-1050)-608,6)
 } else if(id===7&&y<263){
   c=0x565c66;gain=1.08+.21*bell(y-169,35)-.12*bell(y-255,13)+.09*bell(x-755,117)+(base-98)*.004
 } else if(id===5||id===3){
   c=0x747d8a;gain=.79+.33*bell(y-115,21)+.38*bell(y-108,5)+.003*(base-116)
 } else {
   // One Parkerized finish across the metal parts. Shared highlights along the tubes.
   c=0x565c66
   gain=.86+.004*(base-56)
   if(id===1)gain+=.52*bell(y-196,6)
   if(id===6||id===14||id===9){
     gain+=.27*bell(y-181,16)+.34*bell(y-177,5)+.41*bell(y-108,7)
     gain-=.22*bell(y-208,11)
     if(id===9)gain+=.16*bell(x-1942,13)
   }
   if(id===8)gain+=.22+.23*bell(y-104,17)-.14*bell(y-165,9)
   if(id===2||id===4||id===7)gain*=.77
 }
 if(id===7){
   for(const [cx,cy] of [[618,210],[815,235],[1001,221],[1098,181]]){
      const dist=Math.hypot(x-cx,y-cy)
      if(dist<8)gain=dist>5?.48:1.18+(cy-y)*.105
   }
 }
 if([6,-6,6*W,-6*W].some(o=>Z[p]-Z[p+o]>24 || (ids[p+o]!==id && Z[p]>=Z[p+o]))){c=0x1f232c;gain=1}
 else if([7,7*W].some(o=>Z[p]-Z[p-o]>24))gain+=.20
 }
 for(let j=0;j<3;j++)data[4*p+j]=Math.max(0,Math.min(255,Math.round((c>>(16-j*8)&255)*gain)))
 data[4*p+3]=255
}
function word(n){let b=Buffer.alloc(4);b.writeUInt32BE(n);return b}
function chunk(name,b){let d=Buffer.concat([Buffer.from(name),b]);return Buffer.concat([word(b.length),d,word(zlib.crc32(d))])}
function render(w,h,name){
 let raw=Buffer.alloc((w*4+1)*h)
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){
 let s=[0,0,0,0],n=0
 for(let j=Math.round(y*H/h);j<Math.round((y+1)*H/h);j++)
 for(let i=Math.round(x*W/w);i<Math.round((x+1)*W/w);i++){
 let p=(j*W+i)*4; n++;for(let k=0;k<4;k++)s[k]+=data[p+k]
 }
 for(let k=0;k<4;k++)raw[y*(w*4+1)+x*4+1+k]=Math.round(s[k]/(k===3?n:s[3]/255||1))
 }
 fs.writeFileSync(__dirname+'/'+name+'.png',Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',Buffer.concat([word(w),word(h),Buffer.from([8,6,0,0,0])])),chunk('IDAT',zlib.deflateSync(raw)),chunk('IEND',Buffer.alloc(0))]))
}
render(832,304,'ak')
render(320,117,'ak320')
render(100,37,'ak100')
