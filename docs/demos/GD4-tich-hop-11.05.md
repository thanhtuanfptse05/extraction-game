# 11.05 · Hòm xác PvE

Đã duyệt theo CX-043 và [phiếu gốc CX-027-HX](GD5-hom-xac.md). Ghép trạng thái gục, cứu, chuyển đồ còn lại sang hòm Part. Chạy thử trên dữ liệu giả. GLB Bản 4 lưu riêng chờ xác minh tại place của chủ game, không publish.

## Kiểm tra trước khi chốt luật

Nguồn gd5-hom-xac cục bộ tại 3d4cbff và AI tích hợp 962cfda. Đã phân biệt CX-027-HX với CX-027 của đồ tiêu hao. Hòm Part, chưa xác minh GLB Bản 4 trong place thật.

- Play cục bộ, tắt đạn NPC trong bản thử, dữ liệu giả. Lính gục 1 HP. Client mở loot, lấy áo rig. Đồng đội cứu đủ 3 giây, lính hồi 30/100 HP và đóng phiên loot.
- Cho gục lại, ép hết giờ để kiểm hòm. Ba UID còn lại giữ nguyên, mũ còn 20 và giáp còn 50 độ bền. Đứng gần mở lại hòm, lấy được giáp, áo rig không trở lại. Trường down và hp trong log thuộc bản ghi NPC đã bị hủy khi case=true.
- Lặp riêng không tua thời gian. 21 giây chưa có hòm, 22,8 giây đã có hòm. NPC chết ngay phát 1 sự kiện hạ và 40 XP. Hết giờ cứu gọi thẳng makeCase, bỏ qua CombatService.onKilled nên 0 sự kiện, 0 XP. RaidService và QuestRaidService cùng nghe sự kiện này.
- 879/879 Lune, StyLua, Selene, hai build, check-places và export-localization đạt. Chưa nghiệm thu 11.05. [Nhật ký Studio](bang-chung/GD4-11.05/studio.json).

## CX-056 · Đã duyệt sửa

Bỏ trạng thái gục của mọi NPC. Thử lính, quái có đồng đội và đi một mình, đếm hòm, mạng, XP, nhiệm vụ, thử lục lại và kiểm hồi quy tổ đội người chơi.

## Đạt theo CX-043 · CX-056

Studio Play cục bộ, kho giả, tắt đường đạn lính trong bản thử. Kích sát thương chí mạng qua CombatService, đếm hòm và mạng bằng trạng thái thật ở máy chủ. Dọn hòm giữa từng ca.

| NPC | Đồng đội | Hòm ngay nhịp sau | XP cộng | Mạng và nhiệm vụ cộng dồn |
|---|---|---|---|---|
| Lính súng trường | Lính hạng nặng còn 130 HP | 1 | 40 | 1 |
| Thủ lĩnh đàn | Chó còn 80 HP | 1 | 90 | 2 |
| Lính hạng nặng | Không có | 1 | 90 | 3 |

Cả ba về 0 HP, không gục. Máy khách lấy M4A1, đóng rồi mở hòm, chỉ còn đúng ba UID đạn, mũ và giáp. Mở được hòm thủ lĩnh. Mô phỏng Downed cho người chơi đi một mình, hai người gục còn một người đứng và người cuối hết máu. Chưa thử ba máy thật, GLB Bản 4 vẫn chờ xác minh. [Kết quả](bang-chung/GD4-11.05/CX-056.json).

879/879 Lune, StyLua, Selene, hai build, check-places, export-localization đạt. Không có tools/validate. Đã xóa QA1105A.rbxl.
