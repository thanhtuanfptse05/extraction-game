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
-- `folders`: xếp theo thư mục, tiền tố dài hơn thắng. `modules`: xếp từng tệp, thắng `folders`.
-- `modules` chỉ cần cho hai thư mục còn trộn lớp (Shared/Util, Server/Services). Sau đợt 2 của GĐ0.7
-- mỗi lớp có thư mục riêng và phần `modules` được xóa.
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
	["src/Shared/Models/"] = "view",
	["src/Client/"] = "view",
	["src/Client/Main.client.luau"] = "entry",
	["src/Server/Main.server.luau"] = "entry",
	["src/Server/ModelAssets.luau"] = "view",
}

local Moves = require("./bang-chuyen")
local sharedUtil: { [string]: { string } } = Moves.sharedUtil
local services: { [string]: { string } } = Moves.services

local modules: { [string]: Layer } = {
	-- Phép định dạng chuỗi thuần nằm cạnh bảng chuỗi: là đồ nghề, không phải dữ liệu.
	["src/Shared/Localization/Format.luau"] = "util",
}
for layer, names in sharedUtil do
	for _, name in names do
		modules[`src/Shared/Util/{name}.luau`] = layer :: Layer
	end
end
for layer, names in services do
	for _, name in names do
		modules[`src/Server/Services/{name}.luau`] = layer :: Layer
	end
end

local engine: { string } = {
	"src/Shared/Util/BaseSites.luau",
	"src/Shared/Util/CrateLook.luau",
	"src/Shared/Util/ExtractCamp.luau",
	"src/Shared/Util/GroundSkirt.luau",
	"src/Shared/Util/MapRay.luau",
	"src/Shared/Util/Place.luau",
	"src/Shared/Util/RaidGate.luau",
	"src/Shared/Util/RaidMap.luau",
	"src/Shared/Util/Shove.luau",
}

return {
	folders = folders,
	modules = modules,
	engine = engine,
}
