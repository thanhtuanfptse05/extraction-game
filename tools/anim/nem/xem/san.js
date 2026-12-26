// Sân diễn: ghép nhân vật, món, đường bay, hiệu ứng và người trúng theo một mốc thời gian t.
const San = (() => {
  const T = THREE, { V, D, mau } = May, { mem, kep, giam, h, O } = Hat, G = 30, ROI = V(2.6, 0, -25), LAN_VUNG = 3;
  let C, R, nv, bia, Q, env, nap = {}, S = null, coc, vet, bat, chotT, roi; const doi = p => V(p[0], p[2], -p[1]), qa = (x, a) => new T.Quaternion().setFromAxisAngle(x, a), X = V(1, 0, 0);
  function dung(cv) {
    const c = May.canh(cv); R = c.R; C = c.C; nv = May.nhanVat(); bia = May.nhanVat('#8a5a4a', '#5b3c33', '#4d4640', '#2c2624'); C.add(nv.goc, bia.goc); Q = May.chuanDang(DANG); Hat.dau(C);
    const E = new T.Scene(), hop = (w, h, d, x, y, z, k) => { const m = new T.Mesh(new T.BoxGeometry(w, h, d), new T.MeshBasicMaterial({ color: new T.Color(...k), side: T.DoubleSide })); m.position.set(x, y, z); E.add(m); }; hop(20, 20, 20, 0, 0, 0, [.5, .54, .58]); hop(9, .1, 9, 0, 8, 0, [4.4, 4.3, 4.1]); hop(.1, 6, 5, -9, 2, 0, [2.4, 2.6, 3]); hop(20, .1, 20, 0, -9, 0, [.42, .40, .34]); env = new T.PMREMGenerator(R).fromScene(E, .03).texture;
    coc = new T.Group(); const than = May.khoi(1.1, 6.2, 1.1, '#a07c4e', .16, .03), dem = May.khoi(1.4, 2.6, 1.4, '#c9ab74', .2, .03), de = May.khoi(2.6, .5, 2.6, '#6f6a60', .1, .03); than.position.y = 3.1; dem.position.y = 4.1; de.position.y = .25; coc.add(than, dem, de); for (const y of [3.2, 5]) { const d = May.khoi(1.5, .22, 1.5, '#7b5b38', .06, .02); d.position.y = y; coc.add(d); } C.add(coc);
    bat = May.khoi(.2, .36, .13, '#b9bec2', .04, .014); bat.position.set(0, -.46, -.12); nv.J.coT.add(bat);
    const g = new T.BufferGeometry(), n = 16; g.setAttribute('position', new T.BufferAttribute(new Float32Array(n * 6), 3)); g.setAttribute('color', new T.BufferAttribute(new Float32Array(n * 8), 4)); const ix = []; for (let i = 0; i < n - 1; i++) ix.push(i * 2, i * 2 + 1, i * 2 + 2, i * 2 + 1, i * 2 + 3, i * 2 + 2); g.setIndex(ix); vet = new T.Mesh(g, new T.MeshBasicMaterial({ vertexColors: true, transparent: true, side: T.DoubleSide, depthWrite: false })); vet.frustumCulled = false; vet.renderOrder = 9; C.add(vet);
    return R;
  }
  const L = new T.TextureLoader(), anh = (u, s) => new Promise((ok, loi) => L.load(u, x => { if (s) x.encoding = T.sRGBEncoding; x.anisotropy = 4; ok(x); }, undefined, loi));
  async function tai(k) {
    if (nap[k]) return nap[k]; const [d, m, c] = await Promise.all([fetch('mon/' + k + '.json').then(r => { if (!r.ok) throw Error(k); return r.json(); }), anh('mon/' + k + '-mau.webp', 1), anh('mon/' + k + '-chat.webp')]);
    const vl = new T.MeshStandardMaterial({ map: m, roughnessMap: c, metalnessMap: c, roughness: 1, metalness: 1, envMap: env }), goc = new T.Group(), P = {}, gan = {};
    for (const [t, q] of Object.entries(d.manh)) { const g = new T.BufferGeometry(), p = new Float32Array(q.p.length), n = new Float32Array(q.n.length); for (let i = 0; i < p.length; i += 3) { p[i] = q.p[i] / 2e4; p[i + 1] = q.p[i + 2] / 2e4; p[i + 2] = -q.p[i + 1] / 2e4; n[i] = q.n[i] / 100; n[i + 1] = q.n[i + 2] / 100; n[i + 2] = -q.n[i + 1] / 100; }
      g.setAttribute('position', new T.BufferAttribute(p, 3)); g.setAttribute('normal', new T.BufferAttribute(n, 3)); g.setAttribute('uv', new T.BufferAttribute(Float32Array.from(q.u, x => x / 8192), 2)); g.setIndex(q.i); const o = new T.Mesh(g, vl); o.castShadow = o.receiveShadow = true; o.position.copy(doi(d.khop[t].goc)); o.nha = o.position.clone(); goc.add(o); P[t] = o; }
    for (const [t, p] of Object.entries(d.gan)) gan[t] = doi(p); return nap[k] = { goc, P, gan, co: d.co };
  }
  const cam = () => nv.J.camP;
  function chon(ma, m, giu) {
    const M = MON[ma], can = M.loai === 'can'; for (const x of Object.values(nap)) x.goc.parent && x.goc.parent.remove(x.goc); for (const o of [chotT, roi]) o && o.parent && o.parent.remove(o); chotT = roi = null;
    S = { ma, M, m, can, giu }; const cp = cam(); m.goc.scale.set(1, 1, 1); m.goc.visible = true; for (const p of Object.values(m.P)) { p.visible = true; p.position.copy(p.nha); p.rotation.set(0, 0, 0); }
    if (can) { S.k = kichVung(M.nhat, LAN_VUNG); S.dai = S.k.dai; cp.position.set(0, -.2, 0); m.goc.position.set(0, 0, 0); m.goc.quaternion.setFromRotationMatrix(new T.Matrix4().makeBasis(V(0, 1, 0), V(0, 0, 1), V(1, 0, 0))); cp.add(m.goc);
      const t = S.k.dau + NHAT.trung * M.nhat; dang(t); const [a, b] = luoi(); S.trung = a.clone().lerp(b, .35); coc.position.set(S.trung.x - .1, 0, S.trung.z - .62); return S; }
    const k = S.k = kichNem(M.cham, giu ? 1.5 : 0); cp.position.set(0, -.295 - m.co[1] * .42, 0); m.goc.position.set(0, 0, 0); m.goc.rotation.set(0, Math.PI, 0); cp.add(m.goc);
    dang(k.tha); const w = m.goc.matrixWorld; S.p0 = V(); S.q0 = new T.Quaternion(); w.decompose(S.p0, S.q0, V()); S.vo = M.loai === 'lua'; S.bk = m.co[1] / 2; const roiY = S.bk;
    S.bay = .98; S.v = V((ROI.x - S.p0.x) / S.bay, (roiY - S.p0.y + G * S.bay * S.bay / 2) / S.bay, (ROI.z - S.p0.z) / S.bay);
    S.nay = S.vo ? [] : [[.40, 2.3], [.20, .8]]; S.nghi = S.bay + S.nay.reduce((a, x) => a + x[0], 0); S.tam = V(ROI.x, 0, ROI.z - (S.vo ? 0 : 3.3)); S.goc = Math.PI * 2 * (S.vo ? 2 : 3) + Math.PI / 2;
    S.no = k.tha + (S.vo ? S.bay : M.no || S.nghi + .35); S.dai = S.no + ({ no: 4.6, choang: Math.max(3, (M.dai || 0) + .9) }[M.loai] || M.dai + (S.vo ? 2 : .6));
    if (m.P.Chot) { chotT = m.P.Chot.clone(); chotT.position.set(0, -.42, -.1); chotT.rotation.set(.4, 0, 0); nv.J.coT.add(chotT); roi = m.P.MoVit.clone(); C.add(roi); m.P.MoVit.updateWorldMatrix(true, false); S.mv = [V(), new T.Quaternion()]; m.P.MoVit.matrixWorld.decompose(S.mv[0], S.mv[1], V()); }
    return S;
  }
  const dang = t => { May.dang(nv, Q, S.k.K, t); nv.goc.updateMatrixWorld(true); }, luoi = () => ['DauLuoi', 'ChanLuoi'].map(k => S.m.goc.localToWorld(S.m.gan[k].clone()));
  function duong(s) { // vị trí và hướng của món s giây sau khi rời tay
    const v = S.v; if (s <= S.bay) return [V(S.p0.x + v.x * s, S.p0.y + v.y * s - G * s * s / 2, S.p0.z + v.z * s), s / S.nghi]; let t = s - S.bay, z = ROI.z; for (const [d, x] of S.nay) { if (t < d) { return [V(ROI.x, S.bk + G * t * (d - t) / 2, z - x * t / d), s / S.nghi]; } t -= d; z -= x; } const l = .2 * giam(t, 5); return [V(ROI.x + l, S.bk, S.tam.z), 1]; }
  const quay = (s, x) => { const q = qa(X, -S.goc * (x < 1 ? 1 - (1 - x) ** 1.35 : 1)); return S.q0.clone().slerp(q, kep(s / .16)); };
  function nguoi(t, s) { // người trúng: đứng gần chỗ rơi, phản ứng theo loại
    const M = S.M, g = bia.goc, vo = S.vo, x = vo ? M.R + 1.4 : 5, z = vo ? 1.5 : -3.2; g.visible = !S.can; if (S.can) return; g.rotation.set(0, Math.PI, 0); g.position.set(S.tam.x + x, 0, S.tam.z + z);
    const K = { P: [[0, 'nghiP']], T: [[0, 'nghiT']], than: [[0, DUNG_YEN]], dau: [[0, DUNG_YEN]], hong: [[0, DUNG_YEN]], chan: [[0, CHAN0]] }, d = (k, ...a) => K[k].push(...a);
    if (M.loai === 'no') { d('P', [.02, 'nghiP'], [.2, 'nm_sau', 'r'], [.8, 'nm_sau'], [1.1, 'nghiP']); d('T', [.02, 'nghiT'], [.2, 'nm_nhamT', 'r'], [.8, 'nghiT']); d('dau', [.12, [-20, 0, 0]], [.4, [14, 0, 0]], [.6, DUNG_YEN]); d('chan', [.2, [30, 40, 14, 30, 0]], [.6, [8, 12, 0, 4, 0]]); const u = V(x, 0, z).normalize(), e = s > 0 ? Math.min(1, s / .42) : 0; g.rotation.set(0, Math.atan2(-u.x, -u.z) + Math.PI, 0); const da = Math.atan2(u.x, u.z); g.rotation.set(0, s > 0 ? da : Math.PI, 0); if (s > 0) { g.rotation.order = 'YXZ'; g.rotation.x = 88 * D * e ** 1.6; g.position.addScaledVector(u, 2.6 * (1 - (1 - e) ** 2)); g.position.y = 3.2 * e * (1 - e) + .52 * e; } }
    if (M.loai === 'khoi') { d('P', [.6, 'nghiP'], [1.1, 'cc_thu']); d('T', [.6, 'nghiT'], [1.1, 'cc_T']); d('dau', [.6, DUNG_YEN], [1.2, [0, 45, 0]], [1.9, [0, 45, 0]], [2.7, [0, -45, 0]], [3.4, [0, -45, 0]], [4.2, [0, 30, 0]], [5.2, [0, -30, 0]], [6, DUNG_YEN]); d('than', [.6, DUNG_YEN], [1.3, [-8, 16, 0]], [2.8, [-8, -18, 0]], [4.3, [-8, 12, 0]], [6, [-4, 0, 0]]); d('chan', [.6, CHAN0], [1.2, [-8, 18, 14, 18, .1]]); }
    if (M.loai === 'choang') { const k = M.dai; d('P', [.05, 'nghiP'], [.24, 'che_P', 's'], [k - .4, 'che_P'], [k + .2, 'nghiP']); d('T', [.05, 'nghiT'], [.28, 'che_T', 's'], [k - .4, 'che_T'], [k + .2, 'nghiT']); d('than', [.05, DUNG_YEN], [.25, [14, 8, 4], 's'], [.7, [-20, -8, -5]], [1.3, [-24, 8, 5]], [Math.max(1.4, k - .5), [-18, -6, -4]], [k + .2, DUNG_YEN]); d('dau', [.2, [-14, 0, 0]], [k - .4, [-18, 0, 0]], [k + .2, DUNG_YEN]); d('chan', [.05, CHAN0], [.3, [-16, 10, 10, 6, .06], 's'], [.8, [6, 22, 14, 30, .16]], [k - .4, [2, 22, 12, 26, .13]], [k + .2, CHAN0]); }
    if (vo) { d('P', [.05, 'nghiP'], [.3, 'che_P', 's'], [1.4, 'che_P'], [2, 'nghiP']); d('T', [.05, 'nghiT'], [.3, 'nm_giatT', 's'], [1.4, 'nm_giatT'], [2, 'nghiT']); d('than', [.05, DUNG_YEN], [.3, [12, 12, 0], 's'], [1.4, [7, 8, 0]], [2, DUNG_YEN]); d('chan', [.05, CHAN0], [.25, [-24, 14, 16, 12, .1]], [.5, [10, 14, -18, 14, .08]], [.8, [-14, 12, 8, 8, .05]], [1.3, CHAN0]); g.position.x += 2.6 * mem(.08, .9, s); g.rotation.y = Math.PI + (s > 0 ? -1.1 * mem(0, .3, s) : 0) * -1; }
    May.dang(bia, Q, K, Math.max(0, s) + (s <= 0 ? 0 : 0)); if (s <= 0) bia.J.hong.position.y = 2.2 + .006 * Math.sin(t * 2.2);
  }
  function tinh(t, tuy) {
    const { M, m, k } = S, P = m.P; Hat.lam(); coc.visible = vet.visible = S.can; dang(t); bat.visible = !S.can && !!M.cham && t > k.lay && t < k.san; nguoi(t, t - (S.no || 0));
    if (S.can) {
      m.goc.visible = t > k.lay && t < S.dai - .3; const n = M.nhat, i = Math.floor((t - k.dau) / n), f = (t - k.dau) / n - i, trong = i >= 0 && i < LAN_VUNG; coc.rotation.set(0, 0, 0); vet.visible = false;
      for (let j = 0; j < LAN_VUNG; j++) { const s = t - k.dau - (j + NHAT.trung) * n; Hat.dam(S.trung.clone().add(V(0, -.12 * j, .1)), s, V(-.7, 0, 0), j * 13); if (s > 0 && s < .5) { const a = Math.exp(-s * 9) * Math.cos(s * 42) * 3.2 * D; coc.rotation.set(-a, 0, a * .8); } }
      if (trong && f > NHAT.gio + .02 && f < NHAT.het + .16) { // vệt chém: dải mờ theo mũi và chân lưỡi
        vet.visible = true; const A = vet.geometry.attributes, c = 16, t1 = Math.min(t, k.dau + (i + NHAT.het) * n), t0 = Math.max(t - .15, k.dau + (i + NHAT.gio) * n), mo = 1 - mem(NHAT.het, NHAT.het + .16, f); for (let j = 0; j < c; j++) { const x = j / (c - 1); dang(t0 + (t1 - t0) * x); const [a, b] = luoi(); a.toArray(A.position.array, j * 6); a.lerp(b, .75).toArray(A.position.array, j * 6 + 3); for (const [e, al] of [[0, .85], [1, .1]]) { A.color.setXYZW(j * 2 + e, 1, .98, .92, al * x ** 1.1 * mo); } } A.position.needsUpdate = A.color.needsUpdate = true; dang(t);
      } Hat.dat(); return;
    }
    const s = t - k.tha, s2 = t - S.no, no_ = s2 >= 0, lay = t > k.lay; m.goc.visible = lay && !(no_ && !['khoi'].includes(M.loai) && S.ma !== 'nm8');
    const cp = cam(); if (s < 0) { if (m.goc.parent !== cp) cp.add(m.goc); m.goc.position.set(0, 0, 0); m.goc.rotation.set(0, Math.PI, 0); } else { if (m.goc.parent !== C) C.add(m.goc); const [p, x] = duong(s); m.goc.position.copy(p); m.goc.quaternion.copy(quay(s, x)); }
    if (P.Chot) { const y = kep((t - k.chot) / .05); P.Chot.position.copy(P.Chot.nha); P.Chot.position.z += .3 * y; P.Chot.visible = y < 1; chotT.visible = y >= 1 && t < k.tha + .12; P.MoVit.visible = s < .03; roi.visible = s >= .03 && s < 1.6; if (roi.visible) { const [p, q] = S.mv, u = s - .03, tr = 1, y1 = p.y + 5 * u - G * u * u / 2, t1 = (5 + Math.sqrt(25 + 2 * G * (p.y - .06))) / G, z = Math.min(u, t1); roi.position.set(p.x + 3.4 * z, Math.max(.06, y1), p.z - 5.5 * z); roi.quaternion.copy(qa(V(.4, .2, 1).normalize(), -z * 16)).multiply(q); if (u > t1) roi.quaternion.setFromEuler(new T.Euler(0, 1, Math.PI / 2)); } }
    C.updateMatrixWorld(true);
    if (M.cham && m.gan.Lua && t > k.chay - .16 && t < k.san) { const p = nv.J.coT.localToWorld(V(0, -.72, -.14)); Hat.ngon(p, t, .3, .5 * mem(k.chay - .16, k.chay - .06, t) * (1 - mem(k.san - .12, k.san, t))); }
    if (M.cham && t > k.chay && !no_) { const p = m.goc.localToWorld(m.gan.Lua.clone()); if (S.ma === 'nm7') { Hat.ngon(p, t, .62, 1.0); if (s > 0) for (let i = 1; i < 7; i++) if (s - i * .035 > 0) { const [q] = duong(s - i * .035); h(q.add(V(0, .3, 0)), .75 - i * .08, O.cau + i % 4, [1, .8, .6], .7 - i * .1, { cong: .3 }); } } else { Hat.dayChay(p, t, .85); for (let i = 0; i < 5; i++) { const v = (t * 1.6 + i / 5) % 1, tr = t - v * .6; if (tr > k.chay) { const q = tr > k.tha ? duong(tr - k.tha)[0].add(V(0, .5, 0)) : p.clone(); Hat.khoiNho(q.add(V(.1 * i % .3, v * 1.1, 0)), .25 + .5 * v, [.9, .9, .88], .5 * (1 - v), i); } } } }
    if (S.giu && t > k.san - .1 && t < k.tha) { const a = mem(k.san - .1, k.san + .15, t) * (1 - mem(k.nham, k.tha, t)); for (let i = 1; i < 30; i++) { const [p] = duong(S.bay * (i / 30 + ((t * .8) % 1) / 30)); h(p, .42 + .010 * i * 1.4, O.quang, [1, 1, 1], .95 * a, { cong: .2 }); h(p.clone(), .34 + .012 * i, O.quang, [1, 1, 1], .95 * a); } Hat.nen('vong', ROI.x, ROI.z, 1.7 + .12 * Math.sin(t * 5), '#ffffff', .95 * a, .12); }
    if (tuy.tam) Hat.nen('vong', S.tam.x, S.tam.z, M.R, '#ffe27a', .9, .14);
    const c = V(S.tam.x, .1, S.tam.z); if (M.loai === 'no') Hat.no(c, s2, { m: M.cham ? .78 : 1, R: M.R }); if (M.loai === 'khoi') Hat.khoi(c, s2, { R: M.R, dai: M.dai, mong: !!M.cham, ...(M.cham ? { m1: [.80, .74, .64], m2: [.60, .54, .46] } : {}) }); if (M.loai === 'choang') Hat.choang(c, s2, { R: M.R, giay: !!M.cham }); if (vo_(M)) Hat.lua(c, s2, { R: M.R, dai: M.dai, nong: !M.cham });
    if (s > S.bay && s < S.bay + .45 && !S.vo) for (let i = 0; i < 5; i++) Hat.khoiNho(V(ROI.x + (i - 2) * .35 * giam(s - S.bay, 6), .25, ROI.z), .3 + .8 * giam(s - S.bay, 6), [.82, .76, .65], .6 * (1 - (s - S.bay) / .45), i); Hat.dat();
  }
  const vo_ = M => M.loai === 'lua';
  return { dung, tai, chon, tinh, get S() { return S; }, get R() { return R; }, get C() { return C; }, nv: () => nv, bia: () => bia };
})();
