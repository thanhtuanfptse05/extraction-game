// Phương án sửa bản 2D: áp danh sách thay đổi lên một place, tìm món chạm nhau, liệt kê vùng, đọc và ghi thay-doi.js.
// Chạy được trong trình duyệt và bằng Node. Cách viết từng thay đổi: đầu tệp thay-doi.js.
(function (goc, tao) {
  if (typeof module === 'object' && module.exports) module.exports = tao(require('./do.js'))
  else goc.PhuongAn = tao(goc.DoBoCuc)
})(typeof self !== 'undefined' ? self : this, function (Do) {
  'use strict'
  const lam = (v, n = 2) => +v.toFixed(n), goc360 = a => lam(((a % 360) + 360) % 360, 3) % 360
  const quay = (x, z, g) => { const a = g * Math.PI / 180, c = Math.cos(a), s = Math.sin(a); return [x * c - z * s, x * s + z * c] }
  const trong = (v, x, z) => { let t = false; for (let i = 0, j = v.length - 2; i < v.length; j = i, i += 2) if (v[i + 1] > z !== v[j + 1] > z && x < (v[j] - v[i]) * (z - v[i + 1]) / (v[j + 1] - v[i + 1]) + v[i]) t = !t; return t }
  const trongNhieu = (ds, x, z) => ds.reduce((t, r) => t !== trong(r.flat(), x, z), false)
  const vongMon = (P, m) => { const k = P.mau[m[0]].khung; return Do.dat([k[0], k[1], k[2], k[1], k[2], k[3], k[0], k[3]], m) }

  // Dấu của bộ dữ liệu: số thứ tự món chỉ đúng với đúng bản đó.
  function dau(P) { let h = 0x811c9dc5; for (const c of JSON.stringify(P.mon)) h = Math.imul(h ^ c.charCodeAt(0), 0x01000193) >>> 0; return h.toString(16).padStart(8, '0') }

  // pa: { place, ban, ten, y_do, sua: [...] } -> { P, so: số gốc của từng món (-1 là món thêm), doi: số gốc các món đã đổi }
  function apDung(P0, pa) {
    if (pa.place !== P0.ma) throw Error(`Thay đổi này của ${pa.place}, không phải ${P0.ma}`)
    if (pa.ban !== dau(P0)) throw Error(`Thay đổi viết cho bản dữ liệu ${pa.ban}, bản hiện tại là ${dau(P0)}. Xem lại số món rồi sửa dòng đó`)
    if (!Array.isArray(pa.sua) || !pa.sua.length) throw Error('Chưa có thay đổi nào trong "sua"')
    const P = JSON.parse(JSON.stringify(P0)), xoa = new Set(), doi = new Map(), them = []
    const cua = i => { if (!Number.isInteger(i) || !P0.mon[i]) throw Error(`Không có món số ${i}`); if (xoa.has(i)) throw Error(`Món ${i} đã xóa ở dòng trước`); return i }
    const so = (v, t) => { if (!Number.isFinite(v)) throw Error(`${t} phải là số`); return v }
    // điểm đứng đi theo món nhỏ nhất chứa nó (căn cứ); map trận thì đi theo cụm hay nhà
    const theo = P0.vai === 'can-cu' ? P0.diem.map(d => { let tot = -1, be = Infinity; P0.mon.forEach((m, i) => { const k = P0.mau[m[0]].khung, s = (k[2] - k[0]) * (k[3] - k[1]); if (s < be && trong(vongMon(P0, m), d.x, d.z)) { be = s; tot = i } }); return tot }) : null
    pa.sua.forEach((s, n) => {
      try {
        if (s.them) {
          const [k, x, z, g = 0, y = 0] = s.them
          if (!P.mau[k]) throw Error(`không có mẫu ${k}`)
          them.push([k, so(x, 'x'), so(z, 'z'), so(g, 'góc'), so(y, 'cao độ'), -1]); return
        }
        if (s.xoa) { for (const i of [].concat(s.xoa)) { cua(i); xoa.add(i); doi.set(i, n) } return }
        let ds, thuoc = null // thuoc(x, z, mục): mục đi kèm có thuộc nhóm đang dời không
        if (s.mon !== undefined) ds = [].concat(s.mon).map(cua)
        else if (s.cum) {
          const c = P.cum.findIndex(c => c.ma === s.cum || c.ten === s.cum)
          if (c < 0) throw Error(`không có cụm ${s.cum}`)
          const C = P.cum[c]; ds = P.mon.map((m, i) => m[5] === c && !xoa.has(i) ? i : -1).filter(i => i >= 0)
          const ten = t => (t || '').startsWith(C.ma + ' ') || t === C.ten
          thuoc = (x, z, v) => v.ma === C.ma || ten(v.ten)
        } else if (s.nha) {
          const v = (P.phong || []).filter(p => p.ten.split(' / ')[0] === s.nha).map(p => p.vong)
          if (!v.length) throw Error(`không có nhà ${s.nha}`)
          const o = (x, z) => v.some(r => { let a = 0, b = 0; for (let i = 0; i < r.length; i += 2) { a += r[i] / (r.length / 2); b += r[i + 1] / (r.length / 2) } return trong(r.map((q, i) => { const g = i % 2 ? b : a, d = Math.hypot(r[i - i % 2] - a, r[i - i % 2 + 1] - b); return g + (q - g) * (1 + 2 / d) }), x, z) })
          ds = P.mon.map((m, i) => !xoa.has(i) && o(m[1], m[2]) ? i : -1).filter(i => i >= 0)
          thuoc = (x, z, t) => t.ten ? t.ten.split(' / ')[0] === s.nha : o(x, z)
        } else throw Error('cần một trong: mon, cum, nha, xoa, them')
        if (!ds.length) throw Error('không có món nào')
        const M = ds.map(i => P.mon[i]), hop = [Math.min(...M.map(m => m[1])), Math.min(...M.map(m => m[2])), Math.max(...M.map(m => m[1])), Math.max(...M.map(m => m[2]))]
        const tam = s.quanh || (ds.length === 1 ? [M[0][1], M[0][2]] : [(hop[0] + hop[2]) / 2, (hop[1] + hop[3]) / 2])
        const don = ds.length === 1 && !s.cum && !s.nha
        if ((s.x !== undefined || s.z !== undefined || s.goc !== undefined) && !don) throw Error('x, z, goc chỉ dùng cho một món; nhiều món thì dùng dx, dz, xoay')
        const xoay = s.goc !== undefined ? so(s.goc, 'goc') - M[0][3] : so(s.xoay || 0, 'xoay')
        const dx = s.x !== undefined ? so(s.x, 'x') - M[0][1] : so(s.dx || 0, 'dx'), dz = s.z !== undefined ? so(s.z, 'z') - M[0][2] : so(s.dz || 0, 'dz')
        if (!dx && !dz && !(xoay % 360)) throw Error('dòng này không đổi gì')
        const moi = (x, z) => { const q = quay(x - tam[0], z - tam[1], xoay); return [lam(q[0] + tam[0] + dx, 4), lam(q[1] + tam[1] + dz, 4)] }
        const vong = r => { const k = []; for (let i = 0; i < r.length; i += 2) k.push(...moi(r[i], r[i + 1])); return k }
        const S = new Set(ds)
        for (const i of ds) { const m = P.mon[i]; [m[1], m[2]] = moi(m[1], m[2]); m[3] = goc360(m[3] + xoay); doi.set(i, n) }
        P.moc.forEach(c => { if (c.mon !== undefined ? S.has(c.mon) : thuoc && thuoc(c.x, c.z, { ten: c.ten, la: 'moc' })) [c.x, c.z] = moi(c.x, c.z) })
        if (theo) P.diem.forEach((d, j) => { if (S.has(theo[j])) [d.x, d.z] = moi(d.x, d.z) })
        if (thuoc) {
          for (const c of P.cua || []) if (thuoc(c.a[0], c.a[1], c)) { c.a = moi(...c.a); c.b = moi(...c.b) }
          for (const p of P.phong || []) if (thuoc(p.vong[0], p.vong[1], p)) p.vong = vong(p.vong)
          for (const c of P.cum) if (s.cum && (c.ma === s.cum || c.ten === s.cum) && c.vung) c.vung = c.vung.map(vong)
          for (const d of P.diem) {
            const ca = s.cum && thuoc(d.x, d.z, d)
            if (ca) [d.x, d.z] = moi(d.x, d.z)
            for (const k of ['hom', 'linh']) for (const h of d[k] || []) if (ca || s.nha && thuoc(h[0], h[1], {})) [h[0], h[1]] = moi(h[0], h[1])
          }
        }
      } catch (e) { throw Error(`Dòng ${n + 1} của "sua": ${e.message}`) }
    })
    // bỏ món đã xóa, nối món thêm; số gốc giữ trong "so"
    const giu = P.mon.map((_, i) => i).filter(i => !xoa.has(i)), ve = new Map(giu.map((i, k) => [i, k]))
    for (const k of ['khoi', 'neo']) if (P[k]) P[k] = [...giu.map(i => P[k][i]), ...them.map(() => [])]
    P.mon = [...giu.map(i => P.mon[i]), ...them.map(m => m.slice())]
    P.moc = P.moc.filter(c => c.mon === undefined || ve.has(c.mon)).map(c => c.mon === undefined ? c : Object.assign(c, { mon: ve.get(c.mon) }))
    return { P, so: [...giu, ...them.map(() => -1)], doi: [...doi.keys()], nhom: doi }
  }

  // ---------- món vừa đổi chạm vào món khác, rơi xuống nước hay vào đồi
  function cat(a, b) {
    const n = a.length, m = b.length
    for (let i = 0; i < n; i += 2) {
      const x1 = a[i], z1 = a[i + 1], x2 = a[(i + 2) % n], z2 = a[(i + 3) % n]
      for (let j = 0; j < m; j += 2) {
        const x3 = b[j], z3 = b[j + 1], x4 = b[(j + 2) % m], z4 = b[(j + 3) % m], d = (x2 - x1) * (z4 - z3) - (z2 - z1) * (x4 - x3)
        if (Math.abs(d) < 1e-9) continue
        const t = ((x3 - x1) * (z4 - z3) - (z3 - z1) * (x4 - x3)) / d, u = ((x3 - x1) * (z2 - z1) - (z3 - z1) * (x2 - x1)) / d
        if (t >= 0 && t <= 1 && u >= 0 && u <= 1) return true
      }
    }
    return trong(a, b[0], b[1]) || trong(b, a[0], a[1])
  }
  const CHAM = 0.1 // stud, TẠM: lún vào nhau chưa tới mức này thì coi như chỉ kề nhau
  function co(v, d) { let x = 0, z = 0; const n = v.length / 2; for (let i = 0; i < v.length; i += 2) { x += v[i] / n; z += v[i + 1] / n } return v.map((q, i) => { const g = i % 2 ? z : x, r = Math.hypot(v[i - i % 2] - x, v[i - i % 2 + 1] - z) || 1; return g + (q - g) * Math.max(0.05, 1 - d * 1.5 / r) }) }
  // Cặp nào ở bản gốc đã chạm sẵn (bậc thềm lún vào tường, đồ kê sát) thì không báo lại.
  function vaCham(kq, P0) {
    const cu = new Set(capCham(Object.assign({}, kq, { P: P0, so: P0.mon.map((_, i) => i) }), P0).map(v => v.khoa))
    return capCham(kq, P0).filter(v => !cu.has(v.khoa)).map(({ khoa, ...v }) => v).filter((v, i, d) => d.findIndex(u => u.so === v.so && u.voi === v.voi && u.ten_voi === v.ten_voi && u.x === v.x) === i)
  }
  function capCham(kq, P0) {
    const { P, so, nhom } = kq, dau = P.mon.reduce((n, m, i) => n + (P.khoi && (P.khoi[i] || []).length ? P.khoi[i].length : (P.mau[m[0]].chan || []).length), 0), vat = Do.vatChan(P).map((v, i) => Object.assign(v, { n: i - dau })).filter(v => v.t > 0.3), ra = [], da = new Set()
    const hop = v => { let a = 1e9, b = 1e9, c = -1e9, d = -1e9; for (let i = 0; i < v.length; i += 2) { a = Math.min(a, v[i]); c = Math.max(c, v[i]); b = Math.min(b, v[i + 1]); d = Math.max(d, v[i + 1]) } return [a, b, c, d] }
    const nhan = m => so[m] < 0 ? 'moi' + m : so[m], H = vat.map(v => hop(v.v)), moi = m => m >= 0 && (so[m] < 0 || nhom.has(so[m])), nh = m => m < 0 ? -2 : so[m] < 0 ? -10 - m : nhom.has(so[m]) ? nhom.get(so[m]) : -1
    vat.forEach((a, i) => {
      if (!moi(a.m)) return
      const nho = co(a.v, CHAM)
      vat.forEach((b, j) => {
        if (i === j || a.m === b.m || nh(a.m) === nh(b.m) || moi(b.m) && b.m < a.m || H[i][0] > H[j][2] || H[j][0] > H[i][2] || H[i][1] > H[j][3] || H[j][1] > H[i][3]) return
        if (Math.min(a.t, b.t) - Math.max(a.d, b.d) < 0.3) return
        const k = nhan(a.m) + '|' + (b.m < 0 ? 'nen' + b.n : nhan(b.m))
        if (da.has(k) || !cat(nho, b.v)) return
        da.add(k); ra.push({ khoa: k, so: so[a.m], ten: P.mon[a.m][0], voi: b.m < 0 ? -2 : so[b.m], ten_voi: b.m < 0 ? 'khối nền' : P.mon[b.m][0], x: lam(P.mon[a.m][1]), z: lam(P.mon[a.m][2]) })
      })
    })
    P.mon.forEach((m, k) => {
      if (!moi(k) || ['cay', 'da'].includes(P.mau[m[0]].nhom)) return
      const c = so[k] < 0 ? null : P0.mon[so[k]]
      for (const [ds, ten] of [[P.nuoc || [], 'nước'], [P.doi_vung || [], 'đồi']]) if (ds.length && trongNhieu(ds, m[1], m[2]) && !(c && trongNhieu(ds, c[1], c[2]))) ra.push({ khoa: k + ten, so: so[k], ten: m[0], voi: -2, ten_voi: ten, x: lam(m[1]), z: lam(m[2]) })
    })
    return ra
  }

  // ---------- liệt kê vùng
  function trongVung(P, V) {
    const g = (x, z) => Math.hypot(x - V.x, z - V.z) <= V.r
    return {
      mon: P.mon.map((m, i) => i).filter(i => { const m = P.mon[i], v = vongMon(P, m); return g(m[1], m[2]) || trong(v, V.x, V.z) || [0, 2, 4, 6].some(k => g(v[k], v[k + 1])) }),
      nha: [...new Set((P.phong || []).filter(p => g((p.vong[0] + p.vong[4]) / 2, (p.vong[1] + p.vong[5]) / 2)).map(p => p.ten.split(' / ')[0]))],
      cum: (P.vai === 'can-cu' ? [] : P.cum).filter(c => (P.diem || []).some(d => d.ma === c.ma && Math.hypot(d.x - V.x, d.z - V.z) < V.r + 60)),
    }
  }
  const dongMon = (P, i, so) => { const m = P.mon[i], t = P.mau[m[0]], k = t.khung; return `${so ? so[i] < 0 ? 'mới' : so[i] : i} | ${t.ten && t.ten !== m[0] ? `${t.ten} (${m[0]})` : m[0]} | ${lam(m[1])} | ${lam(m[2])} | ${lam(m[3], 1)} | ${lam(k[2] - k[0], 1)} × ${lam(k[3] - k[1], 1)} | ${lam(t.cao, 1)}` }
  function bangMon(P, ds, so) {
    const quan = ds.filter(i => !['cay', 'da'].includes(P.mau[P.mon[i][0]].nhom)), phu = ds.filter(i => !quan.includes(i))
    return ['số | món | x | z | góc | rộng × sâu | cao', ...[...quan, ...phu].map(i => dongMon(P, i, so))].join('\n')
  }
  // ---------- tệp thay-doi.js: phần chữ ở đầu giữ nguyên, phần dữ liệu viết lại mỗi thay đổi một dòng
  function docTep(chu) { const w = {}; new Function('window', chu)(w); if (!w.THAY_DOI) throw Error('thay-doi.js không có window.THAY_DOI'); return w.THAY_DOI }
  function ghiTep(chu, ma, ban, sua) {
    const t = docTep(chu), i = chu.indexOf('window.THAY_DOI')
    t[ma] = { ban, sua }
    return chu.slice(0, i) + 'window.THAY_DOI = {\n' + Object.entries(t).map(([k, v]) => `  ${JSON.stringify(k)}: { "ban": ${JSON.stringify(v.ban)}, "sua": [\n${v.sua.map(s => '    ' + JSON.stringify(s) + ',\n').join('')}  ] },\n`).join('') + '}\n'
  }
  return { dau, apDung, vaCham, trongVung, bangMon, vongMon, docTep, ghiTep, goc360 }
})
