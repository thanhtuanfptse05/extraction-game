--!strict
-- Điểm vào của server. Không viết logic game ở đây: thêm Service vào thư mục của lớp nó thuộc về
-- (Core, Systems, Presentation; docs/kien-truc.md).
-- Service nào chạy ở place nào: trường Places của Service (docs/places.md).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contracts = require(ReplicatedStorage.Shared.Contracts.Version)
local GameVersion = require(ReplicatedStorage.Shared.GameVersion)
local Loader = require(ReplicatedStorage.Shared.Util.Loader)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Place = require(ReplicatedStorage.Shared.Core.Place)

local role = Place.role()
-- Ba thư mục lớp của server. Loader nạp chung một lượt, thứ tự theo tên module.
local LAYERS = { "Core", "Systems", "Presentation" }

local folders: { Instance } = {}
for _, name in LAYERS do
	table.insert(folders, script.Parent:WaitForChild(name))
end
local count = Loader.run(folders, role)

Log.info(`Server started v{GameVersion} (contracts v{Contracts.version}, place {role}, {count} services)`)
