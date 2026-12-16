# Phiếu demo A3: Map thử, ngày và đêm

- **Mã task:** A3
- **Người làm:** Claude
- **Nhánh:** `claude/a3-map-ngay-dem` (tách từ `claude/a2-di-chuyen`)
- **Bản thiết kế đã duyệt:** không có UI mới; map là khối xám tạm
- **Trạng thái:** Đã duyệt (theo [Kế hoạch dựng cả chặng A](https://claude.ai/artifact/V6a3WWNaUdYR6pK1CAPR3N), Tuán duyệt 2026-12-16)

## Mục tiêu
Một map thử xám để đi hết được, có ngày chuyển đêm (bản giao phần 2, D-006).

## Sẽ làm (số là thông số tạm)
- Map 400 x 400 stud, phẳng, một tầng, tường rìa cao 20 stud. Dựng bằng code từ `Config/TestMap.luau`.
- Khu cố định: 2 điểm rút (vòng bán kính 6), trại lính lớn (vòng vật nấp 44 stud, cột đèn, 5 chỗ đứng của lính), chỗ chừa cho khu nhiệm vụ.
- Khu ngẫu nhiên mỗi trận: 1 điểm vào trong 6, 3 chỗ quái trong 6, 2 trại nhỏ trong 4.
- 14 vật cản cao che tầm nhìn, 8 vật nấp thấp 3 stud.
- Ngày và đêm: một vòng 12 phút, bắt đầu 8 giờ sáng. Tối dần thì nón nhìn rõ từ 60 còn 30 stud, quầng ngoài mờ đi, thế giới tối hơn.
- Cột đèn ở trại: bán kính 20 stud, có bóng.
- Bỏ bãi thử của A1.

## Không làm
- Lính, quái (A5), rương (A6), vòng rút chạy được và mini map (A7). A3 chỉ đặt chỗ đánh dấu.

## Cách xem
1. `git checkout claude/a3-map-ngay-dem`, `rojo serve`, Connect, Play.
2. Vào trận ở một trong 6 điểm vào. Output in dòng "Trận mới: ..." ghi các khu đã chọn.
3. Đi khắp map: vật cản, vật nấp, tường rìa, trại lớn có cột đèn.
4. Đợi khoảng 3 đến 4 phút (từ 8 giờ tới chiều): trời tối dần, nón nhìn ngắn lại. Đứng gần cột đèn ban đêm thấy rõ quanh đèn.

## Tiêu chí đạt
- [ ] Đi hết map, không kẹt, không có chỗ phải nhảy
- [ ] Mỗi lần Play vào trận ở điểm khác nhau, trại nhỏ ở chỗ khác nhau
- [ ] Ngày chuyển đêm, vùng nhìn thu hẹp dần; cột đèn soi sáng quanh nó
- [ ] Output không có dòng đỏ, CI xanh
