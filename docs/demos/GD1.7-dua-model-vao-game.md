# Phiếu demo GĐ1.7: Đưa model có sẵn vào game

- **Mã task:** GĐ1.7
- **Người làm:** Claude (luồng "GĐ1 đưa model vào game")
- **Nhánh:** `claude/project-thread-pg22xh` (nhánh của luồng; xếp trên PR 47 của hợp đồng GĐ1.0, merge sau PR 47)
- **Hợp đồng dùng:** GĐ1.0 bản 4 (PR 47): `Contracts/Assets` (ModelEntry, Grip, Support, Muzzle, điểm thân R15, BackWeapon1/2Attachment), `ItemDef.model`.
- **Brief:** không có (không giao Codex; model đã có sẵn)
- **Bản thiết kế đã duyệt:** không dựng model mới. Tuán cho dùng nguyên model có sẵn trong `assets/models/Model Game` ngày 19/12 ("model đã có sẵn 1 vài cái thì dùng luôn, về sau sửa thì vẫn sửa được"), giữ màu và texture gốc. Khung súng `docs/design/model/khung-sung.md` cho chiều dài súng trường mẫu 3,0 stud.
- **Trạng thái:** Đã duyệt theo phiếu giai đoạn `docs/demos/GD1-vat-pham-chien-dau.md` (Tuán "Xác nhận" 19/12). Dừng hỏi khi: P0, P1; phải làm khác phiếu; hết mỗi đợt; việc của Tuán (khóa API, merge, publish).

## Mục tiêu
49 món của GĐ1 có model thật trong game: cầm đúng tay, chĩa đúng hướng, mặc đúng chỗ trên nhân vật R15, có icon cho ô đồ. Model chưa tải lên hay chưa được Roblox duyệt thì code nhận khối xám đúng cỡ, đúng tên điểm gắn, nên các luồng khác viết code ngay từ bây giờ và model thật thay vào sau mà không sửa code.

## Nguồn
- Tệp chia việc GĐ1 mục 5 (`/mnt/project-files/trien-khai/GD1/GD1-chia-viec.md`), phiếu giai đoạn GĐ1.
- Model nguồn: `assets/models/Model Game` (Codex dựng, FBX + Blender + ảnh xem trước + bảng màu).
- Tài liệu Roblox: xuất FBX từ Blender cho Studio (đơn vị, trục Z trước Y lên, nhúng texture); Open Cloud Assets API (tải FBX thành Model, tải PNG thành Image); `InsertService:LoadAsset`.
- Skill `roblox-game-builder` phần `tai-nguyen.md` mục "Làm cả lô" (một danh sách, chạy khô trước, sổ ghi tệp đã tải, một script chung cho cả lô, khóa API chỉ trong biến môi trường).

## Ràng buộc
- Giữ màu, texture, dáng của model gốc. Không tô lại theo nét cọ (việc của GĐ5).
- Tên hiển thị trung tính và tạm (khóa chuỗi trong Data). Mã model trùng mã món. Thư mục nguồn của Codex mang tên súng thật, chỉ ghi trong cột "Nguồn" để lần lại, không hiện cho người chơi.
- Tải lên Roblox là việc của Tuán: Tuán tạo khóa Open Cloud trên tài khoản chủ game và tự đặt vào biến môi trường `ROBLOX_ASSET_KEY` trên máy TJOL. Không dán khóa vào chat, không ghi vào tệp, không đưa lên git.
- Chạy khô trước; lần tải thật đầu tiên chỉ một món.
- Máy kiểm số tam giác, cỡ, điểm gắn trước khi đưa Tuán xem.

## Quyết định số đo của Claude (CLAUDE.md: cỡ theo stud, điểm cầm, điểm gắn, hướng là việc của Claude)
| Nhóm | Tỉ lệ | Lý do |
|---|---|---|
| Súng, dao | 1 m của Codex = 2,976 stud | Súng trường mẫu dài đúng 3,0 stud như khung súng đã duyệt; các súng khác cùng tỉ lệ để giữ cỡ tương đối thật |
| Súng bắn tỉa | co thêm cho dài 4,0 stud | Tỉ lệ chung cho dài 4,4 stud, gần bằng người cao 5 stud; TẠM, Tuán chỉnh khi xem |
| Giáp, giáp đầu, balo, đồ sửa giáp, thuốc, đồ ăn uống | 0,28 m = 1 stud (tỉ lệ Codex dùng khi dựng trên khung R15) | Đồ mặc đã khớp khung R15 trong tệp Blender của Codex |

- **Trục (trục Roblox):** X sang phải, Y lên, -Z là mặt trước. Súng và dao: nòng hay mũi chĩa -Z, phía trên súng là +Y (đúng hợp đồng). Đồ mặc: mặt trước nhân vật là -Z.
- **Điểm gắn:** tính từ tâm hộp bao của mảnh (gốc của MeshPart), góc 0.
  - Grip: Empty `RightGripAttachment` của Codex. Support: Empty `LeftHandTarget`. Muzzle: tâm lát cắt 3% ở mút trước của nòng.
  - Đồ mặc: Empty `HatAttachment`, `BodyBackAttachment` của Codex; điểm còn lại (thân trước, bụng, hai vai) đặt trên khung R15 trong tệp Blender của Codex theo vị trí tương đối đo trên avatar R15 thật trong Studio ngày 20/12/2026 (thân trước gần tâm UpperTorso, bụng ở mặt dưới LowerTorso, vai cao 3,75 và lệch vào trong 0,2). Đổi điểm không đổi hình khối, nên tệp đã tải lên vẫn dùng được.
- **Mảnh giáp:** Vest (thân, `BodyFrontAttachment`), LowerGuard (bụng, `WaistFrontAttachment`, từ cấp 3), Pauldron_L và Pauldron_R (vai, `Left/RightShoulderAttachment`, từ cấp 5) để giáp vai chạy theo tay.
- **Ngưỡng tam giác (cảnh báo):** súng 8.000, dao 5.000, đồ cầm 9.000, giáp và giáp đầu 10.000, balo 5.000; một mảnh tối đa 20.000 (giới hạn Roblox). Ảnh texture tối đa 1024 px.

## Đã chọn (49 món)
| Nhóm | Mã model | Nguồn trong `Model Game` |
|---|---|---|
| Súng (một khẩu mỗi nhóm) | `wpn_pistol_sample`, `wpn_smg_sample`, `wpn_shotgun_sample`, `wpn_rifle_sample`, `wpn_sniper_sample`, `wpn_mg_sample` | Gun/Glock17, MP5, Remington870, AK47, AWM, M249 |
| Dao | `wpn_knife` | Knife/KABARUSMC |
| Giáp thân cấp 1 đến 7 | `gear_armor_t1` đến `gear_armor_t7` | armor/C1 đến C7 |
| Giáp đầu cấp 1 đến 7 | `gear_helmet_t1` đến `gear_helmet_t7` | helmet/C1 đến C7 |
| Đồ sửa giáp, sửa giáp đầu cấp 1 đến 7 | `gear_repair_armor_t1..t7`, `gear_repair_helmet_t1..t7` | armor repair kit (C1 đến C6, Combo C7) |
| Thuốc | `med_bandage`, `med_first_aid`, `med_gauze`, `med_splint`, `med_painkillers`, `med_trauma_kit`, `med_surgical_kit` | medical/FirstAidPouch, FirstAidBox, Gauze, Splint, Painkillers, TraumaKit, ComprehensiveKit |
| Balo 10, 25, 45, 70 lít | `gear_backpack_small`, `_sample`, `_large`, `_xl` | balo/R15_Worn_Vol02 |
| Đồ ăn uống | `item_energy_drink`, `item_canned_food`, `item_water_bottle` | drink, food |

Đèn pin và mũ đèn chưa có model nguồn: khối xám dự phòng (`Models/Shape.fallback`). Đạn chỉ cần icon (làm ở đợt 4).

## Sẽ làm
**Đợt 1 (PR này):**
1. `tools/models/danh_sach_gd1.json`: danh sách 49 món (mã, nguồn, nhóm, cỡ riêng nếu có).
2. `tools/models/chuan_hoa.py` (Blender 5.3 qua `bpy`): một script cho cả lô. Nhập FBX của Codex, đổi tỉ lệ và hướng, gộp mảnh, ảnh texture tối đa 1024, đo hộp bao, tam giác, điểm gắn; xuất `assets/export/models/<mã>.fbx` (Z trước, Y lên, nhúng texture), `assets/export/textures/<mã>.png` (dự phòng), icon `assets/export/icons/<mã>.png` (512 px, nền trong), ảnh kiểm `assets/renders/GD1/<mã>.png` (đồ cầm: nhìn ngang có dấu Grip đỏ, Support xanh dương, Muzzle xanh lá; đồ mặc: trên thân R15 khối, nhìn trước và nhìn ngang), `tools/models/so_do_gd1.json`. Ảnh kiểm từng món không đưa lên git (sinh lại được); ba ảnh tổng nằm ở `docs/design/model/GD1/`. Tệp trong `assets/export/` là Git LFS: phiên cloud không đẩy được LFS, nên chạy script trên máy TJOL (Blender 5.3.1 có sẵn) rồi đưa lên git từ đó, cùng sổ tải lên.
3. `tools/models/ghi_danh_muc.py`: sinh `src/Shared/Models/Catalog.luau` (danh mục, tâm mảnh, mã asset sau khi tải) và `docs/design/model/GD1/bang-so-do.md` (bảng số đo).
4. `tools/models/tai_len.py` (chép từ kho, thêm `--chi` để tải một món): tải qua Open Cloud, sổ `assets/export/tai_len.json`.
5. `src/Shared/Models/Shape.luau` (logic thuần): mục model của một món (danh mục hoặc khối dự phòng theo nhóm), bố cục mảnh, tên MeshPart, tỉ lệ co khi cỡ nạp về lệch, kiểm mục dựng được.
6. `src/Shared/Models/Spawner.luau` (server và client): `spawn(id)`, `spawnForItem(def)`, `attach(model, character, target?)`, `onReady(id, fn)`, `isReal`, `icon(id)`. Model thật nếu đã nạp, không thì khối xám đúng cỡ, đúng tên mảnh và điểm.
7. `src/Server/Services/ModelService.luau` (mọi place): nạp mục có `assetId` bằng `InsertService:LoadAsset`, ghép MeshPart theo tên, kiểm cỡ (lệch đều thì co, lệch trục thì giữ khối xám và báo lỗi), gỡ script lẫn trong gói, gán texture dự phòng nếu gói thiếu, đặt vào `ReplicatedStorage.Models`.
8. `tests/Models.spec.luau`: mọi món có model đều có mục đúng loại, không mục thừa; mục dựng được; súng chĩa -Z, súng trường 3 stud, bắn tỉa 4 stud; có FBX và icon; tỉ lệ co; khối dự phòng đủ điểm.
9. Thử tải một món (`wpn_rifle_sample`) lên Roblox trên máy TJOL rồi nạp trong Studio: kiểm cỡ, hướng, texture, đo điểm thân R15 thật và sửa các điểm TẠM.

**Đợt 2:** tải giáp thân, giáp đầu, 6 súng, dao; ghi mã asset vào danh mục; ảnh trong game cạnh ảnh kiểm cùng góc; model trên nhân vật R15.
**Đợt 3:** thuốc, đồ sửa giáp, balo.
**Đợt 4:** đồ ăn uống, cả bộ icon (kể cả icon đạn), ghi `iconId` vào danh mục.

## Không làm trong task này
- Dựng hay sửa hình model, tô lại theo nét cọ, ~90 model còn lại trong thư mục.
- Code hiện đồ trên người (`GearVisualService`, luồng GĐ1.5) và cầm súng (`WeaponService`, luồng GĐ1.3): hai luồng đó gọi `Models/Spawner`.
- Hoạt ảnh cầm, tay trái đỡ súng (điểm Support có sẵn cho việc đó).
- Publish.

## File sẽ sửa
`tools/models/`, `assets/export/`, `assets/renders/GD1/`, `src/Shared/Models/` (Catalog, Shape, Spawner), `src/Server/Services/ModelService.luau`, `tests/Models.spec.luau`, `docs/design/model/GD1/`, phiếu này.

## Cách chạy lại script
Máy có Blender 5.3 (như TJOL), từ gốc repo; Python của Blender không có Pillow nên bỏ qua ảnh kiểm, vẫn có FBX, texture, icon:
```
blender -b --factory-startup --python-exit-code 1 -P tools/models/chuan_hoa.py --
```
Máy có Python 3 và `pip install bpy==5.3.1 pillow` (như phiên cloud):
```
python tools/models/chuan_hoa.py                 # cả lô, có ảnh (khoảng 20 phút)
python tools/models/chuan_hoa.py --khong-anh     # chỉ FBX, texture, số đo (vài phút)
python tools/models/chuan_hoa.py --chi wpn_rifle_sample
python tools/models/ghi_danh_muc.py              # sinh Catalog.luau và bảng số đo
```

## Việc của Tuán: thử tải một món (đợt 1)
1. Đăng nhập Creator Dashboard bằng tài khoản chủ game Extraction Dev, vào Open Cloud > API Keys, tạo khóa: quyền Assets đọc và ghi, giới hạn IP máy TJOL (hoặc 0.0.0.0/0 nếu IP đổi), hạn ngắn.
2. Trên TJOL, tự đặt khóa vào biến môi trường người dùng `ROBLOX_ASSET_KEY` (không gửi khóa cho ai).
3. Lấy mã người dùng (số trong địa chỉ trang hồ sơ Roblox của tài khoản chủ game).
4. Chạy khô rồi chạy thật một món (trong thư mục repo, nhánh này, sau `git lfs pull`):
```
python tools/models/tai_len.py assets/export --user <mã người dùng> --chi models/wpn_rifle_sample.fbx
python tools/models/tai_len.py assets/export --user <mã người dùng> --chi models/wpn_rifle_sample.fbx --chay
```
Hoặc bảo Claude chạy qua Remote Control sau khi khóa đã nằm trong biến môi trường.

Đã làm 20/12/2026: súng trường là asset 120651638594357, Roblox duyệt ngay. Studio trên TJOL đăng nhập tài khoản khác chủ asset, nên `InsertService:LoadAsset` báo "Requester does not have permission for Asset": game phải được cấp quyền Use cho từng model ([Asset privacy](https://create.roblox.com/docs/projects/assets/privacy), [LoadAsset với asset được chia sẻ](https://devforum.roblox.com/t/extending-insertserviceloadasset-to-shared-model-meshpart-assets/3891135)). Bước thêm:

5. Thêm quyền Asset Permissions: Write cho khóa (Creator Dashboard > Open Cloud > API Keys > sửa khóa).
6. Cấp quyền Use cho game Extraction Dev (universe 10788644661), thử một món rồi cả lô; công cụ gọi `PATCH asset-permissions-api/v1/assets/permissions` (beta), 50 món mỗi lần, ghi `quyen` vào sổ. Quyền đã cấp không gỡ được; chỉ cấp cho game của Tuán. Game chính sau này cấp riêng.

Kết quả 20/12/2026 04:38Z: game Extraction Dev đã có quyền Use với súng trường, nhưng Studio vẫn báo "User is not authorized to access Asset": Roblox đòi cả game lẫn chính tài khoản Studio có quyền dùng. Server thật của game không vướng (game và asset cùng chủ). Tuán chọn (thẻ, 04:41Z): cấp quyền Use cho tài khoản Studio, qua `--cap-quyen-nguoi <userId>` (cùng API, subjectType User; Roblox có thể đòi hai tài khoản là bạn bè). Không được thì cấp tay trên Creator Hub (asset > Permissions > Collaborators).

Kết quả cả lô 20/12/2026 05:11Z (Tuán đồng ý 05:04Z): 48 model và 49 icon tải lên bằng thanhtuanse05, 0 lỗi; cả 98 asset có quyền Use cho game Dev và MCG_LTB. 49 model Approved; 49 icon đang Roblox xét (Reviewing), chạy `tai_len.py assets/export --kiem` để cập nhật. Thư mục `textures/` không tải vì texture nhúng trong FBX lên đủ. Sổ và ảnh Studio đẩy từ TJOL (commit 1125922).
```
python tools/models/tai_len.py assets/export --cap-quyen 10788644661 --chi models/wpn_rifle_sample.fbx --chay
python tools/models/tai_len.py assets/export --user <mã người dùng> --cap-quyen 10788644661 --chay   # cả lô: tải rồi cấp
```

## Cách xem (Tuán tự làm)
1. `git fetch origin claude/project-thread-pg22xh` rồi `git checkout claude/project-thread-pg22xh`, `git lfs pull` (tệp xuất có sau khi chạy script trên TJOL).
2. Mở `docs/design/model/GD1/tong-icon.png`: 49 icon, mỗi món nhìn ra ngay là gì.
3. Mở `docs/design/model/GD1/tong-do-cam.png`: súng chĩa sang phải ảnh, dấu đỏ ở báng cầm, xanh lá ở đầu nòng.
4. Mở `docs/design/model/GD1/tong-do-mac.png`: giáp, giáp đầu, balo ngồi đúng chỗ trên thân R15 khối.
5. Mở `docs/design/model/GD1/bang-so-do.md`: cỡ stud, tam giác, mảnh, điểm gắn từng món.
6. Sau khi tải thử một món: Play place trận trong Studio, Output có dòng `model: nạp xong 1/1 model thật`; súng trường hiện đúng cỡ, đúng màu (Claude chụp ảnh cạnh ảnh kiểm cùng góc).

## Bằng chứng đính trong PR
Ba ảnh tổng ở trên, bảng số đo, output `lune run tests/run`, `rojo build` hai place, chạy khô `tai_len.py`. Sau lần tải thử: ảnh Studio của súng trường cạnh ảnh kiểm cùng góc, và trên tay nhân vật R15.

## Tiêu chí đạt
- [ ] Mọi món có model trong Data có mục danh mục; test Lune xanh
- [ ] Không món nào vượt ngưỡng tam giác của nhóm; ảnh texture tối đa 1024
- [ ] Ảnh kiểm: súng chĩa đúng hướng, chỗ cầm ở báng, đầu nòng ở mút trước; đồ mặc ngồi đúng chỗ
- [ ] Tải thử một món: model nạp trong Studio đúng cỡ (lệch dưới 2%), đúng hướng, có màu
- [ ] Chưa có mã asset thì game vẫn chạy với khối xám, Output không đỏ
- [ ] CI xanh

## Điều chưa biết (kiểm ở lần tải thử)
- Roblox có giữ texture nhúng trong FBX khi tải qua Open Cloud không. Không giữ thì tải `assets/export/textures/<mã>.png` thành ảnh và ghi vào `Catalog.textures` (đã có đường dự phòng trong ModelService).
- Bộ nhập của Roblox có đổi đơn vị hay trục không. ModelService đã tự co khi lệch đều và báo lỗi khi lệch trục.
- Hướng và vị trí thật của `RightGripAttachment` và các điểm thân trên R15 của game (hiện lấy theo khung R15 trong tệp Codex). Grip góc 0 cho nòng chĩa theo trục -Y của bàn tay, tức chĩa ra trước khi tay giơ ngang như tư thế cầm đồ mặc định.
- Thời gian Roblox duyệt asset mới.

## Câu hỏi cho Tuán (nếu có)
Không có câu hỏi chặn việc. Cỡ súng bắn tỉa (4,0 stud) và đồ sửa giáp (dài khoảng 1,9 stud) là số TẠM, Tuán xem ảnh rồi chỉnh nếu thấy to hay nhỏ.
