# GĐ4.4 · Bàn chế, Trạm Tách Đồ và nâng cấp bàn

**Trạng thái** Đã chốt luật thiết kế. Quyết định CX-009 và CX-010. Bảng vật liệu nâng và luật nhiệm vụ đã duyệt thử. Chi tiết từng công thức, bản vẽ giao diện và phần triển khai theo đợt riêng.

## Bản vẽ PC đã duyệt

| Màn hình | Trạng thái minh họa |
|---|---|
| [Chế đồ](../GD4.4-che-do.png) | Bàn Y Tế cấp 1 chọn 3 lượt chế thuốc giảm đau, cần 6 dung dịch sát trùng và 3 nhựa, nhận 9 món. Ô công thức khóa ghi cấp bàn cần đạt. |
| [Nâng bàn trong menu xây dựng](../GD4.4-nang-ban.png) | Bàn Y Tế chuẩn bị lên cấp 3, thiếu 2 thép tấm và hoàn thành 2/3 món nhiệm vụ. Nút nâng chỉ bật khi đạt mọi điều kiện. |

Số vật liệu đang có, cấp phòng ở trạng thái đạt và tiến độ nhiệm vụ trong ảnh là ví dụ. Mốc cấp phòng: bàn cấp 2 cần phòng bậc 2, bàn cấp 3 cần phòng bậc 4 (D-176, chốt 01/01/2027). Tên ba món của Bàn Chế Tạo vẫn để sau.

## Dựng và nâng bàn

- Bàn Chế Tạo có sẵn trong phòng riêng ban đầu. Các bàn chuyên dụng cấp 1 có sẵn trong menu xây dựng và dựng được khi đủ vật liệu. Mỗi phòng riêng đặt tối đa một bàn mỗi loại.
- Nâng trực tiếp từ menu xây dựng bằng cách chọn bàn đang đặt. Mỗi lần nâng cần bàn ở cấp liền trước và đủ vật liệu. Lên cấp 2 cần phòng bậc 2. Lên cấp 3 cần phòng bậc 4 và hoàn thành nhiệm vụ riêng của bàn (D-176).
- Mỗi mốc có một bộ vật liệu nền dùng chung, cộng phần riêng của từng bàn. Ngân sách vật liệu **cho một bàn** tương đương **3–4 trận đồ rẻ rút thành công** khi lên cấp 2 và **thêm 8–10 trận** khi lên cấp 3. Đây là mốc cân bằng chi phí vật liệu, còn điều kiện phòng và nhiệm vụ được xét riêng.

## Công thức

| Cấp bàn | Mở công thức chế hoặc tháo |
|---|---|
| 1 · Cơ bản | Đồ bậc 1–2 |
| 2 · Trung cấp | Thêm đồ bậc 3–4 |
| 3 · Cao cấp | Thêm đồ bậc 5–6 |

Các công thức cấp trước vẫn dùng được với lượng nguyên liệu theo công thức. Súng và món không có bậc được gán cấp bàn theo từng công thức. Trạm Tách Đồ dùng cùng các mốc mở trên cho món có công thức tháo. Lượng vật liệu thu hồi giữ theo công thức của từng món.

## Nguyên liệu và thành phẩm

- Khi chế đồ hoặc nâng bàn, game được lấy vật liệu từ balo và rương kho trong phòng.
- Khi chế, người chơi chọn số lượt trong giới hạn nguyên liệu đủ. Một lượt là một lần chạy công thức, số món tạo ra theo công thức.
- Thành phẩm vào balo. Phần không vừa chuyển sang hòm nhận đồ. Rương kho cấp vật liệu và người chơi tự cất đồ vào đó.

## Vật liệu dựng và nâng bàn

| Mốc | Bộ chung |
|---|---|
| Dựng cấp 1 | Sắt vụn (M1), bu lông (M3), băng keo (M4), gỗ (M5). Icon gỗ là ván gỗ. Chưa chốt số lượng dựng. |
| Nâng lên cấp 2 | 10 dây đồng (M7), 10 bánh răng (M23), 20 vòng bi (M25) |
| Nâng lên cấp 3 | 12 bo mạch (M14), 12 hợp kim nhẹ (M19), 12 thép tấm (M13) |

Mỗi lần nâng chỉ tính bộ chung và phần riêng của cấp đích. Nguyên liệu cơ bản thuộc phần dựng cấp 1.

| Bàn hoặc trạm | Phần thêm khi lên cấp 2 | Phần thêm khi lên cấp 3 | Tổng quy đổi cấp 2 | Tổng quy đổi cấp 3 |
|---|---|---|---:|---:|
| Chế Tạo | 15 nhựa (M6), 15 cao su (M22) | 5 bánh răng (M23), 10 vòng bi (M25) | 3.400 | 9.004 |
| Vũ Khí | 6 dầu máy (M24), 6 thép tấm (M13) | 3 kính quang học (M16), 1 hợp kim đặc chủng (M21) | 3.640 | 9.494 |
| Y Tế | 15 nhựa (M6), 10 dung dịch sát trùng (M10) | 10 nhựa (M6), 2 tấm gốm chịu lực (M18) | 3.540 | 8.944 |
| Trang Bị | 15 vải (M2), 10 da thuộc (M9) | 4 sợi chống đạn (M17), 2 tấm gốm chịu lực (M18) | 3.540 | 9.584 |
| Bếp | 6 thép tấm (M13), 10 cao su (M22) | 2 tấm gốm chịu lực (M18), 10 dây đồng (M7) | 3.576 | 9.184 |
| Tách Đồ | 6 thép tấm (M13), 6 dầu máy (M24) | 6 vòng bi (M25), 1 hợp kim đặc chủng (M21), 6 bánh răng (M23) | 3.640 | 9.704 |

Bảng số thử quy đổi theo [giá NPC bán demo](bang-gia.md) và mốc 1.000 tiền lời mỗi trận đồ rẻ rút thành công. Vì hợp kim đặc chủng chưa có giá NPC bán, dùng tạm 1.040 để quy đổi, bằng hai lần giá NPC mua lại 520. Mỗi tổng gồm bộ chung và phần riêng của lần nâng, với hai lần nâng tính riêng.

## Nhiệm vụ mở cấp 3

- Bàn Chế Tạo, Bàn Vũ Khí, Bàn Y Tế, Bàn Trang Bị và Bếp yêu cầu chế ba món khác nhau từ công thức vừa mở ở cấp 2, mỗi món một lượt. Người chơi giữ thành phẩm. Riêng Bàn Chế Tạo sẽ chỉ định ba món khi rà bảng công thức.
- Trạm Tách Đồ yêu cầu tháo ba món khác nhau mới được phép tháo ở cấp 2, mỗi món một lượt. Người chơi giữ vật liệu thu hồi.
- Tiến độ bắt đầu tính từ lúc nhận nhiệm vụ của bàn hoặc trạm tương ứng.

## Phần chờ quyết định

- Mốc cấp phòng đã chốt ngày 01/01/2027: bàn cấp 2 cần phòng bậc 2, bàn cấp 3 cần phòng bậc 4 (D-176).
- Tuán chọn tên ba món của nhiệm vụ Bàn Chế Tạo khi rà bảng công thức. Số lượng bộ dựng cấp 1 và cấp bàn cho công thức của món không có bậc còn chờ.
- Bàn Nâng Cấp là bàn đặc biệt để Tuán tự thiết kế sau. Nguồn đồ cấp 7 và công thức rương 15/30 ô cũng để sau.
