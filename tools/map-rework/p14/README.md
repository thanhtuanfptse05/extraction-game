# Dựng điểm mẫu P14 (Xưởng máy) theo bố cục mới

Thuộc việc tân trang map Hồ Marlow theo bộ phong cách `faceted-clay-daylight@0.2.0`. Bố cục P14 đã được chủ dự án duyệt ngày 25/12/2026 để dựng thử trong place Marlow Lake (chưa publish).

- `p14-bo-cuc-moi.json`: bố cục đã duyệt. 190 món của bộ kit (tên, x, z, rot, y, khu) và 66 chỗ đặt (hòm, lính) làm sức chứa; lớp game đặt lại sau khi cả map sửa xong.
- `p14_emit.py`: sinh `p14_build.luau` từ bố cục và `p14_body.luau.in`. Chạy: `python3 p14_emit.py p14-bo-cuc-moi.json p14_build.luau`.
- `p14_build.luau`: script chạy trong Studio ở chế độ Edit (thanh lệnh hoặc MCP). Không sửa tay; sửa bố cục hay phần thân rồi sinh lại.

## Cách dùng trong Studio

Script chỉ chạy ở place Marlow Lake (kiểm PlaceId) và cần `ServerStorage.KitMap` cùng `Workspace.Map08`.

1. `MODE = "survey"`: chỉ đọc. In món còn thiếu trong KitMap, độ cao nền, các hình cũ của P14, số khối va chạm cũ theo thuộc tính `Asset`.
2. Điền `KEEP_ASSET` (khối va chạm cũ được giữ: đường, đất, nước, đá biên) và `TREE_ASSET` (khối va chạm của cây) theo kết quả bước 1.
3. `MODE = "build"`: cất P14 cũ và ô cây cũ `OLD_GROVES` vào `ServerStorage.P14_Cu` (không xóa), đặt món mới vào `Workspace.Map08.Rework_P14`, trồng lại cây kiểu mới ở ngoài các sân.
4. `MODE = "undo"`: xóa `Rework_P14` và trả các món cũ về chỗ cũ.

## Quy ước tọa độ

x sang đông, z xuống nam, `rot` tính bằng độ, ngược chiều kim đồng hồ khi nhìn từ trên xuống, `y` là độ cao gốc món so với nền. Trong Roblox: `CFrame.new(x, nền + y, z) * CFrame.Angles(0, math.rad(rot), 0)` đặt vào pivot của món (pivot là gốc món trong tệp Blender, mặt trước của món là +Z).
