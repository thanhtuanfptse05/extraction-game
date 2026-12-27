# GĐ4-KINH-TẾ: giá trị và mạng lưới đồ vật, bản bàn giao

Cập nhật: 26/12/2026, 21:30 (giờ Việt Nam). Dành cho phiên làm tiếp, Codex hay Claude. Đọc xong tệp này là đủ để bắt đầu, không cần mở tài liệu Claude hay `/mnt/project-files`.

## 1. Đang ở đâu

| Phần | Tình trạng |
|---|---|
| Giá trị, hàng NPC bán, công thức chế, đồ tháo ra của 535 món | Tuán chốt làm **bản thử** 26/12. Mọi số là TẠM |
| Trang web xem mạng lưới và chỉnh số | Xong: https://claude.ai/artifact/JK1X9DUUdjCrsW61mZiyR6 (riêng tư, tài khoản của Tuán mới mở được). Bản trong repo: mở `tools/economy/trang/index.html` bằng trình duyệt |
| Bản vẽ menu dev chung trong game Dev | Tuán duyệt 26/12: `docs/design/GD4/GD4-menu-dev-*.png` |
| Code trong game | **Chưa có dòng nào.** `src/Shared/Data` vẫn là đồ mẫu GĐ1 |
| Thử trong Roblox | Chưa |

## 2. Tệp nào làm gì

| Tệp | Việc |
|---|---|
| `docs/design/GD4/kinh-te/bang-gia.md` | Bảng đọc: giá, NPC bán, chế từ gì, tháo ra gì |
| `docs/design/GD4/kinh-te/so-kinh-te.json` | Cùng nội dung, để nạp vào game |
| `docs/design/GD4/kinh-te/ban-yeu-cau.md` | Bản yêu cầu Tuán đã xác nhận |
| `tools/economy/` | **Nguồn của mọi số.** Sửa ở `may.js` hoặc `mon.json`, chạy `xuat.js`. Đọc `README.md` trong đó |
| `docs/demos/GD4-menu-dev.md` | Phiếu code hai phần Đồ vật và Kinh tế của menu dev |
| `docs/tasks/GD4-chinh-sung.md` | Bàn giao phần súng, việc khác |

Bản trên trang web và bản trong repo không tự đồng bộ. Tuán chỉnh số trên trang thì vào phần Chỉnh số, ô "Chép bảng số", bấm **Chép**, rồi đưa đoạn chữ (chỉ gồm số khác bộ gốc) cho phiên đang làm để chép vào `GOC` trong `may.js`, rồi chạy `xuat.js`. Kiểm ngày 26/12, 21:22: trên trang chưa có số nào Tuán chỉnh.

## 3. Luật đã chốt

Luật cũ của kinh tế ở bản thiết kế hợp nhất, mục 10. Ba quyết định mới, đã ghi trong Nhật ký:

- **D-136:** game Dev có **một** menu dev để lấy và chỉnh mọi món, ba phần: Đồ vật, Súng, Kinh tế. Menu và trang web dùng chung một bảng số. Số làm hở giá vẫn lưu được nhưng báo đỏ, còn đỏ thì chưa vào game chính. Game chính không có menu.
- **D-137:** mốc tính bằng tiền lời của một trận đồ rẻ sống sót. Mất bộ đồ cấp 4: khoảng 4 trận. Một món sưu tầm bậc 7: khoảng 10 trận. Sống sót map khó với đồ cấp 4: lời 4 đến 5 trận. Tự chế thường rẻ hơn mua 1/4, có món tới 2/4. Khẩu đắt nhất gấp 4 đến 6 lần khẩu rẻ nhất cùng nhóm. Tiền đến nhiều nhất từ đồ sưu tầm trong hòm. Có món nên tháo hơn bán. Thẻ món ghi giá bán và **danh sách vật liệu** tháo ra, không quy vật liệu ra tiền. NPC bán gấp 2 giá mua lại là số mặc định, chỉnh được.
- **D-138, cập nhật bởi CX-012:** Hàng thường bậc 1–5 trong danh mục demo của mỗi quầy mở ngay. Ba mức quan hệ chỉ dùng để mở hàng đặc biệt. Xem [luật quầy bán và NPC thu mua](../design/GD4/kinh-te/npc-ban-va-thu-mua.md). NPC bán cả đồ ném tự chế, giá đắt để tự chế mới lợi. Xương chỉ bán hoặc dùng chế đồ, không tháo. Tỷ lệ đồ trong hòm chưa thiết kế, số đang dùng chỉ là demo.

Claude tạm đặt, Tuán chưa nói riêng: xương dùng cho Nẹp xương và Rìu nhỏ.

## 4. Thiết kế tiếp

Tuán đã chốt [rương kho](../design/GD4/kinh-te/ruong-kho.md) và [luật tỷ lệ đồ trong hòm](../design/GD4/kinh-te/ty-le-hom.md) ngày 26/12. Bảng tỷ lệ thử bảy cấp đã chạy mô phỏng. Vật liệu và công thức rương kho để điều chỉnh sau. Hỏi Tuán mỗi lượt một câu kèm vài phương án.

1. **Kiểm tỷ lệ đồ trong hòm khi chơi thử:** đo số hòm mở theo cấp và tỷ lệ hòm có thẻ trên các tuyến, rồi chạy lại phép thử thu nhập.
2. **Nguồn đồ cấp 7:** 12 món (giáp, mũ, bộ sửa, đạn) chưa có chỗ lấy. Tuán dặn cứ để đấy.
3. **Bàn chế và nâng cấp bàn:** [Đã chốt luật GĐ4.4](../design/GD4/kinh-te/ban-che.md). Đã duyệt vật liệu, số lượng thử cho hai lần nâng và luật nhiệm vụ cấp 3. Mốc cấp phòng và tên ba món của Bàn Chế Tạo để sau.
4. **Kinh nghiệm, cây kỹ năng, khu y tế, quán rượu:** mới có khung luật.

## 5. Khi nào code

Thứ tự Tuán chọn là thiết kế hết GĐ4 rồi mới code. Khi được giao code:

1. PR 179 (súng, khung menu `src/Client/UI/DevMenu.luau`) đã vào `main`.
2. Thay đồ mẫu bằng danh mục thật trong `src/Shared/Data`, số lấy từ `so-kinh-te.json`. Mã trong bảng (`M1`, `ĐT1`, `GT5`) là mã thiết kế; `id` trong game theo `Contracts/Ids`, cần bảng đối chiếu.
3. Làm theo `docs/demos/GD4-menu-dev.md`. Phiếu đang chờ Tuán ghi "Đã duyệt", mới duyệt phần bản vẽ.
4. Mua, bán, chế, tháo chỉ đổi đồ và tiền qua `TransactionService.run`.

## 6. Tự kiểm

```
node tools/economy/xuat.js
node tools/economy/xuat.js --kiem
```

Đạt khi có 0 món hở giá, chỉ 12 món cấp 7 chưa có nguồn, và các mốc tiền gần 4, 10, 4 đến 5 trận. Bản hiện tại ra 4,03, 9,97 và 4,77. Mốc gặp đồ sưu tầm bậc 7 tính được lần lượt khoảng 500 trận dễ, 50 trận khó và 20 hòm cấp 7 thường.
