# 15.03 C86 và 16.01 · Kiểm hình và quy hoạch

Tuán giao kiểm C86 trong Studio trước và tiếp tục 16.01 nếu hình ổn. Codex thực hiện trên bản sao. Mốc quay lại 546c3a99, mã game dace5745.

## 15.03 · Studio Base

Play cục bộ PlaceId 0, kho giả, khóa bốn đường DataStore, màn hình PC. Dùng BagScreen và TradeScreen với dữ liệu thử đặt trực tiếp ở client. SCAR-L, AWM, RPK, Vector, hai kính chấm đỏ, báng M4A1 và kính lăng kính hiện đủ trong kho và cả hai khay. Không thấy ảnh vỡ, mất hình hay cắt mép ở tám mẫu. Súng trong ô kho nhỏ nên ít chi tiết hơn ở Trade. Tiêu đề room.chest do khóa thử. [Kho](bang-chung/C86-1601/Kho.jpg) · [Trade](bang-chung/C86-1601/Trade.jpg)

Gọi HoldPicker.draw với dữ liệu thử để xem hai vòng cùng lúc. Khung thử đầu tiên che nội dung vì dùng thứ tự lớp Global. Đặt khung thử về Sibling như HUD. Vòng đạn hiện số cấp và số lượng. Vòng dùng nhanh hiện ba icon vật phẩm. Hai vòng này không có vị trí riêng cho súng hoặc phụ kiện. Đã dừng Play và đóng bản thử. Chưa kiểm thao tác giữ, thiết bị thật hay mọi mã C86. [Hai vòng](bang-chung/C86-1601/Vong-chon.jpg)

## 16.01 · Đạt đối chiếu ngoại tuyến

Nguồn extraction-game-quy-hoach tại 3d4cbff4 cùng tệp cục bộ. Chạy bản sao tools/quy-hoach/test_ui.py với HTML và ZIP trong build bằng Chromium ngoại tuyến. PASS, 130 model trong thư viện, GLB bố cục cũ có 45 node. Tab cũ có 30 cảnh báo. Tab 04 có 0 cảnh báo.

Nhập trường p của build/qh/current-04t.json vào mặt bằng thứ tư trong tệp phiên bản 3 qua bộ chọn tệp. Bản lưu đã có cờ trở về. Thử thêm một bản có mã nhận diện riêng, bỏ cờ, đưa lại arena, arrival, checkpoint và đường Trạm kiểm soát. Xác nhận mã nhận diện sau nhập. Cả hai lần đều khớp toàn bộ 26 đường mặc định, 16 + 16 quầy, 9 unit_raised_bed, duy nhất cars04t là điểm trở về. Không còn ba ký hiệu cũ, không chồng lấn hoặc vượt ranh. [Sau nhập](bang-chung/C86-1601/Legacy.png) · [Chợ](bang-chung/C86-1601/market04.png)

Phạm vi chỉ gồm quy hoạch ngoại tuyến. Kế tiếp 16.02 đối chiếu cụm công trình.
