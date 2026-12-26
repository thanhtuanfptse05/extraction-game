# Đề xuất bàn, trạm, khu và NPC của căn cứ

> **Bản chép ngày 26/12/2026** từ tài liệu gốc https://claude.ai/artifact/6Q9WpKbA6zdQwPJd6TH4st (chỉ mở được bằng tài khoản của Tuán). Đọc ở đây là đủ, không cần mở bản gốc. Không sửa luật trong tệp này: quyết định mới ghi vào `docs/design/quyet-dinh-moi.md`. Chỉ mục "Kết quả duyệt" là điều đã chốt (D-018); phần đề xuất phía sau giữ để đối chiếu.

16 thg 12, 2026

## Cách đọc tài liệu này

Ngày 16/12 Tuán yêu cầu Claude gợi ý nên có những loại bàn, trạm, khu và NPC nào, dựa trên dữ liệu thiết kế đã có. Mọi thứ trong tài liệu này là đề xuất của Claude, chưa phải quyết định. Mỗi đề xuất ghi rõ nó sinh ra từ quyết định nào đã chốt, để Tuán thấy vì sao nó cần.

Mỗi đề xuất có một mã (B là bàn và trạm, K là khu, N là NPC). Tuán trả lời theo mã: giữ, bỏ, hoặc sửa. Chỉ những gì Tuán duyệt mới được chép sang Cơ chế cốt lõi.

Tài liệu không đặt con số nào. Số cấp của bàn, giá, lượng vật liệu là thông số chỉnh khi test.

## Kết quả duyệt

Tuán trả lời ngày 16/12. Các mục giữ và sửa đã được chép sang Cơ chế cốt lõi, mục 10, phần 4. Phần đề xuất bên dưới giữ nguyên như lúc gửi để đối chiếu.

| Mã | Kết quả | Ghi chú của Tuán |
| --- | --- | --- |
| B1 | Giữ | Ổn |
| B2 | Sửa | Thêm bếp từ sớm |
| B3 | Sửa | Tách riêng bàn trang bị |
| B4 | Sửa | Làm thành một trạm thu hồi hoặc trạm tách đồ riêng |
| B5 | Giữ | Sửa ở bàn của nó |
| B6 | Bỏ | Bàn ở phòng riêng và ở khu clan giống hệt nhau; khu clan có nhiều chức năng khác hơn, đó là lợi thế của clan |
| B7 | Giữ | Về sau phải có thêm cách hiển thị hoặc chỉ dẫn để người chơi biết đồ gửi về hòm |
| B8, giá treo bộ đồ | Giữ | Áp dụng được. Trong tài liệu này nó nằm ở mục “Để sau” của phần bàn và trạm |
| K1 | Bỏ | “Khu chung” là khu của clan, không phải sảnh ngoài, nên sảnh ngoài không có xưởng |
| K2 | Giữ |  |
| K3 | Giữ |  |
| K4 | Giữ |  |
| N1 đến N4 | Giữ |  |
| N5, NPC hồi máu | Thêm | Tuán thêm NPC hồi máu. Máu, đói và khát giữ nguyên giữa các trận, người chơi tự lo ăn uống và hồi máu. Ngày 18/12 Tuán nói rõ: đây là một NPC chữa trị riêng, đứng chung với NPC bán đồ y tế trong khu y tế; hồi máu mất tiền. Phần 4 đã chốt thành D-018 |

## Cái đã có trong thiết kế

Đây là những thứ Tuán đã nêu, dùng làm gốc cho các đề xuất bên dưới.

| Loại | Đã có | Nguồn |
| --- | --- | --- |
| Khu trong căn cứ | Khu thương nhân, khu nhận nhiệm vụ, khu tập bắn chung, khu xuất phát (bãi xe địa hình và bảng điều khiển), thang máy lên phòng riêng | D-012, D-013 |
| Khu trong căn cứ | Quán rượu có bàn trao đổi giữa người chơi | D-015 |
| NPC | Sáu thương nhân: vũ khí, nhu yếu phẩm, đồ y tế, trang bị, vật liệu, linh tinh. NPC linh tinh đứng giữa và là NPC duy nhất mua đồ | D-012, D-015 |
| NPC | NPC nhiệm vụ khởi đầu, phát gói khởi đầu | D-012 |
| Bàn | Bàn chế tạo, bàn vũ khí, bàn y tế, bàn nâng cấp. Có cả trong phòng riêng và ở khu chung. Bàn có cấp, nâng bằng vật liệu | Mục 10 phần 4, chưa chốt |
| Phòng riêng | Rương chứa đồ, phòng dạng lưới ô tự sắp xếp, nâng cấp cho rộng hơn | D-012, mục 10 phần 4 |
| Nhóm đồ chế được | Rương, vũ khí, giáp, đạn, đồ y tế, đồ ăn, đồ linh tinh | Mục 10 phần 4, chưa chốt |

## Ghép nhóm đồ với NPC và bàn

Ý chính của cả bản đề xuất: mỗi nhóm đồ có một NPC bán nó và một bàn để chế hoặc sửa nó. Người chơi nhìn vào một món là biết mua ở đâu và làm ở đâu. Cột NPC là điều Tuán đã nêu. Cột bàn là đề xuất của Claude, trừ ba bàn Tuán đã gọi tên.

| Nhóm đồ | NPC bán | Bàn chế và sửa (đề xuất) |
| --- | --- | --- |
| Vũ khí, đạn | NPC vũ khí | Bàn vũ khí |
| Giáp thân, giáp đầu, mũ đặc biệt, balo, đèn | NPC trang bị | Bàn chế tạo, hoặc một bàn trang bị riêng (xem B3) |
| Đồ y tế, đồ y tế quân sự | NPC y tế | Bàn y tế |
| Đồ ăn, nước | NPC nhu yếu phẩm | Bàn chế tạo, hoặc một bếp riêng (xem B2) |
| Vật liệu | NPC vật liệu | Tháo đồ ở bàn chế tạo (xem B4) |
| Rương, đồ linh tinh | NPC linh tinh, cũng là nơi bán mọi thứ | Bàn chế tạo |

Việc xếp đạn vào NPC vũ khí, balo và đèn vào NPC trang bị là Claude tự xếp. Tuán sửa nếu muốn khác.

## Đề xuất về bàn và trạm

**B1. Chia việc cho bốn bàn Tuán đã nêu**

- Bàn chế tạo: bàn chung cho mọi thứ không thuộc bàn chuyên, gồm rương, đồ linh tinh, và lúc đầu cả giáp lẫn đồ ăn.
- Bàn vũ khí: chế vũ khí (món cần bản vẽ) và đạn.
- Bàn y tế: chế đồ y tế và đồ y tế quân sự.
- Bàn nâng cấp: Claude chưa rõ bàn này nâng cấp cái gì, đang hỏi Tuán.

Vì sao: bảy nhóm đồ chế được đều có chỗ, không nhóm nào bị bỏ sót, mà không phải thêm bàn nào.

**B2. Bếp: chưa thêm lúc đầu**

Đồ ăn và nước là thứ mang vào mọi trận vì có đói và khát (D-011). Có hai cách: nấu ngay ở bàn chế tạo, hoặc tách thành một cái bếp riêng. Claude nghiêng về gộp vào bàn chế tạo lúc đầu, và tách bếp khi danh sách món ăn dài lên. Lý do: mỗi loại bàn thêm là thêm một giao diện, một model và một chuỗi cấp nâng phải làm.

**B3. Bàn trang bị: chưa thêm lúc đầu**

Giáp là một trong ba loại đồ có cấp (D-014) và có sửa giáp. Cũng hai cách như B2. Claude nghiêng về gộp vào bàn chế tạo lúc đầu. Nếu mục 11 (Vật phẩm chi tiết) làm giáp phức tạp lên thì tách.

**B4. Tháo đồ ở bàn chế tạo**

Tuán đã nêu vật liệu có đến từ tháo đồ. Đề xuất: tháo ngay ở bàn chế tạo, không cần trạm riêng. Tháo đồ cũng là lối ra thứ hai cho đồ thừa, bên cạnh việc bán cho NPC linh tinh.

**B5. Sửa đồ ở bàn cùng nhóm**

Tuán đã nêu có sửa đồ ở bàn. Đề xuất: món nào chế ở bàn nào thì sửa ở bàn đó. Đèn và giáp sửa ở bàn chế tạo, hoặc ở bàn trang bị nếu có B3.

**B6. Bàn ở khu chung giữ ở cấp cơ bản, bàn trong phòng riêng mới nâng cấp được**

Tuán đã nêu bàn có ở cả hai nơi. Đề xuất cách phân biệt: bàn chung ai cũng dùng được ngay từ đầu nhưng chỉ chế được món cơ bản. Muốn chế món cao hơn thì phải dựng và nâng bàn trong phòng mình. Vì sao: người mới có chỗ chế đồ ngay, còn người chơi lâu có lý do đầu tư vào phòng riêng. Team căn cứ cũng có lý do dùng chung bàn đã nâng (D-013).

**B7. Hòm nhận đồ**

Một cái hòm trong phòng riêng, là nơi game trả đồ cho người chơi. Nó sinh ra từ ba chỗ đã có: đồ được trả lại khi bị người gian lận giết (D-012), phần thưởng nhiệm vụ là đồ trong lúc balo đang đầy (D-016), và các món giới hạn kiểu kỷ niệm hoặc theo mùa (D-015). Không có nó thì mỗi trường hợp trên phải tự nghĩ một cách đưa đồ.

**Để sau, chỉ ghi lại**

- Kệ trưng bày trong phòng riêng. Khách vào phòng chỉ được nhìn (D-012), nên kệ bày đồ hiếm và danh hiệu là thứ để khách nhìn. Thuộc phần sưu tầm và khoe thành tích mà Tuán đã để sau.
- Giá treo bộ đồ. Mỗi map có trần và sàn về cấp (D-014) nên người chơi giữ nhiều bộ đồ. Một cái giá cất nguyên một bộ và mặc lại bằng một lần bấm sẽ đỡ công soạn tay. Đây là tiện ích, không đổi luật chơi.

## Đề xuất về khu trong căn cứ

**K1. Xưởng chung**

Tuán đã nêu bàn có cả ở khu chung. Đề xuất gom các bàn chung vào một khu gọi là xưởng, đặt cạnh NPC vật liệu, vì người chơi mua vật liệu xong là chế ngay.

**K2. Điểm về sau khi rút là khu xuất phát**

Người chơi rút khỏi trận thì xuất hiện lại ở bãi xe của khu xuất phát, như vừa được xe chở về. Vì sao: khớp với hình ảnh bãi xe địa hình (D-013), và người chơi luôn biết mình đang đứng ở đâu khi về.

**K3. Xếp các khu theo vòng đi sau mỗi trận**

Sau một trận người chơi thường làm bốn việc theo thứ tự: bán đồ, cất đồ, soạn đồ, đi tiếp. Đề xuất xếp khu theo đúng thứ tự đó. Từ bãi xe đi vào là gặp NPC linh tinh ở giữa khu thương nhân (D-015), kế đó là thang máy lên phòng riêng (D-012), rồi quay ra bãi xe. Khu nhiệm vụ nằm sát lối đi này vì trả nhiệm vụ cũng là việc làm thường xuyên. Quán rượu và khu tập bắn nằm vòng ngoài.

**K4. Người mới xuất hiện lần đầu ở khu nhiệm vụ**

Lần đầu vào game, người chơi xuất hiện cạnh NPC nhiệm vụ khởi đầu, vì chuỗi nhiệm vụ đầu là phần dạy chơi (D-016) và gói khởi đầu nhận ở đó (D-012).

**Để sau, chỉ ghi lại**

- Bảng danh vọng: nơi hiện bảng xếp hạng và danh hiệu, đặt ở quán rượu. Thuộc phần sưu tầm và khoe thành tích.
- Quầy lập team căn cứ: thuộc phần 5 của mục 10, sẽ hỏi ở phiếu phần đó.

## Đề xuất về NPC

**N1. Mỗi thương nhân dạy cơ chế của nhóm hàng mình**

Tuán đã chốt hai điều: mức quan hệ tính riêng từng NPC và lên mỗi mức chỉ cần 1 hoặc 2 nhiệm vụ ngắn (D-015); chuỗi nhiệm vụ đầu dạy các cơ chế cơ bản (D-016). Đề xuất ghép hai điều đó lại: nhiệm vụ lên mức quen thuộc của mỗi NPC chính là bài dạy về nhóm hàng của NPC đó.

| NPC | Bài dạy (cơ chế đã chốt) |
| --- | --- |
| NPC nhiệm vụ khởi đầu | Vào trận, rút an toàn, gói khởi đầu, ô an toàn (D-010, D-012, D-013) |
| NPC vũ khí | Bắn, ngắm, lăn né (D-007) |
| NPC trang bị | Balo, trọng lượng, đèn (D-005, D-009, D-014) |
| NPC y tế | Hồi máu và các trạng thái xấu (D-007) |
| NPC nhu yếu phẩm | Đói và khát (D-011) |
| NPC vật liệu | Nhặt vật liệu, tháo đồ, chế tạo (mục 10 phần 4) |
| NPC linh tinh | Lục đồ, mang về bán, tiền nhặt trong trận là vật phẩm (D-009, D-015) |

Vì sao: người mới học từng cơ chế đúng lúc gặp NPC bán thứ đó, và việc mở hàng đi liền với việc hiểu cách dùng hàng.

**N2. Chủ quán rượu**

Một NPC đứng quán, giải thích cách giao dịch và luật phí 5% (D-015). Không bán hàng. Về sau có thể giao nhiệm vụ nếu Tuán muốn.

**N3. NPC sự kiện**

Giữ các món giới hạn kiểu kỷ niệm hoặc theo mùa (D-015), tách khỏi sáu thương nhân. Vì sao: hàng thường của sáu NPC không bị lẫn với hàng có hạn, và khi không có sự kiện thì NPC này vắng mặt mà không ảnh hưởng gì.

**N4. Không thêm NPC sửa đồ và NPC chế đồ**

Sửa và chế đều làm ở bàn (mục 10 phần 4), nên hai việc này không cần NPC. Ghi ra để khỏi làm thừa.

**Để sau, chỉ ghi lại**

- NPC quản lý team căn cứ: thuộc phần 5 của mục 10.
- NPC hồi máu ở căn cứ: chỉ cần nếu máu, đói và khát được giữ nguyên giữa các trận. Claude đang hỏi Tuán điểm này.

## Rủi ro cần để ý

- **Vòng tiền vô hạn.** Giá cố định, hàng NPC không giới hạn (D-015), chế xong ngay và đồ chế ra bán được như thường. Nếu một món chế ra bán lại cho NPC được nhiều tiền hơn tổng tiền mua vật liệu của nó thì người chơi kiếm tiền mãi mà không cần vào trận. Luật cần giữ khi đặt giá: giá NPC mua lại một món chế ra không vượt tổng giá mua vật liệu của món đó. Tương tự, vật liệu tháo ra từ một món không đáng giá hơn giá mua món đó.
- **Rương không giới hạn vẫn có trần kỹ thuật.** Roblox giới hạn dữ liệu lưu của mỗi khóa ở 4 MB (theo thông báo ngày 1/9/2020, Claude chưa đối chiếu lại với tài liệu hiện hành). Roblox cũng giới hạn tổng dung lượng lưu của cả game ở mức 100 MB cộng 1 MB cho mỗi người chơi từng vào game, áp dụng từ đầu năm 2026 (thông báo ngày 7/4/2025). Nghĩa là tính trung bình mỗi người chơi chỉ nên dùng dưới khoảng 1 MB. Luật chơi vẫn có thể ghi là không giới hạn số rương, nhưng bên triển khai cần đặt một trần kỹ thuật.
- **Mỗi loại bàn là một khối việc.** Một bàn mới cần giao diện, model, danh sách công thức và chuỗi cấp nâng. Với đội 1 đến 2 người, B2 và B3 nên chờ tới khi nội dung thật sự cần.
- **Ô an toàn VIP mua bằng Robux.** Ô an toàn lớn hơn giữ được nhiều đồ hơn khi chết, nên đây là lợi thế của người trả tiền. Chuyện này thuộc mục 14 (kiếm tiền), Claude ghi lại để bàn ở đó.

Nguồn cho phần giới hạn lưu trữ của Roblox:

- [DataStore Data Limit Increase](https://devforum.roblox.com/t/datastore-data-limit-increase/752185)
- [DataStores Access and Storage Updates](https://devforum.roblox.com/t/datastores-access-and-storage-updates/3597255)
