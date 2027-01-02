--!strict
-- Bảng xếp lớp của code (docs/kien-truc.md, phiếu GĐ0.7). Test tests/Layers.spec.luau đọc tệp này.
--
-- Năm nhãn:
--   data    lớp 1: hợp đồng, bảng thông số, danh bạ ID. Chỉ được gọi data.
--   core    lớp 2: trạng thái và luật mà thiếu nó thì không có trận.
--   systems lớp 3: tính năng xoay quanh lõi, tháo ra thì lõi vẫn chạy.
--   view    lớp 4: giao diện, model, hình, tiếng, điều khiển.
--   util    đồ nghề không có luật chơi. Ai cũng gọi được; util chỉ được gọi util và data.
--   entry   điểm vào (Main): gọi được mọi lớp, không ai gọi nó.
--
-- `folders`: xếp theo thư mục, tiền tố dài hơn thắng. Từ đợt 2 của GĐ0.7 mỗi lớp có thư mục riêng, nên thêm
-- một module chỉ cần đặt nó vào đúng thư mục. `modules`: ngoại lệ xếp từng tệp, thắng `folders`; giữ càng ít càng tốt.
-- `engine`: module dùng chung được phép dùng engine (game, workspace, Instance). Module khác trong
-- lớp core và systems của Shared phải thuần để test bằng Lune.

export type Layer = "data" | "core" | "systems" | "view" | "util" | "entry"

local folders: { [string]: Layer } = {
	["src/Shared/Contracts/"] = "data",
	["src/Shared/Data/"] = "data",
	["src/Shared/Config/"] = "data",
	["src/Shared/Localization/"] = "data",
	["src/Shared/GameVersion.luau"] = "data",
	["src/Shared/Core/"] = "core",
	["src/Shared/Systems/"] = "systems",
	["src/Shared/View/"] = "view",
	["src/Shared/Util/"] = "util",
	["src/Shared/Models/"] = "view",
	["src/Server/Core/"] = "core",
	["src/Server/Systems/"] = "systems",
	["src/Server/Presentation/"] = "view",
	["src/Client/"] = "view",
	["src/Client/Main.client.luau"] = "entry",
	["src/Server/Main.server.luau"] = "entry",
	["src/Server/ModelAssets.luau"] = "view",
}

local modules: { [string]: Layer } = {
	-- Phép định dạng chuỗi thuần nằm cạnh bảng chuỗi: là đồ nghề, không phải dữ liệu.
	["src/Shared/Localization/Format.luau"] = "util",
}

local engine: { string } = {
	"src/Shared/Core/CrateLook.luau",
	"src/Shared/Core/ExtractCamp.luau",
	"src/Shared/Core/GroundSkirt.luau",
	"src/Shared/Core/MapRay.luau",
	"src/Shared/Core/Place.luau",
	"src/Shared/Core/RaidMap.luau",
	"src/Shared/Core/Shove.luau",
	"src/Shared/Systems/BaseSites.luau",
	"src/Shared/Systems/RaidGate.luau",
}

-- Cửa ghi của từng đường ống (docs/kien-truc.md mục 3.3): chỉ các tệp này được ghi thẳng vào trạng thái đó.
local gates = {
	-- Humanoid.Health và Humanoid.MaxHealth.
	health = { "src/Server/Core/HealthService.luau" },
	-- Hồ sơ người chơi: DataService.update cho mọi thay đổi không phải đồ và tiền; đồ và tiền qua TransactionService.run.
	profile = { "src/Server/Core/DataService.luau", "src/Server/Core/TransactionService.luau" },
	-- Trạng thái xấu, thuốc tăng lực, hồi máu dần: cửa là Shared/Core/Effects (server bọc ở Server/Core/EffectService).
	-- Ba module luật gọi lẫn hàm của chính mình nên cũng nằm trong danh sách.
	effects = {
		"src/Shared/Core/Effects.luau",
		"src/Shared/Core/Status.luau",
		"src/Shared/Core/ConsumableBuffs.luau",
		"src/Shared/Core/HealOverTime.luau",
	},
}

-- Nhóm tính năng của lớp Hệ thống: một tính năng chia ra nhiều tệp. Các tệp cùng nhóm được gọi thẳng nhau; khác
-- nhóm thì đi qua lõi (bước nối và sự kiện của Server/Core/Events, giao diện do lõi giữ như StationHost).
-- Thêm tệp vào một nhóm chỉ khi nó là một phần của chính tính năng đó, không phải để qua máy kiểm.
local S = "src/Server/Systems/"
local features: { [string]: { string } } = {
	-- AI địch: bộ điều khiển, bộ não quái và khung xương quái.
	enemy = { S .. "EnemyService.luau", S .. "MonsterBrain.luau", S .. "MonsterRig.luau" },
	-- Kinh nghiệm và cấp: phần chung và phần chỉ chạy trong trận.
	progression = { S .. "ProgressionService.luau", S .. "ProgressionRaidService.luau" },
	-- Nhiệm vụ: phần chung và phần chỉ chạy trong trận.
	quest = { S .. "QuestService.luau", S .. "QuestRaidService.luau" },
	-- Lập đội và vào trận: tổ đội, kho tổ đội giữa các server, hàng chờ PvP, cổng vào trận.
	squad = {
		S .. "SquadService.luau",
		S .. "SquadStoreService.luau",
		S .. "PvpQueueService.luau",
		S .. "RaidGateService.luau",
	},
	-- Menu DEV: bảng chỉnh chung, chỉnh kinh tế, chỉnh súng.
	dev = { S .. "DevConfigService.luau", S .. "DevEconomyService.luau", S .. "GunTuningService.luau" },
}

return {
	folders = folders,
	modules = modules,
	engine = engine,
	gates = gates,
	features = features,
}
