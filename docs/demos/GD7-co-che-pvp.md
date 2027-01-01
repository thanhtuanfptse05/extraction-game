# Phiếu kiểm thử GĐ7 · Khung cơ chế PvP (`CX-026`)

## 1. Kiểm thử tự động (Lune — chạy bắt buộc trước commit)

File kiểm thử: `tests/Gd7Pvp.spec.luau`.

1. **Hàng chờ (`Util/PvpQueue`):** tách cụm theo `(map, level, platform)`, chặn tổ đội lẫn PC + điện thoại, gom solo & tổ đội chung hàng, mở ngay khi đủ đội hoặc hết `queueWaitSeconds` (kể cả chỉ 1 tổ đội), hủy hàng chờ sạch.
2. **Sát thương (`Util/CombatMath.canDamage`):** PvE luôn chặn `player -> player`; PvP cho phép khác tổ đội, chặn bắn nhầm đồng đội (`sameSquad == true`), vẫn chặn tự bắn và chặn ở căn cứ.
3. **Điểm vào/rút & Xác người chơi (`Util/PvpMatch`):** chia điểm vào + điểm rút riêng không trùng, chỉ rút được ở điểm của đội mình, đồng đội không lục được xác đồng đội, đội khác lục được, kiểm hết giờ PvP.
4. **Hoàn đồ gian lận (`Util/PvpAntiCheat`):** tách đúng đồ mất khi chết (giữ dao & ô an toàn), gom hoàn đồ trong cửa sổ 7 ngày (TẠM), bỏ qua bản ghi quá hạn, gọi lần 2 không hoàn trùng (`refunded == true`).

## 2. Kiểm thử trong Studio (Cổng 2 — 2 đến 3 client)

1. Đặt `Workspace` thuộc tính `StudioRaidMode = "pvp"` (chế độ Edit) và chạy 2–3 client không bật `StudioSquad`:
   - Hai người chơi khác tổ đội bắn nhau được, không thấy tên và thanh máu của nhau; khi 1 người chạy nhanh, người kia nghe tiếng bước chân (đi bộ êm).
   - Bắn trúng đội khác thấy hiện chấm đỏ trên bản đồ nhỏ khi nhìn thấy trực tiếp, khuất tường biến mất.
   - Bắn người chơi chết -> xuất hiện xác người chơi (`PlayerCorpse`), người khác tổ đội lại gần bấm F lục được đồ họ mất.
   - Đồng hồ PvP đếm ngược góc trên; hết giờ tự kết thúc trận (tính là chết).
2. Bật `StudioSquad = true` với 2 client: không gây sát thương cho đồng đội (Friendly Fire OFF); bắn gục đồng đội không thể kết liễu từ bên ngoài; chết vẫn không lục được xác đồng đội.
