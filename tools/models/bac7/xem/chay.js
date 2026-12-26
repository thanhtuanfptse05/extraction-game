// Ghép máy diễn, món đồ, tay và kịch bản. chay(cv) trả về {mo, ve, xoay...}
async function taoSan(cv, w, h, nhe) {
  const S = May.sanKhau(cv, w, h, nhe), T = THREE, tay = await May.tai('tay'), phai = May.lap(tay), trai = May.lap(tay, 1), vat = new T.Group(), kho = {}, hu = HieuUng.tao(S.tg);
  S.tg.add(vat, phai.goc, trai.goc); let m = null, D = null; const rieng = [];
  const V = p => new T.Vector3(...p), A = {
    hat: hu.hat, tia: hu.tia, diem: p => { const v = V(p).applyMatrix4(vat.matrix); return [v.x, v.y, v.z]; },
    diemPhan: (ten, p) => { const v = V(p); let e = m.k[ten]; while (e && e !== vat) { e.updateMatrix(); v.applyMatrix4(e.matrix); e = e.parent; } v.applyMatrix4(vat.matrix); return [v.x, v.y, v.z]; },
    sang(ten, k, c) { const v = m.sang[ten]; if (!v) return console.error('không có phần sáng', ten); (c ? v.color.set(c).convertSRGBToLinear() : v.color.copy(v.m0)).multiplyScalar(1.7 * k + .06); },
    sangPhan(dau, k, c) { let n = 0; for (const x in m.sang) if (x.startsWith(dau + '_Sang')) { n++; A.sang(x, k, c); } n || console.error('không có phần sáng', dau); },
    vatRieng(ten, tao) { const q = (m.rieng = m.rieng || {}); if (!q[ten]) { q[ten] = tao(THREE); q[ten].cua = m; S.tg.add(q[ten]); rieng.push(q[ten]); } return q[ten]; },
    den(p, c, k) { S.phu.color.set(c); S.phu.intensity = k; S.phu.position.copy(V(p).applyMatrix4(vat.matrix)); }, nen(k) { S.nen.material.uniforms.k.value = k; },
    man(ten, f) { const q = m.man[ten]; if (!q) return console.error('không có màn', ten); f(q.c, q.cv.width, q.cv.height); q.x.needsUpdate = true; },
    hien(ten, x) { m.k[ten].visible = x; }, may: S.cam, sanKhau: S, m: () => m, vat, phai, trai,
  };
  const cho = {}, tai = ma => cho[ma] = cho[ma] || May.tai(ma).then(d => { kho[ma] = May.lap(d); }).catch(e => { delete cho[ma]; throw e; });
  const dung = [];
  async function mo(ma) { await tai(ma); m = kho[ma]; const i = dung.indexOf(ma); if (i >= 0) dung.splice(i, 1); dung.push(ma);
    if (nhe) while (dung.length > 3) { const x = dung.shift(), q = kho[x]; May.bo(q); for (const [t, o] of Object.entries(q.rieng || {})) { S.tg.remove(o); rieng.splice(rieng.indexOf(o), 1); } delete kho[x]; delete cho[x]; }
    D = DIEN[ma]; if (D.tuSang) for (const o of Object.values(m.luoi)) if (o.material.map && o.material.metalnessMap) { o.material.emissive.set(0xffffff); o.material.emissiveMap = o.material.map; o.material.emissiveIntensity = D.tuSang; } vat.clear(); vat.add(m.goc); S.phu.intensity = 0; A.nen(1); }
  function ve(t, tuDo) {
    if (!m) return; hu.dau(); for (const q of rieng) q.visible = false; const g = tuDo || {}, d = May.doc(D.vat.d, t), r = May.doc(D.vat.r, t), n = Math.sin(t * 2.1) * .008, u = Math.sin(t * 1.7 + 1);
    vat.position.set(d[0], d[1], d[2] + n); vat.quaternion.setFromEuler(new T.Euler((r[0] + u * .5) * Math.PI / 180, r[1] * Math.PI / 180, (r[2] + u * .7) * Math.PI / 180, 'ZYX')); vat.scale.setScalar(D.vat.s ? May.doc(D.vat.s, t) : 1);
    if (tuDo) { vat.scale.setScalar(1); vat.position.set(0, 0, 0); vat.quaternion.identity(); } vat.updateMatrix();
    May.datKhop(m, D.khop, t); phai.goc.visible = trai.goc.visible = !tuDo;
    if (!tuDo) { May.datTay(phai, D.P, t, vat.matrix, 1); May.datTay(trai, D.T, t, vat.matrix, -1); }
    A.nen(1); S.phu.intensity = 0; D.them && D.them(t, A, m, !!tuDo); hu.cuoi();
    if (tuDo) { const k = g.xa * Math.max(...m.d.co) * 2.5 * Math.max(1, 1 / S.cam.aspect); S.cam.position.set(Math.sin(g.z) * Math.cos(g.x) * k, Math.sin(g.x) * k, Math.cos(g.z) * Math.cos(g.x) * k); S.cam.lookAt(0, 0, 0); }
    else { const c = May.doc(D.may, t), hep = Math.max(1, 1.05 / S.cam.aspect), v = (a, b) => b + (a - b) * hep; S.cam.position.set(v(c[0], c[3]), v(c[2], c[5]), -v(c[1], c[4])); S.cam.lookAt(c[3], c[5], -c[4]); }
    S.K.render();
  }
  return { mo, tai, ve, co: S.co, A, S, dai: () => D.dai };
}
