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
 if([10,11,15].includes(id)){
 let u=id===10?y:x,v=id===10?x+.33*y:y
 let w=v+4*Math.sin(u*.018+v*.008)+2*Math.sin(u*.037)+u*.035
 if(id===11)w+=.18*(x-275)*Math.tanh((y-262)/33)+22*Math.sin(y*.031+x*.006)
 gain+=.02*Math.sin(w*.17)-.155*Math.exp(-Math.pow(Math.sin(w*.104)*6,2))+.035*Math.sin(w*.204)
 if(id===11&&x<330){let curve=Math.hypot((x-63)*.33,y-259+6*Math.sin(x*.012));if(Math.abs(curve-38)<2||Math.abs(curve-24)<2)gain-=.19}
 if(id===11&&x<83)c=0x383d47
 }
 if(id===7||id===12)gain+=.055*(1+Math.cos((y-170)*.012));if(id===12){
 let rib=x-.00105*(y-255)**2-.052*(y-255)
 let d=(rib-890+380)%38
 if(rib>879&&rib<1011&&y>302&&y+.70*(x-1050)<586)gain+=d<5?-.4:d<10?.32:d<19?.1:0
 }
 if([6,-6,6*W,-6*W].some(o=>Z[p]-Z[p+o]>24 || (ids[p+o]!==id && Z[p]>=Z[p+o]))){c=0x1f232c;gain=1}
 else if([7,7*W].some(o=>Z[p]-Z[p-o]>24))gain+=.29
 }
 for(let j=0;j<3;j++)data[4*p+j]=Math.min(255,Math.round((c>>(16-j*8)&255)*gain))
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
render(100,37,'ak100')
