# Brief GĐ4-SÚNG: 20 khẩu, phụ kiện và menu chỉnh súng

Đọc tệp này trước. Nó đủ để một phiên mới (Codex hoặc Claude) làm tiếp mà không cần đọc lại cuộc trò chuyện hay tài liệu ngoài repo.

- **Giao cho:** Codex hoặc Claude, tùy Tuán mở phiên nào. Mỗi lúc chỉ một bên làm.
- **Nhánh:** Codex dùng `codex/gd4-sung-<phần>`, Claude dùng `claude/gd4-sung-<phần>`
- **Phiếu demo:** `docs/demos/GD4-chinh-sung.md`
- **Phụ thuộc:** không còn, model 20 khẩu và phụ kiện đã vào `main`

## Tiến độ (cập nhật 26/12/2026, 22:27)

| Việc | Trạng thái |
|---|---|
| Khung chỉ số: sáu thanh điểm, năm tab | Tuán duyệt 26/12 |
| Số lần 2 của 20 khẩu | Tuán duyệt làm bản thử 26/12. Vẫn là số TẠM |
| Số phụ kiện lần 2 | Đã đặt và mô phỏng. Tuán chưa duyệt riêng, dùng làm số khởi đầu |
| Bản vẽ menu và phiếu demo | **Tuán duyệt 26/12, 20:48** |
| Model 20 khẩu, phụ kiện, hoạt ảnh | **Đã vào `main`** (PR 176), đã tải lên Roblox. Chưa thử cầm, bắn trong Studio |
| Code phần 1 `so` | Đã vào `main` (PR 179), chưa thử bắn trong Studio |
| Code phần 2 `co-che` | Đã vào `main` (PR 179), chưa thử bắn trong Studio |
| Code phần 3 `menu` | Đã vào `main` (PR 179, 181). Mở, đóng được bằng F4 ở căn cứ và map trong Studio (26/12); chưa thử sửa số, lưu |
| Chạy thử trong Studio, so ảnh menu với bản vẽ, sửa lỗi | Đã chạy 20 khẩu ở căn cứ, thử chỉnh số trong phiên và so bố cục PC/điện thoại. Còn lưu bền, kiểm bản sửa nút cảm ứng và đối chiếu asset, xem [phiếu demo](../demos/GD4-chinh-sung.md#kết-quả-lượt-studio-26122026). |

Ai làm xong một phần thì sửa bảng này trong cùng PR.

**Nối tiếp giữa chừng:** hai điều kiện để code đã đủ. Mọi phần đã ở `main`: tạo nhánh mới từ `main` rồi làm phần còn ghi "Chưa" trong bảng. Trước khi làm, xem bên kia có đang mở nhánh `*/gd4-sung-*` hay PR nào không: `git fetch origin && git branch -r | grep gd4-sung`.

### Model đang nằm ở đâu

Trong `main`: bảng mảnh `src/Shared/Models/GunParts/<khẩu>.luau`, hoạt ảnh `GunClips/<khẩu>.luau`, mã Roblox `GunIds.luau`, số hình ảnh `src/Shared/Config/Guns.luau`. Dựng khẩu bằng `Models/GunModels.build(<khẩu>, <phụ kiện>)`, phụ kiện là bảng khe và lựa chọn theo `GunParts` (`kinh`, `dau`, `nong`, `bang`, `dan`...). Hoạt ảnh đã co giãn theo số giây của súng. Phiếu: `docs/demos/GD4-dua-sung-vao-game.md`.

### Code phần 1 và 2 nằm ở đâu

- Số: `src/Shared/Data/GunDefs.luau`, `Data/Attachments.luau`, sinh từ `tools/gun-balance/xuat.py`, không sửa tay. Sáu mã `wpn_*_sample` cũ vẫn còn vì nằm trong hồ sơ, đồ rơi và lính, nhưng lấy số của khẩu thật mang cùng model (`Data/Weapons.alias`).
- Phép tính lắp phụ kiện và sáu thanh điểm: `src/Shared/Util/GunStats.luau`. Test `tests/GunStats.spec.luau` so với `mau-kiem-lap.json`.
- Lúc chơi, mọi chỗ đọc số súng qua `src/Shared/Util/LiveGuns.luau`. Đổi số giữa trận là gọi `LiveGuns.set` ở server và ở từng máy người chơi.
- Cơ chế mới: `WeaponService` (Remote `Trigger`, nạp từng viên, hai nòng, súng thử), `CombatController`, `CameraController` (thời gian nâng ngắm), `MovementController` (tốc độ theo súng). Số chung TẠM ở `Config/Combat`.

### Code phần 3 nằm ở đâu

- Logic thuần: `Util/GunTuning.luau` (danh sách số sửa được, giới hạn, ghép số, xuất số, ai được mở) và `Util/TuningSets.luau` (bản lưu, không biết gì về súng). Test `tests/GunTuning.spec.luau`. Thêm một chỉ số vào menu: thêm một dòng trong `FIELDS` và chuỗi `tune.field.<mã>`.
- Server: `GunTuningService` (Remote `TuneGun`, `TuneState`). Kho `GunTuning_Dev_v1` riêng của game Dev, Studio cũng ghi vào đó.
- Máy người chơi: `UI/DevMenu.luau` là khung chung (thêm phần khác bằng `addSection`), `UI/GunTuningPanel.luau` là phần Súng, `UI/DevBits.luau` là khối dựng, `GunTuningController` nối lại.
- Người được mở: chủ experience, ai có UserId trong `Config/GunTuning.allowUserIds`, và mọi người trong Studio.

Khi thử trong Studio, xem kỹ những chỗ chưa chạy lần nào: bố cục menu ở 1600 x 900 và 780 x 360, giữ nút trừ và cộng, chữ dài khi đổi ngôn ngữ, lưu rồi Stop và Play lại (cần bật quyền API Services cho Studio), model đổi theo phụ kiện, bắn liên thanh sau khi đổi tốc độ bắn.

Chỗ khác bản vẽ, đều là TẠM: ô số là số của súng khi chưa tính phụ kiện, số sau khi lắp hiện ở dòng "lắp ..." bên trái; nút mở trên điện thoại là emoji cờ lê vì chưa có ảnh bánh răng; nhãn nhỏ trên PC nằm trên cụm máu để không đè nhau. Ở căn cứ, súng thử ra tay ở mọi chỗ theo phiếu, còn vũ khí thật vẫn theo D-089; ở căn cứ không ai mất máu.

## Mục tiêu

Đưa 20 khẩu và phụ kiện vào game bằng số đã duyệt, rồi cho Tuán một menu kiểu cheat để bật lên sửa số ngay lúc đang chơi demo, lưu bản số riêng cho từng khẩu và nạp lại bản gốc. Tuán bắn thử thấy ổn thì bộ số tạm chốt.

## Đọc trước

1. `docs/demos/GD4-chinh-sung.md`: phạm vi, cách xem, tiêu chí đạt.
2. `docs/design/GD4/sung/bang-so.md`: mọi số, dạng bảng để đọc.
3. `docs/design/GD4/sung/so-sung.json`: cùng số đó cho code. Lấy số từ đây, không chép từ ảnh.
4. `docs/design/GD4/GD4-chinh-sung-1-pc.png` và `GD4-chinh-sung-2-dien-thoai.png`: bản vẽ menu.
5. Ảnh tra nhanh cùng thư mục `docs/design/GD4/sung/`: `khung-chi-so.jpg`, `ban-sac-nhom.jpg`, `bang-20-khau.jpg`, `phu-kien.jpg`, `vi-du-phu-kien.jpg`, `nam-tab-m4a1.jpg`.
6. `tools/gun-balance/README.md`: nguồn của số, mô phỏng và các giả định của nó.

## Luật Tuán đã chốt, không đổi khi code

- **Chất từng nhóm:**
  - Bắn tỉa: tầm xa, đau, thao tác chậm.
  - Súng máy: tầm gần và trung, giữ hỏa lực lâu, nặng nề.
  - Tiểu liên: tầm gần, bắn rất nhanh, không cần ngắm, linh hoạt.
  - Shotgun: mạnh nhất ở sát mặt, tầm trung và xa thì không trúng ai.
  - Súng trường: làm chủ tầm trung, ổn định.
  - Súng lục: chỉ được cái gọn, rút nhanh.
- Nhịp trận vừa: bị bắn trước vẫn kịp lăn hoặc bắn trả.
- 100 máu. Trúng đầu nhân 1,5 cho mọi khẩu. Hai vùng trúng: đầu và phần còn lại.
- Hạ bằng một phát chỉ khi bắn tỉa trúng đầu không mũ, hoặc mũ kém cấp đạn. Bắn tỉa vào thân và shotgun sát mặt đều cần hai phát.
- Xuyên giáp theo cấp đạn. Súng không có cấp, độ hiếm hay độ bền. Đạn không rơi.
- Đạn kém cấp giáp: phạt nhẹ lúc đầu, càng kém càng nặng.
- Khẩu đắt lợi hơn vì dễ bắn; khẩu rẻ giữ một điểm mạnh riêng.
- Phụ kiện nào cũng được một mặt, mất một mặt. Năm chỗ gắn: kính, đầu nòng, nòng, báng, băng đạn. Không có chỗ gắn dưới nòng. Ốp tay chỉ đổi hình.
- Giảm thanh: thu nhỏ rõ bán kính tiếng súng, tầm bắn dài hơn chút, chỉ mất ở thao tác.
- Mỗi khẩu một thời gian thay đạn cố định, còn đạn hay hết đạn như nhau. Remington 870 và SPAS-12 nạp từng viên.
- Súng hai nòng bắn được cả hai nòng một lần, khi đó mỗi viên chỉ còn nửa sát thương.
- M134: quay nòng 1 giây mới bắn. Lúc quay hoặc bắn thì đi chậm, không chạy, không lăn. Bắn ở hông, không ngắm.
- Cầm súng nặng thì đi chậm hơn. Đang chạy nhanh mà bấm bắn thì phải chờ một nhịp.
- Kính không rung, không nín thở. Bị bắn trúng không làm lệch tâm.
- Lính cầm súng nào thì dùng đúng số của súng đó như người chơi.

## Từ số sang code

Tên trường trong `so-sung.json` đặt theo `GunDef` ở `src/Shared/Contracts/Types.luau`.

| Trường | Trong game hiện nay | Cần làm |
|---|---|---|
| `damage`, `rpm`, `magazine`, `reloadTime`, `bulletSpeed`, `range`, `falloff`, `noise`, `drawTime`, `pellets`, `pelletSpread`, `burstCount`, `bloomPerShot`, `bloomMax`, `bloomRecover`, `recoilPitch`, `recoilYaw` | Đã có | Chép số |
| `spread.stand`, `spread.walk`, `spread.sprint` | Đã có | Chép số. `walk` và `sprint` đã cộng sẵn phần lệch khi di chuyển |
| `spread.aim` | Chưa có, game đang dùng `aimSpreadMul` | Thêm. Khi ngắm: độ lệch là `spread.aim` cộng 40% độ nở tâm. Số 40% là TẠM, để trong Config. Bỏ `aimSpreadMul` |
| `recoilPitchSemi`, `recoilYawSemi` | Chưa có | Thêm, dùng khi bắn từng phát hoặc loạt |
| `recoilRecover` | Một số chung ở `Config/Combat` | Chuyển thành số riêng từng khẩu |
| `aimTime`, `sprintFireDelay`, `holsterTime`, `moveMul` | Chưa có | Thêm. `moveMul` nhân cả tốc độ đi và chạy. Khi ngắm vẫn nhân tiếp `aimWalkMul` |
| `reloadPerShell` | Chưa có | Thêm. `reloadTime` lúc này là giây mỗi viên, cộng 0,9 giây mở đầu (TẠM, theo mô phỏng) |
| `spinUpTime` | Chưa có | Thêm, chỉ M134 |
| `fireModes` | Có `auto`, `burst`, `semi` | Thêm `both` (hai nòng) và `pump` (SPAS-12) |
| `pelletSpreadX`, `pelletSpreadY` | Chưa có | Chỉ khi lắp Mỏ vịt |
| `weight` | Ở `Data/ItemGroups/Weapons.luau` | Chép số, cộng thêm phụ kiện |
| `scores` | Chưa có | Tính từ số thật bằng công thức trong `tools/gun-balance/sung.py`, không ghi cứng |
| `name`, `priceBand` | | Tên phải thành khóa chuỗi. `priceBand` chỉ để tham khảo, chưa có giá |

Góc đều là bán kính nón, cùng nghĩa với `CombatMath.coneOffset`.

**Đạn kém cấp giáp** không nằm trong JSON. Sửa `belowPass` ở `src/Shared/Config/Combat.luau` từ `{ 0.2, 0.1, 0.05, 0.03, 0.02, 0.01 }` thành `{ 0.55, 0.35, 0.2, 0.12, 0.07, 0.04 }` và sửa test đi kèm. Mô phỏng dùng dãy này. `equalPass` giữ 0,8.

**Lắp phụ kiện** (`GunStats`, logic thuần):

- `percent`: mỗi món nhân `1 + p/100` vào các trường ghi ở `percentFields`; nhiều món thì nhân dồn. Riêng khóa `di` chỉ nhân vào phần lệch thêm khi di chuyển.
- `add`: cộng thẳng. `aimTime` không xuống dưới 0,1; `drawTime` không dưới 0,2; `moveMul` không quá 1.
- `magazine` thay số viên. `zoom` là độ phóng.
- M134 không ngắm: phần `aimTime` của món cộng vào `sprintFireDelay`, phần `ngam` nhân vào `spread.stand` (`walk` và `sprint` giữ nguyên phần cộng thêm).
- Số trong danh sách của từng khẩu đã trừ phần của đồ gốc đang có trên súng, nên không trừ lần nữa.
- `docs/design/GD4/sung/mau-kiem-lap.json` có 10 cách lắp kèm kết quả đúng. Dùng làm test Lune, cho lệch 0,001.

## Các bước

Làm theo thứ tự, mỗi bước một nhánh và một PR. Bước sau chờ bước trước vào `main`.

1. **`so`**: hợp đồng lên 6, `Data/Weapons.luau`, `Data/Attachments.luau`, `Util/GunStats`, `belowPass`, chuỗi en và vi, test. Chưa đổi cách bắn ngoài số.
2. **`co-che`**: các cơ chế còn thiếu ở server và client. Server kiểm mọi thời gian chờ.
3. **`menu`**: `GunTuningService`, `GunTuningController`, `GunTuningPanel` theo bản vẽ. Menu này sẽ là phần "Súng" của menu dev chung (lấy, chỉnh mọi món; luồng "Thiết kế giá trị và mạng lưới đồ vật" đang thiết kế khung). Viết phần khung (nút bật, danh sách phần, lưu và nạp bản số) thành module riêng, không lẫn code súng, để phần khác gắn vào được. Không phải chờ khung chung xong mới làm; nhưng nếu khung đó đã có trong repo thì gắn vào, không dựng menu thứ hai.
4. Tuán bắn thử, sửa số trong menu, bấm "Xuất số". Người làm ghi số đó vào `tools/gun-balance/sung.py` hoặc `phu_kien.py`, chạy lại `xuat.py`, rồi chép sang `Data/`.

Sáu khẩu mẫu `wpn_*_sample` giữ lại tới khi đồ rơi, gói khởi đầu và lính đã chuyển sang khẩu mới. Xóa sớm thì hồ sơ cũ có món không đọc được.

**Chỗ dễ sai:** Play trong Studio dùng kho giả, tắt là mất. Bản số đã lưu phải nằm ở một kho riêng, tách khỏi hồ sơ người chơi, để vẫn còn sau khi Stop. Không đụng `ProfileStore`. Đọc mục "Bản Dev và bản chính" trong `docs/data.md` trước khi làm.

## File được sửa

Danh sách ở mục "File sẽ sửa" của phiếu demo, cộng `docs/tasks/GD4-chinh-sung.md`, `docs/demos/GD4-chinh-sung.md`, `docs/demos/bang-chung/GD4-SUNG/`, `docs/design/GD4/`, `tools/gun-balance/`, `docs/DEVLOG.md`. Nhánh `codex/gd4-sung-*` được CI cho sửa các vùng này; các nhánh `codex/*` khác vẫn theo luật cũ.

## Tự kiểm tra (chạy và dán kết quả vào PR)

```
python3 tools/gun-balance/xuat.py --kiem
stylua --check src tests tools
selene src tests tools
lune run tests/run
rojo build default.project.json --output build/ExtractionGame.rbxl
rojo build base.project.json --output build/ExtractionGame-Base.rbxl
lune run scripts/check-places
```

Trên Windows dùng `python` thay `python3`.

## Dừng lại hỏi Tuán khi

- Muốn đổi một điều trong mục "Luật Tuán đã chốt".
- Gặp một điều trong danh sách chưa quyết dưới đây mà phần đang làm cần tới.

**Chưa quyết:**

- Tỉ lệ gây chảy máu, gãy xương, chấn thương của 20 khẩu. Đề xuất TẠM: lấy tỉ lệ của khẩu mẫu cùng nhóm, nhân với sát thương mới chia sát thương khẩu mẫu, vì giờ cần nhiều viên hơn để hạ người.
- Bắn tỉa có xuyên thêm một người như khẩu mẫu (`pierce = 1`) không. Đề xuất TẠM: giữ.
- SPAS-12 ở chế độ bơm tay bắn nhanh bao nhiêu. Đề xuất TẠM: 105 phát mỗi phút như Remington 870, số khác giữ nguyên.
- Quỹ đạo giật riêng từng khẩu. Khung có mục này nhưng chưa có số; tạm dùng giật ngang ngẫu nhiên như hiện nay.
- Giá súng, phụ kiện, đạn; đưa 20 khẩu vào đồ rơi, cửa hàng, lính.
- Bốn đề xuất cảm giác bắn: súng bám tâm nhanh chậm theo nhóm, tiếng riêng từng nhóm, vệt đạn, thử giấu tên.

## Bằng chứng trong PR

Như mục "Bằng chứng đính trong PR" của phiếu demo. Người làm không tự merge.
