# 15.03 · Hiệu chỉnh sau khi xem UI

Codex · codex/tiep-quan-gd4-tich-hop · [Sổ](../tasks/GD4-tich-hop.md) · [Yêu cầu CX-067](../design/quyet-dinh-moi.md)

Đã duyệt [khung C](bang-chung/GD4-15.01/ShopB.jpg) và [nút chọn nhóm](bang-chung/GD4-15.01/DevBase.jpg) theo CX-066. Dùng lại các thành phần này trong phạm vi chỉnh UI theo yêu cầu tiếp theo. Nền f13fde79.

- Bỏ nền và viền ngoài cụm trạng thái. Giữ chữ và từng thanh chỉ số.
- Giữ bố cục ba cột. Đặt nút danh mục và lọc ở hàng chuyển trang. Danh sách mở trong khay hàng, không che chi tiết và giỏ. Chọn loại, bậc, thứ tự giá. Giữ giỏ khi đổi bộ lọc.
- Đồng bộ Trade, chọn vật phẩm, DEV, quầy mua và bán với mẫu chung. Không sửa giao dịch phía máy chủ, không publish.
- Phạm vi src/Client/UI, src/Shared/Util, src/Shared/Localization, tests và sổ. Thử Studio bản sao Base và Raid, kiểm tiền, chuyển trang và đổi quầy.

## Kết quả CX-067 · 31/12/2026

- Studio cục bộ, dữ liệu thử. Raid hiện các thanh chỉ số không nền chung. Base mở DEV, quầy và bàn giao dịch trong quán rượu.
- Lọc Rifles còn 4 khẩu, sắp giá vẫn giữ Glock trong giỏ. Đổi sang phụ kiện, mua cùng kính ngắm hết 380 B, ví từ 1.950 còn 1.570 B.
- Lượt riêng có 9 món Boosters. Mua thuốc và giáp hết 320 B. Đưa thuốc cùng 100 B lên bàn, kiểm phí 5 B mỗi bên rồi hủy và nhận lại đồ. Bán thuốc cho NPC được 95 B, ví tăng từ 1.630 lên 1.725 B.
- iPhone 17 Pro giả lập, Equipment có 51 món. Helmets và Tier 2 còn Forest scout helmet giá 130 B. Đã trả giả lập về mặc định.
- 907/907 bài Lune trong 113 tệp, StyLua và Selene đạt. Rojo Base và Raid có 63 dịch vụ mỗi bản, 1.768 khóa dịch. Chờ máy thật và giao dịch hai người. Chưa publish.

[Boosters](bang-chung/GD4-15.03-UI/Boosters.jpg) · [Dev](bang-chung/GD4-15.03-UI/Dev.jpg) · [FilterPrice](bang-chung/GD4-15.03-UI/FilterPrice.jpg) · [GearTouch](bang-chung/GD4-15.03-UI/GearTouch.jpg) · [Guns](bang-chung/GD4-15.03-UI/Guns.jpg) · [HelmetTouch](bang-chung/GD4-15.03-UI/HelmetTouch.jpg) · [HudClear](bang-chung/GD4-15.03-UI/HudClear.jpg) · [Trade](bang-chung/GD4-15.03-UI/Trade.jpg) · [TradePick](bang-chung/GD4-15.03-UI/TradePick.jpg)
