# File Blender nguồn của bộ faceted-clay-daylight

Mở ra là sửa được ngay. Mỗi nhóm một file, lưu bằng Blender 5.3. **Ứng viên, chủ dự án chưa duyệt làm khuôn.**

| File | Nhóm trong `style.toml` | Số model |
|---|---|---|
| `terrain_ground.blend` | Terrain / Ground | 125 (7 món lẻ, 118 mảnh mặt đất và suối ở collection `ground_tiles`) |
| `modular_kit.blend` | Modular Kit / Architecture | 39 |
| `props_set_dressing.blend` | Props (Set Dressing) | 37 |
| `cover_obstacles.blend` | Cover / Obstacles | 22 |
| `foliage_nature.blend` | Foliage & Nature | 17 |
| `hero_landmarks.blend` | Hero Assets / Landmarks | 8 |

## Trong file có gì

- Mỗi model một object, tên trùng tên trong place thử. Một đơn vị là một stud, trục Z hướng lên, gốc trùng gốc đang dùng trong place.
- Mỗi bộ phận là một mảnh rời: vào Edit Mode, rê chuột lên rồi bấm `L` để chọn cả bộ phận.
- Màu nằm ở thuộc tính màu `Col` theo góc mặt, không có ảnh và không có UV. Bảng màu sơn `palettes.main` có sẵn trong file, tên `faceted-clay-daylight`, dùng ở Vertex Paint.
- Cả file dùng một vật liệu `matte_clay`. Khung nhìn mặc định đã bật hiện màu.
- Thuộc tính của object: `group` là nhóm của bộ này, `cast_shadow` là có đổ bóng trong map hay không.

## Khi sửa hoặc làm món mới

1. Chép món gần nhất rồi sửa, giữ mặt phẳng (Shade Flat) và không vát cạnh.
2. Sơn bằng bảng màu trong file. Phần sát đất tối dần về `muc_tim`; phần tối này đã nằm sẵn trong màu, nên kéo dài hay ghép thêm bộ phận thì tô lại chỗ đó.
3. Tách món ra file riêng rồi chạy `tools/model/style_check.py` của kho với `style.toml` và đúng nhóm.
4. Xuất FBX kèm màu đỉnh, tải lên Roblox, đặt vật liệu theo `[surface.roblox]`.

Sửa file ở đây **không** tự đổi model trong place: phải xuất và tải lại.

## Lỗi đã biết và phần chưa kiểm

- `waterfall` có một mặt suy biến (428 tam giác trong file, 427 trong place).
- Vài món có đáy không ở độ cao 0 vì được gắn lên vật khác hoặc cắm xuống đất: mái, mái hiên, cầu, ống, dây, biển, tranh, thông, đống gạch.
- Model trong place thử được tải bằng script riêng. Chưa thử nhập các file này bằng 3D Importer của Studio.
