# Lớp giao dịch đồ và tiền

Phiếu GĐ0.3. Code: `src/Shared/Util/Transaction.luau` (logic thuần), `src/Server/Services/TransactionService.luau`, test `tests/Transaction.spec.luau`.

## Luật

Mọi thay đổi đồ hay tiền của người chơi ở server đi qua `TransactionService.run`. Một giao dịch hoặc xong hết, hoặc không đổi gì. Đây là chỗ chặn lỗi mất đồ và nhân đôi đồ (P0).

```lua
local places = { TransactionService.body(player, inv), TransactionService.stacks("crate:3", list) }
local done = TransactionService.run(player, "take", places, function(tx)
	return Inventory.takeFrom(list, index, inv, Items.byId, Config.baseCells) > 0
end)
```

1. Khai báo mọi chỗ chứa mà giao dịch đụng tới: túi đồ trên người (`body`), vật chứa, rương, đồ vứt ra (`stacks`), và ví tiền nếu có.
2. Hàm `apply` sửa dữ liệu thật rồi trả về `true` (xong) hoặc `false, "lý do"` (từ chối, ví dụ hết chỗ).
3. Đồ sinh ra (bộ đồ, bốc loot, mua, thưởng) khai báo bằng `tx:create(id, số, lý do)`. Đồ mất đi (dùng, nạp vào băng, chết, bán) khai báo bằng `tx:destroy(id, số, lý do)`. Tiền đổi khai báo bằng `tx:money(số, lý do)`.
4. `apply` không được dừng chờ (`task.wait`, gọi DataStore, gọi mạng). Dừng chờ thì giao dịch bị hủy.

Sau `apply`, lớp giao dịch kiểm:
- Không uid nào nằm hai chỗ cùng lúc.
- Một uid giữ nguyên loại đồ.
- Tổng mỗi loại đồ chỉ đổi đúng bằng phần đã khai báo sinh ra hay mất đi.
- Tiền chỉ đổi đúng phần đã khai báo, và không âm.
- Mọi túi đồ vẫn hợp lệ (`Inventory.validate`: ô, chồng, uid, độ bền, ô an toàn).

Không qua thì mọi chỗ chứa và ví được trả về như lúc trước giao dịch.

## Kết quả

| Kết quả | Nghĩa | Server làm gì |
|---|---|---|
| `ok` | Xong | Ghi nhật ký, báo các Service đăng ký `onCommit` |
| `aborted` | `apply` từ chối (hết chỗ, sai trạng thái) | Không làm gì, không ghi lỗi |
| `error` | `apply` báo lỗi hay dừng chờ | Trả đồ về như cũ, ghi dòng đỏ |
| `invalid` | Kiểm không qua: code đang làm mất hay nhân đôi đồ | Trả đồ về như cũ, ghi dòng đỏ, xử lý như bug P0 |

## Nhật ký

Mỗi giao dịch xong có một dòng: số thứ tự, thời điểm, lý do, người chơi, từng món đổi chỗ hay đổi số lượng (uid, từ đâu, tới đâu, trước, sau), đồ sinh ra, đồ mất đi, tiền. Server giữ `Config/Inventory.historySize` giao dịch gần nhất của mỗi người chơi trong bộ nhớ (`TransactionService.history`). Trong Studio mỗi giao dịch in một dòng ra Output.

Chưa lưu nhật ký ra DataStore. Việc ghi mất đồ mỗi trận PvP để trả đồ khi kẻ gian lận bị khóa (D-029, D-064) làm ở GĐ7.4.

## Đang dùng ở đâu

| Lý do | Service |
|---|---|
| `kit` | InventoryService: phát bộ đồ mẫu |
| `equip`, `unequip` | InventoryService |
| `loot:<bảng>` | ContainerService: bốc đồ khi mở vật chứa lần đầu |
| `take`, `take_all`, `put`, `drop`, `pick_up` | ContainerService |
| `use` | ItemUseService |
| `reload` | WeaponService: đạn rời túi vào băng |
| `death` | RaidService: chết mất đồ |
