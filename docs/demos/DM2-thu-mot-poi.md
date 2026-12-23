# Phiếu demo DM2: thử một POI của MAP08 đúng như trang đặt điểm

- **Mã task:** DM2
- **Người làm:** Claude
- **Nhánh:** `claude/project-thread-zztglf`
- **Bản thiết kế đã duyệt:** không có UI hay model mới; lính và hòm dùng hình đang có (Tuán 23/12: "demo thì giáp, quái, hòm, dùng chung 1 model các thứ. về sau thì thay model sửa lại sau")
- **Trạng thái:** Xong, thay bằng phiếu DM3 (Tuán xem bản thử trong Studio 23/12 và bảo làm cho cả map; bảng `map08_p14` đã bỏ). Lúc làm: Đã duyệt (Tuán yêu cầu 23/12: "thử demo 1 POI xem là nó sẽ như nào trong game thì tôi mới sửa đổi chỉnh sửa được"; thuộc bản demo Map1, không chờ phiếu)

## Mục tiêu
Tuán vào trận và thấy P14 Xưởng máy có đúng số lính và đúng các hòm đã đặt trên trang "Đặt điểm MAP08", để chỉnh tiếp trên trang trước khi đưa cả map vào game.

## Sẽ làm
- Thêm một bảng map `map08_p14` (`Config/Map08P14`): cùng hình học MAP08, lớp game chỉ có P14.
  - Điểm lớn L15 ở (3208, 190): 15 lính giáp nặng (loại trang đang ghi cho điểm lớn), mỗi con một chỗ đứng.
  - 33 hòm đúng tọa độ trên trang: 1 hòm cấp 4 và 5 hòm cấp 3 trong nhà xưởng P14_06, 9 hòm cấp 2 và 18 hòm cấp 1 ngoài trời. Hòm quay mặt dài theo tường hoặc vật gần nhất.
  - Một điểm vào (V7, cách khu 237 stud) và một điểm rút (R5, cạnh điểm vào).
  - Không trại nhỏ, không chỗ quái.
- Chọn bảng này bằng thuộc tính `RaidMap = "map08_p14"` trên Workspace. Không đặt thì trận vẫn là MAP08 như bản demo đang chạy.
- Hòm có thêm trường `tier` (tùy chọn). Hòm có cấp thì tên khi lục là "Hòm cấp 1" đến "Hòm cấp 4" và mang thuộc tính `Tier`.

TẠM, chưa khóa:
- Chỗ từng lính đứng do Claude rải (trang chỉ có một điểm và số lính): 3 chỗ quanh nhà có hòm cấp 4, còn lại rải đều ngoài trời, cách nhau ít nhất 16 stud.
- Cấp hòm chưa có bảng loot riêng: cấp 1, 2 dùng `loot_crate_basic`, cấp 3, 4 dùng `loot_crate_camp_big`.

## Không làm trong task này
Bảng loot theo cấp hòm, hình hòm theo cấp, nhiều điểm lớn trong một trận, điểm trung và điểm nhỏ, luật mỗi điểm vào rút ở điểm xa nhất và điểm tầm trung, đo trên điện thoại, publish lên game Dev.

## File sẽ sửa
`src/Shared/Config/Map08P14.luau` (mới), `src/Shared/Config/RaidMaps.luau`, `src/Shared/Util/RaidLayout.luau`, `src/Server/Services/MapService.luau`, `src/Shared/Localization/Strings.luau`, `tests/RaidMap.spec.luau`.

## Cách xem (Tuán tự làm)
1. `git checkout claude/project-thread-zztglf`, mở place Map1 trong Studio (Rojo cổng 34872).
2. Ở chế độ Edit, chọn Workspace, thêm thuộc tính chuỗi `RaidMap` với giá trị `map08_p14`.
3. Bấm Play. Nhân vật hiện ở điểm vào phía bắc P14, mặt quay về khu.
4. Chạy về phía nam khoảng 170 stud là gặp lính đầu tiên. Trong khu có 15 lính.
5. Lục hòm (F): tên hòm ghi cấp. Hòm cấp 4 và 5 hòm cấp 3 nằm trong nhà xưởng lớn.
6. Xong thì Stop và xóa thuộc tính `RaidMap` (hoặc đóng Studio không lưu).

## Bằng chứng đính trong PR
Output `lune run tests/run`, ảnh Studio của P14 lúc đang Play.

## Giả thuyết cần thử
- 15 lính và 33 hòm trong một POI rộng khoảng 176 x 160 stud có quá dày không.
- Hòm đặt sát tường, sát vật theo hình nhìn từ trên xuống có đúng chỗ khi nhìn trong game không.

## Tiêu chí đạt
- [ ] Vào trận có đúng 15 lính và 33 hòm ở P14, ngoài P14 không có địch
- [ ] Không hòm nào lún vào tường, nằm trong vật hay chắn cửa
- [ ] Tên hòm khi lục ghi đúng cấp; đổi sang English thấy "Tier N crate", chữ không tràn
- [ ] Không đặt `RaidMap` thì trận vẫn như bản demo MAP08 cũ
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh

## Câu hỏi cho Tuán
Sau khi xem: giữ, tăng hay giảm số lính và số hòm của một điểm lớn; hòm nào cần dời.
