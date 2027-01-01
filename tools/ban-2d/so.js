// So một lần đọc Studio (doc.luau) với bản 2D: món nào lệch, xoay, đổi cỡ, thiếu, thừa. Chạy được trong trình duyệt và bằng Node.
(function (goc, tao) {
  if (typeof module === 'object' && module.exports) module.exports = tao()
  else goc.SoStudio = tao()
})(typeof self !== 'undefined' ? self : this, function () {
  'use strict'
  // số TẠM, ghi trong phiếu GD5-BAN-2D
  const SAI = { xa: 0.1, goc: 0.5, co: 0.02 }
  const NEN = new Set(['Collision', 'Nen', 'Surface', 'Environment', 'Utility', 'Lighting', 'Interaction'])
  const lech = (a, b) => Math.abs(((a - b) % 360 + 540) % 360 - 180)
  const lam = (v, n = 3) => +v.toFixed(n)
  const quay = (x, z, g) => { const a = g * Math.PI / 180, c = Math.cos(a), s = Math.sin(a); return [x * c - z * s, x * s + z * c] }

  function so(P, doc) {
    if (doc.goc !== P.goc_map) throw Error(`Tệp này đọc từ ${doc.goc}, còn bản 2D là của ${P.goc_map}`)
    return P.neo ? theoMa(P, doc.khoi) : theoTen(P, doc.khoi)
  }
  const gop = (P, tong, lechs, thieu, thua) => ({ tong, khop: tong - lechs.length - thieu.length, lech: lechs.sort((a, b) => b.xa - a.xa), thieu, thua, sai: SAI })

  // Căn cứ: mỗi món có mã PlanId. Dựng lại phép dời của món từ 2 đến 3 khối neo.
  function theoMa(P, khoi) {
    const nhom = new Map(), lechs = [], thieu = [], thua = []
    for (const r of khoi) if (r[0]) { if (!nhom.has(r[0])) nhom.set(r[0], new Map()); nhom.get(r[0]).set(r[2], r) }
    P.mon.forEach((m, i) => {
      const n = nhom.get(m[6]), ten = P.mau[m[0]].ten, x = { mon: i, ten, x: m[1], z: m[2] }
      if (!n) return thieu.push(x)
      nhom.delete(m[6])
      const co = P.neo[i].filter(a => n.has(a[0]))
      if (!co.length) return lechs.push(Object.assign(x, { xa: 0, goc: 0, chu: 'Ruột món đã dựng lại, không còn khối để đối chiếu' }))
      // góc: trung vị độ lệch góc của các khối neo; vị trí: gốc món suy ra từ từng khối
      const g = co.map(a => ((n.get(a[0])[6] - a[3] - m[3]) % 360 + 540) % 360 - 180).sort((a, b) => a - b)[Math.floor(co.length / 2)]
      let dx = 0, dz = 0, xe = 0
      const o = co.map(a => { const r = n.get(a[0]), q = quay(a[1], a[2], m[3] + g); return [r[3] - q[0], r[5] - q[1]] })
      for (const q of o) { dx += q[0] / o.length; dz += q[1] / o.length }
      for (const q of o) xe = Math.max(xe, Math.hypot(q[0] - dx, q[1] - dz))
      const xa = Math.hypot(dx - m[1], dz - m[2]), thieuNeo = P.neo[i].length - co.length
      if (xa > SAI.xa || Math.abs(g) > SAI.goc || xe > SAI.xa || thieuNeo) lechs.push(Object.assign(x, { xa: lam(xa), goc: lam(g), sx: lam(dx), sz: lam(dz), chu: xe > SAI.xa ? 'Các khối trong món xê dịch so với nhau' : thieuNeo ? 'Món mất một số khối' : '' }))
    })
    for (const [k, n] of nhom) { const r = n.values().next().value; thua.push({ ten: k.slice(0, 8), x: lam(r[3]), z: lam(r[5]), so: n.size }) }
    return gop(P, P.mon.length, lechs, thieu, thua)
  }

  // Map trận: mỗi món là một khối mang tên mẫu. Ghép cặp gần nhất trước, cùng tên mới ghép.
  function theoTen(P, khoi) {
    const o = new Map(), lechs = [], thieu = [], thua = [], XA = 60
    khoi.forEach((r, i) => {
      if (NEN.has(r[1]) || r[2].startsWith('VaCham')) return
      if (!o.has(r[2])) o.set(r[2], [])
      o.get(r[2]).push(i)
    })
    const mon = new Map()
    P.mon.forEach((m, i) => { if (P.mau[m[0]].lop) return; if (!mon.has(m[0])) mon.set(m[0], []); mon.get(m[0]).push(i) })
    for (const [ten, ds] of mon) {
      const co = o.get(ten) || [], cap = [], a = new Set(ds), b = new Set(co)
      for (const xaNhat of [0.05, XA]) { // lượt đầu ghép các món đúng chỗ cho nhanh
        cap.length = 0
        const luoi = new Map()
        for (const j of b) { const k = Math.floor(khoi[j][3] / XA) + ',' + Math.floor(khoi[j][5] / XA); if (!luoi.has(k)) luoi.set(k, []); luoi.get(k).push(j) }
        for (const i of a) {
          const m = P.mon[i], p = Math.floor(m[1] / XA), q = Math.floor(m[2] / XA)
          for (let u = p - 1; u <= p + 1; u++) for (let v = q - 1; v <= q + 1; v++) for (const j of luoi.get(u + ',' + v) || []) {
            const d = Math.hypot(khoi[j][3] - m[1], khoi[j][5] - m[2])
            if (d <= xaNhat) cap.push([d + Math.abs(khoi[j][4] - m[4] - P.san) * 0.5 + lech(khoi[j][6], m[3]) * 1e-4, i, j])
          }
        }
        cap.sort((x, y) => x[0] - y[0])
        for (const [, i, j] of cap) {
          if (!a.has(i) || !b.has(j)) continue
          a.delete(i); b.delete(j)
          const m = P.mon[i], r = khoi[j], t = P.mau[ten], xa = Math.hypot(r[3] - m[1], r[5] - m[2]), g = lech(r[6], m[3]), y = Math.abs(r[4] - m[4] - P.san)
          const k = t.khung, w = Math.max(Math.abs(r[7] - k[2] + k[0]), Math.abs(r[9] - (k[3] - k[1]) * (m[6] > 0 ? m[6] : 1)))
          if (xa > SAI.xa || g > SAI.goc || y > SAI.xa || w > SAI.co) lechs.push({ mon: i, ten, x: m[1], z: m[2], xa: lam(xa), goc: lam(g), cao: lam(y), co: lam(w), sx: r[3], sz: r[5], chu: '' })
        }
      }
      for (const i of a) thieu.push({ mon: i, ten, x: P.mon[i][1], z: P.mon[i][2] })
      o.set(ten, [...b])
    }
    for (const [ten, ds] of o) for (const j of ds) thua.push({ ten, x: khoi[j][3], z: khoi[j][5], so: 1 })
    return gop(P, P.mon.filter(m => !P.mau[m[0]].lop).length, lechs, thieu, thua)
  }
  return { so, SAI }
})
