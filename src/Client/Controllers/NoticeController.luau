--!strict
-- Báo ngắn từ server (Remote Notice, GĐ1.2): hiện bằng UI/Toast góc trên trái, kiểu "báo ngắn" của bản vẽ GĐ1.6
-- (docs/design/GD1/GD1.6-3a-hud-pc.png, 3b). Chữ qua khóa chuỗi; số định dạng theo ngôn ngữ người chơi ở đây.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Util.Net)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Toast = require(script.Parent.Parent.UI.Toast)

local NoticeController = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

-- Số nguyên giữ nguyên, số lẻ lấy một chữ số thập phân ("2,7").
local function formatArg(value: any): string?
	if type(value) == "number" then
		if value == math.floor(value) then
			return Text.number(value)
		end
		return Text.fixed(value, 1)
	elseif type(value) == "string" then
		return value
	end
	return nil
end

function NoticeController:Start()
	Net.event("Notice").OnClientEvent:Connect(function(notice: any)
		if type(notice) ~= "table" or type(notice.key) ~= "string" then
			return
		end
		local args: { [string]: string } = {}
		if type(notice.args) == "table" then
			for name, value in notice.args do
				local text = if type(name) == "string" then formatArg(value) else nil
				if text then
					args[name] = text
				end
			end
		end
		Toast.show(notice.key, args)
	end)
end

return NoticeController
