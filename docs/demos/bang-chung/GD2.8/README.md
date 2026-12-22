# GĐ2.8 · Chạy thử HUD trên PC (23/12/2026, máy TJOL)

- Code: worktree `extraction-game-hud-thu`, commit 4f8400f (nhánh thử `claude/gd2-chay-thu-hud`, gộp PR 103 đến 111 và phần khung chat giữa mép trên). Rojo 34872 (trận) và 34873 (căn cứ) phục vụ worktree này.
- Studio: Play một người, kho giả (không đặt StudioUseRealData, Output ghi "dùng kho giả"). Device Emulator tắt (touch=false). Khung nhìn 1530 x 548 điểm (cửa sổ Studio, chưa phải 16:9). Không lưu place, không publish.
- Bản vẽ so sánh: `ban-ve/GD1.6-9a-hud-hai-ben-pc.png` (trận) và `ban-ve/GD1.6-9d-hud-can-cu.png` (căn cứ).
- Ảnh `screen_capture` của Studio MCP không có phần CoreGui (khung chat, thanh của Roblox); ảnh có chữ "cua-so-studio" là chụp cả cửa sổ Studio để thấy khung chat.
- Ngôn ngữ (g): đổi bằng thuộc tính `DevLocale` trên Workspace phía máy khách (Text.luau dòng 25), vì cửa sổ Player Emulator không bấm được qua MCP. Thuộc tính đã bỏ sau khi chụp.
- Ảnh điện thoại cũ ở thư mục cha (f1 đến f4, g1-tran-dien-thoai-de-de): **chưa so**, để luồng điện thoại kiểm.

## Place trận (109272780454802)

| Mục | Kết quả | Ảnh |
|---|---|---|
| a. Cầm súng | **Lỗi**: ô súng đang cầm không hiện số đạn "30 / 90" và hình chế độ bắn, chỉ thấy chip cấp đạn "1" mờ. Chữ có trong UI (Mag = "30", Reserve = "/ 90") nhưng bị nền trắng của ô che: ScreenGui `Dock` để `ZIndexBehavior = Global`, các khung `Ammo.Row`, `Numbers`, `Mag`, `Reserve`, `FireMode` ZIndex 1 nằm dưới `Slot.Face` ZIndex 2 (WeaponBar.luau dòng 265 đến 310 không đặt ZIndex cho con của `Ammo`). Phần còn lại đúng bản vẽ: tên súng "Súng trường mẫu", chip "Liên thanh B", chip "Cấp đạn T", thanh vũ khí 3 ô, thanh dùng nhanh, ô balo Tab. Nửa dưới hai bên trống. Khác nhỏ: ô phím B, T rộng hơn chữ (TextFits = false). | a1, a2 |
| b. Nạp đạn | Đạt: "Đang thay đạn · 1,6 s" và thanh tiến trình ngay trên cụm vũ khí. Cụm vũ khí nhích lên khoảng 3 điểm khi thanh hiện. | b1 |
| c. Báo ngắn | Đạt: báo ngắn giữa mép trên khi chưa mở chat. | c1 |
| d. Mở chat | **Lỗi**: khung chat nằm giữa mép trên (đạt), góc trên trái không bị che (thanh của Roblox nằm trên cụm trạng thái), nhưng báo ngắn nằm lọt trong ô gõ chat, không ở dưới khung. Nguyên nhân: `UI/ChatSpace.bottomIn` chỉ lấy đáy `ChatWindowConfiguration` (12 + 122,5), bỏ qua `ChatInputBarConfiguration` (134,5 + 47) nằm ngay dưới. | d1, d2, d3 |
| e. Bấm chuột | Đạt (bằng chuột ảo của MCP): bấm ô 1 cầm súng, ô 2 (trống) về tay không, ô 3 cầm dao, ô balo mở màn túi đồ. Lưu ý: trên PC chuột đang khóa giữa màn (LockCenter), người chơi thật chỉ bấm được khi chuột được thả. | e1 đến e4 |
| g. en-us, de-de | Đạt với en-us: không chữ nào tràn trong Dock và StatusHud (trừ hai ô phím B, T như mục a). de-de trong Studio vẫn hiện tiếng Anh vì bảng chuỗi chỉ có en và vi, dịch tự động của Roblox chỉ có ở game đã publish, nên chưa kiểm được độ dài chữ tiếng Đức. | g1, g2 |

## Place căn cứ (132677191436065)

| Mục | Kết quả | Ảnh |
|---|---|---|
| h. Bãi xe | Nhãn khu "Căn cứ · Bãi xe" và báo "Về tới bãi xe · ..." (gửi thử bằng Remote Notice, vì báo đến nơi chỉ có khi về từ trận) đều ở giữa, đúng thứ tự nhãn trên, báo dưới. Không có thanh thể lực (đạt). Chạy nhanh 3 giây (WalkSpeed 20) và bấm lăn 2 lần: giá trị thể lực ẩn vẫn 100 (đạt; lăn chỉ kiểm bằng phím, không có ảnh). **Khác bản vẽ**: ở căn cứ, ngay khi chưa mở chat, nhãn khu đã nằm thấp khoảng 1/3 màn (y 199 trên 548) vì khung chat đã có kích thước từ đầu. **Lỗi** khi mở chat: nhãn khu lọt trong ô gõ chat (cùng nguyên nhân mục d), báo ngắn sát đáy khung chat. | h0 đến h3 |
| i. Khu tập bắn | Thanh vũ khí hiện lại khi vào khu, nhãn "Khu tập bắn · Bắn bia không tốn đạn". **Lỗi** như mục a: chữ "/ ∞" có trong UI nhưng không thấy trên màn. | i1 |
| j. Biển tên khu | Đạt: từ bãi xe các biển "Khu y tế", "Thang máy", "Khu nhiệm vụ", "Khu thương nhân" không chồng nhau. Biển "Thang máy" bị một khối tường che một phần; biển "Khu y tế" có lúc nằm sau cụm trạng thái góc trái tùy góc camera. | j1, h3 |

## Lệnh kiểm sảnh

- `rojo build base.project.json --output build\Base.rbxl`: Built project to Base.rbxl.
- `lune run scripts/check-base-map build\Base.rbxl`: "không có Workspace.BaseMap; lúc chạy server dựng sảnh khối xám và tự kiểm (xem Output khi Play)", mã thoát 0.
- Output server khi Play căn cứ: `[Game] place căn cứ: dựng căn cứ khối xám, 7 khu` và `[Game] sảnh căn cứ: đủ khối theo hợp đồng (docs/base-map.md)`.

## Dòng đỏ, vàng trong Output

- Cả hai place: `ContentId: rbxassetid://203785492 failed due to: Asset type does not match requested type` (3 lần mỗi lần Play).
- `GetBoundingBox is not a valid member of Folder ...` là lệnh dò của mình qua MCP, không phải của game.
