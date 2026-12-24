# Bộ phong cách của dự án

> Mẫu của kho roblox-kb. Chép cả thư mục này vào repo của dự án ở `style/`, rồi điền từ tư liệu mẫu **của chính dự án đó**.

Bộ phong cách là nơi duy nhất giữ "chất" của một dự án: màu, ánh sáng, chất liệu, đồ khối, nét cọ, khung từng nhóm đồ, khuôn và ảnh neo đã duyệt. Mọi món trong dự án lấy chất từ đây nên chúng giống nhau. Kho dùng chung không giữ thứ nào trong số đó, nên dự án khác không bị kéo theo.

## Bốn lớp phải khóa

Chỉ có bảng màu thì chưa đủ: hai món cùng màu vẫn lệch nhau về khối và bề mặt. Cách làm và lý do: `kb/core/style-pack.md` của kho.

| Lớp | Điền ở đâu | Kiểm bằng |
|---|---|---|
| 1. Màu và ánh sáng | `[palettes.*]`, `[map.palette]`, `[map.lighting]`, `[map.lighting.props]`, `[map.atmosphere]`, `[map.post]`, `[map.lamp]` | `modules/core/StyleCheck.luau` (`anhSang`, bài màu của `quet`) |
| 2. Chất liệu và bề mặt | `[surface]`, `[surface.roblox]`, `[map.materials]`, `[paint.*]` | `tools/model/style_check.py`, `StyleCheck.quet` |
| 3. Đồ khối và tỉ lệ | `[geometry]`, `[geometry.classes.*]`, `[geometry.groups.*]` | `tools/model/style_check.py` |
| 4. Ảnh neo và hàng rào kiểm | `[[anchors]]`, `references/`, `bible.md` | Đặt cạnh ảnh neo, chủ dự án nhìn |

Lớp nào đã điền tới đâu: `python tools/core/style.py style/style.toml --layers`. Hai phép kiểm là công cụ của kho, không chép vào dự án; chúng đọc tệp này và ghi CHƯA ĐO ở khóa nào còn trống.

## Trong thư mục

| Tệp hoặc thư mục | Giữ gì |
|---|---|
| `style.toml` | Tên và số bản của bộ, bảng màu có tên, luật bề mặt, lớp khối, khoảng tam giác của từng nhóm, ánh sáng, thông số mà công cụ của kho cần. Công cụ đọc tệp này qua `--style`. |
| `bible.md` | Trang nguyên tắc bằng lời cho người và AI đọc trước khi làm: phong cách một đoạn, nên và không nên. Không chứa con số; số ở `style.toml`. |
| `frames/` | Khung của từng nhóm đồ, mỗi nhóm một tệp `khung-<nhóm>.md`, viết theo `templates/project/style-frame.md` của kho. |
| `templates/` | Khuôn đã duyệt (tệp nguồn của model đầu mỗi nhóm), kèm danh sách lỗi đã biết của khuôn. |
| `references/` | Ảnh neo: vài ảnh chủ dự án đã duyệt làm gốc, mỗi ảnh một vai, khai trong `[[anchors]]` của `style.toml` kèm ngày duyệt. |

Trong `.roblox-kb/project.toml` của dự án: `style.pack = "style/style.toml"`, `paths.style_frames = "style/frames"`, `paths.model_templates = "style/templates"`.

## Luật dùng

1. **Một nguồn.** Màu và thông số chỉ viết ở đây. Script, module và tài liệu của dự án đọc từ đây, không chép số ra chỗ khác.
2. **Có tên, có số bản.** Đổi bất kỳ giá trị nào thì tăng `version` và chủ dự án duyệt. Mỗi sản phẩm ghi nó sinh từ bộ nào, bản nào (`<tên>@<bản>`).
3. **Hồ sơ việc ghi nguồn phong cách.** Dòng "Nguồn phong cách" của hồ sơ việc ghi `<tên>@<bản>` cùng tư liệu mẫu của riêng việc đó.
4. **Thiếu thì dừng.** Công cụ của kho không có giá trị mặc định. Thiếu một khóa thì thêm khóa đó vào đây (chủ dự án duyệt), không mượn số của việc trước hay của dự án khác.
5. **Mượn từ dự án khác chỉ bằng cách chép có duyệt.** Chép đúng phần cần vào đây qua pull request, ghi một mục `[[borrowed]]` (lấy gì, từ đâu, ngày, ai duyệt). Không trỏ đường dẫn sang repo khác, không dùng chung thư mục.
6. **Dự án mới bắt đầu từ mẫu trống này**, không từ bộ phong cách của dự án cũ.
7. **Ảnh neo đứng yên.** Sinh hình, tô và soát đều so với đúng các ảnh trong `[[anchors]]`. Không lấy ảnh vừa sinh làm mẫu cho ảnh sau. Đổi ảnh neo là đổi bộ: tăng `version`, chủ dự án duyệt.
8. **Số trong bộ là số đo của dự án này.** Điền từ ảnh neo và từ model đầu của từng nhóm mà chủ dự án đã ưng. Chỗ chưa đo được thì để trống, không điền số ước hay số của một bản soạn sẵn.
9. **Kiểm trước khi giao.** Model chạy `tools/model/style_check.py` trước khi xuất; place chạy `StyleCheck.quet` và `StyleCheck.anhSang` sau khi đặt đồ. Bài nào TRƯỢT thì sửa món, không nới bộ để cho qua; muốn nới thì đó là một bản mới của bộ, chủ dự án duyệt.
10. **Mã của game đọc bản Luau sinh ra.** `python tools/core/style.py style/style.toml --luau <tệp trong mã của dự án>` sinh một bảng Luau từ tệp này; ánh sáng, chủ đề UI và phép kiểm trong game đọc bảng đó. Không sửa tay bản Luau.
