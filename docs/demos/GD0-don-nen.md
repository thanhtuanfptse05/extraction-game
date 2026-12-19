# Phiếu giai đoạn GĐ0: Dọn nền

- **Mã:** GĐ0 (phiếu con GĐ0.1 đến GĐ0.6)
- **Người làm:** Claude, ba luồng song song
- **Nguồn:** [Kế hoạch triển khai cả game](https://claude.ai/artifact/B8rdkmC7S5w87NKb5Lgm5j), mục 5 "GĐ0. Dọn nền"
- **Bản thiết kế đã duyệt:** không cần cho GĐ0.1 đến GĐ0.5 (không có UI mới, không có model). GĐ0.6 cần bản vẽ bộ khung UI mẫu C được Tuán duyệt.
- **Trạng thái:** Đã duyệt. Tuán 19/12: "Bắt đầu tạo luồng, chia việc, triển khai GĐ0 đi... nếu có gì cần thì yêu cầu lại với tôi".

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
- [ ] Chặng A chạy lại được trên nền mới
- [ ] Lưu thật qua hai lần Play trên game Dev
- [ ] Test Lune xanh cho lớp giao dịch: không mất, không nhân đôi đồ khi lỗi giữa chừng
- [ ] Đi căn cứ → trận → căn cứ trên game Dev, dữ liệu đúng
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh ở mọi PR
