# Phiếu demo GĐ6.3 · Âm thanh 20 khẩu súng

- **Chốt đủ 338/338 mục · AUDIO-A3 đạt** · Ngày 01/01/2027 Tuán gửi `Phieu-20-sung-2027-01-01T14-32-11.json` và ghi “đây sau khi chọn, xem là có thiếu mục nào ko rồi chốt”. Đã đối chiếu phiếu với trang nghe v2 và giữ riêng các bản đã chọn. Xem bảng chốt cuối phiếu.

- **Đã duyệt bổ sung cho trang nghe cục bộ** · Tuán ngày 01/01/2027 ghi “cái này t nghĩ là nên cho thêm hoạt ảnh bên cảnh, kiểu bấm chạy âm thanh là hoạt ảnh nó cũng chạy tương tự thì mới chọn âm thành phù hợp với cảm giác được. và t chỉ cần m làm tích hợp với trang mở để nghe và chọn ngay được, ko cần đóng gói gì nữa”. Dùng lại mô hình và các đoạn chuyển động trong game, đồng bộ theo bản đang phát. Giữ nguyên âm thanh, phiếu đã lưu và hai ZIP.

- **Trạng thái** Đã duyệt mở rộng nghe thử đủ 20 khẩu, ba bản mỗi mục. Tuán ngày 01/01/2027 ghi “tạo đủ full đủ 20 khẩu đi, rồi đóng zip hết đi để gửi cho người khác chỉ việc vào trang chọn A hay B, C thôi ( tạo thêm 1 mẫu nữa đi)”.
- **Đợt đầu** Tuán ngày 01/01/2027 ghi “duyệt. giờ làm thử M4A1 và MP5 trước, mỗi âm thanh tạo 2 bản để tôi nghe và chọn”.
- **Đợt hai** Giữ bản A/B đầu, thêm C và làm ba phương án cho các khẩu còn lại. Đóng gói trang ngoại tuyến và các bản âm nghe thử. Người nhận có thể chọn từng tiếng, lưu phiếu và gửi phiếu lại. Chưa giao phát hành hoặc gửi ra ngoài.
- **Người làm** Codex trên nhánh `codex/gd4-sung-am-thanh`, tách từ `origin/main` tại `f785d2fe`.
- **Phạm vi** Khảo sát mã nguồn và tìm video mẫu theo lời Tuán ngày 01/01/2027. [Brief súng](../tasks/GD4-chinh-sung.md) cung cấp cơ chế. [Thiết kế âm thanh](../design/thiet-ke-hop-nhat.md#13-giao-diện-đồ-họa-âm-thanh) và [nhật ký](../design/nhat-ky-quyet-dinh.md) quy định nghe xa gần, tai nghe trong mũ và la bàn điện thoại (D-022, D-026, D-153, D-157).

## Mục tiêu

Nghe một loạt ngắn vẫn nhận ra nhóm súng, phía có người bắn và lúc súng ngừng bắn. Khi cầm súng, nghe được thao tác đang diễn ra kể cả lúc thay đạn bị ngắt.

**Phương án nghe thử** · Thử 12 nền tiếng nổ cho 20 khẩu. Sáu nhóm dùng chung nền, sáu khẩu có nền riêng. Khi hai khẩu cùng nhóm, giữ riêng nhịp, tiếng máy và điểm nhấn đầu phát. Những lựa chọn này còn chờ nghe thử.

**Câu phong cách** · Tiếng súng ngoài trời rõ hướng, đầu phát gọn, tiếng máy nghe rõ ở gần, tiếng vọng lùi ra xa và đủ ngắn để nghe được phát kế tiếp, không nhạc hay giọng nói.

## Phạm vi đã duyệt

Đợt hai mở rộng ra 20 khẩu trong bảng dưới. Mỗi mục có ba bản A/B/C. Chọn nhanh theo khẩu hoặc nghe riêng từng tiếng. Mỗi lựa chọn lưu độc lập.

### Đợt đầu

Thử **M4A1 và MP5** trước. [Bộ đồ thử](../../src/Shared/Data/Kit.luau) có M4A1. [Lính trinh sát mang MP5, lính thường và lính nặng mang M4A1](../../src/Shared/Data/Enemies.luau). Hai khẩu này kiểm được cả bắn đơn, loạt ba, liên thanh và giảm thanh. Mỗi tiếng thử có lựa chọn A, B hoặc bỏ cả hai. Duyệt riêng ngân sách trước khi dùng dịch vụ tính phí.

### Bảng tra cho đủ 20 khẩu

Bấm **tên súng** để mở hoạt ảnh và **video** để xem mẫu thật. Số nhóm trùng nhau nghĩa là dùng chung phần thân tiếng nổ. Cột riêng là điều cần nghe thử thêm cho từng khẩu. Các số lấy từ [GunDefs](../../src/Shared/Data/GunDefs.luau) và [Attachments](../../src/Shared/Data/Attachments.luau), đều là số gốc TẠM. Độ ồn là bán kính địch nghe được trong game, tính bằng stud. GT là có thể lắp giảm thanh.

| Nhóm | Súng | Phát/phút | Nạp (giây) | Ồn | GT | Phần riêng cần nghe | Video súng thật |
|---|---|---:|---:|---:|:---:|---|---|
| 01 | [Glock 17](../../src/Shared/Models/GunClips/glock_17.luau) | 380 | 1,3 | 60 | Có | Lục nhẹ. Trượt ngắn, kéo trượt lúc nạp rỗng. | [G17 Gen 4](https://www.youtube.com/watch?v=qfzdG2u1mqo) |
| 02 | [Colt Python](../../src/Shared/Models/GunClips/colt_python.luau) | 130 | 2,6 | 85 | — | Ổ xoay, búa và chốt. Vỏ ở lại ổ tới lúc nạp. | [Python .357](https://www.youtube.com/watch?v=z0_4iiRGlqw) |
| 02 | [Desert Eagle](../../src/Shared/Models/GunClips/desert_eagle.luau) | 150 | 1,6 | 95 | Có | Trượt nặng và băng rời. Tách tiếng trượt khỏi nền lục lớn. | [Desert Eagle XIX](https://www.youtube.com/watch?v=YRkgO02Uy5U) |
| 03 | [Uzi](../../src/Shared/Models/GunClips/uzi.luau) | 920 | 1,6 | 75 | Có | Khóa và núm kéo. Nhịp ngắn hơn MP5. | [Uzi 01:14](https://www.youtube.com/watch?v=ute69a_bKYQ&t=74s) |
| 03 | [MP5](../../src/Shared/Models/GunClips/mp5.luau) | 760 | 1,8 | 70 | Có | Nạp rỗng có tiếng vỗ cần lên đạn. Loạt 3 viên. | [MP5 01:47](https://www.youtube.com/watch?v=ute69a_bKYQ&t=107s) |
| 04 | [P90](../../src/Shared/Models/GunClips/p90.luau) | 900 | 2,3 | 72 | Có | Băng trên lưng súng, nhấc lên rồi gài móc. Mẫu là bản nòng dài. | [P90 16 inch](https://www.youtube.com/watch?v=VezW1fekNBU) |
| 05 | [Vector](../../src/Shared/Models/GunClips/vector.luau) | 1000 | 1,6 | 72 | Có | Tách rõ từng nhịp trong loạt 2 viên. Mẫu là bản .45. | [Vector SBR](https://www.youtube.com/watch?v=hMNQLrG585o) |
| 06 | [Hai nòng](../../src/Shared/Models/GunClips/hai_nong.luau) | 200 | 2,4 | 120 | — | Gập nòng, lấy vỏ, đóng chốt. Thêm một biến thể nổ kép. | [Nòng đôi ngang](https://www.youtube.com/watch?v=t7YtkY1Qk8w) |
| 06 | [Remington 870](../../src/Shared/Models/GunClips/remington_870.luau) | 105 | 0,5 / viên | 110 | Có | Kéo bơm, văng vỏ, đẩy bơm. Nạp từng viên. | [M870](https://www.youtube.com/watch?v=6qy8cLizFUs) |
| 06 | [SPAS-12](../../src/Shared/Models/GunClips/spas_12.luau) | 140/105 | 0,5 / viên | 112 | Có | Bán tự động hoặc bơm tay. Nút đổi chế độ có chốt. | [Cả hai chế độ](https://www.youtube.com/watch?v=sJXbhE_8xs0) |
| 07 | [AK-47](../../src/Shared/Models/GunClips/ak_47.luau) | 420 | 2,2 | 130 | Có | Móc băng rồi gài, khóa kéo. Phân biệt với RPK qua nhịp và tiếng cơ khí. | [AK-47 04:18](https://www.youtube.com/watch?v=ute69a_bKYQ&t=258s) |
| 07 | [RPK](../../src/Shared/Models/GunClips/rpk.luau) | 520 | 2,9 | 135 | Có | Băng lớn, cơ khí nặng hơn. Giữ nhịp riêng khi bắn dài. | [RPK 7,62](https://www.youtube.com/watch?v=HJ2HmlvNCqI) |
| 08 | [M4A1](../../src/Shared/Models/GunClips/m4a1.luau) | 600 | 1,9 | 120 | Có | Băng thẳng, vỗ đáy băng hoặc nhả khóa. Có loạt 3 viên. | [M4A1 tự động](https://www.youtube.com/watch?v=WwZBpixr4Yc) |
| 08 | [AUG](../../src/Shared/Models/GunClips/aug.luau) | 570 | 2,3 | 118 | Có | Tiếng gài băng phía sau tay cầm và vỗ cần khi nạp rỗng. | [AUG 01:42](https://www.youtube.com/watch?v=OueMJN8mbVc&t=102s) |
| 08 | [SCAR-L](../../src/Shared/Models/GunClips/scar_l.luau) | 550 | 2 | 122 | Có | Chốt nhả khóa dùng chung M4A1. Đổi tiếng khóa trượt. | [SCAR-L góc người bắn](https://www.youtube.com/watch?v=0SD6UDiJAHw) |
| 09 | [Kar98k](../../src/Shared/Models/GunClips/kar98k.luau) | 40 | 2,6 | 170 | Có | Lên khóa tay, kẹp đạn khi nạp rỗng. Giữ phần cơ khí riêng. | [Mauser Kar98k](https://www.youtube.com/watch?v=y85tPFa4JXA) |
| 09 | [AWM](../../src/Shared/Models/GunClips/awm.luau) | 42 | 2,6 | 190 | Có | Lên khóa tay, băng rời. Thử thêm tiếng trầm ngắn. Mẫu gần là AWSM. | [AI AWSM .338](https://www.youtube.com/watch?v=NZLNS61I1yM) |
| 10 | [SVD](../../src/Shared/Models/GunClips/svd.luau) | 60 | 2,4 | 165 | Có | Bán tự động, khóa tự chạy sau phát. Móc băng kiểu AK khi thay. | [SVD trong nhà](https://www.youtube.com/watch?v=yl21dGmbyFQ) |
| 11 | [M249](../../src/Shared/Models/GunClips/m249.luau) | 640 | 4,8 | 145 | Có | Nắp hộp, đặt dây và kéo khóa. Kiểm riêng băng 30 viên. | [M249 SAW](https://www.youtube.com/watch?v=Uwl9GCkdSdI) |
| 12 | [M134](../../src/Shared/Models/GunClips/m134.luau) | 1300 | 5 | 190 | — | Động cơ quay, dây đạn và hộp. Mẫu 3.000 phát/phút chỉ để so chất âm. | [M134 Minigun](https://www.youtube.com/watch?v=NF4Yo1vZ23I) |

**Đọc bảng theo thao tác**

- So nhịp của [Uzi 01:14](https://www.youtube.com/watch?v=ute69a_bKYQ&t=74s), [MP5 01:47](https://www.youtube.com/watch?v=ute69a_bKYQ&t=107s), [M4 03:13](https://www.youtube.com/watch?v=ute69a_bKYQ&t=193s) và [AK-47 04:18](https://www.youtube.com/watch?v=ute69a_bKYQ&t=258s) trong cùng video của Top Shot Dustin. M4 ở đây là đối chiếu bổ sung cho M4A1.
- Với AUG, so [từng phát 01:42](https://www.youtube.com/watch?v=OueMJN8mbVc&t=102s), [loạt ngắn 01:52](https://www.youtube.com/watch?v=OueMJN8mbVc&t=112s) và [loạt dài 02:05](https://www.youtube.com/watch?v=OueMJN8mbVc&t=125s). Game cho AUG bắn đơn và tự động. Không thêm chế độ bắn theo video.
- Với hai nòng, so [một lần nổ cả hai](https://www.youtube.com/watch?v=qUoie7N5-DY) với mẫu nòng đôi trong bảng. Khi chỉ còn một viên, vẫn dùng tiếng một phát theo [roundsPerShot](../../src/Shared/Util/CombatMath.luau).
- [Danh mục đạn](../../src/Shared/Data/ItemGroups/CatalogGD4.luau) có 42 mã, gồm 6 loại × 7 cấp xuyên. Mỗi khẩu giữ cùng tiếng nổ khi đổi cấp. Chọn cấp trong túi và thay đạn thật là hai thao tác khác nhau.
- [LiveGuns](../../src/Shared/Util/LiveGuns.luau) cung cấp số đang chạy. Phụ kiện, chỉnh trong menu DEV và hiệu ứng nhân vật có thể đổi nhịp hoặc thời gian thao tác. Tránh thu sẵn cả loạt ở một tốc độ cố định.

### Những tiếng có thể dùng chung giữa các nhóm

Mỗi dòng là các thành phần có thể ghép lại. Tách tiếng có thời điểm riêng. Hủy phần chưa phát khi đổi súng, chết, ngắt nạp hoặc đóng Inspect. Chi tiết trong [20 bộ hoạt ảnh](../../src/Shared/Models/GunClips) và [bảng cơ chế](../../src/Shared/Config/Guns.luau).

| Tiếng | Dùng chung cho | Mốc phát hoặc ngoại lệ |
|---|---|---|
| Rút, cất và thay tay cầm | 20 khẩu, thử 3 cỡ lục, súng dài, súng nặng | Lúc thực sự đổi món. Có `draw`, chưa có clip cất riêng. Tránh phát lại khi dựng lại model. |
| Đưa lên ngắm, hạ xuống, đổi nấc kính | 19 khẩu có ngắm. Chuyển nấc chỉ cho kính hai nấc | Bám đổi trạng thái ngắm và `sight_mode` hợp lệ. M134 bắn từ hông. |
| Cò khô | 20 khẩu, chia lục, súng dài và cơ cấu đặc biệt | `onDry` và mốc `DryFire` cùng một thao tác. Chọn một lần phát, tránh lặp theo khung hình. Hai nòng có hai mốc trong clip. |
| Chuyển chế độ | 11 khẩu có nhiều chế độ, 9 có clip `mode` | `SelectorClick`, `SelectorSnap`, `LeverSnap` hoặc `ModeButton → ModeLock`. AUG và Hai nòng cần bám đổi trạng thái nếu muốn có tiếng. Không kêu khi chỉ đổi vũ khí. |
| Tháo, rút, cắm, khóa băng | Glock và Desert Eagle dùng bộ nhỏ. Uzi, MP5, Vector dùng bộ vừa. M4A1, SCAR-L, AUG, AWM dùng bộ súng dài | `MagRelease → MagOut → MagIn` là các phần dùng chung. Tùy súng thêm `MagTap`, `MagLock`, `MagDrop`. Băng dài và trống thử thêm tiếng khối nặng ở lần gài. |
| Móc băng, gài băng | AK-47, RPK, SVD | `MagHook → MagIn`. P90 cũng có `MagHook` nhưng thao tác nằm trên lưng súng, giữ riêng tiếng nhấc và đặt ngang. |
| Trượt và nhả khóa | Glock, Desert Eagle dùng tiếng trượt. MP5 và AUG dùng chung tiếng vỗ. M4A1 và SCAR-L dùng chốt nhả | Lấy đúng `SlidePull`, `SlideRelease`, `HKSlap`, `BoltCatch`, `BoltRelease` trong clip đang chạy. Nạp còn đạn thường ít bước hơn nạp rỗng. |
| Ổ xoay, mở nòng và lấy vỏ | Colt Python và Hai nòng chia sẻ tiếng vỏ rời ổ | Python cần chốt, xoay ổ, nạp và đóng. Hai nòng có cần gạt, bản lề, vỏ ra, đạn vào, đóng và gài. Cả hai giữ vỏ khi bắn. |
| Nạp từng viên, kéo và đẩy bơm | Remington 870 và SPAS-12 | Dùng chung `ShellIn`. SPAS-12 bán tự động bỏ tiếng bơm. Bắn ngắt nạp thì ngừng ngay các tiếng nhét viên kế tiếp. |
| Mở, kéo, đẩy và khóa then | Kar98k và AWM | Kar98k có `ClipIn → RoundsIn → ClipEject` khi nạp rỗng. AWM dùng băng tháo rời. SVD tự nạp sau phát. |
| Dây đạn và hộp | M249 và M134 | M249 có nắp và `BeltLoad`. Khi gắn `magazine_small_30` cần đối chiếu lại hình. M134 dùng `BoxOff → BoxSwap → BoxOn` và `BeltIn`. |
| Động cơ quay | Riêng M134 | Lấy đà, giữ vòng quay, hạ tốc, dừng. Nhả cò trong 1 giây lấy đà có thể chưa bắn viên nào. Ngừng vòng động cơ khi bị ngắt, để phần đuôi tắt tự nhiên. |
| Soi súng (Inspect) | 20 khẩu tái dùng các tiếng máy ở trên | Bổ sung xoay ổ, lên búa, kiểm buồng, ấn cửa nạp, khóa an toàn, chạm hộp hoặc xoay nòng theo clip. Không phát tiếng nổ hay tự đổi đạn. |
| Vỏ văng và chạm nền | Tách vỏ kim loại nhỏ, lớn và vỏ shotgun. Chia sẻ theo nền cứng hoặc mềm | Văng ở cửa thoát vỏ, va chạm ở nơi rơi. Chỉ phát khi có va chạm, hạn chế tiếng dồn khi liên thanh. |
| Đổi cấp đạn, lắp và tháo phụ kiện | Dùng chung tiếng chọn ngắn, chốt lắp và tháo ở balo | Chỉ phát khi đổi thành công. Tránh nhầm với tiếng thay băng thật. Ưu tiên sau phần chiến đấu. |

### Giảm thanh, khoảng cách và đạn trúng

- **Giảm thanh** · Thử 6 nhóm tiếng đầu nòng thay thế theo nhóm đạn. Lục gồm Glock và Desert Eagle, SMG gồm cả 4 khẩu, shotgun gồm 870 và SPAS-12, súng trường gồm cả 4 khẩu, súng tỉa gồm cả 3 khẩu, súng máy gồm RPK và M249. Tổng cộng 17 khẩu. Giữ tiếng cơ khí từng khẩu. [GunStats](../../src/Shared/Util/GunStats.luau) áp `on = -65` vào bán kính ồn, còn 35% trước các hệ số khác. Con số này không quy định mức âm lượng của tệp. Đầu nòng bù, hãm, che lửa và các loại khác giữ nền thường ở vòng đầu.
- **Theo vị trí** · Người bắn nghe máy gần và tiếng nổ. Người khác nghe từ đầu nòng, có đuôi xa dùng chung theo không gian. Thử ngoài trời trước, sau đó so không gian kín. Lính dùng chính bộ tiếng súng đang cầm. Giữ tác dụng tai nghe của mũ theo D-157.
- **Đường đạn** · Chỉ phát tiếng đạn lướt ở điểm gần người nghe khi đường bay thật sự đi sát qua. Tránh phát ở người bắn, qua vật chắn hoặc một lần cho từng viên chì sát nhau.
- **Điểm trúng** · Dùng chung theo đích. Đề xuất đất, gỗ, bê tông hoặc đá, kim loại, kính, nước, bia tập, thân và giáp chặn. Chỉ tách thêm khi có dữ liệu vật liệu. Dồn các va chạm gần nhau của một chùm chì. Tiếng báo trúng, trúng đầu hay hạ địch trong tai người bắn là lựa chọn giao diện cần duyệt riêng.

## Đoạn mẫu nên mở trước

[Video của YorusDevs mà Tuán gửi](https://www.youtube.com/watch?v=bQbF7-7r-ns) mô tả cách so nhiều bản với mẫu thật rồi bỏ phiếu từng tiếng. Các liên kết dưới đây là nguồn nghe tham khảo. Không lấy phần thu trong video hay trò chơi làm tài nguyên cho dự án.

**Đã nghe trực tiếp**

- [M4 ở thao trường ngoài trời, U.S. Army, 00:09,5–00:14](https://commons.wikimedia.org/wiki/File:U_S_Special_Operations_Command_Africa_Marksmanship_Qualification_%281033430%29.webm) · Máy quay nhìn ngang người bắn. Nghe ba tiếng nổ tách nhau, đầu rất gọn, sau đó có tiếng dội ngắn nhỏ dần. Đỉnh tín hiệu khoảng 10,05, 11,15 và 12,00 giây khi đo theo cửa sổ 50 ms. Chưa biết vị trí mic. Đây là mẫu M4 cùng họ để so không gian ngoài trời.
- [Tiếng súng tự động của AssaultCube](https://github.com/assaultcube/AC/blob/master/packages/audio/weapon/auto.ogg) · Nghe một cú đập dày ngay đầu, phần sau tắt nhanh. Tệp đơn dài khoảng 0,63 giây. Đây là ví dụ về độ gọn của tiếng trong game. Để kiểm với M4A1 trong dự án, cần nghe tiếp cả loạt cách nhau 0,10 giây.

**Đã kiểm tiêu đề và nguồn YouTube, chưa nghe trực tiếp** · Mốc trong các liên kết lấy từ chương do tác giả cung cấp. Chỗ không có mốc mở từ đầu video. Những ghi chú bên dưới là mục tiêu đối chiếu.

| Muốn nghe | Mẫu thật | So trong game |
|---|---|---|
| Glock và phần máy khi gắn giảm thanh | [G17 gắn giảm thanh, đạn dưới âm](https://www.youtube.com/watch?v=oT4MdnXwMLo) | [G17 trong nhà 00:09](https://www.youtube.com/watch?v=z_pLoltjgnM&t=9s) và [giảm thanh 00:39](https://www.youtube.com/watch?v=ULMb6nAQAaU&t=39s) |
| MP5 thường và giảm thanh | [So trước và sau 08:01 trên PTR 9CT, mẫu cùng kiểu MP5](https://www.youtube.com/watch?v=YQAj2XMnyPI&t=481s) | [MP5 12:25](https://www.youtube.com/watch?v=z_pLoltjgnM&t=745s) và [giảm thanh 02:08](https://www.youtube.com/watch?v=ULMb6nAQAaU&t=128s) |
| M4A1 trong nhà, ngoài trời và tiếng lướt qua người nghe | [M4 giảm thanh, phía mục tiêu 500 m, 11:20](https://www.youtube.com/watch?v=8HdgyoGdyV0&t=680s) và [1.000 m, 15:55](https://www.youtube.com/watch?v=8HdgyoGdyV0&t=955s) | [M4A1 03:54](https://www.youtube.com/watch?v=z_pLoltjgnM&t=234s) và [giảm thanh 06:12](https://www.youtube.com/watch?v=ULMb6nAQAaU&t=372s) |
| 870, tiếng bơm và phát bị giảm thanh | [Remington 870 gắn giảm thanh](https://www.youtube.com/watch?v=rtIqTfObXIo) | [M870 15:50](https://www.youtube.com/watch?v=z_pLoltjgnM&t=950s) và [giảm thanh 04:23](https://www.youtube.com/watch?v=ULMb6nAQAaU&t=263s) |
| Cận cảnh thao tác tay và băng đạn | [Nemsk, POV thay băng](https://www.youtube.com/watch?v=pY2gWHoHRjU) có cả súng mô phỏng, chỉ so thao tác | [Mốc tay MP5](../../src/Shared/Models/GunClips/mp5.luau) và [mốc tay M4A1](../../src/Shared/Models/GunClips/m4a1.luau) |
| Đạn chạm từng vật liệu | [Đất 02:30](https://www.youtube.com/watch?v=NFsR6KfSAgk&t=150s), [bê tông 05:12](https://www.youtube.com/watch?v=NFsR6KfSAgk&t=312s), [gỗ 08:18](https://www.youtube.com/watch?v=NFsR6KfSAgk&t=498s), [tôn 09:58](https://www.youtube.com/watch?v=NFsR6KfSAgk&t=598s), [kính xe 11:33](https://www.youtube.com/watch?v=NFsR6KfSAgk&t=693s) | Cần kiểm bề mặt thực tế ở nơi va chạm trước khi ghép tiếng. |

## Mã hiện có và chỗ cần lưu ý khi ghép

1. **Hiện chưa có âm súng phát qua bộ chung.** [Audio](../../src/Shared/Config/Audio.luau#L21) có ba khóa `gun_shot_generic`, `hit_body`, `hit_armor` với ID rỗng. [AudioController](../../src/Client/Controllers/AudioController.luau#L43) bỏ qua ID rỗng. Nơi gọi phát hiện thấy là [PingController](../../src/Client/Controllers/PingController.luau#L167). Điều kiện tăng tầm nghe tiếng súng trong bộ phát đang xét đích danh `gun_shot_generic`, cần giữ hiệu lực cho các tiếng mới.
2. **Một phát tại chỗ, một phát cho người nghe khác.** [CombatController](../../src/Client/Controllers/CombatController.luau#L276) gọi người nghe `onShoot` một lần trước vòng lặp viên chì. Đã có cả hình góc ngắm và góc sau lưng. Chỉ dùng một nguồn tiếng nổ. Với người khác và lính, [WeaponService.fireGun](../../src/Server/Services/WeaponService.luau#L384) báo `onShot` một lần nhưng `ShotFired` chạy theo từng viên trong [spawnBullet](../../src/Server/Services/WeaponService.luau#L353). Shotgun gửi 10 lần, hai nòng đủ hai viên gửi 20 lần. [Hợp đồng](../../src/Shared/Contracts/Remotes.luau#L27) chưa cho biết khẩu, giảm thanh hay mã phát duy nhất.
3. **La bàn và tiếng 3D.** [CombatFeedbackService](../../src/Server/Services/CombatFeedbackService.luau#L58) gửi `SoundCue` trong trận, loại mình và đồng đội, phục vụ [la bàn điện thoại](../../src/Client/Controllers/CombatFeedbackController.luau). Dùng mỗi tín hiệu này sẽ bỏ sót tiếng đồng đội và khu tập bắn. [EnemyService](../../src/Server/Services/EnemyService.luau) nghe bằng logic riêng, không phụ thuộc âm lượng trên máy.
4. **Tách phát nổ khỏi vỏ.** [GunAnimController](../../src/Client/Controllers/GunAnimController.luau#L597) dùng `Guns.cycle / fire.rate` cho vỏ trễ. Mốc gốc là 0,63 giây với 870, 0,87 với Kar98k và 0,93 với AWM. [Góc ngắm](../../src/Client/Controllers/AimViewController.luau#L226) có đường tạo vỏ riêng. [GunEffects.case](../../src/Client/Gun/GunEffects.luau) tạo vỏ vật lý nhưng chưa báo âm lúc chạm nền. Có clip `pump` và `firePump` trong dữ liệu, đường bắn [hiện chọn fire hoặc fireAim](../../src/Client/Controllers/GunAnimController.luau#L811). Cần kiểm hình trước khi gắn mốc bơm.
5. **Nạp và hủy.** [GunClip](../../src/Shared/Models/GunClip.luau#L170) dùng 30 hình/giây. Với clip đơn chạy trọn thời gian, mốc nghe bằng khung mốc chia cho (số khung − 1) rồi nhân với số giây thực tế [đã đổi tốc độ](../../src/Client/Controllers/GunAnimController.luau#L208). Ví dụ M4A1 nạp rỗng trong 1,9 giây, khung 10,5 rút băng khoảng 0,23 giây, khung 40,5 gài băng khoảng 0,89 giây và khung 55,5 nhả khóa khoảng 1,23 giây. Bỏ qua mốc chỉ ẩn hoặc hiện hình. Với 870 và SPAS-12, [máy chủ](../../src/Server/Services/WeaponService.luau#L791) tính 0,9 giây mở rồi 0,5 giây mỗi viên ở số gốc. Bám số viên thật, kể cả khi clip mẫu chỉ có hai hoặc ba lần nhét.
6. **Va chạm.** [HitConfirm](../../src/Shared/Contracts/Remotes.luau#L32) có cờ trúng đầu, hạ mục tiêu và xuyên. Máy chủ còn dùng nó cho [bia tập](../../src/Server/Services/WeaponService.luau#L456) và [cận chiến](../../src/Server/Services/WeaponService.luau#L911). Không đủ thông tin phát tiếng thân người tại điểm trúng. [Tracers](../../src/Client/UI/Tracers.luau#L76) dự đoán đường vệt trên máy. Cần điểm chạm và loại mục tiêu đáng tin cậy cho tiếng tác động 3D, tránh tính nhầm vệt kết thúc ở tầm tối đa.

## Giới hạn của bước nghe thử

Không trích tiếng mẫu vào game, tải lên, mở Play, đồng bộ Rojo, sửa gameplay hoặc publish. Không thay đổi độ ồn, độ xuyên, tầm nghe hay lựa chọn của người chơi.

## File sẽ sửa

Trong repo chỉ sửa phiếu này và [tiến độ](../TIEN-DO.md). Giữ các bản nghe riêng ngoài repo trong `extraction-game-chay-thu/GD6.3-am-thanh-sung/`, tách thư mục tham khảo và bản thử. Việc nối vào game cần phạm vi riêng.

## Cách xem và bằng chứng

1. Mở thư mục làm việc `extraction-game-sung-am-thanh` trên nhánh `codex/gd4-sung-am-thanh`. Xem phiếu này dưới dạng Markdown.
2. So MP5 và M4A1 ở bảng đầu, rồi mở các cặp mẫu ở bảng nghe. Giảm âm lượng thiết bị trước khi mở video thao trường.
3. Kiểm riêng những nhóm dùng chung nền. Nếu hai khẩu quá giống nhau khi nghe thử mù, tách phần đầu phát trước khi làm thêm một bộ tiếng.

**Giả thuyết cần thử** · Người nghe nhận ra nhóm súng và phân biệt cự ly khi không nhìn hình, kể cả lúc tiếng máy, tiếng trúng và một loạt đạn chồng nhau.

**Kiểm tra phục vụ duyệt** · Đã đối chiếu 20/20 khẩu với mã, đọc 405 mốc trong hoạt ảnh (gồm cả mốc hình), kiểm đường dẫn nội bộ và nhận được tiêu đề, tên kênh của 28/28 video YouTube. Bảng mốc chi tiết nằm ngoài repo tại `extraction-game-chay-thu/GD6.3-am-thanh-sung/moc-hoat-anh-f785d2fe.csv`. Bộ đọc video không nhận lại phiên xem M4, nên đã kiểm hình và nghe đoạn M4 bằng FFmpeg trên máy.

WORKFLOW-P1, WORKFLOW-G0 và AUDIO-A1 đạt cho bước thử M4A1 và MP5. AUDIO-A2 đạt kiểm tệp. AUDIO-A3 đạt theo phiếu chọn v2. AUDIO-A4 ngoài phạm vi. Chưa mở PR.

<details>
<summary>Nguồn và bài học đã rà</summary>

Dùng `yoru-game-sfx`, `roblox-task-execution` và `roblox-sound-design`. Miền âm thanh và lõi không có bài học đang mở. Miền quy trình gồm L-20261223-workflow-0d39, L-20261223-workflow-474f, L-20261223-workflow-7d0c, L-20261223-workflow-870b, L-20261223-workflow-d114, L-20261223-workflow-fb9a và L-20261223-workflow-4fc1.

</details>

## Tiêu chí đạt cho bước nghe thử sau duyệt

- [ ] MP5 và M4A1 có mẫu bắn đơn, loạt 3 và liên thanh đúng nhịp gốc, mỗi phát một tiếng nổ. Có bản thường và giảm thanh.
- [ ] Nghe riêng được cò khô, thay băng còn đạn và thay băng rỗng. Dừng giữa chừng thì không còn tiếng thao tác kế tiếp.
- [ ] Cùng một điểm bắt đầu, cùng mức nghe khi so hai bản. Có thể chọn A, B hoặc bỏ cả hai cho từng tiếng. Chỉ dùng bản Tuán chọn.

## Bản nghe v1 · 01/01/2027

Thư mục ngoài repo `extraction-game-chay-thu/GD6.3-am-thanh-sung/AB-v1/`. Mở `audition/Nghe-va-chon.html` trên trình duyệt. Bản mang đi là `M4A1-MP5-AB-v1.zip`. Mỗi mục có hai bản, bấm A hoặc B để nghe và 1 hoặc 2 để chọn. X bỏ cả hai. Có thể nhập ghi chú và xuất phiếu JSON. Lựa chọn chưa đánh dấu và mục bị bỏ đều không được tự đưa vào bộ đã duyệt.

- 18 cặp M4A1, 18 cặp MP5, 7 cặp dùng chung. Mỗi khẩu có 11 tình huống và 7 tiếng cơ khí rời. Các loạt 3 và 8 viên dùng phát đơn tương ứng, thay đổi nhẹ từng viên, theo 600 và 760 phát/phút. Hai kiểu nạp ghép theo mốc hoạt ảnh trong mã. Tiếng xa là mô phỏng.
- 14 bản nguồn do Sound tạo, tổng 58,8 giây. Tách các tiếng cơ khí trong bản thu, chỉnh mức và cao độ, thêm phản xạ và cộng hưởng trên máy. Giữ nguồn riêng. Không dùng tiếng từ video mẫu hoặc game khác.
- Kiểm 86/86 WAV qua hàm `clean` của `tools/audio/clean_sfx.py`, áp mức theo từng cặp và giữ nguyên thời gian chờ ở các đoạn ghép. WAV mono PCM 16 bit 44,1 kHz. Đỉnh đo trên WAV tối đa −3,01 dBFS. 86/86 MP3 giải mã được. Bốn bản nghe nhanh có cả WAV và MP3. Nhật ký và công cụ ở `work/` cùng cấp với `audition/`.
- Kiểm Chromium cục bộ, hiển thị ở 1.320 × 900 và 390 × 844. Đã thử nghe nối tiếp, chọn, bỏ, ghi chú, lọc, tải tệp, lưu và nạp lại phiếu. Chưa kiểm trên điện thoại thật, chưa kiểm trong Studio.

Giữ nguyên thư mục v1 để đối chiếu hai bản đầu.

## Bản nghe v2 · 01/01/2027

Thư mục ngoài repo `extraction-game-chay-thu/GD6.3-am-thanh-sung/ABC-v2/`. Mở `Nghe-va-chon.html` trực tiếp trên máy để nghe kèm hoạt ảnh. Hai gói dưới đây giữ bản hình tĩnh ban đầu.

| Tệp | Dung lượng | Nội dung |
|---|---:|---|
| `Gui-ban-be-20-sung-ABC.zip` | 11,28 MB | Một trang `01-MO-DE-NGHE.html`, nhúng sẵn hình súng và mọi bản nghe MP3 |
| `20-sung-ABC.zip` | 69,72 MB | Cùng trang nghe, hướng dẫn, danh mục CSV, 1.074 WAV và 1.074 MP3 theo từng khẩu và nhóm dùng chung |

Giải nén, mở trang nghe, bấm **Nghe A → B → C**. Có thể chọn, bỏ cả ba, đổi ý hoặc ghi chú. Bấm **Lưu phiếu chọn** và gửi lại tệp JSON. Trang không tự gửi phiếu. Có thể nhập phiếu trên máy khác. Mỗi mục lưu mã bản nghe đã chọn, X nếu bỏ cả ba hoặc để trống khi chưa chọn. Không tự suy ra quyết định cho từng tiếng từ phiếu nghe nhanh.

- **20 khẩu súng** có 20 mục nghe nhanh. **Từng tiếng** có 315 mục theo súng, gồm tiếng rời và chuỗi thao tác. **Dùng chung** có 23 mục trang bị, vỏ đạn, đạn lướt và va chạm. Tổng cộng 358 mục, 1.074 phương án. Hai định dạng chứa cùng bộ phương án.
- Giữ nguyên 86 WAV của v1. Thêm 45 bản nguồn từ Sound để dựng bản C và mở rộng các nhóm. Tách tiếng, xử lý cao độ, đầu phát, cộng hưởng, phản xạ và ghép theo nhịp súng. Có 17 khẩu được lắp giảm thanh theo mã. Các đoạn nghe nhanh và loạt bắn là bản phối phục vụ so sánh. Tiếng xa là mô phỏng. M134 dùng lớp cụm nòng và dây đạn, chưa có lớp mô-tơ điện riêng. Không đưa tệp nguồn riêng vào ZIP.
- **Kiểm tệp** · 1.074 WAV mono PCM 16 bit 44,1 kHz, tổng 1.069,25 giây. Đỉnh WAV cao nhất −2,87 dBFS. Đỉnh MP3 sau giải mã cao nhất −2,01 dBFS. Đối chiếu SHA-256 của các tệp rời trong ZIP với bản gốc, kiểm CRC cả hai gói. Mỗi định dạng có 1.074 mã băm khác nhau.
- **Kiểm trang** · Mở HTML giải nén bằng Chromium ngoại tuyến, giải mã 1.074/1.074 bản, không có yêu cầu mạng. Kiểm phát A → B → C, dừng, chọn đủ 20 khẩu, chọn riêng từng tiếng, lọc, bỏ, ghi chú, tải MP3, xuất JSON, tải lại và nhập phiếu. Kiểm bố cục ở các chiều rộng 360, 390, 768, 1.024 và 1.320 px. Công cụ và nhật ký ở `work/`.

### Hoạt ảnh trên trang nghe · 01/01/2027

Bấm ▶ hoặc **Nghe A → B → C**. Khi tua trên sóng âm, lặp, dừng hoặc đổi mục, khung hình lấy thời gian từ trình phát. Có thể kéo mô hình để xoay và bấm **Đặt lại góc**. Dữ liệu âm thanh và mã phiếu giữ nguyên. Hai tệp ZIP không đổi.

- Nhúng hình học của 20 khẩu từ `assets/export/sung/`, lắp theo `GunParts` và `GunLoadout`. Dùng rãnh chuyển động của `GunClips` để chạy từng bộ phận, cả vật rời như băng và kẹp đạn. Đồng bộ những đoạn ngắn và đoạn ghép theo mốc trong bản phối. Hiển thị khẩu súng riêng, không dựng nhân vật.
- Độ giật toàn khẩu, lửa đầu nòng, khói, đường văng vỏ và cảnh va chạm là minh họa trên trình duyệt. Một số thao tác dùng chung lấy M4A1 làm mẫu. Chưa đối chiếu cảm giác với camera hoặc nhân vật trong Studio.
- Kiểm Chromium ngoại tuyến trên 358 mục, 1.074 bản âm, lấy mẫu 2.148 khung hình. Kiểm nghe nối tiếp, tua, lặp, đổi bản, dừng, đổi khẩu, xoay, đặt lại góc, xuất và nhập phiếu. Bản HTML trước khi thêm hoạt ảnh nằm ở `work/before-motion.html`. Công cụ cục bộ gồm `work/rig.luau`, `work/motion.py`, `work/integrate.py`, `work/check-motion.py` và `work/sync.py`.

## Chốt bản nghe ngày 01/01/2027

- Phiếu `gd63-abc-v2` lúc `2027-01-01T14:32:11.508Z` có đủ 315 mục của 20 khẩu và 23 mục dùng chung. A có 183, B có 46, C có 109. Không có mục bỏ cả ba, mã trùng, mã lạ, ghi chú hay lựa chọn lệch tên tệp. 20 mục `preview` còn trống đều là đoạn ghép nghe nhanh. Giữ trống cả 20.
- Thư mục ngoài repo `extraction-game-chay-thu/GD6.3-am-thanh-sung/ABC-v2/Da-chot-20270101/` chứa bản sao phiếu gốc, `Danh-sach-da-chot.csv`, `manifest.json`, 338 WAV và 338 MP3. Mã SHA-256 của phiếu gốc là `a9ebe0acb351e6615fc40be4d11233c95d366bc2f0ce1dfa46f7040d9dc6733d`.
- Nhập lại phiếu trên trang ngoại tuyến và so đúng từng lựa chọn. 338 MP3 trùng từng byte với bản trên trang, giải mã được. 338 WAV khớp mã băm gốc, đúng số mẫu, mono PCM 16 bit 44,1 kHz và có tín hiệu. Không phối lại âm thanh. Giữ nguyên bản ghép và tiếng rời khi Tuán chọn khác chữ. Tránh phát chồng hai lớp cùng thao tác trong bước tích hợp.
- Bộ M134 giữ bản A cho lấy đà, quay đều, dừng và hủy. Chưa có lớp mô-tơ điện riêng. SPAS-12 có tiếng cửa nạp và nhả khóa, chưa tách `ShellTouch` và `BoltClose` thành mục chấm độc lập. Đây là giới hạn của bản thử. Không còn mục nào cần điền trên phiếu.

Mỗi ô ghi mã thao tác theo lựa chọn của Tuán. Ghép tiền tố, mã thao tác và chữ A/B/C bằng dấu gạch dưới để có tên tệp. Ví dụ `m4_sup_C.wav` là bản giảm thanh M4A1.

| Súng và tiền tố | A | B | C |
|---|---|---|---|
| Glock 17 (`glock_17`) | `dry`, `inspect`, `magin`, `slide` | `far`, `magout` | `live`, `sup`, `reload`, `reloadEmpty`, `release`, `return` |
| Colt Python (`colt_python`) | `dry`, `inspect`, `lever`, `open`, `eject`, `spin`, `hammer` | `live`, `far`, `reloadEmpty`, `round` | `close` |
| Desert Eagle (`desert_eagle`) | `reload`, `reloadEmpty`, `dry`, `inspect`, `release`, `magout`, `magin`, `slide`, `return`, `hammer` | `live`, `sup`, `far` | — |
| Uzi (`uzi`) | `live`, `live8`, `sup`, `sup8`, `far`, `reload`, `reloadEmpty`, `dry`, `selector`, `inspect`, `release`, `magout`, `magin`, `bolt` | — | `pull` |
| MP5 (`mp5`) | `live`, `live3`, `live8`, `sup`, `sup3`, `sup8`, `far`, `reload`, `reloadEmpty`, `dry`, `selector`, `release`, `magout`, `magin`, `drop` | `inspect`, `bolt` | `pull`, `slap` |
| P90 (`p90`) | `live`, `live8`, `sup`, `sup8`, `far`, `reload`, `reloadEmpty`, `dry`, `selector`, `inspect`, `release`, `magout`, `magin`, `lift`, `hook` | — | `pull`, `bolt` |
| Vector (`vector`) | `live`, `live2`, `live8`, `sup`, `sup2`, `sup8`, `dry`, `selector`, `release` | — | `far`, `reload`, `reloadEmpty`, `inspect`, `magout`, `magin`, `pull`, `bolt` |
| Hai nòng (`hai_nong`) | `dry`, `selector`, `break`, `shut` | `eject` | `live`, `both`, `far`, `reload`, `reloadEmpty`, `inspect`, `lever`, `shell` |
| Remington 870 (`remington_870`) | `dry`, `inspect`, `gate` | — | `live`, `cycle`, `sup`, `far`, `reload`, `reloadEmpty`, `interrupted`, `shell`, `pumpback`, `pumpforward`, `pullcheck`, `racks` |
| SPAS-12 (`spas_12`) | `dry`, `selector`, `modebutton` | — | `live`, `cycle`, `sup`, `far`, `reload`, `reloadEmpty`, `interrupted`, `inspect`, `gate`, `shell`, `pumpback`, `pumpforward`, `bolt`, `racks` |
| AK-47 (`ak_47`) | `reload`, `reloadEmpty`, `dry`, `selector`, `magin`, `hook` | `release` | `live`, `live8`, `sup`, `sup8`, `far`, `inspect`, `magout`, `pull`, `bolt` |
| M4A1 (`m4`) | `live`, `live3`, `live8`, `far`, `reload`, `reloadEmpty`, `dry`, `selector`, `inspect`, `release`, `bolt` | `magin`, `tap`, `pull`, `cover` | `sup`, `sup3`, `sup8`, `magout` |
| AUG (`aug`) | `live`, `live8`, `sup`, `sup8`, `far`, `reload`, `reloadEmpty`, `dry`, `selector`, `inspect`, `magin` | `release`, `magout` | `pull`, `slap`, `bolt` |
| SCAR-L (`scar_l`) | `live`, `live8`, `far`, `reload`, `reloadEmpty`, `dry`, `selector`, `inspect`, `release`, `magout`, `magin` | — | `sup`, `sup8`, `pull`, `bolt` |
| Kar98k (`kar98k`) | `dry`, `up`, `clipin`, `bolt`, `lock`, `safety` | `live`, `cycle`, `sup`, `far`, `eject` | `reload`, `reloadEmpty`, `inspect`, `pull`, `rounds`, `clipout`, `shell`, `racks` |
| SVD (`svd`) | `reload`, `reloadEmpty`, `dry`, `inspect`, `release`, `magout`, `magin`, `hook` | `live`, `sup`, `far` | `pull`, `bolt` |
| AWM (`awm`) | `dry`, `release`, `magout`, `magin` | — | `live`, `cycle`, `sup`, `far`, `reload`, `reloadEmpty`, `inspect`, `up`, `pull`, `eject`, `bolt`, `lock`, `racks` |
| RPK (`rpk`) | `far`, `reload`, `reloadEmpty`, `dry`, `selector`, `inspect`, `release`, `magout`, `magin`, `hook`, `pull`, `bolt` | `live`, `live8` | `sup`, `sup8` |
| M249 (`m249`) | `dry`, `inspect`, `lid`, `boxon`, `belt`, `unbelt`, `lidclose`, `tap` | `live`, `live8`, `far` | `sup`, `sup8`, `reloadEmpty`, `boxoff`, `pull`, `bolt` |
| M134 (`m134`) | `live`, `live8`, `spinShot`, `far`, `dry`, `start`, `hold`, `stop`, `cancel` | `reload`, `reloadEmpty`, `inspect`, `unbelt`, `boxoff`, `boxon`, `belt`, `feed` | — |
| Dùng chung (`kit`) | `draw`, `aim`, `lower`, `zoom`, `swap`, `case`, `case_plastic`, `brass_soft`, `ammo`, `flyby`, `soil`, `steel`, `glass` | `stow`, `case_small`, `wood`, `concrete`, `water`, `body` | `attach`, `detach`, `target`, `armor` |

**Điểm dừng** · Đã chốt các bản nghe. Chưa gửi ra ngoài, tải lên hoặc đưa tiếng vào game. Kiểm trong Studio, trên điện thoại thật và khi hủy thay đạn thuộc bước tích hợp.
