# Phiếu demo GĐ1.4: Trạng thái xấu và đồ y tế

- **Mã task:** GĐ1.4
- **Người làm:** Claude (luồng "GĐ1 trạng thái xấu và phần còn lại")
- **Nhánh:** `claude/gd1-trang-thai-xau` (đợt 1: phiếu và logic thuần). Phần nối vào game làm ở đợt 3, nhánh mới từ main.
- **Brief:** không có
- **Bản thiết kế đã duyệt:** HUD trạng thái xấu là bản vẽ 3 của phiếu GĐ1.6, chưa duyệt; chưa duyệt thì chưa dựng HUD. Đồ y tế dùng model có sẵn trong `assets/models/Model Game/medical` (Tuán cho dùng ngày 19/12), luồng "GĐ1 đưa model vào game" đưa vào.
- **Trạng thái:** Đã duyệt theo phiếu giai đoạn `docs/demos/GD1-vat-pham-chien-dau.md` (Tuán "Xác nhận" 19/12). Mức "đau" do đòn vừa gây ra: Tuán chọn ngày 19/12 (mục "Câu hỏi cho Tuán").
- **Bản thiết kế đã duyệt:** HUD trạng thái xấu theo bản vẽ GĐ1.6 bản 3 (`docs/design/GD1/GD1.6-3a-hud-pc.png`, `GD1.6-3b-hud-trang-thai.png`, `GD1.6-3c-hud-dien-thoai-en.png`), Tuán duyệt 19/12. Đồ y tế dùng model có sẵn trong `assets/models/Model Game/medical` (Tuán cho dùng ngày 19/12), luồng "GĐ1 đưa model vào game" đưa vào.
- **Trạng thái:** Đã duyệt theo phiếu giai đoạn `docs/demos/GD1-vat-pham-chien-dau.md` (Tuán "Xác nhận" 19/12). Một luật còn chờ Tuán: mức "đau" do đòn nào gây ra (mục "Câu hỏi cho Tuán").

## Mục tiêu
Trong trận, đòn xuyên giáp có thể gây chảy máu, gãy xương hoặc chấn thương; mỗi trạng thái có đúng hậu quả của thiết kế và chữa bằng đúng món. Trạng thái theo về căn cứ nhưng tạm dừng, chết thì xóa. Lính và quái dính cùng luật.

## Nguồn
[Bản thiết kế hợp nhất](https://claude.ai/artifact/DymEW1k3gDboSc5Dvu6bAo) mục 1 (gãy xương), mục 4 (kẻ địch dính trạng thái), mục 6 (sau khi chết), mục 11 phần 3; D-021, D-033, D-043, D-069. Phiếu giai đoạn GĐ1. Tệp chia việc GĐ1, mục 3.

## Luật của thiết kế (giữ nguyên)
- Ba trạng thái của tầng game: chảy máu (mất máu dần, không tự hết, không chữa thì chết); gãy xương (đi chậm, không chạy nhanh, không lăn né); chấn thương ba mức nặng dần: choáng (màn hình mờ hoặc rung, ngắm lệch trong một lúc), đau (mọi hành động tốn thể lực hơn tới khi dùng thuốc), vết thương nặng (máu tối đa giảm tới khi chữa).
- Đòn quyết định mức: đòn nhẹ gây choáng, đòn nặng gây thẳng vết thương nặng; trúng thêm không leo mức.
- Mỗi vũ khí và mỗi loại quái có đặc tính gây trạng thái theo tỉ lệ. Đòn bị giáp chặn không gây trạng thái; chỉ đòn xuyên giáp hoặc trúng người không giáp mới có tỉ lệ.
- Món rẻ chữa một trạng thái; món đắt chữa mọi trạng thái trong một lần dùng.
- Trạng thái theo về căn cứ; ở căn cứ mọi hậu quả tạm dừng, vào trận chạy lại. Chết thì xóa hết.
- Lính và quái dính trạng thái như người chơi; lính chảy máu thì mất máu tới chết vì không tự băng.

## Cách hiểu của Claude (thiết kế chưa nói; làm theo cách này trừ khi Tuán nói khác)
1. Choáng tự hết sau vài giây nên không có món chữa riêng; món chữa hết vẫn chữa được choáng.
2. Mỗi trạng thái chỉ có hoặc không, không cộng dồn: đang chảy máu mà dính thêm thì không mất máu nhanh hơn; dính lại choáng thì thời gian choáng tính lại từ đầu.
3. Ba mức chấn thương là ba trạng thái riêng, có thể có cùng lúc (ví dụ đau và vết thương nặng); thuốc giảm đau không chữa vết thương nặng.
4. Vũ khí có nhiều đặc tính thì mỗi đặc tính bốc thăm riêng, một đòn có thể gây hai trạng thái.
5. "Đòn nhẹ, đòn nặng" tính bằng sát thương sau giáp của đòn đó (đã gồm trúng đầu và cự ly).
6. Món y tế chữa khi dùng xong; bị ngắt giữa chừng thì không chữa (món đã trừ khi bắt đầu dùng, như luật dùng đồ tạm đang có).
7. Vết thương nặng hạ máu tối đa; máu đang có cao hơn mức mới thì hạ xuống bằng mức mới, không ai chết vì việc này. Chữa xong máu tối đa trở lại, máu đang có giữ nguyên.
8. Ở căn cứ choáng cũng dừng đếm, vào trận đếm tiếp.
9. Đau làm chạy nhanh và lăn né tốn thể lực hơn (dao không tốn thể lực, D-007).
10. Kẻ địch: gãy xương thì đi chậm, không chạy; choáng thì lính bắn lệch hơn; đau không có tác dụng vì kẻ địch không có thể lực.
11. Món chỉ chữa trạng thái (gạc, nẹp, thuốc giảm đau) mà người dùng không có trạng thái đó thì không dùng được, để khỏi phí món. Món có hồi máu hay chữa hết thì luôn dùng được.
12. Báo trạng thái mới ghi tên món rẻ nhất chữa riêng trạng thái đó (theo dữ liệu đồ y tế); choáng thì báo "tự hết sau vài giây".
13. Icon trạng thái là ký tự emoji tạm cho tới khi ảnh icon theo bản vẽ được tải lên Roblox (cần khóa tải lên của Tuán, cùng đợt với model); có ảnh thì điền mã vào `Config/StatusFx`, không sửa code.
14. Trên điện thoại cả bảng trạng thái (icon, máu, thể lực, đói khát, trọng lượng) lên góc trên trái, vì góc dưới trái là cần di chuyển; bản vẽ điện thoại chỉ vẽ icon, máu, thể lực.

## Sẽ làm
**Đợt 1 (PR này, không cần hợp đồng GĐ1.0):**
1. `Util/Status.luau`: logic thuần dùng chung cho người chơi và kẻ địch: bốc thăm trạng thái từ một đòn, mức chấn thương theo sát thương, thêm, chữa một, chữa hết, xóa khi chết, nhịp mất máu và đếm choáng, hậu quả trong trận và ở căn cứ, máu tối đa, gói để lưu hồ sơ và đọc lại (dữ liệu hỏng thì bỏ qua).
2. `Config/Status.luau`: thông số tạm ở bảng dưới, mỗi số ghi `-- TẠM (GĐ1)`.
3. `tests/Status.spec.luau`: 19 test.

**Đợt 3 (sau khi hợp đồng GĐ1.0 vào main và bản vẽ HUD được duyệt):**
4. `StatusService` (server, place trận; place căn cứ dùng `StatusBaseService` chỉ đọc hồ sơ và gửi icon): nghe `onHit(HitInfo)` của CombatService; bốc thăm theo đặc tính của đòn; mỗi 0,5 giây trừ máu chảy máu, đặt máu tối đa, ghi các hệ số lên nhân vật theo `Contracts/Attributes` (tốc độ, thể lực, độ lệch, được chạy nhanh, được lăn); gửi `StatusState` về máy người chơi. Kẻ địch dùng cùng service.
5. Đồ y tế: đăng ký `ItemUseService.registerUse` cho món có `cures` hoặc `cureAll` (móc `onDone` chỉ chạy khi dùng trọn thời gian); chữa khi dùng xong.
6. Theo về căn cứ: rút thì ghi vào hồ sơ (`DataService.setStatuses`, trường `statuses` của hồ sơ), vào trận thì đọc lại (`DataService.getStatuses`) rồi xóa bản trong hồ sơ (thoát giữa trận là chết nên hồ sơ không giữ trạng thái của trận đang chơi), chết thì xóa. Ở place căn cứ chỉ hiện icon có dấu tạm dừng, không áp hậu quả.
7. `MovementController` đọc hệ số tốc độ, thể lực, cấm chạy nhanh, cấm lăn (làm ở đợt 2 của GĐ1.5). Choáng (`StatusFxController`): mờ màn hình, mép tối tím, rung camera nhỏ và chậm, hết thì trở lại trong nửa giây; độ lệch khi bắn do luồng giáp đọc `StatusSpreadMul`.
8. HUD theo bản vẽ 3 của GĐ1.6: cả bảng trạng thái đổi sang bộ khung mẫu C; hàng icon trên thanh máu (viền đỏ 2 giây khi mới, choáng có kim quét và số giây), chảy máu có đoạn sáng đầu thanh máu, vết thương nặng gạch chéo phần cuối thanh; báo trạng thái mới góc trên trái; ở căn cứ icon xám có dấu tạm dừng (`StatusBaseController`). Chữ qua khóa `status.*`, có en và vi. Số tạm của phần nhìn ở `Config/StatusFx`.
9. Số tạm của món y tế trong `src/Shared/Data` (ngoại lệ vùng sở hữu của GĐ1.0).

## Thông số tạm (`Config/Status`, Tuán chỉnh khi chơi thử)
| Số | Khởi đầu | Ghi chú |
|---|---|---|
| Mất máu khi chảy máu | 1 máu mỗi giây | máu đầy 100 thì khoảng 100 giây là chết |
| Ngưỡng đòn vừa (đau) | 20 sát thương sau giáp | dưới 20 là choáng |
| Ngưỡng đòn nặng (vết thương nặng) | 40 sát thương sau giáp | súng trường mẫu 25 vào thân là đau, trúng đầu 37,5 vẫn là đau |
| Thời gian choáng | 3 giây | |
| Độ lệch khi choáng | gấp 2 | |
| Thể lực khi đau | tốn gấp 1,5 | nhân chung với mức trọng lượng, đói khát |
| Tốc độ khi gãy xương | 70% | |
| Máu tối đa khi có vết thương nặng | giảm 30 | 100 thành 70 |
| `chanceTestMul` | 1 | chỉ để thử: đặt 10 thì đòn xuyên gần như luôn gây trạng thái |

Tỉ lệ gây trạng thái nằm trong dữ liệu của từng vũ khí và từng loại quái (`statusTraits` của hợp đồng GĐ1.0); luồng giáp ghi số của súng, luồng này giữ cách tính mức chấn thương. Số khởi đầu đề xuất (gộp đề xuất của luồng giáp trong phiếu GĐ1.3, thêm chấn thương cho mọi nhóm súng để thấy được cả ba mức):
| Đòn | Chảy máu | Gãy xương | Chấn thương |
|---|---|---|---|
| Súng lục, tiểu liên | 10% | | 20% |
| Súng săn bắn chùm | 25% | 10% | 30% |
| Súng trường tấn công, súng máy | 15% | | 25% |
| Súng bắn tỉa | | 20% | 30% |
| Dao | 40% | | |
| Quái cắn | 25% | 10% | 25% |

Đồ y tế (dữ liệu `src/Shared/Data/ItemGroups/Medical.luau` của hợp đồng GĐ1.0, luồng này giữ từ đó; tên hiện trong game là tên trung tính tạm; model gợi ý cho luồng model):
| Món | Chữa | Thời gian dùng | Model gợi ý |
|---|---|---|---|
| `med_gauze` | chảy máu | 3 giây | Gauze |
| `med_splint` | gãy xương | 5 giây | Splint |
| `med_painkillers` | đau | 2 giây | Painkillers |
| `med_trauma_kit` | vết thương nặng, hồi 10 máu | 7 giây | TraumaKit |
| `med_surgical_kit` | mọi trạng thái, hồi 40 máu | 10 giây | ComprehensiveKit |
| `med_bandage` | hồi 30 máu | 3 giây | FirstAidPouch |
| `med_first_aid` | hồi 70 máu | 6 giây | LargeFirstAidBag |

## Không làm trong task này
- Trạng thái riêng của từng map (D-021). NPC chữa trị và giường (GĐ2, GĐ4). Dùng đồ y tế ở căn cứ (căn cứ thật ở GĐ2).
- Máu, đói, khát theo về căn cứ (GĐ2.3). Kẻ địch tự băng bó. Âm thanh. Số sát thương bay ra (GĐ6).
- Giáp, đạn và cách đòn xuyên hay bị chặn: luồng "GĐ1 giáp, đạn và súng" (GĐ1.2) làm và phát `onHit`.

## File sẽ sửa
- Đợt 1: `src/Shared/Util/Status.luau` (mới), `src/Shared/Config/Status.luau` (mới), `tests/Status.spec.luau` (mới), phiếu này, `docs/DEVLOG.md`.
- Đợt 3: `src/Server/Services/{StatusService,StatusBaseService}.luau` (mới), `src/Client/Controllers/{CameraController,StatusHudController}.luau`, `src/Client/Controllers/{StatusFxController,StatusBaseController}.luau` (mới), `src/Client/UI/StatusHud.luau`, `src/Client/UI/StatusIcons.luau` (mới), `src/Shared/Config/StatusFx.luau` (mới), `src/Shared/Localization/Strings.luau` (thêm khóa), dữ liệu đồ y tế trong `src/Shared/Data/`, `tests/`.

## Thứ tự
Logic thuần có test (đợt 1) → chờ hợp đồng GĐ1.0 merge → StatusService nghe `onHit`, đồ y tế, tạm dừng ở căn cứ → HUD sau khi bản vẽ được duyệt (đợt 3).

## Cách xem (Tuán tự làm, cuối đợt 3)
1. Trên máy TJOL: `git checkout main`, `git pull`, dừng Rojo, `wally install`, bật lại hai `rojo serve` (34873 căn cứ, 34872 trận) trong `D:\Roblox\extraction-game`.
2. Mở place trận trong Studio. Đặt `chanceTestMul = 10` trong `src/Shared/Config/Status.luau` để dễ dính, rồi Play.
3. Không mặc giáp, đứng cho lính bắn: icon chảy máu hiện, máu tụt 1 mỗi giây. Dùng băng cầm máu: icon mất, máu ngừng tụt.
4. Gãy xương: đi chậm, Shift không chạy nhanh, Space không lăn. Dùng nẹp: hết.
5. Choáng: màn hình mờ, tâm ngắm nở to, 3 giây sau tự hết.
6. Đau: chạy nhanh hết thể lực nhanh hơn. Dùng thuốc giảm đau: hết.
7. Vết thương nặng: thanh máu chỉ còn tối đa 70. Dùng bộ khâu vết thương: máu tối đa về 100.
8. Có nhiều trạng thái: dùng hộp y tế toàn phần, hết sạch một lần.
9. Mặc giáp cấp cao, cho lính bắn đạn cấp thấp: đạn bị chặn, không dính trạng thái nào.
10. Bắn lính cho chảy máu rồi chạy xa: lính mất máu tới chết.
11. Rút khi đang chảy máu: ở căn cứ icon còn, có dấu tạm dừng, máu không tụt. Vào trận lại: máu tụt tiếp.
12. Chết khi đang có trạng thái: vào trận mới không còn trạng thái nào.

## Bằng chứng đính trong PR
- Đợt 1: output `lune run tests/run`, CI xanh.
- Đợt 3: một ảnh mỗi trạng thái (icon và hậu quả), ảnh ở căn cứ có dấu tạm dừng, Output Studio không có dòng đỏ.

## Giả thuyết cần thử
- Thiếu đúng món chữa có làm người chơi phải tính mang gì vào trận không (D-021)?
- Chảy máu 1 máu mỗi giây có đủ để người chơi băng ngay, hay họ để kệ?

## Tiêu chí đạt
- [ ] Đòn bị giáp chặn không gây trạng thái; đòn xuyên gây đúng loại theo đặc tính
- [ ] Mỗi trạng thái có đúng hậu quả và chữa đúng món; món chữa hết chữa tất cả một lần
- [ ] Rút về căn cứ: trạng thái còn nhưng tạm dừng; vào trận chạy lại; chết thì xóa
- [ ] Lính chảy máu mất máu tới chết
- [ ] Test Lune xanh cho từng trạng thái, chữa đúng món, tạm dừng ở căn cứ, xóa khi chết
- [ ] Output Studio không có dòng đỏ
- [ ] Đổi ngôn ngữ sang English và một ngôn ngữ khác: chữ trạng thái không tràn, không còn chữ viết cứng
- [ ] CI xanh

## Câu hỏi cho Tuán
1. Mức "đau" do đòn nào gây ra? **Tuán chọn ngày 19/12: đòn vừa gây đau.** Đòn nhẹ gây choáng, đòn vừa gây đau, đòn nặng gây vết thương nặng; hai ngưỡng ở bảng trên là số tạm, chỉnh khi chơi thử.

## Điều chưa biết
- Hợp đồng GĐ1.0 đang ở PR 47, chưa merge. Logic thuần khai báo kiểu cùng hình với hợp đồng (`StatusId`, `StatusTrait`, `StatusEntry`) để dùng lẫn được; đợt 3 chuyển sang kiểu của hợp đồng.
- Độ lệch của lính khi choáng và việc server từ chối lăn khi gãy xương nằm trong file của luồng giáp (`EnemyService`, `CombatService`): luồng đó đọc thuộc tính nhân vật theo hợp đồng.
