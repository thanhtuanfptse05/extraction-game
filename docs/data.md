# Lưu dữ liệu người chơi

Phiếu G2.1. Code: `src/Server/Services/DataService.luau`, logic thuần `src/Shared/Util/Profile.luau`, số tạm `src/Shared/Config/Data.luau`, test `tests/Profile.spec.luau`.

## Cách lưu

- Thư viện: ProfileStore 1.0.3 (wally, `[server-dependencies]`). Sau khi clone hoặc kéo nhánh mới chạy `wally install`. Tắt `rojo serve` trước khi chạy `wally install` rồi mở lại (Rojo 7.7.1 sập nếu thư mục gói đổi lúc đang serve).
- Mỗi người chơi một hồ sơ, khóa `Player_<UserId>`.
- **Khóa phiên:** một hồ sơ chỉ mở ở một server. Người chơi vào server khác thì server cũ đuổi họ ra (`data.session_taken`), nên không nhân đôi được đồ giữa hai server.
- Lưu tự động mỗi 300 giây (mặc định của ProfileStore), khi rời game và khi server tắt.

## Bản Dev và bản chính

| Nơi chạy | Kho dữ liệu |
|---|---|
| Game chính (`game.GameId` bằng `Config/Data.mainGameId`) | `ExtractionGame_Main_v1` |
| Mọi nơi khác: game Dev, Studio, place lạ | `ExtractionGame_Dev_v1` |
| Studio có `workspace.StudioTestNoSave = true` | kho giả trong bộ nhớ, tắt Play là mất |
| Studio chưa bật API Services | ProfileStore tự dùng kho giả |

`mainGameId = 0` nghĩa là chưa có game chính: mọi nơi đều dùng kho Dev. Chỉ ghi GameId của game chính vào Config khi Tuán đã tạo game chính.

## Quy tắc không mất đồ

1. **Không bao giờ chơi với hồ sơ trống khi tải lỗi.** Tải quá `loadTimeout` giây, hồ sơ hỏng, hồ sơ do server bản mới hơn lưu: đuổi người chơi (`data.load_failed`), không sửa gì trong kho.
2. Chỉ sửa dữ liệu qua `DataService.get(player)`, và chỉ khi hàm này trả về bảng (hồ sơ đang mở).
3. Đồ mang vào trận phải được ghi vào hồ sơ trước khi trận bắt đầu, và cờ `inRaid` bật cùng lúc (làm khi có kho đồ).
4. Thoát giữa trận tính là chết (D-010): cờ `inRaid` còn bật lúc vào game thì `Profile.resolveQuitInRaid` xử lý như chết.

## Đổi cấu trúc hồ sơ

1. Tăng `Profile.VERSION`.
2. Thêm bước `STEPS[n]` trong `Util/Profile.luau` nâng hồ sơ từ bản `n` lên `n + 1`. Không xóa bước cũ.
3. Sửa `Profile.template()` cho đúng bản mới.
4. Thêm test nâng cấp từ hồ sơ bản cũ trong `tests/Profile.spec.luau`.

Trường mới chỉ thêm (không đổi tên, không đổi kiểu) thì `Reconcile` của ProfileStore tự điền giá trị mặc định, không cần bước nâng cấp. Vẫn tăng `VERSION` nếu cần biết hồ sơ nào đã có trường đó.

## Thử trong Studio

- Thử nhanh: đặt `workspace:SetAttribute("StudioTestNoSave", true)` phía server, dữ liệu không ra kho thật.
- Thử lưu thật: cần game Dev đã publish và bật Game Settings > Security > Enable Studio Access to API Services. Bỏ `StudioTestNoSave`, Play, Stop, Play lại.

## Trường tạm

`stats.extracted`, `stats.died`: số trận đã rút và số lần chết, để kiểm phần lưu. Chỉ in ra Output, chưa hiện cho người chơi.
