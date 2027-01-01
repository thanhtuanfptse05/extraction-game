# Phiếu demo GD4-sung-2-o-thanh-keo: súng lớn 2 ô, thanh kéo ở cửa hàng

- **Người làm:** Claude
- **Nhánh:** `claude/project-thread-p7oh2x`
- **Bản thiết kế:** [súng 2 ô](../design/GD4/GD4-1-sung-2-o.png), [thanh kéo](../design/GD4/GD4-2-thanh-keo.png), nguồn ở `docs/design/GD4/nguon/sung-2-o/`
- **Trạng thái:** Đã duyệt (Tuán, 01/01/2027, chọn “Duyệt cả hai” trên thẻ), gồm cả ba đề xuất. Ghi ở D-178, D-179.

## Mục tiêu
Lời Tuán 01/01/2027: "súng lớn giờ sẽ chiếm 2 ô và có thể xoay (tất cả súng trừ súng lục)"; "những cái dùng nút sang trang như là cửa hàng các thứ sẽ thay bằng 1 thanh kéo lên xuống bên phải".

## Sẽ làm
- Súng thuộc mọi nhóm trừ súng lục chiếm 2 ô liền nhau: nằm ngang (2 × 1) hoặc xoay dọc (1 × 2). Áp dụng cho balo, hòm, xác, rương kho, bàn trao đổi.
- Xoay bằng phím R khi đang kéo, hoặc nút Xoay trong thẻ món (điện thoại và PC). Chuyển nhanh thì game tự tìm chỗ và tự xoay.
- Lưới cố định: balo 4 cột, hòm và rương 5 cột, như hiện nay.
- Cửa hàng: lưới hàng cuộn dọc, thanh kéo bên phải, bỏ nút ‹ › và số trang. Hàng chọn bộ lọc có nút ‹ › thành danh sách thả xuống.

## Đề xuất của Claude, đã duyệt
- Ngăn dùng nhanh không nhận súng lớn (sửa D-085).
- Bàn trao đổi 8 ô xếp thành lưới 4 × 2.
- Đồ đang có: tự xếp lại một lần; khẩu không còn chỗ vào hòm nhận đồ.

## Không làm trong task này
Kích thước khác 1 ô cho món không phải súng; đổi số ô của balo hay rương.

## File sẽ sửa
`Util/Inventory`, `InventoryMove`, `BagView`, `Stash`, `Profile`, `Trade`, `Shop`; `UI/BagScreen`, `BagDrag`, `BagInfo`, `TradeScreen`, `MaterialsShop`, `ShopToolbar`; `Contracts`, chuỗi dịch, test.

## Cách xem (Tuán tự làm)
1. Mở túi có súng trường: súng chiếm 2 ô. Kéo và bấm R: súng xoay dọc.
2. Thả vào chỗ chỉ còn 1 ô trống: viền đỏ, súng về chỗ cũ.
3. Cất vào rương, lấy ra, vào lại game: súng vẫn đúng chỗ, đúng hướng.
4. Mở cửa hàng: lăn chuột hoặc kéo thanh bên phải.

## Tiêu chí đạt
- [ ] Không mất, không nhân đôi món nào khi xếp lại, đổi chỗ, chết, trao đổi (có test)
- [ ] Output Studio không có dòng đỏ
- [ ] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn
- [ ] CI xanh
