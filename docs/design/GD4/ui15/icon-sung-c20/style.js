// Local frames for illustration only. Each [anchor, factor] is in the 512px orthographic projection.
function layout(key){
  const frames={
    aug:{bang_oliu:[214,1.24],vo:[223,1.16],than_may:[219,1.22],dai_ray:[209,1.18]},
    colt_python:{},desert_eagle:{},
    hai_nong:{bang_go:[235,1.24],khung:[223,1.25],nong_dai:[214,1.19]},
    kar98k:{bang_go:[236,1.25],khoa_nong:[239,1.22],nong_hop:[230,1.17],vong_co:[238,1.24],co:[238,1.24]},
    m134:{than_may:[280,1.12],mo_to:[291,1.15]},
    m249:{than_may:[244,1.24],bang_co_dinh:[239,1.24],op_ray_duoi:[250,1.22],nap_nap:[234,1.18]},
    mp5:{bang_rut:[197,1.17],than_tren:[209,1.16],op_rong:[209,1.24],cum_co:[232,1.1]},
    p90:{than:[256,1.15],bang_mong:[256,1.15],mang:[250,1.2]},
    remington_870:{bang_go:[234,1.23],than_may:[230,1.24],op_go:[238,1.25]},
    rpk:{bang_go:[213,1.24],nap:[202,1.25],than_may:[213,1.24],op_go:[202,1.25],tay_cam:[234,1.1,154,1.16]},
    scar_l:{bang_gap:[224,1.24],than_tren:[238,1.24],than_duoi:[238,1.19],op_lien:[225,1.24]},
    spas_12:{than_may:[227,1.25],bang_gap:[241,1.16],op_goc:[232,1.25],op_tren:[218,1.19]},
    svd:{bang_go:[242,1.25],op_go:[238,1.25],than:[239,1.24],nap:[236,1.25]},
    uzi:{than:[228,1.25],bang_gap:[222,1.16],nap:[221,1.2],op_tay_cam:[254,1.13]},
    vector:{than_tren:[230,1.15],than_duoi:[236,1.18],bang_gap:[218,1.2],tay_cam:[230,1.16]}
  }
  return frames
}
function illustrate(key,{g,parts,part,ink,box,line,stud,fill,pose,steel,dark,black,wood,green,silver}) {
  const sand=['#c5a472','#876455','#ffe1a2'], brass=['#c98c46','#805037','#ffe28a']
  const ribs=(x,y,n,p,h,c=ink,s=steel[0],w=3)=>{
    for(let i=0;i<n;i++){box(x+i*p,y,w,h,c,1.5);box(x+i*p+w,y+1,1.8,h*.8,s,1)}
  }
  const slash=(x,y,w,h,c)=>fill('M'+x+' '+y+'h'+w+'l'+(-h)+' '+h+'h'+(-w)+'Z',c)
  function draw(n,p=dark,kind='',extra){
    const a=parts[n].flat(),xs=a.map(v=>v[0]),ys=a.map(v=>v[1]),x=Math.min(...xs),y=Math.min(...ys),w=Math.max(...xs)-x,h=Math.max(...ys)-y
    part(n,p,(m,s,l)=>{
      if(kind==='stock'){
        fill('M'+x+' '+(y+h*.48)+'l'+w*.54+' '+(-h*.04)+' '+w*.14+' '+(-h*.12)+'H'+(x+w)+'V'+(y+h)+'H'+x+'Z',s)
        slash(x+6,y+h*.2,w*.48,4,l)
        box(x,y,Math.max(8,w*.05),h,black[0]);box(x+2,y+h*.15,3,h*.62,steel[0])
        if(p===wood){
          fill('M'+(x+13)+' '+(y+h*.7)+'l'+w*.18+' '+(-h*.19)+' '+w*.42+' '+(-h*.08)+'Z','#ee9f51')
          box(x+18,y+h*.34,w*.32,2.4,'#a95031',1)
        }else{stud(x+20,y+h*.34);stud(x+w*.7,y+h*.31)}
      }
      if(kind==='body'){
        box(x,y+h*.26,w,h*.1,l)
        box(x+w*.43,y+h*.28,w*.35,4,s,2)
        box(x,y+h*.65,w,3,s)
        slash(x+w*.12,y+h*.24,w*.26,2.6,'#f4f9ff')
        stud(x+11,y+h*.52);stud(x+w-12,y+h*.52)
      }
      if(kind==='pipe'){
        box(x,y+h*.27,w,3,l);box(x+w*.22,y+h*.27,w*.34,2,silver[2])
        box(x,y+h*.65,w,h*.4,s)
        box(x+w-11,y,4,h,black[0])
      }
      if(kind==='grip'){
        fill('M'+(x+w*.53)+' '+y+'L'+(x+w*.05)+' '+(y+h*.82)+'H'+x+'V'+y+'Z',l)
        box(x,y+h*.87,w,4,ink)
        for(let i=0;i<4;i++)box(x+5,y+h*(.38+i*.12),w*.7,2.7,s)
      }
      if(kind==='mag'){
        line('M'+(x+5)+' '+y+'l'+w*.18+' '+h,l,4)
        box(x+w*.61,y,4,h,s,2);box(x,y+h-8,w,4,ink)
      }
      if(kind==='guard'){
        box(x,y+h*.2,w,4,l)
        box(x+5,y+h*.67,w-10,3,s)
        ribs(x+10,y+h*.37,Math.max(2,Math.floor((w-13)/12)),12,h*.25,p===wood?'#823b33':ink,p===wood?'#ffbf6a':steel[0],6)
        box(x+w-8,y,6,h,black[0])
      }
      if(extra)extra(m,s,l)
    },2.2)
  }
  function cut(d,n){
    g.save();if(n)pose(n)
    g.globalCompositeOperation='destination-out';fill(d,ink);g.restore()
  }
  const small=(...names)=>names.forEach(n=>draw(n,black))
  const shiny=(...names)=>names.forEach(n=>draw(n,silver))
  const tube=n=>draw(n,steel,'pipe')
  const grip=n=>draw(n,black,'grip')
  const body=n=>draw(n,steel,'body')
  const stock=(n,p=dark)=>draw(n,p,'stock')
  const guard=(n,p=dark)=>draw(n,p,'guard')
  switch(key){
    case 'aug':
      tube('nong_chuan');draw('dau_loe',dark,'pipe')
      draw('dan_trong',dark,'mag',()=>{
        for(let i=0;i<7;i++)box(106,259+i*7,51,4,i<4?brass[0]:steel[0],1)
        line('M129 246L139 320',black[0],4)
      })
      small('co','lay_bang');draw('vo',green,'body',()=>line('M174 244L224 244',green[1],5))
      stock('bang_oliu',green)
      draw('than_may',green,'body');draw('dai_ray',dark,'pipe')
      shiny('ray','khoa_nong');small('chot_an','nut_bang','tay_keo')
      break
    case 'colt_python':
      draw('co',steel);draw('bua',dark);draw('khung',steel,'',()=>{
        fill('M61 181L141 163L204 131H399V163H244L224 219H130Z',silver[0])
        line('M212 137L244 115H371',silver[2],6)
        stud(193,199,6);stud(246,219,4)
      })
      draw('nong_ngan',steel,'pipe',()=>{box(347,161,154,8,ink);box(357,178,136,8,steel[2]);box(462,91,23,19,black[0])})
      draw('op_go',wood,'',()=>{
        fill('M27 393L59 283L101 217L139 194L96 273Z','#ffb965')
        fill('M66 419L92 365L111 288L144 237L175 216L174 424Z','#a65335')
        line('M56 379L81 299L113 242','#b85e33',5);stud(113,263,9);stud(71,371,6)
      })
      small('ngam_sau','chot_o')
      draw('o_quay',steel,'',()=>{
        box(246,154,99,13,steel[1]);box(264,136,62,13,silver[2],5)
        box(265,170,60,19,dark[1],6);box(268,172,55,6,steel[0],3)
        box(247,201,107,15,dark[0]);box(335,120,4,90,dark[0])
      })
      break
    case 'desert_eagle':
      small('dan_7','bua','co')
      draw('khung',dark,'',()=>{box(22,197,458,15,steel[0]);box(252,216,211,6,steel[2]);line('M60 356H159',steel[0],5)})
      draw('optay_tron',black,'',()=>{line('M84 343L116 251H148',dark[2],5);stud(119,275,6);stud(91,345,5);ribs(92,295,7,7,25,ink,dark[0])})
      draw('nong_thuong',silver,'',()=>{box(254,146,231,31,steel[0]);box(312,142,133,5,silver[2]);box(453,127,40,12,ink)})
      draw('khoa_truot',steel,'',()=>{ribs(106,158,8,10,37,dark[1],silver[0],5);box(201,143,97,16,black[0],3);box(304,173,172,9,silver[0])})
      small('thuoc_sau','an_toan','nut_bang');shiny('lay_khoa','lay_thao')
      break
    case 'hai_nong':
      small('co_sau','co_truoc');draw('duoi',dark);tube('nong_dai')
      draw('bang_go',wood,'',()=>{
        fill('M20 295L97 257L127 259L206 224V277H126L24 326Z',wood[1])
        fill('M28 235L131 216L147 226L209 214L156 241L124 230Z',wood[2])
        line('M34 249L112 233M39 271L89 254','#ac4e32',3)
        box(20,214,12,100,dark[0]);box(23,240,4,48,dark[2])
      })
      body('khung');shiny('can_mo','rut_vo');cut('M213 244H225Q224 258 214 259Q211 254 213 244ZM201 246H207V258H201Z');line('M291 222H478',dark[1],3)
      break
    case 'kar98k':
      draw('nong_hop',steel,'pipe');small('vong_co','co','dau_tron')
      draw('bang_go',wood,'',()=>{
        fill('M20 266L112 247L133 250L161 240H389V310H20Z',wood[1])
        fill('M27 237L86 223L111 225L145 222L181 222L285 218L387 221L182 231L108 235L89 231Z',wood[2])
        line('M38 252L91 241M192 237L368 228','#b25836',3)
        box(20,205,11,97,dark[0]);box(376,210,13,50,dark[0]);box(360,221,13,16,'#e49145')
        stud(67,251,4);stud(112,237)
      })
      draw('khoa_nong',steel,'pipe');small('thuoc_ngam','co_an_toan');shiny('duoi_khoa')
      line('M167 225L160 246',ink,7);line('M166 225L160 244',steel[0],4);stud(159,246,5)
      cut('M155 255H166L163 266H154Z','vong_co')
      break
    case 'm134':
      draw('pin_hop',black,'',()=>{box(81,345,118,9,dark[0]);ribs(102,357,5,20,27,ink,steel[0],7)})
      draw('mo_to',dark,'body');draw('truc_quay',steel)
      draw('dan_hop',dark,'mag',()=>{box(95,350,120,19,black[0]);ribs(113,351,5,15,16,ink,steel[0],6)})
      draw('nong_vua',black,'',()=>{
        for(let y of [260,280,300]){box(235,y,260,6,steel[0]);box(239,y,240,2,steel[2]);box(236,y+9,260,6,ink)}
        for(let x of [240,357,412,444,479]){box(x,251,15,70,ink);box(x+3,256,9,60,steel[1]);box(x+3,262,9,10,steel[0]);box(x+3,262,9,4,silver[2])}
      })
      draw('than_may',steel,'body',()=>{box(33,279,181,8,ink);box(40,294,132,8,dark[0]);ribs(157,249,4,14,24);box(211,225,14,128,dark[0]);stud(190,309,7)})
      draw('day_hop',brass,'pipe');draw('tay_khung',dark,'',()=>line('M45 179L123 139H171',steel[0],6))
      small('tay_khung__co','tay_khung__nut')
      break
    case 'm249':
      tube('nong');small('ong_hoi','dau_rieng','vong_co','co')
      draw('dan_hop',green,'mag');grip('tay_cam');stock('bang_co_dinh')
      body('than_may');guard('op_ray_duoi');draw('nap_nap',dark,'pipe')
      small('thuoc_sau','quai_xach','mang_day');shiny('tay_keo','khoa_nong');cut('M210 274H219V285H208Z')
      break
    case 'mp5':
      tube('nong');small('co','dau_che_ren')
      draw('dan_cong',dark,'',()=>{line('M290 237Q285 285 310 348',steel[0],6);line('M300 245Q296 284 317 335',ink,4)})
      draw('bang_rut',dark,'pipe');draw('cum_co',dark,'',()=>{line('M215 226L171 303',dark[2],6);box(182,223,93,13,steel[0])})
      draw('than_tren',steel,'',()=>{box(172,195,291,12,silver[0]);box(156,217,300,8,steel[1]);box(183,206,87,4,ink);stud(212,213)})
      draw('op_rong',black,'pipe');shiny('khoa_nong');small('lay_chon','tay_lay_dan')
      break
    case 'p90':
      small('co','nong_ngan','dau_loe');draw('than',dark,'',()=>{
        box(28,212,125,40,steel[0]);box(38,220,73,5,silver[0])
        box(133,215,8,115,ink);box(25,250,425,8,ink);line('M56 301H129L194 325H248',dark[2],4)
        stud(51,281);stud(120,276);stud(392,272)
      })
      draw('bang_mong',black);draw('mang',steel,'pipe')
      draw('dan_trong_kinh',['#aa7641','#774135','#ffcb67'],'',()=>{ribs(184,210,17,12,16,'#714235','#ffcb77',5);box(188,206,84,3,'#ffe5aa')});draw('dan_trong',black)
      draw('khung_ngam',dark,'',()=>{ribs(322,171,8,14,10);line('M305 235L321 175H424',steel[0],5)})
      small('lay_bang','chot_an_toan');shiny('can_len_dan')
      break
    case 'remington_870':
      tube('nong');draw('ong_nap',dark,'pipe')
      small('co','cum_co','ong_dan','dau_tron');stock('bang_go',wood)
      body('than_may');shiny('khoa_nong')
      draw('op_go',wood,'',()=>ribs(307,232,12,7,15,'#a34d34','#ffb461',2))
      cut('M203 249L217 249L214 260H203Z')
      break
    case 'rpk':
      tube('nong');small('co','lay_bang','dau_tron','ong_hoi')
      draw('dan_dai',dark,'',()=>{line('M225 237Q230 288 268 328',steel[0],10);line('M243 235Q244 271 280 316',black[1],4)})
      stock('bang_go',wood);draw('tay_cam',wood,'grip')
      body('than_may');draw('nap',dark,'pipe');guard('op_go',wood)
      small('vong_op','can_chon');shiny('khoa_nong')
      cut('M190 226H204V238H189Z','than_may')
      break
    case 'scar_l':
      tube('nong');small('co','dau_loe','dau_ruoi','khoi_khi','thuoc_ngam','ray_duoi')
      draw('dan_30',sand,'mag');draw('tay_cam',sand,'grip')
      draw('bang_gap',dark,'pipe');draw('than_duoi',sand,'body');draw('than_tren',sand,'body')
      draw('op_lien',sand,'guard');small('khoa_an_toan','lay_khoa','tam_che','nut_bang');shiny('khoa_nong')
      cut('M184 264H199V277H184Z','than_duoi')
      break
    case 'spas_12':
      tube('nong');draw('ong_dan',dark,'pipe');small('co','vong_co','hop_co','dau_tron')
      draw('bang_gap',dark,'pipe');grip('cam_goc')
      body('than_may');guard('op_tren');guard('op_goc',black);small('ray','chot_bang');shiny('khoa_nong')
      cut('M187 251H200V262H187Z')
      break
    case 'svd':
      tube('nong');small('dau_dau_ruoi','co','lay_bang')
      draw('dan_gan',steel,'mag');stock('bang_go',wood)
      body('than');draw('nap',dark,'pipe')
      draw('op_go',wood,'guard');small('can_an_toan','thuoc_ngam');shiny('khoa_nong')
      cut('M144 255H154V266H144Z','than')
      break
    case 'uzi':
      tube('nong_ngan');small('co','dan_ngan','dau_tron','thuoc_truoc','thuoc_sau','num_len_dan')
      draw('bang_gap',dark,'pipe');draw('khung_co',dark);grip('op_tay_cam')
      body('than');draw('nap',dark,'pipe');small('oc_nong','nut_chon','an_toan');shiny('khoa_nong')
      break
    case 'vector':
      tube('nong');small('dan_17','co','dau_tron','thuoctruoc_dung','thuocsau_dung')
      draw('bang_gap',dark,'pipe');small('de_bang')
      grip('tay_cam');draw('than_duoi',dark,'body')
      draw('than_tren',steel,'',()=>{
        box(215,211,247,12,silver[0]);box(199,229,270,9,dark[1])
        fill('M279 304L316 242H365L331 306Z',dark[0]);line('M310 294L332 251',steel[0],6)
        ribs(399,242,6,8,14);stud(292,219);stud(385,249)
      })
      small('ray','lay_an_toan','lay_tha_khoa','khoa_nong','nut_nha_bang');shiny('can_len_dan')
      break
    default:throw new Error(key)
  }
}
