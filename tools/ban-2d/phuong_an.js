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

  // ---------- đất: đường, nước, đồi, ranh, đường tuần
  const LOP_DAT = { duong: ['duong'], nuoc: ['nuoc', 'nuoc_them', 'bien'], doi: ['doi_vung', 'doi_them', 'doi', 'bien'], ranh: ['bien'], tuan: ['tuan'] }
  // mỗi điểm của một lớp: f([x, z]) trả về chỗ mới. Đoạn tường vô hình và chân đồi ghi [x1, z1, x2, z2, ...].
  function moiDiem(P, khoa, f) {
    for (const v of P[khoa] || []) {
      if (khoa === 'bien' || khoa === 'doi') { const a = f([v[0], v[1]]), b = f([v[2], v[3]]); if (a) [v[0], v[1]] = a; if (b) [v[2], v[3]] = b } else for (const q of v.diem || v) { const a = f(q); if (a) [q[0], q[1]] = a }
    }
  }
  const ganDoan = (x, z, a, b) => { const u = b[0] - a[0], v = b[1] - a[1], t = Math.max(0, Math.min(1, ((x - a[0]) * u + (z - a[1]) * v) / (u * u + v * v || 1))); return Math.hypot(x - a[0] - u * t, z - a[1] - v * t) }
  const ganVong = (r, x, z) => r.reduce((m, q, i) => Math.min(m, ganDoan(x, z, q, r[(i + 1) % r.length])), Infinity)
  function suaDat(P, s) { // một dòng về đất; trả về false nếu dòng này không nói về đất
    const so = (v, t) => { if (!Number.isFinite(v)) throw Error(`${t} phải là số`); return v }
    const ds = (v, n) => { if (!Array.isArray(v) || v.length < n || !v.every(q => Array.isArray(q) && q.length === 2 && q.every(Number.isFinite))) throw Error(`cần ít nhất ${n} điểm [x, z]`); return v.map(q => q.slice()) }
    const tim = (loai, chu) => {
      const [x, z] = ds([s['xoa_' + loai]], 1)[0]
      for (const k of LOP_DAT[loai].slice(0, 2)) { const i = (P[k] || []).findIndex(r => trong(r.flat(), x, z)); if (i >= 0) { const r = P[k].splice(i, 1)[0]; return r } }
      throw Error(`không có ${chu} nào ở ${x}, ${z}`)
    }
    const keDoan = (r, cao) => r.map((q, i) => { const k = r[(i + 1) % r.length]; return cao === undefined ? [...q, ...k] : [...q, ...k, cao] })
    const boQuanh = (khoa, r, xa) => { P[khoa] = (P[khoa] || []).filter(v => { const x = (v[0] + v[2]) / 2, z = (v[1] + v[3]) / 2; return !(ganVong(r, x, z) < xa || khoa === 'doi' && trong(r.flat(), x, z)) }) }
    if (s.keo) {
      const lop = LOP_DAT[s.keo]
      if (!lop || !lop.some(k => P[k])) throw Error(`không kéo được "${s.keo}" ở map này; dùng được: ${Object.keys(LOP_DAT).filter(k => LOP_DAT[k].some(q => P[q])).join(', ')}`)
      const a = ds([s.tai], 1)[0], b = ds([s.toi], 1)[0], R = Math.max(1.5, so(s.r === undefined ? 1.5 : s.r, 'r')), dx = b[0] - a[0], dz = b[1] - a[1]
      let n = 0
      // mềm dần ra mép vùng kéo; điểm trùng chỗ kéo đi đủ quãng
      const f = q => { const d = Math.hypot(q[0] - a[0], q[1] - a[1]) / R; if (d >= 1) return null; n++; const g = (1 - d * d) ** 2; return [lam(q[0] + dx * g, 3), lam(q[1] + dz * g, 3)] }
      for (const k of lop) moiDiem(P, k, f)
      if (!n) throw Error(`không có điểm nào của "${s.keo}" trong ${R} stud quanh ${a.join(', ')}`)
    } else if (s.them_duong) {
      const d = s.them_duong; if (!d.ten || P.duong.some(q => q.ten === d.ten)) throw Error('đường mới cần một tên chưa dùng')
      if (so(d.rong, 'rong') <= 0) throw Error('rong phải lớn hơn 0')
      P.duong.push({ ten: d.ten, loai: d.loai || (d.rong >= 12 ? 'main' : 'walk'), rong: d.rong, diem: ds(d.diem, 2) })
    } else if (s.duong || s.xoa_duong) {
      const i = P.duong.findIndex(q => q.ten === (s.duong || s.xoa_duong)); if (i < 0) throw Error(`không có đường ${s.duong || s.xoa_duong}`)
      if (s.xoa_duong) P.duong.splice(i, 1)
      else { if (s.rong !== undefined) { if (so(s.rong, 'rong') <= 0) throw Error('rong phải lớn hơn 0'); P.duong[i].rong = s.rong } if (s.diem) P.duong[i].diem = ds(s.diem, 2) }
    } else if (s.them_nuoc) { const r = ds(s.them_nuoc, 3); (P.nuoc_them = P.nuoc_them || []).push(r); P.bien = [...(P.bien || []), ...keDoan(r)] } else if (s.them_doi) {
      const r = ds(s.them_doi, 3); (P.doi_them = P.doi_them || []).push(r); P.doi = [...(P.doi || []), ...keDoan(r, so(s.cao === undefined ? 20 : s.cao, 'cao'))]; P.bien = [...(P.bien || []), ...keDoan(r)]
    } else if (s.xoa_nuoc) boQuanh('bien', tim('nuoc', 'nước'), 4)
    else if (s.xoa_doi) { const r = tim('doi', 'đồi'); boQuanh('doi', r, 4); boQuanh('bien', r, 4) } else return false
    return true
  }

  // cửa đi theo tường có cửa, phòng theo sàn, mốc theo đúng món cao nhất, cầu theo nhịp cầu: dời món nào thì phần đó đi theo
  const buoc = new WeakMap()
  function gan(P0) {
    if (buoc.has(P0)) return buoc.get(P0)
    const gn = (x, z, loc, xa) => { let t = -1; P0.mon.forEach((m, i) => { if (!loc.test(m[0])) return; const d = Math.hypot(m[1] - x, m[2] - z); if (d < xa) { xa = d; t = i } }); return t }
    const B = {
      cua: (P0.cua || []).map(c => gn((c.a[0] + c.b[0]) / 2, (c.a[1] + c.b[1]) / 2, /wall_(.*_)?(door|bay)$/, 2)),
      phong: (P0.phong || []).map(p => { const x = (p.vong[0] + p.vong[4]) / 2, z = (p.vong[1] + p.vong[5]) / 2; let t = -1, be = Infinity; P0.mon.forEach((m, i) => { if (!/^f?floor/.test(m[0])) return; const k = P0.mau[m[0]].khung, s = (k[2] - k[0]) * (k[3] - k[1]); if (s < be && trong(vongMon(P0, m), x, z)) { be = s; t = i } }); return t }),
      moc: P0.moc.map(c => c.mon !== undefined ? -1 : gn(c.x, c.z, /^(?!hom_|linh|quai|vao|rut)/, 0.1)),
      cau: (P0.cau || []).map(c => gn(c.x, c.z, /^bridge$/, c.dai / 2)),
    }
    buoc.set(P0, B)
    return B
  }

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
    const B = gan(P0), dat = new Set(), lopMon = P0.mon.some(m => m[7])
    pa.sua.forEach((s, n) => {
      try {
        if (suaDat(P, s)) { dat.add(n); return }
        if (s.them) {
          const [k, x, z, g = 0, y = 0] = s.them
          if (!P.mau[k]) throw Error(`không có mẫu ${k}`)
          // hòm, lính, quái mới thuộc khu gần nhất
          let c = -1, xa = 200
          if (P.mau[k].lop && !['vao', 'rut'].includes(k)) P0.diem.forEach(d => { const i = P.cum.findIndex(q => q.ma === d.ma), e = Math.hypot(d.x - x, d.z - z); if (i >= 0 && e < xa) { xa = e; c = i } })
          them.push([k, so(x, 'x'), so(z, 'z'), so(g, 'góc'), so(y, 'cao độ'), c]); if (P.mau[k].lop) them[them.length - 1].push(null, P.mau[k].cap ? { cap: P.mau[k].cap } : {}); return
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
          ds = P.mon.map((m, i) => !xoa.has(i) && !['vao', 'rut'].includes(m[0]) && o(m[1], m[2]) ? i : -1).filter(i => i >= 0)
          thuoc = (x, z, t) => t.ten ? t.ten.split(' / ')[0] === s.nha : o(x, z)
        } else throw Error('cần một trong: mon, cum, nha, xoa, them, keo, them_duong, duong, xoa_duong, them_nuoc, xoa_nuoc, them_doi, xoa_doi')
        if (!ds.length) throw Error('không có món nào')
        const M = ds.map(i => P.mon[i]), hop = [Math.min(...M.map(m => m[1])), Math.min(...M.map(m => m[2])), Math.max(...M.map(m => m[1])), Math.max(...M.map(m => m[2]))]
        const tam = s.quanh || (ds.length === 1 ? [M[0][1], M[0][2]] : [(hop[0] + hop[2]) / 2, (hop[1] + hop[3]) / 2])
        const don = ds.length === 1 && !s.cum && !s.nha
        if ((s.x !== undefined || s.z !== undefined || s.goc !== undefined) && !don) throw Error('x, z, goc chỉ dùng cho một món; nhiều món thì dùng dx, dz, xoay')
        const xoay = s.goc !== undefined ? so(s.goc, 'goc') - M[0][3] : so(s.xoay || 0, 'xoay')
        const dx = s.x !== undefined ? so(s.x, 'x') - M[0][1] : so(s.dx || 0, 'dx'), dz = s.z !== undefined ? so(s.z, 'z') - M[0][2] : so(s.dz || 0, 'dz')
        if ((s.y !== undefined || s.mau !== undefined) && !don) throw Error('y, mau chỉ dùng cho một món')
        if (s.mau !== undefined) { const m = P.mon[ds[0]]; if (!P.mau[s.mau]) throw Error(`không có mẫu ${s.mau}`); if (!!P.mau[s.mau].lop !== !!P.mau[m[0]].lop) throw Error('chỉ đổi hòm sang hòm, đồ sang đồ'); m[0] = s.mau; if (P.mau[s.mau].cap) m[7] = { cap: P.mau[s.mau].cap } }
        if (s.y !== undefined) P.mon[ds[0]][4] = so(s.y, 'y')
        if (!dx && !dz && !(xoay % 360)) { if (s.y === undefined && s.mau === undefined) throw Error('dòng này không đổi gì'); doi.set(ds[0], n); return }
        const moi = (x, z) => { const q = quay(x - tam[0], z - tam[1], xoay); return [lam(q[0] + tam[0] + dx, 4), lam(q[1] + tam[1] + dz, 4)] }
        const vong = r => { const k = []; for (let i = 0; i < r.length; i += 2) k.push(...moi(r[i], r[i + 1])); return k }
        const S = new Set(ds)
        for (const i of ds) { const m = P.mon[i]; [m[1], m[2]] = moi(m[1], m[2]); m[3] = goc360(m[3] + xoay); doi.set(i, n) }
        P.moc.forEach((c, j) => { if (B.moc[j] < 0) if (c.mon !== undefined ? S.has(c.mon) : thuoc && thuoc(c.x, c.z, { ten: c.ten, la: 'moc' })) [c.x, c.z] = moi(c.x, c.z) })
        if (theo) P.diem.forEach((d, j) => { if (S.has(theo[j])) [d.x, d.z] = moi(d.x, d.z) })
        if (thuoc) {
          ;(P.cua || []).forEach((c, j) => { if (B.cua[j] < 0 && thuoc(c.a[0], c.a[1], c)) { c.a = moi(...c.a); c.b = moi(...c.b) } })
          ;(P.phong || []).forEach((p, j) => { if (B.phong[j] < 0 && thuoc(p.vong[0], p.vong[1], p)) p.vong = vong(p.vong) })
          for (const c of P.cum) if (s.cum && (c.ma === s.cum || c.ten === s.cum) && c.vung) c.vung = c.vung.map(vong)
          for (const d of P.diem) {
            const ca = s.cum && thuoc(d.x, d.z, d)
            if (ca) [d.x, d.z] = moi(d.x, d.z)
            if (!lopMon) for (const k of ['hom', 'linh']) for (const h of d[k] || []) if (ca || s.nha && thuoc(h[0], h[1], {})) [h[0], h[1]] = moi(h[0], h[1])
          }
        }
      } catch (e) { throw Error(`Dòng ${n + 1} của "sua": ${e.message}`) }
    })
    // phần đi theo món
    const theoMon = i => { const a = P0.mon[i], b = P.mon[i]; return (x, z) => { const q = quay(x - a[1], z - a[2], b[3] - a[3]); return [lam(q[0] + b[1], 3), lam(q[1] + b[2], 3)] } }
    for (const k of ['cua', 'phong', 'moc', 'cau']) if (P[k]) P[k] = P[k].filter((v, j) => {
      const i = B[k][j]
      if (i < 0 || !doi.has(i)) return true
      if (xoa.has(i)) return false
      const f = theoMon(i)
      if (k === 'cua') { v.a = f(...v.a); v.b = f(...v.b) } else if (k === 'phong') { const r = []; for (let q = 0; q < v.vong.length; q += 2) r.push(...f(v.vong[q], v.vong[q + 1])); v.vong = r } else [v.x, v.z] = f(v.x, v.z)
      return true
    })
    // điểm vào, điểm rút, hòm và lính của từng khu lấy lại từ các món lớp chơi
    if (lopMon) {
      const het = [...P.mon.filter((_, i) => !xoa.has(i)), ...them], doiCum = new Set([...[...doi.keys()].map(i => P0.mon[i][5]), ...them.map(m => m[5])]), nhom = (ds, c) => { const g = new Map(); ds.forEach((m, i) => { if (m[5] !== c || !['linh', 'quai'].includes(m[0])) return; const k = m[7] && m[7].toan || 'mới ' + i; if (!g.has(k)) g.set(k, []); g.get(k).push(m) }); return [...g.values()] }
      P.diem = P.diem.filter(d => d.loai !== 'vao' && d.loai !== 'rut' || het.some(m => m[7] && m[7].ma === d.ma))
      for (const m of het) if (m[0] === 'vao' || m[0] === 'rut') {
        const ma = m[7] && m[7].ma, d = ma && P.diem.find(q => q.ma === ma)
        if (d) [d.x, d.z] = [m[1], m[2]]
        else { const chu = m[0] === 'vao' ? 'V' : 'R'; let n = 1; while (P.diem.some(q => q.ma === chu + n)) n++; P.diem.push({ ma: chu + n, ten: (chu === 'V' ? 'Điểm vào ' : 'Điểm rút ') + n, loai: m[0], x: m[1], z: m[2] }); m[7] = { ma: chu + n } }
      }
      const rut = P.diem.filter(d => d.loai === 'rut')
      if (!rut.length || !P.diem.some(d => d.loai === 'vao')) throw Error('Map cần ít nhất một điểm vào và một điểm rút')
      for (const d of P.diem) if (d.loai === 'vao') { // điểm rút không còn thì mở hai điểm xa nhất
        d.mo = (d.mo || []).filter(m => rut.some(q => q.ma === m))
        if (!d.mo.length) d.mo = rut.slice().sort((a, b) => Math.hypot(b.x - d.x, b.z - d.z) - Math.hypot(a.x - d.x, a.z - d.z)).slice(0, 2).map(q => q.ma)
      }
      for (const c of doiCum) {
        const d = c >= 0 && P.diem.find(q => q.ma === P.cum[c].ma)
        if (!d || !d.linh) continue
        const g = nhom(het, c), cu = nhom(P0.mon, c).length
        d.hom = het.filter(m => m[5] === c && m[0].startsWith('hom_')).map(m => [m[1], m[2], m[7] && m[7].cap || P.mau[m[0]].cap])
        d.linh = g.map(t => [lam(t.reduce((a, m) => a + m[1], 0) / t.length, 1), lam(t.reduce((a, m) => a + m[2], 0) / t.length, 1)])
        if (cu && g.length !== cu) d.so_linh = Math.round(P0.diem.find(q => q.ma === d.ma).so_linh * g.length / cu)
      }
    }
    // bỏ món đã xóa, nối món thêm; số gốc giữ trong "so"
    const giu = P.mon.map((_, i) => i).filter(i => !xoa.has(i)), ve = new Map(giu.map((i, k) => [i, k]))
    for (const k of ['khoi', 'neo']) if (P[k]) P[k] = [...giu.map(i => P[k][i]), ...them.map(() => [])]
    P.mon = [...giu.map(i => P.mon[i]), ...them.map(m => m.slice())]
    P.moc = P.moc.filter(c => c.mon === undefined || ve.has(c.mon)).map(c => c.mon === undefined ? c : Object.assign(c, { mon: ve.get(c.mon) }))
    return { P, so: [...giu, ...them.map(() => -1)], doi: [...doi.keys()], nhom: doi, dat: dat.size }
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
  const oDat = (P, k, x, z) => trongNhieu(P[k] || [], x, z) || (P[k === 'nuoc' ? 'nuoc_them' : 'doi_them'] || []).some(r => trong(r.flat(), x, z))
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
      if (!moi(k) || ['cay', 'da'].includes(P.mau[m[0]].nhom) || /^(bridge|dock_|boat_|buoy|lily|reed|waterfall|water_wheel|dam_)/.test(m[0])) return
      const c = so[k] < 0 ? null : P0.mon[so[k]]
      for (const [ds, ten] of [['nuoc', 'nước'], ['doi_vung', 'đồi']]) if (oDat(P, ds, m[1], m[2]) && !(c && oDat(P0, ds, c[1], c[2]))) ra.push({ khoa: k + ten, so: so[k], ten: m[0], voi: -2, ten_voi: ten, x: lam(m[1]), z: lam(m[2]) })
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
  return { dau, apDung, suaDat, moiDiem, LOP_DAT, ganVong, trong, vaCham, trongVung, bangMon, vongMon, docTep, ghiTep, goc360 }
})
