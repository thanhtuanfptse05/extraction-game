# 15.03 · CX-074 · Icon 2D cho súng, phụ kiện và vật phẩm thiếu ảnh

**Đã duyệt phạm vi · Chờ duyệt mẫu** · Codex · codex/tiep-quan-gd4-tich-hop · nền f09adeea · [Sổ](../tasks/GD4-tich-hop.md) · [Khung B đã duyệt](../design/model/khung-icon.md)

## Đối chiếu trước khi làm

Đếm bằng Lune trên 540 định nghĩa Items.list. Kiểm đường ảnh tĩnh của BagScreen theo Icons.itemImage, Catalog và Icons.image. Số thiếu ảnh tĩnh không đồng nghĩa mọi ô trắng.

| Nhóm | Phát hiện | Sẽ làm |
|---|---|---|
| 20 súng | BagGunIconData có 19 ô 192 px, thiếu M134. Bảng chỉ dùng trong Studio. Ở đường dự phòng 20 súng chia 6 hình mẫu. AK-47, M4A1, AUG và SCAR-L cùng dùng wpn_rifle_sample. | 20 ảnh từ từng model đang dùng, đúng bộ mặc định GunLoadout, khóa theo ID súng. Giữ xem trước 3D riêng cho bàn chỉnh súng. |
| 86 phụ kiện | Có thể hiện qua GunPreview trong túi, thiếu đường ảnh tĩnh. | Từng ID có ảnh đúng món tháo rời. Đối chiếu các biến thể lưới chung, không chụp cả súng thay phụ kiện. |
| 2 mã cũ | gear_flashlight và gear_headlamp vẫn được Items nạp từ Lights. [D-117 và D-118](../design/thiet-ke-hop-nhat.md#L292) bỏ đèn pin, đèn gắn súng, mũ đèn và nhìn đêm. | Loại khỏi phạm vi icon. Chưa thay dữ liệu game. |
| 5 món cần đối chiếu | item_meat, item_bone, item_teeth, item_room_bed_basic, item_room_rack_basic. Giường và giá có hình vẽ UI riêng. | Bổ sung ảnh đúng món hoặc nối lại ảnh đã có. |
| Các ID còn lại | Có đường ảnh nhưng có thể dùng tạm, ví dụ thiết bị tín hiệu dùng USB, cuốc và xẻng có thể nhận hình dao theo model. | Rà trùng sai, ảnh tạm, nguồn ảnh không tải được và ưu tiên ảnh riêng theo ID. Giữ ảnh chuẩn đã duyệt. |

## Mẫu đối chiếu

Ảnh dự phòng hiện tại của nhóm súng trường

![Ảnh súng trường cũ](../../assets/export/icons/wpn_rifle_sample.png)

Phong cách B đã duyệt

![Ảnh neo kiểu B](../design/model/khung-icon-mau.png)

[Mở trang thử độc lập](../design/GD4/ui15/icon79/index.html)

![Mẫu](../design/GD4/ui15/icon79/preview.png)

3 súng và 3 phụ kiện từ GLB của game, kể cả [AK-47](../../assets/export/sung/ak_47.glb). Xương là mẫu minh họa Q2 theo [danh mục](../design/GD4/danh-muc/do-suu-tam.md), không xuất model vào game. Thêm 2 góc ngang. Tất cả 9 PNG RGBA 512 còn ít nhất 23 px lề. Chrome mô phỏng 912 ×1, 360 ×3, 844 ×2, mỗi khổ thử 40/48/62/96/128/192 px và hai nền. Kiểm ảnh tải đủ, khung, nhãn và mở ảnh lớn. Trang báo khi ô cần hơn 512 pixel vật lý. Chưa đo trong Roblox hoặc máy thật.

Tái tạo từ gốc repo với thư mục build, Blender 5.3, Python có numpy, scipy, Pillow.

```
lune run tools/icons/sample79
blender -b --factory-startup --python-exit-code 1 -P tools/icons/render79.py --
python tools/icons/proof79.py
```

StyLua và Selene đạt. Lune 912/912. Kho chưa có tools/validate. Chờ duyệt mẫu trước khi nhân rộng, tích hợp rồi rà độ nét toàn bộ thư viện.

## Tiêu chí và bằng chứng

- PNG gốc 512 × 512 trong suốt, viền #26293D, bóng chia mảng, giữ màu và chi tiết nhận dạng. Không gắn chữ, nền hay cấp hiếm vào ảnh.
- Đọc được ở 62 px trên nền sáng và tối, ô súng ngang không kéo méo, không cắt nòng, báng hay viền. Kiểm trên PC và HUD cảm ứng.
- Xuất bảng đối chiếu 540 ID, ảnh nguồn và ảnh thực tế. Kiểm túi, shop, kho, loot, HUD và các màn dùng chung. Đo riêng Studio và đường ngoài Studio, không báo đạt quyền tải khi chưa kiểm.
- Chạy kiểm dữ liệu, Lune, StyLua, Selene, build Base và Raid. Không thay model, chỉ số, luật chơi, bản đồ hay publish. Không tự tải ảnh lên Roblox khi chưa được phép.

## Phạm vi tệp dự kiến

tools/icons/, tools/economy/xuat-icon-studio.py, assets/export/icons/, src/Shared/Models/Icons.luau, src/Shared/Models/UploadedIcons.luau, src/Client/UI/, các chỗ gọi ảnh trong src/Client/Controllers/, tests/, phiếu, bản vẽ, bằng chứng và sổ tiến độ. Tuán duyệt mẫu và nghiệm thu.
