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

**Bước 2, code đã viết, chưa chạy trong Studio**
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

## Giả thuyết cần thử
Người mới vào căn cứ thấy nơi này có người sống, và vẫn phân biệt được người trang trí với NPC có phím F.

## Tiêu chí đạt
- [ ] Không ai đứng trong tường, chắn cửa, chắn quầy hay quay lưng ra lối đi
- [ ] Người đi không xuyên vật, không trượt chân, không quay ngoắt
- [ ] Mọi người chơi trong cùng máy chủ thấy người đi ở cùng một chỗ
- [ ] Điện thoại không tụt khung hình rõ rệt ở chợ
- [ ] Output Studio không có dòng đỏ
- [ ] CI xanh
