// Bước giữ lại của Hồ Marlow 3: sau khi dọn, trả về những món phải để lại vì chúng đang làm một việc:
// cắt đường nhìn dọc đường dài quá ngưỡng, hoặc là chỗ nấp duy nhất quanh đó. Cùng cách tính với do.js.
//   node tools/ban-2d/marlow3_giu.js <vào.json> <ra.json>
// vào: { P, song: [0|1 từng món], phuc: [0|1 món được phép để lại], nap_xa: số stud, ban: bán kính kèm cây }
'use strict'
const fs = require('fs'), Do = require('./do.js')
const { P, song, phuc, nap_xa, ban, cap } = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'))
const L = new Do.Luoi(P, P.o), N = P.nguoi, W = L.w, H = L.h, n = L.n
const nhin = new Uint8Array(n), day = new Uint16Array(n), che = new Uint8Array(n), chan = new Uint8Array(n), nuoc = new Uint8Array(n), doi = new Uint8Array(n)
for (const v of P.doi_vung || []) L.to(v.flat(), k => { doi[k] ^= 1 })
for (const v of P.nuoc || []) L.to(v.flat(), k => { nuoc[k] ^= 1 })
const cau = new Uint8Array(n)
for (const q of P.cau || []) L.to([q.x - q.dai / 2, q.z - q.rong / 2, q.x + q.dai / 2, q.z - q.rong / 2, q.x + q.dai / 2, q.z + q.rong / 2, q.x - q.dai / 2, q.z + q.rong / 2], k => { cau[k] = 1 })
const day1 = (k, d) => { day[k] += d; for (const j of [k - 1, k + 1, k - W, k + W]) if (j >= 0 && j < n) day[j] += d } // ô và bốn ô kề: đúng điều kiện "cách vật che trong 1 stud" của do.js
for (let k = 0; k < n; k++) if (doi[k]) { nhin[k] = che[k] = chan[k] = 1 }
for (const t of P.doi || []) { const a = t, dx = a[2] - a[0], dz = a[3] - a[1], l = Math.hypot(dx, dz) || 1, w = Math.max(1.5, L.o * 1.5) / 2, nx = -dz / l * w, nz = dx / l * w; L.to([a[0] + nx, a[1] + nz, a[2] + nx, a[3] + nz, a[2] - nx, a[3] - nz, a[0] - nx, a[1] - nz], k => { nhin[k] = che[k] = chan[k] = 1 }) }
// ô của từng món: chặn nhìn, che khi ngồi, chặn người
const mon = P.mon.map((m, i) => {
  const q = P.mau[m[0]], a = new Set(), b = new Set(), c = new Set()
  if (q.lop) return null
  for (const [v, d, t] of q.chan || []) {
    const r = Do.dat(v, m), d2 = d + m[4], t2 = t + m[4]
    if (d2 < N.mat && t2 > N.mat) L.to(r, k => a.add(k))
    if (d2 < 1 && t2 >= N.mat_ngoi) L.to(r, k => b.add(k))
    if (t2 > N.buoc && d2 < N.cao) L.to(r, k => c.add(k))
  }
  if (q.nhin) L.to(Do.dat(q.nhin, m), k => a.add(k))
  return { a: [...a], b: [...b], c: [...c] }
})
const dem = new Uint16Array(n), demChe = new Uint16Array(n)
const bat = (i, d) => { const q = mon[i]; if (!q) return; for (const k of q.a) { dem[k] += d } for (const k of q.b) demChe[k] += d }
for (let i = 0; i < mon.length; i++) if (song[i]) bat(i, 1)
const xay = () => { day.fill(0); for (let k = 0; k < n; k++) if (nhin[k] || dem[k]) day1(k, 1) }
// ứng viên theo ô (đã nới một ô)
const uv = new Map()
for (let i = 0; i < mon.length; i++) if (!song[i] && phuc[i] && mon[i]) for (const k of mon[i].a) for (const j of [k, k - 1, k + 1, k - W, k + W]) { if (!uv.has(j)) uv.set(j, []); uv.get(j).push(i) }
const goc = []
const chia = (d, buoc) => { const r = []; let du = 0; for (let i = 1; i < d.length; i++) { const a = d[i - 1], b = d[i], l = Math.hypot(b[0] - a[0], b[1] - a[1]); let s = du; while (s < l) { r.push([a[0] + (b[0] - a[0]) * s / l, a[1] + (b[1] - a[1]) * s / l]); s += buoc } du = s - l } return r }
let chiaDeu = null
try { chiaDeu = Do.chiaDeu } catch { /* không xuất */ }
for (const q of P.duong) for (const p of (chiaDeu || chia)(q.diem, 20)) goc.push(p)
const NG = P.nguong.nhin[0]
function tiaVuot() {
  const ra = []
  for (const [x, z] of goc) for (let g = 0; g < 72; g++) {
    const a = 2 * Math.PI * g / 72, c = Math.cos(a), s = Math.sin(a)
    let r = 640
    for (let t = 3; t < 640; t += L.o) { const k = L.tai(x + c * t, z + s * t); if (k < 0 || day[k]) { r = t; break } }
    if (r <= NG + 2) continue
    let uot = 0
    for (let t = 2; t < r; t += 2) { const k = L.tai(x + c * t, z + s * t); if (k >= 0 && nuoc[k]) uot += 2 }
    if (uot > 25) continue
    ra.push([x, z, c, s, r])
  }
  return ra
}
const gan = i => { // cây để lại thì kèm hai cây gần nhất cũng đang bị bỏ, để thành một lùm
  const m = P.mon[i]
  if (cap[i] >= 0) return [i, cap[i]]
  if (P.mau[m[0]].nhom !== 'cay') return [i]
  const ds = []
  for (let j = 0; j < mon.length; j++) if (j !== i && !song[j] && phuc[j] === 1 && P.mau[P.mon[j][0]].nhom === 'cay') { const d = Math.hypot(P.mon[j][1] - m[1], P.mon[j][2] - m[2]); if (d <= ban && d > 9) ds.push([d, j]) }
  ds.sort((p, q) => p[0] - q[0])
  const ra = [i]
  for (const [, j] of ds) { if (ra.every(k => Math.hypot(P.mon[j][1] - P.mon[k][1], P.mon[j][2] - P.mon[k][2]) > 9)) ra.push(j); if (ra.length === 3) break }
  return ra
}
const them = []
xay()
let tia = tiaVuot(), dau = tia.length, vong = 0
while (tia.length && vong++ < 400) {
  const diem = new Map()
  for (const [x, z, c, s, r] of tia) {
    const thay = new Set()
    for (let t = 25; t < r; t += L.o) { const k = L.tai(x + c * t, z + s * t); const ds = k >= 0 && uv.get(k); if (ds) for (const i of ds) if (!song[i]) thay.add(i) }
    const co1 = [...thay].some(i => phuc[i] === 1)
    for (const i of thay) if (phuc[i] === 1 || !co1) diem.set(i, (diem.get(i) || 0) + (phuc[i] === 1 ? 1 : 0.2))
  }
  if (!diem.size) break
  let tot = -1, hay = -1
  for (const [i, d] of diem) { const v = d * (P.mau[P.mon[i][0]].nhom === 'cay' ? 1 : 1.15) + i * 1e-7; if (v > hay) { hay = v; tot = i } }
  for (const i of gan(tot)) { song[i] = 1; bat(i, 1); them.push(i) }
  xay(); tia = tiaVuot()
}
// chỗ nấp: không điểm đi được nào xa vật che (khi ngồi) quá nap_xa
const di = new Uint8Array(n)
{
  const tuong = new Uint8Array(n)
  for (let i = 0; i < mon.length; i++) if (song[i] && mon[i]) for (const k of mon[i].c) tuong[k] = 1
  const q = [L.tai(P.goc[0], P.goc[1])]; di[q[0]] = 1
  while (q.length) { const k = q.pop(); for (const j of [k - 1, k + 1, k - W, k + W]) { if (j < 0 || j >= n || di[j] || doi[j] || tuong[j] || (nuoc[j] && !cau[j])) continue; if (Math.abs(j % W - k % W) > 1) continue; di[j] = 1; q.push(j) } }
}
const mauDiem = []
for (let z = L.z0 + 4; z < P.khung[3]; z += 8) for (let x = L.x0 + 4; x < P.khung[2]; x += 8) { const k = L.tai(x, z); if (k >= 0 && di[k]) mauDiem.push(k) }
const cheO = () => { const d = new Uint8Array(n); for (let k = 0; k < n; k++) d[k] = che[k] || demChe[k] ? 1 : 0; return Do.khoangCach(d, W, H, L.o) }
let kc = cheO(), themNap = 0
const uvNap = [], thieu = []
for (let i = 0; i < mon.length; i++) if (!song[i] && phuc[i] === 1 && mon[i] && mon[i].b.length) uvNap.push(i)
for (let lan = 0; lan < 300; lan++) {
  let xa = 0, tai = -1
  for (const k of mauDiem) if (kc[k] > xa) { xa = kc[k]; tai = k }
  if (xa <= nap_xa) break
  const x = L.x0 + (tai % W + 0.5) * L.o, z = L.z0 + (Math.floor(tai / W) + 0.5) * L.o
  let tot = -1, be = Infinity
  for (const i of uvNap) if (!song[i] && cap[i] < 0) { const d = Math.hypot(P.mon[i][1] - x, P.mon[i][2] - z); if (d < be) { be = d; tot = i } }
  if (tot < 0 || be > nap_xa) { // không còn gì để lại quanh đây: đánh dấu để khỏi lặp
    mauDiem.splice(mauDiem.indexOf(tai), 1); thieu.push([x, z, +xa.toFixed(1)]); continue
  }
  for (const i of gan(tot)) { song[i] = 1; bat(i, 1); them.push(i); themNap++ }
  kc = cheO()
}
let xa = 0; for (const k of mauDiem) if (kc[k] > xa) xa = kc[k]
for (const t of thieu) if (t[2] > xa) xa = t[2]
xay(); tia = tiaVuot()
fs.writeFileSync(process.argv[3], JSON.stringify({ them, tia_dau: dau, tia_con: tia.map(t => [t[0], t[1], +(Math.atan2(t[3], t[2]) * 180 / Math.PI).toFixed(0), t[4]]), them_nap: themNap, nap_thieu: thieu, nap_xa_nhat: +xa.toFixed(1) }))
console.log(`đường nhìn quá ${NG}: ${dau} -> ${tia.length}; để lại ${them.length} món (${themNap} vì chỗ nấp); xa chỗ nấp nhất ${xa.toFixed(1)}`)
