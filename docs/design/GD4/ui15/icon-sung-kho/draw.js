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
  const frames={
    ak_47:{bang_go:[217,1.25],op_go:[205,1.25],nap:[204,1.25],than_may:[214,1.24],tay_cam:[238,1.12,148,1.2]},
    m4a1:{bang_hop:[216,1.25],op_gan:[210,1.25],than_tren:[218,1.25],than_duoi:[218,1.24],tay_cam:[241,1.1,170,1.15]},
    awm:{bang_oliu:[238,1.25],than_may:[236,1.25],chup_khoa:[234,1.2],vong_co:[238,1.25],co:[238,1.25]}
  }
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
  function tube(y,x,w){
    box(x,y,w,3.2,'#daeaff');box(x,y+6,w,8,'#47476b')
    box(x+4,y,Math.min(w*.45,44),1.8,'#fff')
  }
  if(key==='ak_47'){
    part('nong',dark,()=>{tube(206,407,85);tube(189,395,33);box(418,198,11,22,dark[0]);box(420,200,3,15,dark[2])})
    part('dau_ruoi',steel,()=>box(469,180,4,28,silver[2]))
    part('dau_tron',black)
    part('bang_go',wood,(base,s,l)=>{
      fill('M18 233L88 230L113 219H144V274H18Z',s)
      fill('M18 211H89L102 216L131 210V218L45 223L18 222Z',base)
      fill('M26 208H88L96 212H26Z',l)
      fill('M40 243L53 233L98 227L67 236Z','#ed9e52')
      box(19,203,10,55,black[0]);box(20,206,6,4,steel[2]);box(121,200,17,40,dark[1])
      line('M36 217L74 216M63 224L95 221','#b96033',1.7)
    })
    part('tay_cam',wood,()=>{fill('M145 234L155 240L143 270H132Z','#ed9d51');box(125,272,35,7,'#733a38');stud(150,249)})
    part('dan_thep',dark,(m,s,l)=>{
      fill('M218 237L231 239Q231 279 265 327L249 339L213 279Z','#6f7999')
      line('M225 244Q223 278 255 324',l,4)
      line('M241 248Q243 281 270 316M219 238L258 238M250 331L282 306',ink,3.3)
      line('M246 249Q249 282 274 310',steel[0],2.7)
    })
    part('co',steel);part('lay_bang',black)
    part('than_may',steel,()=>{
      box(125,203,162,6,'#c3d3e4');box(125,221,162,7,'#4e5373')
      box(230,209,40,8,'#626e8b',3);box(232,209,36,2,'#404460')
      stud(143,215);stud(156,215);stud(212,216);stud(272,214)
    })
    part('can_an_toan',dark)
    part('nap',dark,()=>{box(127,189,147,6,'#a8bad2');box(156,189,48,3,'#eaf4ff');box(218,197,50,6,ink,2)})
    part('khoa_nong',silver,()=>{box(178,190,95,5,dark[0]);box(185,201,97,10,steel[1])})
    part('thuoc_ngam',dark,()=>{box(264,183,33,5,steel[2]);stud(273,194)})
    part('op_go',wood,()=>{
      box(300,186,104,5,'#ffcc7c');box(300,196,104,5,'#964039')
      box(302,201,100,5,'#ffb95f');box(310,202,31,2,'#ffe4a3')
      fill('M302 216L345 214L376 210L399 211V230H301Z','#a94e36')
      line('M328 211L364 209M357 218L389 215','#d77738',2)
      box(392,180,9,46,dark[0]);box(393,187,3,18,steel[2])
    })
  }
  if(key==='m4a1'){
    part('nong',steel,()=>{tube(205,400,96);box(424,202,5,16,dark[0]);box(465,202,19,16,dark[0]);box(465,206,18,3,silver[2])})
    part('dau_tron',black);part('tai_trich_khi',dark);part('ong_dem',steel)
    part('bang_hop',dark,(m,s,l)=>{
      fill('M23 219H115L105 233L76 236L35 262H20Z',s)
      fill('M36 224H85L36 254Z',ink)
      fill('M41 229L65 229L41 245Z','#636d88')
      box(24,205,101,5,l);box(24,206,51,2,'#dce6ed')
      box(20,200,11,69,black[0]);box(25,208,3,48,'#79889d')
      line('M36 261L82 231H105',dark[0],4);stud(39,219);stud(111,216)
    })
    part('dan_nhom',steel,(m,s,l)=>{
      fill('M247 246L244 281L252 322H279L263 241Z',s)
      line('M233 256L235 283L241 314',l,4)
      line('M243 259L245 283L250 313M256 258L258 280L263 309',dark[0],3)
      line('M231 318L273 309',ink,3)
    })
    part('tay_cam',black,()=>{line('M174 249L151 289',steel[0],5);line('M166 273L177 253',dark[0],6);box(140,291,41,7,ink)})
    part('co',steel)
    part('than_duoi',steel,()=>{box(156,218,115,5,'#c7deee');box(225,243,50,10,'#626b8f');box(226,225,4,28,'#535879');stud(209,230);stud(251,232)})
    part('than_tren',dark,()=>{
      box(154,197,136,6,'#b5c6d9');box(184,198,45,2,'#edf4ff')
      box(156,213,135,7,'#464968');stud(171,209);stud(281,211)
    })
    part('nap_bui',steel,()=>box(222,206,45,4,ink,2))
    part('lay_chon',black)
    part('op_gan',black,(m,s,l)=>{
      box(288,195,105,6,l);box(304,195,40,2,silver[2])
      box(288,209,109,15,s)
      for(let x=297;x<391;x+=11){box(x,201,5,18,ink,2);box(x+4,202,3,13,'#616e87',1)}
      box(290,219,103,5,'#36374f')
    })
  }
  if(key==='awm'){
    part('nong',dark,()=>{tube(228,260,230);box(289,229,187,2,'#9baac5');box(477,220,6,23,black[0])})
    part('dau_ren',black)
    part('dan_5',steel,()=>{box(172,250,57,18,dark[1]);box(185,266,5,17,silver[1]);box(211,261,12,26,dark[0]);box(197,270,10,11,dark[0],2)})
    part('than_may',dark,()=>{box(152,226,113,6,silver[0]);box(166,225,35,3,silver[2]);box(201,228,52,5,black[0])})
    part('khoa_nong',silver)
    part('chup_khoa',steel)
    part('co',steel);part('vong_co',black)
    part('bang_oliu',green,(m,s,l)=>{
      fill('M18 248H131L159 241H310V257L237 255L191 263L141 267L132 291L95 275L22 282Z',m)
      fill('M17 270L91 269L110 283L133 280L143 254L158 250H200L226 249L245 246H312V258L149 304H20Z',s)
      fill('M46 246L128 245L161 237H188L153 246L136 251L68 252H46ZM206 238L306 235V240L204 243Z',l)
      box(16,231,26,69,dark[0]);box(20,235,11,57,black[0]);box(26,236,15,5,steel[2])
      box(44,232,51,13,black[0],3);box(47,236,41,4,steel[0],2)
      box(230,240,65,6,'#49503f',3);box(275,240,20,4,ink,2)
      for(const x of [49,80,98,139,186,220,300])stud(x,x<141?256:247,2.5)
      line('M109 280L125 283L132 279',l,2)
    })
  }
  if(key==='glock_17'){
    part('ngam_thuong',black);part('nong',steel);part('dau_che_ren',dark)
    part('dan_17',black);part('co',dark)
    part('khung',dark,(m,s,l)=>{
      fill('M25 181H468V195H273L261 204H170L145 223L83 224L50 202Z','#69758f')
      fill('M25 180H468V188H76L54 192Z',l)
      fill('M66 223H130L168 212L155 246L120 258L81 249L45 331L34 357H15Z','#79859c')
      fill('M88 253L143 267L109 353L47 349Z','#3a405a')
      line('M92 259L56 344M38 366H108L123 339','#97a4bb',5)
      line('M48 375H124M187 261L207 274H276M325 204H440','#272940',6)
      for(let j=0;j<6;j++)line('M'+(85-j*5)+' '+(272+j*12)+'l38 6','#535874',4)
      stud(177,204,5);stud(86,234,4)
    },3)
    part('nut_bang',black);part('chot_thao',black);part('lay_khoa',black)
    part('khoa_truot',steel,(m,s,l)=>{
      box(34,133,431,10,l);box(144,135,130,3,'#ffffff')
      fill('M36 167H202L232 162H465V187H33Z',s)
      box(209,130,62,29,dark[0],5);box(211,133,58,7,dark[2],3)
      for(const x of [59,73,87,101,115,348,362,376,390,404,418]){
        line('M'+x+' 145l-4 24',dark[1],6);line('M'+(x+4)+' 146l-3 22',l,3)
      }
    },3)
    part('moc_vo',dark,()=>stud(171,148))
  }
  // Reserve the open area between trigger and guard at icon scale.
  const holes={
    ak_47:['than_may','M184 230L198 230L198 243Q191 247 185 244Q181 237 184 230Z'],
    m4a1:['than_duoi','M207 243L221 243L223 254L208 256Q203 252 207 243Z'],
    awm:['bang_oliu','M156 260Q163 258 170 262L168 270L156 270Q153 266 156 260Z']
  }
  if(holes[key]){
    const [piece,path]=holes[key]
    g.save();pose(piece)
    g.globalCompositeOperation='destination-out'
    fill(path,ink);g.restore()
  }
  const target=document.createElement('canvas');target.width=target.height=size
  const ctx=target.getContext('2d');ctx.imageSmoothingQuality='high';ctx.drawImage(c,0,0,size,size)
  return target
}
