--!strict
-- Điểm vào của client. Không viết logic ở đây: thêm Controller vào thư mục Controllers.
-- Controller nào chạy ở place nào: trường Places của Controller (docs/places.md).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

ReplicatedStorage:WaitForChild("Shared")
local GameVersion = require(ReplicatedStorage.Shared.GameVersion)
local Loader = require(ReplicatedStorage.Shared.Util.Loader)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Place = require(ReplicatedStorage.Shared.Util.Place)

local role = Place.role()
local count = Loader.run(script.Parent:WaitForChild("Controllers"), role)

Log.info(`Client started v{GameVersion} (place {role}, {count} controllers)`)
