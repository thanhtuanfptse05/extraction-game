# GĐ4 · Thiết kế lại giáp, mũ và icon

**QS17 · Đã duyệt ngày 02/01/2027.** Tuán “oke làm cả 3 đi, kiểm tra luôn cả súng với các trang bị khác xem có bị lỗi này ko, rồi cho tôi xem ảnh so sánh lúc có PBR với lúc dùng chất liệu dự phòng trong game, rồi tự merge nếu ko còn lỗi.” Giữ hình đã duyệt. Chuẩn bị sẵn các vật liệu dùng chung, giới hạn tải và thử lại khi lỗi tạm thời, dùng ảnh màu có sẵn khi PBR lỗi. Kiểm danh mục, súng và phụ kiện trong Studio. So ảnh cùng cảnh, giữ lớp phủ và màu riêng của từng món. Chỉ merge PR 203 khi tự kiểm đạt và CI xanh. Chưa publish.

**Kết quả QS17** · [8 cặp ảnh PBR và dự phòng](bang-chung/GD4-giap-mu/qs17/index.html) · [Số đo và giới hạn](bang-chung/GD4-giap-mu/qs17/README.md). Kiểm cả hai place, 974/974 bài đạt. D-210 thay quy định tự merge riêng PR 203 khi kiểm đạt. Các mốc dưới thuộc lịch sử.

**QS16 · Đã duyệt QS15 và tích hợp** · D-208, 01/01/2027. Tuán “duyệt, làm hết đi.” và “Cho tải tài nguyên QS15 lên Roblox, chưa publish game”. Đổi 14 model dùng chung thành 24 biến thể trong đường trang bị thật, đồng bộ icon và dự phòng trong kho, cửa hàng, HUD. Gắn theo từng xương R15, giữ màu da, đồ 2D và tóc phù hợp. Kiểm nguồn sinh, cả hai place, ngắm, Inspect, góc sát tường, nhiều người và giả lập điện thoại. Giữ nguyên dữ liệu kho và cân bằng. Không tự merge hay publish.

**Kết quả 02/01/2027** · [PR 203](https://github.com/thanhtuanfptse05/extraction-game/pull/203) · [12 bộ trong Studio](bang-chung/GD4-giap-mu/qs16/index.html) · [Kiểm tra, phạm vi quyền và giới hạn](bang-chung/GD4-giap-mu/qs16/README.md). Tuán “Cho Extraction Dev và tài khoản thử MCG_LTB, không công khai”. Đã gắn vào cả hai place, kiểm kho giả, rương, cửa hàng, HUD, góc nhìn, hồi sinh và hai máy khách. Chưa publish. Các mục dưới ghi lịch sử theo từng mốc.

**QS15 · Đã duyệt theo mẫu QS13 và kết quả QS14** · 01/01/2027. Tuán “oke làm đi, giữ nguyên kiểu dáng đã chốt, xử lý răng cưa của giáp với mũ và cả cái lỗi camera khi đứng sát tường nữa, rồi cho tôi xem ảnh so sánh trước và sau khi sửa trong game”. Phạm vi bổ sung gồm độ cong, cạnh vát và chuyển màu theo từng vật liệu trong bộ sinh hiện có, `CameraController`, cấu hình chuyển mờ của `Movement`, kiểm tự động và ảnh Play. Giữ dáng, màu, hai lớp vai, tấm liền, khớp R15, không đổi va chạm, góc ngắm hay thiết lập đồ họa người chơi. Đối chiếu QS14 cùng camera, tư thế, mức 03 và 21. P1 đã kiểm nhánh giáp, tệp thử tách lưu, phiên khác làm nội dung khác.

**Bằng chứng QS15** · [Kéo so 10 cặp ảnh Play](bang-chung/GD4-giap-mu/qs15/index.html) · [Kết quả và giới hạn](bang-chung/GD4-giap-mu/qs15/README.md). Base PC đã qua kiểm đổi bộ khi ngắm, sát tường và Inspect. Đã duyệt ở QS16.

- **Mã task** GD4-giap-mu · [Brief và bảng 24 món](../tasks/GD4-giap-mu.md)
- **Người làm** Codex giữ số đo, thiết kế, dựng và kiểm. Tuán duyệt.
- **Trạng thái** Đã duyệt làm thử cặp cấp 3 theo [mẫu D-200](../design/model/quan-su-12-bo/bo-1.png), [khung đã có](../design/model/khung-giap-mu.md) và [nghiên cứu R15](../design/model/giap-mu-r15.md). D-201 giữ màu da, quần áo 2D và tóc khi không vướng. [Bảng đo cho lần thử](../design/model/cap-3-phan-tich.md).
- **Lời giao đợt thử 01/01/2027** “oke làm thử model giáp và mũ cấp 3 cả nhẹ và nặng trước đi, rồi mặc lên nhân vật trong game để tôi xem”. Giới hạn trong bản dựng Studio cục bộ có khóa lưu, đặt model lên nhân vật và chụp đối chiếu. Chưa nghiệm thu hình 3D hoặc cho thay bản phát hành. Không tải tài nguyên lên Roblox.
- **Nhánh** `codex/tiep-quan-gd4-giap-mu` cập nhật từ `main` tại `9abcf222`.
- **Đã duyệt thử tiếp** · “oke thế làm cái test trước rồi nâng cấp tay inspect. rồi là nếu ổn thì tạo đủ full model giáp và icon 2D của giáp theo phong cách game.” Kiểm bộ cấp 3 và Inspect súng, giữ tay hình khối nhưng tách cánh tay, cẳng tay và bàn tay theo đề xuất Tuán đồng ý. Kiểm lại trước khi làm đủ 24 món từ mẫu đã duyệt. Phạm vi bổ sung gồm `src/Client/InspectHands.luau`, `src/Client/Gun/InspectArms.luau`, `src/Client/Gun/GunMotion.luau`, `src/Client/Controllers/GunAnimController.luau`, `tools/anim/`, `tools/models/giap/`, các bài kiểm, bằng chứng, GLB và icon bản mới. Không thay luật chơi, không sửa nhánh súng hai ô, không publish.

**Đợt QS8** · D-202 duyệt thử tiếp và dựng đủ bộ theo [phân tích](../design/model/quan-su-phan-tich.md). [Xem kết quả trong Studio, icon và hướng dẫn](bang-chung/GD4-giap-mu/QS8.md). Chờ xem bản 3D.

**QS9 · Sửa theo phản hồi của Tuán** · Tiếp tục theo phiếu và mẫu D-200, D-202. Giữ 12 dáng trang bị, sửa ảnh sang 2D chính diện ngang, nét viền hoạt hình, đối chiếu chất liệu với game. Sửa lại tư thế tay ở điểm tiếp xúc, cổ tay và khuỷu, xem lại ảnh giữa clip ngoài bài đo tự động. Giữ thay đổi trong bản cục bộ.

**QS10 · D-203** · Tuán đã xem [cấp 3](bang-chung/GD4-giap-mu/qs9-chat-lieu-3.png) và [cấp 7](bang-chung/GD4-giap-mu/qs9-chat-lieu-7-nghieng.png) trong Play và chọn “A · Sơn lì sạch”. Áp cho 12 bộ ở bản thử. [Ảnh, kiểm tra và cách xem](bang-chung/GD4-giap-mu/QS10.md). Chờ xem lại icon, tay và trang bị trong game trước khi nối vào kho.

**QS11 · Sửa độ nét và độ giống mẫu** · Theo phản hồi “nhìn nó bị pixel rồi là mờ đi các loại” và “nhìn nó ko giống với ảnh mẫu cho lắm”. Tiếp tục theo mẫu D-200 và sơn lì A. Rà lại chốt dây vai, tấm ngực, lớp vai, độ cong mũ kính, độ nét khi xem icon ở cỡ thật. Giữ khung R15, mốc gắn, bộ mã và các cấp như đã duyệt.

**QS12 · [Đối chiếu và kết quả](bang-chung/GD4-giap-mu/QS12.md)** · Đã sửa góc vai cấn tay áo ở QS11, tăng độ nét bản đồ màu và icon, khôi phục chốt quai cùng chi tiết theo mẫu. Chờ Tuán xem.

**Dọn sau mỗi lần thử** · Tuán nhắc “làm xong phải xóa các file xbrl dư thừa các thứ chứ.” Sau khi kiểm được cả Base và Raid của bản mới, dọn các bản thử cũ do phiên giáp tạo, các bản sao kiểm tra và tệp xuất trùng. Giữ nguồn, đầu vào dựng, ảnh đối chiếu và bộ thử hiện hành. Chỉ dọn khóa khi đã xác nhận phiên Studio tương ứng đã đóng. Đường dẫn bản cũ trong các báo cáo là mốc lịch sử. Hiện dùng QS15. Sau khi dọn còn hai bản thử QS15 cùng hai đầu vào `QA16B-Local.rbxl` và `ExtractionGame.rbxl` mà `preview.luau` đọc. `ExtractionGame-Base.rbxl` do `tools/base16/build` xuất kèm trong nhánh giáp đã được chuyển vào Thùng rác.

**QS14 · Đã duyệt theo bản phân tích và bảng QS13** · 01/01/2027. Tuán “oke làm model đi” sau [bảng 24 món](../design/model/quan-su-2d-qs13/giap-hai-lop.png). Codex dựng và kiểm [12 bộ R15](../design/model/quan-su-phan-tich.md) theo [khung](../design/model/khung-giap-mu.md). Giữ 62 cụm, trần 4.000 tam giác/giáp, 2.700/mũ. Đo mặt trước, nhập lại GLB và thử trên bản Base cục bộ. Chưa nối kho, không thay dữ liệu, không tải lên Roblox. G0/G1 và P1 đạt. Đã đối chiếu nhánh, nguồn QS12, Python, Lune, Blender và các bài L-20261223-workflow-{474f,7d0c,0d39,d114,870b,fb9a,4fc1}, L-20261223-model-{bb0c,76a6,9639,8ad8,2894}.

**QS14 · Kiểm góc nhìn** · Tuán “tạm ổn, rà lại xem nó có bị, vỡ nét, các thứ khi chơi game không, nhìn từ góc thứ 3, thứ nhất các loại”. Dùng bản thử Base đã duyệt, kho giả và góc chơi thực để kiểm đứng, chạy, ngắm và Inspect. Đối chiếu ảnh cận và từ xa. Phạm vi là kiểm hình, không nghiệm thu phát hành. Bài học L-20261223-test-{3b5a,749b,e358} và L-20261231-test-{744e,a69f,d3ff}.

[Kết quả góc nhìn](bang-chung/GD4-giap-mu/QS14-goc-nhin.md) · Kiểm bổ sung đã phát hiện và sửa lỗi đổi đồ giữa lúc ngắm trong client phòng thử. 12/12 bộ đạt sau mở lại Base. Còn P2 camera sát tường. P6 đã khôi phục đồ họa tự động và trạng thái Edit.

[QS14 · Ảnh và phím thử](bang-chung/GD4-giap-mu/QS14.md) · Đã kiểm 24 GLB và 24 icon, 12/12 bộ trên R15 trong Base, Inspect M4A1 và tệp Raid. 942/942 bài đạt. P6 đã trở về Edit và dọn hai tệp QS12. G3 chờ Tuán duyệt hình 3D.

**QS13 · Phác thảo 2D, đã duyệt trước QS14.** Tuán yêu cầu “nhìn từ 2D này thì sẽ thấy ta đang thiết kế các cấp độ giáp chưa được phù hợp và hợp lý cho lắm, thử sửa lại bản 2D này trước đi”. Codex phụ trách bản so 12 cặp giáp và mũ, đối chiếu với ảnh gửi kèm ở cỡ lớn và ô 62 px. Giữ nguyên QS12, model, icon xuất, dữ liệu và Studio. P1 đạt cho bản vẽ cục bộ. Đã đọc L-20261223-workflow-{474f,7d0c,0d39,d114,870b,fb9a,4fc1} và L-20261223-ui-{f82d,a344,effc,352c,63da,76fc}.

**[QS13 · Vai hai lớp và ngực liền](../design/model/quan-su-2d-qs13/so-cap-7.png)** · [Mẫu cấp 7](../design/model/quan-su-2d-qs13/mau-cap-7.png) · [Bản thử](../design/model/quan-su-2d-qs13/cap-7.png) · [Giáp thân](../design/model/quan-su-2d-qs13/giap-than.png) · [Ô 62 px](../design/model/quan-su-2d-qs13/giap-than-62.png) · [24 món](../design/model/quan-su-2d-qs13/giap-hai-lop.png) · [So từng bộ](../design/model/quan-su-2d-qs13/index.html). Tuán “cái tôi thích nhất là cái tấm giáp ngực ở giữa của nó ko có gì kiểu như là 1 tấm toàn vẹn ý, chứ đừng cho thêm chi tiết gì vào đấy” (D-205).

- GT8, GT10 và GT12 còn hai tấm mỗi vai. GT11, GT12 lấy đúng thân từ mẫu thu về đáy ngắn, viền vàng liên tục, giữ vân chéo mờ. Đề xuất thêm hai rãnh ngắn ở khóa sườn và hai nửa khóa đai. Chưa duyệt chi tiết khóa hoặc thay đổi tài sản trong game.
- So RGB với mẫu Tuán chọn, cả hai vùng ngực thay đổi 0 điểm ảnh trên bảng 24 món và ảnh cận cảnh. So với bảng trước, giữ nguyên 12 mũ và tám giáp khác. Kiểm Chromium ở 390 và 1504 px, đủ 24 tổ hợp gồm bốn chế độ và ba cỡ. Chỉ kiểm bản vẽ 2D.

**[Bản trước · Phân biệt cấp bằng thân giáp](../design/model/quan-su-2d-qs13/giap-than-3-7.png)** · [So giáp thân](../design/model/quan-su-2d-qs13/giap-than-cu.png). Tuán “giáp cấp 3 thì cái thân giáp trông vip hơn giáp cấp 4, rồi là cấp 5 thì nhìn kiểu vip, đẳng cấp hơn cấp 6”, “mũ thì được rồi”.

- Bản đề xuất giữ cấp 5 làm mốc. Cấp 3 dùng tấm cát đơn giản. Cấp 4 giữ mặt bát giác, thêm viền thép xanh, vạch xanh nhạt, chốt và rãnh. Cấp 6 chuyển sang khung bạc ôm lõi xám với chốt đỏ và khóa đai riêng. Cấp 7 có mặt đen vân chéo, chốt, viền và khóa vàng. Chưa duyệt đổi model hay icon xuất.
- Đối chiếu RGB cả 24 món với bảng trước và ảnh đề xuất. Giữ nguyên 12 mũ và 4 giáp thuộc cấp 1, 2 và 5. Hai biến thể mỗi cấp 3, 4, 6 và 7 lấy từ bản vẽ mới. Kiểm trang xem bằng Chromium ở 390 và 1504 px, đạt 24 tổ hợp gồm bốn chế độ và ba cỡ. Chưa thử thay đổi này trong Studio.

**[Bản trước · Nới ngực cấp 4](../design/model/quan-su-2d-qs13/giap-7-cap.png)** · [So hai bản cấp 4](../design/model/quan-su-2d-qs13/so-cap-4.png). Tuán “giáp cấp 4 bỏ dây đi xong nhìn nó trống quá, chỉnh lại cái tấm giáp ngực to ra một chút, rồi cho tôi xem lại full 7 cấp đi”. Chỉ nới bề ngang và tăng nhẹ chiều cao tấm bát giác của GT5 và GT6. Kiểm RGB cho thấy 0 điểm ảnh thay đổi ngoài hai vùng ngực so với bản bỏ dây. Đã kiểm 24 tổ hợp xem trong Chromium. Chưa thay icon xuất hoặc model.

**[Xem QS13 và so từng bộ](../design/model/quan-su-2d-qs13/index.html)** · [Bản Tuán chỉ định](../design/model/quan-su-2d-qs13/ban-chon.png) · [Bản trước khi nới ngực](../design/model/quan-su-2d-qs13/chi-tiet.png) · [So ba giáp](../design/model/quan-su-2d-qs13/ba-giap.png) · [Mô tả dựng hình](../design/model/quan-su-2d-qs13/prompt.md).

- Tuán “sửa lại cái bản kiểu này này, nhưng sửa các chi tiết cơ mà”. Dùng đúng ảnh 1024 × 1536 Tuán gửi sau cùng. Bỏ dây nâu chéo cùng khóa ở GT2, hai dây dọc cùng khóa phụ ở GT5 và GT6 theo D-204. Giữ đai dưới và tấm ngực bát giác. Không dùng bản thay toàn bộ dáng áo.
- So [ô 62 px căn theo cạnh dài](../design/model/quan-su-2d-qs13/o-62-cu.png) và [cân chiều cao thân](../design/model/quan-su-2d-qs13/o-62.png) trên trang xem. Chưa đổi tỷ lệ xuất.
- Kiểm RGB giữa ảnh gửi và bảng sửa cho thấy 0 điểm ảnh thay đổi ngoài vùng ba giáp. Đã thử 24 tổ hợp trên Chromium, gồm bốn chế độ xem, ba cỡ và hai chiều rộng 390 và 1504 px. G1 chờ duyệt. Giao diện Roblox, Play, máy thật và đóng gói icon ngoài phạm vi.

## Quân sự tác chiến · 7 cấp, 12 bộ

**Ảnh đã duyệt** · [Mặt trước](../design/model/quan-su-kinh-mu/da-duyet-truoc.png) · [Sau lưng](../design/model/quan-su-kinh-mu/da-duyet-sau.png)

[Bảng so sánh 12 bộ](../design/model/quan-su-kinh-mu/index.html) · [Bản trước D-197](../design/model/quan-su-chinh-chi-tiet/index.html) · [Mẫu gốc D-195](../design/model/quan-su-12-bo/index.html)

Bảng mở ở **Mũ mới**. Chọn **Mũ trước** để so với [mẫu D-198](../design/model/quan-su-kinh-mu/mu-6.png). Chọn một bộ để xem cả hai mặt. Bản mở độc lập ở `build/quan-su-mu-6/Giap-7-cap.html`. Cùng thư mục có `So-mu-nhe.png` và `So-mu-nang.png` đặt hai mẫu cạnh cấp 7.

| Cấp | Giáp và mũ | Phạm vi |
|---|---|---|
| 1 · Tân binh | GT1 / MU1 | Dùng lại tấm ô liu lớn có hai gân ngang ở cả ngực và lưng. Giữ mũ thép. |
| 2 · Trinh sát rừng | GT2 / MU2 | Giữ mẫu gốc có đai chéo và bộ đàm. |
| 3 · Bộ binh sa mạc | GT3–4 / MU3–4 | Giữ giáp cát hai khe, kính gác trán và vai hai lớp ở bản nặng. |
| 4 · Lính thủy đánh bộ | GT5–6 / MU5–6 | Khôi phục cặp gốc, gồm dây vai với hai cặp khóa bạc, nẹp xanh hai bên eo và đai đen khóa chữ nhật. Bụng dưới phẳng ở bản nhẹ, xếp lớp ở bản nặng. |
| 5 · Xung kích (tên đề xuất) | GT7–8 / MU7–8 | Kính một tấm xanh khói liền dưới vành mũ như cấp 4. Giữ khăn che mặt, giáp có sống giữa và bản nặng có bảo vệ vai, cổ và má. |
| 6 · Chống khủng bố | GT9–10 / MU9–10 | Hai gân dọc trên vỏ xám đậm, ốp bạc hai khe ở trán và gáy, chốt đỏ hai bên. Giữ kính khói, khăn che mặt bản nhẹ và giáp hàm bản nặng. |
| 7 · Đặc chủng | GT11–12 / MU11–12 | Giữ mũ đen có gá trán, kính vàng và giáp carbon viền đồng của bản gốc. |

Bảng dùng ảnh gốc cho cấp 1–4 và 7. Ở cấp 5 chỉ thay [vùng kính phía trước](../design/model/quan-su-kinh-mu/kinh-5.png) trên bộ xanh lục của D-197. Ở cấp 6 chỉ thay [phần mũ trước và sau](../design/model/quan-su-kinh-mu/mu-6-hai-gan.png).

Tấm che bụng chiếm vị trí túi cũ. Túi ngực là món riêng. Chỉ dùng màu phối và chi tiết hình khối, không dùng họa tiết ngụy trang. Khi chuyển sang 3D phải đo lại vị trí và độ dày trên nhân vật. Ảnh 2D chưa chứng minh độ vừa người.

## Mục tiêu

Nhìn từ sau lưng vẫn phân biệt được nhẹ và nặng khi đeo balo. Mặc giáp, đội mũ hoặc phối hai cấp khác nhau đều hiện đúng món đã chọn. Icon khớp hình dáng và màu khi mặc.

## Sẽ làm

1. Dùng hình đã duyệt của GT3, MU3, GT4, MU4 và bảng đo trong nhóm giáp có sẵn. Thử trước trong bản sao Studio. Sau bài thử, chuyển sang dựng đủ các cấp theo D-202.
2. Thử cặp đầu trong Base và Raid. Giáp thân bám thân trên, hai vai nặng đi theo cánh tay trên, mũ đi theo đầu. Ẩn phần lưng rời khi mang balo. Kiểm cả lúc ngắm và đổi súng.
3. Khi mẫu đạt, mở rộng thiết kế đủ 12 giáp và 12 mũ theo [khung nhóm](../design/model/khung-giap-mu.md). Trần TẠM cho thân và viền lần lượt là 4.000 và 3.800 tam giác mỗi giáp, 2.700 và 2.500 mỗi mũ. Giữ hai bản cùng cấp cùng màu.
4. Chụp từ mẫu mới theo [khung icon](../design/model/khung-icon.md). PNG trong suốt 512 × 512, không chữ, kiểm thu nhỏ 62 px trên nền sáng và tối. Kiểm đủ cỡ 208, 96, 64, 25 px trong kho, ô mặc, quầy, kéo thả và hai khay giao dịch.

## Không làm trong task này

Giữ ID vật phẩm, chỉ số, giá, kỹ năng, luật vùng trúng đạn, dữ liệu người chơi và bố cục UI. Ngoại hình người chơi theo D-201. Không đổi vật phẩm balo, túi ngực, súng và bộ sửa. Không tải tài nguyên lên Roblox hay publish khi chưa được giao riêng.

## File sẽ sửa

- Hồ sơ và bản vẽ tại `docs/tasks/GD4-giap-mu.md`, `docs/demos/GD4-giap-mu.md`, `docs/design/model/`, `docs/design/nhat-ky-quyet-dinh.md`, `docs/design/thiet-ke-hop-nhat.md`, `docs/TIEN-DO.md`.
- Sau duyệt, phạm vi dự kiến gồm `tools/models/`, `tools/icons/`, `tools/economy/xuat-item-dot-2.py`, `assets/source/giap-mu/`, `assets/export/icons/giap-mu/` và meta giáp, mũ trong `assets/export/`. Giữ bản gốc để đối chiếu.
- Đường gắn và icon trong `src/Shared/Data/ItemGroups/CatalogGD4.luau`, `src/Shared/Models/`, `src/Shared/Util/GearVisual.luau`, `src/Shared/Config/GearVisual.luau`, `src/Server/Services/GearVisualService.luau`, `src/Server/Services/ModelService.luau`, `src/Client/UI/` và `tests/`. Sinh lại dữ liệu từ nguồn, không sửa tay IconPixels.

## Cách xem

[Ảnh trong Base và cách mở QS8](bang-chung/GD4-giap-mu/QS8.md) · [Bản thử đầu A5](bang-chung/GD4-giap-mu/README.md).

## Bằng chứng đính trong PR

Ảnh render 4 góc với góc trên xuống đặt đầu, ảnh cạnh bản duyệt, ảnh mặc trong Studio, bảng đối chiếu 24 món và danh mục hiện có, kết quả kiểm model, test, hai bản dựng và CI. Ghi riêng giả lập và máy thật.

## Giả thuyết cần thử

Ở góc nhìn sau vai, người chơi có nhận ra bản nặng qua vai và mũ khi balo che lưng, kể cả khi không thấy màu cấp?

## Tiêu chí đạt

- [ ] Cấp 1 và 2 mỗi cấp một bộ. Cả 5 cặp cấp 3–7 phân biệt được nhẹ và nặng ở cả hai góc. 24/24 món trỏ đúng hình và icon khi triển khai.
- [ ] Thử các cỡ người, đầu, tóc dài, phụ kiện và trang phục nhiều lớp. Mũ không xuyên tóc. Kiểm lại khi phụ kiện tải muộn, khi tháo và khi hồi sinh.
- [ ] Không còn khối xám khi tài nguyên đã tải. Không nhân đôi hoặc để sót mảnh sau tháo, đổi, hồi sinh. Vai, đầu và lưng theo đúng chuyển động.
- [ ] Thử có và không có balo, kiểm súng sau lưng và khi ngắm. Không che tâm ngắm, không đổi va chạm hoặc kết quả sát thương.
- [ ] Icon không cắt mép, không lẫn hai biến thể. Đổi English và tiếng Việt không tràn chữ, không thêm chữ viết cứng.
- [ ] Output Studio không có dòng đỏ. Các lệnh kiểm và CI đạt.

## Mốc thử A5

01/01/2027 · Đã duyệt 2D và thử mặc cấp 3 cục bộ. [Kết quả](bang-chung/GD4-giap-mu/README.md) ghi các giới hạn, gồm lỗi TexturePack 429 của Studio. Đã kiểm 9 tổ hợp trong Base. Chưa sửa code phát hành, kho, icon và 14 mã model dùng chung. Đã đọc bài học model L-20261223-model-bb0c, 76a6, 9639, 8ad8, 2894 và UI L-20261231-ui-4a53, 7a4c, 5e22.

## Bước kế tiếp

Theo D-202, bản thử QS8 đã có cả 12 bộ và icon riêng. Chờ duyệt hình mặc thử. Cần kiểm tiếp phần đệm gáy, avatar, tóc, balo, súng và camera trong hai place trước khi đưa vào đường trang bị thật.
