# Phiếu demo GD4-sua-loi-02-01: sửa các lỗi còn mở

- **Mã task:** GD4-sua-loi-02-01
- **Người làm:** Claude
- **Nhánh:** `claude/project-thread-p7oh2x`
- **Bản thiết kế đã duyệt:** không vẽ mới. Sửa cho đúng [GD4-nang-phong-sua-giap](../design/GD4/GD4-nang-phong-sua-giap-ban-ve.png), D-212 và D-215.
- **Trạng thái:** Tuán giao trực tiếp 02/01/2027 14:07: “đăng rồi đấy, xem còn gì sửa hết di”

## Mục tiêu
Sửa các lỗi đang ghi ở `docs/TIEN-DO.md` và các lỗi thấy khi thử hai bản vừa lên game (căn cứ v176, trận v90).

## Đã sửa

| Lỗi | Nguyên nhân gốc | Cách sửa |
|---|---|---|
| Vỏ đạn rơi không có tiếng | Chờ `Touched`, mà khối trong map tắt `CanTouch` | Dò bằng tia theo đường rơi của vỏ (`GunEffects.case`) |
| Ngồi ghế không đeo balo, súng xuyên tựa ghế | Súng chéo sát lưng, tựa ghế cũng ở đó | Ngồi ghế thì ẩn súng sau lưng, đứng dậy hiện lại. **TẠM**, chờ Tuán xem |
| Inspect súng, người cầm thấy tay trơn không áo | Chỉ nhận sáu mã lưới tay cũ; thân R15 chuẩn hiện nay dùng mã khác | Chép đúng lưới tay của nhân vật, mã nào cũng được, miễn có điểm khớp |
| Inspect súng, người ngoài thấy băng đạn hở khỏi tay (dáng gầy) | Độ cao đặt băng là số cố định | Lấy theo bề dày bàn tay |
| Lưng sát tường rồi Inspect: súng mờ, tay không mờ | Mức mờ của camera còn giữ trên súng | Lúc khoe súng luôn vẽ rõ |
| AUG thay đạn lúc hết đạn: không thấy băng rỗng rơi | Băng rỗng là lưới thứ hai, không nằm trên khẩu nên bị bỏ qua | `GunLoadout.spare` lấy bản hết đạn của băng đang lắp |
| Thay đạn và bắn khô: băng rời hiện lệch khỏi súng (AUG 1 stud, M4A1 2,1 stud; có từ 31/12, mọi khẩu có băng rời) | Chỗ đặt vật rời thiếu chỗ lắp của mảnh trên súng | Cộng chỗ lắp của mảnh (`GunMotion.makeLoose`) |
| AUG bắn khô: băng rỗng nằm chéo 0,1 giây đầu | Súng còn đang chuyển dáng mà băng đã đặt theo chỗ cuối của dáng | Trong lúc chuyển dáng, vật rời đi theo súng (`GunMotion.apply`, `riding`) |
| Người ngoài nhìn Inspect: AK-47, RPK và vài khẩu dài áp vào ngực tới 0,36 stud | Tay phải rời tay cầm đi kéo khóa nòng thì cả khẩu lùi theo tay; góc xoay của hoạt ảnh cũng đưa báng vào người | Súng chỉ nhích theo tay một đoạn, và bớt góc xoay khi phần sau súng gần ngực (`InspectHold`) |
| Căn cứ: khe 1,45 stud cạnh cầu thang và khe ngang trên tường ở hai buồng thang | Khối va chạm và lưới tường thiếu hai dải đó | Thêm khối bít mỗi bên (`tools/base16/build.luau`) |
| Xây dựng trên PC: lời báo đè thẻ phòng | Báo luôn nằm góc trên trái | Trong chế độ này báo nằm cạnh cột (`Toast.setLeft`) |
| Xây dựng, cửa sổ 1100 × 600: khung chọn món che 2 ô | Phòng nằm giữa phần còn lại, không tính khung góc phải | Đẩy phòng sang trái vừa đủ (`Util/RoomView`) |
| Thẻ Sửa trên điện thoại: số cấp cao 6 điểm | Cả cửa sổ bị thu nhỏ | Ô số cấp to gấp 1,8 ở bản điện thoại |

## Không làm trong task này
- Hòm chạm tường ở Hồ Marlow: map đang được thiết kế lại.
- Mua bán, chế tạo cho game chính và lệnh khóa người gian lận: để tới lúc phát hành.
- Trạm rửa giày lệch 0,14 stud: không thấy được khi chơi, không đụng vào map đang chạy.

## Cách xem (Tuán tự làm)
1. Vào căn cứ, tới trường bắn, bắn vài phát: nghe vỏ đạn chạm đất.
2. Bỏ balo, đeo một súng dài sau lưng, ngồi ghế quán rượu: súng ẩn; đứng dậy: súng hiện lại.
3. Trong trường bắn bấm I: hai tay có tay áo như nhân vật.
4. Lấy AUG, bắn hết băng rồi thay đạn: thấy băng rỗng rơi.
5. Vào phòng riêng, mở Xây dựng, chọn một món: không ô sàn nào bị khung bên phải che.

## Kết quả thử Studio (02/01/2027)
Bốn lượt trên tệp cục bộ, một người chơi, kho giả; góc người ngoài nhìn là bản sao nhân vật.

- Vỏ đạn: 30 phát đủ 30 lần gọi tiếng, 0,20 đến 0,25 giây sau khi văng. Chưa nghe được tiếng thật ở tệp cục bộ.
- Ngồi ghế: mọi mảnh súng ẩn, kính ngắm cũng ẩn; đứng dậy trả đúng như cũ.
- Băng rời lúc tháo: lệch 0,01 đến 0,12 stud ở mười khẩu đã đo (trước khi sửa 1 đến 2 stud).
- AUG bắn khô: băng rỗng lệch tối đa 0,09 stud, không còn lúc nào nằm chéo.
- Người ngoại cảnh (PR 211): hiện đủ ở chợ và trước cửa hầm, tối đa 40 người một lúc.
- Người ngoài nhìn Inspect: AK-47, RPK, Kar98k, AUG, M249 không còn mảnh nào chìm vào ngực; MP5 chạm 0,06 stud ở khung đầu. Góc nòng đổi tối đa 10° mỗi 1/30 giây.
- Xây dựng ở 1100 × 600 và 1280 × 720: không ô nào bị che, lời báo nằm cạnh cột.
- Hai buồng thang: đi được hết, sáu khe đã kín, màu khớp tường.
- Output không có dòng đỏ của game.

Chưa thử: hai người chơi thật, điện thoại thật, nghe tiếng cùng hình.

## Tiêu chí đạt
- [x] Test Lune, kiểm kiểu, stylua
- [x] Thử Studio đủ các mục trên
- [x] Output Studio không có dòng đỏ mới
- [x] CI xanh
