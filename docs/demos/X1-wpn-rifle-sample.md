# Phiếu demo X1 – Hình khối súng trường mẫu

- **Mã task** X1
- **Người làm** Codex
- **Nhánh** `codex/x1-wpn-rifle-sample`
- **Brief** [X1](../tasks/X1-wpn-rifle-sample.md)
- **Bản thiết kế đã duyệt** [Ảnh mẫu, ô 1 và 3](../design/model/wpn_rifle_sample-phan-tich.png) · [Khung súng, phần A](../design/model/khung-sung.md)
- **Trạng thái** Đã duyệt theo bản phân tích
- **Vòng sửa 1, 18/12/2026** Bảng X1 đo lại thay ô 4. Xem [đường bao mới màu xanh](../design/model/wpn_rifle_sample-do-lai.png) và [ảnh so sánh](../design/model/wpn_rifle_sample-so-sanh-vong-1.png).

## Mục tiêu
Dựng `wpn_rifle_sample` bằng Blender Python để Tuán duyệt dáng và tỉ lệ trước khi Claude tô texture.

## Sẽ làm
- Dựng lại 15 bộ phận theo bảng X1 vòng sửa 1. Súng dài 3,00 stud, cao 1,26 stud, dày 0,36 stud tính cả tay kéo, đặt ở tay phải hình nhân cao 5 stud.
- Giữ đường bao báng 8 đỉnh, nắp hai bậc, ốp tay có bậc, vòng cò gấp và đầu ruồi thấp. Băng đạn theo hai đường cong bậc hai, có đế riêng gộp vào `Magazine`.
- Vát hai vành bên của các đa giác. Cho phần nối khuất lấn 0,01–0,02 stud, hợp nhất khối và bỏ các mặt trong.
- Xuất hai mesh kín `Body` và `Magazine`, tổng tối đa 2.500 tam giác. Vát một nấc, trụ 10 cạnh, ba vật liệu xám tạm `kim_loai`, `go`, `khe`.
- Thay số của sáu Empty theo bảng Claude cung cấp. Gốc súng ở Grip (0,60 / −0,40), gốc băng đạn ở Mag (1,22 / −0,17) theo L / H. Xuất lại FBX và meta từ mesh.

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
2. Mở `assets/renders/wpn_rifle_sample/side.png` để xem báng, tay cầm và băng đạn. Mở `top.png` và `front.png` để kiểm phần nhô bên phải và lòng nòng.
3. So `ref_angle.png` với ô 1 và đường bao xanh trong `docs/design/model/wpn_rifle_sample-do-lai.png`. Ảnh trực giao lệch 14° về đầu nòng và nhìn xuống 10°. Xem `scale.png` để đối chiếu chiều dài súng với hình nhân.
4. Trong Blender, chọn **File → Import → FBX**, mở `assets/export/wpn_rifle_sample.fbx`. Trong Outliner, chọn `Magazine` rồi nhấn **G**, **Z** để kéo riêng băng đạn và **Esc** để trả về vị trí cũ.

## Bằng chứng đính trong PR
Đặt ảnh ngang đầu tiên, kèm ảnh trên, chính diện, góc chéo cạnh ô 1 và ảnh tỉ lệ. Đính kèm kết quả Blender, Lune, StyLua và Selene.

## Tiêu chí đạt
- [ ] Có hai khe lõm mỗi bên ốp tay, lỗ tam giác xuyên đầu ruồi, lòng nòng lõm và khe nhả vỏ phẳng bên phải.
- [ ] Súng dài bằng 60% chiều cao hình nhân. Băng đạn cong về trước, tách rời được.
- [ ] Bao dài 3,00 stud, cao 1,26 ± 0,01 stud, thân dày 0,30 stud và toàn khẩu dày 0,36 stud.
- [ ] Hai mesh có tổng không quá 2.500 tam giác, mỗi mesh có 0 cạnh hở, 0 cạnh có trên hai mặt, 0 mặt trùng và 0 tam giác tự cắt.
- [ ] Đủ `Att_Grip`, `Att_Support`, `Att_Muzzle`, `Att_Mag`, `Att_Eject`, `Att_Back` đúng tọa độ và hướng.
- [ ] CI xanh.

## Kiểm tra điểm gắn
| Empty | L | H | Lệch ngang | Hướng |
| --- | ---: | ---: | --- | --- |
| `Att_Grip` | 0,60 | −0,40 | 0 | Nòng |
| `Att_Support` | 1,75 | −0,15 | 0 | Nòng |
| `Att_Muzzle` | 3,00 | 0 | 0 | Nòng |
| `Att_Mag` | 1,22 | −0,17 | 0 | Nòng |
| `Att_Eject` | 0,85 | 0,06 | 0,15 phải | Phải |
| `Att_Back` | 1,00 | 0 | 0,15 trái | Trái |
