# Phiếu demo GĐ3.10: ngồi, và súng hiện khi ngắm

- **Mã task:** GĐ3.10
- **Người làm:** Claude
- **Nhánh:** `claude/gd3-ngoi`
- **Trạng thái:** Đã duyệt phần luật (Tuán xác nhận bản chốt 23/12/2026; D-106). Nút ngồi trên điện thoại theo bản vẽ `docs/design/GD3-ngoi/NG-1-nut-ngoi.png`, Tuán duyệt 23/12 lúc 22:30.

## Mục tiêu
Ngồi xuống để núp sau vật chắn thấp và bắn chuẩn hơn. Khi ngắm góc nhìn thứ nhất thì thấy khẩu súng đang cầm, giống PUBG.

## Sẽ làm
- PC bấm C để ngồi, bấm lại để đứng. Người, đầu và mắt thấp xuống 1,1 stud, độ lệch súng còn 70%, đi chậm còn một nửa. Địch phát hiện như cũ. Mọi số TẠM ở `Config/Movement.crouch`.
- Bấm chạy nhanh hoặc lăn khi đang ngồi thì đứng dậy. Dưới trần thấp thì giữ ngồi. Gục hoặc nằm giường thì thôi ngồi.
- Điện thoại: nút ngồi dưới nút dùng nhanh, sáng khi đang ngồi; ở căn cứ chỉ hiện trong khu tập bắn.
- Người chơi khác thấy mình ngồi (chân gập chồng lên hoạt ảnh đi, đứng; chưa có hoạt ảnh riêng).
- Ngắm: khẩu súng hiện trước camera, đỉnh súng ngay dưới tâm ngắm, nòng chỉ theo hướng nhìn. Số ở `Config/Movement.aimView`.

## Không làm trong task này
Tay cầm súng khi ngắm (mới có khẩu súng), ống ngắm, hoạt ảnh ngồi riêng, địch biết ngồi.

## Cách xem (Tuán tự làm)
1. Vào trận Map1, bấm C sau một vật chắn thấp: người thấp xuống, tâm ngắm khép lại, đi chậm.
2. Bấm Shift và đi: đứng dậy chạy. Ngồi rồi bấm Space: đứng dậy lăn.
3. Giữ chuột phải với từng loại súng: thấy súng ở giữa dưới màn, không che tâm ngắm. Bắn thì vệt đạn vẫn trúng tâm.

## Giả thuyết cần thử
Ngồi có đáng dùng khi đánh trại lính không, hay chậm quá? Súng trước mặt có che địch ở gần không?

## Tiêu chí đạt
- [ ] Ngồi, đứng, chạy, lăn chuyển qua lại không kẹt, chân không lún dưới đất
- [ ] Đạn địch bay qua đầu khi ngồi sau vật chắn thấp
- [ ] Súng hiện khi ngắm, mất khi thôi ngắm, đổi súng thì đổi theo
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh
