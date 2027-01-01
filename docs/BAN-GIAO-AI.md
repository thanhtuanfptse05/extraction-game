# Bàn giao Extraction Game cho phiên AI mới

**01/01/2027 · 96/97 mục đạt (99,0%) · Việc còn mở trong sổ là [15.03 trên điện thoại thật](demos/GD4-tich-hop-15.03.md).** Đã kiểm xong nhóm 16, nhóm 17 và [lượt F cục bộ](demos/GD4-tich-hop-F.md). Bản này đã vào `main` ngày 01/01 (PR 193). Chưa nghiệm thu phát hành, chưa publish.

## Cập nhật sau đợt rà soát 01/01/2027

Phần này mới hơn mọi chỗ khác trong tệp. Các mục bên dưới giữ nguyên như Codex bàn giao, trừ vài câu đã sửa cho khớp.

- **Vai trò.** Bên nào đang mở thì làm chính; Claude và Codex cùng theo một bộ luật ở [AGENTS.md](../AGENTS.md) (D-173). Ai đang giữ việc gì ghi ở đầu [TIEN-DO.md](TIEN-DO.md).
- **GitHub.** Nhánh `codex/tiep-quan-gd4-tich-hop` đã được push kèm tệp LFS, có một PR tổng vào `main` chờ Tuán merge. PR 183 đến 192 đã đóng kèm ghi chú. Trên máy cần `git pull` (chỉ tua tới) để lấy các commit tài liệu của đợt rà soát.
- **Quyết định.** Sổ CX đã đóng. Mọi quyết định thiết kế trong sổ đã có mã D-139 đến D-172 ở [nhật ký](design/nhat-ky-quyet-dinh.md), nay là bản gốc cùng [bản thiết kế hợp nhất](design/thiet-ke-hop-nhat.md). Quyết định mới ghi thẳng vào nhật ký.
- **Lỗi và chỗ lệch.** Một lỗi P0 ở trao đổi quán rượu (đã sửa 01/01, chưa thử lại trong Studio), 307 chỗ lỗi kiểm kiểu (đã sửa 01/01), bốn P2, ba P3 và tám chỗ game khác thiết kế: [kết quả rà soát](soat-du-an-2027-01-01.md). Đợt sửa thứ hai ngày 01/01 đã sửa ba P2, hai P3 và các chỗ lệch L2 đến L5 (D-174 đến D-177); còn mở một P2 trước phát hành, một P3 và giao diện L6. Chưa bản sửa nào được thử lại trong Studio.

## Bắt đầu phiên mới

Làm việc bằng tiếng Việt. [Đoạn nhắn mẫu](PROMPT-TIEP-TUC.md) là đủ để tiếp quản. Tự đọc hồ sơ trên máy, không cần lịch sử hội thoại cũ. Nếu Tuán chỉ gửi đoạn đó, hãy thực hiện ba việc dưới đây rồi báo ngắn và chờ lời giao tiếp theo.

1. **Xác nhận đúng thư mục.** Từ vị trí của tệp này, đi lên một cấp khỏi `docs` để lấy gốc dự án. Đọc [TIEN-DO.md](TIEN-DO.md) trước. Terminal có thể đang ở `extraction-game` của Menu DEV V2. Chuyển sang `extraction-game-tich-hop` rồi kiểm nhánh và thay đổi trên đĩa.
2. **Tự đọc tài liệu theo bảng bên dưới.** So trạng thái trong sổ 97 mục với phiếu, bằng chứng và lịch sử Git. Nếu có mốc mới hơn, đọc phần thay đổi sau `e7719542`. Mốc này chốt kết quả F. Các commit bàn giao về sau có thể chỉ sửa tài liệu. Không đưa nhánh lùi về mốc cũ.
3. **Báo lại cho Tuán** thư mục và mốc vừa xác minh, tiến độ thực tế, phần đã thử, phần chưa đo, tệp nào thiếu và việc nên làm tiếp. Chỉ sửa game, dựng bản hoặc mở Play khi được giao việc cần các bước này. Nếu tin nhắn có cả việc cụ thể, tiếp tục việc được giao sau khi đọc.

```powershell
Set-Location -LiteralPath "$env:USERPROFILE\Downloads\FreeTime\Roblox Design\extraction-game-tich-hop"
git rev-parse --show-toplevel
git status --short --branch
git log -12 --oneline
git worktree list
git merge-base --is-ancestor e7719542 HEAD
$LASTEXITCODE
git lfs status
```

Nhánh tích hợp là `codex/tiep-quan-gd4-tich-hop`. Mã trả về 0 xác nhận có mốc F trong lịch sử. Nếu khác 0, kiểm tra lại đường dẫn, nhánh và lịch sử trước khi sửa. Sáu mục ngoài Git đã có sẵn và được liệt kê trong phần sao lưu. Không dọn hoặc đưa chúng vào commit khác.

[Tài liệu cần đọc](#tài-liệu-phải-tự-đọc) · [Lịch sử từ 26/12](LICH-SU-CODEX.md) · [97 phiếu kiểm](TASKS.md#tra-từng-phiếu-trong-17-nhóm) · [Việc còn mở](#việc-tiếp-theo-và-điều-kiện-nghiệm-thu) · [Bản dựng và bằng chứng](#bản-game-bản-đồ-và-bằng-chứng-hiện-hành) · [Phục hồi](#sao-lưu-và-phục-hồi)

## Tài liệu phải tự đọc

Các liên kết bên dưới trỏ tới tài liệu trên máy. Số liệu ở đầu bảng tiến độ và kết quả gần nhất trong từng phiếu là căn cứ cho hiện trạng. Các dòng “chờ”, “chưa bắt đầu 16.01”, “86/97” và kết quả kiểm cũ trong nhật ký mô tả đúng thời điểm ghi.

| Thứ tự | Đọc và đối chiếu |
|---|---|
| 1 · Quy định | [Tiến độ dự án](TIEN-DO.md), [AGENTS.md](../AGENTS.md), [CLAUDE.md](../CLAUDE.md), [phân quyền](OWNERSHIP.md), [cấu hình kho kỹ năng](../.roblox-kb/project.toml). Luật chung nằm ở AGENTS.md; từ 01/01/2027 bên nào đang mở thì làm chính (D-173). |
| 2 · Tiến độ thực hiện | [Bảng tích hợp và các việc tồn đọng](TIEN-DO-TICH-HOP.md), [sổ 97 mục](tasks/GD4-tich-hop.md), [task dự án](TASKS.md), [kiểm xuyên suốt F](demos/GD4-tich-hop-F.md). Đọc [lịch sử từ 26/12](LICH-SU-CODEX.md), tra các phiếu gốc và bằng chứng theo từng mã. |
| 3 · Kế hoạch và luật chơi | [Kế hoạch triển khai](ke-hoach-trien-khai.md), [thiết kế hợp nhất](design/thiet-ke-hop-nhat.md) theo mục Cách đọc, [nhật ký quyết định](design/nhat-ky-quyet-dinh.md) (bản gốc, tới D-173), [sổ CX đã đóng](design/quyet-dinh-moi.md) để tra lời gốc. Chú ý CX-043, CX-049, CX-053, CX-056–057, CX-059 đến các quyết định C86, phương án B và lệnh tiếp tục toàn bộ. Khi bản hợp nhất lệch Nhật ký, theo Nhật ký và kiểm thêm các quyết định mới thay thế. |
| 4 · Việc còn mở | [15.01](demos/GD4-tich-hop-15.01.md), [15.02](demos/GD4-tich-hop-15.02.md), [15.03](demos/GD4-tich-hop-15.03.md), [CX-067–072](demos/GD4-tich-hop-15.03-UI.md), các mốc giao diện bên dưới và [kiểm C86 trên PC](demos/GD4-tich-hop-16.01.md). Đọc riêng các phiếu Dev bên dưới để biết cần người, thiết bị và quyền gì. |
| 5 · Bản đã ghép | Đọc các phiếu 16.01–16.04 và 17.01–17.06 trong bảng kết quả bên dưới. Xem [hai place](places.md), [căn cứ](base-map.md), [dữ liệu](data.md), [giao dịch](transactions.md), [bản dịch](localization.md) và [hướng dẫn dựng 16B](../tools/base16/README.md). |
| 6 · Trước khi nhận việc mới | Tra [mẫu phiếu](demos/_TEMPLATE.md), [mẫu task](tasks/_TEMPLATE.md), thiết kế và phạm vi của việc được giao. Dùng `roblox-task-execution` và quy trình đúng miền theo cấu hình. Với UI dùng `roblox-interface-design`, khi kiểm dùng `roblox-game-testing`, map dùng `roblox-map-production`, model dùng `roblox-3d-modeling` và ưu tiên `local-asset-3d` khi dựng hoặc đo theo ảnh. |

## Công việc từ 26/12/2026 đến 01/01/2027

**Đã tổng hợp kế hoạch, task và tiến độ của cả kỳ.** Để tra một việc, bắt đầu ở [task theo giai đoạn và 17 nhóm](TASKS.md), mở phiếu theo mã trong [sổ 97 mục](tasks/GD4-tich-hop.md), rồi đối chiếu [lịch sử Codex](LICH-SU-CODEX.md). [Kế hoạch GĐ0–9](ke-hoach-trien-khai.md) ghi điều kiện nghiệm thu từng giai đoạn. Tỷ lệ 99,0% chỉ đo danh sách tích hợp.

| Ngày tại Việt Nam | Công việc, quyết định và kết quả | Commit trong kỳ |
|---|---|---:|
| 26/12 | Nhận từ `3d4cbff4` sau PR 182. Thử 20 súng, sửa nút cảm ứng, thiết kế rương và tỷ lệ hòm, bốn phiếu GĐ6, đợt loot đầu và F4 ba tab | 18 |
| 27/12 | Hộp đạn, giá, sáu quầy và một NPC thu mua, giỏ hàng, xây dựng phòng 3D, công thức, Menu DEV V2 và luồng Raid sang Map Test 1 | 42 |
| 28/12 | [12 nhánh cơ chế](LICH-SU-CODEX.md#cac-viec) gồm đợt đồ 2, nhiệm vụ, XP, y tế, trao đổi, AI, HUD, PvP, tiêu hao, phòng, tai nghe và đội ba người, vùng nhiệm vụ. Song song có UI, hòm xác, sảnh, khu dân cư, hậu cần, quán và chỉ huy | 14 |
| 29/12 | [Vành căn cứ V3](../../extraction-game-vien-can-cu/docs/demos/GD4-vien-can-cu.md), hồ sơ cục bộ và kiểm GLB trước khi ghép. Xem cả [các bản chỉ lưu trên máy](LICH-SU-CODEX.md#cuc-bo) | 0 |
| 30/12 | Quy hoạch Cửa Hầm, màu 04W, kiểm kê và sao lưu trước ghép. Mở sổ, ghép và kiểm 01.01–05.06 | 34 |
| 31/12 | Từ 05.07 đến 14.04, ghép 07 sau 10. Kiểm 15.01–02, rà 15.03, Inspect, khay, icon PC và cảm ứng tới CX-082 | 102 |
| 01/01 | HUD Precision, 20 súng C và 86 phụ kiện C, kiểm trong Studio, Cửa Hầm B, cập nhật HTML, nhóm 17, lượt F và hồ sơ sau F | 22 |

[232 commit phân theo ngày](LICH-SU-CODEX.md#nhat-ky) là số mã Git khác nhau trên [các nhánh đối chiếu](LICH-SU-CODEX.md#nhanh) đến `15e5fabb`. Có 155 trong lịch sử nhánh tích hợp và 77 ngoài nhánh. Một số thay đổi được làm lại hoặc chuyển bằng tay. Không ghép lại cả nhánh cũ chỉ vì thiếu mã commit. [Sổ quyết định](design/quyet-dinh-moi.md) có bổ sung các dòng đầu kỳ, phân biệt hai dòng CX-018, tách CX-027 với CX-027-HX và dẫn tới phiếu CX-075.

### Kết quả 01–15 cần giữ

| Nhóm | Đạt | Kết quả và giới hạn |
|---|---:|---|
| [01 · Nền](demos/GD4-tich-hop-01.01.md) | 7/7 | Sửa điểm xuất hiện sau tải, kiểm hồ sơ, giao dịch, gói đầu, kho, túi, lục và hủy bán. Còn DEV-01 |
| [02 · Súng](demos/GD4-tich-hop-02.01.md) | 8/8 | 20 mẫu, 19 ngắm, M134 bắn hông. Lắp tháo phụ kiện, cấu hình, bắn nạp, giáp đạn, di chuyển và thương tích. Còn DEV-02 |
| [03 · Kinh tế](demos/GD4-tich-hop-03.01.md) | 8/8 | Đối chiếu rương 15/30, mô phỏng 14 triệu hòm, giá, hai đợt đồ, 359 icon, tám món ném và trời sáng. [03.02](demos/GD4-tich-hop-03.02.md) là kiểm thiết kế. Chưa thay toàn bộ dữ liệu chạy |
| [04 · NPC](demos/GD4-tich-hop-04.01.md) | 3/3 | Sáu quầy, giỏ mua và ngăn thu mua. Chặn thanh toán lặp và trả lại đồ |
| [05 · Phòng](demos/GD4-tich-hop-05.01.md) | 8/8 | Xây 3D, sáu bàn, năm bậc phòng, 20 bản vẽ, sửa đồ, hòm nhận. Bàn Chế Tạo khóa cấp 3. Bàn Nâng Cấp mới có khung |
| [06 · Tiến trình](demos/GD4-tich-hop-06.01.md) | 5/5 | Nhật ký J, quan hệ, thưởng, XP, K có ba nhánh và 18 nút. [06.05](demos/GD4-tich-hop-06.05.md) kiểm khung và hoàn điểm, còn hiệu ứng kỹ năng |
| [07 · Vùng nhiệm vụ](demos/GD4-tich-hop-07.01.md) | 3/3 | Thăm dò, đặt, giữ và xin lại đồ nhiệm vụ. Còn thử nhiều máy trên bản đồ |
| [08 · Y tế](demos/GD4-tich-hop-08.01.md) | 6/6 | Chữa, giường, độ bền thuốc, hồi dần, TS1–9 và thể lực. Đã dùng danh mục GĐ4 |
| [09 · Giao dịch](demos/GD4-tich-hop-09.01.md) | 3/3 | Hai khay, giới hạn chênh 30%, khóa 5 giây và phí 5% chia đôi. Còn DEV-03 |
| [10 · Hồ Marlow](demos/GD4-tich-hop-10.01.md) | 8/8 | Tổ đội ba người, vé, vào trận, bản đồ, gục, cứu, theo dõi, rút, chết và thoát. Còn DEV-04 |
| [11 · Địch](demos/GD4-tich-hop-11.05.md) | 5/5 | Ba kiểu lính và ba kiểu quái, vỏ, phản ứng. NPC chết tạo hòm Part ngay. Còn DEV-05 |
| [12 · Điều khiển](demos/GD4-tich-hop-12.01.md) | 8/8 | Cung trúng đạn, sát thương, ping Z, la bàn, ngắm, cài đặt O, bốn kênh âm và tai nghe. Còn kiểm tiếng thật |
| [13 · PvP](demos/GD4-tich-hop-13.01.md) | 8/8 | Hàng chờ, đủ điều kiện, lối vào và rút, đồng hồ, chiến đấu, ẩn thông tin, xác, thống kê, hoàn đồ giả lập |
| [14 · Menu DEV V2](demos/GD4-tich-hop-14.01.md) | 4/4 | F2 và H trên PC, cấp đồ, cấu hình và mô phỏng. F4 thuộc bản cũ. Dev ẩn trên cảm ứng |
| [15 · UI](demos/GD4-tich-hop-15.03.md) | 2/3 | Màn hình, nút và khung đã kiểm. Còn ca máy thật dưới đây. Xem thêm lịch sử UI cuối tệp |

## Việc tiếp theo và điều kiện nghiệm thu

**15.03 là mục duy nhất chưa đạt trong 97 mục.** Tuán đã duyệt trực tiếp 10 mục, Codex kiểm 86 theo CX-043. Nhóm 15 đạt 2/3, nhóm 16 đạt 4/4, nhóm 17 đạt 6/6. Các ca Dev và lượt F được theo dõi riêng. Đừng cộng F thành mục thứ 98.

### 15.03 · Thiết bị và ngôn ngữ

Trước lượt thử, xác định bản Dev nào đã chứa C86, HUD Precision và đúng thay đổi cần đo. Bản Base cục bộ 16B phụ thuộc tệp mesh trên PC. Nếu chưa có bản phù hợp trên điện thoại, báo rõ phần còn thiếu cho Tuán. Chỉ publish khi Tuán giao rõ cho đúng lần đó. Dùng hồ sơ thử.

- Ghi thiết bị, độ phân giải, chiều màn hình, bản game, ngôn ngữ, thao tác, kết quả và ảnh. Đổi Anh và Việt. Kiểm chữ dài, mép an toàn, vùng chạm của nút cha và nút con, cuộn kho, kéo thả và tách chồng.
- Thử kho, cả hai khay giao dịch, giỏ hàng, đổi bộ lọc, chọn và mua súng. Kiểm icon súng, phụ kiện khi kéo và khi đặt. Thử ô Gun 2 khi chắc chắn đã có súng trong ô. Mở bằng thao tác giữ trên cả vòng đạn và vòng dùng nhanh.
- Kiểm HUD Raid và la bàn, chỉnh HUD, lưu, thoát và vào lại. Xác nhận menu Dev và HUD Dev ẩn trên cảm ứng. Phân biệt lưu tạm và lưu qua phiên mới.
- Ghi kết quả vào [phiếu 15.03](demos/GD4-tich-hop-15.03.md), sổ và bảng tiến độ. Giữ trạng thái chờ nếu chưa đo máy thật. Không suy rộng từ ảnh PC hoặc điện thoại giả lập.

**Đã có bằng chứng C86.** Trên PC, 4 súng và 4 phụ kiện mẫu hiện đủ trong [kho](demos/bang-chung/C86-1601/Kho.jpg) và [hai khay Trade](demos/bang-chung/C86-1601/Trade.jpg), không thấy ảnh vỡ hoặc cắt mép. [Hai vòng chọn](demos/bang-chung/C86-1601/Vong-chon.jpg) dùng dữ liệu thử để vẽ. Vòng đạn hiện cấp và số lượng, vòng dùng nhanh hiện icon vật phẩm. Không có ô súng hoặc phụ kiện riêng trong hai vòng. Chưa kiểm thao tác giữ ở lượt đó, chưa xem từng mã C86 trên máy thật.

### Việc còn mở ngoài phép đếm 97 mục

| Phần việc | Cần kiểm tiếp |
|---|---|
| [16.02 · Quán rượu](demos/GD4-tich-hop-16.02.md) | Đã gọi được tương tác chủ quán. Ảnh thử chưa cho thấy phím F ở góc đứng cạnh quầy. Kiểm lại từ góc người chơi. Đã hoàn tác thay đổi giao diện thử. |
| [17.01 · Âm thanh](demos/GD4-tich-hop-17.01.md) | Ba ID tiếng súng, tiếng quái và bước chân PvP còn trống. Đã đo hệ số và HUD. Cần nghe thử khi có âm thanh. Theo dõi cảnh báo TexturePack và rbxassethash của bản cục bộ. |
| [DEV-01 · Hồ sơ](tasks/GD4-luu-ben-Dev.md) | Kiểm lưu bền và đăng nhập lại từ kết nối mới trong môi trường Dev riêng. |
| DEV-02 · Tài nguyên | Kiểm [PBR và quyền tải súng](demos/GD4-tich-hop-02.08.md), [359 icon](demos/GD4-tich-hop-03.06.md), atlas và ảnh dự phòng. Đối chiếu từng phạm vi với bộ C86. |
| [DEV-03 · Giao dịch](tasks/GD4-giao-dich-Dev.md) | Hai người thật, quyền giao dịch và mất kết nối. Kết quả hai client cục bộ ở F. |
| [DEV-04 · Tổ đội](tasks/GD4-to-doi-Dev.md) | Ba người, mời đội, chuyển place, cứu, xem, rút và rớt mạng. Nhóm 07 còn dấu trên hai máy, P07 tại Hồ Marlow, cảm ứng và hủy khi chạy, lăn, bắn. Theo sổ 12–14 còn kiểm hoàn đồ liên máy chủ, XP và phụ kiện rơi. |
| [DEV-05 · Hòm xác](tasks/GD5-hom-xac-GLB-Dev.md) | Hòm Part đang dùng. GLB Bản 4 còn chờ đo trong place Dev với quyền tài nguyên phù hợp. |

Chỉ trình nghiệm thu toàn game khi đủ 97 mục hoặc có ngoại lệ được Tuán xác nhận, hết P0/P1, các lỗi còn lại được chấp nhận, hai bản dựng và phục hồi đạt. Chưa có kết quả CI cho mốc này. GĐ8, phát hành GĐ9, boss, clan, bản đồ thứ hai và tính năng mới ngoài phạm vi để sau.

## Bản game, bản đồ và bằng chứng hiện hành

Bản Studio dùng mã C86 tại `dace5745`, bản dựng mới nhất tại `197d95cc`. Các commit nhóm 17 và F đến `e7719542` chỉ thêm hồ sơ, bằng chứng và kiểm thử. Không cần dựng lại để đọc bàn giao.

| Place | Mở đúng tệp | Dung lượng | SHA-256 |
|---|---|---:|---|
| Base | [ExtractionGame-Base.rbxl](../build/Base16B-16.04/ExtractionGame-Base.rbxl) | 31.951.892 byte | `5b5144cea81430c228073a71298d6a2aada5874e8abcad4922bdfc60fe3736ea` |
| Raid | [ExtractionGame.rbxl](../build/Base16B-16.04/ExtractionGame.rbxl) | 31.369.666 byte | `a7eccc4808193a0b5c92e0fb7ad7e80279ca2b0e0db14d689c274dffd756ac37` |

Cả hai bản đã có [HUD Precision](demos/GD4-tich-hop-15.03-HUD-Icons.md), [20 súng C](demos/GD4-tich-hop-15.03-Icon-Sung-C20.md) và [86 phụ kiện C](demos/GD4-tich-hop-15.03-Phu-Kien-C86.md). Tuán đã duyệt và giao thay cả hai bộ icon. Khi dựng lại dùng [Build.ps1](../tools/base16/Build.ps1) để ghép bản đồ sau Rojo. Chỉ chạy Rojo sẽ thiếu BaseMap. Dữ liệu ảnh đã đóng gói trong `src/Client/UI/IconPixels`.

**Base này chỉ dùng cục bộ.** Bản online dùng mesh trên Roblox, dựng bằng [cloud.luau](../tools/base16/cloud.luau) và đã lên game Dev ngày 01/01/2027, xem [TIEN-DO mục 8](TIEN-DO.md). Đã cài và đối chiếu 1.260 mesh trong `content/CuaHam16B` của Studio `version-0f7d2691d8c34f57`. Khi đổi Studio, dùng [trình cài](../tools/base16/Install-LocalMeshes.ps1) theo [README](../tools/base16/README.md). Đường dẫn `rbxasset://CuaHam16B/` cần tệp trên máy. Không publish bản này. Team Create 04W v142 vẫn là mốc tham chiếu đã lưu.

Tuán dùng [Quy-hoach-Cua-Ham.html](../../extraction-game-quy-hoach/build/Quy-hoach-Cua-Ham.html) trong `extraction-game-quy-hoach`. Bản sao [HTML 16B](../build/QH16/Cua-Ham-16B-16.03.html), [gói 3D](../build/QH16/Cua-Ham-16B-16.03.zip) và [so sánh ba phương án](design/GD4/quy-hoach-16/So-sanh.html). HTML giữ mốc 16.03 vì 16.04 chỉ đổi xử lý camera. SHA-256 của HTML hiện dùng là `2ed3fa25a531e41253ef2b0966cc55e09f54bf99604337fabc2a61fdac32ce07`.

Tuán đã chọn B và yêu cầu cập nhật cả bàn trên khi chỉnh mặt bằng hoặc hình học. Giữ [bản trước B](../../extraction-game-quy-hoach/build/Quy-hoach-Cua-Ham-truoc-16B.html) và [bản trước 16.03](../../extraction-game-quy-hoach/build/Quy-hoach-Cua-Ham-truoc-16.03.html). Kiểm thay đổi của người dùng trước khi ghi. Đối chiếu nguồn [quy hoạch](../../extraction-game-quy-hoach/docs/demos/GD4-quy-hoach.md), [sảnh](../../extraction-game-sanh-can-cu/docs/demos/GD4-sanh-can-cu.md), [chỉ huy](../../extraction-game-command11/assets/export/environment/prop_base_yard/plan.png) và [vành](../../extraction-game-vien-can-cu/docs/demos/GD4-vien-can-cu.md). Có nội dung chỉ nằm trên đĩa ở các thư mục này. Đọc trạng thái từng thư mục. Không lấy nhánh khu-chi-huy cũ.

<a id="ket-qua-f"></a>

## Kế hoạch A–F và các mốc vừa hoàn tất

A và B đã kiểm kê 35 thư mục làm việc, lập bản nền, thử phục hồi và chuẩn bị nhánh tích hợp. C theo [sổ 97 mục](tasks/GD4-tich-hop.md). D xử lý xung đột và E kiểm hồi quy cùng từng bước của C. F đã chạy cục bộ. Tra phần cuối từng phiếu để tránh nhầm mục “kế tiếp” trong ghi chép cũ.

| Mục và bằng chứng | Mốc | Kết quả cần giữ |
|---|---|---|
| [16.01 · C86, quy hoạch và phương án B](demos/GD4-tich-hop-16.01.md) | `f50059e0` → `9ad6415a` → `d9c93620` | Tuán duyệt B. Đã ghép Base, rà 130 model, 282 vị trí, 30 tuyến, 32 quầy, 9 luống. Đi 6/6 tuyến. Bãi xe là điểm trở về. Tab 04 không cảnh báo. |
| [16.02 · Năm cụm](demos/GD4-tich-hop-16.02.md) | `f37d85be` | Sảnh, chỉ huy, quán rượu, bảo dưỡng, quầy sự kiện đã nằm trong Base. Bảo dưỡng và quầy sự kiện nằm trong model 095 của khu chỉ huy. Đã thử 8/8 lối và 14 mốc tương tác. Còn kiểm phím F. |
| [16.03 · Vành V3](demos/GD4-tich-hop-16.03.md) | `239a8742` | 9 mô-đun, 2 cảnh ghép, 93 vị trí. Đã chặn xuyên thang, che khe cổng và cập nhật bàn HTML. Đi 13/13 chặng. |
| [16.04 · Màu, mesh và camera](demos/GD4-tich-hop-16.04.md) | `197d95cc` | Giữ bảng màu 1.157 mesh từ 04W, 103 mesh nền B. Nạp 1.260/1.260. Camera qua 40 cột mảnh của 10 mái, người vẫn bị chặn. Đi 11/11 lượt, 5.066 mẫu sàn và 31.320 hướng camera đạt. |
| [17.01 · Tai nghe, HUD](demos/GD4-tich-hop-17.01.md) | `9fbb3fb9` | Đổi 7 mũ, tháo mũ. Từ không mũ đến T7, tầm súng 160 → 240, quái 90 → 135, bước chân 42 → 63 stud. Đo la bàn trên iPhone 7 giả lập. |
| [17.02 · PvP, XP](demos/GD4-tich-hop-17.02.md) | `47e9700c` | Hai client, 1 mạng PvP, 120 XP và 150 XP rút. Không cộng hai lần hoặc tính vào nhiệm vụ hạ quái. |
| [17.03 · Tiêu hao](demos/GD4-tich-hop-17.03.md) | `b590307a` | Đối chiếu 30 mã. 10 danh sách chữa khác thứ tự, cùng tập hiệu ứng. Đã dùng CT4, TS5 và NU6 trong phiên thử. |
| [17.04 · Bản đồ](demos/GD4-tich-hop-17.04.md) | `b645682b` | Hai đội chỉ thấy lối rút của mình. Dấu nhiệm vụ và ping của A không lộ sang B. Chấm địch mất sau tường. |
| [17.05 · Hồ sơ v3](demos/GD4-tich-hop-17.05.md) | `78c643c9` | [Hồ sơ giả](../tests/lib/profile-v3.json) lên v4 qua hai lần lưu JSON, giữ kho, tiền, kỹ năng, tùy chọn, bản vẽ và độ bền thuốc. Có [bài hồi quy](../tests/LegacyRoundTrip.spec.luau). |
| [17.06 · Vòng chơi](demos/GD4-tich-hop-17.06.md) | `e55b0b5c` | Mua, mặc giáp, nhận nhiệm vụ, nhặt, rút, trả, bán, chế và nâng phòng. Vào lại còn 9.120 tiền, giáp T1, CT1, CT4 và phòng cấp 2. Kết hợp mô-đun trong Edit và Play, chuyển hồ sơ bằng JSON. Chưa đi qua mọi nút quầy hoặc chuyển place thật. |
| [F · Kiểm xuyên suốt](demos/GD4-tich-hop-F.md) | `e7719542` | Người mới nhận một gói, lập đội, PvP, chết mất đồ đúng ô. Hai client đổi CT4 xong còn 148 tiền mỗi bên. Ngắt giữa lượt sau, khôi phục khay đúng mã, không nhân đồ. Dùng Base nền với bàn thử, hồ sơ giả. |

**Kết quả kiểm cuối** gồm 925/925 bài Lune trong 118 tệp, StyLua, Selene và kiểm thay đổi Git. Phục hồi thử từ ZIP, Base có 33 mốc không lỗi, hai place đúng vai với 64 mô-đun dịch vụ mỗi bên, 1.813 khóa dịch. Đã dừng Play, trả giả lập về mặc định, đóng các phiên QA và dọn tệp thử do Codex tạo.

## Quy tắc làm tiếp

- Khi Tuán giao làm tiếp, bám phạm vi mới nhất và nhịp làm liên tục theo CX-043. Nếu nhận “chờ”, hoàn tất và lưu mốc đang làm rồi dừng. Phân biệt Tuán trực tiếp duyệt với Codex kiểm theo ủy quyền. Giữ hai cổng duyệt. UI và model cần bản vẽ đã được duyệt. Không tự đổi luật. Hỏi từng câu khi cần Tuán quyết định. Hai lần sửa cùng lỗi chưa đạt thì dừng phân tích và báo.
- Trước khi sửa, chạy `git fetch origin`, kiểm nhánh, PR và phần phiên khác giữ. Dùng CodeGraph trước khi tra mã nếu chính thư mục gốc có `.codegraph/`. Không reset, rebase hoặc ghi đè thay đổi của người khác. Chỉ Tuán merge. Không force push, publish, xóa place hay dữ liệu. Chỉ push nhánh của việc Tuán đã giao, để mở PR. Giữ nguyên `assets/maps/` cùng các vùng cấm trong AGENTS.md.
- Giữ giao dịch do máy chủ xử lý, tương thích hồ sơ cũ, ngôn ngữ mặc định tiếng Anh, khóa EN/VI và hỗ trợ đổi ngôn ngữ. Không đưa lại vật phẩm demo. CX-053 dùng danh mục GĐ4, hàng cơ bản không khóa theo quan hệ. Giữ luật quà và viện trợ CX-049. Kỹ năng có 3 nhánh, phí hoàn TẠM 200 mỗi điểm tại căn cứ. Bàn Chế Tạo cấp 3 còn khóa theo 05.03.
- CX-056 thay phần NPC gục của CX-027-HX. NPC chết thành hòm ngay. Chỉ người chơi còn đồng đội đứng mới có thể gục. CX-027 về tiêu hao vẫn riêng.
- Ghi quyết định mới, kèm nguyên lời ngắn của Tuán, thành một dòng D trong [nhật ký quyết định](design/nhat-ky-quyet-dinh.md) và sửa [bản thiết kế hợp nhất](design/thiet-ke-hop-nhat.md) cho khớp. Sau mỗi bước cập nhật phiếu, bằng chứng, lỗi, mốc quay lại, sổ 97 mục, hai bảng tiến độ và đầu tệp này trong cùng commit. Sao lưu, kiểm `git bundle verify`, SHA-256 và LFS.

### Khi cần dựng hoặc thử lại

Chạy từ gốc tích hợp, đóng đúng tệp đích và bảo toàn phiên của Tuán. [Build.ps1](../tools/base16/Build.ps1) tạo lại các tệp cùng tên nên đối chiếu bản hiện tại và giữ bản sao trước. Trình dựng chạy Rojo cho Base nền và Raid, ghép BaseMap bằng Lune, tạo QA cho Base, kiểm mốc, vai và bản dịch. Cần `build/Base16B/scene.json` và thư mục `build/Base16B/CuaHam16B` với đủ 1.260 mesh. Có thể lấy lại từ gói phục hồi.

```powershell
stylua --check src tests tools
selene src tests tools
lune run tests/run
./tools/base16/Build.ps1
git diff --check
```

Tại mốc F không có `tools/validate`. Chạy thêm khi dự án có lệnh này. Lệnh Rojo độc lập trong tài liệu cũ chỉ tạo nền Base. Đọc [README](../tools/base16/README.md) trước khi dựng lại mesh, sửa HTML hay đóng gói.

Chỉ Play tự động trên bản sao QA riêng. Kiểm đúng Studio cục bộ, đúng tên tệp, vai, PlaceId và GameId bằng 0, `StudioTestNoSave=true`, `StudioUseRealData=false` và cả bốn đường vào DataStore đã chặn đọc lẫn ghi. `QA16B-Local.rbxl` do trình dựng tạo chỉ dành cho Base. Raid cần tạo bản sao được kiểm riêng. Hai tệp chính trong ZIP vẫn có mã truy cập kho. Dừng Play, xác nhận Edit, trả giả lập, đóng và dọn riêng các bản thử đã tạo. Không đụng tệp đang khóa của người khác.

## Sao lưu và phục hồi

Thư mục [BACKUP-EXTRACTION](../../BACKUP-EXTRACTION) nằm trên cùng ổ với dự án. Các bản này giúp quay lại một mốc, vẫn có rủi ro khi mất ổ. Phục hồi vào thư mục khác và kiểm tra trước khi dùng.

1. **Để mở game cục bộ**, dùng [ZIP trong build](../build/Base16B-16.04/Extraction16B-16.04-Local.zip) hoặc [bản sao 16.04-197d95cc-Base16B.zip](../../BACKUP-EXTRACTION/16.04-197d95cc-Base16B.zip). Hai tệp cùng SHA-256 `3d5377dc9e3df0eee71343b5ee88747e8eeafa059eae22f775a1f4d0015f0e6a`. Đã kiểm 1.267 tệp trong danh sách băm, gồm cả bàn HTML đang dùng. ZIP chứa hai place, thư viện, scene và hướng dẫn. Không có toàn bộ lịch sử mã nguồn trong ZIP.
2. **Để khôi phục mã**, đọc [RESTORE.md của bản nền A–B](../../BACKUP-EXTRACTION/PRE-INTEGRATION-20261230-1813/RESTORE.md) và [mốc phục hồi](TIEN-DO-TICH-HOP.md#mốc-phục-hồi). Sau `98f47587`, dùng `BAN-GIAO-CX082-d67b55a0.bundle` để có `d67b55a0`, rồi [gói tổng hợp đến F](../../BACKUP-EXTRACTION/Tich-hop-C86-F-e7719542.bundle). Gói tổng hợp cần lịch sử đến `d67b55a0`, bao gồm Precision, C86, 16.01–16.04, 17.01–17.06 và F. SHA-256 `17997a21e0c9c100c88254cd26eb1a16dfeb7bd24403b4ac87fad4e66f9e5496`. Sau F, [gói bàn giao đầu tiên](../../BACKUP-EXTRACTION/BAN-GIAO-AI-F-15e5fabb.bundle) đi từ `e7719542` tới `15e5fabb`. Gói tài liệu tổng hợp từ 26/12 nối tiếp mốc đó. Tìm bằng `Get-ChildItem -Path '../BACKUP-EXTRACTION/BAN-GIAO-CODEX-2612-*.bundle'` và so mã cuối tên với `git log --oneline -- docs/LICH-SU-CODEX.md`.
3. **Kiểm từng gói** bằng `git bundle verify`, đối chiếu SHA-256 và danh sách LFS. Gói Git tăng dần cần lịch sử nền và tệp LFS thật. Danh sách LFS của gói tổng hợp trùng mốc F. Chuỗi riêng mới nhất đi từ `239a8742` qua `197d95cc`, `9fbb3fb9`, `47e9700c`, `b590307a`, `b645682b`, `78c643c9`, `e55b0b5c` đến `e7719542`. Nếu chỉ có tài liệu trên máy khác, báo rõ phần thiếu sau khi kiểm nguồn. Không tự chép đè thư mục đang làm.

**Giữ nguyên sáu mục cục bộ ngoài Git.** Ba phiếu `docs/demos/GD4-tich-hop-15.03-HUD-Editor.md`, `docs/demos/GD4-tich-hop-15.03-Phu-Kien-C.md`, `docs/demos/GD4-tich-hop-15.03-So-Phu-Kien.md` và ba thư mục `phu-kien-c/`, `phu-kien-c86/`, `so-phu-kien/` dưới `docs/design/GD4/ui15/`. Gói Git không chứa các mục này.

## Các quyết định giao diện cần giữ

Tuán duyệt [mẫu C](demos/bang-chung/GD4-15.01/ShopB.jpg) theo CX-066. Chỉ [hai kiểu viền](demos/bang-chung/GD4-15.01/BothRims.jpg), rãnh giữa hai vai và rãnh chạy hết sang cạnh phải. Giữ góc vát liền nét, không hở bậc, xu vàng chữ B, Builder Sans cho UI game. Giữ chat mặc định của Roblox. Không tự thêm mẫu thứ ba.

| Mốc | Kết quả cần giữ khi sửa tiếp |
|---|---|
| 15.01–15.03 · CX-066 | Đã tích hợp UI, khung, HUD và tiếng Anh. Chỉ 15.01 và 15.02 tính đạt. |
| CX-067 | HUD góc trái không có nền chung. Quầy mua bán, Trade tại bàn trong quán rượu, menu Dev và danh mục hàng dùng chung phong cách. |
| CX-068 | Lọc ngay, luôn thấy lưới hàng, giữ giỏ khi đổi loại, bậc và giá. PC ba cột. Mobile hai cột, chuyển Details và Cart ở bên phải. |
| CX-069 | Mặt nút con nhỏ hơn nút cha, giữ vùng chạm lớn hơn mặt nút. Ảnh không nhảy khi có thông báo. |
| CX-070 | Chọn súng thấy Damage, RPM, Magazine từ LiveGuns trước khi mua. Giỏ và khay bán có ảnh, tên, số lượng và giá. |
| CX-071 | Căn giữa chữ và nút. Túi và kho cùng khung, tiêu đề kho và vùng xóa đứng yên khi cuộn. Sửa Trade, Dev, Settings, nhiệm vụ, nhật ký, phòng khám và nút dùng chung. |

- [CX-072](demos/GD4-tich-hop-15.03-UI.md) ẩn Dev trên máy cảm ứng, PC không cảm ứng vẫn mở F2. Ảnh kiểm [quầy](demos/bang-chung/GD4-15.03-UI/Shop71.jpg), [túi Raid](demos/bang-chung/GD4-15.03-UI/RaidBag71.jpg), [kho](demos/bang-chung/GD4-15.03-UI/Moved71.jpg), [Trade](demos/bang-chung/GD4-15.03-UI/Trade17.jpg) và [Dev](demos/bang-chung/GD4-15.03-UI/Dev71.jpg).
- [CX-073 · Inspect](demos/GD4-tich-hop-15.03-Inspect.md) giữ tay khối, 14 món cấp 7, súng có và không phụ kiện. [CX-074](demos/GD4-tich-hop-15.03-Icon.md) và [CX-075](demos/GD4-tich-hop-15.03-Final.md) ghi các lượt thử viền, giỏ hàng, tổ đội và giao dịch. Theo quyết định mới hơn nếu ảnh cũ khác bản C86.
- CX-076 khôi phục ảnh gốc. Không áp bộ icon95 đã hủy, không đưa lại đèn pin hoặc đèn đội đầu. Ảnh trước C86 gồm [PC](design/GD4/ui15/restore96/PC96.jpg), [iPhone 7](design/GD4/ui15/restore96/Phone796.jpg), [iPhone 17 Pro](design/GD4/ui15/restore96/Phone1796.jpg), [hồi máu](design/GD4/ui15/restore96/Heal796.jpg) và [Trade](design/GD4/ui15/restore96/Trade796.jpg). Cả hai điện thoại đều là giả lập.

| Phiếu | Mốc | Kết quả cần giữ |
|---|---|---|
| [CX-077](demos/GD4-tich-hop-15.03-Icon97.md) | 66d76d0b | Tuán duyệt ảnh CX-076. Khay Trade dùng 96 px trên PC, 25 px hoặc súng 60 px trên cảm ứng. |
| [CX-078](demos/GD4-tich-hop-15.03-Icon98.md) | bfbccdbb | Thử tăng nét và nén. Không đưa lại bước tăng nét đã hủy. |
| [CX-079](demos/GD4-tich-hop-15.03-Icon99.md) | 611ae664 | Tuán duyệt chỉ giữ nén bảng màu cho Trade, giữ alpha. |
| [CX-080](demos/GD4-tich-hop-15.03-Icon100.md) | f0009743 | 1.950 ảnh khớp RGBA với CX-079. Giữ cơ chế nén, bộ giải mã và ảnh gốc. |
| [CX-081](demos/GD4-tich-hop-15.03-Icon101.md) | 31045be0 | Tuán duyệt thử 24 icon. Dùng lại ảnh có sẵn, không tăng nét nhân tạo hay tăng dung lượng game. |
| [CX-082](demos/GD4-tich-hop-15.03-Icon102.md) | 98f47587 | Đã áp dụng 538 mã trên cảm ứng, vùng ảnh trên 64 đến 96 px chọn 96 px. Cả 153 trang ảnh không đổi, 2.917 khóa khớp. Ô 75 px đạt 538/538 ở cả Base và Raid. Ảnh so khớp mẫu đã duyệt. |

[Phiếu CX-082](demos/GD4-tich-hop-15.03-Xong82.md) · [PC](design/GD4/ui15/quality102/PC102.jpg) · [iPhone 7](design/GD4/ui15/quality102/Phone7M102.jpg) · [iPhone 17 Pro](design/GD4/ui15/quality102/Phone17M102.jpg) · [HUD Raid](design/GD4/ui15/quality102/Raid102.jpg) · [Ảnh Precision trước C86](design/GD4/ui15/hud-precision/Studio/index.html). Gói Xong-CX082, Xong-Precision và Icon-Sung-C20 đều có trước bản hiện hành.

**C86.** Dùng PNG 512 × 512 trong `assets/export/icons/cx074`. Tra mã ở `src/Shared/Data/ShopAttachmentCodes.luau`. Đã đối chiếu 86 PNG với bản duyệt, 344 ảnh thay đổi và 1.606 ảnh giữ nguyên. Không sửa tay IconPixels.

- Khi thay ảnh, dùng `tools/icons/pack79.py` với `build/items79.json`. Giữ cách chọn cỡ theo vùng vẽ CX-082. Thu từng cỡ trực tiếp từ ảnh gốc bằng Lanczos, giữ alpha và bỏ tăng nét lần hai. Phụ kiện dùng 208, 96, 64, 25 px. Súng dùng 256, 144, 96, 60 px.
- Khi sửa icon, xem `tools/icons/pack79.py`, `src/Client/UI/DevCollectibleIcons.luau`, `MobileIconKey.luau`, `DecodeIcon.luau`, `ExpandThumbnail.luau` và `tests/ItemIcons.spec.luau`. Không sửa tay các trang sinh trong IconPixels. Giữ đường dự phòng và ảnh Trade riêng.

## Phụ lục phục hồi các bản cũ

Chỉ dùng khi cần lần lại lịch sử. Bản nền A–B chứa báo cáo và manifest. Gói `11-b9fcc2c.bundle` cần `dfc64ac` cùng manifest `11-WIP-1fa94b9-lfs.json`. Các gói xem lại CX-076, CX-082, CX-083 nằm trong `../BACKUP-EXTRACTION/Xong/`. Phiên bản đầy đủ của ghi chép cũ có thể đọc bằng `git show e7719542:docs/BAN-GIAO-AI.md`.

<details>
<summary>Chuỗi Git giao diện tới CX-082</summary>

| Bản sao theo thứ tự | Cần mốc |
|---|---|
| `15.01-mau-e7d4095.bundle` | `75af284e` |
| `15.01-ABC-388b982.bundle` | `e7d40950` |
| `15.01-C-65f992c.bundle` | `388b982a` |
| `15.01-rim-7e7b329.bundle` | `65f992c3` |
| `15.01-94aef0eb.bundle` | `7e7b3292` |
| `15.02-08aae0d6.bundle` | `94aef0eb` |
| `15.03-f13fde79.bundle` | `08aae0d6` |
| `15.03-UI-ec932f26.bundle` | `f13fde79` |
| `15.03-filter-cdaf4388.bundle` | `ec932f26` |
| `15.03-mobile-da07fd24.bundle` | `cdaf4388` |
| `15.03-font-ee598126.bundle` | `da07fd24` |
| `15.03-mobile-ui-8c7f69b2.bundle` | `ee598126` |
| `BAN-GIAO-AI-15.03-8b5d15f7.bundle` | `8c7f69b2` |
| `15.03-CX072-1a698795.bundle` | `8b5d15f7` |
| `BAN-GIAO-CX072-fbc9afe8.bundle` | `1a698795` |
| `15.03-CX073-design-585959f9.bundle` | `fbc9afe8` |
| `15.03-CX073-5ec1ca47.bundle` | `585959f9` |
| `15.03-CX073-R15-ca431437.bundle` | `5ec1ca47` |
| `15.03-CX073-Fit-592ea50e.bundle` | `ca431437` |
| `15.03-CX073-Arms-a7a5bbb2.bundle` | `592ea50e` |
| `15.03-CX073-Guns-44b21f15.bundle` | `a7a5bbb2` |
| `15.03-CX073-Mods-8264079b.bundle` | `44b21f15` |
| `15.03-CX073-Watch-f09adeea.bundle` | `8264079b` |
| `15.03-CX074-Icons-64b533f6.bundle` | `f09adeea` |
| `15.03-CX074-Full-886e22cb.bundle` | `64b533f6` |
| `15.03-CX074-Sharp-b5c2266d.bundle` | `886e22cb` |
| `15.03-CX074-RaidShop-e5df52ad.bundle` | `b5c2266d` |
| `15.03-CX074-GunTone-4cc9867c.bundle` | `e5df52ad` |
| `15.03-CX074-Profile-31fb1dc7.bundle` | `4cc9867c` |
| `15.03-CX075-UI-73903e22.bundle` | `31fb1dc7` |
| `15.03-CX076-Restore-8e800bfe.bundle` | `73903e22` |
| `BAN-GIAO-CX076-ff63611d.bundle` | `8e800bfe` |
| `15.03-CX077-66d76d0b.bundle` | `ff63611d` |
| `15.03-CX078-bfbccdbb.bundle` | `66d76d0b` |
| `15.03-CX079-611ae664.bundle` | `bfbccdbb` |
| `15.03-CX080-f0009743.bundle` | `611ae664` |
| `15.03-CX081-31045be0.bundle` | `f0009743` |
| `15.03-CX082-98f47587.bundle` | `31045be0` |

</details>
