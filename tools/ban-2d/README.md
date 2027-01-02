# Bản 2D đúng tỉ lệ cho mọi place

Phân tích bố cục trên bản 2D, so bản 2D với Studio. 1 đơn vị bằng 1 stud, X sang đông, Z xuống nam, góc tính theo độ, thuận chiều kim đồng hồ nhìn từ trên. Phiếu: [GD5-BAN-2D](../../docs/demos/GD5-ban-2d-moi-map.md). Kết quả đầu tiên: [báo cáo đợt 2](../../docs/design/map-moi/ban-2d/bao-cao-dot-2.md).

Chỉ công cụ. Không tệp nào ở đây sửa place hay `src/`.

## Lệnh hay dùng

```
node --test tools/ban-2d/thu.js                       # kiểm bộ đo bằng mặt bằng nhỏ biết trước đáp số
node tools/ban-2d/chay_do.js ho-marlow [thư mục tạm]   # đo lại, ghi docs/design/map-moi/ban-2d/ho-marlow-do.json
node tools/ban-2d/do_nhay.js ho-marlow 4              # đổi giả định mô phỏng, xem kết luận nào còn nguyên
lune run tools/ban-2d/doc_tep <place.rbxl> Map08 <đọc.json>      # đọc tệp place; căn cứ dùng BaseMap
node tools/ban-2d/chay_so.js ho-marlow <đọc.json> [thư mục tạm/ho-marlow-so.json]
python3 tools/ban-2d/dung_ban.py <Quy-hoach-Cua-Ham.html> build/Ban-quy-hoach-2D.html <thư mục tạm>
python3 tools/ban-2d/dong_goi.py <thư mục ra> build/Ban-quy-hoach-2D.html   # thư mục đặt trên máy Tuán
node tools/ban-2d/thu_tep.js <thư mục ra>             # thử tệp thay đổi chung trên trang thật, cần Playwright
node tools/ban-2d/thu_ban.js build/Ban-quy-hoach-2D.html <đọc căn cứ> <đọc trận> [thư mục ảnh]   # cần Playwright
```

`dung_ban.py` cần bàn Cửa Hầm đã dựng (`tools/quy-hoach`, xem README ở đó) và kết quả `chay_do.js`, `chay_so.js` của cả hai place trong thư mục tạm. Bàn dựng ra nặng 57 MB nên nằm trong `build/`, không vào repo. Tệp place và tệp đọc cũng không vào repo.

**Người ngoại cảnh ở căn cứ** (D-217):

```
python3 tools/ban-2d/xep_nguoi.py                      # xếp người lên lưới đi lại 0,5 stud, ghi nguoi-can-cu.json và NpcCrowdPlaces.luau
python3 tools/ban-2d/trang_nguoi.py <thư mục ra> <ảnh người>...   # trang 2D có người đi lại
```

Muốn dời ai thì sửa chỗ mong muốn ở đầu `xep_nguoi.py` rồi chạy lại; không sửa tay hai tệp sinh ra.

## Bản dùng chung trên máy Tuán

`%USERPROFILE%\Downloads\FreeTime\Roblox Design\Ban-2D\` là bản mọi phiên cùng dùng. Bàn có ba map: Sảnh game, Hồ Marlow (đang chạy) và Hồ Marlow 3 (bản thiết kế lại, xem mục dưới). Mỗi lần mở trang chỉ nạp một map trận; bấm sang map trận khác thì trang tự tải lại. Thay đổi bố cục nằm trong `thay-doi.js` cạnh trang; trang đọc tệp đó mỗi lần mở nên ai mở cũng thấy như nhau. Phiên được giao sửa bố cục làm theo `HUONG-DAN-AI.md`. Cả hai map đều sửa tay được trên trang: kéo, xoay, thêm, xóa từng món; riêng Hồ Marlow nắn được cả đường, nước, đồi. Sửa xong thì bấm **Lưu vào tệp** và chọn `thay-doi.js`.

- `tools/ban-2d/thay-doi.js` trong repo là tệp trống để khởi đầu. Trước khi đưa thay đổi sang Studio, đọc tệp trên máy.
- `dong_goi.py` không ghi đè `thay-doi.js` đã có. Dữ liệu gốc của một map đổi thì mã `ban` đổi, thay đổi cũ không áp được nữa và trang sẽ báo: chuyển chúng vào dữ liệu gốc trước.

## Hồ Marlow 3: bản thiết kế lại

Luật, lý do và số đo trước sau: [ho-marlow-3.md](../../docs/design/map-moi/ban-2d/ho-marlow-3.md). Dữ liệu sinh bằng máy, chạy lại ra đúng tệp cũ:

```
python3 tools/ban-2d/tao_marlow3.py [thư mục ghi nhật ký]    # đọc ho-marlow.json, ghi ho-marlow-3.json; cần numpy, scipy, shapely, Node
node tools/ban-2d/chay_do.js ho-marlow-3 <thư mục tạm>       # đo bằng cùng bộ phép đo
python3 tools/ban-2d/dung_ban.py --va <bàn đã dựng> <ra.html> <thư mục tạm> [gói.json]   # đưa vào bàn đã dựng mà không cần bàn gốc
```

`tao_marlow3.py` giữ khung (hồ, sông, đồi, cầu, nhà; đường nắn ở 8 chỗ theo bảng `NAN`) và xếp lại vật đặt trên đó, không để vật chắn nào trong lòng đường; `marlow3_giu.js` để lại món đang cắt đường nhìn dài hoặc là chỗ nấp duy nhất; `marlow3_dich.py` đặt lại chỗ địch ngoài khu. Mọi số trong `LUAT` là đề xuất cho tới khi Tuán chốt. Map trận mới trên bàn khai ở `TRAN_DS` (`ban.js`), `THIET_KE` (`dung_ban.py`) và `MA` (`vung.js`).

## Làm mới dữ liệu khi bố cục đổi

- **Cửa Hầm:** sửa trên bàn, dựng lại bàn rồi chạy `tao_can_cu.py <bàn.html> <đọc.json>`. `kiem_can_cu.py` đối chiếu lại bằng lưới tam giác, không dùng chung cách tính với bước so.
- **Hồ Marlow:** đổi script trong `tools/map-rework`, chạy `bo-cuc/tomtat.py <tổng.pkl>` rồi `tao_marlow.py <tổng.pkl> <đọc.json>`. Cần `numpy`, `scipy`, `shapely`, `contourpy`. Model đổi dáng thì chụp lại hình nhìn từ trên bằng `hinh_mau.py` (cần `bpy` và các tệp kit), ra `ho-marlow-mau.webp` và `ho-marlow-mau.json`. Tên tiếng Việt và nhóm thư viện nằm ở `ten_mau.py`.

**Đọc ngay trong Studio:** dán `doc.luau` vào Command Bar hay `execute_luau`, gọi `doc(workspace.BaseMap)`. Đã chạy thử ngày 01/01/2027 với Cửa Hầm: 51.176 khối, 0,19 giây. Chưa thử với Hồ Marlow. Kết quả cả map quá dài để trả về qua `execute_luau`, nên so toàn bộ thì dùng tệp place.

## Định dạng `docs/design/map-moi/ban-2d/<mã>.json`

| Trường | Nội dung |
|---|---|
| `khung`, `san`, `goc` | Khung bản vẽ, cao độ sàn, điểm bắt đầu loang đường đi |
| `nguoi` | Thân người: bán kính, cao, bậc bước được, tầm mắt đứng và ngồi, tốc độ đi và chạy |
| `mau` | Mẫu: khung, chiều cao, nhóm, hình chặn người và chặn nhìn |
| `mon` | Từng món: mẫu, x, z, góc, cao độ, cụm, hệ số kéo dài. Mẫu có `lop` (hòm, lính, quái, điểm vào, điểm rút) là lớp chơi: sửa được như mọi món, bước so với Studio và phép đo hình khối bỏ qua |
| `tuan` | Đường lính tuần |
| `cum`, `duong`, `cau`, `cua`, `phong`, `nuoc`, `bien`, `doi`, `vung` | Khu, đường, cầu, cửa, phòng, nước, ranh giới, đồi, vùng chơi. Thiếu trường nào thì bỏ qua phép đo đó |
| `diem`, `moc` | Điểm vào, điểm rút, điểm tới, công trình mốc |
| `nguong` | Ngưỡng kèm nguồn. Không có ngưỡng thì bộ đo chỉ ghi số, không kết luận |
| `cach_phan_tich` | Giả định mô phỏng: số nơi ghé, số lần lặp, hạt giống, sức ngại đi vòng |

Map mới: viết tệp theo bảng này, thêm một dòng vào `NGUON` trong `dung_ban.py`.

## Cách đo

| Phép đo | Cách tính | Giới hạn |
|---|---|---|
| Đi tới được | Loang trên lưới 1 stud với bán kính thân người, bậc và chiều cao đầu | Không tính nhảy hay lăn |
| Cửa, lòng đường | Khe lớn nhất tính theo cạnh vật, không theo ô lưới | |
| Quãng đường | Đường ngắn nhất, 16 hướng | Dài hơn đường thật nhiều nhất 2,7% |
| Dòng người | Nhiều chuyến từ điểm vào, ghé các nơi, ra điểm rút. Cùng hạt giống thì ra cùng kết quả | Giả định, không phải số người chơi thật |
| Chỗ thắt | Bịt mặt cắt hẹp nhất rồi đi lại các tuyến chính | Chỉ thử các chỗ đông |
| Độ lộ | Bắn tia quanh từng điểm, đổi diện tích nhìn thấy ra bán kính hình tròn tương đương | Tầm tối đa 300 stud |
| Chỗ nấp | Khoảng cách tới vật che gần nhất, tách đứng và ngồi | Không xét hướng bắn |
| Mốc | Từ ngã rẽ nhìn lên đỉnh công trình, tính vật che theo chiều cao | Mặt đất coi là phẳng |
| Đất ít ai cần | Đất đi được, xa mọi khu, gần như không chuyến nào qua | Phụ thuộc mô phỏng |
| Độ tự nhiên | Chỉ số láng giềng gần nhất Clark và Evans, so với rải ngẫu nhiên trong đúng vùng đó | 1 là ngẫu nhiên, gần 2 là kẻ ô |

Dung sai so với Studio (TẠM): vị trí 0,1 stud, góc 0,5 độ, cỡ 0,02 stud.
