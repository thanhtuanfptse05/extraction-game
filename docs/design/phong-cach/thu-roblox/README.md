# Cảnh thử phong cách trong Roblox

Bản thử theo yêu cầu ngày 24/12/2026: dáng và cách tô của loại 3 (hoạt hình), bảng màu của loại 18, có viền. Chỉ để xem thử, chưa phải phong cách đã chốt và không thuộc bản game.

- `export.py`: dựng model bằng Blender (`pip install bpy`), nướng màu 3 nấc vào một bảng màu, sinh vỏ viền, xuất FBX vào `tai-len/`.
- `layout.py`: vị trí từng món, ghi ra `canh.luau`.
- `dung-canh.mau.luau` + `ghep.py`: khuôn dựng cảnh; `ghep.py` điền ID asset sau khi tải lên và ghi `dung-canh.luau`.
- Place: experience riêng tư "Test 1". Script tự dừng nếu chạy nhầm vào hai place có sẵn.
