// Hiệu ứng: mọi hạt tính thẳng từ thời gian (tua tới lui được). Chỉ dùng thứ Roblox làm được: ảnh hạt nhân màu, ảnh nhiều khung, tấm phẳng trên đất, mảnh vụn, đèn điểm.
const Hat = (() => {
  const T = THREE, V = May.V, kep = (x, a = 0, b = 1) => Math.max(a, Math.min(b, x)), mem = (a, b, x) => { x = kep((x - a) / (b - a)); return x * x * (3 - 2 * x); }, tron = (a, b, x) => a + (b - a) * x;
  const ng = (i, k = 0) => { const s = Math.sin(i * 127.1 + k * 311.7 + 74.7) * 43758.5453; return s - Math.floor(s); }, giam = (s, k) => 1 - Math.exp(-s * k);
  const M = 700, O = { khoi: 0, cau: 4, lua: 8, quang: 24, vet: 25, chop: 26 };
  let H = [], D = {}, luoi, manhV, nenM = {}, den;
  // một hạt: vị trí, cỡ, xoay, ô hình, màu, độ đậm, độ sáng cộng, trục (0 = luôn quay về máy)
  const h = (p, w, o, c, a, { cao = w, xoay = 0, cong = 0, truc = null, neo = 0, lat = 0 } = {}) => { if (a > .004 && H.length < M) H.push({ p, w, cao, o, c, a, xoay, cong, truc, neo, lat }); };
  const manh = (p, q, s, c) => D.manh.push([p, q, s, c]), nen = (loai, x, z, r, c, a, y = .04) => D.nen.push([loai, x, z, r, c, a, y]);
  function dau(C) {
    const g = new T.InstancedBufferGeometry(); g.setAttribute('position', new T.BufferAttribute(new Float32Array([-.5, -.5, 0, .5, -.5, 0, .5, .5, 0, -.5, .5, 0]), 3)); g.setIndex([0, 1, 2, 0, 2, 3]);
    for (const [n, k] of [['aP', 3], ['aS', 4], ['aC', 4], ['aT', 4], ['aN', 2]]) { const b = new T.InstancedBufferAttribute(new Float32Array(M * k), k); b.setUsage(T.DynamicDrawUsage); g.setAttribute(n, b); }
    const tex = new T.TextureLoader().load('hat.webp', () => { luoi.xong = true; }); tex.generateMipmaps = true; tex.anisotropy = 2;
    luoi = new T.Mesh(g, new T.ShaderMaterial({ uniforms: { m: { value: tex } }, transparent: true, depthWrite: false, blending: T.CustomBlending, blendSrc: T.OneFactor, blendDst: T.OneMinusSrcAlphaFactor,
      vertexShader: `attribute vec3 aP;attribute vec4 aS,aC,aT;attribute vec2 aN;varying vec2 u;varying vec4 c;varying float cg,yy;
      void main(){float s=sin(aS.z),k=cos(aS.z);vec2 q=vec2(position.x,position.y+aN.x)*aS.xy;vec3 w;vec3 R=vec3(viewMatrix[0][0],viewMatrix[1][0],viewMatrix[2][0]),U=vec3(viewMatrix[0][1],viewMatrix[1][1],viewMatrix[2][1]);
      if(dot(aT.xyz,aT.xyz)>.01){vec3 t=normalize(aT.xyz),r=normalize(cross(t,cameraPosition-aP));w=aP+r*q.x+t*q.y;}else{q=vec2(q.x*k-q.y*s,q.x*s+q.y*k);w=aP+R*q.x+U*q.y;}
      vec2 o=vec2(mod(aS.w,8.),floor(aS.w/8.+.001)),e=position.xy+.5;e.x=mix(e.x,1.-e.x,aN.y);e=e*.984+.008;u=vec2((o.x+e.x)/8.,1.-(o.y+1.-e.y)/4.);c=aC;cg=aT.w;yy=w.y;gl_Position=projectionMatrix*viewMatrix*vec4(w,1.);}`,
      fragmentShader: `uniform sampler2D m;varying vec2 u;varying vec4 c;varying float cg,yy;void main(){vec4 t=texture2D(m,u);float a=t.a*c.a*smoothstep(-.05,.55,yy);gl_FragColor=vec4(t.rgb*c.rgb*a,a*(1.-cg));}` }));
    luoi.frustumCulled = false; luoi.renderOrder = 10; C.add(luoi);
    manhV = new T.InstancedMesh(new T.IcosahedronGeometry(.5, 0), new T.MeshStandardMaterial({ roughness: .9, flatShading: true }), 90); manhV.castShadow = true; manhV.frustumCulled = false; manhV.setColorAt(0, new T.Color(1, 1, 1)); C.add(manhV);
    const L = new T.TextureLoader(); for (const [k, f] of [['vet', 'vet.webp'], ['vong', 'vong.webp'], ['quang', 0]]) { let t = f && L.load(f); if (!f) { const c = document.createElement('canvas'); c.width = c.height = 128; const x = c.getContext('2d'), gr = x.createRadialGradient(64, 64, 0, 64, 64, 64); gr.addColorStop(0, 'rgba(255,255,255,1)'); gr.addColorStop(.6, 'rgba(255,255,255,.55)'); gr.addColorStop(1, 'rgba(255,255,255,0)'); x.fillStyle = gr; x.fillRect(0, 0, 128, 128); t = new T.CanvasTexture(c); }
      nenM[k] = [0, 1, 2].map(i => { const m = new T.Mesh(new T.PlaneGeometry(2, 2), new T.MeshBasicMaterial({ map: t, transparent: true, depthWrite: false, polygonOffset: true, polygonOffsetFactor: -2 - i })); m.rotation.x = -Math.PI / 2; m.renderOrder = 2 + i; m.visible = false; C.add(m); return m; }); }
    den = new T.PointLight(0xffb060, 0, 60, 1.6); C.add(den);
  }
  const lam = () => { H = []; D = { manh: [], nen: [], den: null }; };
  const mt = new T.Matrix4(), qt = new T.Quaternion(), e3 = V(), mc = new T.Color();
  function dat() { // mảnh vụn, tấm đất, đèn: chung cho mọi máy quay
    D.manh.slice(0, 90).forEach(([p, q, s, c], i) => { mt.compose(p, q, s); manhV.setMatrixAt(i, mt); manhV.setColorAt(i, mc.set(c).convertSRGBToLinear()); }); manhV.count = Math.min(90, D.manh.length); manhV.instanceMatrix.needsUpdate = true; manhV.instanceColor.needsUpdate = true;
    for (const [k, L] of Object.entries(nenM)) { const ds = D.nen.filter(x => x[0] === k); L.forEach((m, i) => { const d = ds[i]; m.visible = !!d && d[5] > .004; if (m.visible) { m.position.set(d[1], d[6] + i * .006, d[2]); m.scale.set(d[3], d[3], 1); m.material.color.set(d[4]).convertSRGBToLinear(); m.material.opacity = d[5]; } }); }
    den.intensity = D.den ? D.den[1] : 0; if (D.den) { den.position.copy(D.den[0]); den.color.set(D.den[2]); }
  }
  function xep(cam) { // xếp hạt từ xa tới gần cho từng máy quay
    const g = luoi.geometry, A = g.attributes, n = H.length, f = cam.getWorldDirection(e3).clone(), c0 = cam.position; for (const x of H) x.z = (x.p.x - c0.x) * f.x + (x.p.y - c0.y) * f.y + (x.p.z - c0.z) * f.z; H.sort((a, b) => b.z - a.z);
    H.forEach((x, i) => { A.aP.setXYZ(i, x.p.x, x.p.y, x.p.z); A.aS.setXYZW(i, x.w, x.cao, x.xoay, x.o); A.aC.setXYZW(i, x.c[0], x.c[1], x.c[2], x.a); const t = x.truc; A.aT.setXYZW(i, t ? t.x : 0, t ? t.y : 0, t ? t.z : 0, x.cong); A.aN.setXY(i, x.neo, x.lat); });
    for (const k of ['aP', 'aS', 'aC', 'aT', 'aN']) { A[k].updateRange = { offset: 0, count: n * A[k].itemSize }; A[k].needsUpdate = true; } g.instanceCount = n; luoi.visible = n > 0;
  }
  const mauHat = (a, b, x) => a.map((v, i) => tron(v, b[i], x)), vang = (c, s, v0, g, san = .12) => { // mảnh bay theo đường ném, nảy một lần
    const t1 = (v0.y + Math.sqrt(v0.y * v0.y + 2 * g * Math.max(0, c.y - san))) / g, s1 = Math.min(s, t1), vy = .28 * (g * t1 - v0.y), t2 = 2 * vy / g, s2 = kep(s - t1, 0, t2); return V(c.x + v0.x * (s1 + .4 * s2), s < t1 ? c.y + v0.y * s - g * s * s / 2 : san + vy * s2 - g * s2 * s2 / 2, c.z + v0.z * (s1 + .4 * s2)); };

  // HU1 nổ. m: cỡ (1 quân dụng, 0,76 tự chế)
  function no(c, s, { m = 1, R = 16, tu = 0 } = {}) {
    if (s < 0) return; const tan = 4.6;
    nen('vet', c.x, c.z, 5.4 * m, '#ffffff', .92 * mem(.02, .12, s));
    if (s < .34) nen('vong', c.x, c.z, R * giam(s, 11), '#fff3d6', .75 * (1 - s / .34), .09);
    if (s < .10) h(V(c.x, c.y + 2.2 * m, c.z), 13 * m, O.chop, [1, 1, 1], 1, { xoay: tu, cong: .25 });
    if (s < .30) h(V(c.x, c.y + 2, c.z), 26 * m, O.quang, [1, .82, .5], .85 * (1 - s / .30) ** 1.5, { cong: 1 });
    D.den = [V(c.x, 5, c.z), 4 * Math.exp(-s * 8), '#ffb566'];
    for (let i = 0; i < 17; i++) { // cầu lửa nở ra rồi nguội thành khói
      const a = ng(i) * 6.283, k = i < 4 ? .25 : .55 + .45 * ng(i, 1), d = 4.7 * m * k * giam(s, 8.5), len = (.35 + 1.05 * ng(i, 2)) * 4.6 * m * giam(s, 7) * (i < 4 ? 1.35 : 1), p = V(c.x + Math.cos(a) * d, c.y + .7 + len + .75 * s, c.z + Math.sin(a) * d), doi = .30 + .26 * ng(i, 3), w = (2.4 + 4.2 * giam(s, 7) * (.75 + .5 * ng(i, 4))) * m;
      if (s < doi) h(p, w, O.cau + i % 4, mauHat([1.12, 1.1, 1.05], [.86, .62, .5], mem(.08, doi, s)), 1 - mem(doi - .1, doi, s), { xoay: ng(i, 5) * 6 + s * .8, cong: .15 });
      const s2 = s - doi + .16; if (s2 > 0) { const t = tan * (.55 + .45 * ng(i, 6)) - doi; const len2 = i % 3 ? 1.1 : .12; h(V(p.x + s2 * (i % 3 ? .5 : 1), p.y * (i % 3 ? 1 : 1 - .35 * mem(0, .8, s2)) + len2 * s2, p.z).add(V(.01, .01, .05)), w * (1 + .16 * s2), O.khoi + i % 4, mauHat([.40, .37, .35], [.70, .68, .66], mem(0, 1.3, s2)), .94 * mem(0, .14, s2) * (1 - mem(t * .45, t, s2)), { xoay: (ng(i, 5) - .5) * .7, lat: i % 2 }); }
    }
    for (let i = 0; i < 24; i++) { const a = i / 24 * 6.283 + ng(i, 8) * .2, d = (2 + 8.6 * (.85 + .3 * ng(i, 9)) * giam(s, 4.2)) * m, t = 1.1 + .5 * ng(i, 10); if (s < t) h(V(c.x + Math.cos(a) * d, .55 + .5 * s, c.z + Math.sin(a) * d), (1.2 + 2.6 * giam(s, 3)) * m, O.khoi + i % 4, [.80, .73, .62], .8 * mem(0, .05, s) * (1 - mem(t * .3, t, s)), { xoay: (ng(i, 11) - .5) * .8, lat: i % 2 }); }
    for (let i = 0; i < 13; i++) { const a = ng(i, 12) * 6.283, n = .35 + .5 * ng(i, 13), u = V(Math.cos(a) * n, 1, Math.sin(a) * n).normalize(), L = (5 + 5 * ng(i, 14)) * m, t = .34 + .16 * ng(i, 15); if (s < t) h(V(c.x, .2, c.z).addScaledVector(u, L * .75 * giam(s, 12)), 1.5 * m, O.vet, i % 3 ? [.42, .35, .28] : [1, .78, .36], 1 - mem(t * .45, t, s), { cao: L * (.35 + .65 * giam(s, 16)), truc: u }); }
    for (let i = 0; i < 22; i++) { const a = ng(i, 20) * 6.283, v = (7 + 12 * ng(i, 21)) * m, p = vang(V(c.x, .5, c.z), s, V(Math.cos(a) * v, (11 + 13 * ng(i, 22)) * m, Math.sin(a) * v), 46), k = (.22 + .34 * ng(i, 23)) * (1 - mem(3.4, 4.4, s)), q = qt.clone().setFromAxisAngle(V(ng(i, 24) - .5, ng(i, 25) - .5, .4).normalize(), Math.min(s, 1.1) * (6 + 9 * ng(i, 26))); if (k > .01) manh(p, q, V(k * 1.25, k * .8, k), m < 1 && i % 3 === 0 ? '#aab2b6' : i % 2 ? '#6d6253' : '#8d8371'); }
    for (let i = 0; i < 16; i++) { const a = ng(i, 30) * 6.283, v = 5 + 9 * ng(i, 31), t = .6 + .7 * ng(i, 32), p = vang(V(c.x, 1.4, c.z), s, V(Math.cos(a) * v, 9 + 9 * ng(i, 33), Math.sin(a) * v), 26); if (s < t) h(p, .5, O.quang, [1, .62, .2], 1 - s / t, { cong: .7 }); }
  }
  // HU2 khói. R: bán kính, dai: thời gian, mong: thưa dần từ giữa
  function khoi(c, s, { R = 14, dai = 15, mong = false, m1 = [.93, .95, .97], m2 = [.80, .83, .86] } = {}) {
    if (s < 0 || s > dai) return; const n = Math.round(R * 6.4), cao = R * .62;
    for (let i = 0; i < 16; i++) { const v = (s * 1.9 + i / 16) % 1, a = ng(i, 40) * 6.283, k = 1 - mem(dai * (mong ? .35 : .7), dai * (mong ? .6 : .85), s); if (s * 1.9 + i / 16 >= 1 || v < s * 1.9) h(V(c.x + Math.cos(a) * v * 1.4 + v * .4, c.y + .3 + v * 5.4, c.z + Math.sin(a) * v * 1.4), .5 + 3.4 * v, O.khoi + i % 4, m1, .9 * k * mem(0, .1, v) * (1 - mem(.6, 1, v)), { xoay: (ng(i, 41) - .5), lat: i % 2 }); }
    for (let i = 0; i < n; i++) {
      const f = (i + .5) / n, a = i * 2.39996, r = Math.sqrt(f), y = ng(i, 42) ** 1.25, d = r * (R - 3.2) * Math.sqrt(1 - .55 * y * y), tre = .10 + .75 * r * (.7 + .5 * ng(i, 43)), g = giam(Math.max(0, s - tre * .55), 4.2), w = Math.min(10, R * (.52 + .22 * ng(i, 44)));
      if (s < tre * .55) continue; const tat = mong ? mem(dai * (.42 + .30 * ng(i, 45)), dai * (.72 + .28 * ng(i, 45)), s) : mem(dai - 3.2 + 1.6 * ng(i, 45), dai - .8 + .8 * ng(i, 45), s), tr = s * .16;
      h(V(c.x + Math.cos(a + tr * .22) * d * (.25 + .75 * g) + Math.sin(s * .5 + i) * .35, .9 + (y * cao * (1 - .35 * r) + .9) * (.3 + .7 * g) + Math.sin(s * .7 + i * 1.7) * .22 + tat * 1.6, c.z + Math.sin(a + tr * .22) * d * (.25 + .75 * g)), w * (.32 + .68 * g) * (1 + .18 * tat), O.khoi + i % 4, mauHat(m2, m1, kep(y * 1.1 + .25 * ng(i, 46))), .97 * mem(0, .25, s - tre * .55) * (1 - tat), { xoay: (ng(i, 47) - .5) * .8 + Math.sin(s * .3 + i) * .06, lat: i % 2 });
    }
  }
  // HU3 choáng: một chớp rồi tắt, không lặp
  function choang(c, s, { R = 14, giay = false } = {}) {
    if (s < 0) return; const m = R / 14, tr = giay ? [1, .93, .78] : [.93, .97, 1];
    nen('vet', c.x, c.z, 2.2 * m, '#ffffff', .55 * mem(.02, .1, s));
    if (s < .42) nen('vong', c.x, c.z, R * giam(s, 9), '#ffffff', .95 * (1 - (s / .42) ** 2), .10); if (s > .07 && s < .55) nen('vong', c.x, c.z, R * .72 * giam(s - .07, 8), giay ? '#ffe2a0' : '#d8ecff', .6 * (1 - (s - .07) / .48), .09);
    h(V(c.x, 1.8, c.z), 9 * m, O.chop, [1.1, 1.15, giay ? 1.2 : 1.7], s < .08 ? 1 : 0, { cong: .4 }); if (s < .5) { h(V(c.x, 2, c.z), 23 * m, O.quang, tr, .9 * Math.exp(-s * 9), { cong: 1 }); h(V(c.x, 2, c.z), 10 * m, O.quang, [1, 1, 1], Math.exp(-s * 6), { cong: 1 }); }
    D.den = [V(c.x, 4, c.z), 5 * Math.exp(-s * 8), giay ? '#ffe6b0' : '#e4f0ff'];
    for (let i = 0; i < 26; i++) { const a = ng(i, 50) * 6.283, y = ng(i, 51), u = V(Math.cos(a), .15 + 1.1 * y, Math.sin(a)).normalize(), t = .22 + .24 * ng(i, 52), L = (3 + 3 * ng(i, 53)) * m; if (s < t) h(V(c.x, .7, c.z).addScaledVector(u, (2 + 7.5 * giam(s, 9)) * m), .42, O.vet, tr, 1 - (s / t) ** 2, { cao: L * (1 - s / t * .6), truc: u, cong: .5 }); }
    for (let i = 0; i < 11; i++) { const a = i / 11 * 6.283 + ng(i, 54), d = (.8 + 2.4 * giam(s, 6)) * m, t = 1.3 + .8 * ng(i, 55); if (s < t) h(V(c.x + Math.cos(a) * d + s * .4, .9 + 1.6 * ng(i, 56) + 1.5 * s, c.z + Math.sin(a) * d), (1.4 + 1.9 * giam(s, 4)) * m, O.khoi + i % 4, giay ? [.86, .82, .76] : [.95, .97, 1], .85 * mem(.03, .12, s) * (1 - mem(t * .3, t, s)), { xoay: ng(i, 57) - .5, lat: i % 2 }); }
    if (giay) for (let i = 0; i < 38; i++) { const a = ng(i, 60) * 6.283, v = 3 + 9 * ng(i, 61), t = 2.4 + 1.2 * ng(i, 62), x = giam(s, 2.6) * v * .62, y = Math.max(.06, .8 + (6 + 5 * ng(i, 63)) * giam(s, 3.4) - 2.9 * s * mem(0, .5, s)), k = 1 - mem(t, t + .6, s), xoay = y > .07 ? s * (5 + 6 * ng(i, 64)) : 1; if (k > .01) manh(V(c.x + Math.cos(a) * x, y, c.z + Math.sin(a) * x), qt.clone().setFromEuler(new T.Euler(y > .07 ? xoay : 0, xoay * .7, 0)), V(.34 * k, .035, .22 * k), ['#c8553d', '#f0e6d2', '#d98b4a'][i % 3]); }
  }
  // HU4 lửa. R: bán kính, dai: thời gian, nong: bản quân dụng, trắng nóng hơn
  function lua(c, s, { R = 6, dai = 6, nong = false } = {}) {
    if (s < 0) return; const n = Math.round(R * R * .62 + 12), tat = mem(dai - .3, dai + .5, s), con = 1 - tat, thap = 1 - .62 * mem(dai * .55, dai, s);
    nen('vet', c.x, c.z, R * 1.32, '#ffffff', .95 * mem(.05, .7, s)); if (con > 0) { nen('quang', c.x, c.z, R * 1.35 * giam(s, 6), nong ? '#ffb347' : '#ff8a2a', (.62 + .07 * Math.sin(s * 11) + .05 * Math.sin(s * 23)) * con * mem(0, .1, s)); D.den = [V(c.x, 3, c.z), (1.1 + .15 * Math.sin(s * 13) + .10 * Math.sin(s * 29) + 2 * Math.exp(-s * 7)) * con * thap, nong ? '#ffc070' : '#ff9a45']; }
    if (s < .12) h(V(c.x, 1.4, c.z), (nong ? 9 : 6), O.chop, [1, 1, 1], 1, { cong: .3 });
    for (let i = 0; i < (nong ? 14 : 10); i++) { const a = ng(i, 70) * 6.283, d = R * .5 * giam(s, 7) * (.3 + .8 * ng(i, 71)), t = .32 + .22 * ng(i, 72); if (s < t) h(V(c.x + Math.cos(a) * d, .8 + 3.2 * ng(i, 73) * giam(s, 7), c.z + Math.sin(a) * d), (1.6 + R * .42 * giam(s, 7)), O.cau + i % 4, nong ? [1.1, 1.1, 1.15] : [1, .95, .9], 1 - mem(t * .5, t, s), { xoay: ng(i, 74) * 6, cong: .15 }); }
    for (let i = 0; i < n; i++) { // ngọn lửa đứng trên đất, lan từ giữa ra mép
      const f = (i + .5) / n, r = Math.sqrt(f), a = i * 2.39996 + ng(i, 75) * .3, d = r * (R - .7), t0 = .05 + r * .5, k = mem(0, .28, s - t0) * (1 - mem(dai - 1.3 + 1.2 * ng(i, 76) * (1.1 - .6 * r), dai + .1 - .5 * r * ng(i, 77), s)); if (k <= 0) continue;
      const nho = .85 + .15 * Math.sin(s * (5 + 3 * ng(i, 78)) + i), w = (1.7 + 1.1 * ng(i, 79)) * (.7 + .3 * k), y = (nong ? 5.4 : 4.4) * (1 - .52 * r) * (.62 + .6 * ng(i, 80)) * thap * nho * k; h(V(c.x + Math.cos(a) * d, .02, c.z + Math.sin(a) * d), w, O.lua + Math.floor(s * 15 + ng(i, 81) * 16) % 16, nong ? [1.05, 1.08, 1.2] : [1, .96, .9], .96 * Math.min(1, k * 2), { cao: y, truc: V(0, 1, 0), neo: .5, lat: i % 2, cong: .12 });
    }
    for (let i = 0; i < (nong ? 34 : 20); i++) { const doi = 1 + ng(i, 82), v = (s / doi + ng(i, 83)) % 1, a = ng(i, 84) * 6.283 + Math.floor(s / doi + ng(i, 83)), d = R * .85 * Math.sqrt(ng(i, 85)), k = con * mem(.2, .5, s); h(V(c.x + Math.cos(a) * d + Math.sin(v * 7 + i) * .35, .5 + v * 6.5, c.z + Math.sin(a) * d), nong ? .42 : .34, O.quang, [1, .66, .22], k * (1 - v), { cong: .7 }); }
    for (let i = 0; i < 12; i++) { const doi = 2.6, v = (s / doi + i / 12) % 1, a = ng(i, 86) * 6.283, d = R * .55 * ng(i, 87); if (s / doi + i / 12 < 1 && v > s / doi + .001 && s < doi) { if (v - i / 12 < 0) continue; } h(V(c.x + Math.cos(a) * d + v * 1.6, 2.6 + v * 6.4, c.z + Math.sin(a) * d), 1.6 + 3 * v, O.khoi + i % 4, [.33, .31, .30], .42 * mem(.4, 1, s) * (1 - mem(dai + .2, dai + 1.8, s)) * mem(0, .2, v) * (1 - mem(.5, 1, v)), { xoay: ng(i, 88) - .5, lat: i % 2 }); }
    if (!nong) for (let i = 0; i < 16; i++) { const a = ng(i, 90) * 6.283, v = 3 + 6 * ng(i, 91), p = vang(V(c.x, .4, c.z), s, V(Math.cos(a) * v, 4 + 6 * ng(i, 92), Math.sin(a) * v), 36, .06), k = .16 + .16 * ng(i, 93); manh(p, qt.clone().setFromEuler(new T.Euler(s < .8 ? s * 9 : 1, i, 0)), V(k * 1.5, k * .35, k), i % 3 ? '#6f8a5c' : '#8aa674'); }
  }
  // dây cháy trên món: tia lửa nhỏ
  function dayChay(p, t, lon = 1) { h(p, .75 * lon, O.quang, [1, .75, .3], .9, { cong: .8 }); for (let i = 0; i < 6; i++) { const v = (t * 5.5 + i / 6) % 1, k = Math.floor(t * 5.5 + i / 6), u = V(ng(i + k * 7, 95) - .5, ng(i + k * 7, 96) * .8, ng(i + k * 7, 97) - .5).normalize(); h(p.clone().addScaledVector(u, .12 + .5 * v * lon), .1 * lon, O.vet, [1, .86, .5], 1 - v, { cao: .42 * lon * (1 - v * .5), truc: u, cong: .4 }); } }
  const ngon = (p, t, w, cao, a = 1) => h(p, w, O.lua + Math.floor(t * 16) % 16, [1, 1, 1], a, { cao, truc: V(0, 1, 0), neo: .42, cong: .1 });
  const khoiNho = (p, w, c, a, i = 0) => h(p, w, O.khoi + i % 4, c, a, { xoay: ng(i) - .5 });
  // dăm gỗ bật ra khi vũ khí trúng cọc tập
  function dam(p, s, huong, k0 = 0) { if (s < 0) return; if (s < .09) h(p, 1.7, O.chop, [1, 1, 1], 1, { cong: .3, xoay: k0 }); if (s < .4) for (let i = 0; i < 4; i++) khoiNho(p.clone().add(V((ng(i, 98 + k0) - .5) * 1.6 * giam(s, 6), .5 * s, .4 * giam(s, 6))), .4 + 1.1 * giam(s, 5), [.86, .76, .60], .7 * (1 - s / .4), i); if (s < 1.1) for (let i = 0; i < 9; i++) { const u = V(huong.x + (ng(i, 99 + k0) - .5) * 1.5, .6 + ng(i, 100 + k0), 1.1 * ng(i, 101 + k0)).multiplyScalar(5), k = (.10 + .10 * ng(i, 102)) * (1 - mem(.8, 1.1, s)); manh(vang(p, s, u, 34, .06), qt.clone().setFromEuler(new T.Euler(Math.min(s, .7) * 14, i, 0)), V(k * 2.4, k * .8, k), i % 2 ? '#c79a5e' : '#e0bb80'); } }
  return { h, O, dau, lam, dat, xep, no, khoi, choang, lua, dayChay, ngon, khoiNho, dam, nen, mem, kep, giam, ng, so: () => H.length, sanSang: () => luoi.xong };
})();
