// Hàm dựng dùng chung cho bản vẽ GĐ1.6: ô đồ, bảng, nút, thanh, HUD. Số theo bộ khung mẫu C.

// ---------- Bộ màu 7 bậc: ba phương án để Tuán chọn ----------
const TIERSETS = {
  B1: { name: "B1 · Quen thuộc", note: "xám, xanh lá, xanh dương, tím, vàng, cam, đỏ",
        c: ["#a7afb8", "#5bbf62", "#4c9bf0", "#a66bf0", "#f5c518", "#ff8a2a", "#ff3b3b"] },
  B2: { name: "B2 · Lạnh tới nóng, đỉnh vàng kim", note: "xám, ngọc, xanh dương, tím, hồng, cam, vàng kim",
        c: ["#9aa4b1", "#3cc6b4", "#4c8ff0", "#8a6cf0", "#e85bd0", "#ff8a2a", "#ffd23c"] },
  B3: { name: "B3 · Trầm, hợp khung kem", note: "đá, rêu, thép xanh, tím than, đồng, đỏ gạch, vàng kim",
        c: ["#b3ac9f", "#7fa35b", "#4f8fbf", "#8e6bb8", "#c9892e", "#c0473a", "#e5b93a"] },
};
// Bộ Tuán chọn 19/12: trắng, xanh lá, xanh lam, tím, vàng, đỏ, cầu vồng (cấp 7 là dải màu, không chuyển động).
const RAINBOW = ["#ff3b3b", "#ff8a2a", "#f5c518", "#5bbf62", "#4c9bf0", "#a66bf0"];
TIERSETS.T7 = { name: "Bộ màu đã chọn", note: "trắng, xanh lá, xanh lam, tím, vàng, đỏ, cầu vồng (Tuán chọn 19/12)",
  c: ["#ffffff", "#5bbf62", "#4c9bf0", "#a66bf0", "#f5c518", "#ff3b3b", `linear-gradient(90deg,${RAINBOW.join(",")})`] };
let TIER = TIERSETS.T7.c;
const tierColor = (t) => TIER[t - 1];

// ---------- Ảnh món ----------
const IMG = (k) => `icons/${k}.png`;
const SYM = { ammo_pistol: "a-pistol", ammo_smg: "a-smg", ammo_shell: "a-shell", ammo_rifle: "a-rifle", ammo_sniper: "a-sniper", ammo_belt: "a-belt", flash: "i-flash", lamphat: "i-lamphat" };
function icon(k, size, hmax) {
  if (SYM[k]) return `<svg class="ic" style="${size ? `width:${size}px;height:${size}px` : ""}"><use href="#${SYM[k]}"/></svg>`;
  return `<img src="${IMG(k)}" style="${size ? `max-width:${size}px;max-height:${hmax || size}px` : ""}">`;
}

// ---------- Chữ: en (gốc), vi, de (kiểm chữ dài) ----------
const S = {
  vi: {
    equip: "Trang bị", backpack: "Balo", slots: "{n} / {m} ô", safe: "Ô an toàn", safeNote: "Chết vẫn giữ · không chứa trang bị",
    head: "Đội đầu", armor: "Giáp thân", rig: "Túi ngực", pack: "Balo", melee: "Cận chiến", gun1: "Súng 1", gun2: "Súng 2",
    weight: "Trọng lượng", light: "Nhẹ", medium: "Trung bình", heavy: "Nặng", over: "Quá tải",
    dropChest: "Rương đồ rơi", dropHint: "Kéo đồ vào đây để vứt", dropNote: "Đồ vứt ra gom thành một rương ở chỗ bạn đứng. Ai mở balo ở gần cũng thấy.",
    take: "Lấy", takeAll: "Lấy hết", put: "Cất vào", equipBtn: "Mặc", unequip: "Cởi ra", use: "Dùng", split: "Tách", drop: "Vứt", close: "Đóng", cancel: "Hủy",
    tier: "Cấp", rank: "Bậc", dur: "Độ bền", durMax: "Độ bền tối đa", count: "Số lượng", wt: "Trọng lượng", value: "Giá trị",
    pouchSlots: "{n} / {m} ngăn", quick: "Ô dùng nhanh", items: "{n} món", quickFull: "Ngăn dùng nhanh đã đầy", rigFit: "Balo không đủ ô trống cho đồ ở các ngăn thừa.", pouches: "Số ngăn", rigKind: "Túi đeo ngực · thêm {n} ngăn dùng nhanh",
  },
  en: {
    equip: "Equipment", backpack: "Backpack", slots: "{n} / {m} slots", safe: "Safe box", safeNote: "Kept on death · no gear",
    head: "Head", armor: "Body armor", rig: "Chest rig", pack: "Backpack", melee: "Melee", gun1: "Gun 1", gun2: "Gun 2",
    weight: "Weight", light: "Light", medium: "Medium", heavy: "Heavy", over: "Overloaded",
    dropChest: "Drop chest", dropHint: "Drag items here to drop them", dropNote: "Dropped items gather into one chest where you stand. Anyone nearby who opens their backpack can see it.",
    take: "Take", takeAll: "Take all", put: "Put in", equipBtn: "Equip", unequip: "Unequip", use: "Use", split: "Split", drop: "Drop", close: "Close", cancel: "Cancel",
    tier: "Tier", rank: "Rank", dur: "Durability", durMax: "Max durability", count: "Amount", wt: "Weight", value: "Value",
    pouchSlots: "{n} / {m} pouches", quick: "Quick slots", items: "{n} items", quickFull: "Quick slots are full", rigFit: "Not enough free backpack slots for the items in the extra pouches.", pouches: "Pouches", rigKind: "Chest rig · adds {n} quick slots",
  },
  de: {
    equip: "Ausrüstung", backpack: "Rucksack", slots: "{n} / {m} Plätze", safe: "Sicherer Behälter", safeNote: "Bleibt beim Tod · keine Ausrüstung",
    head: "Kopf", armor: "Körperpanzer", rig: "Brusttasche", pack: "Rucksack", melee: "Nahkampf", gun1: "Waffe 1", gun2: "Waffe 2",
    weight: "Gewicht", light: "Leicht", medium: "Mittel", heavy: "Schwer", over: "Überladen",
    dropChest: "Abwurfkiste", dropHint: "Gegenstände hierher ziehen, um sie abzulegen", dropNote: "",
    take: "Nehmen", takeAll: "Alles nehmen", put: "Hineinlegen", equipBtn: "Ausrüsten", unequip: "Ablegen", use: "Benutzen", split: "Aufteilen", drop: "Wegwerfen", close: "Schließen", cancel: "Abbrechen",
    tier: "Stufe", rank: "Rang", dur: "Haltbarkeit", durMax: "Max. Haltbarkeit", count: "Anzahl", wt: "Gewicht", value: "Wert",
    pouchSlots: "{n} / {m} Taschen", quick: "Schnellplätze", items: "{n} Gegenstände", quickFull: "Schnellplätze sind voll", rigFit: "Nicht genug freie Rucksackplätze für die Gegenstände in den zusätzlichen Taschen.", pouches: "Taschen", rigKind: "Brusttasche · {n} zusätzliche Schnellplätze",
  },
};
let LANG = "vi";
const L = (k, p) => { let s = (S[LANG][k] ?? S.en[k] ?? k); if (p) for (const x in p) s = s.replace(`{${x}}`, p[x]); return s; };

// Tên món tạm (trung tính, khóa chuỗi item.*.name khi dựng).
const NAMES = {
  vi: { rifle: "Súng trường mẫu", pistol: "Súng lục mẫu", smg: "Tiểu liên mẫu", shotgun: "Súng săn mẫu", sniper: "Súng bắn tỉa mẫu", lmg: "Súng máy mẫu", knife: "Dao",
        armor: "Giáp thân cấp {t}", helmet: "Giáp đầu cấp {t}", ammo_rifle: "Đạn súng trường cấp {t}", ammo_pistol: "Đạn súng lục cấp {t}", ammo_shell: "Đạn súng săn cấp {t}",
        ammo_smg: "Đạn tiểu liên cấp {t}", ammo_sniper: "Đạn bắn tỉa cấp {t}", ammo_belt: "Đạn súng máy cấp {t}",
        repairA: "Đồ sửa giáp thân cấp {t}", repairH: "Đồ sửa giáp đầu cấp {t}", med_Gauze: "Băng cầm máu", med_Splint: "Nẹp xương", med_Painkillers: "Thuốc giảm đau",
        med_TraumaKit: "Bộ chữa vết thương", med_ComprehensiveKit: "Hộp chữa mọi trạng thái", med_FirstAidPouch: "Túi cứu thương nhỏ", med_LargeFirstAidBag: "Túi cứu thương lớn",
        can: "Thịt hộp", water: "Nước", energy: "Nước tăng lực", pack30: "Balo vừa", pack20: "Balo nhỏ", pack80: "Balo lớn", flash: "Đèn pin", lamphat: "Mũ có đèn", rig1: "Túi đeo ngực nhỏ", rig3: "Túi đeo ngực vừa", rig5: "Túi đeo ngực lớn" },
  en: { rifle: "Sample rifle", pistol: "Sample pistol", smg: "Sample SMG", shotgun: "Sample shotgun", sniper: "Sample sniper rifle", lmg: "Sample machine gun", knife: "Knife",
        armor: "Tier {t} body armor", helmet: "Tier {t} helmet", ammo_rifle: "Tier {t} rifle ammo", ammo_pistol: "Tier {t} pistol ammo", ammo_shell: "Tier {t} shotgun shells",
        ammo_smg: "Tier {t} SMG ammo", ammo_sniper: "Tier {t} sniper ammo", ammo_belt: "Tier {t} MG ammo",
        repairA: "Tier {t} armor repair kit", repairH: "Tier {t} helmet repair kit", med_Gauze: "Hemostatic bandage", med_Splint: "Splint", med_Painkillers: "Painkillers",
        med_TraumaKit: "Trauma kit", med_ComprehensiveKit: "Full recovery kit", med_FirstAidPouch: "Small first aid pouch", med_LargeFirstAidBag: "Large first aid bag",
        can: "Canned meat", water: "Water", energy: "Energy drink", pack30: "Medium backpack", pack20: "Small backpack", pack80: "Large backpack", flash: "Flashlight", lamphat: "Lamp helmet", rig1: "Light chest rig", rig3: "Standard chest rig", rig5: "Heavy chest rig" },
};
const NM = (k, t) => (NAMES[LANG === "de" ? "en" : LANG][k] || k).replace("{t}", t);

// ---------- Ô đồ ----------
// o: { ic, n, t (bậc/cấp 1..7), badge (hiện số cấp), du "55/60", duState "low"|"zero", sel, hov, empty, lab, sil, w, h, lock, k, ok, no, dim, wide }
function cell(o = {}) {
  const w = o.w || 62, h = o.h || (w === 54 ? 54 : 62);
  const cls = ["cell", o.empty ? "empty" : "", o.sel ? "sel" : "", o.hov ? "hov" : "", o.ok ? "ok" : "", o.no ? "no" : "", o.dim ? "dim" : "", o.wide ? "wide" : ""].join(" ");
  let s = `<div class="${cls}" style="width:${w}px;height:${h}px;${o.style || ""}">`;
  if (o.lab && (o.empty || o.showLab)) s += `<span class="lab">${o.lab}</span>`;
  if (o.k && !o.empty) s += `<span class="k">${o.k}</span>`;
  if (o.k && o.empty) s += `<span class="kb">${o.k}</span>`;
  if (o.pc) s += `<span class="pc">+${o.pc}</span>`;
  if (o.sil) s += `<span class="sil">${icon(o.sil, o.isz, o.ish)}</span>`;
  if (o.ic) s += icon(o.ic, o.isz, o.ish);
  if (o.t && o.badge) s += `<span class="tb" style="background:${tierColor(o.t)}">${o.t}</span>`;
  if (o.n != null) s += `<span class="n">${o.n}</span>`;
  if (o.du) s += `<span class="du ${o.duState || ""}">${o.du}</span>`;
  if (o.duState === "zero") s += `<svg class="broken"><use href="#g-broken"/></svg>`;
  if (o.lock) s += `<svg class="lockt"><use href="#g-lock"/></svg>`;
  if (o.t) s += `<i class="ts" style="background:${tierColor(o.t)}"></i>`;
  if (o.no) s += `<span class="noico"><svg style="width:26px;height:26px"><use href="#g-no"/></svg></span>`;
  s += `</div>`;
  return s;
}
const EQW = 62; // ô trang bị hàng trên: 5 ô vừa một hàng (trước có túi ngực là 79)
const GUNW = (334 - 6) / 2; // ô súng rộng: 164

// Hàng trang bị của người chơi (hoặc của xác lính).
function equipRows(eq = {}) {
  const slot = (key, w, sil) => {
    const it = eq[key];
    if (!it) return cell({ empty: true, lab: L(key), w, h: 62, sil, isz: key.startsWith("gun") ? 96 : 38 });
    return cell(Object.assign({ w, h: 62, lab: L(key) }, it));
  };
  return `<div class="eqrow">${slot("head", EQW, "helmet4")}${slot("armor", EQW, "armor4")}${slot("rig", EQW, "rig3")}${slot("pack", EQW, "pack30")}${slot("melee", EQW, "knife")}</div>
          <div class="eqrow" style="margin-top:6px">${slot("gun1", GUNW, "rifle")}${slot("gun2", GUNW, "rifle")}</div>`;
}
function grid(items, total, cols = 5) {
  let s = `<div class="grid" style="grid-template-columns:repeat(${cols},62px)">`;
  for (let i = 0; i < total; i++) s += items[i] ? cell(items[i]) : cell({ empty: true, ...(items[i] === null ? {} : {}) });
  return s + `</div>`;
}
function bar(pct, color, opt = {}) {
  return `<div class="bar ${opt.thin ? "thin" : ""}" style="${opt.style || ""}"><b style="width:${pct}%;background:${color}"></b>${opt.cap ? `<span class="cap" style="width:${opt.cap}%"></span>` : ""}${opt.drain ? `<span class="drain" style="left:${pct}%;width:${opt.drain}%"></span>` : ""}</div>`;
}
const WCOL = { light: "#ffffff", medium: "#ffd23c", heavy: "#ff9a3c", over: "#ff4d4d" };
function weightRow(level, kg, max, pct, hud) {
  return `<div class="wrow ${hud ? "hudtxt" : ""}"><span>${L("weight")} · ${L(level)}</span><b>${kg} / ${max} kg</b></div>${bar(pct, WCOL[level], { style: "flex:none" })}`;
}
function btn(text, kind = "ok", opt = {}) {
  return `<span class="btn ${kind} ${opt.cls || ""}" style="${opt.style || ""}">${text}${opt.key && KEYBOARD ? ` <kbd>${opt.key}</kbd>` : ""}</span>`;
}
let KEYBOARD = true;
const kc = (k, sm) => `<span class="kc ${sm ? "sm" : ""}">${k}</span>`;

// Bảng bên trái: trang bị, balo, trọng lượng, ô an toàn.
function playerPanel(o) {
  return `<div class="panel" style="width:368px;${o.style || ""}">
    <div class="ph">${L("equip")}</div>
    ${equipRows(o.eq)}
    <div class="ph" style="margin-top:12px">${L("backpack")} <span>${L("slots", { n: o.used, m: o.total })}</span></div>
    ${grid(o.items, o.total)}
    <div style="margin-top:12px">${weightRow(o.wl || "medium", o.kg || "31,4", o.max || "45", o.wp || 70)}</div>
    <div class="ph" style="margin-top:12px;margin-bottom:8px">${L("safe")} <span>${L("safeNote")}</span></div>
    <div class="eqrow">${cell(o.safe?.[0] || { empty: true })}${cell(o.safe?.[1] || { empty: true })}</div>
  </div>`;
}

// Bảng giữa: thông tin món.
function infoPanel(o) {
  return `<div class="panel" style="width:${o.w || 300}px;${o.style || ""}">
    <div style="height:132px;border-radius:12px;background:#fff;border:3px solid var(--ol);display:flex;align-items:center;justify-content:center;position:relative;margin-bottom:12px">
      ${icon(o.ic, o.isz || 104)}
      ${o.t ? `<span class="tb" style="left:8px;top:8px;background:${tierColor(o.t)};font-size:14px;height:24px;line-height:20px;min-width:24px">${o.t}</span><i style="position:absolute;left:0;right:0;bottom:0;height:5px;border-radius:0 0 9px 9px;background:${tierColor(o.t)}"></i>` : ""}
    </div>
    <h3 class="str" style="font:800 22px/1.15 Kanit;color:#fff">${o.name}</h3>
    <div class="sub" style="margin:4px 0 10px">${o.sub || ""}</div>
    ${(o.rows || []).map((r) => `<div class="kv"><span>${r[0]}</span><b>${r[1]}</b></div>`).join("")}
    ${o.extra || ""}
    <div class="acts">${o.acts || ""}</div>
    ${o.after || ""}
  </div>`;
}

function sceneBg(blur) { return `<svg class="bg ${blur ? "blur" : ""}"><use href="#scene"/></svg>`; }
function ann(n, x, y) { return `<span class="ann" style="left:${x}px;top:${y}px">${n}</span>`; }
function legend(items) { return `<div class="legend">${items.map((t, i) => `<div><i>${i + 1}</i><span>${t}</span></div>`).join("")}</div>`; }

// Thanh trạng thái góc dưới trái (HUD).
function statusBlock(o = {}) {
  return `<div class="status" style="${o.style || ""}">
    ${o.badges ? `<div class="srowi">${o.badges}</div>` : ""}
    <div class="srow"><svg class="si"><use href="#s-hp"/></svg>${bar(o.hp ?? 72, "var(--hp)", { cap: o.cap, drain: o.drain })}<em class="hudtxt">${o.hpText ?? "72"}</em></div>
    <div class="srow"><svg class="si"><use href="#s-st"/></svg>${bar(o.st ?? 55, "var(--st)")}<em class="hudtxt">${o.stText ?? "55"}</em>${o.roll || ""}</div>
    <div class="two">
      <div class="srow"><svg class="si"><use href="#s-hu"/></svg>${bar(o.hu ?? 64, "var(--hu)")}</div>
      <div class="srow"><svg class="si"><use href="#s-th"/></svg>${bar(o.th ?? 40, "var(--th)")}</div>
    </div>
    ${weightRow(o.wl || "light", o.kg || "12,5", o.max || "45", o.wp || 28, true).replace("flex:none", "flex:none;height:12px;border-width:2px")}
  </div>`;
}
const SB = { bleed: "st-bleed", bone: "st-bone", stun: "st-stun", pain: "st-pain", wound: "st-wound" };
function sbadge(k, o = {}) {
  let s = `<div class="sb ${o.paused ? "paused" : ""} ${o.isNew ? "new" : ""}" style="${o.style || ""}"><svg><use href="#${SB[k]}"/></svg>`;
  if (o.ring != null) s += `<span class="ring" style="background:conic-gradient(#7b5cff ${o.ring * 3.6}deg, rgba(0,0,0,0) 0)"></span>`;
  if (o.sec != null) s += `<span class="sec">${o.sec}</span>`;
  if (o.paused) s += `<span class="pz"><svg style="width:10px;height:10px"><use href="#g-pause"/></svg></span>`;
  return s + `</div>`;
}
// Dấu trúng quanh tâm ngắm. kind: pen (xuyên hoặc không giáp), block (bị giáp chặn), kill (hạ). head: trúng đầu (thêm vòng tròn).
function hitmark(kind, size = 54, head = false) {
  const c = { pen: "#ffffff", block: "#9db4d3", kill: "#ff4d4d" }[kind];
  const w = kind === "kill" ? 4.2 : 3.2, inner = 11, outer = kind === "kill" ? 25 : 21;
  const seg = (dx, dy) => `<path d="M${27 + dx * inner} ${27 + dy * inner}L${27 + dx * outer} ${27 + dy * outer}" stroke="#20242c" stroke-width="${w + 3}" stroke-linecap="round"/><path d="M${27 + dx * inner} ${27 + dy * inner}L${27 + dx * outer} ${27 + dy * outer}" stroke="${c}" stroke-width="${w}" stroke-linecap="round"/>`;
  let s = `<svg viewBox="0 0 54 54" width="${size}" height="${size}">${seg(-.7, -.7)}${seg(.7, -.7)}${seg(-.7, .7)}${seg(.7, .7)}`;
  if (head) s += `<circle cx="27" cy="27" r="9.5" fill="none" stroke="#20242c" stroke-width="4.6"/><circle cx="27" cy="27" r="9.5" fill="none" stroke="${c}" stroke-width="2.2"/>`;
  if (kind === "block") s += `<use href="#g-shield" x="${head ? 21 : 19}" y="${head ? 21 : 19}" width="${head ? 12 : 16}" height="${head ? 12 : 16}"/>`;
  return s + `</svg>`;
}
function lightInd(o = {}) {
  const icn = o.kind === "hat" ? "i-lamphat" : "i-flash";
  const col = o.pct <= 0 ? "#ff4d4d" : o.pct < 20 ? "#ff9a3c" : "#ffd23c";
  return `<div class="light ${o.on ? "on" : ""}" style="${o.style || ""}"><span class="lic"><svg><use href="#${icn}"/></svg></span>
    <div class="lb">${bar(Math.max(o.pct, 0), col, { thin: true })}</div>
    <span class="hudtxt" style="font:800 13px/1 Kanit;min-width:30px">${o.text || (o.on ? "Bật" : "Tắt")}</span>${o.key && KEYBOARD ? kc(o.key, true) : ""}</div>`;
}
function rollChip(pct, sec) {
  return `<span class="roll"><span class="sweep" style="background:conic-gradient(rgba(74,80,96,.55) ${pct * 3.6}deg, rgba(0,0,0,0) 0)"></span><svg style="position:relative"><use href="#g-roll"/></svg></span>${sec ? `<em class="hudtxt" style="min-width:auto;font-size:13px">${sec}</em>` : ""}`;
}
function tierBadge(t, size = 19) {
  return `<span class="tb tbadge" style="position:relative;left:0;top:0;display:inline-block;background:${tierColor(t)};min-width:${size}px;height:${size}px;line-height:${size - 4}px;font-size:${Math.round(size * 0.63)}px">${t}</span>`;
}
// Ô vũ khí góc dưới phải. o: { name, mag, reserve, inMag (cấp trong băng), next (cấp đã chọn cho lần thay sau), mode, modeKey, tierKey, state }
function weaponBox(o) {
  const modeIc = { semi: "fm-semi", auto: "fm-auto", burst: "fm-burst" }[o.mode];
  const modeTx = { vi: { semi: "Một phát", auto: "Liên thanh", burst: "Loạt" }, en: { semi: "Single", auto: "Auto", burst: "Burst" }, de: { semi: "Einzel", auto: "Auto", burst: "Salve" } }[LANG][o.mode];
  const tierLabel = LANG === "vi" ? "Cấp đạn" : LANG === "de" ? "Munition" : "Ammo tier";
  return `<div class="ammo" style="${o.style || ""}">
    <small class="hudtxt">${o.name}</small>
    <div style="display:flex;align-items:center;justify-content:flex-end;gap:8px;margin:2px 0 6px">
      ${o.mode ? `<span class="mode"><svg><use href="#${modeIc}"/></svg>${modeTx}${o.modeKey && KEYBOARD ? kc(o.modeKey, true) : ""}</span>` : ""}
    </div>
    <div style="display:flex;align-items:center;justify-content:flex-end;gap:10px">
      ${o.inMag ? `<span style="display:flex;flex-direction:column;align-items:center;gap:3px">${tierBadge(o.inMag, 26)}${o.next && o.next !== o.inMag ? `<span class="hudtxt" style="font:800 12px/1 Kanit;display:flex;align-items:center;gap:3px">→ ${tierBadge(o.next, 18)}</span>` : ""}</span>` : ""}
      <span class="big">${o.mag}<span> / ${o.reserve}</span></span>
    </div>
    ${o.tierKey && KEYBOARD ? `<div class="hudtxt" style="font:600 12px/1 Kanit;margin-top:6px;display:flex;gap:6px;justify-content:flex-end;align-items:center">${tierLabel} ${kc(o.tierKey, true)}</div>` : ""}
    ${o.state || ""}
  </div>`;
}

// Tên ô trống: một dòng, cỡ 11, tự thu nhỏ tới 8 cho vừa ô (Roblox: TextScaled + UITextSizeConstraint 8..11).
window.addEventListener("load", () => document.fonts.ready.then(() => {
  document.querySelectorAll(".cell.empty .lab").forEach((el) => {
    let size = 11;
    el.style.fontSize = size + "px";
    while (el.scrollWidth > el.clientWidth && size > 8) {
      size -= 0.5;
      el.style.fontSize = size + "px";
    }
  });
}));
