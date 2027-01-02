# Phiếu demo GD4-TAY-INSPECT: tay khi Inspect súng và món cấp 7

- **Mã task:** GD4-TAY-INSPECT
- **Người làm:** Claude
- **Nhánh:** `claude/gd4-tay-inspect`
- **Bản thiết kế đã duyệt:** [góc người cầm](../design/GD4/GD4-tay-inspect-nguoi-cam.png), [góc người ngoài](../design/GD4/GD4-tay-inspect-nguoi-ngoai.png)
- **Trạng thái:** Đã duyệt (Tuán bấm “Duyệt, làm luôn” ngày 02/01/2027, D-212)

## Mục tiêu
Tay khi Inspect nhìn gọn và tự nhiên ở cả hai góc: người đang cầm và người đứng ngoài. Lời Tuán: “cái tay hoạt ảnh nó bị lỗi, nhìn rất xấu”; “nó phải là tay vuông kiểu R15”; “kiểu hình thức tay giơ lên, hay bấm vào thôi, ko cần chính xác quá mức”; “phần người ngoài nhìn cho nó tự nhiên hơn chứ ko phải là thấy tay nó khớp tay dị dạng”.

## Sẽ làm
- **Người cầm súng:** giữ tay ba khúc của PR 203 (D-202). Tuán chọn “A. Tay ba khúc của PR 203” ngày 02/01/2027, nên bản vẽ góc người cầm chỉ còn áp cho món cấp 7.
- **Người cầm món cấp 7:** mỗi bên là một bàn tay khối vuông và một cẳng tay cùng màu da, đi lên từ mép dưới màn hình, chỉ đỡ hoặc bấm. Không có ngón.
- **Người ngoài, súng:** hai tay duỗi gần thẳng ra trước, cổ tay thẳng. Súng hạ từ trước mặt xuống trước ngực, cầm ngang, chỉ giữ một phần góc xoay (tối đa 26 độ). Khi xem băng đạn thì băng đứng trên đầu tay trái. Chuyển vào và ra trong 0,3 giây, bị ngắt (bắn, ngắm, chạy) thì 0,1 giây.
- **Người ngoài, món cấp 7:** món đưa ra xa người hơn, hai tay duỗi ra đỡ.
- Tay dài ngắn khác nhau thì dáng nhân theo độ dài tay. Nhân vật R6 dùng cùng vị trí, tay một khúc.

- Sửa kèm: lúc rút băng đạn có khi hiện hai băng cùng lúc (một trong súng, một trên tay), vì mảnh súng tới máy người xem muộn vài khung nên bị bỏ sót (`GunMotion`). Còn một khung hình hiện cả hai là do hai mảnh làm tròn khung khác nhau, nay dùng chung một cách (`GunClip.isLoose`).

## Không làm trong task này
Không đổi động tác của súng và món ở góc người cầm, camera, thời lượng, nút bấm hay luật Inspect.

## File sẽ sửa
`src/Client/InspectHands.luau`, `src/Client/InspectRig.luau`, `src/Client/Gun/` (InspectHold mới, GunRig, GunMotion, ClassicArms), `src/Client/Controllers/` (GunAnimController, InspectController), `src/Shared/Config/InspectPress.luau` (mới), `src/Shared/Util/Inspect.luau`, `tests/Inspect.spec.luau`, `tools/anim/check-inspect-arms.luau`.

## Cách xem (Tuán tự làm)
1. `git checkout claude/gd4-tay-inspect`, bật hai `rojo serve` rồi mở place căn cứ trong Studio.
2. Vào chế độ thử hai người (Test, Clients and Servers, 2 Players).
3. Người thứ nhất cầm súng, bấm I. Ở cửa sổ người thứ nhất: tay ba khúc như bản đang có trong `main`. Ở cửa sổ người thứ hai: súng ngang trước ngực, tay duỗi, khuỷu không gập gắt.
4. Mở túi, chọn một món cấp 7, bấm Inspect và xem ở cả hai cửa sổ.

## Tiêu chí đạt
- [ ] Đủ 20 khẩu và 14 món chạy hết, Output không có dòng đỏ
- [ ] Người ngoài nhìn: cổ tay thẳng, góc gập khuỷu dưới 45 độ (mô phỏng 20 khẩu: lớn nhất 42 độ), súng không cắm vào đầu hay thân
- [ ] Người cầm nhìn: cánh tay luôn đi ra khỏi mép dưới màn hình, không thấy đầu cụt
- [ ] Xong Inspect, nhân vật về dáng cầm súng bình thường
- [ ] CI xanh

## Kết quả chạy thử Studio (02/01/2027)
Một máy, kho giả, không lưu. Góc người ngoài dựng trên cùng máy, chưa thử hai máy thật và chưa thử kiểu cảm ứng.

| Phép thử | Commit | Kết quả |
|---|---|---|
| 20 khẩu, người ngoài | `3abf75cd` | Cổ tay lệch tối đa 0,1 độ, tay không xuyên đầu; 8 khẩu có lúc giật 52 độ trong một khung |
| 8 khẩu từng bị giật, 60 khung/giây | `5a66bfb8` | Xoay tối đa 8,9 độ một khung (UZI), khuỷu tối đa 42 độ |
| 14 món cấp 7, dáng gầy và béo, R6, ngắt giữa chừng | `3abf75cd` | Đạt, không chạy lại ở bản sau |
| Đổi súng 8 lần rồi Inspect ngay | `93a9ec16` | 0 khung hiện hai băng, 0 khung mất cả hai băng |
| `check-inspect-guns`, `check-inspect-arms` | `93a9ec16` | 20/20 khẩu đạt (tay vuông, trước khi đổi về tay ba khúc); 9835 mẫu đạt |
| Giáp mũ cấp 3: mặc sẵn, cởi, mặc giữa lúc Inspect | `93a9ec16` | Ẩn đủ và hiện lại đủ (22/22, 18/18, 22/22) |
| Output | `93a9ec16` | 0 dòng đỏ |
| Bản cuối, người cầm súng dùng tay ba khúc: `check-inspect-guns`, `check-inspect-arms` | `a5df7677` | 20/20 khẩu đạt, cổ tay và khuỷu hở không quá 0,001 stud; 9835 mẫu đạt |
| Bản cuối, người ngoài: M4A1, UZI, AUG; 3 lần đổi súng rồi Inspect; món mn30, dt31 | `a5df7677` | Xoay tối đa 8,6 độ một khung; 0 khung hiện hai băng; cổ tay lệch tối đa 0,1 độ, khuỷu tối đa 42 độ |
