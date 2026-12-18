# Brief X1: hình khối súng trường mẫu `wpn_rifle_sample`

- **Giao cho:** Codex
- **Nhánh:** `codex/x1-wpn-rifle-sample`
- **Phụ thuộc:** không. Đây là model đầu tiên của nhóm súng.
- **Thời lượng dự kiến:** 1-2 giờ
- **Bản phân tích đã duyệt (Tuán, 2026-12-18):** `docs/design/model/wpn_rifle_sample-phan-tich.png`
- **Khung của nhóm:** `docs/design/model/khung-sung.md` (phần A đã chốt)

## Mục tiêu

Dựng **hình khối** của khẩu súng trường mẫu bằng script Blender, đúng bộ phận, kích thước và điểm gắn trong bản phân tích. Không tô màu, không vẽ texture: Claude tô nét cọ sau khi hình khối qua kiểm. Model này sẽ thành khung cho mọi khẩu súng về sau, nên đúng số quan trọng hơn nhanh.

## Đọc trước

1. `AGENTS.md` (mục "chỉ làm theo bản phân tích và khung của nhóm").
2. `docs/design/model/wpn_rifle_sample-phan-tich.png`: nhìn ô 1 (ảnh mẫu đánh số), ô 3 (giữ và lược), ô 4 (sơ đồ khối).
3. `docs/design/model/khung-sung.md` phần A.
4. `.agents/skills/blender-lowpoly-asset/SKILL.md` (cách xuất, render, ghi meta). Chỗ nào chọi với khung thì khung thắng.

Ảnh mẫu trong bản phân tích chỉ để học dáng và phong cách. Không chép từng chi tiết riêng của ảnh, không đặt tên súng thật ở bất cứ đâu.

## Vòng sửa 2 (2026-12-18): chờ Tuán chọn hướng, đừng dựng tiếp theo bảng vòng 1

Bản dựng lại theo bảng vòng 1 làm đúng số nhưng đường bao chỉ trùng ảnh mẫu 83%; model tham chiếu trong skill `roblox-field-weapon` trên máy Tuán đạt 96% (`docs/design/model/wpn_rifle_sample-so-sanh-vong-2.png`). Lỗi ở bảng và cách giao của Claude:

- Góc chụp ước sai nên **mọi bề dày trong bảng dưới đều dư** (thân 0,30 trong khi đúng khoảng 0,21).
- Bảng ép gộp các khối hộp thành hai lưới, một quy tắc vát theo cỡ khối, và cấm thêm chi tiết.
- Không có tiêu chí giống ảnh mẫu.

Tuán đang chọn: dùng model tham chiếu làm khẩu đầu, hay Codex dựng lại. Phạm vi vòng 2 ghi vào đây sau khi Tuán chọn. Dù hướng nào, từ giờ áp dụng mục "đích là ảnh mẫu" của `AGENTS.md`, với các số sau cho khẩu này:

- **Ảnh mẫu:** `docs/design/model/wpn_rifle_sample-anh-mau.png`.
- **Máy ảnh đối chiếu:** trực giao, nhìn từ bên phải súng, xoay ngang 20,5° về phía đầu nòng, ngẩng 13,4° (hướng từ model tới máy ảnh trong Blender khoảng (-0,911; -0,341; 0,232)). Thay góc 14° và 10° của `ref_angle.png`.
- **Mốc độ trùng:** 0,93 (theo khung súng). Lệnh: `blender -b -P tools/likeness.py -- docs/design/model/wpn_rifle_sample-anh-mau.png assets/renders/wpn_rifle_sample/ref_match.png --moc 0.93 --out assets/renders/wpn_rifle_sample/ref_diff.png`.
- **Model tham chiếu 3D:** được mở model trong skill `roblox-field-weapon` để đo tỉ lệ từng phần và học cách xử lý cạnh. Không chép tệp vào repo, không dùng tên súng thật ở bất cứ đâu.

## Vòng sửa 1 (2026-12-18): bảng số đo lại

Bảng số của vòng đầu do Claude ước lượng bằng mắt nên lệch ảnh mẫu: hộp thân, tay cầm, vòng cò và băng đạn nằm lệch về phía nòng khoảng 0,2 stud, báng quá dài, đầu ruồi quá cao và mảnh, chiều cao tổng dư 0,19. Codex đã dựng đúng bảng cũ; lỗi nằm ở bảng. Bảng dưới đây đo lại bằng lưới stud chồng lên ảnh mẫu và đã dựng thử ra đúng dáng.

- Bằng chứng: `docs/design/model/wpn_rifle_sample-do-lai.png` (đường bao bảng cũ và bảng mới chồng lên ảnh mẫu) và `docs/design/model/wpn_rifle_sample-so-sanh-vong-1.png` (ảnh mẫu, model vòng đầu, bản dựng thử theo bảng mới).
- **Bảng này thay ô 4 (sơ đồ khối) và các số "cao 1,45" của bản phân tích.** Ô 1, 3, 5 của bản phân tích vẫn đúng.
- **Phân vai (Tuán chốt 2026-12-18):** Codex chỉ tạo model. Kích thước theo stud, điểm gắn, gốc và hướng trong Roblox do Claude quyết và chịu trách nhiệm. Script của vòng đầu đã có sẵn phần điểm gắn, đặt gốc và meta, nên vòng này chỉ thay số theo bảng "Điểm gắn" cho script chạy; không cần cân nhắc hay hỏi về các số đó. Sau khi hình khối qua kiểm, Claude tách phần này sang công cụ của mình.
- Việc của vòng này: sửa hằng số và thân script theo bảng mới, xuất lại FBX, meta, năm ảnh render, cập nhật phiếu demo, đẩy tiếp lên PR đang mở. Không mở PR mới.

## Thông số (bằng số đo)

Hệ tọa độ của bảng: **L** chạy dọc súng, 0 ở mặt sau đế báng, 3,00 ở đầu nòng. **H** là chiều cao, 0 ở trục nòng, dương là lên. **T** là bề dày, chia đều hai bên mặt phẳng giữa. Đơn vị stud. Đa giác ghi theo đỉnh (L; H).

Đổi sang Blender: nòng hướng về **-Y**, H là **+Z**, T dọc **X**. **Gốc model đặt tại điểm Grip** (L 0,60 · H -0,40 · giữa bề dày).

| # | Bộ phận | Tên object | Chất | Hình | L | H | T |
|---|---|---|---|---|---|---|---|
| 1 | Hộp thân | gộp vào `Body` | kim_loai | hộp | 0,52 đến 1,375 | -0,17 đến 0,10 | 0,30 |
| 1a | Khối đỡ tay cầm | `Body` | kim_loai | hộp | 0,54 đến 0,80 | -0,22 đến -0,17 | 0,20 |
| 2 | Nắp thân, phần gù | `Body` | kim_loai | đa giác (0,54; 0,10) (0,66; 0,21) (0,93; 0,21) (1,02; 0,15) (1,02; 0,10) | | | 0,26 |
| 2a | Nắp thân, bậc thấp phía trước | `Body` | kim_loai | hộp | 1,00 đến 1,17 | 0,10 đến 0,15 | 0,26 |
| 3 | Báng | `Body` | go | đa giác 8 đỉnh (0,08; 0,10) (0,38; 0,10) (0,46; 0,06) (0,52; 0,06) (0,52; -0,17) (0,36; -0,26) (0,28; -0,35) (0,08; -0,42) | | | 0,26 |
| 4 | Đế báng | `Body` | kim_loai | hộp | 0,00 đến 0,08 | -0,44 đến 0,12 | 0,28 |
| 5 | Tay cầm | `Body` | go | đa giác (0,555; -0,22) (0,785; -0,22) (0,69; -0,58) (0,60; -0,61) (0,43; -0,535) | | | 0,22 |
| 6 | Ốp tay | `Body` | go | đa giác (1,375; -0,19) (1,63; -0,19) (1,70; -0,15) (2,085; -0,15) (2,085; 0,10) (1,375; 0,10) | | | 0,30 |
| 6a | Hai khe thuôn mỗi bên ốp tay | `Body` | khe | lõm sâu 0,02, dài 0,175, cao 0,06, bo tròn hai đầu | bắt đầu ở 1,58 và 1,81 | -0,08 đến -0,02 | |
| 7 | Ống trên nòng | `Body` | kim_loai | trụ đường kính 0,10 | 1,375 đến 2,04 | tâm 0,19 | |
| 7a | Khối kẹp sau | `Body` | kim_loai | hộp | 1,46 đến 1,57 | 0,10 đến 0,26 | 0,20 |
| 7b | Khối kẹp trước | `Body` | kim_loai | đa giác chữ L ngược (2,04; 0,27) (2,20; 0,27) (2,20; -0,13) (2,085; -0,13) (2,085; 0,10) (2,04; 0,10) | | | 0,20 |
| 8 | Nòng | `Body` | kim_loai | trụ đường kính 0,14 | 2,20 đến 2,73 | tâm 0 | |
| 9 | Khối đầu ruồi | `Body` | kim_loai | đế hộp L 2,45 đến 2,63, H -0,11 đến 0,08, T 0,20; cọc tứ giác (2,47; 0,08) (2,66; 0,08) (2,71; 0,31) (2,54; 0,31), T 0,18, có **lỗ tam giác xuyên ngang** đỉnh (2,535; 0,14) (2,625; 0,14) (2,62; 0,23) | | | |
| 10 | Loa nòng | `Body` | kim_loai | trụ đường kính 0,20 | 2,73 đến 3,00 | tâm 0 | |
| 11 | Băng đạn | **`Magazine`** (mesh rời) | kim_loai | hai đường cong bậc hai. Cạnh sau: (1,08; -0,17), điểm điều khiển (1,081; -0,59), (1,33; -0,91). Cạnh trước: (1,37; -0,17), điểm điều khiển (1,401; -0,5285), (1,60; -0,705) | | | 0,18 |
| 11a | Đế băng đạn | `Magazine` | kim_loai | tứ giác (1,314; -0,922) (1,616; -0,693) (1,637; -0,721) (1,335; -0,950) | | | 0,22 |
| 12 | Vòng cò | `Body` | kim_loai | thanh gấp (0,74; -0,30) (1,03; -0,34) (1,07; -0,30) (1,07; -0,17) (1,03; -0,17) (1,03; -0,29) (0,74; -0,26): đầu sau cắm vào mặt trước tay cầm, đầu trước dựng lên đáy hộp thân | | | 0,08 |
| 12a | Cò | `Body` | kim_loai | thanh dày 0,04, rộng 0,04, hơi ngả về trước | 0,89 đến 0,96 | -0,27 đến -0,17 | 0,04 |
| 13 | Cần gạt | `Body` | kim_loai | thanh nổi (0,83; -0,10) (1,11; -0,04) (1,11; 0,00) (0,83; -0,06), nhô 0,04 ở bên phải | | | |
| 14 | Tay kéo | `Body` | kim_loai | khối 0,06 × 0,05, nhô 0,06 ở bên phải | 0,93 đến 0,99 | 0,02 đến 0,07 | |
| 14a | Khe nhả vỏ | `Body` | khe | mặt phẳng bên phải, **không khoét**, chỉ gán vật liệu `khe` | 0,74 đến 0,95 | 0,03 đến 0,08 | |
| 15 | Khối thước ngắm | `Body` | kim_loai | hộp | 1,17 đến 1,375 | 0,10 đến 0,27 | 0,24 |

Kích thước tổng phải ra: dài **3,00** · cao **1,26** (từ H -0,95 đến 0,31, sai lệch 0,01 do vát là chấp nhận được) · dày **0,36** (thân 0,30 cộng tay kéo nhô 0,06 ở bên phải).

**Giới hạn bề dày:** vòng đầu brief ghi "dày nhất 0,30" trong khi thân 0,30 còn tay kéo nhô thêm, hai số chọi nhau. Chốt lại: **thân 0,30, cả khẩu tính tay kéo 0,36**. Bỏ phương án thân 0,24.

**Chỗ nối:** hai khối kề nhau thì cho lấn vào nhau 0,01 đến 0,02 thay vì áp mặt trùng khít (bản dựng thử bị mất cả thân khi khối thước ngắm áp trùng mặt với hộp thân). Số trong bảng là mặt nhìn thấy; phần lấn nằm khuất bên trong khối kia.

**Luật hình khối (từ khung):**

- Cạnh vát **một nấc**. Khối lớn (1, 2, 4, 6): rộng 0,03. Báng (3): vát rộng 0,05 trên hai vành bên, giữ nguyên đường bao gấp khúc. Khối cỡ vừa (1a, 2a, 7a, 7b, 9, 15): rộng 0,02, vì vát 0,03 trên khối dài 0,11 làm khối thành hình đai ốc. Khối nhỏ (12, 12a, 13, 14): vát 0,01 hoặc không vát.
- Bộ phận hình đa giác (2, 3, 5, 6, 7b, cọc đầu ruồi, 11): chỉ vát hai vành bên, không vát các cạnh của đường bao, để đường bao đúng số.
- Trụ **10 cạnh**, tô mịn (smooth) quanh thân, phẳng ở hai đầu.
- Không có chi tiết nổi nhỏ hơn 0,06 và không có chỗ mỏng hơn 0,04 (cần gạt đã nâng lên cao 0,04, nhô 0,04 cho đủ ngưỡng).
- Lòng nòng: lõm sâu 0,03 ở đầu loa nòng, gán `khe`. Khe trên loa nòng **không làm**, Claude vẽ sau.
- Không làm đinh tán, chốt, gân băng đạn, tấm ốp trước hộp thân, mặt phía trong.
- Tối đa **2.500 tam giác** cho cả hai mesh (bản dựng thử ra khoảng 1.550).
- Hai mesh: `Body` và `Magazine`. Mỗi mesh kín, không cạnh hở, không mặt trùng, không tam giác cắt nhau, normal hướng ra ngoài.
- Ba vật liệu tạm, tên đúng như sau, màu nào cũng được: `kim_loai`, `go`, `khe`.
- UV: **chưa cần trải**. Claude trải lại khi tô.

**Điểm gắn** (phần của Claude; vòng này chỉ thay số vào script đang có. Mỗi điểm là một Empty, trục -Y của Empty hướng về phía nòng trừ khi ghi khác). Vị trí đổi theo bộ phận đã dời:

| Empty | L | H | Lệch ngang | Ghi chú |
|---|---|---|---|---|
| `Att_Grip` | 0,60 | -0,40 | 0 | giữa tay cầm; trùng gốc model |
| `Att_Support` | 1,75 | -0,15 | 0 | mặt dưới ốp tay |
| `Att_Muzzle` | 3,00 | 0 | 0 | tâm đầu nòng |
| `Att_Mag` | 1,22 | -0,17 | 0 | miệng hộp băng đạn; gốc của `Magazine` đặt tại đây |
| `Att_Eject` | 0,85 | 0,06 | 0,15 về bên phải | trục -Y hướng ra bên phải súng |
| `Att_Back` | 1,00 | 0 | 0,15 về bên trái | trục -Y hướng ra bên trái súng |

Bên phải của súng là bên phải của người cầm khi nòng chĩa ra trước.

**Ảnh `ref_angle.png`:** render **trực giao**, máy ảnh nhìn từ bên phải súng, lệch 14° về phía đầu nòng và 10° từ trên xuống (hướng từ model tới máy ảnh trong Blender khoảng (-0,955; -0,24; 0,17)). Ảnh mẫu gần như trực giao; render phối cảnh với góc lệch lớn làm khó so.

## File được sửa (chỉ những file này)

- `assets/source/wpn_rifle_sample.py`
- `assets/source/lib/blender_lib.py` (tạo mới nếu chưa có: dọn scene, vát, tam giác hóa, xuất FBX, render, ghi meta)
- `assets/export/wpn_rifle_sample.fbx`
- `assets/export/wpn_rifle_sample.meta.json`
- `assets/renders/wpn_rifle_sample/` (ảnh render)
- `docs/demos/X1-wpn-rifle-sample.md`
- thêm một dòng vào `docs/DEVLOG.md`

## Các bước

1. `git fetch && git rebase origin/main`, tạo nhánh `codex/x1-wpn-rifle-sample`.
2. Viết phiếu demo `docs/demos/X1-wpn-rifle-sample.md`, trạng thái "Đã duyệt theo bản phân tích", dẫn đường dẫn bản phân tích. Không dừng chờ.
3. Viết `assets/source/wpn_rifle_sample.py`: **mọi số trong bảng trên là hằng số đặt tên ở đầu tệp**, thân script chỉ dùng tên. Chạy lại phải ra đúng model đó.
4. Xuất FBX (cả hai mesh và sáu Empty), ghi meta đo từ mesh thật.
5. Render nền trắng, bóng nhẹ, vật liệu tạm tô ba màu xám khác nhau để phân biệt chất: `side.png` (nhìn ngang từ bên phải, trực giao), `top.png`, `front.png`, `ref_angle.png` (góc ghi ở mục Thông số), `scale.png` (cạnh một hình nhân vật khối cao 5 stud, súng đặt ở tay phải).
6. Chạy các lệnh tự kiểm, mở PR theo mẫu.

## Tự kiểm tra (chạy và dán kết quả vào PR)

```
blender -b -P assets/source/wpn_rifle_sample.py
lune run tests/run
stylua --check src tests tools
selene src tests tools
```

Script in ra cuối lượt chạy, và bạn dán vào PR:

- số tam giác của `Body`, của `Magazine`, và tổng;
- kích thước bao (dài, cao, dày) của cả khẩu;
- số cạnh hở và số cạnh có hơn hai mặt của từng mesh (phải bằng 0);
- vị trí sáu điểm gắn theo hệ L, H.

## Dừng lại hỏi Tuán khi

- Cần sửa file ngoài danh sách.
- Blender trên máy không chạy nền được.

**Không hỏi Tuán chốt số.** Một số trong bảng không dựng được, hai bộ phận xuyên vào nhau, hay tam giác vượt 2.500: chọn cách giữ đúng đường bao trong bảng, ghi vào mô tả PR dưới mục "Câu hỏi cho Claude" (số nào, vì sao, bạn đã chọn gì), rồi làm tiếp. Claude trả lời và sửa bảng.

Không tự thêm chi tiết cho "đẹp hơn" và không tự đổi kích thước. Thấy chỗ nào xấu thì ghi vào mô tả PR, Claude và Tuán quyết.

## Bằng chứng trong PR

- Năm ảnh render ở bước 5, `side.png` đặt đầu.
- `ref_angle.png` đặt cạnh ô 1 của bản phân tích.
- Output các lệnh tự kiểm.
