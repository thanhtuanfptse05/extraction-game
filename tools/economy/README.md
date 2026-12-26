# Bộ số kinh tế

Nguồn của giá trị, hàng NPC bán, công thức chế và đồ tháo ra của mọi món. Trang xem và chỉnh: https://claude.ai/artifact/JK1X9DUUdjCrsW61mZiyR6 (dùng đúng hai tệp `may.js` và `mon.json` này).

| Tệp | Việc |
|---|---|
| `may.js` | Số chung (`GOC`) và công thức tính giá, phép thử hở giá, phép thử tiền lời mỗi trận |
| `mon.json` | Từng món: bậc, hệ số, nguồn, NPC bán ở mức quan hệ nào, chế từ gì, tháo ra gì |
| `xuat.js` | Ghi `docs/design/GD4/kinh-te/so-kinh-te.json` và `bang-gia.md`. Thêm `--kiem` thì chỉ so, lệch hoặc có món hở giá thì báo |

```
node tools/economy/xuat.js
node tools/economy/xuat.js --kiem
```

Muốn đổi giá cả nhóm thì sửa `GOC`. Muốn đổi riêng một món thì thêm vào `GOC.rieng`, hoặc sửa trên trang rồi chép số về.

## Điều cần biết trước khi dùng

- Mọi số là TẠM, chưa thử trong Roblox. Mốc và luật: D-136, D-137, D-138 trong Nhật ký quyết định.
- **Tỷ lệ đồ trong hòm (`hom`, `lan`, `phanST`, `phanVL`, `phanTien`) là bản demo**, chưa thiết kế. Phép thử tiền lời mỗi trận dựa trên nó, và trên giả định một người mở 4 hòm ở map dễ, 2 hòm ở map khó.
- Đồ cấp 7 (giáp, mũ, bộ sửa, đạn) chưa có nguồn, để quyết sau.
- Các loại rương kho chưa có danh mục nên chưa có giá.
- "Hở giá" là mua, chế hoặc tháo rồi bán lại có lãi. Bộ số còn món hở giá thì không đưa vào game chính.
