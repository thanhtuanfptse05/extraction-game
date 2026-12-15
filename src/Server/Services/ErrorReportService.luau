--!strict
-- Thu mọi lỗi script phía server vào sổ lỗi, để về sau gửi lên công cụ phân tích
-- và để kiểm tra nhanh khi test (ErrorReportService:recent()).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ScriptContext = game:GetService("ScriptContext")

local ErrorLog = require(ReplicatedStorage.Shared.Util.ErrorLog)

local CAPACITY = 50

local ErrorReportService = {}
ErrorReportService.log = ErrorLog.new(CAPACITY)

function ErrorReportService:Init()
	ScriptContext.Error:Connect(function(message: string, trace: string, origin: Instance?)
		local source = if origin then origin:GetFullName() else "?"
		self.log:add(message, trace, source, os.clock())
	end)
end

function ErrorReportService:recent(): { ErrorLog.Entry }
	return self.log:recent()
end

return ErrorReportService
