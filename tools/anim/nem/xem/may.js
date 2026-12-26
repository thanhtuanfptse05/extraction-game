// Nhân vật R15 và máy diễn. Trục giống Roblox: Y lên, nhân vật nhìn về -Z, đơn vị stud, góc độ theo CFrame.Angles.
const May = (() => {
  const T = THREE, D = Math.PI / 180, V = (x, y, z) => new T.Vector3(x, y, z);
  const EM = { s: x => { const y = x ** 1.35; return 1 - (1 - y) ** 3; }, d: x => x, m: x => x * x * (3 - 2 * x), v: x => x * x, r: x => 1 - (1 - x) ** 2, n: x => 1 + 2.2 * (x - 1) ** 3 + 1.2 * (x - 1) ** 2 };
  const qu = a => new T.Quaternion().setFromEuler(new T.Euler(a[0] * D, a[1] * D, a[2] * D, 'XYZ'));
  const mau = c => new T.Color(c).convertSRGBToLinear(), muc = new T.MeshBasicMaterial({ color: mau('#20232f'), side: T.BackSide });
  // pháp tuyến mềm theo góc gãy, và vỏ viền đẩy ra theo pháp tuyến chung
  function lamLuoi(p, u, day, gay = 38) {
    const n = p.length / 9, fn = [], o = new Map(), kh = i => Math.round(p[i] * 500) + '_' + Math.round(p[i + 1] * 500) + '_' + Math.round(p[i + 2] * 500), K = [], a = V(), b = V(), c = V();
    for (let t = 0; t < n; t++) { a.fromArray(p, t * 9); b.fromArray(p, t * 9 + 3).sub(a); c.fromArray(p, t * 9 + 6).sub(a); fn.push(b.cross(c).clone()); for (let k = 0; k < 3; k++) { const q = kh(t * 9 + k * 3); K.push(q); o.has(q) ? o.get(q).push(t) : o.set(q, [t]); } }
    const dv = fn.map(x => x.clone().normalize()), N = new Float32Array(p.length), W = new Float32Array(p.length), cg = Math.cos(gay * D), chung = new Map();
    for (const [q, ds] of o) { const s = V(), co = []; for (const t of ds) if (!co.some(x => x.dot(dv[t]) > .95)) { co.push(dv[t]); s.add(dv[t]); } chung.set(q, s.normalize()); }
    for (let i = 0; i < n * 3; i++) { const t = i / 3 | 0, s = V(); for (const x of o.get(K[i])) if (dv[x].dot(dv[t]) >= cg) s.add(fn[x]); s.normalize().toArray(N, i * 3); const w = chung.get(K[i]); for (let k = 0; k < 3; k++) W[i * 3 + k] = p[i * 3 + k] + w.getComponent(k) * day; }
    const G = new T.BufferGeometry(); G.setAttribute('position', new T.BufferAttribute(p, 3)); G.setAttribute('normal', new T.BufferAttribute(N, 3)); if (u) G.setAttribute('uv', new T.BufferAttribute(u, 2));
    const E = new T.BufferGeometry(); E.setAttribute('position', new T.BufferAttribute(W, 3)); return [G, E];
  }
  function khoi(w, h, d, c, r = .09, day = .028) { // hộp bo góc
    const g = new T.BoxGeometry(w, h, d, 6, 6, 6), P = g.attributes.position, m = [w / 2 - r, h / 2 - r, d / 2 - r], v = V(), q = V(), L = [w, h, d], buoc = [-1, -.96, -.88, 0, .88, .96, 1];
    for (let i = 0; i < P.count; i++) { v.fromBufferAttribute(P, i); for (let k = 0; k < 3; k++) { const e = Math.round((v.getComponent(k) / L[k] + .5) * 6), z = [-1, -1, -1, 0, 1, 1, 1][e], f = [0, .42, 1, 1, 1, .42, 0][e]; q.setComponent(k, z * m[k]); v.setComponent(k, e === 3 ? 0 : z * (m[k] + r * (1 - f))); } const e = v.clone().sub(q); if (e.length() > 1e-6) { const mx = Math.max(Math.abs(e.x), Math.abs(e.y), Math.abs(e.z)); e.normalize().multiplyScalar(Math.min(r, mx)); } v.copy(q).add(e); P.setXYZ(i, v.x, v.y, v.z); }
    const p = new Float32Array(g.toNonIndexed().attributes.position.array), [G, E] = lamLuoi(p, null, day, 50), n = new T.Group(), t = new T.Mesh(G, new T.MeshStandardMaterial({ color: mau(c), roughness: .85 })); t.castShadow = t.receiveShadow = true; n.add(t, new T.Mesh(E, muc)); return n;
  }
  function nhanVat(ao = '#5d7467', giap = '#434f4a', quan = '#474c57', toc = '#4a3527') {
    const goc = new T.Group(), J = {}, da = '#e8b58f', giay = '#2f2a28';
    const noi = (ten, cha, x, y, z) => { const g = new T.Group(); g.position.set(x, y, z); (cha ? J[cha] : goc).add(g); return J[ten] = g; }, them = (ten, m, x, y, z) => { m.position.set(x, y, z); J[ten].add(m); return m; };
    noi('hong', 0, 0, 2.2, 0); them('hong', khoi(1.98, .42, .98, quan), 0, 0, 0);
    noi('than', 'hong', 0, .2, 0); them('than', khoi(2, 1.6, 1, ao), 0, .8, 0); them('than', khoi(1.5, .9, .16, giap, .06), 0, .92, -.53); them('than', khoi(2.06, .2, 1.06, '#33353d', .05), 0, .08, 0);
    noi('dau', 'than', 0, 1.6, 0); them('dau', khoi(1.18, 1.14, 1.14, da, .3), 0, .6, 0); them('dau', khoi(1.26, .52, 1.24, toc, .2), 0, 1.0, .03); them('dau', khoi(1.24, .7, .4, toc, .16), 0, .72, .44);
    for (const s of [-1, 1]) { const m = new T.Mesh(new T.SphereGeometry(.075, 12, 10), new T.MeshBasicMaterial({ color: mau('#20232f') })); m.scale.set(1, 1.5, .5); them('dau', m, s * .23, .62, -.565); }
    const mieng = new T.Mesh(new T.SphereGeometry(.1, 14, 10), new T.MeshBasicMaterial({ color: mau('#5a2a26') })); mieng.scale.set(1.2, .4, .4); them('dau', mieng, 0, .33, -.555); J.mieng = mieng;
    for (const [k, s] of [['P', 1], ['T', -1]]) {
      noi('vai' + k, 'than', s, .8 + .563, 0); them('vai' + k, khoi(.98, 1.17, .98, ao), s * .5, -.394, 0);
      noi('khuyu' + k, 'vai' + k, s * .5, -.728, 0); them('khuyu' + k, khoi(.94, 1.05, .94, ao), 0, -.259, 0); them('khuyu' + k, khoi(1, .18, 1, giap, .05), 0, -.66, 0);
      noi('co' + k, 'khuyu' + k, 0, -.76, 0); them('co' + k, khoi(.9, .34, .9, da, .12), 0, -.125, 0);
      noi('dui' + k, 'hong', s * .5, -.2, 0); them('dui' + k, khoi(.98, 1.22, .98, quan), 0, -.421, 0);
      noi('goi' + k, 'dui' + k, 0, -.822, 0); them('goi' + k, khoi(.94, 1.19, .94, quan), 0, -.379, 0);
      noi('chan' + k, 'goi' + k, 0, -.926, 0); them('chan' + k, khoi(1, .34, 1.12, giay, .1), 0, -.11, -.06);
      const g = new T.Group(); g.rotation.x = -Math.PI / 2; J['co' + k].add(g); J['cam' + k] = g;
    }
    return { goc, J };
  }
  const tim = (ds, x) => { let i = ds.findIndex(k => x < k[0]); if (i < 0) i = ds.length; const a = ds[Math.max(0, i - 1)], b = ds[Math.min(ds.length - 1, i)]; return [a[1], b[1], a === b ? 0 : EM[b[2] || 'm']((x - a[0]) / (b[0] - a[0]))]; };
  function chuanDang(d) { d.nghiP = [4, 0, 5, 14, 0, 0, 0]; d.nghiT = [4, 0, -5, 14, 0, 0, 0]; const q = {}; for (const [k, a] of Object.entries(d)) q[k] = [qu(a.slice(0, 3)), qu([a[3], 0, 0]), qu(a.slice(4, 7))]; return q; }
  // K: {P, T: khóa dáng tay; than, dau, hong: khóa góc; chan: khóa [duiP, goiP, duiT, goiT, hạ hông]}. Khuỷu, cổ tay trễ hơn vai để tay có lực quất.
  const TRE = [0, .018, .034], so_ = (K, t, md) => { if (!K) return md; const [a, b, e] = tim(K, t); return a.map((v, i) => v + (b[i] - v) * e); };
  function dang(nv, Q, K, t) {
    const { J } = nv, E = (k, a) => J[k].quaternion.copy(qu(a));
    for (const s of ['P', 'T']) ['vai', 'khuyu', 'co'].forEach((k, i) => { const [a, b, e] = tim(K[s], t - TRE[i]); J[k + s].quaternion.copy(Q[a][i]).slerp(Q[b][i], e); });
    const c = so_(K.chan, t, [0, 0, 0, 0, 0]), h = so_(K.hong, t, [0, 0, 0]), th = .012 * Math.sin(t * 2.4);
    E('than', so_(K.than, t + .02, [0, 0, 0])); E('dau', so_(K.dau, t, [0, 0, 0])); E('hong', h); J.hong.position.y = 2.2 - c[4] + th * .5;
    for (const [s, i] of [['P', 0], ['T', 2]]) { E('dui' + s, [c[i] - h[0], 0, 0]); E('goi' + s, [-c[i + 1], 0, 0]); E('chan' + s, [c[i + 1] - c[i], 0, 0]); }
  }
  function canh(cv) {
    const R = new T.WebGLRenderer({ canvas: cv, antialias: true, preserveDrawingBuffer: true }); R.outputEncoding = T.sRGBEncoding; R.shadowMap.enabled = true; R.shadowMap.type = T.PCFSoftShadowMap;
    const C = new T.Scene(); C.background = new T.Color('#bcd3dd'); C.fog = new T.Fog(new T.Color('#bcd3dd'), 50, 130);
    C.add(new T.HemisphereLight(0xdfeaff, 0x7d8468, .85)); const s = new T.DirectionalLight(0xfff0d6, 1.12); s.position.set(16, 34, -8); s.target.position.set(0, 0, -16); C.add(s.target); s.castShadow = true; s.shadow.mapSize.setScalar(2048); Object.assign(s.shadow.camera, { left: -26, right: 26, top: 30, bottom: -24, near: 1, far: 80 }); s.shadow.normalBias = .06; C.add(s);
    const f = new T.DirectionalLight(0xcfe0ff, .35); f.position.set(-4, 4, 8); C.add(f);
    const dat_ = new T.Mesh(new T.PlaneGeometry(260, 260), new T.MeshStandardMaterial({ color: mau('#87966b'), roughness: 1 })); dat_.rotation.x = -Math.PI / 2; dat_.receiveShadow = true; C.add(dat_);
    const san = new T.Mesh(new T.PlaneGeometry(44, 70), new T.MeshStandardMaterial({ color: mau('#989079'), roughness: 1 })); san.rotation.x = -Math.PI / 2; san.position.set(0, .015, -20); san.receiveShadow = true; C.add(san);
    for (let i = -1; i <= 1; i++) { const m = new T.Mesh(new T.PlaneGeometry(.16, 70), new T.MeshBasicMaterial({ color: mau('#7f7764') })); m.rotation.x = -Math.PI / 2; m.position.set(i * 11, .02, -20); C.add(m); }
    for (let i = 0; i < 7; i++) { const m = new T.Mesh(new T.PlaneGeometry(44, .16), new T.MeshBasicMaterial({ color: mau('#7f7764') })); m.rotation.x = -Math.PI / 2; m.position.set(0, .02, 10 - i * 10); C.add(m); }
    // vài khối cảnh để ước cỡ: tường thấp, thùng, nhà xa
    for (const [x, z, w, h, d, c, y] of [[-15, -24, 7, 4.2, 1.6, '#a7aaa2'], [19, -31, 1.6, 4.2, 8, '#a7aaa2'], [18.5, -20, 3.6, 3.6, 3.6, '#a08a63'], [17.6, -16.2, 2.8, 2.8, 2.8, '#ad976f'], [-26, -52, 14, 16, 10, '#b4a894'], [2, -62, 20, 11, 9, '#a3abab'], [28, -50, 12, 20, 11, '#b0a290'], [-33, -20, 9, 12, 14, '#a3abab'], [34, -14, 9, 10, 14, '#b4a894'], [-12, 9, 4, 4, 4, '#a08a63']]) { const m = khoi(w, h, d, c, .12, .05); m.position.set(x, h / 2, z); C.add(m); }
    return { R, C, s };
  }
  return { nhanVat, chuanDang, dang, canh, khoi, tim, qu, mau, muc, EM, T, V, D };
})();
