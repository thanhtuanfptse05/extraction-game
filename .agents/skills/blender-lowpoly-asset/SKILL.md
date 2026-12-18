---
name: blender-lowpoly-asset
description: Dùng khi dựng, xuất hoặc render một model 3D cho game bằng script Blender (assets/source/*.py).
---

# Dựng model low-poly bằng script Blender

## Nguyên tắc

- **Khung của nhóm thắng tệp này.** Model thuộc nhóm đã có `docs/design/model/khung-<nhóm>.md` thì số cạnh trụ, độ vát, ngưỡng chi tiết, cách tô màu, vị trí gốc lấy theo khung và brief; các mục bên dưới chỉ áp cho nhóm chưa có khung.

- Model sinh hoàn toàn từ script `assets/source/<id>.py`; chạy `blender -b -P assets/source/<id>.py` (không giao diện). Không chỉnh tay trong Blender rồi lưu.
- Hàm dùng chung đặt trong `assets/source/lib/blender_lib.py` và import bằng cách thêm thư mục `lib` vào `sys.path` ở đầu script.
- Script bắt đầu bằng dọn scene (xóa mọi object, mesh, material thừa) để chạy lại luôn ra cùng kết quả.

## Đối chiếu ảnh mẫu (model làm theo ảnh)

Làm theo mục "đích là ảnh mẫu" của `AGENTS.md`. Cách làm:

- Dựng từng bộ phận thành một object riêng từ **tiết diện của chính nó** (biên dạng nhìn ngang rồi đùn theo bề dày, hoặc biên dạng nhìn dọc cho phần trụ), vát riêng từng bộ phận. Ghép (join) theo số mesh của brief ở bước xuất, không dùng boolean để gộp.
- Thêm hàm render đối chiếu vào `blender_lib.py`: máy ảnh trực giao theo góc xoay ngang và góc ngẩng của brief, tự lấy khung vừa model, một vật liệu xám đè lên mọi vật liệu, `film_transparent = True`, lưu PNG RGBA thành `assets/renders/<id>/ref_match.png`.
- Đo: `blender -b -P tools/likeness.py -- <ảnh mẫu> assets/renders/<id>/ref_match.png --moc <mốc> --out assets/renders/<id>/ref_diff.png`. Công cụ tự căn vị trí và tỉ lệ, in `DO_TRUNG=...`, thoát mã 1 khi dưới mốc.
- Đọc `ref_diff.png` theo từng bộ phận: dải đỏ hay xanh dọc một cạnh cho biết bộ phận đó lệch hướng nào. Sửa bộ phận lệch nhiều nhất, chạy lại, ghi con số của từng vòng.
- Đường bao trùng rồi vẫn phải đo bề dày từng khối chính so với số đích của brief, và xem ảnh xám cạnh ảnh mẫu: rãnh, gân, khe, khối nổi có đủ chưa.

## Hình khối

- Low-poly stylized: trụ/cầu ít cạnh (8 cạnh quanh thân là chuẩn), vát cạnh 1 đoạn (bevel segments = 1) cho khối lớn.
- Sinh vật tròn trịa; đồ nhân tạo góc cạnh.
- Không chi tiết nhỏ hơn 0,2 stud.
- Mesh kín, đủ dày (không mặt phẳng một lớp), normal hướng ra ngoài (`bpy.ops.mesh.normals_make_consistent`), không N-gon: tam giác hóa trước khi xuất (modifier Triangulate hoặc `bmesh.ops.triangulate`).
- Áp dụng (apply) mọi transform và modifier trước khi xuất.

## Trục, đơn vị, gốc

- 1 đơn vị Blender = 1 stud.
- Mặt trước nhìn về -Y trong Blender. Bên phải của nhân vật ở -X Blender (= +X Roblox).
- Gốc của model ở giữa đáy (z = 0 là mặt đất).
- Khi ghi meta: đổi sang trục Roblox (x Roblox = -x Blender, y Roblox = z Blender, z Roblox = y Blender), làm tròn 3 chữ số.

## Màu bằng palette atlas

- Một material duy nhất dùng ảnh `assets/palette_atlas.png` (Image Texture, Interpolation = Closest).
- Gán UV của cả mặt vào giữa ô đặc: hàng `row` của màu trong `palette.json`, cột shadow (u 8/256), base (24/256) hoặc light (40/256); v = 1 - (16*row + 8)/256.
- Mảng màu sáng dần: trải UV dọc dải chuyển màu x 64-191 của hàng đó.
- Ghi lại mỗi phần dùng key màu nào để đưa vào meta.

## Xuất FBX cho Roblox

Theo https://create.roblox.com/docs/art/modeling/export-requirements :
- `bpy.ops.export_scene.fbx(filepath=..., use_selection=True, object_types={'MESH'}, apply_scale_options='FBX_SCALE_UNITS', path_mode='COPY', embed_textures=True, mesh_smooth_type='FACE')`
- Mỗi phần là một object riêng, tên đúng hợp đồng (thành tên MeshPart).
- Kiểm tra sau lần xuất đầu: nhập vào Studio cao đúng số stud. Nếu sai, sửa cài đặt trong `blender_lib.py` một lần cho mọi model, không sửa từng model.

## Render

- 1024 x 1024, nền xám nhạt trơn, đèn mặt trời nghiêng có bóng + ánh sáng môi trường. Engine Eevee hoặc Workbench (nhanh, đủ để duyệt dáng).
- 4 góc chuẩn: `front.png`, `side.png` (từ bên phải nhân vật), `back.png` (trực giao, ngang ngực), `gamecam.png` (phối cảnh góc thứ ba sau lưng nhân vật, giống camera trong game). Thêm `scale.png`: đứng cạnh nhân vật chuẩn trên sàn lưới 1 stud. Thông số camera render chốt khi có art bible.
- Lưu vào `assets/renders/<id>/`.

## Meta

Ghi `assets/export/<id>.meta.json` theo kiểu `AssetMeta` trong `src/Shared/Contracts/Types.luau` (kiểu này thêm vào hợp đồng khi art bible được duyệt): đếm tam giác sau khi tam giác hóa, đo bounding box từng phần từ mesh thật. Không chép số từ brief.
