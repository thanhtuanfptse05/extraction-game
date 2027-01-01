# Cấp 3 · Thử mặc trên R15, bản A5

[Xem QS16 trong cả hai place](qs16/README.md) · [12 bộ](qs16/index.html)

[Đợt QS8 có 12 bộ, tay Inspect và icon](QS8.md). Phần dưới ghi lại mốc thử cấp 3.

01/01/2027 · [Phiếu](../../GD4-giap-mu.md) · [Bảng đo](../../../design/model/cap-3-phan-tich.md) · [Ảnh duyệt, hai cột bên phải](../../../design/model/quan-su-12-bo/bo-1.png).

[Trên xuống](Cap3-Tren.png) · [Mặt trước](Cap3-ChinhDien.png) · [Góc nghiêng](Cap3-Nghieng.png) · [Sau lưng](Cap3-Lung.png). Ảnh trực tiếp trong Roblox Studio ở Base 16B. Hai R15 đứng cạnh nhau ở Edit. Bản nhẹ bên trái khi nhìn từ trước, bên phải khi nhìn từ sau.

**Nhân vật đang chơi** · [Nhẹ](Play-Nhe.png) · [Nặng](Play-Nang.png) · [Nghiêng](Play-Goc.png) · [Lưng](Play-Lung.png). Màu da và áo quần 2D theo hồ sơ thử. Vành mũ đã được nâng để thấy mắt, gáy đã che kín ở tư thế đứng. Đoạn đệm đen ở gáy còn lấn mép cổ khi ngẩng. Hình người R15 có vai vuông hơn và thân ngắn hơn bản vẽ.

## Mở bản thử

Dùng Studio mở `build/giap-mu-cap3-r15/ThuGiap-Base-A5.rbxl` trong nhánh này. Nhấn Play. Dùng bàn phím ở bố cục tiếng Anh và bấm vào vùng game. Thao tác chỉ đổi hình thử trên nhân vật của chính người bấm. Kho, ô mặc trên HUD và chỉ số không đổi. Dừng Play sẽ hủy trạng thái thử.

| Phím | Công dụng |
|---|---|
| `[` hoặc `]` | Mặc trọn bộ nhẹ hoặc nặng |
| `U` | Đổi riêng giáp thân theo thứ tự nhẹ, nặng, tháo |
| `\` | Đổi riêng mũ theo thứ tự nhẹ, nặng, tháo |
| `P` | Chính diện, góc nghiêng, sau lưng, về camera thường. Ẩn HUD trong ba góc xem. |

Cần bộ mesh cục bộ CuaHam16B và DesertR15/A5 ở content của Studio. Máy thử đã có cả hai. Không publish bản dùng đường dẫn cục bộ. Khi Studio đổi phiên bản, chạy lại bước cài mesh Cửa Hầm theo [hướng dẫn](../../../../tools/base16/README.md) và bước tạo bản mặc thử phía dưới. Nguồn là [các script cấp 3](../../../../tools/models/giap/cap3/). Không ghi đè bộ Q3 cũ.

```powershell
wally install
./tools/base16/Build.ps1
./tools/models/giap/cap3/Build.ps1 -Version A5
lune run tools/models/giap/cap3/check A5
```

## Kết quả và giới hạn

- P1–P4 · Nhánh riêng từ 9abcf222, đúng Base 16B. Chỉ ghi vào bản sao, mesh cục bộ và thư mục của việc. Không gọi API xuất bản. P5 · Bật StudioTestNoSave, tắt StudioUseRealData. Đọc lại cả hai place, 4 module đã chặn đường đến kho thật, 10 cụm đúng mốc và kích thước. Không kiểm lưu bền.
- P6 · Đã dừng Play về Edit. Do một lần mở thêm cửa sổ Studio hết bộ nhớ đồ họa, kiểm A5 bằng cách nạp hai mesh mũ A5 vào bản Base A4 cục bộ, giữ cùng R15, script và giáp. Hash trùng cho cả tám mảnh thân. Ảnh trong thư mục này chụp sau khi đổi cả hai mũ trên người mẫu và trong thư viện thử. Dùng tệp **A5** trên đĩa để mở lại. Đã kiểm riêng hai tệp A5 bằng Lune. Chưa Play Raid.
- Studio Play, một máy khách · Cả 9 tổ hợp của hai ô trống, nhẹ, nặng đều ra đúng số mối hàn. Không có mảnh thử bật va chạm, chạm hoặc truy vấn. Khi di chuyển ngang 3,81 stud trong 19 khung kiểm được, sai số lớn nhất tại mối hàn là 0,000008 stud. Phím P trả lại HUD và góc nhìn. Chưa thử ngắm bắn, nạp đạn, balo, tử vong, hai máy khách hay điện thoại.
- Thêm hai phụ kiện mô phỏng tóc về trễ. Đội mũ ẩn cả hai, tháo mũ với GT4 hiện tóc ngắn, tháo cả giáp hiện lại cả hai. Đội MU3 ẩn cả hai. Lọc theo chiều cao tương đối và hộp bao TẠM. Tóc nhiều lớp chưa hỗ trợ, tóc dùng SpecialMesh có thể bị ẩn dù vừa. Chưa kiểm tất cả avatar.
- Output · Có lỗi HTTP 429 lặp lại của Studio với TexturePack. Nhật ký gần nhất bị lấp bởi lỗi này, chưa thể xác nhận Output sạch. Cả bốn món thử dùng màu đỉnh, đã hiện trong Play. Chưa đo độ giống bằng phần trăm hoặc nghiệm thu hình.
- Kiểm mã · StyLua và Selene đạt, 942/942 bài test, luau-lsp trên src đạt. Chưa có tools/validate. Chưa chạy CI, chưa tạo PR.

## Đo hình học

Đo GLB bằng local-asset-3d trong Blender 5.3. Mỗi mảnh chính thể tích dương, viền âm vì đảo mặt. Cột cuối là số cạnh không kín theo dữ liệu đỉnh tách sẵn cho màu và pháp tuyến, sau đó gộp theo tọa độ chỉ trên bản đo. Không còn tam giác suy biến hay lỗi thứ tự đỉnh. Cả 20 mesh kể cả viền đều có UV. Đơn vị stud, theo trục của Blender sau nhập.

| Món | Thân | Viền | Rộng × sâu × cao | Cạnh trước → sau |
|---|---:|---:|---|---|
| GT3 | 1.736 | 1.156 | 2,115 × 1,707 × 2,143 | 8.676 → 0 |
| GT4 | 2.640 | 1.676 | 4,254 × 1,725 × 2,257 | 12.948 → 0 |
| MU3 | 1.938 | 1.426 | 1,857 × 1,871 × 1,687 | 10.092 → 0 |
| MU4 | 2.090 | 1.490 | 1,857 × 1,871 × 1,687 | 10.740 → 0 |

Log tại `build/giap-mu-cap3-r15`, gồm `measured-GT3`, `measured-GT4`, `A5-MU3`, `A5-MU4`, `qa-places.log` và kết quả lệnh kiểm. Sau mốc này, D-202 cho phép làm đủ bộ khi thử súng đạt.
