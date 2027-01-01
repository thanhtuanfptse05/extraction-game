# QS15 · Giáp, mũ và camera sát tường

[So 10 cặp ảnh Play](index.html) · [Cận cảnh](so-giap.png) · [Góc chơi](so-sau-vai.png) · [Sát tường](so-tuong.png) · [Dữ liệu đo](play.json)

Ngày 01/01/2027, nhánh `codex/tiep-quan-gd4-giap-mu`. Mốc đối chiếu là [QS14](../QS14-goc-nhin.md). Giữ [mẫu 2D QS13](../../../../design/model/quan-su-2d-qs13/giap-hai-lop.png), tấm ngực cấp 7 liền, hai lớp vai nặng, màu sơn lì, điểm gắn trên R15 và cách chia 12 bộ.

## Ảnh trong Roblox Studio

| Cảnh | QS14 | QS15 | Điều nhìn thấy |
|---|---|---|---|
| Cận cấp 7 nặng, mức 03 | [Trước](before_front.jpg) | [Sau](after_front.jpg) | Chuyển sáng dịu hơn ở khóa mũ và viền tấm ngực. |
| Sau vai, mức 03 | [Trước](before_low.jpg) | [Sau](after_low.jpg) | Vùng sáng gắt quanh khóa gáy và mép lưng giảm. Đường chéo mảnh vẫn còn bậc. |
| Ép camera, giáp nặng | [Trước](before_wall.jpg) | [Sau](after_wall.jpg) | Mũ, thân và vai hết che tâm. |
| Ép camera, giáp nhẹ | [Trước](before_walllight.jpg) | [Sau](after_walllight.jpg) | Cùng khoảng cách 0,85 stud như giáp nặng. |
| Bỏ vật cản | [Trước](before_out.jpg) | [Sau](after_out.jpg) | Trang bị hiện lại ở 4 stud. |
| Ngắm M4A1 | [Trước](before_aim.jpg) | [Sau](after_aim.jpg) | Góc thứ nhất 54°, không lọt giáp vào thước ngắm. |
| Cấp 3 nặng | [Trước](before_sand.jpg) | [Sau](after_sand.jpg) | Mức 03, góc thứ ba 65°. |
| Cấp 6 nặng | [Trước](before_steel.jpg) | [Sau](after_steel.jpg) | Mức 03, góc thứ ba 65°. |
| Cận cấp 7 nặng, mức 21 | [Trước](before_frontHQ.jpg) | [Sau](after_frontHQ.jpg) | Cùng góc 29° với ảnh cận mức 03. |
| Sau vai, mức 21 | [Trước](before_high.jpg) | [Sau](after_high.jpg) | Cùng góc 65° với ảnh sau vai mức 03. |

Các JPEG gốc 1360 × 685 lấy từ Play Base trên PC. Cặp cận cảnh dùng R15 ở khu trưng bày trong Play, tắt giao diện và đặt camera để nhìn thẳng mặt giáp. Các góc chơi dùng nhân vật tại Base. Cặp ba phần tư sau vai cố định tư thế cầm M4A1 để loại chuyển động thở. HUD báo ô giáp trống do phòng thử chỉ mặc hình lên R15, không cấp vật phẩm thật. So đầu vào trong `play.json` cho thấy hai bản khớp vị trí, góc nhìn, cấp đồ, mức đồ họa và hướng camera trong sai số 0,000001. Ba ảnh PNG so sánh là ảnh hai cột trên trang HTML, mỗi cột hiện nguyên JPEG ở kích thước gốc. Không làm nét hậu kỳ.

## Thay đổi và giới hạn

- Bộ sinh tăng số đoạn theo vòng mũ, nội suy thêm vòng qua biên dạng cũ, chỉnh pháp tuyến và chuyển sắc dọc mép vát trong ảnh vật liệu. Vẫn dùng hai cỡ 512 và 1024. Giảm các vạch sáng bất thường trên bề mặt. Viền ngoài tương phản cao ở mức 03 còn bậc. Không đổi cấu hình đồ họa người chơi.
- [CameraController](../../../../../src/Client/Controllers/CameraController.luau) áp dụng [độ ẩn](../../../../../src/Shared/Util/CameraFade.luau) trên máy người xem. Giữ cơ chế tính va chạm cũ. Ngưỡng TẠM 1,82 đến 1,32 stud tính từ camera tới tâm nhìn sau khi va tường, trước nội suy vào mắt. Ở sát tường, thân thật, đồ mặc và súng gắn trên người cùng ẩn. HUD còn nguyên, khi ngắm vẫn thấy súng ở góc thứ nhất. Đổi bộ lúc đang ngắm, rời tường và kết thúc Inspect đều cập nhật lại phần cần hiện.
- Dùng tấm chắn tạm có thể truy vấn, không va chạm vật lý, phía sau người chơi. Camera thật tự lùi tới giới hạn. Không sửa bản đồ. Tại 0,85 stud, hệ số ẩn cục bộ từ 0,433 ở QS14 lên 1 ở QS15. Thử riêng không khóa tư thế cho kết quả dưới đây.

| Khoảng cách / thao tác | Hệ số ẩn đầu và 6 mảnh cấp 7 nặng | Góc nhìn |
|---|---|---|
| 4 và 2,30 stud | 0 | 65° |
| 1,57 stud | 0,50 | 65° |
| 0,85 và 0,50 stud | 1 | 65° |
| Ngắm khi sát tường | 1 | 54° |
| Hạ súng, vẫn sát tường | 1 | 65° |
| Bỏ tường trong Inspect | 1 | Camera Inspect |
| Kết thúc Inspect, về 4 stud | 0 | 65° |

Chạy [check-view](../../../../../tools/models/giap/dong_bo/check-view.luau) và [check-wall](../../../../../tools/models/giap/dong_bo/check-wall.luau) lần lượt dưới dạng LocalScript trong PlayerGui ở Base thử cục bộ đã nạp vật liệu, đứng ở khoảng trống, cầm M4A1. Cả 12 lần đổi bộ khi đang ngắm đều đạt. Trong `play.json`, các cột `aimSwap` lần lượt là bộ cũ, số mảnh sai trước ngắm, khi ngắm, bộ mới, số mảnh, số sai sau đổi và sau hạ súng. Các cột `wall` ghi bước, khoảng cách, góc nhìn, số mảnh, hệ số ẩn đầu và sai số lớn nhất.

## Kiểm tệp

[Trên xuống](top.png) · [Trước](front.png) · [Nghiêng](three-quarter.png) · [Sau](rear.png) · [Icon](icons.png) · [Ô 62 px](icons-62.png)

- Dựng bằng `tools/models/giap/cap3/Build.ps1 -All -Version QS15`. Thư mục `build/giap-7-cap` chỉ giữ cặp place thử Base và Raid QS15. `lune run tools/models/giap/cap3/check QS15 all` đạt 62 cụm mỗi place, 4 mô-đun lưu đã chặn mỗi place. Kiểm Play trực tiếp trên Base PC. Raid mới kiểm tệp. Chưa thử trên điện thoại hoặc bản phát hành.
- Chạy lần lượt `render.py`, `verify.py`, `outlines.py` trong `tools/models/giap/dong_bo`. Đạt 24 GLB, 24 PNG. Đường bao chính diện chuẩn hóa theo chiều cao có tỉ lệ diện tích giao trên hợp từ 0,9368 đến 0,9717 so với QS13. Phép này chỉ đo dáng ngoài. Cao nhất 3320 tam giác cho thân và 2656 cho mũ. Blender kiểm thêm 6 tệp của cấp 3, 6, 7 nặng, không thấy mặt suy biến hay đảo chiều sau ghép đỉnh cùng vị trí.
- `lune run tests/run` đạt 945/945 trong 121 tệp, gồm [kiểm chuyển mờ](../../../../../tests/CameraFade.spec.luau). StyLua, Selene và phân tích kiểu `src` đạt. Log kỹ thuật nằm trong `build/giap-7-cap/logs15`.
- Studio báo HTTP 429 khi xử lý TexturePack. Trong lần thử cục bộ, `FieldReady` bật và từng mảnh khi đổi bộ có `FieldFinish`. Sau Play, Base trở về Edit, 71.478 đối tượng trong Workspace như trước, chất lượng chơi tự động. Chưa phát hành.
