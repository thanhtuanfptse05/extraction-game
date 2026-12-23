# Phiếu demo DM1: ghép MAP08 và gameplay thành bản demo chơi được trên Map1

- **Mã task:** DM1
- **Người làm:** Claude
- **Nhánh:** `claude/project-thread-i8gr5s`
- **Bản thiết kế đã duyệt:** bản đồ toàn màn theo bản vẽ GĐ1.6-9f, 9g (đã duyệt); map là MAP08 bản Map08-R8 của bên làm map
- **Trạng thái:** Đã duyệt (Tuán cấp toàn quyền cho bản demo 23/12: chọn tạm luật chưa chốt, không chờ phiếu; danh sách điểm cần quyết gom lại sau)

## Mục tiêu
Từ căn cứ vào trận trên MAP08 (place trận Map1), lục, đánh, rút, thấy màn tổng kết, về căn cứ. Một người, mức dễ, chơi được trên PC và có nút cảm ứng.

## Sẽ làm
- Map trận chọn theo bảng (`Config/RaidMaps`): place có `Workspace.Map08` thì chơi MAP08, không có thì map thử xám như chặng A. Thuộc tính `RaidMap = "test"` trên Workspace ép map xám để thử.
- Lớp game của MAP08 (`Config/Map08`, TẠM theo bản giao map 23/12): 6 điểm vào (mỗi trận bốc 1), 4 điểm rút cố định vòng 6 stud đứng 10 giây, trại lớn P08 với 5 lính giáp nặng, 4 trong 6 trại nhỏ (2 lính, 1 rương), 5 trong 10 chỗ quái (2 con), 52 rương trong nhà (7 rương tốt), khu nhiệm vụ P17 chỉ có khung.
- MAP08 nằm ở `Workspace.Map08`, ngoài thư mục `Map` (thư mục đó bị phá mỗi trận). Map dựng sẵn không có sàn, tường rìa, vật cản, vòng nấp, hình nộm do code dựng.
- Tia đạn, tầm nhìn, camera đặt nhóm va chạm `MapRay` của map: bay qua giới hạn vô hình (D-094). Camera tính vật của `Map08`.
- Camera D-095: sau lưng 4 stud, lệch phải 1,25, góc nhìn 65 độ, cố định (TẠM). Ngắm là góc nhìn thứ nhất (D-091): camera về mắt, ẩn thân mình.
- Một vòng ngày đêm 30 phút trên MAP08 (TẠM).
- Bản đồ toàn màn: khung MAP08, tên 17 khu, điểm rút, khung trại lớn, khu nhiệm vụ.

## Không làm trong task này
Ngồi (D-090), sửa hình học map, nhiệm vụ thật, mức thường, nhiều người, máy điện thoại thật.

## File sẽ sửa
`src/Shared/Config/{Map08,RaidMaps,TestMap,Movement,Combat,Raid}.luau`, `src/Shared/Util/{RaidLayout,RaidMap,MapRay,MinimapShapes}.luau`, `src/Server/Services/{MapService,RaidService,DayNightService,DummyService,EnemyService,WeaponService}.luau`, `src/Client/Controllers/{CameraController,CombatController,MinimapController,VisionController}.luau`, `src/Client/UI/{Minimap,MapScreen,Tracers}.luau`, `src/Shared/Localization/Strings.luau`, `tests/RaidMap.spec.luau`.

## Cách xem (Tuán tự làm)
1. Vào game Extraction Dev (riêng tư) như người chơi. Hiện ở căn cứ.
2. Ra xe ở bãi xe, bấm "Vào trận". Sang place Map1, hiện ở một trong 6 điểm vào ở rìa MAP08.
3. Mở bản đồ (M hoặc chạm bản đồ nhỏ): thấy tên 17 khu, 4 điểm rút A đến D.
4. Vào một nhà, lục rương (F). Đánh một trại nhỏ hoặc một chỗ quái. Bấm chuột phải để ngắm: góc nhìn thứ nhất.
5. Đứng trong vòng một điểm rút 10 giây: màn tổng kết, nút về căn cứ.

## Bằng chứng đính trong PR
Output `lune run tests/run`, ảnh Studio từ phiên chạy thử trên TJOL, số khung hình ở giả lập điện thoại (không phải máy thật).

## Giả thuyết cần thử
Map rộng 2.000 stud với ít địch có còn căng không, hay đi bộ quá lâu giữa hai lần đụng địch.

## Tiêu chí đạt
- [ ] Vào trận từ cả 6 điểm vào, không kẹt, không rơi khỏi map
- [ ] Hai trận liền trong một server, map không mất
- [ ] Lục được rương, đánh được địch, rút được, thấy màn tổng kết, về căn cứ
- [ ] Đạn bay qua giới hạn vô hình ở bờ sông, camera không xuyên tường nhà
- [ ] Output Studio không có dòng đỏ
- [ ] Đổi ngôn ngữ sang English và một ngôn ngữ khác: tên khu trên bản đồ không tràn, không còn chữ viết cứng
- [ ] CI xanh

## Câu hỏi cho Tuán
Gom trong danh sách quyết định của bản demo (mục B, C, D).
