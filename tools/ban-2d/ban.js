// Ghép vào bàn quy hoạch (chạy sau app của bàn): chọn place, lớp phân tích, danh sách vấn đề, so với Studio.
;(() => {
  'use strict'
  const el = id => document.getElementById(id), doc = id => JSON.parse(el(id).textContent)
  const so = (v, n = 0) => Number(v).toLocaleString('vi-VN', { maximumFractionDigits: n }), ch = s => String(s).replace(/[&<>"]/g, k => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[k]))
  const giai = t => { const b = atob(t), a = new Uint8Array(b.length); for (let i = 0; i < a.length; i++) a[i] = b.charCodeAt(i); return new Float32Array(fflate.gunzipSync(a).buffer) }
  const KHO = {}
  for (const ma of ['can-cu', 'ho-marlow']) {
    const g = doc('bd-' + ma), k = g.do
    for (const l of Object.values(k.lop)) { const d = giai(l.d); l.d = d }
    KHO[ma] = { P: g.P, ket: k, goc: k, so: g.so, docLuc: g.docLuc, sua: false }
  }
  const $sp = (html, cha, truoc) => { const t = document.createElement('template'); t.innerHTML = html.trim(); const n = t.content.firstElementChild; cha.insertBefore(n, truoc || null); return n }

  // ---------- khung trang
  const dau = document.querySelector('header')
  $sp('<div id="bdPlace" role="group" aria-label="Chọn place"><button data-ma="can-cu">Sảnh game</button><button data-ma="ho-marlow">Hồ Marlow</button></div>', dau, dau.querySelector('nav'))
  const nutPT = $sp('<button id="bdPT" title="Đo bố cục: lối đi, dòng người, độ lộ, so với Studio">Phân tích</button>', el('toolbar'))
  const panel = $sp('<aside id="bdPanel"></aside>', document.querySelector('main'))
  const main2 = $sp(`<main id="bdMain"><section id="bdWork"><div id="bdTools"><button id="bdXem" class="on">Xem</button><button id="bdRule">Đo</button><i></i><button id="bdTen" class="on">Tên</button><button id="bdCay" class="on">Cây đá</button><button id="bdFit">Vừa khung</button></div>
    <div id="bdSurface"><canvas id="bdMap" tabindex="0"></canvas><div id="bdInfo" hidden></div></div><footer class="row"><span id="bdXY">X 0 · Z 0</span><span id="bdTyLe"></span><span>Cuộn để thu phóng, kéo để di chuyển, bấm vào món để xem số đo</span></footer></section></main>`, document.body, document.querySelector('dialog'))
  let ma = 'can-cu', lop = 'mat', chonPH = null, pt = false
  const B = () => KHO[ma]

  // ---------- lớp phân tích
  const dai = (...m) => v => { v = Math.max(0, Math.min(1, v)) * (m.length - 1); const i = Math.min(m.length - 2, Math.floor(v)), t = v - i; return m[i].map((c, k) => c + (m[i + 1][k] - c) * t) }
  const LOP = {
    mat: { ten: 'Mặt bằng' },
    dong: { ten: 'Dòng người', mau: dai([40, 92, 140, 90], [62, 160, 150, 190], [240, 200, 90, 225], [245, 95, 60, 240]), gia: (v, m) => v < 0.004 ? -1 : Math.sqrt(v / m), thang: m => ['ít chuyến', 'nhiều chuyến'] },
    lo: { ten: 'Độ lộ', mau: dai([30, 70, 110, 120], [90, 130, 150, 160], [235, 180, 90, 200], [250, 110, 70, 225]), gia: (v, m) => v / m, thang: m => ['kín', `nhìn xa ${so(m)} stud`] },
    rong: { ten: 'Bề rộng lối', mau: dai([250, 90, 75, 235], [245, 190, 90, 205], [80, 185, 165, 150], [45, 95, 130, 90]), gia: v => v / 24, thang: () => ['hẹp 3 stud', 'từ 24 stud'] },
    chet: { ten: 'Đất thừa', mau: dai([0, 0, 0, 0], [214, 120, 200, 190]), gia: v => v > 0 ? 1 : -1, thang: () => ['', 'ít ai cần tới'] },
  }
  const anh = new Map()
  function tamAnh(k) {
    const l = B().ket.lop[k], khoa = l
    if (anh.has(khoa)) return anh.get(khoa)
    let d = l.d
    if (k === 'dong') { // gộp các vệt song song trong 5 ô để thấy cả luồng
      const t = new Float32Array(d.length), R = 2
      for (let j = 0; j < l.h; j++) for (let i = 0; i < l.w; i++) {
        if (d[j * l.w + i] !== d[j * l.w + i]) { t[j * l.w + i] = NaN; continue }
        let s = 0
        for (let b = Math.max(0, j - R); b <= Math.min(l.h - 1, j + R); b++) for (let a = Math.max(0, i - R); a <= Math.min(l.w - 1, i + R); a++) { const v = d[b * l.w + a]; if (v === v) s += v }
        t[j * l.w + i] = s / 5
      }
      d = t
    }
    const xep = Array.from(d).filter(v => v === v).sort((a, b) => a - b), lon = Math.max(1e-6, xep[Math.floor(xep.length * 0.998)] || 1)
    const c = document.createElement('canvas'); c.width = l.w; c.height = l.h
    const g = c.getContext('2d'), a = g.createImageData(l.w, l.h), L = LOP[k]
    for (let i = 0; i < d.length; i++) { const v = d[i]; if (v !== v) continue; const t = L.gia(v, lon); if (t < 0) continue; const m = L.mau(t); a.data.set(m, i * 4) }
    g.putImageData(a, 0, 0)
    const r = { c, l, lon }
    anh.set(khoa, r)
    return r
  }
  function veLop(g, man, tyle) { // man([x, z]) -> điểm màn hình
    const P = B().P
    if (lop !== 'mat' && B().ket.lop[lop]) {
      const { c, l } = tamAnh(lop), [x, y] = man([P.khung[0], P.khung[1]])
      g.save(); g.imageSmoothingEnabled = lop !== 'chet'; g.drawImage(c, x, y, l.w * l.o * tyle, l.h * l.o * tyle); g.restore()
    }
    // dấu các vấn đề: lỗi luôn hiện, cần xem chỉ hiện khi đang chọn
    for (const p of B().ket.phat_hien) {
      const on = p === chonPH
      if (p.muc !== 'loi' && !on) continue
      const [x, y] = man([p.x, p.z]), r = on ? 15 : 8
      g.beginPath(); g.arc(x, y, r, 0, 7); g.strokeStyle = on ? '#fff' : '#ff7d6b'; g.lineWidth = on ? 3 : 2; g.stroke()
      if (on) { g.beginPath(); g.arc(x, y, 4, 0, 7); g.fillStyle = p.muc === 'loi' ? '#ff7d6b' : p.muc === 'dat' ? '#6fdfcd' : '#f2b45a'; g.fill() }
    }
    if (chonPH && !B().ket.phat_hien.includes(chonPH)) { const [x, y] = man([chonPH.x, chonPH.z]); g.beginPath(); g.arc(x, y, 15, 0, 7); g.strokeStyle = '#fff'; g.lineWidth = 3; g.stroke() }
  }

  // ---------- căn cứ: vẽ đè lên bàn cũ, đo lại khi bố cục đổi
  const ve0 = window.draw, moi0 = window.refresh
  let soatLuu = () => {} // gán thật ở phần tệp dùng chung
  window.draw = function () { ve0(); if (ma === 'can-cu' && pt && tab === 3) veLop(ctx, p => screen(p), view().z) }
  window.refresh = function (d) { moi0(d); if (d !== false) { hen(); soatLuu() } }
  const P0 = KHO['can-cu'].P
  for (const i of [0, 1, 2]) plans[i] = initial(0) // bàn gốc còn ba mặt bằng thử, ở đây bỏ hẳn
  // điểm đứng (NPC, cửa, điểm vào) đi theo món chứa nó
  const theo = P0.diem.map(d => {
    let tot = -1, be = Infinity
    P0.mon.forEach((m, i) => { const k = P0.mau[m[0]].khung, a = -m[3] * Math.PI / 180, x = d.x - m[1], z = d.z - m[2], u = x * Math.cos(a) - z * Math.sin(a), v = x * Math.sin(a) + z * Math.cos(a), s = (k[2] - k[0]) * (k[3] - k[1]); if (u > k[0] - 4 && u < k[2] + 4 && v > k[1] - 4 && v < k[3] + 4 && s < be) { be = s; tot = i } })
    return tot
  })
  function banDangSua(ban) { // mặt bằng đang mở -> định dạng chung; món giữ nguyên mã thì giữ khối chặn đã đọc từ Studio
    const cu = new Map(P0.mon.map((m, i) => [m[6], i])), mauCu = new Map(P0.mon.map((m, i) => [m[0], i]))
    const mon = [], khoi = [], neo = [], mau = Object.assign({}, P0.mau), vitri = new Map()
    ban.items.forEach((n, c) => {
      if (n.hidden) return
      for (const o of leaves(n)) {
        if (!C[o.k]) continue
        const i = cu.has(o.id) && P0.mon[cu.get(o.id)][0] === o.k ? cu.get(o.id) : mauCu.get(o.k)
        if (!mau[o.k]) { const k = C[o.k], h = k.poly.map(p => p[0].flat()); mau[o.k] = { ten: k.name, khung: [-k.w / 2, -k.d / 2, k.w / 2, k.d / 2], cao: k.h, hinh: h, nhom: 'do', chan: h.map(v => [v, 0, k.h]) } }
        if (cu.has(o.id)) vitri.set(cu.get(o.id), mon.length)
        mon.push([o.k, o.x, o.y, o.a, 0, c, o.id]); khoi.push(i === undefined ? [] : P0.khoi[i]); neo.push(cu.has(o.id) ? P0.neo[cu.get(o.id)] : [])
      }
    })
    const diem = P0.diem.map((d, j) => {
      const i = theo[j], k = vitri.get(i)
      if (i < 0 || k === undefined) return d
      const a = P0.mon[i], b = mon[k], g = (b[3] - a[3]) * Math.PI / 180, x = d.x - a[1], z = d.z - a[2]
      return Object.assign({}, d, { x: b[1] + x * Math.cos(g) - z * Math.sin(g), z: b[2] + x * Math.sin(g) + z * Math.cos(g) })
    })
    return Object.assign({}, P0, { mau, mon, khoi, neo, diem, moc: P0.moc.map(c => { const k = vitri.get(c.mon), a = P0.mon[c.mon], b = mon[k]; return k === undefined ? null : Object.assign({}, c, { mon: k, x: c.x + b[1] - a[1], z: c.z + b[2] - a[2] }) }).filter(Boolean),
      duong: (ban.roads || []).map(r => ({ ten: r.name, loai: r.type, rong: r.width, diem: r.points })),
      vung: [ban.boundary.flat(), ...P0.vung.slice(1)], ranh: ban.boundary })
  }
  const dau0 = P => JSON.stringify([P.mon.map(m => [m[0], +m[1].toFixed(3), +m[2].toFixed(3), +((m[3] % 360 + 360) % 360).toFixed(3) % 360]).sort((a, b) => a[0] < b[0] ? -1 : a[0] > b[0] ? 1 : a[1] - b[1] || a[2] - b[2]), P.duong.map(r => [r.rong, r.diem.map(q => q.map(v => +v.toFixed(2)))]), P.ranh.map(q => q.map(v => +v.toFixed(1)))])
  const dauGoc = dau0(banDangSua(initial(3)))
  let dauNay = dauGoc, cho = 0, tho = null
  function hen() { clearTimeout(cho); if (pt && ma === 'can-cu') cho = setTimeout(doLai, 900) }
  function doLai() {
    const P = banDangSua(plans[3]), d = dau0(P), K = KHO['can-cu']
    if (d === dauNay) return
    dauNay = d
    if (d === dauGoc) { if (tho) { tho.terminate(); tho = null } K.P = P0; K.ket = K.goc; K.sua = false; chonPH = null; baoDo(''); bang(); draw(); return }
    doP('can-cu', P)
  }
  function doP(m, P) {
    if (tho && dangMa === 'ho-marlow' && m !== dangMa) canDoTran = true // đang đo dở thì để lần mở sau
    const K = KHO[m]
    dangMa = m
    if (tho) { tho.terminate(); tho = null }
    baoDo('Đang đo lại')
    tho = new Worker(URL.createObjectURL(new Blob([el('bd-do').textContent, ';onmessage=e=>{const k=DoBoCuc.doTatCa(e.data,(b,t)=>postMessage({b,t}));postMessage({k})}'], { type: 'text/javascript' })))
    tho.onmessage = e => {
      if (e.data.b) return baoDo('Đang đo lại: ' + e.data.b.toLowerCase())
      tho.terminate(); tho = null; K.P = P; K.ket = e.data.k; K.sua = true; baoDo(''); if (m === 'ho-marlow') hinh = null; if (ma === m) { chonPH = null; bang(); veLai() }
    }
    tho.onerror = e => { tho.terminate(); tho = null; baoDo('Không đo được: ' + e.message.replace(/^Uncaught Error: /, '')) }
    tho.postMessage(P)
  }
  let dangDo = '', dangMa = 'can-cu'
  function baoDo(t) { dangDo = t; const n = el('bdDo'); if (n) { n.textContent = ma === dangMa ? t : ''; n.hidden = !n.textContent } }

  // ---------- bảng bên phải
  const KHOA = {
    'can-cu': k => [['Đất đi tới được', so(k.dat_di_toi) + ' stud²'], ['Chuyến trung vị', `${so(k.chuyen_stud[1])} stud, ${so(k.chuyen_phut[1], 1)} phút`], ['Đất ít ai cần tới', so(k.dat_chet.phan_tram, 1) + '%'], ['Độ lộ trung vị', so(k.do_lo.ban_kinh[1]) + ' stud'], ['Điểm tới được', `${k.diem_toi_duoc}/${k.diem}`]],
    'ho-marlow': k => [['Đất đi tới được', so(k.dat_di_toi) + ' stud²'], ['Chuyến trung vị', `${so(k.chuyen_stud[1])} stud, ${so(k.chuyen_phut[1], 1)} phút`], ...k.cau.map(c => [`Chuyến qua ${c.ten.toLowerCase()}`, so(c.phan_tram) + '%']), ['Độ lộ trung vị', so(k.do_lo.ban_kinh[1]) + ' stud'], ['Tới chỗ nấp, trung vị', so(k.cho_nap.ngoi[0], 1) + ' stud'], ['Đất ít ai cần tới', so(k.dat_chet.phan_tram, 1) + '%'], ['Đồ đi cùng số lính', 'tương quan ' + so(k.do_nguy.tuong_quan_linh, 2)]],
  }
  const GIAI = {
    mat: 'Chọn một lớp để xem số đo phủ lên bản vẽ.',
    dong: () => B().P.vai === 'tran' ? `Mô phỏng ${so(B().ket.so.chuyen)} chuyến: từ điểm vào, ghé 3 khu, ra điểm rút. Giả định: người chơi ưu tiên khu nhiều đồ và ít phải vòng; chưa tính nhiệm vụ và sức mạnh địch. Không phải số từ người chơi thật.` : `Mô phỏng ${so(B().ket.so.chuyen)} chuyến: từ điểm vào, ghé 3 nơi bất kỳ, ra xe. Giả định: mọi nơi được ghé như nhau, trừ nơi phải đi vòng. Không phải số từ người chơi thật.`,
    lo: 'Vùng nhìn thấy từ mỗi điểm ở tầm mắt đứng, đổi ra bán kính hình tròn cùng diện tích. Tầm tối đa 300 stud.',
    rong: 'Khoảng cách giữa hai vật chặn gần nhất quanh mỗi điểm. Người cần 3,2 stud.',
    chet: () => `Đất cách mọi điểm từ ${B().P.cach_phan_tich.xa_diem} stud và gần như không chuyến mô phỏng nào đi qua. Trống có chủ ý thì giữ.`,
  }
  function bang() {
    const K = B(), nhom = new Map(), cuon = panel.scrollTop, mo = new Set([...panel.querySelectorAll('details[open]')].map(d => d.dataset.ten))
    for (const p of K.ket.phat_hien) { const k = p.muc + p.ten; if (!nhom.has(k)) nhom.set(k, []); nhom.get(k).push(p) }
    const dem = m => K.ket.phat_hien.filter(p => p.muc === m).length, t = K.so, g = GIAI[lop]
    const khoi = (ds, muc) => ds.map(d => `<details class="bd-nhom bd-${muc}" data-ten="${muc}${ch(d[0].ten)}"${mo.has(muc + d[0].ten) ? ' open' : ''}><summary>${ch(d[0].ten)}<span>${d.length > 1 ? d.length : ''}</span></summary>${d.map(p => `<button data-ph="${K.ket.phat_hien.indexOf(p)}"${p === chonPH ? ' class="on"' : ''}>${ch(p.chu)}${p.nguong ? `<small>Ngưỡng: ${ch(p.nguong)}</small>` : ''}</button>`).join('')}</details>`).join('')
    const cua = m => [...nhom].filter(([k]) => k.startsWith(m)).map(([, v]) => v)
    const lk = (ds, ten, f) => ds.length ? `<details class="bd-nhom bd-loi" data-ten="so${ten}"><summary>${ten}<span>${ds.length}</span></summary>${ds.slice(0, 200).map((q, i) => `<button data-so="${ten}|${i}">${f(q)}</button>`).join('')}</details>` : ''
    panel.innerHTML = `<div class="pad"><div class="row"><h2>${ma === 'can-cu' ? 'Sảnh game' : ch(K.P.ten)}</h2><span class="tag">${K.sua ? 'bản đang sửa' : 'bản đang chạy'}</span></div><div id="bdDo" hidden></div>${loiTep.length ? `<p class="bd-loitep">Tệp thay-doi.js có dòng sai nên chưa áp được. ${ch(loiTep.join(' '))}</p>` : ''}
      <div id="bdLop">${Object.entries(LOP).map(([k, l]) => `<button data-lop="${k}"${k === lop ? ' class="on"' : ''}>${l.ten}</button>`).join('')}</div><div id="bdThang" hidden></div><div id="bdThangSo" class="row" hidden></div><small>${ch(typeof g === 'function' ? g() : g)}</small></div>
      <div class="pad"><h2>Số chính</h2>${KHOA[ma](K.ket.so).map(([a, b], i) => { const c = K.sua ? KHOA[ma](K.goc.so)[i][1] : b; return `<div class="bd-so"><span>${a}</span><b>${b}${c !== b ? `<small>trước khi sửa ${c}</small>` : ''}</b></div>` }).join('')}</div>
      <div class="pad"><div class="row"><h2>Lỗi</h2><span class="tag">${dem('loi')}</span></div>${khoi(cua('loi'), 'loi') || '<p>Không có lỗi nào theo các ngưỡng đã chốt.</p>'}
      <div class="row"><h2>Cần xem</h2><span class="tag">${dem('xem')}</span></div>${khoi(cua('xem'), 'xem')}${dem('dat') ? `<h2>Đạt</h2>${khoi(cua('dat'), 'dat')}` : ''}</div>
      <div class="pad"><h2>So với Studio</h2>${K.sua ? '<p>Bản 2D đang sửa nên khác Studio. Hoàn tác về bản đang chạy để xem kết quả so.</p>' : `<p>${so(t.khop)}/${so(t.tong)} món khớp (sai số cho phép ${so(t.sai.xa, 2)} stud, ${so(t.sai.goc, 1)}°).</p>
      ${lk(t.lech, 'Lệch', q => `${ch(q.ten)}: dời ${so(q.xa, 2)} stud, xoay ${so(q.goc, 1)}°${q.chu ? `<small>${ch(q.chu)}</small>` : ''}`)}${lk(t.thieu, 'Thiếu trong Studio', q => ch(q.ten))}${lk(t.thua, 'Thừa trong Studio', q => ch(q.ten))}<small>${ch(K.docLuc)}</small>`}
      <button id="bdDoc">Mở tệp đọc Studio mới</button><input hidden type="file" id="bdTep" accept=".json"></div>`
    baoDo(dangDo)
    const th = el('bdThang'), ts = el('bdThangSo')
    if (lop !== 'mat') {
      const a = tamAnh(lop), L = LOP[lop], m = [0, 0.2, 0.4, 0.6, 0.8, 1].map(v => { const c = L.mau(v); return `rgb(${c.slice(0, 3).map(Math.round)})` }), n = L.thang(a.lon)
      th.hidden = ts.hidden = false; th.style.background = lop === 'chet' ? m[5] : `linear-gradient(90deg,${m})`; ts.innerHTML = `<span>${n[0]}</span><span>${n[1]}</span>`
    }
    panel.querySelectorAll('[data-lop]').forEach(b => { b.onclick = () => { lop = b.dataset.lop; bang(); veLai() } })
    panel.querySelectorAll('[data-ph]').forEach(b => { b.onclick = () => toi(K.ket.phat_hien[b.dataset.ph], b) })
    panel.querySelectorAll('[data-so]').forEach(b => { b.onclick = () => { const [n, i] = b.dataset.so.split('|'); toi(t[{ 'Lệch': 'lech', 'Thiếu trong Studio': 'thieu', 'Thừa trong Studio': 'thua' }[n]][i], b) } })
    el('bdDoc').onclick = () => el('bdTep').click()
    el('bdTep').onchange = async e => {
      try { const f = e.target.files[0], d = JSON.parse(await f.text()); K.so = SoStudio.so(ma === 'can-cu' ? P0 : GOC_TRAN, d); K.docLuc = 'Đọc từ tệp ' + f.name; bang() } catch (x) { toast('Không đọc được: ' + x.message) }
    }
    panel.scrollTop = cuon
  }
  const veLai = () => ma === 'can-cu' ? draw() : ve()
  function toi(p, nut) {
    chonPH = p
    panel.querySelectorAll('button.on[data-ph],button.on[data-so]').forEach(b => b.classList.remove('on')); nut.classList.add('on')
    if (ma === 'can-cu') Object.assign(view(), { x: p.x, y: p.z, z: Math.max(view().z, 3) })
    else { v.x = p.x; v.z = p.z; v.s = Math.max(v.s, 2.2) }
    veLai()
  }

  // ---------- thay đổi dùng chung: tệp thay-doi.js cạnh trang này. Ai sửa tệp thì mọi người mở trang đều thấy.
  const GOC_TRAN = KHO['ho-marlow'].P, TD = window.THAY_DOI
  function tuTep(m) { // kết quả áp tệp lên bản đang chạy; null là tệp chưa đổi gì ở place này
    const t = TD && TD[m]
    return t && t.sua && t.sua.length ? PhuongAn.apDung(m === 'can-cu' ? P0 : GOC_TRAN, { place: m, ban: t.ban, sua: t.sua }) : null
  }
  const loiTep = []
  const thu = m => { try { return tuTep(m) } catch (e) { loiTep.push(`${m === 'can-cu' ? 'Sảnh game' : 'Hồ Marlow'}: ${e.message}`); return null } }
  function monTuTep(kq) { // mặt bằng căn cứ sau khi áp tệp, giữ nguyên các nhóm của bàn
    const moi = initial(3).items
    if (!kq) return moi
    const con = new Set(kq.so), bo = new Set(P0.mon.filter((_, i) => !con.has(i)).map(m => m[6])), dich = new Map()
    kq.so.forEach((i, k) => { if (i >= 0 && kq.nhom.has(i)) dich.set(P0.mon[i][6], kq.P.mon[k]) })
    const di = (n, cha) => {
      const t = cha ? combine(n, cha) : n
      if (n.kids) { n.kids = n.kids.filter(o => !bo.has(o.id)); n.kids.forEach(o => di(o, t)); return }
      const d = dich.get(n.id)
      if (!d) return
      const q = cha ? rot([d[1] - cha.x, d[2] - cha.y], -cha.a) : [d[1], d[2]]
      n.x = q[0]; n.y = q[1]; n.a = norm(d[3] - (cha ? cha.a : 0))
    }
    const ra = moi.filter(n => !bo.has(n.id)); ra.forEach(n => di(n, null))
    kq.P.mon.forEach((m, k) => { if (kq.so[k] < 0) ra.push(node(m[0], m[1], m[2], m[3])) })
    return ra.filter(n => !n.kids || n.kids.length)
  }
  const ghiNho = (k, v) => { try { if (v === undefined) return localStorage.getItem(k); localStorage.setItem(k, v) } catch { return null } }
  const kqCC = thu('can-cu'), dauTep = PhuongAn.dau({ mon: kqCC ? TD['can-cu'].sua : [] })
  // tệp đổi từ lần mở trước thì lấy theo tệp; phần kéo tay chưa lưu vẫn lấy lại được bằng Hoàn tác
  if ((ghiNho('ban-2d.tep') || PhuongAn.dau({ mon: [] })) !== dauTep) { const moi = Object.assign(initial(3), { items: monTuTep(kqCC), view: plans[3].view }); change(() => { plans[3] = moi; selected.clear() }) }
  ghiNho('ban-2d.tep', dauTep)
  const kqTran = thu('ho-marlow')
  let canDoTran = !!kqTran
  if (kqTran) { KHO['ho-marlow'].P = kqTran.P; KHO['ho-marlow'].sua = true }

  const gan = (a, b) => a[0] === b[0] && Math.hypot(a[1] - b[1], a[2] - b[2]) < 0.02 && Math.abs(((a[3] - b[3]) % 360 + 540) % 360 - 180) < 0.05
  function giong(A, B) { // hai bản có cùng món ở cùng chỗ không, không kể thứ tự
    if (A.length !== B.length) return false
    const co = new Map(B.map((m, i) => [m[6] || 'm' + i, m])), la = []
    for (const a of A) { const b = a[6] && co.get(a[6]); if (b && gan(a, b)) co.delete(a[6]); else la.push(a) }
    return la.every(a => { for (const [k, b] of co) if (gan(a, b)) return co.delete(k); return false })
  }
  const maP0 = PhuongAn.dau(P0), sauDong = sua => sua.length ? PhuongAn.apDung(P0, { place: 'can-cu', ban: maP0, sua }).P.mon : P0.mon
  let dongTep = kqCC ? TD['can-cu'].sua : [], banTep = sauDong(dongTep)
  function khac(nen) { // những dòng cần thêm để từ danh sách nen thành bàn đang mở
    const co = new Map(banDangSua(plans[3]).mon.map(m => [m[6], m])), tu = new Map(nen.filter(m => m[6]).map(m => [m[6], m])), la = nen.filter(m => !m[6]), ra = [], xoa = []
    P0.mon.forEach((m, i) => {
      const q = co.get(m[6]), t = tu.get(m[6]); co.delete(m[6])
      if (!q) { if (t) xoa.push(i) } else if (!t || !gan(q, t)) ra.push({ mon: i, x: +q[1].toFixed(3), z: +q[2].toFixed(3), goc: PhuongAn.goc360(q[3]) })
    })
    if (xoa.length) ra.push({ xoa })
    for (const q of co.values()) { const k = la.findIndex(m => gan(m, q)); if (k >= 0) la.splice(k, 1); else ra.push({ them: [q[0], +q[1].toFixed(3), +q[2].toFixed(3), PhuongAn.goc360(q[3])] }) }
    return ra
  }
  function dongMoi() { // giữ dòng đã có trong tệp, thêm dòng cho phần vừa kéo; không thêm được (ví dụ món do tệp thêm bị dời) thì viết lại cả danh sách
    const gon = [...dongTep, ...khac(banTep)]
    try { if (giong(sauDong(gon), banDangSua(plans[3]).mon)) return gon } catch { /* viết lại cả danh sách */ }
    return khac(P0.mon)
  }
  const nutLuu = $sp('<button id="bdLuu" hidden title="Ghi các món vừa kéo vào thay-doi.js để ai mở bàn cũng thấy">Lưu vào tệp</button>', el('toolbar'))
  soatLuu = () => { nutLuu.hidden = giong(banTep, banDangSua(plans[3]).mon) }
  soatLuu()
  nutLuu.onclick = async () => {
    try {
      const [h] = await showOpenFilePicker({ types: [{ description: 'thay-doi.js cạnh bàn 2D', accept: { 'text/javascript': ['.js'] } }] })
      const chu = await (await h.getFile()).text(), t = PhuongAn.docTep(chu)['can-cu']
      if (JSON.stringify(t ? t.sua : []) !== JSON.stringify(dongTep)) throw Error('tệp vừa có người khác sửa, tải lại trang rồi kéo lại')
      const sua = dongMoi(), w = await h.createWritable()
      await w.write(PhuongAn.ghiTep(chu, 'can-cu', maP0, sua)); await w.close()
      dongTep = sua; banTep = sauDong(sua); ghiNho('ban-2d.tep', PhuongAn.dau({ mon: sua })); soatLuu(); toast('Đã lưu. Ai mở lại bàn cũng thấy.')
    } catch (e) { if (e.name !== 'AbortError') toast('Chưa lưu được: ' + e.message) }
  }

  // ---------- map trận: bản vẽ chỉ xem
  const cv = el('bdMap'), g = cv.getContext('2d'), v = { x: 0, z: 0, s: 0 }
  let W2 = 1, H2 = 1, dpr = 1, ten = true, cay = true, cong = 'xem', doan = [], tro = null, chonMon = -1, hinh = null
  const man = p => [(p[0] - v.x) * v.s + W2 / 2, (p[1] - v.z) * v.s + H2 / 2], map2 = (x, y) => [(x - W2 / 2) / v.s + v.x, (y - H2 / 2) / v.s + v.z]
  const MAU = { cay: '#3f7a58', da: '#64788a', nha: '#c98f57', do: '#e0b25c' }
  function dung(P) { // dựng nét một lần theo tọa độ map, mỗi nhóm một Path2D
    const h = { nhom: {}, goc: [] }
    const vong = (p, r) => { for (let i = 0; i < r.length; i += 2) i ? p.lineTo(r[i], r[i + 1]) : p.moveTo(r[0], r[1]); p.closePath() }
    for (const k of Object.keys(MAU)) h.nhom[k] = new Path2D()
    for (const m of P.mon) {
      const t = P.mau[m[0]], k = t.khung, c = DoBoCuc.dat([k[0], k[1], k[2], k[1], k[2], k[3], k[0], k[3]], m)
      h.goc.push(c)
      if (t.nhom === 'cay') { const r = Math.min(k[2] - k[0], k[3] - k[1]) * 0.4; h.nhom.cay.moveTo(m[1] + r, m[2]); h.nhom.cay.arc(m[1], m[2], r, 0, 7) } else vong(h.nhom[t.nhom], c)
    }
    h.doi = new Path2D(); for (const r of P.doi_vung) vong(h.doi, r.flat())
    h.nuoc = new Path2D(); for (const r of P.nuoc) vong(h.nuoc, r.flat())
    h.khu = new Path2D(); for (const c of P.cum) for (const r of c.vung || []) vong(h.khu, r)
    const l = KHO['ho-marlow'].ket.lop.rong, c = document.createElement('canvas'); c.width = l.w; c.height = l.h
    const a = c.getContext('2d'), im = a.createImageData(l.w, l.h); for (let i = 0; i < l.d.length; i++) if (l.d[i] === l.d[i]) im.data.set([38, 62, 76, 255], i * 4); a.putImageData(im, 0, 0); h.dat = { c, l }
    return h
  }
  function nhan(t, x, y, nen, mau = '#ffe3ab') { g.font = '600 11.5px "Segoe UI",Arial,sans-serif'; const w = g.measureText(t).width + 12; g.fillStyle = nen; g.beginPath(); g.roundRect(x - w / 2, y - 10, w, 20, 5); g.fill(); g.fillStyle = mau; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(t, x, y + 0.5) }
  function ve() {
    if (ma === 'can-cu') return
    const P = B().P
    if (!hinh) hinh = dung(P)
    g.setTransform(dpr, 0, 0, dpr, 0, 0); g.fillStyle = '#122130'; g.fillRect(0, 0, W2, H2)
    const the = () => g.setTransform(dpr * v.s, 0, 0, dpr * v.s, dpr * (W2 / 2 - v.x * v.s), dpr * (H2 / 2 - v.z * v.s))
    the(); g.fillStyle = '#15283a'; g.fill(hinh.doi, 'evenodd')
    const { c, l } = hinh.dat; g.imageSmoothingEnabled = true; g.drawImage(c, P.khung[0], P.khung[1], l.w * l.o, l.h * l.o)
    g.fillStyle = '#1b5579'; g.fill(hinh.nuoc, 'evenodd'); g.fillStyle = '#ffffff08'; g.fill(hinh.khu)
    g.lineJoin = g.lineCap = 'round'
    for (const d of P.duong) { g.beginPath(); d.diem.forEach((q, i) => i ? g.lineTo(...q) : g.moveTo(...q)); g.lineWidth = d.rong; g.strokeStyle = '#a07a4a70'; g.stroke() }
    for (const q of P.cau) { g.fillStyle = '#9a7c55'; g.fillRect(q.x - q.dai / 2, q.z - q.rong / 2, q.dai, q.rong) }
    const mo = lop === 'mat' ? 1 : 0.5
    for (const k of ['cay', 'da', 'nha', 'do']) { if (!cay && (k === 'cay' || k === 'da')) continue; g.globalAlpha = mo * (k === 'cay' ? 0.75 : 1); g.fillStyle = MAU[k]; g.fill(hinh.nhom[k]); if (v.s > 3) { g.strokeStyle = '#0a1520'; g.lineWidth = 1 / v.s; g.stroke(hinh.nhom[k]) } }
    g.globalAlpha = 1
    g.setTransform(dpr, 0, 0, dpr, 0, 0); veLop(g, man, v.s)
    if (chonMon >= 0) { const c = hinh.goc[chonMon]; g.beginPath(); for (let i = 0; i < 8; i += 2) { const q = man([c[i], c[i + 1]]); i ? g.lineTo(...q) : g.moveTo(...q) } g.closePath(); g.strokeStyle = '#fff'; g.lineWidth = 2; g.stroke() }
    if (ten) {
      for (const d of P.diem) { const [x, y] = man([d.x, d.z]); if (d.loai === 'khu') nhan(d.ten, x, y, '#0a1520e0'); else if (v.s > 0.75 && (d.loai === 'trai' || d.loai === 'hang')) nhan(d.ten, x, y, '#4a2127e0', '#ffc9bd') }
      for (const d of P.diem) if (d.loai === 'vao' || d.loai === 'rut') nhan(d.ma, ...man([d.x, d.z]), d.loai === 'vao' ? '#1f8a5b' : '#2f6fd0', '#fff')
    }
    if (doan.length) {
      const a = doan[0], b = doan[1] || tro || a, p = man(a), q = man(b), d = Math.hypot(b[0] - a[0], b[1] - a[1])
      g.strokeStyle = '#fff'; g.lineWidth = 2; g.beginPath(); g.moveTo(...p); g.lineTo(...q); g.stroke(); for (const t of [p, q]) { g.beginPath(); g.arc(...t, 4, 0, 7); g.fillStyle = '#6fdfcd'; g.fill() }
      nhan(so(d, 2) + ' stud', (p[0] + q[0]) / 2, (p[1] + q[1]) / 2 - 16, '#0a1520', '#fff')
    }
    const bu = [5, 10, 20, 50, 100, 200, 500].find(u => u * v.s > 60) || 500
    g.fillStyle = '#eef6ff'; g.fillRect(W2 - 24 - bu * v.s, H2 - 22, bu * v.s, 3); g.font = '11px "Segoe UI",Arial'; g.textAlign = 'right'; g.textBaseline = 'alphabetic'; g.fillText(bu + ' stud', W2 - 24, H2 - 28)
    el('bdTyLe').textContent = so(v.s, 2) + ' px/stud'
  }
  function vua() { const k = B().P.khung; v.x = (k[0] + k[2]) / 2; v.z = (k[1] + k[3]) / 2; v.s = Math.min(W2 / (k[2] - k[0]), H2 / (k[3] - k[1])) * 0.98; ve() }
  function co() { const b = el('bdSurface').getBoundingClientRect(); if (!b.width) return; dpr = Math.min(devicePixelRatio, 2); W2 = b.width; H2 = b.height; cv.width = W2 * dpr; cv.height = H2 * dpr; v.s ? ve() : vua() }
  const cho2 = e => { const b = cv.getBoundingClientRect(); return [e.clientX - b.left, e.clientY - b.top] }
  const trongV = (c, x, z) => { let t = false; for (let i = 0, j = 6; i < 8; j = i, i += 2) if (c[i + 1] > z !== c[j + 1] > z && x < (c[j] - c[i]) * (z - c[i + 1]) / (c[j + 1] - c[i + 1]) + c[i]) t = !t; return t }
  function bat(p) { // bắt vào góc món gần nhất trong 9 điểm ảnh
    let tot = 9 / v.s, r = p
    for (const c of hinh.goc) for (let i = 0; i < 8; i += 2) { const d = Math.hypot(c[i] - p[0], c[i + 1] - p[1]); if (d < tot) { tot = d; r = [c[i], c[i + 1]] } }
    return r
  }
  let keo = null
  cv.onpointerdown = e => { cv.setPointerCapture(e.pointerId); keo = { p: cho2(e), x: v.x, z: v.z, di: false } }
  cv.onpointermove = e => {
    const p = cho2(e), q = map2(...p); el('bdXY').textContent = `X ${so(q[0], 1)} · Z ${so(q[1], 1)}`
    if (keo) { const dx = p[0] - keo.p[0], dy = p[1] - keo.p[1]; if (keo.di || Math.hypot(dx, dy) > 4) { keo.di = true; v.x = keo.x - dx / v.s; v.z = keo.z - dy / v.s; ve() } } else if (cong === 'do' && doan.length === 1) { tro = bat(q); ve() }
  }
  cv.onpointercancel = () => { keo = null }
  cv.onpointerup = e => {
    const k = keo; keo = null
    if (!k || k.di) return
    const q = map2(...cho2(e)), P = B().P, t = el('bdInfo')
    if (cong === 'do') { if (doan.length !== 1) doan = []; doan.push(bat(q)); tro = null; return ve() }
    let tot = -1, be = Infinity
    hinh.goc.forEach((c, i) => { const m = P.mau[P.mon[i][0]], s = (m.khung[2] - m.khung[0]) * (m.khung[3] - m.khung[1]); if (!cay && (m.nhom === 'cay' || m.nhom === 'da')) return; if (s < be && trongV(c, q[0], q[1])) { be = s; tot = i } })
    chonMon = tot; t.hidden = tot < 0
    if (tot >= 0) { const m = P.mon[tot], a = P.mau[m[0]]; t.innerHTML = `<strong>${ch(m[0])}</strong>${ch((P.cum[m[5]] || {}).ten || '')}<br>X ${so(m[1], 2)} · Z ${so(m[2], 2)} · góc ${so(m[3], 1)}°<br>${so(a.khung[2] - a.khung[0], 2)} × ${so((a.khung[3] - a.khung[1]) * (m[6] || 1), 2)} stud, cao ${so(a.cao, 2)}<br>${(a.chan || []).length ? 'Chặn người' : 'Không chặn người'}` }
    ve()
  }
  cv.addEventListener('wheel', e => { e.preventDefault(); const p = cho2(e), a = map2(...p); v.s = Math.max(0.15, Math.min(60, v.s * Math.exp(-e.deltaY * 0.0012))); const b = map2(...p); v.x += a[0] - b[0]; v.z += a[1] - b[1]; ve() }, { passive: false })
  const cheDo = k => { cong = k; doan = []; tro = null; el('bdXem').classList.toggle('on', k === 'xem'); el('bdRule').classList.toggle('on', k === 'do'); cv.classList.toggle('do', k === 'do'); ve() }
  el('bdXem').onclick = () => cheDo('xem'); el('bdRule').onclick = () => cheDo('do'); el('bdFit').onclick = vua
  el('bdTen').onclick = () => { ten = !ten; el('bdTen').classList.toggle('on', ten); ve() }
  el('bdCay').onclick = () => { cay = !cay; el('bdCay').classList.toggle('on', cay); ve() }
  new ResizeObserver(co).observe(el('bdSurface'))
  // đang xem map trận thì phím tắt của bàn căn cứ không được chạy
  window.addEventListener('keydown', e => { if (ma !== 'can-cu') { e.stopImmediatePropagation(); if (e.key === 'Escape') cheDo('xem') } }, true)

  // ---------- đổi place
  function doi(m) {
    ma = m; chonPH = null; lop = lop || 'mat'
    document.body.classList.toggle('bd-tran', ma !== 'can-cu'); document.body.classList.toggle('bd-pt', ma === 'can-cu' && pt)
    document.querySelectorAll('#bdPlace button').forEach(b => b.classList.toggle('on', b.dataset.ma === ma))
    document.querySelector('.brand strong').textContent = ma === 'can-cu' ? 'SẢNH GAME' : 'HỒ MARLOW'
    document.querySelector('.brand small').textContent = ma === 'can-cu' ? 'CĂN CỨ CỬA HẦM' : 'BẢN 2D, CHỈ XEM'
    ;(ma === 'can-cu' ? document.querySelector('main') : main2).appendChild(panel)
    bang()
    if (ma === 'can-cu') { resize(); hen() } else { co(); if (canDoTran) { canDoTran = false; doP('ho-marlow', kqTran.P) } }
    try { localStorage.setItem('ban-2d.place', ma) } catch { /* trình duyệt chặn lưu thì thôi */ }
  }
  document.querySelectorAll('#bdPlace button').forEach(b => { b.onclick = () => doi(b.dataset.ma) })
  nutPT.onclick = () => { pt = !pt; nutPT.classList.toggle('on', pt); doi('can-cu') }
  window.banBoCuc = { KHO, get dangDo() { return dangDo } } // cho bài thử tự động
  document.title = 'Bàn quy hoạch 2D'
  let truoc = 'can-cu'
  try { truoc = localStorage.getItem('ban-2d.place') || truoc } catch { /* như trên */ }
  if (location.hash === '#ho-marlow') truoc = 'ho-marlow'
  doi(KHO[truoc] ? truoc : 'can-cu')
})()
