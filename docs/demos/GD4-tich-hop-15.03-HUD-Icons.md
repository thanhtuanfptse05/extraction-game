# 15.03 · Biểu tượng HUD điện thoại

**Đã duyệt Precision · aa689554 · đã duyệt ảnh Play và tích hợp** · Codex · codex/tiep-quan-gd4-hud-mobile · [Sổ](../tasks/GD4-tich-hop.md) · [Mốc đã duyệt](GD4-tich-hop-15.03-HUD-Ban-Thap.md) · c0d99bd7

> oke duyệt, chỉnh thêm là tiếng anh hết, và tạo lại cái hình ảnh nút bấm cho nó kiểu hiện đại hơn, dễ nhận biết hơn và kiểu trông nó xịn ý.

## Phạm vi bản vẽ ban đầu
Giữ bố cục Bắn thấp với 18 vị trí đã duyệt. Thiết kế bộ nút gốc dạng vector, ưu tiên phân biệt Bắn, Ngắm, Nạp, Dùng nhanh, Ngồi và Lăn. Chữ hiển thị trong bản xem đều dùng tiếng Anh. Đối chiếu hai hướng nét ở cỡ thật, thử HUD trên khổ nhỏ và lớn, trạng thái đang bấm, chờ, hai vòng, màn chỉnh. Giữ hình vật phẩm gốc và các khóa dịch. Ảnh nền lấy từ bản thử cục bộ với kho giả.

## Phạm vi
Phạm vi trước duyệt gồm phiếu này, phiếu Bắn thấp để ghi duyệt, sổ quyết định, tiến độ, docs/design/GD4/ui15/hud-precision và bản xem cục bộ trong build. Không sửa mã chạy, luật chơi, kích thước chạm, hồ sơ hoặc phát hành trước khi duyệt hình mới. Chưa sang 16.01.

## Cách xem và tiêu chí
Chọn từng mẫu ở khổ ngang, so độ rõ ở mặt nút 36–68 px và vùng chạm mặc định. Mở hai vòng, xem màn chỉnh. Kiểm không có chữ tiếng Việt trên màn chơi và không vẽ chữ vào ảnh nút. Dựng lại trong Roblox sau duyệt.

P1 đã kiểm nhánh, Git, đầu PR ghép thử, quyền, hồ sơ và bài học workflow 474f 7d0c 0d39 d114 870b fb9a 4fc1, UI f82d a344 effc 352c 63da 76fc 4a53 7a4c 5e22.

## Bản vẽ đã duyệt

[Bản xem tiếng Anh](../design/GD4/ui15/hud-precision/index.html) · [Bảng biểu tượng](../design/GD4/ui15/hud-precision/Controls.png) · [Precision](../design/GD4/ui15/hud-precision/scene14-EN.png) · [Light](../design/GD4/ui15/hud-precision/Light.png) · [Bản trước](../design/GD4/ui15/hud-precision/before14.jpg)

- Đề xuất Precision. Fire dùng viên đạn nghiêng, viền vàng. Aim có tâm chấm và bốn vạch. Reload có băng đạn và mũi tên. Quick use dùng hình món đang chọn. Dấu vàng dưới hai nút báo có vòng. Số cấp đạn và dung lượng túi ở lớp riêng. Light bỏ bớt viền.
- [Chỉnh HUD](../design/GD4/ui15/hud-precision/EditHUD.png) · [Đạn](../design/GD4/ui15/hud-precision/Ammowheel.png) · [Đồ](../design/GD4/ui15/hud-precision/Quickwheel.png). Nền chụp trong Studio với kho giả, nút và vòng vẽ bằng SVG trong trình duyệt. Màn chỉnh chỉ minh họa. Mặc định game là en, giữ khóa dịch và lựa chọn của người chơi.
- [iPhone 7](../design/GD4/ui15/hud-precision/scene7-EN.png) 667×375 · iPhone 14 844×390 · [Galaxy A16](../design/GD4/ui15/hud-precision/sceneA16-EN.png) 780×360 · [iPhone 16 Pro Max](../design/GD4/ui15/hud-precision/sceneMax-EN.png) 956×440. Chưa chạy bộ hình mới trong Roblox hay trên máy thật.
- Kiểm Chrome qua Playwright theo tọa độ vùng an toàn của bốn khổ. Không thấy giao vùng hoặc vượt biên giữa các nút vẽ lại ở mặc định. Đã căn tâm vòng vào trong theo giới hạn thanh máu và mép dưới. Chọn theo vị trí hiển thị từng ô, 56/56 lượt đúng, giữ yên hủy 8/8. Dừng Play, trả mô phỏng mặc định. Không publish.
- 26 hình gốc trong thư mục icons. Gói build/Mobile-Buttons-EN.zip trên máy kèm 54 mặt nút ở hai kiểu và các trạng thái, SVG và PNG 256×256 nền trong. Chưa nhập asset. Sau duyệt áp dụng cùng bố cục c0d99bd7 rồi kiểm lại trong Play.

## Triển khai sau duyệt

> oke chốt Precision, giờ triển khai vào game luôn đi.

[Hình chốt](../design/GD4/ui15/hud-precision/scene14-EN.png). Phạm vi TouchController, UI/Touch, trình đóng ảnh trong scripts, tests, ảnh Play và các sổ tiến độ. Dùng ảnh đã duyệt, giữ vùng chạm, thao tác, khóa dịch và hai vòng. Kiểm English và một ngôn ngữ khác, chữ không tràn, không còn chữ tiếng Việt viết cứng. Thử trên bản cục bộ không có đường tới dữ liệu thật. Không publish.

## Kết quả 01/01/2027 · Đã duyệt ảnh Play

[14 ảnh chụp từ Studio](../design/GD4/ui15/hud-precision/Studio/index.html). Đã áp dụng hình chốt vào game trên nhánh HUD. Ảnh trong mục bản vẽ ở trên là mốc so.

- Máy đóng ảnh dùng Node 24, sharp, Playwright và Chrome. Chạy node scripts/pack-precision.cjs ở gốc, lấy mẫu đã duyệt từ HTML cục bộ. Chạy lại cho kết quả trùng byte. 35 hình trong PrecisionPixels, 512×381, 780.288 byte RGBA trước khi nén. Máy hỗ trợ cảm ứng dùng chung một EditableImage. Có đường vẽ dự phòng khi không cấp được ảnh, chưa ép tình huống thiếu bộ nhớ trên máy thật. Tách vật phẩm, dung lượng túi, cấp đạn, vị trí núm di chuyển và số giây hồi Lăn khỏi ảnh.
- Play Raid, giả lập ngang. iPhone 7, iPhone 14, Galaxy A16, iPhone 16 Pro Max tương ứng 667×375, 844×390, 780×360, 956×440. Mỗi khổ có 18 vị trí mặc định, 15 lớp ảnh Precision ở HUD, không đo thấy cặp vùng chạm giao nhau hay vượt vùng an toàn. Không tính GiveUp thay thế Interact.
- Trên iPhone 7 giữ Reload, chọn cấp 3, 30 viên cũ về túi, 24 viên mới vào súng. Bật và tắt Aim, bắn còn 18 viên. Giữ Quick use và chọn nước ô 7. Lăn có số đếm và vòng tiến độ. Màn chỉnh có Fire 116%, Fade 39%. Kiểm chữ tiếng Anh và đổi thử tiếng Việt rồi trả EN. Mục phím M của bản đồ bị ẩn trên điện thoại, không tính vào chữ hiển thị. Khi kho trống màn chỉnh dùng biểu tượng túi cứu thương.
- P2 phát hiện khi nhân vật chết giữa lúc chỉnh, HudEditor còn nằm trên SummaryScreen. Đã đóng trình chỉnh qua UIState khi màn tổng kết mở. Ca hồi quy trong bản thử cách ly, chọn Fire, đổi 116% và 39%, chưa lưu, cho nhân vật chết. Đo SummaryScreen.Enabled true, HudEditor không còn, Fire trở về 68×68 và độ mờ 0%, bấm New raid được.
- Hai place build bằng Rojo, scripts/check-places đúng vai và 64 module dịch vụ mỗi bên. Lune 924/924 trong 117 tệp, Selene không lỗi hay cảnh báo, StyLua --check src tests tools đạt. CSV 1.813 khóa. Chưa có tools/validate. Thư viện ảnh mở được cả 4 lựa chọn máy và giải mã đủ 14 ảnh.
- Bản thử build/Precision-Offline-7.rbxl dùng kho giả, đã chặn cả 4 đường DataStoreService. Không dùng bản này để phát hành. Studio ghi lỗi TexturePack HTTP 429, chưa thấy lỗi Luau của Precision trong phần Output đã kiểm. Đã dừng Play và trả mô phỏng default, camera và Lighting như trước, đóng bản thử. Chưa kiểm máy thật, lưu bền, CI hay chuyển place. Chưa ghép nhánh, chưa publish.

- Play Base, iPhone 7, dữ liệu cách ly. 18 vị trí an toàn, 15 lớp ảnh, ẩn Bắn và Dùng nhanh ở vị trí xuất phát. Lưu Fire 116%, Fade 39%, mở lại nhận đúng hai giá trị. Đặt lại và lưu, Fire 68×68 và Fade 0%.

## Chốt bản tích hợp

> oke duyệt, giờ tích hợp cái HUD Precision này vào bản game chính cho tôi đi. và nếu đã xong thì hoàn tất và sẵn sàng để tôi cho phiên mới tiếp quản

Đưa 23 tệp mã, kiểm thử và công cụ của 968e072a vào codex/tiep-quan-gd4-tich-hop trên bf258e71. Giữ nguyên 20 icon súng C. Build lại hai place chuẩn ở build/Xong-Precision, mỗi place 64 module dịch vụ. 924/924 bài, StyLua và Selene đạt, xuất 1.813 khóa. Ảnh Play ở trên thuộc nhánh HUD trước khi kết hợp icon súng. Chưa kiểm máy thật, chưa publish.
