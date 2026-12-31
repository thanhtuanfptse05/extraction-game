# 15.03 · CX-083 · Bản vẽ HUD chiến đấu trên điện thoại ngang

**Đã duyệt mẫu C, triển khai và thử trong Studio** · Codex · codex/tiep-quan-gd4-tich-hop · nền d67b55a0, game 98f47587. [Sổ](../tasks/GD4-tich-hop.md) · [HUD đang dùng](../design/GD4/ui15/quality102/Raid102.jpg) · [D-097](GD2.9-dieu-khien-cam-ung.md) · [Inspect](GD4-tich-hop-15.03-Inspect.md) · [Mẫu đề xuất](../design/GD4/ui15/hud83/index.html)

## Mục tiêu
Nhìn một lần phân biệt bắn với ngắm. So ba cách đặt nút ngắm khi ngón trái giữ cần, ngón phải chuyển từ ngắm sang bắn. Giữ nút chính đứng yên khi có tương tác. Bản vẽ minh họa trong trình duyệt, chờ Tuán chọn trước khi sửa UI Roblox.

## Sẽ làm
- So A (ngắm trên bắn) và B (ngắm chéo vào trong, đổi chỗ với lăn), thêm C theo yêu cầu ưu tiên tầm nhìn của Tuán. Ba khổ ngang 667 × 375, 844 × 390 và 932 × 430. Kiểm tra EN, VI, chữ dài, nền sáng và tối, vùng chạm của cả cụm.
- Giữ cách thao tác của TouchController, PingController và CX-073. Cỡ đề xuất TẠM, tính theo điểm ảnh trên bản vẽ. Giữ khung vát của mẫu C cho thanh súng, dùng nút tròn bán trong suốt cho thao tác như D-097.
- Hồ sơ chỉ gồm phiếu này, bản vẽ trong docs/design/GD4/ui15/hud83, sổ quyết định và tiến độ. Phạm vi sau duyệt sẽ ghi riêng.

## Không làm
Không đổi luật, thêm thao tác chiến đấu, đổi HUD PC, sửa game, publish hoặc chuyển sang 16.01. Không phục hồi đèn. Không tính kết quả thiết kế vào các ca máy thật của 15.03.

## Cách xem và tiêu chí
1. Mở bản vẽ trên nhánh tích hợp. Đổi A/B, chạm từng nút, xem lớp vùng chạm và so ba khổ ngang.
2. Đổi ngôn ngữ và tình huống. Kiểm ngắm, bắn, nạp, lăn, ngồi, chọn nhanh và tương tác có hình riêng. Không để hộp chạm giao nhau hay che tâm. Xem các trạng thái mẫu, gồm cả nhấn giữ.
3. Sau duyệt mới dựng và so ảnh Studio, kiểm thiết bị thật, lệnh kiểm dự án và CI. Tất cả các bước này **chưa đo**. Không có bằng chứng Play mới trong phiếu.

P1 đã kiểm nhánh và các đầu PR có bản ghép thử, không sửa nguồn khác. Bài học L-20261223-workflow-{474f,7d0c,0d39,d114,870b,fb9a,4fc1}, L-20261223-ui-{f82d,a344,effc,352c,63da,76fc}, L-20261231-ui-{4a53,7a4c,5e22}.

## Cổng thiết kế đã qua
Tuán duyệt mẫu C. Phần trên là phạm vi bản vẽ trước khi duyệt.


## C · Đề xuất cho hai ngón cái

[Toàn cảnh](../design/GD4/ui15/hud83/C.png) · [17 thao tác](../design/GD4/ui15/hud83/NUT.png) · [Vùng chạm](../design/GD4/ui15/hud83/C-guide.png) · [Cứu đồng đội](../design/GD4/ui15/hud83/C-rescue.png) · [Đang ngắm trong tối](../design/GD4/ui15/hud83/night.png)

Mẫu C ở đây chỉ tên phương án điều khiển. Giữ phong cách quầy đã duyệt tại CX-066. Mọi số dưới đây là TẠM. Khoảng cách tính bằng px từ cạnh phải và đáy vùng an toàn đến tâm nút. Hộp chạm vuông bao phần mặt tròn, kích thước mặt tính trước viền và bóng.

| Nút | Từ phải | Từ đáy | Cạnh hộp | Đường kính mặt |
|---|---:|---:|---:|---:|
| Bắn | 58 | 105 | 86 | 72 |
| Ngắm | 141 | 120 | 66 | 52 |
| Lăn | 136 | 53 | 56 | 46 |
| Nạp | 58 | 29 | 52 | 42 |
| Ngồi | 206 | 104 | 50 | 40 |
| Dùng nhanh | 206 | 41 | 54 | 44 |
| Tương tác | 58 | 188 | 56 | 46 |

- Giữ viên đạn viền vàng làm mốc ngón phải. Tâm kính nằm chéo vào trong, nút lăn ở dưới ngắm. Đặt mắt Xem kỹ ở trên, tránh chạm nhầm khi rê. Vùng tương tác chỉ dùng khi có mục tiêu. Khi mở bảng chọn, chặn thao tác nằm dưới. Giữ quy tắc gốc lúc hủy, đổi vũ khí và mở màn phủ.
- Vùng trống để bắt đầu vuốt khi đi bình thường có chiều cao 68, 83 và 123 px lần lượt ở 667, 844 và 932 px ngang. Đây là vùng gợi ý trên hình, không giới hạn thao tác vuốt ngoài nút. Vùng an toàn trên/dưới giả định 44/21 và hai cạnh lần lượt 12, 47, 59. Khi dựng dùng inset thật.
- Đối chiếu trên Chrome bằng Playwright, 3 bố cục × 3 khổ × 3 ngôn ngữ × 5 tình huống. 135 tổ hợp không có hộp chính giao nhau, cách ít nhất 4 px, không vượt biên giả định. Đã kiểm thêm vị trí nhãn tương tác, tâm ô chọn kèm lề 23 px và dải vuốt C khi bình thường. Đã thử bật ngắm, giữ mở hai bảng, kéo cần trên bản vẽ. Ảnh tĩnh ở trên là ảnh trình duyệt.
- Mô phỏng tập trung vào vị trí và tín hiệu. Cảnh, la bàn, số đạn, vật phẩm, tiến độ cứu là minh họa. Chưa kiểm độ với tay, điều khiển đồng thời, thao tác vuốt thật, chữ động, khung Roblox, chat, thông báo chồng, đồng đội, trạng thái bất lợi hay các lớp HUD khác. Khi dựng dùng Builder Sans, khóa dịch và ảnh gốc. Không thay icon vật phẩm theo nét minh họa.



## Triển khai CX-083

Tuán giao “oke duyệt mẫu C, triển khai vào game rồi test thử trên mấy kích thước màn hình điện thoại cho tôi xem.”

Đã duyệt. Codex giữ việc. Dựng bộ nút, ký hiệu, trạng thái, vị trí và thanh vũ khí trên điện thoại. Giữ hành động và luật đã có. Sửa trong src/Client/UI, src/Client/Controllers, src/Shared/Config/Touch, src/Shared/Util/TouchLayout, tests, công cụ vẽ icon và hồ sơ 15.03. Kiểm ba khổ điện thoại ngang có trong Studio, một lượt PC, hai build, Lune, lint. Ảnh bằng chứng kèm kích thước đo được. Giữ 15.03 mở đến khi thử máy thật. P1 đã kiểm lại nhánh, đầu PR, công cụ, bản vẽ và quyền. Bài học thử L-20261223-test-{749b,e358,3b5a}, L-20261231-test-{744e,d3ff,a69f}.
