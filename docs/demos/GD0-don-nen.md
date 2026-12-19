# Phiếu giai đoạn GĐ0: Dọn nền

- **Mã:** GĐ0 (phiếu con GĐ0.1 đến GĐ0.6)
- **Người làm:** Claude, ba luồng song song
- **Nguồn:** [Kế hoạch triển khai cả game](https://claude.ai/artifact/B8rdkmC7S5w87NKb5Lgm5j), mục 5 "GĐ0. Dọn nền"
- **Bản thiết kế đã duyệt:** không cần cho GĐ0.1 đến GĐ0.5 (không có UI mới, không có model). GĐ0.6 cần bản vẽ bộ khung UI mẫu C được Tuán duyệt.
- **Trạng thái:** Xong 19/12/2026 (Tuán chơi thử cuối đợt 2 trên game Dev). Đã duyệt từ đầu: Tuán 19/12: "Bắt đầu tạo luồng, chia việc, triển khai GĐ0 đi... nếu có gì cần thì yêu cầu lại với tôi".

## Mục tiêu
Đổi nền kỹ thuật để các giai đoạn sau không phải làm lại: đồ có mã riêng và đi qua một lớp giao dịch, hồ sơ lưu được đồ, tiền, phòng, hai place căn cứ và trận, bộ khung UI mới. Người chơi gần như không thấy gì mới.

## Cách duyệt trong GĐ0
Tuán duyệt một lần cho cả GĐ0 (theo đề xuất mục 9 của kế hoạch). Mỗi phiếu con vẫn được viết vào `docs/demos/GD0.x-*.md` nhưng không dừng chờ duyệt. Dừng hỏi Tuán khi: bug P0 hoặc P1; phải làm khác kế hoạch; hết mỗi đợt để Tuán chơi thử; việc của Tuán (tạo game Dev, merge). UI vẫn theo luật thiết kế trước, làm sau.

## Phiếu con và luồng

| Mã | Việc | Luồng |
|---|---|---|
| GĐ0.1 | Đóng việc cũ: merge PR 14, 15, 16 (xong 19/12, Tuán chọn "Claude merge cả ba"); cập nhật `docs/TASKS.md`; thử lưu thật trên game Dev | Triển khai GĐ0 dọn nền |
| GĐ0.2 | Hợp đồng vật phẩm bản 3: bậc (cấp), độ bền và độ bền tối đa, mác khóa, xếp chồng, nhóm đồ, loại đạn, ô trang bị; mỗi món là một bản ghi có mã riêng | Triển khai GĐ0 dọn nền |
| GĐ0.3 | Lớp giao dịch đồ và tiền ở server: mọi thay đổi túi đồ, rương, tiền đi qua một chỗ, có nhật ký, test bằng Lune | Triển khai GĐ0 dọn nền |
| GĐ0.4 | Hồ sơ người chơi bản 2: đồ trên người, ô an toàn, rương kho, phòng, tiền, nhiệm vụ, kinh nghiệm, cờ đang trong trận; bước nâng cấp từ bản 1 | Triển khai GĐ0 dọn nền |
| GĐ0.5 | Tách hai place trong một game: căn cứ (server chung) và trận (server riêng cho từng trận), chuyển người chơi kèm dữ liệu và khóa phiên | Tách hai place GĐ0 |
| GĐ0.6 | Bộ khung UI mẫu C thành Theme và các mảnh dùng chung, dùng được cả chuột và cảm ứng | Dựng bộ khung UI mẫu C |

Luồng "Triển khai GĐ0 dọn nền" điều phối: giữ `src/Shared/Contracts/` và `DataService`; luồng khác cần đổi ở đó thì nhắn luồng này.

## Hai đợt
1. **Đợt 1:** GĐ0.1 đến GĐ0.4; GĐ0.6 bản vẽ bộ khung được duyệt, Theme và các mảnh chung; GĐ0.5 tách file project và chạy theo vai place, Studio vẫn chạy chặng A trong một place. Hết đợt: Tuán chơi chặng A trên main và thử lưu thật trên game Dev.
2. **Đợt 2:** GĐ0.5 chuyển căn cứ sang trận và về lại trên game Dev, dùng hồ sơ bản 2; GĐ0.6 màn xem thử bộ khung. Hết đợt: Tuán vào game Dev, đi từ căn cứ vào trận, rút, về căn cứ, thoát, vào lại thấy dữ liệu đúng.

## Không làm trong GĐ0
- Luật chơi mới của GĐ1 trở đi: giáp chặn đạn, đổi cấp đạn, trạng thái xấu, căn cứ thật, phòng riêng, NPC. GĐ0 chỉ chừa chỗ trong hợp đồng và hồ sơ.
- Vẽ lại các màn UI cũ của chặng A.
- Publish. Tuán tự publish game Dev.

## Cách xem (Tuán tự làm, cuối mỗi đợt)
1. `git checkout main`, `git pull`, dừng Rojo, `wally install`, chạy lại `rojo serve`.
2. Đợt 1: mở place game trong Studio, Play: chơi một trận như chặng A (nhặt đồ, bắn, rút). Stop, Play lại: đồ mang về còn trên người.
3. Đợt 1, trên game Dev (đã bật API Services, bỏ `StudioTestNoSave`): Play, rút với vài món, Stop, Play lại: Output in hồ sơ bản 2 với đúng đồ đó.
4. Đợt 2: vào game Dev bằng Roblox (không phải Studio), đi từ căn cứ vào trận, rút, về căn cứ, thoát, vào lại.

## Tiêu chí đạt
- [x] Chặng A chạy lại được trên nền mới
- [x] Lưu thật qua hai lần Play trên game Dev
- [x] Test Lune xanh cho lớp giao dịch: không mất, không nhân đôi đồ khi lỗi giữa chừng
- [x] Đi căn cứ → trận → căn cứ trên game Dev, dữ liệu đúng
- [x] Output Studio không có dòng đỏ
- [x] CI xanh ở mọi PR

## Kết quả (19/12/2026)

PR đã merge: 28 (GĐ0.1), 29 (GĐ0.2), 31 (GĐ0.3), 32 (GĐ0.4), 30 và 39 (GĐ0.5 đợt 1 và 2), 33 (GĐ0.6). Main sau GĐ0: 157/157 test Lune đạt, kiểm kiểu sạch, hai place build đúng vai (`lune run scripts/check-places`), CI xanh.

| Tiêu chí | Bằng chứng |
|---|---|
| Chặng A trên nền mới | Đợt 1 chạy trong Studio trên nhánh thử gộp: nhặt, lấy hết, dùng, nạp đạn, rút, chết đều đúng, không dòng đỏ. Ảnh `bang-chung/GD0-dot1/01`, `02`; log trong PR 29, 31, 32. Lỗi tìm thấy và đã sửa: bộ đồ mẫu sau khi chết cho thêm con dao thứ hai (PR 32). |
| Lưu thật | Place trận của game Dev, kho `ExtractionGame_Dev_v1`: rút, Stop, Play lại thì túi đồ đúng từng món; thoát giữa trận thì lần sau tính là chết. Ảnh `bang-chung/GD0-dot1/03`, `04`; log trong PR 32. |
| Lớp giao dịch | `tests/Transaction.spec.luau` (lỗi giữa chừng thì trả lại nguyên trạng, kiểm số lượng trước và sau). |
| Căn cứ → trận → căn cứ | Tuán chơi trên game Dev (hai place đã publish). Thoát giữa trận rồi vào lại: tới căn cứ, tính là chết một lần. Bấm cổng: vào server trận riêng, hồ sơ sang được mà không bị đuổi, nhận lại bộ đồ mẫu sau khi chết. Ảnh và log: `bang-chung/GD0.5-dot2/`, PR 39. Rút rồi về căn cứ, chết rồi về căn cứ: Tuán xác nhận là chạy đúng; dựng lại từ log ứng dụng Roblox trên máy thử (PR 39): rút ở trận 1, về căn cứ, vào trận 2 với túi 13/20 (bộ đồ mẫu, 2 chai nước, 1 linh kiện nhặt ở trận 1, không có bộ đồ mẫu thứ hai); chết ở trận 2, về căn cứ, trận 3 chỉ còn bộ đồ mẫu. Mỗi lần chuyển place dưới 1 giây, 0 lỗi, 0 cảnh báo. |
| Output, CI | Không dòng đỏ ở mọi lượt chạy; CI xanh ở mọi PR của GĐ0. |

Chưa thử, mang sang lượt chơi thử đầu của GĐ1:
- Rút rồi về căn cứ, vào trận lại: chụp túi ngay trước khi rút và log `[Game]` tab Server của server trận ("hết trận: extracted", "mất K ô đồ" khi chết); lần này chỉ có log phía người chơi.
- Đổi ngôn ngữ Roblox sang English và một ngôn ngữ khác: chữ cổng "Vào trận" và nút "Về căn cứ".
- Vào thẳng server công khai của place trận thì bị đưa về căn cứ (khó tạo khi place trận chỉ mở qua teleport; có thể tắt Direct Access của place trận trên Creator Hub làm lớp chặn thứ hai).
