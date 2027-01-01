# 07.03 · **Đồ nhiệm vụ** · Thử đưa vào ô an toàn bằng các cách chuyển đồ. Sau khi chết thử xin lại miễn phí món NPC giao.

Đã duyệt theo CX-043 và CX-030. [Thiết kế](../design/GD4/co-che-nhiem-vu-map.md) · [Sổ](../tasks/GD4-tich-hop.md).

Ghép 85d0f9a vào QuestRaidService và Quests hiện tại. Giữ ID nhiệm vụ tích hợp, dùng map08_new, không tạo vật phẩm mẫu. Kiểm tra Lune và Studio cục bộ. Ghi riêng phần cần nhiều máy.

## 31/12/2026, 09:38 · Codex đạt CX-043

Chặn 5 cách cất vào ô an toàn. Bảng nhiệm vụ cấp lại miễn phí đúng một thiết bị.

Tái hiện hai test đỏ ở 2754fa4. Sửa Inventory, InventoryMove, Profile, thêm kiểm tra nạp lại hồ sơ. Studio mô phỏng chết bằng Raid.loseOnDeath, sau đó đặt trạng thái mất món riêng ở căn cứ. Client xin lại hai lần, cùng UID, ví và thư không đổi. Chờ Dev thử chuyển place thật. 873/873, lint, định dạng, hai build, check-places và export-localization đạt. [Bằng chứng](bang-chung/GD4-07.03/studio.json).
