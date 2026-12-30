# Quyết định mới, chờ ghi vào nhật ký gốc

Nhật ký quyết định gốc nằm ngoài repo, Codex không sửa được. Vì vậy điều Tuán chốt trong một phiên Codex thì ghi vào bảng này, dòng mới nhất trên cùng. Phiên Claude sau đó chép sang nhật ký gốc, cấp mã `D-…` rồi điền vào cột cuối.

- Chỉ ghi điều **Tuán đã nói hoặc đã chọn**, kèm nguyên lời. Đề xuất của AI không phải quyết định.
- Dòng ở đây mới hơn `nhat-ky-quyet-dinh.md` và `thiet-ke-hop-nhat.md`. Vênh nhau thì theo dòng ở đây.
- Mã: `CX-001`, `CX-002`, tăng dần, không dùng lại.

| Mã | Ngày | Quyết định | Lời Tuán | Sửa luật nào | Mã D (Claude điền) |
|---|---|---|---|---|---|
| CX-046 | 30/12/2026 | Mua tính gói 10 và làm tròn lên từng viên dư. Thu mua làm tròn xuống trên tổng số viên cùng mã trong khay. | “ý là mua đủ 10 viên thì vẫn tính giá gói, mua lẻ từng viên thì làm tròn lên, còn bán lại cho NPC thì làm tròn xuống trên tổng số viên. sửa rồi test lại và tiếp tục chạy liên tục đi.” | Làm rõ CX-045 | |
| CX-045 | 30/12/2026 | Cho giao dịch đạn từng viên, giá mua lẻ làm tròn lên. | “bán cả từng viên, giá mỗi viên làm tròn lên, hàm trần nếu mua lẻ” | 03.03-A | |
| CX-044 | 30/12/2026 | Duyệt lần sửa thứ ba 02.06-A theo cách của túi đồ. | “oke duyệt sửa tiếp 02.06-A theo phương án của túi đồ, test lại trong Studio rồi cập nhật tiến độ và tiếp tục chạy liên tục đi.” | Theo CX-043 | |
| CX-043 | 30/12/2026 | Chạy liên tục, lưu mốc từng lượt, báo lỗi hoặc việc cần Tuán. Khi nhận “chờ” thì dừng tại mốc kế tiếp. | “giờ cứ duyệt hết đi, đến đoạn nào lỗi hoặc là cần tôi thì báo lại. và sẽ có vài lúc kiểu vì sau khi tôi gửi tin này thì sẽ thành 1 phiên liên tục thì nếu tôi gửi kiểu tin nhắn chờ thì phải dừng ở mốc lượt tiếp để ko bị bỏ dở tiến độ hiện tại và sẵn sàng để làm tiếp” | Thay nhịp duyệt CX-032 | |
| CX-042 | 30/12/2026 | Nghiệm thu 01.06, triển khai và thử 01.07 | “oke duyệt 01.06, cập nhật tiến độ rồi tiếp tục triển khai và test 01.07 hủy và bán đi.” | Tích hợp | |
| CX-041 | 30/12/2026 | Nghiệm thu 01.05, triển khai và thử 01.06 | “oke duyệt 01.05, cập nhật tiến độ rồi tiếp tục triển khai và test 01.06 lục đồ đi.” | Tích hợp | |
| CX-040 | 30/12/2026 | Duyệt sửa hiển thị 01.05-A và thử lại | “oke duyệt sửa lỗi 01.05-A, kiểm tra nguyên nhân không tải được icon rồi sửa và test lại 01.05 trong Studio đi.” | Tích hợp | |
| CX-039 | 30/12/2026 | Nghiệm thu 01.04, triển khai và thử 01.05 | “oke duyệt 01.04, cập nhật tiến độ rồi tiếp tục triển khai và test 01.05 túi đồ đi.” | Tích hợp | |
| CX-038 | 30/12/2026 | Nghiệm thu 01.03, triển khai và thử 01.04 | “oke duyệt 01.03, cập nhật tiến độ rồi tiếp tục triển khai và test 01.04 kho và phòng đi.” | Tích hợp | |
| CX-037 | 30/12/2026 | Nghiệm thu 01.02, triển khai và thử 01.03 | “oke duyệt 01.02, cập nhật tiến độ rồi tiếp tục triển khai và test 01.03 gói khởi đầu đi.” | Tích hợp | |
| CX-036 | 30/12/2026 | Nghiệm thu 01.01, tách ca lưu bền trên Dev, triển khai và thử 01.02 | “oke duyệt 01.01, ghi riêng phần test lưu bền để kiểm tra sau trên Dev, cập nhật tiến độ rồi tiếp tục triển khai và test 01.02 đi.” | Tích hợp | |
| CX-035 | 30/12/2026 | Sửa thời điểm đặt nhân vật trong BaseSpawnService, kiểm tra điểm người mới, phòng và bãi xe | “Duyệt sửa và test lại cả ba điểm” | 01.01 | |
| CX-034 | 30/12/2026 | Duyệt phiếu 01.01, Codex tự thử và báo Tuán khi cần | “oke duyệt phiếu 01.01, bắt đầu triển khai và test trong Studio đi, nếu thấy cần thì báo lại để tôi vào kiểm tra lại. Còn không thì sang mục tiếp theo.” | CX-032 cho 01.01 | |
| CX-033 | 30/12/2026 | Duy trì bảng tiến độ song song với kế hoạch | “Bảng tiến độ riêng trong dự án, Codex cập nhật sau mỗi bước và lần duyệt” | Theo dõi tích hợp | |
| CX-032 | 30/12/2026 | Nghiệm thu riêng từng mục | “Từng mục nhỏ trong 97 mục, tôi duyệt từng mục” | Tích hợp | |
| CX-031 | 30/12/2026 | Sao lưu trước tích hợp | “Ổ C trước, lưu mỗi nội dung trùng một lần và kiểm tra khôi phục” | Sao lưu | |
| CX-002 | 26/12/2026 | Rương thường 15 ô, rương tốt 30 ô, cùng chiếm 2 × 1 ô sàn. Chế rương mới hoặc nâng trực tiếp trong menu xây dựng, tận dụng rương cũ. Mốc chế rương thường một trận đồ rẻ rút thành công, nâng cấp ba đến bốn trận. Chuyển đồ dư của rương thường cũ sang hòm nhận đồ. Công thức và vật liệu để điều chỉnh về sau. | “A, vì đồ khá ít cũng như là mỗi item 1 ô thì 30ô là rất nhiều rồi”; “C, nhưng mà nâng cấp trực tiếp sẽ là kiểu bấm mở menu xây dựng rồi chọn món đồ rồi bấm nâng cấp kiểu thế.”; “Ok chốt bản này nhé, ghi lại quyết định rồi chuyển sang phần chính vì phần rương này về sau sẽ là có thể điều chỉnh chế hay nâng cấp các thứ từ đồ gì sau.” | D-012, D-018. Chi tiết ở [Rương kho GĐ4](GD4/kinh-te/ruong-kho.md). | |
| CX-003 | 26/12/2026 | Hòm cao chủ yếu tăng cơ hội ra đồ bậc cao, số món trung bình tăng từ 2 lên 3. Hòm còn nguyên luôn có ít nhất một món hoặc tiền. Mốc gặp đồ sưu tầm bậc 7 là 500 trận dễ, 50 trận khó hoặc 20 hòm cấp 7. Trận khó điển hình có một hòm cấp 4 và một hòm cấp 5. Hòm có thẻ bảo đảm một món đúng loại. Các lượt sưu tầm còn lại ưu tiên đúng thẻ với tỷ lệ thử 20%. | “A, hòm cấp cao chủ yếu tăng cơ hội ra đồ bậc cao, số món thì gần nhau thôi.”; “A, hòm cấp thấp khoảng 2 món, hòm cấp cao khoảng 3 món.”; “B, khoảng 50 trận rút thành công trên map khó mới gặp một món sưu tầm bậc 7.”; “B, chỉ những lượt còn lại đã ra đồ sưu tầm mới có 20% cơ hội ra đúng loại trên thẻ. Tỷ lệ tiền và vật liệu giữ nguyên, 20% là số demo thôi.”; “Ok chốt bản này nhé, ghi vào sổ quyết định rồi làm bảng tỷ lệ demo cho 7 cấp hòm và chạy mô phỏng theo các mốc đã chốt.” | Bổ sung D-109, D-133, D-135 và D-138. [Bảng thử và kết quả](GD4/kinh-te/ty-le-hom.md). | |
