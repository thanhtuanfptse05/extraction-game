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
  function nhanVat() {
    const goc = new T.Group(), J = {}, da = '#e8b58f', ao = '#5d7467', quan = '#474c57', giay = '#2f2a28';
    const noi = (ten, cha, x, y, z) => { const g = new T.Group(); g.position.set(x, y, z); (cha ? J[cha] : goc).add(g); return J[ten] = g; }, them = (ten, m, x, y, z) => { m.position.set(x, y, z); J[ten].add(m); return m; };
    noi('hong', 0, 0, 2.2, 0); them('hong', khoi(1.98, .42, .98, quan), 0, 0, 0);
    noi('than', 'hong', 0, .2, 0); them('than', khoi(2, 1.6, 1, ao), 0, .8, 0); them('than', khoi(1.5, .9, .16, '#434f4a', .06), 0, .92, -.53); them('than', khoi(2.06, .2, 1.06, '#33353d', .05), 0, .08, 0);
    noi('dau', 'than', 0, 1.6, 0); them('dau', khoi(1.18, 1.14, 1.14, da, .3), 0, .6, 0); them('dau', khoi(1.26, .52, 1.24, '#4a3527', .2), 0, 1.0, .03); them('dau', khoi(1.24, .7, .4, '#4a3527', .16), 0, .72, .44);
    for (const s of [-1, 1]) { const m = new T.Mesh(new T.SphereGeometry(.075, 12, 10), new T.MeshBasicMaterial({ color: mau('#20232f') })); m.scale.set(1, 1.5, .5); them('dau', m, s * .23, .62, -.565); }
    const mieng = new T.Mesh(new T.SphereGeometry(.1, 14, 10), new T.MeshBasicMaterial({ color: mau('#5a2a26') })); mieng.scale.set(1.2, .4, .4); them('dau', mieng, 0, .33, -.555); J.mieng = mieng;
    for (const [k, s] of [['P', 1], ['T', -1]]) {
      noi('vai' + k, 'than', s, .8 + .563, 0); them('vai' + k, khoi(.98, 1.17, .98, ao), s * .5, -.394, 0);
      noi('khuyu' + k, 'vai' + k, s * .5, -.728, 0); them('khuyu' + k, khoi(.94, 1.05, .94, ao), 0, -.259, 0); them('khuyu' + k, khoi(1, .18, 1, '#434f4a', .05), 0, -.66, 0);
      noi('co' + k, 'khuyu' + k, 0, -.76, 0); them('co' + k, khoi(.9, .34, .9, da, .12), 0, -.125, 0);
      noi('dui' + k, 'hong', s * .5, -.2, 0); them('dui' + k, khoi(.98, 1.22, .98, quan), 0, -.421, 0);
      noi('goi' + k, 'dui' + k, 0, -.822, 0); them('goi' + k, khoi(.94, 1.19, .94, quan), 0, -.379, 0);
      noi('chan' + k, 'goi' + k, 0, -.926, 0); them('chan' + k, khoi(1, .34, 1.12, giay, .1), 0, -.11, -.06);
      const g = new T.Group(); g.rotation.x = -Math.PI / 2; J['co' + k].add(g); J['cam' + k] = g;
    }
    const b = J.balo = new T.Group(); J.than.add(b); const bb = (m, x, y, z) => { m.position.set(x, y, z); b.add(m); }; bb(khoi(1.5, 1.5, .62, '#6b6a45', .14), 0, .84, .84); bb(khoi(1.1, .6, .24, '#59583a', .08), 0, .55, 1.22); bb(khoi(1.6, .3, .7, '#7c7a50', .12), 0, 1.6, .84); for (const s of [-1, 1]) bb(khoi(.2, 1.5, .1, '#59583a', .04), s * .55, .86, -.6 + .06);
    // băng cứu thương: cuộn trong tay phải, các vòng băng trên cẳng tay trái, dải băng nối hai chỗ
    const vai = '#f3efe3', cu = J.cuon = new T.Group(), tr = (r0, h, c) => { const g = new T.CylinderGeometry(r0, r0, h, 20).toNonIndexed(), [G, E] = lamLuoi(new Float32Array(g.attributes.position.array), null, .02, 50), n = new T.Group(), t = new T.Mesh(G, new T.MeshStandardMaterial({ color: mau(c), roughness: .95 })); t.castShadow = true; n.add(t, new T.Mesh(E, muc)); return n; };
    cu.add(tr(.24, .3, vai)); const loi = tr(.09, .34, '#c9b892'); cu.add(loi); cu.position.set(0, -.44, 0); J.coT.add(cu);
    J.vong = [...Array(7)].map((_, i) => { const m = khoi(1.05 + (i % 2) * .03, .17, 1.05 + (i % 2) * .03, i % 2 ? '#e6e0cf' : vai, .07, .014); m.position.set(0, -.68 + i * .115, 0); m.rotation.set((i % 2 ? 4 : -4) * D, 0, (i % 2 ? -5 : 5) * D); J.khuyuP.add(m); return m; });
    J.dai = new T.Mesh(new T.BoxGeometry(.24, 1, .03), new T.MeshStandardMaterial({ color: mau(vai), roughness: .95 })); goc.add(J.dai);
    const bay = new T.Group(); bay.visible = false; return { goc, J, bay };
  }
  // Dáng nghỉ và vài dáng suy ra từ dáng đã giải
  function chuanDang(d) {
    d.nghiP = [4, 0, 5, 14, 0, 0, 0]; d.nghiT = [4, 0, -5, 14, 0, 0, 0]; d.ct_lay2 = d.ct_mo; d.ts_day = d.ts_day || d.an_dua; d.vut_can = [58, 0, 14, 20, 0, 0, 0]; d.ts_nam = [-22, 0, -10, 62, 0, 0, 0];
    const q = {}; for (const [k, a] of Object.entries(d)) q[k] = [qu(a.slice(0, 3)), qu([a[3], 0, 0]), qu(a.slice(4, 7))]; return q;
  }
  const tim = (ds, x) => { let i = ds.findIndex(k => x < k[0]); if (i < 0) i = ds.length; const a = ds[Math.max(0, i - 1)], b = ds[Math.min(ds.length - 1, i)]; return [a[1], b[1], a === b ? 0 : EM[b[2] || 'm']((x - a[0]) / (b[0] - a[0]))]; };
  // chia thời gian dùng thành vào + n lần lặp cho khít, đoạn ra chạy sau khi món có tác dụng
  function nhip(h, dung) { const vao = Math.min(h.vao, dung * .34), n = h.mot ? 1 : Math.max(1, Math.round((dung - vao) / h.lap)); return { vao, n, lap: (dung - vao) / n, dung, dai: dung + h.ra }; }
  // Ghép một khoảnh khắc ra dáng. Khuỷu và cổ tay trễ hơn vai, thân đi trước một nhịp: tay quất theo người chứ không cứng.
  function luc(h, c, t) { t = Math.max(0, Math.min(c.dai, t)); if (t < c.vao) return { K: h.vao_, x: t / c.vao, vong: 0 }; if (t < c.dung) { const y = (t - c.vao) / c.lap, v = Math.min(c.n - 1, Math.floor(y)); return { K: h.lap_, x: y - v, vong: v, giua: true }; } return { K: h.ra_, x: Math.min(1, (t - c.dung) / h.ra), vong: c.n - 1, xong: true }; }
  function dang(J, Q, h, c, t) {
    const TRE = [0, .018, .034];
    for (const s of ['P', 'T']) ['vai', 'khuyu', 'co'].forEach((k, i) => { const l = luc(h, c, t - TRE[i]), [a, b, e] = tim(l.K[s], l.x); J[k + s].quaternion.copy(Q[a][i]).slerp(Q[b][i], e); });
    for (const [s, som] of [['than', .02], ['dau', 0]]) { const l = luc(h, c, t + (t < c.dung - .03 ? som : 0)), [a, b, k] = tim(l.K[s], l.x); J[s].quaternion.copy(qu(a.map((v, i) => v + (b[i] - v) * k))); }
  }
  const CUNG = new Set(['nu9']); // vỏ cứng, không bóp bẹp
  function dat(nv, Q, h, dung, t, buoc) {
    const { J } = nv, c = nhip(h, dung), o = nv.mon, tv = h.vut === undefined ? 1e9 : dung + h.vut, mem = (a, b, x) => { x = Math.max(0, Math.min(1, (x - a) / (b - a))); return x * x * (3 - 2 * x); };
    const l = luc(h, c, t), { giua, x, vong } = l; dang(J, Q, h, c, t);
    // chân: đứng thở hoặc đi bộ
    const w = buoc * 2 * Math.PI, di = nv.di || 0, sw = Math.sin(w);
    J.hong.position.y = 2.2 - .05 * di * Math.abs(Math.cos(w)) - (1 - di) * .02 * (1 - Math.cos(w * .5)); J.hong.quaternion.copy(qu([-3 * di, 7 * sw * di, 0])); J.than.quaternion.premultiply(qu([0, -7 * sw * di, 0]));
    for (const [s, e] of [['P', 1], ['T', -1]]) { const z = Math.sin(w) * e, g = Math.max(0, Math.cos(w) * e); J['dui' + s].quaternion.copy(qu([di * (26 * z + 8 * g), 0, 0])); J['goi' + s].quaternion.copy(qu([-di * (8 + 38 * g), 0, 0])); J['chan' + s].quaternion.copy(qu([di * (4 - 16 * z + 14 * g), 0, 0])); }
    // món hiện từ lúc tay chạm hông tới khi dùng xong
    const co = t >= c.vao * .42 && t < (h.bang ? dung + h.ra * .5 : dung); J.camP.visible = h.tay === 'P' && !h.bang && (co || (t >= dung && t < tv)); J.camT.visible = false;
    // ống tiêm: xoay một vòng trong tay lúc giơ lên, nút thụt và thuốc sáng lên lúc ấn, vỏ vẩy bỏ sau khi có tác dụng
    if (h.xoay && o && o.nut) {
      const w1 = l.K === h.vao_ ? mem(...h.xoay, x) : 1; J.camP.rotation.set(-Math.PI / 2, 0, 0); J.camP.rotateZ(2 * Math.PI * (1 - w1));
      const an = giua ? mem(h.bam[0], h.bam[0] + .14, x) : l.xong ? 1 : 0, sg = giua ? mem(h.bam[0], h.bam[0] + .08, x) * (1 - mem(h.bam[1] - .1, 1, x)) : 0;
      o.nut.position.z = o.nut.z0 + (o.nguoc ? .055 : -.055) * an; if (o.sang) o.sang.color.copy(o.mau).multiplyScalar(giua && x > h.bam[0] ? .45 + 1.9 * sg : l.xong ? .3 : .75);
    }
    // vứt: món rời tay lúc tv, bay theo đường ném, nảy một lần rồi nằm yên
    if (h === HOAT.uong && o) { const e = l.xong && !CUNG.has(nv.ma) ? mem(h.bop[0], h.bop[1], x) : 0; o.scale.set(1 + .14 * e, 1 - .45 * e, 1 + .05 * e); o.children.length && o.rotation.set(0, 0, .22 * e); }
    if (h === HOAT.an && o) o.scale.setScalar(l.xong ? h.con : 1 - (1 - h.con) * (giua ? (vong + (x > .4 ? 1 : 0)) / c.n : 0));
    nv.bay.visible = !!o && t >= tv;
    if (nv.bay.visible) {
      if (o.parent !== nv.bay) { dang(J, Q, h, c, tv); nv.goc.updateMatrixWorld(true); o.updateMatrixWorld(true); nv.m0 = o.matrixWorld.clone(); nv.cho = o.parent; dang(J, Q, h, c, t); nv.goc.updateMatrixWorld(true); nv.q0 = o.quaternion.clone(); nv.v0 = o.position.clone(); nv.bay.add(o); }
      o.position.set(0, 0, 0); o.quaternion.identity(); o.scale.set(1, 1, 1); const p = V(), q = new T.Quaternion(), k = V(); nv.m0.decompose(p, q, k); nv.bay.scale.copy(k);
      const v = h.nem.v, G = 13, S = .14, cham = (v[1] + Math.sqrt(v[1] * v[1] + 4 * G * Math.max(0, p.y - S))) / (2 * G), s = t - tv, nay = .3 * (2 * G * cham - v[1]), lau = nay / G, s2 = Math.max(0, Math.min(lau, s - cham)), s1 = Math.min(s, cham);
      nv.bay.position.set(p.x + v[0] * (s1 + .45 * s2), s < cham ? p.y + v[1] * s - G * s * s : S + nay * s2 - G * s2 * s2, p.z + v[2] * (s1 + .45 * s2));
      nv.bay.quaternion.setFromAxisAngle(V(...h.nem.truc).normalize(), h.nem.quay * (s1 + .5 * s2)).multiply(q);
    } else if (o && o.parent === nv.bay) { nv.cho.add(o); o.position.copy(nv.v0); o.quaternion.copy(nv.q0); }
    // băng: vòng băng dày dần trên cẳng tay phải, dải băng nối tới cuộn, giật đứt ở cuối
    const b = !!h.bang, tien = giua ? (vong + x) / c.n : l.xong ? 1 : 0; J.cuon.visible = b && co; J.cuon.scale.set(1 - .35 * tien, 1, 1 - .35 * tien);
    let bac = -1; J.vong.forEach((m, i) => { const n = Math.max(0, Math.min(1, tien * 7 - i)); m.visible = b && t >= c.vao && t < dung + h.ra * .95 && n > 0; if (m.visible) bac = i; });
    J.dai.visible = b && bac >= 0 && (giua || (l.xong && x < h.dut)); if (J.dai.visible) { nv.goc.updateMatrixWorld(true); const A = J.cuon.localToWorld(V(0, 0, 0)), tam = J.vong[bac].localToWorld(V(0, 0, 0)), truc = J.vong[bac].localToWorld(V(0, 1, 0)).sub(tam).normalize(), ra = A.clone().sub(tam); ra.addScaledVector(truc, -ra.dot(truc)).normalize(); const B = tam.clone().addScaledVector(ra, .5), dd = A.clone().sub(B); J.dai.position.copy(A).add(B).multiplyScalar(.5); J.dai.scale.set(1, Math.max(.01, dd.length()), 1); const Y = dd.normalize(), Z = V().crossVectors(truc, Y).normalize(), X = V().crossVectors(Y, Z); J.dai.quaternion.setFromRotationMatrix(new T.Matrix4().makeBasis(X, Y, Z)); }
    J.mieng.scale.y = h === HOAT.an && giua ? (x < .42 ? .4 + 1.3 * Math.min(1, x / .24) : .4 + .5 * Math.abs(Math.sin((x - .42) * 15))) : h === HOAT.uong && giua ? .9 : h === HOAT.tang && giua && x > .31 && x < .8 ? .9 : .4;
    return { c, giua, x, vong };
  }
  async function dungMon(d) { // lưới món từ dữ liệu, kèm viền
    const g = new T.Group();
    for (const l of d.lu) { const p = Float32Array.from(l.p, x => x / 1000), u = l.u && Float32Array.from(l.u, x => x / 4096), [G, E] = lamLuoi(p, u, .018), v = new T.MeshStandardMaterial({ roughness: .7, color: l.anh ? 0xffffff : mau('#' + l.mau) });
      if (l.anh) { const im = new Image(); im.src = 'data:image/webp;base64,' + l.anh; await im.decode(); const x = new T.Texture(im); x.encoding = T.sRGBEncoding; x.wrapS = x.wrapT = T.RepeatWrapping; x.needsUpdate = true; v.map = x; }
      const m = new T.Mesh(G, v); m.castShadow = true; g.add(m, new T.Mesh(E, muc)); }
    return g;
  }
  const anh64 = async (s, mauSac) => { const im = new Image(); im.src = 'data:image/webp;base64,' + s; await im.decode(); const x = new T.Texture(im); if (mauSac) x.encoding = T.sRGBEncoding; x.anisotropy = 4; x.needsUpdate = true; return x; };
  // ống tiêm đã dựng thành model: có nút bấm thụt được (g.nut) và mảnh sáng (g.sang)
  async function dungOng(d) {
    const g = new T.Group(), tr = new T.Group(), k = {}, m = await anh64(d.anh, 1), c = await anh64(d.chat); tr.rotation.x = -Math.PI / 2; g.add(tr);
    for (const [t, q] of Object.entries(d.khop)) { const e = new T.Group(), a = q.cha ? d.khop[q.cha].goc : [0, 0, 0]; e.position.set(...q.goc.map((v, i) => v - a[i])); e.z0 = e.position.z; (q.cha ? k[q.cha] : tr).add(e); k[t] = e; }
    const vl = new T.MeshStandardMaterial({ map: m, roughnessMap: c, metalnessMap: c, roughness: 1, metalness: .55, emissive: 0xffffff, emissiveMap: m, emissiveIntensity: .1 });
    for (const [t, q] of Object.entries(d.manh)) { const G = new T.BufferGeometry(); G.setAttribute('position', new T.BufferAttribute(Float32Array.from(q.p, x => x / 2e4), 3)); if (q.n) G.setAttribute('normal', new T.BufferAttribute(Float32Array.from(q.n, x => x / 100), 3)); if (q.u) G.setAttribute('uv', new T.BufferAttribute(Float32Array.from(q.u, x => x / 8192), 2)); G.setIndex(q.i);
      let v = vl; if (q.loai === 'vien') v = new T.MeshBasicMaterial({ color: mau('#20232f') }); if (q.loai === 'sang') { v = new T.MeshBasicMaterial({ color: mau('#' + q.mau.slice(0, 6)) }); g.sang = v; g.mau = v.color.clone(); }
      const o = new T.Mesh(G, v); o.castShadow = q.loai === 'than'; k[t.split('_')[0]].add(o); }
    g.nut = k.Nut; return g;
  }
  const XOAY_NHAN = { 1: 200, '-1': 0 }; // xoay quanh trục ống cho nhãn hướng ra ngoài
  // đặt món trong tay: món dài nằm ngang thì dựng đứng; đồ ăn, đồ uống thì cho đầu trên chạm miệng dù món cao thấp khác nhau
  function datMon(m, ma, co, Q) {
    const l = MON[ma][1]; let cao = co[1]; 
    // ống vuông góc với thân lúc chích
    if (l === 'tang') { const q = Q.ts_ap, tay = q[0].clone().multiply(q[1]).multiply(q[2]).multiply(qu([-90, 0, 0])).invert(), ng = ma[0] === 'c' ? -1 : 1; m.nguoc = ng < 0; m.quaternion.copy(tay.multiply(new T.Quaternion().setFromUnitVectors(V(0, 1, 0), V(-.06, .14, -1).normalize().multiplyScalar(ng)))).multiply(qu([0, XOAY_NHAN[ng], 0])); }
    if (l === 'an' && co[2] > co[1] * 1.5) { m.rotation.x = -Math.PI / 2; cao = co[2]; }
    if (l === 'an') m.position.y = .38 - cao / 2; if (l === 'uong') m.position.y = .5 - cao / 2;
  }
  function canh(cv) {
    const R = new T.WebGLRenderer({ canvas: cv, antialias: true, preserveDrawingBuffer: true }); R.outputEncoding = T.sRGBEncoding; R.shadowMap.enabled = true; R.shadowMap.type = T.PCFSoftShadowMap;
    const C = new T.Scene(); C.background = new T.Color('#a9c7d6'); C.fog = new T.Fog(new T.Color('#a9c7d6'), 26, 60);
    C.add(new T.HemisphereLight(0xdfeaff, 0x7d8468, .85)); const s = new T.DirectionalLight(0xfff0d6, 1.25); s.position.set(5, 11, -4); s.castShadow = true; s.shadow.mapSize.setScalar(1024); Object.assign(s.shadow.camera, { left: -6, right: 6, top: 8, bottom: -4, near: 1, far: 26 }); s.shadow.normalBias = .03; C.add(s);
    const f = new T.DirectionalLight(0xcfe0ff, .35); f.position.set(-4, 4, 8); C.add(f);
    const dat_ = new T.Mesh(new T.PlaneGeometry(160, 160), new T.MeshStandardMaterial({ color: mau('#8b9a72'), roughness: 1 })); dat_.rotation.x = -Math.PI / 2; dat_.receiveShadow = true; C.add(dat_);
    const vach = new T.Group(); C.add(vach); for (let i = -10; i <= 10; i++) { const m = khoi(3.4, .12, .5, '#7a8763', .05, 0); m.children[1].visible = false; m.position.set(0, -.02, i * 4); vach.add(m); }
    for (const [x, z, w, h, c] of [[-9, -14, 5, 6, '#a7aaa2'], [10, -18, 6, 9, '#9aa3a6'], [-13, 6, 4, 5, '#a9a291'], [12, 9, 5, 4, '#9aa3a6']]) { const m = khoi(w, h, w, c, .1, .04); m.position.set(x, h / 2, z); C.add(m); }
    return { R, C, vach, s };
  }
  return { nhanVat, chuanDang, dat, nhip, dungMon, dungOng, datMon, canh, T, V };
})();
