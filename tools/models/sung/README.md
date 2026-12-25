# Mã dựng nhóm súng

Khung phong cách: [`docs/design/model/khung-sung.md`](../../../docs/design/model/khung-sung.md). Đọc khung trước; thư mục này chỉ là công cụ của khung.

Cần Python 3.11 và Blender dạng module: `pip install bpy==5.3.1`. Chạy từ gốc repo.

| Tệp | Việc |
|---|---|
| `kit.py` | Khối dựng dùng chung: mặt cắt, nối mặt cắt, ống, tấm, khoét. Không chứa dáng hay số đo của khẩu nào. |
| `vat_lieu.py` | Bộ vật liệu cố định của nhóm. Khẩu chỉ ghi mã chất. |
| `chup.py` | Phòng chụp cố định: đèn, máy ảnh, nền. Kiểu `lap`, `thao`, `mo`, `so`. |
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
python tools/models/sung/chup.py khoi_thu_khop lap kinh_dai --goc ngang   # và --goc tren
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
Một ảnh 1.700 điểm ảnh, 64 mẫu mất khoảng hai phút trên máy bốn nhân. Xem thử thì `--px 700 --mau 16`.

## Một khẩu mới phải khai gì

Tệp `khau/<tên>.py`, theo quy trình ở mục 9 của khung:

| Tên | Là gì |
|---|---|
| `TEN_KHAU`, `DAI` | tên mô tả và chiều dài (1 = 100 mm) |
| `CAU_HINH` | các bộ phụ kiện có tên; cấu hình đầu là mặc định |
| `LOP` | lớp súng: `luc`, `lien`, `truong` (cỡ cổ nòng, cỡ giảm thanh) |
| `DIEM` | điểm gắn và điểm game: tên -> `(x,y,z)` hoặc `((x,y,z), hướng ra)` |
| `KHOP` | ổ khớp riêng của khẩu: `dict(dan=dict(sau=, rong=(,)), bang=dict(sau=, rong=(,)))` |
| `LAP_DUOC`, `MAC_DINH` | mọi món từng chỗ gắn nhận được; món mặc định của chỗ gắn khi trống |
| `than_sung(co)` | dựng thân; `co` cho biết chỗ gắn nào đang có món gì (gập thước ngắm khi có kính) |
| `PK` | món riêng của khẩu: `dict(dan={'30': hàm}, ...)`, mỗi hàm dựng **quanh gốc tọa độ** |
| `TRUC_MON` (tùy) | trục lúc dựng món của một chỗ gắn, khi khớp không theo hướng chuẩn (báng ôm thân máy); cách khai ở đầu `khop.py` |
| `MOC` | mốc kiểm góc máy ảnh: `[((x,y,z), (px,py), 'tên'), ...]` từ số đo súng thật |
| `THAO`, `MO` | hướng tách từng bộ phận; vị trí mở của chi tiết động |
| `ANH_MAU` | máy ảnh của ảnh mẫu: `co`, `yaw`, `pitch`, `xa`, `nhin`, hai mốc `a`, `b` và điểm ảnh `pa`, `pb`, vùng lưới `luoi` |
| `VAT_LIEU_RIENG` (tùy) | màu riêng của khẩu, mã `R_...`; cách khai ở đầu `vat_lieu.py` |
| `BAY` (tùy) | chỗ của từng phụ kiện trong ảnh mẫu, khi ảnh mẫu bày phụ kiện rời |
| `KIEM_LAP_CHO`, `KIEM_KHOP_CHO` (tùy) | món hay cặp món được phép vượt ngưỡng của `kiem_lap.py`, `kiem_khop.py`, kèm lý do |
| đầu tệp | nguồn số đo và mục **LỖI ĐÃ BIẾT** |

Luật dùng lại giữa các khẩu: mục 10 của khung.
