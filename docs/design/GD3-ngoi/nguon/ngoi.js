// Bản vẽ nút ngồi trên điện thoại (GĐ3.10, D-106). Màn 844 x 390, cùng nền với bản vẽ GĐ1.6-9b.
// Cụm giữa đáy lùi trái 39 như game đang đặt (Util/TouchLayout: giữa khoảng trống của hai cụm nút).
const strip0 = strip;
strip = (o) => `<div style="position:absolute;left:-39px;top:0;width:844px;height:390px">${strip0(o)}</div>`;
const SPOT = [577, 304, 56]; // Config/Touch: bottomRight, x = 164, y = 9
const crouchBtn = (on) => tb("t-crouch", ...SPOT, "", on ? "background:rgba(255,255,255,.45);border-color:#fff" : "");
const crouchMark = `<span class="tick" style="left:${SPOT[0] - 7}px;top:${SPOT[1] - 7}px;width:70px;height:70px"></span>`;
const bigBtn = (st, cap) => `<figure style="margin:0;display:flex;flex-direction:column;align-items:center;gap:8px;width:120px"><span class="bi" style="width:72px;height:72px;${st}"><svg><use href="#t-crouch"/></svg></span><figcaption style="font:600 13px/1.3 Kanit;color:var(--chrome-dim);text-align:center">${cap}</figcaption></figure>`;
add(`<section class="board" id="NG-1-nut-ngoi">
 <h2>Nút ngồi trên điện thoại</h2>
 <p class="lead">Nút mới nằm dưới nút dùng nhanh, bên trái nút thay đạn (vòng xanh nét đứt chỉ để đánh dấu). Chạm để ngồi, chạm lại để đứng. Các nút cũ giữ nguyên chỗ. Trên PC là phím C.</p>
 <div class="g2">${pfig(phone2({ ann: crouchBtn(false) + crouchMark }), "Đang đứng, cảnh đánh nhau")}</div>
 <div class="g2" style="align-items:center;background:#1b2230;border-radius:14px;padding:16px 20px">
  ${bigBtn("", "Đứng")}${bigBtn("background:rgba(255,255,255,.45);border-color:#fff", "Đang ngồi")}
  <div style="font:500 15px/1.6 Kanit;color:var(--chrome-text);flex:1">
   Ngồi: người, đầu và mắt thấp xuống, súng lệch ít hơn, đi chậm còn một nửa. Địch phát hiện như cũ.<br>
   Bấm chạy nhanh hoặc lăn khi đang ngồi thì đứng dậy luôn. Dưới trần thấp thì giữ ngồi.<br>
   Ở căn cứ nút ẩn, trừ trong khu tập bắn. Đang gục, đang mở túi đồ hay bản đồ thì nút ẩn.
  </div>
 </div>
</section>`);
