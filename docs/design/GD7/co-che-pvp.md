# GĐ7 · Khung cơ chế PvP (`CX-026`)

> **Lưu ý:** Tài liệu này chỉ chốt **cơ chế & khung mềm** cho PvP (GĐ7.1–GĐ7.4), **không làm mỹ thuật hay giao diện đẹp**. Mọi con số (thời gian chờ ghép, số tổ đội tối đa, đồng hồ trận, XP hạ người chơi, cửa sổ hoàn đồ) đều là **TẠM** để cân bằng sau khi chơi thử.

## 1. GĐ7.1 · Hàng chờ & ghép trận (`PvpQueue`, `PvpQueueService`)

- **Phân cụm hàng chờ:** `(map, level, platform)` với `platform ∈ { "pc", "mobile" }` (D-023, D-027, D-029).
  - Người đi một mình và tổ đội nhiều người dùng chung một hàng chờ.
  - Tổ đội lẫn PC và điện thoại bị chặn vào hàng chờ PvP (`pvp.mixed_platform`), chỉ chơi PvE cùng nhau.
- **Sẵn sàng & đi lại trong căn cứ (`CX-026`, D-060):**
  - Đứng trong bãi xe mới bấm **Sẵn sàng** được (`SquadService` giữ nguyên luật này).
  - Sau khi cả tổ đội đã vào hàng chờ PvP, mọi người có thể đi lại, mua bán tự do ở bất kỳ đâu trong căn cứ và hủy hàng chờ bất cứ lúc nào.
- **Mở trận & xét lại điều kiện (D-023, D-073):**
  - Mở trận ngay khi cụm đủ số tổ đội của map (`maxSquadsByMap`, TẠM), hoặc khi tổ đội chờ lâu nhất vượt `queueWaitSeconds` (`45s` TẠM) — kể cả khi chỉ có 1 tổ đội.
  - Ngay trước lúc teleport, server xét lại `EntryRules` (sàn, trần, cấp giáp) với túi đồ thật của từng thành viên; một người không đạt thì cả tổ đội rời hàng chờ (`pvp.entry_recheck_failed`).

## 2. GĐ7.2 · Trận nhiều tổ đội (`PvpMatch`, `CombatService`, `MapService`, `RaidService`, `PvpController`)

- **Sát thương & gục (`CX-026`, D-002, D-024):**
  - Dùng chung đúng 1 bộ thông số sát thương, giáp, lăn, kỹ năng như PvE.
  - Khác tổ đội bắn nhau bình thường; **tắt hoàn toàn bắn nhầm đồng đội** (cả đạn, cận chiến lẫn đồ ném).
  - **Người đang gục không ai đánh kết liễu được** (cả người chơi đội khác lẫn lính/quái); chỉ chết khi hết đồng hồ gục (`90s`), tự giữ bỏ cuộc, hoặc không còn đồng đội nào đứng.
- **Điểm vào & điểm rút riêng (D-023):**
  - Mỗi tổ đội được chia một tổ hợp điểm vào + điểm rút riêng ở phía đối diện, không trùng nhau.
  - Điểm rút của đội nào chỉ đội đó thấy trên bản đồ nhỏ (`PvpExtractIndices`) và chỉ đội đó đứng rút được.
- **Đồng hồ PvP (D-023):**
  - Đếm ngược chung toàn trận (`20 phút` cho Hồ Marlow, `15 phút` cho map thử — TẠM). Về `0` mà chưa rút thì chết ngay và mất đồ như chết.
- **Thông tin & âm thanh (D-024, D-025, D-026):**
  - Ẩn hoàn toàn tên và thanh máu của người chơi tổ đội khác; không có bảng thông báo hạ gục, không báo còn bao nhiêu tổ đội.
  - Người chơi đội khác đang thấy trực tiếp trên màn hình hiện chấm đỏ trên bản đồ nhỏ (`MinimapController`).
  - Tiếng bước chân chỉ phát khi người chơi khác **chạy nhanh** (`Sprinting`), đi bộ êm; tiếng bước chân chỉ để nghe 3D, không vẽ dấu hướng trên màn hình.

## 3. GĐ7.3 · Xác người chơi, kinh nghiệm & khung nhiệm vụ PvP

- Khi người chơi chết trong trận PvP, server sinh **Xác người chơi** (`PlayerCorpse`) chứa toàn bộ món đồ họ mất khi chết (đồng đội cùng tổ đội **không lục được**; tổ đội khác lục được bình thường qua `ContainerService` + `TransactionService`, D-023).
- Hạ người chơi đội khác cộng `pvpKills` hiện thành dòng riêng trên màn tổng kết (D-056), ghi sự kiện móc cho khung nhiệm vụ PvP (`RaidService.onPvpKill`) và mức XP hạ người chơi (`120 XP` TẠM).

## 4. GĐ7.4 · Nhật ký mất đồ PvP & hoàn đồ gian lận (`PvpAntiCheat`, `PvpAntiCheatService`, `CX-026`, D-029, D-064)

- Mỗi lần người chơi bị người chơi khác hạ trong trận PvP (kể cả gục do đối thủ rồi chết do hết giờ/bỏ cuộc), server ghi một bản ghi mất đồ (`matchId`, `victimId`, `killerId`, danh sách món mất, thời điểm, cờ `refunded = false`).
- Khi khóa tài khoản kẻ gian lận (`banAndQueueRefunds(cheaterId)`), hệ thống gom toàn bộ món đồ đã mất của các nạn nhân trong cửa sổ **7 ngày gần nhất (TẠM)**, đánh dấu `refunded = true` để chống hoàn trùng 2 lần, rồi phát vào **Hòm nhận đồ (`data.mailbox`)** ở căn cứ thông qua `TransactionService.run`.
