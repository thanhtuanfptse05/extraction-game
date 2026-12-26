# Khung phong cách nhóm súng

Trạng thái (25/12/2026): **chủ dự án đã chốt.** Khung này thay khung ngày 18/12 (kiểu nét cọ), rút từ hai mẫu gốc chủ dự án duyệt ngày 25/12: súng trường khóa nòng báng gỗ và súng trường ốp nhựa có phụ kiện tháo lắp.

**Khung chỉ là phong cách.** Chủ dự án chốt kèm điều kiện: các khẩu làm sau không được bị các khẩu trước chi phối quá nhiều, nhưng vẫn phải giữ đúng phong cách. Vì vậy khung giữ *cách làm* và *chất*, không giữ dáng hay số đo của khẩu nào. Súng độc lập với giáp, balo và mọi nhóm đồ khác.

**Bổ sung tối 25/12/2026:** chủ dự án chê các bản dựng đầu xấu, giống mô hình, rồi chọn kiểu **mặt vát có in chi tiết** qua bốn kính mẫu ([ảnh](khung-sung-kinh-mat-vat.png)), áp cho kính và cả bộ súng. Vẫn là tô phẳng, cạnh cứng như mục 3; cái mới là: dựng bản nét trước, hạ xuống bản nhẹ, in chi tiết sang (mục 8, 9).

Mã dựng và công cụ đo: `tools/models/sung/` (đọc `README.md` ở đó).

## 1. Phong cách một câu

Súng low-poly đẽo mặt phẳng, tô phẳng từng mặt, cạnh cứng, không viền; tỉ lệ bám súng thật, thân thon, chỉ chi tiết nhỏ mới dày; thép súng xám đen bán lì có cạnh mòn sáng, gỗ nâu trầm vân nhạt, nhựa đen nhám; mỗi bộ phận là một mảnh rời như súng thật.

## 2. Khung giữ gì, không giữ gì

| Thuộc khung, mọi khẩu theo | Không thuộc khung, mỗi khẩu tự có |
|---|---|
| Kiểu khối và cách đặt mặt vát (mục 3) | Đường bao, dáng báng, dáng thân |
| Chỗ nào được dày, chỗ nào phải thon (mục 4) | Bảng số đo: dài, cao, dày từng đoạn |
| Bộ vật liệu `vat_lieu.py` (mục 5) | Khẩu dùng chất nào ở bộ phận nào |
| Đèn, máy ảnh, nền của `chup.py` (mục 6) | Máy ảnh của ảnh mẫu riêng từng khẩu |
| Cách chia bộ phận, đặt tên, chỗ gắn (mục 7) | Khẩu có những bộ phận và phụ kiện nào |
| Quy trình đo trên ảnh mẫu và cổng tự kiểm (mục 9, 11) | Ảnh mẫu, do chủ dự án đưa cho từng khẩu |

## 3. Hình khối

- **Tô phẳng từng mặt, không tô mịn, không viền.** Mặt tam giác và tứ giác phải thấy rõ nhờ đèn xiên, không nhờ nét vẽ.
- **Mặt vát bám theo khối thật.** Không xê dịch đỉnh ngẫu nhiên, không bẻ nếp chéo lớn trên mặt dài: làm vậy súng nhìn như bị móp.
- **Mặt dài để phẳng sạch** với một đường gờ chạy dọc. Mặt đẽo nhỏ chỉ đặt ở chỗ khối đổi hướng: cổ báng, chỗ thân thắt lại, đầu ốp.
- **Thân dựng bằng mặt cắt nối nhau** (8 hoặc 10 điểm một mặt cắt), vuốt thuôn theo số đo; không ghép hộp với ống. Mặt cắt có vai vát rộng để tách ba mảng sáng: mặt trên, mặt vát, mặt hông.
- **Ống và trụ:** ống lớn (thân kính, giảm thanh, nòng to) 12 cạnh, nòng nhỏ và núm 8 cạnh, chốt và ốc 6 đến 8 cạnh.
- **Cái gì dựng thật, cái gì in:** thứ có bề sâu nhìn thấy được từ khoảng 1,5 mm trở lên, hoặc đổi đường bao (vai vát, hốc phay, cửa thoát vỏ, vòng cò, tay kéo, khấc ốp, gân băng đạn, ốc nổi to), thì dựng thật trong bản nhẹ. Thứ mảnh hơn (khía núm, rãnh hẹp, lỗ lục giác, đường ghép, vạch chia, mép mòn) thì chỉ có ở bản nét và in sang. In một hốc sâu lên mặt phẳng nhìn như vết bẩn. Khe ghép mảnh dưới 0,6 mm: đừng khoét ở bản nét, vì mép mòn hai bên lấp mất khe và in ra nét trắng; đặt lớp tối bằng `vet()` (`phu_kien_net.py`).
- **Không để mặt khuất:** các khối của một bộ phận ghép bằng phép cộng khối thật (`khoi_nhe.gop`), không cắm chồng vào nhau.
- **Khoét thật** những gì làm đổi đường bao hoặc hõm sâu: cửa thoát vỏ, khe dây đeo, rãnh đầu nòng, lỗ ốp. Gờ, đai, ốc nổi là hình học, không vẽ.
- **Mỗi bộ phận là lưới kín, rời.** `kiem.py` phải báo cạnh hở bằng 0.

## 4. Tỉ lệ

- **Thân bám tỉ lệ súng thật**, đọc từ ảnh mẫu của chính khẩu đó. Không bóp lùn, không làm mập cả khẩu.
- **Chỉ chi tiết nhỏ mới dày hơn thật** để còn đọc được ở cỡ nhỏ: đai thép, vòng chụp đầu ruồi, núm khóa nòng, vòng cò, tay kéo, chốt, ốc. Bài học: làm dày cả thân 25 đến 35% thì súng nặng nề và lệch hẳn ảnh mẫu (bảng mẫu 7).
- Không có hệ số chung cho mọi khẩu. Số đo của hai mẫu gốc nằm trong tệp của chúng, chỉ là ví dụ.
- Bề dày ngang không đọc được từ một ảnh ba phần tư: lấy theo súng thật cùng loại, và ghi rõ là số ước.

## 5. Vật liệu

Mọi khẩu dùng mã chất trong bảng dưới. Khẩu có màu riêng (nhựa cát, nhựa ô-liu, băng đạn trong, rằn ri) khai `VAT_LIEU_RIENG` trong tệp của chính nó: chỉ đổi được **màu**, còn độ kim loại và độ nhám lấy theo loại chất (`thep`, `go`, `nhua`, `trong`) để mọi khẩu cùng một chất. `kiem.py` chặn mã lạ và chặn khẩu tự đặt độ nhám.

| Mã | Chất | Dùng cho |
|---|---|---|
| S | Thép súng xám đen bán lì | nòng, thân thép, chi tiết thép |
| P | Thép sáng | khóa nòng, que thông nòng |
| H | Nhôm thân máy | thân máy nhôm, ray |
| A | Nhôm băng đạn | băng đạn kim loại |
| C | Đồng | vỏ đạn |
| G, G2 | Gỗ nâu trầm; gỗ tối ở lòng khe | báng, ốp gỗ |
| N | Nhựa đen nhám | báng, ốp, tay cầm nhựa |
| O | Nhôm đen vỏ kính | chỉ dùng cho kính |
| K, K2 đến K8 | Mặt kính | thấu kính |
| D | Đen lòng nòng, lòng khe | |
| T, R, V, E, E2 | ốc thép, cao su, vạch trắng, tâm ngắm, sợi quang đỏ | chỉ có ở bản nét, in sang ảnh |

Công thức từng chất (màu nền, loang, khe tối, mép mòn đứt quãng, nhám không đều) nằm ở `vat_net.py`; màu riêng của khẩu khai như cũ. Kim loại không để 1,0: vùng tối sẽ đen bệt.

Không dùng màu tươi. Không vẽ chữ vào bề mặt.

## 6. Đèn, máy ảnh, nền

Cố định trong `tools/models/sung/chup.py`; khẩu không tự đổi.

- **Máy ảnh chuẩn:** lệch 38 độ, chúc 11 độ, cách bốn lần chiều dài của cả khẩu đang lắp, ống kính tự chỉnh cho vừa khung. Đứng gần hơn thì phần đầu nòng phình to ở súng ngắn lắp đồ dài (bài học 25/12). Sàn nằm ngay dưới điểm thấp nhất của súng, bóng đổ thẳng xuống.
- **Đèn:** đèn chính trên cao, hai dải sáng dọc hai đầu súng, đèn viền phía sau. Cường độ tính theo chiều dài súng nên khẩu ngắn và khẩu dài sáng như nhau. Đây là đèn của bảng kính đã chốt.
- **Môi trường:** trời xám xanh, chân trời tối, để thép và nhôm có mảng sáng mảng tối.
- **Nền:** xanh xám nhạt, sàn chỉ nhận bóng. AgX, tương phản vừa cao.
- **Kiểu chụp:** `lap` (lắp theo cấu hình), `thao` (tháo rời), `mo` (chi tiết động ở vị trí mở), `so` (qua đúng máy ảnh của ảnh mẫu, để chồng bóng dáng).

## 7. Bộ phận, chi tiết động, chỗ gắn

- **Chia như súng thật.** Thứ gì ngoài đời tháo ra hoặc chuyển động được thì là một bộ phận riêng: băng đạn, khóa nòng, báng gập, nắp, ốp, nòng tháo nhanh. Mỗi bộ phận sẽ thành một MeshPart.
- **Tên:** chữ thường, không dấu, gạch dưới (`than_tren`, `khoa_nong`). Phụ kiện: `pk_<chỗ gắn>_<loại>` (`pk_kinh_4x`, `pk_dau_giam_thanh`).
- **Chi tiết động** khai trong bảng `MO` của khẩu: tịnh tiến; lùi kèm xoay quanh trục nòng (`dict(lui=,xoay=)`); hoặc xoay quanh một trục bất kỳ (`dict(tam=(x,y,z),truc=(x,y,z),xoay=độ,doi=(x,y,z))`, dùng cho ổ quay, búa, cò, báng gập). Khóa có đuôi `*` (`'nong*'`) áp cho mọi bộ phận có tên bắt đầu như vậy, để cả cụm quay cùng nhau. Bảng `THAO` khai hướng tách từng bộ phận cho ảnh tháo rời.
- **Chỗ gắn phụ kiện: kính, đầu nòng, băng đạn, báng.** Nhóm gắn dưới nòng (tay cầm đứng, phóng lựu, đèn, chân chống) chủ dự án bỏ ngày 25/12/2026. Súng nhỏ có ít chỗ hơn; chỗ nào súng thật cùng loại không lắp được thì không làm.
- **Phụ kiện dựng quanh gốc tọa độ, gốc là điểm gắn của nó**; `khop.py` đặt nó vào điểm gắn cùng tên trên thân (mục "Chuẩn khớp" dưới đây). Tệp của một khẩu không tự dời phụ kiện về chỗ lắp.
- **Mỗi chỗ gắn có một món mặc định** (`MAC_DINH`) để súng không cụt khi chỗ đó trống: thước ngắm cơ, vòng che ren đầu nòng, băng đạn và báng gốc.
- **Chỗ bị phụ kiện che vẫn kín và có hình**, vì tháo ra là nhìn thấy. Khoét (boolean) chỉ dùng trong một bộ phận, không dùng để gộp hai bộ phận.
- **Cấu hình mặc định là súng trần dùng được**: có băng đạn, có báng; không kính, không giảm thanh.
- Tọa độ dựng: 1 đơn vị = 100 mm, nòng hướng +X, z = 0 là trục nòng, bên phải súng là -Y.

### Chuẩn khớp (25/12/2026, theo hướng dẫn súng tháo lắp của chủ dự án)

Thứ quyết định phụ kiện có thay được cho nhau hay không. Mã: `tools/models/sung/khop.py`; đo: `kiem_khop.py`; ví dụ cách khai: `khau/khoi_thu_khop.py` (một khối hộp, không phải súng).

**Điểm gắn để lắp phụ kiện** (khai trong `DIEM` của khẩu):

| Tên | Trên thân | Hướng ra ngoài thân | Gốc của món lắp vào |
|---|---|---|---|
| `Mount_Optic` | giữa mặt trên của ray | lên | giữa mặt trên ray, dưới giữa chân kẹp |
| `Mount_Muzzle` | tâm mặt miệng nòng | ra trước | tâm miệng nòng; phần trùm lùi về sau không quá cổ nòng |
| `Mount_Mag` | tâm miệng ổ băng đạn | xuống | tâm miệng ổ; phần cắm nằm phía trên gốc |
| `Mount_Stock` | tâm mặt sau thân | ra sau | tâm mặt nối; phần cắm nằm phía trước gốc |

`Mount_Under` không làm (nhóm gắn dưới nòng đã bỏ). Khẩu có chỗ gắn riêng (ốp lót tay thay được) khai thêm trong `CHO_THEM`.

**Điểm để game dùng:** `Grip`, `SupportHand`, `MuzzlePoint`, `EjectPoint`, `AimPoint`. `MuzzlePoint` có trên thân và trên từng món đầu nòng (mã tự đặt ở đầu mút của món); lắp đầu nòng thì game dùng điểm của đầu nòng.

**Năm luật:**

1. Mỗi điểm là một Empty. Trên thân và trên phụ kiện dùng **cùng một tên**.
2. Trục Y của Empty chỉ **ra ngoài thân**, trục Z chỉ **lên**; khi Y đã chỉ lên hay xuống thì Z chỉ **về đầu nòng**.
3. **Gốc của phụ kiện nằm đúng điểm gắn**, không ở giữa hay ở đáy món.
4. **Mỗi loại khớp một bộ kích thước, khai một lần:**
   - Ray: rộng 21,2 mm, răng cách 10 mm, dựng bằng `khop.ray()`. Mọi kính của bộ dùng chung kẹp đúng cỡ này, nên kính nào cũng vừa khẩu nào.
   - Cổ nòng theo lớp súng (`LOP`): súng lục bán kính 7 mm, tiểu liên 8 mm, súng trường và bắn tỉa 9,5 mm, dựng bằng `khop.co_nong()`. Món đầu nòng của một lớp vừa mọi khẩu cùng lớp. Số TẠM.
   - Ổ băng đạn và mặt nối báng là của riêng từng khẩu: khai `KHOP` ở đầu tệp (độ sâu ổ `sau`, nửa cỡ lòng ổ `rong`); thân khoét theo số đó và mọi băng đạn, mọi báng của khẩu dựng theo số đó.
5. **Phụ kiện lấn nhẹ vào thân** (từ 0,4 mm), không để hai mặt trùng khít (mặt trùng khít sẽ nhấp nháy), không ăn sâu quá ổ khớp.

**Kiểm khớp** (`kiem_khop.py`, rồi ảnh `lap` ở ba góc `--goc 34`, `ngang`, `tren`): lắp **mọi** món khẩu nhận được (`LAP_DUOC`), không chỉ vài cấu hình đẹp.

- Không hở ở mép khớp; không xuyên sang mặt bên kia.
- Không đụng món ở chỗ gắn khác (kính dài và báng, băng đạn và báng): đo mọi cặp.
- Trục kính không bị thân, báng hay món đầu nòng che.
- Tháo ra thì mặt khớp vẫn kín.
- Cặp đúng là không lắp cùng được thì khai `KIEM_KHOP_CHO` kèm lý do; game phải cấm đúng cặp đó.

Bảng điểm gắn xuất kèm model bằng `khop.bang_diem()`. Đổi trục sang Roblox, ghi JSON và nhập thử là bước xuất, chưa làm (mục 13).

### Luật lắp phụ kiện (25/12/2026, sau khi chủ dự án trả lại ảnh lắp của nhiều khẩu)

Ảnh mẫu bày phụ kiện rời **không cùng tỉ lệ** với thân: món nhỏ thường vẽ to lên cho dễ thấy. Vì vậy:

1. **Ảnh mẫu cho dáng, súng thật cho cỡ.** Dáng, tỉ lệ trong món và chi tiết đọc từ ảnh; chiều dài và đường kính của món lấy theo đồ thật cùng loại, rồi thu phóng **cả món đều ba chiều**. Không kéo dài hay bóp một chiều cho vừa chỗ. Chồng bóng dáng của phụ kiện rời so theo dáng, không so theo cỡ.
2. **Kính nằm sát ray.** Đỉnh kính cao không quá 75 mm trên mặt súng ngay dưới nó (súng ngắn 50 mm). Không chồng đế lên đế. Chân nâng (`cao=True`) chỉ cho súng báng thẳng hàng nòng, ray thấp.
3. **Có kính thì thước ngắm gập xuống hoặc tháo ra**, trừ thước đúc liền thân mà súng thật không gập được.
4. **Đầu nòng theo lớp súng.** Khẩu khai `LOP`; bộ dùng chung lấy cỡ cổ nòng và cỡ giảm thanh theo lớp. Món tự dựng: đường kính không quá 3 lần nòng, đuôi thuôn từ nòng ra, không hở cổ.
5. **Báng nối liền mạch.** Mép trên và mép dưới của báng ở chỗ nối phải gặp đúng mép của đuôi thân; không nối một khối to vào một que nhỏ khi súng thật không như vậy.
6. **Băng đạn cắm hẳn vào thân.** Trống đạn áp sát miệng hộp băng hoặc đáy tay cầm, không treo dưới một cổ dài. Dài băng theo số viên thật.
7. **Một cấu hình là một bộ hợp nhau:** cùng thời, cùng màu. Không để tay cầm gỗ hay bakelit cam đi với báng, ốp nhựa đen; đồ của báng gỗ (đai thép, que thông nòng) đi theo báng gỗ.
8. **Lắp được ngoài đời mới lắp.** Món nào ảnh mẫu của khẩu không bày và súng thật cùng loại cũng không lắp thì bỏ; không ghép hai món chiếm cùng một chỗ.

Đo bằng `kiem_lap.py`; các ngưỡng là số TẠM.

### Điểm gắn trong Roblox (giữ từ khung 18/12, mã game đang dùng)

Mã game hiện dùng các tên dưới đây. Tên mới ở mục "Chuẩn khớp" (`SupportHand`, `MuzzlePoint`, `EjectPoint`, `AimPoint`, bốn `Mount_`) là tên của model; khớp tên giữa model và mã game là việc của bước đưa vào Roblox, chưa làm.

| Tên | Ở đâu | Dùng cho |
|---|---|---|
| Grip | giữa tay cầm | tay phải nắm |
| Support | dưới ốp tay | tay trái đỡ |
| Muzzle | tâm đầu nòng, trục hướng ra trước | đường đạn, tia lửa |
| Mag | miệng hộp băng đạn | băng đạn cắm vào |
| Eject | khe nhả vỏ | vỏ đạn văng ra |
| Back | giữa thân, mặt trái | áp vào lưng khi đeo |

Súng không có băng đạn rời hoặc không nhả vỏ thì bỏ điểm tương ứng, không đặt điểm giả. Vị trí và số đo của điểm gắn do người làm phần Roblox quyết, không phải người dựng hình.

## 8. Giới hạn

| Mục | Số | Mức chắc |
|---|---|---|
| Kính ngắm nhỏ (chấm đỏ, toàn ảnh) | tối đa 1.200 đến 1.800 tam giác | chủ dự án đặt 2026-12-25, chưa thử trong Roblox |
| Ống ngắm dài, lăng kính 4x | tối đa 1.800 đến 2.500 tam giác | như trên |
| Phụ kiện khác (báng, băng đạn, đầu nòng) | tối đa 1.000 đến 1.200 tam giác mỗi món | như trên |
| Thân súng và nòng | tối đa 4.500 đến 7.000 tam giác | như trên |
| Cả khẩu lắp đủ | tối đa 10.000 đến 14.000 tam giác | như trên |
| Số khối (MeshPart) mỗi phụ kiện | 1, tối đa 2 khi tách mặt thấu kính trong suốt | như trên |
| Vật liệu | chỉ mã trong `vat_lieu.py` | chốt |
| Cỡ trong game, điểm cầm, gốc, hướng | do người làm phần Roblox quyết khi đưa vào game | chưa làm |

Các mức trên thay trần cũ 4.000, 6.000 và 800. Cách đạt mức (chủ dự án đặt 2026-12-25): dựng bản nét trước, dùng nó làm bản gốc, rồi hạ xuống bản nhẹ và in chi tiết (khía, ốc, mép bo, bóng khe) sang; không ép dựng thẳng bản ít tam giác. Bỏ mặt khuất. Bản nhẹ **tô phẳng, giữ mặt vát** (chủ dự án chọn 2026-12-25, bốn kính mẫu 738 đến 1.882 tam giác). Mức là trần, không phải đích: đủ đẹp thì dừng, nhưng thân súng dưới khoảng 3.000 tam giác thường là còn thiếu chi tiết thật.

Khi đưa vào Studio: `RenderFidelity` để `Automatic` hoặc `Performance`; `CollisionFidelity` để `Box`; tắt `CanCollide`, `CanTouch`, `CanQuery` trên mọi phụ kiện; tắt `CastShadow` trên phụ kiện nhỏ.

## 9. Quy trình một khẩu

Mỗi khẩu bắt đầu từ **ảnh mẫu của chính nó**, do chủ dự án đưa. Không dựng từ bảng số tự đặt, không dựng từ khẩu trước.

1. **Tìm máy ảnh của ảnh mẫu:** góc lệch, góc chúc, khoảng cách và hai mốc trên súng (thường là tâm miệng nòng và một điểm ở đuôi). Khai vào `ANH_MAU` của khẩu. `do/luoi.py` in "góc xoay thừa": gần 0 mới là đúng.
   **Kiểm góc máy bằng mốc trước khi đọc số** (`do/goc_may.py`): đo độ dốc trục nòng và một vòng tròn vuông góc với nòng để ra góc, rồi khai ít nhất 5 mốc `MOC` lấy từ số đo súng thật (2 mốc lệch mặt giữa, 2 mốc lệch trục nòng) và chạy `goc_may.py kiem`. Bóng dáng trùng 85 đến 90% vẫn có thể là sai góc máy: lượt đầu của 20 khẩu, nhiều khẩu lấy 38/17 độ trong khi ảnh là 31/22 hay 33/16,5.
2. **Phủ lưới** lên ảnh mẫu (`do/luoi.py`) và đọc số đo từng đoạn. Số thật của súng cùng loại (dài nòng, dài băng đạn) dùng để kiểm chéo.
3. **Chia mảnh và chốt chuẩn khớp trước khi dựng:** bảng bộ phận, `LOP`, `DIEM`, `KHOP`, `LAP_DUOC`, `MAC_DINH`. Mọi kích thước khai ở đầu tệp.
4. **Dựng dáng thân** trong `khau/<tên>.py` (`than_sung(co)`), chưa có chi tiết nhỏ. Thứ tự trong một khối: khoét trước, vát sau. Rồi dựng từng phụ kiện **quanh gốc tọa độ**, dùng lại đúng hằng số khớp.
5. **Chụp kiểu `so`** rồi chồng bóng dáng (`do/chong.py`). Sửa đến khi trùng, **trước khi** thêm chi tiết.
6. **Chi tiết thật** trong bản nhẹ, soi cận ảnh mẫu từng cụm (báng, thân, ốp, đầu nòng) ở mức phóng to: mỗi hốc, gân, khấc, ốc nhìn thấy trên ảnh hoặc dựng, hoặc in, hoặc ghi là lược.
   **Bản nét** (`NET` của khẩu, dựng bằng `khoi_net.py`): cùng số đo với bản nhẹ, mép bo thật, thêm chi tiết mảnh. Dùng chung hằng số để hai bản trùng nhau.
   **In** bằng `in_chi_tiet.py <khẩu>`. Rồi so màu từng ô với ảnh mẫu bằng số.
7. `kiem.py`, `kiem_khop.py`, `kiem_lap.py`, rồi chụp `lap` (ba góc), `thao`, `mo`; ghép bảng có ảnh mẫu đặt cạnh và ảnh chồng bóng dáng.
8. Ghi **lỗi đã biết** vào đầu tệp của khẩu, rồi mới trình chủ dự án.

Bài học dẫn tới quy trình này: ba bảng mẫu đầu (5, 6, 7) hỏng cùng một lý do, là dựng theo bảng số tự đặt rồi chỉ đặt cạnh ảnh mẫu ở bước cuối, bằng một góc máy khác.

## 10. Dùng lại giữa các khẩu

Luật của chủ dự án: khẩu sau **không được giống hoàn toàn khẩu trước và dính luôn lỗi của nó**; phần nào đã tốt thì dùng lại được.

**Được:**

- Dùng mọi thứ trong `kit.py`, `vat_lieu.py`, `chup.py`, `do/`.
- Dùng lại một bộ phận hoặc phụ kiện của khẩu trước khi nó đã qua cổng tự kiểm, không nằm trong mục "lỗi đã biết" của khẩu đó, và súng thật của hai khẩu đúng là dùng chung thứ ấy (cùng loại băng đạn, cùng kiểu kính). Ghi nguồn một dòng trong tệp khẩu mới.

**Không được:**

- Chép cả tệp một khẩu rồi sửa số để ra khẩu mới.
- Mang theo bất cứ thứ gì nằm trong "lỗi đã biết" của khẩu trước, kể cả miếng vá.
- Lấy đường bao, mặt cắt thân, bảng số đo của khẩu trước làm điểm xuất phát. Thân, báng, ốp của mỗi khẩu đo từ ảnh mẫu của nó.
- Dùng lại `ANH_MAU` của khẩu khác.

Phát hiện lỗi ở một bộ phận đang được dùng lại thì sửa ở khẩu gốc và ghi vào "lỗi đã biết" cho tới khi sửa xong.

## 11. Cổng tự kiểm trước khi trình

Thiếu một mục thì chưa gửi.

| Mục | Ngưỡng | Cách đo |
|---|---|---|
| Góc máy ảnh của ảnh mẫu | góc khai lệch góc khớp nhất không quá 2 độ; sai số mốc trung bình không quá 1% bề rộng ảnh | `do/goc_may.py kiem <khẩu>` |
| Bóng dáng thân trùng ảnh mẫu | từ 93% (mốc của hướng dẫn và của kho kinh nghiệm; trước 25/12 là 80%). Chưa tới thì báo đúng con số, kèm ảnh chồng và nói phần lệch nằm ở đâu | `chup.py <khẩu> so`, `do/chong.py` |
| Lưới | cạnh hở 0; mã chất và tên bộ phận hợp lệ | `kiem.py` |
| Tam giác | trong mục 8, hoặc nói rõ vượt bao nhiêu và vì sao | `kiem.py` |
| Đã in chi tiết | mọi bộ phận nhìn thấy đều in từ bản nét hoặc từ chính nó; `chup.py` không báo CŨ | `in_chi_tiet.py`, ảnh `lap` cỡ 1.700 |
| So cận cảnh | ít nhất ba cụm, ảnh mẫu và bản dựng cạnh nhau, cùng cỡ | cắt từ ảnh `so` |
| Màu từng vùng so với ảnh mẫu | lệch không quá 15 mỗi kênh trên thang 255 ở mặt hông (TẠM) | đo ô trên ảnh chụp `so` và ảnh mẫu |
| Mặt vát trên thép ở vùng tối còn đọc được | nhìn ảnh ở 100% | ảnh `lap` |
| Chuẩn khớp | không còn dòng SAI với **mọi** món trong `LAP_DUOC`; dòng XEM đã soi | `kiem_khop.py`, ảnh `lap` ba góc (`--goc 34`, `ngang`, `tren`) |
| Khớp nối khít, không hở, không xuyên nhau | nhìn ảnh `lap` và `mo` | |
| Lắp phụ kiện đúng luật ở mục 7 | không còn dòng SAI; dòng XEM đã soi trên ảnh | `kiem_lap.py` và ảnh `lap` của **từng** cấu hình |
| Tháo rời đủ mảnh, không mảnh nào dính nhau | nhìn ảnh `thao` | |
| Không còn cảm giác đồ chơi | thân không mập, kính và đầu ruồi đúng cỡ, không màu tươi | so cạnh ảnh mẫu |
| Lỗi đã biết | đã ghi ở đầu tệp khẩu và nói trong tin gửi duyệt | |

## 12. Hai mẫu gốc

Là **ví dụ đã duyệt của phong cách**, không phải khuôn để chép. Ảnh mẫu gốc do chủ dự án đưa, không nằm trong repo.

| Mẫu | Tệp | Tam giác | Trùng ảnh mẫu | Ảnh |
|---|---|---|---|---|
| 1. Khóa nòng báng gỗ | `tools/models/sung/khau/mau_khoa_nong.py` | 3.192 trần, 3.880 đủ phụ kiện | 91% | `khung-sung-mau-1.png` |
| 2. Súng trường ốp nhựa | `tools/models/sung/khau/mau_sung_truong.py` | 4.572 trần, 7.024 đến 7.876 đủ phụ kiện | thân 83%; phụ kiện 53 đến 94% | `khung-sung-mau-2.png` |

![Mẫu gốc 1](khung-sung-mau-1.png)

![Mẫu gốc 2](khung-sung-mau-2.png)

## 13. Chưa làm, chưa thử

- **Kiểu mặt vát có in chi tiết:** chủ dự án đã duyệt bốn kính mẫu (`holo`, `cham_do_ong`, `ong_dai`, `lang_kinh`). Sáu kính kia và ba đầu nòng dựng lại cùng kiểu, duyệt hình ngày 25/12/2026, dùng cho mọi khẩu. Chưa thử đưa ảnh in và mặt kính vào Roblox.
- Chưa khẩu nào theo khung này vào Roblox: vật liệu mới đúng trong ảnh Blender. Cách đưa sang Roblox (màu, độ nhám, cạnh mòn) phải thử ở khẩu đầu tiên.
- Mức tam giác ở mục 8 chưa đo trong Roblox; các ngưỡng ghi TẠM ở mục 11 là số thử.
- Chuẩn khớp mới thử trên khối thử khớp với 13 món dùng chung (kiểm đạt, đã soi ba góc). Chưa khẩu thật nào dựng theo chuẩn này: bốn khẩu làm thử trước (súng lục, tiểu liên, súng trường có ray, súng khóa nòng báng gỗ), xong mới áp cho các khẩu còn lại. Hai mẫu gốc ở mục 12 dựng trước chuẩn khớp và không theo nó.
- Súng không có ray (súng lục, súng báng gỗ cũ): kính của bộ dùng chung chỉ lắp khi khẩu có một đoạn ray chuẩn như đồ thật (đế ray); không thì khẩu tự dựng kính riêng của nó trong `PK`.
- Bước xuất (FBX từng mảnh, bảng điểm gắn JSON theo trục Roblox, nhập lại để đo) và bước lắp trong Studio của hướng dẫn chưa làm; mã mẫu ở hai bước đó trong hướng dẫn chưa chạy thử.
- Ốp lót tay là chỗ gắn đổi được hay là bộ phận cố định của từng khẩu: chủ dự án chưa quyết. Mẫu gốc 2 dựng ba loại ốp như phụ kiện.
- Bỏ nhóm gắn dưới nòng đang được hiểu là bỏ chỗ gắn tay cầm ở mọi khẩu; chờ chủ dự án xác nhận.
- Tệp của kiểu cũ còn trong repo, không dùng cho súng mới: `bang-to-mau-sung.md`, `tools/gear/weapon/`, `assets/source/templates/weapon/sung-truong-mau.blend`, brief `docs/tasks/X1-wpn-rifle-sample.md`.
