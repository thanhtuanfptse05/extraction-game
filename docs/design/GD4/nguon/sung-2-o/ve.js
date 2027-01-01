// Bản vẽ GĐ4 · súng lớn 2 ô và thanh kéo. Số đo lấy từ BagPanels, BagScreen, MaterialsShop.
const N='watch laptop vase gem tools reactor cloth cash tape scrap bolts battery gauze pills inj1 inj2 steak water vest helmet pack ammo ak scope'.split(' ');
const TIER=['','#FFFFFF','#5BBF62','#4C9BF0','#A66BF0','#F5C518','#FF3B3B'];
const box=(x,y,w,h,c='',s='',t='')=>`<div class="${c}" style="left:${x}px;top:${y}px;width:${w}px;height:${h}px;${s}">${t}</div>`;
const txt=(x,y,w,h,t,size=16,s='')=>box(x,y,w,h,'t',`font-size:${size}px;line-height:${h}px;${s}`,t);
function win(x,y,w,h,title,inner,head='',hh=27){const by=hh+26;
 return box(x,y,w,h,'win','',`<svg width="${w}" height="${h}"><path d="M13 1H${w-150}L${w-136} 15H${w-13}L${w-1} 27V${h-13}L${w-13} ${h-1}H13L1 ${h-13}V13Z" fill="#2C323D" stroke="#151E29" stroke-width="2.5"/><path d="M14 4H${w-152}L${w-138} 18H${w-15}L${w-4} 29V${h-14}L${w-14} ${h-4}H14L4 ${h-14}V14Z" fill="none" stroke="#596370" stroke-width="2"/></svg>`
 +box(w-126,3,108,8,'haz')+txt(20,16,w-40,hh+6,title,hh>35?28:22,'color:#F5F5F0;font-weight:800;text-align:left')+head+box(8,by,w-16,h-by-8,'body','',inner))}
function slot(x,y,w,h,o={}){ // o: n món, g súng, dọc, tier, foot, sel
 if(!o.n&&!o.g)return box(x,y,w,h,'empty',o.s||'');
 let art='';
 if(o.n){const i=N.indexOf(o.n),s=Math.min(w,h-(o.price?26:6))-8;art=box((w-s)/2-2,3,s,s,'',`background:url(mon.png) -${i%6*s}px -${(i/6|0)*s}px/${6*s}px ${4*s}px;`)}
 else{const L=Math.max(w,h-(o.price?24:0))-8,cx=w/2-2,cy=(h-(o.price?26:0))/2-2;art=`<img src="../../ui15/icon-sung-${/^(ak_47|awm|glock_17|m4a1)$/.test(o.g)?"kho":"c20"}/C-${o.g}.png" style="position:absolute;width:${L}px;height:${L}px;left:${cx-L/2}px;top:${cy-L/2}px;transform:rotate(${o.v?-90:0}deg)">`}
 return box(x,y,w,h,'slot'+(o.sel?' sel':''),o.s||'',art+(o.tier?box(3,h-10,w-10,4,'',`background:${TIER[o.tier]};border:1px solid #BDB8AA;border-radius:2px`):'')+(o.foot?txt(0,h-25,w-8,18,o.foot,14,'text-align:right;font-weight:800;text-shadow:0 0 3px #fff,0 0 3px #fff,0 0 3px #fff,0 0 4px #fff'):'')+(o.price?txt(0,h-28,w-4,22,`<span class="coin">B</span>${o.price}`,16,'font-weight:800'):''))}
// lưới ô: items [cột,hàng,{..}]; súng ngang 2x1, dọc (v) 1x2
function grid(x,y,cols,cells,items,cw=56,ch=56,px=67,py=65){let used={},r='';
 for(const[c,ro,o]of items){const w=o.g&&o.big!==0&&!o.v?cw+px:cw,h=o.v?ch+py:ch;used[c+','+ro]=1;if(w>cw)used[c+1+','+ro]=1;if(h>ch)used[c+','+(ro+1)]=1;r+=slot(x+c*px,y+ro*py,w,h,o)}
 let e='';for(let i=0;i<cells;i++){const c=i%cols,ro=i/cols|0;if(!used[c+','+ro])e+=slot(x+c*px,y+ro*py,cw,ch)}return e+r}
const btn=(x,y,w,h,t,k='neu',size=17)=>box(x,y,w,h,'btn '+k,`font-size:${size}px;line-height:${h-6}px`,t);
const bar=(x,y,h,th,tl,w=12)=>box(x,y,w,h,'rail','',box(1.5,tl,w-6,th,'thumb'));
const note=(x,y,n)=>box(x,y,26,26,'num','',n);
const cap=(x,y,w,t)=>box(x,y,w,0,'cap','height:auto',t);
const key=(x,y,w,t)=>box(x,y,w,25,'key','',t);
