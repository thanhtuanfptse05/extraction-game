# 15.03 · Hiệu chỉnh sau khi xem UI

Codex · codex/tiep-quan-gd4-tich-hop · [Sổ](../tasks/GD4-tich-hop.md) · [Yêu cầu CX-067](../design/quyet-dinh-moi.md)

Đã duyệt [khung C](bang-chung/GD4-15.01/ShopB.jpg) và [nút chọn nhóm](bang-chung/GD4-15.01/DevBase.jpg) theo CX-066. Dùng lại các thành phần này trong phạm vi chỉnh UI theo yêu cầu tiếp theo. Nền f13fde79.

- Bỏ nền và viền ngoài cụm trạng thái. Giữ chữ và từng thanh chỉ số.
- Giữ bố cục ba cột. Đặt nút danh mục và lọc ở hàng chuyển trang. Danh sách mở trong khay hàng, không che chi tiết và giỏ. Chọn loại, bậc, thứ tự giá. Giữ giỏ khi đổi bộ lọc.
- Đồng bộ Trade, chọn vật phẩm, DEV, quầy mua và bán với mẫu chung. Không sửa giao dịch phía máy chủ, không publish.
- Phạm vi src/Client/UI, src/Shared/Util, src/Shared/Localization, tests và sổ. Thử Studio bản sao Base và Raid, kiểm tiền, chuyển trang và đổi quầy.

## Kết quả CX-067 · 31/12/2026

- Studio cục bộ, dữ liệu thử. Raid hiện các thanh chỉ số không nền chung. Base mở DEV, quầy và bàn giao dịch trong quán rượu.
- Lọc Rifles còn 4 khẩu, sắp giá vẫn giữ Glock trong giỏ. Đổi sang phụ kiện, mua cùng kính ngắm hết 380 B, ví từ 1.950 còn 1.570 B.
- Lượt riêng có 9 món Boosters. Mua thuốc và giáp hết 320 B. Đưa thuốc cùng 100 B lên bàn, kiểm phí 5 B mỗi bên rồi hủy và nhận lại đồ. Bán thuốc cho NPC được 95 B, ví tăng từ 1.630 lên 1.725 B.
- iPhone 17 Pro giả lập, Equipment có 51 món. Helmets và Tier 2 còn Forest scout helmet giá 130 B. Đã trả giả lập về mặc định.
- 907/907 bài Lune trong 113 tệp, StyLua và Selene đạt. Rojo Base và Raid có 63 dịch vụ mỗi bản, 1.768 khóa dịch. Chờ máy thật và giao dịch hai người. Chưa publish.

[Boosters](bang-chung/GD4-15.03-UI/Boosters.jpg) · [Dev](bang-chung/GD4-15.03-UI/Dev.jpg) · [FilterPrice](bang-chung/GD4-15.03-UI/FilterPrice.jpg) · [GearTouch](bang-chung/GD4-15.03-UI/GearTouch.jpg) · [Guns](bang-chung/GD4-15.03-UI/Guns.jpg) · [HelmetTouch](bang-chung/GD4-15.03-UI/HelmetTouch.jpg) · [HudClear](bang-chung/GD4-15.03-UI/HudClear.jpg) · [Trade](bang-chung/GD4-15.03-UI/Trade.jpg) · [TradePick](bang-chung/GD4-15.03-UI/TradePick.jpg)

## CX-068 · Hiệu chỉnh mẫu C theo CX-043 và CX-066

Codex · ec932f26 · tiếp tục trong phạm vi quầy chung. Bài học UI 352c, 63da, 76fc, a344, effc, f82d, 4a53 và test 3b5a, 749b, e358, 744e, a69f, d3ff. Core không có bài mở.

- PC giữ [bố cục ba cột](bang-chung/GD4-15.03-UI/Guns.jpg). Trang ở đầu cột hàng, một thanh chọn nhóm, loại, bậc, giá và đặt lại. Mở thêm tối đa một hàng lựa chọn. Lưới và giá luôn ở dưới, chọn là lọc ngay.
- Màn hẹp giữ cột hàng, dùng cùng vị trí bên phải cho chi tiết hoặc giỏ. Nút Cart / Giỏ mua và Details / Chi tiết chuyển qua lại. Tăng vùng chạm, giữ nút đóng, kiểm giá, hàng khóa, thông báo, số lượng và xác nhận. Thử Studio với kho giả. Không đổi giá hoặc luật máy chủ.

### Kiểm tra CX-068

- Tham khảo cách chọn nhóm của [Pokémon GO](https://niantic.helpshift.com/hc/en/6-pokemon-go/faq/2800-tagging-your-pokemon-inventory/), ưu tiên lựa chọn của [Brawl Stars](https://supercell.com/brawlstars/en/blog/release-notes/release-notes-ranked-rework-lumi-finx-2/) và các chiều lọc đồ của [RAID](https://raid-support.plarium.com/hc/en-us/articles/360014658840-Guide-Multi-Battle). [Android](https://developer.android.com/codelabs/starting-android-accessibility) dùng dp, số đo Studio là đơn vị Roblox.
- Studio Base kho giả. Mở lựa chọn vẫn còn 12 ô PC hoặc 8 ô điện thoại. Chọn Rifles còn 4 món. Price đổi tăng, giảm, mặc định. Không cần Show items. Giỏ giữ kính 150 B khi chuyển sang súng. Mua cùng AK-47 hết 730 B, còn 1.220 B.
- iPhone 7 và 17 Pro giả lập ngang. Nút lọc cao lần lượt 48,55 và 49,48 trong Studio. Đổi Attachments thành Parts trên màn nhỏ. Thử gỡ kính khỏi giỏ, lọc mũ cấp 2, mua thuốc 190 B và bán 95 B, còn 1.855 B ở lượt mới.
- Kiểm tra khóa dịch phát hiện hai tiền tố ghép chuỗi. Đã đổi sang nội suy và chạy lại 908/908, 113 tệp. StyLua, Selene và hai bản build đạt, 63 dịch vụ mỗi bản, 1.771 khóa. Xóa bản sao QA, trả Studio về mặc định. Chưa đo trên máy thật. Không publish.

[PCOpen](bang-chung/GD4-15.03-UI/PCOpen.jpg) [PCRifles](bang-chung/GD4-15.03-UI/PCRifles.jpg) [Phone17](bang-chung/GD4-15.03-UI/Phone17.jpg) [TwoItems](bang-chung/GD4-15.03-UI/TwoItems.jpg) [PhoneParts](bang-chung/GD4-15.03-UI/PhoneParts.jpg) [Helmet7](bang-chung/GD4-15.03-UI/Helmet7.jpg) [Med7](bang-chung/GD4-15.03-UI/Med7.jpg) [Sell7](bang-chung/GD4-15.03-UI/Sell7.jpg)

## CX-069 · Phân cấp nút quầy mobile

Codex · nền cdaf4388 · chỉnh mẫu C theo CX-043, CX-066 và ảnh đánh dấu trên [bản trước](bang-chung/GD4-15.03-UI/Phone17.jpg). Tiếp tục phạm vi quầy, bổ sung tùy chọn vùng chạm trong UIComponents. Giữ PC, giao dịch và bản dịch.

- Tiêu đề chừa khoảng trống dưới rãnh. Hàng chính cao 44, hàng con 34, hành động chính 46. Vùng bấm cao 46–52 đơn vị thiết kế. Áp dụng cả mua và bán.
- Giữ vị trí ảnh xem trước khi có thông báo. Dành phần trống cho lưới. So trên iPhone 7 và 17 Pro giả lập, thử mua bán và kiểm PC.

### Kiểm tra CX-069

| Studio ngang | Nút chính / vùng chạm | Nút con / vùng chạm | Nút đầu khung / vùng chạm |
| --- | --- | --- | --- |
| iPhone 7 | 41 / 47 | 32 / 43 | 37 / 49 |
| iPhone 17 Pro | 42 / 48 | 32 / 44 | 38 / 49 |

Đo AbsoluteSize.Y làm tròn trong Studio. Bấm cao hơn tâm Rifles 19 đơn vị trên iPhone 7 vẫn chọn đúng. Khi xuất hiện Trade complete, ảnh giữ nguyên vị trí Y 91 và chiều cao 56. Mua Glock 17 hết 230 B, bán 115 B, ví từ 1.950 còn 1.835 B. PC dùng nút cũ. Đã trả giả lập về mặc định, dọn QA69Base. Lune 908/908, StyLua và Selene đạt, hai place 63 dịch vụ, 1.771 khóa. Chưa kiểm máy thật, chưa publish.

[Buttons17](bang-chung/GD4-15.03-UI/Buttons17.jpg) · [Buttons7](bang-chung/GD4-15.03-UI/Buttons7.jpg) · [Edge7](bang-chung/GD4-15.03-UI/Edge7.jpg) · [Confirm7](bang-chung/GD4-15.03-UI/Confirm7.jpg) · [Sale69](bang-chung/GD4-15.03-UI/Sale69.jpg) · [PC69](bang-chung/GD4-15.03-UI/PC69.jpg)

## CX-070 · Đồng bộ kiểu chữ và xem súng trước khi mua

Codex · nền da07fd24 · giữ mẫu C và hai cỡ bố cục CX-069. Theo CX-043 và yêu cầu CX-070, phạm vi phần chữ trong src/Client, quầy chung, chuỗi EN/VI và kiểm thử. Dùng Builder Sans cho các màn hình game, giữ phân cấp bằng kích thước và độ đậm. [Ảnh gốc](bang-chung/GD4-15.03-UI/Buttons17.jpg).

Bên phải ảnh súng hiện bảng Damage, RPM, Magazine khi chọn súng. Với súng chỉ mua từng khẩu, thay nút số lượng vô hiệu bằng hướng dẫn. Giỏ và khay bán hiện ảnh cạnh tên, số lượng, tiền và nút bỏ món. Thử PC và hai điện thoại giả lập, kho giả.

### Kiểm tra CX-070

Studio cục bộ, PlaceId 0, kho giả. Phát hiện VersionLabel dùng Montserrat và đè lên bảng chỉ số. Đổi sang Builder Sans, đưa xuống dưới quầy. Quét TextLabel, TextBox và TextButton có chữ trong PlayerGui trừ Chat của Roblox. Không gặp họ chữ khác trong mẫu Base PC 270, giỏ mobile 254, Raid 216. Các trạng thái chưa mở và máy thật chưa đo.

iPhone 17 Pro giả lập mở quầy với Cart (0), Glock 17 hiện 14 / 380 / 17. iPhone 7 chọn AK-47 hiện 25 / 420 / 30. Giỏ có ảnh Glock và AK. Gỡ Glock, thêm kính, tổng 730 B, ví 1.950 còn 1.220 B. Khay bán hiện ảnh AK, giá 290 B, thử gỡ. Trả giả lập về mặc định, xóa bản sao. Đạt 909/909 bài Lune, StyLua và Selene, 63 dịch vụ mỗi place, 1.776 khóa dịch. Chưa publish.

[Open17](bang-chung/GD4-15.03-UI/Open17.jpg) · [Icons17](bang-chung/GD4-15.03-UI/Icons17.jpg) · [Details7](bang-chung/GD4-15.03-UI/Details7.jpg) · [Icons7](bang-chung/GD4-15.03-UI/Icons7.jpg) · [Tray17](bang-chung/GD4-15.03-UI/Tray17.jpg) · [DetailsPC](bang-chung/GD4-15.03-UI/DetailsPC.jpg) · [FontsRaid](bang-chung/GD4-15.03-UI/FontsRaid.jpg)

## CX-071 · Căn giữa và đồng bộ mobile

Codex · nền ee598126 · tiếp tục khung C CX-066 và [phân cấp nút CX-069](bang-chung/GD4-15.03-UI/Buttons17.jpg) theo CX-043. Phạm vi giao diện client và kiểm thử. Nút dùng chung căn chữ giữa toàn bộ chiều cao, giữ vùng chạm. Kho cùng khung với túi và trang bị, tiêu đề cố định. Đặt nút đóng ngoài lưới. Trade ưu tiên hai cột, các ô và tiền không chồng nhau. Menu Dev giữ hàng chính lớn hơn nhóm con. Kiểm Studio cục bộ, kho giả. Không đổi logic giao dịch.

### Kiểm tra CX-071

- Base và Raid cục bộ, PlaceId 0, bốn chỗ truy cập kho bị chặn, không lưu thật. iPhone 7 và iPhone 17 Pro giả lập ngang, kiểm thêm kho PC.
- Chín nhãn nút quầy cùng tâm với vùng nút ở trạng thái nghỉ, sai lệch đo được 0 trên hai trục. Giữ vùng chạm tách khỏi mặt nút. Kiểm nhóm chính, nhóm con và Quick tests trong Dev.
- Túi và kho dùng khung cùng mẫu. Kho cuộn độc lập giữa tiêu đề và vùng xóa. Kéo món y tế sang kho rồi về, số ô kho 0 → 1 → 0. Thử kéo Gun 2 lúc balo trống không thay đổi, chưa xác nhận có món thật ở ô đó.
- Trade giữ khung mobile sau khi dùng phím. Thử bấm +100 sau mở, chọn Glock 17 và hủy. Không kiểm giao dịch hai người thật. Chỉnh Settings, bảng nhiệm vụ, nhật ký và phòng khám, kiểm nút đóng và giới hạn màn hình. Có kiểm HUD và túi Raid. Chưa kiểm mọi trạng thái, ngôn ngữ và kích cỡ thiết bị.
- Lune 909/909, 113 tệp. StyLua và Selene đạt. Base và Raid đúng vai, 63 dịch vụ mỗi place, 1.776 khóa. Trả giả lập về mặc định và dọn QA71. Chưa publish, chờ máy thật.

Túi và kho · [Bag71](bang-chung/GD4-15.03-UI/Bag71.jpg) · [Stash71](bang-chung/GD4-15.03-UI/Stash71.jpg) · [Scroll71](bang-chung/GD4-15.03-UI/Scroll71.jpg) · [Moved71](bang-chung/GD4-15.03-UI/Moved71.jpg) · [Back71](bang-chung/GD4-15.03-UI/Back71.jpg) · [PCStash71](bang-chung/GD4-15.03-UI/PCStash71.jpg)

Giao dịch và Dev · [Shop71](bang-chung/GD4-15.03-UI/Shop71.jpg) · [Trade17](bang-chung/GD4-15.03-UI/Trade17.jpg) · [Cash71](bang-chung/GD4-15.03-UI/Cash71.jpg) · [Pick17](bang-chung/GD4-15.03-UI/Pick17.jpg) · [Dev71](bang-chung/GD4-15.03-UI/Dev71.jpg) · [DevQuick](bang-chung/GD4-15.03-UI/DevQuick.jpg)

Các màn khác · [Quest71](bang-chung/GD4-15.03-UI/Quest71.jpg) · [Journal71](bang-chung/GD4-15.03-UI/Journal71.jpg) · [Clinic71](bang-chung/GD4-15.03-UI/Clinic71.jpg) · [Settings71](bang-chung/GD4-15.03-UI/Settings71.jpg) · [Raid17](bang-chung/GD4-15.03-UI/Raid17.jpg) · [RaidBag71](bang-chung/GD4-15.03-UI/RaidBag71.jpg)

## CX-072 · Sửa lỗi hiển thị trên điện thoại

Codex · nền 8b5d15f7 · Đã duyệt theo mẫu C CX-066 và yêu cầu CX-072, kiểm theo CX-043. Giữ thiết kế hai viền, chỉ sửa client. Không thay quyền server, dữ liệu hoặc luật chơi.

- P2. Trên bản Dev với quyền chỉnh súng, vào Base và Raid từ điện thoại. Yêu cầu 0 menu, nút mở, HUD Dev kể cả sau đổi kiểu nhập. Giữ F2 trên PC.
- P2. Hai ảnh Tuán gửi. Mở Quest Board và Active Quests ở màn ngang, xem mép trên, nút đầu và cuối cùng số lượng Bench. Kiểm khoảng hở cho viền 2 px, cuộn đến cuối, chữ EN/VI, ảnh trong các màn dùng chung.
- P3. Rà chữ nhỏ, co giãn ảnh và giới hạn độ phân giải atlas. Tách kết quả giả lập, nguồn ảnh và máy thật.

### Kết quả CX-072 · 31/12/2026

- Trước sửa trên iPhone 7 giả lập, tạo màn từ dữ liệu thử. Viền ngoài 2 px bị cắt vì nút đầu ở (0, 0). Hai nhãn Bench và Completed cao 28 px thay vì một dòng. Đo sai cỡ và độ đậm, sau đó TextScaled tự ngắt chữ. [Bảng trước](bang-chung/GD4-15.03-UI/boardBefore72.jpg) · [Nhật ký trước](bang-chung/GD4-15.03-UI/journalBefore72.jpg).
- Sau sửa mở trực tiếp tại NPC và bằng J. Dùng cùng Builder Sans ExtraBold 16 để đo và vẽ, chừa lề và chỗ cho thanh cuộn. Hai cột chi tiết cuộn dọc, nội dung dài và hàng thao tác tự xuống dòng. Tăng chữ phụ, chừa thêm chỗ ở danh sách phụ kiện. Trên Base 666 × 374, 8 tab và 3 tab hiện đủ, mép trên cách vùng cắt ít nhất 2,51 px, không có TextLabel báo TextFits=false trong các màn đo. Chọn được tab cuối tiếng Việt. [Bảng EN](bang-chung/GD4-15.03-UI/boardReal72.jpg) · [VI](bang-chung/GD4-15.03-UI/boardRealVi72.jpg) · [Ngày/Tuần](bang-chung/GD4-15.03-UI/dailyVi72.jpg) · [Nhật ký EN](bang-chung/GD4-15.03-UI/journalReal72.jpg) · [VI](bang-chung/GD4-15.03-UI/journalRealVi72.jpg).
- Studio Play cục bộ, PlaceId và GameId 0, kho giả và 4 điểm chặn DataStore. Không tạo Menu Dev, HUD Dev hoặc đăng ký F2/H qua menu khi TouchEnabled. Điều kiện này cũng áp dụng cho tablet và PC có cảm ứng. Vẫn nhận cấu hình từ server. F2/H trên hai máy giả lập không tạo giao diện Dev. PC Base 1088 × 548 mở và đóng Dev bằng F2. [Raid 750 × 381](bang-chung/GD4-15.03-UI/raidJournal72.jpg) · [HUD cảm ứng](bang-chung/GD4-15.03-UI/raidTouch72.jpg) · [Túi](bang-chung/GD4-15.03-UI/bag1772.jpg).
- Rà mã các vùng cuộn, ô đồ và hình HUD. Giữ Fit ở túi, quầy, vũ khí, thêm Fit cho biểu tượng cảm ứng, ánh sáng và hiệu ứng trạng thái. Không thay chế độ cắt chủ đích của bản đồ và thanh tiến trình. Atlas Studio có ô 40 px cho đồ sưu tầm, 52–64 px cho một số trang bị và hàng quầy, 80 px cho đạn, 128 px cho vật liệu và một số trang bị, 192 px cho súng. Phóng to quá kích thước nguồn vẫn có thể mờ. Chưa đo mọi trạng thái, mọi ảnh trên Dev, bản dịch dài ngoài EN/VI, máy thật và tay cầm.
- 909/909 Lune, 113 tệp. StyLua, Selene, hai build, check-places (63 dịch vụ mỗi place) và 1.776 khóa dịch đạt. Không có tools/validate. Đã dừng Play, khôi phục giả lập, dọn bản sao. Giữ 15.03 mở.
