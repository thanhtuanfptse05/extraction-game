# Bằng chứng GĐ1: vùng nhìn (issue 83) và HUD thẻ giáp, cụm vũ khí

Lượt Studio trên TJOL ngày 22/12/2026, place trận "map" (109272780454802), Play một người, kho giả.
Mọi ảnh chụp cùng chỗ (-185, 3, 0), camera mặc định sau lưng (yaw 0, chúc 15°), khoảng 8 giây sau khi nhân vật hiện ra.
Lúc chụp, kẻ địch được dời ra xa và neo lại phía server (chỉ trong lượt Play) để không bị bắn chết giữa chừng.

## Ảnh

| Ảnh | Mã | Ghi chú |
|---|---|---|
| 1-cu.png | c2efc6c | Bản cũ. Sương xanh trắng phủ cả map, thấy hết. LightingStyle Soft |
| 1-cu-luot-dau-bi-dich-ban.png | c2efc6c | Lượt đầu, đang bị bắn và choáng (viền tím, mờ) |
| chan-doan-1-cu-suong-density-0.png | c2efc6c | Thử tạm phía client: Atmosphere.Density = 0. Ngoài nón tối hẳn |
| chan-doan-2-cu-bo-sky-density-0.6.png | c2efc6c | Thử tạm: bỏ Sky của place khỏi Lighting, Density 0.6. Ngoài nón tối hẳn, trời mặc định xanh có mây |
| chan-doan-3-cu-tra-sky-lai.png | c2efc6c | Trả Sky lại: sương sáng quay lại |
| 2-sua.png | fc2dfa7 | Bản "giữ thế giới tối mỗi khung", nón 110°. Vẫn sáng như bản cũ |
| 2-hud-the-giap.png, 2-hud-ca-man-hinh.png | fc2dfa7 | Hàng icon trạng thái, hai thẻ giáp, thanh máu |
| 3cu-ambient30-40-soft.png | fc2dfa7 + sửa tạm | ambientDay 30, outdoorAmbientDay 40 (phương án a cũ). Không khác 2-sua |
| 3cu-ambient30-40-soft-bo-sky-goc-lech.png | như trên | Thêm bỏ Sky phía client; góc camera bị lệch |
| 3a-soft-haze5-fc2dfa7.png | fc2dfa7 + sửa tạm | horizonHaze 5, vẫn Soft: trời đen, ngoài nón tối |
| 2b-7af5410-vung-nhin-tat-do-loi.png | 7af5410 | VisionController:Start lỗi (LocalScript không ghi được LightingStyle), nắng thường |
| 3a-realistic-haze5-7af5410-bo-dong-LightingStyle.png | 7af5410 + sửa tạm | Realistic từ file project, horizonHaze 5, bỏ dòng ghi LightingStyle |
| 4-tat-vung-nhin.png | bbc4606 | Vùng nhìn tắt (Vision.enabled = false). Ban ngày, sáng thường, có bóng đổ |
| 4-hud-the-giap.png, 4-hud-ca-man-hinh.png | bbc4606 | Hàng icon trạng thái, hai thẻ giáp, thanh máu |
| 4-hud-cum-vu-khi.png | bbc4606 | Cụm vũ khí góc dưới phải |

Icon trạng thái trong ảnh HUD được bật bằng cách gửi gói StatusState (chảy máu, gãy xương, đau, vết thương nặng) từ server tới client.

## Số đọc phía client

| | c2efc6c | fc2dfa7 | bbc4606 |
|---|---|---|---|
| LightingStyle | Soft (đọc ở fc2dfa7) | Soft | Realistic |
| Brightness | 0 | 0 | 2 |
| EnvironmentDiffuseScale / Specular | 0 / 0 | 0 / 0 | 0.6 / 0.4 |
| Ambient / OutdoorAmbient (0-255) | 60 / 85 | 60 / 85 | 70 / 70 |
| ClockTime | 8.7 | 8.6 | 8.6 |
| Atmosphere Density, Offset | 0.6, 0.1 | 0.6, 0 | 0.35, 0.1 |
| Atmosphere Color, Decay | đen, đen | đen, đen | (0.78, 0.86, 0.92), (0.37, 0.55, 0.68) |
| Atmosphere Glare, Haze | 0, 0 | 0, 0 | 0.2, 1.2 |
| VisionCone | Angle 85, Range 60, Brightness 3 | Angle 110, Range 60 | không có |

Con của Lighting: Sky (skybox riêng của place, 6444884337...), SunRays (bật), DepthOfField (tắt), ColorCorrection (Contrast 0.1, Saturation 0.1), Bloom (0.6, 24, 1.4), Atmosphere.

## HUD (bbc4606)

- Góc dưới trái, từ trên xuống: hàng 4 icon trạng thái, hai thẻ giáp (mũ cấp 3, 15/30; giáp thân cấp 4, 35/70), thanh máu, thể lực, đói và khát, trọng lượng. Thẻ giáp nằm giữa hàng icon và thanh máu, không đè nhau (khe với hàng icon hẹp, khoảng 4 px ở cửa sổ 1910x523).
- Góc dưới phải: tên súng "Súng trường mẫu", chế độ bắn "Liên thanh" phím B, ô cấp đạn 1 phím T, đạn 30 / 90, thanh kem ba ô (súng trường đang chọn viền đỏ, shotgun số 6, dao). Chữ không tràn. Không thấy chỉ báo đèn vì chưa bật đèn. Bản vẽ GĐ1.6-8a không có trong repo ở bbc4606 nên chưa so được.

## Kết luận về nguyên nhân

Số của VisionController đã vào đúng phía client ngay ở bản cũ, nên giả thuyết "Lighting nhân bản xuống đè lại" không đúng.
Cảnh sáng vì kiểu ánh sáng Soft cùng skybox riêng của place chiếu sáng lớp Atmosphere: Color và Decay đen cũng không làm sương tối.
Mỗi cách sau đều làm ngoài nón tối hẳn: Density 0, bỏ Sky, horizonHaze 5, hoặc LightingStyle Realistic.
