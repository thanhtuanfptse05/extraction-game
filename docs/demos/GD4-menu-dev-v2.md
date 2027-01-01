# GĐ4 · Menu DEV v2 · F2

**Cổng 1 — Đã duyệt Pha 1 và tiếp tục Pha 2** · Phiếu GD4-menu-dev-v2 · Codex · Nhánh `codex/tiep-quan-gd4-menu-dev-v2`

**Pha 1 đã đồng bộ vào ExtractionDemo và Map1. Các ca Play theo yêu cầu đã đạt trên PC.** Phím mở là F2. Pha 2 đã thực hiện và có kết quả Play trên bản sao cục bộ.

[Demo HTML](../design/GD4/menu-dev-v2.html) · [Lấy đồ](../design/GD4/dev-items1280.png) · [Chỉnh số trên điện thoại](../design/GD4/dev-tune844.png) · [Mini-HUD](../design/GD4/dev-hud1280.png)

**Brief** — Yêu cầu và hai bản góp ý của Tuán ngày 27/12/2026, kế thừa [menu hiện tại](GD4-menu-dev.md) và [quy tắc lấy súng, phụ kiện riêng](GD4.0-f4-sung-phu-kien.md). Phiếu này thay phương án F4 v2 trước đó.

## Mục tiêu

Từ một vật phẩm, mở thẳng thông số cần chỉnh, biết số nào đang chạy và thử lại ngay. Tuán có thể nhận ra bản cũ đang đè lên code, tắt nó một lần và xuất đúng các dòng cần giữ. Mỗi nút giải thích bằng lời thao tác sẽ ảnh hưởng ai, lúc nào, có lưu hay không.

![Gỗ có giá trị gốc 10, đang chạy 12, nháp 14](../design/GD4/dev-tune1280.png)

## Sẽ làm sau duyệt · đúng hai pha

| Khu vực | Pha 1 · MVP lõi dùng ngay | Pha 2 · Nâng cấp UX |
|---|---|---|
| Nền tảng | LiveConfig, DevSchema, kiểm UserId ở server, phiên bản đồng bộ, nhãn Override và Tắt tất cả | Diff View, lịch sử Undo/Redo nhiều bước theo phiên, tối ưu danh sách dài |
| Lấy đồ | Icon, tìm tên/mã, lọc nhóm, số lượng, lấy/thả, Xóa sạch balo, đi thẳng tới trường chỉnh | Ghim vật phẩm, tìm không dấu và từ đồng nghĩa, Combo trang bị (Loadout Preset) |
| Chỉnh số | Tự sinh thanh kéo, nút −/+, ô số, công tắc và danh sách chọn. Gốc → Hiện tại, nháp và % so gốc. Live / Next Spawn kèm nút làm mới | Ghim Mini-HUD, Impact Preview với hàm chung, Mô phỏng mở 100 hòm |
| Thử nhanh | Hồi đầy máu, bất tử, không hao đạn, dịch chuyển, thả hòm, rút tức thì, thử ánh sáng sáng/tối | Combat Telemetry và ghim kết quả khi bắn thử |
| Bản lưu | Đọc bản Dev tương thích khi chọn, tắt ghi đè, xuất Diff Luau mặc định | Quản lý nhiều bản, so sánh, xuất/nhập JSON có kiểm phiên bản |
| Thao tác | F2, Modal, khóa bắn/nạp, nút cảm ứng kéo thả, giữ lựa chọn và vị trí cuộn | Ghim 2–3 thanh trượt, chỉ dựng thẻ trong vùng nhìn và vùng đệm |

### Pha 1 · thứ tự tích hợp

1. Dùng lại `DevMenuController`, `DevMenu`, giao diện và hệ dịch của dự án. Thay đổi bên trong một menu. Giữ đường vào các công cụ Súng, Đồ vật và Kinh tế cũ trong lúc chuyển từng nhóm. Mọi đường ghi cũ cũng phải qua cùng kiểm quyền và cơ chế ghi đè.
2. Làm mẫu một thẻ Gỗ M5 và một cửa sổ chỉnh giá trị, gồm trạng thái thất bại, bàn phím và cảm ứng. Kiểm từ số gốc 10 đến giá trị đang dùng trên hai máy, tắt ghi đè, xuất Diff. Duyệt mẫu chạy thật trước khi nhân rộng. Pha 1 không tính trước giá NPC.
3. Nối các trường hiện có của đồ vật, súng, kinh tế và hòm, sau đó các thao tác thử nhanh. Trường chưa nối hoặc thiếu quyền hiển thị lý do và bị khóa. Chỉ gắn nhãn Live khi đã kiểm trên đối tượng tồn tại.
4. Kiểm song song hai người trong Studio, căn cứ và trận, không dùng hồ sơ thật. Chỉ đề xuất chuyển sang Pha 2 khi các mục nghiệm thu Pha 1 đạt.

### Một nguồn thông số

- **Gốc** là bản chụp bất biến từ cấu hình code trước khi áp dụng bất kỳ bản lưu nào. **Hiện tại** là số máy chủ xác nhận. **Nháp** ở máy người chỉnh, không tác động game. Khi nhập 14 trong ví dụ trên, +40% tính từ 10, không từ 12. Gốc bằng 0 thì hiện chênh lệch tuyệt đối, công tắc hiện trạng thái.
- **DevSchema** khai báo khóa ổn định, nhóm, khóa tên/mô tả en và vi, kiểu, đơn vị, min/max/bước, nguồn gốc, phạm vi, `applyMode` bắt buộc là `Live` hoặc `Next Spawn`, sự kiện đọc lại, thao tác làm mới nếu có, và mã hàm preview tùy chọn. Ví dụ `items.M5.value` là số 0–1.000.000, bước minh họa 1, phạm vi máy chủ Dev hiện tại. Giá trị gốc lấy từ dữ liệu món. Miền hợp lệ lấy từ bộ kiểm của hệ tương ứng.
- **LiveConfig** trên server quản lý giá trị hiệu lực và phiên bản chung. Mỗi khóa đọc bản ghi đè đang bật nếu có, còn lại đọc gốc. Dùng đường áp dụng của DevEconomy, Items và LiveGuns hiện có. Không duy trì thêm một bảng công thức hoặc cho UI tự sửa Attributes. Client chỉ nhận dữ liệu cần thiết. Khi đã nối một loại trường, thêm trường cùng loại chỉ cần khai báo và chỉ rõ nơi hệ thống đọc số.
- **Áp dụng** gửi khóa, giá trị, mã yêu cầu và phiên bản đã xem. Server kiểm môi trường Dev, UserId được phép, trạng thái, kiểu, số hữu hạn, miền, bước, tần suất và trùng lặp. Không tin giá, người nhận hay quyền do client tự khai. Không mở quyền mặc định cho mọi người trong Studio. Dùng danh sách tài khoản thử riêng cho kiểm nhiều người. Game chính không cấp menu hoặc nhận lệnh.
- **Đồng bộ** chỉ báo thành công sau xác nhận. Server phát phiên bản mới cho người đang chơi và gửi bản hiện hành khi vào sau. Xung đột thì giữ nháp, hiện số mới để so lại. Log ai, lúc nào, khóa, trước/sau và kết quả. Căn cứ và trận khác máy chủ, không tự mang ghi đè sang máy chủ khác.

### Bản lưu tạm và Diff Luau

| Tình huống | Phản hồi bắt buộc |
|---|---|
| Bắt đầu phiên | Dùng gốc. Đọc danh sách bản Dev tách khỏi kích hoạt. Không âm thầm áp lại bản cũ. Studio mặc định dùng bộ nhớ và kho giả. Lỗi đọc thì khóa ghi lưu, vẫn cho thử trong phiên và xuất Diff. |
| Nạp Dev Override | Kiểm phiên bản schema, dấu phiên bản gốc, khóa và giá trị. Nếu code gốc đổi, báo bản cũ và không tự áp. Bản cũ thiếu thông tin chỉ cho xem đến khi đối chiếu. Không xóa dữ liệu cũ. |
| Có ghi đè | Luôn nổi **DEV OVERRIDE: N thông số đang khác gốc** và **Tắt tất cả** trên lớp độc lập khi mở menu khác, đóng menu, đổi nhân vật hoặc bật Mini-HUD. Tính cả bản nạp từ DataStore Dev và chỉnh tay. Đếm khóa hiệu lực khác gốc sau chuẩn hóa, không đếm nháp hay bản đang cất. |
| Tắt tất cả | Một bấm trả mọi nhóm về gốc trên máy chủ hiện tại, không xóa bản lưu. Chỉ bỏ nhãn sau xác nhận. Nếu thất bại giữ nhãn và lý do. Nếu còn đối tượng Next Spawn giữ số cũ, chuyển sang nhãn “Cần làm mới” kèm nút tương ứng. Không thu hồi giao dịch, không tự bật lại do phản hồi cũ. |
| Xuất cấu hình | Mặc định chỉ xuất Diff Luau từ phiên bản server đã xác nhận, thứ tự khóa ổn định, đúng kiểu, không chèn mã chạy hay chú thích. Không có khác biệt thì báo rỗng. Không xuất nháp, quyền, thao tác, đồ đã cấp hay dữ liệu cá nhân. Cho chọn và sao chép, không ghi đè Git, không thực thi văn bản dán. |

Ví dụ khi gốc 10, hiện tại 12 và nháp 14, toàn bộ phần cần sao chép là

```luau
return {
    ["items.M5.value"] = 12,
}
```

Đây là bảng thay đổi theo khóa schema. Khi cập nhật code cần đối chiếu khóa với tệp nguồn tương ứng. JSON trao đổi dữ liệu kinh tế hiện có được giữ riêng. Pha 2 mới hợp nhất quản lý nhiều bản, xem từng dòng cũ/mới và hoàn tác hoặc làm lại theo phiên bản. Undo/Redo chỉ áp dụng cấu hình, không đảo giao dịch hay phục hồi balo.

### Thời điểm áp dụng và điều khiển

- **Live · Ngay** — sau xác nhận, hệ đang chạy đọc số mới. Ví dụ giá trị thay đổi thì quầy liên quan cập nhật báo giá, giỏ cũ phải xác nhận lại trước khi trừ tiền. Giao dịch đã xong giữ nguyên.
- **Next Spawn · Lần sinh/cầm lại** — ghi rõ sự kiện cụ thể. **Nạp lại vũ khí đang cầm** dựng lại trạng thái từ đúng món và phụ kiện, giữ số đạn và độ bền. **Sinh lại hòm gần đây** chỉ thay hòm thử đủ điều kiện gần nhất, chưa bị lấy đồ, không có người đang mở. Hòm thường đã có đồ giữ nguyên. Hòm chưa tạo nội dung sẽ đọc số mới lúc tạo. Không có mục tiêu thì khóa nút và nêu lý do.
- **F2** thay phím mặc định F4 qua `Keys.dev_menu` và hệ input hiện có. Giữ tùy chỉnh riêng, tránh kích hoạt khi gõ chữ. Nút DEV trên điện thoại kéo được trong vùng an toàn, kéo không tính là chạm mở. Tay cầm giữ điều hướng, quay lại và xác nhận.
- **Menu đầy đủ** dùng nút nền hiện với `Modal = true` qua `Theme.freeMouse`, đồng thời đăng ký `UIState`. Dừng giữ cò, chặn phát bắn và lệnh nạp mới bằng chuột, phím, tay cầm lẫn cảm ứng. Không hủy giao dịch nạp đã được server xử lý. Đóng menu chỉ khóa chuột lại nếu không còn UI khác, phải nhấn cò mới để bắn. Thử cả lúc đang giữ chuột phải. Trận vẫn chạy.

### Các thao tác đặc thù Extraction

- **Lấy đồ** tìm và lọc bằng tên hiển thị hoặc mã. Cấp/thả qua `TransactionService.run`. Thiếu chỗ không cấp một phần. Súng và phụ kiện vào balo riêng theo CX-006. **Xóa sạch balo** chỉ trên hồ sơ thử, hiển thị số ô và món, xác nhận lại đúng phiên bản balo. Chặn toàn bộ nếu có món được bảo vệ. Không chạm kho, ví tiền, trang bị đang mặc hay súng đang cầm. Đây là thiết kế nút, không cấp phép xóa dữ liệu trong lượt này.
- **Thử nhanh** ghi rõ tác động cá nhân. Hồi máu một lần, bất tử và không hao đạn có trạng thái nổi và nút tắt riêng. Dịch chuyển theo điểm định trước. Thả hòm loot trước mặt cần chỗ đặt hợp lệ và đánh dấu hòm thử. **Rút lui tức thì** bỏ riêng đếm ngược ở điểm rút hợp lệ, dùng cùng luồng kết thúc trận một lần. Khóa thao tác chỉ dành cho trận khi ở căn cứ.
- **Đổi khung giờ sáng/tối** là lớp xem thử ánh sáng cục bộ trong Dev để kiểm vật chắn, trả lại thiết lập cũ khi tắt hoặc rời trận. Giữ D-117 và D-118 của game chính, không thêm chu kỳ đêm, đèn hay tăng sức mạnh địch. Các chế độ thử không nằm trong Diff.

### Pha 2 · cách nghiệm thu từng nâng cấp

1. **Impact Preview** chỉ bật khi server và menu cùng gọi đúng một hàm thuần trong `ReplicatedStorage.Shared` với cùng đầu vào, quy tắc làm tròn và phiên bản. Tách phần đọc trạng thái ra trước. UI không nhân giá hay suy diễn sát thương riêng. Thiếu hàm, thiếu ngữ cảnh, dữ liệu cũ hoặc quy tắc chỉ có server biết thì hiện **Gốc → Đang chỉnh (% thay đổi)**. Đối chiếu giá dự kiến với báo giá thật ở biên và ca làm tròn. Ví dụ EN/DE trong demo là dữ liệu tĩnh của Pha 2.
2. **Mô phỏng mở 100 hòm** chọn cấp, loại, khu vực, bộ số nháp hoặc đang dùng và hạt giống. Chạy đúng 100 lượt bằng `DevCrates.roll` với bộ sinh ngẫu nhiên tách biệt, cùng thông số với hòm Dev thật. Không tạo hòm, cấp đồ, ghi giao dịch hoặc thay đổi chuỗi ngẫu nhiên của trận. Hiện số hòm có từng món trên 100, tổng đơn vị và số hòm rỗng. Cùng đầu vào và hạt giống cho cùng kết quả. Ghi rõ đây là mẫu thử.
3. **Loadout Preset** nhận Bộ cơ bản hoặc Bộ đầy đủ một bấm, xem trước danh sách, cấp nguyên bộ trong một giao dịch hoặc không cấp. Không tự xóa đồ cũ. Ghim vật phẩm khác với ghim thanh trượt.
4. **Mini-HUD** ghim 2–3 thanh vào góc bán trong suốt, tối đa 3. Ngoài lúc tương tác vẫn ngắm và bắn được. PC giữ H để tương tác, chạm chỉ giữ ngón đang kéo. Không bật Modal toàn màn. Chặn thao tác xuyên qua thanh, gửi một lần khi thả, chờ xác nhận, không gửi từng khung hình. Nhãn Live/Next Spawn và cảnh báo vẫn hiện.
5. **Combat Telemetry** bật/tắt sát thương sau xử lý, khoảng cách theo stud và độ giật đo được nếu có. Phân biệt số server xác nhận với đo camera cục bộ. Không có số thì hiện dấu gạch. **Lazy render** tái dùng thẻ, giữ món đang chọn và vị trí khi cuộn qua hàng trăm món, kiểm không nhầm icon sau lọc.

## Căn cứ khi rà soát

- [GunTuningService](../../src/Server/Services/GunTuningService.luau) đọc bản lưu và phát trạng thái cả trong Studio, còn [DevEconomyService](../../src/Server/Services/DevEconomyService.luau) chỉ đọc kho ngoài Studio. [DevEconomy.apply](../../src/Shared/Util/DevEconomy.luau) cập nhật chỉ số món. Vì vậy cần chụp gốc trước khi áp và kiểm cả hai đường. [Roblox lưu ý Studio có thể dùng chung DataStore với game](https://create.roblox.com/docs/cloud-services/data-stores).
- [Shop.price](../../src/Shared/Util/Shop.luau) đọc Economy.get trực tiếp. Đặt hàm trong Shared chưa đủ để dùng cho preview. [ContainerService](../../src/Server/Services/ContainerService.luau) giữ nội dung đã sinh, còn [DevCrates](../../src/Shared/Util/DevCrates.luau) nhận hàm ngẫu nhiên riêng.
- [DevMenu](../../src/Client/UI/DevMenu.luau) ẩn HUD hiện tại lúc UI mở. [Theme](../../src/Client/UI/Theme.luau) đã có freeMouse. [GunTuning.allowed](../../src/Shared/Util/GunTuning.luau) hiện cho qua Studio, cần siết theo UserId của phiếu mới. Tham chiếu [kiểm quyền trên server](https://create.roblox.com/docs/scripting/security/client-server-boundary), [GuiButton.Modal](https://create.roblox.com/docs/reference/engine/classes/GuiButton#Modal) và [F8 đang dùng cho Run](https://create.roblox.com/docs/studio/testing-modes).

## Phạm vi đã triển khai

Pha 1 có bốn điểm vào từ F2. Bản Roblox dùng lại khung, thẻ đồ và điều hướng của game. Các màn Súng và Kinh tế cũ có đường vào trong Chỉnh số. Cấp đồ, thả đồ, xóa balo và thao tác thử nhanh phía server cần hồ sơ Studio dùng kho giả. Ngoài Studio, menu chỉnh số Dev vẫn dùng được với tài khoản được phép. Bản lưu Dev đời cũ giữ trong khóa cũ. Các bản lưu mới có dấu cấu hình gốc để tránh kích hoạt số cũ sau khi đổi code.

### File Pha 1

| Khu vực | Tạo mới | Sửa |
|---|---|---|
| Client | `UI/DevConfigPanel.luau` | `UI/DevMenu.luau`, `UI/DevItemPanels.luau`, `Controllers/DevMenuController.luau`, `Controllers/CombatController.luau` |
| Server | `Services/DevConfigService.luau`, `Services/LiveConfig.luau` | `Services/DataService.luau`, `Services/DevEconomyService.luau`, `Services/GunTuningService.luau`, `Services/CombatService.luau`, `Services/ContainerService.luau`, `Services/RaidService.luau`, `Services/WeaponService.luau` |
| Shared | `Config/DevSchema.luau`, `Util/DevBagSnapshot.luau` | `Config/GunTuning.luau`, `Config/Keys.luau`, `Contracts/Remotes.luau`, `Localization/DevItemStrings.luau`, `Util/GunTuning.luau` |
| Kiểm thử | `tests/DevMenu.spec.luau` | `tests/GunTuning.spec.luau` |
| Tài liệu | Phiếu này, demo HTML và bốn ảnh trong GD4 | `docs/TIEN-DO.md`, `docs/design/quyet-dinh-moi.md` |

### Thử nhanh trong Roblox Studio

1. Đồng bộ nhánh hiện tại qua Rojo. Căn cứ dùng `rojo serve base.project.json` (34873, ExtractionGameBase). Trận dùng `rojo serve default.project.json` (34872, ExtractionGame). Kiểm tên trước khi Accept. Nếu cổng đã dùng, kiểm Rojo đang trỏ tới nhánh nào.
2. Để `Workspace.StudioUseRealData` trống hoặc false trước khi bấm Play. Mở F2 hoặc nút cờ lê. Ở **Lấy đồ**, tìm Gỗ M5, lấy 5 gỗ, mở balo xem. Bấm Xóa balo thử, xem số lượng rồi thử Hủy. Chỉ xác nhận trên balo dùng để thử.
3. Từ thẻ Gỗ, bấm **Chỉnh món đang chọn**. Kéo thanh và xem số nháp. Chỉ khi bấm Áp dụng thì nhãn Override tăng và Bản lưu có dòng Luau mới. Đóng bảng, mở balo và hồi sinh để kiểm nhãn vẫn nổi. Bấm Tắt tất cả, mở lại Bản lưu và kiểm bảng rỗng.
4. Vào Play ở place trận. Thử thả hòm, sửa chỉ số hòm Next Spawn, sinh lại hòm chưa mở, rồi mở hòm. Đến điểm rút và thử Rút lui tức thì. Đối với súng, thử vừa giữ cò vừa bấm F2, đóng và nhấn cò mới.
5. Stop rồi Play lại. Balo thử và ghi đè chỉ tồn tại trong phiên đã dừng. Session Test hai client dùng ID giả -1 và -2 để kiểm trạng thái chung và sửa cùng trường.

**Kết quả trên nhánh** — 811/811 test Lune, StyLua và Selene đạt. Rojo build và check-places đạt cho hai place. Công cụ `tools/validate` không có trên nhánh. Đã đồng bộ ExtractionDemo với Rojo ExtractionGameBase ở cổng 34873 và kiểm Play PC dùng kho giả. Xem kết quả dưới đây.

## Cách xem và bằng chứng Cổng 1

1. Trên nhánh `codex/tiep-quan-gd4-menu-dev-v2`, mở [demo HTML](../design/GD4/menu-dev-v2.html) bằng trình duyệt. Chọn **Chỉnh thông số của Gỗ → Xem cách làm mới**.
2. Mở **Bản lưu**, thử **Tắt tất cả** rồi **Nạp lại bản mẫu**. Quan sát nhãn và Diff. Trong Lấy đồ, bấm **Xóa sạch balo** để xem xác nhận minh họa.
3. Chọn **Xem Pha 2** để xem mô phỏng và Mini-HUD. EN/DE minh họa độ dài chữ. Các cảnh độc lập, nút số liệu và hành động game là hình mẫu, không có kết nối Roblox.

Đã kiểm 14 cảnh HTML trên Edge ở 1280×800, 844×390, 667×375 và 390×844. Không tràn ngang trang. Đã kiểm liên kết, ảnh, đường từ thẻ Gỗ tới Mini-HUD, tắt/nạp lại nhãn và Diff. **Chưa đo** hành vi Roblox, Play hai người, thiết bị thật và CI.

## Tiêu chí đạt Pha 1 sau khi được duyệt

- [ ] Duyệt một thẻ và một cửa sổ mẫu. Người thử tự lấy 5 gỗ, chỉnh số, phân biệt nháp với số đang chạy và tắt ghi đè.
- [ ] Hai người thấy đúng phiên bản. Sửa đồng thời, yêu cầu lặp, bản cũ sau đổi code, lỗi kho, UserId thiếu quyền và game chính đều được xử lý đúng. Tắt một lần trả cả súng lẫn kinh tế về gốc.
- [ ] Diff chỉ có khóa khác gốc đã áp dụng, kiểm cả khi trả về gốc, số 0 và công tắc tắt. Nhãn vẫn hiện qua menu khác. Kiểm Live, Next Spawn và làm mới không nhân đồ.
- [ ] Kiểm balo đầy, hủy xóa, đổi đồ trước xác nhận, đồ bảo vệ, rút một lần, ánh sáng trả về cũ và các nút đúng bối cảnh.
- [ ] F2 khi đang bắn, ngắm hoặc nạp không phát lệnh ngoài ý muốn. Nút kéo điện thoại không che HUD. Ảnh Studio cạnh bản vẽ, kiểm en/vi và một ngôn ngữ dài, dự phòng 40% cho chữ dịch.
- [ ] PR triển khai có kết quả test, kiểm hai place, Output sạch lỗi và CI xanh. Tuán duyệt Cổng 2 và tự merge.


### Play kiểm tra theo yêu cầu ngày 27/12/2026

ExtractionDemo, place căn cứ. Rojo còn kết nối nhánh Pha 1. Thuộc tính StudioUseRealData không bật trước và sau Play. Đã Stop về Edit sau ca thử.

| Ca | Kết quả |
|---|---|
| F2 và chuột | ĐẠT. F2 mở, đóng, mở lại. Khi mở, MouseBehavior là Default. |
| Lấy và xóa balo thử | ĐẠT. Máy chủ ghi giao dịch cấp một Lò xo và một Gỗ M5. Xác nhận hiện đúng hai món. Giao dịch xóa đưa cả hai ô từ 1 về 0. |
| Override | ĐẠT. Kéo giá trị Gỗ từ 10 lên 14 giữ số đang chạy là 10. Bấm Áp dụng đổi thành 14 và hiện nhãn. Đóng F2 vẫn thấy nhãn. Tắt tất cả đưa số về 10, nhãn ẩn và Bản lưu hiện `return {}`. |
| Output | TRƯỢT tiêu chí sạch lỗi. Studio báo TexturePack upload bị từ chối với DependenciesPermissionDenied. Trong phần log kiểm được không có lỗi Luau của Menu DEV. |
| Place trận, cảm ứng, hai máy và DataStore Dev | CHƯA ĐO trong lượt này. |


### Play place trận và lỗi TexturePack

Map1, place 109272780454802 thuộc Extraction Dev. Đồng bộ đúng dự án Rojo ExtractionGame qua cổng riêng 34888 vì cổng 34872 đang phục vụ project cũ. Workspace.StudioUseRealData không bật. Đã Stop về Edit và giữ kết nối Rojo.

| Ca | Kết quả |
|---|---|
| F2 | ĐẠT. Menu mở trong role raid, chuột ở chế độ Default. |
| Thả hòm | ĐẠT. Server có đúng một DevTestChest trước nhân vật, LootTable là loot_crate_basic. |
| Rút lui tức thì | ĐẠT. Ngoài điểm rút bị từ chối. Dùng Đến điểm rút rồi Rút lui tức thì, trạng thái chuyển từ alive sang out và thống kê hồ sơ thử báo rút 1, chết 0. |
| Tắt override | ĐẠT. Đổi giá Gỗ 10 → 14 thì hiện nhãn. Tắt tất cả trả về 10 và nhãn biến mất. |
| Output | TRƯỢT tiêu chí sạch lỗi. Vẫn có DependenciesPermissionDenied khi Studio tạo TexturePack. Không thấy lỗi Luau của Menu DEV trong phần log đã kiểm. |

Log Studio ngày 26/12 đã có cùng lỗi TexturePack. Khi Play Map1, các model súng có SurfaceAppearance. Đọc thử 10 ColorMap của Glock 17 và M4A1 bằng ContentProvider trả AssetFetchStatus.Failure. Ví dụ Glock 17 phễu băng dùng 100818678274478 và M4A1 tai trích khí dùng 104230571078476. Output chưa ghi texture nào là nguyên nhân của từng lần tạo TexturePack. Hướng xác minh là kiểm mục Permissions → Experiences của các asset mẫu với universe 10788644661, theo [tài liệu quyền asset của Roblox](https://create.roblox.com/docs/projects/assets/privacy). Quyền asset chưa đổi trong lượt này.


### Kiểm quyền Glock 17 và M4A1

- Open Cloud xác nhận hai model gốc và hai ColorMap mẫu đang Active và Approved. Sổ tải lên đã ghi quyền Use của model cho Extraction Dev.
- Yêu cầu cấp Use trực tiếp trên hai ColorMap mẫu trả CannotManageAsset. Đã cấp lại Use cho hai model gốc, bật grantToDependencies, chỉ cho universe 10788644661. Roblox trả thành công cho cả hai model. Roblox xử lý phần quyền phụ thuộc bất đồng bộ, phản hồi này chưa xác nhận từng ảnh con.
- Play lại Map1 bằng kho giả. Nạp đủ 22/22 model. Nạp riêng Glock 17 và M4A1 bằng InsertService đạt, lần lượt thấy 24 và 26 SurfaceAppearance. Cầm cả hai khẩu trong game đạt. Trong ca chuyển súng có theo dõi riêng không phát sinh dòng TexturePack mới ngay lúc chuyển. Output toàn phiên vẫn có DependenciesPermissionDenied. Các dòng lỗi không nêu asset ID, nên chưa xác định được phần phụ thuộc nào gây các lỗi còn lại.
- Đọc trực tiếp 132 URL ảnh thành phần vẫn trả Failure. Đây là phép thử riêng với kết quả render trong game. SurfaceAppearance stream texture pack đã xử lý và không được ContentProvider.PreloadAsync hỗ trợ trực tiếp theo [Roblox ContentProvider](https://create.roblox.com/docs/reference/engine/classes/ContentProvider#PreloadAsync).
- Cổng sạch TexturePack chưa đạt. Dừng Play và giữ Map1 ở Edit với Rojo. Pha 2 giữ nguyên phạm vi thiết kế.


### Kiểm và cấp quyền bằng khóa của chủ asset

- Open Cloud cấp Use cho Extraction Dev thành công trên 132 ảnh thành phần, gồm 63 của Glock 17 và 69 của M4A1. Endpoint cấp quyền không trả trạng thái trước khi cấp, nên kết quả chỉ xác nhận trạng thái chấp nhận sau yêu cầu.
- Dùng SerializationService trong Play để đọc mô hình đã nạp và xác định thêm 44 ID TexturePack riêng. Glock 17 có 21 ID, M4A1 có 23. Cấp Use trực tiếp cho cả 44 ID với khóa của chủ asset, Roblox chấp nhận 44/44. Danh sách ID và từng loại bản đồ ảnh nằm trong `build/dev-texture-permission-audit.json` trên máy chạy thử.
- Play mới trên Map1 bằng kho giả đã cầm được cả hai khẩu. Output vẫn có `DependenciesPermissionDenied` và `TexturePack asset creation has failed after multiple attempts`. Log không gắn ID asset với lần tạo thất bại. Không xác nhận bản đồ ảnh PBR đã đủ hoặc Output sạch.
- Tài khoản đang đăng nhập Studio là 12146229636, còn chủ asset và experience là 12054910019. Khóa đã dùng cấp quyền thuộc luồng của chủ asset, nhưng phiên Play tiếp tục chạy dưới tài khoản Studio hiện tại. Cần thử một lần dưới tài khoản Studio chủ asset để đối chiếu. Chưa cấp cho tài khoản cá nhân, chỉ cấp cho universe Extraction Dev.
- Đã Stop, Map1 ở Edit. Không đổi code game, Pha 2 vẫn chờ.

### TexturePack để xử lý sau

Tuán cho ghi lại và tiếp tục Pha 2. Owner 12054910019 đã cấp Use cho Extraction Dev với 132 ảnh và 44 gói texture. Map1 vẫn báo DependenciesPermissionDenied khi Studio chạy bằng tài khoản thử MCG_LTB. Việc còn lại là lặp lại cùng cảnh với Studio đăng nhập chủ asset, lưu Output và đối chiếu quyền trước khi thay hoặc nhập lại model. Không có thay đổi code hay đồ họa để che lỗi này.


### Pha 2 đã triển khai

- **Lấy đồ:** tìm không dấu, thêm từ đồng nghĩa theo nhóm, ghim món, và hai bộ trang bị xem trước. Máy chủ cấp nguyên bộ trong một giao dịch trên hồ sơ giả. Lưới chỉ dựng các hàng nhìn thấy và hàng đệm.
- **Chỉnh số:** giá bán dự kiến mỗi món gọi cùng Shop.unitPrice với Shop.price ở máy chủ. Các trường khác hiện chênh lệch so với gốc. Mô phỏng 100 hòm nhận cấp, mã loại, mã khu vực, seed và số đang chạy hoặc nháp đã chọn. Dùng cùng DevCrates.roll và không sinh vật phẩm.
- **Mini-HUD:** tối đa ba trường. Đóng F2, giữ H và kéo, hoặc chạm thanh ở thiết bị cảm ứng. Chỉ gửi khi thả. Nút Bỏ ghim nằm ở mỗi thanh.
- **Bản lưu:** Diff Luau, xem chênh lệch, hoàn tác/làm lại tối đa 20 lần chỉnh số của người dùng trên phiên bản máy chủ hiện hành. Bản lưu cũ và thao tác đổi cấu hình từ phiên khác có thể làm lịch sử hết hiệu lực. Ba ô lưu Pha 2 dùng trong phiên. Xuất JSON để giữ qua lần Play sau. Bản JSON giữ khóa số của DevSchema và giá trị gốc để kiểm tương thích. Xem trước rồi mới áp dụng. Phụ kiện lắp sẵn và công thức từ giao diện cũ vẫn dùng bộ lưu cũ.
- **Thông số chiến đấu:** thiệt hại sau xử lý và khoảng cách giữa hai nhân vật lấy từ server. Độ giật là số camera cục bộ của phát gần nhất. Công tắc chỉ dùng trên hồ sơ thử. Không đưa các số của người chơi khác vào bảng.

### Kiểm Pha 2 trên bản sao cục bộ, hồ sơ giả

| Ca | Kết quả |
|---|---|
| Kiểm tự động và build | 813/813 Lune. StyLua và Selene đạt. Rojo build và check-places đạt cho căn cứ và trận. |
| Ghim và kéo Mini-HUD | ĐẠT trên PC. F2 ghim thanh Gỗ, đóng F2, giữ H. Nháp chưa tạo Override khi kéo. Nhả chuột áp từ 10 lên 16. |
| Mô phỏng và tìm kiếm | ĐẠT. Seed 42 cho kết quả 100 hòm và bảng số món. Tìm "go" vẫn có Gỗ M5. |
| Bản lưu | ĐẠT. Diff Gỗ 16 → hoàn tác về rỗng → làm lại 16. Xuất JSON và thử xem trước rồi nhập giá 19. |
| Combo và thông số chiến đấu | ĐẠT. Bộ cơ bản vào balo trong một giao dịch. Bắn thử ghi 30 sát thương ở 14 stud. Phát tiếp theo hiện độ giật cục bộ. |
| Output và máy đích | Output bản sao có TexturePack HTTP 429. Không thấy lỗi Luau trong ca kiểm. Chưa đo cảm ứng, hai người đồng thời và scene trong place Dev đang mở. |

Cách xem tại Studio: dùng F2, chọn Gỗ → Chỉnh món đang chọn → Ghim thanh trượt. Đóng F2, giữ H rồi kéo. Mở Chỉnh số → Mô phỏng hòm và Bản lưu để thử JSON. Ở Thử nhanh, bật thông số chiến đấu trước khi bắn bia. Phiên thử đã Stop về Edit.


### Nghiệm thu Pha 2 qua Rojo trên hai place Dev

- ExtractionDemo (base) kết nối ExtractionGameBase 34873. Map1 (raid) kết nối ExtractionGame 34888. Không bật StudioUseRealData. Không lưu hay publish place.
- PC trên cả hai place đạt Mini-HUD, mô phỏng hòm seed 42, hoàn tác và làm lại. Căn cứ đưa giá Gỗ 10 → 16, Map1 đưa 10 → 15, Diff về rỗng khi hoàn tác. Kiểm cảm ứng trên iPhone 17 Pro giả lập, ngang 874×402. Phát hiện menu thiếu nút đóng và đầu vào GUI của Simulator có thể khác đối tượng đầu vào theo dõi khi kéo. Thêm nút Đóng và dùng cùng luồng touch toàn cục cho thao tác chạm, di chuyển, nhấc tay. Thử lại đạt: bấm cờ lê, ghim, đóng, kéo không hiện override, nhấc tay gửi đúng giá Gỗ 10 → 13. Chưa thử máy thật.
- Hai client trên Map1 gặp OutOfMemoryGraphics trong Studio. Thử lại trên ExtractionDemo, cả Player1 và Player2 nạp kho giả. Cả hai tạo nháp từ giá 10. Player2 áp 14, Player1 gửi nháp 16 từ cùng bản cũ và thấy thông báo xung đột, số hiện tại 14, nháp còn 16. Player1 xác nhận lại để áp 16, sau đó hoàn tác. Cả hai thấy Diff trở về 14. Đạt ca chống ghi đè và đồng bộ hai người ở căn cứ.
- TexturePack giữ trong hồ sơ lỗi riêng, chưa xử lý trong lượt này.


### Sửa lỗi sau nghiệm thu

- Chạy lại Map1 với hai client, dùng kho giả và đặt chất lượng đồ họa Editor/Play của Studio ở Level03 cho lượt thử. Hai client vào được trận. Cả hai bắt đầu từ giá Gỗ 10. Bản 14 được áp dụng trước và bản nháp 16 từ cùng phiên bản bị máy chủ từ chối. Sau khi xác nhận lại và hoàn tác trên client thứ hai, client còn lại cũng thấy Diff ở 14. Đã kết thúc phiên nhiều người và trả Editor về Level21, Play về Automatic. Đây là thiết lập QA trên máy hiện tại. Chưa xác nhận xử lý nguyên nhân hết bộ nhớ ở mức đồ họa cũ.
- Mini-HUD cập nhật giao diện khi đổi số, trạng thái, ngôn ngữ hoặc độ giật. Khi đang tương tác, chiến đấu ngừng giữ cò và phải bấm lại để bắn. Mất focus hủy lượt kéo. Nút cờ lê giữ đúng ngón đang kéo và giới hạn trong vùng an toàn khi kích thước thay đổi.
- Play lại ExtractionDemo trên iPhone 17 Pro giả lập. Kéo cờ lê 50 px mà menu vẫn đóng, chạm lại mở được. Kéo thanh ghim không hiện override lúc giữ, nhấc tay mới áp giá Gỗ 10 → 13. Đã đưa thiết bị về mặc định và dừng cả hai place về Edit. Giữ TexturePack trong hồ sơ xử lý riêng.


### Quyền TexturePack của tài khoản Studio

- Kiểm trên Map1 với hồ sơ giả. Ở lượt đối chứng, Output server có 8 dòng DependenciesPermissionDenied trong 512 dòng gần nhất, cùng HTTP 429 và lỗi thử lại.
- Dùng khóa của chủ asset cấp Use trực tiếp cho tài khoản thử Studio MCG_LTB đối với đúng 176 phụ thuộc của Glock 17 và M4A1. Gồm 132 ảnh thành phần và 44 TexturePack. Roblox nhận đủ 176, không lỗi API. Quyền Use của Extraction Dev vẫn giữ nguyên. Không mở quyền công khai.
- Play mới cùng Map1, nạp đủ 22/22 model súng. Cầm lần lượt Glock 17 và M4A1. Trong log mới đã kiểm không còn dòng DependenciesPermissionDenied, còn HTTP 429 từ PublishService khi Studio tạo TexturePack. Raw PreloadAsync của các URL ảnh không xác nhận texture pack runtime. Hai khẩu hiện model thật, chưa xác nhận đầy đủ PBR.
- 429 còn là lỗi mở. Roblox đã nêu giới hạn phía dịch vụ cho TexturePack và hướng mở lại Studio trước khi xem Output trong [thông báo kỹ thuật](https://devforum.roblox.com/t/pbr-textures-fail-to-load-in-game-and-texturepack-uploads-return-http-429/5045469/20). Dùng Map1 đang có, thử lại một lượt sau khi hết giới hạn. Giữ nguyên SurfaceAppearance và chưa publish.


### Đối chứng cả bộ súng sau khi mở lại Map1

- Lượt mở lại Studio tái hiện lỗi quyền khi nạp cả bộ. Đã kiểm 509 SurfaceAppearance của 22 model súng, linh kiện dùng chung và kính. Cấp Use cho tài khoản Studio trên 1.655 phụ thuộc đã xác định, gồm 1.362 ảnh và 293 TexturePack hiện hữu. Roblox chấp nhận toàn bộ. Phạm vi là một tài khoản thử đã được cấp quyền cho model cha. Danh sách theo model ở `build/dev-texture-studio-dependencies.json`.
- Lượt Play sau cùng trên Map1 dùng hồ sơ giả. Cầm được Glock 17 và M4A1. Log tệp từ lúc server khởi động không còn DependenciesPermissionDenied tại thời điểm kiểm, còn HTTP 429 khi PublishService tạo TexturePack. Giữ PBR theo nguồn. Chưa kết luận PBR đầy đủ hay bản phát hành sạch lỗi.
- Đã Stop. Map1 để ở Edit, Rojo ExtractionGame cổng 34888. Căn cứ giữ nguyên. Chưa publish, không tạo place hoặc RBXL mới.


### Kiểm lại sau khi ngừng gặp HTTP 429

- Đợi hơn năm phút từ dòng HTTP 429 cuối rồi Play lại trên Map1 đang mở, dùng hồ sơ giả. Mặc định không có ghi hay publish place. Quan sát Glock 17 và M4A1 khi cầm.
- Trong client, Glock 17 có 13/13 SurfaceAppearance với tham chiếu TexturePack, ColorMap, RoughnessMap và MetalnessMap. M4A1 có 18/18. Cả hai hiện model thật, có chi tiết bề mặt trong ảnh. Không có NormalMap trong hai cấu hình đang cầm.
- Tệp log chỉ tính từ lúc bắt đầu lượt Play mới có 0 HTTP 429 và 0 DependenciesPermissionDenied. Studio vẫn ghi 696 dòng báo tạo TexturePack thất bại và các lần tải nội dung bằng hash không tìm thấy. Lỗi không ghi asset ID của hai khẩu. Vì vậy xác nhận tham chiếu ở cấu hình đang cầm, chưa xác nhận toàn bộ PBR đã tải thành công.
- Đã Stop về Edit. Không tạo RBXL, không upload, không publish.


### Khoanh vùng các model từng thiếu gói TexturePack

Cùng Map1, kho giả, không tạo place mới. Lượt Play bắt đầu lúc 15:13:37 UTC. So bản ghi tham chiếu TexturePack trong các model sau khi Studio nạp xong, đồng thời xem log toàn phiên để tránh bộ đệm Output bỏ mất dòng đầu.

- Trong bản ghi cũ, AUG, M249, RPK, M134, Kar98k và AWM không có tham chiếu pack dạng asset ID. SCAR-L và SVD chỉ có một phần số ID hiện nay. M4A1 có một lượt mở lại Studio mất toàn bộ tham chiếu, rồi xuất hiện lại ở lượt kế tiếp. Đây là những model có bằng chứng quan sát được, chưa đối chiếu được từng dòng lỗi cũ vì log Roblox chỉ ghi hash hoặc thông báo chung.
- Lượt mới nạp 22/22 model súng và đủ tham chiếu cho 509/509 SurfaceAppearance trong cả client và server. Lúc cầm, Glock 17 có 13/13 mặt và M4A1 có 18/18 mặt tham chiếu gói. Các ảnh nguồn vẫn là cùng 63 ID và 69 ID của hai khẩu. Toàn bộ 21 và 23 ID gói riêng của hai model ở lượt này khác bộ ID quan sát trong đợt lỗi. Hai khẩu đều thấy có chi tiết bề mặt trong ảnh Play.
- Đối chiếu log sau gần một phút, 0 HTTP 429, 0 DependenciesPermissionDenied, 0 lỗi tạo TexturePack, 0 dòng Request asset was not found. Không thấy ảnh hưởng tới hai khẩu ở lượt này. Đây là kết quả Studio, chưa kiểm bản phát hành. Map1 đã về Edit.
