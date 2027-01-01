# Cơ chế Tai nghe gắn sẵn trong Mũ (`D-114`) & Tổ đội 3 người (`D-013`, `D-102`, `CX-029`)

> **Lưu ý:** Chỉ triển khai cơ chế & thông số khung, mọi con số hệ số nghe xa và sàn/trần mức Thường/Khó đều là **TẠM**.

## 1. Tai nghe gắn sẵn trong Mũ (`Config/Headset`, `Util/Headset`, `HeadsetService`)

- Mọi mũ bảo hộ (`kind == "helmet"`, cấp 1→7) đều gắn sẵn tai nghe giúp nghe xa hơn:
  - Không đội mũ: `1.00×`
  - Cấp 1→7 (TẠM): `1.05×`, `1.12×`, `1.20×`, `1.28×`, `1.36×`, `1.43×`, `1.50×`.
- **Áp dụng cho cả 3 nhóm âm thanh (`CX-029 A1`):**
  1. Tiếng súng (`gunshot`): tăng tầm nghe 3D và tầm bắt sóng trên thanh la bàn sóng âm ĐT.
  2. Tiếng quái kêu/gầm (`monster`).
  3. Tiếng bước chân chạy của người chơi khác trong PvP (`footstep`).
- **Độ bền `0` (`CX-029 A2`):** Mũ mòn về `0` độ bền chỉ mất lớp chống đạn, **tai nghe vẫn giữ nguyên tác dụng** chừng nào mũ còn đội ở ô `head`.
- `HeadsetService` đồng bộ thuộc tính `Attributes.HearingMul` trên `Player` mỗi khi túi đồ đổi.

## 2. Luật Tổ đội 3 người cho mức Thường & Khó (`Util/Downed`, `Config/RaidMaps`, `CX-029 A3–A4`)

- **1 người cứu tại một thời điểm:** Ai bấm giữ F trước thì giữ quyền cứu (`7s`); đồng đội thứ hai không cứu chồng được mà đứng canh bắn địch bảo vệ.
- **2 người cùng gục:** Miễn còn 1 đồng đội đang đứng, cả 2 người gục đều tiếp tục sống (đếm lùi đồng hồ 90s riêng). Người đứng cứu xong người A (lên 25% máu) rồi sang cứu người B. Nếu người đứng cuối cùng gục, chết hoặc rút trước thì các đồng đội đang gục chết theo (`mates_gone`).
- **Mức độ trong `Config/RaidMaps`:**
  - `map08`: giữ `easy` (`maxSquad = 2`), mở thêm `normal` (`maxSquad = 3`, TẠM) và `hard` (`maxSquad = 3`, TẠM).
  - `test`: nâng `hard` lên `maxSquad = 3` (TẠM).
