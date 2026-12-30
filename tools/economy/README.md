# Bộ số kinh tế

Bàn giao và việc còn lại: `docs/tasks/GD4-kinh-te.md`.

Nguồn của giá trị, hàng NPC bán, công thức chế và đồ tháo ra của mọi món. Trang xem và chỉnh: https://claude.ai/artifact/JK1X9DUUdjCrsW61mZiyR6 (bản trong repo: mở `trang/index.html`).

| Tệp | Việc |
|---|---|
| `may.js` | Số chung (`GOC`) và công thức tính giá, phép thử hở giá, phép thử tiền lời mỗi trận |
| `mon.json` | Từng món: bậc, hệ số, nguồn, NPC bán ở mức quan hệ nào, chế từ gì, tháo ra gì |
| `trang/` | Trang web xem mạng lưới và chỉnh số; `trang/mon.js` là tệp sinh. Trong repo, số chỉnh chỉ lưu ở trình duyệt đang mở. Khi cập nhật trang trên claude.ai, `index.html` ở đó gọi `may.js` thay vì `../may.js` |
| `xuat.js` | Ghi `docs/design/GD4/kinh-te/so-kinh-te.json`, `bang-gia.md` và `trang/mon.js`. Thêm `--kiem` thì chỉ so, lệch hoặc có món hở giá thì báo |

```
node tools/economy/xuat.js
node tools/economy/xuat.js --kiem
```

Muốn đổi giá cả nhóm thì sửa `GOC`. Muốn đổi riêng một món thì thêm vào `GOC.rieng`, hoặc sửa trên trang rồi chép số về.

## Điều cần biết trước khi dùng

- Mọi số là TẠM, chưa thử trong Roblox. Mốc và luật: D-136, D-137, D-138 trong Nhật ký quyết định.
- [Bảng thử bảy cấp hòm](../../docs/design/GD4/kinh-te/ty-le-hom.md) dùng `hom`, `lan`, `phanST`, `phanVL`, `phanTien` và `phanTheoThe`. Phép tính thu nhập và xác suất dùng hòm thường, với ba hòm cấp 1 và một hòm cấp 2 ở map dễ, một hòm cấp 4 và một hòm cấp 5 ở map khó.
- Đồ cấp 7 (giáp, mũ, bộ sửa, đạn) chưa có nguồn, để quyết sau.
- Hai loại rương kho và mốc chi phí đã chốt trong [bản yêu cầu](../../docs/design/GD4/kinh-te/ruong-kho.md). Công thức và giá cụ thể sẽ bổ sung khi chọn vật liệu.
- "Hở giá" là mua, chế hoặc tháo rồi bán lại có lãi. Bộ số còn món hở giá thì không đưa vào game chính.
