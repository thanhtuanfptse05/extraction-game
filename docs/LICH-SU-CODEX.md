# Lịch sử Codex của Extraction Game từ 26/12/2026

**Chốt nguồn đến 13:11 ngày 01/01/2027, giờ Việt Nam, tại `15e5fabb`.** [Bàn giao hiện hành](BAN-GIAO-AI.md) · [Kế hoạch](ke-hoach-trien-khai.md) · [Task](TASKS.md) · [Tiến độ](TIEN-DO.md) · [Sổ 97 mục](tasks/GD4-tich-hop.md).

Dùng tài liệu này để tìm một thay đổi, biết nó bắt nguồn từ đâu và có bản nào thay thế. Khi quyết định làm tiếp, đọc **kết quả cuối trong phiếu tích hợp** và [quyết định của Tuán](design/quyet-dinh-moi.md). Nhiều bản dựng mang tên giống nhau ở các thư mục khác nhau.

- [Các dòng công việc](#cac-viec) giải thích tiến trình, kể cả việc chỉ lưu trên máy.
- [Hồ sơ ngoài Git](#cuc-bo) dẫn đến bản vẽ, phiếu, mẫu và tài liệu điều phối.
- [Nhánh và PR](#nhanh) cho biết mã tra cứu, cả các nhánh chỉ có tài liệu.
- [Nhật ký theo ngày](#nhat-ky) liệt kê từng mã thay đổi, gồm cả những lần sửa, dừng, thử lại và bàn giao.

<a id="cac-viec"></a>

## Từ bàn giao cũ tới bản ghép

### 26/12 · Đổi người phụ trách và chuẩn bị GĐ4

- **Mốc nhận.** GĐ0–3, các danh mục, Hồ Marlow, bộ model, chỉ số súng, kinh tế và menu thử đã có lịch sử trước khi chuyển người phụ trách. Các PR 174–181, sổ mã 20 súng `0e7093f4` trong nhánh súng cũ và việc chuyển vai trò `bde347e2` → PR 182 `3d4cbff4` là nguồn đối chiếu. Không gộp công việc trên các nhánh Claude ngày 26 vào số thay đổi Codex.
- **Súng, kho và hòm.** [02.01](demos/GD4-tich-hop-02.01.md) nối tiếp đợt thử 20 súng và sửa nút cảm ứng `79d4d504`. Thiết kế rương `580259ba` và bảng hòm `3aef5ad3` đi vào [03.01](demos/GD4-tich-hop-03.01.md) và [03.02](demos/GD4-tich-hop-03.02.md). Phân biệt thiết kế, mô phỏng và dữ liệu đang chạy.
- **Bốn đề mục GĐ6 làm sớm.** Cài đặt, đánh dấu trên bản đồ, HUD cảm ứng và phản hồi chiến đấu có phiếu ở PR 186–189. Tra kết quả thực thi ở nhóm 12, 15 và 17.01.
- **Đợt đồ đầu.** Chuẩn bị GĐ4.0, danh mục loot, ảnh súng, phụ kiện, đạn, 21 icon vật liệu và tiền, ba tab F4 trên ExtractionDemo. Những thay đổi Menu DEV V2 và F2 đến sau.

### 27/12 · Từ danh mục tới giao dịch và phòng 3D

| Phần việc | Mốc và kết quả | Nơi kiểm sau khi ghép |
|---|---|---|
| Đợt 1 | `e3e3c7c9`, sáu hộp đạn, nhãn và vạch cấp. Ghi cả quy tắc đồ Dev, lăn và giữ ngắm | [02.02](demos/GD4-tich-hop-02.02.md), [02.06](demos/GD4-tich-hop-02.06.md), [03.04](demos/GD4-tich-hop-03.04.md) |
| Giá và NPC | `83fb7130` là bản trung gian còn mở riêng. `7d92c52f` có sáu quầy, giỏ mua, NPC thu mua riêng và ngăn chờ có thể lấy lại | [03.03](demos/GD4-tich-hop-03.03.md), [04.01](demos/GD4-tich-hop-04.01.md) đến [04.03](demos/GD4-tich-hop-04.03.md) |
| Xây dựng, chế, nâng | `d0cb29b0` là điểm tách nhiều nhánh. `d4d43b9e` bổ sung công thức bậc 1–6. Phòng 3D hỗ trợ đặt, xoay, chuyển công trình | [05.01](demos/GD4-tich-hop-05.01.md) đến [05.08](demos/GD4-tich-hop-05.08.md) |
| Menu DEV V2 | Hai pha cục bộ trên nền `d0cb29b0`. Bốn tab, HUD nhỏ, cấp đồ, đổi cấu hình và mô phỏng | [14.01](demos/GD4-tich-hop-14.01.md) đến [14.04](demos/GD4-tich-hop-14.04.md) |
| DM4 | `06d00707` ghi luồng từ bãi xe ExtractionDemo sang Map Test 1, Hồ Marlow `map08_new` | [10.02](demos/GD4-tich-hop-10.02.md), [DEV-04](tasks/GD4-to-doi-Dev.md) |

### 28/12 · Mười hai nhánh cơ chế và các nhánh mỹ thuật

Bản [tổng hợp ngày 28](../../TONG-HOP-BAN-GIAO.md) ghi số bài qua và tệp gốc từng nhánh. Các kết quả đó thuộc từng bản riêng. Dưới đây là cách lần tới bằng chứng của bản ghép.

| Mốc nguồn | Phần việc | Kết quả nối sang bản tích hợp |
|---|---|---|
| `ce071444` | Đợt 2, 126 món, bộ 359 icon, đồ ném, bỏ đêm và đèn | [03.05–08](demos/GD4-tich-hop-03.05.md), [17.03](demos/GD4-tich-hop-17.03.md). Kiểm quyền ảnh ở DEV-02 |
| `b72c146b` | Nhật ký J, nhận, theo dõi, trả nhiệm vụ và thưởng | [06.01–03](demos/GD4-tich-hop-06.01.md). Quà và Viện Trợ Chỉ Huy theo CX-049 |
| `44f7e3f4` | Nguồn XP, sách và khung kỹ năng K | [06.04](demos/GD4-tich-hop-06.04.md), [06.05](demos/GD4-tich-hop-06.05.md). CX-050 giữ ba nhánh |
| `d296dfa4` | NPC y tế, chữa từng mục, chữa hết và giường ba cấp | [08.01](demos/GD4-tich-hop-08.01.md), [08.02](demos/GD4-tich-hop-08.02.md). Tra giá sau ghép ở CX-051 |
| `38a063e3` | Hai khay trao đổi, giới hạn chênh lệch, khóa, phí và hoàn tác | [09.01–03](demos/GD4-tich-hop-09.01.md), [F](demos/GD4-tich-hop-F.md) và [DEV-03](tasks/GD4-giao-dich-Dev.md) |
| `280d8ed7` | Ba kiểu lính, ba kiểu quái, vỏ thân, nấp, bọc sườn và phản ứng môi trường | [11.01–04](demos/GD4-tich-hop-11.01.md). [11.05](demos/GD4-tich-hop-11.05.md) áp dụng CX-056 cho NPC |
| `34fe1cef` | Hướng trúng đạn, số sát thương, ping Z, hỗ trợ ngắm, la bàn, cài đặt O và bốn kênh âm | [12.01–07](demos/GD4-tich-hop-12.01.md), [17.04](demos/GD4-tich-hop-17.04.md) |
| `3bd59276` | Hàng chờ PvP, tổ đội, điểm rút, thời gian, chiến đấu, xác và hoàn đồ | [13.01–08](demos/GD4-tich-hop-13.01.md), [17.02](demos/GD4-tich-hop-17.02.md), [F](demos/GD4-tich-hop-F.md) |
| `9c2cb033` | Độ bền thuốc, hồi dần, ống TS1–9, thể lực và mệt | [08.03–06](demos/GD4-tich-hop-08.03.md) và [17.03](demos/GD4-tich-hop-17.03.md) |
| `5750015c` | Phòng năm bậc, sửa tại bàn, bản vẽ, khung bàn nâng cấp, hòm nhận đồ | [05.04–08](demos/GD4-tich-hop-05.04.md), [17.05](demos/GD4-tich-hop-17.05.md) |
| `899ebd01` | Tai nghe theo mũ, tổ đội ba người và cứu khi hai người gục | [10.01–06](demos/GD4-tich-hop-10.01.md), [12.08](demos/GD4-tich-hop-12.08.md), [17.01](demos/GD4-tich-hop-17.01.md) |
| `85d0f9a8` | Thăm dò, đặt đồ, đồ nhiệm vụ, dấu và tiến độ riêng | [07.01–03](demos/GD4-tich-hop-07.01.md), [17.04](demos/GD4-tich-hop-17.04.md) |

### 28–30/12 · Giao diện, hòm xác và Cửa Hầm

- **Giao diện.** Bản vẽ quầy vật liệu, túi đồ, rồi bộ màn hình dùng chung ở thư mục UI. Khi có khác biệt, đọc CX-061–083 và các phiếu 15.01–15.03. Hòm xác có bản Part và GLB Bản 4. [DEV-05](tasks/GD5-hom-xac-GLB-Dev.md) giữ phần kiểm GLB trong place.
- **Quy hoạch và model.** Từ các mẫu sảnh đến bố cục 20 người, khu dân cư, sân sinh hoạt, vành hậu cần, vườn, trạm nước, quán rượu và cụm nhiệm vụ. Xem lịch sử khu chỉ huy ở `0a0d363b`, các bản trong sảnh và Command11. Giữ bản cũ để tra lịch sử, tránh lấy đè lên cụm chỉ huy đã ghép. Command11 có bản 15 thu xuống 85%, đã đo lại năm lối. Khi sửa dùng đúng nguồn [16B](../tools/base16/README.md).
- **29/12.** Phiếu vành V3 lưu trên máy ngày 29 ghi chín mô-đun, hai cảnh và lượt nhập lại 11 GLB. [16.03](demos/GD4-tich-hop-16.03.md) ghi kết quả ghép sau đó. Ngày sửa tệp chỉ giúp định vị tư liệu.
- **Bàn quy hoạch.** Bản ngoại tuyến 03–04, chợ, điện, trường bắn, đường và màu. 04U thay 04T, chỉ trở về bãi xe, 32 quầy và 9 luống. Trạm kiểm soát cổng Nam đã hủy. 04V và 04W lưu dấu màu, MeshId và mốc Team Create v142. [Bàn Tuán dùng](../../extraction-game-quy-hoach/build/Quy-hoach-Cua-Ham.html) đã cập nhật phương án B và vành V3.

### 30/12–01/01 · Tích hợp, kiểm và bàn giao

1. **30/12.** Kiểm kê 35 thư mục ở bản sao trước ghép, kiểm phục hồi, lập nhánh và sổ. Từ 01.01 đến 05.06 đã xử lý điểm xuất hiện, giao dịch, súng, phụ kiện, lăn, giá đạn, danh mục, quầy, bàn, phòng, bản vẽ và sửa đồ.
2. **31/12.** Từ 05.07 qua 06, 08, 09, 10 rồi 07, 11–14. Chuyển từ đồ demo sang GĐ4, kiểm hồ sơ, tổ đội, PvE, PvP và Menu DEV. Các mốc `1e01f175`, `10d78141`, `75af284e` lần lượt ghi 64, 74 và 84 mục. Đến 15.01–02 đạt 86. Trong 15.03 đã chỉnh giao diện, Inspect, lắp phụ kiện, khay giao dịch, chọn cỡ và nén icon đến CX-082 `98f47587`. Các bản tăng nét đã bỏ được ghi riêng trong [bàn giao](BAN-GIAO-AI.md).
3. **01/01.** HUD Precision từ nhánh `968e072a` vào `7ce474f1`, 20 súng C và 86 phụ kiện C đủ tại `dace5745`. Tiếp đó đã kiểm icon PC, duyệt và áp dụng B, ghép năm cụm và vành, sửa màu, va chạm và camera. Hai bản dựng ở `197d95cc`. Kiểm chéo sáu mục 17, thêm hồi quy hồ sơ cũ, chạy F tại `e7719542`, bàn giao tại `15e5fabb`. [Kết quả chi tiết](BAN-GIAO-AI.md#ket-qua-f) và [việc còn mở](TIEN-DO-TICH-HOP.md#việc-tồn-đọng).

<a id="cuc-bo"></a>

## Hồ sơ ngoài Git

Bảng dưới dẫn đến các tệp Markdown có thay đổi cục bộ thuộc kỳ này, so với mốc Git của từng thư mục khi bắt đầu đối chiếu. Đọc kèm nguồn model, mã, ảnh và kết quả thử trong chính thư mục đó. Tệp `chay-thu-2026-12-22.md` ở thư mục phòng thuộc kỳ trước. Tệp cập nhật trên máy có thể thay đổi sau ngày chốt.

| Thư mục | Phiếu, thiết kế và nhật ký cục bộ |
|---|---|
| `extraction-game` | [TIEN-DO](../../extraction-game/docs/TIEN-DO.md) · [phiếu menu-dev-v2](../../extraction-game/docs/demos/GD4-menu-dev-v2.md) · [quyet-dinh-moi](../../extraction-game/docs/design/quyet-dinh-moi.md) |
| `extraction-game-command11` | [TIEN-DO](../../extraction-game-command11/docs/TIEN-DO.md) · [phiếu nhiem-vu-chi-huy](../../extraction-game-command11/docs/demos/GD4-nhiem-vu-chi-huy.md) · [quyet-dinh-moi](../../extraction-game-command11/docs/design/quyet-dinh-moi.md) · [brief nhiem-vu-chi-huy](../../extraction-game-command11/docs/tasks/GD4-nhiem-vu-chi-huy.md) |
| `extraction-game-gd5-hom-xac` | [TIEN-DO](../../extraction-game-gd5-hom-xac/docs/TIEN-DO.md) · [phiếu hom-xac](../../extraction-game-gd5-hom-xac/docs/demos/GD5-hom-xac.md) · [quyet-dinh-moi](../../extraction-game-gd5-hom-xac/docs/design/quyet-dinh-moi.md) |
| `extraction-game-quy-hoach` | [TIEN-DO](../../extraction-game-quy-hoach/docs/TIEN-DO.md) · [phiếu quy-hoach](../../extraction-game-quy-hoach/docs/demos/GD4-quy-hoach.md) · [quyet-dinh-moi](../../extraction-game-quy-hoach/docs/design/quyet-dinh-moi.md) |
| `extraction-game-sanh-can-cu` | [TIEN-DO](../../extraction-game-sanh-can-cu/docs/TIEN-DO.md) · [phiếu khu-dan-cu](../../extraction-game-sanh-can-cu/docs/demos/GD4-khu-dan-cu.md) · [phiếu nhiem-vu-chi-huy](../../extraction-game-sanh-can-cu/docs/demos/GD4-nhiem-vu-chi-huy.md) · [phiếu quan-ruou](../../extraction-game-sanh-can-cu/docs/demos/GD4-quan-ruou.md) · [phiếu san-sinh-hoat](../../extraction-game-sanh-can-cu/docs/demos/GD4-san-sinh-hoat.md) · [phiếu sanh-can-cu](../../extraction-game-sanh-can-cu/docs/demos/GD4-sanh-can-cu.md) · [phiếu vanh-dai-hau-can](../../extraction-game-sanh-can-cu/docs/demos/GD4-vanh-dai-hau-can.md) · [prompts](../../extraction-game-sanh-can-cu/docs/design/GD4/sanh-can-cu/prompts.md) · [vanh-dai-hau-can](../../extraction-game-sanh-can-cu/docs/design/GD4/sanh-can-cu/vanh-dai-hau-can.md) · [quyet-dinh-moi](../../extraction-game-sanh-can-cu/docs/design/quyet-dinh-moi.md) · [brief khu-dan-cu](../../extraction-game-sanh-can-cu/docs/tasks/GD4-khu-dan-cu.md) · [brief nhiem-vu-chi-huy](../../extraction-game-sanh-can-cu/docs/tasks/GD4-nhiem-vu-chi-huy.md) · [brief quan-ruou](../../extraction-game-sanh-can-cu/docs/tasks/GD4-quan-ruou.md) · [brief san-sinh-hoat](../../extraction-game-sanh-can-cu/docs/tasks/GD4-san-sinh-hoat.md) |
| `extraction-game-tich-hop` | [phiếu tich-hop-15.03-HUD-Editor](demos/GD4-tich-hop-15.03-HUD-Editor.md) · [phiếu tich-hop-15.03-Phu-Kien-C](demos/GD4-tich-hop-15.03-Phu-Kien-C.md) · [phiếu tich-hop-15.03-So-Phu-Kien](demos/GD4-tich-hop-15.03-So-Phu-Kien.md) |
| `extraction-game-ui-quay` | [TIEN-DO](../../extraction-game-ui-quay/docs/TIEN-DO.md) · [UI-STYLE-RULE](../../extraction-game-ui-quay/docs/UI-STYLE-RULE.md) · [phiếu ui-all](../../extraction-game-ui-quay/docs/demos/GD4-ui-all.md) · [phiếu ui-bag](../../extraction-game-ui-quay/docs/demos/GD4-ui-bag.md) · [phiếu ui-quay](../../extraction-game-ui-quay/docs/demos/GD4-ui-quay.md) · [quyet-dinh-moi](../../extraction-game-ui-quay/docs/design/quyet-dinh-moi.md) |
| `extraction-game-vien-can-cu` | [TIEN-DO](../../extraction-game-vien-can-cu/docs/TIEN-DO.md) · [phiếu vien-can-cu](../../extraction-game-vien-can-cu/docs/demos/GD4-vien-can-cu.md) · [quyet-dinh-moi](../../extraction-game-vien-can-cu/docs/design/quyet-dinh-moi.md) |

[Điều phối các thư mục](../../DANG-LAM.md) và [bảng kiểm gốc](../../KIEM-TRA-TICH-HOP.md) cùng [bản HTML](../../KIEM-TRA-TICH-HOP.html) giúp tra nguồn. Các hướng dẫn ghép và số liệu cũ ở đó được lưu để đối chiếu với [sổ tích hợp](tasks/GD4-tich-hop.md). [Báo cáo sao lưu](../../BACKUP-EXTRACTION/PRE-INTEGRATION-20261230-1813/BAO-CAO.md) ghi trạng thái của 35 thư mục lúc sao lưu. Khi tổng hợp có 37 thư mục Git. Bản sao ngày 30 không bao gồm mọi chỉnh sửa sau đó.

<a id="nhanh"></a>

## Nhánh và PR

Có 39 tên nhánh cục bộ hoặc trên origin trỏ tới 28 mốc khác nhau. Bảng gộp tên nhánh trùng mốc, kèm đầu PR 183–192 theo `git ls-remote origin`. Các nhánh ở mốc gốc vẫn có thể có việc lưu ngoài Git. Số PR dùng để tra lại bản gốc, không phải chỉ dẫn ghép các PR này.

| Mốc | Nhánh | PR |
|---|---|---|
| `79d4d504` | `codex/gd4-sung-studio` · `origin/codex/gd4-sung-studio` | #183 |
| `580259ba` | `codex/tiep-quan-gd4-ruong-kho` · `origin/codex/tiep-quan-gd4-ruong-kho` | #184 |
| `3aef5ad3` | `codex/tiep-quan-gd4-ty-le-hom` · `origin/codex/tiep-quan-gd4-ty-le-hom` | #185 |
| `c05f7207` | `origin/codex/tiep-quan-gd6-cai-dat` | #186 |
| `6599aa2e` | `origin/codex/tiep-quan-gd6-ban-do` | #187 |
| `a5e32c67` | `origin/codex/tiep-quan-gd6-cam-ung-hud` | #188 |
| `2fe535dc` | `origin/codex/tiep-quan-gd6-phan-hoi-chien-dau` | #189 |
| `e3e3c7c9` | `codex/tiep-quan-gd4-item-dot-1` · `origin/codex/tiep-quan-gd4-item-dot-1` | #190 |
| `d4d43b9e` | `codex/tiep-quan-gd4-ban-che` · `origin/codex/tiep-quan-gd4-ban-che` | #191 |
| `7d92c52f` | `codex/tiep-quan-gd4-npc-ban` · `origin/codex/tiep-quan-gd4-npc-ban` | #192 |
| `85d0f9a8` | `codex/tiep-quan-co-che-nhiem-vu-map` | — |
| `5750015c` | `codex/tiep-quan-co-che-phong-rieng` | — |
| `899ebd01` | `codex/tiep-quan-co-che-tai-nghe-3nguoi` | — |
| `9c2cb033` | `codex/tiep-quan-co-che-tieu-hao` | — |
| `3d4cbff4` | `codex/tiep-quan-gd4-command11` · `codex/tiep-quan-gd4-quy-hoach` · `codex/tiep-quan-gd4-sanh-can-cu` · `codex/tiep-quan-gd4-vien-can-cu` · `codex/tiep-quan-gd5-hom-xac` | — |
| `968e072a` | `codex/tiep-quan-gd4-hud-mobile` | — |
| `ce071444` | `codex/tiep-quan-gd4-item-dot-2` | — |
| `d296dfa4` | `codex/tiep-quan-gd4-khu-y-te` | — |
| `44f7e3f4` | `codex/tiep-quan-gd4-ky-nang` | — |
| `d0cb29b0` | `codex/tiep-quan-gd4-menu-dev-v2` · `codex/tiep-quan-gd4-ui-quay` | — |
| `b72c146b` | `codex/tiep-quan-gd4-nhiem-vu` | — |
| `38a063e3` | `codex/tiep-quan-gd4-quan-ruou` | — |
| `15e5fabb` | `codex/tiep-quan-gd4-tich-hop` | — |
| `280d8ed7` | `codex/tiep-quan-gd5-ke-dich` | — |
| `06d00707` | `codex/tiep-quan-gd5-map-test-1` | — |
| `34fe1cef` | `codex/tiep-quan-gd6-co-che` | — |
| `3bd59276` | `codex/tiep-quan-gd7-pvp` | — |
| `0a0d363b` | `codex/tiep-quan-khu-chi-huy` | — |

<a id="nhat-ky"></a>

## Nhật ký theo ngày

Từ 39 tên nhánh `codex/tiep-quan-*` và `codex/gd4-sung-studio` kể cả trên origin, lấy hợp lịch sử của 28 mốc trong bảng trên, bỏ lịch sử đã có ở `3d4cbff4`, mỗi mã Git tính một lần. Có **232 commit**, trong đó 155 thuộc lịch sử `15e5fabb` và 77 nằm ngoài lịch sử trực tiếp của bản ghép. Một chỉnh sửa làm lại trên nhánh khác có thể có hai mã. Một phần việc có thể đã được chuyển thủ công vào nhánh tích hợp. Số commit không dùng để tính phần trăm nghiệm thu hoặc xác định ai trực tiếp thực hiện.

Ngày giờ theo lúc ghi commit, UTC+7. Cột nguồn chỉ một mốc trong bảng trên chứa commit, ưu tiên nhánh tích hợp, rồi chính nhánh kết thúc ở mã đó. Dấu + cho biết còn nhánh khác cùng chứa. Giữ tiêu đề gốc để tìm lại kể cả lúc đang làm dở. Dùng `git show --stat <mã>` hoặc `git branch -a --contains <mã>` để xem chi tiết.

### 26/12/2026 · 18 commit

| Giờ | Commit | Nguồn | Tiêu đề gốc |
|---|---|---|---|
| 22:28 | `79d4d504` | `79d4d504` | Thử 20 khẩu trong Studio và sửa nút mở menu cảm ứng |
| 22:49 | `580259ba` | `580259ba` + | Ghi thiết kế rương kho GĐ4 đã duyệt |
| 23:01 | `3aef5ad3` | `3aef5ad3` + | Thiết kế bảng hòm GĐ4 và kiểm các mốc kinh tế |
| 23:02 | `fda356f5` | `2fe535dc` | docs(gd6): Phản hồi chiến đấu |
| 23:02 | `a47f6f0a` | `a5e32c67` | docs(gd6): Cảm ứng và HUD |
| 23:02 | `2fd7c19f` | `c05f7207` | docs(gd6): Màn cài đặt |
| 23:02 | `936e244d` | `6599aa2e` | docs(gd6): Bản đồ và đánh dấu tổ đội |
| 23:04 | `2fe535dc` | `2fe535dc` | docs(gd6): ghi trạng thái kết nối Studio |
| 23:04 | `a5e32c67` | `a5e32c67` | docs(gd6): ghi trạng thái kết nối Studio |
| 23:04 | `c05f7207` | `c05f7207` | docs(gd6): ghi trạng thái kết nối Studio |
| 23:04 | `6599aa2e` | `6599aa2e` | docs(gd6): ghi trạng thái kết nối Studio |
| 23:05 | `47f3b7c5` | `e3e3c7c9` + | Chuẩn bị phiếu GĐ4.0 cho đợt item đầu trên Dev |
| 23:06 | `b545433e` | `e3e3c7c9` + | Bổ sung menu Dev vào GĐ4.0 đợt đầu |
| 23:20 | `2612d3c6` | `e3e3c7c9` + | Đưa danh mục loot GĐ4.0 và menu thử vào nhánh Dev |
| 23:21 | `0b11e59d` | `e3e3c7c9` + | Ghi kết quả GĐ4.0 và tách thay đổi menu khỏi PR súng |
| 23:44 | `98f1dd0d` | `e3e3c7c9` + | Hiện hình súng, phụ kiện và hộp đạn theo cấp |
| 23:49 | `882726de` | `e3e3c7c9` + | Hoàn thiện ba tab F4 trên ExtractionDemo |
| 23:55 | `81f4d788` | `e3e3c7c9` + | Bổ sung 21 icon vật liệu và tiền cho menu Đồ vật |

### 27/12/2026 · 42 commit

| Giờ | Commit | Nguồn | Tiêu đề gốc |
|---|---|---|---|
| 00:10 | `1e2ed6a3` | `e3e3c7c9` + | Cấp súng và phụ kiện rời, lắp từng khẩu trong balo |
| 11:23 | `a9125734` | `e3e3c7c9` + | Sửa Inspect, nạp đạn và lăn né trên Dev |
| 11:27 | `8171d2f2` | `e3e3c7c9` + | Hiện atlas item GĐ4 trong balo và rương Studio |
| 11:37 | `7a530475` | `e3e3c7c9` + | Vẽ sáu hộp đạn và chuyển màu cấp xuống vạch đáy |
| 12:23 | `e3e3c7c9` | `e3e3c7c9` + | Vẽ lại nhãn hộp đạn theo ảnh mẫu |
| 12:39 | `afdbcdd5` | `d0cb29b0` + | Chốt thiết kế bàn chế và nâng cấp bàn GĐ4 |
| 12:56 | `2bac6478` | `d0cb29b0` + | docs(gd4): chot vat lieu va nhiem vu nang ban |
| 12:59 | `bf240ae7` | `7d92c52f` + | docs(gd4): uu tien NPC ban va tach nguoi thu mua |
| 13:00 | `e59b0190` | `7d92c52f` + | docs(gd4): giu quay linh tinh va mot NPC thu mua |
| 13:14 | `c4a13ae0` | `7d92c52f` + | docs(gd4): chot thiet ke quay ban va NPC thu mua |
| 13:17 | `2c1db98b` | `7d92c52f` + | docs(gd4): thêm bản vẽ giỏ mua và ngăn chờ bán cho PR 192 |
| 13:25 | `f1dea28b` | `7d92c52f` + | GĐ4.1: implement base merchants, atomic checkout and recoverable sale tray |
| 13:30 | `83fb7130` | `7d92c52f` + | Align item counts, currency and equipment prices with the merchant design |
| 13:33 | `c6e0f924` | `7d92c52f` + | GĐ4.1: keep removal buttons visible and record Studio trade checks |
| 16:25 | `7d92c52f` | `7d92c52f` + | GĐ4.1: bổ sung danh mục hàng demo cho sáu quầy |
| 16:33 | `44a91fe8` | `d0cb29b0` + | GĐ4.4: thêm bản vẽ chế đồ và nâng bàn |
| 16:38 | `fe41a10d` | `d4d43b9e` | Merge remote-tracking branch 'origin/codex/tiep-quan-gd4-npc-ban' into codex/tiep-quan-gd4-ban-che |
| 16:42 | `7e4e6b45` | `d4d43b9e` | GĐ4.4: chế đồ và nâng bàn từ phòng riêng |
| 16:45 | `38860277` | `d4d43b9e` | GĐ4.4: hoàn thiện hiển thị Dev và ghi kết quả Play |
| 16:54 | `6b4021df` | `d4d43b9e` | GĐ4.4: phác chế độ xây dựng trực tiếp trong phòng |
| 16:58 | `84b4da94` | `d4d43b9e` | GĐ4.4: đặt và chỉnh công trình trên lưới phòng 3D |
| 17:00 | `cce51c1b` | `d4d43b9e` | GĐ4.4: hiển thị icon, cấp bàn và vật liệu khi xây trong phòng |
| 17:02 | `431dd6f3` | `d4d43b9e` | GĐ4.4: ghi kết quả Play của chế độ Xây dựng 3D |
| 17:14 | `6eb5beec` | `d0cb29b0` + | docs(gd4): uu tien NPC ban va tach nguoi thu mua |
| 17:14 | `d311b2e5` | `d0cb29b0` + | docs(gd4): giu quay linh tinh va mot NPC thu mua |
| 17:14 | `5ec98dfd` | `d0cb29b0` + | docs(gd4): chot thiet ke quay ban va NPC thu mua |
| 17:14 | `929a3974` | `d0cb29b0` + | docs(gd4): thêm bản vẽ giỏ mua và ngăn chờ bán cho PR 192 |
| 17:14 | `e46a0aab` | `d0cb29b0` + | GĐ4.1: implement base merchants, atomic checkout and recoverable sale tray |
| 17:14 | `8617eb7e` | `d0cb29b0` + | Align item counts, currency and equipment prices with the merchant design |
| 17:14 | `8c662065` | `d0cb29b0` + | GĐ4.1: keep removal buttons visible and record Studio trade checks |
| 17:14 | `47bd0178` | `d0cb29b0` + | GĐ4.1: bổ sung danh mục hàng demo cho sáu quầy |
| 17:14 | `f37df0a3` | `d0cb29b0` + | GĐ4.4: chế đồ và nâng bàn từ phòng riêng |
| 17:14 | `ed41df0a` | `d0cb29b0` + | GĐ4.4: hoàn thiện hiển thị Dev và ghi kết quả Play |
| 17:14 | `a98fe06d` | `d0cb29b0` + | GĐ4.4: phác chế độ xây dựng trực tiếp trong phòng |
| 17:14 | `437a7794` | `d0cb29b0` + | GĐ4.4: đặt và chỉnh công trình trên lưới phòng 3D |
| 17:14 | `55a6cb61` | `d0cb29b0` + | GĐ4.4: hiển thị icon, cấp bàn và vật liệu khi xây trong phòng |
| 17:14 | `d0cb29b0` | `d0cb29b0` + | GĐ4.4: ghi kết quả Play của chế độ Xây dựng 3D |
| 17:36 | `67f1dc5f` | `06d00707` | DM4: chuyển raid Dev sang Map Test 1 |
| 17:44 | `4b0d8f40` | `06d00707` | DM4: ghi đối chứng Play trực tiếp trên map mới |
| 18:24 | `78a141f2` | `06d00707` | DM4: bật thử vòng raid giữa hai place trong Studio |
| 18:25 | `06d00707` | `06d00707` | Ghi cách chơi thử chuyển place trong Studio |
| 22:16 | `d4d43b9e` | `d4d43b9e` | GĐ4.4: hoàn thiện dữ liệu công thức bậc 1–6 và soát giá Dev |

### 28/12/2026 · 14 commit

| Giờ | Commit | Nguồn | Tiêu đề gốc |
|---|---|---|---|
| 16:24 | `b72c146b` | `b72c146b` | GĐ4.2: dựng khung nhiệm vụ, chuỗi khởi đầu, nhiệm vụ mẫu và UI/HUD theo CX-020 |
| 18:24 | `d296dfa4` | `d296dfa4` | GĐ4.5: dựng Khu y tế (NPC chữa trị -30%, giường 3 cấp) và ghi thiết kế CX-021..023 |
| 18:47 | `38a063e3` | `38a063e3` | GĐ4.6: dựng giao dịch Quán rượu (lệch &lt;=30%, phí 5%, đếm ngược 5s) theo CX-022 |
| 19:18 | `44f7e3f4` | `44f7e3f4` | feat(gd4.3): progression XP, XP books, and radial skill tree framework |
| 19:39 | `90a4bb58` | `ce071444` | feat(gd4.0): batch 2 items (126), 8 throwables + combat, and D-117/118 daylight cleanup |
| 19:54 | `ce071444` | `ce071444` | assets(gd4.0): upload 359 item icons to Roblox Open Cloud and wire UploadedIcons |
| 20:03 | `0a0d363b` | `0a0d363b` | assets(base): build 3D Command & Quest HQ compound (faceted-clay-daylight) |
| 20:33 | `280d8ed7` | `280d8ed7` | feat(gd5.1): enemy mechanics framework, 6 archetypes, permanent shell, cover/flank, and faction AI (CX-024) |
| 20:54 | `34fe1cef` | `34fe1cef` | feat(gd6): khung cơ chế HUD chiến đấu, la bàn sóng âm ĐT, Ping, Aim Assist 2 lớp & Cài đặt (CX-025) |
| 21:13 | `3bd59276` | `3bd59276` | feat(gd7): khung cơ chế PvP hàng chờ, trận nhiều tổ đội, xác người chơi & hoàn đồ chống gian lận (CX-026) |
| 21:35 | `9c2cb033` | `9c2cb033` | feat(consumables): cơ chế đồ cứu thương độ bền, hồi máu dần HoT & 9 ống tăng sức D-112 (CX-027) |
| 21:54 | `5750015c` | `5750015c` | feat(room): nâng cấp phòng 5 bậc, khung Bàn Nâng Cấp, sửa tại bàn, Bản vẽ & báo Hòm nhận đồ (CX-028) |
| 22:08 | `899ebd01` | `899ebd01` | feat(headset-squad3): cơ chế tai nghe gắn sẵn trong mũ & luật tổ đội 3 người (CX-029) |
| 22:17 | `85d0f9a8` | `85d0f9a8` | feat(quest-zones): vùng nhiệm vụ gắn map thật, cấm đồ nhiệm vụ vào ô an toàn & nhận lại đồ NPC giao (CX-030) |

### 29/12/2026 · 0 commit

Xem [phiếu vành V3](../../extraction-game-vien-can-cu/docs/demos/GD4-vien-can-cu.md) và hồ sơ cục bộ của Cửa Hầm.

### 30/12/2026 · 34 commit

| Giờ | Commit | Nguồn | Tiêu đề gốc |
|---|---|---|---|
| 19:57 | `b86a518a` | `15e5fabb` + | 01.01: sửa điểm xuất hiện sau khi tải nhân vật, chốt hồ sơ giả và tách ca lưu bền Dev |
| 20:00 | `abddeaf9` | `15e5fabb` + | 01.02: nghiệm thu giao dịch và đối chiếu bằng chứng Studio |
| 20:08 | `1e75d58f` | `15e5fabb` + | 01.03: nghiệm thu gói khởi đầu và lưu kết quả Studio |
| 20:14 | `a81dd6ea` | `15e5fabb` + | 01.04: nghiệm thu kho và phòng trên Studio |
| 20:23 | `e1a3e466` | `15e5fabb` + | 01.05: hiện tên khi ảnh vật phẩm không tải được và nghiệm thu túi đồ |
| 20:28 | `7f385ca7` | `15e5fabb` + | 01.06: nghiệm thu lục hòm và xác địch |
| 20:33 | `6455f93c` | `15e5fabb` + | 01.07: tích hợp NPC thu mua và kiểm tra hủy, bán, hoàn đồ |
| 20:37 | `3ca996e9` | `15e5fabb` + | 02.01: đồng bộ nút menu và kiểm 20 khẩu tại khu tập bắn |
| 20:41 | `dcc037ae` | `15e5fabb` + | 02.02: tích hợp phụ kiện rời và sửa thao tác lắp đầu tiên |
| 20:43 | `b679a07f` | `15e5fabb` + | 02.03: kiểm tra menu chỉnh súng và chọn lại bản M4A1 |
| 21:24 | `559c8720` | `15e5fabb` + | 02.04: sửa vệt đạn kép và kiểm lại Inspect, bắn, nạp |
| 21:25 | `b15abc13` | `15e5fabb` + | 02.05: đối chiếu sát thương và độ bền giáp trong Studio |
| 21:35 | `8cfadba4` | `15e5fabb` + | 02.06: đồng bộ ký hiệu cảm ứng với trạng thái tải ảnh |
| 21:36 | `b76be2a4` | `15e5fabb` + | 02.07: đối chiếu thương tích và biểu tượng HUD trong Studio |
| 21:40 | `44d16d7e` | `15e5fabb` + | 02.08: đối chiếu model hai place và ghi cảnh báo TexturePack |
| 21:40 | `06f2455f` | `15e5fabb` + | 03.01: khôi phục CX-002 và đối chiếu sức chứa kho |
| 21:42 | `c5e6afe1` | `15e5fabb` + | 03.02: đồng bộ bảng hòm CX-003 và kiểm 14 triệu mẫu |
| 21:50 | `55862ac6` | `15e5fabb` + | 03.03: tính giá gói và đạn lẻ theo CX-046 |
| 21:55 | `16130cdb` | `15e5fabb` + | 03.04: ghép 228 vật phẩm Dev và sáu kiểu hộp đạn |
| 22:00 | `68faaa0e` | `15e5fabb` + | 03.05: ghép danh mục đợt hai và kiểm đủ 42 mã đạn |
| 22:54 | `5d06a049` | `15e5fabb` + | 03.06: dùng đúng 359 ảnh theo mã món trong kho túi và quầy |
| 23:00 | `287c8814` | `15e5fabb` + | 03.07: nối tám món ném vào ô nhanh và xử lý vùng hiệu ứng |
| 23:02 | `7e727734` | `15e5fabb` + | 03.08: giữ trời sáng và ngừng thao tác đèn cũ |
| 23:10 | `28c4dc10` | `15e5fabb` + | 04.01: mở sáu quầy và khôi phục tên, ảnh hàng mẫu |
| 23:11 | `2c0e4f11` | `15e5fabb` + | 04.02: kiểm giỏ mua và hoàn tác khi thiếu tiền hoặc chỗ |
| 23:12 | `22950b1a` | `15e5fabb` + | 04.03: kiểm trả đồ và chống thanh toán lặp ở NPC thu mua |
| 23:16 | `0be645f4` | `15e5fabb` + | 05.01 WIP: lưu điểm dừng trước kiểm thử Studio, chưa nghiệm thu |
| 23:23 | `58c82d26` | `15e5fabb` + | 05.01: chỉ ghi cấp bàn sau khi đặt thành công |
| 23:25 | `7ef09f59` | `15e5fabb` + | 05.02: WIP lưu sáu giao dịch, chờ xử lý icon Bàn Chế Tạo |
| 23:47 | `5338c92c` | `15e5fabb` + | 05.02: hiển thị ảnh gốc bàn chế trong Studio và kiểm sáu bàn |
| 23:48 | `da681693` | `15e5fabb` + | 05.03: kiểm nâng bàn và giữ khóa cấp 3 Bàn Chế Tạo |
| 23:53 | `49b97d0f` | `15e5fabb` + | 05.04: nâng phòng năm bậc và kiểm số dư |
| 23:57 | `9eb8ac74` | `15e5fabb` + | 05.05: học vĩnh viễn 20 bản vẽ súng từ balo hoặc kho |
| 23:59 | `abf6cc3d` | `15e5fabb` + | 05.06: kiểm phí sửa và hao mòn tại bàn trang bị |

### 31/12/2026 · 102 commit

| Giờ | Commit | Nguồn | Tiêu đề gốc |
|---|---|---|---|
| 00:00 | `fcc758b1` | `15e5fabb` + | 05.07: giữ khung Bàn Nâng Cấp và tách khỏi chức năng chế |
| 00:02 | `3c7e1602` | `15e5fabb` + | 05.08: đồng bộ số món và thông báo hòm nhận đồ |
| 00:09 | `d77684ea` | `15e5fabb` + | 06.01: WIP nhật ký J, chờ chốt trường hợp đã nhận gói khởi đầu |
| 01:30 | `78e66efb` | `15e5fabb` + | 06.01 Quà nhiệm vụ một lần, Viện Trợ Chỉ Huy và bảo toàn mác đạn CX-049 |
| 01:30 | `187120f7` | `15e5fabb` + | 06.02 Kiểm quan hệ thương nhân và chu kỳ nhiệm vụ |
| 01:30 | `a088a56e` | `15e5fabb` + | 06.03 Kiểm thưởng một lần khi túi đầy |
| 01:34 | `4197eacb` | `15e5fabb` + | 06.04 Ghép XP nhiệm vụ, sách, chiến đấu và khung K từ 44f7e3f |
| 01:35 | `8fba8a5d` | `15e5fabb` + | 06.05 Xác minh khung ba nhánh và phí hoàn điểm CX-050 |
| 01:39 | `25be06e2` | `15e5fabb` + | 08.01 Tích hợp khu y tế, phí NPC theo CX-051 và giường |
| 01:39 | `9532ddfa` | `15e5fabb` + | 08.02 Đo tốc độ giường và kiểm trừ vật liệu |
| 01:42 | `da54f37c` | `15e5fabb` + | 08.03 WIP tạm dừng D-112 và CX-052, còn 2 test Data |
| 02:00 | `be4f3664` | `15e5fabb` + | 08.03–08.06 CX-053: thay đồ demo bằng GĐ4, chuyển hồ sơ và sửa hồi máu |
| 02:03 | `8b9f316e` | `15e5fabb` + | 09.01 Bày sạp GĐ4, khôi phục khay, chờ thử hai người |
| 02:25 | `cfc12255` | `15e5fabb` + | 09.01 Tuán duyệt CX-054, tách DEV-03 và mở phiếu 09.02–03 |
| 02:28 | `7b2eef97` | `15e5fabb` + | 09.02 Kiểm ngưỡng 30% và cảnh báo hai phía |
| 02:30 | `f0e022a9` | `15e5fabb` + | 09.03 Chốt giao dịch cùng hai ví và kiểm hủy |
| 02:34 | `1c4650a3` | `15e5fabb` + | 10.01 CX-029 mở tổ đội ba người, chờ kiểm ba máy khách |
| 02:37 | `bd4888d5` | `15e5fabb` + | 10.02 Nối bãi xe và vé Map Test 1, chờ thử chuyển place Dev |
| 09:25 | `ce4bf6e5` | `15e5fabb` + | 10.01–02 Tuán duyệt CX-055, tách DEV-04 và mở 10.03 |
| 09:27 | `407f106e` | `15e5fabb` + | 10.03 Sửa bản đồ lớn giữ điểm rút cũ. Sáu điểm vào đều hiện đúng hai lối rú |
| 09:30 | `1c074c88` | `15e5fabb` + | 10.04 Hai người cùng cứu, chỉ lượt đầu được nhận. Đổi người phải chờ lại đủ |
| 09:30 | `bd85c149` | `15e5fabb` + | 10.05 Hai người gục được cứu lần lượt. Nếu người cuối gục, chết, thoát hoặc |
| 09:30 | `9a2c150f` | `15e5fabb` + | 10.06 Camera bám hai mục tiêu thử và trở về nhân vật. Tự đổi khi người đang |
| 09:31 | `f042e6dc` | `15e5fabb` + | 10.07 Rút sau 10 giây, tổng kết 11.300 và 150 XP. Nạp lại đúng UID đồ nhặt |
| 09:32 | `965b84be` | `15e5fabb` + | 10.08 Sửa tổng kết chết. Giữ đúng dao và ô an toàn. Thoát mô phỏng mất 7 ô |
| 09:32 | `3d19e914` | `15e5fabb` + | 07.01 Đối chiếu CX-030 và lập phiếu nhóm nhiệm vụ bản đồ |
| 09:34 | `e7e354b5` | `15e5fabb` + | 07.01 Thăm dò đủ 3 giây mới tính. Rời sớm phải làm lại. Dấu riêng biến mất |
| 09:37 | `2754fa48` | `15e5fabb` + | 07.02 Giữ tương tác 4 giây đặt đúng một thiết bị. Nhả sớm hoặc rời vùng giữ |
| 09:38 | `ad4bcb5d` | `15e5fabb` + | 07.03 Chặn 5 cách cất vào ô an toàn. Bảng nhiệm vụ cấp lại miễn phí đúng mộ |
| 09:39 | `dfc64ac4` | `15e5fabb` + | 11.01 Lưu CX-024 và phiếu kiểm AI |
| 09:44 | `71c3a8a3` | `15e5fabb` + | 11.01 MP5 và M4A1 thay súng mẫu. Trinh sát bọc sườn, hai lính còn lại tiến |
| 09:44 | `cfea2184` | `15e5fabb` + | 11.02 Chó quay lưng vẫn nhận mục tiêu khi thủ lĩnh gọi. Lợn húc từ 15 stud. |
| 09:44 | `8862b2b1` | `15e5fabb` + | 11.03 Ba đòn thân mất 5,5 máu mỗi đòn với T2 và 3,5 với T3. Đánh đầu mất 15 |
| 09:44 | `962cfda0` | `15e5fabb` + | 11.04 Khói chặn tầm nhìn. Lính và quái giao chiến. Sửa thiếu dấu và thanh m |
| 09:47 | `1fa94b98` | `15e5fabb` + | 11.05 WIP Ghép hòm xác PvE, tái hiện thiếu ghi công khi hết giờ cứu |
| 11:14 | `b9fcc2c8` | `15e5fabb` + | 11.05 CX-056 NPC chết tạo hòm ngay, giữ gục cho người chơi có đồng đội đứng |
| 11:14 | `40f7f2f1` | `15e5fabb` + | 11.05 Ghi mốc phục hồi nhóm 11 |
| 11:21 | `1e01f175` | `15e5fabb` + | Bàn giao tích hợp 64/97, kế hoạch A–F và prompt tiếp tục 12.01 |
| 11:33 | `96f0e0a1` | `15e5fabb` + | 12.01 Ghép hướng trúng đạn, mặc định tiếng Anh và tách DEV-05 |
| 11:36 | `7a6f0b90` | `15e5fabb` + | 12.02 Số sát thương theo kết quả máy chủ, kiểm Studio và dừng theo CX-058 |
| 11:36 | `a52d6982` | `15e5fabb` + | 12.02 Ghi mốc phục hồi đã xác minh |
| 11:48 | `f81b7551` | `15e5fabb` + | 12.03–08 Ghép chung cơ chế HUD, cài đặt, âm thanh và tai nghe theo CX-059 |
| 11:48 | `55096ce6` | `15e5fabb` + | 12.03 Z đơn, đúp, địch, thay và hết dấu đạt |
| 11:48 | `b3785d38` | `15e5fabb` + | 12.04 La bàn 5 góc, PC ẩn |
| 11:49 | `8c1935e7` | `15e5fabb` + | 12.05 Vuốt 2° còn 1,3° khi gần thân |
| 11:49 | `4cc29d48` | `15e5fabb` + | 12.06 O, EN/VI, lưu và nạp lại hồ sơ giả |
| 11:49 | `1e3ae626` | `15e5fabb` + | 12.07 4 SoundGroup nhận 15/25/35/45% |
| 11:49 | `f9ae75ed` | `15e5fabb` + | 12.08 Mũ 1–7 mòn vẫn đạt 168–240 stud |
| 11:55 | `998db712` | `15e5fabb` + | 13.01–02 Ghép PvP từ 3bd5927, kiểm hàng chờ căn cứ. 13.03–08 còn chờ kiểm |
| 11:56 | `39d250b6` | `15e5fabb` + | 13.01 Solo PC và mobile mô phỏng vào hàng, Lune chặn đội trộn |
| 11:56 | `482336ab` | `15e5fabb` + | 13.02 Rời xe giữ hàng, hủy và xếp lại, mũ 7 bị loại lúc xét lại |
| 11:56 | `10d78141` | `15e5fabb` + | CX-060 Dừng sau 13.02, bàn giao 74/97 |
| 12:07 | `888a41ae` | `15e5fabb` + | 13.03 Tách lối rút qua PlayerGui, chờ vé trước khi vào trận và bỏ vòng rút chung PvP |
| 12:07 | `2b732059` | `15e5fabb` + | 13.04 Hết giờ xử chết và ẩn đồng hồ khi tổng kết |
| 12:07 | `0dd43c01` | `15e5fabb` + | 13.05 Chặn sát thương khi gục và bắn đồng đội |
| 12:07 | `1094852f` | `15e5fabb` + | 13.06 Ẩn tên và máu, chấm đỏ mất sau tường, chạy kích hoạt bước chân |
| 12:07 | `53959b7b` | `15e5fabb` + | 13.07 Chặn đồng đội lục xác, khác đội mở được hòm một món, tổng kết tách số hạ PvP |
| 12:08 | `2ed7c2aa` | `15e5fabb` + | 13.08 Hòm nhận tăng đúng một món, bỏ qua bản ghi 8 ngày và thư gửi lại |
| 12:14 | `6d0db2dd` | `15e5fabb` + | 14.01 F2 mở bốn tab cả hai place, F4 không mở, giữ H chỉnh thanh ghim |
| 12:14 | `de972029` | `15e5fabb` + | 14.02 Cấp đồ, xóa túi giả, thử hai bộ, thả hòm và rút đúng lối riêng cả khi dùng Menu DEV |
| 12:14 | `f051fc6a` | `15e5fabb` + | 14.03 Từ chối phiên bản cũ, hiện cảnh báo, đối chiếu hai dòng Luau và tắt Override |
| 12:15 | `48471338` | `15e5fabb` + | 14.04 100 hòm cấp 1 cho 95 loại, 281 đơn vị, 0 hòm rỗng. Sát thương M4A1 đổi từ 20 lên 27 |
| 12:15 | `75af284e` | `15e5fabb` + | Bàn giao 84/97, chờ Tuán chốt UI trước 15.01 theo CX-059 |
| 12:25 | `e7d40950` | `15e5fabb` + | 15.01 CX-061 Bản duyệt Quầy vật liệu tiếng Anh và đối chiếu UI cũ |
| 12:36 | `388b982a` | `15e5fabb` + | 15.01 CX-062 Ba phương án quầy theo V4 và Inventory, chờ chọn |
| 12:53 | `65f992c3` | `15e5fabb` + | 15.01 CX-063 Thử Quầy Vật Liệu ba cột, chờ duyệt Studio |
| 13:00 | `7e7b3292` | `15e5fabb` + | 15.01 CX-064/065 Chuẩn hóa hai kiểu viền và đồng xu B |
| 13:10 | `94aef0eb` | `15e5fabb` + | 15.01 CX-066 - Shop, Bag, Craft, Map, HUD, Kit |
| 13:17 | `08aae0d6` | `15e5fabb` + | 15.02 CX-066 - Kit, Squad, Settings, Quest, Clinic, Skills, Trade, HUD |
| 13:33 | `f13fde79` | `15e5fabb` + | 15.03 CX-066 - English stock labels, responsive inventory and Raid HUD |
| 14:02 | `ec932f26` | `15e5fabb` + | 15.03 CX-067 - Merchant filters, clear status HUD and shared trade and Dev UI |
| 14:14 | `cdaf4388` | `15e5fabb` + | 15.03 CX-068 - Keep stock visible during filtering and resize merchant controls for touch |
| 14:20 | `da07fd24` | `15e5fabb` + | 15.03 CX-069 - Separate mobile shop touch targets from button faces and stabilize previews |
| 14:28 | `ee598126` | `15e5fabb` + | 15.03 CX-070 - Unify Builder Sans, preview live gun stats and show mobile cart thumbnails |
| 14:45 | `8c7f69b2` | `15e5fabb` + | 15.03 CX-071 - Center button captions and fit inventory, storage, trade, Dev and quest panels on mobile |
| 14:48 | `8b5d15f7` | `15e5fabb` + | Bàn giao sau CX-071, 15.03 chờ máy thật và hướng dẫn tiếp quản từ một tệp |
| 15:00 | `1a698795` | `15e5fabb` + | 15.03 CX-072 - Hide Dev on touch devices, protect quest borders and preserve HUD icon proportions |
| 15:00 | `fbc9afe8` | `15e5fabb` + | Bàn giao CX-072 và các ca còn mở 15.03 |
| 15:15 | `585959f9` | `15e5fabb` + | 15.03 CX-073 - Bản vẽ thẻ món và Inspect trên PC, mobile chờ duyệt |
| 16:37 | `5ec1ca47` | `15e5fabb` + | 15.03 CX-073 - Thẻ tương tác PC và mobile, nút mắt cho súng và Inspect 14 món cấp 7 |
| 16:58 | `ca431437` | `15e5fabb` + | 15.03 CX-073 - Dùng tay avatar R15 và đồng bộ hiệu ứng Inspect cho người đứng gần |
| 17:16 | `592ea50e` | `15e5fabb` + | 15.03 CX-073 - Căn khớp tay Inspect theo R6 và hình thể R15 |
| 17:23 | `a7a5bbb2` | `15e5fabb` + | 15.03 CX-073 - Đồng nhất tay trong camera Inspect giữa các avatar |
| 17:38 | `44b21f15` | `15e5fabb` + | 15.03 CX-073 - Căn camera và mảnh rời Inspect 20 khẩu, đồng bộ màu tay |
| 17:47 | `8264079b` | `15e5fabb` + | 15.03 CX-073 - Kiểm Inspect phụ kiện, sửa băng AUG và điểm cầm |
| 18:01 | `f09adeea` | `15e5fabb` + | 15.03 CX-073 - Đồng bộ Inspect súng cho người đứng cạnh |
| 18:41 | `64b533f6` | `15e5fabb` + | 15.03 CX-074 - Thử 7 icon và loại đèn đã hủy theo D-118 |
| 19:11 | `886e22cb` | `15e5fabb` + | 15.03 CX-074 - Bộ icon súng, phụ kiện và hiển thị 538 mã vật phẩm |
| 19:28 | `b5c2266d` | `15e5fabb` + | 15.03 CX-074 - Giảm viền, tăng nét và kiểm icon theo cỡ ô PC và Mobile |
| 19:54 | `e5df52ad` | `15e5fabb` + | 15.03 CX-074 - Kiểm icon trong Raid và tách giỏ hàng Mobile |
| 20:00 | `4cc9867c` | `15e5fabb` + | 15.03 CX-074 - Giảm tương phản cục bộ khi ghép và thu nhỏ icon súng |
| 21:28 | `31fb1dc7` | `15e5fabb` + | 15.03 CX-074 - Dùng bộ 20 icon súng ngang đã duyệt ở mọi cỡ ô |
| 21:48 | `73903e22` | `15e5fabb` + | 15.03 CX-075 - Kiểm hai client và sửa giao dịch, lời mời, bản đồ và theo dõi |
| 22:15 | `8e800bfe` | `15e5fabb` + | 15.03 CX-076 - Khôi phục icon gốc, giữ bộ súng và phụ kiện |
| 22:22 | `ff63611d` | `15e5fabb` + | Bàn giao CX-076 và tạm đóng gói 15.03 vào Xong |
| 22:36 | `66d76d0b` | `15e5fabb` + | 15.03 CX-077 - Lọc trước icon theo cỡ khay giao dịch PC và cảm ứng |
| 22:41 | `bfbccdbb` | `15e5fabb` + | 15.03 CX-078 - Tăng nét và nén bảng màu riêng cho khay giao dịch |
| 22:43 | `611ae664` | `15e5fabb` + | 15.03 CX-079 - Bỏ tăng nét CX-078, giữ nén bảng màu Trade |
| 22:57 | `f0009743` | `15e5fabb` + | 15.03 CX-080 - Nén toàn bộ icon đóng gói, giữ nguyên RGBA |
| 23:04 | `31045be0` | `15e5fabb` + | 15.03 CX-081 - So 24 icon Mobile dùng lại ảnh 96 px |
| 23:12 | `98f47587` | `15e5fabb` + | 15.03 CX-082 - Chọn icon Mobile theo vùng hiển thị, gọn chỉ mục |
| 23:17 | `d67b55a0` | `15e5fabb` + | Bàn giao CX-082 và tạm đóng gói 15.03 vào Xong |

### 01/01/2027 · 22 commit

| Giờ | Commit | Nguồn | Tiêu đề gốc |
|---|---|---|---|
| 00:28 | `c0d99bd7` | `968e072a` | 15.03: HUD điện thoại Bắn thấp, chỉnh 18 nút và hai vòng chọn |
| 00:38 | `bf258e71` | `15e5fabb` | 15.03 · Thay 20 icon súng mẫu C, giữ các cỡ hiển thị Mobile và Trade |
| 00:40 | `aa689554` | `968e072a` | GD4 15.03: Record mobile HUD approval and preview English controls with original vector artwork |
| 00:58 | `968e072a` | `968e072a` | GD4 15.03: Integrate Precision mobile HUD and verify Raid and Base in Studio |
| 01:01 | `7ce474f1` | `15e5fabb` | 15.03 CX-083 · Tích hợp HUD Precision đã duyệt trên bộ 20 icon súng C |
| 01:01 | `bc5a9d86` | `15e5fabb` | Bàn giao bản tích hợp CX-083 Precision 7ce474f1 |
| 01:13 | `dace5745` | `15e5fabb` | 15.03 · Thay 86 icon phụ kiện mẫu C, giữ lọc theo cỡ hiển thị trên nền Precision |
| 01:15 | `546c3a99` | `15e5fabb` | Bàn giao 15.03 tại dace5745 với Precision, 20 súng và 86 phụ kiện C |
| 01:23 | `f50059e0` | `15e5fabb` | Kiểm mẫu C86 trong Studio và quy hoạch ngoại tuyến 16.01 |
| 08:52 | `9ad6415a` | `15e5fabb` | 16.01 · So sánh ba mặt bằng Cửa Hầm, tách lối cổng Nam và sửa model ngoại tuyến |
| 09:29 | `d9c93620` | `15e5fabb` | 16.01 · Ghép phương án B vào Base C86, cập nhật bàn quy hoạch và kiểm trong Studio |
| 09:31 | `f37d85be` | `15e5fabb` | 16.02 · Đối chiếu năm cụm công trình, kiểm lối tới quầy và sân sau trong Studio |
| 09:56 | `239a8742` | `15e5fabb` | 16.03 · Kiểm vành V3, chặn xuyên thang, khép khe cổng và đồng bộ bàn quy hoạch |
| 12:30 | `197d95cc` | `15e5fabb` | 16.04 · Màu và mesh Cửa Hầm |
| 12:32 | `9fbb3fb9` | `15e5fabb` | 17.01 · Tai nghe và HUD |
| 12:34 | `47e9700c` | `15e5fabb` | 17.02 · PvP và tiến trình |
| 12:36 | `b590307a` | `15e5fabb` | 17.03 · Danh mục và tiêu hao |
| 12:38 | `b645682b` | `15e5fabb` | 17.04 · Bản đồ chung |
| 12:39 | `78c643c9` | `15e5fabb` | 17.05 · Hồ sơ cũ |
| 12:42 | `e55b0b5c` | `15e5fabb` | 17.06 · Vòng chơi đầy đủ |
| 12:48 | `e7719542` | `15e5fabb` | F · Kiểm hai client, ngắt giao dịch, khôi phục và bàn giao 96 mục |
| 13:11 | `15e5fabb` | `15e5fabb` | Bàn giao sau F · Một đầu mối cho phiên mới, đối chiếu 96/97 và mốc phục hồi |
