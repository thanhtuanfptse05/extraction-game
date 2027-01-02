# GD5 · Hồ Marlow 2 · Địa hình
**Đã duyệt dựng thử** sau khi Tuán xem [bản vẽ 2D](../../../Ban-2D/Ho-Marlow-2-Dia-hinh/Ho-Marlow-2.html) và xác nhận cách nối với cầu. Tiếp [GD5-marlow-2](GD5-marlow-2.md) ngày 02/01/2027.

> ok giờ dựng bản này lên Roblox Studio vào place Marlow Lake 2 cho tôi chơi thử đi, giữ nguyên map cũ nhé.

Codex làm trên nhánh riêng `codex/tiep-quan-gd5-marlow-2`. Bài map 63f6, kiểm mốc, kiểm thử theo hồ sơ trước và quy trình P1–P6. Thử giả thuyết đường nổi và gò thoải giúp đọc địa hình, bớt đá mà vẫn giữ lối đi. Dùng kit sẵn có. Chỉ dựng trong Marlow Lake 2, game 10788644661, place 78227367823729 của 12054910019. Không đổi sảnh, raid, tài khoản, phần mềm game, place 136080559577270 hay publish. Bản trước có trong lịch sử phiên bản 10.

- Đầu vào là 10 tuyến, 87 gò, 217 vị trí đổi đá. Dùng tools/marlow2, xuất vào build/marlow2, ghi kết quả tại đây và sổ tiến độ. Giữ 922 vị trí gameplay.
- Xem trong Studio, nhấn F5. Kiểm hình chiếu, mặt đường, lề, ngưỡng cửa, hai cầu, số vật, mặt đứng của nhân vật và sự hiện diện của trận chơi. Bàn giao ở Edit sau Play, chỉ Save.

## Giao bản 15

**Marlow Lake 2 đã lưu ở Team Create bản 15.** Mở đúng place 78227367823729 và nhấn F5. Không bật Rojo của Marlow Lake cũ vào place này. Server chọn marlow2, kho thử, không đi qua căn cứ. Studio vẫn ở Edit và chưa Publish. Để quay lại diện mạo cũ của bản thử có thể dùng bản 10 trong lịch sử phiên bản. Bản Hồ Marlow đầu tiên là place 136080559577270, vẫn độc lập.

- Đã dựng 10 tuyến theo mặt cắt 04R. Mức nâng chuẩn 0,4 stud, lề danh định 2,4 stud. Cầu cũ có mặt chạy ở Y −0,01, cao hơn nền −0,11 đúng 0,10 stud. Vuốt khoảng 8 stud phía bờ. Giữ nguyên cả bốn nửa thân cầu. Bốn cửa đã đo về mức nâng 0.
- 87 gò có va chạm. Gò 12 cạnh lấy mẫu ba vành để hợp với các mặt tam giác của nền cũ. Đỉnh chênh dưới 0,001 stud so với bản vẽ. Giữ 131 tảng lớn. 217 tảng đã chuyển hẳn ra khỏi Workspace vào ServerStorage.M2_before_04R và không tham gia va chạm. 92 vị trí nhận mẫu khác, 125 vị trí để thoáng. Cả 4.126 vật có mã, vị trí và hướng khớp phương án. 922 điểm gameplay giữ nguyên.
- Số đo tại build/marlow2/dh/result.json. Tia kiểm dọc tim đường lấy 20.113 mẫu. Đã phát hiện và bù hai nhánh bị hụt khi chia tam giác cùng ba khe làm tròn nhỏ hơn 0,001 stud. Lượt cuối không thiếu điểm nào ngoài các khe ván trên hai cầu cũ. Toàn bộ 87 đỉnh đạt, 642 vị trí vào, rút, lính và quái không đụng vật cản bổ sung trong phép kiểm. Không có vật mới nào trong 72 mẫu va chạm trực tiếp đè lên đồ khác theo phép kiểm khối thực. Cây kiểm riêng bằng khối tán.
- MapCheck theo từng gói trước ba đệm có 132 cảnh báo hộp bao giữa các nửa mặt tam giác, 0 vật lơ lửng. Kiểm tiếp tâm 24.694 mặt bằng tia có 0 mặt chênh quá 0,08 stud. Bốn mảnh lề rất hẹp có dốc cục bộ trên 22°, tổng hình chiếu khoảng 0,05 stud². Chưa thử mọi góc.
- Play một người trên PC vào V2, 100 máu, M4A1, 35 khu. Dời tới đầu mỗi đoạn thử, cho Humanoid đi thật, có bảo vệ lúc đo. Qua hai cầu, đi cắt cả 10 tuyến và qua G49, G50, G53, không cần nhảy. Một điểm cuối ngoài lề Tháp nước chạm bao cát cũ. Đo lại cách đó khoảng 12,4 stud và đi dọc tuyến đều qua. Lượt thử dùng bản ProfileStore dựng tạm từ Rojo để chặn phép dò API, 1 lần dò bị chặn, 0 yêu cầu kho thật từ bản thử. Đã Stop, khôi phục nguyên module ban đầu, kiểm lại 731 ModuleScript, 1 Script và 1 LocalScript. StudioTestNoSave bật, StudioUseRealData và StudioRaidTravel tắt.
- Chưa nghiệm thu điện thoại, tải đông người hay hiệu năng trên máy yếu. Lớp mới có 24.944 khối tĩnh, phần lớn là các mặt tam giác của gò và đường. Ảnh nền minimap cũ vẫn giữ nguyên. Cần Tuán đánh giá cảm giác chạy và độ thoáng.
- 991/991 bài Lune đạt, StyLua, Selene, luau-lsp, hai bản Rojo và check-places đạt. Kho này không có tools/validate. Dọn ba tệp rbxl sinh từ Rojo trong build sau kiểm tra. Không merge, không thay đổi phần chọn bản đồ.
- Ảnh tại build/marlow2/dh trên máy Tuán gồm ChoDoi.jpg, CauBac.jpg, Go50.jpg, TramXangB.jpg, F5.jpg và PlayDuong.jpg.

## Dựng lại trên nền bản 10

Chạy `python tools/marlow2/dia_hinh.py` tại gốc worktree với bản 2D cùng cấp trong Ban-2D/Ho-Marlow-2-Dia-hinh. Gọi hàm trong `tools/marlow2/dia_hinh.luau` ở Edit theo từng gói trong build/marlow2/dh. Gói objects trước, kế đến road00–road17, roadJunction, marks, hills chia theo thứ tự tối đa 7 gò một lần với tên hill00–hill12, rồi seams. Hàm chặn chạy chồng lên bản 15. Chỉ chuyển trạng thái sang Ready sau khi đã kiểm mặt, số vật, di chuyển và gỡ dụng cụ thử.

## Chỉnh màu sau khi xem bản 15

Tuán chỉ định “nối hoặc vẽ lại cả màu sắc xung quanh nữa, các khối cao thì màu nó đậm dần từ nền lên mà ?”. **Đã duyệt** tiếp tục hoàn thiện màu trên địa hình 04R. Giữ nguyên toàn bộ khối va chạm, vị trí và chiều cao đã thử. So chân gò với cỏ thật của ô nền, kiểm độ đậm từ dưới lên và vùng chuyển ở lề, chỉ lưu place 78227367823729.

### Bản 16 · Lưu Team Create, chưa Publish

Lấy mẫu năm điểm trên từng cung chân gò từ đúng tam giác nền trong nen.npz. Dùng bảng màu cỏ và thông của map. Từ chân lên đỉnh có năm mức đậm dần. Tô phần lề theo cỏ, đất hoặc sân tiếp giáp. Không thêm khối, không đổi ánh sáng, vật liệu, vị trí hay va chạm.

- 87 gò, 10.440 mặt gò và 9.229 mặt lề khớp màu xuất ra. Cả 1.044 hướng đều giảm độ sáng theo độ cao khi kiểm giá trị RGB. Màu nhìn thấy còn chịu tác động của nắng và bóng cây.
- Đã so ảnh G49, G50 và lề cầu Bắc. [Kéo để so sánh trên máy Tuán](../../build/marlow2/dh/Mau-go.html). Kết quả đo lại ở Edit khớp bản 15, gồm 20.113 điểm trên tim đường và 87 đỉnh. Chỉ đổi màu nên không chạy lại Play. Lune 991/991, Selene, StyLua và kiểm kiểu hai công cụ đạt. Không phát sinh rbxl.
- Dựng lại bằng `python tools/marlow2/mau_dia_hinh.py` sau khi đã xuất hình. Truyền các gói hill và road trong build/marlow2/dh/color vào hàm trong `tools/marlow2/mau_dia_hinh.luau`. Kiểm trước với apply=false, tô bằng apply=true và so lại bằng apply=false. Chỉ dùng cho lớp Relief04R trên Marlow Lake 2.

## Chỉnh dáng gò sau bản 16
Tuán yêu cầu “sắp xếp hình khối phải kiểu tự nhiên, trông ngẫu nhiên hơn cơ ( như ngọn núi ý chứ hiện tại nhìn nó như kiểu bị làm ra chứ ko phải tự nhiên có ) và giờ vào play test thử xem ở góc nhìn người chơi mấy cái mỏm đất với đường đi nhìn đã tự nhiên chưa, chụp vài góc cho tôi xem”. **Đã duyệt** tiếp tục chỉnh hình trong phạm vi chân gò trên bản vẽ đã duyệt. Giữ độ cao, cách lên màu, hệ thống đường đi và điểm chơi. Đối chiếu các góc qua camera nhân vật và lưu ảnh tại máy.

## Giao bản 19 ngày 02/01/2027

Đã Save Team Create tại 78227367823729, chưa Publish. Mở Marlow Lake 2 và nhấn F5. Không thay đổi Hồ Marlow gốc, bảng raid, kịch bản trận hay các tuyến đường.

- [Ảnh Play trên máy Tuán](../../build/marlow2/dh/Choi-thu-Marlow-2.html) gồm 12 góc, trong đó 6 góc cuối có thanh kéo đối chiếu với bản 16. [Sơ đồ 87 gò](../../build/marlow2/dh/Dang-go.html) và [số đo gốc](../../build/marlow2/dh/play19.json) lưu cùng thư mục. Chụp trong Client bằng camera trò chơi, dời nhân vật và xoay hướng nhìn để so cùng chỗ. Ở góc thấp, thay đổi dễ nhìn nhất khi nhìn xiên qua sườn gò. Lề đường đất còn đều và mặt cát gần G18 còn thấy ranh tam giác.
- Đã đổi 87 đỉnh giữa và các vành đồng tâm thành sống gãy, vai phụ, chỗ lõm và sườn dài ngắn khác nhau. Giữ chiều cao 2–3,2 stud, dốc nhất 17,591°. Sáu gò giao cát lấy màu tại mép cát, giữ màu cỏ đậm dần phía trên. Dùng 9.900 nêm, giảm 540. Đã đối chiếu đủ vị trí, kích thước, hướng và màu với dữ liệu dựng.
- MapCheck theo nhóm báo 87 cặp hộp bao chồng và 72 cảnh báo thiếu đỡ dưới nêm. Đo bổ sung trên mặt thực cho thấy 87 hình chiếu liền, không có lỗ hay tam giác lấn nhau, biên ngoài chạm nền. Tia tại 9.900 tâm mặt và 29.700 điểm sát cạnh đều trúng, sai số sát cạnh lớn nhất 0,024 stud. Đủ 87 đỉnh và 20.113 mẫu tim đường. Hộp bao gặp lề hoặc đường đất ở hai chỗ lính, kiểm lại bằng GetPartsInPart thì cả 642 điểm xuất hiện đều không vướng lớp địa hình.
- Play PC một người với kho thử. Qua G49, G50, G53, G18, G64, một đường đất, một đường nhựa và hai cầu. Không nhảy, không ghi nhận khung hình mất sàn trên các đoạn đã qua. Ở G64, lần đầu đặt nhân vật bên kia vách Collision.Bank cũ tại X=1797,18 nên bị chặn. Đi từ phía trong vách ở X=1793,1 qua đỉnh thì qua được. Chưa thử máy yếu hay điện thoại.
- Đã Stop và phục hồi nguyên ProfileStore, 0 lần truy cập kho thật từ mô-đun thử. Đủ 731 ModuleScript, 1 Script, 1 LocalScript. Xóa nhóm gò tạm, giữ nguyên 217 khối dự phòng cũ. Không phát sinh rbxl. Lune 991/991, Selene, StyLua và kiểm kiểu công cụ đạt. Kho này không có tools/validate.
- Dựng lại từ trạng thái bản 16 và dữ liệu đã xuất của dia_hinh.py. Chạy `python tools/marlow2/go_tu_nhien.py` với NumPy, SciPy, Shapely và tệp go.json bên cạnh bản vẽ. Hàm trong `tools/marlow2/go_tu_nhien.luau` nhận start, lần lượt hill00 đến hill12 với mỗi gói 7 dòng organic.json (gói cuối 3 dòng), kiểm trước khi gọi finish. Hills17 là tên đánh dấu nội bộ của lớp gò. Phiên bản lưu cuối trên Roblox là 19.
