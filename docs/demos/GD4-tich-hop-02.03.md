# 02.03 · Chỉnh súng

Cổng 1 theo CX-043 và [thiết kế đã duyệt](GD4-chinh-sung.md). [Sổ tích hợp](../tasks/GD4-tich-hop.md) · nền `dcc037a`.

Dùng F4 trong Studio, thay thời gian ngắm của M4A1, lưu bản thử trong phiên, đổi bản và cầm lại. So máy chủ với menu. Không ghi DataStore thật.

## 30/12/2026, 20:43 · Codex kiểm đạt trong phiên theo CX-043

Studio PC, mở F4, chọn M4A1 → Thao tác. Bấm + và − kiểm tra 280 → 290 → 280 ms. Gửi TuneGun set 600 ms, bấm tạo Bản 1, tăng lên 610 ms và lưu. Chọn Gốc về 280, chọn Bản 1 và lấy lại súng thử (trial_1) giữ 610. Tắt và bật áp dụng số chỉnh bằng TuneGun trả về 280 rồi 610. Đối chiếu máy chủ, menu và thông báo TuneState. Túi hồ sơ giả không thay đổi ở cả 11 mốc.

[Menu 610 ms](bang-chung/GD4-02.03/Chosen23.jpg) · [Đối chiếu](bang-chung/GD4-02.03/studio.json)

Không đổi mã từ 02.02. Dùng kết quả 806/806 và các cổng cùng mốc. Mã thử chặn DataStore, GetAsync giả trả nil, không thực thi ghi UpdateAsync nên cờ cho phép lưu chỉ phản ánh kho giả. Chưa đo lưu qua Stop và Play, chờ Dev. Chưa kiểm tra menu trên điện thoại.
