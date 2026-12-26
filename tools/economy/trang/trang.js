{
  const { GOC, MOC_HOM, tinh, thu } = window.MAY, MON = window.MON, ICON = window.ICON;
  const $ = (s, g = document) => g.querySelector(s), $$ = (s, g = document) => [...g.querySelectorAll(s)];
  const esc = (s) => String(s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);
  const so = (x, l = 0) => Number(x).toLocaleString('vi-VN', { maximumFractionDigits: l });
  const khong = (s) => s.normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/gi, 'd').toLowerCase();
  const chep = (o) => JSON.parse(JSON.stringify(o));

  const NHOM = { suutam: 'Đồ sưu tầm', vatlieu: 'Vật liệu', quai: 'Đồ từ quái', tien: 'Tiền', sach: 'Sách kinh nghiệm', banve: 'Bản vẽ súng', sung: 'Súng', phukien: 'Phụ kiện súng', dan: 'Đạn', giap: 'Giáp', mu: 'Mũ', balo: 'Balo', tuinguc: 'Túi đeo ngực', bosua: 'Bộ sửa', yte: 'Đồ y tế', anuong: 'Đồ ăn, nước', nem: 'Đồ ném', canchien: 'Cận chiến' };
  const TAT = { suutam: 'ST', vatlieu: 'VL', quai: 'Q', tien: 'N', sach: 'K', banve: 'BV', sung: 'S', phukien: 'PK', dan: 'Đ', giap: 'GT', mu: 'MU', balo: 'BL', tuinguc: 'TN', bosua: 'SG', yte: 'CT', anuong: 'DA', nem: 'NM', canchien: 'CC' };
  const LOAI = { ĐT: 'Điện tử', YT: 'Y tế', DC: 'Dụng cụ', GD: 'Gia dụng', MN: 'Mỹ nghệ', TB: 'Tình báo', NL: 'Nhiên liệu' };
  const NPC = { vukhi: 'NPC vũ khí', nhuyeupham: 'NPC nhu yếu phẩm', yte: 'NPC y tế', trangbi: 'NPC trang bị', vatlieu: 'NPC vật liệu' };
  const MUC = ['Không bán', 'Xa lạ', 'Quen thuộc', 'Tin tưởng'];
  const BAN = { chetao: 'Bàn chế tạo', vukhi: 'Bàn vũ khí', yte: 'Bàn y tế', trangbi: 'Bàn trang bị', bep: 'Bếp' };
  const NGUON = { hom: ['Hòm trong map', 'Lục hòm'], linh: ['Xác lính', 'Rơi theo tỷ lệ'], quai: ['Xác quái', 'Tùy loại quái'], nv: ['Nhiệm vụ', 'Phần thưởng'], dau: ['Có sẵn', 'Ai cũng có từ đầu'] };
  const CAP = ['Hòm cấp 1', 'Hòm cấp 2', 'Hòm cấp 3', 'Hòm cấp 4', 'Hòm cấp 5', 'Hòm cấp 6', 'Hòm cấp 7'];
  const TRANG = [['mang', 'Mạng lưới'], ['bang', 'Bảng giá'], ['chinh', 'Chỉnh số'], ['thu', 'Phép thử'], ['duyet', 'Đã chốt']];

  // ---------- trạng thái ----------
  let khac = {};            // chỉ những số đã chỉnh, dạng { 'nhan': 2.5, 'cachSung.mg': 6, 'rieng': {...} }
  let ql = [], lam = [];    // hoàn tác, làm lại
  let S, K, T, vuaDoi = null;
  const ST = { trang: 'mang', mon: null, nhom: 'suutam', tim: '', bNhom: 'suutam', bTim: '', bLoc: 'moi', mo: false };
  const lay = (o, p) => p.split('.').reduce((a, k) => a?.[k], o);
  const dat = (o, p, v) => { const k = p.split('.'), c = k.pop(); let a = o; for (const x of k) a = a[x]; a[c] = v; };
  function dung() {
    S = chep(GOC);
    for (const [p, v] of Object.entries(khac)) if (p !== 'rieng') dat(S, p, v);
    S.rieng = khac.rieng || {};
    K = tinh(MON, S); T = thu(MON, S, K);
  }
  dung(); const G0 = K;

  // Nhận bảng số từ ngoài (kho lưu, dán vào): chỉ giữ khóa có thật và số hợp lệ.
  function loc(o) {
    const r = {}; if (!o || typeof o !== 'object') return r;
    for (const [p, v] of Object.entries(o)) {
      if (p === 'rieng' && v && typeof v === 'object') {
        for (const [id, e] of Object.entries(v)) {
          const m = K.M[id]; if (!m || !e || typeof e !== 'object') continue; const x = {};
          for (const k of ['v', 'mua', 'npc', 'kg']) if (Number.isFinite(e[k]) && e[k] >= 0) x[k] = k === 'npc' ? Math.min(3, Math.round(e[k])) : e[k];
          for (const [k, n] of [['che', m.che?.can.length], ['thao', m.thao?.length]]) if (n && Array.isArray(e[k]) && e[k].length === n && e[k].every((q) => Number.isFinite(q) && q >= 0)) x[k] = e[k].map(Math.round);
          if (Object.keys(x).length) (r.rieng ||= {})[id] = x;
        }
      } else if (typeof lay(GOC, p) === 'number' && Number.isFinite(v) && v >= 0) r[p] = v;
    }
    return r;
  }
  function doi(moi, ten, giuQL) {
    const truoc = JSON.stringify(khac), Kt = K;
    if (JSON.stringify(moi) === truoc) return;
    if (!giuQL) { ql.push(truoc); lam = []; if (ql.length > 80) ql.shift(); }
    khac = moi; dung();
    const ds = [];
    let dv = 0, dm = 0;
    for (const m of MON) {
      const a = Kt.R[m.id], b = K.R[m.id];
      if (a.v !== b.v) dv++; if (b.npc && a.mua !== b.mua) dm++;
      const d = a.v !== b.v ? [a.v, b.v, 'giá trị'] : b.npc && a.mua !== b.mua ? [a.mua, b.mua, 'NPC bán'] : a.phi != null && Math.abs(a.phi - b.phi) > .5 ? [a.phi, b.phi, 'chế tốn'] : a.thao && a.thaoV !== b.thaoV ? [a.thaoV, b.thaoV, 'tháo ra'] : null;
      if (d) ds.push({ id: m.id, a: d[0], b: d[1], k: d[2], l: Math.abs(d[1] - d[0]) / Math.max(1, d[0]) });
    }
    ds.sort((x, y) => Math.round(y.l * 5) - Math.round(x.l * 5) || y.b - x.b);
    vuaDoi = { ten, ds, dv, dm, ho: K.loi.length, hoT: Kt.loi.length };
    luu(); veTrangThai();
    if (ST.trang === 'chinh' && innerWidth <= 1180) bao(`${ds.length} món đổi, ${K.loi.length || 'không'} món hở giá`);
  }
  const chinhSo = (p, v, ten) => { const m = chep(khac); if (v === lay(GOC, p)) delete m[p]; else m[p] = v; doi(m, ten); };
  function chinhMon(id, k, v, ten) {
    const m = chep(khac), r = (m.rieng ||= {}), e = (r[id] ||= {});
    if (v == null) delete e[k]; else e[k] = v;
    if (!Object.keys(e).length) delete r[id]; if (!Object.keys(r).length) delete m.rieng;
    doi(m, ten);
  }
  function lui(tu, sang, ten) { if (!tu.length) return; sang.push(JSON.stringify(khac)); doi(JSON.parse(tu.pop()), ten, true); ve(); }

  // ---------- lưu ----------
  // Bản mới hơn thắng, tính theo giờ sửa. Mỗi lúc chỉ có một lần ghi đang chạy.
  let kho = null, khoSan = false, hen, luuT = '', luc = '', dangGhi = false, canGhi = false;
  const KH = 'mang-luoi-so';
  function luu() {
    luc = new Date().toISOString();
    try { localStorage.setItem(KH, JSON.stringify({ so: khac, luc })); } catch {}
    luuT = khoSan ? 'Đang lưu' : 'Lưu trên máy này';
    clearTimeout(hen); if (khoSan) hen = setTimeout(ghi, 900);
  }
  async function ghi() {
    if (dangGhi) { canGhi = true; return; }
    dangGhi = true;
    try { await kho.set({ so: JSON.stringify(khac), luc }); luuT = 'Đã lưu'; } catch { luuT = 'Chưa lưu được lên trang, còn trên máy này'; }
    dangGhi = false; if (canGhi) { canGhi = false; ghi(); }
    veTrangThai();
  }
  async function moKho() {
    try { const d = JSON.parse(localStorage.getItem(KH) || 'null'); if (d?.so) { khac = loc(d.so); luc = String(d.luc || ''); luuT = 'Lưu trên máy này'; dung(); ve(); } } catch {}
    try {
      const db = await window.claude?.use?.('db'); if (!db) return;
      kho = db.doc('bang/so'); const s = await kho.get();
      if (!s.exists && s.metadata?.fromCache) return;
      khoSan = true; const d = s.exists ? s.data() : null;
      if (d && String(d.luc || '') >= luc) { khac = loc(JSON.parse(d.so || '{}')); luc = d.luc; luuT = 'Đã lưu'; dung(); ve(); }
      else if (luc) ghi();
    } catch { khoSan = false; }
  }

  // ---------- mảnh dùng chung ----------
  const mau = (b) => b ? `--bm:var(--b${b})` : '';
  function hinh(m, c = '') {
    const i = ICON[m.icon];
    return `<span class="hinh ${c} b${m.bac}" style="${mau(m.bac)}" aria-hidden="true">${i != null ? `<i style="background-position:${(i % 22) / 21 * 100}% ${Math.floor(i / 22) / 15 * 100}%"></i>` : esc(m.nhom === 'dan' || m.nhom === 'vatlieu' ? m.id : m.id.replace(/\d+$/, '') + m.id.match(/\d+$/)?.[0])}</span>`;
  }
  const capT = (m) => m.bac ? (/giap|mu|dan|bosua/.test(m.nhom) ? 'cấp ' : 'bậc ') + m.bac : m.loai || '';
  const loaiT = (m) => m.nhom === 'suutam' ? LOAI[m.loai] : NHOM[m.nhom];
  const giaDV = (m) => m.donvi ? ` / ${m.donvi}` : '';
  const LT = { che: 'Mua vật liệu, chế rồi bán lại có lãi', mua: 'Mua rồi bán lại có lãi', thao: 'Mua về tháo ra vật liệu có lãi' };

  // ---------- mạng của một món ----------
  const DUNG = {}, THAO = {};
  for (const m of MON) {
    if (m.che) { for (const [x] of m.che.can) (DUNG[x] ||= []).push(m.id); if (m.che.banVe) (DUNG[m.che.banVe] ||= []).push(m.id); }
    if (m.thao) for (const [x] of m.thao) (THAO[x] ||= []).push(m.id);
  }
  const nutMon = (id, phu, noi) => { const m = K.M[id]; return `<button class="nut-m" data-mon="${id}" ${noi || ''}>${hinh(m, 'vua')}<span><b>${esc(m.ten)}</b><small>${phu}</small></span></button>`; };
  const nutChu = (ten, phu, noi, mauC) => `<div class="nut-m chu" ${noi || ''}><i class="cham" style="background:var(--${mauC})"></i><span><b>${ten}</b><small>${phu}</small></span></div>`;
  function nhomLai(ids, tenN, phuF, noi) {
    if (ids.length <= 7) return ids.map((id) => nutMon(id, phuF(id), noi)).join('');
    const g = {}; for (const id of ids) (g[tenN(K.M[id])] ||= []).push(id);
    return Object.entries(g).map(([n, a]) => a.length === 1 ? nutMon(a[0], phuF(a[0]), noi) : `<details class="nhomn" ${noi}><summary>${n} (${a.length})</summary>${a.map((id) => `<button data-mon="${id}">${esc(K.M[id].ten)}: ${phuF(id)}</button>`).join('')}</details>`).join('');
  }
  function veMon(id) {
    const m = K.M[id], r = K.R[id], gm = (x) => K.R[x].mua;
    const c1 = [], c2 = [], c4 = [], c5 = [];
    for (const n of m.nguon || []) {
      let phu = NGUON[n][1];
      if (n === 'hom' && m.nhom === 'suutam') { const h = S.hom.map((x, i) => [x[m.bac - 1], i]).sort((a, b) => b[0] - a[0])[0]; phu = `Dễ ra nhất ở ${CAP[h[1]].toLowerCase()}`; }
      c2.push(nutChu(NGUON[n][0], phu, 'data-n="nhat-' + n + '" data-t="mon" data-k="nhat"', 'nhat'));
    }
    if (THAO[id]) {
      c1.push(nhomLai(THAO[id], (x) => LOAI[x.loai], (x) => `ra ${K.R[x].thao.find((t) => t[0] === id)?.[1] ?? 0}`, 'data-n="tm" data-t="thaotram" data-k="thao"'));
      c2.push(nutChu('Trạm tách đồ', `Tháo từ ${THAO[id].length} món sưu tầm`, 'data-n="thaotram" data-t="mon" data-k="thao"', 'thao'));
    }
    if (r.npc) c2.push(nutChu(NPC[m.npc[0]] || 'NPC', `Bán ${so(r.mua)}${giaDV(m)}, mức ${MUC[r.npc].toLowerCase()}`, 'data-n="npc" data-t="mon" data-k="mua"', 'mua'));
    if (r.che) {
      c1.push(r.che.can.map(([x, n]) => nutMon(x, `cần ${n}, giá ${so(n * gm(x))}`, `data-n="v-${x}" data-t="ban" data-k="che"`)).join(''));
      c2.push(nutChu(BAN[m.che.ban], `Chế ra ${m.nhom === 'dan' ? so(r.che.so * 10) + ' viên' : r.che.so > 1 ? r.che.so + ' cái' : '1 cái'}`, 'data-n="ban" data-t="mon" data-k="che"', 'che'));
    }
    if (!c2.length) c2.push(`<div class="nut-m chu"><span><b class="canh">Chưa có nguồn</b><small>Đồ cấp 7, để quyết sau</small></span></div>`);
    c4.push(m.khongBan ? nutChu('Không bán được', 'Đồ có sẵn', '', 'vien') : nutChu('Bán cho NPC linh tinh', `Được ${so(r.v)}${giaDV(m)}`, 'data-n="bl" data-f="mon" data-k="mua"', 'mua'));
    if (r.thao) { c4.push(nutChu('Trạm tách đồ', r.thaoV > r.v ? 'Tháo lợi hơn bán' : 'Lợi khi đang cần vật liệu', 'data-n="tach" data-f="mon" data-k="thao"', 'thao')); c5.push(r.thao.map(([x, n]) => nutMon(x, `được ${n}`, `data-f="tach" data-k="thao"`)).join('')); }
    if (DUNG[id]) {
      const d = [...new Set(DUNG[id])];
      c4.push(nutChu('Dùng để chế', `${d.length} món`, 'data-n="dc" data-f="mon" data-k="che"', 'che'));
      c5.push(nhomLai(d, (x) => NHOM[x.nhom], (x) => `cần ${K.R[x].che.can.find((t) => t[0] === id)?.[1] ?? 0}`, 'data-f="dc" data-k="che"'));
    }
    if (m.lap) c5.push(nhomLai(m.lap, () => 'Lắp được cho súng', () => 'lắp được', 'data-f="mon" data-k="nhat"'));
    if (m.cho) c5.push(nhomLai(m.cho, () => 'Dùng cho súng', () => 'dùng đạn này', 'data-f="mon" data-k="nhat"'));
    if (m.nhom === 'sung') {
      const pk = MON.filter((x) => x.lap?.includes(id)).map((x) => x.id), dn = MON.filter((x) => x.cho?.includes(id)).map((x) => x.id);
      c5.push(nhomLai([...pk, ...dn], (x) => x.nhom === 'dan' ? 'Đạn dùng được' : x.loai, (x) => `NPC bán ${so(gm(x))}`, 'data-f="mon" data-k="nhat"'));
    }
    const cot = [[c1, 'Làm từ món nào'], [c2, 'Lấy từ đâu'], null, [c4, 'Đi đâu'], [c5, 'Ra gì, dùng với gì']];
    const w = cot.map((c) => !c ? 'minmax(210px,1.15fr)' : c[0].length ? 'minmax(150px,1fr)' : null).filter(Boolean).join(' ');
    const loi = K.loi.filter((x) => x.id === id);
    const giua = `<div class="cot"><div class="giua" data-n="mon">${hinh(m, 'to')}<div><h2>${esc(m.ten)}</h2><p class="phu">${m.id}, ${loaiT(m).toLowerCase()}${capT(m) ? ', ' + capT(m).toLowerCase() : ''}${m.kg ? ', ' + so(m.kg, 2) + ' kg' : ''}</p></div>
      <dl><dt>Giá trị${m.donvi ? ' (' + m.donvi + ')' : ''}</dt><dd>${so(r.v)}</dd>${r.npc ? `<dt>NPC bán</dt><dd>${so(r.mua)}</dd>` : ''}${r.che ? `<dt>Tự chế tốn</dt><dd>${so(r.phi)}</dd><dt>${r.re >= 0 ? 'Rẻ hơn mua' : 'Đắt hơn mua'}</dt><dd>${so(Math.abs(r.re) * 100)}%</dd>` : ''}${r.thao ? `<dt>Vật liệu tháo ra đáng</dt><dd>${so(r.thaoV)}</dd>` : ''}</dl>
      ${loi.map((x) => `<p class="canh">${LT[x.kieu]}: ${so(x.lai, 1)}</p>`).join('')}
      <button class="nut nho" id="mosua" aria-expanded="${ST.mo}">${ST.mo ? 'Đóng phần chỉnh' : 'Chỉnh món này'}</button></div></div>`;
    return `<div class="dongdau"><button class="nut nho" id="toancanh">← Toàn cảnh</button>${chuthich()}</div>
      <div class="mang" style="grid-template-columns:${w}"><svg aria-hidden="true"></svg>${cot.map((c) => !c ? giua : c[0].length ? `<div class="cot"><h3>${c[1]}</h3>${c[0].join('')}</div>` : '').join('')}</div>${ST.mo ? veSua(m, r) : ''}`;
  }
  const chuthich = () => `<div class="chuthich">${[['nhat', 'Nhặt'], ['mua', 'Mua, bán'], ['che', 'Chế'], ['thao', 'Tháo']].map(([k, t]) => `<span><i style="background:var(--${k})"></i>${t}</span>`).join('')}</div>`;
  function veSua(m, r) {
    const e = S.rieng[m.id] || {}, o = [];
    const so1 = (k, ten, v, goc) => `<label>${ten}<input class="o" type="number" min="0" inputmode="decimal" id="sm-${k}" data-sm="${k}" value="${v}"></label><p class="phu">${goc}</p>`;
    if (!m.khongBan) o.push(`<div><h3>Giá</h3>${so1('v', 'Giá trị', r.v, `Theo công thức chung: ${so(r.ct)}`)}${m.npc ? so1('mua', 'NPC bán', r.mua, `Bằng giá trị nhân ${so(S.nhan, 2)}: ${so(r.v * S.nhan)}`) + `<label>Mở ở mức<select class="o" id="sm-npc" data-sm="npc">${MUC.map((t, i) => `<option value="${i}" ${i === r.npc ? 'selected' : ''}>${t}</option>`).join('')}</select></label>` : ''}</div>`);
    const hang = (k, can, ds) => can.map(([x], i) => `<label>${esc(K.M[x].ten)}<input class="o" type="number" min="0" step="1" inputmode="numeric" id="sm-${k}-${i}" data-sm="${k}" data-i="${i}" value="${ds.find((q) => q[0] === x)?.[1] ?? 0}"></label>`).join('');
    if (m.che) o.push(`<div><h3>Công thức chế</h3>${m.che.banVe ? '<p class="phu">Luôn cần 1 bản vẽ của khẩu này.</p>' : ''}${hang('che', m.che.can, r.che.can)}</div>`);
    if (m.thao) o.push(`<div><h3>Tháo ra</h3>${hang('thao', m.thao, r.thao)}</div>`);
    return `<div class="sua">${o.join('')}<div><h3>Trả lại</h3><p class="phu" style="margin:8px 0">Món đã chỉnh giữ số của bạn, kéo số chung không làm nó đổi.</p><button class="nut nho" id="smgoc" ${Object.keys(e).length ? '' : 'disabled'}>Về công thức chung</button></div></div>`;
  }

  // ---------- toàn cảnh ----------
  function toanCanh() {
    const dem = (n) => MON.filter((m) => m.nhom === n);
    const nn = (n, noi, phu) => { const a = dem(n), v = a.map((m) => K.R[m.id].v).filter(Boolean), l = Math.min(...v), h = Math.max(...v); return `<button class="nut-m chu" data-nhom="${n}" ${noi}><span><b>${NHOM[n]} (${a.length})</b><small>${phu || ''}${phu ? ', ' : ''}giá trị ${so(l)}${h > l ? ' đến ' + so(h) : ''}</small></span></button>`; };
    const cc = [['sung', 'vukhi'], ['phukien', 'vukhi'], ['dan', 'vukhi'], ['nem', 'vukhi'], ['canchien', 'vukhi'], ['giap', 'trangbi'], ['mu', 'trangbi'], ['balo', 'trangbi'], ['tuinguc', 'trangbi'], ['bosua', 'trangbi'], ['yte', 'yte'], ['anuong', 'nhuyeupham']];
    return `<div class="dongdau"><div><h2>Đồ đi một vòng: nhặt về, bán hoặc tháo, chế hoặc mua, rồi mang vào trận</h2><p class="phu">Chọn một món ở danh sách để xem đường đi riêng của nó. Bấm một nhóm để mở bảng giá của nhóm đó.</p></div>${chuthich()}</div>
    <div class="mang" style="grid-template-columns:repeat(3,minmax(160px,1fr)) minmax(320px,2fr)"><svg aria-hidden="true"></svg>
      <div class="cot"><h3>Trong trận</h3>${nutChu('Hòm trong map', 'Đồ sưu tầm, vật liệu, tiền, bản vẽ', 'data-n="hom" data-t="suutam tien banve sach vatlieu" data-k="nhat"', 'nhat')}${nutChu('Xác lính', 'Súng, đạn, giáp, đồ y tế, đồ ăn', 'data-n="linh" data-t="banve sach trangbi" data-k="nhat"', 'nhat')}${nutChu('Xác quái', 'Thịt, xương, da, răng', 'data-n="xquai" data-t="quai" data-k="nhat"', 'nhat')}</div>
      <div class="cot"><h3>Mang về</h3>${nn('suutam', 'data-n="suutam" data-t="vatlieu" data-k="thao"', 'bán, hoặc tháo')}${nn('tien', 'data-n="tien"')}${nn('banve', 'data-n="banve" data-t="trangbi" data-k="che"')}${nn('sach', 'data-n="sach"')}${nn('quai', 'data-n="quai" data-t="vatlieu" data-k="che"')}</div>
      <div class="cot"><h3>Ở căn cứ</h3>${nn('vatlieu', 'data-n="vatlieu" data-t="trangbi" data-k="che"', 'nhặt, tháo hoặc mua')}
        ${nutChu('Năm NPC bán hàng', 'Bán đồ đi trận và vật liệu, mở dần theo ba mức quan hệ', 'data-n="npc5" data-t="trangbi" data-k="mua"', 'mua')}
        ${nutChu('NPC linh tinh', 'NPC duy nhất mua đồ của bạn', 'data-n="mualai" data-f="suutam tien quai" data-k="mua"', 'mua')}</div>
      <div class="cot hop" data-n="trangbi"><h3>Đồ để đi trận</h3>${cc.map(([n, p]) => { const a = dem(n), b = a.filter((m) => K.R[m.id].npc).length; return nn(n, `data-n="${n}"`, `${NPC[p]} bán ${b}/${a.length}`); }).join('')}</div>
    </div>`;
  }
  // Vẽ đường nối theo vị trí thật của các ô.
  function noi() {
    const g = $('.mang'); if (!g) return; const s = $('svg', g); if (getComputedStyle(s).display === 'none') return;
    const o = g.getBoundingClientRect(), n = {}; $$('[data-n]', g).forEach((e) => (n[e.dataset.n] ||= []).push(e));
    const p = [];
    const ve1 = (a, b, k) => {
      const A = a.getBoundingClientRect(), B = b.getBoundingClientRect(); let x1, x2, y1 = A.top + A.height / 2 - o.top, y2 = B.top + (b.classList.contains('hop') ? Math.min(Math.max(A.top + A.height / 2 - B.top, 24), B.height - 24) : B.height / 2) - o.top;
      if (Math.abs(A.left - B.left) < 20) { x1 = A.right - o.left; x2 = B.right - o.left; p.push([a, b, k, `M${x1} ${y1}C${x1 + 30} ${y1} ${x2 + 30} ${y2} ${x2} ${y2}`]); return; }
      x1 = A.right - o.left; x2 = B.left - o.left; const d = (x2 - x1) / 2;
      p.push([a, b, k, `M${x1} ${y1}C${x1 + d} ${y1} ${x2 - d} ${y2} ${x2} ${y2}`]);
    };
    $$('[data-t]', g).forEach((e) => e.dataset.t.split(' ').forEach((t) => (n[t] || []).slice(0, 1).forEach((b) => ve1(e, b, e.dataset.k))));
    $$('[data-f]', g).forEach((e) => e.dataset.f.split(' ').forEach((t) => (n[t] || []).slice(0, 1).forEach((a) => ve1(a, e, e.dataset.k))));
    s.innerHTML = p.map((x) => `<path d="${x[3]}" stroke="var(--${x[2]})"/>`).join('');
    const ds = $$('path', s);
    const soi = (e) => { g.classList.add('soi'); ds.forEach((d, i) => d.classList.toggle('sang', p[i][0] === e || p[i][1] === e)); };
    const het = () => { g.classList.remove('soi'); };
    $$('[data-n],[data-t],[data-f]', g).forEach((e) => { if (e.classList.contains('hop')) return; e.onmouseenter = () => soi(e); e.onmouseleave = het; e.onfocus = () => soi(e); e.onblur = het; });
    $$('details', g).forEach((d) => { d.ontoggle = noi; });
  }

  // ---------- các trang ----------
  const V = {};
  V.mang = () => `<div class="tra"><aside class="tim"><label class="phu" for="tim">Tìm món</label><input class="o" id="tim" type="search" placeholder="Tên hoặc mã, ví dụ laptop, GT5" value="${esc(ST.tim)}" autocomplete="off"><select class="o" id="nhom" aria-label="Nhóm đồ">${Object.entries(NHOM).map(([k, t]) => `<option value="${k}" ${k === ST.nhom ? 'selected' : ''}>${t} (${MON.filter((m) => m.nhom === k).length})</option>`).join('')}</select><div class="ds" id="ds"></div></aside><section class="khung" id="mang">${ST.mon ? veMon(ST.mon) : toanCanh()}</section></div>`;
  function veDS() {
    const q = khong(ST.tim.trim()), a = MON.filter((m) => q ? khong(m.ten + ' ' + m.id + ' ' + (m.en || '')).includes(q) : m.nhom === ST.nhom);
    const e = $('#ds'); if (!e) return;
    e.innerHTML = a.slice(0, 200).map((m) => `<button data-mon="${m.id}" ${m.id === ST.mon ? 'aria-current="true"' : ''}>${hinh(m)}<span><b>${esc(m.ten)}</b><small>${m.id}${capT(m) ? ', ' + capT(m).toLowerCase() : ''}</small></span><span>${m.khongBan ? '' : so(K.R[m.id].v)}</span></button>`).join('') || '<p class="phu" style="padding:16px">Không có món nào khớp. Thử gõ ngắn hơn.</p>';
  }
  const BLOC = { moi: 'Mọi món', sua: 'Món đã chỉnh', ho: 'Món bị hở giá', npc: 'NPC có bán', khong: 'NPC không bán', thao: 'Nên tháo hơn bán' };
  V.bang = () => {
    const q = khong(ST.bTim.trim()), ho = new Set(K.loi.map((x) => x.id)), npcL = ST.bNhom.startsWith('npc:') ? ST.bNhom.slice(4) : null;
    const a = MON.filter((m) => (q ? khong(m.ten + ' ' + m.id).includes(q) : npcL ? m.npc?.[0] === npcL && K.R[m.id].npc : ST.bNhom === '*' || m.nhom === ST.bNhom)).filter((m) => { const r = K.R[m.id]; return { moi: 1, sua: r.sua, ho: ho.has(m.id), npc: r.npc, khong: !r.npc, thao: r.thao && r.thaoV > r.v }[ST.bLoc]; });
    if (npcL) a.sort((x, y) => K.R[x.id].npc - K.R[y.id].npc);
    const cN = a.some((m) => K.R[m.id].npc), cC = a.some((m) => K.R[m.id].che), cT = a.some((m) => K.R[m.id].thao);
    return `<div class="loc"><input class="o" id="btim" type="search" placeholder="Tìm tên hoặc mã" aria-label="Tìm món" value="${esc(ST.bTim)}"><select class="o" id="bnhom" aria-label="Nhóm hoặc NPC"><optgroup label="Nhóm đồ">${Object.entries(NHOM).map(([k, t]) => `<option value="${k}" ${k === ST.bNhom ? 'selected' : ''}>${t}</option>`).join('')}<option value="*" ${ST.bNhom === '*' ? 'selected' : ''}>Mọi nhóm</option></optgroup><optgroup label="Hàng của NPC">${Object.entries(NPC).map(([k, t]) => `<option value="npc:${k}" ${'npc:' + k === ST.bNhom ? 'selected' : ''}>${t} bán gì</option>`).join('')}</optgroup></select><select class="o" id="bloc" aria-label="Lọc">${Object.entries(BLOC).map(([k, t]) => `<option value="${k}" ${k === ST.bLoc ? 'selected' : ''}>${t}</option>`).join('')}</select></div>
    <p class="phu" style="margin-bottom:10px">${a.length} món. Giá trị là tiền NPC linh tinh trả khi bạn bán. Gõ số mới vào cột này để chỉnh riêng món đó.${cN ? '' : ' NPC không bán nhóm này.'}${a.some((m) => m.donvi) ? ' Đạn tính theo gói 10 viên.' : ''}</p>
    <div class="cuon"><table><thead><tr><th>Món</th><th>Giá trị</th>${cN ? '<th>NPC bán</th><th>Mở ở mức</th>' : ''}${cC ? '<th>Tự chế tốn</th><th>Rẻ hơn mua</th>' : ''}${cT ? '<th>Vật liệu tháo ra đáng</th>' : ''}</tr></thead><tbody>${a.slice(0, 260).map((m) => { const r = K.R[m.id]; return `<tr class="${ho.has(m.id) ? 'ho' : ''}"><td><button class="ten" data-mon="${m.id}">${hinh(m)}<span><b>${esc(m.ten)}</b><small>${m.id}${capT(m) ? ', ' + capT(m).toLowerCase() : ''}</small></span></button></td><td>${m.khongBan ? 'Không bán' : `<input type="number" min="0" inputmode="numeric" id="g-${m.id}" data-gia="${m.id}" class="${S.rieng[m.id]?.v != null ? 'da' : ''}" value="${r.v}" aria-label="Giá trị ${esc(m.ten)}">`}</td>${cN ? `<td>${r.npc ? so(r.mua) : ''}</td><td>${r.npc ? MUC[r.npc] : '<span class="phu">Không bán</span>'}</td>` : ''}${cC ? `<td>${r.che ? so(r.phi, r.phi < 50 ? 1 : 0) : ''}</td><td>${r.che ? (r.re < .15 ? `<span class="${r.re < 0 ? 'canh' : 'nhe'}">${so(r.re * 100)}%</span>` : so(r.re * 100) + '%') : ''}</td>` : ''}${cT ? `<td>${r.thao ? (r.thaoV > r.v ? `<b>${so(r.thaoV)}</b>` : so(r.thaoV)) : ''}</td>` : ''}</tr>`; }).join('')}</tbody></table></div>${a.length > 260 ? '<p class="phu" style="margin-top:8px">Chỉ hiện 260 món đầu. Chọn một nhóm để xem hết.</p>' : ''}${a.length ? '' : '<p class="phu" style="padding:16px 0">Không có món nào khớp bộ lọc này.</p>'}`;
  };
  // [khóa, tên, ghi chú, nhỏ nhất, lớn nhất, bước, đơn vị]
  const NUM = [
    ['NPC, chế và tháo', 'Sáu số này quyết định vòng tiền có kín hay không. Kéo quá tay thì món bị hở hiện đỏ.', [
      ['nhan', 'NPC bán gấp mấy lần giá mua lại', 'Mua ở NPC rồi bán lại thì lỗ theo số này', 1, 5, .1, 'lần'],
      ['reChe', 'Tự chế rẻ hơn mua', 'Phần lớn món', 0, 60, 1, '%'], ['reNhieu', 'Món được chế rẻ hẳn', 'Băng gạc, đồ nướng, đồ ném tự chế', 0, 60, 1, '%'],
      ['thao', 'Vật liệu tháo ra đáng bao nhiêu', 'So với giá trị của món sưu tầm', 0, 200, 5, '%'], ['thaoNen', 'Riêng món nên tháo', 'Các món làm từ một chất, như cuộn dây điện', 50, 300, 5, '%'], ['banVe', 'Bản vẽ súng', 'So với giá mua khẩu súng', 5, 60, 1, '%']]],
    ['Mốc lớn', 'Tính bằng số trận đồ rẻ. Phần Phép thử cho biết các mốc này có đúng khi chơi hay không.', [
      ['tran', 'Một trận đồ rẻ lời bao nhiêu tiền', 'Đổi số này là đổi cỡ của mọi giá, trừ vật liệu', 200, 5000, 100, 'tiền'], ['mocBo', 'Trọn bộ đồ cấp 4', 'Giáp, mũ, balo, túi, súng, đạn, thuốc', 1, 15, .5, 'trận'], ['moc7', 'Một món sưu tầm bậc 7', 'Kéo cả bảy bậc theo', 2, 40, 1, 'trận']]],
    ['Bậc sau đắt hơn bậc trước mấy lần', '', [
      ['stBac', 'Đồ sưu tầm', 'Càng cao thì đồ bậc thấp càng rẻ', 1.5, 4, .1, 'lần'], ['vlBac', 'Vật liệu', '', 1.3, 3.5, .1, 'lần'], ['vl1', 'Vật liệu bậc 1', 'Giá trị một cái', 2, 60, 1, 'tiền'],
      ['bacGiap', 'Giáp, mũ, bộ sửa', '', 1.2, 3, .1, 'lần'], ['bacBalo', 'Balo', '', 1.2, 3, .1, 'lần'], ['bacDan', 'Đạn', '', 1.1, 3, .1, 'lần'], ['bacYte', 'Đồ y tế', '', 1.2, 3, .1, 'lần'], ['bacAn', 'Đồ ăn, nước', '', 1.1, 3, .1, 'lần']]],
    ['Tiền của bộ đồ cấp 4 chia cho đâu', 'Bảy phần cộng lại nên bằng 100%.', [
      ['pGiap', 'Giáp', '', 2, 60, .5, '%'], ['pMu', 'Mũ', '', 2, 60, .5, '%'], ['pBalo', 'Balo', '', 2, 60, .5, '%'], ['pTui', 'Túi đeo ngực', '', 1, 60, .5, '%'], ['pSung', 'Súng tầm giá giữa', '', 2, 80, .5, '%'], ['pDan', 'Đạn, 120 viên', '', 1, 60, .5, '%'], ['pYte', 'Thuốc, đồ ăn một trận', '', 1, 60, .5, '%']]],
    ['Khẩu đắt nhất gấp mấy lần khẩu rẻ nhất', 'Bạn chốt khoảng 4 đến 6 lần.', [
      ['cachSung.pistol', 'Súng lục', '', 1.5, 10, .5, 'lần'], ['cachSung.smg', 'Tiểu liên', '', 1.5, 10, .5, 'lần'], ['cachSung.shotgun', 'Súng săn', '', 1.5, 10, .5, 'lần'], ['cachSung.rifle', 'Súng trường', '', 1.5, 10, .5, 'lần'], ['cachSung.sniper', 'Bắn tỉa', '', 1.5, 10, .5, 'lần'], ['cachSung.mg', 'Súng máy', '', 1.5, 10, .5, 'lần']]],
    ['Đồ trong hòm', 'Hòm có ít nhất một lượt ra đồ. Hòm có thẻ dành lượt đầu cho món sưu tầm đúng thẻ. Bảng phần trăm bên dưới áp dụng cho bậc đồ.', [
      ['phanST', 'Ra đồ sưu tầm', '', 0, 100, 5, '%'], ['phanVL', 'Trong phần còn lại, vật liệu', '', 0, 100, 5, '%'], ['phanTien', 'Trong phần còn lại, tiền', '', 0, 100, 5, '%'],
      ['phanTheoThe', 'Ưu tiên loại trên thẻ', 'Số thử cho các lượt sưu tầm sau món bảo đảm', 0, 100, 5, '%'],
      ['stNang', 'Mỗi kg thêm giá cho món nặng', '', 0, 20, 1, '%'], ['stMN', 'Mỹ nghệ so với loại khác', 'Loại này chỉ bán được, không tháo được', 80, 200, 5, '%'], ['stTB', 'Tình báo so với loại khác', '', 80, 200, 5, '%']]],
    ['Giả định của phép thử', 'Không đi vào game, chỉ để tính thử một trận kiếm được bao nhiêu.', [
      ['tranRe.hom.0', 'Trận rẻ: số hòm cấp 1 mở được', '', 0, 15, 1, 'hòm'], ['tranRe.hom.1', 'Trận rẻ: số hòm cấp 2', '', 0, 15, 1, 'hòm'], ['tranRe.linh', 'Trận rẻ: số xác lính lục được', '', 0, 15, 1, 'xác'],
      ['tranKho.hom.2', 'Trận khó: số hòm cấp 3', '', 0, 15, 1, 'hòm'], ['tranKho.hom.3', 'Trận khó: số hòm cấp 4', '', 0, 15, 1, 'hòm'],
      ['tranKho.hom.4', 'Trận khó: số hòm cấp 5', '', 0, 15, 1, 'hòm'], ['tranKho.linh', 'Trận khó: số xác lính lục được', '', 0, 15, 1, 'xác'],
      ['song', 'Tỷ lệ sống ở map khó', '', 5, 100, 5, '%'], ['cu', 'Đồ nhặt từ xác bán được', 'So với đồ mới, vì đã hỏng một phần', 10, 100, 5, '%']]],
  ];
  const TENSO = Object.fromEntries(NUM.flatMap((n) => n[2].map((x) => [x[0], x[1]])));
  V.chinh = () => `<div class="chinh"><div>${NUM.map(([t, p, a]) => { const tong = a[0][0] === 'pGiap' ? a.reduce((s, x) => s + lay(S, x[0]), 0) : 100; return `<section class="khung cum"><h2>${t}</h2>${p ? `<p class="phu">${p}${tong !== 100 ? ` <span class="nhe">Đang là ${so(tong, 1)}%.</span>` : ''}</p>` : '<p></p>'}${a.map(([k, n, g, lo, hi, b, d]) => { const v = lay(S, k), id = 'n-' + k.replace(/\./g, '-'); return `<div class="num"><div><label for="${id}">${n}</label><small>${g ? g + '. ' : ''}Gốc ${so(lay(GOC, k), 2)} ${d}</small></div><input type="range" min="${lo}" max="${hi}" step="${b}" value="${v}" data-so="${k}" id="${id}-k" aria-label="${n}, ${d}"><input class="o" type="number" min="0" step="any" inputmode="decimal" value="${v}" data-so="${k}" id="${id}"><button class="ve" data-ve="${k}" ${v === lay(GOC, k) ? 'disabled' : ''} aria-label="Về số gốc: ${n}">↺</button></div>`; }).join('')}
    ${a[0][0] === 'phanST' ? `<h3 style="margin:16px 0 4px">Tỷ lệ ra từng bậc, %</h3><p class="phu" style="margin-bottom:8px">Một hàng là một cấp hòm. Cột cuối là số lần hòm ra đồ.</p><div class="cuon"><table class="luoi-hom"><thead><tr><th>Hòm</th>${[1, 2, 3, 4, 5, 6, 7].map((b) => `<th>Bậc ${b}</th>`).join('')}<th>Số món</th></tr></thead><tbody>${S.hom.map((h, i) => `<tr><td>Cấp ${i + 1}</td>${h.map((x, b) => `<td><input class="o" type="number" min="0" step="any" value="${x}" data-so="hom.${i}.${b}" id="h-${i}-${b}" aria-label="Hòm cấp ${i + 1}, bậc ${b + 1}"></td>`).join('')}<td><input class="o" type="number" min="0" step="any" value="${S.lan[i]}" data-so="lan.${i}" id="l-${i}" aria-label="Hòm cấp ${i + 1}, số món"></td></tr>`).join('')}</tbody></table></div>` : ''}</section>`; }).join('')}
    <section class="khung cum"><h2>Chép bảng số</h2><p class="phu">Dùng để chuyển số giữa trang này và menu trong game Dev. Chỉ ghi những số khác bộ gốc.</p><textarea class="o" id="chep" aria-label="Bảng số dạng chữ" spellcheck="false">${esc(JSON.stringify(khac))}</textarea><div class="hangnut" style="margin-top:10px"><button class="nut" id="nutchep">Chép</button><button class="nut" id="nutnap">Dùng bảng số trong ô</button></div></section></div>
    <aside class="doi" id="doi">${veDoi()}</aside></div>`;
  function veDoi() {
    const n = Object.keys(khac).filter((k) => k !== 'rieng').length, r = Object.keys(khac.rieng || {}).length;
    const nut = `<div class="hangnut"><button class="nut nho" id="ht" ${ql.length ? '' : 'disabled'}>Hoàn tác</button><button class="nut nho" id="ll" ${lam.length ? '' : 'disabled'}>Làm lại</button><button class="nut nho" id="vegoc" ${n + r ? '' : 'disabled'}>Về bộ số gốc</button></div>`;
    const v = vuaDoi;
    return `<section class="khung"><h2>Vừa đổi gì</h2>${v ? `<p style="margin:6px 0">${esc(v.ten)}</p><p class="phu">${v.dv ? `${v.dv} món đổi giá trị. ` : ''}${v.dm ? `${v.dm} món đổi giá NPC bán. ` : ''}${v.ds.length ? '' : 'Không món nào đổi giá.'}</p>${v.ho ? `<p class="canh">${v.ho} món đang bị hở giá${v.hoT !== v.ho ? `, trước đó là ${v.hoT}` : ''}.</p>` : '<p class="co tot">Không món nào bị hở giá.</p>'}<ol style="margin-top:8px">${v.ds.slice(0, 7).map((x) => `<li><button data-mon="${x.id}"><span><b>${esc(K.M[x.id].ten)}</b><br><small class="phu">${x.k}</small></span><span>${so(x.a)} → ${so(x.b)}</span></button></li>`).join('')}</ol>${v.ds.length > 7 ? `<p class="phu">và ${v.ds.length - 7} món khác.</p>` : ''}` : '<p class="phu" style="margin:6px 0 0">Kéo một số bất kỳ, các món bị ảnh hưởng hiện ở đây.</p>'}</section>
    <section class="khung"><p class="phu" style="margin-bottom:10px">${n + r ? `Đang khác bộ gốc: ${n} số chung, ${r} món riêng.` : 'Đang dùng bộ số gốc.'}</p>${nut}</section>
    <section class="khung"><h3>Các mốc lúc này</h3>${mocNho()}</section>`;
  }
  const mocGap7 = (ten, xs, donVi, dich) => [ten, 1 / xs, donVi, dich, `khoảng ${dich}`, dich * .9, dich * 1.1];
  const MOC = () => [
    ['Chết mất bộ đồ cấp 4', T.go, 'trận rẻ mới gỡ lại', 4, 'khoảng 4', 3.4, 4.6], ['Giá món sưu tầm bậc 7', T.mon7Tran, 'trận rẻ', 10, 'khoảng 10', 8.5, 11.5],
    ['Sống sót map khó', T.khoTran, 'trận rẻ', 4.5, '4 đến 5', 4, 5],
    mocGap7('Gặp bậc 7 ở map dễ', T.re.co7, 'trận rút thành công', MOC_HOM.tranRe),
    mocGap7('Gặp bậc 7 ở map khó', T.kho.co7, 'trận rút thành công', MOC_HOM.tranKho),
    mocGap7('Gặp bậc 7 trong hòm cấp 7', T.hom[6].co7, 'hòm cấp 7 thường', MOC_HOM.hom7),
  ];
  const mocNho = () => `<div class="kv" style="margin-top:8px">${MOC().map((m) => { const d = m[1] >= m[5] && m[1] <= m[6]; return `<span class="co ${d ? 'tot' : 'do'}">${d ? '✓' : '!'}</span><span>${m[0]}</span><b>${so(m[1], 1)}</b>`; }).join('')}</div>`;
  const PHAN = [['st', 'Đồ sưu tầm trong hòm', 'nhat'], ['chung', 'Vật liệu, tiền, bản vẽ trong hòm', 'mua'], ['xac', 'Đồ từ xác lính', 'che']];
  const veTran = (t, x, p) => `<section class="khung"><h2>${t}</h2><p class="phu">${p}</p><div class="thanh" role="img" aria-label="${PHAN.map(([k, n]) => `${n} ${so(x[k] / x.thu * 100)}%`).join(', ')}">${PHAN.map(([k, n, c]) => `<i title="${n}: ${so(x[k])}" style="width:${x[k] / x.thu * 100}%;background:var(--${c})"></i>`).join('')}</div><div class="kv">${PHAN.map(([k, n, c]) => `<i class="cham" style="background:var(--${c})"></i><span>${n}</span><b>${so(x[k])} (${so(x[k] / x.thu * 100)}%)</b>`).join('')}<span></span><span>Tiền đạn, thuốc, sửa đồ</span><b>−${so(x.chi)}</b><span></span><b>Còn lời</b><b>${so(x.lai)}</b></div></section>`;
  V.thu = () => {
    const gop = (t) => t.hom.map((n, i) => n ? `${so(n, 1)} hòm cấp ${i + 1}` : null).filter(Boolean).join(', ');
    return `<div class="moc">${MOC().map((m) => { const d = m[1] >= m[5] && m[1] <= m[6]; return `<div class="khung"><h3>${m[0]}</h3><strong>${so(m[1], 1)}</strong><p class="phu">${m[2]}</p><p class="co ${d ? 'tot' : 'do'}">${d ? '✓ Đúng mốc' : '! Lệch mốc'}: bạn chốt ${m[4]}</p></div>`; }).join('')}</div>
    <div class="hai">${veTran('Một trận đồ rẻ', T.re, `Mở ${gop(S.tranRe)}, lục ${so(S.tranRe.linh)} xác lính, sống sót.`)}${veTran('Một trận map khó, đồ cấp 4', T.kho, `Mở ${gop(S.tranKho)}, lục ${so(S.tranKho.linh)} xác lính, sống sót. Đi 10 trận sống ${so(S.song / 10, 1)} thì trung bình mỗi trận ${T.khoTB >= 0 ? 'lời' : 'lỗ'} bằng ${so(Math.abs(T.khoTB), 1)} trận rẻ.`)}</div>
    <div class="hai"><section class="khung"><h2>${K.loi.length ? `${K.loi.length} món bị hở giá` : 'Không món nào bị hở giá'}</h2><p class="phu">Hở giá là chỉ dùng tiền mua, chế, tháo rồi bán lại mà có lãi. Còn món đỏ thì chưa đưa bảng số vào game chính.</p><div class="ds-loi">${K.loi.slice(0, 40).map((x) => `<button data-mon="${x.id}"><span><b>${esc(K.M[x.id].ten)}</b><br><small class="canh">${LT[x.kieu]}</small></span><span class="canh">lãi ${so(x.lai, 1)}</span></button>`).join('')}</div>${K.loi.length > 40 ? `<p class="phu">và ${K.loi.length - 40} món khác, xem ở Bảng giá, lọc Món bị hở giá.</p>` : ''}
      ${K.nhac.filter((x) => x.kieu === 'dat').length ? `<h3 style="margin-top:16px">Chế gần bằng hoặc đắt hơn mua</h3><div class="ds-loi">${K.nhac.filter((x) => x.kieu === 'dat').slice(0, 15).map((x) => `<button data-mon="${x.id}"><b>${esc(K.M[x.id].ten)}</b><span class="nhe">rẻ hơn ${so(x.re * 100)}%</span></button>`).join('')}</div>` : ''}</section>
    <section class="khung"><h2>Một hòm đáng bao nhiêu</h2><p class="phu">Tính trung bình khi mở rất nhiều hòm.</p><table style="margin-top:8px"><thead><tr><th>Hòm</th><th>Số món</th><th>Đáng</th><th>Có món bậc 7</th></tr></thead><tbody>${T.hom.map((h, i) => `<tr><td>Cấp ${i + 1}</td><td>${so(S.lan[i], 1)}</td><td>${so(h.st + h.chung)}</td><td>${h.co7 ? '1 trong ' + so(1 / h.co7) : 'không'}</td></tr>`).join('')}</tbody></table></section></div>`;
  };
  V.duyet = () => {
    const R = K.R, t = (id) => esc(K.M[id].ten), gd = (f) => { const v = MON.filter(f).map((m) => R[m.id].mua); return `${so(Math.min(...v))} đến ${so(Math.max(...v))}`; };
    const nen = MON.filter((m) => m.thao && R[m.id].thaoV > R[m.id].v), trong = MON.filter((m) => K.nhac.some((x) => x.id === m.id && x.kieu === 'nguon'));
    const mh = { vukhi: ['Súng tầm rẻ, phụ kiện rẻ, đạn cấp 1 và 2, đồ ném tự chế, rìu nhỏ', 'Súng tầm vừa, bản vẽ súng rẻ, đạn cấp 3 và 4, đồ ném quân dụng, xẻng gấp', 'Súng đắt, bản vẽ súng tầm vừa, kính ngắm xa, đạn cấp 5'], trangbi: ['Giáp, mũ, balo, túi, bộ sửa cấp 1 và 2', 'Cấp 3 và 4', 'Cấp 5, balo bậc 6'], yte: ['Đồ bậc 1 và 2', 'Bậc 3, có ống tiêm nhanh và ống tăng sức', 'Bậc 4 và 5'], nhuyeupham: ['Đồ ăn, nước bậc 1 và 2', 'Bậc 3', 'Bậc 4, là bậc cao nhất của nhóm này'], vatlieu: ['Vật liệu bậc 1 và 2', 'Bậc 3 và 4', 'Bậc 5. Bậc 6 không bán'] };
    const B = [
      ['Giá đồ sưu tầm theo bậc', `Trung bình từ bậc 1 đến bậc 7: ${T.stB.map((x) => so(Math.round(x))).join(', ')}. Món nặng nhỉnh hơn một chút.`],
      ['Giá bộ đồ cấp 4', `Tổng ${so(T.bo4.tong)}: giáp ${so(T.bo4.giap)}, mũ ${so(T.bo4.mu)}, balo ${so(T.bo4.balo)}, túi ${so(T.bo4.tui)}, súng ${so(T.bo4.sung)}, 120 viên đạn ${so(T.bo4.dan)}, thuốc và đồ ăn ${so(T.bo4.yte)}.`],
      ['Giá mua 20 khẩu súng', `Súng lục ${gd((m) => m.kg0 === 'pistol')}, tiểu liên ${gd((m) => m.kg0 === 'smg')}, súng săn ${gd((m) => m.kg0 === 'shotgun')}, súng trường ${gd((m) => m.kg0 === 'rifle')}, bắn tỉa ${gd((m) => m.kg0 === 'sniper')}, súng máy ${gd((m) => m.kg0 === 'mg')}.`],
      ['NPC bán đủ từ cấp 1 đến cấp 5', `<p style="margin-bottom:10px">Tuán chốt: NPC nào cũng bán đủ cấp 1 đến 5 của nhóm hàng mình. Hàng mở dần theo ba mức quan hệ đã chốt từ trước:</p><div class="cuon"><table><thead><tr><th class="trai">NPC</th>${MUC.slice(1).map((x) => `<th class="trai">${x}</th>`).join('')}</tr></thead><tbody>${Object.entries(mh).map(([k, v]) => `<tr><td><b>${NPC[k]}</b></td>${v.map((x) => `<td class="trai">${x}</td>`).join('')}</tr>`).join('')}</tbody></table></div>`],
      ['Bản vẽ súng lấy ở đâu', 'NPC vũ khí bán bản vẽ súng rẻ và súng tầm vừa. Bản vẽ súng đắt chỉ có từ hòm, xác lính và nhiệm vụ.'],
      ['Món được chế rẻ hẳn', `${MON.filter((m) => m.che?.re === 'nhieu' && m.id !== 'M9').map((m) => t(m.id)).join(', ')}. Các món còn lại chế rẻ hơn mua khoảng một phần tư.`],
      ['Món nên tháo hơn bán', `${nen.map((m) => t(m.id)).join(', ')}. Phần lớn là món làm từ đúng một chất, nhìn là đoán được.`],
      ['Đồ cấp 6 và bậc 7 chế từ gì', 'Giáp, mũ, đạn, bộ sửa cấp 6 và balo bậc 6, 7 đều cần sợi carbon hoặc hợp kim đặc chủng. NPC không bán hai thứ này, chỉ nhặt hoặc tháo mới có.'],
['Đồ ném tự chế', `Tuán chốt: NPC có bán, nhưng đắt để tự chế mới lợi. ${['NM1', 'NM3', 'NM5', 'NM7'].map((id) => `${t(id)} mua ${so(R[id].mua)}, chế ${so(R[id].phi)}`).join('; ')}.`],
      ['Bếp nấu sáu món', `${MON.filter((m) => m.che?.ban === 'bep').map((m) => t(m.id)).join(', ')}. Đồ ăn khác mua hoặc nhặt.`],
      ['Tỷ lệ đồ trong hòm', `Bảng demo cho bảy cấp. Hòm cấp 7 thường có khoảng 1 trong ${so(1 / T.hom[6].co7)} cơ hội gặp món bậc 7. Với hòm cấp 7 có thẻ, tỷ lệ là ${so(T.hom[6].co7CoThe * 100, 2)}% vì có một món sưu tầm bảo đảm.`],
      ['Một người mở được mấy hòm', 'Bộ số gốc mô phỏng 4 hòm thường trên map dễ, một hòm cấp 4 và một hòm cấp 5 trên map khó. Tỷ lệ thay đổi theo số hòm, cấp hòm và thẻ mà người chơi gặp trong trận.'],
      ['Xương', `Tuán chốt: chỉ bán hoặc dùng chế đồ, không tháo. Mình tạm cho xương vào công thức ${MON.filter((m) => m.che?.can.some(([x]) => x === 'Q2')).map((m) => t(m.id)).join(' và ')}.`],
    ];
const TR = [['Đồ cấp 7 lấy ở đâu', `${trong.length} món: ${trong.map((m) => t(m.id)).join(', ')}. Tuán dặn cứ để đấy.`], ['Công thức rương kho', 'Đã chốt rương 15 và 30 ô. Vật liệu và giá cụ thể để sau.']];
    return `<section class="khung" style="max-width:1000px"><div class="duyet"><h2>Đã chốt làm bản thử, 26/12/2026</h2><p class="phu" style="margin:4px 0 14px">Mọi số đều là số tạm, kéo được ở phần Chỉnh số, và số ở đây đổi theo.</p>${B.map((b, i) => `<article><b>E${i + 1}</b><div><h3>${b[0]}</h3>${b[1].startsWith('<') ? b[1] : `<p>${b[1]}</p>`}</div></article>`).join('')}<h2 style="margin-top:28px">Để sau</h2>${TR.map((b, i) => `<article><b>${['T1', 'T3'][i]}</b><div><h3>${b[0]}</h3><p>${b[1]}</p></div></article>`).join('')}</div></section>`;
  };

  // ---------- vẽ và sự kiện ----------
  function veTrangThai() {
    $('#the').innerHTML = TRANG.map(([k, t]) => `<button data-trang="${k}" id="tr-${k}" ${k === ST.trang ? 'aria-current="page"' : ''}>${t}</button>`).join('');
    $('#trangthai').innerHTML = `<span class="co ${K.loi.length ? 'do' : 'tot'}">${K.loi.length ? `! ${K.loi.length} món hở giá` : '✓ Giá kín'}</span><span>${Object.keys(khac).length ? luuT : 'Bộ số gốc'}</span>`;
  }
  function ve() {
    const f = document.activeElement?.id, cu = $('#ds')?.scrollTop, dc = $('.cuon')?.scrollLeft;
    veTrangThai(); $('#than').innerHTML = V[ST.trang]();
    if (ST.trang === 'mang') { veDS(); if (cu) $('#ds').scrollTop = cu; requestAnimationFrame(noi); }
    if (dc && $('.cuon')) $('.cuon').scrollLeft = dc;
    if (f) { const e = document.getElementById(f); if (e) e.focus({ preventScroll: true }); }
  }
  const bao = (t) => { const e = $('#bao'); e.textContent = t; e.hidden = false; clearTimeout(bao.h); bao.h = setTimeout(() => { e.hidden = true; }, 3500); };
  function moMon(id) { const sang = ST.trang !== 'mang'; ST.mon = id; ST.trang = 'mang'; if (sang || !ST.tim) ST.nhom = K.M[id].nhom; ve(); if (sang) scrollTo(0, 0); else if (innerWidth < 900) $('#mang').scrollIntoView({ block: 'start' }); $('#ds [aria-current]')?.scrollIntoView({ block: 'nearest' }); }
  document.addEventListener('click', (e) => {
    const b = e.target.closest('button'); if (!b) return; const d = b.dataset;
    if (d.trang) { ST.trang = d.trang; ve(); scrollTo(0, 0); $('#tr-' + d.trang).focus({ preventScroll: true }); }
    else if (d.mon) moMon(d.mon);
    else if (d.nhom) { ST.bNhom = d.nhom; ST.bTim = ''; ST.bLoc = 'moi'; ST.trang = 'bang'; ve(); scrollTo(0, 0); }
    else if (d.ve) { chinhSo(d.ve, lay(GOC, d.ve), `Về số gốc: ${TENSO[d.ve]}`); ve(); }
    else if (b.id === 'toancanh') { ST.mon = null; ve(); }
    else if (b.id === 'mosua') { ST.mo = !ST.mo; ve(); }
    else if (b.id === 'smgoc') { const m = chep(khac); delete m.rieng[ST.mon]; if (!Object.keys(m.rieng).length) delete m.rieng; doi(m, `${K.M[ST.mon].ten}: về công thức chung`); ve(); }
    else if (b.id === 'ht') lui(ql, lam, 'Hoàn tác'); else if (b.id === 'll') lui(lam, ql, 'Làm lại');
    else if (b.id === 'vegoc') { doi({}, 'Về bộ số gốc'); ve(); bao('Đã về bộ số gốc. Bấm Hoàn tác nếu muốn lấy lại.'); }
    else if (b.id === 'nutchep') { const o = $('#chep'); o.select(); (navigator.clipboard?.writeText(o.value) || Promise.reject()).then(() => bao('Đã chép bảng số.'), () => bao('Chưa chép được. Chữ đã được bôi đen, bạn bấm Ctrl C.')); }
    else if (b.id === 'nutnap') { try { const m = loc(JSON.parse($('#chep').value)); doi(m, 'Dùng bảng số dán vào'); ve(); bao('Đã dùng bảng số trong ô.'); } catch { bao('Chữ trong ô không phải bảng số. Chép lại trọn vẹn từ dấu { tới dấu }.'); } }
  });
  let khung = 0;
  document.addEventListener('input', (e) => {
    const t = e.target;
    if (t.id === 'tim') { ST.tim = t.value; veDS(); }
    else if (t.id === 'btim') { ST.bTim = t.value; ve(); const x = $('#btim'); x.setSelectionRange?.(x.value.length, x.value.length); }
    else if (t.type === 'range' && t.dataset.so) { const n = document.getElementById(t.id.slice(0, -2)); if (n) n.value = t.value; }
  });
  document.addEventListener('change', (e) => {
    const t = e.target, d = t.dataset, v = t.value === '' ? NaN : Number(t.value);
    if (t.id === 'nhom') { ST.nhom = t.value; ST.tim = ''; $('#tim').value = ''; veDS(); }
    else if (t.id === 'bnhom') { ST.bNhom = t.value; ST.bTim = ''; ve(); } else if (t.id === 'bloc') { ST.bLoc = t.value; ve(); }
    else if (d.so) { if (Number.isFinite(v) && v >= 0) { const [a, i, b] = d.so.split('.'), cu = lay(S, d.so); chinhSo(d.so, v, `${TENSO[d.so] || (a === 'hom' ? `Hòm cấp ${+i + 1}, bậc ${+b + 1}` : `Hòm cấp ${+i + 1}, số món`)}: ${so(cu, 2)} → ${so(v, 2)}`); } else bao('Cần một số từ 0 trở lên.'); ve(); }
    else if (d.gia) { chinhMon(d.gia, 'v', Number.isFinite(v) && v >= 0 ? v : null, `${K.M[d.gia].ten}: giá trị`); ve(); }
    else if (d.sm) {
      const m = K.M[ST.mon], r = K.R[ST.mon];
      if (d.i != null) { const cur = d.sm === 'che' ? r.che.can : r.thao, ds = (d.sm === 'che' ? m.che.can : m.thao).map(([x]) => cur.find((q) => q[0] === x)?.[1] ?? 0); ds[d.i] = Math.max(0, Math.round(v || 0)); chinhMon(m.id, d.sm, ds, `${m.ten}: ${d.sm === 'che' ? 'công thức chế' : 'vật liệu tháo ra'}`); }
      else chinhMon(m.id, d.sm, Number.isFinite(v) && v >= 0 ? v : null, `${m.ten}: ${{ v: 'giá trị', mua: 'NPC bán', npc: 'mức mở hàng' }[d.sm]}`);
      ve();
    }
  });
  document.addEventListener('keydown', (e) => { if ((e.ctrlKey || e.metaKey) && !/INPUT|TEXTAREA/.test(e.target.tagName) && e.key.toLowerCase() === 'z') { e.preventDefault(); e.shiftKey ? lui(lam, ql, 'Làm lại') : lui(ql, lam, 'Hoàn tác'); } });
  addEventListener('resize', () => { cancelAnimationFrame(khung); khung = requestAnimationFrame(noi); });
  document.fonts?.ready.then(noi);
  ve(); moKho();
}
