# Phiếu giai đoạn GĐ1: Vật phẩm và chiến đấu đầy đủ

- **Mã:** GĐ1 (phiếu con GĐ1.0 đến GĐ1.7)
- **Người làm:** Claude, năm luồng song song
- **Nguồn:** [Kế hoạch triển khai cả game](https://claude.ai/artifact/B8rdkmC7S5w87NKb5Lgm5j), mục 5 "GĐ1"; [Bản thiết kế hợp nhất](https://claude.ai/artifact/DymEW1k3gDboSc5Dvu6bAo), mục 1, 3, 5, 9, 11, 13
- **Bản thiết kế đã duyệt:** UI cần 4 bản vẽ của phiếu GĐ1.6, Tuán duyệt rồi mới dựng. Model: Tuán cho dùng model có sẵn trong `assets/models/Model Game` làm hình tạm, thay được về sau (19/12).
- **Trạng thái:** Xong, vào main ngày 22/12/2026 (PR 82, gộp mọi PR của giai đoạn trong một merge commit, sau khi Tuán chơi thử và ghi "khá ổn rồi, giờ merge tất cả"). Còn thiếu: ảnh Studio chụp cùng khung với bản vẽ 1a, 2a, 6, 8a. Thay đổi sau chơi thử 22/12: bỏ vùng nhìn giới hạn của người chơi (Tuán chọn), HUD theo bản vẽ 8. Đã duyệt 19/12/2026. Tuán trả lời sáu câu hỏi trong luồng "Triển khai GĐ1" rồi ghi "Xác nhận" cho bản yêu cầu (20:41 giờ Việt Nam).

## Mục tiêu
Cuối GĐ1 Tuán chơi một trận trên map xám có giáp và giáp đầu 7 cấp, đạn có cấp, sáu nhóm súng, trạng thái xấu và đồ y tế, đủ ô trang bị, rương đồ rơi. Đồ trong trận dùng model có sẵn trong repo thay cho khối xám.

## Quyết định của Tuán cho GĐ1 (19/12)
1. Năm luồng: Triển khai GĐ1 (điều phối, hợp đồng chung, GĐ1.1), GĐ1 giáp, đạn và súng (GĐ1.2, GĐ1.3), GĐ1 trạng thái xấu và phần còn lại (GĐ1.4, GĐ1.5), GĐ1 vẽ UI (GĐ1.6), GĐ1 đưa model vào game (GĐ1.7).
2. Số thiết kế chưa có giá trị (giáp trừ bao nhiêu, đạn lọt qua bao nhiêu, mòn bao nhiêu, bán kính gom rương đồ rơi, đèn hao bao nhanh, ngưỡng đòn gây vết thương nặng, máu tối đa giảm bao nhiêu...) là thông số tạm trong Config. Số khởi đầu ghi trong phiếu con, Tuán chỉnh khi chơi thử.
3. Dùng model có sẵn ngay từ GĐ1. Mỗi món là một khung: hình, model, chỉ số, đặc tính và cơ chế đều thay được về sau.
4. Luồng model là luồng riêng, dùng skill `roblox-game-builder`. Cả năm luồng theo skill `roblox-game-workflow` và khớp nhau chặt qua hợp đồng.
5. Đưa vào game bộ tối thiểu khoảng 50 món (danh sách ở mục "Bộ món GĐ1").
6. Vòng thiết kế map đầu tiên (D-042) mở khi GĐ1 xong.

## Cách duyệt trong GĐ1
Như GĐ0: Tuán đã duyệt một lần cho cả GĐ1. Mỗi phiếu con vẫn viết vào `docs/demos/GD1.x-*.md` nhưng không dừng chờ duyệt. Dừng hỏi Tuán khi: bug P0 hoặc P1; phải làm khác phiếu này; hết mỗi đợt để Tuán chơi thử; tới việc của Tuán (tạo khóa tải model, merge, publish). Bản vẽ UI vẫn duyệt riêng theo luật thiết kế trước, làm sau.

## Phiếu con và luồng

| Mã | Việc | Luồng |
|---|---|---|
| GĐ1.0 | Hợp đồng GĐ1: kiểu dữ liệu, Remote mới, hợp đồng model (tên model, điểm gắn, kích thước), danh mục ~50 món với số tạm | Triển khai GĐ1 |
| GĐ1.1 | Túi đồ đầy đủ: ô trang bị (2 súng, cận chiến, giáp thân, đội đầu, balo), ô an toàn 2 ô, tách chồng, chuyển nhanh, chọn giữa nhiều vật lục, rương đồ rơi (D-009, D-012, D-020, D-026, D-030) | Triển khai GĐ1 |
| GĐ1.2 | Giáp và đạn: 7 cấp, ba trường hợp đạn gặp giáp, hai vùng trúng, mòn giáp, đồ sửa giáp, dấu trúng xuyên hay bị chặn, đổi cấp đạn; lính mặc giáp và dùng đạn có cấp (D-019, D-020, D-051 G3) | GĐ1 giáp, đạn và súng |
| GĐ1.3 | Sáu nhóm súng: loại đạn riêng, giảm sát thương theo cự ly, độ ồn, thời gian cầm súng lên, đổi chế độ bắn, đặc tính; mỗi nhóm một khẩu (D-022) | GĐ1 giáp, đạn và súng |
| GĐ1.4 | Trạng thái xấu và đồ y tế: chảy máu, gãy xương, ba mức chấn thương, món chữa riêng, món chữa hết; theo về căn cứ, tạm dừng ở căn cứ, chết thì xóa (D-021, D-033, D-043, D-069) | GĐ1 trạng thái xấu và phần còn lại |
| GĐ1.5 | Phần còn lại: thời gian chờ lăn né, vật nấp, đèn pin cầm tay và mũ có đèn có độ bền, đồ hiện trên người (D-014, D-026, D-032, D-083) | GĐ1 trạng thái xấu và phần còn lại |
| GĐ1.6 | Bốn bản vẽ UI theo bộ khung mẫu C: túi đồ và trang bị, lục đồ, HUD trạng thái xấu (có dấu trúng và chỉ báo đèn), đổi cấp đạn và chế độ bắn | GĐ1 vẽ UI |
| GĐ1.7 | Đưa ~50 model có sẵn vào game: tải lên Roblox, cỡ theo stud, hướng, chỗ cầm, điểm gắn, icon | GĐ1 đưa model vào game |

Luồng "Triển khai GĐ1" điều phối: giữ `src/Shared/Contracts/` và `DataService`; luồng khác cần đổi ở đó thì nhắn luồng này. Chia file và việc từng luồng: `/mnt/project-files/trien-khai/GD1/GD1-chia-viec.md`.

## Bộ món GĐ1 (khoảng 50 món)
- 6 súng, mỗi nhóm một khẩu: súng lục, tiểu liên, súng săn bắn chùm, súng trường tấn công, súng bắn tỉa, súng máy.
- Giáp thân cấp 1 đến 7 và giáp đầu cấp 1 đến 7.
- Đồ sửa giáp các cấp (giáp thân và giáp đầu).
- Mỗi trạng thái xấu một món chữa riêng, một món chữa hết, hai món hồi máu (rẻ và đắt).
- 3 đến 4 cỡ balo, 1 dao, đồ ăn và nước đang có.
- Đạn: mỗi loại đạn của 6 nhóm, đủ cấp để thử ba trường hợp đạn gặp giáp. Đạn chỉ cần icon.
- Đèn pin, mũ có đèn: chưa có model, dùng khối xám.

## Bốn đợt
1. **Đợt 1:** hợp đồng GĐ1 vào main; logic giáp và đạn, trạng thái xấu, túi đồ đầy đủ có test Lune; 4 bản vẽ UI gửi Tuán duyệt; luồng model thử tải lên một món, chuẩn hóa giáp, giáp đầu và 6 súng. Hết đợt Tuán chơi: bắn lính mặc giáp các cấp bằng đạn các cấp, thấy xuyên và chặn.
2. **Đợt 2:** túi đồ, lục đồ, rương đồ rơi dựng theo bản vẽ; sáu nhóm súng; model giáp và súng vào game.
3. **Đợt 3:** trạng thái xấu, đồ y tế, đồ sửa giáp, HUD trạng thái; model y tế và balo.
4. **Đợt 4:** thời gian chờ lăn né, vật nấp, đèn, đồ hiện trên người; đo khung hình trên điện thoại; Tuán chơi cả GĐ1 trên game Dev cùng ba việc GĐ0 để lại.

## Không làm trong GĐ1
- Khoảng 75 model còn lại trong thư mục; tô lại model theo khung nét cọ.
- Phụ kiện súng (gồm đèn gắn súng) (D-020, D-057).
- Tên và chỉ số thật của từng khẩu súng (vòng thiết kế map, D-042).
- Căn cứ thật, phòng riêng, rương kho (GĐ2); gục và cứu (GĐ3); mua bán, giá NPC (GĐ4); số sát thương, bản đồ lớn, nút cảm ứng (GĐ6).
- Publish. Tuán tự publish game Dev.

## Giả định đã nêu trong bản yêu cầu (Tuán xác nhận cùng bản)
- Tên hiện trong game là tên trung tính tạm ("Súng lục mẫu"...), không dùng tên súng thật trong thư mục model, vì luật thiết kế riêng và rủi ro nhãn hiệu. Tên thật đặt ở vòng thiết kế map.
- Giữ nguyên màu và texture của model.

## Cách xem (Tuán tự làm, cuối mỗi đợt)
1. `git checkout main`, `git pull`, dừng Rojo, `wally install`, chạy lại hai `rojo serve` (34873 căn cứ, 34872 trận) trong `D:\Roblox\extraction-game` trên máy TJOL.
2. Mở place trận trong Studio, Play. Mỗi đợt có danh sách bước riêng trong tin nhắn cuối đợt.
3. Đợt 4: vào game Dev "Extraction Dev" bằng Roblox, chơi một trận đủ: mặc giáp, bắn lính, dính trạng thái, chữa, rút về căn cứ, kiểm trạng thái còn nhưng tạm dừng; mở game trên điện thoại một lần, bật thống kê hiệu năng, đọc khung hình.

## Giả thuyết cần thử
- Nhìn lính có đoán ra cấp giáp không (D-019), khi giáp là model thật.
- Ba trường hợp đạn gặp giáp có dễ hiểu ngay từ dấu trúng không.
- Thiếu đúng món chữa có làm người chơi phải tính mang gì vào trận không (D-021).

## Tiêu chí đạt
- [ ] Giáp các cấp gặp đạn đúng ba trường hợp, dấu trúng xuyên và chặn khác nhau, giáp hết độ bền thì hết tác dụng, sửa được trong trận
- [ ] Sáu khẩu đúng loại đạn, đổi cấp đạn và chế độ bắn được
- [ ] Từng trạng thái xấu chữa đúng món, còn khi về căn cứ nhưng tạm dừng, chết thì xóa
- [ ] Đủ ô trang bị, ô an toàn giữ đồ khi chết, tách chồng, chuyển nhanh, chọn vật lục, rương đồ rơi
- [ ] Model đúng cỡ, đúng chỗ trên tay, lưng, đầu, thân
- [ ] Test Lune xanh cho đạn gặp giáp, trạng thái xấu, túi đồ
- [ ] Output Studio không có dòng đỏ
- [ ] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn, không còn chữ viết cứng
- [ ] Không còn P0, P1; CI xanh ở mọi PR; Tuán đã chơi bản cuối trên game Dev

## Rủi ro
- Tải model lên Roblox chạy trên máy Tuán: Tuán tạo khóa Open Cloud và bấm chạy thật. Công cụ tải lên của kho chưa chạy với Roblox thật lần nào, nên lần đầu chỉ thử một món.
- Model vào sớm hơn kế hoạch (GĐ5 thành GĐ1) nên chưa qua khung phong cách từng nhóm; sau này có thể thay.
- Năm luồng chung một máy Studio nên có lúc phải xếp hàng.
