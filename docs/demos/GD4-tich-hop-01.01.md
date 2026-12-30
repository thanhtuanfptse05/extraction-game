# Phiếu demo 01.01 · Hồ sơ người chơi

- Mã việc `GD4-tich-hop-01.01` · Codex · nhánh `codex/tiep-quan-gd4-tich-hop`
- **Trạng thái cổng 1 · Đã duyệt ngày 30/12/2026**
- **Cổng 2 · Tuán duyệt ngày 30/12/2026, CX-036. [Lưu bền trên Dev](../tasks/GD4-luu-ben-Dev.md) tách riêng, chưa đo.**
- [Sổ 97 mục](../tasks/GD4-tich-hop.md) · [Hồ sơ](GD0.4-ho-so-ban-2.md) · [Lưu dữ liệu](G2.1-nen-luu-du-lieu.md) · [Phòng và kho](GD2.2-phong-rieng.md)

## Mục tiêu

Kiểm tra việc đọc lại hồ sơ sau khi chuyển đồ và vào lại căn cứ. Đối chiếu số tiền, số lượng, UID, ô lưu, ô an toàn và vị trí xuất hiện theo quy tắc của bản gốc. Không áp dụng cơ chế nhóm 01.02.

## Bổ sung đã duyệt · CX-035

**01.01-A · P1** · Nhân vật rơi về sảnh sau khi tải hồ sơ. Tuán duyệt sửa `src/Server/Services/BaseSpawnService.luau` và thử lại cả ba điểm. Ngoài thay đổi này giữ nguyên phạm vi dưới đây.

### Tái hiện trên 3d4cbff

- Play trên build căn cứ cục bộ. Cả hai lần mở lại hồ sơ giả đều chọn phòng nhưng kết thúc ở sảnh. Lần có đo, CharacterAdded đặt tại (-2, 403, 8), ngay sau đó chuyển về (0, 103, 0), sau 1,5 giây tại (0,3 / 3 / 0). [Dữ liệu trước sửa](bang-chung/GD4-01.01/play.json) · [Vị trí sai](bang-chung/GD4-01.01/Settled.jpg).
- [Trước chuyển](bang-chung/GD4-01.01/Before.jpg) · [Mở lại rương](bang-chung/GD4-01.01/Reopened.jpg) · [Sau khi tải lại và đưa nhân vật tới rương](bang-chung/GD4-01.01/After.jpg). Tiền 137 do ca thử đặt, băng ở ô rương 9, nước ở ô an toàn 1 và UID giữ nguyên. Kho giả dùng lại cùng UserId trong một server, mô phỏng đóng và mở phiên qua hàm dịch vụ.

## Phạm vi

So bản gốc và bản tích hợp tại cùng mốc `3d4cbff` trước khi thêm cơ chế. Chỉ cập nhật phiếu, sổ, tiến độ, sổ quyết định và bằng chứng. Nếu cần sửa code, ghi ca tái hiện, đường dẫn và xin duyệt bổ sung trước khi sửa. Không thay luật, UI, model, cấu hình gốc, map hay dữ liệu thật.

## Cách thử sau khi Tuán duyệt phiếu

1. Dùng worktree tích hợp đã mở đúng nhánh. Build căn cứ từ base.project.json. Mở bản sao cục bộ, dùng kho giả. Xác nhận StudioUseRealData không bật.
2. Ghi số tiền và vị trí đồ của một hồ sơ thử đã nhận gói. Chọn hai món có UID khác nhau. Để một món trong balo, chuyển một món sang ô trống trong rương. Ghi ô an toàn và vị trí trong phòng.
3. Đóng giao diện, mở lại và đối chiếu. Rời rồi vào lại với cùng hồ sơ thử trong cùng máy chủ còn chạy, xác minh đã tải lại hồ sơ. Nếu chưa thể giữ cùng UserId và kho qua hai phiên, ghi CHƯA ĐO cho đăng nhập lại. Không suy từ kết quả qua JSON hoặc khởi động lại máy chủ kho giả.
4. So số tiền, UID, số lượng, ô thưa và vị trí xuất hiện khi vào lại trong phòng. Ghi Output và ảnh trước/sau. Tuán kiểm tra trực tiếp rồi xác nhận hoặc ghi lỗi cho 01.01.

## Kết quả ban đầu ngày 30/12/2026

- Lune đạt 798/798 trên 90 tệp, gồm các ca Profile cho rương, UID, nâng hồ sơ và kho giả. StyLua đạt, Selene 0 lỗi và 0 cảnh báo.
- Rojo build cả hai place, check-places đúng vai với 40 module dịch vụ mỗi bên, xuất 735 khóa. Chưa có tools/validate trên bản này.
- Log tại build/baseline.txt và build/*.log trong worktree tích hợp. Bản sao Studio đã kiểm ở chế độ Edit trong Pha A. Chưa Play 01.01, chưa kiểm trên máy thật, chưa có ảnh nghiệm thu.

## Kiểm tra sau sửa · Studio PC

Đặt nhân vật sau khi LoadCharacterAsync hoàn tất. Bỏ qua nếu người chơi đã rời hoặc nhân vật không còn trong game. Không thay đổi cách chọn điểm, dữ liệu hoặc giao diện.

| Ca | Quan sát | Kết quả |
|---|---|---|
| Hồ sơ mới | 0 tiền, quyền nhận gói bật, đứng tại (-8, 3, -60) và nhận được gói cạnh NPC | [Đạt](bang-chung/GD4-01.01/NewPlayer.jpg) |
| Chuyển đồ | Băng từ balo 3 sang rương 9, nước từ balo 7 sang ô an toàn 1. Đóng và mở lại rương | [Trước](bang-chung/GD4-01.01/FixBefore.jpg) · [Sau](bang-chung/GD4-01.01/FixReopen.jpg) |
| Lần tải 2 | Tạo lại phòng, nhân vật ở trong phòng sau 5 giây | [Đạt](bang-chung/GD4-01.01/Room1.jpg) |
| Lần tải 3 | Gắn cờ về bãi xe bằng DataService.setArrival. Đứng tại bãi xe, cờ được tiêu thụ | [Đạt](bang-chung/GD4-01.01/Parking.jpg) |
| Lần tải 4 | Trở lại phòng, đứng ổn định sau 5 giây, mở được rương | [Phòng](bang-chung/GD4-01.01/Room2.jpg) · [Rương](bang-chung/GD4-01.01/FixAfter.jpg) |
| Đối chiếu | Giữ 137 tiền, 10 UID khác nhau, 99 đơn vị trên người và trong rương, đúng từng ô, trang bị và bố cục | [Dữ liệu](bang-chung/GD4-01.01/fixed.json) |
| Kết nối mới | Chưa đăng nhập lại từ client mới với cùng UserId. Dừng Play làm mất kho giả | CHƯA ĐO |

**Cách thử và giới hạn.** Mở bản build căn cứ bằng Studio, PlaceId và GameId đều 0. Bản thử trong Edit chặn hai đường gọi DataStoreService của ProfileStore và GunTuningService trước Play. Ghi nhận 4 yêu cầu mở kho bị chặn, không đọc hoặc ghi kho thật. Dùng chức năng nhận gói và MoveItem qua client. Cấp mẫu 137 tiền trong kho giả. Đưa nhân vật tới cạnh rương để kiểm tra đồ. Không dịch chuyển thủ công trong năm giây đo từng điểm sinh.

Trong cùng máy chủ, gọi lại logic rời của phòng, túi đồ và hồ sơ, xác nhận phiên và túi đã được giải phóng. Chờ hai giây, nạp cùng UserId qua DataService, mở lại túi, tạo phòng và gọi luồng sinh nhân vật. Ba lần đều có bảng hồ sơ mới. Đây là mô phỏng vòng đời phiên. Chưa thử mất kết nối mạng, lưu bền, chuyển place thật hay điện thoại.

Output ghi dùng kho giả, đúng điểm room. Cảnh báo dò API và menu súng do chặn truy cập chủ động. Có lỗi TexturePack, HTTP 429 và tài nguyên yêu cầu place hợp lệ ở bản cục bộ. Chưa xác nhận chất lượng hiển thị asset trên bản phát hành. Đã dừng Play, bỏ thay đổi tạm trong Studio và giữ nguyên place đám mây.

**Máy kiểm sau sửa.** StyLua đạt, Selene 0 lỗi và 0 cảnh báo, Lune 798/798, build và kiểm hai place đạt với 40 module dịch vụ mỗi bên. Xuất 735 khóa. Không có tools/validate ở mốc này. Log trong build/results-0101.txt và build/*-0101.log.

## Tiêu chí qua cổng 2

- [x] Hồ sơ thử đọc lại đúng tiền, món, ô và vị trí theo thiết kế, không mất hoặc nhân đồ.
- [x] Có bằng chứng thử lại cùng hồ sơ giả. Cảnh báo tài nguyên được ghi riêng ở trên.
- [x] Tuán nghiệm thu phạm vi kho giả theo CX-036.
