# Phiếu 01.03 · Gói khởi đầu

- Cổng 1 · Tuán duyệt triển khai và thử ngày 30/12/2026 theo CX-037. Cổng 2 · Tuán đã duyệt theo CX-038 ngày 30/12/2026.
- Codex · `codex/tiep-quan-gd4-tich-hop` · mốc `abddeaf` · [Sổ tích hợp](../tasks/GD4-tich-hop.md) · [Thiết kế GĐ2.4](GD2.4-goi-khoi-dau.md).
- Phạm vi gồm phiếu, bằng chứng và sổ tiến độ. Dùng căn cứ cục bộ và kho giả. Không thay đổi luật, giao diện hoặc dữ liệu thật.

## Cách thử và tiêu chí

1. Hồ sơ mới có quyền nhận. Mở bảng NPC, nhận đủ gói hiện hành trong Kit.luau gồm súng, dao, balo, 90 đạn, 2 băng, 2 đồ hộp và 2 nước. Kiểm tra mác starter và chỉ một giao dịch.
2. Nhận lặp, mở lại hồ sơ giả rồi rút thành công. Quyền đã dùng không tự bật. Sau khi chết quyền nhận bật, đứng xa NPC không thể lĩnh.
3. Giữ đồ cũ ở rương và ô an toàn. Khi nhận lại, so cảnh báo thu hồi, UID cũ và mới, bảo toàn đồ riêng. Kiểm tra đầy balo và luồng thoát trận. Tách rõ ca mô phỏng với ca Play.

## Kết quả 30/12/2026, 20:04 · Tuán đã duyệt

Đã kiểm tra trên nền `abddeaf`. Không cần sửa mã game. Dùng Kit.luau hiện hành để đối chiếu vì danh sách trong phiếu GĐ2.4 đã cũ.

| Ca | Kết quả |
|---|---|
| Studio PC, tiến sát NPC và nhấn F để mở rồi F để nhận | Đủ 7 loại theo danh sách trên, 10 mã vật phẩm riêng biệt đều có mác starter. Súng nạp 30 viên ngoài 90 viên dự trữ. |
| Gửi yêu cầu lặp, nạp lại hồ sơ rồi mô phỏng rút thành công | Vẫn một lần cấp, cùng 10 mã, không mở lại quyền. |
| Mô phỏng chết và thử nhận từ xa | Quyền được mở lại. Máy chủ từ chối cấp khi đứng xa NPC. |
| Nhận lại bằng F | Bảng báo thu 3 món. Dao, băng trong rương và nước trong ô an toàn được thu đúng 3 mã cũ. Đồng hồ riêng vẫn nguyên. |
| Mô phỏng thoát giữa trận và nạp lại | Ghi nhận chết, mở lại quyền. NPC báo thu 1 dao cũ. |
| Balo và túi đầy, nhận lại rồi gửi lặp và nạp lại | Súng và dao vào ô trang bị, 8 chồng vào hòm nhận đồ. Giữ nguyên 42 mã đồ riêng. Không cấp trùng. |

[Trước khi nhận](bang-chung/GD4-01.03/KitFirst.jpg) · [Sau khi nhận](bang-chung/GD4-01.03/KitTaken.jpg) · [Thu hồi 3 món](bang-chung/GD4-01.03/KitRecall.jpg) · [Dữ liệu đối chiếu](bang-chung/GD4-01.03/studio.json)

Đã chặn truy cập kho thật trong bản thử. Ba lần đóng và tải lại hồ sơ dùng cùng người chơi giả trong một máy chủ. Chưa chơi trận xuyên place, thử di động hoặc đăng nhập từ kết nối mới. Phần lưu bền theo [DEV-01](../tasks/GD4-luu-ben-Dev.md). Xác nhận hòm bằng dữ liệu máy chủ. Chưa thử lấy đồ từ hòm qua UI vì khi dịch chuyển thử sát tường, nhân vật rơi khỏi phòng. Studio có cảnh báo TexturePack HTTP 429.

Lune đạt 798/798, gồm 9/9 ca Starter. StyLua, Selene, hai bản build Rojo, check-places và export-localization đạt. Mốc này chưa có tools/validate.
