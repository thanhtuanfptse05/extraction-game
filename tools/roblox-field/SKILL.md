---
name: roblox-field
description: Lấy, phối và kiểm trang bị Roblox R15 Field C1–C7 theo bộ hai vạch, gồm mũ, giáp Master, túi ngực chiến thuật T01–T06 (chest rig), bộ sửa, balo và bản đeo. Dựng và kiểm bộ đạn (ammo) đi cùng súng Field. Dùng khi làm việc với thư viện Model Game hoặc dựng balo trong Blender. Dựng và kiểm hòm, vật chứa đồ và túi loot L01–L15 (loot containers), đồ giá trị V01–V15 (valuables) và vật liệu chế tạo M01–M18 (crafting materials).
---

# Roblox Field

## Hòm và vật chứa đồ L01–L15

Đọc [bảng nhận diện và cách dựng 15 mẫu](modules/containers/GUIDE.md). Dùng Python thường chạy `python -X utf8 scripts/generate.py containers --list`. Chọn `containers --model L01 --out work/crate` hoặc thay L01 bằng `all`. Thêm `--style print` cho nhãn L05 theo ảnh, giữ mặc định ký hiệu trong repo. Giữ cùng cờ và thêm `--verify-only` để kiểm BLEND và nhập lại FBX độc lập. Lưu trong `Model Game/Loot Containers`. Phân biệt thùng L05 với bộ đạn trong túi đồ của lệnh `ammo`.

## Vật liệu chế tạo và đồ giá trị

Đọc [bảng nhận diện, góc nhìn và cách kiểm 33 vật phẩm](references/loot.md). Chạy `python -X utf8 scripts/generate.py loot --list`. Dùng `loot --model V13,M10 --out work/loot` để dựng riêng bình cổ và bánh răng hoặc chọn `valuables`, `crafting`, `all`. Giữ nguyên thư mục gốc khi kiểm bằng `--verify-only`. Thêm `--style print` cho bản có chữ theo ảnh ở thư viện trên máy.

## Đạn đi cùng súng

Đọc [bảng 13 loại đạn và 27 mẫu súng](references/ammo.md) để nhận diện từng ô, dựng hộp cùng các viên rời, kiểm FBX và tra súng. Dùng Python thường chạy `python -X utf8 scripts/generate.py ammo --list`. Chọn `ammo --model AK47 --out work/check-AK` hoặc thay AK47 bằng số 01–13 hay all. Bản mặc định dùng ký hiệu. Thêm `--style print` cho bản có chữ theo ảnh ở thư viện trên máy. Kiểm cùng tham số và `--verify-only`.

Lưu một bộ trong `Model Game/Ammo/<ID>` và liên kết từ `Gun/<tên súng>`. Giữ nguyên các tệp súng. Dùng [bộ tạo mục lục](scripts/ammo_index.py) để tạo hoặc kiểm bảng tra hai chiều.

## Túi ngực chiến thuật T01–T06

Đọc [hướng dẫn túi ngực](modules/chest-rig/GUIDE.md) và [cách dựng vải](FABRIC.md). Dùng `python scripts/generate.py chest-rig --list` để tra mẫu, `chest-rig --tier 3 --out ./work/rig` để lấy T03, `chest-rig --verify-only` để kiểm sáu mẫu. Lưu riêng ở `Model Game/chest rig`, giữ nguyên giáp và mục lục C1–C7. T01–T02 gồm dây đeo và ngăn trước. T03–T06 có thêm túi dưới theo hông. Dùng mảng vải trơn và hai vạch ở lưng.

## Bộ trang bị mặc định C1–C7

Dùng [giáp Master](modules/armor/MASTER.md). Giữ mỗi cấp đúng một giáp theo thứ tự A02 Defender, A05 Infantry, A07 Assault, A10 Guardian, A13 Breacher, A18 Phantom, A21 Apex. Giữ mặt trước không có túi ngực. Đặt dấu hai vạch ở lưng. Lấy mẫu theo cấp bằng `armor --tier C6` hoặc theo mã bằng `armor --model A18`. Thêm `--out` để chọn thư mục đích.

Đọc [quy chuẩn hai vạch và lệnh theo bộ](references/gear-sets.md) khi làm mũ, giáp, balo hoặc bộ sửa. Dùng **Stylized Low Poly + Flat Shading + Volumetric Forms**. Mảng màu trơn, viền tối và dấu hai vạch xiên là bản đã duyệt. Bỏ toàn bộ rằn ri trên trang bị mới, trừ khi người dùng yêu cầu kiểu khác. Giữ riêng biểu tượng sửa giáp xanh và sửa mũ cam.

- Gọi `python scripts/generate.py sets --tier C2 --out ./work/set-C2` để lấy một bộ, thay C2 bằng `all` cho cả bảy bộ. Dùng `sets --list` để tra mã giáp và balo theo bộ và `sets --verify-only` để đối chiếu toàn bộ 80 model với bản duyệt. Mục lục thư viện ở `Theo-bo/index.html`.
- Lệnh chung lấy các preset đã duyệt từ thư viện bằng cách sao chép và kiểm tệp. Dựng biến thể từ BLEND đã duyệt trong thư mục làm việc. Dùng [field_style.py](scripts/field_style.py) cho bảng màu và dấu hai vạch trên chi tiết mới. Các hướng dẫn lịch sử trong modules vẫn dùng để tham khảo hình khối, cấu tạo và kiểm R15.
- Chỉ dùng `--legacy` khi cần tái tạo bản cũ. Dùng `--legacy --help` để xem các cờ của bộ dựng lịch sử có sẵn. Giữ đường dẫn gốc của model khi sắp xếp theo bộ.

## Bản trong kho

- Xem [bảy bộ](../../assets/models/Model%20Game/Theo-bo/README.md) và [lệnh chung](scripts/generate.py). Tải tệp bằng Git LFS trước khi xuất bộ. Kiểm thư viện bằng `sets --verify-only` rồi kiểm lại bản sao bằng `sets --tier all --out <thư-mục> --verify-only`.
- Bản này có đủ preset đã duyệt của cả bốn nhóm và [bộ dựng balo lịch sử](modules/backpack/GUIDE.md). Các bộ dựng lịch sử khác nằm trên máy cài đầy đủ. Xem [cấu tạo túi](FABRIC.md), [Vol.02](modules/backpack/VOL02.md) và [mốc R15](modules/backpack/R15-Vol02.json) khi chỉnh khối.
- Đọc quy định của dự án cho yêu cầu dựng model mới. Kiểm độ phồng từ mặt cắt ngang và dọc. Tách bản chỉnh khỏi bản gốc. Khi được yêu cầu đồng bộ lên GitHub, kiểm đúng nhánh, LFS và phạm vi tệp. Không tự gộp nhánh.
