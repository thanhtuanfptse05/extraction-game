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

## v2 - 2026-12-16 (A8 đói và khát)
- `Types.ItemKind`: nhóm `"stamina"` đổi thành `"food"` (Tuán duyệt 16/12: đồ hồi thể lực gộp vào nhóm đồ ăn). Đổi kiểu nên tăng version.
- `Types.ItemUse`: thêm `hunger`, `thirst` (tùy chọn).
- `Data/`: nước tăng lực sang nhóm `food`; thêm `item_canned_food`, `item_water_bottle`; bộ đồ mẫu thêm 2 đồ hộp, 2 chai nước; rương thường và rương trại có đồ ăn.

## v2, bổ sung - 2026-12-16 (A9 sửa theo đối chiếu)
- Chỉ thêm, không tăng version: `Types.ItemDef` thêm `rarity` (tùy chọn, chừa sẵn theo ý Tuán). Các bậc độ hiếm chưa chốt, chưa dùng ở đâu.

## v3 - 2026-12-19 (GĐ0.2 hợp đồng vật phẩm bản 3)
- `Types.Stack`: mỗi món là một bản ghi có mã riêng `uid` (bắt buộc), thêm `magAmmo`, `durability`, `maxDurability`, `lock`, `quest` (tùy chọn). Chuyển chỗ giữ uid; gộp chồng thì uid phần gộp vào mất; tạo mới hay tách chồng thì uid mới.
- `Types.ItemLock` mới: `"starter"` (gói khởi đầu), `"quest"` (đồ nhiệm vụ NPC giao) (D-012, D-015, D-052, D-082).
- `Types.ItemKind` thêm `armor`, `helmet`, `headgear`, `light`, `repair`, `material`, `cash`, `quest` (D-014, D-019, D-020, D-055, D-083).
- `Types.ItemDef`: bỏ `rarity` (chưa dùng ở đâu), thêm `rank` (bậc 1..7; giáp, giáp đầu, đạn, đồ sửa giáp thì bậc là cấp; súng không có, D-020, D-054), `durability` (độ bền tối đa khi mới), `ammoType` (loại đạn).
- `Types.GunDef`: `ammo` (id món đạn) đổi thành `ammoType` (loại đạn của nhóm súng, D-020).
- `Types.EquipSlot` thêm `armor`, `head` (một ô đội đầu cho giáp đầu hoặc mũ đặc biệt, D-014). `Types.Inventory` thêm `safe` (ô an toàn, D-012).
- `Remotes.PutItem`, `Remotes.DropItem`: `from` nhận thêm `"safe"`.
- `Data/`: mọi món trừ súng có `rank` (số tạm theo giá), đạn mẫu có `ammoType = "rifle"`, súng mẫu dùng `ammoType`.

## v4 - 2026-12-19 (GĐ1.0 hợp đồng vật phẩm và chiến đấu)
- `Types.GunDef` thêm trường bắt buộc `group` (sáu nhóm súng `GunGroup`, D-022), `falloff` (giảm sát thương theo cự ly), `noise` (bán kính địch nghe tiếng súng), `drawTime` (thời gian cầm lên), `fireModes` (`FireMode`: semi, burst, auto). Tùy chọn: `burstCount`, `pellets`, `pelletSpread`, `pierce`, `statusTraits`. Thêm trường bắt buộc nên tăng version.
- `Types.StatusId`, `Types.StatusEntry`, `Types.StatusTrait` mới (trạng thái xấu D-021; "trauma" là chấn thương, mức do độ mạnh của đòn quyết định). Danh sách chuẩn ở `Types.STATUS_IDS`, nhóm súng ở `Types.GUN_GROUPS` (Types giờ trả về bảng hằng số thay vì bảng rỗng).
- `Types.ItemUse` thêm `cures`, `cureAll`. `Types.ItemDef` thêm `repair` (`RepairSpec`) và `light` (`LightSpec`).
- `Types.MeleeDef` thêm `penTier`, `statusTraits`. `Types.EnemyDef` thêm `armor`, `helmet`, `ammo` (lính), `penTier`, `hide`, `statusTraits` (quái).
- `Types.Stack` thêm `ammoPick` (đạn chọn cho lần thay tới), `fireMode`. Mòn giáp và hao đèn sửa `durability` ngoài giao dịch, lưu lúc hết trận.
- `Types.HitZone`, `Types.HitInfo` mới: một đòn trúng sau khi tính giáp (CombatService phát qua `onHit`).
- `Remotes`: `HitConfirm` thêm `penetrated`; `WeaponState` thêm `ammo`, `magAmmo`, `fireMode`, `drawLeft`; mới `MoveItem`, `SplitStack`, `QuickMove` (túi đồ đầy đủ), `SwitchAmmo`, `SwitchFireMode`, `ToggleLight`, `StatusState`.
- `Contracts/Attributes.luau` mới: tên thuộc tính đặt trên nhân vật, mỗi tên một bên đặt.
- `Contracts/Assets.luau` mới: hợp đồng model (chỗ gắn `Mount`, tên Attachment, `ModelSpec`, đầu nòng). Danh mục model ở `src/Shared/Models/Catalog.luau`.
- Hồ sơ: trường tùy chọn `statuses` (không tăng `Profile.VERSION`); `DataService.getStatuses`, `setStatuses`.
- `ItemUseService.registerUse(kind, handler)`: móc cách dùng riêng theo nhóm món (`canUse`, `onDone`, `replace`).
- `Data/`: tách `Items.luau` thành các file nhóm trong `Data/ItemGroups/` (mỗi file một luồng giữ, `docs/OWNERSHIP.md`); bộ món GĐ1 khoảng 50 món mới (sáu súng, đạn nhiều cấp, giáp và giáp đầu cấp 1 đến 7, đồ sửa, đồ y tế, balo bốn cỡ, đèn); đổi tên hiển thị súng trường, đạn súng trường cấp 1, balo vừa. Mọi số là TẠM.
- Ngoại lệ vùng sở hữu: nhánh `claude/gd1-*` đến `claude/gd4-*` được sửa `src/Shared/Data/` (dữ liệu mẫu tới hết GĐ4).

## v4, bổ sung - 2026-12-19 (GĐ1.6 HUD đổi cấp đạn)
- Không tăng version. `Remotes.WeaponState`: `ammo` là món lần thay tới sẽ thật sự nạp (`CombatMath.nextLoad`), `reserve` là số viên của chính món đó trong balo (trước là tổng mọi cấp cùng loại; bản vẽ GĐ1.6-4a khung 5). Thêm trường tùy chọn `unloaded = { ammo, count, dropped }` gửi một lần sau lần thay đạn đã trả đạn cũ khỏi băng, để máy người chơi báo ngắn.

## v4, bổ sung - 2026-12-19 (GĐ1.2 đồ sửa giáp)
- Không tăng version, chỉ thêm (luồng điều phối đồng ý). `Types.Stack`: trường tùy chọn `points` (đồ sửa giáp: điểm sửa còn lại; nil là còn nguyên `repair.points`; Tuán chọn sửa thừa thì điểm thừa ở lại). `Inventory.copyStack` chép trường này; `Inventory.validate` bắt điểm sai.
- `Remotes`: thêm `Notice` (server tới client, `{ key, args? }`): báo ngắn bằng khóa chuỗi, client hiện bằng `UI/Toast`. Mọi luồng dùng chung.

## v5 - 2026-12-20 (GĐ1.1 ngăn dùng nhanh chứa đồ thật, túi đeo ngực)
- Tuán chọn 20/12 (thẻ "Ô dùng nhanh giữ đồ theo cách nào?": ô chứa riêng), đúng D-084 đến D-087 của Bản thiết kế hợp nhất.
- `Types.Inventory.quick`: từ `{ [number]: string }` (phím tắt ghi id món) thành `{ [number]: Stack }` (ngăn chứa đồ thật như ô balo: mọi món, một món một ô, xếp chồng như balo). Đổi kiểu nên tăng version.
- `Types.ItemKind` thêm `rig` (túi đeo ngực). `Types.EquipSlot` thêm `rig`. `Types.ItemDef` thêm `pouches` (tùy chọn, số ngăn dùng nhanh túi thêm vào).
- `Remotes`: bỏ `SetQuick` (kéo món vào ngăn bằng `MoveItem` tới chỗ `"quick"`); `MoveItem`, `SplitStack`, `QuickMove`, `PutItem`, `DropItem` nhận chỗ `"quick"`; `UseQuick` dùng món trong ngăn của phím (1..`quickMax`); `Inventory` (toClient) thêm `info.quick` (số ngăn đang có).
- `Config/Inventory`: `quickSlots` (4, TẠM) nay là số ô cố định khi không đeo túi đeo ngực (D-086); thêm `quickMax` (7, TẠM, phím 4 đến 0).
- Hồ sơ lên bản 3 (`Profile.VERSION = 3`): bước nâng cấp xóa phím tắt cũ, không mất món.
- `Util/Inventory`: thêm `quickCount`, `fitQuick`, `carried`, `consumeAt`, `toQuick`; `countOf`, `ammoCount`, `pickAmmo`, `consume`, `weight`, `value`, `each` tính cả ngăn dùng nhanh. Code quét `inv.cells` để tìm đạn, đồ dùng, đồ sửa thì đổi sang `Inventory.carried(inv)`.
- `ItemUseService` (móc `registerUse`): `replace(player, def, source?)` nhận thêm `source` (`{ place = "quick", key }` khi bấm phím dùng nhanh).
- `Data/`: ba túi đeo ngực mẫu (`gear_rig_light`, `gear_rig_standard`, `gear_rig_heavy`, 1 đến 3 ngăn, TẠM), chưa vào bảng loot và bộ đồ mẫu tới khi bản vẽ màn balo có ô túi đeo ngực được duyệt.

## v5, bổ sung - 2026-12-22 (GĐ2.0 căn cứ, phòng riêng, rương kho)
- Không tăng version, chỉ thêm. Tên do hai luồng làm GĐ2 đề xuất, luồng điều phối chốt.
- `Types`: `Vitals` (máu, đói, khát mang theo người), `RoomObjectKind` (`chest`, `bench`, `bed`, `rack`), `RoomObjectDef` (cỡ trên lưới phòng; rương kho có `cells`), `RoomAccess` (`own`, `friend`, `invited`), `RoomEntry` (một dòng trong bảng thang máy).
- `Data/RoomObjects.luau` mới (luồng điều phối giữ): `chest_basic` (30 ô), `bench_basic`, `bed_basic`, `rack_basic`. Mọi số là TẠM.
- `Remotes` mới: `TrashItem` (thùng rác ở căn cứ, D-089; luồng căn cứ nhận; `from` nhận cả `"container"` để xóa thẳng món trong rương đang mở), `ElevatorOpen`, `ElevatorList`, `ElevatorGo`, `RoomInvite`, `RoomUninvite`, `RoomState`, `RoomMoveObject`, `BedRest`, `RackWear`, `StarterClaim` (luồng phòng nhận).
- `Remotes.ContainerView` thêm trường tùy chọn `kind`, `cells`, `slots`, `takeOnly`. Vật chứa có `cells` (rương kho) thì khóa `"container"` trong `MoveItem`, `SplitStack`, `QuickMove` và `index` của `TakeItem` là số ô 1..`cells`, không phải thứ tự trong `items`.
- Giá treo bộ đồ (bản vẽ GĐ2.6-2a, 2b): chỗ `"rack"` trong `Util/InventoryMove` (`Context.rack`, `InventoryMove.RACK_SLOTS` = head, armor, rig, backpack, gun1, gun2), `MoveItem` và `QuickMove` nhận `"rack"` với key là tên ô; giá không tách chồng; balo hay túi đeo ngực còn đồ bên trong không tách riêng khỏi giá hay khỏi người. `ContainerService` `SourceView.rack` (giá là một túi đồ, giao dịch qua `TransactionService.inventory(name, inv)` mới); `ContainerView` thêm `rack: RackView?` (`Types.RackView { equipment, inside }`, đồ bên trong chỉ để xem).
- Bảng thang máy: `ElevatorList` thêm tham số thứ hai tùy chọn `people: { RoomPerson }?` (`Types.RoomPerson { userId, name, status }`, `RoomPersonStatus` = friend, invited, none).
- Hồ sơ: trường tùy chọn `lastRaid` ("extracted" | "dead", `Profile.raidEnded` ghi; thoát giữa trận là "dead"), `DataService.lastRaid(player)` chỉ đọc, để báo khi hiện ra ở bãi xe. `NewRaid` ở căn cứ là nút "Vào trận" của bảng ở bãi xe.
- Gói khởi đầu: `StarterOpen` (toServer), `StarterView` (toClient, `Types.StarterView { claimable, recall }`, nil = đóng bảng).
- `Attributes` mới: `InShootingRange` (luồng căn cứ đặt), `RoomOwner`, `Resting` (luồng phòng đặt).
- `Util/InventoryMove`: `Context` thêm `containerCells` (vật đang mở là lưới ô cố định, bảng thưa khóa 1..n) và `containerTakeOnly` (chỉ lấy ra). Hàm mới `take`, `takeAll`, `put` chạy cho cả mảng liền và lưới ô.
- `ContainerService.registerSource(tag, source)`: nguồn vật chứa bên ngoài (`open(player, target)` trả `SourceView { list, name, titleKey, kind?, cells?, takeOnly? }` hoặc nil nếu không được mở; `changed(player, target, view)` gọi sau mỗi giao dịch xong). `open` không được chờ (yield). Trong lúc một rương đang mở, bảng `list` của lần mở là bản đúng: code khác muốn sửa rương đó (thu lại gói khởi đầu...) gọi `ContainerService.close(player)` trước.
- Hồ sơ, trường tùy chọn (không tăng `Profile.VERSION`): `vitals`, `arrival` (hiện chỉ có `"carpark"`), `racks` (theo uid của giá trong `room.objects`). `Profile.getVitals`, `setVitals`, `isNew`, `takeSpawnPoint` (trả `"starter"`, `"carpark"`, `"room"` và xóa `arrival`), `unpackCells`, `packCells` (ô rương khóa chuỗi trong hồ sơ, khóa số khi mở). `DataService.getVitals`, `setVitals`, `setArrival`, `takeSpawnPoint`.

## v5, bổ sung - 2026-12-22 (GĐ2, hành động dùng chung cho phím và cảm ứng)

Chỉ thêm, không tăng version. Theo D-097 (cảm ứng đầy đủ ngay ở GĐ2) và bản vẽ GĐ1.6-9a đến 9d.

- `Contracts/UIActions`: danh sách hành động của người chơi (`sprint`, `roll`, `fire`, `aim`, `reload`, `fire_mode`, `ammo_tier`, `weapon`, `interact`, `bag`, `quick_use`, `light`, `cancel`, `map`), mỗi hành động kiểu `press` hoặc `hold`, có tham số nếu cần (`reload` cấp đạn, `weapon` ô, `quick_use` số ngăn hoặc nil = món đang cần nhất).
- `Util/InputActions`: controller làm hành động gọi `bind(name, handler)` (mỗi tên một bên làm); phím, chuột, nút cảm ứng chỉ gọi `trigger(name, state, arg)`; `setAvailable` và `onAvailableChanged` để màn cảm ứng ẩn hay hiện nút (ví dụ không có `fire` ở căn cứ ngoài khu tập bắn). Hành động `hold` bị tắt khi đang giữ thì nhận `"end"` ngay.

## v5, bổ sung - 2026-12-22 (sảnh căn cứ thay được từng phần)

- `Contracts/BaseMarkers.luau` mới: tên folder `BaseMap`, tag (`BaseSpawn`, `BaseZone`, `BaseLabel`, `RaidGate`, `BaseElevator`, `BaseLobbyExit`, `BaseRoomRow`, `StarterNpc`, `ShootingRange`, `RangeTarget`), thuộc tính (`SpawnKind`, `ZoneId`, `NameKey`, `LabelKind`), các giá trị `SpawnKinds` (`carpark`, `starter`) và `LabelKinds` (`zone`, `npc`). Tag cũ giữ nguyên tên; `BaseSpawn`, `BaseZone`, `BaseLobbyExit`, `BaseRoomRow` là mới. Hợp đồng khối của sảnh: `docs/base-map.md`.
- `Config/Base` bỏ `elevator.tag`, `range.targetTag`, `range.volumeTag` (thay bằng `BaseMarkers.Tags`); `Config/Places.gate.tag` lấy từ `BaseMarkers.Tags.RaidGate`.

## v5, bổ sung - 2026-12-23 (GĐ3.0 tổ chức trận PvE)
- Không tăng version, chỉ thêm. Luồng điều phối GĐ3 chốt; hình dạng tổ đội, lời mời, lỗi điều kiện theo đề xuất của luồng tổ đội. Luật: D-013, D-014, D-020, D-023, D-101, D-102 (phiếu `docs/demos/GD3-to-chuc-tran-pve.md`).
- `Types` mới: `RaidLevel` (easy, normal, hard), `RaidMode` (pve, pvp), `RaidPick` (map, mức độ, chế độ), `LevelRules` (maxSquad, tierMax, tierMin, valueCap, valueFloor), `RaidMapInfo`, `Squad` (bản ghi một tổ đội, đi một mình là tổ đội một người), `SquadInvite`, `EntryFailKind`, `EntryFail` (một dòng "ai thiếu gì"), `SquadWhere`, `SquadMemberView`, `SquadView`, `SquadInviteView`, `InviteTargetWhere`, `InviteTarget`, `RaidTicket` (thông tin trận gửi sang server trận), `MateState` (alive, down, dead, out).
- `Remotes` mới, ở căn cứ (SquadService nhận): `RaidPanelOpen`, `SquadState`, `SquadPick`, `SquadReady`, `InviteListOpen`, `InviteList`, `SquadInvite`, `SquadInviteShow`, `SquadAnswer`, `SquadLeave`, `SquadGiveLead`. `NewRaid` (đã có, không đổi tham số) nay là nút "Vào trận" của trưởng: server kiểm cả tổ đội rồi đưa cả tổ đội vào cùng một server trận.
- `Remotes` mới, trong trận (DownService nhận): `MateList`, `ReviveHold`, `GiveUpHold`, `WatchMate`. Về căn cứ sau khi xem đồng đội vẫn dùng `ReturnToBase`.
- `Attributes` mới trên nhân vật (DownService đặt): `Downed`, `DownEndsAt`, `DownLeft`, `DownCount`, `ReviveBy`, `ReviveEndsAt`. Trên Player: `Squad` (SquadService ở căn cứ, RaidTicketService ở trận), `MateState` (DownService).
- `Config/RaidMaps`: `catalog` (tên, các mức, luật vào từng mức của mỗi map; MAP08 chỉ có mức dễ, chỉ trần; map thử xám mức khó, chỉ ở game Dev) và `defaultPick`. Mọi số là TẠM. Hai khóa tên map `squad.map_first`, `squad.map_test` do luồng tổ đội thêm vào bảng chuỗi cùng các khóa `squad.*` khác.
- `Config/Places.ticket` (TẠM): tên HashMap MemoryStore, thời gian giữ, tuổi tối đa, giây chờ.
- `Util/RaidTicket` mới (logic thuần, `tests/RaidTicket.spec.luau`): `key`, `make`, `validate` (kiểm hình dạng, người có trong tổ đội, hạn), `accepts`, `sameSquad`, `offline` (Studio).
- `Server/Services/RaidTicketService` mới, chạy ở cả hai place: căn cứ gọi `issue(squad, raid, homeBase)` ngay trước khi chuyển place (cùng `raid` là `ReservedServerId` đưa cho `PlaceService`); server trận đọc bản của từng người khi vào, kiểm lại, xóa khỏi MemoryStore, đặt `Squad` trên Player. Đọc bằng `get`, `await`, `mates`, `pick`, `onTicket`. Studio: không đọc MemoryStore; thuộc tính Workspace `StudioSquad = true` (đặt ở Edit) cho mọi người trong server Studio là một tổ đội.
- Thêm sau (PR 151, chỉ thêm): `Config/RaidMaps.panel` (thứ tự map trong bảng điều khiển), `Util/Travel.isDev` (đang chạy ở game Dev, để hiện map chỉ có ở Dev). `PlaceService.send` nhận thêm `reservedId` (cả tổ đội chung một server trận) và `instanceId` (sang một server căn cứ cụ thể).

## v6 - 2026-12-26 (GĐ4-SÚNG, 20 khẩu và phụ kiện)
- `Types.GunDef` bỏ `aimSpreadMul`, thay bằng `spread.aim` (độ lệch khi ngắm ghi thẳng bằng độ). Bỏ trường nên tăng version.
- `Types.GunDef` thêm trường bắt buộc `recoilRecover` (trước là một số chung ở `Config/Combat`), `sprintFireDelay`, `moveMul`, `holsterTime`, `weight`; tùy chọn `aimTime`, `aimWalkMul`, `recoilPitchSemi`, `recoilYawSemi`, `reloadPerShell`, `spinUpTime`, `modeRpm`, `pelletSpreadX`, `pelletSpreadY`, `zoom`.
- `Types.FireMode` thêm `both`, `pump`. `Types.AttachmentSlot`, `Types.AttachmentDef` mới.
- `Data/GunDefs.luau`, `Data/Attachments.luau` sinh từ `tools/gun-balance/xuat.py`. Sáu khẩu mẫu `wpn_*_sample` giữ mã cũ nhưng lấy số của khẩu mang cùng model (Config/Guns.byItem).

## v7 - 2027-01-01 (D-181 ghế giao dịch)
- `Remotes`: bỏ `TradeJoin` (bấm ở bàn), thay bằng `TradeSit` (ngồi xuống một ghế) và `TradeStand` (đứng dậy). `TradeState` không còn trường `waiting`: chỉ gửi khi đã đủ hai người.
- `Attributes`: thêm `Seated`.

## v7, bổ sung - 2027-01-01 (GĐ5.6, năm con quái)
- Không tăng version, chỉ thêm. `Types.EnemyRole` thêm `wolf`, `lynx`, `bear`. `Types.EnemyDef` thêm `level`, `rewardXp` (tùy chọn); `chargeSpeedMul` không còn nơi dùng, giữ lại.
- `Remotes.Shove` mới (server gửi máy người chơi): hướng, quãng, thời gian đẩy lùi. `Attributes.EnemyAct` mới trên quái: động tác đang làm, máy người chơi đọc để vẽ tư thế.
- `Data/Enemies`: `enemy_monster_basic` đổi thành `enemy_monster_wolf`; thêm `enemy_monster_lynx`, `enemy_monster_bear`. Mã quái không lưu vào hồ sơ người chơi.
