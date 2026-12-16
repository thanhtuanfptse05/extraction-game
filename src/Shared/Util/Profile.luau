--!strict
-- Hồ sơ người chơi: cấu trúc, số phiên bản, nâng cấp, cờ "đang trong trận" (phiếu G2.1).
-- Logic thuần, không đụng engine, test bằng tests/Profile.spec.luau.
--
-- Đổi cấu trúc hồ sơ:
--   1. Tăng Profile.VERSION.
--   2. Thêm một bước vào STEPS: STEPS[n] nâng hồ sơ từ bản n lên bản n + 1.
--   3. Sửa template() cho đúng bản mới, thêm test cho bước nâng cấp.
-- Không bao giờ xóa bước cũ: hồ sơ của người lâu không chơi vẫn phải lên được bản mới.

local Profile = {}

Profile.VERSION = 1

export type Stats = {
	extracted: number, -- TẠM (phiếu G2.1): số trận đã rút, để kiểm phần lưu
	died: number, -- TẠM: số lần chết, tính cả thoát giữa trận
}

export type Data = {
	version: number,
	-- D-010: thoát giữa trận tính là chết. Bật khi vào trận, tắt khi rút hoặc chết.
	-- Còn bật lúc vào game nghĩa là lần trước đã thoát giữa trận.
	inRaid: boolean,
	stats: Stats,
}

export type StoreConfig = {
	storePrefix: string,
	storeVersion: number,
	mainGameId: number,
	keyPrefix: string,
}

-- Hồ sơ mới của người chơi lần đầu vào game.
function Profile.template(): Data
	return {
		version = Profile.VERSION,
		inRaid = false,
		stats = { extracted = 0, died = 0 },
	}
end

-- Kho chính chỉ dùng khi đang chạy đúng game chính. Mọi chỗ khác (Studio, game Dev,
-- place lạ) dùng kho Dev, để thử nghiệm không bao giờ đụng dữ liệu người chơi thật.
function Profile.storeName(config: StoreConfig, gameId: number): string
	local isMain = config.mainGameId ~= 0 and gameId == config.mainGameId
	local kind = if isMain then "Main" else "Dev"
	return `{config.storePrefix}_{kind}_v{config.storeVersion}`
end

function Profile.key(config: StoreConfig, userId: number): string
	return `{config.keyPrefix}{userId}`
end

-- STEPS[n] nâng hồ sơ bản n lên bản n + 1. Chưa có bước nào vì mới có bản 1.
local STEPS: { [number]: (data: { [string]: any }) -> () } = {}

-- Đưa hồ sơ vừa tải về đúng bản hiện tại.
-- Trả về (true, đã đổi gì không) hoặc (false, lý do). Hồ sơ lỗi thì KHÔNG được chơi tiếp:
-- chơi với hồ sơ sai rồi lưu đè là mất đồ.
function Profile.migrate(
	data: { [string]: any },
	steps: { [number]: (data: { [string]: any }) -> () }?
): (boolean, string | boolean)
	local list = steps or STEPS
	local target = Profile.VERSION
	local version = data.version
	if version == nil then
		-- Hồ sơ mới tạo từ template luôn có version; thiếu thì coi là bản 1.
		data.version = 1
		version = 1
	end
	if type(version) ~= "number" or version ~= math.floor(version) or version < 1 then
		return false, `version không hợp lệ: {tostring(version)}`
	end
	if version > target then
		-- Hồ sơ đã được server bản mới hơn lưu. Server cũ không được đọc và lưu đè.
		return false, `hồ sơ bản {version} mới hơn server (bản {target})`
	end
	local changed = false
	while (data.version :: number) < target do
		local from = data.version :: number
		local step = list[from]
		if step == nil then
			return false, `thiếu bước nâng cấp từ bản {from}`
		end
		step(data)
		data.version = from + 1
		changed = true
	end
	return true, changed
end

-- Gọi một lần sau khi tải hồ sơ. Trả về true nếu lần trước người chơi thoát giữa trận:
-- tính là chết (D-010) và tắt cờ. Khi có kho đồ, đồ mang vào trận đó mất theo luật chết.
function Profile.resolveQuitInRaid(data: Data): boolean
	if not data.inRaid then
		return false
	end
	data.inRaid = false
	data.stats.died += 1
	return true
end

function Profile.raidStarted(data: Data)
	data.inRaid = true
end

function Profile.raidEnded(data: Data, outcome: "extracted" | "dead")
	if not data.inRaid then
		return
	end
	data.inRaid = false
	if outcome == "extracted" then
		data.stats.extracted += 1
	else
		data.stats.died += 1
	end
end

return Profile
