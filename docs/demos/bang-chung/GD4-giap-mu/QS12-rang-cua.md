# QS12 · Răng cưa trên giáp và mũ trong Play

Thử ngày 01/01/2027 trên PC, trong bản Base cục bộ của [QS12](QS12.md). Giữ bộ cấp 7 nặng và sơn lì A. Đã dừng Play và trả cài đặt đồ họa về Automatic. Phiên này chỉ đo hình ảnh. Chưa thử Roblox Player độc lập hoặc điện thoại.

## Viền mũ và giáp

![Mũ ở Level01 và Level21 trong Studio, phóng 2 lần](qs12-mu-do-hoa.png)

Giữ cố định nhân vật trưng bày R15, góc nhìn 14° và ảnh chụp 1360 × 685. Đổi QualityLevel khi Play với EnableFRM bật. Đo riêng hai đoạn thẳng trên viền vàng ở mặt trước. Giá trị dưới đây là độ lệch chuẩn của vị trí mép so với đường thẳng khớp tốt nhất, đơn vị điểm ảnh. Số càng nhỏ thì mép càng đều.

| Mức trong Studio | Ngực | Vai |
|---|---:|---:|
| Tự động, lần đầu | 0,227 | 0,196 |
| Level01 | 0,222 | 0,207 |
| Level16 | 0,230 | 0,194 |
| Level17 | 0,141 | 0,078 |
| Level18 | 0,090 | 0,064 |
| Level21 | 0,091 | 0,066 |
| Tự động, lần sau | 0,085 | 0,066 |

Với mỗi cột ảnh, ước lượng vị trí chuyển màu từ nền tối sang vàng bằng kênh đỏ trong cửa sổ 5 điểm ảnh, chuẩn hóa theo màu ở hai phía. Đo x từ 632 đến 700 ở ngực và từ 402 đến 441 ở vai. JPEG của Studio, ánh sáng và bóng có thể làm thay đổi số đo. Kết quả chỉ dùng để so các ảnh này. Hai lần tự động cho kết quả khác nhau. Ở góc chơi, đã kiểm thêm bằng nhân vật mặc bộ 12 trong Base, FOV 65°, camera cách 4 stud, lệch phải 1,25 stud, cúi 10°.

Roblox cho biết hiệu ứng ở từng mức thay đổi theo thiết bị. Thang 1–10 của người chơi khác với 21 mức Studio. [QualityLevel](https://create.roblox.com/docs/reference/engine/enums/QualityLevel) · [SavedQualitySetting](https://create.roblox.com/docs/reference/engine/enums/SavedQualitySetting) · [Chỉnh đồ họa khi chơi](https://en.help.roblox.com/hc/en-us/articles/203314310-Graphics-Quality).

Camera báo 1088 × 548 theo đơn vị giao diện. Chênh lệch với kích thước ảnh chưa cho biết GPU có phóng ảnh hay không. [Camera.ViewportSize](https://create.roblox.com/docs/reference/engine/classes/Camera#ViewportSize).

## Vạch trang trí mảnh

![Hai tấm thử nhỏ ở Level01, phóng 4 lần](qs12-vach-thu.png)

Thử riêng trên hai tấm vuông 2 stud với ba nét cùng màu, góc nghiêng và bề rộng 0,056, 0,033 và 0,012 stud. Bên trái dùng mặt lưới nổi 0,004 stud. Bên phải dùng ảnh màu 256 × 256 có chuyển màu ở biên. Ở góc 36° mỗi tấm rộng khoảng 117 điểm ảnh. Với Level01, nét mảnh nhất bên trái có 27 trong 87 cột nằm dưới ngưỡng sáng đã chọn, bên phải có 0. Đo trên đoạn giữa vạch, lấy cực đại kênh đỏ gần đường tâm, ngưỡng 65/255. Vạch in liền hơn và mềm hơn khi nhìn gần. Đây là mẫu thử kỹ thuật, chưa thay vạch trên giáp.

Ưu tiên thử đưa vân chéo ở tấm ngực và lưng lên ảnh màu với vùng UV riêng, giữ mép vát, khóa, viền chịu lực và hình khối mũ. So lại khi đi và xoay camera, cả ở mức thấp lẫn cao. Kiểm độ rõ của nét in khi Roblox giảm độ phân giải theo tài nguyên máy. [Texture streaming](https://create.roblox.com/docs/parts/textures-decals).

Trang xem cục bộ nằm tại `build/giap-7-cap/thu-khu-rang-cua/So-sanh-khu-rang-cua.html`. Ảnh JPEG, `measure.py` và `measure.txt` ở cùng thư mục.
