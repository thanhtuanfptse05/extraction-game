# Bộ khung UI mẫu C

- Bản vẽ: `mau-C-ban-ve.png`. Nguồn HTML: `mau-C-nguon.html` (mở trong trình duyệt, cột trái đổi màu, mã đang dùng hiện ở trên cùng).
- Tổ hợp màu Tuán chốt 19/12/2026: `K12 · O20 · V12 · N6 · X1` (18/12 Tuán chọn `K1 · O20 · V12 · N1 · X1`, đổi khung và màu nhấn khi chốt). Mã màu cố định, không đánh số lại.
- Code: `src/Client/UI/Kit/`. Số trong bảng dưới là `Kit/Tokens.luau`; đổi một số thì đổi ở đó và sửa bảng này.
- px của bản vẽ = offset Roblox ở `UIScale` 1. `TextSize` của Roblox là chiều cao một dòng, còn `font-size` của bản vẽ là cỡ chữ: so cạnh nhau trong Studio rồi chỉnh cỡ chữ cho khớp mắt.

## Màu

| Phần | Mã | Màu |
|---|---|---|
| Khung (bảng) | K12 | `#FFF6D6` → `#F6E3A6` (chuyển dọc); chữ `#2F2A26`, chữ phụ `#6A6055`; vạch ngăn `#281E14` đậm 22%. Tiêu đề bảng vẫn chữ trắng có viền |
| Ô đồ | O20 | `#FFFFFF` phẳng; chữ trong ô `#262B3A`; ô trống đen 30% |
| Viền | V12 | `#4A5060`: viền bảng, ô, nút, thanh; viền chữ; rãnh thanh |
| Màu nhấn | N6 | `#FF4D4D`: ô đang chọn, vạch thông báo |
| Nút chính | X1 | `#7BE86A` → `#3FC23F` |
| Nút phụ | X1 | `#5CC8FF` → `#2F9BF0` |
| Nút nguy hiểm | | `#FF7A6A` → `#EF4040` |
| Nút trung tính | | `#F2F5FB` → `#CFD8E8`, chữ màu viền, không viền chữ |
| Nút bị khóa | | `#8793AD`, chữ `#D5DBE8`, không viền chữ |
| Thanh | | máu `#FF4D4D`, thể lực `#FFD23C`, đói `#FF9A3C`, khát `#4FD0FF`, trọng lượng `#FFFFFF` |
| Vạch cấp (ví dụ) | | `#9AA0A6`, `#5BBF62`, `#4C9BF0`, `#A66BF0`, `#F0A531`. Chỉ là ví dụ của bản vẽ; màu 7 bậc chưa chốt |

## Hình

| Mảnh | Số |
|---|---|
| Bảng | viền 3, bo 18, gờ dưới 5, đệm 14; tiêu đề 19 đậm 800 có viền chữ, chữ phụ 14 |
| Nút | cao 44, đệm ngang 18, bo 12, viền 3, gờ dưới 4, chữ 18 đậm 800; ô phím 12 trên nền đen 22%, bo 4 |
| Ô đồ | 62 × 62 (ô dùng nhanh 54), bo 12, viền 3, cách nhau 6; số chồng 16 đậm 800 có viền chữ, góc dưới phải; chữ góc trên trái 12; vạch cấp cao 4 ở chân ô; đang chọn viền 4 màu nhấn; rê chuột sáng thêm 12%; bị khóa mờ 50% |
| Thanh | cao 20, viền 3, bo 9 |
| Viền chữ | dày 2 màu viền, bóng đổ xuống 4 (`text-shadow` của bản vẽ) |
| Cỡ chữ | tiêu đề lớn 34, tiêu đề 19 đến 22, chữ thường 15, chữ nhỏ 12 đến 13, số lớn 40 |
| Chữ | Kanit (Creator Store `rbxassetid://12187373592`), đậm 800 và 600; đủ dấu tiếng Việt |

## Thêm so với bản vẽ (vì cảm ứng)

- Nút **đang nhấn**: lún xuống đúng bằng gờ dưới, gờ biến mất. Bản vẽ chỉ có thường, rê chuột, bị khóa.
- Ô phím tắt trên nút chỉ hiện khi máy có bàn phím.
- Chỗ bấm nhỏ nhất 44 ở `UIScale` 1; trên máy cảm ứng `UIScale` không xuống dưới 1 (số tạm, chỉnh ở GĐ6).
