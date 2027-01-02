# Phiếu demo GĐ4: Balo khi đeo, súng sau lưng, băng tập ở trường bắn

- **Mã task:** GĐ4-BALO-SUNG
- **Người làm:** Claude (luồng "Sửa lỗi và cải thiện game")
- **Nhánh:** `claude/project-thread-p7oh2x`
- **Bản thiết kế đã duyệt:** [súng ép sát, kiểu A](../design/GD4/balo-sung/sung-sau-lung-ep-sat.png), [balo cùng giáp](../design/GD4/balo-sung/balo-cung-giap.png), [21 balo khi đeo](../design/GD4/balo-sung/balo-khi-deo.png); model balo duyệt ở D-121, D-122
- **Trạng thái:** Đã duyệt. Tuán 02/01/2027, 10:47: “model balo khi đeo chưa có”, “khi đeo súng ra sau lưng thì vị trí đặt rồi là các thứ của nó chưa được ổn”, “vẫn bán súng được ngoài trường bắn […] có thể nạp đạn vô hạn, và sau khi ra khỏi thì số đạn trong băng giống với lúc vào”. 10:55: “kiểu A, nhưng mà nó phải xếp sát vào cơ”. 11:00, thẻ chọn: “Tải lên và cấp quyền” cho 21 balo.

## Mục tiêu
Nhìn nhân vật từ sau lưng thấy đúng balo đang đeo và súng ôm sát người. Tập bắn thoải mái mà không mất viên đạn nào.

## Luật (D-214, D-215, D-216)

| Lúc nào | Điều gì xảy ra |
|---|---|
| Ở căn cứ, ngoài khu tập bắn | Không tài khoản nào cầm hay bắn được súng, kể cả tài khoản dev. Súng thử lấy từ bảng chỉnh súng của dev vẫn cầm được mọi chỗ. |
| Bước vào khu | Mỗi khẩu có băng tập riêng, đầy đạn, đúng loại đạn đang nạp. Băng thật được cất nguyên. |
| Bắn trong khu | Băng tập vơi dần như thật. Hết thì nạp, dự trữ ghi ∞, không lấy đạn trong túi. |
| Đổi loại đạn trong khu | Chỉ đổi ở băng tập. |
| Ra khỏi khu, chết, hay thoát game | Băng tập bỏ đi. Súng có đúng số đạn và loại đạn như lúc vào. |
| Không balo | Hai súng bắt chéo, nòng chúc xuống, áp sát lưng hoặc tấm lưng của giáp. Khẩu thứ hai lún nửa bề dày vào khẩu thứ nhất (Tuán 11:27: “kiểu xuyên qua 1 nửa ý, để vẫn mang cảm giác súng trước chồng lên súng sau nhưng mà ko bị xa lưng quá”). |
| Có balo | Súng dựng đứng kẹp sát hai bên túi, nòng chúc xuống. Giáp ẩn tấm lưng. |
| Ngồi xổm, ngồi ghế | Súng dài tự nâng lên để nòng không cắm đất, không xuyên ghế; đứng dậy thì về chỗ cũ. |
| Súng sau lưng có phụ kiện | Hiện đúng phụ kiện đang lắp. |

Ở căn cứ, phím xem súng cũng chỉ dùng được khi cầm súng, nên chỉ xem được trong khu tập bắn.

## Cách làm
- Nguyên nhân gốc của lỗi trường bắn: `WeaponService.devPractice` cho tài khoản dev và chủ game cầm súng mọi chỗ ở căn cứ và trừ đạn thật. Đã bỏ. Băng tập: `Util/Range.practice`, giữ trong `WeaponService`, không ghi vào túi đồ.
- Súng sau lưng: `Util/GearVisual` đo thân súng (bỏ qua tay kéo, thước ngắm, băng đạn) rồi ép mặt súng vào lưng. Nguyên nhân gốc của lỗi hở: bản cũ đẩy súng ra sau bằng cả bề dày balo và đặt theo chỗ cầm, không theo cỡ từng khẩu.
- Balo: `tools/models/balo/dong_goi.py` đóng gói, `tools/models/tai_len.py` tải lên, `tools/models/ghi_danh_muc.py` ghi danh mục.

## Cách xem (Tuán tự làm)
1. Vào căn cứ, đeo balo và hai súng, xoay camera ra sau lưng. Thử không giáp, giáp nhẹ, giáp nặng.
2. Đổi vài balo khác cấp: mỗi cái một hình riêng.
3. Ngoài trường bắn bấm phím súng: súng không ra tay.
4. Ghi lại số đạn trong băng, vào trường bắn, bắn hết băng, nạp vài lần, rồi đi ra. Số đạn trong băng và trong túi như lúc vào.

## Kết quả chạy thử (02/01/2027)

Bản căn cứ cục bộ, kho giả, ở commit 9df7552d:

- Trường bắn: ngoài khu bấm 1, 2 súng không ra tay. Trong khu băng M4A1 30 viên, bắn hết rồi nạp lại hai lần, đổi loại đạn được. Ra khỏi khu, M4A1 vẫn 17 viên, Glock 5 viên, đạn trong túi không đổi. Ra vào khu bằng dịch chuyển, chưa đi bộ qua cửa.
- 21/21 balo là model thật, đủ hai mảnh và ảnh màu, không quay ngược.
- Súng: khẩu thứ nhất lún 0,04 stud vào lưng hoặc giáp, đúng mức đặt. Có balo thì cả hai khẩu áp lưng. Không balo, khẩu thứ hai cách lưng khoảng 0,24 stud vì nằm trên khẩu thứ nhất; sửa cho lún một nửa, đo lại còn 0,15 (M4A1 và AWM) và 0,13 (AK-47 và Glock), không thấy nhấp nháy trong ảnh tĩnh.
- Chạy: tay chạm nhẹ vào súng ở 6 đến 15% số mẫu, sâu nhất 0,3 stud. Lăn: không chạm.
- Lỗi tìm thấy: ngồi xổm và ngồi ghế thì nòng súng dài cắm xuống đất, xuyên ghế. Đã sửa và thử lại lúc đeo balo: nòng cao hơn mặt đường và mặt ghế 0,06 đến 0,33 stud, đổi đồ lúc đang ngồi vẫn đúng, đứng dậy về đúng chỗ cũ. Không balo thì nòng còn lún 0,2 đến 0,3 stud vì súng nằm nghiêng; đã sửa tiếp (tính theo mép trên của nòng) và thử lại: mọi trường hợp nòng cao hơn mặt đường và mặt ghế từ 0,13 stud trở lên.
- Còn lại: ngồi ghế có tựa mà không đeo balo thì súng sau lưng xuyên qua tựa ghế.

## Tiêu chí đạt
- [ ] 21 balo hiện đúng model, không khối xám
- [ ] Súng không hở khỏi lưng, giáp hoặc túi
- [ ] Ngoài trường bắn không cầm được súng; ra khỏi khu thì đạn y như lúc vào
- [ ] Output Studio không có dòng đỏ mới
- [ ] CI xanh
