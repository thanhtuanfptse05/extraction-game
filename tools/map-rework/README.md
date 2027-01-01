# Làm lại map Hồ Marlow (phiếu DM4)

| Thư mục | Việc |
|---|---|
| `bo-cuc/` | Mặt bằng tổng viết bằng script: 17 điểm, trại, ổ quái, rừng, chỗ nấp, và bộ tự kiểm |
| `model/` | Sinh model của bộ kit và mặt đất cả map, xuất `.blend`, làm bảng ảnh |
| `dung/` | Gom dữ liệu và script dựng cả map trong Studio (Marlow Lake) |
| `p14/` | Script dựng điểm mẫu P14 trong Studio, chạy trên map cũ |

Tọa độ: x sang đông, z xuống nam, `rot` tính bằng độ, ngược chiều kim đồng hồ khi nhìn từ trên. Trong Roblox: `CFrame.new(x, nền + y, z) * CFrame.Angles(0, math.rad(rot), 0)`.

Cần Python 3.11 trở lên với numpy, scipy, Pillow, contourpy; phần dựng ảnh cần thêm `bpy` 5.3.

## bo-cuc

```
cd tools/map-rework/bo-cuc
python3 check.py P05            # tự kiểm một điểm (bỏ tên để kiểm cả 17)
python3 trai.py                 # tự kiểm trại và ổ quái
python3 ve.py P05 --luoi --ra <thư mục>
python3 tomtat.py tong.pkl      # gom cả map
python3 loi_di.py tong.pkl      # quãng đường đi bộ giữa các điểm
python3 -I xem_truoc.py tong.pkl <thư mục .blend> <thư mục ra> P05 T1 --mau 16 --bpy <thư mục bpy>
python3 xuat_trang.py tong.pkl <thư mục ra>   # dữ liệu cho trang mặt bằng tổng
```

Bố cục từng điểm nằm ở `poi/pXX.py`, khung map (đường, cầu, hồ, chỗ chỉnh) ở `khung.json`. Sửa ở hai chỗ đó rồi chạy lại, không sửa tệp sinh ra. Bề rộng đường 16, 12, 9 là số tạm cho tới khi đo trong Studio.

## model

```
export BPY_DIR=<thư mục bpy> MAP_KIT_BLEND=<thư mục .blend của bộ phong cách>
python3 -I model/export_blend.py models_b1 dot-1.blend dot-1.json
python3 -I model/coplanar.py models_b1      # không in gì là đạt
python3 -I model/sheet.py model/rows_b1.json dot-1.png 48 models_b1
python3 -I model/export_fbx.py <thư mục ra>   # mặc định đợt 1 đến 4, 97 tệp .fbx và kit-moi.json; mây: thêm models_b5
```

Màu lấy theo tên trong `style.toml` của bộ phong cách, không viết mã màu trong script.

Món gốc của bộ kit có lỗi hình thì sửa trong `model/sua_kit.py` (không đụng tệp `.blend` gốc), xuất bằng module `sua_kit`. Chỉ xuất vài món: thêm `--chi ten1,ten2`.

Dò lỗi trước khi tải lên (BL là thư mục chứa mọi tệp `.blend`; tệp sửa đặt tên đứng đầu bảng chữ cái để được đọc trước):

```
for i in 0 1 2 3; do BL=<thư mục> python3 -I kiem/do_model.py $i 4 ro_$i.json & done; wait   # khối rời, mặt hở, mặt lộn trái
for i in 0 1; do BL=<thư mục> python3 -I kiem/do_map.py $i 2 lo_$i.json & done; wait          # đồ lơ lửng, đá hở mép trên dốc
```

Kiểm bố cục cả map, chạy sau mỗi lần xuất `dung.json` và trước khi dựng trong Studio:

```
python3 kiem/do_bo_cuc.py tong.pkl          # túi đất kín, đồ lún sàn, đường nhìn dài, đồi chặn đạn, số khối; có lỗi thì mã thoát là 1
python3 -I kiem/do_xuyen.py xuyen.json      # đồ đâm xuyên nhau theo hình thật, kể cả hòm của lớp game và đồ trạm rút (cần dot-6.blend xuất từ models_b6)
python3 -I kiem/do_hom.py                   # hòm lơ lửng, chìm hay thò khỏi mặt bàn; có lỗi thì mã thoát là 1
```

`bo-cuc/don.py` là bước dọn cuối của `nen.tong()`: tách cây khỏi đá, mở túi đất kín, đặt vật chắn cắt đường nhìn dài quá 300 stud dọc đường (câu 48 B), rải đá ở chỗ biên không có dốc, trồng cây thấp (phần `PHU`, không va chạm). `cao-chot.npz` là độ cao nền đã chốt mà bước này dùng.

## Nền và dựng trong Studio

```
python3 model/nen_dat.py tong.pkl <thư mục nền>              # nen.npz, nen.json: mặt đất, đường, sân, nước, đồi
python3 -I model/nen_fbx.py <thư mục nền>/nen.npz <thư mục ra>   # tệp .fbx từng ô và nen-moi.json
python3 dung/xuat_dung.py tong.pkl <thư mục nền> dung/du-lieu/dung.json
python3 dung/xuat_kiem.py tong.pkl dung/du-lieu/kiem.json      # cửa và tuyến đi để đo lại trong Studio (D.kiem)
```

`dung/du-lieu/` giữ bản nền và dữ liệu dựng đang dùng. `dung/dung_map.luau` là module chạy trong Studio ở chế độ Edit: đặt mọi thứ vào `Workspace.Map08`, mỗi phần một thư mục con, chạy lại phần nào thì chỉ phần đó dựng lại. Map cũ nằm trong ServerStorage.

Hòm: mọi món `loot_*` trong bố cục là chỗ đặt hòm thật, chỉ nằm ở `cho.hom` của dung.json, không dựng vào vỏ map. Món trang trí trông như hòm (`lib.HINH_HOM`) tự được thay bằng món khác.

Đi thử vỏ map: đổi tên thư mục vừa dựng thành `Workspace.Map08` (map cũ cất ở ServerStorage), đặt thuộc tính `RaidMap = "map08_walk"` trên Workspace ở chế độ Edit rồi bấm Play. Bản này không có địch, không có hòm, luôn là 14 giờ (`src/Shared/Config/Map08Walk.luau`).

Va chạm bám hình: `D.va_cham()` đổi kiểu va chạm của các món trong bảng `BAM_HINH` ngay trong `ServerStorage.KitMap`, không tải lại model; chạy một lần trước khi dựng. Bóng đổ của đồ nhỏ, cây thấp và đồ trong nhà bị tắt trong `D.phan`.

## Ảnh bản đồ

```
python3 -I ban-do/anh_ban_do.py dung/du-lieu/nen.npz dung/du-lieu/dung.json <thư mục ra>
```

`MAP_KIT_BLEND` trỏ tới thư mục có cả các tệp `.blend` của kit và tệp do `model/export_blend.py` xuất. Ra bốn ô 1024 điểm, bản đang dùng ở `docs/design/map-moi/ban-do/`. Mỗi lần dựng lại map thì chụp lại, tải lên và thay bốn mã `TILES` trong `src/Shared/Config/Map08Walk.luau`. Chỗ sửa tay trong Studio không có trong ảnh.

Bộ nét cho mức phóng to: thêm `--diem 4096 --o 4`, lưu JPEG 92 ở `docs/design/map-moi/ban-do/net/` (`map08_net_<hàng>_<cột>.jpg`), mười sáu mã theo hàng vào `DETAIL` trong cùng tệp.

## Trời và mây

Mây là khối thật, không vẽ trên ảnh trời. Bốn mẫu ở `model/models_b5.py` (nhóm `sky`), tải lên như món khác rồi chạy `D.may()` để chép vào `ReplicatedStorage.MapSky`. Máy người chơi tự nhân ra và cho trôi (`Controllers/CloudController`, số ở `Config/Clouds`); không có `MapSky` thì không có mây.

Ảnh trời chỉ còn dải màu: `python3 -I troi/anh_troi.py <thư mục ra>`, bản đang dùng ở `docs/design/map-moi/troi/`. Sáu mã đưa vào `D.anh_sang`.

## Va chạm của cây

Thân cây là khối trụ nhóm Default. Đáy tán thông nâng lên 8 stud (Tuán chốt 25/12, câu 62; `DAY_TAN` trong `model/sua_kit.py`) nên người đi dưới tán, chỉ thân chặn. Cây nào về sau có tán thấp hơn đầu người thì khai trong `lib.TAN`: `dung_map.luau` thêm khối `VaChamTan` chặn cả người, đạn, mắt địch và camera. `xuat_kiem.py` tính luôn các khối này khi tìm đường. Bụi cây đặt nhỏ hơn model theo `lib.CO`.

## Lính, quái và hòm

Thư mục `lop-game` đặt lớp chơi lên mặt bằng đã duyệt, theo bản yêu cầu ngày 25/12/2026 (câu 51 đến 56). Chạy sau khi đã sinh mặt bằng (`tong.pkl`) và `dung/du-lieu/dung.json`:

```
python3 lop-game/dat_linh.py <tong.pkl> lop-game/lop_game.json      # chọn chỗ đứng và cấp hòm
python3 lop-game/hom_mau.py <tong.pkl> lop-game/lop_game.json      # chọn mẫu hòm thật vừa từng chỗ, luôn chạy ngay sau dat_linh
python3 lop-game/kiem.py <tong.pkl> lop-game/lop_game.json          # tự kiểm và bốc thử 500 trận, phải ra 0 lỗi
python3 lop-game/dat_vao_rut.py <tong.pkl> lop-game/lop_game.json lop-game/vao_rut.json   # điểm vào và điểm rút, sau khi địch đã yên chỗ
python3 lop-game/tram.py <tong.pkl> lop-game/vao_rut.json lop-game/tram.json   # trạm rút: hướng quay, cây phải dọn, tự kiểm; rồi chạy lại dung/xuat_dung.py
python3 lop-game/xuat_luau.py lop-game/lop_game.json lop-game/vao_rut.json lop-game/tram.json ../../src/Shared/Config/Map08NewSites.luau
stylua ../../src/Shared/Config/Map08NewSites.luau
python3 -I lop-game/anh_khu.py dung/du-lieu/nen.npz dung/du-lieu/dung.json lop-game/lop_game.json <thư mục ảnh> [P01 ...]
python3 lop-game/ve_khu.py lop-game/lop_game.json <thư mục ảnh> <thư mục ra> [P01 ...]
```

- Mỗi toán có nhiều chỗ đứng hơn số toán, mỗi trận bốc một chỗ; việc bốc nằm trong `src/Shared/Util/RaidPlan.luau`.
- Trong Studio đặt thuộc tính `RaidMap = "map08_new"` trên Workspace ở chế độ Edit để chơi lớp này; `map08_walk` là vỏ map trống.
- Trạm rút (đoàn thợ săn, Tuán duyệt 25/12, câu 58 và 59): model ở `model/models_b6.py`, bố cục ở đầu `lop-game/tram.py`, ảnh thử bằng `lop-game/canh_rut.py`. Tải model lên như món khác (`export_fbx.py <thư mục ra> models_b6`), rồi chạy `D.tram()` để chép vào `ReplicatedStorage.MapCamp`. Server dựng lùm đá và khối va chạm giống nhau ở cả sáu chỗ; chỉ máy của đội có điểm rút đổi lùm thành xe, trại và cột sáng (`Controllers/ExtractCampController`). Thiếu `MapCamp` thì điểm rút là vòng xám.
- Hòm dùng chín model `loot_*` trong `ServerStorage.KitMap`, MapService đặt lúc vào trận, không dựng sẵn trong map.
