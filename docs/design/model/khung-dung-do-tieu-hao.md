# Khung cầm và dùng đồ tiêu hao

Tuán duyệt ngày 25/12/2026 (D-113): 13 model ống tiêm và 4 hoạt ảnh dùng chung cho 52 món đồ tiêu hao (D-112). Bản xem đã duyệt: https://claude.ai/artifact/YWGynb2rfapvqW7UChetZt. Ảnh neo của ống: `khung-ong-tiem-mau.png`.

**Chưa đưa vào Roblox** (Tuán chọn làm cùng lượt với đồ bậc 7). Số có chữ TẠM chưa đo trên điện thoại.

## Món hiện trên tay

| Nhóm | Hiện trên tay | Hoạt ảnh |
|---|---|---|
| 15 đồ cứu thương (CT) | một cuộn băng dùng chung | Cứu thương |
| 4 ống cứu thương nhanh (CN), 9 ống tăng sức (TS) | model riêng từng ống, `assets/source/ong-tiem/` | Tăng sức |
| 13 đồ ăn (DA) | model có sẵn; món chưa có thì mượn model gần giống nhất | Ăn |
| 11 nước uống (NU) | model có sẵn; món chưa có thì mượn model gần giống nhất | Uống |

Tuán chốt không làm model mới cho đồ cứu thương, đồ ăn và nước. Bảng "món nào mượn model nào" lập khi đưa vào game.

## Bốn hoạt ảnh

Hoạt ảnh tự dài theo thời gian dùng của món: đoạn lấy ra, đoạn dùng (lặp cho khít), đoạn ra. **Món có tác dụng ở cuối đoạn dùng;** đoạn ra chạy sau đó, không tính vào thời gian dùng.

| Loại | Diễn |
|---|---|
| Cứu thương | giơ cẳng tay phải ra trước, tay trái cầm cuộn băng quấn quanh, vòng băng dày dần, giật căng cho đứt rồi nắm tay |
| Tăng sức | rút ống từ hông, giơ cạnh đầu xoay một vòng, đập vào ngực, giữ cho nút thụt và thuốc hoặc vòng báo sáng lên, rút ra vẩy bỏ vỏ |
| Ăn | đưa lên cắn, giật, nhai; xong thì hất phần thừa ngược qua vai phải, mặt vẫn nhìn trước |
| Uống | vung lên, ngửa đầu, dốc từng ngụm; xong thì bóp bẹp vỏ rồi hất ngược qua vai như đồ ăn (bi đông vỏ cứng không bóp) |

- Dáng chính nằm bên phải và cao hơn vai để máy quay sau lưng nhìn thấy. Thêm dáng mới thì xem ở góc này trước.
- Khuỷu và cổ tay trễ hơn vai 0,018 và 0,034 giây để tay có lực quất.
- Vỏ vứt ra nảy một lần rồi nằm yên, chỉ là hình.
- Đề xuất cho lúc dựng trong game: chạy, lăn hoặc bắn thì cắt ngang được đoạn vứt; vỏ tự biến mất, không nhặt lại được.

## Ống tiêm

| Thứ | Giá trị |
|---|---|
| Chất | như `khung-do-bac-7.md`: màu phẳng, viền đậm, hình theo đúng icon đã duyệt |
| Dài | 1,05 stud (TẠM) |
| Tam giác | thân 882 đến 1.324, viền 692 đến 927; trần 1.400 và 950 (TẠM) |
| Ảnh màu | 512 x 512 |
| Mảnh | `Than`, `Nut` (thụt vào), `Than_Sang1` (vòng báo của TS, thuốc của CN), hai lớp viền |
| Dáng | CN1 đến CN3 chung một dáng, CN4 một dáng, TS1 đến TS9 chung một dáng |

Đầu ống luôn có nắp kín, không lộ kim (chính sách nội dung của Roblox). Không chữ trong ảnh, không chữ thập đỏ trên nền trắng.

## Dựng lại

Ống: `python tools/models/ong_tiem/chay.py --ra THU_MUC --glb THU_MUC`. Hoạt ảnh: `tools/anim/dung_do/` (`giai.py` giải tư thế ra góc khớp R15 vào `dang.json`, `xem/dien.js` là kịch bản, `ghep.py` ghép trang xem, `kiem/` chụp và đo bước nhảy của tay).

Cần kiểm khi vào Roblox: vị trí khớp R15 trong `giai.py` ghi theo trí nhớ, chưa đối chiếu với nhân vật thật trong Studio.
