# Khung icon đồ: kiểu B, "hoạt hình viền đậm"

Chủ dự án chọn ngày 24/12/2026 trên bảng bốn kiểu và xác nhận lại cùng ngày: icon item theo kiểu này, không theo bộ phong cách môi trường ở `style/`. Áp cho **mọi** icon đồ trong game. Ảnh neo: `khung-icon-mau.png`.

Công cụ: `tools/icons/icon.py` làm icon thẳng từ model `.blend`. Số trong bảng dưới trùng với hằng số ở đầu script; đổi số thì sửa cả hai và chủ dự án duyệt.

Riêng bộ giáp và mũ quân sự D-203 dùng [góc chính diện ngang](../../demos/bang-chung/GD4-giap-mu/qs10-icons.png) với phép chiếu song song. Vẫn theo nét kiểu B. Dựng bằng `tools/models/giap/dong_bo/render.py` từ cùng hình khối với đồ mặc. Quy tắc góc nghiêng của các món khác giữ nguyên.

## Chất

- Viền tối liền quanh món, dày đều.
- Bóng chia mảng, mép mảng rõ, không chuyển mờ. Mảng bóng ngả tím.
- Màu tươi hơn model một bậc. Hoa văn và màu của model giữ nguyên.
- Nét trong mảnh: đậm ở chỗ khối đè lên khối, nhạt ở nếp gãy.
- Nền trong suốt. Không vẽ chữ, bậc hiếm, bóng đổ hay khung vào ảnh; ô đồ của giao diện lo phần đó.
- **Màu 7 cấp** (Tuán chốt 19/12, nhắc lại 25/12/2026): 1 trắng, 2 lục, 3 lam, 4 tím, 5 vàng, 6 đỏ, 7 cầu vồng. Dùng đúng `Tokens.tier` và `Tokens.tierRainbow` trong `src/Client/UI/Kit/Tokens.luau`, kể cả ở bảng và trang gửi duyệt. Màu này nằm ở vạch cấp của ô đồ, không nhuộm vào món.

## Số

| Thứ | Giá trị |
|---|---|
| Ảnh ra | 512 x 512, PNG nền trong suốt (dựng ở 640 rồi thu nhỏ) |
| Cỡ món | cạnh dài nhất chiếm 86% khung, chưa tính viền |
| Máy ảnh | song song (không phối cảnh), nhìn từ hướng (0,55; -0,86; 0,58) |
| Màu viền | `#26293D` |
| Độ dày viền | 13 px trên khung 640, tức khoảng 2% cạnh ảnh |
| Mảng bóng | màu gốc nhân (0,60; 0,56; 0,78), mép ở 30 đến 36% độ sáng |
| Mảng sáng | kéo về trắng tối đa 32%, mép ở 80 đến 86% độ sáng |
| Độ tươi | nhân 1,28 |
| Phần phát sáng | không chia bóng, sáng hơn màu gốc 10% |

## Món nằm bẹp

Món phẳng nằm ngang (bộ đồ nghề, giấy tờ) ngả về phía máy ảnh cho thấy mặt trên: `--nghieng 38`.

## Kiểm trước khi giao

1. Đặt cạnh ảnh neo: viền, mảng bóng, độ tươi cùng một chất.
2. Thu về 62 px, cỡ ô túi đồ: vẫn nhận ra món.
3. Đặt lên ô sáng và ô tối: viền không vỡ, món không chìm.

## Đã có và chưa có

- 200 icon đồ sưu tầm (Tuán duyệt 24/12/2026) nằm ở `assets/export/icons/do-suu-tam/`, danh mục ở `danh-muc.json` cùng chỗ; cách dựng 184 món chưa có model: `tools/icons/do_suu_tam/`. Riêng 14 món bậc 7 đã thay bằng icon chụp từ model thật (Tuán duyệt 24/12/2026, `khung-do-bac-7.md`), công thức cũ của chúng ở đó không dùng nữa. Chưa tải lên Roblox, chưa nối vào game.
- 52 icon đồ tiêu hao (Tuán duyệt 24/12/2026, D-112) nằm ở `assets/export/icons/do-tieu-hao/`, danh mục ở `danh-muc.json` cùng chỗ; cách dựng: `tools/icons/do_tieu_hao/` (17 món chụp từ model, 35 món dựng riêng cho icon, nhãn in vẽ bằng `nhan.py`). Ống có nắp kín, không lộ kim; không có viên thuốc, không có chữ thập đỏ. Chưa tải lên Roblox, chưa nối vào game.
- Hai cách đã thử và bị bỏ: hình khối đơn giản ít chi tiết, và hình 2D phẳng nhìn thẳng. Icon phải là món nhiều chi tiết nhìn chéo như ảnh neo; khi đưa duyệt thì đặt trên nền trắng.
- 12 icon giáp và 12 icon mũ (Tuán duyệt 25/12/2026) nằm ở `assets/export/icons/giap-mu/`, chụp từ công thức model bằng `tools/models/giap/icon_giap.py`; góc và cách mở lỗ cổ, lỗ tay ghi trong `khung-giap-mu.md`.
- 21 icon balo (Tuán duyệt 25/12/2026, D-123) nằm ở `assets/export/icons/balo/`, chụp từ công thức model bằng `tools/models/balo/icon_balo.py`, balo để riêng và quai cong ra sau.
- 10 icon túi đeo ngực, 5 bậc mỗi bậc 2 kiểu (Tuán duyệt 25/12/2026, D-123), nằm ở `assets/export/icons/tui-nguc/`, dựng bằng `tools/icons/tui_nguc/`. Túi đeo ngực chỉ có icon, không có model game (Tuán chốt 25/12/2026). Số ngăn nhìn thấy trên hình bằng số ngăn dùng nhanh của bậc.
- `assets/export/icons/bo-sua/`: 7 icon bộ sửa giáp và 7 icon bộ sửa mũ (Tuán duyệt 25/12/2026, D-124). Công thức `tools/icons/bo_sua/`. Cùng cấp dùng chung một hình, chỉ khác miếng dán: nền vàng hình áo là giáp, nền xanh hình mũ là mũ.
- `assets/export/icons/do-nem/`: 8 icon đồ ném và 3 icon cận chiến (Tuán duyệt 25/12/2026). Công thức `tools/icons/do_nem/`. Model nhóm này đẽo góc, màu trầm nên icon dựng riêng, bo tròn; chụp thẳng từ model thì lạc khỏi kiểu B (Tuán trả lại bản đó 25/12/2026).
- Icon súng chưa thử với khung này. Món dài như súng có thể cần cỡ hoặc góc riêng.
