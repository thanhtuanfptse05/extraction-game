# Danh sách task

Tuán giữ file này. Mã: S = khung, A = bản chơi thử map xám (chặng A), G = lộ trình cũ, GĐ = giai đoạn của
[Kế hoạch triển khai cả game](ke-hoach-trien-khai.md), X = Codex, T = Tuán.
Hôm nay đang ở đâu và làm gì tiếp: [TIEN-DO.md](TIEN-DO.md).
Trạng thái: Chờ phiếu → Phiếu chờ duyệt → Đang làm → Chờ demo → Xong.

## Đã xong

| Mã | Việc | Ai | Trạng thái | Phiếu / brief |
|---|---|---|---|---|
| S0 | Dựng khung dự án (gộp đa ngôn ngữ) | Claude | Xong | docs/demos/S0-khung-du-an.md |
| A1 | Thử tầm nhìn giới hạn | Claude | Xong (PR 3) | docs/demos/A1-tam-nhin.md |
| A2 | Camera, di chuyển, thể lực, trọng lượng | Claude | Xong (PR 4) | docs/demos/A2-camera-di-chuyen.md |
| A3 | Map thử, ngày và đêm | Claude | Xong (PR 5) | docs/demos/A3-map-ngay-dem.md |
| A4 | Chiến đấu | Claude | Xong (PR 6) | docs/demos/A4-chien-dau.md |
| A5 | Kẻ địch | Claude | Xong (PR 7) | docs/demos/A5-ke-dich.md |
| A6 | Nhặt đồ và balo | Claude | Xong (PR 8) | docs/demos/A6-loot-balo.md |
| A7 | Rút, chết, mini map, tổng kết | Claude | Xong (PR 9) | docs/demos/A7-rut-chet-tong-ket.md |
| A8 | Đói và khát | Claude | Xong (PR 10) | docs/demos/A8-doi-khat.md |
| A9 | Sửa theo bảng đối chiếu thông số | Claude | Xong (PR 14, 15, 16) | docs/demos/A9-sua-theo-doi-chieu.md |
| G2.1 | Nền lưu dữ liệu (ProfileStore, khóa phiên, kho Dev riêng) | Claude | Xong (PR 12); lưu thật đã thử trong GĐ0 | docs/demos/G2.1-nen-luu-du-lieu.md |
| X1 | Dựng hình khối súng trường mẫu | Codex | Dừng (PR 18 đóng, không merge; súng dựng lại hết ở GĐ4) | docs/tasks/X1-wpn-rifle-sample.md |

## GĐ0. Dọn nền (Tuán bảo bắt đầu 19/12, xong 19/12)

Phiếu giai đoạn: docs/demos/GD0-don-nen.md. Ba luồng Claude làm song song.

| Mã | Việc | Luồng | Trạng thái | Phiếu |
|---|---|---|---|---|
| GĐ0.1 | Đóng việc cũ: merge PR 14-16, cập nhật file này, thử lưu thật trên game Dev | Triển khai GĐ0 dọn nền | Xong (PR 28) | docs/demos/GD0-don-nen.md |
| GĐ0.2 | Hợp đồng vật phẩm bản 3 | Triển khai GĐ0 dọn nền | Xong (PR 29) | docs/demos/GD0.2-hop-dong-vat-pham.md |
| GĐ0.3 | Lớp giao dịch đồ và tiền ở server | Triển khai GĐ0 dọn nền | Xong (PR 31) | docs/demos/GD0.3-lop-giao-dich.md |
| GĐ0.4 | Hồ sơ người chơi bản 2 | Triển khai GĐ0 dọn nền | Xong (PR 32) | docs/demos/GD0.4-ho-so-ban-2.md |
| GĐ0.5 | Tách hai place: căn cứ và trận | Tách hai place GĐ0 | Xong (PR 30, 39) | docs/demos/GD0.5-tach-hai-place.md |
| GĐ0.6 | Bộ khung UI mẫu C thành Theme và mảnh dùng chung | Dựng bộ khung UI mẫu C | Xong (PR 33) | docs/demos/GD0.6-bo-khung-ui.md |
| T-GĐ0 | Tạo game Dev riêng tư có hai place, bật API Services | Tuán | Xong (game Extraction Dev) | docs/places.md |

## GĐ1. Vật phẩm và chiến đấu đầy đủ (bắt đầu 19/12, vào main 22/12)

Phiếu giai đoạn: docs/demos/GD1-vat-pham-chien-dau.md. Năm luồng Claude làm song song; chia việc: `/mnt/project-files/trien-khai/GD1/GD1-chia-viec.md`.

| Mã | Việc | Luồng | Trạng thái | Phiếu |
|---|---|---|---|---|
| GĐ1.0 | Hợp đồng GĐ1: kiểu dữ liệu, Remote, hợp đồng model, danh mục ~50 món | Triển khai GĐ1 | Xong, vào main 22/12 (PR 82) | docs/demos/GD1.0-hop-dong.md |
| GĐ1.1 | Túi đồ đầy đủ, ô an toàn, tách chồng, chuyển nhanh, chọn vật lục, rương đồ rơi | Triển khai GĐ1 | Xong, vào main 22/12 (PR 82) | docs/demos/GD1.1-tui-do.md |
| GĐ1.2 | Giáp và đạn 7 cấp, vùng trúng, mòn, sửa, đổi cấp đạn | GĐ1 giáp, đạn và súng | Xong, vào main 22/12 (PR 82) | docs/demos/GD1.2-giap-dan.md |
| GĐ1.3 | Sáu nhóm súng | GĐ1 giáp, đạn và súng | Xong, vào main 22/12 (PR 82) | docs/demos/GD1.3-sau-nhom-sung.md |
| GĐ1.4 | Trạng thái xấu và đồ y tế | GĐ1 trạng thái xấu và phần còn lại | Xong, vào main 22/12 (PR 82) | docs/demos/GD1.4-trang-thai-xau.md |
| GĐ1.5 | Lăn né, vật nấp, đèn, đồ hiện trên người | GĐ1 trạng thái xấu và phần còn lại | Xong, vào main 22/12 (PR 82) | docs/demos/GD1.5-phan-con-lai.md |
| GĐ1.6 | Bốn bản vẽ UI theo bộ khung mẫu C | GĐ1 vẽ UI | Xong, vào main 22/12 (PR 82) | docs/demos/GD1.6-ban-ve-ui.md |
| GĐ1.7 | Đưa ~50 model có sẵn vào game | GĐ1 đưa model vào game | Xong, vào main 22/12 (PR 82) | docs/demos/GD1.7-dua-model-vao-game.md |
| T-GĐ1 | Tạo khóa Open Cloud để tải model lên (luồng model gửi từng bước) | Tuán | Chờ | |

## GĐ2. Căn cứ, phòng riêng, kho (Tuán duyệt 22/12)

Phiếu giai đoạn: docs/demos/GD2-can-cu-phong-kho.md. Ba luồng Claude; chia việc: `/mnt/project-files/trien-khai/GD2/GD2-chia-viec.md`.

| Mã | Việc | Luồng | Trạng thái | Phiếu |
|---|---|---|---|---|
| GĐ2.0 | Hợp đồng GĐ2: phòng, rương kho, hòm nhận đồ, giá treo, Remote mới, hồ sơ giữ máu, đói, khát | Điều phối và triển khai GĐ2 | Xong | PR 90 (GD2.0-hop-dong.md), bổ sung PR 108 |
| GĐ2.1 | Căn cứ khối xám, túi đồ và di chuyển ở căn cứ, thùng rác | GĐ2 căn cứ và vòng trận | Xong | PR 93, 94, 100, 104, 105 (GD2.1-can-cu-khoi-xam.md) |
| GĐ2.2 | Phòng riêng: lưới ô, rương kho, giường, giá treo, hòm nhận đồ, thang máy, mời vào phòng | GĐ2 phòng riêng và rương kho | Xong | PR 92, 95, 106 (GD2.2-phong-rieng.md) |
| GĐ2.3 | Vòng căn cứ và trận cho một người, giữ máu, đói, khát | GĐ2 căn cứ và vòng trận | Xong (Studio, kho thật); vòng qua dịch chuyển Tuán tự thử | PR 94, 98 (GD2.3-vong-can-cu-tran.md) |
| GĐ2.4 | Gói khởi đầu và mác khóa, thu lại bộ cũ | GĐ2 phòng riêng và rương kho | Xong | PR 96 (GD2.4-goi-khoi-dau.md) |
| GĐ2.5 | Rời trận, rớt mạng, server sập tính là chết; 10 trận khớp nhật ký | GĐ2 căn cứ và vòng trận | Xong (test 10 trận, thoát giữa trận trong Studio); 10 trận trên game Dev Tuán tự thử | PR 98, 102 (GD2.5-roi-tran-la-chet.md) |
| GĐ2.6 | Bản vẽ UI GĐ2 theo bộ khung mẫu C | Điều phối và triển khai GĐ2 | Xong | PR 91 (GD2.6-ban-ve-ui.md) |
| GĐ2.7 | Khu tập bắn: chỉ bắn trong khu, không tốn đạn | GĐ2 căn cứ và vòng trận | Xong | PR 97, 114 (GD2.7-khu-tap-ban.md) |
| GĐ2.8 | HUD chừa hai bên màn, phím qua bảng hành động, khung chat giữa mép trên (D-097, bản vẽ 9a đến 9d) | GĐ2 căn cứ và vòng trận | Xong | PR 103, 109, 111 (GD2.8-hud-hai-ben.md) |
| GĐ2.9 | Điều khiển cảm ứng trên điện thoại (D-097, bản vẽ 9b, 9d) | GĐ2 phòng riêng và rương kho | Xong | PR 110 (GD2.9-dieu-khien-cam-ung.md) |
| GĐ2.10 | Nút hủy khi đang dùng đồ, bản đồ toàn màn (D-098, bản vẽ 9e đến 9g) | GĐ2 căn cứ và vòng trận | Xong | PR 112, 116, 118, 120 đến 124 (GD2.10-huy-va-ban-do.md) |

## GĐ3. Tổ chức trận PvE (Tuán duyệt và chốt bản yêu cầu 23/12)

Phiếu giai đoạn: docs/demos/GD3-to-chuc-tran-pve.md. Ba luồng Claude mới; chia việc: `/mnt/project-files/trien-khai/GD3/GD3-chia-viec.md`.

| Mã | Việc | Luồng | Trạng thái | Phiếu |
|---|---|---|---|---|
| GĐ3.0 | Hợp đồng GĐ3: tổ đội, lời mời, lựa chọn trận, luật vào, thông tin trận gửi sang server trận, gục và cứu | Điều phối GĐ3 | Xong | PR 147 (GD3.0-hop-dong.md) |
| GĐ3.1 | Bản vẽ UI tổ đội, bảng điều khiển, gục và cứu, xem đồng đội | Vẽ UI tổ đội và vào trận; Điều phối GĐ3 | Xong | PR 141, 148 (GD3.1-ban-ve-ui.md) |
| GĐ3.2 | Tổ đội 2 người, mời, rời, trao quyền trưởng, mời khác căn cứ | GĐ3 tổ đội và bảng điều khiển | Xong (Studio hai người); mời khác căn cứ chờ Tuán thử trên game Dev | PR 146, 151, 153, 155, 156 (GD3.2-to-doi.md) |
| GĐ3.3 | Bảng điều khiển ở bãi xe, sẵn sàng, cả tổ đội vào một trận | GĐ3 tổ đội và bảng điều khiển | Xong (Studio); vào chung một server trận chờ Tuán thử trên game Dev | PR 151, 153, 155 (GD3.3-bang-dieu-khien.md) |
| GĐ3.4 | Điều kiện vào trận | GĐ3 tổ đội và bảng điều khiển | Xong | PR 146, 151 (GD3.4-dieu-kien-vao-tran.md) |
| GĐ3.5 | Gục và cứu | GĐ3 gục, cứu và đồng đội | Xong (Studio hai người); giữ cứu bằng chạm thật chờ Tuán thử | PR 145, 149, 154 (GD3.5-guc-cuu-dong-doi.md) |
| GĐ3.6 | Thông tin đồng đội, xem đồng đội | GĐ3 gục, cứu và đồng đội | Xong | PR 149, 152, 154 (GD3.5-guc-cuu-dong-doi.md) |
| GĐ3.7 | Bản đồ nhìn từ trên xuống, tên map Marlow Lake (D-103, D-107) | Điều phối GĐ3 | Xong (Studio) | PR 163 (GD3.7-ban-do-tong-the.md) |
| GĐ3.8 | Lính mặc giáp ngẫu nhiên, đồ trong xác có tỷ lệ (D-104, D-105) | Điều phối GĐ3 | Xong (Studio) | PR 164 (GD3.8-linh-va-do-trong-xac.md) |
| GĐ3.9 | Hòm chỉ ra đồ giá trị, vật liệu, tiền (D-105) | Điều phối GĐ3 | Xong (Studio) | PR 165 (GD3.9-do-trong-hom.md) |
| GĐ3.10 | Ngồi, súng hiện khi ngắm (D-106) | Điều phối GĐ3 | Xong (Studio); chụm hai ngón phóng bản đồ và nút ngồi chờ thử trên điện thoại thật | PR 166 (GD3.10-ngoi-va-sung-khi-ngam.md) |
| GĐ3.11 | Server tự tính thể lực cho lăn né | Điều phối GĐ3 | Xong (Studio) | PR 167 (GD3.11-the-luc-lan-ne-o-server.md) |
| GĐ3.12 | Sửa lỗi nhỏ sau lượt chạy thử | Điều phối GĐ3 | Xong (Studio) | PR 168 (GD3.12-sua-loi-nho-sau-chay-thu.md) |
| GĐ3.13 | Sửa các lỗi nhỏ còn mở từ lượt rà soát code | Điều phối GĐ3 | Xong (Studio) | PR 169 (GD3.13-loi-nho-con-mo.md) |

Game Dev riêng tư chạy main 0da55b7 (GĐ3.0 đến GĐ3.13) từ 00:15 ngày 24/12/2026. Còn lại của GĐ3: Tuán chơi thử hai tài khoản.

## GĐ4. Hệ item thật, kinh tế và tiến trình (Tuán xác nhận phạm vi 24/12)

Bản yêu cầu: docs/design/GD4/ban-yeu-cau.md. Thiết kế và duyệt hết rồi mới code; riêng phần súng Tuán cho làm trước.

| Mã | Việc | Ai | Trạng thái | Phiếu / brief |
|---|---|---|---|---|
| GĐ4-TK1 | Đồ sưu tầm, vật liệu, tiền: danh mục, icon, model | Claude | Đã duyệt, vào main (PR 174) | docs/design/GD4/danh-muc/do-suu-tam.md |
| GĐ4-TK2 | Đồ tiêu hao: danh mục, icon, model, hoạt ảnh | Claude | Đã duyệt, vào main (PR 174) | docs/design/GD4/danh-muc/do-tieu-hao.md |
| GĐ4-TK3 | Trang bị: giáp, mũ, balo, túi đeo ngực, đồ sửa | Claude | Đã duyệt, vào main (PR 174) | docs/design/GD4/danh-muc/trang-bi.md |
| GĐ4-TK4 | Đồ ném và cận chiến | Claude | Đã duyệt, vào main (PR 174) | docs/design/GD4/danh-muc/do-nem-can-chien.md |
| GĐ4-SÚNG-VÀO | 20 khẩu súng, phụ kiện: model, hoạt ảnh, đưa vào Roblox | Claude | Vào main (PR 176), chờ chạy thử | docs/demos/GD4-dua-sung-vao-game.md |
| GĐ4-SÚNG | Chỉ số súng, phụ kiện, menu chỉnh súng | Codex hoặc Claude | Code xong (PR 179), chờ merge và chạy thử | docs/tasks/GD4-chinh-sung.md |
| GĐ4-KINH TẾ | Giá trị, hàng NPC, công thức chế, đồ tháo ra | Claude | Bản thử đã duyệt (PR 180), chờ merge | docs/tasks/GD4-kinh-te.md |
| GĐ4-MENU-DEV | Menu dev chung: phần Đồ vật và Kinh tế | Chưa giao | Bản vẽ đã duyệt, phiếu chờ duyệt (PR 180) | docs/demos/GD4-menu-dev.md |
| GĐ4-TK6 | Rương kho, tỷ lệ hòm, nguồn đồ cấp 7, nhiệm vụ, nâng cấp bàn, kỹ năng, khu y tế, quán rượu | Chưa giao | Chưa thiết kế | docs/design/GD4/can-cu-ban-npc.md |
| GĐ4.0 đến GĐ4.6 | Code GĐ4 | Chưa giao | Chờ thiết kế GĐ4 duyệt hết | docs/ke-hoach-trien-khai.md |
| MAP | Làm lại map Hồ Marlow và hòm loot (làm sớm cho GĐ5) | Claude | Vào main (PR 175); chưa bật ở game Dev | |
