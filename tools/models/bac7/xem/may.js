// Máy diễn động tác ngắm: đọc lưới món đồ và tay, đọc kịch bản trong dien.js, dựng hình theo thời gian.
// Trục giống Blender: +X phải, +Z lên, -Y về phía người xem. Đơn vị stud, góc theo độ.
const May = (() => {
  const T = THREE, RAD = Math.PI / 180;
  const EM = {
    d: x => x, v: x => x * x, r: x => 1 - (1 - x) * (1 - x), m: x => x * x * (3 - 2 * x),
    n: x => 1 + 2.7 * (x - 1) ** 3 + 1.7 * (x - 1) ** 2, k: x => (x < 1 ? 0 : 1),
    b: x => (x < 0.6 ? (x / 0.6) ** 2 : x < 0.85 ? 1 - 0.18 * Math.sin(((x - 0.6) / 0.25) * Math.PI) : 1 - 0.05 * Math.sin(((x - 0.85) / 0.15) * Math.PI)),
  };
  // Khung khóa: [t, giá trị..., kiểu?]; số hoặc mảng số
  const tron = (a, b, x) => (Array.isArray(a) ? a.map((v, i) => v + (b[i] - v) * x) : a + (b - a) * x);
  function doc(ds, t) {
    if (t <= ds[0][0]) return ds[0][1];
    for (let i = 1; i < ds.length; i++) if (t < ds[i][0]) { const a = ds[i - 1], b = ds[i]; return tron(a[1], b[1], EM[b[2] || 'm']((t - a[0]) / (b[0] - a[0]))); }
    return ds[ds.length - 1][1];
  }
  const eul = r => new T.Euler(r[0] * RAD, r[1] * RAD, r[2] * RAD, 'ZYX');
  const mtr = (p, r, s = 1) => new T.Matrix4().compose(new T.Vector3(...p), new T.Quaternion().setFromEuler(eul(r)), new T.Vector3(s, s, s));
  // Dáng ngón: [trỏ, giữa, áp út, út] mỗi ngón [đốt gốc, đốt ngoài], cuối là ngón cái [gốc, ngoài]
  const DANG = {
    mo: [[4, 6], [2, 6], [4, 8], [8, 10], [-6, 4]], do: [[14, 16], [12, 16], [14, 18], [18, 20], [-4, 12]],
    om: [[34, 40], [36, 42], [38, 44], [40, 46], [30, 26]], sat: [[58, 52], [60, 54], [62, 56], [64, 58], [42, 34]],
    nam: [[86, 92], [88, 94], [88, 94], [88, 94], [58, 56]], chi: [[2, 6], [78, 92], [84, 94], [86, 94], [50, 50]],
    kep: [[50, 42], [54, 48], [60, 60], [66, 66], [44, 26]], cai: [[80, 88], [84, 90], [86, 92], [86, 92], [-24, -6]],
    hai: [[8, 8], [10, 8], [80, 90], [84, 92], [48, 48]],
  };
  const bang = d => (typeof d === 'string' ? DANG[d] : d).flat();

  function sanKhau(cv, w, h, nhe) {
    const R = new T.WebGLRenderer({ canvas: cv, antialias: true, preserveDrawingBuffer: true });
    R.setPixelRatio(1); R.shadowMap.enabled = true; R.shadowMap.type = T.PCFSoftShadowMap;
    const C = new T.Scene(), cam = new T.PerspectiveCamera(30, 1, 0.05, 60);
    // ánh sáng môi trường: phòng chụp nhỏ, đèn hộp lớn bên trái, đèn lạnh bên phải
    const p = new T.Scene(), tb = (c, s, x, y, z, k) => { const m = new T.Mesh(new T.BoxGeometry(...s), new T.MeshBasicMaterial({ color: new T.Color(...c).multiplyScalar(k) })); m.position.set(x, y, z); p.add(m); };
    const vo = new T.Mesh(new T.SphereGeometry(20, 32, 16), new T.ShaderMaterial({ side: T.BackSide, vertexShader: 'varying vec3 v;void main(){v=normalize(position);gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}', fragmentShader: 'varying vec3 v;void main(){float h=v.y*.5+.5;vec3 c=mix(vec3(.10,.09,.13),vec3(.36,.42,.55),smoothstep(.25,.6,h));c=mix(c,vec3(.75,.82,.95),smoothstep(.6,1.,h));gl_FragColor=vec4(c,1.);\n#include <encodings_fragment>\n}' }));
    p.add(vo); tb([1, .9, .74], [.2, 9, 7], -11, 6, 3, 5); tb([1, .97, .9], [9, .2, 6], 0, 12, 0, 2.6); tb([.55, .75, 1], [.2, 7, 5], 12, 3, -2, 4); tb([1, .95, .9], [6, 2.4, .2], 2, 5, 12, 2.4);
    const G = new T.PMREMGenerator(R); C.environment = G.fromScene(p, 0.02).texture;
    const nen = new T.Mesh(new T.PlaneGeometry(2, 2), new T.ShaderMaterial({ depthTest: false, depthWrite: false, uniforms: { a: { value: new T.Color('#4d6488') }, b: { value: new T.Color('#10131f') }, k: { value: 1 } }, vertexShader: 'varying vec2 u;void main(){u=position.xy;gl_Position=vec4(position.xy,1.,1.);}', fragmentShader: 'varying vec2 u;uniform vec3 a,b;uniform float k;void main(){float d=length((u-vec2(0.,.12))*vec2(.95,1.1));gl_FragColor=vec4(mix(a*k,b,smoothstep(0.,1.25,d)),1.);}' }));
    nen.renderOrder = -10; nen.frustumCulled = false; C.add(nen);
    const tg = new T.Group(); tg.rotation.x = -Math.PI / 2; C.add(tg);
    const den = new T.DirectionalLight(0xfff0d8, 2.1); den.position.set(-3, 5, 4.2); den.castShadow = true; den.shadow.mapSize.setScalar(nhe ? 1024 : 2048); Object.assign(den.shadow.camera, { left: -2.4, right: 2.4, top: 2.4, bottom: -2.4, near: 1, far: 14 }); den.shadow.bias = -0.0006; den.shadow.normalBias = 0.012; den.shadow.radius = 3; C.add(den);
    const vien = new T.DirectionalLight(0x9cc4ff, 1.1); vien.position.set(4, 2.5, -4); C.add(vien);
    const phu = new T.PointLight(0xffffff, 0, 5, 2); tg.add(phu);
    const RT = R.capabilities.isWebGL2 ? new T.WebGLMultisampleRenderTarget(4, 4, { type: T.HalfFloatType, format: T.RGBAFormat }) : undefined;
    const K = new T.EffectComposer(R, RT); K.addPass(new T.RenderPass(C, cam));
    const loe = new T.UnrealBloomPass(new T.Vector2(256, 256), 0.42, 0.5, 1.15); if (nhe) { const g = loe.setSize.bind(loe); loe.setSize = (a, b) => g(Math.round(a / 2), Math.round(b / 2)); } K.addPass(loe);
    K.addPass(new T.ShaderPass({ uniforms: { tDiffuse: { value: null } }, vertexShader: 'varying vec2 u;void main(){u=uv;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}', fragmentShader: 'uniform sampler2D tDiffuse;varying vec2 u;vec3 f(vec3 x){float m=max(x.r,max(x.g,x.b));if(m<.6)return x;float n=.6+.4*(1.-exp(-(m-.6)*1.5));return mix(x*n/m,vec3(n),smoothstep(1.6,6.,m)*.8);}void main(){vec3 c=f(texture2D(tDiffuse,u).rgb);float g=dot(c,vec3(.3,.59,.11));c=mix(vec3(g),c,1.12);c=pow(max(c,0.),vec3(1./2.2));float d=length(u-.5);c*=1.-.28*smoothstep(.45,.85,d);gl_FragColor=vec4(c,1.);}' }));
    const co = (w, h, px = 1) => { R.setPixelRatio(px); R.setSize(w, h, false); K.setPixelRatio(px); K.setSize(w, h); cam.aspect = w / h; cam.updateProjectionMatrix(); };
    co(w, h); return { R, C, cam, tg, K, co, phu, nen, loe, den };
  }

  const L = new T.TextureLoader(), anh = (u, s) => new Promise((ok, loi) => L.load(u, x => { x.flipY = true; if (s) x.encoding = T.sRGBEncoding; x.anisotropy = 8; ok(x); }, undefined, loi));
  async function tai(ma, goc = window.GOC_MON || 'mon/') {
    const [d, m, c] = await Promise.all([fetch(goc + ma + '.json').then(r => { if (!r.ok) throw Error('thiếu ' + ma); return r.json(); }), anh(goc + ma + '-mau.webp', 1), anh(goc + ma + '-chat.webp')]);
    return { d, m, c };
  }
  const muc = new T.MeshBasicMaterial({ color: new T.Color('#1E2133').convertSRGBToLinear() });
  function lap({ d, m, c }, lat) {
    const goc = new T.Group(), k = {}, sang = {}, man = {}, luoi = {};
    const vl = new T.MeshStandardMaterial({ map: m, roughnessMap: c, metalnessMap: c, roughness: 1, metalness: 1, envMapIntensity: 0.95 });
    for (const [t, g] of Object.entries(d.khop)) { const e = new T.Group(), q = g.cha ? d.khop[g.cha].goc : [0, 0, 0]; e.position.set(g.goc[0] - q[0], g.goc[1] - q[1], g.goc[2] - q[2]); e.g0 = e.position.clone(); e.truc = g.truc && new T.Vector3(...g.truc); (g.cha ? k[g.cha] : goc).add(e); k[t] = e; }
    for (const [t, q] of Object.entries(d.manh)) {
      const G = new T.BufferGeometry(); G.setAttribute('position', new T.BufferAttribute(Float32Array.from(q.p, x => x / 2e4), 3));
      if (q.n) G.setAttribute('normal', new T.BufferAttribute(Float32Array.from(q.n, x => x / 100), 3));
      if (q.u) G.setAttribute('uv', new T.BufferAttribute(Float32Array.from(q.u, x => x / 8192), 2));
      G.setIndex(q.i); let v = vl; const mau = new T.Color('#' + (q.mau || 'ffffff').slice(0, 6)).convertSRGBToLinear();
      if (q.loai === 'vien') v = muc;
      else if (q.loai === 'sang') { v = new T.MeshBasicMaterial({ color: mau.clone().multiplyScalar(1.7) }); v.m0 = mau; sang[t] = v; }
      else if (q.loai === 'kinh') v = new T.MeshStandardMaterial({ color: mau, transparent: true, opacity: 0.13, roughness: 0.05, metalness: 0.0, envMapIntensity: 3, depthWrite: false, side: T.DoubleSide });
      else if (q.loai === 'man') { const cv = document.createElement('canvas'); cv.width = 512; cv.height = Math.round(512 / (q.ti || 1.5)); const x = new T.CanvasTexture(cv); x.encoding = T.sRGBEncoding; v = new T.MeshBasicMaterial({ map: x }); man[t.split('_Man_')[1]] = { cv, x, c: cv.getContext('2d') }; }
      const o = new T.Mesh(G, v); if (q.loai === 'than') o.castShadow = o.receiveShadow = true; if (q.loai === 'kinh') o.renderOrder = 5;
      k[t.split('_')[0]].add(o); luoi[t] = o;
    }
    if (lat) goc.lat = true; return { goc, k, sang, man, luoi, d };
  }
  // đặt khớp: {Phần:{g:[khóa góc], d:[khóa dịch], s:[khóa phóng]}}
  function datKhop(m, ds, t) {
    for (const [ten, r] of Object.entries(ds)) { const e = m.k[ten]; if (!e) { console.error('không có phần', ten); continue; }
      if (r.g) e.quaternion.setFromAxisAngle(e.truc || new T.Vector3(0, 0, 1), doc(r.g, t) * RAD);
      if (r.r) e.quaternion.setFromEuler(eul(doc(r.r, t)));
      if (r.d) { const q = doc(r.d, t); e.position.set(e.g0.x + q[0], e.g0.y + q[1], e.g0.z + q[2]); }
      if (r.s) { const q = doc(r.s, t); Array.isArray(q) ? e.scale.set(...q.map(x => Math.max(1e-3, x))) : e.scale.setScalar(Math.max(1e-3, q)); } }
  }
  const bo = m => { for (const o of Object.values(m.luoi)) { o.geometry.dispose(); const v = o.material; if (v === muc) continue; for (const x of ['map', 'roughnessMap']) v[x] && v[x].dispose(); v.dispose(); } };
  const S3 = () => new T.Vector3();
  function datTay(h, ds, t, vat, ben) {
    // mỗi khóa: [t, 'v' theo vật | 't' theo máy quay, vị trí, góc, dáng, kiểu]; khai cho tay phải, tay trái tự lật
    const mt = q => { let [, he, p, r] = q; if (ben < 0) { p = [-p[0], p[1], p[2]]; r = [r[0], -r[1], -r[2]]; } const m = mtr(p, r); return he === 'v' ? m.premultiply(vat) : m; };
    let i = ds.findIndex(q => t < q[0]); if (i < 0) i = ds.length; const a = ds[Math.max(0, i - 1)], b = ds[Math.min(ds.length - 1, i)], x = a === b ? 0 : EM[b[5] || 'm']((t - a[0]) / (b[0] - a[0]));
    const A = mt(a), B = mt(b), pa = S3(), pb = S3(), qa = new T.Quaternion(), qb = new T.Quaternion(), s = S3(); A.decompose(pa, qa, s); B.decompose(pb, qb, s);
    pa.lerp(pb, x); qa.slerp(qb, x); h.goc.position.copy(pa); h.goc.quaternion.copy(qa); h.goc.scale.set(ben < 0 ? -1 : 1, 1, 1);
    const f = tron(bang(a[4]), bang(b[4]), x), N = ['N1', 'N2', 'N3', 'N4', 'Cai'];
    N.forEach((n, j) => { const [u, w] = n === 'Cai' ? ['CaiA', 'CaiB'] : [n + 'a', n + 'b']; h.k[u].quaternion.setFromAxisAngle(h.k[u].truc, f[2 * j] * RAD); h.k[w].quaternion.setFromAxisAngle(h.k[w].truc, f[2 * j + 1] * RAD); });
    // cẳng tay hướng về khuỷu ở dưới khung hình
    h.goc.updateMatrix(); const kh = new T.Vector3(ben * 1.25, -2.1, -2.3).applyMatrix4(h.goc.matrix.clone().invert()), e = h.k.CangTay, dir = kh.sub(e.position).normalize();
    e.quaternion.setFromUnitVectors(new T.Vector3(0, -1, 0), dir);
  }
  return { sanKhau, tai, lap, bo, doc, datKhop, datTay, mtr, tron, EM, T };
})();

// ---- Hiệu ứng vẽ theo từng khung: hạt, tia, hào quang ----
const HieuUng = (() => {
  const T = THREE, ve = (f, n = 128) => { const c = document.createElement('canvas'); c.width = c.height = n; f(c.getContext('2d'), n); return new T.CanvasTexture(c); };
  const cham = ve((c, n) => { const g = c.createRadialGradient(n / 2, n / 2, 0, n / 2, n / 2, n / 2); g.addColorStop(0, '#fff'); g.addColorStop(.25, 'rgba(255,255,255,.7)'); g.addColorStop(1, 'rgba(255,255,255,0)'); c.fillStyle = g; c.fillRect(0, 0, n, n); });
  const sao = ve((c, n) => { c.translate(n / 2, n / 2); for (let i = 0; i < 2; i++) { const g = c.createRadialGradient(0, 0, 0, 0, 0, n / 2); g.addColorStop(0, '#fff'); g.addColorStop(1, 'rgba(255,255,255,0)'); c.fillStyle = g; c.beginPath(); c.moveTo(0, -n / 2); c.quadraticCurveTo(3, -3, n / 2, 0); c.quadraticCurveTo(3, 3, 0, n / 2); c.quadraticCurveTo(-3, 3, -n / 2, 0); c.quadraticCurveTo(-3, -3, 0, -n / 2); c.fill(); } });
  const khoi = ve((c, n) => { for (let i = 0; i < 14; i++) { const a = i * 2.4, r = n * .2 * Math.sqrt(i / 14), x = n / 2 + r * Math.cos(a), y = n / 2 + r * Math.sin(a), g = c.createRadialGradient(x, y, 0, x, y, n * .27); g.addColorStop(0, 'rgba(255,255,255,.22)'); g.addColorStop(1, 'rgba(255,255,255,0)'); c.fillStyle = g; c.fillRect(0, 0, n, n); } });
  const vong = ve((c, n) => { const g = c.createRadialGradient(n / 2, n / 2, n * .36, n / 2, n / 2, n * .5); g.addColorStop(0, 'rgba(255,255,255,0)'); g.addColorStop(.6, '#fff'); g.addColorStop(1, 'rgba(255,255,255,0)'); c.fillStyle = g; c.fillRect(0, 0, n, n); });
  const dan = ve((c, n) => { const g = c.createLinearGradient(0, n, 0, 0); g.addColorStop(0, '#fff'); g.addColorStop(.35, '#777'); g.addColorStop(1, '#000'); c.fillStyle = g; c.fillRect(0, 0, n, n); });
  const A = { cham, sao, khoi, vong };
  function tao(cha) {
    const ho = [], tia = []; let i = 0, j = 0;
    const mau = (c, k) => new T.Color(c).convertSRGBToLinear().multiplyScalar(k);
    return {
      dau() { i = j = 0; }, cuoi() { for (let q = i; q < ho.length; q++) ho[q].visible = false; for (let q = j; q < tia.length; q++) tia[q].visible = false; },
      hat(p, co, c, mo = 1, kieu = 'cham', k = 1.4, quay = 0) { if (mo <= .004 || co <= 0) return; let s = ho[i]; if (!s) { s = new T.Sprite(new T.SpriteMaterial({ depthWrite: false, transparent: true })); s.renderOrder = 20; cha.add(s); ho.push(s); } i++; s.visible = true; s.material.map = A[kieu]; s.material.blending = kieu === 'khoi' ? T.NormalBlending : T.AdditiveBlending; s.material.color.copy(mau(c, k)); s.material.opacity = mo; s.material.rotation = quay; s.material.needsUpdate = s._k !== kieu; s._k = kieu; s.position.set(...p); s.scale.set(co, co, 1); },
      tia(a, b, r, c, mo = 1, k = 2.2, mem = 0) { if (mo <= .004) return; let s = tia[j]; if (!s) { s = new T.Mesh(new T.CylinderGeometry(1, 1, 1, 10, 1, true), new T.MeshBasicMaterial({ transparent: true, depthWrite: false, blending: T.AdditiveBlending })); s.renderOrder = 19; cha.add(s); tia.push(s); } j++; s.visible = true; const u = new T.Vector3(...a), v = new T.Vector3(...b), d = v.clone().sub(u); s.position.copy(u).addScaledVector(d, .5); s.scale.set(r, d.length(), r); s.quaternion.setFromUnitVectors(new T.Vector3(0, 1, 0), d.normalize()); s.material.color.copy(mau(c, k)); s.material.opacity = mo; if (s._m !== mem) { s._m = mem; s.material.map = mem ? dan : null; s.material.needsUpdate = true; } },
    };
  }
  return { tao };
})();
