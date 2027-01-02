--!strict
-- GD6.3. Các mức nghe, khoảng cách (stud) và giới hạn phát là TẠM.
return table.freeze({
	banks = {
		kit = "rbxassetid://115618637474688",
		pistol = "rbxassetid://104665595215441",
		smg = "rbxassetid://106868077609635",
		shotgun = "rbxassetid://74757684966871",
		rifle = "rbxassetid://117656674527821",
		sniper = "rbxassetid://80714812011860",
		mg = "rbxassetid://97938925584458",
	} :: { [string]: string },
	samples = 44100,
	voices = 32,
	prioritySlots = 6,
	shotVolume = 0.8,
	handlingVolume = 0.68,
	caseVolume = 0.38,
	impactVolume = 0.58,
	minDistance = 10,
	maxDistance = 160,
	farDistance = 72,
	suppressedDistance = 72,
	mechanismDistance = 38,
	impactDistance = 50,
	passRadius = 5,
	passCooldown = 0.09,
	caseCooldown = 0.045,
	-- Bù vị trí chạm của file, bỏ mốc đã qua quá lâu khi nhận Inspect của người khác.
	late = 0.095,
	spinCancel = 0.52, -- bỏ đoạn lấy đà đã phát
	pumpEject = 18.59 / 30,
	-- Các khóa không có marker trong clip Kar98k. Đo từ rãnh khóa nòng và vật rời (30 FPS).
	karReload = {
		{ 11, "up" },
		{ 19, "pull" },
		{ 37, "shell" },
		{ 56, "shell" },
		{ 75, "shell" },
		{ 101, "bolt" },
		{
			106,
			"lock",
		},
	} :: { { any } },
	-- Các thời điểm theo khung đầu phát, đo từ rãnh khóa nòng / ốp bơm.
	cycle = {
		kar98k = { { 18, "up" }, { 23, "pull" }, { 26, "eject" }, { 32, "bolt" }, { 36, "lock" } },
		awm = { { 22.2, "up" }, { 28.5, "pull" }, { 27.9, "eject" }, { 35.1, "bolt" }, { 40.2, "lock" } },
		remington_870 = { { 14.7, "pumpback" }, { 19.95, "pumpforward" } },
		spas_12 = { { 18.89, "pumpback" }, { 23.99, "pumpforward" } },
	} :: { [string]: { { any } } },
})
