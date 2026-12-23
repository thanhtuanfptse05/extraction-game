// Bản vẽ bản đồ nhỏ và bản đồ lớn dùng hình tổng thể nhìn từ trên xuống (Tuán yêu cầu 23/12).
// Ảnh nền: map08-tren-xuong.png, do dung-hinh.py dựng từ hồ sơ map; trục x sang phải, z xuống dưới, 1350..3450 và -1050..1050.
const MAP_IMG = "map08-tren-xuong.png";
const VIEW = 192; // stud, Config/Hud.minimap.viewStuds (Tuán 23/12: rộng hơn khoảng 20% so với 160)
const B = { x: 1350, z: -1050, s: 2100 };
// Chỗ đặt tên: nằm trên hoặc dưới cụm nhà, không đè lên nhà.
const POI = [["Ga hàng", 1551, -851], ["Xưởng cưa", 1972, -672], ["Tháp nước", 2334, -388], ["Nông trại", 2796, -790], ["Trạm bơm", 3308, -690], ["Bãi xe", 1625, -278], ["Bến cá", 2100, -196], ["Trại ven hồ", 2722, -204], ["Trạm xăng", 3000, -218], ["Chợ đồi", 1959, 196], ["Làng tre", 1557, 655], ["Trại kiểm lâm", 2140, 548], ["Cối xay", 2741, 482], ["Xưởng máy", 3203, 112], ["Mỏ đá", 3296, 684], ["Đập cũ", 2470, 532], ["Đài radio", 2850, -425]];
const POI_EN = ["Rail Yard", "Sawmill", "Water Tower", "Farmstead", "Pump Station", "Car Lot", "Fishing Pier", "Lakeside Camp", "Gas Station", "Hill Market", "Bamboo Village", "Ranger Camp", "Old Mill", "Machine Shop", "Quarry", "Old Dam", "Radio Station"];
const EX = [["Điểm rút D", 3177.5, -486], ["Điểm rút E", 3099, -22]];
const YOU = [3076, -334, -150], PAL = [3108, -292], FOE = [[3012, -296], [3036, -282]];
const at = (x, z, k, h) => `<g transform="translate(${x} ${z}) scale(${k})">${h}</g>`;
const LB = (s, fs, col = "#2f2a26", dy = 0) => T(0, dy, s, fs, "middle", col);
const EXM = (r) => `<circle r="${r}" fill="#57d07a" stroke="#0b1a10" stroke-width="3"/><path d="M0 ${r * 0.5}V${-r * 0.45}M${-r * 0.42} ${-r * 0.02}L0 ${-r * 0.48}L${r * 0.42} ${-r * 0.02}" fill="none" stroke="#0b1a10" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>`;
const DOT = (r, c) => `<circle r="${r}" fill="${c}" stroke="#fff" stroke-width="2"/>`;
// Bản đồ lớn. o: { px, zoom, cx, cz, names, fs }
function bigMap(o) {
  const w = B.s / (o.zoom || 1), k = w / o.px;
  const cl = (v, a) => Math.max(a, Math.min(a + B.s - w, v - w / 2));
  const x0 = o.zoom ? cl(o.cx, B.x) : B.x, z0 = o.zoom ? cl(o.cz, B.z) : B.z, fs = o.fs || 14;
  return `<svg viewBox="${x0} ${z0} ${w} ${w}" width="100%" height="100%" style="display:block"><image href="${MAP_IMG}" x="${B.x}" y="${B.z}" width="${B.s}" height="${B.s}"/>
   ${o.names ? POI.map((p, i) => at(p[1], p[2], k, LB(o.en ? POI_EN[i] : p[0], fs))).join("") : ""}
   <circle cx="${YOU[0]}" cy="${YOU[1]}" r="${VIEW / 2}" fill="rgba(255,255,255,.16)" stroke="#fff" stroke-width="${2 * k}" stroke-dasharray="${5 * k} ${4 * k}"/>
   ${EX.map((e) => at(e[1], e[2], k, EXM(o.ex || 12) + LB(o.en ? e[0].replace("Điểm rút", "Extraction") : e[0], fs, "#0f6b2c", -(o.ex || 12) - 6))).join("")}
   ${at(PAL[0], PAL[1], k, DOT(o.dot || 6, "#3B82F6"))}${at(YOU[0], YOU[1], k * (o.me || 0.9), ME(0, 0, YOU[2]))}</svg>`;
}
// Bản đồ nhỏ: khung tròn giữ nguyên, chỉ đổi hình bên trong. o: { d, x, z, r, foes, mate, st }
function miniMap(o = {}) {
  const x = o.x ?? YOU[0], z = o.z ?? YOU[1], k = VIEW / o.d, h = VIEW / 2;
  return `<div class="mini" style="width:${o.d}px;height:${o.d}px;box-sizing:border-box;${o.st || ""}"><svg viewBox="${x - h} ${z - h} ${VIEW} ${VIEW}" width="100%" height="100%" style="display:block"><image href="${MAP_IMG}" x="${B.x}" y="${B.z}" width="${B.s}" height="${B.s}"/>
   ${(o.ex || []).map((e) => at(e[0], e[1], k, EXM(o.m ? 9 * o.m : 9))).join("")}
   ${(o.foes || []).map((f) => at(f[0], f[1], k, DOT(5 * (o.m || 1), "#ef3b3b"))).join("")}${o.mate ? at(o.mate[0], o.mate[1], k, DOT(5 * (o.m || 1), "#3B82F6")) : ""}
   ${at(x, z, k * 0.85 * (o.m || 1), ME(0, 0, o.r ?? YOU[2]))}</svg></div>`;
}
const dotI = (c) => `<i style="width:12px;height:12px;border-radius:50%;background:${c};border:2px solid #fff;box-shadow:0 0 0 1.5px var(--ol);margin:0 4px;flex:none"></i>`;
const LEG = lg(`<svg width="20" height="20" viewBox="-12 -13 24 26">${ME(0, 0)}</svg>`, "Bạn") + lg(dotI("#3B82F6"), "Đồng đội") + lg(`<svg width="20" height="20" viewBox="-15 -15 30 30">${EXM(12)}</svg>`, "Điểm rút") + lg(`<i style="width:16px;height:16px;border-radius:50%;border:2px dashed #4a5060;background:#fff;margin:0 2px;box-sizing:border-box;flex:none"></i>`, "Vùng bản đồ nhỏ thấy");
const EN = (h) => [["Đồng đội", "Teammate"], ["Điểm rút", "Extraction point"], ["Vùng bản đồ nhỏ thấy", "Minimap view"], [">Bạn<", ">You<"]].reduce((a, [v, e]) => a.replace(v, e), h);
const zb = (s, t, off) => `<span style="width:${s}px;height:${s}px;border-radius:12px;background:#fff;border:3px solid var(--ol);box-shadow:0 3px 0 var(--ol);box-sizing:border-box;display:flex;align-items:center;justify-content:center;font:800 ${s * 0.6}px/1 Kanit;color:var(--tx);${off ? "opacity:.4" : ""}">${t}</span>`;
const zoomRow = (s, lvl, key) => `<div style="margin-top:auto;display:flex;align-items:center;gap:8px">${zb(s, "−", lvl === 1)}${zb(s, "+", lvl > 1)}<span style="font:600 13px/1.25 Kanit;color:var(--dim)">${key || ""}</span></div>`;
const PC = { size: 780, legW: 220, title: "Bản đồ", sub: "Hồ Đá Xám · trận", key: "M" };
const PH = { size: 296, legW: 160, pad: 8, gap: 7, fs: 18, btn: 44, title: "Bản đồ", sub: "Hồ Đá Xám · trận" };
const small = (h) => h.replace(/font:600 14px/g, "font:600 12px");
// Bảng trên điện thoại nằm trong vùng an toàn: cao 318, từ 47 tới 365.
const phPanel = (o) => mapPanel(o).replace("top:50%;transform:translate(-50%,-50%)", "top:46px;transform:translateX(-50%)");
const pcScreen = (mm, extra = "") => `<div class="screen">${sceneBg(false)}<div class="vig"></div>
  ${statusNew({ badges: "", hp: 90, hpText: "90", st: 80, stText: "80", wl: "medium", kg: "31,4", wp: 70, style: "left:16px;top:16px;bottom:auto" }, H4, A4)}
  ${mm}<div class="mid">${dock({ held: 1, mag: 24, reserve: 90, t: 4, mode: "auto", am2: 30 })}</div>${extra}</div>`;
const phone = (o) => phone2(o).replace(/<div class="mini"[\s\S]*?<\/svg><\/div>/, miniMap({ d: 84, foes: FOE, mate: PAL, st: "right:auto;left:709px;top:50px" }));

KEYBOARD = true;
add(`<section class="board" id="BD-1-ban-do-lon-pc">
 <h1>Bản đồ lớn (PC) · Tuán duyệt 23/12</h1>
 <p class="lead">Thay bản 9f. Hình nền là toàn bộ Hồ Đá Xám nhìn từ trên xuống, dựng từ số liệu của map thật nên đường, nước, nhà, núi, cây và đá nằm đúng chỗ. Bấm M hoặc bấm vào bản đồ nhỏ thì mở.</p>
 ${pcScreen(miniMap({ d: 140 }), DIM + mapPanel({ ...PC, map: bigMap({ px: 780, names: 1, fs: 14 }), leg: LEG + zoomRow(40, 1, "Lăn chuột cũng được") }) + ann(1, 306, 70) + ann(2, 438, 184) + ann(3, 1000, 262) + ann(4, 1220, 82) + ann(5, 1130, 752))}
 <div class="frow" style="margin-top:18px;gap:24px">
  <div><div class="fcap">Phóng to 2,5 lần (PC)</div><div style="zoom:.49">${pcScreen(miniMap({ d: 140 }), DIM + mapPanel({ ...PC, map: bigMap({ px: 780, zoom: 2.5, cx: YOU[0], cz: YOU[1], names: 1, fs: 18, ex: 16, dot: 8, me: 1.2 }), leg: LEG + zoomRow(40, 2, "Lăn chuột cũng được") }))}</div></div>
  <div><div class="fcap">Tiếng Anh</div><div style="zoom:.49">${pcScreen(miniMap({ d: 140 }), DIM + mapPanel({ ...PC, title: "Map", sub: "Greystone Lake · raid", map: bigMap({ px: 780, names: 1, fs: 14, en: 1 }), leg: EN(LEG) + zoomRow(40, 1, "Or use the mouse wheel") }))}</div></div>
 </div>
 ${legend([
   "<b>Hình tổng thể</b>: thấy cả map, bắc ở trên. Chữ do game viết đè lên, không nằm trong ảnh, nên đổi ngôn ngữ vẫn đúng.",
   "<b>Tên khu</b>: đặt cạnh cụm nhà, không đè lên nhà.",
   "<b>Bạn, đồng đội, điểm rút</b>: chỉ vẽ hai điểm rút đang mở của trận. Không hiện địch và hòm trên bản đồ lớn.",
   "<b>Chú thích</b>: chỉ còn thứ có thật trên map này. Đã bỏ khu nhiệm vụ, trại lớn và vật cản.",
   "<b>Phóng to (đề xuất)</b>: hai mức, cả map và gấp 2,5 lần. Phóng to thì kéo để xem chỗ khác.",
 ])}
</section>`);
add(`<section class="board" id="BD-2-ban-do-nho">
 <h1>Bản đồ nhỏ · Tuán duyệt 23/12</h1>
 <p class="lead">Khung tròn, cỡ và vị trí giữ nguyên như bản đang chạy; vùng nhìn thấy rộng hơn 20% (192 stud). Chỉ đổi hình bên trong: dùng cùng hình với bản đồ lớn, và thêm chấm đỏ cho địch đang thấy trên màn hình.</p>
 ${pcScreen(miniMap({ d: 140, foes: FOE, mate: PAL }), ann(1, 1412, 60) )}
 <div class="frow" style="margin-top:18px;gap:28px">
  ${[["Trạm xăng: đồng đội bên cạnh, thấy hai địch", { foes: FOE, mate: PAL }], ["Trại ven hồ", { x: 2716, z: -104, r: -60 }], ["Ga hàng (trước đây gần như trống)", { x: 1546, z: -700, r: 20 }], ["Đứng cạnh điểm rút", { x: 3121, z: -72, r: 200, ex: [[3099, -22]] }]].map(([c, o]) => `<div><div class="fcap">${c}</div>${miniMap({ ...o, d: 300, m: 2.1, st: "position:relative;right:auto;top:auto;border-width:8px" })}</div>`).join("")}
 </div>
 ${legend(["<b>Chấm đỏ</b> chỉ hiện khi địch đang ở trong khung nhìn và không bị che; khuất thì tắt. <b>Chấm xanh lam</b> là đồng đội, ra ngoài vòng thì bám mép như hiện nay. Hàng dưới là hình phóng to để xem rõ."])}
</section>`);
KEYBOARD = false;
const row = (a, b) => `<div class="frow">${a}</div>`;
add(`<section class="board" id="BD-3-ban-do-dien-thoai">
 <h1>Bản đồ (điện thoại) · Tuán duyệt 23/12</h1>
 <p class="lead">Thay bản 9g. Màn 844 × 390. Trên: lúc chơi. Giữa: chạm vào bản đồ nhỏ, thấy cả map. Dưới: bấm + hoặc chụm hai ngón để phóng to.</p>
 ${phone({ mode: "calm" })}<div style="height:20px"></div>
 ${phone({ mode: "calm", ann: DIM + stickTop + phPanel({ ...PH, map: bigMap({ px: 296, fs: 11, ex: 8, dot: 4, me: 0.6 }), leg: small(LEG) + zoomRow(44, 1) }) + pann(1, 200, 60) })}<div style="height:20px"></div>
 ${phone({ mode: "calm", ann: DIM + stickTop + phPanel({ ...PH, map: bigMap({ px: 296, zoom: 2.5, cx: YOU[0], cz: YOU[1], names: 1, fs: 12, ex: 10, dot: 5, me: 0.75 }), leg: small(LEG) + zoomRow(44, 2) }) + pann(2, 200, 60) })}
 ${legend([
   "<b>Cả map</b>: màn nhỏ nên ẩn tên khu, chỉ giữ tên điểm rút.",
   "<b>Phóng to (đề xuất)</b>: mở ra quanh chỗ mình đứng, có tên khu, kéo để xem chỗ khác. Cần di chuyển vẫn dùng được.",
 ])}
</section>`);
