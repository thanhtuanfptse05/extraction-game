// ================= GĐ3.1: tổ đội, bảng điều khiển, gục và cứu, xem đồng đội =================
// Chữ: khóa chuỗi đề xuất, en là gốc, vi viết tay. de chỉ để kiểm chữ dài.
const G = {
  "squad.panel_title": { vi: "Bảng điều khiển", en: "Control panel", de: "Einsatzzentrale" },
  "squad.panel_sub": { vi: "Bãi xe · chọn trận", en: "Car park · pick a raid", de: "Parkplatz · Einsatz wählen" },
  "squad.map": { vi: "Bản đồ", en: "Map", de: "Karte" },
  "squad.level": { vi: "Mức độ", en: "Difficulty", de: "Schwierigkeit" },
  "squad.mode": { vi: "Chế độ", en: "Mode", de: "Modus" },
  "squad.level_easy": { vi: "Dễ", en: "Easy", de: "Leicht" },
  "squad.level_normal": { vi: "Thường", en: "Normal", de: "Normal" },
  "squad.level_hard": { vi: "Khó", en: "Hard", de: "Schwer" },
  "squad.level_only": { vi: "Map này chỉ có mức {level}", en: "This map only has {level}", de: "Diese Karte hat nur {level}" },
  "squad.mode_pve": { vi: "PvE", en: "PvE", de: "PvE" },
  "squad.mode_pvp": { vi: "PvP", en: "PvP", de: "PvP" },
  "squad.soon": { vi: "Sắp có", en: "Coming soon", de: "Demnächst" },
  "squad.map_first": { vi: "Map đầu tiên", en: "First map", de: "Erste Karte" },
  "squad.map_test": { vi: "Map thử", en: "Test map", de: "Testkarte" },
  "squad.dev_only": { vi: "Chỉ có ở game Dev", en: "Dev game only", de: "Nur im Dev-Spiel" },
  "squad.rules": { vi: "Điều kiện vào trận", en: "Entry rules", de: "Zutrittsregeln" },
  "squad.rule_tier": { vi: "Giáp, đạn, đồ sửa giáp: tối đa cấp {max}", en: "Armour, ammo, repair kits: tier {max} at most", de: "Rüstung, Munition, Reparatursets: höchstens Stufe {max}" },
  "squad.rule_tier_range": { vi: "Giáp, đạn, đồ sửa giáp: cấp {min} đến {max}", en: "Armour, ammo, repair kits: tier {min} to {max}", de: "Rüstung, Munition, Reparatursets: Stufe {min} bis {max}" },
  "squad.rule_cap": { vi: "Giá trị trang bị: tối đa {max}", en: "Gear value: {max} at most", de: "Ausrüstungswert: höchstens {max}" },
  "squad.rule_floor": { vi: "Giá trị trang bị: tối thiểu {min}", en: "Gear value: at least {min}", de: "Ausrüstungswert: mindestens {min}" },
  "squad.rule_no_floor": { vi: "Không có mức tối thiểu", en: "No minimum", de: "Kein Mindestwert" },
  "squad.you_have": { vi: "Bạn: {value}", en: "You: {value}", de: "Du: {value}" },
  "squad.tier_n": { vi: "cấp {n}", en: "tier {n}", de: "Stufe {n}" },
  "squad.title": { vi: "Tổ đội ({n}/{max})", en: "Squad ({n}/{max})", de: "Trupp ({n}/{max})" },
  "squad.leader": { vi: "Trưởng tổ đội", en: "Squad leader", de: "Truppführer" },
  "squad.you": { vi: "Bạn", en: "You", de: "Du" },
  "squad.empty_slot": { vi: "Chỗ trống", en: "Empty slot", de: "Freier Platz" },
  "squad.invite": { vi: "Mời", en: "Invite", de: "Einladen" },
  "squad.leave_squad": { vi: "Rời tổ đội", en: "Leave squad", de: "Trupp verlassen" },
  "squad.give_lead": { vi: "Trao quyền trưởng", en: "Make leader", de: "Zum Anführer machen" },
  "squad.ready": { vi: "Sẵn sàng", en: "Ready", de: "Bereit" },
  "squad.not_ready": { vi: "Chưa sẵn sàng", en: "Not ready", de: "Nicht bereit" },
  "squad.unready": { vi: "Hủy sẵn sàng", en: "Not ready", de: "Bereitschaft aufheben" },
  "squad.enter": { vi: "Vào trận", en: "Start raid", de: "Einsatz starten" },
  "squad.wait_ready": { vi: "Chờ {name} sẵn sàng", en: "Waiting for {name} to be ready", de: "Warte auf {name}" },
  "squad.all_ready": { vi: "Cả tổ đội đã sẵn sàng", en: "The whole squad is ready", de: "Der ganze Trupp ist bereit" },
  "squad.leader_picks": { vi: "{name} chọn trận. Bạn chỉ cần sẵn sàng.", en: "{name} picks the raid. You only need to get ready.", de: "{name} wählt den Einsatz. Du musst nur bereit sein." },
  "squad.leader_starts": { vi: "Chờ {name} bấm vào trận", en: "Waiting for {name} to start", de: "Warte, bis {name} startet" },
  "squad.blocked": { vi: "Chưa đủ điều kiện", en: "Entry rules not met", de: "Zutrittsregeln nicht erfüllt" },
  "squad.blocked_hint": { vi: "Một người thiếu điều kiện thì cả tổ đội chưa vào được", en: "If one member fails a rule, the whole squad cannot enter", de: "Erfüllt ein Mitglied eine Regel nicht, kann der ganze Trupp nicht starten" },
  "squad.fail_tier": { vi: "{item} cấp {tier}, map này tối đa cấp {max}", en: "{item} is tier {tier}, this map allows tier {max}", de: "{item} hat Stufe {tier}, diese Karte erlaubt Stufe {max}" },
  "squad.fail_tier_safe": { vi: "{item} cấp {tier} trong ô an toàn, tối đa cấp {max}", en: "{item} tier {tier} in the safe box, tier {max} at most", de: "{item} Stufe {tier} im Sicherheitsfach, höchstens Stufe {max}" },
  "squad.fail_cap": { vi: "Giá trị trang bị {value}, vượt {over}", en: "Gear value {value}, {over} over the limit", de: "Ausrüstungswert {value}, {over} über dem Limit" },
  "squad.fail_floor": { vi: "Giá trị trang bị {value}, thiếu {under}", en: "Gear value {value}, {under} short", de: "Ausrüstungswert {value}, es fehlen {under}" },
  "squad.tab_friends": { vi: "Bạn bè ({n})", en: "Friends ({n})", de: "Freunde ({n})" },
  "squad.tab_base": { vi: "Cùng căn cứ ({n})", en: "This base ({n})", de: "Diese Basis ({n})" },
  "squad.invite_title": { vi: "Mời vào tổ đội", en: "Invite to squad", de: "In den Trupp einladen" },
  "squad.where_here": { vi: "Đang ở căn cứ này", en: "In this base", de: "In dieser Basis" },
  "squad.where_other": { vi: "Đang ở {base}", en: "In {base}", de: "In {base}" },
  "squad.where_raid": { vi: "Đang trong trận", en: "In a raid", de: "Im Einsatz" },
  "squad.where_off": { vi: "Không mở game", en: "Not in the game", de: "Nicht im Spiel" },
  "squad.where_squad": { vi: "Đã có tổ đội", en: "Already in a squad", de: "Bereits in einem Trupp" },
  "squad.invited": { vi: "Đã mời · {seconds} s", en: "Invited · {seconds} s", de: "Eingeladen · {seconds} s" },
  "squad.invite_from": { vi: "{name} mời bạn vào tổ đội", en: "{name} invites you to a squad", de: "{name} lädt dich in den Trupp ein" },
  "squad.invite_move": { vi: "Nhận lời thì bạn được chuyển sang {base} của {name}.", en: "If you accept, you are moved to {name}'s {base}.", de: "Wenn du annimmst, wechselst du zu {base} von {name}." },
  "squad.invite_same": { vi: "Ra bãi xe để cùng sẵn sàng.", en: "Meet at the car park to get ready.", de: "Trefft euch am Parkplatz." },
  "squad.accept": { vi: "Nhận lời", en: "Accept", de: "Annehmen" },
  "squad.decline": { vi: "Từ chối", en: "Decline", de: "Ablehnen" },
  "squad.you_joined": { vi: "Bạn đã vào tổ đội của {name}", en: "You joined {name}'s squad", de: "Du bist dem Trupp von {name} beigetreten" },
  "squad.joined": { vi: "{name} đã vào tổ đội", en: "{name} joined the squad", de: "{name} ist dem Trupp beigetreten" },
  "squad.declined": { vi: "{name} đã từ chối", en: "{name} declined", de: "{name} hat abgelehnt" },
  "squad.base_full": { vi: "Căn cứ của {name} đã đầy", en: "{name}'s base is full", de: "Die Basis von {name} ist voll" },
  "squad.go_car": { vi: "Ra bãi xe để sẵn sàng", en: "Go to the car park to get ready", de: "Geh zum Parkplatz, um bereit zu sein" },
  "down.you": { vi: "Bạn đã gục", en: "You are down", de: "Du bist am Boden" },
  "down.wait": { vi: "{name} còn {seconds} s để cứu bạn", en: "{name} has {seconds} s to revive you", de: "{name} hat {seconds} s, um dich zu retten" },
  "down.being_saved": { vi: "{name} đang cứu bạn", en: "{name} is reviving you", de: "{name} belebt dich wieder" },
  "down.locked": { vi: "Đang gục: không bắn, không dùng đồ", en: "Down: no shooting, no items", de: "Am Boden: kein Schießen, keine Gegenstände" },
  "down.give_up": { vi: "Giữ để bỏ cuộc", en: "Hold to give up", de: "Halten, um aufzugeben" },
  "down.giving_up": { vi: "Đang bỏ cuộc", en: "Giving up", de: "Du gibst auf" },
  "down.mate": { vi: "Gục · {seconds} s", en: "Down · {seconds} s", de: "Am Boden · {seconds} s" },
  "down.hold": { vi: "Giữ để cứu {name}", en: "Hold to revive {name}", de: "Halten, um {name} zu retten" },
  "down.saving": { vi: "Đang cứu {name}", en: "Reviving {name}", de: "{name} wird gerettet" },
  "down.release": { vi: "Thả ra để dừng", en: "Release to stop", de: "Loslassen zum Abbrechen" },
  "down.saved": { vi: "Đã cứu {name}", en: "{name} revived", de: "{name} gerettet" },
  "down.extract_warn": { vi: "{name} đang gục. Bạn rút thì {name} chết.", en: "{name} is down. If you extract, {name} dies.", de: "{name} ist am Boden. Wenn du gehst, stirbt {name}." },
  "down.extract_self": { vi: "Đang gục thì không rút được", en: "You cannot extract while down", de: "Am Boden kannst du nicht entkommen" },
  "mate.dead": { vi: "Đã chết", en: "Dead", de: "Tot" },
  "mate.out": { vi: "Đã rút", en: "Extracted", de: "Entkommen" },
  "watch.dead_title": { vi: "Bạn đã chết", en: "You died", de: "Du bist gestorben" },
  "watch.out_title": { vi: "Bạn đã rút", en: "You extracted", de: "Du bist entkommen" },
  "watch.still_in": { vi: "{name} vẫn đang trong trận.", en: "{name} is still in the raid.", de: "{name} ist noch im Einsatz." },
  "watch.watch": { vi: "Xem {name}", en: "Watch {name}", de: "{name} zusehen" },
  "watch.leave": { vi: "Về căn cứ", en: "Back to base", de: "Zur Basis" },
  "watch.watching": { vi: "Đang xem {name}", en: "Watching {name}", de: "Du siehst {name} zu" },
  "watch.note": { vi: "Tổng kết của bạn hiện khi bạn về căn cứ.", en: "Your summary shows when you go back to base.", de: "Deine Übersicht erscheint, wenn du zur Basis gehst." },
};
let GL = "vi";
const tx = (k, p) => { let s = (G[k] || {})[GL] || (G[k] || {}).en || k; if (p) for (const x in p) s = s.split(`{${x}}`).join(p[x]); return s; };
const ME_N = "Khoa_21", MATE = "Minh_92", BASE = "Căn cứ 12";
const AVC = { [ME_N]: "#f08a3c", [MATE]: "#4c9bf0", Lan_07: "#a66bf0", Huy_33: "#3fae6a", Thu_88: "#e25a8a", An_15: "#7d8796" };
const av = (n) => `<span class="av" style="background:${AVC[n] || "#7d8796"}">${n[0]}</span>`;
const SV = (d, s = 14, col = "#fff", w = 3, fill = "none") => `<svg viewBox="0 0 24 24" style="width:${s}px;height:${s}px;flex:none" fill="${fill}" stroke="${col}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round">${d}</svg>`;
const I_CHECK = `<path d="M5 12l5 5 9-10"/>`, I_X = `<path d="M6 6l12 12M18 6L6 18"/>`, I_MINUS = `<path d="M6 12h12"/>`;
const I_LOCK = `<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>`;
const I_CROWN = `<path d="M3 18h18l-1.5-10-4.5 4-3-7-3 7-4.5-4z"/>`;
const I_EYE = `<path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7-10-7-10-7z"/><circle cx="12" cy="12" r="3"/>`;
const I_DOWN = `<circle cx="6" cy="9" r="2.6"/><path d="M9.5 13h9.5M10 13l-3 5M15 13l3 5"/>`;
const I_PLUS = `<path d="M12 5v14M5 12h14"/>`;
const crown = (s = 13) => SV(I_CROWN, s, "#4a5060", 2, "#ffd23c");
const dot = (kind) => kind === "ok" ? `<span class="dot" style="background:#57c46a">${SV(I_CHECK, 10)}</span>` : kind === "bad" ? `<span class="dot" style="background:#ef4040">${SV(I_X, 10)}</span>` : `<span class="dot" style="background:#cfd4dc">${SV(I_MINUS, 10, "#4a5060")}</span>`;
const LVC = { easy: "#3fae6a", normal: "#e0a020", hard: "#e0483c" };
const lv = (k) => `<span class="lv" style="background:${LVC[k]}">${tx("squad.level_" + k)}</span>`;
const thumb = (k) => k === "first"
  ? `<svg viewBox="0 0 76 54" width="100%" height="100%"><rect width="76" height="54" fill="#bfe3a6"/><path d="M0 40l18-16 14 10 16-20 28 26v14H0z" fill="#8fbf7a"/><rect x="30" y="30" width="12" height="8" fill="#6f7f6a"/><circle cx="62" cy="12" r="5" fill="#57d07a" stroke="#0b1a10" stroke-width="1.5"/></svg>`
  : `<svg viewBox="0 0 76 54" width="100%" height="100%"><rect width="76" height="54" fill="#d9dde6"/><g fill="#9aa3b2"><rect x="8" y="8" width="20" height="10"/><rect x="44" y="26" width="10" height="20"/><rect x="14" y="32" width="16" height="12"/></g></svg>`;
// Thẻ thành viên. o: { n, lead, me, st: "ok"|"no"|"bad"|null, act: html }
const member = (o) => `<div class="mb${o.st === "bad" ? " bad" : ""}">${av(o.n)}<div style="min-width:0"><div class="nm">${o.n}${o.me ? ` <span style="font-weight:600;color:var(--dim)">(${tx("squad.you")})</span>` : ""}</div>${o.lead ? `<div class="rl">${crown()}${tx("squad.leader")}</div>` : ""}</div>${o.st ? `<span class="st ${o.st}">${o.st === "ok" ? SV(I_CHECK, 10, "#1d5a1f") + tx("squad.ready") : o.st === "bad" ? tx("squad.blocked") : tx("squad.not_ready")}</span>` : `<span style="margin-left:auto"></span>`}${o.act || ""}</div>`;
const emptySlot = () => `<div class="mb empty"><span>${tx("squad.empty_slot")}</span><span class="sbtn b">${SV(I_PLUS, 11)}${tx("squad.invite")}</span></div>`;
// Bảng điều khiển. o: { state: solo|wait|ready|member|memberReady|blocked, phone, hard }
function cp(o = {}) {
  const st = o.state || "solo", squad = st !== "solo", hard = !!o.hard;
  const maps = `<div class="sec"><h3>${tx("squad.map")}</h3>
    <div class="mapc${hard ? "" : " on"}"><div class="th">${thumb("first")}</div><div><div class="nm">${tx("squad.map_first")}</div><div class="ds">${lv("easy")}</div></div></div>
    <div class="mapc${hard ? " on" : ""}"><div class="th">${thumb("test")}</div><div><div class="nm">${tx("squad.map_test")}</div><div class="ds">${lv("hard")} ${tx("squad.dev_only")}</div></div></div></div>`;
  const level = `<div class="sec"><h3>${tx("squad.level")}</h3><div class="seg"><span class="${hard ? "dis" : "on"}">${tx("squad.level_easy")}</span><span class="dis">${tx("squad.level_normal")}</span><span class="${hard ? "on" : "dis"}">${tx("squad.level_hard")}</span></div><div class="nt">${tx("squad.level_only", { level: tx(hard ? "squad.level_hard" : "squad.level_easy") })}</div></div>`;
  const mode = `<div class="sec"><h3>${tx("squad.mode")}</h3><div class="seg"><span class="on">${tx("squad.mode_pve")}</span><span class="dis">${SV(I_LOCK, 13, "#6a6055", 2.5)}${tx("squad.mode_pvp")} <small>${tx("squad.soon")}</small></span></div></div>`;
  const bad = st === "blocked";
  const rules = `<div class="sec"><h3>${tx("squad.rules")}</h3>
    <div class="cr${bad ? " bad" : ""}">${dot(bad ? "bad" : "ok")}<span>${hard ? tx("squad.rule_tier_range", { min: 3, max: 5 }) : tx("squad.rule_tier", { max: 3 })}</span><span class="v">${tx("squad.you_have", { value: tx("squad.tier_n", { n: hard ? 4 : 3 }) })}</span></div>
    <div class="cr${bad ? " bad" : ""}">${dot(bad ? "bad" : "ok")}<span>${tx("squad.rule_cap", { max: hard ? "60.000" : "12.000" })}</span><span class="v">${tx("squad.you_have", { value: bad ? "14.200" : "8.450" })}</span></div>
    <div class="cr">${dot(hard ? "ok" : "none")}<span>${hard ? tx("squad.rule_floor", { min: "5.000" }) : tx("squad.rule_no_floor")}</span>${hard ? `<span class="v">${tx("squad.you_have", { value: "8.450" })}</span>` : ""}</div></div>`;
  const fails = bad ? `<div class="sec" style="border-color:#c62828;background:#ffe9e6"><h3 style="color:#c62828">${tx("squad.blocked")}</h3>
    <div class="cr bad">${dot("bad")}<span><b>${MATE}</b> · ${tx("squad.fail_tier", { item: "Giáp thân", tier: 5, max: 3 })}</span></div>
    <div class="cr bad">${dot("bad")}<span><b>${MATE}</b> · ${tx("squad.fail_tier_safe", { item: "Đạn súng trường", tier: 4, max: 3 })}</span></div>
    <div class="cr bad">${dot("bad")}<span><b>${tx("squad.you")}</b> · ${tx("squad.fail_cap", { value: "14.200", over: "2.200" })}</span></div></div>` : "";
  const amLead = st !== "member" && st !== "memberReady";
  const acts = squad ? `<div class="acts">${amLead && !o.phone ? `<span class="sbtn">${crown(11)}${tx("squad.give_lead")}</span>` : ""}<span class="sbtn">${tx("squad.leave_squad")}</span></div>` : "";
  const team = `<div class="sec"><h3 style="display:flex;justify-content:space-between;align-items:center"><span>${tx("squad.title", { n: squad ? 2 : 1, max: 2 })}</span>${squad && o.phone ? `<span class="sbtn" style="height:20px;font-size:10px;text-transform:none;letter-spacing:0">${tx("squad.leave_squad")}</span>` : ""}</h3>
    ${amLead
      ? member({ n: ME_N, me: 1, lead: 1, st: bad ? "bad" : null }) + (squad ? member({ n: MATE, st: bad ? "bad" : st === "wait" ? "no" : "ok" }) : emptySlot())
      : member({ n: MATE, lead: 1 }) + member({ n: ME_N, me: 1, st: st === "memberReady" ? "ok" : "no" })}
    ${o.phone ? "" : acts}</div>`;
  const line = { solo: "", wait: tx("squad.wait_ready", { name: MATE }), ready: tx("squad.all_ready"), member: tx("squad.leader_picks", { name: MATE }), memberReady: tx("squad.leader_starts", { name: MATE }), blocked: tx("squad.blocked_hint") }[st];
  const btn = { solo: `<span class="btn ok">${tx("squad.enter")}</span>`, wait: `<span class="btn dis" style="background:#cfd4dc;color:#7d8796;box-shadow:none">${tx("squad.enter")}</span>`, ready: `<span class="btn ok">${tx("squad.enter")}</span>`, member: `<span class="btn ok">${tx("squad.ready")}</span>`, memberReady: `<span class="btn neu">${tx("squad.unready")}</span>`, blocked: `<span class="btn dis" style="background:#cfd4dc;color:#7d8796;box-shadow:none">${tx("squad.enter")}</span>` }[st];
  const foot = `<div class="foot">${line ? `<div class="ln${bad ? " bad" : ""}">${line}</div>` : ""}${btn}</div>`;
  const head = `<div class="cph"><b>${tx("squad.panel_title")}</b><span class="s">${tx("squad.panel_sub")}</span>${closeBtn(o.phone ? 32 : 36)}</div>`;
  if (o.phone) return `<div class="panel cp pho" style="${o.style || ""}">${head}<div class="cpg"><div class="cpc">${maps}${level}${mode}</div><div class="cpc">${bad ? fails : rules}${team}${foot}</div></div></div>`;
  return `<div class="panel cp" style="${o.style || ""}">${head}<div class="cpg"><div class="cpc">${maps}</div><div class="cpc">${level}${mode}${rules}${fails}</div><div class="cpc">${team}${foot}</div></div></div>`;
}
const CENTER = "position:absolute;left:50%;top:50%;transform:translate(-50%,-50%);z-index:30";
const pcBase = (inner) => `<div class="screen">${sceneBg(false)}<div class="vig"></div>${baseStatus}${mini()}<div class="mid">${dock({ base: true })}</div>${inner}</div>`;
const zoomed = (z, h, cap) => `<div><div class="fcap">${cap || ""}</div><div style="zoom:${z}">${h}</div></div>`;
const TMP = `<span class="tmp">TẠM</span>`;
const pcStatusBase = statusNew({ hp: 72, hpText: "72", wl: "light", kg: "12,5", wp: 28 }, H4, A4).replace(/<div class="srow"><svg class="si"><use href="#s-st"\/>.*?<\/div>\s*<div class="two">/s, '<div class="two">');
const pcBase3 = (inner) => `<div class="screen">${sceneBg(false)}<div class="vig"></div>${pcStatusBase}${mini()}<div class="mid">${dock({ base: true })}</div>${inner}</div>`;
const pcRaid = (inner, o = {}) => `<div class="screen">${o.grey ? `<div class="grey" style="position:absolute;inset:0">${sceneBg(false)}</div>` : sceneBg(false)}<div class="vig"></div>${o.red ? `<div class="red"></div>` : ""}
  ${statusNew({ badges: o.badges || "", hp: o.hp ?? 72, hpText: String(o.hp ?? 72), st: 80, stText: "80", wl: "medium", kg: "31,4", wp: 70 }, H4, A4)}
  <div style="opacity:${o.lock ? 0.35 : 1}">${quickBar()}${weaponCluster({ held: 1, name: NM("rifle"), mag: 24, reserve: 90, t: 4, mode: "auto", am2: 30 })}</div>
  ${o.noMini ? "" : mini()}${o.noCross ? "" : `<div class="cross" style="top:44%"></div>`}${inner}</div>`;
const figure = (x, y, down, s = 1) => `<svg style="position:absolute;left:${x}px;top:${y}px;z-index:4;transform:${down ? "rotate(90deg)" : "none"} scale(${s})" width="60" height="130" viewBox="0 0 60 130"><circle cx="30" cy="18" r="14" fill="#c49a78"/><path d="M16 14a14 14 0 0 1 28 0z" fill="#3a2a20"/><rect x="12" y="34" width="36" height="52" rx="10" fill="#34506e"/><rect x="16" y="86" width="11" height="40" rx="4" fill="#232a36"/><rect x="33" y="86" width="11" height="40" rx="4" fill="#232a36"/></svg>`;
// Thẻ đồng đội. o: { state: ok|down|dead|out, hp, sec, s (nhỏ, điện thoại), style }
const mateCard = (o = {}) => { const st = o.state || "ok"; return `<div class="mc${o.s ? " s" : ""}${st === "down" ? " down" : st !== "ok" ? " gone" : ""}" style="${o.style}">${av(MATE)}<span>${MATE}</span>${st === "ok" ? `<span class="hb"><i style="width:${o.hp ?? 64}%"></i></span>` : st === "down" ? `<span style="color:#c62828;display:inline-flex;align-items:center;gap:4px">${SV(I_DOWN, o.s ? 12 : 16, "#c62828", 2.5)}${tx("down.mate", { seconds: o.sec ?? 42 })}</span>` : `<span>${tx(st === "dead" ? "mate.dead" : "mate.out")}</span>`}</div>`; };
const tag = (x, y, hp = 64) => `<div class="tag" style="left:${x}px;top:${y}px"><b>${MATE}</b><i><u style="width:${hp}%"></u></i></div>`;
const dm = (x, y, o = {}) => `<div class="dm" style="left:${x}px;top:${y}px">${o.arrow ? `<svg width="18" height="14" viewBox="0 0 18 14" style="transform:rotate(${o.arrow}deg);order:${o.arrow === 180 ? 3 : 0}"><path d="M9 0l9 14H0z" fill="#ef4040" stroke="#fff" stroke-width="2"/></svg>` : ""}<span class="c">${SV(I_DOWN, 26, "#fff", 2.6)}</span><b>${o.sec ?? 42} s${o.dist ? ` · ${o.dist} m` : ""}</b></div>`;
const mateDot = (st) => `<span style="position:absolute;${st};width:12px;height:12px;border-radius:50%;background:#4c9bf0;border:2px solid #0b1a10;z-index:6"></span>`;
const holdBar = (o) => `<div class="panel" style="position:absolute;${o.style};width:${o.w}px;padding:8px 12px;border-radius:14px;box-shadow:0 4px 0 var(--ol);box-sizing:border-box;z-index:18">
   <div style="display:flex;justify-content:space-between;font:700 ${o.fs || 15}px/1.2 Kanit;margin-bottom:5px"><span>${o.label}</span><span style="color:var(--dim)">${o.sec}</span></div>
   ${bar(o.pct, "#57c46a", { style: "height:12px;flex:none" })}<div style="font:600 ${(o.fs || 15) - 3}px/1.2 Kanit;color:var(--dim);margin-top:4px">${o.sub}</div></div>`;
const banner = (o) => `<div class="panel bn" style="${o.style}"><div class="t${o.g ? " g" : ""}">${o.t}</div><div>${o.s}</div>${o.pct != null ? `<div class="tbar" style="height:10px;border-radius:5px"><i style="width:${o.pct}%;background:${o.g ? "#57c46a" : "#ef4040"}"></i></div>` : ""}${o.x ? `<div style="font:600 12px/1.3 Kanit;color:var(--dim);margin-top:6px">${o.x}</div>` : ""}</div>`;
// Danh sách mời. o: { phone, style }
const invRow = (n, where, state) => `<div class="mb" style="${state === "off" ? "opacity:.5" : ""}">${av(n)}<div style="min-width:0"><div class="nm">${n}</div><div class="rl">${where}</div></div><span style="margin-left:auto"></span>${state === "invite" ? `<span class="sbtn b">${tx("squad.invite")}</span>` : state === "sent" ? `<span class="sbtn d">${tx("squad.invited", { seconds: 24 })}</span>` : ""}</div>`;
const invList = (o = {}) => `<div class="panel inv${o.phone ? " pho" : ""}" style="${o.style || ""}"><div class="cph" style="margin-bottom:8px"><b style="font-size:${o.phone ? 15 : 19}px">${tx("squad.invite_title")}</b><span class="s"></span>${closeBtn(o.phone ? 30 : 32)}</div>
   <div class="tabs"><span class="tab on">${tx("squad.tab_friends", { n: 4 })}</span><span class="tab">${tx("squad.tab_base", { n: 6 })}</span></div>
   ${invRow(MATE, tx("squad.where_here"), "sent")}${invRow("Lan_07", tx("squad.where_other", { base: "Căn cứ 7" }), "invite")}${invRow("Huy_33", tx("squad.where_raid"), "off")}${o.phone ? "" : invRow("Thu_88", tx("squad.where_off"), "off")}</div>`;
// Thẻ lời mời. o: { other, keys, style, w }
const icard = (o = {}) => `<div class="panel icard" style="${o.w ? `width:${o.w}px;` : ""}${o.style || ""}"><div style="display:flex;gap:10px;align-items:center">${av(MATE)}<div><div class="t">${tx("squad.invite_from", { name: MATE })}</div><div style="color:var(--dim)">${o.other ? tx("squad.invite_move", { name: MATE, base: BASE }) : tx("squad.invite_same")}</div></div></div>
   <div class="tbar"><i style="width:70%"></i></div>
   <div class="r"><span class="btn ok">${tx("squad.accept")}${o.keys ? ` <kbd>Y</kbd>` : ""}</span><span class="btn neu">${tx("squad.decline")}${o.keys ? ` <kbd style="background:rgba(0,0,0,.12)">N</kbd>` : ""}</span></div></div>`;
const phz = (cap, o, z = 0.93) => `<div><div class="fcap">${cap}</div>${phone2(Object.assign({ zoom: z }, o))}</div>`;
const PCP = "position:absolute;left:44px;top:46px;z-index:30";

// ---------- Bản 1a: bảng điều khiển, PC ----------
KEYBOARD = true; GL = "vi";
add(`<section class="board" id="GD3.1-1a-bang-dieu-khien-pc">
 <h1>GĐ3.1 · Bản 1a · Bảng điều khiển ở bãi xe (PC) · chờ Tuán duyệt</h1>
 <p class="lead">Đứng cạnh xe bấm F thì mở bảng này, thay bảng “Vào trận” hiện tại. Đi một mình hay tổ đội đều dùng đúng một bảng (D-013). Ba cột: chọn bản đồ; mức độ, chế độ và điều kiện vào trận; tổ đội và nút vào trận. Khung lớn là lúc đi một mình. Các con số (cấp tối đa, giá trị trang bị) là ví dụ.</p>
 ${pcBase3(DIM + cp({ state: "solo", style: CENTER }) + ann(1, 524, 290) + ann(2, 966, 290) + ann(3, 966, 408) + ann(4, 966, 504) + ann(5, 1306, 290) + ann(6, 1306, 560))}
 ${legend([
   "<b>Bản đồ</b>: mỗi map một thẻ, có nhãn mức độ. Map đang chọn có viền đỏ. “Map thử” mức khó chỉ hiện ở game Dev, để thử điều kiện tối thiểu.",
   "<b>Mức độ</b>: ba ô Dễ, Thường, Khó; mức map không có thì mờ, viền nét đứt, kèm một dòng nói rõ.",
   "<b>Chế độ</b>: PvE đang chọn. PvP hiện nhưng khóa, có hình ổ khóa và chữ “Sắp có”.",
   "<b>Điều kiện vào trận</b> của map và mức đang chọn, mỗi dòng kèm số của chính mình: dấu xanh là đạt, dấu đỏ là chưa đạt, dấu xám là map không đòi.",
   "<b>Tổ đội</b>: thẻ của mình (trưởng tổ đội có hình vương miện) và một chỗ trống có nút Mời. Đi một mình thì để trống.",
   "<b>Vào trận</b>: nút xanh lớn. Phía trên nút là một dòng trạng thái khi cần (chờ ai, thiếu gì).",
 ])}
 <div class="frow">
  ${zoomed(0.7, cp({ state: "wait" }), "Tổ đội, mình là trưởng: đồng đội chưa sẵn sàng thì nút Vào trận mờ")}
  ${zoomed(0.7, cp({ state: "member" }), "Tổ đội, mình là thành viên: chỉ xem lựa chọn của trưởng và bấm Sẵn sàng")}
 </div>
 <div class="frow">
  ${zoomed(0.7, cp({ state: "blocked" }), "Chưa đủ điều kiện: khung đỏ nói rõ ai thiếu gì; thẻ thành viên chuyển đỏ")}
  ${zoomed(0.7, cp({ state: "ready", hard: true }), "Map mức khó (game Dev): có cả cấp tối thiểu và giá trị tối thiểu; cả hai đã sẵn sàng")}
 </div>
 <div class="frow">
  ${(GL = "en", zoomed(0.7, cp({ state: "blocked" }), "English"))}
  ${(GL = "de", zoomed(0.7, cp({ state: "blocked" }), "Kiểm chữ dài (tiếng Đức, dịch máy): chữ xuống dòng, không tràn"))}
 </div>
 <p class="lead" style="margin-top:14px">Luật dùng trong bản này (theo phiếu GĐ3): trưởng chọn map và mức độ, thành viên chỉ xem. Trưởng đổi map hoặc mức độ thì thành viên phải sẵn sàng lại. Dưới hai thẻ thành viên có nút “Rời tổ đội”; trưởng có thêm nút “Trao quyền trưởng”. Một người thiếu điều kiện thì cả tổ đội chưa vào được.</p>
</section>`);
GL = "vi"; KEYBOARD = false;
add(`<section class="board" id="GD3.1-1b-bang-dieu-khien-dien-thoai">
 <h1>GĐ3.1 · Bản 1b · Bảng điều khiển ở bãi xe (điện thoại) · chờ Tuán duyệt</h1>
 <p class="lead">Màn 844 × 390. Cùng nội dung với bản PC, xếp thành hai cột để vừa màn: trái là bản đồ, mức độ, chế độ; phải là điều kiện, tổ đội và nút vào trận. Bảng phủ gần hết màn như túi đồ. Nút nhỏ nhất cao 30, vùng chạm 44.</p>
 ${phone2({ mode: "base", noHand: true, ann: DIM + cp({ state: "solo", phone: true, style: PCP }) })}
 <div class="frow">
  ${phz("Mình là trưởng, đồng đội chưa sẵn sàng", { mode: "base", noHand: true, ann: DIM + cp({ state: "wait", phone: true, style: PCP }) })}
  ${phz("Mình là thành viên", { mode: "base", noHand: true, ann: DIM + cp({ state: "member", phone: true, style: PCP }) })}
 </div>
 <div class="frow">
  ${phz("Chưa đủ điều kiện: khung đỏ thay chỗ danh sách điều kiện", { mode: "base", noHand: true, ann: DIM + cp({ state: "blocked", phone: true, style: PCP }) })}
  ${(GL = "en", phz("English", { mode: "base", noHand: true, ann: DIM + cp({ state: "blocked", phone: true, style: PCP }) }))}
 </div>
 <p class="lead" style="margin-top:14px">Trên điện thoại, nút “Trao quyền trưởng” hiện khi chạm vào thẻ đồng đội (đề xuất, vì hàng nút không đủ chỗ cho hai nút).</p>
</section>`);
GL = "vi";

// ---------- Bản 2: mời, nhận lời mời, sẵn sàng ----------
KEYBOARD = true;
add(`<section class="board" id="GD3.1-2-moi-va-san-sang">
 <h1>GĐ3.1 · Bản 2 · Mời, nhận lời mời, sẵn sàng (PC và điện thoại) · chờ Tuán duyệt</h1>
 <p class="lead">Chỉ mời bằng tay, từ danh sách bạn bè và những người đang ở cùng căn cứ (D-013). Bấm nút Mời ở chỗ trống của bảng điều khiển thì mở danh sách. Người được mời thấy một thẻ lời mời ở giữa mép trên, dù đang đứng ở đâu trong căn cứ.</p>
 <div class="frow">
  ${zoomed(0.5, pcBase3(DIM + cp({ state: "solo", style: CENTER }) + invList({ style: "position:absolute;right:232px;top:196px;z-index:35;box-shadow:0 5px 0 var(--ol), 0 0 0 6px rgba(0,0,0,.25)" })), "1 · Người mời (PC): danh sách mở đè lên cột tổ đội")}
  ${zoomed(0.5, pcBase3(icard({ keys: true, style: "top:16px" })), "2 · Người được mời, cùng căn cứ (PC): thẻ lời mời ở giữa mép trên")}
 </div>
 <div class="frow">
  ${zoomed(0.5, pcBase3(icard({ keys: true, other: true, style: "top:16px" })), "3 · Người được mời đang ở căn cứ khác: thẻ nói rõ sẽ bị chuyển căn cứ")}
  ${zoomed(0.5, pcBase3(mateCard({ style: "left:16px;top:16px" }).replace(/<span class="hb">.*?<\/span>/, crown(16)) + `<div class="toast" style="left:16px;top:66px">${tx("squad.you_joined", { name: MATE })} · ${tx("squad.go_car")}</div>`), "4 · Sau khi nhận lời: thẻ tổ đội ở góc trên trái, báo ngắn nhắc ra bãi xe")}
 </div>
 <div class="frow">
  <div><div class="fcap">Phóng to: danh sách mời</div>${invList({ style: "position:relative" })}</div>
  <div><div class="fcap">Phóng to: thẻ lời mời, cùng căn cứ</div>${icard({ keys: true, style: "position:relative;left:auto;top:auto;transform:none" })}</div>
  <div><div class="fcap">Phóng to: thẻ lời mời, khác căn cứ</div>${icard({ keys: true, other: true, style: "position:relative;left:auto;top:auto;transform:none" })}</div>
  <div><div class="fcap">Thẻ tổ đội và các báo ngắn</div><div style="display:flex;flex-direction:column;gap:8px;align-items:flex-start">${mateCard({ style: "position:relative" }).replace(/<span class="hb">.*?<\/span>/, crown(16))}${["squad.joined", "squad.declined", "squad.base_full"].map((x) => `<div class="toast" style="position:relative;left:0;top:0">${tx(x, { name: MATE })}</div>`).join("")}</div></div>
 </div>
 ${(KEYBOARD = false, "")}
 <div class="frow">
  ${phz("5 · Người mời (điện thoại)", { mode: "base", noHand: true, ann: DIM + cp({ state: "solo", phone: true, style: PCP }) + invList({ phone: true, style: "position:absolute;left:466px;top:52px;z-index:35;box-shadow:0 4px 0 var(--ol), 0 0 0 5px rgba(0,0,0,.25)" }) })}
  ${phz("6 · Người được mời (điện thoại)", { mode: "base", noHand: true, ann: icard({ other: true, w: 380, style: "top:48px;font-size:12px" }) })}
 </div>
 ${legend([
   "<b>Danh sách mời</b>: hai thẻ Bạn bè và Cùng căn cứ. Mỗi dòng có tên, đang ở đâu, nút Mời. Mời rồi thì nút đổi thành “Đã mời” kèm số giây còn lại.",
   "<b>Không mời được</b>: người đang trong trận, không mở game, hoặc đã có tổ đội thì dòng mờ và không có nút.",
   "<b>Thẻ lời mời</b>: ai mời, một dòng nói điều sẽ xảy ra, vạch thời gian chạy hết thì lời mời tự hủy (thời hạn là thông số tạm). PC có phím Y nhận lời, N từ chối (đề xuất); điện thoại chạm nút.",
   "<b>Khác căn cứ</b>: nhận lời thì được chuyển sang căn cứ của người mời. Căn cứ đó đã đầy thì cả hai nhận báo ngắn và ở yên chỗ cũ.",
   "<b>Thẻ tổ đội</b> ở góc trên trái hiện suốt lúc có tổ đội, cả ở căn cứ lẫn trong trận (bản 3). Vương miện là trưởng.",
   "<b>Sẵn sàng</b> bấm trong bảng điều khiển ở bãi xe (bản 1). Tên căn cứ “Căn cứ 12” chỉ là ví dụ, game tự đặt.",
 ])}
</section>`);

// ---------- Bản 3: HUD đồng đội ----------
KEYBOARD = true; GL = "vi";
add(`<section class="board" id="GD3.1-3-hud-dong-doi">
 <h1>GĐ3.1 · Bản 3 · HUD đồng đội trong trận (PC và điện thoại) · chờ Tuán duyệt</h1>
 <p class="lead">Theo D-025: về đồng đội, người chơi thấy vị trí trên bản đồ nhỏ, thanh máu trên màn hình, và dấu báo kèm hướng khi đồng đội gục (bản 4). PC theo bố cục bản 3a, điện thoại theo bản 9b. Màu của đồng đội là xanh lam, khác chấm đỏ của địch và mũi tên trắng của mình.</p>
 ${pcRaid(mateCard({ style: "left:16px;top:16px" }) + figure(1010, 400) + tag(1040, 356) + mateDot("right:104px;top:98px") + ann(1, 236, 22) + ann(2, 1090, 340) + ann(3, 1404, 60))}
 <div class="frow">
  ${phz("Điện thoại: thẻ đồng đội nằm cạnh nút balo", { mode: "calm", ann: mateCard({ s: 1, style: "left:112px;top:60px" }) + figure(520, 150, 0, 0.6) + tag(550, 150) + mateDot("left:730px;top:106px") + pann(1, 280, 62) }, 1.0)}
  <div style="flex:1"><div class="fcap">Các trạng thái của thẻ đồng đội</div>
   <div style="display:flex;flex-direction:column;gap:10px;align-items:flex-start">
    ${mateCard({ style: "position:relative" })}${mateCard({ state: "down", style: "position:relative" })}${mateCard({ state: "dead", style: "position:relative" })}${mateCard({ state: "out", style: "position:relative" })}
   </div>
   <p class="lead" style="margin-top:12px">Còn sống: tên và thanh máu. Gục: thẻ đỏ, đếm ngược thời gian còn cứu được. Đã chết hoặc đã rút: thẻ xám. Từ lúc đó mình tính như đi một mình, hết máu là chết ngay.</p>
  </div>
 </div>
 ${legend([
   "<b>Thẻ đồng đội</b> ở góc trên trái: hình đại diện, tên, thanh máu. Trên PC báo ngắn (bản 3a) hiện ngay dưới thẻ này.",
   "<b>Tên và thanh máu trên đầu đồng đội</b>, chữ xanh lam. Bị vật cản che thì ẩn, như nhìn bằng mắt.",
   "<b>Bản đồ nhỏ và bản đồ toàn màn</b>: đồng đội là chấm xanh lam. Ra ngoài vùng bản đồ nhỏ thì chấm bám vào mép vòng tròn (đề xuất).",
 ])}
 <p class="lead" style="margin-top:10px">Không vẽ trong GĐ3: phím đánh dấu cho đồng đội (GĐ6). Đồng đội không gây sát thương cho nhau nên không có cảnh báo bắn nhầm.</p>
</section>`);

// ---------- Bản 4: gục và cứu ----------
const giveUpBtn = (x, y, d, pct) => `<span style="position:absolute;left:${x}px;top:${y}px;width:${d}px;height:${d}px;border-radius:50%;background:#c62828;border:3px solid var(--ol);box-sizing:border-box;display:flex;align-items:center;justify-content:center;color:#fff;font:800 30px/1 Kanit;z-index:17">✕</span>` + ring(x, y, d, pct, "#ffb4a8") + `<span style="position:absolute;left:${x + d / 2}px;top:${y + d + 6}px;transform:translateX(-50%);white-space:nowrap;font:700 12px/1.2 Kanit;color:#fff;text-shadow:0 1px 2px #000;z-index:17">${tx("down.give_up")}</span>`;
const lockTag = (st) => `<span class="ltag" style="${st}">${SV(I_LOCK, 13, "#fff", 2.5)}${tx("down.locked")}</span>`;
add(`<section class="board" id="GD3.1-4-guc-va-cuu">
 <h1>GĐ3.1 · Bản 4 · Gục và cứu (PC và điện thoại) · sửa theo luật chốt 23/12</h1>
 <p class="lead">Đi tổ đội: hết máu thì gục, đồng đội cứu được trong 90 giây, cứu mất 7 giây, cứu dậy còn 25% máu (D-101). Đang gục thì nằm yên, không bắn, không dùng đồ; địch bỏ qua và người gục không mất máu thêm (D-102). Tối đa 2 lần gục một trận. Sửa 23/12 theo luật Tuán chốt: bỏ “bò chậm”, thêm nút giữ để bỏ cuộc.</p>
 <div class="frow">
  ${zoomed(0.5, pcRaid(banner({ style: "top:110px", t: tx("down.you"), s: tx("down.wait", { name: MATE, seconds: 42 }), pct: 70, x: kc("X", true) + " " + tx("down.give_up") }) + lockTag("left:50%;bottom:150px") + mateCard({ style: "left:16px;top:16px" }), { grey: 1, red: 1, lock: 1, hp: 0, noCross: 1 }), "1 · Người gục (PC)")}
  ${zoomed(0.5, pcRaid(mateCard({ state: "down", style: "left:16px;top:16px" }) + figure(1010, 470, 1) + dm(1040, 430) + `<span class="pr" style="top:calc(44% + 34px)">${kc("F", true)}${tx("down.hold", { name: MATE })}</span>` + dm(1560, 300, { arrow: 90, dist: 34 }), {}), "2 · Người cứu (PC): tới gần thì hiện gợi ý giữ F")}
 </div>
 <div class="frow">
  ${zoomed(0.5, pcRaid(banner({ style: "top:110px", g: 1, t: tx("down.being_saved", { name: MATE }), s: "2,1 s", pct: 55 }) + lockTag("left:50%;bottom:150px") + mateCard({ style: "left:16px;top:16px" }) + figure(700, 420), { grey: 1, red: 1, lock: 1, hp: 0, noCross: 1 }), "3 · Người gục đang được cứu (PC)")}
  ${zoomed(0.5, pcRaid(mateCard({ state: "down", sec: 31, style: "left:16px;top:16px" }) + figure(1010, 470, 1) + dm(1040, 430, { sec: 31 }) + holdBar({ w: 320, label: tx("down.saving", { name: MATE }), sec: "2,1 s", pct: 55, sub: tx("down.release"), style: "left:50%;top:calc(50% + 60px);transform:translateX(-50%)" }), {}), "4 · Người cứu đang giữ F (PC)")}
 </div>
 ${(KEYBOARD = false, "")}
 <div class="frow">
  ${phz("5 · Người gục (điện thoại): nằm yên, chỉ còn nút bỏ cuộc (giữ)", { mode: "calm", noFight: 1, noStrip: 1, ann: `<div class="red"></div>` + banner({ style: "top:52px;min-width:300px;padding:8px 14px;font-size:12px", t: `<span style="font-size:20px">${tx("down.you")}</span>`, s: tx("down.wait", { name: MATE, seconds: 42 }), pct: 70, x: tx("down.give_up") }) + lockTag("left:422px;top:330px") + mateCard({ s: 1, style: "left:112px;top:60px" }) + giveUpBtn(597, 167, 74, 40) })}
  ${phz("6 · Người cứu (điện thoại): giữ nút tương tác", { mode: "calm", f: tx("down.hold", { name: MATE }), ann: mateCard({ s: 1, state: "down", sec: 31, style: "left:112px;top:60px" }) + figure(330, 120, 1, 0.6) + dm(360, 118, { sec: 31 }).replace('class="dm"', 'class="dm" data-s="1"') + holdBar({ w: 216, fs: 12, label: tx("down.saving", { name: MATE }), sec: "2,1 s", pct: 55, sub: tx("down.release"), style: "left:304px;top:226px" }) + ring(597, 167, 74, 55, "#57c46a") })}
 </div>
 <div class="frow">
  <div><div class="fcap">Dấu gục: trên màn hình, và ở mép màn khi đồng đội nằm ngoài tầm nhìn</div><div style="display:flex;gap:24px;padding:14px 24px;background:#27382a;border-radius:10px"><span style="position:relative;display:block;width:110px;height:96px">${dm(55, 44)}</span><span style="position:relative;display:block;width:110px;height:96px">${dm(55, 44, { arrow: 90, dist: 34 })}</span><span style="position:relative;display:block;width:110px;height:96px">${dm(55, 44, { arrow: 270, dist: 12, sec: 9 })}</span></div></div>
  <div><div class="fcap">Phóng to: bảng của người gục</div><div style="display:flex;flex-direction:column;gap:10px">${banner({ style: "position:relative;left:0;transform:none", t: tx("down.you"), s: tx("down.wait", { name: MATE, seconds: 42 }), pct: 70, x: kc("X", true) + " " + tx("down.give_up") })}${banner({ style: "position:relative;left:0;transform:none", g: 1, t: tx("down.being_saved", { name: MATE }), s: "2,1 s", pct: 55 })}<div style="position:relative;height:74px">${holdBar({ w: 320, label: tx("down.giving_up"), sec: "1,2 s", pct: 40, sub: tx("down.release"), style: "left:0;top:0" }).replace("#57c46a", "#ef4040")}</div></div></div>
  <div><div class="fcap">Ở điểm rút khi đồng đội đang gục</div><div style="display:flex;flex-direction:column;gap:8px;align-items:flex-start"><div class="toast" style="position:relative;left:0;top:0;border-color:#c62828">${tx("down.extract_warn", { name: MATE })}</div><div class="toast" style="position:relative;left:0;top:0">${tx("down.extract_self")}</div><div class="toast" style="position:relative;left:0;top:0">${tx("down.saved", { name: MATE })}</div></div></div>
 </div>
 ${legend([
   "<b>Người gục</b>: màn hình ngả xám, viền đỏ. Bảng giữa mép trên ghi “Bạn đã gục” và đồng đội còn bao nhiêu giây để cứu, vạch đỏ rút dần (dừng khi đang được cứu). Chết khi hết giờ, đồng đội gục, chết hoặc rút, thoát game, hoặc tự bỏ cuộc.",
   "<b>Khóa</b>: thanh vũ khí và ngăn dùng nhanh mờ đi, kèm nhãn nói rõ. Trên điện thoại các nút bắn, ngắm, thay đạn, lăn né, dùng nhanh ẩn hẳn.",
   "<b>Nằm yên</b>: người gục không di chuyển được. Địch không nhắm vào người gục.",
   "<b>Bỏ cuộc</b>: giữ X khoảng 2 giây (điện thoại: giữ nút đỏ ✕, vòng chạy quanh nút) thì chết ngay. Thả ra là dừng; thanh đỏ “Đang bỏ cuộc” hiện trong lúc giữ.",
   "<b>Người cứu</b>: thẻ đồng đội chuyển đỏ và đếm ngược; dấu gục đỏ hiện trên người gục, hoặc bám mép màn kèm mũi tên và khoảng cách khi ở ngoài tầm nhìn.",
   "<b>Cứu</b>: tới gần thì hiện gợi ý “Giữ để cứu”. Giữ F (điện thoại: giữ nút tương tác) thì bảng tiến độ chạy; thả ra là dừng, nên không cần nút hủy. Vòng xanh quanh nút tương tác trên điện thoại chạy cùng thanh.",
   "<b>Đang cứu mà bị bắn</b>: vẫn cứu tiếp. Người cứu phải đứng yên; thả phím, nhích đi hoặc chính mình gục thì dừng, lần sau cứu lại từ đầu.",
   "<b>Được cứu</b>: người gục thấy bảng đổi sang màu xanh “đang cứu bạn”. Cứu xong, HUD trở lại bình thường, còn 25% máu, trạng thái xấu còn nguyên, bị bắn ngay như thường.",
   "<b>Gục trong vòng rút</b>: người gục không rút được. Đồng đội đứng trong vòng thấy cảnh báo đỏ: rút đi thì người gục chết.",
   "<b>Cả hai cùng gục</b>: cả hai chết ngay, chuyển sang màn tổng kết. Đi một mình không có gục.",
 ])}
</section>`);

// ---------- Bản 5: xem góc nhìn đồng đội ----------
KEYBOARD = true;
const choice = (o = {}) => `<div class="panel" style="${CENTER};width:${o.w || 460}px;padding:${o.pad || 18}px;box-sizing:border-box;text-align:center;font:600 ${o.fs || 15}px/1.35 Kanit;color:var(--tx)"><div style="font:800 ${o.big || 28}px/1.1 Kanit;color:${o.out ? "#1d7a2a" : "#c62828"}">${tx(o.out ? "watch.out_title" : "watch.dead_title")}</div><div style="margin-top:6px">${tx("watch.still_in", { name: MATE })}</div><div style="display:flex;gap:10px;margin-top:14px"><span class="btn sec" style="flex:1;${o.bh ? `height:${o.bh}px;font-size:15px;padding:0 8px` : ""}">${SV(I_EYE, 18)}${tx("watch.watch", { name: MATE })}</span><span class="btn ok" style="flex:1;${o.bh ? `height:${o.bh}px;font-size:15px;padding:0 8px` : ""}">${tx("watch.leave")}</span></div></div>`;
const watchBar = (st, s) => `<div class="sp" style="${st}">${SV(I_EYE, s ? 16 : 20, "#4a5060")}<span>${tx("watch.watching", { name: MATE })}</span><span class="mc" style="position:relative;height:auto;border:0;box-shadow:none;background:none;padding:0"><span class="hb" style="width:${s ? 70 : 110}px"><i style="width:64%"></i></span></span></div>`;
const plainScene = (inner, grey) => `<div class="screen">${grey ? `<div class="grey" style="position:absolute;inset:0">${sceneBg(false)}</div>` : sceneBg(false)}<div class="vig"></div>${inner}</div>`;
add(`<section class="board" id="GD3.1-5-xem-dong-doi">
 <h1>GĐ3.1 · Bản 5 · Xem góc nhìn đồng đội (PC và điện thoại) · chờ Tuán duyệt</h1>
 <p class="lead">Người chết hoặc rút trước, khi đồng đội còn trong trận, được chọn xem góc nhìn đồng đội hoặc rời (D-013). Tổng kết là của riêng từng người và hiện khi về căn cứ. Hết trận tổ đội vẫn giữ nguyên.</p>
 <div class="frow">
  ${zoomed(0.5, plainScene(DIM + choice(), 1), "1 · Vừa chết (PC): chọn xem hoặc về căn cứ")}
  ${zoomed(0.5, plainScene(watchBar("top:16px") + `<div class="cross" style="top:44%"></div>` + mini() + `<span class="btn ok" style="position:absolute;left:50%;bottom:24px;transform:translateX(-50%);z-index:20">${tx("watch.leave")}</span><div class="hudtxt" style="position:absolute;left:50%;bottom:78px;transform:translateX(-50%);font:600 14px/1 Kanit;white-space:nowrap;text-shadow:0 1px 3px #000">${tx("watch.note")}</div>`), "2 · Đang xem (PC): camera đi theo đồng đội")}
 </div>
 ${(KEYBOARD = false, "")}
 <div class="frow">
  ${phz("3 · Vừa rút (điện thoại)", { mode: "calm", noFight: 1, noStrip: 1, ann: `<div class="grey" style="position:absolute;inset:0;z-index:19">${sceneBg(false)}</div>` + DIM + choice({ out: 1, w: 400, pad: 12, fs: 13, big: 22, bh: 44 }) })}
  ${phz("4 · Đang xem (điện thoại)", { mode: "calm", noFight: 1, noStrip: 1, ann: `<div style="position:absolute;inset:0;z-index:19">${sceneBg(false)}<div class="vig"></div></div>` + watchBar("top:52px;height:36px;font-size:13px", 1) + mini("width:84px;height:84px;right:auto;left:709px;top:50px;z-index:20") + `<span class="btn ok" style="position:absolute;left:50%;bottom:26px;transform:translateX(-50%);z-index:20;height:44px">${tx("watch.leave")}</span>` })}
 </div>
 <div class="frow">
  <div><div class="fcap">Phóng to: bảng chọn khi chết và khi rút</div><div style="display:flex;gap:18px">${choice().replace(CENTER, "position:relative")}${choice({ out: 1 }).replace(CENTER, "position:relative")}</div></div>
 </div>
 ${legend([
   "<b>Bảng chọn</b> hiện ngay sau khi chết hoặc rút, nếu đồng đội còn trong trận: “Xem” hoặc “Về căn cứ”. Đồng đội đã chết hoặc đã rút thì không có bảng này, vào thẳng tổng kết.",
   "<b>Đang xem</b>: camera đi theo đồng đội. Giữa mép trên ghi đang xem ai, kèm thanh máu của người đó. HUD của mình (máu, vũ khí, ngăn dùng nhanh, nút cảm ứng) ẩn hết.",
   "<b>Về căn cứ</b> bấm được bất cứ lúc nào; khi đó hiện tổng kết của riêng mình rồi về bãi xe. Đồng đội chết hoặc rút thì việc xem tự kết thúc và cũng chuyển sang tổng kết.",
 ])}
 <p class="lead" style="margin-top:10px">Đề xuất: người đang xem không điều khiển được camera và không thấy bản đồ toàn màn, để không chỉ điểm vượt quá những gì đồng đội thấy. Bản đồ nhỏ của đồng đội vẫn hiện.</p>
</section>`);
