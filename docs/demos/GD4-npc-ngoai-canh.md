# Phiếu demo GD4-NPC-NGOẠI-CẢNH: dân cư, lính gác, người bán trang trí ở căn cứ

- **Mã task:** GD4-NPC-NGOAI-CANH
- **Người làm:** Claude
- **Nhánh:** `claude/project-thread-5oxwe0`
- **Bản thiết kế đã duyệt:** [20 kiểu lính và người làm việc](../design/model/npc-ngoai-canh.png), [10 kiểu dân cư](../design/model/npc-dan-cu.png), [khung NPC](../design/model/khung-npc.md)
- **Trạng thái:** Đã duyệt hình, số người và tuyến đi (Tuán chọn “Duyệt hết” trên thẻ, 02/01/2027, 10:48; D-217). Chỗ đứng đúng từng stud trên bản 2D: đã gửi, Tuán góp ý lúc nào cũng được vì dời người chỉ là đổi số. Phần code làm tiếp trong lúc chờ.

## Mục tiêu
Căn cứ có người ở thật: gia đình, người bán hàng, lính gác, và một số người đi lại, cả ngoài trời lẫn trong hầm.

## Sẽ làm
**Bước 1, đã xong trên nhánh này**
- 30 kiểu người (n12 đến n41), sáu kiểu có thêm bản đổi màu, tổng 36 model. Mỗi model tối đa 4.800 tam giác thân và 4.400 tam giác viền, một ảnh màu 512.
- Động tác đứng cho 30 kiểu. 13 kiểu có bước đi, tách hai chân.
- 161 người: 138 đứng và 23 đi trên 15 tuyến. Chỗ đứng và tuyến đo bằng lưới đi lại 0,5 stud của căn cứ 16B, gồm cả hai tầng hầm.
- Trang 2D xem từng người và người đi lại theo đúng tốc độ.

**Bước 2, code đã viết và đã thử Studio một lượt (kết quả ở dưới)**
- Nạp model và đặt người trong căn cứ. Máy tính hiện tối đa 40 người trong 150 stud; điện thoại hoặc đồ họa thấp tối đa 16 người trong 80 stud (TẠM).
- Người đi lại tính theo giờ server nên mọi máy thấy họ ở cùng một chỗ.
- Kiểu nào không nạp được model thì kiểu đó không hiện, game chạy như cũ.
- Đã tải 36 model lên Roblox, cả 36 được duyệt, và cấp quyền Use cho game Dev và tài khoản Studio (Tuán, 02/01/2027, 11:19: “đồng ý tải và cấp quyền 36 NPC”).
- Thử Studio trên bản sao căn cứ, rồi PR.

## Không làm trong task này
- Phím F, hội thoại, nhiệm vụ cho nhóm này. Họ chỉ để căn cứ đông vui.
- Lính địch và sinh vật trong trận.
- Người chơi không va vào người đi lại (TẠM, chờ thử ở bước 2).

## File sẽ sửa
- `tools/models/npc/`, `tools/models/bac7/khoi7.py`, `assets/export/npc/`
- `tools/ban-2d/nguoi_luoi.py`, `xep_nguoi.py`, `trang_nguoi.py`, `trang_nguoi.html`; `docs/design/map-moi/ban-2d/nguoi-can-cu.json`
- `src/Shared/Config/NpcCrowd.luau`, `src/Shared/Util/NpcWalk.luau`, `src/Shared/Data/NpcCrowdPlaces.luau`, `src/Shared/Models/NpcCrowdParts.luau`
- `src/Client/Controllers/NpcCrowdController.luau`, `NpcController.luau` (dùng chung khung khớp), `src/Shared/Util/NpcRig.luau`, `NpcCrowdPick.luau`, `src/Server/Services/NpcModelService.luau`
- `tests/NpcCrowd.spec.luau`, tài liệu thiết kế

## Cách xem (Tuán tự làm)
1. Mở trang 2D trong lời nhắn của thread. Kéo và phóng to vào chợ, xóm dân cư, khu chỉ huy, hầm.
2. Nhìn các chấm cam đi theo đường nét đứt. Đổi sang tầng trên của hầm.
3. Bấm vào một người để xem đó là ai. Chỗ nào sai thì nhắn tên khu và người cần dời.

## Kết quả đo trên bản 2D
| Việc kiểm | Kết quả |
|---|---|
| Khoảng trống quanh người đứng hẹp nhất | 1,0 stud |
| Hai người đứng gần nhau nhất | hơn 2,4 stud |
| Tuyến đi bị vật chắn | 0/15 |
| Chỗ hẹp nhất trên tuyến | 1,5 stud, hành lang tầng trên của hầm |
| Đông nhất trong bán kính 80 stud | 21 người, khoảng 135 nghìn tam giác |
| Đông nhất trong bán kính 120 stud | 38 người, khoảng 253 nghìn tam giác |

Giả định: lưới lấy từ dữ liệu bản 2D của căn cứ 16B, có tính bốn quầy đã dời của D-213. Hai dòng cuối tính người đi lại ở điểm đầu tuyến. Chưa đo trên điện thoại.

## Kết quả thử Studio, lượt 1 (02/01/2027)
Bản sao căn cứ 168 trên máy, code `3da44e06`, một người chơi, giao diện máy tính.

| Việc thử | Kết quả |
|---|---|
| Chỗ đứng và tuyến, 5.388 điểm đo | Không chỗ nào thiếu sàn; tuyến đi không chạm vật. Hai người đứng chạm nhẹ chân tháp và cột đèn: đã dời |
| Nạp 47 mẫu NPC | Đủ sau 42,5 giây. Không có lỗi script hay dòng đỏ của NPC. Có dòng đỏ tải gói vật liệu của súng, không do việc này |
| Số người hiện | Quảng trường và hầm 40, chợ 38, xóm 28, cửa khu chỉ huy 26, cổng Nam 17 |
| Ảnh gần | Màu đủ, chân chạm đất, mặt quay về phía đi |
| Chín người đi, 15 giây | Không nhảy cóc, đứng lại đúng chỗ nghỉ. Chân trượt khoảng 2 stud/giây: đã sửa bằng cách tính lại bước chân, test Lune đo được trượt bằng 0 khi đi đều |
| Đi xa rồi quay lại | 170 lần hiện, không lần nào ở gốc bản đồ, không chớp |
| 11 NPC có chức năng | Vẫn cử động, F mở được hai quầy đã thử |
| Khung hình ở chợ, 10 giây | 16,66 ms khi có 37 người, 16,67 ms khi tắt; cả hai chạm giới hạn 60 khung/giây nên chưa nói được về máy yếu |

Sau lượt này còn đổi: hai đứa trẻ chạy chậm lại từ 9 xuống 7 stud/giây, góc rẽ bo rộng hơn, bé gái chạy trong hầm mặc màu khác bé gái đứng gần.

**Chưa thử:** bước chân mới trong Studio, điện thoại, hai người chơi. Người bán nước ở chợ bị dãy chai trên quầy che gần hết, để lại vì đổi chỗ phải nhìn trong Studio.

## Sửa sau khi lên game (02/01/2027)
Căn cứ v176 đã có người ngoại cảnh. Tuán, 14:07: “đăng rồi đấy, xem còn gì sửa hết di”.

| Lỗi (P3) | Nguyên nhân | Cách sửa |
|---|---|---|
| Chân trượt nhẹ khi dừng hoặc rẽ | Lúc dừng chỉ thu nhỏ góc chân trong khi người vẫn đi; lúc rẽ bo góc thì người đi ít hơn số đo trên tuyến | Mỗi chặng vừa đủ số bước nên dừng đúng lúc hai chân đứng thẳng; bước chân tính theo quãng người đó thật sự đi |
| Lính tuần lún hoặc hở chân khoảng 0,2 stud | Mặt sàn chỉ dò ở giữa thân, mỗi 0,2 giây; trên dốc thì chân trước lún, chân sau hở | Dò trước và sau thân mỗi 0,2 stud, chân nghiêng theo dốc |
| Người ở xa hiện xám một lúc | Người hiện ra trước khi ảnh bề mặt tải xong | Tải xong ảnh của kiểu người đó rồi mới cho hiện, chờ tối đa 10 giây |

Thử Studio lượt 2, mã `e782539d`, bản sao căn cứ trên máy, một người chơi: nạp đủ 47 mẫu sau 15,6 giây; không dòng đỏ nào của NPC; không ai màu xám trong 8 ảnh ở bốn khu. Chân trụ trượt trung bình 0,04 stud/giây khi đi đều, 0,05 khi dừng hoặc lấy đà. Trên dốc tới 6,6 độ, chân lính tuần lệch mặt đất trung bình dưới 0,01 stud, nhiều nhất 0,19. Lượt này tìm ra ba chỗ nữa:

| Chỗ còn lỗi | Cách sửa |
|---|---|
| Người vừa hiện thiếu đầu hoặc tay khoảng 0,3 giây | Chưa sửa được, xem phân tích bên dưới |
| Chân trượt 1,17 stud/giây lúc quay đầu | Bàn chân trụ giữ nguyên chỗ đã đặt, chân nghiêng theo |
| Một khung hình mọi người đi cùng nhảy khoảng 2 stud khi giờ server được chỉnh | Đuổi dần theo giờ server, lệch quá 2 giây mới nhận ngay |

Lượt 3, mã `bb10016e`: trượt khi rẽ và quay đầu còn trung bình 0,09 stud/giây. Tính toán mỗi khung hình khi có 40 người: trung bình 1,16 ms trên máy tính. Sửa thêm: đứng nghỉ thì hai chân thu về thẳng, lúc xoay hai chân không chồng nhau.

Lượt 4, mã `6cf00b83`: đứng nghỉ chân thẳng, hai chân không chồng nhau khi quay đầu; đổi lại trượt khi rẽ là 0,17 stud/giây. Không dòng đỏ nào của NPC.

**Phân tích lỗi thiếu mảnh lúc hiện ra (P3, còn mở).** Thấy rõ nhất ở lần Play đầu sau khi mở Studio: hai lính gác cửa hầm trắng xám hoặc thiếu mảnh dưới nửa giây, rồi đủ.

- Ảnh bề mặt và lưới đã tải xong trước khi người hiện ra, nên đây là lúc Roblox dựng hình lần đầu, không phải lúc tải (suy luận từ các lượt thử, chưa đo trực tiếp được).
- Dựng sâu dưới đất 0,6 giây: không đủ, có lẽ vì vật ngoài khung nhìn không được dựng.
- Nằm trong khung nhìn gần như trong suốt rồi hiện rõ dần: vẫn trắng xám ở lần vào đầu, và nhiều người đen đi một thoáng lúc hiện dần. Có lẽ vật trong suốt và vật đặc được dựng riêng. Đã gỡ; bản sau khi gỡ chưa chạy lại trong Studio.
- Cách còn lại, chưa thử: giữ màn chờ tới khi người ở gần đã dựng xong. Đổi lại người chơi chờ lâu hơn lúc vào căn cứ.

Chấp nhận: chân là một khối cứng, không có gối và cổ chân, nên lúc bước dài mũi hoặc gót lún khoảng 0,2 stud.

## Giả thuyết cần thử
Người mới vào căn cứ thấy nơi này có người sống, và vẫn phân biệt được người trang trí với NPC có phím F.

## Tiêu chí đạt
- [ ] Không ai đứng trong tường, chắn cửa, chắn quầy hay quay lưng ra lối đi
- [ ] Người đi không xuyên vật, không trượt chân, không quay ngoắt
- [ ] Mọi người chơi trong cùng máy chủ thấy người đi ở cùng một chỗ
- [ ] Điện thoại không tụt khung hình rõ rệt ở chợ
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh
