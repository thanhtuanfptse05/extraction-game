# Phiếu demo <MÃ>: <tên việc>

- **Mã task:** <MÃ>
- **Người làm:** Claude | Codex
- **Nhánh:** `claude/<giai-doan>-<viec>` | `codex/<giai-doan>-<viec>`
- **Brief:** docs/tasks/<MÃ>.md (nếu có)
- **Bản thiết kế đã duyệt:** <link> (bắt buộc với UI và model)
- **Trạng thái:** Chờ duyệt | Đã duyệt | Cần sửa | Bỏ

## Mục tiêu
Một hai câu: xong việc này thì có thêm gì.

## Sẽ làm
Danh sách cụ thể, có số đo (stud, số tam giác, giây, số viên đạn...). Với asset: kèm ảnh tham khảo hoặc phác khối.

## Dữ liệu, lệnh, đường ống, sự kiện (với tính năng mới)
Theo `docs/kien-truc.md`. Bỏ qua với việc chỉ có hình, tài liệu hoặc sửa lỗi nhỏ.
- **Dữ liệu mới:** bảng nào trong `Data/` hay `Config/`, kiểu nào trong `Contracts/Types`.
- **Lệnh:** Remote hay lệnh nội bộ nào làm đổi trạng thái.
- **Đường ống đi qua:** đồ và tiền, sát thương, máu và chỉ số sống, trạng thái, hồ sơ. Kiểm gì, điều chỉnh gì.
- **Sự kiện phát ra:** tên và dữ liệu kèm theo; ai nghe.
- **Thuộc lớp nào:** tệp mới nằm ở lớp nào trong `tools/kien-truc/lop.luau`.

## Không làm trong task này
Những thứ dễ bị hiểu nhầm là có trong task.

## File sẽ sửa
Liệt kê đúng từng file hoặc thư mục.

## Cách xem (Tuán tự làm)
Từng bước đánh số, bắt đầu từ `git checkout <nhánh>`. Ghi rõ sẽ thấy gì ở mỗi bước.

## Bằng chứng đính trong PR
Ảnh, GIF, ảnh render 4 góc, output lệnh kiểm tra.

## Giả thuyết cần thử (nếu có)
Câu hỏi về độ vui hay cảm giác mà demo này giúp trả lời. Bỏ qua với việc thuần kỹ thuật.

## Tiêu chí đạt
- [ ] Tiêu chí đo được, Tuán tự đánh dấu được
- [ ] Output Studio không có dòng đỏ
- [ ] (Nếu có UI) Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ không tràn, không còn chữ viết cứng
- [ ] CI xanh

## Câu hỏi cho Tuán (nếu có)
