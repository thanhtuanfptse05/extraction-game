# Phiếu demo GĐ4-SÚNG-VÀO: đưa súng tháo lắp và hoạt ảnh vào Roblox

- **Mã task:** GĐ4-SÚNG-VÀO
- **Người làm:** Claude
- **Nhánh:** đặt sau khi PR 176 vào `main`
- **Bản thiết kế đã duyệt:** model và hoạt ảnh 20 khẩu, Tuán duyệt 26/12/2026 trong từng luồng súng; ảnh gộp `docs/design/model/khung-sung-20-khau.jpg`; khung `docs/design/model/khung-sung.md`
- **Trạng thái:** Chờ duyệt

## Mục tiêu
Cầm, đi, chạy, ngắm, bắn, thay đạn và Inspect được bằng súng mới ngay trong game, thay cho súng mẫu hiện có.

## Sẽ làm
**Đợt 1: ba khẩu, rồi dừng để Tuán cầm thử.** M4A1 (súng trường), Glock 17 (một tay khi không ngắm), Kar98k (kéo khóa nòng). Ba khẩu này phủ ba kiểu thao tác khác nhau.
1. Xuất từng bộ phận động và từng phụ kiện thành MeshPart riêng, tâm xoay đặt đúng bản lề; tách viên đạn trên đỉnh băng để ẩn được khi băng rỗng.
2. Tải model lên Roblox, ghi mã vào danh mục.
3. Server ghép súng theo bốn chỗ gắn (kính, đầu nòng, báng, băng đạn) và các bộ phận riêng; người chơi khác cũng thấy đúng súng đang lắp.
4. Hoạt ảnh thân người và bộ phận súng chạy từ dữ liệu khớp trong repo, cùng cách đang làm với dáng ngồi, nên không phải tải hoạt ảnh lên. Thời gian thay đạn co giãn theo số trong dữ liệu.
5. Ngắm ra góc nhìn thứ nhất với kính bản ngắm riêng; kính 4x thu góc nhìn cả màn hình. Inspect đổi sang góc nhìn thứ nhất, thấy tay thật của nhân vật.

**Đợt 2:** 17 khẩu còn lại, sau khi Tuán nói đợt 1 được.

## Không làm trong task này
- Số sát thương, độ giật, giá và menu chỉnh súng: thuộc phiếu `GD4-chinh-sung.md`, làm sau khi phiếu này xong.
- Màn hình lắp phụ kiện trong túi đồ. Đợt 1 dùng lệnh thử để đổi phụ kiện.
- Âm thanh, khói, tia lửa đầu nòng.

## File sẽ sửa
- `tools/models/sung/` (bước xuất), `assets/export/`, `src/Shared/Models/` (danh mục, ghép súng)
- `src/Server/Services/ModelService.luau`, `HeldVisualService.luau`
- `src/Client/Controllers/`: `HoldPoseController`, `AimViewController`, `CombatController`, và tệp mới cho hoạt ảnh súng
- `tests/`

## Cách xem (Tuán tự làm)
1. `git checkout` nhánh của phiếu, bật `rojo serve`, mở place trận, bấm Play.
2. Cầm lần lượt ba khẩu: đứng, đi, chạy, ngồi. Súng không xuyên người, mỗi khẩu một dáng.
3. Bắn không ngắm: súng giơ lên vai rồi mới bắn. Vệt đạn bay từ đầu nòng tới chỗ trúng.
4. Giữ chuột phải ngắm với kính 1,25x và kính 4x: nhìn ra lòng ống, tâm ngắm trùng chỗ đạn trúng.
5. Bắn hết băng rồi thay đạn: tay cầm băng ra vào, đỉnh băng rỗng không còn đạn.
6. Bấm phím Inspect: xem đủ động tác rồi về góc nhìn thứ ba.

## Bằng chứng đính trong PR
Video từng khẩu quay trong Studio, ảnh so với video đã duyệt, kết quả test Lune, số tam giác và số MeshPart mỗi khẩu.

## Giả thuyết cần thử
Cỡ súng, độ nặng tay và góc ngắm có còn thấy đúng khi tự điều khiển, hay chỉ đẹp trong video?

## Tiêu chí đạt
- [ ] Ba khẩu cầm, bắn, thay đạn và Inspect đúng như video đã duyệt
- [ ] Người chơi thứ hai thấy đúng súng, đúng phụ kiện, đúng dáng
- [ ] Đổi súng hoặc lăn né giữa lúc thay đạn không kẹt dáng, không mất đạn
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh

## Câu hỏi cho Tuán
Phím Inspect trên PC và nút trên điện thoại chưa chốt. Đợt 1 tạm dùng phím I nếu phím đó còn trống.
