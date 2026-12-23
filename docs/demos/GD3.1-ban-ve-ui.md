# Phiếu demo GĐ3.1: Bản vẽ UI tổ đội và vào trận PvE

- **Mã task:** GĐ3.1
- **Người làm:** Claude (luồng "Vẽ UI tổ đội và vào trận")
- **Nhánh:** `claude/gd3-ban-ve-ui`
- **Bản thiết kế đã duyệt:** chính là sáu bảng trong `docs/design/GD3/`
- **Trạng thái:** Đã duyệt 23/12/2026 (Tuán chọn "Duyệt hết" trên thẻ duyệt: cả sáu bảng, các đề xuất và ba điểm tạm bên dưới)

## Mục tiêu
Vẽ mọi màn hình mới của GĐ3 (tổ đội, bảng điều khiển ở bãi xe, gục và cứu, xem theo đồng đội) để duyệt trước khi dựng UI thật. Mỗi màn có bản PC (bố cục HUD theo GĐ1.6 bản 3a) và bản điện thoại (theo bản 9b). Phiếu này chỉ có bản vẽ, không có code.

## Sẽ làm
Sáu bảng vẽ trong `docs/design/GD3/` (nguồn trong `docs/design/GD3/nguon/`, dùng lại thư viện vẽ của GĐ1.6):
- **1a, 1b. Bảng điều khiển ở bãi xe (PC, điện thoại):** thay bảng "Vào trận" hiện tại. Chọn bản đồ, mức độ, chế độ (PvP hiện nhưng khóa, ghi "Sắp có"); điều kiện vào trận kèm số của chính mình; khung tổ đội. Trạng thái: đi một mình, tổ đội (trưởng chờ đồng đội, thành viên bấm Sẵn sàng), chưa đủ điều kiện (nói rõ ai thiếu gì), map mức khó; tiếng Anh.
- **2. Mời và sẵn sàng:** danh sách mời (Bạn bè, Cùng căn cứ), thẻ lời mời cùng căn cứ và khác căn cứ, thẻ tổ đội, các báo ngắn.
- **3. HUD đồng đội:** thẻ đồng đội (bình thường, gục, chết, đã rút), thẻ tên và thanh máu trên đầu, chấm xanh trên bản đồ nhỏ.
- **4. Gục và cứu:** phía người gục (màn xám đỏ, bảng đếm giờ, khóa thanh vũ khí và ngăn dùng nhanh) và phía người cứu (gợi ý, bảng tiến độ, dấu gục có hướng và khoảng cách).
- **5. Xem theo đồng đội:** bảng chọn "Xem" hay "Về căn cứ" khi chết hoặc rút trước, thanh đang xem.

## Sửa sau khi duyệt (23/12, luật Tuán chốt trong phiếu GĐ3, D-101, D-102)
Bảng 4 vẽ lại: bỏ "Bò chậm được" (`down.crawl`), người gục nằm yên; thêm nút giữ để bỏ cuộc (PC giữ X khoảng 2 giây, điện thoại giữ nút đỏ ✕ có vòng chạy, thanh đỏ "Đang bỏ cuộc" khi giữ); điểm TẠM 1 và 3 thành luật; chữ mô tả theo luật mới (địch bỏ qua người gục, cứu dậy 25% máu, đứng yên khi cứu).

## Điểm vẽ TẠM (phiếu giai đoạn GĐ3 chưa chốt; Tuán duyệt cùng bản vẽ 23/12)
1. Bị bắn khi đang cứu thì không đứt việc cứu.
2. Người gục bò chậm được.
3. Gục trong vòng rút thì không rút được.
4. Tên căn cứ trong lời mời khác căn cứ do game đặt, dạng "Căn cứ" kèm một số ("Căn cứ 12" chỉ là ví dụ).
5. Thời gian gục, thời gian cứu, thời hạn lời mời trong ảnh chỉ là số ví dụ; số thật là thông số test trong Config.

## Đề xuất của Claude trong bản vẽ (duyệt cùng bản vẽ)
1. Bảng điều khiển ba cột trên PC, hai cột trên điện thoại. Mức độ bản đồ không có thì mờ, viền nét đứt. "Map thử" mức khó chỉ hiện ở game Dev.
2. Thành viên chỉ xem lựa chọn của trưởng và bấm "Sẵn sàng". "Trao quyền trưởng" và "Rời tổ đội" nằm dưới thẻ thành viên; trên điện thoại "Trao quyền trưởng" hiện khi chạm vào thẻ đồng đội.
3. Danh sách mời mở từ chỗ trống trong khung tổ đội, hai thẻ Bạn bè và Cùng căn cứ. Lời mời hiện ở giữa mép trên, có thanh đếm giờ; PC có phím Y nhận lời, N từ chối.
4. Thẻ đồng đội ở góc trên trái trên PC (báo ngắn nằm dưới nó), cạnh nút balo trên điện thoại. Đồng đội ở xa thì chấm xanh bám mép bản đồ nhỏ.
5. Cứu bằng cách giữ F (điện thoại: giữ nút tương tác), thả ra là dừng, không có nút hủy. Dấu gục hiện trên màn hoặc bám mép màn kèm mũi tên và khoảng cách.
6. Người xem không điều khiển camera và không mở bản đồ lớn.

## Không làm trong task này
- Không dựng UI thật, không đổi code hay bảng chuỗi.
- PvP: chỉ hiện ô khóa "Sắp có".

## File sẽ sửa
`docs/design/GD3/` (6 ảnh PNG và nguồn), `docs/demos/GD3.1-ban-ve-ui.md`.

## Cách xem (Tuán tự làm)
Mở sáu ảnh trong `docs/design/GD3/`. Vẽ lại từ nguồn: `node docs/design/GD1/nguon/render.js docs/design/GD3/nguon/gd3.html <thư mục ra> 2`.

## Giả thuyết cần thử
Người chơi lần đầu vào tổ đội hiểu vì sao nút "Vào trận" mờ mà không cần hỏi (đọc được ai thiếu gì trong khung đỏ). Thử khi GĐ3.3 và 3.4 dựng xong.

## Tiêu chí đạt
- [x] Tuán duyệt cả sáu bảng (23/12)
- [x] Mỗi màn có bản PC và bản điện thoại
- [x] Có bản tiếng Anh và ô kiểm chữ dài; chữ không tràn
- [x] Không vẽ chữ vào ảnh món

## Khóa chuỗi đề xuất
Tên khóa do luồng dựng chốt. Tiếng Đức trong bản vẽ chỉ để kiểm chữ dài, không vào bảng chuỗi.

| Khóa | en | vi |
|---|---|---|
| `squad.panel_title` | Control panel | Bảng điều khiển |
| `squad.panel_sub` | Car park · pick a raid | Bãi xe · chọn trận |
| `squad.map` | Map | Bản đồ |
| `squad.level` | Difficulty | Mức độ |
| `squad.mode` | Mode | Chế độ |
| `squad.level_easy` | Easy | Dễ |
| `squad.level_normal` | Normal | Thường |
| `squad.level_hard` | Hard | Khó |
| `squad.level_only` | This map only has {level} | Map này chỉ có mức {level} |
| `squad.mode_pve` | PvE | PvE |
| `squad.mode_pvp` | PvP | PvP |
| `squad.soon` | Coming soon | Sắp có |
| `squad.map_first` | First map | Map đầu tiên |
| `squad.map_test` | Test map | Map thử |
| `squad.dev_only` | Dev game only | Chỉ có ở game Dev |
| `squad.rules` | Entry rules | Điều kiện vào trận |
| `squad.rule_tier` | Armour, ammo, repair kits: tier {max} at most | Giáp, đạn, đồ sửa giáp: tối đa cấp {max} |
| `squad.rule_tier_range` | Armour, ammo, repair kits: tier {min} to {max} | Giáp, đạn, đồ sửa giáp: cấp {min} đến {max} |
| `squad.rule_cap` | Gear value: {max} at most | Giá trị trang bị: tối đa {max} |
| `squad.rule_floor` | Gear value: at least {min} | Giá trị trang bị: tối thiểu {min} |
| `squad.rule_no_floor` | No minimum | Không có mức tối thiểu |
| `squad.you_have` | You: {value} | Bạn: {value} |
| `squad.tier_n` | tier {n} | cấp {n} |
| `squad.title` | Squad ({n}/{max}) | Tổ đội ({n}/{max}) |
| `squad.leader` | Squad leader | Trưởng tổ đội |
| `squad.you` | You | Bạn |
| `squad.empty_slot` | Empty slot | Chỗ trống |
| `squad.invite` | Invite | Mời |
| `squad.leave_squad` | Leave squad | Rời tổ đội |
| `squad.give_lead` | Make leader | Trao quyền trưởng |
| `squad.ready` | Ready | Sẵn sàng |
| `squad.not_ready` | Not ready | Chưa sẵn sàng |
| `squad.unready` | Not ready | Hủy sẵn sàng |
| `squad.enter` | Start raid | Vào trận |
| `squad.wait_ready` | Waiting for {name} to be ready | Chờ {name} sẵn sàng |
| `squad.all_ready` | The whole squad is ready | Cả tổ đội đã sẵn sàng |
| `squad.leader_picks` | {name} picks the raid. You only need to get ready. | {name} chọn trận. Bạn chỉ cần sẵn sàng. |
| `squad.leader_starts` | Waiting for {name} to start | Chờ {name} bấm vào trận |
| `squad.blocked` | Entry rules not met | Chưa đủ điều kiện |
| `squad.blocked_hint` | If one member fails a rule, the whole squad cannot enter | Một người thiếu điều kiện thì cả tổ đội chưa vào được |
| `squad.fail_tier` | {item} is tier {tier}, this map allows tier {max} | {item} cấp {tier}, map này tối đa cấp {max} |
| `squad.fail_tier_safe` | {item} tier {tier} in the safe box, tier {max} at most | {item} cấp {tier} trong ô an toàn, tối đa cấp {max} |
| `squad.fail_cap` | Gear value {value}, {over} over the limit | Giá trị trang bị {value}, vượt {over} |
| `squad.fail_floor` | Gear value {value}, {under} short | Giá trị trang bị {value}, thiếu {under} |
| `squad.tab_friends` | Friends ({n}) | Bạn bè ({n}) |
| `squad.tab_base` | This base ({n}) | Cùng căn cứ ({n}) |
| `squad.invite_title` | Invite to squad | Mời vào tổ đội |
| `squad.where_here` | In this base | Đang ở căn cứ này |
| `squad.where_other` | In {base} | Đang ở {base} |
| `squad.where_raid` | In a raid | Đang trong trận |
| `squad.where_off` | Not in the game | Không mở game |
| `squad.where_squad` | Already in a squad | Đã có tổ đội |
| `squad.invited` | Invited · {seconds} s | Đã mời · {seconds} s |
| `squad.invite_from` | {name} invites you to a squad | {name} mời bạn vào tổ đội |
| `squad.invite_move` | If you accept, you are moved to {name}'s {base}. | Nhận lời thì bạn được chuyển sang {base} của {name}. |
| `squad.invite_same` | Meet at the car park to get ready. | Ra bãi xe để cùng sẵn sàng. |
| `squad.accept` | Accept | Nhận lời |
| `squad.decline` | Decline | Từ chối |
| `squad.you_joined` | You joined {name}'s squad | Bạn đã vào tổ đội của {name} |
| `squad.joined` | {name} joined the squad | {name} đã vào tổ đội |
| `squad.declined` | {name} declined | {name} đã từ chối |
| `squad.base_full` | {name}'s base is full | Căn cứ của {name} đã đầy |
| `squad.go_car` | Go to the car park to get ready | Ra bãi xe để sẵn sàng |
| `down.you` | You are down | Bạn đã gục |
| `down.wait` | {name} has {seconds} s to revive you | {name} còn {seconds} s để cứu bạn |
| `down.being_saved` | {name} is reviving you | {name} đang cứu bạn |
| `down.locked` | Down: no shooting, no items | Đang gục: không bắn, không dùng đồ |
| `down.give_up` | Hold to give up | Giữ để bỏ cuộc |
| `down.giving_up` | Giving up | Đang bỏ cuộc |
| `down.mate` | Down · {seconds} s | Gục · {seconds} s |
| `down.hold` | Hold to revive {name} | Giữ để cứu {name} |
| `down.saving` | Reviving {name} | Đang cứu {name} |
| `down.release` | Release to stop | Thả ra để dừng |
| `down.saved` | {name} revived | Đã cứu {name} |
| `down.extract_warn` | {name} is down. If you extract, {name} dies. | {name} đang gục. Bạn rút thì {name} chết. |
| `down.extract_self` | You cannot extract while down | Đang gục thì không rút được |
| `mate.dead` | Dead | Đã chết |
| `mate.out` | Extracted | Đã rút |
| `watch.dead_title` | You died | Bạn đã chết |
| `watch.out_title` | You extracted | Bạn đã rút |
| `watch.still_in` | {name} is still in the raid. | {name} vẫn đang trong trận. |
| `watch.watch` | Watch {name} | Xem {name} |
| `watch.leave` | Back to base | Về căn cứ |
| `watch.watching` | Watching {name} | Đang xem {name} |
| `watch.note` | Your summary shows when you go back to base. | Tổng kết của bạn hiện khi bạn về căn cứ. |
