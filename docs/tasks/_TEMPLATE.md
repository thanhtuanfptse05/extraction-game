# Brief <MÃ>: <tên việc>

- **Giao cho:** Codex
- **Nhánh:** `codex/<giai-doan>-<viec>`
- **Phụ thuộc:** <task phải xong trước, phiên bản hợp đồng cần có>
- **Thời lượng dự kiến:** 1-2 giờ

## Mục tiêu
## Đọc trước
## Ảnh mẫu và máy ảnh (task model theo ảnh)
<đường dẫn ảnh mẫu; máy ảnh trực giao đã khớp: góc xoay ngang, góc ngẩng, hướng từ model tới máy ảnh; model tham chiếu 3D nếu được dùng>
## Thông số (bằng số đo)
<khung bao tổng và các số Claude giữ; bảng số từng bộ phận là điểm xuất phát, Codex được chỉnh để khớp ảnh; bề dày đích của các khối chính>
## Giữ, đổi thành nét vẽ, lược (task model theo ảnh)
<từng bộ phận: hình khối thật, nét vẽ trong texture, hay bỏ>
## Tiêu chí giống ảnh mẫu (task model theo ảnh)
<mốc độ trùng đường bao đo bằng tools/likeness.py; những bộ phận phải nhận ra được khi nhìn ảnh xám>
## File được sửa (chỉ những file này)
## Các bước
## Tự kiểm tra (chạy và dán kết quả vào PR)
## Dừng lại hỏi Tuán khi
<không hỏi Tuán về số đo: ghi "Câu hỏi cho Claude" trong PR và làm tiếp>
## Bằng chứng trong PR
<task model theo ảnh: ref_match.png cạnh ảnh mẫu, ref_diff.png, bảng độ trùng từng vòng, các số đã chỉnh so với bảng>
