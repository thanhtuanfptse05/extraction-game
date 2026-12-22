// Dữ liệu mẫu và mảnh màn dùng chung giữa các bản vẽ (số chỉ là ví dụ).
// ---------- dữ liệu mẫu (số chỉ là ví dụ) ----------
function sampleEq() {
  return {
    head: { ic: "helmet4", t: 4, badge: true, du: "32/40" },
    armor: { ic: "armor4", t: 4, badge: true, du: "55/60", sel: true },
    rig: { ic: "rig5", t: 5, pc: 3 },
    pack: { ic: "pack30", t: 3 },
    melee: { ic: "knife", t: 1, isz: 60 },
    gun1: { ic: "rifle", wide: true, du: "24/30", isz: 120 },
  };
}
function sampleItems() {
  return [
    { ic: "ammo_rifle", t: 4, badge: true, n: 120 }, { ic: "ammo_rifle", t: 3, badge: true, n: 60 }, { ic: "ammo_rifle", t: 5, badge: true, n: 30 },
    { ic: "ammo_pistol", t: 2, badge: true, n: 45 }, { ic: "med_Gauze", t: 2 }, { ic: "med_Splint", t: 2 }, { ic: "med_Painkillers", t: 1 },
    { ic: "med_FirstAidPouch", t: 1 }, { ic: "repairA", t: 4, badge: true }, { ic: "armor2", t: 2, badge: true, du: "40/40" },
    { ic: "pistol" }, { ic: "can", t: 1 }, { ic: "water", t: 1 }, { ic: "energy", t: 2 },
  ];
}
const sampleSafe = () => [{ ic: "ammo_rifle", t: 5, badge: true, n: 60 }, { ic: "repairH", t: 2, badge: true }];

function armorInfo(w) {
  return infoPanel({
    w, ic: "armor4", t: 4, name: NM("armor", 4),
    sub: LANG === "vi" ? "Giáp thân · che thân, tay và chân" : "Body armor · covers torso, arms and legs",
    rows: [
      [L("tier"), tierBadge(4)],
      [L("dur"), `<span style="display:flex;align-items:center;gap:8px">${bar(92, "#5bbf62", { thin: true, style: "width:70px;flex:none" })}55 / 60</span>`],
      [L("durMax"), LANG === "vi" ? "60 (mới: 70)" : "60 (new: 70)"],
      [L("wt"), "8,5 kg"], [L("value"), "1.250"],
    ],
    acts: btn(L("unequip"), "sec") + btn(L("drop"), "dan"),
  });
}
function dropPanel(w, h, ok, compact) {
  return `<div class="panel" style="width:${w}px;${h ? `height:${h}px;` : ""}display:flex;flex-direction:column">
    <div class="ph">${L("dropChest")}</div>
    <div class="dropzone ${ok ? "ok" : ""}" style="flex:1">
      <svg style="width:${compact ? 44 : 64}px;height:${compact ? 44 : 64}px;opacity:.85"><use href="#g-dropbox"/></svg>
      <b>${L("dropHint")}</b>${compact ? "" : `<span class="hint" style="max-width:260px">${L("dropNote")}</span>`}
    </div>
  </div>`;
}
// Hàng ngăn dùng nhanh (D-084..D-087): một thanh khung kem liền, mọi ngăn giống hệt nhau (Tuán 20/12:
// "toàn bộ phải có màu giống nhau"). 4 ngăn cố định (phím 4..7); túi đeo ngực nối thêm ngăn vào cùng thanh
// (phím 8, 9, 0), không khay riêng, không màu riêng. o.pouches: mảng món của ngăn túi (null = không đeo túi).
const QKEYS = ["4", "5", "6", "7", "8", "9", "0"];
function quickBar(style, o = {}) {
  const fixed = o.fixed || [{ ic: "med_Gauze", t: 2 }, { ic: "med_FirstAidPouch", t: 3 }, { ic: "water", t: 1 }, null];
  const pouches = o.pouches === undefined ? [{ ic: "ammo_rifle", t: 4, badge: true, n: 60 }, null, { ic: "med_Painkillers", t: 2 }] : o.pouches;
  const sz = o.size || 54;
  const one = (it, i) => cell(Object.assign({ w: sz, h: sz, k: QKEYS[i] }, it || { empty: true }, o.cellExtra ? o.cellExtra(i) : {}));
  const all = fixed.concat(pouches || []);
  return `<div class="quick" style="${style || ""}"><div class="qbar">${all.map((it, i) => one(it, i)).join("")}</div></div>`;
}

// Bảng giữa khi chọn túi đeo ngực đang đeo. o.locked: Cởi ra và Vứt bị khóa vì đồ ở ngăn thừa không vừa balo (D-087 T7).
function rigInfo(w, o = {}) {
  const ic = o.ic || "rig5", t = o.t || 5, n = o.pouches || 3;
  return infoPanel({
    w, ic, t, isz: 110, name: NM(ic), sub: L("rigKind", { n }),
    rows: [[L("rank"), tierBadge(t)], [L("pouches"), String(n)], [L("wt"), o.kg || "1,1 kg"], [L("value"), o.value || "420"]],
    acts: btn(L("unequip"), o.locked ? "dis" : "sec") + btn(L("drop"), o.locked ? "dis" : "dan"),
    extra: o.locked ? `<div class="why"><svg><use href="#g-no"/></svg><span>${L("rigFit")}</span></div>` : "",
  });
}

// ---------- Khung ba cột (Tuán chọn phương án A ngày 20/12; cột 1 theo hình Tuán vẽ) ----------
// Cột 1: trang bị mặc trên người. Cột 2: túi ngực (ngăn dùng nhanh), balo, ô an toàn. Cột 3: vật chứa đang mở hoặc chỗ vứt.
const U7 = 110;                // ô vuông ở cột 1
const GUN7 = 2 * U7 + 6;       // ô súng 226 × 110: rộng bằng hai ô vuông
const COL1W = 3 * U7 + 12 + 28; // 370: ba cột ô và đệm bảng
const COL2W = 474;              // ô chứa 100 + 12 + lưới 5 cột (334) + đệm
const COL3W = 420;
const SAFE_SVG = `<svg viewBox="0 0 48 36" style="width:52px;height:40px"><rect x="3" y="8" width="42" height="26" rx="6" fill="#6a6055"/><rect x="17" y="2" width="14" height="9" rx="3" fill="none" stroke="#6a6055" stroke-width="3"/><rect x="20" y="17" width="8" height="8" rx="2" fill="#f6e3a6"/></svg>`;

// Ô trang bị: trống thì ghi tên ô và hình mờ của món hợp ô.
function eqCell(key, it, w, h, sil, isz, ish, extra) {
  if (!it) return cell(Object.assign({ empty: true, lab: L(key), w, h, sil, isz: isz || Math.round(Math.min(w, h) * 0.62), ish }, extra || {}));
  return cell(Object.assign({ w, h, lab: L(key), isz: isz || Math.round(Math.min(w, h) * 0.78), ish }, it, extra || {}));
}
// Cột 1 theo hình Tuán vẽ: mũ trên giáp ở giữa; súng 1 với dao bên phải; súng 2 dưới súng 1.
function col1(eq, o = {}) {
  const sq = (k, sil) => `<div style="grid-area:${k}">${eqCell(k, eq[k], U7, U7, sil, eq[k] ? (k === "melee" ? 96 : 88) : 66)}</div>`;
  const gun = (k) => `<div style="grid-area:${k}">${eqCell(k, eq[k], GUN7, U7, "rifle", eq[k] ? 196 : 170, eq[k] ? 88 : 80)}</div>`;
  const w = o.weight || ["medium", "31,4", "45", 70];
  const inner = `<div class="ph">${L("equip")}</div>
    <div class="eq7">${sq("head", "helmet4")}${sq("armor", "armor4")}${gun("gun1")}${sq("melee", "knife")}${gun("gun2")}</div>`;
  if (o.inner) return inner;
  return `<div class="panel" style="width:${COL1W}px;display:flex;flex-direction:column;${o.style || ""}">
    ${inner}
    ${o.noWeight ? "" : `<div style="margin-top:auto;padding-top:14px">${weightRow(w[0], w[1], w[2], w[3])}</div>`}
  </div>`;
}
// Ngăn dùng nhanh trong cột 2: mọi ngăn cùng một ô trắng; hàng trên 4 ngăn cố định (4..7), hàng dưới ngăn của túi (8, 9, 0).
const FIXED_Q = () => [{ ic: "med_Gauze", t: 2 }, { ic: "med_FirstAidPouch", t: 3 }, { ic: "water", t: 1 }, null];
const RIG_POUCHES = () => [{ ic: "ammo_rifle", t: 4, badge: true, n: 60 }, null, { ic: "med_Painkillers", t: 2 }];
function pouchGrid(fixed, pouches, extra) {
  const all = fixed.concat(pouches || []);
  return `<div class="grid qgrid" style="grid-template-columns:repeat(4,62px)">${all.map((it, i) => cell(Object.assign({ k: QKEYS[i] }, it || { empty: true }, extra ? extra(i) : {}))).join("")}</div>`;
}
// Cột 2. o.rig: món túi ngực (undefined = túi lớn 3 ngăn, null = không đeo). o.pack: món balo (undefined = balo 20 ô, null = không có).
function col2(o = {}) {
  const rig = o.rig === undefined ? { ic: "rig5", t: 5, pc: 3 } : o.rig;
  const pouches = o.pouches !== undefined ? o.pouches : rig ? RIG_POUCHES().slice(0, rig.pc || 3) : null;
  const fixed = o.fixed || FIXED_Q();
  const all = fixed.concat(pouches || []);
  const qUsed = all.filter(Boolean).length;
  const pack = o.pack === undefined ? { ic: "pack30", t: 3 } : o.pack;
  const items = o.items || sampleItems();
  const total = o.total || (pack ? 20 : 6);
  const used = o.used != null ? o.used : items.filter(Boolean).length;
  const bw = o.box || 100, cols = o.cols || 5; // điện thoại: ô chứa 62 và lưới 4 cột
  const rigSec = `<div class="sec7"><div class="ph">${L("rig")} <span>${L("pouchSlots", { n: qUsed, m: all.length })}</span></div>
      <div class="srow7"><div class="box7" style="width:${bw}px">${eqCell("rig", rig, bw, bw, "rig3", rig ? Math.round(bw * 0.8) : Math.round(bw * 0.64), null, o.rigCell)}</div>${pouchGrid(fixed, pouches, o.qExtra)}</div></div>`;
  const packSec = `<div class="sec7"><div class="ph">${L("backpack")} <span>${L("slots", { n: used, m: total })}</span></div>
      <div class="srow7"><div class="box7" style="width:${bw}px">${eqCell("pack", pack, bw, bw, "pack30", pack ? Math.round(bw * 0.82) : Math.round(bw * 0.64), null, o.packCell)}</div>${grid(items, total, cols)}</div></div>`;
  const safe = o.safe || sampleSafe();
  const safeSec = `<div class="sec7"><div class="ph">${L("safe")} <span>${L("safeNote")}</span></div>
      <div class="srow7"><div class="safeic" style="width:${bw}px">${bw < 100 ? "" : SAFE_SVG}</div><div class="eqrow">${cell(safe[0] || { empty: true })}${cell(safe[1] || { empty: true })}</div></div></div>`;
  const parts = { rig: rigSec, pack: packSec, safe: safeSec };
  const show = o.only ? o.only.split(",") : ["rig", "pack", "safe"];
  if (o.inner) return show.map((k) => parts[k]).join("");
  return `<div class="panel" style="width:${o.w || COL2W}px;${o.style || ""}">${show.map((k) => parts[k]).join("")}</div>`;
}
// Thẻ món: mở cạnh ô vừa chọn thay cho bảng giữa cũ (bảng giữa không còn chỗ trong khung ba cột).
// o.arrow: "left" (thẻ bên phải ô) hoặc "right" (thẻ bên trái ô); o.at: độ cao mũi nhọn trong thẻ.
function itemCard(o) {
  const head = cell(Object.assign({ ic: o.ic, t: o.t, badge: o.badge, n: o.n, du: o.du, duState: o.duState }, o.cellOpt || {}));
  return `<div class="panel card7 ${o.arrow ? "ar-" + o.arrow : ""}" style="${o.x != null ? `position:absolute;left:${o.x}px;top:${o.y}px;` : "position:relative;"}width:${o.w || 296}px;--at:${o.at || 34}px;${o.style || ""}">
    <div style="display:flex;gap:10px;align-items:center">${head}
      <div style="min-width:0"><div class="str" style="font:800 18px/1.15 Kanit;color:#fff">${o.name}</div><div class="hint">${o.sub || ""}</div></div></div>
    ${(o.rows || []).length ? `<div style="margin-top:8px">${o.rows.map((r) => `<div class="kv"><span>${r[0]}</span><b>${r[1]}</b></div>`).join("")}</div>` : ""}
    ${o.extra || ""}
    ${o.acts ? `<div class="acts">${o.acts}</div>` : ""}
    ${o.after || ""}
  </div>`;
}
function armorCard(x, y, o = {}) {
  return itemCard(Object.assign({
    x, y, arrow: "left", ic: "armor4", t: 4, badge: true, du: "55/60", name: NM("armor", 4),
    sub: LANG === "vi" ? "Giáp thân · che thân, tay và chân" : "Body armor · covers torso, arms and legs",
    rows: [
      [L("tier"), tierBadge(4)],
      [L("dur"), `<span style="display:flex;align-items:center;gap:8px">${bar(92, "#5bbf62", { thin: true, style: "width:64px;flex:none" })}55 / 60</span>`],
      [L("durMax"), LANG === "vi" ? "60 (mới: 70)" : "60 (new: 70)"],
      [L("wt"), LANG === "vi" ? "8,5 kg" : "8.5 kg"], [L("value"), LANG === "vi" ? "1.250" : "1,250"],
    ],
    acts: btn(L("unequip"), "sec") + btn(L("drop"), "dan"),
  }, o));
}
// Bản túi đồ ba cột đầy đủ trên màn 1600 × 900. o.c3: html cột 3; o.card: html thẻ món.
const COLS_LEFT = (1600 - (COL1W + COL2W + COL3W + 28)) / 2; // 154
function threeCols(o = {}) {
  return `<div class="cols" style="left:${COLS_LEFT}px;top:${o.top ?? 100}px">
    ${col1(o.eq || sampleEq7(), o.c1 || {})}
    ${col2(o.c2 || {})}
    ${o.c3 || dropPanel(COL3W)}
  </div>${o.card || ""}`;
}
function sampleEq7() {
  return {
    head: { ic: "helmet4", t: 4, badge: true, du: "32/40" },
    armor: { ic: "armor4", t: 4, badge: true, du: "55/60" },
    melee: { ic: "knife", t: 1 },
    gun1: { ic: "rifle", wide: true, du: "24/30" },
  };
}
function keyRow7() {
  return `<div class="hudtxt" style="position:absolute;left:${COLS_LEFT}px;bottom:30px;display:flex;gap:22px;font:600 13px/1 Kanit">
   <span style="display:flex;align-items:center;gap:8px">${kc(LANG === "vi" ? "Kéo" : "Drag", true)} ${LANG === "vi" ? "chuyển đồ" : "move"}</span>
   <span style="display:flex;align-items:center;gap:8px">${kc(LANG === "vi" ? "Nhấp đúp" : "Double-click", true)} ${LANG === "vi" ? "chuyển nhanh" : "quick move"}</span>
   <span style="display:flex;align-items:center;gap:8px">${kc("Ctrl", true)}+${kc(LANG === "vi" ? "Kéo" : "Drag", true)} ${LANG === "vi" ? "tách chồng" : "split"}</span>
   <span style="display:flex;align-items:center;gap:8px">${kc("4", true)} … ${kc("0", true)} ${LANG === "vi" ? "dùng món trong ngăn" : "use pouch item"}</span>
  </div>`;
}

function gauzeCard(x, y, o = {}) {
  return itemCard(Object.assign({
    x, y, arrow: "left", ic: "med_Gauze", t: 2, name: NM("med_Gauze"),
    sub: LANG === "vi" ? "Đồ y tế · chữa chảy máu" : "Medical · stops bleeding",
    rows: [[L("rank"), tierBadge(2)], [LANG === "vi" ? "Thời gian dùng" : "Use time", "3 s"], [L("wt"), LANG === "vi" ? "0,1 kg" : "0.1 kg"]],
    acts: btn(L("use"), "ok") + btn(L("drop"), "dan"),
  }, o));
}
// Thẻ món của túi đeo ngực đang đeo. o.locked: Cởi ra và Vứt bị khóa vì đồ ở ngăn thừa không vừa balo (D-087 T7).
function rigCard(o = {}) {
  const ic = o.ic || "rig5", t = o.t || 5, n = o.pouches || 3;
  return itemCard(Object.assign({
    ic, t, cellOpt: { pc: n }, name: NM(ic), sub: L("rigKind", { n }),
    rows: [[L("rank"), tierBadge(t)], [L("pouches"), String(n)], [L("wt"), o.kg || (LANG === "vi" ? "1,1 kg" : "1.1 kg")], [L("value"), o.value || "420"]],
    acts: btn(L("unequip"), o.locked ? "dis" : "sec") + btn(L("drop"), o.locked ? "dis" : "dan"),
    extra: o.locked ? `<div class="why"><svg><use href="#g-no"/></svg><span>${L("rigFit")}</span></div>` : "",
  }, o.card || {}));
}

// ---------- Cụm vũ khí và thẻ giáp trên HUD (bản 8, Tuán duyệt 22/12) ----------
const MODE = { vi: { semi: "Một phát", auto: "Liên thanh", burst: "Loạt" }, en: { semi: "Single", auto: "Auto", burst: "Burst" }, de: { semi: "Einzel", auto: "Auto", burst: "Salve" } };
const TXT = { vi: { tier: "Cấp đạn", none: "Không giáp", noHelm: "Không mũ", knife: "Dao mẫu" }, en: { tier: "Ammo tier", none: "No armor", noHelm: "No helmet", knife: "Sample knife" }, de: { tier: "Munition", none: "Keine Weste", noHelm: "Kein Helm", knife: "Messer" } };
// Cụm vũ khí. o: { held: 1|2|3, g1, g2 (icon hoặc null), mag, reserve, t, mode, name, low, st }
function weaponCluster(o) {
  const slot = (n, ic, wide, am) => `<div class="ws ${wide ? "w" : ""} ${o.held === n ? "on" : ""} ${ic ? "" : "none"}"><img src="icons/${ic || (n === 2 ? "smg" : "rifle")}.png">${KEYBOARD ? `<span class="k">${n}</span>` : ""}${am != null && o.held !== n ? `<span class="am">${am}</span>` : ""}</div>`;
  const gun = o.held !== 3;
  return `<div class="wc ${o.st ? "st" : ""}" style="${o.style || ""}">
    <div class="info">
      <div class="col">
        <span class="nm hudtxt">${o.name}</span>
        ${gun ? `<span class="mode"><svg><use href="#${{ semi: "fm-semi", auto: "fm-auto", burst: "fm-burst" }[o.mode]}"/></svg>${MODE[LANG][o.mode]}${KEYBOARD ? kc("B", true) : ""}</span>` : ""}
      </div>
      ${gun ? `<div class="col" style="align-items:center;gap:4px">${tierBadge(o.t, 26)}${KEYBOARD ? kc("T", true) : ""}</div><span class="big ${o.low ? "low" : ""}">${o.mag}<span> / ${o.reserve}</span></span>` : ""}
    </div>
    <div class="wbar">${slot(1, o.g1 === undefined ? "rifle" : o.g1, true, o.am1)}${slot(2, o.g2 === undefined ? "smg" : o.g2, true, o.am2)}${slot(3, "knife", false)}</div>
  </div>`;
}
// Thẻ giáp. o: { ic, t, cur, max } hoặc { none: chữ, ic }
function apill(o) {
  if (o.none) return `<div class="apill none"><img src="icons/${o.ic}.png"><div class="d"><b class="hudtxt">${o.none}</b></div></div>`;
  const p = o.cur / o.max * 100, c = o.cur <= 0 ? "#ff4d4d" : p < 25 ? "#ff9a3c" : "#57c46a";
  return `<div class="apill ${o.cur <= 0 ? "broke" : ""}"><img src="icons/${o.ic}.png">${tierBadge(o.t, 19)}<div class="d"><b style="${o.cur <= 0 ? "color:#d92c2c" : ""}">${o.cur} / ${o.max}</b><i><u style="width:${p}%;background:${c}"></u></i></div><i class="ts2" style="background:${tierColor(o.t)}"></i></div>`;
}
const armorRow = (h, a) => `<div class="ap">${apill(h)}${apill(a)}</div>`;
function statusNew(o, h, a) {
  return statusBlock(o).replace(`<div class="srow"><svg class="si"><use href="#s-hp"/>`, armorRow(h, a) + `<div class="srow"><svg class="si"><use href="#s-hp"/>`);
}
const H4 = { ic: "helmet4", t: 4, cur: 32, max: 40 }, A4 = { ic: "armor4", t: 4, cur: 55, max: 60 };

