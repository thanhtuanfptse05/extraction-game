// Dữ liệu mẫu và mảnh màn dùng chung giữa các bản vẽ (số chỉ là ví dụ).
// ---------- dữ liệu mẫu (số chỉ là ví dụ) ----------
function sampleEq() {
  return {
    head: { ic: "helmet4", t: 4, badge: true, du: "32/40" },
    armor: { ic: "armor4", t: 4, badge: true, du: "55/60", sel: true },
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
function quickBar(style) {
  const q = [{ ic: "med_Gauze", k: "4" }, { ic: "med_FirstAidPouch", k: "5" }, { ic: "water", k: "6" }, { empty: true, k: "7" }];
  return `<div class="quick" style="${style || ""}">${q.map((o) => cell(Object.assign({ w: 54 }, o))).join("")}</div>`;
}

