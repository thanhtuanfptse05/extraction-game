--!strict
-- Tên và tham số của mọi Remote. Chỉ khai báo ở đây (CLAUDE.md, luật code).
-- Server tạo RemoteEvent trong ReplicatedStorage.Remotes theo bảng này (Util/Net).
-- Client -> server: server kiểm kiểu, tần suất, khoảng cách, trạng thái; không tin client.

export type Direction = "toServer" | "toClient"

export type RemoteSpec = {
	direction: Direction,
	-- Mô tả tham số theo thứ tự, để đọc; kiểm kiểu thật nằm ở Service nhận.
	args: { string },
	-- Số lần gọi tối đa mỗi giây cho một người chơi (chỉ toServer).
	rate: number?,
}

local Remotes: { [string]: RemoteSpec } = {
	-- Chiến đấu (A4)
	Fire = { direction = "toServer", args = { "origin: Vector3", "direction: Vector3 (đơn vị)" }, rate = 15 },
	Reload = { direction = "toServer", args = {}, rate = 4 },
	Melee = { direction = "toServer", args = { "direction: Vector3 (đơn vị)" }, rate = 4 },
	Equip = { direction = "toServer", args = { 'slot: "gun1" | "gun2" | "melee"' }, rate = 8 },
	Roll = { direction = "toServer", args = {}, rate = 4 },
	ShotFired = {
		direction = "toClient",
		args = { "shooter: Instance?", "origin: Vector3", "direction: Vector3", "speed: number", "range: number" },
	},
	HitConfirm = { direction = "toClient", args = { "headshot: boolean", "killed: boolean" } },
	WeaponState = {
		direction = "toClient",
		args = { "state: { slot, weapon, mag, reserve, reloading, reloadEnds }" },
	},

	-- Lục đồ và túi đồ (A6)
	Interact = { direction = "toServer", args = { "target: Instance" }, rate = 6 },
	CancelAction = { direction = "toServer", args = {}, rate = 10 },
	CloseContainer = { direction = "toServer", args = {}, rate = 10 },
	TakeItem = { direction = "toServer", args = { "index: number" }, rate = 20 },
	TakeAll = { direction = "toServer", args = {}, rate = 4 },
	PutItem = {
		direction = "toServer",
		args = { 'from: "cell" | "equip" | "safe"', "key: number | string" },
		rate = 20,
	},
	EquipItem = { direction = "toServer", args = { "cell: number" }, rate = 10 },
	UnequipItem = { direction = "toServer", args = { "slot: string" }, rate = 10 },
	DropItem = {
		direction = "toServer",
		args = { 'from: "cell" | "equip" | "safe"', "key: number | string" },
		rate = 10,
	},
	UseQuick = { direction = "toServer", args = { "slot: number (1..4)" }, rate = 6 },
	SetQuick = { direction = "toServer", args = { "slot: number (1..4)", "item: string?" }, rate = 10 },
	Inventory = { direction = "toClient", args = { "inventory: Inventory", "info: { cells, capacity, weight }" } },
	ActionProgress = {
		direction = "toClient",
		args = { "action: { kind, labelKey, duration, startedAt }?" },
	},
	-- Thể lực tính ở máy người chơi (A2), nên server báo máy người chơi tự cộng thể lực khi dùng đồ.
	ItemEffect = { direction = "toClient", args = { "effect: { stamina: number }" } },
	ContainerView = {
		direction = "toClient",
		args = { "view: { titleKey, items: { Stack }, target: Instance }?" },
	},

	-- Rút, chết, tổng kết (A7)
	NewRaid = { direction = "toServer", args = {}, rate = 1 },
	-- Nút sau trận khi game có hai place (GĐ0.5 đợt 2): về căn cứ. Server chỉ nhận khi trận của người đó
	-- đã hết (rút hoặc chết) và chưa đang chuyển place.
	ReturnToBase = { direction = "toServer", args = {}, rate = 1 },
	-- Đang đứng trong vòng rút: thời điểm rút xong theo giờ server (workspace:GetServerTimeNow); nil = ra khỏi vòng.
	ExtractState = { direction = "toClient", args = { "endsAt: number?", "duration: number" } },
	RaidEnded = { direction = "toClient", args = { "summary: RaidSummary" } },
	RaidStarted = { direction = "toClient", args = {} },
}

-- Đóng băng để không ai sửa bảng lúc chạy.
for _, spec in Remotes do
	table.freeze(spec.args)
	table.freeze(spec)
end

return table.freeze(Remotes)
