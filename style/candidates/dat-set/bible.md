# Nguyên tắc hình ảnh: bộ ứng viên "Đất sét"

Trang đọc trước khi làm bất kỳ hình nào theo bộ này. Nó nói bằng lời; mọi con số nằm ở `style.toml` cạnh nó và trang này chỉ trỏ tới.

Bản: dat-set@0.1.0, **ứng viên, chủ dự án chưa duyệt**. Bộ này chưa thay `style/style.toml` của dự án.

## 1. Phong cách một đoạn

Thế giới trông như một mô hình nhỏ nặn bằng đất sét rồi đặt ngoài nắng đầu chiều. Khối to, ít đa giác, mặt phẳng và cạnh sắc, nên đá, tán cây và cả mặt đất đều thấy rõ từng mặt. Bề mặt lì hoàn toàn, không vân, không vết xước; ván, sóng tôn, gờ mái là khối thật. Trời xanh trong, nắng ấm nhẹ, bóng mát ngả xanh tím chứ không đen. Nơi này bỏ hoang nhưng sáng và dễ nhìn, và người chơi liếc qua là thấy đồ để lục và đường để rút.

## 2. Ảnh neo

| Vai | Tệp trong `references/` | Nhìn vào ảnh này để biết điều gì |
|---|---|---|
| Cảnh thiên nhiên | `canh-rung.jpg` | Mép đường cắt thành mảng phẳng trên cỏ; tán thông nhiều tầng; đá và cây thấy từng mặt; mây trắng tách khỏi trời |
| Khu dân cư | `canh-thi-tran.jpg` | Tỉ lệ nhà, khung gỗ, mái ghép thanh đậm nhạt; vỉa hè và nhựa đường trầm hơn nhà |
| Khu công nghiệp | `san-nha-may.jpg` | Sóng tôn dựng bằng khối; nền xi măng chia mảng; đỏ của đạo cụ nổi hơn đỏ gạch của công trình |
| Trong nhà và đồ lục được | `trong-xuong-hom-do.jpg` | Hòm và tay nắm tủ màu cam nổi khỏi phòng màu lạnh; trong nhà vẫn đủ sáng |
| Điểm rút lui | `diem-rut-lui.jpg` | Bạc hà chỉ nằm ở lối thoát và thấy được từ xa |

Nhân vật trong ảnh là nhân vật thử, không thuộc phong cách.

## 3. Nên và không nên

| Nên | Không nên | Kiểm bằng |
|---|---|---|
| Để mặt phẳng, cạnh sắc, mỗi mặt bắt sáng một kiểu | Vát cạnh, bo tròn, tô mịn | `geometry.classes.mat_phang` |
| Dùng đúng một chất liệu lì cho mọi vật, kể cả sắt và kính | Kim loại bóng, phản chiếu, vật liệu Roblox có vân | `surface.max_materials`, `surface.roblox.allowed`, `surface.roblox.variant` |
| Dựng ván, sóng tôn, gờ mái bằng khối thật, các thanh cùng tông xen đậm nhạt | Vẽ vân gỗ, nét cọ, vết xước, dùng ảnh normal | `surface.texture`, `surface.normal_map`, ảnh neo khu công nghiệp |
| Cho mỗi mặt một màu, chân vật tối dần và ngả tím mực | Dùng đen hoặc xám trung tính cho chỗ tối | `palettes.main.muc_tim`, ảnh neo cảnh thiên nhiên |
| Sơn bằng bảng `main`, so ảnh chụp trong game với bảng `hien` | Lấy mã màu đọc từ ảnh chụp để sơn: lên game sẽ nhạt và rực hơn | `palettes.main`, `palettes.hien` |
| Cắt mép đường, mép cỏ theo mặt phẳng | Để hai màu đất nhòe vào nhau | Ảnh neo cảnh thiên nhiên |
| Giữ cam cho đồ lục được và nhặt được, bạc hà cho đường rút lui | Dùng hai màu này để trang trí | `palettes.main.cam_luc_do`, `palettes.main.bac_ha_rut_lui`, hai ảnh neo cuối |
| Giữ ánh sáng đúng bộ | Nâng ánh sáng môi trường ngả xanh: cả khung hình bị ám, nhìn lâu mỏi mắt | `map.lighting.props`, `map.atmosphere`, `map.post` |
| Làm giao diện bằng tấm phẳng, góc gần vuông, icon render từ chính model | Tấm bóng, chuyển màu, icon vẽ kiểu khác | `palettes.giao_dien`, giao diện trong các ảnh neo |

## 4. Thứ bậc khi nhìn

1. **Nổi nhất:** hai màu báo hiệu, cam và bạc hà. Chúng tươi hơn mọi thứ quanh mình và không vật nào khác được dùng.
2. **Đạo cụ và vật nấp:** thùng, xe, pallet, biển chỉ đường. Tươi hơn nền một bậc (nhóm "Đạo cụ" trong `palettes.main`).
3. **Công trình:** đỏ gạch, kem, lam xám, nghệ, cổ vịt. Trầm hơn đạo cụ.
4. **Nền:** cỏ, đường, đá, thông. Đường và cỏ phải tách nhau rõ để thấy lối đi.
5. **Lùi xa nhất:** núi và trời, nhạt dần nhờ sương.

Tách vật khỏi nền bằng độ sáng và độ tươi, không dùng đường viền.

## 5. Điều còn mở

- **Trái với khung súng đã duyệt.** `docs/design/model/khung-sung.md` có cạnh vát và nét cọ khô; bộ này cấm cả hai. Chọn bộ này thì phải quyết: súng theo bộ mới, hay súng được giữ chất riêng.
- **Chưa có súng, mũ, giáp, balo đeo, lính, quái.** Map thử chưa có các món đó nên bộ chưa có nhóm khối cho chúng.
- **Icon còn màu cũ.** Icon trong place render trước lần đổi màu cuối, nên đỏ và gỗ hơi khác món trong map. Vì vậy chưa có ảnh neo cho icon.
- **Giao diện là bản mẫu nhỏ,** khác bộ khung UI mẫu C mà game đang dùng. Chưa quyết có đổi UI của game theo bộ này không.
- **Vật đỏ và vách đá ở phía khuất nắng còn khá đậm.** Chưa quyết có nâng sáng không.
- **Chỉ có một giờ trong ngày** và chưa có thời tiết.
- **Khoảng tam giác là số đo nguyên trạng, chưa nới.** Món mới có thể nằm ngoài khoảng dù đúng chất.
- **Chưa thử trên điện thoại thật.**
- **Ảnh trời đang riêng tư** ở tài khoản sở hữu place thử. Dùng cho game thì phải tải lại dưới chủ sở hữu của game.
