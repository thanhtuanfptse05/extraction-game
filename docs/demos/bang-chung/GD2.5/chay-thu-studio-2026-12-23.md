# Chạy thử GĐ2.3 và GĐ2.5 trong Studio, kho thật của game Dev (23/12/2026)

Code main 0f48df6. Chạy trên máy chạy thử bằng Test, chế độ "Máy chủ và máy khách", 1 máy khách, với người chơi giả
Player1 (id -1), nên hồ sơ tài khoản thật không bị đụng. Kho: ExtractionGame_Dev_v1. `StudioUseRealData` chỉ bật ở
Edit ngay trước mỗi lần Start và được xóa ngay sau khi dừng. Không bấm Play (F5), không lưu place, không publish.
Ảnh (6 tấm) nằm trên máy chạy thử, trong thư mục `extraction-game-chay-thu\gd2-studio\`. Bảng 10 trận và vòng đầy đủ
qua dịch chuyển do Tuán tự thử trên game Dev (23/12).

RAM trống: 2,77 GB đầu buổi, 1,71 GB khi 1 máy khách chạy, 4,25 GB cuối buổi.

## Kết quả

| Bước | Việc | Kết quả |
|---|---|---|
| A1 | Nạp hồ sơ ở place trận Map1 | Đạt. "kho dữ liệu: ExtractionGame_Dev_v1"; Player1 lúc đầu 0 ô, rút 0, chết 0 |
| A2 | Vào trận, lục 1 thùng (phụ tùng x1, đạn x24), máu 78, rút ở điểm C | Đạt. "vào 0 món, ra 25 món, 3 giao dịch", "hết trận: extracted, hạ 0, giá trị 84"; không có dòng lỗi |
| A3 | Nạp lại sau khi rút | Đạt. "2 ô đồ trên người (25 món)" = số mang ra; rút 1, không báo chết; vào trận với máu 78, đói 94,6, khát 91,9 |
| A5 | Bỏ phụ tùng vào ô an toàn, nhặt đồng hồ cũ, đóng máy khách giữa trận (thay cho Leave và rớt mạng) | Đạt. Server in "thoát giữa trận: tính là chết"; lần sau "lần trước thoát giữa trận: tính là chết, mất 2 ô đồ"; chỉ còn ô an toàn, chết 1, máu, đói, khát đầy |
| A6 | Nhặt bộ sửa giáp, Kết thúc phiên giữa trận | Đạt. "lần trước thoát giữa trận: tính là chết, mất 1 ô đồ"; chỉ còn ô an toàn, chết 2 |
| thêm | Rút lần nữa với máu 65, đói 70, khát 60 để kiểm phía căn cứ | Hồ sơ lưu máu 65, đói 69,4, khát 59,2; rút 2 |
| B8 | Place căn cứ: hiện ở bãi xe, giữ máu, đói, khát | Đạt. "hiện ở căn cứ (carpark)"; 65 / 69,4 / 59,2 khớp lúc rút; đứng yên 62 giây không tụt. Chưa thử ăn (Player1 không có đồ ăn) |
| B9 | Xe, F, bảng Vào trận, bấm Vào trận | Đạt. Bảng hiện; server in "không chuyển place (Studio hoặc game chưa đủ hai place)"; hồ sơ không đổi |
| B10 | Vào lại | Đạt. Số giữ nguyên, rút 2, chết 2; vào lại hiện ở phòng riêng ("room") |
| C | Hai người ở khu tập bắn | Bỏ: thiếu RAM (cửa sổ server khoảng 2,2 GB, mỗi máy khách khoảng 1,9 GB) |
| dọn | Xóa `StudioUseRealData` ở cả hai place, đóng cửa sổ Test | Đạt |

## Các lần nạp hồ sơ

| Lần | Trận trước | Đồ khi nạp | Stats | Khớp |
|---|---|---|---|---|
| 1 | đầu buổi | 0 ô | rút 0, chết 0 | số gốc |
| 2 | rút (vào 0, ra 25, 3 giao dịch) | 2 ô, 25 món | rút 1, chết 0 | có |
| 3 | đóng máy khách giữa trận | 1 ô (ô an toàn) | rút 1, chết 1 | có |
| 4 | server dừng giữa trận | 1 ô (ô an toàn) | rút 1, chết 2 | có |
| 5 (căn cứ) | rút (vào 1, ra 1, 0 giao dịch) | 1 ô | rút 2, chết 2 | có |
| 6 (căn cứ) | không vào trận | 1 ô | rút 2, chết 2 | có |

Mỗi lần stats tăng đúng 1. Không có P0, P1, P2. Không có dòng đỏ từ code game; chỉ còn dòng vàng cũ "ContentId
203785492" (id nằm trong file place).

## Lỗi thấy

- P3: dòng log "giao dịch 1 [move] Player1#-1:" để trống phần chi tiết khi chuyển món từ balo sang ô an toàn.
- P3, có thể chỉ do môi trường thử: sau khi bấm "Vào trận" trong cửa sổ máy khách Studio, chuột Windows bị giữ giữa
  khung nhìn, mở túi hay Esc cũng không nhả. Thử lại bằng chuột thật trên game Dev.

## Chưa phủ

- Dòng "chết, mất ..." khi chết trong trận: thuộc 10 trận Tuán tự thử.
- Server sập thật: "Kết thúc phiên" vẫn chạy BindToClose nên hồ sơ kịp lưu; lỗi máy chủ thật chưa thử được.
- Ăn ở căn cứ, hai người ở khu tập bắn (bước C). Phần không gây sát thương ở căn cứ có test Lune `tests/CanDamage.spec.luau`.
