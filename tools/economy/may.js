// Máy tính giá: hàm thuần, dùng chung cho trang web và phép thử. Mọi số là TẠM.
(function (g) {
  const GOC = {
    nhan: 2, tran: 1000, moc7: 10, mocBo: 4,
    stBac: 2.5, stNang: 5, stMN: 115, stTB: 105,
    vl1: 10, vlBac: 2.2,
    pGiap: 23, pMu: 11.5, pBalo: 15, pTui: 7, pSung: 29.5, pDan: 8, pYte: 6,
    bacGiap: 1.9, bacBalo: 1.7, bacDan: 1.5, bacYte: 1.9, bacAn: 1.8,
    cachSung: { pistol: 4, smg: 5, shotgun: 4, rifle: 5, sniper: 5, mg: 5.5 },
    banVe: 20, reChe: 25, reNhieu: 45, thao: 70, thaoNen: 125, cu: 60,
    phanST: 50, phanVL: 80, phanTien: 15, phanTheoThe: 20,
    hom: [
      [56.26, 28, 11, 4, 0.6, 0.1, 0.04],
      [34.92, 32.4, 19, 9, 4, 0.6, 0.08],
      [11.8, 24, 30, 20, 10, 4, 0.2],
      [4, 10, 24, 28, 22, 11.52, 0.48],
      [2, 6, 16, 28, 28, 18.87, 1.13],
      [1, 3, 9, 24, 33, 27.75, 2.25],
      [0.5, 1.5, 5, 17, 33, 39.61, 3.39],
    ],
    lan: [2, 2, 2.25, 2.5, 2.5, 2.75, 3],
    tranRe: { hom: [3, 1, 0, 0, 0, 0, 0], linh: 2, capLinh: 1, dan: 60, capDan: 1, bo: 1 },
    tranKho: { hom: [0, 0, 0, 1, 1, 0, 0], linh: 2, capLinh: 4, dan: 90, capDan: 4, bo: 4 },
    song: 60, rieng: {},
  };
  const MOC_HOM = { tranRe: 500, tranKho: 50, hom7: 20 };
  const NHOMSUNG = { pistol: .36, smg: .75, shotgun: .72, rifle: 1, sniper: 1.05, mg: 1.6 };
  const lamTron = (x) => { const d = x < 50 ? 1 : x < 200 ? 5 : x < 1000 ? 10 : x < 5000 ? 50 : 100; return Math.max(1, Math.round(x / d) * d); };
  // Chọn số lượng nguyên cho từng vật liệu để tổng gần đích nhất mà vẫn giữ tỷ lệ mong muốn.
  function chia(ds, gia, dich, tran) {
    const tong = ds.reduce((a, x) => a + x[1], 0);
    const q = ds.map(([m, w]) => Math.min(tran, Math.max(1, Math.round(dich * w / tong / gia(m)))));
    const p = ds.map(([m]) => gia(m));
    const lech = (q) => {
      let t = 0, l = 0;
      for (let i = 0; i < q.length; i++) { t += q[i] * p[i]; l += Math.abs(q[i] * p[i] / dich - ds[i][1] / tong); }
      return Math.abs(t - dich) / dich + 0.12 * l;
    };
    let tot = lech(q);
    for (let k = 0; k < 60; k++) {
      let ch = null;
      for (let i = 0; i < q.length; i++) for (const d of [1, -1]) {
        const n = q[i] + d; if (n < 1 || n > tran) continue;
        q[i] = n; const l = lech(q); q[i] -= d;
        if (l < tot - 1e-9) { tot = l; ch = [i, d]; }
      }
      if (!ch) break; q[ch[0]] += ch[1];
    }
    return ds.map(([m], i) => [m, q[i]]);
  }
  function tinh(MON, S) {
    const M = {}, R = {}; for (const m of MON) M[m.id] = m;
    const rg = S.rieng || {}, bo = S.tran * S.mocBo, mu = Math.pow;
    const st = (b) => S.tran * S.moc7 / mu(S.stBac, 7 - b), vl = (b) => S.vl1 * mu(S.vlBac, b - 1);
    const nua = (p) => p / 2; // các mốc bên dưới là giá mua lúc NPC bán gấp 2
    const yteT1 = bo * S.pYte / 100 / 4;
    const sung = (m) => {
      const c = S.cachSung[m.kg0], vua = bo * S.pSung / 100 * NHOMSUNG[m.kg0], re = vua / mu(c, .45);
      return m.muc === 'Rẻ' ? re : m.muc === 'Vừa' ? vua : m.muc === 'Đắt' ? re * c : re * mu(c, .74);
    };
    // Món nặng và món chỉ bán được thì nhích lên, nhưng trung bình của bậc vẫn đúng mốc.
    const nhich = (m) => (m.loai === 'MN' ? S.stMN : m.loai === 'TB' ? S.stTB : 100) / 100 * (1 + S.stNang / 100 * Math.max(0, m.kg - .5));
    const tbN = {}; for (let b = 1; b <= 7; b++) tbN[b] = tb(MON, (m) => m.nhom === 'suutam' && m.bac === b, nhich) || 1;
    const goc = {
      suutam: (m) => st(m.bac) * nhich(m) / tbN[m.bac],
      vatlieu: (m) => vl(m.bac), quai: (m) => vl(1) * 1.2 * m.he, tien: (m) => st(m.bac) * 1.3, sach: (m) => st(m.bac) * .3,
      yte: (m) => nua(yteT1 * mu(S.bacYte, m.bac - 1) * m.he), anuong: (m) => nua(yteT1 / 3 * mu(S.bacAn, m.bac - 1) * m.he),
      giap: (m) => nua(bo * S.pGiap / 100 * mu(S.bacGiap, m.bac - 4) * m.he), mu: (m) => nua(bo * S.pMu / 100 * mu(S.bacGiap, m.bac - 4) * m.he),
      balo: (m) => nua(bo * S.pBalo / 100 * mu(S.bacBalo, m.bac - 4) * m.he), tuinguc: (m) => nua(bo * S.pTui / 100 * mu(1.6, m.bac - 4) * m.he),
      bosua: (m) => nua(bo * S.pGiap / 100 * .4 * mu(S.bacGiap, m.bac - 4) * m.he),
      sung: (m) => nua(sung(m)), banve: (m) => nua(sung(M[m.cua]) * S.banVe / 100),
      phukien: (m) => nua(bo / 20 * m.he), dan: (m) => nua(bo * S.pDan / 100 / 12 * mu(S.bacDan, m.bac - 4) * m.he),
      nem: (m) => nua(bo / 40 * m.he), canchien: (m) => nua(bo / 40 * m.he),
    };
    for (const m of MON) {
      const o = rg[m.id] || {}, ct = m.khongBan ? 0 : lamTron(goc[m.nhom](m));
      const v = o.v != null ? o.v : ct;
      R[m.id] = { v, ct, sua: Object.keys(o).length > 0, npc: o.npc !== undefined ? o.npc : (m.npc ? m.npc[1] : 0), mua: o.mua != null ? o.mua : Math.round(v * S.nhan) };
    }
    const gm = (id) => R[id].mua, gv = (id) => R[id].v;
    for (const m of MON) {
      const r = R[m.id], o = rg[m.id] || {};
      if (m.che) {
        const so = m.che.so || 1, re = (m.che.re === 'nhieu' ? S.reNhieu : S.reChe) / 100;
        const bv = m.che.banVe ? gm(m.che.banVe) : 0, dich = Math.max(1, so * r.mua * (1 - re) - bv);
        const ds = o.che ? m.che.can.map(([x], i) => [x, o.che[i]]).filter((x) => x[1] > 0) : chia(m.che.can, gm, dich, m.bac && m.bac < 3 ? 20 : 12);
        r.che = { ban: m.che.ban, so, can: bv ? [[m.che.banVe, 1], ...ds] : ds };
        r.phi = r.che.can.reduce((a, [x, n]) => a + n * gm(x), 0) / so; r.re = 1 - r.phi / r.mua;
      }
      if (m.thao) {
        const nen = m.nenThao, ds = o.thao ? m.thao.map(([x], i) => [x, o.thao[i]]).filter((x) => x[1] > 0)
          : chia(m.thao, gv, r.v * (nen ? S.thaoNen : S.thao) / 100, nen ? 16 : 6);
        r.thao = ds; r.thaoV = ds.reduce((a, [x, n]) => a + n * gv(x), 0);
      }
    }
    // Giá rẻ nhất để có một món chỉ bằng tiền (mua thẳng hoặc mua vật liệu rồi chế).
    for (const m of MON) R[m.id].von = R[m.id].npc ? R[m.id].mua : Infinity;
    for (let k = 0, doi = true; doi && k < 12; k++) {
      doi = false;
      for (const m of MON) {
        const r = R[m.id]; if (!r.che) continue;
        const c = r.che.can.reduce((a, [x, n]) => a + n * R[x].von, 0) / r.che.so;
        if (c < r.von - 1e-6) { r.von = c; r.reNhat = 'che'; doi = true; }
      }
    }
    const loi = [], nhac = [];
    for (const m of MON) {
      const r = R[m.id];
      if (m.khongBan) continue;
      if (r.v > r.von + 1e-6) loi.push({ id: m.id, kieu: r.reNhat === 'che' ? 'che' : 'mua', lai: r.v - r.von });
      if (r.thao && r.von < Infinity) { const t = r.thao.reduce((a, [x, n]) => a + n * gm(x), 0); if (t > r.von + 1e-6) loi.push({ id: m.id, kieu: 'thao', lai: t - r.von }); }
      if (!r.npc && !r.che && !(m.nguon || []).length) nhac.push({ id: m.id, kieu: 'nguon' });
      if (r.che && r.npc && r.re < .15) nhac.push({ id: m.id, kieu: 'dat', re: r.re });
    }
    return { R, M, loi, nhac, st, vl };
  }
  function tb(MON, f, h) { const a = MON.filter(f); return a.length ? a.reduce((s, m) => s + h(m), 0) / a.length : 0; }
  // Giá trị trung bình một hòm, một xác lính, một trận.
  function thu(MON, S, K) {
    const { R } = K, v = (m) => R[m.id].v, cu = S.cu / 100;
    const stB = [], vlB = [], n = [2, 2, 1.5, 1.5, 1, 1];
    for (let b = 1; b <= 7; b++) { stB.push(tb(MON, (m) => m.nhom === 'suutam' && m.bac === b, v)); vlB.push(b < 7 ? n[b - 1] * tb(MON, (m) => m.nhom === 'vatlieu' && m.bac === b, v) : 0); }
    const tien = [v({ id: 'N1' }), v({ id: 'N2' }), v({ id: 'N2' }), v({ id: 'N3' }), v({ id: 'N3' }), v({ id: 'N3' }), v({ id: 'N3' })];
    const dbiet = tb(MON, (m) => m.nhom === 'banve' || m.nhom === 'sach', v);
    const phan = (x) => Math.min(100, Math.max(0, x)) / 100;
    const ps = phan(S.phanST), pv = phan(S.phanVL), pt = Math.min(1 - pv, phan(S.phanTien));
    const hom = S.hom.map((tyLe, i) => {
      const h = tyLe.some((x) => x > 0) ? tyLe : GOC.hom[i];
      const tg = h.reduce((a, x) => a + x, 0), lan = Math.max(1, S.lan[i]);
      let s = 0, c = 0;
      h.forEach((x, b) => { s += x / tg * stB[b]; c += x / tg * (pv * (b < 6 ? vlB[b] : vlB[5]) + pt * tien[b]); });
      c += Math.max(0, 1 - pv - pt) * dbiet;
      // Hòm luôn ra phần nguyên của số món, rồi bốc thêm một món theo phần lẻ.
      const soNguyen = Math.floor(lan), bu = lan - soNguyen;
      const bac7 = h[6] / tg, truot = 1 - ps * bac7;
      const truotLuotThem = 1 - bu * ps * bac7;
      return {
        lan, st: lan * ps * s, chung: lan * (1 - ps) * c,
        co7: 1 - truot ** soNguyen * truotLuotThem,
        // Lượt bảo đảm đúng thẻ có cùng bảng bậc. Thẻ chỉ đổi loại sưu tầm.
        co7CoThe: 1 - (1 - bac7) * truot ** (soNguyen - 1) * truotLuotThem,
      };
    });
    const linh = (cap) => {
      const g = cap <= 2 ? ['Rẻ'] : cap <= 3 ? ['Rẻ', 'Vừa'] : ['Vừa', 'Vừa đến đắt'];
      const b = (nh, c) => tb(MON, (m) => m.nhom === nh && m.bac === c, v);
      return .35 * cu * tb(MON, (m) => m.nhom === 'sung' && g.includes(m.muc), v) + .5 * cu * (b('giap', cap) + b('mu', cap)) + .7 * 1.7 * tb(MON, (m) => m.nhom === 'dan' && m.bac === cap, v)
        + .4 * b('yte', Math.min(cap, 3)) + .3 * b('anuong', Math.min(cap, 3)) + 1.5 * (stB[Math.min(cap, 3) - 1] * .7 + stB[Math.min(cap, 3)] * .3) * .6;
    };
    const mua = (id) => R[id].mua;
    const tran = (T) => {
      const h = T.hom.reduce((a, n, i) => ({ st: a.st + n * hom[i].st, chung: a.chung + n * hom[i].chung }), { st: 0, chung: 0 });
      const xac = T.linh * linh(T.capLinh), dan = T.dan / 10 * mua('D4-' + T.capDan);
      const boY = T.bo >= 4 ? mua('CT6') + mua('CT1') + mua('DA6') + mua('NU2') : mua('CT1') + mua('CT4') + mua('DA2') + mua('NU1');
      const sua = T.bo >= 4 ? mua('SG4') * .5 + mua('SM4') * .5 : mua('SG1') * .5;
      const chi = dan + boY + sua, thuV = h.st + h.chung + xac;
      const truot = T.hom.reduce((p, n, i) => p * (1 - hom[i].co7) ** n, 1);
      return { st: h.st, chung: h.chung, xac, thu: thuV, chi, lai: thuV - chi, co7: 1 - truot };
    };
    const bo4 = { giap: (mua('GT5') + mua('GT6')) / 2, mu: (mua('MU5') + mua('MU6')) / 2, balo: mua('BL11'), tui: mua('TN4A'), sung: mua('S12'), dan: 12 * mua('D4-4'), yte: mua('CT6') + mua('CT1') + mua('DA6') + mua('NU2') };
    bo4.tong = Object.values(bo4).reduce((a, x) => a + x, 0);
    const re = tran(S.tranRe), kho = tran(S.tranKho), p = S.song / 100;
    return { hom, re, kho, bo4, mon7: stB[6], stB, vlB, go: bo4.tong / re.lai, mon7Tran: stB[6] / re.lai, khoTran: kho.lai / re.lai, khoTB: (p * kho.lai - (1 - p) * bo4.tong) / re.lai,
      cach: Object.fromEntries(Object.keys(NHOMSUNG).map((k) => { const a = MON.filter((m) => m.kg0 === k && m.nhom === 'sung').map(v); return [k, Math.max(...a) / Math.min(...a)]; })) };
  }
  g.MAY = { GOC, MOC_HOM, tinh, thu, lamTron };
  if (typeof module !== 'undefined') module.exports = g.MAY;
})(typeof window !== 'undefined' ? window : globalThis);
