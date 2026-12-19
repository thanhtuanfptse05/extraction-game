# Phiếu demo GĐ0.5: Tách hai place (căn cứ và trận)

- **Mã task:** GĐ0.5
- **Người làm:** Claude
- **Nhánh:** `claude/gd0-hai-place` (đợt 1, PR 30 đã merge); `claude/gd0-chuyen-place` (đợt 2)
- **Brief:** không có (không có việc của Codex)
- **Bản thiết kế đã duyệt:** không cần cho đợt 1 (không có UI, không có model; sàn căn cứ là khối xám tạm). Đợt 2 không thêm màn UI mới: cổng là khối xám với nhắc bấm mặc định của Roblox, nút sau trận chỉ đổi chữ (xem mục Đợt 2).
- **Kế hoạch:** [Kế hoạch triển khai cả game](https://claude.ai/artifact/B8rdkmC7S5w87NKb5Lgm5j), mục 5, GĐ0.5; chia việc: `trien-khai/GD0/GD0-chia-viec.md` trong thư mục dự án
- **Trạng thái:** Đã duyệt theo cách duyệt của GĐ0 (Tuán duyệt một lần cho cả GĐ0 ngày 19/12/2026; không dừng ở từng phiếu, dừng ở cuối mỗi đợt, khi có P0, P1 hay phải làm khác kế hoạch)

## Mục tiêu
Một game có hai place: **place căn cứ** (place bắt đầu của experience "Extraction Dev", server chung, người chơi vào game là tới đây) và **place trận** (place "map", mỗi trận một server riêng). Người chơi đi căn cứ → trận → căn cứ, mang theo dữ liệu, không mất và không nhân đôi đồ khi chuyển.

## Đợt 1: tách file và chạy theo vai place

### Sẽ làm
1. **Hai file project Rojo**, cùng một bộ code:
   - `default.project.json`: place trận. Cũng là place chạy chặng A trong Studio, như hiện nay.
   - `base.project.json` (mới): place căn cứ, cổng `rojo serve` riêng là 34873 để chạy song song với place trận (34872).
   - Hai file chỉ khác nhau ở `ReplicatedStorage.PlaceRole` (StringValue, giá trị `base` hoặc `raid`), tên và cổng. Test Lune kiểm hai cây giống hệt nhau, để sửa một file mà quên file kia thì CI đỏ.
2. **`Config/Places.luau`** (mới): Place ID của game Dev "Extraction Dev" (căn cứ 132677191436065 là place bắt đầu, trận 109272780454802 là place "map"; sửa ngày 19/12 vì hai số gửi lúc đầu là ID của hai experience riêng), chỗ cho game chính (0 = chưa có), vai mặc định khi không nhận ra place (`raid`, tức chạy như chặng A).
3. **Quyết vai của place** (`Util/PlaceRole.luau` logic thuần, `Util/Place.luau` phần engine):
   - Server thật: Place ID có trong Config thì theo Config (tránh trường hợp đưa nhầm file place lên). Không có thì theo `PlaceRole` của file place. Không có nữa thì `raid`.
   - Studio: theo `PlaceRole` của file place trước (để Rojo serve file nào thì chạy vai đó), rồi Config, rồi `raid`.
   - Server quyết một lần, ghi thuộc tính `PlaceRole` lên ReplicatedStorage; client đọc thuộc tính đó nên hai bên luôn cùng vai. Lệch hay thiếu thì ghi cảnh báo vào Output.
4. **Loader chạy module theo vai:** module khai báo `Places = { "raid" }` (hoặc `{ "base" }`) trong bảng của nó; không khai báo thì chạy ở mọi place. Khai báo sai tên vai thì module không chạy và Output báo đỏ. Output in vai place và tên các module không chạy.
5. **Xếp vai cho module hiện có:**
   - Mọi place: `DataService`, `ErrorReportService`, `ErrorReportController`, `VersionLabelController`.
   - Chỉ place trận: mọi Service và Controller còn lại của chặng A (trận, map, địch, súng, túi đồ, lục đồ, đói khát, camera, di chuyển, vùng nhìn, HUD). Ba file `InventoryService`, `ContainerService`, `ItemUseService` của luồng điều phối GĐ0 thêm đúng một dòng khai báo (đã thống nhất với luồng đó).
   - Chỉ place căn cứ: `BaseMapService` (mới), dựng khối xám tạm: một sàn 120 x 120 stud và một điểm sinh ở giữa. Căn cứ thật là việc của GĐ2.1.
   - Đây là cách xếp tạm cho GĐ0, không phải luật thiết kế: ở căn cứ GĐ0 dùng camera và điều khiển mặc định của Roblox. GĐ2 xếp lại theo thiết kế căn cứ.
6. **Test Lune:** quyết vai (mọi trường hợp ở mục 3), luật khai báo `Places`, và một test đọc mọi file Service, Controller: tên vai hợp lệ, và module chạy ở place nào thì module nó `require` cũng phải chạy ở place đó (để không có module căn cứ gọi vào module chỉ có ở trận).
7. **CI:** build cả hai place (`build/ExtractionGame.rbxl` là place trận, `build/ExtractionGame-Base.rbxl` là place căn cứ), rồi một script Lune mở hai file đã build kiểm `PlaceRole` và đủ code.
8. **`docs/places.md`** (mới): hai place, cách quyết vai, cách serve từng place trong Studio, cách khai báo `Places` cho module mới, cài đặt game Dev.

### Không làm trong đợt 1
- Chuyển người chơi giữa hai place (đợt 2).
- Căn cứ thật, phòng, rương kho, bãi xe (GĐ2).
- Sửa hồ sơ người chơi, DataService, hợp đồng (luồng điều phối GĐ0 giữ).
- Publish. Tuán tự publish hai place.

### File sẽ sửa (đợt 1)
- `default.project.json`, `base.project.json` (mới)
- `src/Shared/Config/Places.luau` (mới), `src/Shared/Util/PlaceRole.luau` (mới), `src/Shared/Util/Place.luau` (mới), `src/Shared/Util/Loader.luau`
- `src/Server/Main.server.luau`, `src/Client/Main.client.luau`
- `src/Server/Services/BaseMapService.luau` (mới)
- Một dòng `Places = { "raid" }` trong 12 Service và 12 Controller của chặng A
- `tests/PlaceRole.spec.luau` (mới), `scripts/check-places.luau` (mới)
- `.github/workflows/ci.yml` (job build), `docs/places.md` (mới), `CLAUDE.md` (lệnh trước khi mở PR, cách thêm Service), `docs/DEVLOG.md`

### Cách xem (Tuán tự làm, cuối đợt 1)
1. `git fetch` rồi `git checkout claude/gd0-hai-place`. Tắt Rojo đang chạy, `rojo serve` lại.
2. **Chặng A như cũ:** trong place đang dùng để thử, bấm Play. Output có dòng `Server started ... place raid` và `Client started ... place raid`. Chơi một trận: bắn, lục, rút như trước. Không có dòng đỏ.
3. **Place căn cứ:** mở place căn cứ trong Studio (hoặc chính place thử ở bước 2), chạy `rojo serve base.project.json`, kết nối plugin Rojo ở cổng 34873, bấm Play. Output: `place base`, danh sách module không chạy; nhân vật đứng trên sàn xám, không có HUD trận, minimap, vùng nhìn. Không có dòng đỏ.
4. Muốn đưa lên game Dev: trong mỗi place, sau khi Rojo đồng bộ thì File > Publish to Roblox (Tuán bấm).

### Bằng chứng đính trong PR
- Output `lune run tests/run` và `lune run scripts/check-places`.
- CI xanh (build cả hai place).
- Ảnh Output Studio ở bước 2 và 3 nếu chạy được Studio qua máy Tuán; không thì ghi rõ là chưa chạy Studio.

### Tiêu chí đạt (đợt 1)
- [ ] Chặng A chạy như trước trong place trận, Output ghi `place raid`
- [ ] Place căn cứ chạy được, chỉ có module của căn cứ và module chung, Output ghi `place base`
- [ ] Module khai báo sai tên vai thì không chạy, Output báo đỏ (test Lune)
- [ ] Hai file project chỉ khác nhau ở vai, tên, cổng (test Lune)
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh

## Đợt 2: chuyển căn cứ → trận → căn cứ trên game Dev

Nhánh `claude/gd0-chuyen-place`, từ main sau khi PR 30 (đợt 1) và hồ sơ bản 2 (GĐ0.4, PR 32) đã vào main. Chi tiết cách chạy: `docs/places.md`, mục "Chuyển người chơi giữa hai place".

### Sẽ làm
1. **`PlaceService`** (mới, mọi place): chuyển người chơi bằng `TeleportService:TeleportAsync` trong `pcall`; lỗi thì thử lại tối đa 3 lần, mỗi lần chờ 2 giây, Roblox báo `Flooded` thì chờ 15 giây, `Unauthorized`, `GameNotFound` thì thôi ngay (thông số TẠM trong `Config/Places`); nghe `TeleportInitFailed`. Logic thuần ở `Util/Travel` (test Lune).
2. **Khi nào chuyển:** chỉ khi place đang chạy có trong `Config/Places` và game đó đủ hai place. Studio không chuyển (thông số `travelInStudio = false`), nên Studio vẫn chơi chặng A trong một place như trước. Server ghi thuộc tính `PlaceTravel` cho client.
3. **Căn cứ → trận:** khối xám tạm "cổng vào trận" (8 x 10 x 2 stud, cách điểm sinh 30 stud) có ProximityPrompt của Roblox, phím F, bấm là vào (không giữ), chữ "Vào trận" qua khóa `base.enter_raid`. Server kiểm hồ sơ đã tải, khoảng cách (10 stud cộng 6 stud bù trễ mạng), không đang chuyển. Mỗi trận một server riêng: `TeleportOptions.ReservedServerId` = GUID do server tạo.
4. **Khóa phiên khi chuyển:** `DataService.beginTravel` ngay trước teleport, `DataService.cancelTravel` khi hết lần thử. Trước khi về căn cứ, ghi túi đồ vào hồ sơ rồi mới khóa. Không gửi gì qua TeleportData (test Lune chặn).
5. **Place trận:** chỉ nhận người chơi trong server riêng; vào server công khai thì đưa về căn cứ, không đưa được thì ngắt với lời nhắn `place.join_from_base`. Studio vẫn chơi thẳng.
6. **Trận → căn cứ:** nút có sẵn trên màn tổng kết, khi game có hai place, đổi chữ thành "Về căn cứ" (`raid.back_to_base`) và gửi Remote mới `ReturnToBase` (luồng điều phối GĐ0 đồng ý thêm, không tăng version). Server chỉ nhận khi trận của người đó đã hết và chưa đang chuyển. Không về được thì màn tổng kết hiện lại để bấm lại. Studio: nút vẫn là "Vào trận mới".
7. **Rời giữa trận, rớt mạng:** giữ đúng luật đang có (cờ `inRaid` còn bật thì lần vào sau tính là chết).

### Không làm trong đợt 2
- Tổ đội, chọn map, mức độ (GĐ3). Mang đồ từ kho vào trận (GĐ2).
- Màn chờ chuyển place riêng (dùng màn tải mặc định của Roblox). Thông báo riêng khi teleport lỗi (cần bản vẽ UI).
- Kiểu dáng nhắc bấm của cổng: dùng nhắc mặc định của Roblox, đúng ngoại lệ khối xám tạm.

### File sẽ sửa (đợt 2)
- `src/Server/Services/PlaceService.luau`, `RaidGateService.luau`, `src/Client/Controllers/RaidGateController.luau`, `src/Shared/Util/Travel.luau` (mới)
- `src/Server/Services/BaseMapService.luau`, `RaidService.luau`, `src/Client/Controllers/RaidController.luau`, `src/Client/UI/SummaryScreen.luau`
- `src/Shared/Util/Place.luau`, `src/Shared/Config/Places.luau`, `src/Shared/Contracts/Remotes.luau` (thêm `ReturnToBase`), `src/Shared/Localization/Strings.luau` (thêm 3 khóa)
- `tests/Travel.spec.luau` (mới), `tests/PlaceRole.spec.luau`, `docs/places.md`, `docs/DEVLOG.md`, phiếu này

### Cách xem (Tuán, cuối đợt 2, trên game Dev)
1. `git fetch`, `git checkout claude/gd0-chuyen-place`.
2. Đồng bộ và publish **cả hai place** (Tuán bấm): place bắt đầu của Extraction Dev với `rojo serve base.project.json` (cổng 34873), place "map" với `rojo serve` (cổng 34872). Mỗi place: đồng bộ xong thì File > Publish to Roblox.
3. Vào game Extraction Dev từ ứng dụng Roblox (không phải Play trong Studio): tới căn cứ, có một khối xám phía trước. Đi tới, thấy nhắc "Vào trận" phím F; bấm F: màn tải, rồi vào trận một mình.
4. Nhặt vài món rồi rút: màn tổng kết có nút "Về căn cứ"; bấm: về căn cứ. Vào trận lần nữa: túi đồ đúng như lúc rút.
5. Chết trong trận, bấm "Về căn cứ", vào trận lại: chỉ còn dao, đồ trong ô an toàn và bộ đồ mẫu.
6. Vào trận rồi thoát game giữa trận, vào lại: đứng ở căn cứ, Output tính là chết đúng một lần.
7. Đổi ngôn ngữ Roblox sang English rồi một ngôn ngữ khác: chữ cổng và nút đúng ngôn ngữ, không tràn.
8. Sau mỗi bước, mở F9 (Developer Console, tab Server), chép các dòng `[Game]` gửi Claude để dán vào PR.

### Bằng chứng đính trong PR
- Output `lune run tests/run`, `lune run scripts/check-places`, CI xanh.
- Studio: chưa chạy được teleport thật trong Studio; bằng chứng chính là lần Tuán chơi thử trên game Dev ở bước 3 đến 7 (cũng là bài chơi thử cuối GĐ0). Claude dán log server (F9, tab Server) Tuán gửi vào PR.
- Đã có (19/12/2026, Tuán chơi trên game Dev): ảnh và log ở `docs/demos/bang-chung/GD0.5-dot2/` và mô tả PR 39. Thoát giữa trận rồi vào lại: tới căn cứ, tính là chết đúng một lần; bấm cổng: trận chạy trong server riêng, hồ sơ sang được, nhận lại bộ đồ mẫu sau khi chết; không có dòng lỗi.

### Tiêu chí đạt (đợt 2)
- [ ] Căn cứ → trận → căn cứ chạy được trên game Dev, mỗi lần chuyển không quá vài giây ngoài màn tải của Roblox
- [ ] Không bị đuổi với lỗi "hồ sơ mở ở server khác" khi chuyển place
- [ ] Teleport lỗi thì người chơi ở lại, chơi tiếp được, dữ liệu không đổi (test Lune cho phần thử lại; trên game Dev khó tạo lỗi thật)
- [ ] Vào server công khai của place trận thì bị đưa về căn cứ
- [ ] Thoát, vào lại thấy dữ liệu đúng (số rút, số chết, đồ trên người)
- [ ] Studio: chặng A vẫn chơi trong một place, nút sau trận là "Vào trận mới"
- [ ] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ cổng và nút không tràn, không còn chữ viết cứng
- [ ] CI xanh

## Giả thuyết cần thử
Không có. Việc thuần kỹ thuật.

## Câu hỏi cho Tuán
Không có câu nào chặn. Việc trên game Dev:
1. Bật Game Settings > Security > Enable Studio Access to API Services: Tuán đã bật ngày 19/12/2026.
2. Không bắt buộc: trên Creator Hub, trong cài đặt của place "map", tắt cho vào thẳng place (Direct Access, [bài giới thiệu của Roblox](https://devforum.roblox.com/t/configure-direct-joins-by-place/2875267)) để người chơi không vào thẳng place trận từ trang web. Code đã tự đưa người vào nhầm về căn cứ; cài đặt này chỉ là lớp chặn thứ hai.
