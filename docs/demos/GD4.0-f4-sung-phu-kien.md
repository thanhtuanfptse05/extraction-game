# GĐ4.0 · Lấy súng và phụ kiện từ F4

- **Trạng thái** Đã duyệt luồng lấy riêng trong CX-006. Tuán chọn A, lắp và tháo ở Balo → khẩu súng → Phụ kiện.
- **Phạm vi** Tab Súng trong F4, giao dịch kho đồ và màn lắp phụ kiện. Bản vẽ kế thừa [menu Dev đã duyệt](GD4-menu-dev.md).

## Bản bố cục

```text
F4 · Menu Dev
┌──────────┬────────────────────────────────────────────┐
│ Đồ vật   │  Súng                 Phụ kiện             │
│ Súng     │  Tìm tên hoặc mã                           │
│ Kinh tế  │  [Ảnh] M4A1        [Ảnh] Kính chấm đỏ nhỏ   │
│          │  Chọn món để xem thông tin và độ tương thích│
│          │                     [Lấy vào balo]          │
└──────────┴────────────────────────────────────────────┘

Balo · M4A1 · Phụ kiện
┌────────────────────────────────────────────┐
│ Ảnh khẩu súng      Kính        Trống        │
│                    Đầu nòng    Trống        │
│ Phụ kiện phù hợp đang có trong balo          │
│ [Ảnh] Kính chấm đỏ nhỏ              [Lắp]    │
└────────────────────────────────────────────┘
```

Trên điện thoại, ba tab F4 nằm ở hàng trên như bản hiện tại. Danh mục dùng một cột cuộn. Nút hành động của món nằm ngay sau phần thông tin. Chuỗi mới dùng khóa dịch EN/VI như `Guns`, `Attachments`, `Add to backpack`, `Fit` và `Remove`.

## Hành vi

- F4 cho chọn và cấp từng khẩu hoặc từng phụ kiện từ danh mục. Có thể lọc phụ kiện theo khẩu tương thích. Phần thao tác lấy đồ dùng một nút, giữ tên và hình hiện có.
- Mở phần lắp từ mục chi tiết khẩu súng trên người. Phiếu áp dụng ở căn cứ và trong trận.
- Khi lắp, server kiểm sở hữu, loại phụ kiện và tương thích với chính khẩu đang chọn. Phụ kiện theo từng khẩu có UID riêng. Tháo trả lại phụ kiện vào balo. Giao dịch từ chối thao tác khi thiếu ô để nhận lại phụ kiện cũ, giữ nguyên cả hai món.
- Dùng hình và chỉ số tương thích đã có. Kiểm riêng hai khẩu cùng mẫu, chuyển kho, thả và nhặt, lưu và vào lại. Các lựa chọn thử nằm trong bản số Dev cũ cần được đối chiếu riêng khi chuyển luồng.

## Phần đã sửa trên tab hiện tại

F4 cấp súng và phụ kiện rời qua cùng giao dịch với tab Đồ vật. Súng mới vào balo với băng rỗng. Bản số Dev cũ vẫn dùng số đã chỉnh, còn hình và hiệu ứng phụ kiện lấy từ từng khẩu. Khi tháo băng lớn, số đạn vượt sức chứa được trả về balo trong cùng giao dịch. Nếu thiếu chỗ, súng, phụ kiện và đạn giữ nguyên.

Đã đồng bộ mã vào ExtractionDemo qua Rojo. Lune kiểm giữ UID khi tải lại hồ sơ, hai khẩu cùng mẫu có sức chứa băng riêng và hoàn tác khi balo đầy. Lượt này xác nhận đồng bộ ở Edit, còn chờ chơi trực tiếp đường bấm nút trên Studio.
