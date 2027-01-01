# 01.07 · Hủy và bán

Cổng 1 đã duyệt theo CX-042 và CX-043. Codex · `codex/tiep-quan-gd4-tich-hop` · nền `7f385ca` · [Sổ tích hợp](../tasks/GD4-tich-hop.md).

## Phạm vi và căn cứ

Dùng [thùng rác ở căn cứ](GD2.2-phong-rieng.md) và phần thu mua theo phiếu GD4.1-npc-ban.md ở `7d92c52`. Nền chưa có ShopService. Nối riêng NPC thu mua ở Dev và Studio, giữ sáu quầy cho nhóm 04. Giữ tên và kho đồ hiện tại, đối chiếu giá bán với danh mục GĐ4. Không sửa bản đồ hoặc dữ liệu thật.

1. Thử hủy hộp thoại xóa rồi xác nhận với đồ mẫu. Kiểm tra chồng đồ và tiền.
2. Đưa hàng vào khay, hủy và kiểm tra hoàn đồ. Xác nhận bán nhẫn vàng, ổ cứng và máy tính bảng. Kỳ vọng nhận 2.380 và giữ máy ảnh.
3. Kiểm tra yêu cầu lặp, hàng khóa, khôi phục và kiểm tra tự động.

## Kết quả 30/12/2026, 20:33 · Codex kiểm đạt theo CX-043

Studio PC dùng kho giả, chặn DataStore thật. Cấp 6 chồng mẫu bằng mã thử. Kéo chồng 2 băng vào thùng rác, bấm Hủy giữ nguyên. Kéo lại và xác nhận chỉ xóa đúng chồng đó. Lặp yêu cầu ở ô trống không sinh giao dịch. Số dư vẫn là 0.

Mở NPC bằng F. Đóng khay trả đúng nhẫn vàng về túi. Yêu cầu đưa đồng hồ có khóa starter vào khay bị chặn. Bấm lần lượt 3 món rồi xác nhận bán. Nhẫn 1.700 + ổ cứng 100 + máy tính bảng 580 = 2.380. Máy ảnh và đồng hồ còn đúng mã, khay trống. Lặp bằng mã phiên cũ và xác nhận khay trống không cộng lần hai. Chỉ có một shop_confirm.

[Hỏi xóa](bang-chung/GD4-01.07/TrashAsk.jpg) · [Báo giá](bang-chung/GD4-01.07/SaleQuote.jpg) · [Sau bán](bang-chung/GD4-01.07/SaleDone.jpg) · [15 mốc dữ liệu](bang-chung/GD4-01.07/studio.json)

Đã ghép ShopService, ShopController, ShopScreen, Shop, dữ liệu giá, cấu hình và chuỗi liên quan. Khôi phục pendingSale tùy chọn khi nạp túi. Chỉ đăng ký quầy buyer. Dùng giá mặc định từ DevLoot.trade cho các mã GĐ4, giữ danh mục đang chơi. Khi ghép nhóm 03 và 04 cần nối lại bảng giá chỉnh động và sáu quầy. Không lấy phần súng và menu của nhánh NPC. Sửa thiếu 228 khóa dịch phát hiện lần đầu. Lune 804/804 gồm 6 bài Shop, StyLua, Selene, hai build, check-places và xuất 1.001 khóa đạt. Chưa có tools/validate. Khôi phục khi đầy có test Lune. Chưa đo ngắt kết nối thật, cảm ứng hay lưu bền Dev.
