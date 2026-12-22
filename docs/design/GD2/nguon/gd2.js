// Mảnh dùng chung cho bản vẽ GĐ2.6 (căn cứ, phòng riêng, rương kho). Dùng lại lib.js, common.js, style.css
// của GĐ1.6 ở ../../GD1/nguon; ảnh món cũng lấy ở đó. Số trong bản vẽ chỉ là ví dụ.
const GD1 = "../../GD1/nguon/";
const R = document.getElementById("root");
const add = (h) => R.insertAdjacentHTML("beforeend", h.replaceAll('src="icons/', `src="${GD1}icons/`));

// ---------- Hình nhỏ riêng của GĐ2 ----------
document.body.insertAdjacentHTML("afterbegin", `<svg width="0" height="0" style="position:absolute"><defs>
 <symbol id="b-chest" viewBox="0 0 24 24"><rect x="3" y="7" width="18" height="13" rx="2.5" fill="#a8824f" stroke="#4a5060" stroke-width="2"/><path d="M3 12h18" stroke="#4a5060" stroke-width="2"/><rect x="10" y="10" width="4" height="5" rx="1" fill="#f6e3a6" stroke="#4a5060" stroke-width="1.5"/><path d="M5 7V6a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2v1" fill="#c09a66" stroke="#4a5060" stroke-width="2"/></symbol>
 <symbol id="b-mail" viewBox="0 0 24 24"><rect x="3" y="6" width="18" height="13" rx="2.5" fill="#5f8fd6" stroke="#4a5060" stroke-width="2"/><path d="M4 8l8 6 8-6" fill="none" stroke="#fff" stroke-width="2" stroke-linejoin="round"/></symbol>
 <symbol id="b-rack" viewBox="0 0 24 24"><path d="M12 3v3M5 21V8h14v13" fill="none" stroke="#4a5060" stroke-width="2.4" stroke-linecap="round"/><path d="M8 10h8l1.5 4-2 1v5h-7v-5l-2-1z" fill="#7fa35b" stroke="#4a5060" stroke-width="1.8" stroke-linejoin="round"/></symbol>
 <symbol id="b-trash" viewBox="0 0 24 24"><path d="M6 8h12l-1 12a2 2 0 0 1-2 1.8H9A2 2 0 0 1 7 20z" fill="#b9c0cc" stroke="#4a5060" stroke-width="2" stroke-linejoin="round"/><path d="M4 8h16M9.5 5h5M10 11.5v6M14 11.5v6" stroke="#4a5060" stroke-width="2" stroke-linecap="round"/></symbol>
 <symbol id="b-bed" viewBox="0 0 24 24"><rect x="3" y="11" width="18" height="6" rx="2" fill="#d98a8a" stroke="#4a5060" stroke-width="2"/><rect x="4.5" y="8" width="6" height="4" rx="1.5" fill="#fff" stroke="#4a5060" stroke-width="1.8"/><path d="M3 17v3M21 17v3" stroke="#4a5060" stroke-width="2.4" stroke-linecap="round"/></symbol>
 <symbol id="b-bench" viewBox="0 0 24 24"><rect x="3" y="9" width="18" height="4" rx="1.2" fill="#c09a66" stroke="#4a5060" stroke-width="2"/><path d="M6 13v7M18 13v7M6 17h12" stroke="#4a5060" stroke-width="2.2" stroke-linecap="round"/><path d="M8 9l2-4h3l-1 4" fill="#9db4d3" stroke="#4a5060" stroke-width="1.6" stroke-linejoin="round"/></symbol>
 <symbol id="b-lift" viewBox="0 0 24 24"><rect x="5" y="3" width="14" height="18" rx="2" fill="#dfe5ee" stroke="#4a5060" stroke-width="2"/><path d="M12 3v18" stroke="#4a5060" stroke-width="1.6"/><path d="M8.5 10l-1.6 2.4h3.2zM15.5 14l-1.6-2.4h3.2z" fill="#4a5060"/></symbol>
 <symbol id="b-eye" viewBox="0 0 24 24"><path d="M2.5 12s3.5-6 9.5-6 9.5 6 9.5 6-3.5 6-9.5 6-9.5-6-9.5-6z" fill="#fff" stroke="#4a5060" stroke-width="2"/><circle cx="12" cy="12" r="3" fill="#4a5060"/></symbol>
 <symbol id="b-user" viewBox="0 0 24 24"><circle cx="12" cy="8" r="4" fill="#c79a74" stroke="#4a5060" stroke-width="2"/><path d="M4 21c0-4.4 3.6-7 8-7s8 2.6 8 7z" fill="#5f8fd6" stroke="#4a5060" stroke-width="2" stroke-linejoin="round"/></symbol>
 <symbol id="b-rot" viewBox="0 0 24 24"><path d="M19 12a7 7 0 1 1-2.2-5.1" fill="none" stroke="#4a5060" stroke-width="2.4" stroke-linecap="round"/><path d="M17.5 2.5v5h-5" fill="none" stroke="#4a5060" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/></symbol>
 <symbol id="b-car" viewBox="0 0 24 24"><path d="M3 16v-3l2.5-5h11L20 11l1 2v3z" fill="#8fa37a" stroke="#4a5060" stroke-width="2" stroke-linejoin="round"/><circle cx="7.5" cy="16.5" r="2.2" fill="#4a5060"/><circle cx="16.5" cy="16.5" r="2.2" fill="#4a5060"/></symbol>
 <symbol id="b-target" viewBox="0 0 24 24"><circle cx="12" cy="12" r="9" fill="#fff" stroke="#4a5060" stroke-width="2"/><circle cx="12" cy="12" r="5.5" fill="#ff4d4d" stroke="#4a5060" stroke-width="1.6"/><circle cx="12" cy="12" r="2" fill="#fff"/></symbol>
</defs></svg>`);
const sym = (id, size = 24, style = "") => `<svg style="width:${size}px;height:${size}px;flex:none;${style}"><use href="#${id}"/></svg>`;

// ---------- Chữ riêng của GĐ2 (khi dựng là khóa chuỗi base.*, room.*, stash.*) ----------
const G2 = {
  vi: {
    chest: "Rương kho", chestN: "Rương kho {n}", mail: "Hòm nhận đồ", rack: "Giá treo bộ đồ", trash: "Thùng rác",
    trashHint: "Kéo đồ vào đây để xóa hẳn", del: "Xóa", claimAll: "Nhận hết", wearSet: "Mặc bộ này",
    mailNote: "Chỉ lấy ra · không cất vào được", chestFull: "Rương kho hết ô", bagFull: "Balo hết ô",
    delAsk: "Xóa món này?", delNote: "Món bị xóa sẽ mất hẳn, không lấy lại được.", delLock: "Đồ khởi đầu: nhận gói mới ở NPC khởi đầu sau khi chết.",
    myRoom: "Phòng của tôi", lobby: "Sảnh thang máy", enter: "Vào", look: "Vào xem", leave: "Ra sảnh", friend: "Bạn bè · chỉ xem", invited: "Đã mời bạn",
    invite: "Mời", uninvite: "Thôi mời", rooms: "Phòng", people: "Người trong căn cứ", lift: "Thang máy", noRooms: "Chưa có phòng nào khác để vào.",
    arrange: "Sắp xếp phòng", done: "Xong", rotate: "Xoay", move: "Dời", bed: "Giường", bench: "Bàn chế tạo", rest: "Nằm nghỉ", getUp: "Dậy",
    starter: "Gói khởi đầu", claim: "Nhận", claimed: "Đã nhận", base: "Căn cứ", range: "Khu tập bắn", rangeNote: "Bắn bia không tốn đạn", toRaid: "Vào trận",
    onRack: "Trên giá", onYou: "Đang mặc", empty: "Trống",
  },
  en: {
    chest: "Storage chest", chestN: "Storage chest {n}", mail: "Delivery box", rack: "Gear rack", trash: "Trash bin",
    trashHint: "Drag items here to delete them", del: "Delete", claimAll: "Take all", wearSet: "Wear this set",
    mailNote: "Take out only · nothing goes in", chestFull: "Storage chest is full", bagFull: "Backpack is full",
    delAsk: "Delete this item?", delNote: "A deleted item is gone for good.", delLock: "Starter gear: claim a new pack at the starter NPC after you die.",
    myRoom: "My room", lobby: "Elevator lobby", enter: "Enter", look: "Visit", leave: "To lobby", friend: "Friend · look only", invited: "Invited you",
    invite: "Invite", uninvite: "Uninvite", rooms: "Rooms", people: "Players in this base", lift: "Elevator", noRooms: "No other rooms to enter yet.",
    arrange: "Arrange room", done: "Done", rotate: "Rotate", move: "Move", bed: "Bed", bench: "Workbench", rest: "Rest", getUp: "Get up",
    starter: "Starter pack", claim: "Claim", claimed: "Claimed", base: "Base", range: "Shooting range", rangeNote: "Target practice uses no ammo", toRaid: "Start raid",
    onRack: "On the rack", onYou: "Wearing", empty: "Empty",
  },
  de: {
    chest: "Lagerkiste", chestN: "Lagerkiste {n}", mail: "Lieferkasten", rack: "Ausrüstungsständer", trash: "Mülleimer",
    trashHint: "Gegenstände hierher ziehen, um sie zu löschen", del: "Löschen", claimAll: "Alles nehmen", wearSet: "Dieses Set anlegen",
    mailNote: "Nur entnehmen · nichts hineinlegen", chestFull: "Lagerkiste ist voll", bagFull: "Rucksack ist voll",
    delAsk: "Diesen Gegenstand löschen?", delNote: "Ein gelöschter Gegenstand ist endgültig weg.", delLock: "",
    myRoom: "Mein Zimmer", lobby: "Aufzugslobby", enter: "Betreten", look: "Besuchen", leave: "Zur Lobby", friend: "Freund · nur ansehen", invited: "Hat dich eingeladen",
    invite: "Einladen", uninvite: "Ausladen", rooms: "Zimmer", people: "Spieler in dieser Basis", lift: "Aufzug", noRooms: "",
    arrange: "Zimmer einrichten", done: "Fertig", rotate: "Drehen", move: "Verschieben", bed: "Bett", bench: "Werkbank", rest: "Ausruhen", getUp: "Aufstehen",
    starter: "Startpaket", claim: "Abholen", claimed: "Abgeholt", base: "Basis", range: "Schießstand", rangeNote: "Zielübungen verbrauchen keine Munition", toRaid: "Einsatz starten",
    onRack: "Am Ständer", onYou: "Angelegt", empty: "Leer",
  },
};
const T = (k, p) => { let s = G2[LANG][k] || G2.en[k] || k; if (p) for (const x in p) s = s.replace(`{${x}}`, p[x]); return s; };

// ---------- Nền: phòng riêng khối xám (GĐ2 chưa có model phòng) ----------
function roomBg(blur) {
  return `<svg class="bg ${blur ? "blur" : ""}" viewBox="0 0 1600 900" preserveAspectRatio="none">
    <rect width="1600" height="900" fill="#8f949c"/><rect width="1600" height="520" fill="#b4b9c1"/>
    <path d="M0 520h1600" stroke="#6f747d" stroke-width="6"/>
    <rect x="140" y="250" width="240" height="270" fill="#9da3ad" stroke="#6f747d" stroke-width="5"/>
    <rect x="1040" y="380" width="360" height="150" fill="#a8824f" stroke="#6b4f2e" stroke-width="5"/>
    <rect x="520" y="560" width="420" height="190" fill="#c6cbd3" stroke="#6f747d" stroke-width="5"/>
    <rect x="700" y="120" width="210" height="400" fill="#7e848d" stroke="#6f747d" stroke-width="5"/>
  </svg>`;
}

// ---------- Cột 3 ở căn cứ ----------
// Hàng thẻ: các thứ mở được ở gần (rương kho, hòm nhận đồ, giá treo), cùng kiểu hàng thẻ vật lục của GĐ1.6 bản 2.
function baseTabs(active, list) {
  const ic = { chest: "b-chest", chest2: "b-chest", mail: "b-mail", rack: "b-rack" };
  const name = { chest: T("chestN", { n: 1 }), chest2: T("chestN", { n: 2 }), mail: T("mail"), rack: T("rack") };
  return `<div class="tabs">${list.map((k) => `<span class="tab ${k === active ? "on" : ""}">${sym(ic[k], 24)}${k === active ? name[k] : ""}</span>`).join("")}</div>`;
}
// Dải thùng rác dưới cùng cột 3 (D-089): kéo món vào để xóa hẳn. state: "" | "ok" (đang kéo món tới)
function trashStrip(state, compact) {
  return `<div class="dropzone ${state === "ok" ? "ok" : ""}" style="margin-top:auto;flex:none;flex-direction:row;gap:12px;height:${compact ? 60 : 78}px;padding:0 14px">
    ${sym("b-trash", compact ? 30 : 40)}<div style="text-align:left"><b style="display:block">${T("trash")}</b><span class="hint">${T("trashHint")}</span></div></div>`;
}
// Bảng rương kho: lưới ô cố định, món nằm yên ở ô của nó. items: mảng thưa (ô trống để undefined).
function chestItems() {
  const a = [];
  a[0] = { ic: "armor5", t: 5, badge: true, du: "80/80" }; a[1] = { ic: "helmet3", t: 3, badge: true, du: "30/30" }; a[2] = { ic: "rifle2", isz: 54 }; a[3] = { ic: "smg", isz: 54 };
  a[5] = { ic: "ammo_rifle", t: 4, badge: true, n: 120 }; a[6] = { ic: "ammo_rifle", t: 4, badge: true, n: 120 }; a[7] = { ic: "ammo_rifle", t: 3, badge: true, n: 85 }; a[8] = { ic: "ammo_smg", t: 3, badge: true, n: 100 };
  a[10] = { ic: "med_Gauze", t: 2 }; a[11] = { ic: "med_Gauze", t: 2 }; a[12] = { ic: "med_TraumaKit", t: 3 }; a[13] = { ic: "med_Painkillers", t: 1 }; a[14] = { ic: "repairA", t: 4, badge: true };
  a[17] = { ic: "can", t: 1 }; a[18] = { ic: "can", t: 1 }; a[19] = { ic: "water", t: 1 };
  a[22] = { ic: "pack80", t: 5 }; a[24] = { ic: "rig3", t: 3, pc: 2 };
  return a;
}
function chestPanel(o = {}) {
  const items = o.items || chestItems();
  const total = o.total || 30;
  const used = items.filter(Boolean).length;
  return `<div class="panel" style="width:${o.w || COL3W}px;display:flex;flex-direction:column;${o.style || ""}">
    ${o.tabs ? baseTabs(o.active || "chest", o.tabs) : ""}
    <div class="ph">${o.title || T("chest")} <span>${L("slots", { n: used, m: total })}</span></div>
    ${grid(items, total, o.cols || 5)}
    ${o.note ? `<div class="hint" style="margin-top:10px">${o.note}</div>` : ""}
    ${o.noTrash ? "" : `<div style="height:14px;flex:none"></div>` + trashStrip(o.trash, o.compact)}
  </div>`;
}
// Bảng khi không mở gì ở căn cứ: chỉ có thùng rác (thay cho "Rương đồ rơi" trong trận).
function trashPanel(w, ok) {
  return `<div class="panel" style="width:${w}px;display:flex;flex-direction:column">
    <div class="ph">${T("trash")}</div>
    <div class="dropzone ${ok ? "ok" : ""}" style="flex:1;min-height:200px">${sym("b-trash", 64, "opacity:.9")}<b>${T("trashHint")}</b>
      <span class="hint" style="max-width:270px">${LANG === "vi" ? "Ở căn cứ không vứt đồ ra đất. Đồ thừa thì cất vào rương kho, hoặc xóa ở đây." : "You cannot drop items on the ground at the base. Store spare items in a chest, or delete them here."}</span></div>
  </div>`;
}
// Hòm nhận đồ: mảng liền, chỉ lấy ra.
function mailPanel(o = {}) {
  const items = o.items || [{ ic: "rifle", isz: 54, lock: true }, { ic: "pack20", t: 2, lock: true }, { ic: "knife", lock: true }, { ic: "ammo_rifle", t: 1, badge: true, n: 90, lock: true }, { ic: "med_Gauze", t: 2, lock: true }];
  return `<div class="panel" style="width:${o.w || 368}px;display:flex;flex-direction:column;${o.style || ""}">
    ${o.tabs ? baseTabs("mail", o.tabs) : ""}
    <div class="ph">${T("mail")} <span>${L("items", { n: items.length })}</span></div>
    ${grid(items, o.total || 10)}
    <div class="hint" style="margin-top:10px">${T("mailNote")}</div>
    <div class="acts">${btn(T("claimAll"), "sec")}</div>
    ${o.noTrash ? "" : `<div style="height:14px;flex:none"></div>` + trashStrip("", true)}
  </div>`;
}
// Hộp hỏi lại trước khi xóa.
function deleteDialog(o = {}) {
  return `<div class="panel" style="width:${o.w || 340}px;${o.style || ""}">
    <div class="ph">${T("delAsk")}</div>
    <div style="display:flex;gap:10px;align-items:center">${cell(o.item || { ic: "armor2", t: 2, badge: true, du: "12/40" })}
      <div><div class="str" style="font:800 17px/1.15 Kanit;color:#fff">${o.name || NM("armor", 2)}</div><div class="hint">${T("delNote")}</div></div></div>
    <div class="acts">${btn(T("del"), "dan")}${btn(L("cancel"), "neu")}</div>
  </div>`;
}
// Dòng người chơi / phòng trong bảng thang máy.
function rowLine(icon, title, sub, action, o = {}) {
  return `<div style="display:flex;align-items:center;gap:10px;min-height:56px;padding:6px 8px;border-radius:12px;background:${o.on ? "rgba(255,255,255,.75)" : "rgba(255,255,255,.38)"};border:2px solid ${o.on ? "var(--ol)" : "rgba(74,80,96,.28)"}">
    ${sym(icon, 30)}<div style="flex:1;min-width:0"><div style="font:700 16px/1.2 Kanit;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">${title}</div>${sub ? `<div class="hint" style="font-size:12px">${sub}</div>` : ""}</div>${action || ""}</div>`;
}
const sbtn = (text, kind, key) => btn(text, kind, { key, style: "height:38px;padding:0 12px;font-size:15px" });

// ---------- Phòng nhìn từ trên xuống (chế độ sắp xếp phòng) ----------
// objs: { k: "chest"|"bench"|"bed"|"rack", x, y, w, h, st: ""|"sel"|"ok"|"no"|"from" }; ô đánh số từ 0, gốc trên trái.
const OBJ = { chest: ["b-chest", "#d9b98a"], bench: ["b-bench", "#c8cfd9"], bed: ["b-bed", "#e7b9b9"], rack: ["b-rack", "#bcd3a6"] };
function roomGrid(o = {}) {
  const c = o.cell || 64, gw = o.gw || 6, gh = o.gh || 5, pad = 26;
  const W = gw * c + pad * 2, H = gh * c + pad * 2 + 34;
  let s = `<svg viewBox="0 0 ${W} ${H}" width="${W}" height="${H}" style="display:block">
   <rect x="6" y="6" width="${W - 12}" height="${H - 46}" rx="10" fill="#aeb4bd" stroke="#4a5060" stroke-width="6"/>
   <rect x="${pad}" y="${pad}" width="${gw * c}" height="${gh * c}" fill="#c9ced6"/>`;
  for (let i = 0; i <= gw; i++) s += `<path d="M${pad + i * c} ${pad}v${gh * c}" stroke="#8e95a1" stroke-width="1.5" stroke-dasharray="${o.plain ? "0" : "5 5"}" opacity="${o.plain ? 0.25 : 1}"/>`;
  for (let j = 0; j <= gh; j++) s += `<path d="M${pad} ${pad + j * c}h${gw * c}" stroke="#8e95a1" stroke-width="1.5" stroke-dasharray="${o.plain ? "0" : "5 5"}" opacity="${o.plain ? 0.25 : 1}"/>`;
  // cửa thang máy và hòm nhận đồ: cố định ở tường dưới, không nằm trên lưới
  const dx = pad + (o.door ?? 2) * c;
  s += `<rect x="${dx}" y="${H - 46}" width="${c * 1.5}" height="12" fill="#f6e3a6" stroke="#4a5060" stroke-width="3"/><use href="#b-lift" x="${dx + c * 0.75 - 13}" y="${H - 32}" width="26" height="26"/>
        <rect x="${dx + c * 1.9}" y="${H - 56}" width="30" height="24" rx="4" fill="#5f8fd6" stroke="#4a5060" stroke-width="3"/><use href="#b-mail" x="${dx + c * 1.9 + 3}" y="${H - 30}" width="24" height="24"/>`;
  for (const b of o.objs || []) {
    const x = pad + b.x * c, y = pad + b.y * c, w = b.w * c, h = b.h * c;
    const [ic, fill] = OBJ[b.k];
    if (b.st === "ok" || b.st === "no") {
      const col = b.st === "ok" ? "#3fc23f" : "#ef4040";
      s += `<rect x="${x + 3}" y="${y + 3}" width="${w - 6}" height="${h - 6}" rx="8" fill="${col}" fill-opacity=".28" stroke="${col}" stroke-width="4" stroke-dasharray="9 6"/><use href="#${ic}" x="${x + w / 2 - 17}" y="${y + h / 2 - 17}" width="34" height="34" opacity=".9"/>`;
    } else {
      s += `<rect x="${x + 5}" y="${y + 5}" width="${w - 10}" height="${h - 10}" rx="8" fill="${fill}" fill-opacity="${b.st === "from" ? 0.35 : 1}" stroke="${b.st === "sel" ? "#ff4d4d" : "#4a5060"}" stroke-width="${b.st === "sel" ? 5 : 3}" ${b.st === "from" ? `stroke-dasharray="6 6"` : ""}/><use href="#${ic}" x="${x + w / 2 - 17}" y="${y + h / 2 - 17}" width="34" height="34" opacity="${b.st === "from" ? 0.4 : 1}"/>`;
    }
  }
  if (o.me) s += `<circle cx="${pad + o.me[0] * c}" cy="${pad + o.me[1] * c}" r="13" fill="#ffd23c" stroke="#4a5060" stroke-width="3"/>`;
  return s + `</svg>`;
}
const defaultRoom = () => [{ k: "chest", x: 0, y: 0, w: 2, h: 1 }, { k: "bench", x: 3, y: 0, w: 2, h: 1 }, { k: "bed", x: 5, y: 1, w: 1, h: 2 }, { k: "rack", x: 0, y: 3, w: 1, h: 1 }];

// ---------- Nền căn cứ khối xám (bãi xe, NPC) ----------
function baseBg(o = {}) {
  return `<svg class="bg ${o.blur ? "blur" : ""}" viewBox="0 0 1600 900" preserveAspectRatio="none">
    <rect width="1600" height="900" fill="#7f858e"/><rect width="1600" height="430" fill="#aab0b9"/><rect y="0" width="1600" height="150" fill="#c3c8cf"/>
    <path d="M0 430h1600" stroke="#666c75" stroke-width="6"/>
    <g fill="#959ba5" stroke="#666c75" stroke-width="5"><rect x="80" y="210" width="300" height="220"/><rect x="1180" y="170" width="340" height="260"/><rect x="560" y="250" width="200" height="180"/></g>
    ${o.car === false ? "" : `<g stroke="#4a5060" stroke-width="5"><rect x="930" y="470" width="330" height="120" rx="10" fill="#8fa37a"/><rect x="990" y="400" width="190" height="80" rx="8" fill="#a5b790"/><circle cx="1000" cy="600" r="38" fill="#3a3f48"/><circle cx="1200" cy="600" r="38" fill="#3a3f48"/></g>`}
    ${o.npc ? `<g stroke="#4a5060" stroke-width="5"><rect x="${o.npc}" y="430" width="70" height="150" rx="22" fill="#d9b98a"/><circle cx="${o.npc + 35}" cy="395" r="32" fill="#c79a74"/></g>` : ""}
    ${o.targets ? `<g stroke="#4a5060" stroke-width="5"><rect x="250" y="330" width="14" height="120" fill="#8e95a1"/><circle cx="257" cy="300" r="46" fill="#fff"/><circle cx="257" cy="300" r="26" fill="#ff4d4d"/><rect x="640" y="340" width="14" height="110" fill="#8e95a1"/><circle cx="647" cy="312" r="42" fill="#fff"/><circle cx="647" cy="312" r="23" fill="#ff4d4d"/><rect x="1020" y="330" width="14" height="120" fill="#8e95a1"/><circle cx="1027" cy="300" r="46" fill="#fff"/><circle cx="1027" cy="300" r="26" fill="#ff4d4d"/></g><path d="M0 640h1600" stroke="#ffd23c" stroke-width="10" stroke-dasharray="40 26"/>` : ""}
  </svg>`;
}
// Gợi ý tương tác trong cảnh: [F] chữ
const prompt = (x, y, text, key = "F") => `<div class="prompt hudtxt" style="left:${x}px;top:${y}px">${KEYBOARD ? kc(key) : ""}<span>${text}</span></div>`;
// Nhãn khu vực góc trên trái.
const placeChip = (text, sub) => `<div class="toast" style="left:16px;top:60px">${text}${sub ? `<span class="hint" style="margin-left:6px">${sub}</span>` : ""}</div>`;
