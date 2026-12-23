# Bộ sinh trang bị của game

Ba bộ sinh chạy bằng Blender 5.3, mỗi bộ một thư mục, giữ nguyên cấu trúc `scripts/`, `assets/`, `references/` vì script tìm khuôn theo đường dẫn tương đối.

| Thư mục | Sinh ra gì | Khuôn |
|---|---|---|
| `weapon/` | Súng (bộ sinh 3D hiện chỉ có AK-47; các mẫu khác có hồ sơ tỉ lệ để kiểm concept) | `assets/ak47.blend`, `assets/textures/palette.png` |
| `helmet/` | Mũ theo seed, kiểu và bảng màu | `assets/comms.blend`, `assets/shell.blend` |
| `armor/` | Giáp thân và giáp vai theo seed | dựng bằng script, không cần khuôn |

Cách dùng từng bộ nằm trong `README.md` của nó. Cách làm chung cho mọi model (phân tích ảnh, đo, kiểm lưới, tô, xuất) nằm ở skill `roblox-3d-modeling` của kho kinh nghiệm; khóa `paths.gear_generators` trong `.roblox-kb/project.toml` chỉ tới thư mục này.

Nguồn gốc: trước 23/12/2026 ba bộ này là ba skill riêng trên máy (`roblox-field-weapon`, `roblox-field-helmet`, `roblox-field-armor`). Khi kho kinh nghiệm được xếp lại, phần riêng của game được trả về đây. Hai khuôn `ak47.blend` và `comms.blend` đã được xóa đường dẫn tuyệt đối của máy cũ; hình, texture đóng gói và phiên bản Blender giữ nguyên.

Thư viện đạn, đồ nhặt và bộ đồ nằm riêng ở `tools/roblox-field/`.
