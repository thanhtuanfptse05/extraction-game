# Phiếu demo GĐ4-SÚNG-VÀO: đưa súng tháo lắp và hoạt ảnh vào Roblox

- **Mã task:** GĐ4-SÚNG-VÀO
- **Người làm:** Claude
- **Nhánh:** `claude/project-thread-g2ptgj` (PR 176)
- **Bản thiết kế đã duyệt:** model và hoạt ảnh 20 khẩu, Tuán duyệt 26/12/2026 trong từng luồng súng; ảnh gộp `docs/design/model/khung-sung-20-khau.jpg`; khung `docs/design/model/khung-sung.md`
- **Trạng thái:** Tuán chốt lại phạm vi ngày 26/12/2026: đưa cả 20 khẩu vào repo và Roblox một lượt, không chia đợt. Claude không chạy thử trong Studio, Tuán tự thử rồi báo chỗ cần sửa.

## Mục tiêu
Cầm, đi, chạy, ngồi, lăn, ngắm, bắn, thay đạn và Inspect được bằng súng mới ngay trong game, thay cho súng mẫu.

## Đã làm
1. 22 tệp model (20 khẩu, phụ kiện dùng chung, kính bản ngắm) tải lên Roblox; mã ở `src/Shared/Models/GunIds.luau`, sổ ở `assets/export/sung/tai_len.json`. Server nạp lúc mở (`GunModelService`).
2. Ghép súng theo phụ kiện đang lắp, từng bộ phận động là một MeshPart riêng (`GunLoadout`, `GunModels`, bảng mảnh `GunParts/`).
3. Hoạt ảnh thân người và bộ phận súng nằm trong repo (`GunClips/`), máy người chơi tự ghi vào khớp cho mọi nhân vật (`GunAnimController`, `Client/Gun/`). Không tải hoạt ảnh lên Roblox. Thay đạn và cầm súng lên co giãn theo chỉ số súng.
4. Ngắm ra góc nhìn thứ nhất, mắt đặt sau kính đang lắp, mỗi kính một tâm ngắm và một góc nhìn (`GunAimView`, `Reticle`). Thay đạn hoặc kéo khóa nòng thì tạm về góc nhìn thứ ba.
5. Inspect từng khẩu ở góc nhìn thứ nhất, thấy tay thật.
6. Sáu món súng mẫu đang có dùng model mới: súng lục là Glock 17, tiểu liên là MP5, shotgun là Remington 870, súng trường là M4A1, bắn tỉa là AWM, súng máy là M249 (`Config/Guns.byItem`).
7. Phím thử trong Studio để cầm đủ 20 khẩu và đổi phụ kiện (`GunTryController`, chỉ chạy trong Studio).

## Không làm trong task này
- Số sát thương, độ giật, giá và menu chỉnh súng: phiếu `GD4-chinh-sung.md`. Món mới cho 14 khẩu còn lại cũng thuộc phiếu đó.
- Màn hình lắp phụ kiện trong túi đồ, nút Inspect trên điện thoại, âm thanh.

## Cách xem (Tuán tự làm)
1. Lấy nhánh của PR 176 (hoặc `main` sau khi merge), mở place trận, bật `rojo serve`, nối Rojo rồi bấm Play. Chờ Output báo đã nạp súng.
2. Cầm một khẩu súng bất kỳ, rồi dùng các phím:

| Phím | Việc |
|---|---|
| `.` và `,` | khẩu sau, khẩu trước trong 20 khẩu |
| `K` | đổi kính |
| `N` | đổi đầu nòng |
| `H` rồi `J` | chọn chỗ gắn khác (báng, băng đạn...), rồi đổi món ở chỗ đó |
| `R` | xem thay đạn, lần lượt còn đạn và hết đạn |
| `I` | Inspect, bấm lại để thôi |
| `V` | đổi nấc của kính hai nấc |
| `P` | thôi thử, về súng thật |

3. Đứng, đi, chạy, ngồi, lăn; bắn không ngắm; giữ chuột phải để ngắm rồi bắn.

Đổi khẩu bằng phím thử chỉ đổi hình và hoạt ảnh, chỉ số bắn vẫn của món đang cầm.

## Đã kiểm, chưa kiểm
- Đã kiểm ngoài Roblox: dáng người do code trong game tính ra so với bản dựng video trên cả 20 khẩu (lệch nhiều nhất 0,11 stud ở khuỷu tay lúc tay duỗi gần thẳng), test Lune, kiểm kiểu, build hai place.
- **Chưa chạy trong Studio lần nào**: hướng lưới lúc nạp, độ mượt khi đổi động tác, góc ngắm thật, dáng của người chơi thứ hai, sức nặng trên điện thoại.

## Giả thuyết cần thử
Cỡ súng, độ nặng tay và góc ngắm có còn thấy đúng khi tự điều khiển, hay chỉ đẹp trong video?

## Tiêu chí đạt
- [ ] 20 khẩu cầm, bắn, thay đạn và Inspect đúng như video đã duyệt
- [ ] Người chơi thứ hai thấy đúng súng, đúng phụ kiện, đúng dáng
- [ ] Đổi súng hoặc lăn né giữa lúc thay đạn không kẹt dáng, không mất đạn
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh

## Số TẠM
Phím Inspect (I) và nấc kính (V), góc nhìn của từng kính, độ giật hình, lửa đầu nòng, vỏ đạn, nhịp kéo khóa: `Config/Guns.luau`, `Config/Keys.luau`, `Models/GunSights.luau`.
