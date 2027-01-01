// Xem một vùng của bản 2D và đo lại sau khi sửa. Trạng thái chung nằm ở thay-doi.js; lệnh ở đây chỉ đọc, không đụng Studio.
//   node vung.js xem <mã> <x> <z> <bán kính> [ảnh.png]     món trong vùng, kèm các thay đổi đã có trong thay-doi.js
//   node vung.js mau <mã> [chữ cần tìm]
//   node vung.js do <mã> [ảnh.png]                         số đo và cảnh báo trước và sau các thay đổi
'use strict'
const fs = require('fs'), path = require('path'), os = require('os'), { spawnSync } = require('child_process'), { pathToFileURL } = require('url')
const Do = require('./do.js'), A = require('./phuong_an.js')
const KHO = [path.join(__dirname, '..', 'du-lieu'), path.join(__dirname, '..', '..', 'docs', 'design', 'map-moi', 'ban-2d')].find(d => fs.existsSync(path.join(d, 'can-cu.json')))
const doc = f => JSON.parse(fs.readFileSync(f, 'utf8').replace(/^\uFEFF/, ''))
const MA = ['can-cu', 'ho-marlow', 'ho-marlow-3']
const TEP = [path.join(__dirname, '..', 'thay-doi.js'), path.join(__dirname, 'thay-doi.js')].find(f => fs.existsSync(f))
function sauTep(ma, P) { const t = A.docTep(fs.readFileSync(TEP, 'utf8'))[ma]; return t && t.sua.length ? A.apDung(P, { place: ma, ban: t.ban, sua: t.sua }) : { P, so: P.mon.map((_, i) => i), doi: [], dat: 0, nhom: new Map() } }
const diemDat = s => [s.tai, s.toi, s.xoa_nuoc, s.xoa_doi, ...(s.them_nuoc || s.them_doi || (s.them_duong || s).diem || [])].filter(Array.isArray)
const daDoi = kq => kq.doi.length || kq.dat || kq.so.includes(-1)
const mo = ma => { if (!MA.includes(ma)) throw Error(`Mã place là một trong: ${MA.join(', ')}`); return { P: doc(path.join(KHO, ma + '.json')), ket: doc(path.join(KHO, ma + '-do.json')) } }
const so = (v, n = 1) => Number(v).toLocaleString('vi-VN', { maximumFractionDigits: n }), ch = s => String(s).replace(/[&<>"]/g, k => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[k]))

// ---------- vẽ một vùng vuông thành SVG cỡ S điểm ảnh
const MAU = { cay: '#3f7a58', da: '#64788a', nha: '#c98f57', do: '#e0b25c', tuong: '#8fa3b5', hom: '#f5c518', linh: '#ff6a5c', quai: '#b184ff' }
function ve(P, V, S, { soGoc = i => i, doi = new Set(), bong = [], ph = [], ten }) {
  const t = S / (2 * V.r), X = x => +((x - V.x + V.r) * t).toFixed(1), Z = z => +((z - V.z + V.r) * t).toFixed(1)
  const vong = r => { let d = ''; for (let i = 0; i < r.length; i += 2) d += (i ? 'L' : 'M') + X(r[i]) + ' ' + Z(r[i + 1]); return d + 'Z' }, nhieu = ds => ds.map(r => vong(r.flat())).join(''), ra = []
  const chu = (x, z, s, mau, nen, co = 13) => { const w = s.length * co * 0.58 + 8; return `<rect x="${(x - w / 2).toFixed(1)}" y="${(z - co * 0.75).toFixed(1)}" width="${w.toFixed(1)}" height="${co * 1.45}" rx="3" fill="${nen}"/><text x="${x}" y="${(z + co * 0.36).toFixed(1)}" font-size="${co}" fill="${mau}" text-anchor="middle">${ch(s)}</text>` }
  ra.push(`<rect width="${S}" height="${S}" fill="#1f3646"/>`)
  if (P.doi_vung) ra.push(`<path d="${nhieu(P.doi_vung)}" fill="#122130" fill-rule="evenodd"/>`)
  if (P.nuoc) ra.push(`<path d="${nhieu(P.nuoc)}" fill="#1b5579" fill-rule="evenodd"/>`)
  for (const r of P.doi_them || []) ra.push(`<path d="${nhieu([r])}" fill="#122130"/>`)
  for (const r of P.nuoc_them || []) ra.push(`<path d="${nhieu([r])}" fill="#1b5579"/>`)
  for (const d of P.duong || []) ra.push(`<polyline points="${d.diem.map(q => X(q[0]) + ',' + Z(q[1])).join(' ')}" fill="none" stroke="#a07a4a" stroke-opacity=".5" stroke-width="${(d.rong * t).toFixed(1)}" stroke-linejoin="round" stroke-linecap="round"/>`)
  for (const q of P.cau || []) ra.push(`<path d="${vong([q.x - q.dai / 2, q.z - q.rong / 2, q.x + q.dai / 2, q.z - q.rong / 2, q.x + q.dai / 2, q.z + q.rong / 2, q.x - q.dai / 2, q.z + q.rong / 2])}" fill="#9a7c55"/>`)
  if (P.ranh) ra.push(`<path d="${vong(P.ranh.flat())}" fill="none" stroke="#f2f6fa" stroke-opacity=".5"/>`)
  const buoc = [5, 10, 20, 50, 100, 200].find(b => b * t >= 70) || 500
  for (let x = Math.ceil((V.x - V.r) / buoc) * buoc; x < V.x + V.r; x += buoc) ra.push(`<path d="M${X(x)} 0V${S}" stroke="#fff" stroke-opacity=".09"/><text x="${X(x) + 3}" y="${S - 5}" font-size="12" fill="#9fb6c8">${x}</text>`)
  for (let z = Math.ceil((V.z - V.r) / buoc) * buoc; z < V.z + V.r; z += buoc) ra.push(`<path d="M0 ${Z(z)}H${S}" stroke="#fff" stroke-opacity=".09"/><text x="4" y="${Z(z) - 4}" font-size="12" fill="#9fb6c8">${z}</text>`)
  const thu = { da: 0, nha: 1, tuong: 2, do: 3, hom: 4, cay: 5 }, ds = A.trongVung(P, { x: V.x, z: V.z, r: V.r * 1.45 }).mon.filter(i => !['vao', 'rut'].includes(P.mon[i][0])).sort((a, b) => { const k = i => { const q = P.mau[P.mon[i][0]], w = q.khung; return (thu[q.nhom] ?? 6) * 1e6 - Math.min(9e5, (w[2] - w[0]) * (w[3] - w[1])) }; return k(a) - k(b) })
  const nhan = []
  for (const i of ds) {
    const m = P.mon[i], q = P.mau[m[0]], k = q.khung, v = A.vongMon(P, m), moi = doi.has(soGoc(i)) || soGoc(i) < 0, net = moi ? 'stroke="#fff" stroke-width="2.5"' : 'stroke="#0a1520" stroke-width=".8"'
    const mau = moi ? '#ff7d6b' : MAU[m[0]] || MAU[q.nhom] || MAU.do
    if (m[0] === 'linh' || m[0] === 'quai') ra.push(`<circle cx="${X(m[1])}" cy="${Z(m[2])}" r="${(1.6 * t).toFixed(1)}" fill="${mau}" ${net}/>`)
    else if (q.nhom === 'cay') ra.push(`<circle cx="${X(m[1])}" cy="${Z(m[2])}" r="${(Math.min(k[2] - k[0], k[3] - k[1]) * 0.4 * t).toFixed(1)}" fill="${mau}" fill-opacity="${moi ? 0.9 : 0.6}" ${net}/>`)
    else ra.push(`<path d="${q.hinh ? q.hinh.map(h => vong(Do.dat(h, m))).join('') : vong(v)}" fill="${mau}" fill-rule="evenodd" fill-opacity="${moi && Math.max(k[2] - k[0], k[3] - k[1]) > 30 ? 0.45 : q.nhom === 'nha' ? 0.75 : 0.95}" ${net}/>`)
    if (moi || (q.nhom !== 'cay' && q.nhom !== 'da' || t > 6) && Math.max(k[2] - k[0], k[3] - k[1]) * t > 15) nhan.push([X(m[1]), Z(m[2]), soGoc(i) < 0 ? 'mới' : String(soGoc(i)), moi])
  }
  for (const v of bong) ra.push(`<path d="${vong(v)}" fill="none" stroke="#ff7d6b" stroke-width="1.5" stroke-dasharray="6 4"/>`)
  for (const c of P.cua || []) ra.push(`<path d="M${X(c.a[0])} ${Z(c.a[1])}L${X(c.b[0])} ${Z(c.b[1])}" stroke="#6fdfcd" stroke-width="4"/>`)
  const da = []
  for (const [x, z, s, moi] of nhan.sort((a, b) => b[3] - a[3])) { const w = s.length * 7 + 6; if (x < 0 || z < 0 || x > S || z > S || da.some(d => Math.abs(d[0] - x) < (d[2] + w) / 2 && Math.abs(d[1] - z) < 15)) continue; da.push([x, z, w]); ra.push(chu(x, z, s, '#fff', moi ? '#a5301f' : '#0a1520b0', 11)) }
  for (const d of P.diem || []) { const x = X(d.x), z = Z(d.z); if (x > 0 && z > 0 && x < S && z < S) ra.push(d.loai === 'vao' || d.loai === 'rut' ? chu(x, z, d.ma, '#fff', d.loai === 'vao' ? '#1f8a5b' : '#2f6fd0') : chu(x, z, d.ten, '#ffe3ab', '#0a1520d8')) }
  for (const p of ph) { const x = X(p.x), z = Z(p.z); if (x > 0 && z > 0 && x < S && z < S) ra.push(`<circle cx="${x}" cy="${z}" r="13" fill="none" stroke="${p.muc === 'loi' ? '#ff7d6b' : '#f2b45a'}" stroke-width="3"/>`) }
  ra.push(`<path d="M${S - 20 - buoc * t} ${S - 24}H${S - 20}" stroke="#fff" stroke-width="3"/><text x="${S - 20}" y="${S - 30}" font-size="13" fill="#fff" text-anchor="end">${buoc} stud</text>`)
  if (ten) ra.push(`<rect width="${ten.length * 9.5 + 24}" height="32" fill="#0a1520e0"/><text x="12" y="21" font-size="16" font-weight="700" fill="#fff">${ch(ten)}</text>`)
  return ra.join('\n')
}
const boc = (w, h, o) => `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}" font-family="Segoe UI,Arial,sans-serif">${o}</svg>`

// PNG cần một trình duyệt: Playwright, hoặc Chrome hay Edge có sẵn trên máy. Không có thì giữ SVG.
async function luuAnh(svg, w, h, tep) {
  const goc = tep.replace(/\.(png|svg)$/i, ''), f = goc + '.svg', png = path.resolve(goc + '.png')
  fs.writeFileSync(f, svg)
  if (/\.svg$/i.test(tep)) return f
  const trang = `<!doctype html><meta charset="utf-8"><style>body{margin:0}svg{display:block}</style>${svg}`, xong = () => { fs.unlinkSync(f); return goc + '.png' }
  try {
    const b = await require('playwright').chromium.launch(), p = await b.newPage({ viewport: { width: w, height: h } })
    await p.setContent(trang); await p.screenshot({ path: png }); await b.close(); return xong()
  } catch { /* thử trình duyệt của máy */ }
  const E = process.env, ung = [E.CHROME, ...[E.ProgramFiles, E['ProgramFiles(x86)'], E.LOCALAPPDATA].filter(Boolean).flatMap(d => [path.join(d, 'Google/Chrome/Application/chrome.exe'), path.join(d, 'Microsoft/Edge/Application/msedge.exe')]), '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', '/usr/bin/google-chrome', '/usr/bin/chromium', '/opt/pw-browsers/chromium'].filter(x => x && fs.existsSync(x))
  if (ung.length) {
    const tam = fs.mkdtempSync(path.join(os.tmpdir(), 'ban-2d-')), t = path.join(tam, 'a.html')
    fs.writeFileSync(t, trang); fs.rmSync(png, { force: true })
    spawnSync(ung[0], ['--headless', '--disable-gpu', '--no-sandbox', '--hide-scrollbars', `--user-data-dir=${path.join(tam, 'u')}`, `--window-size=${w},${h}`, `--screenshot=${png}`, pathToFileURL(t).href], { timeout: 60000, stdio: 'ignore' })
    try { fs.rmSync(tam, { recursive: true, force: true }) } catch { /* trình duyệt còn giữ tệp */ }
    if (fs.existsSync(png)) return xong()
  }
  return f
}

// ---------- lệnh
async function xem(ma, x, z, r, tep) {
  const { P: P0, ket } = mo(ma), kq = sauTep(ma, P0), P = kq.P, V = { x: +x, z: +z, r: +r }
  if (![V.x, V.z, V.r].every(Number.isFinite) || V.r <= 0) throw Error('Cần: xem <mã> <x> <z> <bán kính> [ảnh.png]')
  const v = A.trongVung(P, V), ph = ket.phat_hien.filter(p => p.muc !== 'dat' && Math.hypot(p.x - V.x, p.z - V.z) <= V.r + 10)
  console.log(`${P.ten}, tâm ${so(V.x)}, ${so(V.z)}, bán kính ${so(V.r)} stud. Bản dữ liệu: ${A.dau(P0)}\n`)
  if (v.cum.length) console.log('Cụm: ' + v.cum.map(c => `${c.ma} (${c.ten})`).join(', '))
  if (v.nha.length) console.log('Nhà: ' + v.nha.map(n => `"${n}"`).join(', '))
  if (daDoi(kq)) console.log('Đã có thay đổi trong thay-doi.js. Cảnh báo dưới đây đo trên bản đang chạy trong game; đo lại bằng lệnh do.')
  for (const p of ph) console.log(`${p.muc === 'loi' ? 'LỖI' : 'Cần xem'}: ${p.ten} (${p.x}, ${p.z}): ${p.chu}`)
  console.log('\n' + A.bangMon(P, v.mon, kq.so))
  if (tep) console.log('\nẢnh: ' + await luuAnh(boc(1100, 1100, ve(P, V, 1100, { ph, ten: P.ten, soGoc: i => kq.so[i], doi: new Set(kq.doi) })), 1100, 1100, tep))
}
function mau(ma, tim = '') {
  const { P } = mo(ma), k = tim.toLowerCase()
  console.log('mẫu | tên | rộng × sâu | cao | chặn người')
  for (const [n, t] of Object.entries(P.mau)) if ((n + ' ' + (t.ten || '')).toLowerCase().includes(k)) console.log(`${n} | ${t.ten || ''} | ${so(t.khung[2] - t.khung[0])} × ${so(t.khung[3] - t.khung[1])} | ${so(t.cao)} | ${(t.chan || []).length || P.ma === 'can-cu' ? 'có' : 'không'}`)
}
const SO = [['Đất đi tới được (stud²)', k => k.dat_di_toi, 0], ['Điểm tới được', k => `${k.diem_toi_duoc}/${k.diem}`], ['Chuyến trung vị (stud)', k => k.chuyen_stud[1], 0], ['Chuyến trung vị (phút đi bộ)', k => k.chuyen_phut[1], 1], ['Đất ít ai cần tới (%)', k => k.dat_chet.phan_tram, 1], ['Độ lộ trung vị (stud)', k => k.do_lo.ban_kinh[1], 1], ['Túi đất kín', k => k.tui_dat_kin, 0]]
function soSanh(P0, cu, moi, cham) {
  const d = ['| Số đo | Trước | Sau |', '|---|---|---|'], f = (v, n) => typeof v === 'number' ? so(v, n) : v
  for (const [ten, g, n] of SO) { const a = g(cu.so), b = g(moi.so); if (a === undefined || a === '') continue; d.push(`| ${ten} | ${f(a, n)} | ${f(b, n)} |`) }
  for (const c of cu.so.cau || []) d.push(`| Chuyến qua ${c.ten.toLowerCase()} (%) | ${so(c.phan_tram)} | ${so((moi.so.cau.find(q => q.ten === c.ten) || {}).phan_tram)} |`)
  for (const v of cu.so.ghe || []) { const m = moi.so.ghe.find(q => q.ma === v.ma); if (m && Math.abs(m.phan_tram - v.phan_tram) >= 1) d.push(`| ${v.ten}: chuyến ghé (%) | ${so(v.phan_tram)} | ${so(m.phan_tram)} |`) }
  // ghép vấn đề trước và sau: cùng tên, cách nhau dưới 30 stud
  const con = moi.phat_hien.filter(p => p.muc !== 'dat'), het = []
  for (const p of cu.phat_hien.filter(p => p.muc !== 'dat')) { let t = -1, be = 30; con.forEach((q, i) => { const e = Math.hypot(q.x - p.x, q.z - p.z); if (q.ten === p.ten && e < be) { be = e; t = i } }); if (t < 0) het.push(p); else con.splice(t, 1) }
  const dong = p => `- ${p.muc === 'loi' ? '**LỖI** ' : ''}${p.ten} (${p.x}, ${p.z}): ${p.chu}`
  const c = cham.map(v => `- ${v.so < 0 ? 'món mới' : 'món ' + v.so} (${v.ten}) tại ${v.x}, ${v.z}: ${v.voi === -2 ? `${v.ten_voi === 'khối nền' ? 'chạm' : 'nằm trong'} ${v.ten_voi}` : `chạm món ${v.voi < 0 ? 'mới' : v.voi} (${v.ten_voi})`}`)
  return `# ${P0.ten}: trước là bản đang chạy trong game, sau là bản 2D hiện tại\n\n${d.join('\n')}\n\nDòng người và chuyến đi là mô phỏng, không phải số người chơi thật.\n\n## Vấn đề mất đi\n\n${het.map(dong).join('\n') || 'Không có.'}\n\n## Vấn đề mới\n\n${con.map(dong).join('\n') || 'Không có.'}\n\n## Món vừa đổi bị chạm\n\n${c.slice(0, 30).join('\n') || 'Không có.'}${c.length > 30 ? `\n- ... còn ${c.length - 30} chỗ` : ''}\n`
}
async function doLai(ma, tep) {
  const { P, ket } = mo(ma), kq = sauTep(ma, P)
  if (!daDoi(kq)) return console.log('thay-doi.js chưa đổi gì ở place này.')
  const cham = A.vaCham(kq, P)
  const moi = Do.doTatCa(kq.P), D = new Set(kq.doi)
  console.log(soSanh(P, ket, moi, cham))
  if (!tep) return
  const diem = [...kq.doi.map(i => P.mon[i]), ...kq.P.mon.filter((m, i) => kq.so[i] < 0 || D.has(kq.so[i]))], vg = diem.flatMap(m => A.vongMon(P, m)), xs = vg.filter((_, i) => i % 2 === 0), zs = vg.filter((_, i) => i % 2)
  if (!xs.length) for (const q of A.docTep(fs.readFileSync(TEP, 'utf8'))[ma].sua.flatMap(diemDat)) { xs.push(q[0]); zs.push(q[1]) }
  if (!xs.length) { xs.push(P.khung[0], P.khung[2]); zs.push(P.khung[1], P.khung[3]) }
  const V = { x: (Math.min(...xs) + Math.max(...xs)) / 2, z: (Math.min(...zs) + Math.max(...zs)) / 2 }
  V.r = Math.max(35, Math.max(Math.max(...xs) - Math.min(...xs), Math.max(...zs) - Math.min(...zs)) / 2 + 15)
  const S = 900, a = ve(P, V, S, { doi: D, ph: ket.phat_hien.filter(p => p.muc !== 'dat'), ten: 'Trước' }), b = ve(kq.P, V, S, { doi: D, soGoc: i => kq.so[i], bong: kq.doi.map(i => A.vongMon(P, P.mon[i])), ph: moi.phat_hien.filter(p => p.muc !== 'dat'), ten: 'Sau' })
  const cat = (x, o) => `<svg x="${x}" width="${S}" height="${S}">${o}</svg>`
  console.log('Ảnh: ' + await luuAnh(boc(2 * S + 12, S, `<rect width="100%" height="100%" fill="#fff"/>${cat(0, a)}${cat(S + 12, b)}`), 2 * S + 12, S, tep))
}
const LENH = { xem, mau, do: doLai }, [, , l, ...d] = process.argv
if (require.main === module) {
  if (!LENH[l]) { console.error('Lệnh: xem <mã> <x> <z> <bán kính> [ảnh.png] | mau <mã> [chữ] | do <mã> [ảnh.png]'); process.exit(2) }
  Promise.resolve().then(() => LENH[l](...d)).catch(e => { console.error('Không làm được: ' + e.message); process.exit(1) })
}
