# GĐ4 · Giáp và mũ trên nhân vật

**QS17** · [Phiếu bổ sung](../demos/GD4-giap-mu.md) và D-210. Đường tải của ModelService và GunModelService, dữ liệu vật liệu, kiểm tra tải phía máy khách, công cụ dựng và thử. Không đổi thiết kế, chỉ số hay phần hoạt ảnh do nhánh khác giữ.

**Kết quả QS17** · [8 cặp ảnh PBR và dự phòng](../demos/bang-chung/GD4-giap-mu/qs17/index.html) · [Số đo và giới hạn](../demos/bang-chung/GD4-giap-mu/qs17/README.md). Kiểm cả hai place, 974/974 bài đạt. D-210 thay quy định tự merge riêng PR 203 khi kiểm đạt. Các mốc dưới thuộc lịch sử.

**QS16 · Đã duyệt QS15 và tích hợp** · D-208, 01/01/2027. Tuán “duyệt, làm hết đi.” và “Cho tải tài nguyên QS15 lên Roblox, chưa publish game”. Đổi 14 model dùng chung thành 24 biến thể trong đường trang bị thật, đồng bộ icon và dự phòng trong kho, cửa hàng, HUD. Gắn theo từng xương R15, giữ màu da, đồ 2D và tóc phù hợp. Kiểm nguồn sinh, cả hai place, ngắm, Inspect, góc sát tường, nhiều người và giả lập điện thoại. Giữ nguyên dữ liệu kho và cân bằng. Không tự merge hay publish.

**Kết quả 02/01/2027** · [12 bộ trong Studio](../demos/bang-chung/GD4-giap-mu/qs16/index.html) · [Kiểm tra, phạm vi quyền và giới hạn](../demos/bang-chung/GD4-giap-mu/qs16/README.md). Tuán “Cho Extraction Dev và tài khoản thử MCG_LTB, không công khai”. Đã gắn vào cả hai place, kiểm kho giả, rương, cửa hàng, HUD, góc nhìn, hồi sinh và hai máy khách. Chưa publish. Các mục dưới ghi lịch sử theo từng mốc.

**QS15** · Bổ sung theo lời duyệt trong [phiếu](../demos/GD4-giap-mu.md). Giữ mẫu QS13, giảm răng cưa và sửa camera sát tường trên nhánh giáp. Đo lại trên Base, kiểm tệp Raid và so ảnh Play QS14 với QS15. [Xem kết quả và ảnh kiểm QS15](../demos/bang-chung/GD4-giap-mu/qs15/README.md).

- **Giao cho** Codex, nhánh `codex/tiep-quan-gd4-giap-mu`, cập nhật từ `main` tại `9abcf222`.
- **Phụ thuộc** [phiếu duyệt](../demos/GD4-giap-mu.md), D-115, D-116, D-119, D-195 đến D-203 và quy tắc icon trang bị. [Đã thử mặc cấp 3 trong Base](../demos/bang-chung/GD4-giap-mu/README.md).
- **Lời Tuán, 01/01/2027** “giờ tôi cần sửa lại giáp, mũ để chúng khi mặc vào trong game thì model nhìn được, rồi là icon các thứ, nói chung là sửa lại toàn bộ giáp.”

**Đợt QS14** · D-206. Dựng GT1–12 và MU1–12 từ [QS13 đã duyệt](../design/model/quan-su-2d-qs13/giap-hai-lop.png), [bảng phân tích mới](../design/model/quan-su-phan-tich.md) và [khung R15](../design/model/khung-giap-mu.md). Hình mới được ưu tiên khi khác mô tả cũ bên dưới. Dùng thử cục bộ như QS12.

**Đợt QS10** · D-203 chốt vật liệu A sau khi xem ba phương án ở QS9. Đổi góc 24 icon sang chính diện ngang tầm và kiểm lại tay Inspect theo vị trí thực của khớp. [Ảnh và hướng dẫn thử](../demos/bang-chung/GD4-giap-mu/QS10.md).

**Đợt QS8** · D-202 cho làm đủ bộ theo [phân tích 12 bộ](../design/model/quan-su-phan-tich.md) sau thử với súng. Thay tay Inspect góc nhìn người cầm, cập nhật các mảnh tải muộn trong GunMotion và GunAnimController. [Kết quả, phím thử và phần chưa kiểm](../demos/bang-chung/GD4-giap-mu/QS8.md).

## Mục tiêu

Theo D-195 đến D-201, giữ nguyên cấp 1–4 và 7 theo [bảng 12 bộ gốc](../design/model/quan-su-12-bo/index.html), kể cả dây vai, đai và hai dáng giáp bụng cấp 4. Dùng bộ lính bắn súng cấp 5 với kính liền mũ như cấp 4. Mũ cấp 6 cần có chi tiết riêng để phân biệt với cấp 7, giữ cùng phong cách và ít phụ kiện hơn. Cấp 1–2 mỗi cấp một bộ, từ cấp 3 có bản nhẹ và nặng. Không dùng túi chứa, rằn ri hoặc đồ lặn. Tuán đã duyệt [mặt trước](../design/model/quan-su-kinh-mu/da-duyet-truoc.png) và [sau lưng](../design/model/quan-su-kinh-mu/da-duyet-sau.png). Xung kích là tên đề xuất. Không đổi luật chơi.

Theo D-201, dùng cùng dáng và cỡ trang bị cho mọi người. Giữ màu da, quần áo 2D và tóc nếu không vướng giáp sau khi tháo mũ. [Nghiên cứu khung R15 và điều kiện kiểm](../design/model/giap-mu-r15.md) gồm các điểm cần xử lý khi sinh nhân vật, gắn đồ và ngắm.

## Đọc trước

[Danh mục](../design/GD4/danh-muc/trang-bi.md) · [Khung giáp và mũ](../design/model/khung-giap-mu.md) · [Khung icon](../design/model/khung-icon.md) · [Nguồn 24 cặp mã và tệp](../../assets/export/icons/giap-mu/danh-muc.json) · [Cách nạp model cũ](../demos/GD1.7-dua-model-vao-game.md) · [Kiểm giáp đạn](../demos/GD4-tich-hop-02.05.md).

## Kết quả đối chiếu hệ thống hiện có

Ở [bộ sinh dữ liệu](../../tools/economy/xuat-item-dot-2.py#L204), bản nặng có ID vật phẩm riêng nhưng dùng model theo cấp. [Danh mục vật phẩm](../../src/Shared/Data/ItemGroups/CatalogGD4.luau) chuyển 24 ID thành 14 mã trong [danh mục model cũ](../../src/Shared/Models/Catalog.luau). Khi mặc, [GearVisualService](../../src/Server/Services/GearVisualService.luau) gọi [Spawner](../../src/Shared/Models/Spawner.luau) theo model đó. Không thể phân biệt hai dáng cùng cấp qua đường này. Chưa có kết quả Play về độ vừa người hay tải tài nguyên.

| Cấp | Bộ | Cặp giáp / mũ theo thứ tự | Hình đích |
|---|---|---|---|
| 1 | Tân binh | GT1 / MU1 | Q1 |
| 2 | Trinh sát rừng | GT2 / MU2 | Q2 |
| 3 | Bộ binh sa mạc | GT3 / MU3, GT4 / MU4 | Q3A, Q3B |
| 4 | Lính thủy đánh bộ | GT5 / MU5, GT6 / MU6 | Q4A, Q4B |
| 5 | Xung kích (tên trên mẫu mới) | GT7 / MU7, GT8 / MU8 | Q5A, Q5B |
| 6 | Chống khủng bố | GT9 / MU9, GT10 / MU10 | Q6A, Q6B |
| 7 | Đặc chủng | GT11 / MU11, GT12 / MU12 | Q7A, Q7B |

[Icons.itemKey](../../src/Shared/Models/Icons.luau#L145) đã tách A/B. Đã đọc đầu tệp của 24 GLB, kiểm 24 PNG 512 × 512, 24 khóa trong UploadedIcons và 96 khóa trong IconPixels. Chưa kết luận ảnh Roblox tải được hoặc mọi ô đều lấy đúng ảnh. Kiểm riêng đường dự phòng qua Spawner.icon.

## Thông số và các bước sau duyệt

1. Mặc thử cấp 3 theo [mẫu đã duyệt](../design/model/quan-su-12-bo/bo-1.png), [bảng phân tích](../design/model/cap-3-phan-tich.md) và khung hiện hành. Tuán đã giao làm thử cả nhẹ và nặng trên nhân vật.
2. Sau duyệt, thử Q3A và Q3B trên R15 khối. Kiểm vai khi nâng súng, mũ khi quay đầu và lưng khi đeo balo. Đo mesh, dùng thông số TẠM trong khung. Khi mẫu đạt, hoàn thiện hình cho 12 bộ và đối chiếu 24 món hiện có. Tách mã model từ nguồn sinh, giữ ID vật phẩm. Dùng đường nạp và thay đồ hiện có, kiểm cả trường hợp tài nguyên đến muộn. Đối chiếu từng cặp icon với hình mặc thật.
3. Kiểm ở Base và Raid theo phiếu. Dùng hồ sơ giả, không sửa kho người chơi. Nếu cần tải tài nguyên lên Roblox, tách bước đó và xin phép trước.

## File được sửa

**QS16** dùng đường trang bị trong game theo D-208. Hai nơi tạo nhân vật dùng chung `PlayerAppearance`. `GearVisualService`, `ModelService`, `Shape` và `Spawner` gắn đúng phiên bản theo mã đồ. Nguồn sinh đồng bộ danh mục, ảnh và các cỡ dự phòng. Xem [PR 203](https://github.com/thanhtuanfptse05/extraction-game/pull/203) và [kết quả trong hai place](../demos/bang-chung/GD4-giap-mu/qs16/README.md).

### Phạm vi thử trước QS16

Theo phạm vi trong [phiếu](../demos/GD4-giap-mu.md#file-sẽ-sửa). Đã duyệt làm thử GT3, GT4, MU3 và MU4 trong bản dựng cục bộ. Mã tạo nhân vật, gắn đồ và camera thử đặt ở `tools/models/giap/cap3/`, giữ nguyên đường nạp trang bị bản phát hành. Mở rộng theo D-202 tại `tools/models/giap/dong_bo/`, `assets/source/giap-mu/quan-su-v2/`, `assets/export/icons/giap-mu/quan-su-v2/`, mã tay và camera súng ghi trong phiếu.

## Tự kiểm tra và bằng chứng trong PR

Kiểm dữ liệu bằng các bài CatalogGD4, Models, GearVisual, SoldierGear, ItemIcons, ModelIcons và Armor. Chạy đủ lệnh trong [quy định dự án](../../AGENTS.md#trước-khi-mở-pr), gồm hai place và kiểm kiểu. Nếu xuất lại mesh, kiểm lưới, UV, số tam giác, điểm gắn, nhập lại bản xuất trong cảnh sạch. Gửi kết quả và ảnh theo phiếu.

## Dừng hỏi Tuán khi

Phiếu chưa duyệt, cần thay thiết kế, thêm phạm vi, tải tài nguyên lên Roblox, phát hiện P0/P1 hoặc sửa một lỗi hai lần chưa đạt.
