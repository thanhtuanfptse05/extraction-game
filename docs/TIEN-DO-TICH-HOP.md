# Tiến độ tích hợp Extraction Game

**96/97 · [Kiểm tra F cục bộ](demos/GD4-tich-hop-F.md)** · Nhóm 16 và 17 đã kiểm. 925/925 bài đạt. Chờ 15.03 trên điện thoại thật. Bản Studio ở build/Base16B-16.04. Chưa nghiệm thu phát hành hoặc publish.

**Phiên mới** · Gửi [đoạn tiếp quản](PROMPT-TIEP-TUC.md). Phiên AI tự đọc [bàn giao hiện hành](BAN-GIAO-AI.md), kiểm đúng nhánh và đối chiếu sổ. Các mốc trước C86 và các lệnh tạm dừng cũ thuộc lịch sử.

[Kế hoạch GĐ0–9](ke-hoach-trien-khai.md) · [Task và 97 phiếu](TASKS.md) · [Lịch sử từ 26/12](LICH-SU-CODEX.md) · [17 nhóm](#tiến-độ-theo-thứ-tự-tích-hợp) · [Việc tồn đọng](#việc-tồn-đọng)

<details>
<summary>Bản UI và các lệnh dừng cũ trước khi ghép Cửa Hầm</summary>

**Lịch sử trước kiểm Studio · 15.03 · Mã game `dace5745` · 86/97 mục.** Đã tích hợp [86 phụ kiện C](demos/GD4-tich-hop-15.03-Phu-Kien-C86.md) cùng 20 súng C và [HUD Precision](demos/GD4-tich-hop-15.03-HUD-Icons.md). Mở hai place ở `build/Icon-Phu-Kien-C86/` theo [bàn giao](BAN-GIAO-AI.md). Đã dựng bằng Rojo, không chạy test hay Play theo yêu cầu. Còn kiểm điện thoại thật. Chưa publish, dừng trước 16.01.

**Lịch sử trước C86.** Bản CX-083 ở `build/Xong-Precision` có 20 súng C và HUD Precision. Kết quả 924/924 thuộc mốc này.

**Xong · Tạm đóng gói 15.03 sau CX-082** · Game `98f47587` trên `codex/tiep-quan-gd4-tich-hop`. [Phiếu đóng gói](demos/GD4-tich-hop-15.03-Xong82.md) · [Ảnh và kết quả](demos/GD4-tich-hop-15.03-Icon102.md). 86/97 (88,7%), đạt đến 15.02. Tuán đã duyệt mẫu Mobile và giao áp dụng. 15.03 vẫn chờ kiểm điện thoại thật. Dừng báo trước 16.01, chưa publish.

**Lịch sử các lượt UI, mới trước**

[CX-082 · Icon Mobile](demos/GD4-tich-hop-15.03-Icon102.md) · Tuán duyệt mẫu CX-081. Đã dùng chung cho 538 mã, không đổi ảnh. Mỗi build giảm 20.144 byte. 918/918 bài đạt. 15.03 mở chờ máy thật, 86/97, chưa sang 16.01 hay publish. Các mốc dưới là lịch sử.

[CX-081 · Thử 24 icon Mobile](demos/GD4-tich-hop-15.03-Icon101.md) · Chỉ thử trong Studio, dùng lại ảnh 96 px. Bản game giữ f0009743. Chờ duyệt mẫu và kiểm máy thật. 15.03 mở, 86/97, chưa triển khai rộng hay publish.

[CX-080 · Nén toàn bộ icon đóng gói](demos/GD4-tich-hop-15.03-Icon100.md) · Tuán duyệt CX-079. 1.950 ảnh trùng từng byte RGBA, mỗi build giảm 3,65 MB. 917/917 bài đạt. 15.03 mở chờ máy thật, 86/97, chưa sang 16.01, chưa publish. Các mốc dưới là lịch sử.

[CX-079 · Chỉ giữ tối ưu dung lượng](demos/GD4-tich-hop-15.03-Icon99.md) · Bỏ tăng nét CX-078. Giữ nén bảng màu trên nền CX-077. Dừng thử độ nét, không chờ duyệt ảnh CX-078. 15.03 mở chờ máy thật, 86/97, chưa sang 16.01, chưa publish. Các mốc bên dưới là lịch sử.

[CX-078 · So ảnh khay Trade](demos/GD4-tich-hop-15.03-Icon98.md) · Tăng độ nét và giảm 3,55 MB mỗi build so với CX-077. 916/916 bài đạt. Chờ duyệt ảnh và thử điện thoại thật. 15.03 mở, 86/97, chưa sang 16.01, chưa publish.

[CX-077 · Độ nét Trade](demos/GD4-tich-hop-15.03-Icon97.md) · Tuán đã duyệt ảnh CX-076. Đã thêm ảnh thu nhỏ riêng cho hai khay giao dịch, 96 px PC và 25 px cảm ứng (súng 60 px). 915/915 bài đạt. Chờ duyệt CX-077 và kiểm điện thoại thật. 15.03 mở, 86/97, chưa sang 16.01, chưa publish. Mốc đóng gói CX-076 bên dưới là lịch sử.

**Xong · Tạm đóng gói 15.03 tại `8e800bfe`** · [CX-076 và ảnh kiểm tra](demos/GD4-tich-hop-15.03-Icon95.md). Đã khôi phục icon cũ, giữ nguyên 20 súng ngang và 86 phụ kiện. Dừng tại 86/97. Chờ Tuán duyệt ảnh và kiểm điện thoại thật. Chưa chuyển 16.01, chưa publish.

[CX-075 · Rà UI](demos/GD4-tich-hop-15.03-Final.md) · Đã thử hai client cùng Base, nhận và từ chối lời mời, hủy và hoàn tất giao dịch. Sửa tên dài, thẻ mời, khay giao dịch, bản đồ và chữ khi theo dõi. 15.03 mở chờ Tuán duyệt và kiểm máy thật. 86/97, dừng trước 16.01.

[CX-074 · Bộ icon](demos/GD4-tich-hop-15.03-Icon.md) · 31/12 · 15.03 mở, 86/97. Tuán duyệt icon viền mảnh b5c2266d. Đã rà 538 ID, sửa HUD và túi trong Raid, tách giỏ bên phải trên màn hình nhỏ. Tuán chốt bộ 92. Đã tích hợp 20 súng chỉ góc ngang sau 4cc9867c. Chờ duyệt Raid, shop ba khung và kiểm máy thật.

[CX-073 · Thẻ tương tác và Inspect](demos/GD4-tich-hop-15.03-Inspect.md) · Tuán đã duyệt bản vẽ. Đã triển khai thẻ PC và mobile, nút mắt cho súng đang cầm và Xem kỹ cho 14 món sưu tầm cấp 7. Camera Inspect dùng tay khối đồng nhất theo màu từng tay. 9.835 mẫu của 14 món trùng tư thế trên 5 cấu hình. Tuán duyệt kiểu tay và Inspect súng cả có lẫn không phụ kiện. Đã kiểm phụ kiện 20 khẩu trên PC và giả lập iPhone 7, 327 cấu hình mỗi bên. Sửa ẩn băng AUG và vị trí tay khi cầm băng. Mốc trước, hai client Raid đã kiểm hiện và dọn đủ 14 món với người cầm R6 và R15. 912/912 bài đạt. Giữ 15.03 mở chờ Tuán duyệt góc người đứng cạnh (40/40 PC, 40/40 HUD cảm ứng trong Studio) và kiểm thiết bị thật. Chưa publish.

[DEV-05 · GLB hòm xác Bản 4](tasks/GD5-hom-xac-GLB-Dev.md) chờ kiểm riêng trên Dev. Tiếng Anh là ngôn ngữ chính.

[Bàn giao AI · kế hoạch A–F](BAN-GIAO-AI.md) · [Prompt tiếp tục](PROMPT-TIEP-TUC.md)

CX-072 · Đã ẩn Dev trên cảm ứng, sửa viền và chữ nhiệm vụ. Dừng sau UI, 15.03 chờ máy thật. Chưa bắt đầu 16.01. Đọc hướng dẫn mới nhất trong file bàn giao trước khi tiếp tục.

</details>

**96/97 mục đạt (Tuán duyệt 10, Codex kiểm 86 theo CX-043) · 99,0%**　|　1 chờ điện thoại thật · 0 chưa bắt đầu · 0 hoãn

Cập nhật 01/01/2027 (giờ Việt Nam) · [Sổ chi tiết](tasks/GD4-tich-hop.md) · [Tiến độ dự án](TIEN-DO.md)

## Điểm dừng và việc tiếp theo

**96/97 · Đã kiểm tới 17.06. Đã chạy F cục bộ. [15.03](demos/GD4-tich-hop-15.03.md) chờ điện thoại thật.**

<details>
<summary>Lịch sử các mục đã xử lý trước 16.01</summary>

### Lịch sử trước 16.01

[CX-072 · Ẩn Dev trên cảm ứng, sửa viền và chữ nhiệm vụ](demos/GD4-tich-hop-15.03-UI.md) · Base và Raid, PC và hai iPhone giả lập. 909/909 Lune. Chưa thử máy thật.

[CX-071 · Căn giữa nút và đồng bộ giao diện mobile](demos/GD4-tich-hop-15.03-UI.md) · Studio Base, PC, iPhone 7 và 17 Pro giả lập. 909/909 Lune, 1.776 khóa. Chờ điện thoại thật. Chưa sang 16.01.

Đã kiểm 13.03–14.04 trên bản sao Studio với kho giả. 901/901 bài Lune đạt, cả hai place có 63 module dịch vụ, 1.718 khóa dịch, tiếng Anh chính. DEV-05 vẫn tách riêng. Cần thử nhiều người thật, nghe bước chân sau khi có asset, kiểm hoàn đồ liên server, XP và phụ kiện rơi trên Dev, cùng thao tác chạm máy thật. Đã xóa các bản thử, giữ hai build chính.

[10.03](demos/GD4-tich-hop-10.03.md) · Sửa bản đồ lớn giữ điểm rút cũ. Sáu điểm vào đều hiện đúng hai lối rút trên cả hai bản đồ.

[10.04](demos/GD4-tich-hop-10.04.md) · Hai người cùng cứu, chỉ lượt đầu được nhận. Đổi người phải chờ lại đủ 7 giây.

[10.05](demos/GD4-tich-hop-10.05.md) · Hai người gục được cứu lần lượt. Nếu người cuối gục, chết, thoát hoặc rút thì cả hai hết cơ hội.

[10.06](demos/GD4-tich-hop-10.06.md) · Camera bám hai mục tiêu thử và trở về nhân vật. Tự đổi khi người đang xem rút.

[10.07](demos/GD4-tich-hop-10.07.md) · Rút sau 10 giây, tổng kết 11.300 và 150 XP. Nạp lại đúng UID đồ nhặt và ô an toàn.

[10.08](demos/GD4-tich-hop-10.08.md) · Sửa tổng kết chết. Giữ đúng dao và ô an toàn. Thoát mô phỏng mất 7 ô đúng một lần.

[07.01](demos/GD4-tich-hop-07.01.md) · Thăm dò đủ 3 giây mới tính. Rời sớm phải làm lại. Dấu riêng biến mất khi đủ thời gian.

[07.02](demos/GD4-tich-hop-07.02.md) · Giữ tương tác 4 giây đặt đúng một thiết bị. Nhả sớm hoặc rời vùng giữ nguyên UID.

[07.03](demos/GD4-tich-hop-07.03.md) · Chặn 5 cách cất vào ô an toàn. Bảng nhiệm vụ cấp lại miễn phí đúng một thiết bị.

[11.01](demos/GD4-tich-hop-11.01.md) · MP5 và M4A1 thay súng mẫu. Trinh sát bọc sườn, hai lính còn lại tiến đến vật nấp và ló ra.

[11.02](demos/GD4-tich-hop-11.02.md) · Chó quay lưng vẫn nhận mục tiêu khi thủ lĩnh gọi. Lợn húc từ 15 stud.

[11.03](demos/GD4-tich-hop-11.03.md) · Ba đòn thân mất 5,5 máu mỗi đòn với T2 và 3,5 với T3. Đánh đầu mất 15, vỏ giữ nguyên.

[11.04](demos/GD4-tich-hop-11.04.md) · Khói chặn tầm nhìn. Lính và quái giao chiến. Sửa thiếu dấu và thanh máu trên NPC sinh muộn.

[10.01](demos/GD4-tich-hop-10.01.md) và [10.02](demos/GD4-tich-hop-10.02.md) · Mô phỏng đội ba người và kiểm bãi xe đạt. Lune 863/863. [DEV-04](tasks/GD4-to-doi-Dev.md) theo dõi riêng ba máy khách và chuyển place thật.

[09.02](demos/GD4-tich-hop-09.02.md) · 29,99% và 30,00% đạt. Chặn 30,01% và lệch thêm một đồng ở mốc hai tỷ.

[09.03](demos/GD4-tich-hop-09.03.md) · Hai ví và đồ cùng hoàn nguyên. Chốt sau 5 giây, phí 6 mỗi bên. Hủy hoặc mất quyền trả lại đúng UID.

CX-053 thay đồ mẫu bằng GĐ4. Studio kiểm 281/281 dòng hàng có NPC bán ở quan hệ 1. [Kết quả và giới hạn](demos/GD4-tich-hop-08.03.md).

- [08.02](demos/GD4-tich-hop-08.02.md) đạt theo CX-043. Đo 2,98 / 5,95 / 11,90 HP mỗi giây. Giữ 5 trạng thái, nâng cấp 3 trừ đúng 6 vật liệu túi và 30 rương.

- [08.01](demos/GD4-tich-hop-08.01.md) đạt theo CX-043. Chữa 52 HP và 5 trạng thái hết 376 tiền. Chặn thiếu tiền, ngoài tầm và chữa lặp.

- [06.05](demos/GD4-tich-hop-06.05.md) đạt theo CX-043. K mở ba nhánh, 18 nút. Kiểm điều kiện nút trước, hoàn hai điểm hết 400, chặn thiếu tiền và lặp.

- [06.04](demos/GD4-tich-hop-06.04.md) đạt theo CX-043. Quà 50 XP, nhiệm vụ 100, sách 150/500/1.500. Hạ địch giữ 40 XP sau chết, trận kế hạ địch và rút 190 XP.

- [06.03](demos/GD4-tich-hop-06.03.md) đạt theo CX-043. Túi 32/32, nhận thưởng hai lần chỉ tăng một CT4 trong hòm, 300 tiền và 100 XP.

- [06.02](demos/GD4-tich-hop-06.02.md) đạt theo CX-043. Nhiệm vụ ngày và tuần chặn nhận lại cùng chu kỳ. CX-053 thay luật mẫu. Hàng cơ bản không khóa quan hệ.

- [06.01](demos/GD4-tich-hop-06.01.md) đạt theo CX-043. Nhật ký J, ghim HUD, quà một lần và viện trợ đạt. Đã kiểm lại 01.01, 01.03, 01.05 và 01.07.

- [05.08](demos/GD4-tich-hop-05.08.md) Hòm nhận 2 món, báo đúng số và chấm đỏ. Lấy từng món còn 1 rồi 0, nhận lại không nhân đồ.

- [05.07](demos/GD4-tich-hop-05.07.md) Đặt, dời, xoay khung Bàn Nâng Cấp. Thẻ thứ bảy nằm trong bảng, gọi nâng không thay đổi cấp.

- [05.06](demos/GD4-tich-hop-05.06.md) Giáp 20/40 sửa thành 39/39 hết 76. Mũ hỏng 0/20 thành 18/18 hết 72. Chặn thiếu tiền, sửa lặp và ngoài phòng.

- [05.05](demos/GD4-tich-hop-05.05.md) Bấm Dùng từ rương và balo học đúng một lần. Chế S1 hai lần không trừ thêm bản vẽ. 20/20 mã khớp.

- [05.04](demos/GD4-tich-hop-05.04.md) Nâng phòng 1–5 hết 130.000 tiền TẠM, giữ nguyên bốn đồ khi vào lại. Chặn thiếu tiền, ngoài phòng và nâng quá cấp.

- [05.03](demos/GD4-tich-hop-05.03.md) Sáu bàn lên cấp 2, năm bàn lên cấp 3. Chặn thiếu vật liệu, phòng chưa đủ cấp, công thức khóa, nhiệm vụ lặp và nâng quá mức.

- [05.02](demos/GD4-tich-hop-05.02.md) Studio tải 6/6 icon và trả đúng kết quả 6/6 mẫu chế hoặc tháo. Kiểm đủ công thức bậc 1–6.


- [05.01](demos/GD4-tich-hop-05.01.md) B mở màn xây. Đặt, xoay và dời bàn đến (4,1), ra vào phòng vẫn đúng. Chặn chồng ô, vượt biên và thiếu vật liệu.


- [04.03 · NPC thu mua](demos/GD4-tich-hop-04.03.md) Lấy lại hoặc đóng quầy trả đủ 23 viên. Xác nhận hai lần cùng mã chỉ cộng 4 tiền một lần, từ 2.000 lên 2.004.

- [04.02 · Giỏ mua](demos/GD4-tich-hop-04.02.md) Thêm, bỏ rồi mua 23 viên hết 11, còn 4.989 và nhận đúng 23 viên. Thiếu tiền và thiếu một ô đều giữ nguyên tiền, đồ và giỏ.

- **01.01 đã được Tuán nghiệm thu** theo CX-036. [Phiếu hồ sơ](demos/GD4-tich-hop-01.01.md) · 798/798 Lune, ba điểm xuất hiện đạt trong Studio.
- [01.02 · Giao dịch](demos/GD4-tich-hop-01.02.md) đã được Tuán duyệt theo CX-037. [DEV-01](tasks/GD4-luu-ben-Dev.md) chờ kiểm tra riêng trên Dev.

- [01.03 · Gói khởi đầu](demos/GD4-tich-hop-01.03.md) đạt 9/9 ca Starter và thử Studio PC. Tuán duyệt theo CX-038.

- [01.04 · Kho và phòng](demos/GD4-tich-hop-01.04.md) giữ đúng 23 viên đạn, balo và đồng hồ. Tuán duyệt theo CX-039.

- [01.05 · Túi đồ](demos/GD4-tich-hop-01.05.md) thao tác đạt. Đã sửa 01.05-A theo CX-040. 20/20 ô hiện tên khi ảnh bị từ chối. Tuán duyệt theo CX-041.

- [01.06 · Lục đồ](demos/GD4-tich-hop-01.06.md) 28 mốc khớp. Tuán duyệt theo CX-042.

- [01.07 · Hủy và bán](demos/GD4-tich-hop-01.07.md) đạt, bán đúng 2.380. CX-043 cho phép tiếp tục sau mỗi mốc đạt. Khi Tuán nhắn “chờ”, lưu mốc kế tiếp rồi dừng.

- [02.01 · 20 khẩu súng](demos/GD4-tich-hop-02.01.md) 20/20 khẩu đúng tư thế theo cấu hình.

- [02.02 · Phụ kiện](demos/GD4-tich-hop-02.02.md) đã sửa 02.02-A và kiểm đạt.

- [02.03 · Chỉnh súng](demos/GD4-tich-hop-02.03.md) M4A1 chọn lại đúng 610 ms.

- [02.04 · Thao tác súng](demos/GD4-tich-hop-02.04.md) đạt sau sửa 02.04-A, 12 viên tạo 12 vệt.

- [02.05 · Giáp và đạn](demos/GD4-tich-hop-02.05.md) 12/12 ca đầu, thân, xuyên và hao giáp đạt.

- [02.06 · Di chuyển](demos/GD4-tich-hop-02.06.md) Di chuyển đạt, ảnh dự phòng đổi đúng 9/9 nút.

- [02.07 · Thương tích](demos/GD4-tich-hop-02.07.md) Đạt 4 thương tích, kiểm thêm choáng và chữa.

- [02.08 · Tài nguyên](demos/GD4-tich-hop-02.08.md) Đã đối chiếu 40/40 model. DEV-02 chờ xác minh PBR.

- [03.01 · Thiết kế kho](demos/GD4-tich-hop-03.01.md) Đã đối chiếu. Rương 15/30 ô mới là thiết kế.

- [03.02 · Bảng hòm](demos/GD4-tich-hop-03.02.md) Đạt mô phỏng 14 triệu hòm. Trận còn dùng bảng GĐ3.

- [03.03 · Giá thử](demos/GD4-tich-hop-03.03.md) Đã sửa 03.03-A. D1-1 mua 23 viên hết 11, bán lại nhận 4.

- [03.04 · Đợt 1](demos/GD4-tich-hop-03.04.md) Đạt 228 ảnh cục bộ và sáu kiểu hộp đạn.

- [03.05 · Đợt 2](demos/GD4-tich-hop-03.05.md) Studio dựng dữ liệu cho 126/126 món mới.

- [03.06 · 359 icon](demos/GD4-tich-hop-03.06.md) 359/359 ánh xạ đúng. Đã xem 18 mẫu ở túi, kho và quầy.

- [03.07 · Đồ ném](demos/GD4-tich-hop-03.07.md) 8/8 món đạt. Vật cản chắn nổ, lửa không cộng dồn.

- [03.08 · Ban ngày](demos/GD4-tich-hop-03.08.md) Trận giữ 8 giờ, L và nút cảm ứng không bật đèn.

- [04.01 · Sáu quầy bán](demos/GD4-tich-hop-04.01.md) Mở đủ 6 quầy bằng F, 202/23/51/24/28/2 dòng theo thứ tự vũ khí, vật liệu, trang bị, tiếp tế, y tế, linh tinh. Mẫu súng khóa cấp 1, thêm được ở cấp 2.

</details>

## Kế hoạch tổng thể

| Pha | Công việc | Trạng thái |
|---|---|---|
| A | Kiểm kê, sao lưu và phục hồi thử | Hoàn thành |
| B | Chuẩn bị môi trường tích hợp | Hoàn thành |
| C | Tích hợp và nghiệm thu từng mục | Đến 17.06, còn 15.03 |
| D | Xử lý xung đột và thống nhất | Đã ghép đến 16.04 |
| E | Kiểm thử và bảo vệ phiên bản | Kiểm theo từng mục. Xem các ca Dev còn mở |
| F | Nghiệm thu toàn game | Đã kiểm cục bộ. Còn 15.03 và các ca Dev |

Thực hiện D và E trong từng bước của C. Ghi riêng kết quả tự động, Play Studio và thiết bị thật.

## Tiến độ theo thứ tự tích hợp

| Nhóm | Hạng mục | Đã đạt | Tiến độ | Trạng thái |
|---|---|---:|---:|---|
| 01 | Nền game và dữ liệu | 7/7 | 100% | Đã kiểm |
| 02 | Chiến đấu và súng | 8/8 | 100% | Đã kiểm, còn DEV-02 |
| 03 | Vật phẩm và kinh tế | 8/8 | 100% | Đã kiểm, còn DEV-02 |
| 04 | Quầy NPC | 3/3 | 100% | Đã kiểm 04.03 |
| 05 | Phòng và chế tạo | 8/8 | 100% | Đã kiểm 05.08 |
| 06 | Nhiệm vụ và tiến trình | 5/5 | 100% | Đạt theo CX-043 |
| 08 | Y tế và tiêu hao | 6/6 | 100% | Đạt theo CX-043 |
| 09 | Quán rượu | 3/3 | 100% | Đạt, còn DEV-03 |
| 10 | PvE và Hồ Marlow | 8/8 | 100% | Đạt, còn DEV-04 |
| 07 | Nhiệm vụ trên bản đồ | 3/3 | 100% | Đạt, còn Dev |
| 11 | Kẻ địch và hòm xác | 5/5 | 100% | Đạt cơ chế, chờ GLB Bản 4 |
| 12 | HUD, điều khiển và âm thanh | 8/8 | 100% | Đã kiểm |
| 13 | PvP | 8/8 | 100% | Đã kiểm đến 13.08 |
| 14 | Menu DEV V2 | 4/4 | 100% | Đã kiểm đến 14.04 |
| 15 | Giao diện chung | 2/3 | 67% | 15.03 chờ điện thoại thật |
| 16 | Căn cứ Cửa Hầm | 4/4 | 100% | Đã kiểm cục bộ, còn xác nhận phím F tại quán |
| 17 | Kiểm tra sau khi nối các nhánh | 6/6 | 100% | Đã kiểm 17.06 |
| **Tổng** | **17 nhóm** | **96/97** | **99,0%** | **0 hoãn** |

## Nhật ký công việc

| Thời điểm (VN) | Mục | Công việc và kết quả |
|---|---|---|
| 01/01/2027 | Tổng hợp từ 26/12 | [Lịch sử](LICH-SU-CODEX.md) gồm nhánh, PR và việc ngoài Git. Đồng bộ [kế hoạch](ke-hoach-trien-khai.md), [task](TASKS.md), [tiến độ](TIEN-DO.md) và bàn giao sau `15e5fabb`. Giữ 96/97, F và Dev tách riêng |
| 01/01/2027, 13:10 | Bàn giao | [Bàn giao sau F](BAN-GIAO-AI.md) · Đã đối chiếu 97 mã, 111 liên kết và gói tổng hợp từ d67b55a0 tới e7719542. Giữ nguyên 96/97 |
| 01/01/2027, 12:48 | F | [Ca xuyên suốt](demos/GD4-tich-hop-F.md) · Gói khởi đầu, lập đội, giao dịch, ngắt và khôi phục khay. Phục hồi bản dựng và kiểm 925/925 bài |
| 01/01/2027 | 17.06 | [17.06 · Vòng chơi đầy đủ](demos/GD4-tich-hop-17.06.md) · Vào lại còn 9.120 tiền, giáp T1, CT1, CT4 và phòng cấp 2. Mốc trước 78c643c9 |
| 01/01/2027 | 17.05 | [17.05 · Hồ sơ cũ](demos/GD4-tich-hop-17.05.md) · Hồ sơ v3 lên v4 qua hai lần lưu và nạp, không mất món. Mốc trước b645682b |
| 01/01/2027 | 17.04 | [17.04 · Bản đồ chung](demos/GD4-tich-hop-17.04.md) · Hai đội, mỗi bên chỉ nhận đường rút riêng, dấu địch mất sau tường. Mốc trước b590307a |
| 01/01/2027 | 17.03 | [17.03 · Danh mục và tiêu hao](demos/GD4-tich-hop-17.03.md) · 30 mã khớp, dùng CT4, TS5 và NU6 trong Studio. Mốc trước 47e9700c |
| 01/01/2027 | 17.02 | [17.02 · PvP và tiến trình](demos/GD4-tich-hop-17.02.md) · Hai client, 1 mạng PvP, 120 XP hạ đối thủ và 150 XP rút. Mốc trước 9fbb3fb9 |
| 01/01/2027 | 17.01 | [17.01 · Tai nghe và HUD](demos/GD4-tich-hop-17.01.md) · Đổi đủ 7 mũ và tháo mũ, la bàn hiện đúng ngưỡng trên iPhone 7 giả lập. Mốc trước 197d95cc |
| 01/01/2027 | 16.04 | [16.04 · Màu và mesh Cửa Hầm](demos/GD4-tich-hop-16.04.md) · 1.260 mesh, 9 luống, 11/11 lượt đi đạt. Mốc trước 239a8742 |
| 01/01/2027 | 16.03 | [Vành V3](demos/GD4-tich-hop-16.03.md) · Đã đi 13 chặng, sửa thang và nẹp cổng. Tạm dừng |
| 01/01/2027 | 16.02 | [Đủ năm cụm](demos/GD4-tich-hop-16.02.md) trên d9c93620, 8/8 lối đã đi. Sửa mốc ở quán, y tế, quầy sự kiện và thang máy. Còn xác nhận hiển thị phím F |
| 01/01/2027 | 16.01 | Tuán duyệt B. Đã ghép Base, thử 6/6 hành trình, nạp 1.260 mesh và thay bàn HTML có bản sao cũ. [Ảnh và số đo](demos/GD4-tich-hop-16.01.md) |
| 01/01/2027 | 16.01 | Đối chiếu gốc, A và B trên cùng sáu hành trình. Thử nhập, xuất, đọc lại 282 vị trí. Đã rà 130 model quy hoạch và 1.260 mesh 04W, sửa bản sao. 924/924. [Bản B](demos/GD4-tich-hop-16.01.md) chờ xem hình |
| 31/12/2026, 14:44 | 15.03 | CX-071 · Căn nút, kho mẫu C, thử chuyển đồ hai chiều, Trade, Dev, nhiệm vụ, phòng khám, Settings và Raid. 909/909. Chờ máy thật |
| 31/12/2026, 14:28 | 15.03 | CX-070 · Builder Sans, chỉ số súng cạnh ảnh và ảnh giỏ hàng. 909/909. Chờ máy thật |
| 31/12/2026, 14:20 | 15.03 | CX-069 · Thu nút mobile, tách vùng chạm, giữ ảnh khi báo giao dịch. 908/908. Chờ máy thật |
| 31/12/2026, 14:14 | 15.03 | CX-068 · Lọc ngay trên lưới. Studio PC, iPhone 7 và 17 Pro giả lập. 908/908. Chờ máy thật |
| 31/12/2026, 14:02 | 15.03 | [CX-067 · HUD, quầy mua bán, Trade và DEV](demos/GD4-tich-hop-15.03-UI.md) · Lọc theo loại, bậc, giá. Đã thử mua, bán, hủy Trade và HUD không nền. 907/907 Lune. Chờ máy thật |
| 31/12/2026, 13:33 | 15.03 | Studio Base và Raid, PC, iPhone 17 Pro và iPhone 7 giả lập. 905/905 Lune, 1.726 khóa. Chờ thử điện thoại thật |
| 31/12/2026, 13:17 | 15.02 | Đã kiểm hai rãnh trong cùng màn tổ đội, mời và đóng, xu B ở kỹ năng, phòng khám, nhiệm vụ, Settings, F2 và HUD cảm ứng. CX-075 đã thử giao dịch và lời mời đến trên hai client Studio. Chưa thử hai thiết bị thật |
| 31/12/2026, 13:10 | 15.01 | Studio Base EN, mua 2 sắt vụn, rút khay rồi bán, ví 1.950 → 1.910 → 1.930. 15.02 xử lý F2 chồng bàn chế tạo và nút cờ lê, kho dùng chung cột ba, chưa mở rương riêng |
| 31/12/2026, 12:15 | 14.04 | 100 hòm cấp 1 cho 95 loại, 281 đơn vị, 0 hòm rỗng. Sát thương M4A1 đổi từ 20 lên 27 |
| 31/12/2026, 12:14 | 14.03 | Từ chối phiên bản cũ, hiện cảnh báo, đối chiếu hai dòng Luau và tắt Override |
| 31/12/2026, 12:14 | 14.02 | Cấp đồ, xóa túi giả, thử hai bộ, thả hòm và rút đúng lối riêng cả khi dùng Menu DEV |
| 31/12/2026, 12:14 | 14.01 | F2 mở bốn tab cả hai place, F4 không mở, giữ H chỉnh thanh ghim |
| 31/12/2026, 12:08 | 13.08 | Hòm nhận tăng đúng một món, bỏ qua bản ghi 8 ngày và thư gửi lại |
| 31/12/2026, 12:07 | 13.07 | Chặn đồng đội lục xác, khác đội mở được hòm một món, tổng kết tách số hạ PvP |
| 31/12/2026, 12:07 | 13.06 | Ẩn tên và máu, chấm đỏ mất sau tường, chạy kích hoạt bước chân |
| 31/12/2026, 12:07 | 13.05 | Chặn sát thương khi gục và bắn đồng đội |
| 31/12/2026, 12:07 | 13.04 | Hết giờ xử chết và ẩn đồng hồ khi tổng kết |
| 31/12/2026, 12:07 | 13.03 | Tách lối rút qua PlayerGui, chờ vé trước khi vào trận và bỏ vòng rút chung PvP |
| 31/12/2026, 11:56 | 13.02 | Rời xe giữ hàng, hủy và xếp lại, mũ 7 bị loại lúc xét lại |
| 31/12/2026, 11:56 | 13.01 | Solo PC và mobile mô phỏng vào hàng, Lune chặn đội trộn |
| 31/12/2026, 11:49 | 12.08 | Mũ 1–7 mòn vẫn đạt 168–240 stud |
| 31/12/2026, 11:49 | 12.07 | 4 SoundGroup nhận 15/25/35/45% |
| 31/12/2026, 11:49 | 12.06 | O, EN/VI, lưu và nạp lại hồ sơ giả |
| 31/12/2026, 11:49 | 12.05 | Vuốt 2° còn 1,3° khi gần thân |
| 31/12/2026, 11:48 | 12.04 | La bàn 5 góc, PC ẩn |
| 31/12/2026, 11:48 | 12.03 | Z đơn, đúp, địch, thay và hết dấu đạt |
| 31/12/2026, 11:33 | 12.01 | 4 hướng xoay 90°, mờ 1,811 s, tắt đạt |
| 31/12/2026, 11:36 | 12.02 | 20 thân, 30 đầu, 16 xuyên, 7 chặn. Tắt đạt |
| 31/12/2026, 11:14 | 11.05 | CX-056 bỏ gục NPC. Ba ca tạo hòm ngay, 3 mạng, 220 XP, nhiệm vụ 3/3. Dừng theo yêu cầu. |
| 31/12/2026, 09:47 | 11.05 | 11.05 chờ Tuán chốt cách tính mạng, XP và nhiệm vụ khi NPC hết giờ cứu. |
| 31/12/2026, 09:44 | 11.04 | Khói chặn tầm nhìn. Lính và quái giao chiến. Sửa thiếu dấu và thanh máu trên NPC sinh muộn. |
| 31/12/2026, 09:44 | 11.03 | Ba đòn thân mất 5,5 máu mỗi đòn với T2 và 3,5 với T3. Đánh đầu mất 15, vỏ giữ nguyên. |
| 31/12/2026, 09:44 | 11.02 | Chó quay lưng vẫn nhận mục tiêu khi thủ lĩnh gọi. Lợn húc từ 15 stud. |
| 31/12/2026, 09:44 | 11.01 | MP5 và M4A1 thay súng mẫu. Trinh sát bọc sườn, hai lính còn lại tiến đến vật nấp và ló ra. |
| 31/12/2026, 09:38 | 07.03 | Chặn 5 cách cất vào ô an toàn. Bảng nhiệm vụ cấp lại miễn phí đúng một thiết bị. |
| 31/12/2026, 09:37 | 07.02 | Giữ tương tác 4 giây đặt đúng một thiết bị. Nhả sớm hoặc rời vùng giữ nguyên UID. |
| 31/12/2026, 09:34 | 07.01 | Thăm dò đủ 3 giây mới tính. Rời sớm phải làm lại. Dấu riêng biến mất khi đủ thời gian. |
| 31/12/2026, 09:31 | 10.08 | Sửa tổng kết chết. Giữ đúng dao và ô an toàn. Thoát mô phỏng mất 7 ô đúng một lần. |
| 31/12/2026, 09:31 | 10.07 | Rút sau 10 giây, tổng kết 11.300 và 150 XP. Nạp lại đúng UID đồ nhặt và ô an toàn. |
| 31/12/2026, 09:30 | 10.06 | Camera bám hai mục tiêu thử và trở về nhân vật. Tự đổi khi người đang xem rút. |
| 31/12/2026, 09:30 | 10.05 | Hai người gục được cứu lần lượt. Nếu người cuối gục, chết, thoát hoặc rút thì cả hai hết cơ hội. |
| 31/12/2026, 09:30 | 10.04 | Hai người cùng cứu, chỉ lượt đầu được nhận. Đổi người phải chờ lại đủ 7 giây. |
| 31/12/2026, 09:27 | 10.03 | Sửa bản đồ lớn giữ điểm rút cũ. Sáu điểm vào đều hiện đúng hai lối rút trên cả hai bản đồ. |
| 31/12/2026, 09:25 | 10.01–02 | Tuán duyệt CX-055. Tách DEV-04A và DEV-04B. |
| 31/12/2026, 02:37 | 10.01–02 | Thử tổ đội mô phỏng, đổi mức ở xe và xác minh vé ba thành viên. Chưa tính đạt. |
| 31/12/2026, 02:30 | 09.03 | Hai ví và đồ cùng hoàn nguyên. Chốt sau 5 giây, phí 6 mỗi bên. Hủy hoặc mất quyền trả lại đúng UID. |
| 31/12/2026, 02:28 | 09.02 | 29,99% và 30,00% đạt. Chặn 30,01% và lệch thêm một đồng ở mốc hai tỷ. |
| 31/12/2026, 02:25 | 09.01 | Tuán duyệt CX-054, chuyển thử hai người sang DEV-03. |
| 31/12/2026, 02:03 | 09.01 | Thử một người, hai túi mô phỏng. Chờ phiên hai người. |
| 31/12/2026, 02:00 | 08.06 | NU6, NU7, CT5 và CT9 giảm hệ số tiêu hao còn 0,7. Dùng lại làm mới, không cộng dồn hay gây Mệt. |
| 31/12/2026, 02:00 | 08.05 | TS1–TS9 đạt. TS5 và TS6 xóa và chặn đau, chảy máu. Hết hiệu lực, hệ số hồi thể lực còn 0,75. Dùng lại TS3 xóa Mệt. |
| 31/12/2026, 02:00 | 08.04 | CT4 hồi dần 45 → 50,17 → 71,16 → 95 HP. Đã giới hạn nhịp cuối theo lượng hồi còn lại. |
| 31/12/2026, 02:00 | 08.03 | CN4 còn 30 cầm máu và hồi đúng 5 HP. Đổi UID khi dùng không trừ túi mới. |
| 31/12/2026, 01:39 | 08.02 | Đo 2,98 / 5,95 / 11,90 HP mỗi giây. Giữ 5 trạng thái, nâng cấp 3 trừ đúng 6 vật liệu túi và 30 rương. |
| 31/12/2026, 01:39 | 08.01 | Chữa 52 HP và 5 trạng thái hết 376 tiền. Chặn thiếu tiền, ngoài tầm và chữa lặp. |
| 31/12/2026, 01:34 | 06.05 | K mở ba nhánh, 18 nút. Kiểm điều kiện nút trước, hoàn hai điểm hết 400, chặn thiếu tiền và lặp. |
| 31/12/2026, 01:34 | 06.04 | Quà 50 XP, nhiệm vụ 100, sách 150/500/1.500. Hạ địch giữ 40 XP sau chết, trận kế hạ địch và rút 190 XP. |
| 31/12/2026, 01:30 | 06.03 | Túi 32/32, nhận thưởng hai lần chỉ tăng một CT4 trong hòm, 300 tiền và 100 XP. |
| 31/12/2026, 01:30 | 06.02 | Nhiệm vụ ngày và tuần chặn nhận lại cùng chu kỳ. CX-053 thay luật mẫu. Hàng cơ bản không khóa quan hệ. |
| 31/12/2026, 01:29 | 06.01 | Nhật ký J, ghim HUD, quà một lần và viện trợ đạt. Đã kiểm lại 01.01, 01.03, 01.05 và 01.07. |
| 31/12/2026, 00:02 | 05.08 | Hòm nhận 2 món, báo đúng số và chấm đỏ. Lấy từng món còn 1 rồi 0, nhận lại không nhân đồ. |
| 31/12/2026, 00:00 | 05.07 | Đặt, dời, xoay khung Bàn Nâng Cấp. Thẻ thứ bảy nằm trong bảng, gọi nâng không thay đổi cấp. |
| 30/12/2026, 23:59 | 05.06 | Giáp 20/40 sửa thành 39/39 hết 76. Mũ hỏng 0/20 thành 18/18 hết 72. Chặn thiếu tiền, sửa lặp và ngoài phòng. |
| 30/12/2026, 23:57 | 05.05 | Bấm Dùng từ rương và balo học đúng một lần. Chế S1 hai lần không trừ thêm bản vẽ. 20/20 mã khớp. |
| 30/12/2026, 23:53 | 05.04 | Nâng phòng 1–5 hết 130.000 tiền TẠM, giữ nguyên bốn đồ khi vào lại. Chặn thiếu tiền, ngoài phòng và nâng quá cấp. |
| 30/12/2026, 23:48 | 05.03 | Sáu bàn lên cấp 2, năm bàn lên cấp 3. Chặn thiếu vật liệu, phòng chưa đủ cấp, công thức khóa, nhiệm vụ lặp và nâng quá mức. |
| 30/12/2026, 23:47 | 05.02 | Studio tải 6/6 icon và trả đúng kết quả 6/6 mẫu chế hoặc tháo. Kiểm đủ công thức bậc 1–6. |
| 30/12/2026, 23:23 | 05.01 | B mở màn xây. Đặt, xoay và dời bàn đến (4,1), ra vào phòng vẫn đúng. Chặn chồng ô, vượt biên và thiếu vật liệu. |
| 30/12/2026, 23:12 | 04.03 | Lấy lại hoặc đóng quầy trả đủ 23 viên. Xác nhận hai lần cùng mã chỉ cộng 4 tiền một lần, từ 2.000 lên 2.004. |
| 30/12/2026, 23:11 | 04.02 | Thêm, bỏ rồi mua 23 viên hết 11, còn 4.989 và nhận đúng 23 viên. Thiếu tiền và thiếu một ô đều giữ nguyên tiền, đồ và giỏ. |
| 30/12/2026, 23:10 | 04.01 | Mở đủ 6 quầy bằng F, 202/23/51/24/28/2 dòng theo thứ tự vũ khí, vật liệu, trang bị, tiếp tế, y tế, linh tinh. Mẫu súng khóa cấp 1, thêm được ở cấp 2. |
| 30/12/2026, 23:02 | 03.08 | Trận giữ 8 giờ, L và nút cảm ứng không bật đèn. |
| 30/12/2026, 22:59 | 03.07 | 8/8 món đạt. Vật cản chắn nổ, lửa không cộng dồn. |
| 30/12/2026, 22:54 | 03.06 | 359/359 ánh xạ đúng. Đã xem 18 mẫu ở túi, kho và quầy. |
| 30/12/2026, 22:00 | 03.05 | Studio dựng dữ liệu cho 126/126 món mới. |
| 30/12/2026, 21:55 | 03.04 | Đạt 228 ảnh cục bộ và sáu kiểu hộp đạn. |
| 30/12/2026, 21:50 | 03.03 | Đã sửa 03.03-A. D1-1 mua 23 viên hết 11, bán lại nhận 4. |
| 30/12/2026, 21:44 | 03.03 | So 535 mã. Phát hiện 22 mã đạn báo giá bán gấp 10. Chờ Tuán chốt cách xử lý đạn lẻ. |
| 30/12/2026, 21:42 | 03.02 | Đạt mô phỏng 14 triệu hòm. Trận còn dùng bảng GĐ3. |
| 30/12/2026, 21:40 | 03.01 | Đã đối chiếu. Rương 15/30 ô mới là thiết kế. |
| 30/12/2026, 21:39 | 02.08 | Đã đối chiếu 40/40 model. DEV-02 chờ xác minh PBR. |
| 30/12/2026, 21:36 | 02.07 | Đạt 4 thương tích, kiểm thêm choáng và chữa. |
| 30/12/2026, 21:35 | 02.06 | Di chuyển đạt, ảnh dự phòng đổi đúng 9/9 nút. |
| 30/12/2026, 21:31 | 02.06 | PC và thao tác chạm đạt. Ký hiệu chưa ẩn khi tải ảnh. Dừng sau 2 lần sửa. |
| 30/12/2026, 21:25 | 02.05 | 12/12 ca đầu, thân, xuyên và hao giáp đạt. |
| 30/12/2026, 21:24 | 02.04 | M4A1 đạt 12 viên tương ứng 12 vệt. |
| 30/12/2026, 20:43 | 02.03 | M4A1 chọn lại đúng 610 ms. |
| 30/12/2026, 20:41 | 02.02 | Lắp, đổi và tháo đạt 11 mốc. |
| 30/12/2026, 20:37 | 02.01 | 20/20 khẩu đúng tư thế theo cấu hình. |
| 30/12/2026, 20:33 | 01.07 | Codex kiểm đạt theo CX-043. Nhóm 01 đạt 7/7. |
| 30/12/2026, 20:28 | 01.06 | Tuán duyệt, chuyển sang 01.07. |
| 30/12/2026, 20:28 | 01.06 | Kiểm tra hòm và xác. Mở lại giữ đúng phần còn lại, 798/798 Lune đạt. Chờ Tuán duyệt. |
| 30/12/2026, 20:23 | 01.05 | Tuán duyệt, chuyển sang 01.06. |
| 30/12/2026, 20:21 | 01.05-A | CX-040. Đã sửa nhãn và thử lại 19 mốc, 798/798 Lune đạt. Chờ Tuán nghiệm thu. |
| 30/12/2026, 20:17 | 01.05 | 798/798 đạt. Studio PC tái hiện lỗi ảnh sau khi mở lại túi. Chờ duyệt sửa 01.05-A. |
| 30/12/2026, 20:14 | 01.04 | Tuán duyệt, chuyển sang 01.05. |
| 30/12/2026, 20:12 | 01.04 | 48/48 bài liên quan đạt. Đã thử rương, giá, thang máy và nạp lại hồ sơ giả trong Studio. Chờ Tuán duyệt. |
| 30/12/2026, 20:08 | 01.03 | Tuán duyệt, chuyển sang 01.04. |
| 30/12/2026, 20:04 | 01.03 | Thu đúng 3 món, khi đầy chuyển 8 chồng vào hòm, giữ 42 mã đồ riêng. Chờ Tuán duyệt. |
| 30/12/2026, 20:00 | 01.02 | Tuán duyệt, chuyển sang 01.03. |
| 30/12/2026, 19:59 | 01.02 | Play đạt 9/9 ca và 5 lệnh chuyển đồ. Chờ Tuán nghiệm thu. |
| 30/12/2026, 19:57 | 01.01 | Tuán duyệt. Tách DEV-01 và chuyển 01.02. |
| 30/12/2026, 19:55 | 01.01 | Đã sửa 01.01-A. Ba điểm đúng, giữ 137 tiền và 10 UID. Chờ chốt phạm vi kết nối mới. |
| 30/12/2026, 19:52 | 01.01 | Tái hiện lỗi vị trí hai lần. Tuán duyệt sửa và thử lại ba điểm. |
| 30/12/2026, 19:47 | 01.01 | Tuán duyệt phiếu. Bắt đầu thử Studio cục bộ. |
| 30/12/2026, 19:45 | Theo dõi | Mở bảng tiến độ, đối chiếu sổ 97 mục và phiếu 01.01. GitHub main vẫn ở `3d4cbff`. |
| 30/12/2026 | 01.01 | Lập phiếu, chờ duyệt. Chưa có kết quả sau ghép. |
| 30/12/2026 | B, E | Tạo worktree độc lập. StyLua, Selene, Lune, hai bản build và check-places đạt. Xuất 735 khóa dịch. Log tại `build/baseline.txt` và `build/*.log`. |
| 30/12/2026 | A | Kiểm tra 35 worktree, phục hồi thử, mở lại 4 tệp place trong Studio ở chế độ Edit. |

## Lỗi và kiểm tra lại

Các dòng dưới đây khôi phục cả hai lỗi từng nằm lẫn trong nhật ký ngày 30/12. Xem thêm [02.06-A](demos/GD4-tich-hop-02.06.md) về ảnh dự phòng 9/9 nút sau lần sửa Tuán duyệt tại CX-044. Các lỗi từng ca còn ghi trong phiếu tương ứng.

| Mã lỗi | Mục | Mức P0–P3 | Nguyên nhân | Cách sửa | Kết quả thử lại |
|---|---|---|---|---|---|
| 02.04-A | 02.04 | P2 | Bù thời gian trước phát đầu | Đặt lại mốc phát đầu | 12 viên, 12 vệt |
| 02.02-A | 02.02 | P2 | Thẻ cũ làm mới bảng giữa lần bấm | Bỏ chọn trước khi mở | Đạt hai lần mở |
| 01.05-A | 01.05 | P2 tạm | 403 trên bản cục bộ, tên bị ẩn | Cell hiện tên khi ảnh lỗi | Đạt 20/20 ô. Kiểm tra ảnh gốc trên Dev sau |
| 01.01-A | 01.01 | P1 | Vị trí ở CharacterAdded bị ghi đè khi tải nhân vật | Đặt sau LoadCharacterAsync | Đạt 3 điểm, xem phiếu 01.01 |

## Mốc phục hồi

**01/01/2027 · Tổng hợp từ 26/12** · [Bàn giao sau F](../../BACKUP-EXTRACTION/BAN-GIAO-AI-F-15e5fabb.bundle) đến `15e5fabb`. Gói kế tiếp `BAN-GIAO-CODEX-2612-<mã>.bundle` chỉ chứa hồ sơ cập nhật. Xem [chỉ dẫn phục hồi](BAN-GIAO-AI.md#sao-lưu-và-phục-hồi).

**01/01/2027 · Sau F** · [Hướng dẫn và các bản sao](BAN-GIAO-AI.md#sao-lưu-và-phục-hồi). Gói Git Tich-hop-C86-F-e7719542.bundle nối từ d67b55a0 đến e7719542, tiếp theo là gói tài liệu BAN-GIAO-AI-F. Cần giữ LFS và lịch sử nền. Gói mở Studio là 16.04-197d95cc-Base16B.zip.

Chuỗi riêng từ 239a8742 qua 16.04 197d95cc, 17.01 9fbb3fb9, 17.02 47e9700c, 17.03 b590307a, 17.04 b645682b, 17.05 78c643c9, 17.06 e55b0b5c và F e7719542.

31/12 · Bản game 98f47587, gói ../BACKUP-EXTRACTION/Xong/15.03-CX082-98f47587.zip. Chuỗi Git từ 8e800bfe và bản ghi LFS trong gói. Xem [bàn giao](BAN-GIAO-AI.md).

| Ngày | Commit | Phạm vi đã kiểm | Nhóm đã duyệt | Nơi lưu |
|---|---|---|---|---|
| 31/12/2026 | 888a41a | 13.03 | Tách lối rút qua PlayerGui, chờ vé trước khi vào trận và bỏ vòng rút chung PvP | ../BACKUP-EXTRACTION/13.03-888a41a.bundle (cần 482336a) |
| 31/12/2026 | 2b73205 | 13.04 | Hết giờ xử chết và ẩn đồng hồ khi tổng kết | ../BACKUP-EXTRACTION/13.04-2b73205.bundle (cần 888a41a) |
| 31/12/2026 | 0dd43c0 | 13.05 | Chặn sát thương khi gục và bắn đồng đội | ../BACKUP-EXTRACTION/13.05-0dd43c0.bundle (cần 2b73205) |
| 31/12/2026 | 1094852 | 13.06 | Ẩn tên và máu, chấm đỏ mất sau tường, chạy kích hoạt bước chân | ../BACKUP-EXTRACTION/13.06-1094852.bundle (cần 0dd43c0) |
| 31/12/2026 | 53959b7 | 13.07 | Chặn đồng đội lục xác, khác đội mở được hòm một món, tổng kết tách số hạ PvP | ../BACKUP-EXTRACTION/13.07-53959b7.bundle (cần 1094852) |
| 31/12/2026 | 2ed7c2a | 13.08 | Hòm nhận tăng đúng một món, bỏ qua bản ghi 8 ngày và thư gửi lại | ../BACKUP-EXTRACTION/13.08-2ed7c2a.bundle (cần 53959b7) |
| 31/12/2026 | 6d0db2d | 14.01 | F2 mở bốn tab cả hai place, F4 không mở, giữ H chỉnh thanh ghim | ../BACKUP-EXTRACTION/14.01-6d0db2d.bundle (cần 2ed7c2a) |
| 31/12/2026 | de97202 | 14.02 | Cấp đồ, xóa túi giả, thử hai bộ, thả hòm và rút đúng lối riêng cả khi dùng Menu DEV | ../BACKUP-EXTRACTION/14.02-de97202.bundle (cần 6d0db2d) |
| 31/12/2026 | f051fc6 | 14.03 | Từ chối phiên bản cũ, hiện cảnh báo, đối chiếu hai dòng Luau và tắt Override | ../BACKUP-EXTRACTION/14.03-f051fc6.bundle (cần de97202) |
| 31/12/2026 | 8c7f69b2 | 15.03 | CX-071 | ../BACKUP-EXTRACTION/15.03-mobile-ui-8c7f69b2.bundle (cần ee598126) |
| 31/12/2026 | ee598126 | 15.03 | CX-070 | ../BACKUP-EXTRACTION/15.03-font-ee598126.bundle (cần da07fd24) |
| 31/12/2026 | da07fd24 | 15.03 | CX-069 | ../BACKUP-EXTRACTION/15.03-mobile-da07fd24.bundle (cần cdaf4388) |
| 31/12/2026 | cdaf4388 | 15.03 | CX-068 | ../BACKUP-EXTRACTION/15.03-filter-cdaf4388.bundle (cần ec932f26) |
| 31/12/2026 | ec932f26 | 15.03 | CX-067 | ../BACKUP-EXTRACTION/15.03-UI-ec932f26.bundle (cần f13fde79) |
| 31/12/2026 | f13fde79 | 15.03 | CX-066 | ../BACKUP-EXTRACTION/15.03-f13fde79.bundle (cần 08aae0d6) |
| 31/12/2026 | 08aae0d6 | 15.02 | CX-066 | ../BACKUP-EXTRACTION/15.02-08aae0d6.bundle (cần 94aef0eb) |
| 31/12/2026 | 94aef0eb | 15.01 | CX-066 | ../BACKUP-EXTRACTION/15.01-94aef0eb.bundle (cần 7e7b329) |
| 31/12/2026 | 4847133 | 14.04 | 100 hòm cấp 1 cho 95 loại, 281 đơn vị, 0 hòm rỗng. Sát thương M4A1 đổi từ 20 lên 27 | ../BACKUP-EXTRACTION/14.04-4847133.bundle (cần f051fc6) |
| 31/12/2026 | 482336a | 13.02 | Căn cứ | ../BACKUP-EXTRACTION/13.02-482336a.bundle (cần 39d250b) |
| 31/12/2026 | 39d250b | 13.01 | Hàng chờ | ../BACKUP-EXTRACTION/13.01-39d250b.bundle (cần f9ae75e) |
| 31/12/2026 | f9ae75e | 12.08 | Codex kiểm | ../BACKUP-EXTRACTION/12.08-f9ae75e.bundle (cần 1e3ae62) |
| 31/12/2026 | 1e3ae62 | 12.07 | Codex kiểm | ../BACKUP-EXTRACTION/12.07-1e3ae62.bundle (cần 4cc29d4) |
| 31/12/2026 | 4cc29d4 | 12.06 | Codex kiểm | ../BACKUP-EXTRACTION/12.06-4cc29d4.bundle (cần 8c1935e) |
| 31/12/2026 | 8c1935e | 12.05 | Codex kiểm | ../BACKUP-EXTRACTION/12.05-8c1935e.bundle (cần b3785d3) |
| 31/12/2026 | b3785d3 | 12.04 | Codex kiểm | ../BACKUP-EXTRACTION/12.04-b3785d3.bundle (cần 55096ce) |
| 31/12/2026 | 55096ce | 12.03 | Codex kiểm | ../BACKUP-EXTRACTION/12.03-55096ce.bundle (cần a52d698) |
| 31/12/2026 | 7a6f0b9 | 12.02 | 4 ca và tắt | ../BACKUP-EXTRACTION/12.02-7a6f0b9.bundle (cần 96f0e0a) |
| 31/12/2026 | 96f0e0a | 12.01 | 4 hướng | ../BACKUP-EXTRACTION/12.01-96f0e0a.bundle (cần b9fcc2c) |
| 31/12/2026 | b9fcc2c | 11.01–05 | 5/5 cơ chế, GLB chờ | ../BACKUP-EXTRACTION/11-b9fcc2c.bundle (cần dfc64ac và 11-WIP-1fa94b9-lfs.json) |
| 31/12/2026 | dfc64ac | 07.01–03 | 3/3, còn Dev | ../BACKUP-EXTRACTION/07-ad4bcb5.bundle (cần 3d19e91) |
| 31/12/2026 | 3d19e91 | 10.01–08 | 8/8, còn DEV-04 | ../BACKUP-EXTRACTION/10.01-08-3d19e91.bundle (cần bd4888d) |
| 31/12/2026 | f0e022a | 09.01–03 | 3/3, còn DEV-03 | ../BACKUP-EXTRACTION/09.01-03-f0e022a.bundle (cần 8b9f316) |
| 31/12/2026 | be4f366 | 08.03–08.06, CX-053 | 6/6 nhóm 08 | ../BACKUP-EXTRACTION/08.03-06-be4f366.bundle (cần da54f37) |
| 30/12/2026 | `7e72773` | 03.08 | 8/8 nhóm 03 | `../BACKUP-EXTRACTION/03.08-7e72773.bundle` (cần 287c881) |
| 30/12/2026 | `287c881` | 03.07 | 7/8 nhóm 03 | `../BACKUP-EXTRACTION/03.07-287c881.bundle` (cần 5d06a04) |
| 30/12/2026 | `5d06a04` | 03.06 | 6/8 nhóm 03 | `../BACKUP-EXTRACTION/03.06-5d06a04.bundle` (cần 68faaa0) |
| 30/12/2026 | `68faaa0` | 03.05 | 5/8 nhóm 03 | `../BACKUP-EXTRACTION/03.05-68faaa0.bundle` (cần 16130cd) |
| 30/12/2026 | `16130cd` | 03.04 | 4/8 nhóm 03 | `../BACKUP-EXTRACTION/03.04-16130cd.bundle` (cần 55862ac) |
| 30/12/2026 | `55862ac` | 03.03 | 3/8 nhóm 03 | `../BACKUP-EXTRACTION/03.03-55862ac.bundle` (cần c5e6afe) |
| 30/12/2026 | `c5e6afe` | 03.02 | 2/8 nhóm 03 | `../BACKUP-EXTRACTION/03.02-c5e6afe.bundle` (cần 06f2455) |
| 30/12/2026 | `06f2455` | 03.01 | 1/8 nhóm 03 | `../BACKUP-EXTRACTION/03.01-06f2455.bundle` (cần 44d16d7) |
| 30/12/2026 | `44d16d7` | 02.08 | 8/8 nhóm 02 | `../BACKUP-EXTRACTION/02.08-44d16d7.bundle` (cần b76be2a) |
| 30/12/2026 | `b76be2a` | 02.07 | 7/8 nhóm 02 | `../BACKUP-EXTRACTION/02.07-b76be2a.bundle` (cần 8cfadba) |
| 30/12/2026 | `8cfadba` | 02.06 | 6/8 nhóm 02 | `../BACKUP-EXTRACTION/02.06-8cfadba.bundle` (cần b15abc1) |
| 30/12/2026 | `b15abc1` | 02.05 | 5/8 nhóm 02 | `../BACKUP-EXTRACTION/02.05-b15abc1.bundle` (cần 559c872) |
| 30/12/2026 | `559c872` | 02.04 | 4/8 nhóm 02 | `../BACKUP-EXTRACTION/02.04-559c872.bundle` (cần b679a07) |
| 30/12/2026 | `b679a07` | 02.03 | 3/8 nhóm 02 | `../BACKUP-EXTRACTION/02.03-b679a07.bundle` (cần dcc037a) |
| 30/12/2026 | `dcc037a` | 02.02 | 2/8 nhóm 02 | `../BACKUP-EXTRACTION/02.02-dcc037a.bundle` (cần 3ca996e) |
| 30/12/2026 | `3ca996e` | 02.01 | 1/8 nhóm 02 | `../BACKUP-EXTRACTION/02.01-3ca996e.bundle` (cần 6455f93) |
| 30/12/2026 | `6455f93` | 01.07, mốc nhóm 01 | 7/7 | `../BACKUP-EXTRACTION/01.07-6455f93.bundle` (cần 7f385ca) |
| 30/12/2026 | `7f385ca` | 01.06 đã duyệt | 6/7 mục nhóm 01 | `../BACKUP-EXTRACTION/01.06-7f385ca.bundle` (cần e1a3e46) |
| 30/12/2026 | `e1a3e46` | 01.05 đã duyệt | 5/7 mục nhóm 01 | `../BACKUP-EXTRACTION/01.05-e1a3e46.bundle` (cần a81dd6e) |
| 30/12/2026 | `a81dd6e` | 01.04 đã duyệt | 4/7 mục nhóm 01 | `../BACKUP-EXTRACTION/01.04-a81dd6e.bundle` (cần 1e75d58) |
| 30/12/2026 | `1e75d58` | 01.03 đã duyệt | 3/7 mục nhóm 01 | `../BACKUP-EXTRACTION/01.03-1e75d58.bundle` (cần abddeaf) |
| 30/12/2026 | `abddeaf` | 01.02 đã duyệt | 2/7 mục nhóm 01 | `../BACKUP-EXTRACTION/01.02-abddeaf.bundle` (cần b86a518) |
| 30/12/2026 | `b86a518` | 01.01 đã duyệt | 1/7 mục nhóm 01 | Git cục bộ và `../BACKUP-EXTRACTION/01.01-b86a518.bundle` (cần nền 3d4cbff) |
| 30/12/2026 | `3d4cbff` | Nền trước tích hợp và bản sao các worktree | Chưa có | `../BACKUP-EXTRACTION/PRE-INTEGRATION-20261230-1813/` tính từ gốc worktree |

Xem `BAO-CAO.md` và `RESTORE.md` trong thư mục sao lưu. Bản sao trên cùng ổ C vẫn có rủi ro khi hỏng ổ.

## Việc tồn đọng

| Phạm vi | Việc cần xử lý | Khi nào xử lý |
|---|---|---|
| [15.03](demos/GD4-tich-hop-15.03.md) | Đổi ngôn ngữ, chạm, icon, lưu HUD và vào lại | Điện thoại thật |
| [16.02](demos/GD4-tich-hop-16.02.md) | Chưa xác nhận phím F dễ thấy tại quán | Kiểm trên máy người chơi |
| [17.01](demos/GD4-tich-hop-17.01.md) | Tầm nghe và la bàn đã đo. Chờ âm thanh thật và kiểm cảnh báo TexturePack | Dev |
| [DEV-04](tasks/GD4-to-doi-Dev.md) | Ba người và chuyển place thật | Dev riêng |
| [DEV-03](tasks/GD4-giao-dich-Dev.md) | Quán rượu hai người | Dev riêng |
| [DEV-01](tasks/GD4-luu-ben-Dev.md) | Chưa đo lưu bền khi đăng nhập từ kết nối mới | Sau này trên Dev với kho thử riêng |
| DEV-02 · [Súng](demos/GD4-tich-hop-02.08.md) và [icon](demos/GD4-tich-hop-03.06.md) | Quyền PBR, ảnh, atlas, dự phòng và đối chiếu C86 | Dev |
| [DEV-05](tasks/GD5-hom-xac-GLB-Dev.md) · [11.05](demos/GD4-tich-hop-11.05.md) | Hòm Part đạt. GLB Bản 4 chưa thử trong place | Dev cho phép tải tài nguyên |
| Nhóm 12–14 | Kiểm XP, phụ kiện rơi và hoàn đồ liên máy chủ theo phiếu tương ứng | Dev |
| Nhóm 07 | Dấu hai máy và vị trí P07 trên Hồ Marlow, cảm ứng, hủy khi chạy, lăn, bắn | Dev |

## Cách duy trì qua các phiên

1. Khi mở phiên, đọc điểm dừng và phiếu hiện tại. Lấy [sổ 97 mục](tasks/GD4-tich-hop.md) làm nguồn chi tiết. Mỗi lần bắt đầu mục, ghép, phát hiện hoặc sửa lỗi, thử lại, chuyển cổng hay nhận phản hồi, Codex cập nhật phiếu và sổ trước rồi cập nhật bảng này trong cùng bước.
2. Theo CX-043, tính cả mục Codex kiểm đạt theo ủy quyền, ghi riêng số Tuán trực tiếp duyệt. Chia số đã duyệt cho tổng số mục của nhóm hoặc 97, làm tròn đến một chữ số thập phân. Giữ mục hoãn trong mẫu số, ghi riêng số hoãn và lý do. Khi có lỗi hồi quy, mở lại mục, trừ khỏi số đạt và lưu lịch sử duyệt cũ.
3. Khi tạo commit hoặc sao lưu, thêm mốc phục hồi. Khi kết thúc phiên, ghi thời gian, việc đã làm, việc tiếp theo và điều đang chờ. Đối chiếu 17 nhóm, 97 mã duy nhất, thứ tự nhóm, số đã duyệt, số hoãn và trạng thái phiếu với sổ. Cập nhật tóm tắt dự án cùng lần.
