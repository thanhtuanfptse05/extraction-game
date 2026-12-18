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

## Thông số (bằng số đo)

Hệ tọa độ của bảng: **L** chạy dọc súng, 0 ở mặt sau đế báng, 3,00 ở đầu nòng. **H** là chiều cao, 0 ở trục nòng, dương là lên. **T** là bề dày, chia đều hai bên mặt phẳng giữa. Đơn vị stud.

Đổi sang Blender: nòng hướng về **-Y**, H là **+Z**, T dọc **X**. **Gốc model đặt tại điểm Grip** (L 0,93 · H -0,36 · giữa bề dày).

| # | Bộ phận | Tên object | Chất | Hình | L | H | T |
|---|---|---|---|---|---|---|---|
| 1 | Hộp thân | gộp vào `Body` | kim_loai | hộp | 0,72 đến 1,55 | -0,16 đến 0,12 | 0,30 |
| 2 | Nắp thân | `Body` | kim_loai | hình thang, đỉnh (0,74; 0,12) (0,80; 0,24) (1,25; 0,24) (1,35; 0,12) | | | 0,26 |
| 3 | Báng | `Body` | go | nêm, đỉnh (0,08; 0,12) (0,72; 0,10) (0,72; -0,14) (0,08; -0,45) | | | 0,26 |
| 4 | Đế báng | `Body` | kim_loai | hộp | 0,00 đến 0,08 | -0,45 đến 0,12 | 0,26 |
| 5 | Tay cầm | `Body` | go | tứ giác, đỉnh (0,84; -0,16) (1,05; -0,16) (0,96; -0,62) (0,72; -0,58) | | | 0,22 |
| 6 | Ốp tay | `Body` | go | hộp | 1,55 đến 2,20 | -0,16 đến 0,06 | 0,30 |
| 6a | Hai khe thuôn mỗi bên ốp tay | `Body` | khe | lõm sâu 0,02, dài 0,17, cao 0,05, bo tròn hai đầu | bắt đầu ở 1,68 và 1,93 | -0,07 đến -0,02 | |
| 7 | Ống trên nòng | `Body` | kim_loai | trụ đường kính 0,12 | 1,55 đến 2,30 | tâm 0,20 | |
| 7a | Khối kẹp sau | `Body` | kim_loai | hộp | 1,62 đến 1,74 | 0,06 đến 0,30 | 0,20 |
| 7b | Khối kẹp trước | `Body` | kim_loai | hộp | 2,18 đến 2,32 | -0,10 đến 0,30 | 0,20 |
| 8 | Nòng | `Body` | kim_loai | trụ đường kính 0,14 | 2,20 đến 2,80 | tâm 0 | |
| 9 | Khối đầu ruồi | `Body` | kim_loai | đế hộp L 2,42 đến 2,56, H -0,10 đến 0,10, T 0,18; cọc tứ giác đỉnh (2,42; 0,10) (2,56; 0,10) (2,63; 0,42) (2,49; 0,42), T 0,10, có **lỗ tam giác xuyên ngang**, cạnh khoảng 0,10 | | | |
| 10 | Loa nòng | `Body` | kim_loai | trụ đường kính 0,20 | 2,78 đến 3,00 | tâm 0 | |
| 11 | Băng đạn | **`Magazine`** (mesh rời) | kim_loai | khối cong về phía trước: miệng L 1,34 đến 1,58 ở H -0,16; đáy L 1,60 đến 1,82 ở H -1,02 đến -0,93 | | | 0,18 |
| 12 | Vòng cò và cò | `Body` | kim_loai | khung chữ U L 1,05 đến 1,33, H -0,33 đến -0,16, tiết diện 0,04 × 0,10; cò là một thanh dày 0,04 | | | |
| 13 | Cần gạt | `Body` | kim_loai | thanh nổi 0,28 × 0,035, nhô 0,03 ở bên phải, nghiêng 8° | 1,00 đến 1,28 | quanh -0,03 | |
| 14 | Tay kéo | `Body` | kim_loai | khối 0,10 × 0,04, nhô 0,06 ở bên phải | 1,20 đến 1,30 | 0,05 đến 0,09 | |
| 14a | Khe nhả vỏ | `Body` | khe | mặt phẳng bên phải, **không khoét**, chỉ gán vật liệu `khe` | 0,95 đến 1,25 | 0,02 đến 0,07 | |
| 15 | Khối thước ngắm | `Body` | kim_loai | hộp | 1,35 đến 1,55 | 0,12 đến 0,30 | 0,22 |

Kích thước tổng phải ra: dài 3,00 · cao 1,44 (từ H -1,02 đến 0,42) · dày nhất 0,30.

**Luật hình khối (từ khung):**

- Cạnh vát **một nấc**, rộng 0,03 đến 0,05, trên mọi khối lớn (1 đến 7b, 9, 11, 15). Khối nhỏ (12, 13, 14) vát 0,01 hoặc không vát.
- Trụ **10 cạnh**, tô mịn (smooth) quanh thân, phẳng ở hai đầu.
- Không có chi tiết nổi nhỏ hơn 0,06 và không có chỗ mỏng hơn 0,04.
- Lòng nòng: lõm sâu 0,03 ở đầu loa nòng, gán `khe`. Khe trên loa nòng **không làm**, Claude vẽ sau.
- Không làm đinh tán, chốt, gân băng đạn, mặt phía trong.
- Tối đa **2.500 tam giác** cho cả hai mesh.
- Hai mesh: `Body` và `Magazine`. Mỗi mesh kín, không cạnh hở, không mặt trùng, normal hướng ra ngoài.
- Ba vật liệu tạm, tên đúng như sau, màu nào cũng được: `kim_loai`, `go`, `khe`.
- UV: **chưa cần trải**. Claude trải lại khi tô.

**Điểm gắn** (mỗi điểm là một Empty, trục -Y của Empty hướng về phía nòng trừ khi ghi khác):

| Empty | L | H | Lệch ngang | Ghi chú |
|---|---|---|---|---|
| `Att_Grip` | 0,93 | -0,36 | 0 | trùng gốc model |
| `Att_Support` | 1,88 | -0,18 | 0 | mặt dưới ốp tay |
| `Att_Muzzle` | 3,00 | 0 | 0 | tâm đầu nòng |
| `Att_Mag` | 1,46 | -0,16 | 0 | miệng hộp băng đạn; gốc của `Magazine` đặt tại đây |
| `Att_Eject` | 1,10 | 0,05 | 0,15 về bên phải | trục -Y hướng ra bên phải súng |
| `Att_Back` | 1,20 | 0 | 0,15 về bên trái | trục -Y hướng ra bên trái súng |

Bên phải của súng là bên phải của người cầm khi nòng chĩa ra trước.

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
5. Render nền trắng, bóng nhẹ, vật liệu tạm tô ba màu xám khác nhau để phân biệt chất: `side.png` (nhìn ngang từ bên phải, trực giao), `top.png`, `front.png`, `ref_angle.png` (cùng góc chéo với ảnh mẫu), `scale.png` (cạnh một hình nhân vật khối cao 5 stud, súng đặt ở tay phải).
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

- Một số trong bảng không dựng được hoặc hai bộ phận xuyên vào nhau theo đúng số đã cho.
- Tổng tam giác vượt 2.500 dù đã làm đúng luật hình khối.
- Cần sửa file ngoài danh sách.
- Blender trên máy không chạy nền được.

Không tự thêm chi tiết cho "đẹp hơn" và không tự đổi kích thước. Thấy chỗ nào xấu thì ghi vào mô tả PR, Claude và Tuán quyết.

## Bằng chứng trong PR

- Năm ảnh render ở bước 5, `side.png` đặt đầu.
- `ref_angle.png` đặt cạnh ô 1 của bản phân tích.
- Output các lệnh tự kiểm.
