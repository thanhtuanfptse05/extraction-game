--!strict
-- Điểm vào của server. Không viết logic game ở đây: thêm Service vào thư mục Services.
-- Service nào chạy ở place nào: trường Places của Service (docs/places.md).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contracts = require(ReplicatedStorage.Shared.Contracts.Version)
local GameVersion = require(ReplicatedStorage.Shared.GameVersion)
local Loader = require(ReplicatedStorage.Shared.Util.Loader)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Place = require(ReplicatedStorage.Shared.Util.Place)

local role = Place.role()
local count = Loader.run(script.Parent:WaitForChild("Services"), role)

Log.info(`Server started v{GameVersion} (contracts v{Contracts.version}, place {role}, {count} services)`)
