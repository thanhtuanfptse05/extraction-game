// Map trận trên bàn quy hoạch: mọi món là một khối chọn, kéo, xoay, thêm, bớt được như ở Sảnh game, vẽ bằng hình thật nhìn từ trên.
// Dùng chung công cụ, hoàn tác, thư viện và khung thông tin của bàn gốc (mặt bằng số 2 của bàn là map trận).
window.BanTran = ({ G, MAU, anh, so, ch, khoa = 'ban-2d.hm' }) => { // khoa: tên chỗ lưu bản đang sửa dở của map này trên máy
  const el = id => document.getElementById(id), LA = k => k.slice(3).split('*')[0], co = k => +(k.split('*')[1] || 1), TAB = 2
  const LA_DAT = ['keo', 'duong', 'them_duong', 'xoa_duong', 'them_nuoc', 'xoa_nuoc', 'them_doi', 'xoa_doi'], laDat = s => LA_DAT.some(k => s[k] !== undefined)
  const MAI = /^(roof_|saw_roof|truss)/, NEN = /^(f?floor|rail_bed|rail_track|crop|field_rows|dash|rug|bridge$|dock_deck|step)/
  const MAU_LOP = { linh: '#ff6a5c', quai: '#b184ff', vao: '#2fb277', rut: '#3f86f0' }, MAU_CAP = ['', '#ffffff', '#5bbf62', '#4c9bf0', '#a66bf0', '#f5c518', '#ff3b3b', '#ff7ad9']
  Object.assign(clr, { 'Tường nhà': '#dfb180', 'Sàn, cột, mái': '#c98f57', 'Rào & cổng': '#dd8580', 'Đồ trong nhà': '#e3b083', 'Máy & xưởng': '#94b0d8', 'Xe & tàu': '#ecc659', 'Hàng & vật nấp': '#eab558', 'Ngoài trời & biển hiệu': '#fba757', 'Bến nước & cầu': '#60b7dd', 'Cây cỏ': '#66d89a', 'Đá & núi': '#a5bddc', 'Hòm loot': '#f5c518', 'Lính & quái': '#ff8a7d', 'Điểm vào & rút': '#6fdfcd' })

  // ---------- danh mục model
  const tron = r => { const v = []; for (let i = 0; i <= 16; i++) v.push([r * Math.cos(i * PI / 8), r * Math.sin(i * PI / 8)]); return [[v]] }
  function themMau(k) { // k: mẫu hoặc mẫu*hệ số kéo dài theo chiều sâu
    const [t, c = 1] = k.split('*'), m = G.mau[t], h = MAU[t], q = m.khung // cỡ thật của model; khung trong ho-marlow-mau.json là khung ảnh, rộng hơn vài điểm ảnh
    C['hm:' + k] = { id: 'hm:' + k, w: q[2] - q[0], d: (q[3] - q[1]) * c, h: m.cao, cx: 0, cy: 0, poly: h ? h.bao.map(p => p.map(r => r.map(([x, y]) => [x, y * c]))) : tron(m.khung[2]), name: m.ten || t, cat: h ? h.nhom : t === 'linh' || t === 'quai' ? 'Lính & quái' : 'Điểm vào & rút', note: 'Mã model: ' + t, source: m.lop ? 'lớp chơi của map (hòm, lính, điểm vào rút)' : 'bộ model dựng map' }
  }
  for (const k of Object.keys(G.mau)) themMau(k)
  for (const m of G.mon) if (m[6] && !C['hm:' + m[0] + '*' + m[6]]) themMau(m[0] + '*' + m[6])
  const thuTu = Object.keys(clr), mau = Object.keys(G.mau).sort((a, b) => thuTu.indexOf(C['hm:' + a].cat) - thuTu.indexOf(C['hm:' + b].cat) || C['hm:' + a].name.localeCompare(C['hm:' + b].name, 'vi', { numeric: true })).map(k => 'hm:' + k)
  const THU = { 3: [templates.slice(), cats.slice()], 2: [mau.map(k => node(k)), [...new Set(mau.map(k => C[k].cat)), 'Cụm chính']] }
  keys.push(...mau)
  function thuVien(t) {
    templates.splice(0, templates.length, ...THU[t][0]); cats.splice(0, cats.length, ...THU[t][1])
    const s = el('category'); while (s.options.length > 1) s.remove(1)
    for (const c of cats) if (THU[t][0].some(n => category(n) === c)) s.add(new Option(c, c))
    s.value = el('search').value = ''; placed = false; el('inventory').classList.add('on'); el('placed').classList.remove('on')
  }

  // ---------- món <-> khối trên bàn. Mã m12 là món số 12 của dữ liệu gốc; mã khác là món mới thêm.
  const nut = (m, id) => ({ id, k: 'hm:' + m[0] + (m[6] ? '*' + m[6] : ''), x: m[1], y: m[2], a: m[3], cao: m[4], hidden: false, locked: false })
  const soGoc = id => /^m\d+$/.test(id) ? +id.slice(1) : -1
  const hang = n => [LA(n.k), n.x, n.y, n.a, n.cao || 0, soGoc(n.id)]
  const tao = (kq, dat) => ({ hm: true, items: kq ? kq.P.mon.map((m, i) => nut(m, kq.so[i] < 0 ? uid() : 'm' + kq.so[i])) : G.mon.map((m, i) => nut(m, 'm' + i)), boundary: [], view: { x: 0, y: 0, z: 0 }, dat })
  const moi = () => tao(null, [])
  const trangThai = kq => { const s = new Map(), la = []; if (!kq) G.mon.forEach((m, i) => s.set(i, m)); else kq.P.mon.forEach((m, k) => { if (kq.so[k] < 0) la.push(m); else s.set(kq.so[k], m) }); return { s, la } }
  const GOC = trangThai(null), lechG = (a, b) => Math.abs(((a - b) % 360 + 540) % 360 - 180), lam = (v, n = 3) => +v.toFixed(n)
  const gan = (a, b) => a[0] === b[0] && Math.hypot(a[1] - b[1], a[2] - b[2]) < 0.006 && lechG(a[3], b[3]) < 0.05 && Math.abs(a[4] - b[4]) < 0.006
  function khac(nen) { // các dòng đưa danh sách nen thành bàn đang mở; món dời cùng một quãng gộp một dòng
    const ra = [], con = new Set(), la = nen.la.slice(), nhom = new Map(), them = []
    for (const o of plans[TAB].items.flatMap(leaves)) {
      const h = hang(o), i = h[5]
      if (i < 0) { const k = la.findIndex(m => gan(m, h)); if (k >= 0) la.splice(k, 1); else them.push({ them: [h[0], lam(h[1]), lam(h[2]), PhuongAn.goc360(h[3]), ...(h[4] ? [lam(h[4])] : [])] }); continue }
      con.add(i)
      const t = nen.s.get(i)
      if (!t) { ra.push(null); continue } // món đã bỏ trong tệp nay có lại: chỉ viết lại từ đầu mới được
      if (gan(h, t)) continue
      const d = {}
      if (h[0] !== t[0]) d.mau = h[0]
      if (Math.abs(h[4] - t[4]) >= 0.006) d.y = lam(h[4])
      const q = lechG(h[3], t[3]) >= 0.05, x = lam(h[1] - t[1]), z = lam(h[2] - t[2])
      if (!q && !Object.keys(d).length) { const k = x + '|' + z; if (!nhom.has(k)) nhom.set(k, []); nhom.get(k).push(i); continue }
      if (x || z || q) Object.assign(d, { x: lam(h[1]), z: lam(h[2]) })
      if (q) d.goc = PhuongAn.goc360(h[3])
      ra.push({ mon: i, ...d })
    }
    for (const [k, ds] of nhom) { const [x, z] = k.split('|').map(Number); if (ds.length === 1) { const o = nen.s.get(ds[0]); ra.push({ mon: ds[0], x: lam(o[1] + x), z: lam(o[2] + z) }) } else ra.push({ mon: ds, dx: x, dz: z }) }
    const xoa = [...nen.s.keys()].filter(i => !con.has(i)); if (xoa.length) ra.push({ xoa })
    if (la.length) ra.push(null)
    return [...ra, ...them]
  }
  const suaNay = () => [...khac(GOC), ...plans[TAB].dat]
  const ap = sua => sua.length ? PhuongAn.apDung(G, { place: G.ma, ban: BAN, sua }) : null, BAN = PhuongAn.dau(G)
  const tuSua = sua => tao(ap(sua), sua.filter(laDat))
  let tep = { dong: [], nen: GOC }
  const datTep = dong => { tep = { dong, nen: dong.length ? trangThai(ap(dong)) : GOC } }
  const daLuu = () => !khac(tep.nen).length && JSON.stringify(plans[TAB].dat) === JSON.stringify(tep.dong.filter(laDat))
  function dongMoi() { // giữ dòng đã có trong tệp, thêm dòng cho phần vừa sửa; không được thì viết lại cả danh sách
    const cu = tep.dong.filter(laDat), dat = plans[TAB].dat, them = khac(tep.nen)
    if (!them.includes(null) && JSON.stringify(dat.slice(0, cu.length)) === JSON.stringify(cu)) return [...tep.dong, ...them, ...dat.slice(cu.length)]
    return suaNay()
  }

  // ---------- khu, nhà, toán của từng món theo bản gốc
  const nhaCua = new Map()
  for (const ten of new Set(G.phong.map(p => p.ten.split(' / ')[0]))) {
    const V = G.phong.filter(p => p.ten.split(' / ')[0] === ten).map(p => { const r = p.vong, a = (r[0] + r[4]) / 2, b = (r[1] + r[5]) / 2; return r.map((q, i) => { const g = i % 2 ? b : a, d = Math.hypot(r[i - i % 2] - a, r[i - i % 2 + 1] - b); return g + (q - g) * (1 + 2 / d) }) })
    G.mon.forEach((m, i) => { if (!nhaCua.has(i) && !['vao', 'rut'].includes(m[0]) && V.some(r => PhuongAn.trong(r, m[1], m[2]))) nhaCua.set(i, ten) })
  }
  const cung = { nha: i => nhaCua.get(i), khu: i => G.mon[i][5] >= 0 ? G.cum[G.mon[i][5]].ten : undefined, toan: i => G.mon[i][7] && G.mon[i][7].toan ? G.cum[G.mon[i][5]].ten + ': ' + G.mon[i][7].toan : undefined }

  // ---------- đất: đường, nước, đồi
  const KHOA_DAT = ['duong', 'nuoc', 'bien', 'doi', 'doi_vung', 'tuan']
  let dat = null, thuDat = null // thuDat: dòng đang kéo dở
  const duongVe = P => {
    const p = { P, doi: new Path2D(), nuoc: new Path2D(), bien: new Path2D() }, vong = (t, r) => { r.forEach((q, i) => i ? t.lineTo(...q) : t.moveTo(...q)); t.closePath() }
    for (const r of P.doi_vung) vong(p.doi, r); for (const r of P.nuoc) vong(p.nuoc, r); for (const b of P.bien) { p.bien.moveTo(b[0], b[1]); p.bien.lineTo(b[2], b[3]) }
    return p
  }
  function layDat() {
    const k = JSON.stringify(plans[TAB].dat)
    if (!dat || dat.k !== k) { const P = copy(Object.fromEntries(KHOA_DAT.map(q => [q, G[q]]))); for (const s of plans[TAB].dat) PhuongAn.suaDat(P, s); dat = Object.assign(duongVe(P), { k }) }
    if (!thuDat) return dat
    const P = copy(dat.P)
    try { PhuongAn.suaDat(P, thuDat) } catch { /* chưa kéo tới điểm nào */ }
    return duongVe(P)
  }

  // ---------- vẽ
  const tam = new Image(); let anhNho = []
  tam.onload = () => { anhNho = [tam]; for (const k of [2, 4]) { const c = document.createElement('canvas'); c.width = tam.width / k; c.height = tam.height / k; const g = c.getContext('2d'); g.imageSmoothingQuality = 'high'; g.drawImage(tam, 0, 0, c.width, c.height); anhNho.push(c) } if (tab === TAB) { cards(); draw() } }
  tam.src = anh
  const hien = { mai: false, cay: true, lop: true }
  const xemDuoc = n => { const k = LA(n.k), m = G.mau[k]; return hien.mai !== false || !MAI.test(k) ? (hien.cay || !['cay', 'da'].includes(m.nhom)) && (hien.lop || !m.lop) : false }
  let bo = [] // thứ tự vẽ: sàn, đồ theo đỉnh, hòm, cây, mái, dấu lính và điểm vào rút
  const cap = (n, k = LA(n.k), m = G.mau[k]) => NEN.test(k) ? (n.cao || 0) / 100 : m.lop ? (m.nhom === 'hom' ? 3 : 9) : m.nhom === 'cay' ? 6 : MAI.test(k) ? 7 : 1 + Math.min(1.9, ((n.cao || 0) + m.cao) / 60)
  function xepLai() {
    bo = []
    for (const n of plans[TAB].items) for (const o of n.kids ? leaves(n) : [n]) { const c = C[o.k], q = MAU[LA(o.k)]; bo.push({ n, o, id: n.id, la: !!n.kids, t: cap(o), r: q ? Math.hypot(Math.max(-q.khung[0], q.khung[2]), Math.max(-q.khung[1], q.khung[3]) * co(o.k)) : c.w / 2, k: LA(o.k), q, s: co(o.k) }) }
    bo.sort((a, b) => a.t - b.t)
  }
  const nhomDong = n => n.kids ? leaves(n) : null
  function veMon(g, goc, v, w, h, mo) {
    const z = v.z, anh = anhNho[z < 1.3 ? 2 : z < 4 ? 1 : 0] || anhNho[0], tl = anh ? anh.width / tam.width : 1, [A, , , , E, F] = [goc.a, 0, 0, 0, goc.e, goc.f], nua = [w / 2 / z, h / 2 / z]
    // khối nhóm đang kéo: lấy vị trí mới của từng phần
    const moi = new Map(); for (const n of plans[TAB].items) if (n.kids) nhomDong(n).forEach(o => moi.set(o.id, o))
    for (const b of bo) {
      const o = b.la ? moi.get(b.o.id) || b.o : b.n
      if (b.n.hidden || Math.abs(o.x - v.x) > nua[0] + b.r || Math.abs(o.y - v.y) > nua[1] + b.r || !xemDuoc(o)) continue
      const m = G.mau[b.k], X = (o.x - v.x) * z + w / 2, Y = (o.y - v.y) * z + h / 2
      if (!b.q) { // lính, quái, điểm vào, điểm rút
        const vr = b.k === 'vao' || b.k === 'rut', r = vr ? Math.max(9, 5 * z) : Math.max(z < 0.7 ? 1.6 : 3.2, 1.6 * z)
        g.globalAlpha = 1; g.beginPath(); g.arc(X, Y, r, 0, 7); g.fillStyle = MAU_LOP[b.k] + (vr ? 'dd' : 'cc'); g.fill(); if (r > 3) { g.strokeStyle = '#0a1520'; g.lineWidth = 1; g.stroke() }
        if (b.k === 'vao') { const a = rad(o.a - 90); g.beginPath(); g.moveTo(X + Math.cos(a) * r, Y + Math.sin(a) * r); g.lineTo(X + Math.cos(a) * (r + 8), Y + Math.sin(a) * (r + 8)); g.strokeStyle = '#fff'; g.lineWidth = 2; g.stroke() }
        continue
      }
      g.globalAlpha = mo * (MAI.test(b.k) ? 0.9 : 1)
      if (m.nhom === 'hom' && z < 2) { g.fillStyle = MAU_CAP[m.cap]; g.strokeStyle = '#0a1520'; g.lineWidth = 1; const r = z < 0.7 ? 1.7 : 3.2; g.fillRect(X - r, Y - r, 2 * r, 2 * r); if (r > 2) g.strokeRect(X - r, Y - r, 2 * r, 2 * r); continue }
      if (b.r * z < 0.5) continue
      if (!anh) { g.fillStyle = color(o); g.fillRect(X - b.r * z / 2, Y - b.r * z / 2, b.r * z, b.r * z); continue }
      const c = Math.cos(rad(o.a)) * z * A, s = Math.sin(rad(o.a)) * z * A, q = b.q, k = q.khung
      g.setTransform(c, s, -s * b.s, c * b.s, E + X * A, F + Y * A)
      g.drawImage(anh, q.o[0] * tl, q.o[1] * tl, q.o[2] * tl, q.o[3] * tl, k[0], k[1], k[2] - k[0], k[3] - k[1])
      g.setTransform(goc)
    }
    g.globalAlpha = 1
  }
  function nhan(g, t, x, y, nen = '#07121fe8', mau = '#ffe3ab', c = 11.5) { g.font = `600 ${c}px Segoe UI,Arial`; const w = g.measureText(t).width + 12; g.fillStyle = nen; g.beginPath(); g.roundRect(x - w / 2, y - c * 0.85, w, c * 1.7, 5); g.fill(); g.fillStyle = mau; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(t, x, y + 0.5) }
  function ve(g, p, w, h, v, mo) {
    const goc = g.getTransform(), z = v.z, D = layDat(), pt = q => screen(q, v, w, h)
    g.save(); g.fillStyle = '#26352f'; g.fillRect(0, 0, w, h)
    const A = goc.a; g.setTransform(z * A, 0, 0, z * A, goc.e + (w / 2 - v.x * z) * A, goc.f + (h / 2 - v.y * z) * A)
    const K = G.khung; g.globalAlpha = mo; g.fillStyle = '#56724b'; g.fillRect(K[0], K[1], K[2] - K[0], K[3] - K[1])
    g.fillStyle = '#857b5a50'; for (const c of G.cum) for (const r of c.vung || []) { g.beginPath(); for (let i = 0; i < r.length; i += 2) i ? g.lineTo(r[i], r[i + 1]) : g.moveTo(r[0], r[1]); g.fill() }
    g.lineJoin = g.lineCap = 'round'
    for (const d of D.P.duong) { g.beginPath(); d.diem.forEach((q, i) => i ? g.lineTo(...q) : g.moveTo(...q)); g.lineWidth = d.rong; g.strokeStyle = '#a58a63'; g.stroke() }
    g.fillStyle = '#38506b'; g.fillStyle = '#34483a'; g.fill(D.doi, 'evenodd'); for (const r of D.P.doi_them || []) { g.beginPath(); r.forEach((q, i) => i ? g.lineTo(...q) : g.moveTo(...q)); g.fill() }
    g.fillStyle = '#3a7fa6'; g.fill(D.nuoc, 'evenodd'); for (const r of D.P.nuoc_them || []) { g.beginPath(); r.forEach((q, i) => i ? g.lineTo(...q) : g.moveTo(...q)); g.fill() }
    if (z > 0.8 || tool === 'dat') { g.strokeStyle = '#f5deaa66'; g.lineWidth = 1.2 / z; g.stroke(D.bien) }
    g.setTransform(goc)
    if (z > 2.2) { // lưới theo stud
      const u = [1, 5, 10, 50].find(k => k * z > 26); g.strokeStyle = '#0000001c'; g.lineWidth = 1; g.beginPath()
      for (let x = Math.ceil((v.x - w / 2 / z) / u) * u; (x - v.x) * z < w / 2; x += u) { const X = (x - v.x) * z + w / 2; g.moveTo(X, 0); g.lineTo(X, h) }
      for (let y = Math.ceil((v.y - h / 2 / z) / u) * u; (y - v.y) * z < h / 2; y += u) { const Y = (y - v.y) * z + h / 2; g.moveTo(0, Y); g.lineTo(w, Y) } g.stroke()
    }
    g.globalAlpha = 1; veMon(g, goc, v, w, h, mo)
    if (tool === 'dat' && lopDat === 'tuan' || one() && LA(one().k || 'hm:') === 'linh') { g.setLineDash([5, 4]); g.strokeStyle = '#ff8a7d'; g.lineWidth = 1.5; for (const t of D.P.tuan) { g.beginPath(); t.diem.forEach((q, i) => i ? g.lineTo(...pt(q)) : g.moveTo(...pt(q))); g.closePath(); g.stroke() } g.setLineDash([]) }
    g.restore()
    return D
  }
  function veTren(g, p, w, h, v, D) { // chọn, tên, thước, tay xoay
    const pt = q => screen(q, v, w, h), z = v.z, ds = chosen()
    for (const n of ds) { if (ds.length < 400) { pathOf(g, polygons(n), pt); g.fillStyle = '#6fdfcd2e'; g.fill(); g.strokeStyle = '#fff'; g.lineWidth = ds.length > 40 ? 1 : 2; g.stroke() } else { const q = pt([n.x, n.y]); g.fillStyle = '#fff'; g.fillRect(q[0] - 1.5, q[1] - 1.5, 3, 3) } }
    callouts = []
    if (labels) {
      for (const d of G.diem) if (d.loai === 'khu' && z < 6) nhan(g, d.ten, ...pt([d.x, d.z])); else if (z > 0.75 && z < 6 && (d.loai === 'trai' || d.loai === 'hang')) nhan(g, d.ten, ...pt([d.x, d.z]), '#4a2127e0', '#ffc9bd')
      if (hien.lop) for (const b of bo) if (b.k === 'vao' || b.k === 'rut') { const i = soGoc(b.o.id), t = i >= 0 ? G.mon[i][7].ma : b.k === 'vao' ? 'V mới' : 'R mới', q = pt([b.n.x, b.n.y]); nhan(g, t, q[0], q[1] - Math.max(9, 5 * z) - 9, b.k === 'vao' ? '#1f8a5b' : '#2f6fd0', '#fff') }
      // tên từng món: tường, sàn và lính chỉ hiện khi phóng thật gần, tên đè nhau thì bỏ bớt
      const daGhi = []
      if (z > 9) for (const b of bo) { if (b.n.hidden || b.la || ['cay', 'da'].includes(G.mau[b.k].nhom) || z < 24 && ['Tường nhà', 'Sàn, cột, mái', 'Lính & quái'].includes(C[b.o.k].cat) || selected.has(b.id) || !xemDuoc(b.o)) continue; const q = pt([b.n.x, b.n.y]); if (q[0] > 0 && q[0] < w && q[1] > 0 && q[1] < h && !daGhi.some(t => Math.abs(t[0] - q[0]) < 90 && Math.abs(t[1] - q[1]) < 17) && daGhi.push(q)) nhan(g, title(b.n), q[0], q[1], '#07121f99', '#d9ebff', 10) }
    }
    if (ds.length === 1) {
      const n = ds[0], q = pt([n.x, n.y])
      if (!n.locked && !n.hidden && tool === 'pick') { const a = handle(n); g.strokeStyle = '#fffd'; g.lineWidth = 1; g.beginPath(); g.moveTo(...q); g.lineTo(...a); g.stroke(); g.beginPath(); g.arc(...a, 10, 0, 7); g.fillStyle = '#6fdfcd'; g.fill(); g.fillStyle = '#0b1c23'; g.font = '600 15px Segoe UI,Arial'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText('↻', ...a) }
      const b = bounds(n), y = pt([0, b.b])[1] + 14; nhan(g, title(n), q[0], y, '#07121ff0', '#fff'); nhan(g, dim(size(n)), q[0], y + 20, '#07121ff0', '#e6f0fa', 10.5)
    }
    if (tool === 'rule' && measure.length) { const a = measure.map(pt); if (a.length === 1) a.push(pt(cursor)); g.strokeStyle = '#ffdb83'; g.lineWidth = 2; g.beginPath(); g.moveTo(...a[0]); g.lineTo(...a[1]); g.stroke(); for (const q of a) { g.beginPath(); g.arc(...q, 5, 0, 7); g.fillStyle = '#ffda79'; g.fill() } nhan(g, fmt(Math.hypot(a[0][0] - a[1][0], a[0][1] - a[1][1]) / z) + ' stud', (a[0][0] + a[1][0]) / 2, (a[0][1] + a[1][1]) / 2 - 14, '#07121ff0', '#ffdb83') }
    if (quet) { const a = pt(quet[0]), b = pt(quet[1]); g.fillStyle = '#6fdfcd22'; g.strokeStyle = '#6fdfcd'; g.lineWidth = 1.5; g.fillRect(a[0], a[1], b[0] - a[0], b[1] - a[1]); g.strokeRect(a[0], a[1], b[0] - a[0], b[1] - a[1]) }
    if (tool === 'dat') veDat(g, pt, z, w, h, D)
    const u = [1, 5, 10, 20, 50, 100, 200, 500].find(k => k * z > 60) || 500; g.fillStyle = '#eef6ff'; g.fillRect(w - 24 - u * z, h - 74, u * z, 3); g.font = '11px Segoe UI,Arial'; g.textAlign = 'right'; g.textBaseline = 'alphabetic'; g.fillText(u + ' stud', w - 24, h - 80); g.textAlign = 'center'; g.fillText('B ↑', w - 24, 32)
    el('factor').textContent = fmt(z) + ' px/stud'; el('scale').textContent = so(plans[TAB].items.length) + ' khối'
  }

  // ---------- sửa đất: chọn lớp rồi kéo mép, vẽ mới hoặc xóa
  let lopDat = 'duong', viec = 'keo', R = 40, veDo = [], chonDuong = null, rongMoi = 9, caoMoi = 20, keoDat = null
  const TEN_DAT = { duong: 'Đường', nuoc: 'Nước', doi: 'Đồi', tuan: 'Đường tuần' }
  const diemLop = D => lopDat === 'duong' ? D.P.duong.map(d => d.diem) : lopDat === 'tuan' ? D.P.tuan.map(d => d.diem) : lopDat === 'nuoc' ? [...D.P.nuoc, ...D.P.nuoc_them || []] : [...D.P.doi_vung, ...D.P.doi_them || []]
  function veDat(g, pt, z, w, h, D) {
    g.fillStyle = '#ffdb83'
    for (const r of diemLop(D)) { let cu = null; for (const q of r) { const [x, y] = pt(q); if (x < 0 || y < 0 || x > w || y > h || cu && Math.hypot(x - cu[0], y - cu[1]) < 7) continue; cu = [x, y]; g.fillRect(x - 2.5, y - 2.5, 5, 5) } }
    if (viec === 'keo') { const q = pt(keoDat ? thuDat ? thuDat.toi : keoDat : cursor); g.beginPath(); g.arc(...q, R * z, 0, 7); g.strokeStyle = '#ffdb83'; g.lineWidth = 1.5; g.stroke() }
    if (veDo.length) { const a = [...veDo, cursor].map(pt); g.beginPath(); a.forEach((q, i) => i ? g.lineTo(...q) : g.moveTo(...q)); if (lopDat !== 'duong') g.closePath(); g.strokeStyle = '#fff'; g.lineWidth = lopDat === 'duong' ? Math.max(2, rongMoi * z) : 2; g.globalAlpha = lopDat === 'duong' ? 0.5 : 1; g.stroke(); g.globalAlpha = 1 }
  }
  function themDat(s) { // thử trước, sai thì báo và không ghi
    try { PhuongAn.suaDat(copy(layDat().P), s) } catch (e) { toast(e.message); return false }
    change(() => plan().dat.push(s)); return true
  }
  function banDat() {
    const h = el('hint'), D = layDat(), d = chonDuong && D.P.duong.find(q => q.ten === chonDuong), nut = (k, t, on) => `<button data-d="${k}"${on ? ' class="on"' : ''}>${t}</button>`
    h.hidden = false
    h.innerHTML = `<div class="ht">${Object.entries(TEN_DAT).map(([k, t]) => nut('l:' + k, t, k === lopDat)).join('')}<i></i>${nut('v:keo', 'Kéo', viec === 'keo')}${lopDat === 'tuan' ? '' : nut('v:ve', 'Vẽ mới', viec === 've') + nut('v:xoa', 'Xóa', viec === 'xoa')}</div><div class="ht">${viec === 'keo' ? `<label>Vùng kéo <input type="range" id="htR" min="3" max="200" value="${R}"> <b>${R}</b> stud</label>${d ? `<label>${ch(d.ten)}, rộng <input type="number" id="htRong" min="1" max="60" step="0.5" value="${d.rong}"></label>` : ''}` : viec === 've' ? `Bấm từng điểm, Enter để xong, Esc để bỏ ${lopDat === 'duong' ? `<label>Rộng <input type="number" id="htMoi" min="1" max="60" value="${rongMoi}"></label>` : lopDat === 'doi' ? `<label>Cao <input type="number" id="htMoi" min="1" max="120" value="${caoMoi}"></label>` : ''}` : `Bấm vào ${TEN_DAT[lopDat].toLowerCase()} muốn bỏ`}</div>`
    h.querySelectorAll('[data-d]').forEach(b => { b.onclick = () => { const [a, k] = b.dataset.d.split(':'); if (a === 'l') { lopDat = k; chonDuong = null; if (k === 'tuan') viec = 'keo' } else viec = k; veDo = []; banDat(); draw() } })
    if (el('htR')) el('htR').oninput = e => { R = +e.target.value; e.target.nextElementSibling.textContent = R; draw() }
    if (el('htRong')) el('htRong').onchange = e => { const v = e.target.valueAsNumber; if (v > 0) { themDat({ duong: chonDuong, rong: v }); banDat() } }
    if (el('htMoi')) el('htMoi').onchange = e => { const v = e.target.valueAsNumber; if (v > 0) if (lopDat === 'duong') rongMoi = v; else caoMoi = v }
  }
  function xongVe() {
    const d = veDo.map(q => q.map(v => lam(v, 1))); veDo = []
    if (lopDat === 'duong') { let n = 1; while (layDat().P.duong.some(q => q.ten === 'Đường mới ' + n)) n++; themDat({ them_duong: { ten: 'Đường mới ' + n, rong: rongMoi, diem: d } }) } else themDat(lopDat === 'nuoc' ? { them_nuoc: d } : { them_doi: d, cao: caoMoi })
    banDat(); draw()
  }
  const ganNhat = (D, a) => { let t = null, be = Infinity; for (const d of D.P.duong) for (let i = 1; i < d.diem.length; i++) { const [p, q] = [d.diem[i - 1], d.diem[i]], u = q[0] - p[0], v = q[1] - p[1], k = Math.max(0, Math.min(1, ((a[0] - p[0]) * u + (a[1] - p[1]) * v) / (u * u + v * v || 1))), e = Math.hypot(a[0] - p[0] - u * k, a[1] - p[1] - v * k); if (e < be) { be = e; t = d } } return [t, be] }

  // ---------- chuột: quét chọn và sửa đất; còn lại dùng thao tác của bàn
  let quet = null
  const xuong = map.onpointerdown, chay = map.onpointermove, len = map.onpointerup
  map.onpointerdown = e => {
    if (tab !== TAB || space || tool === 'pan' || e.button) return xuong(e)
    const q = local(e), a = world(q)
    if (tool === 'dat') {
      map.focus(); map.setPointerCapture(e.pointerId); cursor = a
      const D = layDat()
      if (viec === 've') { veDo.push(a); draw(); return }
      if (viec === 'xoa') { if (lopDat === 'duong') { const [d, xa] = ganNhat(D, a); if (d && xa < Math.max(d.rong / 2, 6 / view().z)) themDat({ xoa_duong: d.ten }); else toast('Bấm đúng vào đường muốn bỏ.') } else themDat({ ['xoa_' + lopDat]: a.map(v => lam(v, 1)) }); return }
      if (lopDat === 'duong') { const [d, xa] = ganNhat(D, a); chonDuong = d && xa < Math.max(d.rong, 8 / view().z) ? d.ten : null; banDat() }
      keoDat = a; return
    }
    if (tool === 'pick' && e.shiftKey && !hit(q)) { map.focus(); map.setPointerCapture(e.pointerId); quet = [a, a]; return }
    xuong(e)
  }
  map.onpointermove = e => {
    if (tab === TAB && (quet || tool === 'dat' && !drag)) {
      const a = world(local(e)); cursor = a; el('xy').textContent = 'X ' + fmt(a[0]) + ' · Z ' + fmt(a[1])
      if (quet) quet[1] = a
      if (keoDat && Math.hypot(a[0] - keoDat[0], a[1] - keoDat[1]) * view().z > 3) thuDat = { keo: lopDat, tai: keoDat.map(v => lam(v, 1)), toi: a.map(v => lam(v, 1)), r: R }
      draw(); return
    }
    chay(e)
  }
  const nha = e => {
    if (quet) {
      const [a, b] = quet, l = Math.min(a[0], b[0]), r = Math.max(a[0], b[0]), t = Math.min(a[1], b[1]), d = Math.max(a[1], b[1]); quet = null
      // mái đang ẩn vẫn chọn theo nhà, để dời nhà không bỏ quên mái
      for (const n of list()) if (!n.hidden && n.x >= l && n.x <= r && n.y >= t && n.y <= d && (n.kids || xemDuoc(n) || MAI.test(LA(n.k)))) selected.add(n.id)
      refresh(false); return
    }
    if (keoDat) { const s = thuDat; keoDat = thuDat = null; if (s) themDat(s); else draw(); return }
    len(e)
  }
  map.onpointerup = map.onpointercancel = nha
  map.addEventListener('dblclick', () => { if (tab === TAB && tool === 'dat' && viec === 've' && veDo.length > 2) { veDo.pop(); xongVe() } })
  window.addEventListener('keydown', e => {
    if (tab !== TAB || tool !== 'dat' || e.target.closest('input,select,textarea')) return
    if (e.key === 'Enter' && veDo.length > 1) { e.stopImmediatePropagation(); xongVe() } else if (e.key === 'Escape' && veDo.length) { e.stopImmediatePropagation(); veDo = []; draw() } else if (['Delete', 'Backspace', 'r'].includes(e.key)) e.stopImmediatePropagation()
  }, true)

  // ---------- thay phần của bàn gốc khi đang mở map trận
  const g0 = {}, thay = (ten, f) => { const cu = window[ten]; g0[ten] = cu; window[ten] = (...a) => tab === TAB ? f(cu, ...a) : cu(...a) }
  let cham = [], dongHo = 0
  const bat = p => { let t = 9 / view().z, r = p; for (const b of bo) { if (Math.abs(b.n.x - p[0]) > b.r + t || Math.abs(b.n.y - p[1]) > b.r + t || b.la || !xemDuoc(b.o)) continue; for (const v of polygons(b.n).flat()) { const d = Math.hypot(v[0] - p[0], v[1] - p[1]); if (d < t) { t = d; r = v } } } return r }
  thay('rounded', (cu, p) => tool === 'rule' ? bat(p) : cu(p))
  thay('fitted', (cu, p, w, h, only) => { if (only && only.length) { const v = cu(p, w, h, only); v.z = Math.min(v.z, 14); return v } const k = G.khung; return { x: (k[0] + k[2]) / 2, y: (k[1] + k[3]) / 2, z: Math.min(w / (k[2] - k[0]), h / (k[3] - k[1])) * 0.98 } })
  thay('analyze', () => ({ routes: { foot: [], length: 0, surface: 0 }, issues: [], clash: new Set(), total: 0, used: 0, inside: 0, free: 0 }))
  thay('hit', (cu, q) => {
    const a = world(q), z = view().z; let t = null, be = Infinity, gan = null, xa = 7
    for (const b of bo) {
      if (b.n.hidden) continue
      const o = b.la ? leaves(b.n).find(k => k.id === b.o.id) : b.n
      if (!o || !xemDuoc(o)) continue
      const dx = o.x - a[0], dy = o.y - a[1], d = Math.hypot(dx, dy) * z
      if (d < xa && !NEN.test(b.k)) { xa = d; gan = b.n }
      if (Math.abs(dx) > b.r || Math.abs(dy) > b.r) continue
      const p = rot([a[0] - o.x, a[1] - o.y], -o.a), c = C[o.k]
      if (!c.poly.some(r => PhuongAn.trong(r[0].flat(), p[0], p[1]))) continue
      const s = c.w * c.d + (NEN.test(b.k) ? 1e5 : 0) + (MAI.test(b.k) ? -1e6 : 0)
      if (s < be) { be = s; t = b.n }
    }
    return t || gan || undefined
  })
  thay('drawPlan', (cu, g, p, w, h, v, res, interactive) => { const D = ve(g, p, w, h, v, T.mo); if (interactive) { T.lop(g, q => screen(q, v, w, h), v.z); veTren(g, p, w, h, v, D) } })
  thay('mini', (cu, canvas, n) => {
    const q = MAU[LA(n.k || 'hm:')]; if (!q || !anhNho[0]) { if (G.mau[LA(n.k)]) { const g = canvas.getContext('2d'); g.beginPath(); g.arc(40, 40, 22, 0, 7); g.fillStyle = MAU_LOP[LA(n.k)] || color(n); g.fill() } else cu(canvas, n); return }
    const g = canvas.getContext('2d'), s = 74 / Math.max(q.o[2], q.o[3]); g.imageSmoothingQuality = 'high'; g.drawImage(tam, ...q.o, 40 - q.o[2] * s / 2, 40 - q.o[3] * s / 2, q.o[2] * s, q.o[3] * s)
  })
  thay('mode', (cu, k) => { cu(k); el('bdDat').classList.toggle('on', k === 'dat'); veDo = []; keoDat = thuDat = null; if (k === 'dat') { selected.clear(); map.style.cursor = 'crosshair'; banDat(); draw() } })
  thay('detail', cu => {
    const a = chosen(), n = a[0], d = el('detail')
    if (!n) {
      d.innerHTML = `<h2>${ch(G.ten)}</h2><p>Bấm một món để chọn, kéo để dời, kéo nút tròn để xoay. Giữ Shift rồi quét trên nền để chọn nhiều món. Thêm món từ thư viện bên trái.</p><select id="htKhu"><option value="">Đi tới khu…</option>${G.diem.filter(q => ['khu', 'trai', 'hang', 'vao', 'rut'].includes(q.loai)).map(q => `<option>${ch(q.ten)}</option>`).join('')}</select>`
      el('htKhu').onchange = e => { const q = G.diem.find(t => t.ten === e.target.value); if (q) { Object.assign(view(), { x: q.x, y: q.z, z: 4 }); draw(); save() } }
      return
    }
    cu()
    const khoa = a.some(o => o.locked), them = document.createElement('div'); them.className = 'ht-them'; let html = ''
    if (a.length === 1 && !n.kids) {
      const k = LA(n.k), ds = mau.filter(q => C[q].cat === C[n.k].cat)
      html += `<div class="num"><label>Cao độ (Y)<input type="number" step="any" id="htY" value="${lam(n.cao || 0)}"${khoa ? ' disabled' : ''}></label><label>${G.mau[k].cap ? 'Loại hòm' : 'Đổi model'}<select id="htMau"${khoa || n.k.includes('*') || ['vao', 'rut'].includes(k) ? ' disabled' : ''}>${ds.map(q => `<option value="${q}"${q === n.k ? ' selected' : ''}>${ch(C[q].name)}</option>`).join('')}</select></label></div>`
    } else html += `<div class="num"><label>Dời X<input type="number" step="any" id="htDX" value="0"></label><label>Dời Z<input type="number" step="any" id="htDZ" value="0"></label><label>Xoay cả nhóm (°)<input type="number" step="any" id="htXoay" value="0"></label></div>`
    const i = soGoc(n.id), nut = i < 0 ? [] : [['toan', 'Chọn cả toán'], ['nha', 'Chọn cả nhà'], ['khu', 'Chọn cả khu']].filter(([k]) => cung[k](i))
    html += `<p class="ht-cung">${nut.map(([k, t]) => `<button data-cung="${k}">${t}<small>${ch(cung[k](i))}</small></button>`).join('')}</p>`
    them.innerHTML = html; const moc = d.querySelector('.num') || d.querySelector('strong'); moc.after(them)
    if (el('htY')) el('htY').onchange = e => { const v = e.target.valueAsNumber; if (Number.isFinite(v)) change(() => { n.cao = v }) }
    if (el('htMau')) el('htMau').onchange = e => change(() => { n.k = e.target.value })
    const gop = f => change(() => { const b = bounds(group(a, '')); for (const o of a) f(o, b) })
    if (el('htDX')) { el('htDX').onchange = e => { const v = e.target.valueAsNumber; if (v && !khoa) gop(o => { o.x += v }) }; el('htDZ').onchange = e => { const v = e.target.valueAsNumber; if (v && !khoa) gop(o => { o.y += v }) }; el('htXoay').onchange = e => { const v = e.target.valueAsNumber; if (v && !khoa) gop((o, b) => { const q = rot([o.x - b.x, o.y - b.y], v); o.x = q[0] + b.x; o.y = q[1] + b.y; o.a = norm(o.a + v) }) } }
    them.querySelectorAll('[data-cung]').forEach(b => { b.onclick = () => { const f = cung[b.dataset.cung], t = f(i); for (const o of list()) { const j = soGoc(o.id); if (j >= 0 && f(j) === t) selected.add(o.id) } refresh(false) } })
  })
  function tinhCham() { // món vừa sửa chạm món khác, xuống nước hay vào đồi
    if (tab !== TAB) return
    const sua = suaNay(); cham = []
    if (sua.length) { try { const kq = ap(sua), moi = plans[TAB].items.flatMap(leaves).filter(o => soGoc(o.id) < 0).map(o => o.id); cham = PhuongAn.vaCham(kq, G).map(c => ({ ...c, id: c.so >= 0 ? 'm' + c.so : (plans[TAB].items.find(n => !n.kids && soGoc(n.id) < 0 && Math.hypot(n.x - c.x, n.y - c.z) < 0.05) || {}).id, moi: moi.length })) } catch (e) { cham = [{ loi: e.message }] } }
    bangCham()
  }
  function bangCham() {
    el('total').textContent = cham.length
    el('alerts').innerHTML = cham.map((c, i) => c.loi ? `<p>${ch(c.loi)}</p>` : `<button data-i="${i}">${ch(G.mau[c.ten] ? G.mau[c.ten].ten : c.ten)} ↔ ${ch(G.mau[c.ten_voi] ? G.mau[c.ten_voi].ten : c.ten_voi)}<br>Chạm nhau sau khi sửa</button>`).join('') || '<p>Các món vừa sửa không chạm món nào.</p>'
    el('alerts').querySelectorAll('button').forEach(b => { b.onclick = () => { const c = cham[b.dataset.i]; selected = new Set([c.id, c.voi >= 0 ? 'm' + c.voi : ''].filter(Boolean)); Object.assign(view(), { x: c.x, y: c.z, z: Math.max(view().z, 6) }); refresh(false) } })
  }
  thay('refresh', (cu, d) => {
    if (d !== false || !bo.length) xepLai()
    cu(d)
    const s = khac(GOC), dem = { hom: [0, 0, 0, 0, 0, 0, 0, 0], linh: 0, quai: 0, vao: 0, rut: 0 }
    for (const b of bo) { const m = G.mau[b.k]; if (m.cap) dem.hom[m.cap]++; else if (m.lop) dem[b.k]++ }
    const doi = s.filter(t => t && t.mon !== undefined).reduce((t, q) => t + [].concat(q.mon).length, 0), bot = s.filter(t => t && t.xoa).reduce((t, q) => t + q.xoa.length, 0), them = s.filter(t => t && t.them).length
    const hang = [['Khối trên map', so(bo.length)], ['Đã dời, xoay hay đổi', so(doi)], ['Đã thêm', so(them)], ['Đã bỏ', so(bot)], ['Chỗ sửa đất, nước, đường', so(plans[TAB].dat.length)], ['Hòm cấp 1 / 2 / 3', dem.hom.slice(1, 4).join(' / ')], ...(dem.hom.slice(4).some(Boolean) ? [['Hòm cấp 4 trở lên', dem.hom.slice(4).reduce((a, b) => a + b)]] : []), ['Chỗ đứng lính / quái', dem.linh + ' / ' + dem.quai], ['Điểm vào / rút', dem.vao + ' / ' + dem.rut]]
    el('summary').innerHTML = '<div class="row"><h2>Mặt bằng</h2><small>so với bản trong game</small></div>' + hang.map(([a, b]) => `<div class="row"><span>${a}</span><b>${b}</b></div>`).join('')
    bangCham()
    if (d !== false) { clearTimeout(dongHo); dongHo = setTimeout(tinhCham, 500) }
  })
  const luu0 = window.save; let hoLuu = 0
  window.save = () => { if (tab !== TAB) return luu0(); clearTimeout(hoLuu); hoLuu = setTimeout(luuNgay, 400) }
  const luuNgay = () => { clearTimeout(hoLuu); hoLuu = 0; try { localStorage.setItem(khoa, JSON.stringify({ tep: PhuongAn.dau({ mon: tep.dong }), ban: BAN, sua: suaNay(), view: plans[TAB].view })); el('saved').textContent = '✓ Đã lưu' } catch { el('saved').textContent = 'Chưa lưu được' } }
  addEventListener('pagehide', () => { if (hoLuu) luuNgay() })
  const pack0 = window.pack, init0 = window.initial
  window.pack = () => Object.assign(pack0(), { plans: [0, 1, 2].map(() => init0(0)).concat(plans[3]), tab: 3 })
  window.initial = i => i === TAB ? moi() : init0(i)

  // ---------- nút riêng của map trận
  const nutDau = (id, ten, goi, f, on) => { const b = document.createElement('button'); b.id = id; b.textContent = ten; b.title = goi; b.className = 'ht-nut' + (on ? ' on' : ''); b.onclick = f; el('toolbar').insertBefore(b, el('fit')); return b }
  nutDau('bdDat', 'Đường, nước, đồi', 'Kéo mép, vẽ mới hoặc xóa đường, nước, đồi', () => mode(tool === 'dat' ? 'pick' : 'dat'))
  for (const [k, t, g] of [['mai', 'Mái', 'Hiện mái nhà'], ['cay', 'Cây đá', 'Hiện cây và đá'], ['lop', 'Hòm, lính', 'Hiện hòm, lính, quái, điểm vào, điểm rút']]) { const b = nutDau('bdH' + k, t, g, () => { hien[k] = !hien[k]; b.classList.toggle('on', hien[k]); draw() }, hien[k]) }

  // sửa xong vẫn ở công cụ đất khi hoàn tác
  thay('rewind', (cu, f) => { const t = tool; cu(f); if (t === 'dat') mode('dat') })
  const giup = el('help').onclick
  el('help').onclick = () => tab === TAB ? dialog('Sửa ' + G.ten, '<p>Mỗi món trên map là một khối riêng, hình nhìn từ trên đúng kích thước và hướng trong game.</p><p><b>Chọn:</b> bấm vào món. Shift + bấm để thêm món, Shift + quét trên nền trống để chọn cả vùng. Chọn một món rồi bấm Chọn cả nhà, Chọn cả khu hoặc Chọn cả toán để lấy cả cụm.</p><p><b>Sửa:</b> kéo để dời, kéo nút tròn để xoay (giữ Shift để xoay từng 15°), hoặc gõ số ở khung bên phải. Delete để xóa, Ctrl + D để nhân bản, Ctrl + Z để hoàn tác.</p><p><b>Thêm:</b> kéo từ thư viện bên trái vào map.</p><p><b>Mái nhà</b> đang ẩn để thấy bên trong, bấm Mái để hiện. Chọn theo vùng hay theo nhà vẫn lấy cả mái.</p><p><b>Đường, nước, đồi:</b> kéo mép để nắn, vẽ mới hoặc xóa.</p><p>Bấm Lưu vào tệp rồi chọn thay-doi.js để người khác mở bàn cũng thấy.</p>') : giup()

  const T = {
    mo: 1, lop() {}, BAN, TAB, hien, thuVien, moi, tuSua, suaNay, ap, datTep, daLuu, LA,
    dongMoi() { const d = dongMoi(); try { const n = trangThai(ap(d)); if (!khac(n).length) return d } catch { /* viết lại cả danh sách */ } return suaNay() },
    get cham() { return cham }, get dongTep() { return tep.dong },
    nho() { try { const t = JSON.parse(localStorage.getItem(khoa)); return t && t.ban === BAN ? t : null } catch { return null } },
  }
  return T
}
