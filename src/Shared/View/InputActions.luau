--!strict
-- Bảng hành động dùng chung cho bàn phím, chuột và cảm ứng (Contracts/UIActions; D-027, D-097).
--   * Controller LÀM một hành động gọi bind(name, handler) một lần. Mỗi tên chỉ một handler; bind lần hai báo lỗi.
--   * Phím, chuột và nút cảm ứng gọi trigger(name, state, arg). Chưa ai bind, hoặc đang tắt, thì không làm gì.
--   * setAvailable(name, ok): controller báo hành động đang dùng được hay không (ví dụ "fire" ngoài khu tập bắn ở căn
--     cứ). Màn cảm ứng nghe onAvailableChanged để ẩn hay hiện nút. Mặc định: dùng được ngay khi đã bind.
--   * Hành động "hold" đang giữ mà bị tắt thì handler nhận "end" ngay, để không kẹt ở trạng thái giữ.
-- Logic thuần: không dùng game hay script, test bằng Lune (tests/InputActions.spec.luau).

local UIActions = require("../Contracts/UIActions")

export type State = "begin" | "end"
export type Handler = (state: State, arg: any?) -> ()

local InputActions = {}

local handlers: { [string]: Handler } = {}
local available: { [string]: boolean } = {}
local holding: { [string]: boolean } = {}
local listeners: { (name: string, ok: boolean) -> () } = {}

local function known(name: string): UIActions.ActionDef
	local def = UIActions.byName[name]
	assert(def, `InputActions: không có hành động "{name}" trong Contracts/UIActions`)
	return def
end

local function notify(name: string, ok: boolean)
	for _, listener in listeners do
		listener(name, ok)
	end
end

-- Đăng ký bên làm hành động. Trả về hàm hủy đăng ký.
function InputActions.bind(name: string, handler: Handler): () -> ()
	known(name)
	assert(handlers[name] == nil, `InputActions: "{name}" đã có bên làm`)
	handlers[name] = handler
	if available[name] == nil then
		available[name] = true
	end
	notify(name, InputActions.isAvailable(name))
	return function()
		if handlers[name] == handler then
			if holding[name] then
				holding[name] = nil
				handler("end", nil)
			end
			handlers[name] = nil
			notify(name, false)
		end
	end
end

-- Có bên làm và đang dùng được.
function InputActions.isAvailable(name: string): boolean
	known(name)
	return handlers[name] ~= nil and available[name] ~= false
end

function InputActions.setAvailable(name: string, ok: boolean)
	known(name)
	local before = InputActions.isAvailable(name)
	available[name] = ok
	if not ok and holding[name] then
		holding[name] = nil
		local handler = handlers[name]
		if handler then
			handler("end", nil)
		end
	end
	local after = InputActions.isAvailable(name)
	if before ~= after then
		notify(name, after)
	end
end

-- Gọi hành động. "press" chỉ nhận "begin"; "end" của "press" bị bỏ qua. Trả về true nếu có bên làm nhận.
function InputActions.trigger(name: string, state: State, arg: any?): boolean
	local def = known(name)
	if not InputActions.isAvailable(name) then
		return false
	end
	local handler = handlers[name] :: Handler
	if def.kind == "press" then
		if state ~= "begin" then
			return false
		end
		handler("begin", arg)
		return true
	end
	if state == "begin" then
		if holding[name] then
			return false
		end
		holding[name] = true
	else
		if not holding[name] then
			return false
		end
		holding[name] = nil
	end
	handler(state, arg)
	return true
end

function InputActions.isHolding(name: string): boolean
	return holding[name] == true
end

-- Nghe khi một hành động đổi giữa dùng được và không. Trả về hàm hủy.
function InputActions.onAvailableChanged(listener: (name: string, ok: boolean) -> ()): () -> ()
	table.insert(listeners, listener)
	return function()
		local index = table.find(listeners, listener)
		if index then
			table.remove(listeners, index)
		end
	end
end

-- Chỉ cho test: xóa mọi đăng ký.
function InputActions._reset()
	table.clear(handlers)
	table.clear(available)
	table.clear(holding)
	table.clear(listeners)
end

return InputActions
