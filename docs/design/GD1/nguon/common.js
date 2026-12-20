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
// Hàng ngăn dùng nhanh (D-084..D-087): 4 ô cố định (phím 4..7) và ngăn của túi đeo ngực (phím 8, 9, 0)
// nằm trong khay màu khung có thẻ hình túi. o.pouches: mảng món của ngăn túi (null = không đeo túi).
const QKEYS = ["4", "5", "6", "7", "8", "9", "0"];
function quickBar(style, o = {}) {
  const fixed = o.fixed || [{ ic: "med_Gauze", t: 2 }, { ic: "med_FirstAidPouch", t: 3 }, { ic: "water", t: 1 }, null];
  const pouches = o.pouches === undefined ? [{ ic: "ammo_rifle", t: 4, badge: true, n: 60 }, null, { ic: "med_Painkillers", t: 2 }] : o.pouches;
  const sz = o.size || 54;
  const one = (it, i) => cell(Object.assign({ w: sz, h: sz, k: QKEYS[i] }, it || { empty: true }, o.cellExtra ? o.cellExtra(i) : {}));
  let h = fixed.map((it, i) => one(it, i)).join("");
  if (pouches && pouches.length) {
    h += `<div class="ptray"><span class="ptab">${icon(o.rigIc || "rig5", 22)}</span>${pouches.map((it, j) => one(it, 4 + j)).join("")}</div>`;
  }
  return `<div class="quick" style="${style || ""}">${h}</div>`;
}

// Hàng "Cho vào ô" ở bảng giữa: một nút cho mỗi ngăn đang có (4..7, thêm 8, 9, 0 khi đeo túi ngực).
// Nút xanh là ngăn món đang nằm. Nhãn và nút nằm chung một hàng tự xuống dòng (BagInfo: list Wraps).
function assignRow(n, o = {}) {
  return `<div class="assign" style="${o.style || ""}"><span class="al">${L("assign")}</span>${QKEYS.slice(0, n).map((k) => `<span class="btn ${k === o.cur ? "ok" : "neu"} sq">${k}</span>`).join("")}</div>`;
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
