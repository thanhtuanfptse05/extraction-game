# Mã dựng nhóm súng

Khung phong cách: [`docs/design/model/khung-sung.md`](../../../docs/design/model/khung-sung.md). Đọc khung trước; thư mục này chỉ là công cụ của khung.

Cần Blender dạng module và vài thư viện: `pip install bpy==5.3.1 scikit-image shapely scipy pillow`. Chạy từ gốc repo.

| Tệp | Việc |
|---|---|
| `kit.py` | Khối dựng dùng chung: mặt cắt, nối mặt cắt, ống, tấm, khoét. Không chứa dáng hay số đo của khẩu nào. |
| `vat_lieu.py` | Bộ vật liệu cố định của nhóm. Khẩu chỉ ghi mã chất. |
| `khoi_nhe.py` | Khối cho bản nhẹ (lưới vào game): ép, tiện, nối vòng, vát góc, cộng trừ khối thật, `don()` dọn mặt thừa. Đưa vào bộ phận bằng `kit.them`. |
| `khoi_net.py` | Khối cho bản nét (bản gốc nhiều tam giác): mép bo thật, khía, ốc lục giác. |
| `vat_net.py` | Công thức vật liệu của bản nét, cùng mã chất với `vat_lieu.py`. |
| `in_chi_tiet.py` | In chi tiết bản nét sang bản nhẹ, ghi `assets/models/sung/<khẩu>/<bộ phận>.blend`. |
| `phu_kien_nhe.py`, `phu_kien_net.py` | Bản nhẹ và bản nét của kính, đầu nòng dùng chung: ví dụ đầy đủ nhất của cách làm này. |
| `chup.py` | Phòng chụp cố định: đèn, máy ảnh, nền. Kiểu `lap`, `thao`, `mo`, `so`. |
| `xuat_blend.py` | Xuất cả khẩu ra một tệp `.blend`: mọi phụ kiện đặt sẵn đúng chỗ lắp, bật tắt bằng ô tích; mỗi cấu hình một lớp xem. Đây là bản gửi duyệt. |
| `xem_blend.py` | Chụp tệp đó thành một tờ ảnh nhỏ (mọi cấu hình, bên trái, từ trên, so ảnh mẫu), khoảng 20 giây. |
| `bang.py` | Ghép bảng trình duyệt cùng một kiểu cho mọi khẩu: ảnh mẫu, bản dựng cùng máy ảnh, chồng bóng dáng, các ảnh khác. |
| `phu_kien_chung.py` | 10 kính và 3 đầu nòng dùng chung cho mọi khẩu, gọi bằng `lap(tên, điểm gắn)`. `khau/bo_phu_kien_chung.py` bày cả bộ để kiểm và chụp. |
| `kiem.py` | Kiểm không cần chụp: tam giác từng bộ phận, cạnh hở, mã chất, tên bộ phận. |
| `khop.py` | Chuẩn khớp: ray và cổ nòng một cỡ cho mọi khẩu, điểm gắn cùng tên trên thân và trên món, đặt món vào điểm gắn. `khau/khoi_thu_khop.py` là ví dụ cách khai (một khối hộp, không phải súng). |
| `kiem_khop.py` | Kiểm khớp với mọi món khẩu nhận được: thân trần đúng chuẩn, món lấn vào thân, không ăn quá sâu, mọi cặp món không đụng nhau, đường ngắm không bị che. |
| `kiem_lap.py` | Kiểm lắp ráp từng cấu hình: phụ kiện hở, quá cỡ, đứng quá cao, che đường ngắm (luật ở mục 7 của khung). |
| `do/may_anh.py` | Máy ảnh của một ảnh mẫu: chiếu điểm súng lên ảnh và ngược lại. |
| `do/goc_may.py` | Kiểm góc máy ảnh của ảnh mẫu trước khi đọc số: `giai` từ độ dốc trục nòng và một vòng tròn, `kiem` bằng các mốc `MOC` của khẩu. |
| `do/luoi.py` | Phủ lưới tọa độ lên ảnh mẫu để đọc số đo. |
| `do/chong.py` | Chồng bóng dáng ảnh chụp lên ảnh mẫu, in phần trăm trùng. |
| `khau/` | Mỗi khẩu một tệp. `mau_*.py` là hai mẫu gốc của khung: ví dụ, không phải khuôn để chép. |

## Lệnh

```
python tools/models/sung/kiem.py                                # mọi khẩu, mọi cấu hình
python tools/models/sung/kiem_khop.py khoi_thu_khop             # chuẩn khớp, mọi món, mọi cặp
python tools/models/sung/kiem_lap.py mau_khoa_nong              # phụ kiện lắp có đúng cỡ không
python tools/models/sung/in_chi_tiet.py khoi_thu_khop --thu     # in nhanh ảnh 512; bỏ --thu khi gửi duyệt
python tools/models/sung/chup.py khoi_thu_khop lap kinh_dai --goc ngang   # và --goc tren
python tools/models/sung/xuat_blend.py khoi_thu_khop build/sung/khoi_thu.blend
python tools/models/sung/xem_blend.py build/sung/khoi_thu.blend build/sung/khoi_thu.png
python tools/models/sung/do/goc_may.py giai --doc 12.7 --elip 0.48
python tools/models/sung/do/goc_may.py kiem <khẩu>
python tools/models/sung/chup.py mau_khoa_nong lap              # ảnh vào build/sung/
python tools/models/sung/chup.py mau_sung_truong lap tam_xa
python tools/models/sung/chup.py mau_sung_truong thao mac_dinh
python tools/models/sung/chup.py mau_khoa_nong so --px 1344
python tools/models/sung/do/luoi.py mau_khoa_nong <ảnh mẫu> --ra build/sung/luoi.png
python tools/models/sung/do/chong.py build/sung/mau_khoa_nong_so.png <ảnh mẫu> --ra build/sung/chong.png
```

Ảnh mẫu do chủ dự án đưa cho từng khẩu và không nằm trong repo; truyền đường dẫn khi chạy.
Để kiểm thì chụp `--px 800 --mau 8 --luong 1`, chạy bốn lệnh song song: tám ảnh khoảng 20 giây trên máy bốn nhân. Ảnh 1.700 điểm ảnh, 64 mẫu mất vài phút một tấm và không giúp thấy thêm lỗi.
Khối đã in nằm trong Git LFS: `git lfs pull -I "assets/models/sung/**"` sau khi lấy nhánh, nếu không `chup.py` và `xuat_blend.py` sẽ dừng và báo.

## Xem tệp .blend

Mở bằng Blender 5.3. Tệp mở sẵn ở chế độ Material Preview.

1. Đổi cấu hình: danh sách View Layer ở góc trên bên phải. Đổi xong bấm phím Home để thấy cả súng.
2. Đổi một món: trong danh sách nhóm bên phải (Outliner), mở nhóm chỗ gắn, bỏ tích món cũ, tích món mới.
3. Lớp "So với ảnh mẫu": bấm phím 0 ở cụm phím số để nhìn đúng góc của ảnh mẫu; ảnh mẫu nằm ngay trên bản dựng.

## Một khẩu mới phải khai gì

Tệp `khau/<tên>.py`, theo quy trình ở mục 9 của khung:

| Tên | Là gì |
|---|---|
| `TEN_KHAU`, `DAI` | tên mô tả và chiều dài (1 = 100 mm) |
| `CAU_HINH` | các bộ phụ kiện có tên; cấu hình đầu là mặc định, lớp xem tháo rời và lớp mở (`MO`) cũng dùng nó |
| `LOP` | lớp súng: `luc`, `lien`, `truong` (cỡ cổ nòng, cỡ giảm thanh) |
| `DIEM` | điểm gắn và điểm game: tên -> `(x,y,z)` hoặc `((x,y,z), hướng ra)` |
| `DIEM_THEO` (tùy) | điểm gắn dời theo món đang lắp, cho khẩu có nòng thay được: `{'nong':{'dai':{'Mount_Muzzle':(x,y,z),'MuzzlePoint':(x,y,z)},...}}`. Cổ nòng chuẩn nằm trên món nòng; ví dụ `khau/khoi_thu_nong.py` |
| `KHOP` | ổ khớp riêng của khẩu: `dict(dan=dict(sau=, rong=(,)), bang=dict(sau=, rong=(,)))` |
| `LAP_DUOC`, `MAC_DINH` | mọi món từng chỗ gắn nhận được; món mặc định của chỗ gắn khi trống |
| `than_sung(co)` | dựng thân; `co` cho biết chỗ gắn nào đang có món gì (gập thước ngắm khi có kính) |
| `PK` | món riêng của khẩu: `dict(dan={'30': hàm}, ...)`, mỗi hàm dựng **quanh gốc tọa độ** |
| `NET` | bản nét: `dict(than=hàm, dan_30=hàm, ...)`, hàm khai bằng `khoi_net.M(...)`; bộ phận không có thì tự lấy bản nhẹ làm bản nét |
| `TRUC_MON` (tùy) | trục lúc dựng món của một chỗ gắn, khi khớp không theo hướng chuẩn (báng ôm thân máy); cách khai ở đầu `khop.py` |
| `MOC` | mốc kiểm góc máy ảnh: `[((x,y,z), (px,py), 'tên'), ...]` từ số đo súng thật |
| `TEN_MO` (tùy) | tên lớp xem của `MO` khi không phải kéo khóa nòng và tháo băng, ví dụ `'Kéo ốp bơm'` |
| `TEN_MON`, `TEN_CAU_HINH` (tùy) | tên tiếng Việt để hiện trong tệp `.blend`: `{'bang_go':'Báng gỗ'}`, `{'tam_xa':'Tầm xa'}` |
| `THAO`, `MO` | hướng tách từng bộ phận; vị trí mở của chi tiết động |
| `ANH_MAU` | máy ảnh của ảnh mẫu: `co`, `yaw`, `pitch`, `xa`, `nhin`, hai mốc `a`, `b` và điểm ảnh `pa`, `pb`, vùng lưới `luoi` |
| `VAT_LIEU_RIENG` (tùy) | màu riêng của khẩu, mã `R_...`; cách khai ở đầu `vat_lieu.py` |
| `BAY` (tùy) | chỗ của từng phụ kiện trong ảnh mẫu, khi ảnh mẫu bày phụ kiện rời |
| `KIEM_LAP_CHO`, `KIEM_KHOP_CHO` (tùy) | món hay cặp món được phép vượt ngưỡng của `kiem_lap.py`, `kiem_khop.py`, kèm lý do |
| đầu tệp | nguồn số đo và mục **LỖI ĐÃ BIẾT** |

Luật dùng lại giữa các khẩu: mục 10 của khung.
