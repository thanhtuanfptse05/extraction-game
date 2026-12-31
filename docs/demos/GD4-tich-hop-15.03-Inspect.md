# 15.03 · CX-073 · Thẻ tương tác và Inspect

**Chờ duyệt bản vẽ** · Codex · codex/tiep-quan-gd4-tich-hop · nền fbc9afe8 · [Sổ](../tasks/GD4-tich-hop.md) · [CX-073](../design/quyet-dinh-moi.md) · [Mẫu C](bang-chung/GD4-15.01/ShopB.jpg)

## Cách xem

Mở [bản vẽ HTML](../design/GD4/ui15/inspect.html) trong trình duyệt, chọn Mobile hoặc PC, EN hoặc VI, rồi chọn loại món. Các nút trong thẻ là hình minh họa. Chữ nền là ảnh chụp Studio. Chưa thay mã game.

- [Súng trên điện thoại](../design/GD4/ui15/InspectGunMobile.png) · [PC](../design/GD4/ui15/InspectGunPC.png) · [Nút mắt trên HUD](../design/GD4/ui15/InspectHudMobile.png)
- [Đồ cấp 7 trên điện thoại](../design/GD4/ui15/InspectCrownMobile.png) · [PC tiếng Việt](../design/GD4/ui15/InspectCrownPC.png) · [Món thường](../design/GD4/ui15/InspectWaterMobile.png)

## Hiện trạng và đề xuất

BagInfo dùng nút Kit cũ. Không có Inspect trong danh sách thao tác thẻ món. PC có phím I cho súng, Touch chưa có nút. GunAnimController chặn khi còn cửa sổ mở. Có 14 GLB và kịch bản mẫu tại tools/models/bac7/xem/dien.js, chưa thấy luồng khoe đồ cấp 7 trong mã chạy.

- Đổi thẻ chọn món và các nút tương tác trên PC và mobile theo mẫu C. Vị trí cạnh ô, tự đổi phía ở mép, ưu tiên giữ nguyên ô đã chọn và nút đóng. Hai cột, nút chính vàng, nút phụ sáng, vứt hoặc xóa đỏ. Vùng chạm mục tiêu từ 44 px. Không đổi điều kiện dùng, tách, lấy, trang bị, phụ kiện, vứt hay xóa. Giữ xác nhận xóa. Giữ các dòng số và lý do khóa theo từng loại.
- [Súng](../design/GD4/hoat-anh-sung.md) đang cầm có Inspect trên thẻ. Thẻ đóng túi trước khi gọi đúng thao tác I. Với súng chưa cầm, giữ nút trang bị, không tự đổi súng. HUD cảm ứng có nút mắt 50 px phía trên cụm ngắm, chỉ khi đang cầm súng. Bấm lại để dừng. Giữ điều kiện chặn khi nạp, lăn, chạy, ngắm hoặc đang mở UI.
- [14 món sưu tầm cấp 7](../design/GD4/danh-muc/do-suu-tam.md) trong túi của mình có Inspect. Không hiện cho đồ thường, đồ chưa lấy hay mọi món khác chỉ vì cùng bậc. Dùng động tác riêng của từng món theo tài liệu, không tiêu hao. Người gần thấy, khóa bắn, hủy khi chạy nhanh, lăn, đổi súng hoặc trúng đạn. Kiểm tra duyệt hoạt ảnh riêng trước khi đưa vào Roblox.
- Nền PC 1360 × 685 và mobile 784 × 360 lấy từ các ảnh game có sẵn. Kiểm bản vẽ HTML 3 loại × 2 màn × 2 ngôn ngữ, không tràn nút hoặc thẻ. Các số trên thẻ là minh họa, bản chạy lấy dữ liệu hiện hành.

## Phạm vi và nghiệm thu sau duyệt

Dự kiến sửa src/Client/UI/BagInfo, BagScreen, Touch, controller túi và cảm ứng, chuỗi dịch EN/VI và tests. Dùng lại thao tác súng hiện có. Tách phần đưa động tác cấp 7 vào game, kiểm quyền sở hữu và đồng bộ server theo hợp đồng trước khi nối. Không publish, không sửa map hoặc thay luật. Chưa duyệt hoạt ảnh mới qua phiếu này.

- [ ] Kiểm đủ 14 mã và súng trong Base và Raid. Kiểm món thường, món người khác, trạng thái khóa, hủy và không mất đồ.
- [ ] PC và mobile EN/VI, kiểm vùng an toàn, góc màn, nút đóng, kéo thả và đổi kiểu nhập. Không che nút ngắm, bắn, nạp, không hiện Dev.
- [ ] Đo hai người với kho giả cho phần khoe đồ. Ảnh Play đặt cạnh bản duyệt, kiểm log, hai build và bộ kiểm dự án. Ghi riêng phần chưa đo máy thật.
