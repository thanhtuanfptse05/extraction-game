// Draw the projected model in layers, in a 512-unit artboard. No source pixels are sampled.
function paint(key, version) {
  const size=512, hi=4, c=document.createElement('canvas')
  c.width=c.height=hi*size
  const g=c.getContext('2d'), parts=mesh[key], ink='#26293d', C=version==='C'&&key!=='glock_17'
  g.scale(hi,hi); g.lineJoin=g.lineCap='round'
  const steel=['#8794b3','#4f5076','#d3e4ef'], dark=['#515a74','#343452','#93a3bc'],
    black=['#424961','#2c2c49','#7b899e'], wood=['#d58142','#90413b','#ffcb78'],
    green=['#849957','#505644','#d0dc88'], silver=['#a5b4cd','#606889','#ecf7ff']
  const shape=pts=>new Path2D('M'+pts.map(p=>p.join(' ')).join('L')+'Z')
  function fill(d,color){g.fillStyle=color;g.fill(typeof d==='string'?new Path2D(d):d,'evenodd')}
  function line(d,color,w=2){g.strokeStyle=color;g.lineWidth=w;g.stroke(typeof d==='string'?new Path2D(d):d)}
  const box=(x,y,w,h,col,r=0)=>{let p=new Path2D();p.roundRect(x,y,w,h,r);fill(p,col)}
  const stud=(x,y,r=2.7)=>{box(x-r,y-r,2*r,2*r,ink,r);box(x-r*.64,y-r*.8,r*1.15,r*.88,'#cbdaef',r/2)}
  // C uses a local frame on individual parts. Pins, muzzle, magazines and sights stay in place.
  const frames=layout(key)
  function pose(n){
    if(!C||!frames[key][n])return
    const [y,h,x=0,w=1]=frames[key][n]
    g.translate(x,y);g.scale(w,h);g.translate(-x,-y)
  }
  // A 9/640 rim around the outside only. Keep the negative space inside the trigger guard.
  Object.entries(parts).forEach(([n,paths])=>{
    if(n.includes('__vien')) return
    g.save();pose(n)
    let all=new Path2D()
    for(const a of paths)all.addPath(shape(a))
    fill(all,ink)
    for(const a of paths){
      const area=a.reduce((s,[x,y],i)=>s+x*a[(i+1)%a.length][1]-y*a[(i+1)%a.length][0],0)
      const path=shape(a)
      g.save();const t=g.getTransform();g.resetTransform()
      const p=new Path2D();p.addPath(path,t);line(p,ink,(area>0?4:14.4)*hi);g.restore()
    }
    g.restore()
  })
  function part(n,pal,details,stroke=2.3){
    const d=new Path2D(), points=parts[n].flat()
    for(const a of parts[n])d.addPath(shape(a))
    const xx=points.map(p=>p[0]),yy=points.map(p=>p[1])
    const x=Math.min(...xx),y=Math.min(...yy),w=Math.max(...xx)-x,h=Math.max(...yy)-y
    g.save();pose(n);fill(d,pal[0]);g.save();g.clip(d,'evenodd')
    const b=y+h
    fill('M'+x+' '+(b-h*.24)+'l'+(w*.5)+' '+(-h*.025)+' '+(w*.15)+' '+(-h*.10)+'H'+(x+w+1)+'V'+(b+1)+'H'+x+'Z',pal[1])
    box(x,y,w,Math.max(3,h*.16),pal[2])
    if(details)details(...pal)
    g.restore();line(d,ink,stroke);g.restore()
  }
  illustrate(key,{g,parts,part,ink,box,line,stud,fill,pose,steel,dark,black,wood,green,silver})
  const target=document.createElement('canvas');target.width=target.height=size
  const ctx=target.getContext('2d');ctx.imageSmoothingQuality='high';ctx.drawImage(c,0,0,size,size)
  return target
}
