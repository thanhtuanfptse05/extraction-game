# Danh sách task

Tuán giữ file này. Mã: S = khung, A = bản chơi thử map xám (chặng A), G = lộ trình cũ, GĐ = giai đoạn của
[Kế hoạch triển khai cả game](https://claude.ai/artifact/B8rdkmC7S5w87NKb5Lgm5j), X = Codex, T = Tuán.
Trạng thái: Chờ phiếu → Phiếu chờ duyệt → Đang làm → Chờ demo → Xong.

## Đã xong

| Mã | Việc | Ai | Trạng thái | Phiếu / brief |
|---|---|---|---|---|
| S0 | Dựng khung dự án (gộp đa ngôn ngữ) | Claude | Xong | docs/demos/S0-khung-du-an.md |
| A1 | Thử tầm nhìn giới hạn | Claude | Xong (PR 3) | docs/demos/A1-tam-nhin.md |
| A2 | Camera, di chuyển, thể lực, trọng lượng | Claude | Xong (PR 4) | docs/demos/A2-camera-di-chuyen.md |
| A3 | Map thử, ngày và đêm | Claude | Xong (PR 5) | docs/demos/A3-map-ngay-dem.md |
| A4 | Chiến đấu | Claude | Xong (PR 6) | docs/demos/A4-chien-dau.md |
| A5 | Kẻ địch | Claude | Xong (PR 7) | docs/demos/A5-ke-dich.md |
| A6 | Nhặt đồ và balo | Claude | Xong (PR 8) | docs/demos/A6-loot-balo.md |
| A7 | Rút, chết, mini map, tổng kết | Claude | Xong (PR 9) | docs/demos/A7-rut-chet-tong-ket.md |
| A8 | Đói và khát | Claude | Xong (PR 10) | docs/demos/A8-doi-khat.md |
| A9 | Sửa theo bảng đối chiếu thông số | Claude | Xong (PR 14, 15, 16) | docs/demos/A9-sua-theo-doi-chieu.md |
| G2.1 | Nền lưu dữ liệu (ProfileStore, khóa phiên, kho Dev riêng) | Claude | Xong (PR 12); lưu thật đã thử trong GĐ0 | docs/demos/G2.1-nen-luu-du-lieu.md |
| X1 | Dựng hình khối súng trường mẫu | Codex | Đang làm (PR 18) | docs/tasks/X1-wpn-rifle-sample.md |

## GĐ0. Dọn nền (Tuán bảo bắt đầu 19/12, xong 19/12)

Phiếu giai đoạn: docs/demos/GD0-don-nen.md. Ba luồng Claude làm song song.

| Mã | Việc | Luồng | Trạng thái | Phiếu |
|---|---|---|---|---|
| GĐ0.1 | Đóng việc cũ: merge PR 14-16, cập nhật file này, thử lưu thật trên game Dev | Triển khai GĐ0 dọn nền | Xong (PR 28) | docs/demos/GD0-don-nen.md |
| GĐ0.2 | Hợp đồng vật phẩm bản 3 | Triển khai GĐ0 dọn nền | Xong (PR 29) | docs/demos/GD0.2-hop-dong-vat-pham.md |
| GĐ0.3 | Lớp giao dịch đồ và tiền ở server | Triển khai GĐ0 dọn nền | Xong (PR 31) | docs/demos/GD0.3-lop-giao-dich.md |
| GĐ0.4 | Hồ sơ người chơi bản 2 | Triển khai GĐ0 dọn nền | Xong (PR 32) | docs/demos/GD0.4-ho-so-ban-2.md |
| GĐ0.5 | Tách hai place: căn cứ và trận | Tách hai place GĐ0 | Xong (PR 30, 39) | docs/demos/GD0.5-tach-hai-place.md |
| GĐ0.6 | Bộ khung UI mẫu C thành Theme và mảnh dùng chung | Dựng bộ khung UI mẫu C | Xong (PR 33) | docs/demos/GD0.6-bo-khung-ui.md |
| T-GĐ0 | Tạo game Dev riêng tư có hai place, bật API Services | Tuán | Xong (game Extraction Dev) | docs/places.md |
