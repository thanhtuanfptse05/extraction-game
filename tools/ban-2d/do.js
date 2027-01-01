// Bộ đo bố cục của bản 2D. Không đụng tới trang web: chạy được trong trình duyệt (Worker) và bằng Node.
// Đầu vào là một place theo định dạng chung (README). Cùng dữ liệu và cùng hạt giống thì ra đúng cùng kết quả.
(function (goc, tao) {
  if (typeof module === 'object' && module.exports) module.exports = tao()
  else goc.DoBoCuc = tao()
})(typeof self !== 'undefined' ? self : this, function () {
  'use strict'
  const VC = 1e9

  // ---------- hình học
  function quay(x, z, goc) {
    const a = goc * Math.PI / 180, c = Math.cos(a), s = Math.sin(a)
    return [x * c - z * s, x * s + z * c]
  }
  function dat(vong, m) { // vòng phẳng [x, z, ...] theo trục món -> tọa độ map
    const a = m[3] * Math.PI / 180, c = Math.cos(a), s = Math.sin(a), sz = m[6] > 0 ? m[6] : 1, r = new Array(vong.length)
    for (let i = 0; i < vong.length; i += 2) {
      const x = vong[i], z = vong[i + 1] * sz
      r[i] = x * c - z * s + m[1]; r[i + 1] = x * s + z * c + m[2]
    }
    return r
  }
  function hop(x, z, w, l, goc, nho) { // hộp xoay; nho: cỡ nhỏ nhất để không lọt giữa hai ô lưới
    const a = goc * Math.PI / 180, c = Math.cos(a), s = Math.sin(a), u = Math.max(w, nho || 0) / 2, v = Math.max(l, nho || 0) / 2
    const r = []
    for (const [i, j] of [[-u, -v], [u, -v], [u, v], [-u, v]]) r.push(x + i * c - j * s, z + i * s + j * c)
    return r
  }

  // Mọi thứ chặn: {v: vòng, d: đáy, t: đỉnh, m: chỉ số món hoặc -1}. Hộp mỏng hơn một ô được nới vừa đủ một ô.
  function vatChan(P) {
    const ra = [], nho = P.o * 1.02
    P.mon.forEach((m, i) => {
      if (P.khoi && (P.khoi[i] || []).length) {
        for (const b of P.khoi[i]) {
          const [x, z] = quay(b[0], b[1], m[3])
          ra.push({ v: hop(x + m[1], z + m[2], b[2], b[3], b[4] + m[3], nho), d: b[5], t: b[6], m: i })
        }
      } else for (const [v, d, t] of P.mau[m[0]].chan || []) ra.push({ v: dat(v, m), d: d + m[4], t: t + m[4], m: i })
    })
    for (const b of P.nen || []) ra.push({ v: hop(b[0], b[1], b[2], b[3], b[4], nho), d: b[5], t: b[6], m: -1 })
    return ra
  }
  function doan(x1, z1, x2, z2, day) { // đoạn thẳng có bề dày
    const d = Math.hypot(x2 - x1, z2 - z1) || 1e-6, u = (x2 - x1) / d * day / 2, w = (z2 - z1) / d * day / 2
    return [x1 - u + w, z1 - w - u, x2 + u + w, z2 + w - u, x2 + u - w, z2 + w + u, x1 - u - w, z1 - w + u]
  }

  // ---------- lưới
  function Luoi(P, o) {
    const [x0, z0, x1, z1] = P.khung
    this.o = o; this.x0 = x0; this.z0 = z0
    this.w = Math.ceil((x1 - x0) / o); this.h = Math.ceil((z1 - z0) / o); this.n = this.w * this.h
  }
  Luoi.prototype.tai = function (x, z) {
    const i = Math.floor((x - this.x0) / this.o), j = Math.floor((z - this.z0) / this.o)
    return i < 0 || j < 0 || i >= this.w || j >= this.h ? -1 : j * this.w + i
  }
  Luoi.prototype.x = function (k) { return this.x0 + (k % this.w + 0.5) * this.o }
  Luoi.prototype.z = function (k) { return this.z0 + (Math.floor(k / this.w) + 0.5) * this.o }
  Luoi.prototype.to = function (v, f) { // tô đa giác theo tâm ô
    const n = v.length, { o, x0, z0, w, h } = this
    let a = Infinity, b = -Infinity
    for (let i = 1; i < n; i += 2) { if (v[i] < a) a = v[i]; if (v[i] > b) b = v[i] }
    const j0 = Math.max(0, Math.ceil((a - z0) / o - 0.5)), j1 = Math.min(h - 1, Math.floor((b - z0) / o - 0.5)), cat = []
    for (let j = j0; j <= j1; j++) {
      const z = z0 + (j + 0.5) * o
      cat.length = 0
      for (let i = 0, k = n - 2; i < n; k = i, i += 2) {
        const za = v[i + 1], zb = v[k + 1]
        if (za > z !== zb > z) cat.push(v[i] + (z - za) * (v[k] - v[i]) / (zb - za))
      }
      cat.sort((p, q) => p - q)
      for (let c = 0; c + 1 < cat.length; c += 2) {
        const i0 = Math.max(0, Math.ceil((cat[c] - x0) / o - 0.5)), i1 = Math.min(w - 1, Math.floor((cat[c + 1] - x0) / o - 0.5))
        for (let i = i0; i <= i1; i++) f(j * w + i)
      }
    }
  }

  // Khoảng cách Euclid đúng tới ô đích gần nhất (Felzenszwalb), tính bằng stud. Ngoài khung coi như trống.
  function khoangCach(dich, w, h, o) {
    const n = Math.max(w, h), f = new Float64Array(n), v = new Int32Array(n), z = new Float64Array(n + 1), g = new Float64Array(w * h)
    for (let k = 0; k < g.length; k++) g[k] = dich[k] ? 0 : VC
    const mot = (bat, buoc, m) => {
      for (let q = 0; q < m; q++) f[q] = g[bat + q * buoc]
      let k = 0
      v[0] = 0; z[0] = -Infinity; z[1] = Infinity
      for (let q = 1; q < m; q++) {
        let s
        do { const p = v[k]; s = (f[q] + q * q - f[p] - p * p) / (2 * q - 2 * p) } while (s <= z[k] && k-- > 0)
        k++
        v[k] = q; z[k] = s; z[k + 1] = Infinity
      }
      k = 0
      for (let q = 0; q < m; q++) { while (z[k + 1] < q) k++; g[bat + q * buoc] = (q - v[k]) ** 2 + f[v[k]] }
    }
    for (let i = 0; i < w; i++) mot(i, w, h)
    for (let j = 0; j < h; j++) mot(j * w, 1, w)
    const r = new Float32Array(w * h)
    for (let k = 0; k < r.length; k++) r[k] = Math.min(1e4, Math.sqrt(g[k]) * o)
    return r
  }

  // ---------- mặt đi được: loang từ điểm gốc, bước lên xuống không quá một bậc, đầu không chạm vật
  function matDi(P, L, vat, kin) {
    const { buoc, cao } = P.nguoi, dau = new Int32Array(L.n).fill(-1)
    let so = 0, D = new Float32Array(1 << 20), T = new Float32Array(1 << 20), K = new Int32Array(1 << 20)
    for (const q of vat) {
      if (q.t < 0.02 || q.d > cao + 3) continue
      L.to(q.v, k => {
        if (so === K.length) {
          const a = new Float32Array(so * 2), b = new Float32Array(so * 2), c = new Int32Array(so * 2)
          a.set(D); b.set(T); c.set(K); D = a; T = b; K = c
        }
        D[so] = q.d; T[so] = q.t; K[so] = dau[k]; dau[k] = so++
      })
    }
    const bien = kin ? Uint8Array.from(kin) : new Uint8Array(L.n)
    for (const t of P.bien || []) L.to(doan(t[0], t[1], t[2], t[3], Math.max(0.4, L.o * 1.5)), k => { bien[k] = 1 })
    const san = new Float32Array(L.n).fill(NaN)
    const dung = (k, y) => { for (let s = dau[k]; s >= 0; s = K[s]) if (D[s] < y + cao && T[s] > y + buoc + 0.05) return false; return true }
    const len = (k, y) => { // mặt cao nhất bước lên được từ độ cao y
      let tot = NaN
      if (y <= buoc + 0.05 && dung(k, 0)) tot = 0
      for (let s = dau[k]; s >= 0; s = K[s]) {
        const t = T[s]
        if (t <= y + buoc + 0.05 && t >= y - buoc - 0.05 && !(t <= tot) && dung(k, t)) tot = t
      }
      return tot
    }
    const hang = new Int32Array(L.n), { w, h } = L
    let a = 0, b = 0
    const bd = ganTrong(L, k => !bien[k] && dung(k, 0), P.goc[0], P.goc[1], 30)
    if (bd < 0) throw Error('Điểm gốc nằm trong vật chặn')
    san[bd] = len(bd, 0); hang[b++] = bd
    while (a < b) {
      const k = hang[a++], i = k % w, y = san[k]
      for (const q of [i > 0 ? k - 1 : -1, i < w - 1 ? k + 1 : -1, k - w, k + w]) {
        if (q < 0 || q >= L.n || bien[q] || san[q] === san[q]) continue
        const t = len(q, y)
        if (t === t) { san[q] = t; hang[b++] = q }
      }
    }
    return { san, bien, h }
  }
  function ganTrong(L, ok, x, z, xa) { // ô đạt điều kiện gần điểm nhất
    const o = L.o, i0 = Math.floor((x - L.x0) / o), j0 = Math.floor((z - L.z0) / o), R = Math.ceil(xa / o)
    let tot = -1, kc = xa * xa
    for (let j = Math.max(0, j0 - R); j <= Math.min(L.h - 1, j0 + R); j++) for (let i = Math.max(0, i0 - R); i <= Math.min(L.w - 1, i0 + R); i++) {
      const d = (L.x0 + (i + 0.5) * o - x) ** 2 + (L.z0 + (j + 0.5) * o - z) ** 2
      if (d < kc && ok(j * L.w + i)) { kc = d; tot = j * L.w + i }
    }
    return tot
  }
  function vung(ok, w, h) { // đánh số vùng liền nhau, 8 hướng; trả số vùng và diện tích (ô)
    const so = new Int32Array(w * h), dt = [0], ngan = []
    for (let k = 0; k < so.length; k++) {
      if (!ok[k] || so[k]) continue
      const ma = dt.length
      dt.push(0); so[k] = ma; ngan.push(k)
      while (ngan.length) {
        const p = ngan.pop(), i = p % w, j = (p - i) / w
        dt[ma]++
        for (let b = Math.max(0, j - 1); b <= Math.min(h - 1, j + 1); b++) for (let a = Math.max(0, i - 1); a <= Math.min(w - 1, i + 1); a++) {
          const q = b * w + a
          if (ok[q] && !so[q]) { so[q] = ma; ngan.push(q) }
        }
      }
    }
    return { so, dt }
  }

  // ---------- đường ngắn nhất trên lưới thô, 16 hướng (dài hơn đường thật nhiều nhất 2,7%)
  const HUONG = [[1, 0], [-1, 0], [0, 1], [0, -1], [1, 1], [1, -1], [-1, 1], [-1, -1], [2, 1], [2, -1], [-2, 1], [-2, -1], [1, 2], [1, -2], [-1, 2], [-1, -2]]
  function DoThi(ok, w, h, o) { this.ok = ok; this.w = w; this.h = h; this.o = o }
  DoThi.prototype.chay = function (nguon) {
    const { ok, w, h, o } = this, n = w * h, kc = new Float32Array(n).fill(Infinity), tr = new Int32Array(n).fill(-1)
    const dai = HUONG.map(([a, b]) => Math.hypot(a, b) * o)
    let H = new Int32Array(1 << 16), G = new Float32Array(1 << 16), m = 0
    const day = (k, d) => {
      if (m + 1 >= H.length) { const a = new Int32Array(H.length * 2), b = new Float32Array(H.length * 2); a.set(H); b.set(G); H = a; G = b }
      let i = ++m
      while (i > 1 && G[i >> 1] > d) { G[i] = G[i >> 1]; H[i] = H[i >> 1]; i >>= 1 }
      G[i] = d; H[i] = k
    }
    kc[nguon] = 0; day(nguon, 0)
    while (m) {
      const k = H[1], d = G[1], ck = H[m], cd = G[m--]
      let i = 1
      while (i * 2 <= m) {
        let c = i * 2
        if (c < m && G[c + 1] < G[c]) c++
        if (G[c] >= cd) break
        G[i] = G[c]; H[i] = H[c]; i = c
      }
      G[i] = cd; H[i] = ck
      if (d > kc[k]) continue
      const x = k % w, z = (k - x) / w
      for (let t = 0; t < 16; t++) {
        const a = HUONG[t][0], b = HUONG[t][1], i2 = x + a, j2 = z + b
        if (i2 < 0 || j2 < 0 || i2 >= w || j2 >= h) continue
        const q = j2 * w + i2
        if (!ok[q]) continue
        if (t > 3) { // không cắt góc
          if (t < 8) { if (!ok[z * w + i2] || !ok[j2 * w + x]) continue }
          else {
            const p1 = (z + (b >> 1)) * w + x + (a >> 1), p2 = (z + Math.round(b / 2 + 0.01 * b)) * w + x + Math.round(a / 2 + 0.01 * a)
            const p3 = Math.abs(a) === 2 ? z * w + x + a / 2 : (z + b / 2) * w + x, p4 = Math.abs(a) === 2 ? j2 * w + x + a / 2 : (z + b / 2) * w + i2
            if (!ok[p1] && !ok[p2]) continue
            if (!ok[p3] || !ok[p4]) continue
          }
        }
        const e = d + dai[t]
        if (e < kc[q] - 1e-4) { kc[q] = e; tr[q] = k; day(q, e) }
      }
    }
    return { kc, tr }
  }

  function ngauNhien(hat) { // mulberry32
    let a = hat >>> 0
    return () => {
      a = (a + 0x6D2B79F5) | 0
      let t = Math.imul(a ^ (a >>> 15), 1 | a)
      t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t
      return ((t ^ (t >>> 14)) >>> 0) / 4294967296
    }
  }
  const phanVi = (a, q) => { const b = Array.from(a).sort((x, y) => x - y); return b.length ? b[Math.min(b.length - 1, Math.floor(q * (b.length - 1) + 0.5))] : NaN }
  const lam = (v, n = 1) => Number.isFinite(v) ? +v.toFixed(n) : null

  // ---------- bề rộng đúng theo cạnh vật, không theo ô lưới
  function ChiMuc(vat, P) {
    this.o = 16; this.b = new Map(); this.d = []
    const them = (x1, z1, x2, z2) => {
      const s = this.d.length
      this.d.push([x1, z1, x2, z2])
      const n = Math.max(1, Math.ceil(Math.hypot(x2 - x1, z2 - z1) / 8)), da = new Set()
      for (let i = 0; i <= n; i++) {
        const c = Math.floor((x1 + (x2 - x1) * i / n) / this.o) * 65536 + Math.floor((z1 + (z2 - z1) * i / n) / this.o)
        if (da.has(c)) continue
        da.add(c)
        if (!this.b.has(c)) this.b.set(c, [])
        this.b.get(c).push(s)
      }
    }
    for (const q of vat) {
      if (q.d >= P.nguoi.cao || q.t <= P.nguoi.buoc + 0.05) continue
      for (let i = 0, k = q.v.length - 2; i < q.v.length; k = i, i += 2) them(q.v[k], q.v[k + 1], q.v[i], q.v[i + 1])
    }
    for (const t of P.bien || []) them(t[0], t[1], t[2], t[3])
  }
  ChiMuc.prototype.tia = function (x, z, a, b, xa) { // từ (x, z) theo hướng đơn vị (a, b)
    let tot = xa
    const c = Math.floor(x / this.o), d = Math.floor(z / this.o), R = Math.ceil(xa / this.o) + 1
    for (let i = c - R; i <= c + R; i++) for (let j = d - R; j <= d + R; j++) for (const s of this.b.get(i * 65536 + j) || []) {
      const [x1, z1, x2, z2] = this.d[s], u = x2 - x1, v = z2 - z1, m = a * v - b * u
      if (Math.abs(m) < 1e-9) continue
      const t = ((x1 - x) * v - (z1 - z) * u) / m, r = ((x1 - x) * b - (z1 - z) * a) / m
      if (t >= 0 && t < tot && r >= -1e-9 && r <= 1 + 1e-9) tot = t
    }
    return tot
  }
  ChiMuc.prototype.rong = function (x, z, hx, hz, xa = 40) { // bề ngang vuông góc với hướng đi
    const d = Math.hypot(hx, hz) || 1
    return this.tia(x, z, -hz / d, hx / d, xa) + this.tia(x, z, hz / d, -hx / d, xa)
  }

  // ---------- láng giềng gần nhất (Clark và Evans), kỳ vọng lấy bằng cách rải ngẫu nhiên trong đúng vùng đó
  function langGieng(ds) {
    const o = 30, b = new Map(), khoa = (x, z) => Math.floor(x / o) * 65536 + Math.floor(z / o)
    ds.forEach((p, i) => { const k = khoa(p[0], p[1]); if (!b.has(k)) b.set(k, []); b.get(k).push(i) })
    let tong = 0, dem = 0
    ds.forEach((p, i) => {
      let tot = Infinity
      for (let r = 1; r < 40 && tot > (r - 1) * o; r++) for (let a = -r; a <= r; a++) for (let c = -r; c <= r; c++) {
        if (r > 1 && Math.max(Math.abs(a), Math.abs(c)) < r) continue
        for (const j of b.get(khoa(p[0] + a * o, p[1] + c * o)) || []) if (j !== i) tot = Math.min(tot, Math.hypot(ds[j][0] - p[0], ds[j][1] - p[1]))
      }
      if (tot < Infinity) { tong += tot; dem++ }
    })
    return dem ? tong / dem : NaN
  }

  // ---------- phép đo chính
  function doTatCa(P, bao = () => {}) {
    if (P.mon.some(m => P.mau[m[0]].lop)) P = Object.assign({}, P, { mon: P.mon.filter(m => !P.mau[m[0]].lop) }) // hòm, lính, điểm vào rút nằm trong P.diem
    const L = new Luoi(P, P.o), N = P.nguoi, ph = [], so = {}, cach = P.cach_phan_tich
    const them = (muc, nhom, ten, chu, x, z, them_) => ph.push(Object.assign({ muc, nhom, ten, chu, x: lam(x), z: lam(z) }, them_))
    bao('Mặt đi được')
    const vat = vatChan(P)
    const toi = new Uint8Array(L.n)
    let kin = null
    if (P.vung) { // vùng chơi: chỗ nào người đi lọt từ trong ra ngoài là một lỗ hở
      kin = new Uint8Array(L.n).fill(1)
      for (const v of P.vung) L.to(v, k => { kin[k] = 0 })
    }
    const { san } = matDi(P, L, vat, kin)
    if (kin) {
      const tuDo = matDi(P, L, vat).san, xa = new Uint8Array(L.n), mep = new Uint8Array(L.n)
      for (let k = 0; k < L.n; k++) xa[k] = tuDo[k] !== tuDo[k] ? 1 : 0
      const t0 = khoangCach(xa, L.w, L.h, L.o)
      let ngoai = 0
      for (let k = L.w; k < L.n - L.w; k++) {
        if (!kin[k] || xa[k]) continue
        ngoai++
        if (t0[k] - L.o / 2 >= N.r) for (const q of [k - 1, k + 1, k - L.w, k + L.w]) if (san[q] === san[q]) mep[k] = 1
      }
      const H = vung(mep, L.w, L.h)
      so.lo_ho = []
      for (let i = 1; i < H.dt.length; i++) {
        let x = 0, z = 0, n = 0
        for (let k = 0; k < L.n; k++) if (H.so[k] === i) { x += L.x(k); z += L.z(k); n++ }
        x /= n; z /= n
        const rong = n * L.o + 2 * N.r // tâm người trượt được n ô, cộng nửa người hai bên
        so.lo_ho.push({ x: lam(x), z: lam(z), rong: lam(rong, 0) })
        them('loi', 'loi-di', 'Đi lọt ra ngoài vùng chơi', `Khe rộng khoảng ${lam(rong, 0)} stud không có khối chặn`, x, z, { so: lam(rong, 0) })
      }
      so.dat_ngoai_vung = Math.round(ngoai * L.o * L.o)
    }
    for (let k = 0; k < L.n; k++) toi[k] = san[k] !== san[k] ? 1 : 0
    const thong = khoangCach(toi, L.w, L.h, L.o) // khoảng cách tâm ô tới tâm ô chặn gần nhất
    for (let k = 0; k < L.n; k++) thong[k] = Math.max(0, thong[k] - L.o / 2)
    const diLot = new Uint8Array(L.n)
    for (let k = 0; k < L.n; k++) diLot[k] = thong[k] >= N.r ? 1 : 0
    const V = vung(diLot, L.w, L.h)
    let chinh = 1
    for (let i = 1; i < V.dt.length; i++) if (V.dt[i] > V.dt[chinh]) chinh = i
    const o2 = L.o * L.o, maChinh = k => V.so[k] === chinh
    let dtDi = 0
    for (let k = 0; k < L.n; k++) if (!toi[k]) dtDi++
    so.dat_di_duoc = Math.round(dtDi * o2)
    // túi: đất đứng được nhưng người không chui ra vùng chính được
    const tui = []
    for (let i = 1; i < V.dt.length; i++) if (i !== chinh && V.dt[i] * o2 >= 30) tui.push(i)
    for (const i of tui) {
      let x = 0, z = 0, n = 0
      for (let k = 0; k < L.n; k++) if (V.so[k] === i) { x += L.x(k); z += L.z(k); n++ }
      them('xem', 'loi-di', 'Túi đất kín', `${Math.round(n * o2)} stud² nằm sau khe hẹp hơn ${lam(N.r * 2)} stud, người không đi lọt`, x / n, z / n, { so: Math.round(n * o2) })
    }
    so.tui_dat_kin = tui.length

    // lưới thô cho đường đi
    const gop = Math.max(1, Math.round((P.o < 1 ? 1 : 2) / P.o)), w = Math.ceil(L.w / gop), h = Math.ceil(L.h / gop), ok = new Uint8Array(w * h), ot = gop * L.o
    for (let k = 0; k < L.n; k++) if (maChinh(k)) ok[Math.floor(Math.floor(k / L.w) / gop) * w + Math.floor(k % L.w / gop)] = 1
    const G = new DoThi(ok, w, h, ot), T = new Luoi(P, ot)
    T.w = w; T.h = h; T.n = w * h
    so.dat_di_toi = 0
    for (let k = 0; k < ok.length; k++) so.dat_di_toi += ok[k] * ot * ot

    bao('Tới được mọi điểm')
    const D = P.diem.map(d => Object.assign({}, d))
    const loi = (x, z) => {
      const k = ganTrong(T, q => ok[q], x, z, 40)
      return [k, k < 0 ? Infinity : Math.hypot(T.x(k) - x, T.z(k) - z)]
    }
    for (const d of D) {
      const [k, xa] = loi(d.x, d.z)
      d.k = k
      const gan = d.loai === 'khu' || d.loai === 'trai' || d.loai === 'hang' ? 30 : 8
      if (k < 0 || xa > gan) them('loi', 'loi-di', 'Không tới được', `${d.ten}: chỗ đứng gần nhất cách ${k < 0 ? 'hơn 40' : lam(xa)} stud`, d.x, d.z)
    }
    so.diem = D.length; so.diem_toi_duoc = D.filter(d => d.k >= 0).length

    const CM = new ChiMuc(vat, P)
    if (P.cua) {
      const [ng, nguon] = P.nguong.cua, r = P.cua.map(c => {
        let b = Infinity
        for (let i = -4; i <= 4; i++) { const t = 0.5 + i / 40; b = Math.min(b, CM.rong(c.a[0] + (c.b[0] - c.a[0]) * t, c.a[1] + (c.b[1] - c.a[1]) * t, c.b[0] - c.a[0], c.b[1] - c.a[1], 20)) }
        if (b < ng - 0.01) them('loi', 'loi-di', 'Cửa hẹp', `${c.ten}: ${lam(b, 2)} stud, cần từ ${ng}`, (c.a[0] + c.b[0]) / 2, (c.a[1] + c.b[1]) / 2, { so: lam(b, 2), nguong: nguon })
        return b
      })
      so.cua = r.length; so.cua_hep_nhat = lam(Math.min(...r), 2)
      if (!ph.some(p => p.ten === 'Cửa hẹp')) them('dat', 'loi-di', 'Cửa đủ rộng', `${r.length} cửa, hẹp nhất ${lam(Math.min(...r), 2)} stud`, P.cua[r.indexOf(Math.min(...r))].a[0], P.cua[r.indexOf(Math.min(...r))].a[1], { nguong: nguon })
    }
    if (P.phong) {
      let be = Infinity, kin = 0
      for (const q of P.phong) {
        const x = (q.vong[0] + q.vong[4]) / 2, z = (q.vong[1] + q.vong[5]) / 2, [ng, nguon] = P.nguong.phong
        be = Math.min(be, q.rong, q.sau)
        if (Math.min(q.rong, q.sau) < ng - 0.01) them('loi', 'loi-di', 'Phòng nhỏ', `${q.ten}: ${lam(q.rong)} × ${lam(q.sau)} stud, cần từ ${ng} × ${ng}`, x, z, { nguong: nguon })
        const c = P.nguong.trong[0], e = oVuong(L, q.vong, toi)
        if (e < c - L.o) them('xem', 'loi-di', 'Phòng chật', `${q.ten}: khoảng trống lớn nhất ${lam(e)} × ${lam(e)} stud, mức đã chốt ${c} × ${c}`, x, z, { so: e, nguong: P.nguong.trong[1] })
        let co = false
        L.to(q.vong, k => { if (maChinh(k)) co = true })
        if (!co) { kin++; them('loi', 'loi-di', 'Phòng không vào được', q.ten, x, z) }
      }
      so.phong = P.phong.length; so.phong_nho_nhat = lam(be); so.phong_kin = kin
    }
    // đường vẽ trên bản 2D: khe lớn nhất còn lại trên mặt cắt ngang, trong bề rộng đường đã vẽ
    so.duong = []
    for (const q of P.duong) {
      let be = Infinity, tai = null, beLe = Infinity, taiLe = null, dai = 0, can = 0, tong = 0
      for (let i = 1; i < q.diem.length; i++) {
        const [x1, z1] = q.diem[i - 1], [x2, z2] = q.diem[i], d = Math.hypot(x2 - x1, z2 - z1), n = Math.max(1, Math.round(d / 2))
        if (!d) continue
        for (let j = 1; j < n; j++) {
          const t = dai + d * j / n, x = x1 + (x2 - x1) * j / n, z = z1 + (z2 - z1) * j / n
          if (t < q.rong / 2) continue
          const do1 = R => { let khe = 0, dang = 0; for (let s = -R + L.o / 2; s <= R; s += L.o) { const k = L.tai(x - (z2 - z1) / d * s, z + (x2 - x1) / d * s); dang = k >= 0 && !toi[k] ? dang + L.o : 0; if (dang > khe) khe = dang } return khe }
          const khe = do1(q.rong / 2), le = khe < q.rong / 2 ? do1(q.rong / 2 + 8) : khe
          if (le < beLe) { beLe = le; taiLe = [x, z] }
          tong++
          if (khe < q.rong - 2) can++
          if (khe < be) { be = khe; tai = [x, z] }
        }
        dai += d
      }
      const h = { ten: q.ten, rong: q.rong, hep_nhat: lam(be), dai: Math.round(dai), bi_lan: lam(100 * can / Math.max(1, tong), 0) }
      so.duong.push(h)
      if (!tai) continue
      if (beLe < 2 * N.r) them('loi', 'loi-di', 'Đường bị chặn', `${q.ten}: cả lòng đường lẫn lề 8 stud hai bên chỉ còn khe ${lam(beLe)} stud, người cần ${lam(2 * N.r)}`, taiLe[0], taiLe[1], { so: lam(beLe) })
      else if (be < 2 * N.r) them('xem', 'loi-di', 'Phải vòng ra lề', `${q.ten}: vật chắn chỉ chừa ${lam(be)} stud trong lòng đường rộng ${q.rong}, người phải đi vòng ra lề`, tai[0], tai[1], { so: lam(be) })
      else if (be < q.rong / 2) them('xem', 'loi-di', 'Vật lấn đường', `${q.ten}: vẽ rộng ${q.rong}, chỗ hẹp nhất còn ${lam(be)} stud`, tai[0], tai[1], { so: lam(be) })
    }

    // ---------- quãng đường và dòng người
    bao('Quãng đường')
    const vao = D.filter(d => d.loai === 'vao' && d.k >= 0), rut = D.filter(d => d.loai === 'rut' && d.k >= 0), khu = D.filter(d => ['khu', 'trai'].includes(d.loai) && d.k >= 0)
    const moi = vao.concat(rut, khu), chay = new Map()
    moi.forEach((d, i) => { chay.set(d, G.chay(d.k)); bao('Quãng đường', (i + 1) / moi.length) })
    const xa = (a, b) => chay.get(a).kc[b.k]
    so.vao = vao.map(v => {
      const s = khu.map(k => [k, xa(v, k)]).sort((a, b) => a[1] - b[1]), mo = rut.filter(r => !v.mo || v.mo.includes(r.ma))
      const linh = D.filter(d => d.loai === 'khu').flatMap(d => (d.linh || []).map(l => Math.hypot(l[0] - v.x, l[1] - v.z)))
      return {
        ma: v.ma, ten: v.ten, khu_dau: s[0][0].ten, giay_khu_dau: lam(s[0][1] / N.di), khu_hai: s[1][0].ten, giay_khu_hai: lam(s[1][1] / N.di),
        trung_binh: lam(s.reduce((t, q) => t + q[1], 0) / s.length / N.di), linh_gan: linh.length ? lam(Math.min(...linh)) : null,
        rut: mo.map(r => ({ ma: r.ma, giay: lam(xa(v, r) / N.di) })),
      }
    })
    for (const v of so.vao) if (v.linh_gan !== null && P.nguong.vao_linh && v.linh_gan < P.nguong.vao_linh[0]) {
      const d = D.find(q => q.ma === v.ma)
      them('loi', 'cong-bang', 'Điểm vào sát địch', `${v.ten}: chỗ lính gần nhất cách ${v.linh_gan} stud, cần từ ${P.nguong.vao_linh[0]}`, d.x, d.z, { nguong: P.nguong.vao_linh[1] })
    }
    if (so.vao.length > 2) {
      const t = so.vao.map(v => v.giay_khu_dau), lon = Math.max(...t), nho = Math.min(...t), d = D.find(q => q.ma === so.vao[t.indexOf(lon)].ma)
      them('xem', 'cong-bang', 'Lệch nhau lúc vào trận', `Tới khu đầu tiên: nhanh nhất ${nho} giây (${so.vao[t.indexOf(nho)].ten}), chậm nhất ${lon} giây (${so.vao[t.indexOf(lon)].ten}), đi bộ`, d.x, d.z, { so: lam(lon / nho, 2) })
      const r = so.vao.flatMap(v => v.rut.map(q => q.giay))
      so.rut_gan_nhat = Math.min(...r); so.rut_xa_nhat = Math.max(...r)
    }

    bao('Dòng người')
    const dem = new Float64Array(w * h), dau_ = new Int32Array(w * h).fill(-1), nn = ngauNhien(cach.hat), ghe = new Float64Array(khu.length), dai = []
    const gia = khu.map(k => k.hom ? k.hom.reduce((s, q) => s + q[2], 1) * (k.mo || 1) : 1), chuyenDi = [], dich = khu.map(() => [])
    let chuyen = 0
    const oCau = new Int8Array(T.n), quaCau = (P.cau || []).map(() => 0), cauNay = (P.cau || []).map(() => -1);
    (P.cau || []).forEach((c, i) => { for (let z = c.z - c.rong / 2 - 2; z <= c.z + c.rong / 2 + 2; z += ot) for (const d of [-ot, 0, ot]) { const k = T.tai(c.x + d, z); if (k >= 0) oCau[k] = i + 1 } })
    const di = (a, b) => { const { tr } = chay.get(a); for (let k = b.k; k >= 0; k = tr[k]) { const c = oCau[k]; if (c && cauNay[c - 1] !== chuyen) { cauNay[c - 1] = chuyen; quaCau[c - 1]++ } if (dau_[k] !== chuyen) { dau_[k] = chuyen; dem[k]++ } } return xa(a, b) }
    for (const v of vao) for (const r of rut) {
      if (v.mo && !v.mo.includes(r.ma)) continue
      for (let l = 0; l < cach.lap; l++) {
        let nay = v, tong = 0
        const con = khu.map((_, i) => i).filter(i => xa(v, khu[i]) < Infinity), da = [v.ma]
        for (let g = 0; g < cach.ghe && con.length; g++) {
          const nang = con.map(i => Math.sqrt(gia[i]) * Math.exp(-Math.max(0, xa(nay, khu[i]) + xa(khu[i], r) - xa(nay, r)) / cach.suc_vong))
          let t = nn() * nang.reduce((s, q) => s + q, 0), c = 0
          while (c < con.length - 1 && (t -= nang[c]) > 0) c++
          const i = con.splice(c, 1)[0]
          tong += di(nay, khu[i]); nay = khu[i]; ghe[i]++; da.push(khu[i].ma)
        }
        tong += di(nay, r); dai.push(tong); chuyen++
      }
    }
    for (let k = 0; k < dem.length; k++) dem[k] /= Math.max(1, chuyen)
    so.chuyen = chuyen; so.chuyen_stud = [0.1, 0.5, 0.9].map(q => Math.round(phanVi(dai, q))); so.chuyen_phut = so.chuyen_stud.map(q => lam(q / N.di / 60))
    so.ghe = khu.map((k, i) => ({ ma: k.ma, ten: k.ten, loai: k.loai, phan_tram: lam(100 * ghe[i] / chuyen) })).sort((a, b) => b.phan_tram - a.phan_tram)
    so.cau = (P.cau || []).map((c, i) => ({ ten: c.ten, x: c.x, z: c.z, rong: c.rong, phan_tram: lam(100 * quaCau[i] / chuyen) }))
    if (khu.length > 3 && P.vai === 'tran') {
      const g = so.ghe, a = g[0], da = khu.find(k => k.ma === a.ma)
      them('xem', 'dong-nguoi', 'Khu đông nhất', `${a.ten}: ${a.phan_tram}% chuyến mô phỏng ghé`, da.x, da.z, { so: a.phan_tram })
      for (const q of g.filter(q => q.loai === 'khu').slice(-2)) { const d = khu.find(k => k.ma === q.ma); them('xem', 'dong-nguoi', 'Khu ít người ghé', `${q.ten}: ${q.phan_tram}% chuyến mô phỏng ghé`, d.x, d.z, { so: q.phan_tram }) }
    }

    // ---------- chỗ thắt: bịt thử rồi đi lại
    bao('Chỗ thắt')
    const noi = []
    for (const v of vao) for (const r of rut) if (!v.mo || v.mo.includes(r.ma)) noi.push([v, r])
    if (P.vai === 'can-cu') for (const v of vao) for (const k of khu) noi.push([v, k])
    const dinh = []
    {
      const F = Float64Array.from(dem)
      const cach2 = P.vai === 'tran' ? 90 : 40, trach = d => { for (let j = Math.max(0, Math.floor((T.z(d) - T.z0 - cach2) / ot)); j < Math.min(h, (T.z(d) - T.z0 + cach2) / ot); j++) for (let i = Math.max(0, Math.floor((T.x(d) - T.x0 - cach2) / ot)); i < Math.min(w, (T.x(d) - T.x0 + cach2) / ot); i++) F[j * w + i] = 0 }
      for (const d of vao.concat(rut)) trach(d.k)
      for (let i = 0; i < 10; i++) {
        let k = -1, m = 0.05
        for (let q = 0; q < F.length; q++) if (F[q] > m) { m = F[q]; k = q }
        if (k < 0) break
        dinh.push(k); trach(k)
      }
    }
    so.that = dinh.map((k, s) => {
      // mặt cắt hẹp nhất đi qua điểm này, rồi bịt cả mặt cắt
      let x = T.x(k), z = T.z(k), be = Infinity, gx = x, gz = z
      for (let g = 0; g < 24; g++) {
        const c = Math.cos(Math.PI * g / 24), s2 = Math.sin(Math.PI * g / 24), p = CM.tia(x, z, c, s2, 60), q = CM.tia(x, z, -c, -s2, 60)
        if (p + q < be && p < 60 && q < 60) { be = p + q; gx = x + c * (p - q) / 2; gz = z + s2 * (p - q) / 2 }
      }
      const r = (be < 120 ? be / 2 : 20) + ot, cu = []
      for (let j = Math.max(0, Math.floor((gz - T.z0 - r) / ot)); j <= Math.min(h - 1, (gz - T.z0 + r) / ot); j++) for (let i = Math.max(0, Math.floor((gx - T.x0 - r) / ot)); i <= Math.min(w - 1, (gx - T.x0 + r) / ot); i++) {
        const q = j * w + i
        if (ok[q] && Math.hypot(T.x(q) - gx, T.z(q) - gz) <= r) { ok[q] = 0; cu.push(q) }
      }
      let cat = 0, them2 = 0, tong = 0
      const moi2 = new Map()
      for (const [a, b] of noi) {
        if (!ok[a.k] || !ok[b.k]) continue
        if (!moi2.has(a)) moi2.set(a, G.chay(a.k).kc)
        const c = xa(a, b), m = moi2.get(a)[b.k]
        tong++
        if (m === Infinity) cat++
        else if (m > c * 1.25) them2++
      }
      for (const q of cu) ok[q] = 1
      bao('Chỗ thắt', (s + 1) / dinh.length)
      const c = { x: lam(x), z: lam(z), phan_tram: lam(100 * dem[k]), rong: be < 120 ? lam(be) : null, cat_dut: cat, vong_xa: them2, tuyen: tong }
      if (cat) them('xem', 'loi-di', 'Lối duy nhất', `Bịt chỗ này thì ${cat} trên ${tong} tuyến chính mất đường; ${c.phan_tram}% chuyến đi qua`, x, z, { so: cat })
      else if (them2) them('xem', 'loi-di', 'Chỗ thắt', `Rộng ${c.rong} stud. Bịt lại thì ${them2} trên ${tong} tuyến chính dài thêm hơn 25%; ${c.phan_tram}% chuyến đi sát điểm này`, x, z, { so: them2 })
      return c
    })

    // ---------- số lối vào từng khu
    bao('Lối vào khu')
    if (P.vai === 'tran') {
      so.loi_vao = khu.filter(k => k.loai === 'khu').map(k => {
        const c = P.cum.find(q => q.ma === k.ma), v = (c && c.vung || []).flat()
        let R = 40
        for (let i = 0; i < v.length; i += 2) R = Math.max(R, Math.hypot(v[i] - k.x, v[i + 1] - k.z))
        R += 12
        const n = loiVao(k.x, k.z, R, T, ok)
        if (n < 2) them('xem', 'loi-di', 'Khu một lối', `${k.ten}: chỉ có ${n} lối ở vòng ${Math.round(R)} stud quanh khu`, k.x, k.z, { so: n })
        return { ma: k.ma, ten: k.ten, loi: n, vong: Math.round(R) }
      })
    }

    // ---------- nhìn thấy gì
    bao('Độ lộ')
    const chanNhin = new Uint8Array(L.n), cheDung = new Uint8Array(L.n), cheNgoi = new Uint8Array(L.n), caoNhat = new Float32Array(L.n)
    for (const q of vat) {
      const dung = q.d < N.mat && q.t > N.mat, ngoi = q.d < 1 && q.t >= N.mat_ngoi
      if (dung || ngoi) L.to(q.v, k => { if (dung) { chanNhin[k] = 1; if (q.d < 1) cheDung[k] = 1 } if (ngoi) cheNgoi[k] = 1 })
      if (q.t > 5) L.to(q.v, k => { if (q.t > caoNhat[k]) caoNhat[k] = q.t })
    }
    for (const m of P.mon) if (P.mau[m[0]].nhin) L.to(dat(P.mau[m[0]].nhin, m), k => { chanNhin[k] = 1 })
    { // thân đồi cao quá tầm mắt: tô chẵn lẻ các đường bao
      const d = new Uint8Array(L.n)
      for (const v of P.doi_vung || []) L.to(v.flat(), k => { d[k] ^= 1 })
      for (const v of P.doi_them || []) L.to(v.flat(), k => { d[k] = 1 })
      for (let k = 0; k < L.n; k++) if (d[k]) { chanNhin[k] = cheDung[k] = cheNgoi[k] = 1; if (caoNhat[k] < N.mat + 0.5) caoNhat[k] = N.mat + 0.5 }
    }
    for (const t of P.doi || []) L.to(doan(t[0], t[1], t[2], t[3], Math.max(1.5, L.o * 1.5)), k => { chanNhin[k] = cheDung[k] = cheNgoi[k] = 1; if (t[4] > caoNhat[k]) caoNhat[k] = t[4] })
    const TAM = 300, goc = 96, bn = P.vai === 'tran' ? 12 : 8, mau = []
    const tia = (x, z, a, xa_) => { const c = Math.cos(a), s = Math.sin(a); for (let r = L.o; r < xa_; r += L.o) { const k = L.tai(x + c * r, z + s * r); if (k < 0 || chanNhin[k]) return r } return xa_ }
    for (let z = T.z0 + bn / 2; z < P.khung[3]; z += bn) for (let x = T.x0 + bn / 2; x < P.khung[2]; x += bn) {
      const k = L.tai(x, z)
      if (k < 0 || !maChinh(k)) continue
      let dt = 0, xaNhat = 0
      for (let i = 0; i < goc; i++) { const r = tia(x, z, 2 * Math.PI * i / goc, TAM); dt += r * r; if (r > xaNhat) xaNhat = r }
      mau.push([x, z, dt * Math.PI / goc, xaNhat])
    }
    const dt = mau.map(m => m[2])
    so.do_lo = { mau: mau.length, ban_kinh: [0.1, 0.5, 0.9, 0.99].map(q => lam(Math.sqrt(phanVi(dt, q) / Math.PI))), tam: TAM }
    if (P.vai === 'tran') {
      const s = mau.slice().sort((a, b) => b[2] - a[2]), lay = []
      for (const m of s) { if (lay.every(q => Math.hypot(q[0] - m[0], q[1] - m[1]) > 150)) lay.push(m); if (lay.length === 5) break }
      so.trong_trai = lay.map(m => ({ x: m[0], z: m[1], ban_kinh: lam(Math.sqrt(m[2] / Math.PI)) }))
      for (const m of lay) them('xem', 'do-lo', 'Chỗ trống trải', `Nhìn thấy, và bị nhìn thấy, trong vùng rộng bằng hình tròn bán kính ${Math.round(Math.sqrt(m[2] / Math.PI))} stud; một nửa map dưới ${Math.round(so.do_lo.ban_kinh[1])}`, m[0], m[1], { so: lam(Math.sqrt(m[2] / Math.PI)) })
      const che1 = khoangCach(cheDung, L.w, L.h, L.o), che2 = khoangCach(cheNgoi, L.w, L.h, L.o), a = [], b = []
      let xaNhat = [0, 0, 0]
      for (const m of mau) { const k = L.tai(m[0], m[1]); a.push(che1[k]); b.push(che2[k]); if (che2[k] > xaNhat[0]) xaNhat = [che2[k], m[0], m[1]] }
      so.cho_nap = { dung: [0.5, 0.9, 0.99].map(q => lam(phanVi(a, q))), ngoi: [0.5, 0.9, 0.99].map(q => lam(phanVi(b, q))), xa_nhat: lam(xaNhat[0]), giay_chay: lam(xaNhat[0] / N.chay) }
      them('xem', 'do-lo', 'Xa chỗ nấp nhất', `Cách vật che gần nhất ${lam(xaNhat[0])} stud, chạy mất ${lam(xaNhat[0] / N.chay)} giây; một nửa map dưới ${so.cho_nap.ngoi[0]} stud`, xaNhat[1], xaNhat[2], { so: lam(xaNhat[0]) })
      // đường nhìn dài dọc đường
      if (P.nguong.nhin) {
        const [ng, nguon] = P.nguong.nhin
        let daiNhat = [0], vuot = 0
        // chỉ tính khe nhìn đủ rộng để thấy trọn một người: trên tia, vật che gần nhất phải cách hơn 1 stud
        const ho = khoangCach(chanNhin, L.w, L.h, L.o), tiaRong = (x, z, a, xa_) => { const c = Math.cos(a), s = Math.sin(a); for (let r = 3; r < xa_; r += L.o) { const k = L.tai(x + c * r, z + s * r); if (k < 0 || ho[k] <= 1.01) return r } return xa_ }
        const oNuoc = new Uint8Array(L.n)
        for (const v of P.nuoc || []) L.to(v.flat(), k => { oNuoc[k] ^= 1 })
        for (const v of P.nuoc_them || []) L.to(v.flat(), k => { oNuoc[k] = 1 })
        for (const q of P.duong) for (const [x, z] of chiaDeu(q.diem, 20)) {
          for (let g = 0; g < 72; g++) {
            const a2 = 2 * Math.PI * g / 72, r = tiaRong(x, z, a2, 640)
            if (r <= ng + 2) continue
            let uot = 0
            const nuoc = oNuoc
            for (let s2 = 2; s2 < r; s2 += 2) { const k = L.tai(x + Math.cos(a2) * s2, z + Math.sin(a2) * s2); if (k >= 0 && nuoc[k]) uot += 2 }
            if (uot > 25) continue // nhìn qua mặt nước, như phép kiểm lúc dựng map
            vuot++
            if (r > daiNhat[0]) daiNhat = [r, x, z]
          }
        }
        so.nhin_dai = { vuot, dai_nhat: lam(daiNhat[0]) || null }
        if (vuot) them('xem', 'do-lo', 'Đường nhìn dài', `${vuot} đường nhìn trên đất dài quá ${ng} stud, dài nhất ${Math.round(daiNhat[0])}`, daiNhat[1], daiNhat[2], { so: lam(daiNhat[0]), nguong: nguon })
        else them('dat', 'do-lo', 'Đường nhìn dọc đường', `Không có đường nhìn trên đất dài quá ${ng} stud`, P.goc[0], P.goc[1], { nguong: nguon })
      }
    }

    // ---------- đồ so với nguy hiểm
    if (P.vai === 'tran') {
      bao('Đồ và nguy hiểm')
      const loTai = (x, z, R) => { const a = mau.filter(m => Math.hypot(m[0] - x, m[1] - z) < R).map(m => m[2]); return a.length ? Math.sqrt(phanVi(a, 0.5) / Math.PI) : NaN }
      const bang = khu.map(k => {
        const g = (k.hom || []).reduce((s, q) => s + q[2], 0)
        return { ma: k.ma, ten: k.ten, loai: k.loai, hom: (k.hom || []).length, diem_hom: g, linh: k.so_linh || 0, lo: lam(loTai(k.x, k.z, 70)), xa_rut: Math.round(Math.min(...rut.map(r => xa(r, k)))) }
      })
      const hang = f => { const s = bang.map(f).slice().sort((a, b) => a - b); return bang.map(q => (s.indexOf(f(q)) + s.lastIndexOf(f(q))) / 2) }
      const h1 = hang(q => q.diem_hom), h2 = hang(q => q.linh), h3 = hang(q => q.lo), h4 = hang(q => q.xa_rut)
      const tb = a => a.reduce((s, q) => s + q, 0) / a.length
      const tuong = (a, b) => { const x = tb(a), y = tb(b); let p = 0, q = 0, r = 0; a.forEach((v, i) => { p += (v - x) * (b[i] - y); q += (v - x) ** 2; r += (b[i] - y) ** 2 }); return p / Math.sqrt(q * r) }
      bang.forEach((q, i) => { q.hang_do = lam(h1[i]); q.hang_nguy = lam((2 * h2[i] + h3[i] + h4[i]) / 4) })
      so.do_nguy = { bang, tuong_quan_linh: lam(tuong(h1, h2), 2), tuong_quan_lo: lam(tuong(h1, h3), 2) }
      const lech = bang.map(q => [q, q.hang_do - q.hang_nguy]).sort((a, b) => b[1] - a[1])
      const n = bang.length
      for (const [q, d] of [lech[0], lech[lech.length - 1]]) if (Math.abs(d) > n / 4) {
        const k = khu.find(v => v.ma === q.ma)
        them('xem', 'do-nguy', d > 0 ? 'Đồ nhiều hơn nguy hiểm' : 'Nguy hiểm hơn phần đồ', `${q.ten}: điểm hòm ${q.diem_hom} (hạng ${lam(n - q.hang_do, 0)}/${n}), ${q.linh} lính, hạng nguy hiểm ${lam(n - q.hang_nguy, 0)}/${n}`, k.x, k.z, { so: lam(d) })
      }
    }

    // ---------- mốc nhận đường: từ ngã rẽ nhìn thấy đỉnh công trình nào
    bao('Mốc nhận đường')
    if (!P.khoi) P.mon.forEach(m => {
      const q = P.mau[m[0]], t = q.cao + m[4]
      if (t < 6) return
      for (const v of q.hinh || [[q.khung[0], q.khung[1], q.khung[2], q.khung[1], q.khung[2], q.khung[3], q.khung[0], q.khung[3]]]) L.to(dat(v, m), k => { if (t > caoNhat[k]) caoNhat[k] = t })
    })
    const nga = ngaRe(P.duong), chan0 = new Map(), cua = c => { // ô thuộc chính công trình mốc, không tính là che
      if (chan0.has(c)) return chan0.get(c)
      const a = new Set(), cum = P.cum.find(q => q.ten === c.ten), ma = cum ? P.cum.indexOf(cum) : -1
      P.mon.forEach((m, i) => {
        const t = P.mau[m[0]]
        if (i === c.mon || Math.hypot(m[1] - c.x, m[2] - c.z) < 0.2 || (ma >= 0 && m[5] === ma && t.cao + m[4] > c.cao * 0.6)) for (const v of t.hinh || [[t.khung[0], t.khung[1], t.khung[2], t.khung[1], t.khung[2], t.khung[3], t.khung[0], t.khung[3]]]) L.to(dat(v, m), k => a.add(k))
      })
      chan0.set(c, a)
      return a
    }, thayMoc = (x, z, c) => {
      const d = Math.hypot(c.x - x, c.z - z), e = c.cao - 2 - N.mat // cần thấy được ít nhất 2 stud ở đỉnh
      if (e <= 0) return false
      const rieng = cua(c)
      for (let r = 2; r < d - 12; r += Math.max(1, L.o)) { const k = L.tai(x + (c.x - x) * r / d, z + (c.z - z) * r / d); if (k >= 0 && caoNhat[k] > N.mat + e * r / d && !rieng.has(k)) return false }
      return true
    }
    so.nga_re = nga.map(([x, z]) => ({ x: lam(x), z: lam(z), moc: P.moc.filter(c => c.chinh !== false && thayMoc(x, z, c)).map(c => c.ten) }))
    for (const q of so.nga_re) if (!q.moc.length) them('xem', 'moc', 'Ngã rẽ không thấy mốc', 'Đứng đây không nhìn thấy đỉnh công trình mốc nào', q.x, q.z)
    so.moc = P.moc.filter(c => c.chinh !== false).map(c => ({ ten: c.ten, cao: c.cao, thay_tu: so.nga_re.filter(q => q.moc.includes(c.ten)).length }))

    // ---------- đất chết
    bao('Đất thừa')
    const xaDiem = new Uint8Array(T.n).fill(1)
    const danh = (x, z, R, a, g) => { for (let j = Math.max(0, Math.floor((z - R - T.z0) / ot)); j <= Math.min(h - 1, (z + R - T.z0) / ot); j++) for (let i = Math.max(0, Math.floor((x - R - T.x0) / ot)); i <= Math.min(w - 1, (x + R - T.x0) / ot); i++) if (Math.hypot(T.x0 + (i + 0.5) * ot - x, T.z0 + (j + 0.5) * ot - z) < R) a[j * w + i] = g }
    for (const d of D) danh(d.x, d.z, cach.xa_diem, xaDiem, 0)
    if (P.vai === 'can-cu') for (const m of P.mon) if (P.mau[m[0]].nhom !== 'tuong') danh(m[1], m[2], cach.xa_diem * 0.6, xaDiem, 0)
    const dongNguoi = new Uint8Array(T.n)
    for (let k = 0; k < T.n; k++) if (dem[k] >= 0.01) dongNguoi[k] = 1
    const ganDong = khoangCach(dongNguoi, w, h, ot), chet = new Uint8Array(T.n)
    let tongChet = 0
    for (let k = 0; k < T.n; k++) if (ok[k] && xaDiem[k] && ganDong[k] > (P.vai === 'tran' ? 30 : 15)) { chet[k] = 1; tongChet++ }
    so.dat_chet = { stud2: Math.round(tongChet * ot * ot), phan_tram: lam(100 * tongChet * ot * ot / so.dat_di_toi) }
    const C = vung(chet, w, h), to = C.dt.map((v, i) => [v * ot * ot, i]).slice(1).filter(q => q[0] >= (P.vai === 'tran' ? 4000 : 400)).sort((a, b) => b[0] - a[0]).slice(0, 5)
    for (const [d, i] of to) { let x = 0, z = 0, n = 0; for (let k = 0; k < T.n; k++) if (C.so[k] === i) { x += T.x(k); z += T.z(k); n++ } them('xem', 'dat-thua', 'Đất ít ai cần tới', `${Math.round(d)} stud² xa mọi khu và gần như không chuyến nào đi qua`, x / n, z / n, { so: Math.round(d) }) }

    // ---------- tự nhiên
    bao('Độ tự nhiên')
    so.tu_nhien = []
    for (const [nhom, ten] of [['cay', 'Cây'], ['da', 'Đá'], ['nha', 'Nhà dân']]) {
      if (nhom === 'nha' && P.vai === 'tran') continue
      const ds = P.mon.filter(m => P.mau[m[0]].nhom === nhom).map(m => [m[1], m[2], m[0], m[3]])
      if (ds.length < 10) continue
      const o3 = nhom === 'nha' ? 40 : 30, co = new Set(ds.map(p => Math.floor(p[0] / o3) * 65536 + Math.floor(p[1] / o3))), kho = [...co], r2 = ngauNhien(7), that = langGieng(ds), gia2 = []
      for (let i = 0; i < 19; i++) gia2.push(langGieng(ds.map(() => { const c = kho[Math.floor(r2() * kho.length)], b = ((c % 65536) + 65536) % 65536, zz = b > 32767 ? b - 65536 : b, xx = Math.round((c - zz) / 65536); return [(xx + r2()) * o3, (zz + r2()) * o3] })))
      let lap = 0, cho = null
      const b = new Map()
      for (const p of ds) { const k = p[2] + Math.floor(p[0] / 30) + ',' + Math.floor(p[1] / 30); if (!b.has(k)) b.set(k, []); b.get(k).push(p) }
      for (const a of b.values()) for (let i = 0; i < a.length; i++) for (let j = 0; j < i; j++) if (Math.abs((a[i][3] - a[j][3] + 540) % 360 - 180) < 5 && Math.hypot(a[i][0] - a[j][0], a[i][1] - a[j][1]) < 30) { lap++; cho = cho || a[i] }
      const q = { nhom: ten, so: ds.length, chi_so: lam(that / (gia2.reduce((s, v) => s + v, 0) / 19), 2), cach_tb: lam(that), lap_goc: lap }
      so.tu_nhien.push(q)
      them('xem', 'tu-nhien', 'Độ đều của ' + ten.toLowerCase(), `Chỉ số láng giềng ${q.chi_so} (1 là rải ngẫu nhiên, càng lớn càng đều như kẻ ô); ${lap} cặp cùng mẫu, cùng góc đứng gần nhau`, cho ? cho[0] : ds[0][0], cho ? cho[1] : ds[0][1], { so: q.chi_so })
    }

    const MUC = { loi: 0, xem: 1, dat: 2 }
    ph.sort((a, b) => MUC[a.muc] - MUC[b.muc])
    bao('Xong', 1)
    const lopMau = new Float32Array(Math.ceil((P.khung[2] - P.khung[0]) / bn) * Math.ceil((P.khung[3] - P.khung[1]) / bn)).fill(NaN), lw = Math.ceil((P.khung[2] - P.khung[0]) / bn)
    for (const m of mau) lopMau[Math.floor((m[1] - P.khung[1]) / bn) * lw + Math.floor((m[0] - P.khung[0]) / bn)] = Math.sqrt(m[2] / Math.PI)
    const le = new Float32Array(T.n).fill(NaN)
    for (let k = 0; k < T.n; k++) if (ok[k]) { const q = L.tai(T.x(k), T.z(k)); le[k] = q < 0 ? 0 : 2 * thong[q] }
    return {
      so, phat_hien: ph, lop: {
        dong: { w, h, o: ot, d: Float32Array.from(dem, (v, k) => ok[k] ? v : NaN) },
        lo: { w: lw, h: lopMau.length / lw, o: bn, d: lopMau },
        rong: { w, h, o: ot, d: le },
        chet: { w, h, o: ot, d: Float32Array.from(chet, (v, k) => ok[k] ? v : NaN) },
      },
    }
  }

  function chiaDeu(d, buoc) { // các điểm cách đều dọc một đường gấp khúc
    const ra = []
    let con = 0
    for (let i = 1; i < d.length; i++) {
      const [x1, z1] = d[i - 1], [x2, z2] = d[i], l = Math.hypot(x2 - x1, z2 - z1)
      let t = con
      for (; t < l; t += buoc) ra.push([x1 + (x2 - x1) * t / l, z1 + (z2 - z1) * t / l])
      con = t - l
    }
    return ra
  }
  // cạnh ô vuông trống lớn nhất trong một vòng, theo trục của vòng
  function oVuong(L, v, toi) {
    const ux = v[2] - v[0], uz = v[3] - v[1], a = Math.hypot(ux, uz), vx = v[6] - v[0], vz = v[7] - v[1], b = Math.hypot(vx, vz), o = 0.5, n = Math.floor(a / o), m = Math.floor(b / o)
    let truoc = new Int32Array(n + 1), tot = 0
    for (let j = 0; j < m; j++) {
      const nay = new Int32Array(n + 1)
      for (let i = 0; i < n; i++) {
        const s = (i + 0.5) * o / a, t = (j + 0.5) * o / b, k = L.tai(v[0] + ux * s + vx * t, v[1] + uz * s + vz * t)
        nay[i + 1] = k >= 0 && !toi[k] ? 1 + Math.min(nay[i], truoc[i], truoc[i + 1]) : 0
        if (nay[i + 1] > tot) tot = nay[i + 1]
      }
      truoc = nay
    }
    return tot * o
  }
  // số lối vào: số đoạn đi được trên vòng tròn quanh khu; vật hẹp dưới 12 stud (gốc cây, xe) không tách một lối thành hai
  function loiVao(x, z, R, T, ok) {
    const n = Math.ceil(2 * Math.PI * R), a = new Uint8Array(n)
    for (let i = 0; i < n; i++) { const g = 2 * Math.PI * i / n, k = T.tai(x + R * Math.cos(g), z + R * Math.sin(g)); a[i] = k >= 0 && ok[k] ? 1 : 0 }
    const b = a.indexOf(1)
    if (b < 0) return 0
    let so = 1, kin = 0
    for (let i = 1; i < n; i++) { if (a[(b + i) % n]) { if (kin >= 12) so++; kin = 0 } else kin++ }
    return kin < 12 && so > 1 ? so - 1 : so
  }
  // ngã rẽ: điểm một đường chạm hay cắt đường khác, gộp các điểm cách nhau dưới 25 stud
  function ngaRe(ds) {
    const ra = [], them = (x, z) => { if (ra.every(p => Math.hypot(p[0] - x, p[1] - z) > 25)) ra.push([x, z]) }
    for (let a = 0; a < ds.length; a++) for (let b = 0; b < ds.length; b++) {
      if (a === b) continue
      for (let i = 1; i < ds[a].diem.length; i++) for (let j = 1; j < ds[b].diem.length; j++) {
        const [p, q] = [ds[a].diem[i - 1], ds[a].diem[i]], [r, s] = [ds[b].diem[j - 1], ds[b].diem[j]]
        const u = [q[0] - p[0], q[1] - p[1]], v = [s[0] - r[0], s[1] - r[1]], m = u[0] * v[1] - u[1] * v[0]
        if (Math.abs(m) > 1e-9) { const t = ((r[0] - p[0]) * v[1] - (r[1] - p[1]) * v[0]) / m, k = ((r[0] - p[0]) * u[1] - (r[1] - p[1]) * u[0]) / m; if (t >= 0 && t <= 1 && k >= 0 && k <= 1) them(p[0] + u[0] * t, p[1] + u[1] * t) }
      }
      for (const e of [ds[a].diem[0], ds[a].diem[ds[a].diem.length - 1]]) for (let j = 1; j < ds[b].diem.length; j++) {
        const r = ds[b].diem[j - 1], s = ds[b].diem[j], v = [s[0] - r[0], s[1] - r[1]], t = Math.max(0, Math.min(1, ((e[0] - r[0]) * v[0] + (e[1] - r[1]) * v[1]) / (v[0] ** 2 + v[1] ** 2 || 1)))
        if (Math.hypot(r[0] + v[0] * t - e[0], r[1] + v[1] * t - e[1]) < ds[b].rong / 2 + 2) them(e[0], e[1])
      }
    }
    return ra
  }

  return { doTatCa, vatChan, matDi, Luoi, DoThi, khoangCach, vung, ChiMuc, langGieng, ngaRe, oVuong, loiVao, ngauNhien, dat, quay, hop }
})
