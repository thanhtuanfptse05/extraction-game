// Các máy quay: sau lưng như trong game, cận người ném, chỗ rơi, mắt người bị choáng
const Quay = (() => {
  const T = THREE, { V } = May, c = () => new T.PerspectiveCamera(60, 1, .1, 220), M = { sau: c(), can: c(), roi: c(), mat: c() }; let rung = !(window.matchMedia && matchMedia('(prefers-reduced-motion:reduce)').matches);
  const lac = (m, s, k) => { if (rung && s > 0 && s < 1) { const a = k * Math.exp(-s * 5.5); m.position.x += a * Math.sin(s * 61); m.position.y += a * Math.sin(s * 73 + 1); m.rotation.z += a * .03 * Math.sin(s * 53); } };
  const dat = (m, fov, p, n, tl) => { m.fov = fov; m.aspect = tl; m.position.copy(p); m.lookAt(n); m.updateProjectionMatrix(); return m; };
  const manh = S => ({ no: 1, choang: .35 })[S.M.loai] || 0;
  const xong = m => { m.updateMatrixWorld(true); return m; };
  return {
    sau(S, t, tl) { const hep = tl < .9, m = S.can ? dat(M.sau, 65, V(2.3, 6.3, 5.4), V(1.5, 3.9, -6), tl) : dat(M.sau, 65, V(2.5, 6.5, 6.2), V(2.5, 4.2, -12), tl); lac(m, t - S.no, .28 * manh(S)); return xong(m); },
    can(S, t, tl, { goc = 0 }) { const g = (S.can ? -1.12 : .42) + goc, r = (S.can ? 12.5 : 11.5) * (tl < 1 ? 1.12 / Math.max(.75, tl) * .9 : 1), n = S.can ? V(.2, 3.1, -1.6) : V(.3, 3.4, -.4); return xong(dat(M.can, 36, V(n.x - Math.sin(g) * r, 5.0, n.z - Math.cos(g) * r), n, tl)); },
    roi(S, t, tl, { goc = 0 }) { const R = S.M.R, r = (13 + R * 1.12) * (tl < 1.2 ? 1.2 / Math.max(.8, tl) : 1), g = -.72 + goc, m = dat(M.roi, 46, V(S.tam.x + Math.sin(g) * r, 4.5 + r * .30, S.tam.z + Math.cos(g) * r), V(S.tam.x + .6, 2.6 + (S.M.loai === 'no' ? 1.2 : 0), S.tam.z), tl); lac(m, t - S.no, .5 * manh(S)); return xong(m); },
    mat(S, t, tl) { const p = V(S.tam.x + 5, 4.75, S.tam.z - 3.2), s = t - S.no, x = s > 0 ? Math.exp(-s * .9) : 0; const m = dat(M.mat, 70, p, V(S.tam.x - 1.2, 1.6 + (s > 0 ? -1.2 * x : 0), S.tam.z + 5), tl); if (rung && s > 0) { m.rotation.z += .07 * x * Math.sin(s * 2.6); m.position.y -= .5 * x; } return xong(m); },
  };
})();
