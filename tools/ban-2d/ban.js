// Ghép vào bàn quy hoạch (chạy sau app của bàn): chọn place, lớp phân tích, danh sách vấn đề, so với Studio.
;(() => {
  'use strict'
  const el = id => document.getElementById(id), doc = id => JSON.parse(el(id).textContent)
  const so = (v, n = 0) => Number(v).toLocaleString('vi-VN', { maximumFractionDigits: n }), ch = s => String(s).replace(/[&<>"]/g, k => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[k]))
  const giai = t => { const b = atob(t), a = new Uint8Array(b.length); for (let i = 0; i < a.length; i++) a[i] = b.charCodeAt(i); return new Float32Array(fflate.gunzipSync(a).buffer) }
  // Bàn có một Sảnh game và nhiều map trận. Mỗi lần mở chỉ nạp một map trận; bấm sang map trận khác thì trang tự tải lại.
  const TRAN_DS = [['ho-marlow', 'Hồ Marlow'], ['ho-marlow-3', 'Hồ Marlow 3']].filter(q => el('bd-' + q[0])), laTran = m => TRAN_DS.some(q => q[0] === m)
  let TRAN = TRAN_DS[0][0]
  try { const n = localStorage.getItem('ban-2d.tran'); if (laTran(n)) TRAN = n } catch { /* trình duyệt chặn lưu thì thôi */ }
  if (laTran(location.hash.slice(1))) TRAN = location.hash.slice(1)
  try { localStorage.setItem('ban-2d.tran', TRAN) } catch { /* như trên */ }
  const KHO = {}
  for (const ma of ['can-cu', TRAN]) {
    const g = doc('bd-' + ma), k = g.do
    for (const l of Object.values(k.lop)) { const d = giai(l.d); l.d = d }
    KHO[ma] = { P: g.P, ket: k, goc: k, so: g.so, docLuc: g.docLuc, sua: false }
  }
  const $sp = (html, cha, truoc) => { const t = document.createElement('template'); t.innerHTML = html.trim(); const n = t.content.firstElementChild; cha.insertBefore(n, truoc || null); return n }

  // ---------- khung trang
  const dau = document.querySelector('header')
  $sp('<div id="bdPlace" role="group" aria-label="Chọn place"><button data-ma="can-cu">Sảnh game</button>' + TRAN_DS.map(q => `<button data-ma="${q[0]}">${q[1]}</button>`).join('') + '</div>', dau, dau.querySelector('nav'))
  const nutPT = $sp('<button id="bdPT" title="Đo bố cục: lối đi, dòng người, độ lộ, so với Studio">Phân tích</button>', el('toolbar'))
  const panel = $sp('<aside id="bdPanel"></aside>', document.querySelector('main'))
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

  // ---------- map trận dùng chung bàn với căn cứ, là mặt bằng số 2
  const GOC_TRAN = KHO[TRAN].P, TAB = { 'can-cu': 3, [TRAN]: 2 }
  const T = BanTran({ G: GOC_TRAN, MAU: doc('bd-mau'), anh: el('bd-mau-anh').textContent, so, ch, khoa: TRAN === 'ho-marlow' ? 'ban-2d.hm' : 'ban-2d.' + TRAN })
  T.lop = (g, man, tyle) => { if (pt) veLop(g, man, tyle) }

  // ---------- vẽ đè lên bàn cũ, đo lại khi bố cục đổi
  const ve0 = window.draw, moi0 = window.refresh
  let soatLuu = () => {} // gán thật ở phần tệp dùng chung
  window.draw = function () { T.mo = pt && lop !== 'mat' ? 0.5 : 1; ve0(); if (pt && tab === 3) veLop(ctx, p => screen(p), view().z) }
  window.refresh = function (d) { moi0(d); if (d !== false) { hen(); soatLuu() } }
  const P0 = KHO['can-cu'].P
  for (const i of [0, 1]) plans[i] = initial(0) // bàn gốc còn ba mặt bằng thử, ở đây bỏ hẳn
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
  const dauNay = { 'can-cu': dauGoc, [TRAN]: '[]' }
  let cho = 0, tho = null
  function hen() { clearTimeout(cho); if (pt) cho = setTimeout(doLai, 900) }
  function doLai() {
    const m = ma, K = KHO[m], P = m === 'can-cu' ? banDangSua(plans[3]) : null, sua = P ? null : T.suaNay(), d = P ? dau0(P) : JSON.stringify(sua)
    if (d === dauNay[m]) return
    if (d === (P ? dauGoc : '[]')) { if (tho && dangMa === m) { tho.terminate(); tho = null } dauNay[m] = d; K.P = P ? P0 : GOC_TRAN; K.ket = K.goc; K.sua = false; chonPH = null; baoDo(''); bang(); draw(); return }
    try { doP(m, P || T.ap(sua).P); dauNay[m] = d } catch (e) { baoDo('Không đo được: ' + e.message) }
  }
  function doP(m, P) {
    if (tho) { tho.terminate(); tho = null; if (dangMa !== m) dauNay[dangMa] = null } // đang đo dở place kia thì lần mở sau đo lại
    const K = KHO[m]
    dangMa = m
    baoDo('Đang đo lại')
    tho = new Worker(URL.createObjectURL(new Blob([el('bd-do').textContent, ';onmessage=e=>{const k=DoBoCuc.doTatCa(e.data,(b,t)=>postMessage({b,t}));postMessage({k})}'], { type: 'text/javascript' })))
    tho.onmessage = e => {
      if (e.data.b) return baoDo('Đang đo lại: ' + e.data.b.toLowerCase())
      tho.terminate(); tho = null; K.P = P; K.ket = e.data.k; K.sua = true; baoDo(''); if (ma === m) { chonPH = null; bang(); draw() }
    }
    tho.onerror = e => { tho.terminate(); tho = null; baoDo('Không đo được: ' + e.message.replace(/^Uncaught Error: /, '')) }
    tho.postMessage(P)
  }
  let dangDo = '', dangMa = 'can-cu'
  function baoDo(t) { dangDo = t; const n = el('bdDo'); if (n) { n.textContent = ma === dangMa ? t : ''; n.hidden = !n.textContent } }

  // ---------- bảng bên phải
  const KHOA = {
    'can-cu': k => [['Đất đi tới được', so(k.dat_di_toi) + ' stud²'], ['Chuyến trung vị', `${so(k.chuyen_stud[1])} stud, ${so(k.chuyen_phut[1], 1)} phút`], ['Đất ít ai cần tới', so(k.dat_chet.phan_tram, 1) + '%'], ['Độ lộ trung vị', so(k.do_lo.ban_kinh[1]) + ' stud'], ['Điểm tới được', `${k.diem_toi_duoc}/${k.diem}`]],
    tran: k => [['Đất đi tới được', so(k.dat_di_toi) + ' stud²'], ['Chuyến trung vị', `${so(k.chuyen_stud[1])} stud, ${so(k.chuyen_phut[1], 1)} phút`], ...k.cau.map(c => [`Chuyến qua ${c.ten.toLowerCase()}`, so(c.phan_tram) + '%']), ['Độ lộ trung vị', so(k.do_lo.ban_kinh[1]) + ' stud'], ['Tới chỗ nấp, trung vị', so(k.cho_nap.ngoi[0], 1) + ' stud'], ['Đất ít ai cần tới', so(k.dat_chet.phan_tram, 1) + '%'], ['Đồ đi cùng số lính', 'tương quan ' + so(k.do_nguy.tuong_quan_linh, 2)]],
  }
  const GIAI = {
    mat: 'Chọn một lớp để xem số đo phủ lên bản vẽ.',
    dong: () => B().P.vai === 'tran' ? `Mô phỏng ${so(B().ket.so.chuyen)} chuyến: từ điểm vào, ghé 3 khu, ra điểm rút. Giả định: người chơi ưu tiên khu nhiều đồ và ít phải vòng; chưa tính nhiệm vụ và sức mạnh địch. Không phải số từ người chơi thật.` : `Mô phỏng ${so(B().ket.so.chuyen)} chuyến: từ điểm vào, ghé 3 nơi bất kỳ, ra xe. Giả định: mọi nơi được ghé như nhau, trừ nơi phải đi vòng. Không phải số từ người chơi thật.`,
    lo: 'Vùng nhìn thấy từ mỗi điểm ở tầm mắt đứng, đổi ra bán kính hình tròn cùng diện tích. Tầm tối đa 300 stud.',
    rong: 'Khoảng cách giữa hai vật chặn gần nhất quanh mỗi điểm. Người cần 3,2 stud.',
    chet: () => `Đất cách mọi điểm từ ${B().P.cach_phan_tich.xa_diem} stud và gần như không chuyến mô phỏng nào đi qua. Trống có chủ ý thì giữ.`,
  }
  const khoaSo = k => KHOA[ma === 'can-cu' ? ma : 'tran'](k)
  function bang() {
    const K = B(), nhom = new Map(), cuon = panel.scrollTop, mo = new Set([...panel.querySelectorAll('details[open]')].map(d => d.dataset.ten))
    for (const p of K.ket.phat_hien) { const k = p.muc + p.ten; if (!nhom.has(k)) nhom.set(k, []); nhom.get(k).push(p) }
    const dem = m => K.ket.phat_hien.filter(p => p.muc === m).length, t = K.so, g = GIAI[lop]
    const khoi = (ds, muc) => ds.map(d => `<details class="bd-nhom bd-${muc}" data-ten="${muc}${ch(d[0].ten)}"${mo.has(muc + d[0].ten) ? ' open' : ''}><summary>${ch(d[0].ten)}<span>${d.length > 1 ? d.length : ''}</span></summary>${d.map(p => `<button data-ph="${K.ket.phat_hien.indexOf(p)}"${p === chonPH ? ' class="on"' : ''}>${ch(p.chu)}${p.nguong ? `<small>Ngưỡng: ${ch(p.nguong)}</small>` : ''}</button>`).join('')}</details>`).join('')
    const cua = m => [...nhom].filter(([k]) => k.startsWith(m)).map(([, v]) => v)
    const lk = (ds, ten, f) => ds.length ? `<details class="bd-nhom bd-loi" data-ten="so${ten}"><summary>${ten}<span>${ds.length}</span></summary>${ds.slice(0, 200).map((q, i) => `<button data-so="${ten}|${i}">${f(q)}</button>`).join('')}</details>` : ''
    panel.innerHTML = `<div class="pad"><div class="row"><h2>${ma === 'can-cu' ? 'Sảnh game' : ch(K.P.ten)}</h2><span class="tag">${K.sua ? 'bản đang sửa' : t.chua ? 'bản thiết kế' : 'bản đang chạy'}</span></div><div id="bdDo" hidden></div>${loiTep.length ? `<p class="bd-loitep">Tệp thay-doi.js có dòng sai nên chưa áp được. ${ch(loiTep.join(' '))}</p>` : ''}
      <div id="bdLop">${Object.entries(LOP).map(([k, l]) => `<button data-lop="${k}"${k === lop ? ' class="on"' : ''}>${l.ten}</button>`).join('')}</div><div id="bdThang" hidden></div><div id="bdThangSo" class="row" hidden></div><small>${ch(typeof g === 'function' ? g() : g)}</small></div>
      <div class="pad"><h2>Số chính</h2>${khoaSo(K.ket.so).map(([a, b], i) => { const c = K.sua ? khoaSo(K.goc.so)[i][1] : b; return `<div class="bd-so"><span>${a}</span><b>${b}${c !== b ? `<small>trước khi sửa ${c}</small>` : ''}</b></div>` }).join('')}</div>
      <div class="pad"><div class="row"><h2>Lỗi</h2><span class="tag">${dem('loi')}</span></div>${khoi(cua('loi'), 'loi') || '<p>Không có lỗi nào theo các ngưỡng đã chốt.</p>'}
      <div class="row"><h2>Cần xem</h2><span class="tag">${dem('xem')}</span></div>${khoi(cua('xem'), 'xem')}${dem('dat') ? `<h2>Đạt</h2>${khoi(cua('dat'), 'dat')}` : ''}</div>
      <div class="pad"><h2>So với Studio</h2>${t.chua ? `<p>${ch(t.chua)}</p>` : K.sua ? '<p>Bản 2D đang sửa nên khác Studio. Hoàn tác về bản đang chạy để xem kết quả so.</p>' : `<p>${so(t.khop)}/${so(t.tong)} món khớp (sai số cho phép ${so(t.sai.xa, 2)} stud, ${so(t.sai.goc, 1)}°).</p>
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
  const veLai = () => draw()
  function toi(p, nut) {
    chonPH = p
    panel.querySelectorAll('button.on[data-ph],button.on[data-so]').forEach(b => b.classList.remove('on')); nut.classList.add('on')
    Object.assign(view(), { x: p.x, y: p.z, z: Math.max(view().z, 3) })
    veLai()
  }

  // ---------- thay đổi dùng chung: tệp thay-doi.js cạnh trang này. Ai sửa tệp thì mọi người mở trang đều thấy.
  const TD = window.THAY_DOI
  function tuTep(m) { // kết quả áp tệp lên bản đang chạy; null là tệp chưa đổi gì ở place này
    const t = TD && TD[m]
    return t && t.sua && t.sua.length ? PhuongAn.apDung(m === 'can-cu' ? P0 : GOC_TRAN, { place: m, ban: t.ban, sua: t.sua }) : null
  }
  const loiTep = []
  const thu = m => { try { return tuTep(m) } catch (e) { loiTep.push(`${m === 'can-cu' ? 'Sảnh game' : GOC_TRAN.ten}: ${e.message}`); return null } }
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
  const dongTran = thu(TRAN) ? TD[TRAN].sua : [], nhoTran = T.nho(), cungTep = nhoTran && nhoTran.tep === PhuongAn.dau({ mon: dongTran })
  T.datTep(dongTran)
  { // phần đang sửa dở trên máy này còn hợp với tệp thì mở tiếp; tệp đã khác thì theo tệp, bản dở lấy lại bằng Hoàn tác
    let dang = null
    try { if (nhoTran && nhoTran.sua.length) dang = T.tuSua(nhoTran.sua) } catch { /* bản dở hỏng thì bỏ */ }
    plans[2] = dang && cungTep || cungTep && !nhoTran.sua.length ? dang || T.moi() : T.tuSua(dongTran)
    if (dang && !cungTep) hist[2] = [dang]
    if (nhoTran && nhoTran.view) plans[2].view = nhoTran.view
  }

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
  soatLuu = () => { nutLuu.hidden = tab === 2 ? T.daLuu() : giong(banTep, banDangSua(plans[3]).mon) }
  soatLuu()
  nutLuu.onclick = async () => {
    try {
      const [h] = await showOpenFilePicker({ types: [{ description: 'thay-doi.js cạnh bàn 2D', accept: { 'text/javascript': ['.js'] } }] })
      const tran = tab === 2, m = tran ? TRAN : 'can-cu', cu = tran ? T.dongTep : dongTep
      const chu = await (await h.getFile()).text(), t = PhuongAn.docTep(chu)[m]
      if (JSON.stringify(t ? t.sua : []) !== JSON.stringify(cu)) throw Error('tệp vừa có người khác sửa, tải lại trang rồi sửa lại')
      const sua = tran ? T.dongMoi() : dongMoi(), w = await h.createWritable()
      await w.write(PhuongAn.ghiTep(chu, m, tran ? T.BAN : maP0, sua)); await w.close()
      if (tran) { T.datTep(sua); save() } else { dongTep = sua; banTep = sauDong(sua); ghiNho('ban-2d.tep', PhuongAn.dau({ mon: sua })) }
      soatLuu(); toast('Đã lưu. Ai mở lại bàn cũng thấy.')
    } catch (e) { if (e.name !== 'AbortError') toast('Chưa lưu được: ' + e.message) }
  }

  // ---------- đổi place
  function doi(m) {
    if (laTran(m) && m !== TRAN) { // map trận khác: lưu chỗ đang mở rồi tải lại trang với map đó
      try { save(); localStorage.setItem('ban-2d.place', m); localStorage.setItem('ban-2d.tran', m) } catch { /* trình duyệt chặn lưu thì thôi */ }
      location.hash = '#' + m; location.reload(); return
    }
    if (tab !== TAB[m]) { if (tool !== 'pick') mode('pick'); selected.clear(); tab = TAB[m]; T.thuVien(tab) }
    ma = m; chonPH = null; lop = lop || 'mat'
    document.body.classList.toggle('bd-tran', ma !== 'can-cu'); document.body.classList.toggle('bd-pt', pt)
    document.querySelectorAll('#bdPlace button').forEach(b => b.classList.toggle('on', b.dataset.ma === ma))
    document.querySelector('.brand strong').textContent = ma === 'can-cu' ? 'SẢNH GAME' : GOC_TRAN.ten.toLocaleUpperCase('vi')
    document.querySelector('.brand small').textContent = ma === 'can-cu' ? 'CĂN CỨ CỬA HẦM' : 'MAP TRẬN'
    bang(); resize(); refresh(); resize()
    try { localStorage.setItem('ban-2d.place', ma); history.replaceState(null, '', '#' + ma) } catch { /* trình duyệt chặn lưu thì thôi */ }
  }
  document.querySelectorAll('#bdPlace button').forEach(b => { b.onclick = () => doi(b.dataset.ma) })
  nutPT.onclick = () => { pt = !pt; nutPT.classList.toggle('on', pt); doi(ma) }
  window.banBoCuc = { KHO, T, get dangDo() { return dangDo } } // cho bài thử tự động
  document.title = 'Bàn quy hoạch 2D'
  let truoc = 'can-cu'
  try { truoc = localStorage.getItem('ban-2d.place') || truoc } catch { /* như trên */ }
  if (location.hash === '#can-cu') truoc = 'can-cu'
  if (laTran(truoc) || laTran(location.hash.slice(1))) truoc = TRAN
  doi(KHO[truoc] ? truoc : 'can-cu')
})()
