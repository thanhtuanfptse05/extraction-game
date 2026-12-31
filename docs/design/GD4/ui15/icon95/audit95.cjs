// Offline QA of the actual Roblox IconPixels modules. Run from the repository root.
const fs=require('node:fs'),z=require('node:zlib'),assert=require('node:assert')
const dir='src/Client/UI/IconPixels/'
const read=f=>fs.readFileSync(f,'utf8')
const defs=JSON.parse(read('build/items79.json')).filter(d=>!['gear_flashlight','gear_headlamp'].includes(d.id))
const index=new Map([...read(dir+'init.luau').replace(/\s+/g,' ').replaceAll(', }',' }').matchAll(/\["([^"]+)"\] = \{ "(P\d+)", "([^"]+)", (\d+), (\d+) \}/g)].map(([,id,page,key,w,h])=>[id,{page,key,w:+w,h:+h}]))
const pages=new Map()
function decode(id){
 const {page,key,w,h}=index.get(id)
 if(!pages.has(page))pages.set(page,new Map([...read(dir+page+'.luau').matchAll(/\["([^"]+)"\] = "([^"]+)"/g)].map(([,k,v])=>[k,v])))
 const raw=z.zstdDecompressSync(Buffer.from(pages.get(page).get(key),'base64'))
 assert.equal(raw.length,w*h*4)
 return {raw,w,h,key}
}
function measure({raw,w,h}){
 let edge=0,dark=0,margin=999
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){
  let p=(y*w+x)*4
  if(raw[p+3]<128)continue
  margin=Math.min(margin,x,y,w-1-x,h-1-y)
  if(raw[p-1]>=128&&raw[p+7]>=128&&raw[p-4*w+3]>=128&&raw[p+4*w+3]>=128)continue
  edge++
  if(Math.max(raw[p],raw[p+1],raw[p+2])<95)dark++
 }
 assert(edge)
 return [Math.round(100*dark/edge),margin]
}
const rows=defs.map(({id,kind})=>{
 const a=decode(id),b=decode('small_'+a.key)
 const [big,mb]=measure(a),[small,ms]=measure(b)
 const group=kind==='gun'?'keep':Math.min(big,small)<35?'weak':Math.min(big,small)<75?'mixed':'dark'
 return {id,kind,key:a.key,big,small,mb,ms,group}
})
assert.equal(rows.length,538)
fs.writeFileSync('build/audit95.csv',Object.keys(rows[0]).join(',')+'\n'+rows.map(r=>Object.values(r).join(',')).join('\n')+'\n')
for(const [k,g] of Object.entries(Object.groupBy(rows,r=>r.group)))console.log(k,g.length,new Set(g.map(r=>r.key)).size,g.slice(0,4).map(r=>r.id))
console.log('touching border',rows.filter(r=>r.mb===0||r.ms===0).length)

const ids=('item_fabric item_duct_tape item_scrap_metal item_cash_bundle item_bolts item_hide item_copper_wire item_batteries item_meat item_nu2 med_ct1 item_nm2_frag_grenade gear_armor_t1 gear_helmet_t1 gear_backpack_bl5 gear_rig_tn1a gear_repair_armor_t1 ammo_pistol_t1 wpn_knife item_att_sight_small_dot item_bp_bv1 item_quest_beacon item_gd4_dt28 item_gd4_mn28').split(' ')
function preview(id){
 const {raw,w,h}=decode(id)
 assert(w===208 && h===208 && rows.find(r=>r.id===id).kind!=='gun')
 const bare=rows.find(r=>r.id===id).big<35
 const radius=bare?3.5:0.95
 const out=Buffer.alloc(raw.length)
 const gray=p=>(raw[p]*.30+raw[p+1]*.59+raw[p+2]*.11)
 const ink=[26,28,34]
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){
  const p=(x+y*w)*4,a=raw[p+3]/255
  let outer=0,inner=1,avg=0,n=0,edge=0
  for(let j=-5;j<=5;j++)for(let i=-5;i<=5;i++){
   if(y+j<0||y+j>=h||x+i<0||x+i>=w)continue
   let q=p+(j*w+i)*4,d=Math.sqrt(i*i+j*j),b=raw[q+3]/255
   const solid=Math.max(0,Math.min(1,(b-.45)*3.8));outer=Math.max(outer,solid*Math.max(0,Math.min(1,radius+.5-d)))
   if(d<=3)inner=Math.min(inner,1-Math.max(0,Math.min(1,2.9-d))*(1-solid))
   if(b>.8&&d<=3){avg+=gray(q);n++;if(d<=2)edge=Math.max(edge,gray(q)-gray(p))}
  }
  if(!outer)continue
  let lum=gray(p),light=n?avg/n:lum
  let shade=bare?Math.round(light/26)*26-light+(light-lum)*.4:0
  let line=bare?Math.min(.65,Math.max(0,(edge-35)/105)):.0
  if(!bare)line=Math.max(1-inner,lum<85&&inner<.99?.9:0)
  for(let k=0;k<3;k++){
    let v=bare?lum+(raw[p+k]-lum)*1.13+shade:raw[p+k]
    out[p+k]=Math.max(0,Math.min(255,Math.round(ink[k]+(v-ink[k])*(1-line)*Math.min(a/outer,1))))
  }
  out[p+3]=Math.round(255*outer)
 }
 return z.zstdCompressSync(out).toString('base64')
}
fs.writeFileSync('build/samples95.json',JSON.stringify(Object.fromEntries(ids.map(id=>[id,preview(id)]))))
