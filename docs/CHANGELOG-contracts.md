# Lịch sử hợp đồng

Ghi mỗi lần tăng `src/Shared/Contracts/Version.luau`.

## v0 - 2026-12-16 (S0)
- Tạo `Version`, `Ids` (tiền tố ID), `Types` (chỉ có `Size3`).
- Chưa có hợp đồng asset: thêm sau khi Tuán duyệt bản thiết kế art bible (cổng thiết kế trước).

## v1 - 2026-12-16 (đợt 2 chặng A)
- `Types`: thêm kiểu vật phẩm (`ItemDef`), vũ khí (`GunDef`, `MeleeDef`), kẻ địch (`EnemyDef`), bảng tỉ lệ rương (`LootTable`), bộ đồ mẫu (`Kit`), túi đồ (`Inventory`, `Stack`).
- Thêm `Remotes.luau`: tên và tham số mọi Remote của chiến đấu và lục đồ.
- Thêm dữ liệu mẫu chặng A trong `src/Shared/Data/` (Claude viết, Tuán đồng ý 16/12; Codex nhận lại vùng này từ giai đoạn sau). Mọi con số là thông số tạm.
- Tăng version để PR được sửa `Data/` (luật vùng sở hữu).

## v1, bổ sung - 2026-12-16 (đợt 3 chặng A, A7)
- Chỉ thêm, không tăng version: `Types` thêm `RaidStatus`, `RaidSummary`; `Remotes` thêm `NewRaid`, `ExtractState`, `RaidEnded`, `RaidStarted`.
