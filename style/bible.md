# Nguyên tắc hình ảnh: Faceted Clay Daylight

Trang đọc trước khi làm bất kỳ hình nào theo bộ này. Nó nói bằng lời; mọi con số nằm ở `style.toml` cạnh nó và trang này chỉ trỏ tới.

Bản: faceted-clay-daylight@0.2.0, chủ dự án chọn cho cả game ngày 24/12/2026. Bản trước mang tên dat-set.

**Phạm vi của bản này: chỉ môi trường của map.** Gồm mặt đất, công trình mô-đun, đồ bày, vật nấp, cây đá và công trình mốc. Không gồm đồ nhặt, trang bị, súng, nhân vật, sinh vật, icon, giao diện.

## 1. Phong cách một đoạn

Ba chữ trong tên là ba điều phải giữ. **Faceted:** khối to, ít đa giác, mặt phẳng và cạnh sắc, nên đá, tán cây và cả mặt đất đều thấy rõ từng mặt. **Clay:** bề mặt lì như đất sét nặn, không vân, không vết xước; ván, sóng tôn, gờ mái là khối thật. **Daylight:** trời xanh trong, nắng đầu chiều ấm nhẹ, màu trầm vừa phải, bóng mát ngả xanh tím chứ không đen. Nơi này bỏ hoang nhưng sáng và dễ nhìn, và người chơi liếc qua là thấy lối đi, chỗ nấp và công trình mốc.

## 2. Ảnh neo

| Vai | Tệp trong `references/` | Nhìn vào ảnh này để biết điều gì |
|---|---|---|
| Môi trường: rừng | `env-forest.jpg` | Mép đường cắt thành mảng phẳng trên cỏ; đá và cây thấy từng mặt; mây tách khỏi trời |
| Môi trường: thị trấn | `env-town.jpg` | Nhà ghép từ bộ mô-đun; khung gỗ, mái ghép thanh đậm nhạt; vỉa hè trầm hơn nhà |
| Môi trường: nhà máy | `env-factory.jpg` | Sóng tôn dựng bằng khối; nền xi măng chia mảng; vật nấp nổi trên nền |
| Terrain / Ground | `kit-terrain-ground.jpg` | Mảnh đất chia mặt; cỏ phủ đỉnh vách; núi xa nhạt và lạnh |
| Modular Kit / Architecture | `kit-modular-architecture.jpg` | Một bộ tường, cửa, cửa sổ, cột đổi màu theo nhà; gờ và chân tường |
| Props / Set Dressing | `kit-props.jpg` | Mức chi tiết của món nhỏ; cam chỉ ở tay nắm, khóa, quai của đồ lục được |
| Cover / Obstacles | `kit-cover-obstacles.jpg` | Khối đặc, đáy rộng, đọc được dáng từ xa |
| Foliage & Nature | `kit-foliage-nature.jpg` | Tán thông nhiều tầng; tán tròn và đá cắt mặt to |
| Hero Assets / Landmarks | `kit-landmarks.jpg` | Dáng cao, mỗi mốc một bóng dáng riêng; bạc hà ở trạm rút lui |

Trong các ảnh `kit-*`, mỗi hàng một tỉ lệ, nên chỉ so cỡ giữa các món cùng hàng.

File Blender nguồn của cả 248 model nằm ở `templates/`, mỗi nhóm một file. Muốn sửa hay làm món mới thì bắt đầu từ món gần nhất trong đó.

## 3. Luật riêng từng nhóm

| Nhóm trong `geometry.groups` | Giữ | Tránh |
|---|---|---|
| `terrain_ground` | Mỗi mặt một màu, đường và cỏ tách rõ, núi nhạt dần theo xa | Hai màu đất nhòe vào nhau, mặt đất mịn |
| `modular_kit` | Ghép theo ô ở `geometry.grid`; ván và sóng tôn là khối, các thanh cùng tông xen đậm nhạt; có gờ trên và chân tường | Vẽ vân gỗ, vẽ sóng tôn |
| `props_set_dressing` | Vài khối to là ra món, màu tươi hơn công trình một bậc | Chi tiết mảnh chỉ thấy khi đứng sát |
| `cover_obstacles` | Khối đặc, dáng đơn giản, nổi khỏi nền | Màu trùng nền, khe hở khó đoán có che được không |
| `foliage_nature` | Tán là vài khối cắt mặt; cỏ là vài lá dày | Lá phẳng dùng ảnh trong suốt, tán mịn |
| `hero_landmarks` | Cao hơn hẳn xung quanh, bóng dáng khác nhau, nhận ra từ xa | Hai mốc cùng dáng trong một map |

## 4. Nên và không nên, cho mọi nhóm

| Nên | Không nên | Kiểm bằng |
|---|---|---|
| Để mặt phẳng, cạnh sắc, mỗi mặt bắt sáng một kiểu | Vát cạnh, bo tròn, tô mịn | `geometry.classes.mat_phang` |
| Dùng đúng một chất liệu lì cho mọi vật, kể cả sắt và kính | Kim loại bóng, phản chiếu, vật liệu Roblox có vân | `surface.max_materials`, `surface.roblox.allowed`, `surface.roblox.variant` |
| Cho chân vật tối dần và ngả tím mực | Dùng đen hoặc xám trung tính cho chỗ tối | `palettes.main.muc_tim` |
| Sơn bằng bảng `main`, so ảnh chụp trong game với bảng `hien` | Lấy mã màu đọc từ ảnh chụp để sơn: lên game sẽ nhạt và rực hơn | `palettes.main`, `palettes.hien` |
| Giữ cam cho tủ và hòm lục được, bạc hà cho đường rút lui | Dùng hai màu này để trang trí | `palettes.main.cam_luc_do`, `palettes.main.bac_ha_rut_lui` |
| Giữ ánh sáng đúng bộ | Nâng ánh sáng môi trường ngả xanh: cả khung hình bị ám, nhìn lâu mỏi mắt | `map.lighting.props`, `map.atmosphere`, `map.post` |

## 5. Thứ bậc khi nhìn

1. **Nổi nhất:** hai màu báo hiệu, cam và bạc hà.
2. **Công trình mốc:** nổi nhờ chiều cao và bóng dáng, không nhờ màu gắt.
3. **Vật nấp và đồ bày:** tươi hơn nền một bậc (nhóm "Đạo cụ" trong `palettes.main`).
4. **Công trình mô-đun:** đỏ gạch, kem, lam xám, nghệ, cổ vịt, trầm hơn đồ bày.
5. **Nền:** cỏ, đường, đá, cây. Đường và cỏ phải tách nhau rõ để thấy lối đi.
6. **Lùi xa nhất:** núi và trời, nhạt dần nhờ sương.

Tách vật khỏi nền bằng độ sáng và độ tươi, không dùng đường viền.

## 6. Điều còn mở

- **Đồ nhặt, súng, trang bị và icon chưa có khung trong bộ này.** Chúng được dựng lại từ đầu theo bộ này trong GĐ4; khung từng nhóm đặt ở `frames/` khi chủ dự án duyệt bảng mẫu, cùng một bản mới của bộ. Khung súng cũ (`docs/design/model/khung-sung.md`: cạnh vát, nét cọ) không dùng cho món mới.
- **Map đang chạy giữ model cũ** cho tới khi xong GĐ4, rồi mới dựng lại theo bộ này.
- **Vật đỏ và vách đá ở phía khuất nắng còn khá đậm.** Chưa quyết có nâng sáng không.
- **Chỉ có một giờ trong ngày,** chưa có thời tiết, và chưa có ảnh neo trong nhà.
- **Khoảng tam giác là số đo nguyên trạng, chưa nới.** Món mới có thể nằm ngoài khoảng dù đúng chất.
- **Chưa thử trên điện thoại thật.**
- **Ảnh trời đang riêng tư** ở tài khoản sở hữu place thử. Dùng cho game thì phải tải lại dưới chủ sở hữu của game.
