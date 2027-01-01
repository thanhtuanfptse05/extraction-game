# QS16 · Trang bị tác chiến trong Base và Raid

**[Mở thư viện 12 bộ và các góc chơi](index.html)** · [Bảng 24 icon](../qs15/icons.png) · [Đối chiếu độ nét QS14 và QS15](../qs15/index.html) · [Số đo trong Play](play.json)

02/01/2027 · Nhánh `codex/tiep-quan-gd4-giap-mu`, gốc `81fb1ba4`. Tuán duyệt [mẫu](../../../../design/model/quan-su-2d-qs13/giap-hai-lop.png) và [phiếu](../../../GD4-giap-mu.md). Việc thử dùng hai place cục bộ với kho giả, khóa lưu và chặn đường truy cập DataStore. Chưa phát hành game.

## Mười hai bộ trên cùng nhân vật

| Cấp | Bộ duy nhất hoặc nhẹ | Nặng |
|---|---|---|
| 1 | [GT1 và MU1](kit1.jpg) | — |
| 2 | [GT2 và MU2](kit2.jpg) | — |
| 3 | [GT3 và MU3](kit3.jpg) | [GT4 và MU4](kit4.jpg) |
| 4 | [GT5 và MU5](kit5.jpg) | [GT6 và MU6](kit6.jpg) |
| 5 | [GT7 và MU7](kit7.jpg) | [GT8 và MU8](kit8.jpg) |
| 6 | [GT9 và MU9](kit9.jpg) | [GT10 và MU10](kit10.jpg) |
| 7 | [GT11 và MU11](kit11.jpg) | [GT12 và MU12](kit12.jpg) |

[Trên xuống](../qs15/top.png) · [Trước](../qs15/front.png) · [Nghiêng](../qs15/three-quarter.png) · [Sau](../qs15/rear.png). Ảnh mặc trong Base dùng camera đặt trước nhân vật để nhìn rõ mũ và thân. [Góc chơi Base](baseReal.jpg) và [Raid](raid.jpg) dùng camera sau vai.

## Kết quả kiểm trong Studio

- [Kiểm trang bị](../../../../../tools/models/giap/dong_bo/check-live.luau) đi qua giao dịch kho giả, gọi cập nhật kho và quan sát model thật. Trong mỗi place, 12 bộ hiện lần lượt 4, 4, 4, 6, 5, 7, 5, 7, 4, 6, 4, 6 mảnh. Sáu lượt sau thử mũ rời, giáp rời, hai cặp lệch cấp, tháo hết và mặc lại. Cả 62 MeshPart có điểm gắn đúng xương, có màu dự phòng, không tăng khối lượng, không nhận va chạm hay tia bắn. Kính riêng của cấp 4 và 5 theo mũ với độ trong suốt 0,35.
- Nhân vật dùng dáng khối R15, giữ màu da, áo và quần 2D. Tóc cứng ẩn khi đội mũ hoặc vướng cổ giáp. Tóc hiện lại khi tháo hết. Thử tạo lại nhân vật trong Raid giữ màu, đồ 2D và bộ cấp 4 nặng. Tách nhân vật khỏi bản đồ rồi gắn lại cũng khôi phục đúng đồ.
- [Kho](bag.jpg), [rương](chest.jpg), [cửa hàng](shop.jpg). Cất rồi lấy ra giữ đúng mã từng món và độ bền 90/90 cho mũ, 195/195 cho giáp cấp 7 nặng. Không đổi cân nặng, giá, độ bền hay mã đồ đang lưu. [Cửa hàng](shopPhone.jpg), [kho](phoneBag.jpg), [Base](phoneGame.jpg) và [Raid](raidPhone.jpg) trên trình giả lập iPhone 17 Pro nằm ngang.
- [Ngắm](aim.jpg), [đổi sang bộ có kính](aimChange.jpg), [Inspect](inspect.jpg), [đổi trong Inspect](inspectChange.jpg), [hạ súng](after.jpg). Ở cả hai place, mọi mảnh của người cầm súng ẩn cục bộ khi ngắm hoặc Inspect. [Sát tường](raidWall.jpg) ở 0,85 stud cũng ẩn. [Rời tường](raidBack.jpg) ở 4 stud hiện lại. [Ngắm](otherAim.jpg) và [Inspect](otherInspect.jpg) trước hai nhân vật mẫu vẫn thấy trang bị của họ.
- Raid chạy thêm hai máy khách Studio với hai người chơi, lần thứ hai tạo lại một nhân vật sau khi trang bị. Cả hai máy đều thấy đủ 6/6 mảnh trên mình và 6/6 trên người kia với GT4/MU4 và GT12/MU12. Kết quả nằm ở mục `multiplayer` trong [play.json](play.json). Các ảnh hai nhân vật mẫu ở dòng trên thuộc buổi đo riêng.

## Quyền sử dụng và giới hạn

48 tài nguyên chính đã được duyệt gồm 24 model và 24 icon. Đã kiểm tra quyền Use của 48 tài nguyên này và 57 phụ thuộc duy nhất gồm 51 mesh và 6 ảnh vật liệu cho Extraction Dev và MCG_LTB. Không cấp quyền công khai trên Roblox. Tuán cho lưu mã và tệp nguồn trên GitHub công khai theo D-209. [Danh sách ID và dấu kiểm tệp](../../../../../tools/models/giap/dong_bo/roblox.json) dùng khi sinh lại danh mục.

[QS17 đã xử lý và kiểm lại](../qs17/README.md). Trong lần thử QS16, Studio có cảnh báo HTTP 429 khi xử lý TexturePack và lỗi tải theo mã băm khi chạy place cục bộ với GameId bằng 0. Màu dự phòng và model đã hiện trong ảnh. Cần kiểm riêng độ phản sáng của vật liệu trong Dev sau khi Tuán cho publish. Chưa thử trên điện thoại vật lý. Mức đồ họa thấp vẫn có thể thấy bậc ở viền mảnh.

## Kiểm lại ở bản dựng khác

1. Chạy `kit.py`, `render.py`, `verify.py` của [bộ sinh](../../../../../tools/models/giap/dong_bo) từ gốc dự án nếu cần dựng lại hình. Kết quả hiện tại là 24 GLB và 24 PNG trong suốt. Khi tệp thay đổi, đối chiếu lại danh sách ID trước khi dùng.
2. Sinh danh mục bằng `tools/models/ghi_danh_muc.py` và `tools/models/cap_nhat_icon_gd4.py`. Chạy `lune run tools/icons/catalog79` rồi `python -B -X utf8 tools/icons/pack79.py --field` cho 96 khóa ảnh dự phòng. Định dạng mã sinh bằng StyLua.
3. Chạy `lune run tests/run` đạt 970/970 trong 125 tệp. StyLua, Selene, Luau LSP và hai lệnh Rojo đạt. Kho chưa có `tools/validate.luau`. Kiểm tra riêng có [FieldKits](../../../../../tests/FieldKits.spec.luau) và [CameraFade](../../../../../tests/CameraFade.spec.luau).
4. `tools/base16/Build.ps1` tạo Base có bản đồ và Raid. Base có 33 khối được gắn tag, 0 lỗi và 0 cảnh báo khi kiểm bản đồ. Mỗi place có 66 module trong Services, vai đúng, 1.882 khóa dịch. Hai bản giữ lại trong `build/Base16B-16.04` đều chứa 24 model mới và không có mã thử. Các bản thử và bản trùng đã được dọn.
