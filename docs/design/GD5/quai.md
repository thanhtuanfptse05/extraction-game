# GĐ5.6 · Cơ chế năm con quái của Hồ Marlow

**Trạng thái:** Tuán duyệt ngày 01/01/2027 (“oke làm code đi.”). Quyết định D-183 đến D-188, D-191, D-192. [Phiếu demo](../../demos/GD5.6-nam-con-quai.md).

 Mọi con số là TẠM, đặt trong Config và Data để chỉnh khi chơi thử.

## Mục tiêu

Thay ba con quái cũ (Chó hoang, Heo bọc giáp, Đầu đàn) bằng năm con có cách đánh khác hẳn nhau: Sói, Lợn rừng, Sói đầu đàn, Linh miêu, Gấu. Làm đủ cơ chế và chạy thử bằng khối tạm trước; hình, model, hoạt ảnh và tiếng kêu làm sau.

## Tuán đã chốt

- Quái là thú thật bị biến đổi, mọc vỏ sừng và gai xương. Con càng mạnh vỏ càng dày.
- **Mỗi con quái có một cấp, và vỏ thân đúng bằng cấp đó** (Tuán, 01/01: "cấp nào vỏ nấy"). Sói và Linh miêu cấp 1. Theo số vỏ đã đề xuất thì Lợn rừng cấp 2, Sói đầu đàn cấp 3, Gấu cấp 4.
- **Sói:** đi bầy, tản ra vây, thay phiên lao vào. Chỉ có đòn cắn lướt: gầm, lao tới đớp một cái, chạy qua rồi về vòng vây; lăn né được. Con cuối cùng bỏ chạy về ổ.
- **Lợn rừng:** vỏ thân dày, húc thẳng. Húc trượt mà đâm vào cây, đá, tường thì choáng; ở chỗ trống thì chỉ trượt dài rồi quay lại. Bị áp sát thì hất nanh đẩy bạn lùi.
- **Sói đầu đàn:** hú để gọi sói quanh đó và cho bầy đánh dồn một lúc; bắn vào đầu lúc đang hú thì ngắt. Nó chết trước thì bầy hoảng vài giây rồi đánh tiếp.
- **Linh miêu:** đi một mình, nấp trong bụi, đang nấp thì không hiện dấu gì, dấu ! chỉ hiện ngay trước khi vồ từ xa (D-194), sau đó ở lại cào tới cùng.
- **Gấu:** hiếm và mạnh nhất. Thấy bạn thì đứng thẳng gầm dọa; lùi ra thì tha; ở lại, tới gần hay bắn thì nó lao vào. Tát rộng phía trước, dậm đất làm choáng quanh nó, yếu máu thì nổi điên.

## Thông số (TẠM)

Người chơi có 100 máu, đi 12, chạy 20 stud mỗi giây. Cấp vỏ và cấp xuyên theo đúng luật giáp và đạn. Bắn vào đầu luôn xuyên vỏ và đau thêm 50%.

| | Sói | Lợn rừng | Sói đầu đàn | Linh miêu | Gấu |
|---|---|---|---|---|---|
| Cấp | 1 | 2 | 3 | 1 | 4 |
| Máu | 80 | 160 | 180 | 70 | 600 |
| Vỏ thân | cấp 1 | cấp 2 | cấp 3 | cấp 1 | cấp 4 |
| Đi / chạy (stud mỗi giây) | 8 / 18 | 7 / 13 | 8,5 / 17 | 8 / 20 | 7 / 16 |
| Tầm nhìn (stud) | 50 | 46 | 55 | 45 | 50 |
| Đòn chính | cắn 12 | húc 30 | cắn 20 | vồ 30 | tát 40 |
| Đòn phụ | không | hất 15, đẩy 8 stud | hú | cào 10 mỗi 0,6 giây | dậm 25 quanh 12 stud |
| Cấp xuyên của đòn | 1 | 2 | 3 | 1 | 4 |
| Báo trước đòn chính | 0,4 giây | 0,8 giây | 0,4 giây | 0,6 giây | 0,6 giây |
| Trạng thái xấu | chảy máu 30% | gãy xương 25% khi húc | chảy máu 35% | chảy máu 50% khi vồ | gãy xương 30% khi tát, choáng khi dậm |
| Kinh nghiệm | 40 | 60 | 90 | 60 | 150 |

Số riêng từng con:

- **Sói:** vây cách 14 stud; tối đa 2 con lao vào cùng lúc, bầy còn 3 con trở xuống thì 1 con. Lúc lao nhanh 26 stud mỗi giây.
- **Lợn rừng:** húc khi cách 12 đến 40 stud, chạy 30 stud mỗi giây, nghỉ 5 giây giữa hai lần húc. Đâm vật cứng thì choáng 3 giây.
- **Sói đầu đàn:** hú 2 giây, gọi sói trong 150 stud, sau đó tối đa 4 con lao vào cùng lúc trong 8 giây. 25 giây mới hú lại. Nó chết thì bầy lùi ra 4 giây.
- **Linh miêu:** vồ khi cách 12 đến 25 stud.
- **Gấu:** gầm dọa khi bạn trong 40 stud. Nó đánh nếu bạn tới gần hơn 20 stud, ở lại quá 5 giây, hoặc bắn nó. Ra xa hơn 50 stud thì nó thôi. Tát quét 120 độ trước mặt, tới 8 stud. Dậm đất báo trước 1 giây, nghỉ 8 giây. Dưới 30% máu thì nhanh hơn 25%.

## Đồ rơi (TẠM)

Dùng bốn món đồ quái đã có: thịt sống, xương, da thú, răng thú.

| Con | Số món | Hay ra |
|---|---|---|
| Sói | 1 đến 2 | thịt, da, xương |
| Lợn rừng | 2 đến 3 | thịt nhiều, da |
| Sói đầu đàn | 2 đến 3 | da, răng, hiếm khi có nhẫn vàng |
| Linh miêu | 1 đến 2 | da, răng |
| Gấu | 4 đến 5 | đủ cả bốn món |

Phần thưởng chính khi hạ bầy lớn hay Gấu là các hòm trong ổ của chúng.

## Chỗ xuất hiện trên Hồ Marlow (TẠM)

Giữ nguyên 7 ổ (mỗi trận mở 4) và 10 chỗ trong rừng (mỗi trận dùng 5). Hiện mỗi chỗ trộn ngẫu nhiên các loại; đổi thành mỗi chỗ một loại:

| Chỗ | Mỗi trận |
|---|---|
| 2 ổ sói | mỗi ổ 5 Sói và 1 Sói đầu đàn |
| 1 ổ lợn | 3 Lợn rừng |
| 1 hang gấu | 1 Gấu |
| 2 nhóm sói trong rừng | mỗi nhóm 3 Sói |
| 1 nhóm lợn trong rừng | 2 Lợn rừng |
| 2 chỗ phục kích | mỗi chỗ 1 Linh miêu, ở bụi gần nhất |

Tổng 26 con một trận, trước là khoảng 39. Ít con hơn vì mỗi con giờ khó hơn.

## Giả định của Claude

Đã nằm trong bản Tuán duyệt, chưa hỏi riêng từng điểm. Chơi thử thấy không hợp thì đổi.

1. Sói cuối bầy về tới ổ, hoặc bầy không có ổ, thì quay lại đánh.
2. Sói đầu đàn đứng phía sau bầy, thỉnh thoảng lao vào cắn lướt; không bao giờ bỏ chạy.
3. Ổ lợn 3 con và hang gấu 1 con là ít hơn mức 5 đến 8 con mỗi ổ Tuán đặt ngày 23/12.
4. Đồ rơi riêng từng con (nanh, vuốt) để làm cùng đợt hình, vì mỗi món cần icon.
5. Cú đẩy của Lợn rừng và choáng của Gấu có tác dụng lên người chơi và lính, không lên quái khác.
6. Cấp xuyên của đòn đánh cũng bằng cấp của con quái.
7. Ba mức Dễ, Thường, Khó dùng chung chỉ số quái.

## Không làm trong đợt này

Model, hoạt ảnh, tiếng kêu, icon, trùm, quái của map khác. Không đổi lính.

## Coi là đạt khi

- Chơi thử với khối tạm, nhìn là phân biệt được 5 con qua cách đánh.
- Lăn đúng lúc thì tránh được mọi đòn; đòn chỉ gây sát thương khi thật sự chạm.
- Đi một mình với giáp cấp 2 hạ được bầy 3 Sói; gặp Gấu thì lùi ra là thoát.
- Dụ Lợn rừng đâm vào cây thì nó choáng.
- Lính và cách rơi đồ, tính kinh nghiệm cũ vẫn chạy đúng.

## Trong code

| Phần | Tệp |
|---|---|
| Số của từng đòn, bộ bài chia quái cho các chỗ | `src/Shared/Config/Monsters.luau` |
| Máu, cấp, tốc độ, tầm nhìn, kinh nghiệm | `src/Shared/Data/Enemies.luau` |
| Đồ rơi | `src/Shared/Data/LootTables.luau` |
| Cách đánh | `src/Server/Services/MonsterBrain.luau`, phần tính ở `src/Shared/Util/MonsterTactics.luau` |
| Khối tạm bốn chân và tư thế (bỏ khi có model) | `src/Server/Services/MonsterRig.luau`, `src/Shared/Config/MonsterLook.luau`, `src/Client/Controllers/MonsterPoseController.luau` |
