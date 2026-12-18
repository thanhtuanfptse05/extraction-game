# Phiếu demo X1 – Hình khối súng trường mẫu

- **Mã task** X1
- **Người làm** Codex
- **Nhánh** `codex/x1-wpn-rifle-sample`
- **Brief** [X1](../tasks/X1-wpn-rifle-sample.md)
- **Bản thiết kế đã duyệt** [Ảnh mẫu và sơ đồ khối, ô 1 và 4](../design/model/wpn_rifle_sample-phan-tich.png) · [Khung súng, phần A](../design/model/khung-sung.md)
- **Trạng thái** Đã duyệt theo bản phân tích
- **Tiến độ** Tạm dừng trước khi dựng, chờ số đo mới của hộp thân và tay kéo theo quyết định của Tuán ngày 18/12/2026.

## Mục tiêu
Dựng `wpn_rifle_sample` bằng Blender Python để Tuán duyệt dáng và tỉ lệ trước khi Claude tô texture.

## Sẽ làm
- Dựng 15 bộ phận theo bảng X1. Súng dài 3,00 stud, dày tối đa 0,30 stud tính cả phần nhô, đặt ở tay phải hình nhân cao 5 stud.
- Hợp nhất các phần giao nhau trong `Body`, bỏ mặt bên trong. Giữ cần gạt dài 0,28, cao 0,035, nhô 0,03 stud và nghiêng 8° theo bảng.
- Xuất hai mesh kín `Body` và `Magazine`, tổng tối đa 2.500 tam giác. Vát một nấc, trụ 10 cạnh, ba vật liệu xám tạm `kim_loai`, `go`, `khe`.
- Đặt sáu Empty theo bảng. Gốc súng trùng `Att_Grip`, gốc băng đạn trùng `Att_Mag`. Ghi số đo thật theo trục Roblox.

## Không làm trong task này
Không trải UV, tô texture, thêm chữ, đinh tán, chốt, gân băng, khe bên loa nòng, hoạt ảnh hay thay súng trong game.

## File sẽ sửa
- `assets/source/wpn_rifle_sample.py`
- `assets/source/lib/blender_lib.py`
- `assets/export/wpn_rifle_sample.fbx`
- `assets/export/wpn_rifle_sample.meta.json`
- `assets/renders/wpn_rifle_sample/` gồm `side.png`, `top.png`, `front.png`, `ref_angle.png`, `scale.png`
- `docs/demos/X1-wpn-rifle-sample.md`
- `docs/DEVLOG.md` (thêm một dòng)

## Cách xem (Tuán tự làm)
1. Chạy `git checkout codex/x1-wpn-rifle-sample` để vào nhánh X1.
2. Mở `assets/renders/wpn_rifle_sample/side.png` và so dáng với ô 4. Mở `top.png` và `front.png` để kiểm phần nhô bên phải và lòng nòng.
3. So `ref_angle.png` với ô 1, xem `scale.png` để đối chiếu chiều dài súng với hình nhân.
4. Trong Blender, chọn **File → Import → FBX**, mở `assets/export/wpn_rifle_sample.fbx`. Trong Outliner, chọn `Magazine` rồi nhấn **G**, **Z** để kéo riêng băng đạn và **Esc** để trả về vị trí cũ.

## Bằng chứng đính trong PR
Đặt ảnh ngang đầu tiên, kèm ảnh trên, chính diện, góc chéo cạnh ô 1 và ảnh tỉ lệ. Đính kèm kết quả Blender, Lune, StyLua và Selene.

## Tiêu chí đạt
- [ ] Có hai khe lõm mỗi bên ốp tay, lỗ tam giác xuyên đầu ruồi, lòng nòng lõm và khe nhả vỏ phẳng bên phải.
- [ ] Súng dài bằng 60% chiều cao hình nhân. Băng đạn cong về trước, tách rời được.
- [ ] Tính cả tay kéo và cần gạt, bề dày đo từ mesh không vượt quá 0,30 stud.
- [ ] Hai mesh có tổng không quá 2.500 tam giác, mỗi mesh có 0 cạnh hở và 0 cạnh có trên hai mặt.
- [ ] Đủ `Att_Grip`, `Att_Support`, `Att_Muzzle`, `Att_Mag`, `Att_Eject`, `Att_Back` đúng tọa độ và hướng.
- [ ] CI xanh.

## Số đo chờ điều chỉnh
Ốp tay đã chiếm từ −0,15 đến +0,15 stud theo chiều ngang. Theo bảng hiện tại, bề dày qua tay kéo là 0,36 stud và qua cần gạt là 0,33 stud. Để giữ độ nhô 0,03 stud của cần gạt, hộp thân đối xứng có thể dày tối đa 0,24 stud. Khi đó tay kéo được nhô tối đa 0,03 stud.
