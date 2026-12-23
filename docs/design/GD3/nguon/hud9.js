const mini = (st = "") => `<div class="mini" style="${st}"><svg viewBox="0 0 140 140" width="100%" height="100%"><rect x="20" y="30" width="36" height="8" fill="#6f7f6a"/><rect x="90" y="50" width="8" height="40" fill="#6f7f6a"/><circle cx="112" cy="24" r="7" fill="#57d07a" stroke="#0b1a10" stroke-width="2"/><path d="M70 62l9 20-9-5-9 5z" fill="#fff" stroke="#0b1a10" stroke-width="2"/></svg></div>`;
const bagCell = () => `<div class="qbar"><div class="cell" style="width:54px;height:54px;background:#fff"><svg style="width:30px;height:30px;filter:invert(.72)"><use href="#t-bag"/></svg>${KEYBOARD ? `<span class="k" style="left:auto;right:5px">Tab</span>` : ""}</div></div>`;
// Cụm giữa đáy: thanh vũ khí chồng trên thanh dùng nhanh (Tuán chốt 22/12). o: { held, mag, reserve, t, mode, low, am1, am2, g2, name, phone, base }
function dock(o = {}) {
  const gun = (n, ic, am) => {
    const on = o.held === n;
    return `<div class="ws ${on ? "on" : ""} ${ic ? "" : "none"}"><img src="icons/${ic || "smg"}.png">${on
      ? `<div class="amo"><div class="r">${tierBadge(o.t, 20)}<b class="${o.low ? "low" : ""}">${o.mag}<span> / ${o.reserve}</span></b></div><svg><use href="#fm-${o.mode}"/></svg></div>`
      : (am != null ? `<span class="mg">${am}</span>` : "")}${KEYBOARD ? `<span class="k">${n}</span>` : ""}</div>`;
  };
  const top = !o.phone && !o.base ? `<div class="top"><span class="hudtxt" style="font:600 14px/1 Kanit">${o.name || NM("rifle")}</span><span style="display:flex;gap:8px;align-items:center">${o.held !== 3 ? `<span class="mode"><svg><use href="#fm-${o.mode}"/></svg>${MODE[LANG][o.mode]}${kc("B", true)}</span><span class="mode">${TXT[LANG].tier}${kc("T", true)}</span>` : ""}</span></div>` : "";
  const wb = o.base ? "" : `<div class="wbar">${gun(1, "rifle", o.am1)}${gun(2, o.g2 === undefined ? "smg" : o.g2, o.am2)}<div class="ws kn ${o.held === 3 ? "on" : ""}"><img src="icons/knife.png">${KEYBOARD ? `<span class="k">3</span>` : ""}</div></div>`;
  return `<div class="dock">${top}${wb}<div class="row">${quickBar("")}${bagCell()}</div></div>`;
}
const STATIC = "position:relative;left:auto;bottom:auto;transform:none";

// ================= 9a: PC =================


// ================= 9b: điện thoại (cấu trúc mới, Tuán gửi 22/12) =================
const tb = (ic, x, y, s, extra = "", st = "") => `<span class="tbtn" style="left:${x}px;top:${y}px;width:${s}px;height:${s}px;${st}"><svg><use href="#${ic}"/></svg>${extra}</span>`;
const ring = (x, y, s, pct, col) => `<span style="position:absolute;left:${x}px;top:${y}px;width:${s}px;height:${s}px;border-radius:50%;background:conic-gradient(${col} ${pct * 3.6}deg, rgba(20,24,32,.55) 0);-webkit-mask:radial-gradient(circle, transparent ${s / 2 - 5}px, #000 ${s / 2 - 4}px);mask:radial-gradient(circle, transparent ${s / 2 - 5}px, #000 ${s / 2 - 4}px)"></span>`;
const chip = (txt, x, y, red) => `<span style="position:absolute;left:${x}px;top:${y}px;height:22px;padding:0 9px;border-radius:11px;background:linear-gradient(var(--p1),var(--p2));border:2px solid ${red ? "var(--acc)" : "var(--ol)"};font:700 11px/18px Kanit;color:var(--tx);white-space:nowrap;transform:translateX(-100%)">${txt}</span>`;
const miniArmor = (ic, t, pct) => `<span style="display:flex;flex-direction:column;gap:2px;width:24px"><span style="position:relative;height:20px;border-radius:6px;border:2px solid var(--ol);background:#fff;display:flex;align-items:center;justify-content:center;overflow:hidden"><img src="icons/${ic}.png" style="max-width:17px;max-height:14px"><i style="position:absolute;left:0;right:0;bottom:0;height:3px;background:${tierColor(t)}"></i></span><span style="height:4px;border-radius:2px;background:var(--ol);overflow:hidden"><i style="display:block;height:100%;width:${pct}%;background:${pct < 25 ? "#ff9a3c" : "#57c46a"}"></i></span></span>`;
// Dải đọc nhanh giữa đáy: giáp, máu, thể lực, thanh vũ khí. Rộng 316.
function strip(o) {
  const top = o.base ? 336 : 296;
  const hp = `<div style="position:absolute;left:264px;top:${top}px;width:316px;height:26px;display:flex;align-items:flex-start;gap:5px">
    ${miniArmor("helmet4", 4, 80)}${miniArmor("armor4", 4, 92)}
    <div style="flex:1;display:flex;flex-direction:column;gap:3px;padding-top:2px">${bar(o.alert ? 60 : 90, "var(--hp)", o.alert ? { drain: 6, style: "height:15px;flex:none" } : { style: "height:15px;flex:none" })}${o.alert ? bar(40, "var(--st)", { thin: true, style: "height:8px;flex:none;border-width:2px" }) : ""}</div>
    <em class="hudtxt" style="font:800 17px/19px Kanit;font-style:normal;min-width:26px;text-align:right">${o.alert ? 58 : 72}</em></div>`;
  const badges = o.alert ? `<div style="position:absolute;left:264px;top:${top - 30}px;display:flex;gap:5px">${sbadge("bleed", { isNew: true, style: "width:26px;height:26px" })}${sbadge("stun", { ring: 60, sec: 4, style: "width:26px;height:26px" })}</div>` : "";
  const wb = o.base ? "" : `<div style="position:absolute;left:264px;top:326px;width:316px"><div class="wbar pw">
     <div class="ws on" style="flex:1;width:auto;justify-content:flex-start;gap:5px;padding:0 3px 0 5px"><img src="icons/rifle.png" style="max-width:62px;max-height:26px">${tierBadge(4, 16)}<b style="font:800 21px/1 Kanit;color:var(--tx)">24</b><span style="font:700 12px/1 Kanit;color:var(--dim);white-space:nowrap">/ 90</span><span style="margin-left:auto;width:36px;height:26px;border-radius:7px;background:var(--ol);display:flex;align-items:center;justify-content:center;flex:none"><svg style="width:24px;height:12px"><use href="#fm-auto"/></svg></span></div>
     <div class="ws" style="width:72px;justify-content:space-between;padding:0 6px 0 4px"><img src="icons/smg.png" style="max-width:40px;max-height:22px"><span style="font:800 12px/1 Kanit;color:#8b919e">30</span></div>
     <div class="ws" style="width:44px"><img src="icons/knife.png" style="max-width:32px;max-height:22px"></div>
    </div></div>`;
  return badges + hp + wb;
}
const QITEMS = [{ ic: "ammo_rifle", t: 4, badge: true, n: 60 }, null, null, null, { ic: "med_Gauze", t: 2 }, { ic: "water", t: 1 }, { ic: "med_FirstAidPouch", t: 3, sel: true }, { ic: "med_Painkillers", t: 2 }];
// o.mode: fight (đang chảy máu, gần thùng), calm, quick (đang giữ nút dùng nhanh), base
function phone2(o = {}) {
  const m = o.mode || "fight", base = m === "base", alert = m === "fight" || m === "quick" || m === "use";
  const quse = alert
    ? `<span style="position:absolute;left:576px;top:242px;width:56px;height:56px;border-radius:50%;background:#fff;border:3px solid var(--ol);outline:4px solid var(--acc);display:flex;align-items:center;justify-content:center;box-sizing:border-box"><img src="icons/med_Gauze.png" style="max-width:36px;max-height:34px"></span>${m === "use" ? "" : chip("Cầm máu", 568, 259, true)}`
    : `<span style="position:absolute;left:576px;top:242px;width:56px;height:56px;border-radius:50%;background:#fff;border:3px solid var(--ol);display:flex;align-items:center;justify-content:center;box-sizing:border-box"><img src="icons/med_FirstAidPouch.png" style="max-width:36px;max-height:34px"></span>`;
  const panel = m === "quick" ? `<div class="hudtxt" style="position:absolute;left:452px;top:84px;font:700 12px/1 Kanit;white-space:nowrap">Kéo tới món cần dùng rồi thả tay</div>
    <div class="panel qp" style="position:absolute;left:450px;top:102px;padding:8px;border-radius:14px;display:grid;grid-template-columns:repeat(4,46px);gap:5px;box-shadow:0 4px 0 var(--ol)">${QITEMS.map((it) => (it ? cell(Object.assign({ w: 46, h: 46, isz: 30 }, it)) : cell({ w: 46, h: 46, empty: true }))).join("")}</div>
    <span class="finger" style="left:572px;top:156px;width:36px;height:36px"></span>` : "";
  return `<div class="pz" style="${o.zoom ? `zoom:${o.zoom}` : ""}"><div class="screen phone">${sceneBg(false)}<div class="vig"></div>
   <div class="topbar-guide"><span>thanh của Roblox</span></div><span class="rbx" style="left:52px"></span><span class="rbx" style="left:90px"></span>
   ${ring(45, 46, 60, 70, "#ffd23c")}${tb("t-bag", 52, 53, 46)}
   ${alert ? `<span style="position:absolute;left:112px;top:62px;width:28px;height:28px;border-radius:9px;background:#fff;border:2px solid var(--ol);display:flex;align-items:center;justify-content:center;box-sizing:border-box"><svg style="width:15px;height:15px"><use href="#s-th"/></svg></span>` : ""}
   ${base ? "" : ring(650, 45, 58, 75, "#ffd23c") + tb("t-bulb", 657, 52, 44, "", "background:rgba(255,230,120,.45)")}
   ${mini("width:84px;height:84px;right:auto;left:709px;top:50px")}
   <div class="cross" style="top:44%"></div>
   <span style="position:absolute;left:119px;top:205px;width:22px;height:42px;border-radius:11px;background:linear-gradient(to top, rgba(255,255,255,.3), rgba(255,255,255,.06))"></span>
   ${o.noFight ? "" : tb("t-run", 108, 183, 44)}
   <span class="stick" style="left:70px;top:239px;width:120px;height:120px"></span>
   ${o.noStrip ? "" : strip({ base, alert })}
   ${base || o.noFight ? "" : tb("t-fire", 699, 263, 84) + tb("t-aim", 645, 238, 56) + tb("t-reload", 640, 304, 56, `<span style="position:absolute;right:-5px;top:-5px">${tierBadge(4, 19)}</span>`)}
   ${o.noFight ? "" : tb("t-roll", 699, 200, 56)}
   ${o.noFight ? "" : quse + `<span style="position:absolute;left:573px;top:235px;width:22px;height:22px;border-radius:50%;background:var(--ol);border:2px solid #fff;box-sizing:border-box;display:flex;align-items:center;justify-content:center"><svg viewBox="0 0 24 24" style="width:12px;height:12px" fill="none" stroke="#fff" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round"><path d="M6 15l6-6 6 6"/></svg></span>`}
   ${(m === "fight" || base || o.f) && !o.noHand ? tb("t-hand", 604, 174, 60, "", "background:rgba(255,255,255,.42)") + chip(o.f || (base ? "Mở rương" : "Mở thùng"), 598, 193) : ""}
   ${panel}
   <div class="safe-guide" style="left:47px;right:47px;top:44px;bottom:21px"></div>
   ${o.ann || ""}
  </div></div>`;
}
const pann = (n, x, y) => `<span class="ann" style="left:${x / 0.6}px;top:${y / 0.6}px;zoom:.6">${n}</span>`;
const pfig = (h, c) => `<div><div style="font:700 15px/1.3 Kanit;color:var(--chrome-text);margin:0 0 4px 12px">${c}</div>${h}</div>`;


// ================= 9d: căn cứ =================
const baseStatus = statusNew({ hp: 72, hpText: "72", wl: "light", kg: "12,5", wp: 28, style: "left:16px;top:16px;bottom:auto" }, H4, A4).replace(/<div class="srow"><svg class="si"><use href="#s-st"\/>.*?<\/div>\s*<div class="two">/s, '<div class="two">');

// ================= 9c: bảng nút =================
const bi = (ic, extra = "") => `<span class="bi"><svg><use href="#${ic}"/></svg>${extra}</span>`;


// ================= 9e: nút hủy khi đang dùng đồ (Tuán yêu cầu 22/12) =================
const XI = (s, w = 4) => `<svg viewBox="0 0 24 24" style="width:${s}px;height:${s}px" fill="none" stroke="#fff" stroke-width="${w}" stroke-linecap="round"><path d="M6 6l12 12M18 6L6 18"/></svg>`;
// Bảng tiến độ dưới tâm ngắm (UI/ProgressHud) kèm nút hủy. o: { w, label, sec, pct, key, btn, style }
const useBar = (o) => `<div style="position:absolute;display:flex;align-items:center;gap:8px;${o.style}">
  <div class="panel" style="width:${o.w}px;padding:8px 12px;border-radius:14px;box-shadow:0 4px 0 var(--ol);box-sizing:border-box">
   <div style="display:flex;justify-content:space-between;font:700 ${o.fs || 15}px/1.2 Kanit;margin-bottom:5px"><span>${o.label}</span><span style="color:var(--dim)">${o.sec}</span></div>
   ${bar(o.pct, "#57c46a", { style: "height:12px;flex:none" })}
  </div>
  <span style="position:relative;width:${o.btn}px;height:${o.btn}px;border-radius:50%;background:linear-gradient(#ff7a6a,#ef4040);border:3px solid var(--ol);box-shadow:0 4px 0 var(--ol);display:flex;align-items:center;justify-content:center;box-sizing:border-box;flex:none">${XI(o.btn * 0.5)}${o.key ? `<span style="position:absolute;right:-8px;bottom:-8px">${kc(o.key, true)}</span>` : ""}</span>
 </div>`;


// ================= 9f, 9g: bản đồ toàn màn =================
const T = (x, y, s, fs = 13, anchor = "middle", col = "#2f2a26") => `<text x="${x}" y="${y}" font-family="Kanit" font-weight="700" font-size="${fs}" text-anchor="${anchor}" fill="${col}" stroke="#fff" stroke-width="3" paint-order="stroke">${s}</text>`;
const ME = (x, y, r = 0) => `<path d="M0 -11l9 20-9-5-9 5z" transform="translate(${x} ${y}) rotate(${r})" fill="#fff" stroke="#0b1a10" stroke-width="2.5"/>`;
const RANGE = (x, y, r) => `<circle cx="${x}" cy="${y}" r="${r}" fill="rgba(255,255,255,.22)" stroke="#fff" stroke-width="2" stroke-dasharray="5 5"/>`;
const raidMap = (lb = 1) => `<svg viewBox="0 0 400 400" width="100%" height="100%" style="display:block"><rect width="400" height="400" fill="#bfe3a6"/>
  <g fill="#6f7f6a"><rect x="60" y="70" width="70" height="14"/><rect x="250" y="110" width="14" height="80"/><rect x="90" y="250" width="50" height="50"/><rect x="290" y="270" width="60" height="16"/><rect x="180" y="330" width="16" height="40"/><rect x="40" y="170" width="16" height="44"/></g>
  <g fill="#9aa88f"><rect x="150" y="120" width="20" height="8"/><rect x="210" y="240" width="8" height="20"/><rect x="320" y="200" width="20" height="8"/><rect x="120" y="340" width="20" height="8"/></g>
  <rect x="160" y="150" width="90" height="80" fill="none" stroke="#4a5060" stroke-width="3" stroke-dasharray="8 5"/>${lb ? T(205, 194, "Trại lớn") : ""}
  <rect x="286" y="46" width="60" height="50" fill="rgba(255,154,60,.25)" stroke="#ff9a3c" stroke-width="3"/>${lb ? T(316, 76, "Khu nhiệm vụ", 12) : ""}
  <circle cx="44" cy="44" r="13" fill="#57d07a" stroke="#0b1a10" stroke-width="3"/>${lb ? T(64, 49, "Điểm rút A", 13, "start") : ""}
  <circle cx="352" cy="352" r="13" fill="#57d07a" stroke="#0b1a10" stroke-width="3"/>${lb ? T(332, 357, "Điểm rút B", 13, "end") : ""}
  ${RANGE(130, 300, 46)}${ME(130, 300, 30)}</svg>`;
const baseMap = () => `<svg viewBox="0 0 400 400" width="100%" height="100%" style="display:block"><rect width="400" height="400" fill="#d9dde6"/>
  <rect x="30" y="40" width="340" height="320" fill="#eef1f6" stroke="#4a5060" stroke-width="3"/>
  <g stroke="#4a5060" stroke-width="2.5"><rect x="46" y="56" width="120" height="80" fill="#cfe0ff"/><rect x="250" y="56" width="104" height="70" fill="#ffe2b8"/><rect x="46" y="250" width="150" height="94" fill="#d6f0c8"/><rect x="270" y="270" width="84" height="74" fill="#f6d5d5"/></g>
  ${T(106, 100, "Bãi xe ra trận")}${T(302, 95, "Thang máy")}${T(121, 301, "Khu tập bắn")}${T(312, 311, "Gói khởi đầu", 12)}
  ${RANGE(220, 190, 60)}${ME(220, 190, -40)}</svg>`;
const lg = (sw, s) => `<div style="display:flex;align-items:center;gap:8px;font:600 14px/1.2 Kanit">${sw}<span>${s}</span></div>`;
const LEG_RAID = lg(`<svg width="20" height="20" viewBox="-12 -13 24 26">${ME(0, 0)}</svg>`, "Bạn") + lg(`<i style="width:16px;height:16px;border-radius:50%;background:#57d07a;border:2px solid #0b1a10;margin:0 2px"></i>`, "Điểm rút") + lg(`<i style="width:16px;height:14px;background:rgba(255,154,60,.25);border:2px solid #ff9a3c;margin:0 2px"></i>`, "Khu nhiệm vụ") + lg(`<i style="width:16px;height:14px;border:2px dashed #4a5060;margin:0 2px"></i>`, "Trại lớn") + lg(`<i style="width:16px;height:10px;background:#6f7f6a;margin:0 4px"></i>`, "Vật cản") + lg(`<i style="width:16px;height:16px;border-radius:50%;border:2px dashed #4a5060;background:#fff;margin:0 2px"></i>`, "Vùng bản đồ nhỏ thấy");
const LEG_BASE = lg(`<svg width="20" height="20" viewBox="-12 -13 24 26">${ME(0, 0)}</svg>`, "Bạn") + lg(`<i style="width:16px;height:14px;background:#cfe0ff;border:2px solid #4a5060;margin:0 2px"></i>`, "Khu trong căn cứ") + lg(`<i style="width:16px;height:16px;border-radius:50%;border:2px dashed #4a5060;background:#fff;margin:0 2px"></i>`, "Vùng bản đồ nhỏ thấy");
const closeBtn = (s, key) => `<span style="position:relative;width:${s}px;height:${s}px;border-radius:50%;background:linear-gradient(#ff7a6a,#ef4040);border:3px solid var(--ol);box-shadow:0 3px 0 var(--ol);display:flex;align-items:center;justify-content:center;box-sizing:border-box;flex:none">${XI(s * 0.5)}${key ? `<span style="position:absolute;right:-10px;bottom:-8px">${kc(key, true)}</span>` : ""}</span>`;
// Bảng bản đồ. o: { size, title, sub, map, leg, key, legW, fs }
const mapPanel = (o) => `<div class="panel" style="position:absolute;left:50%;top:50%;transform:translate(-50%,-50%);padding:${o.pad || 14}px;display:flex;gap:${o.pad || 14}px;z-index:30">
  <div style="width:${o.size}px;height:${o.size}px;border:3px solid var(--ol);border-radius:12px;overflow:hidden;flex:none">${o.map}</div>
  <div style="width:${o.legW}px;display:flex;flex-direction:column;gap:${o.gap || 10}px">
   <div style="display:flex;justify-content:space-between;align-items:flex-start;gap:8px"><div><div style="font:800 ${o.fs || 22}px/1.1 Kanit">${o.title}</div><div style="font:600 13px/1.3 Kanit;color:var(--dim)">${o.sub}</div></div>${closeBtn(o.btn || 40, o.key)}</div>
   ${o.leg}
  </div></div>`;
const DIM = `<div style="position:absolute;inset:0;background:rgba(8,12,18,.55);z-index:20"></div>`;

const stickTop = `<span class="stick" style="left:70px;top:239px;width:120px;height:120px;z-index:25"></span>`;

