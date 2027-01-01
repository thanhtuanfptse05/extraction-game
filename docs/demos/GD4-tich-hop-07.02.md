# 07.02 · **Đặt đồ** · Giữ tương tác 3–5 giây. Hủy giữa chừng phải giữ món, hoàn tất ghi đúng tiến độ.

Đã duyệt theo CX-043 và CX-030. [Thiết kế](../design/GD4/co-che-nhiem-vu-map.md) · [Sổ](../tasks/GD4-tich-hop.md).

Ghép 85d0f9a vào QuestRaidService và Quests hiện tại. Giữ ID nhiệm vụ tích hợp, dùng map08_new, không tạo vật phẩm mẫu. Kiểm tra Lune và Studio cục bộ. Ghi riêng phần cần nhiều máy.

## 31/12/2026, 09:37 · Codex đạt CX-043

Giữ tương tác 4 giây đặt đúng một thiết bị. Nhả sớm hoặc rời vùng giữ nguyên UID.

Bản trước đặt tự động khi vào vùng. Nối QuestZoneInteract với ActionService và giao dịch nhiệm vụ. Studio kích InputActions từ client, kiểm phía server. Rời vùng tự nhả, giữ đủ trừ một lần và cộng đúng 1. Lune chặn xin lại sau đặt. 871/871, style, lint, builds, places và localization đạt. Còn thử cảm ứng thật, chạy nhanh, lăn và bắn trên Dev. [Bằng chứng](bang-chung/GD4-07.02/studio.json).
