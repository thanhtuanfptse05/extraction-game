--!strict
-- Thu lỗi script phía client vào sổ lỗi. Việc gửi về server làm khi có Remotes (hợp đồng).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ScriptContext = game:GetService("ScriptContext")

local ErrorLog = require(ReplicatedStorage.Shared.Util.ErrorLog)

local CAPACITY = 30

local ErrorReportController = {}
ErrorReportController.log = ErrorLog.new(CAPACITY)

function ErrorReportController:Init()
	ScriptContext.Error:Connect(function(message: string, trace: string, origin: Instance?)
		local source = if origin then origin:GetFullName() else "?"
		self.log:add(message, trace, source, os.clock())
	end)
end

return ErrorReportController
