# Khung phong cách: NPC căn cứ

Lấy từ bảng 11 NPC Tuán duyệt ngày 01/01/2027 (D-189, D-190): [npc-can-cu.png](npc-can-cu.png). Số trong khung này thắng số chung trong `AGENTS.md`.

| Mục | Số và cách làm |
|---|---|
| Thân | Thân khối R15 cỡ nhân vật Roblox, cao 5 stud tới đỉnh đầu, đầu tròn góc; tay, chân và thân là khối vuông vát cạnh |
| Nét | Viền tối `1E2133` bao ngoài, dày 0,022 stud; không viền cho chi tiết dưới 0,24 stud |
| Mặt | Hai mắt bầu, lông mày và miệng phẳng; không mũi; râu, kính hay khẩu trang là khối riêng |
| Nhận ra nghề | Mỗi người một dáng đầu (mũ, tóc, kính), một món cầm tay và một màu chính, đọc được từ 30 stud |
| Màu | Không lấy cam và bạc hà làm màu chính. Không chữ, không dấu thập đỏ |
| Tam giác | Thân tối đa 9.000, viền tối đa 7.000 (TẠM). Thực tế 6 đến 12 nghìn mỗi người, tính cả viền |
| Ảnh màu | Một ảnh 1024 mỗi người, nướng từ bản đủ chi tiết |
| Khớp | `Dau` quay ở cổ; `TayT`, `TayP` ở vai; `CangT`, `CangP` ở khuỷu và mang theo đồ cầm; `Than` gồm thân, chân và đồ đeo |
| Gốc và hướng | Gốc giữa hai bàn chân; trong Blender mặt trước nhìn về -Y, trong Roblox là -Z |

## Dựng lại

```
pip install bpy scipy pillow
python tools/models/npc/chay_npc.py --glb THU_MUC        # bản nhẹ, nướng màu, xuất .glb
python tools/models/npc/ghi_npc.py                       # bảng mảnh và khớp cho game
python tools/models/npc/quay.py n01 --ra THU_MUC         # ảnh từ đúng tệp .glb game nhận
lune run tools/models/npc/dong_tac dong.json 48 8        # góc khớp của động tác đứng
python tools/models/npc/quay.py n01 --ra THU_MUC --dong dong.json
```

Hình từng người ở `tools/models/npc/npc.py`, thân chung ở `nguoi.py`. Động tác đứng ở `src/Shared/Config/Npcs.luau`.

## Người ngoại cảnh (n12 đến n41, D-217)

Hình đã duyệt: [20 kiểu](npc-ngoai-canh.png), [10 kiểu dân cư](npc-dan-cu.png). Dùng chung khung ở trên, khác các số sau vì đông người.

| Mục | Số |
|---|---|
| Tam giác | Thân tối đa 4.800, viền tối đa 4.400 (TẠM) |
| Ảnh màu | 512 |
| Viền | Không viền cho chi tiết dưới 0,42 stud |
| Khớp thêm | Người biết đi có `ChanT`, `ChanP` quay ở hông |
| Bản đổi màu | Thêm chữ b sau mã, ví dụ `n32b`; dùng chung động tác với `n32` |
| Quân phục | Lính căn cứ mặc xanh lam, băng tay vàng, để không lẫn với lính địch |

Hình ở `tools/models/npc/npc_nen.py` và `npc_dan.py`. Động tác và dáng đi ở `src/Shared/Config/NpcCrowd.luau`. Xem bước đi: `lune run tools/models/npc/dong_tac di.json 12 di`, rồi `quay.py n40 --goc 55 --dong di.json --ra THU_MUC`. Chỗ đứng: `tools/ban-2d/xep_nguoi.py`.
