# Phiếu demo GD5-HO-MARLOW-3: Hồ Marlow 3, thiết kế lại trên bản 2D

- **Mã task:** GD5-HO-MARLOW-3
- **Người làm:** Claude
- **Nhánh:** `claude/project-thread-y1ekco`
- **Brief:** không có; Tuán giao thẳng trong luồng ngày 02/01/2027
- **Bản thiết kế đã duyệt:** chính bản 2D này là bản thiết kế gửi duyệt (luật “map làm trên bản 2D trước”, bước 2 đến 4)
- **Trạng thái:** Đã làm theo lời Tuán giao thẳng; đã sửa lượt 2 theo lời Tuán (bỏ đồ đặt giữa đường), chờ Tuán xem lại bản 2D

Lời Tuán: “tạo 1 cái bản mới cho hồ marlow rồi tái thiết kế lại toàn bộ trên bản 2D này, vị trí spawn quái như nào cho hợp lý rồi tới các vấn đề khác, tự nghiên cứu, phân tích, tìm kiếm, tham khảo và tự xử lý vấn đề. tôi muốn kết quả là 1 bản hồ Marlow 3 đã được chỉnh sửa tối ưu lại toàn bộ.” Tuán yêu cầu một kết quả và tự xử lý, nên lượt này không dừng ở phiếu chờ duyệt và không vẽ hai phương án. Ngoại lệ này chỉ dùng cho việc này.

Lượt 2 (02/01/2027, sáng), lời Tuán sau khi xem bản đầu: “cái mới như kiểu là có nhiều cái đồ tự đặt giữa đường ý ? thử sửa lại xem. đây là bản tham khảo từ codex tôi bảo nó sửa tương tự”. Đã bỏ mọi vật chắn trong lòng đường; đường nhìn dài cắt bằng khúc lượn của đường và vật ở lề.

## Mục tiêu

Một bản Hồ Marlow bớt rối mắt, dễ đọc đường và có chỗ địch hợp lý, nằm cạnh bản đang chạy trên bàn 2D để Tuán so và chọn.

## Đã làm

Chi tiết, luật, số đo và nguồn: [ho-marlow-3.md](../design/map-moi/ban-2d/ho-marlow-3.md).

- Giữ khung (hồ, sông, đồi, cầu, nhà, 17 khu, điểm vào, điểm rút). Xếp lại vật đặt trên khung: 8.739 xuống 6.599 món.
- Lòng đường trống hẳn: 0 món chắn chạm lòng đường (bản đang chạy 71, bản đầu của Hồ Marlow 3 là 100). Tám toán gác đường đứng ở lề sau ụ bao cát.
- Không còn đường nhìn dọc đường quá 300 stud (cũ 8), nhờ 7 khúc lượn trên hai trục chính và mỏm đá ở lề. **Đây là chỗ khung có đổi**: đường được nắn ở 8 chỗ (bảng trong `ho-marlow-3.md`).
- Đặt lại 33 chỗ địch ngoài khu: điểm vào cách chỗ địch gần nhất từ 188 stud (cũ 90), điểm rút từ 154 (cũ 94). Số hòm, cấp hòm, số lính, số quái giữ nguyên.
- Bàn 2D có map thứ ba “Hồ Marlow 3”; “Hồ Marlow” vẫn là bản đang chạy.

## Không làm trong task này

- Không đổi gì trong Studio, place, `src/` hay `assets/maps/`.
- Không đổi khung: đồi, nước, cầu, nhà, vị trí khu, điểm vào và điểm rút. Riêng đường nắn ở 8 chỗ (lượt 2).
- Không đổi số hòm, cấp hòm, số lính, số quái, số chỗ địch.
- Không đặt luật chơi mới. Mọi số trong `LUAT` là đề xuất (TẠM).

## File sửa

- `tools/ban-2d/tao_marlow3.py`, `marlow3_giu.js`, `marlow3_dich.py` (mới): bộ dựng.
- `tools/ban-2d/ban.js`, `tran.js`, `dung_ban.py`, `dong_goi.py`, `vung.js`, `thay-doi.js`, `HUONG-DAN-AI.md`, `README.md`, `thu.js`, `thu_ban.js`: bàn 2D nhận thêm map trận.
- `docs/design/map-moi/ban-2d/ho-marlow-3.json`, `ho-marlow-3-do.json`, `ho-marlow-3.md`, `ho-marlow-3/` (hình).
- `docs/TIEN-DO.md`, phiếu này.

## Cách xem (Tuán tự làm)

1. Mở `%USERPROFILE%\Downloads\FreeTime\Roblox Design\Ban-2D\Ban-quy-hoach-2D.html` (đã cài bản mới). Đầu trang có ba nút: Sảnh game, Hồ Marlow, Hồ Marlow 3.
2. Bấm **Hồ Marlow 3**. Trang tải lại vài giây rồi hiện map mới. Bấm **Hồ Marlow** để về bản đang chạy và so.
3. Bấm **Phân tích**: cột phải hiện số chính và danh sách cần xem. Mục Lỗi phải là 0.
4. Phóng dọc Trục bắc từ Ga hàng tới Xưởng cưa và Trục nam tới cầu nam: lòng đường không còn món nào, đường lượn quanh mỏm đá.
5. Phóng vào một khu (ô “Đi tới khu”), ví dụ Chợ đồi hay Xưởng cưa, so sân và rừng quanh khu giữa hai bản.
6. Bật **Hòm, lính** để xem trại (chấm đỏ), hang và nhóm quái (chấm tím) so với điểm vào V và điểm rút R.
7. Muốn sửa chỗ nào thì kéo thẳng trên bàn rồi bấm **Lưu vào tệp**, hoặc nói trong luồng.

## Bằng chứng đính trong PR

Hình trước và sau ở `docs/design/map-moi/ban-2d/ho-marlow-3/`, bảng số trong `ho-marlow-3.md`, output các lệnh kiểm.

## Giả thuyết cần thử

- Người chơi thử có còn thấy map “nhiều thứ quá, rối mắt” không.
- Vào trận 20 giây đầu có còn bị trại gần điểm vào bắn không.
- “Đi đường gặp lính, rời đường gặp quái” có đủ rõ để người chơi tự nhận ra không.

## Tiêu chí đạt

- [ ] Tuán mở được Hồ Marlow 3 trên bàn 2D và thấy bớt rối so với Hồ Marlow
- [x] `chay_do.js ho-marlow-3`: 0 lỗi theo ngưỡng đã chốt, 0 đường nhìn quá 300 stud
- [x] 0 món chắn chạm lòng đường; làn trống của 10 đường bằng cả lòng đường
- [x] Số hòm (280), chỗ lính (558), chỗ quái (72) bằng bản đang chạy
- [x] `node --test tools/ban-2d/thu.js` đạt; `thu_tep.js` đạt trên bàn mới
- [ ] CI xanh

## Câu hỏi cho Tuán

Chọn giữ bản nào làm gốc để đưa sang Studio: Hồ Marlow, Hồ Marlow 3, hay Hồ Marlow 3 sau khi sửa thêm. Đưa sang Studio là một phiếu riêng.
