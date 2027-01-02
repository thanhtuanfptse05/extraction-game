--!strict
-- Đường ống thay đổi trạng thái (docs/kien-truc.md nguyên lý 3, phiếu GĐ0.7 đợt 1). Logic thuần, test bằng Lune.
-- Mọi thay đổi trạng thái lõi được gói thành một lệnh và đi qua đúng bốn chặng:
--   1. Kiểm       lệnh có hợp lệ lúc này không. Không thì dừng, không đổi gì, không phát tin.
--   2. Điều chỉnh các luật đang có hiệu lực (giáp, thuế, buff...) sửa giá trị trong lệnh theo thứ tự ưu tiên cố định.
--   3. Ghi        nơi DUY NHẤT được sửa trạng thái. Trả về bản ghi kết quả thật.
--   4. Phát tin   bản ghi kết quả đi lên bus cho ai cần nghe.
--
--   local damage = Pipeline.new({
--       name = "Damage",
--       event = "Damaged",
--       bus = bus,
--       validate = function(command) return if command.amount <= 0 then "no_damage" else nil end,
--       commit = function(command) ... return { target = command.target, dealt = dealt } end,
--   })
--   Pipeline.addModifier(damage, "armor", 100, function(command) command.amount *= 0.7 end)
--   local ok, result = Pipeline.run(damage, { target = 12, amount = 40 })
--
-- Hệ thống vệ tinh được thêm bước kiểm và bước điều chỉnh, không được thêm bước ghi.

local EventBus = require("./EventBus")

export type Validator = (command: any) -> string? -- trả về lý do từ chối, nil là cho qua
export type Modifier = (command: any) -> ()
export type Commit = (command: any) -> any

type NamedValidator = { name: string, run: Validator }
type NamedModifier = { name: string, priority: number, run: Modifier }

export type Spec = {
	name: string,
	validate: Validator?,
	commit: Commit,
	event: string?, -- tên sự kiện phát sau khi ghi; nil là không phát
	bus: EventBus.Bus?,
}

export type Pipeline = {
	spec: Spec,
	validators: { NamedValidator },
	modifiers: { NamedModifier },
	runs: number, -- số lệnh đã ghi xong
	rejects: number, -- số lệnh bị từ chối
}

local Pipeline = {}

function Pipeline.new(spec: Spec): Pipeline
	return { spec = spec, validators = {}, modifiers = {}, runs = 0, rejects = 0 }
end

local function removeNamed(list: { any }, name: string)
	for index, item in list do
		if item.name == name then
			table.remove(list, index)
			return
		end
	end
end

-- Thêm một bước kiểm. Cùng tên thì thay bước cũ. Chạy sau bước kiểm gốc, theo thứ tự tên.
-- Trả về hàm gỡ.
function Pipeline.addValidator(pipeline: Pipeline, name: string, run: Validator): () -> ()
	removeNamed(pipeline.validators, name)
	table.insert(pipeline.validators, { name = name, run = run })
	table.sort(pipeline.validators, function(a: NamedValidator, b: NamedValidator): boolean
		return a.name < b.name
	end)
	return function()
		removeNamed(pipeline.validators, name)
	end
end

-- Thêm một bước điều chỉnh. Ưu tiên nhỏ chạy trước; bằng nhau thì theo tên. Cùng tên thì thay bước cũ.
-- Trả về hàm gỡ.
function Pipeline.addModifier(pipeline: Pipeline, name: string, priority: number, run: Modifier): () -> ()
	removeNamed(pipeline.modifiers, name)
	table.insert(pipeline.modifiers, { name = name, priority = priority, run = run })
	table.sort(pipeline.modifiers, function(a: NamedModifier, b: NamedModifier): boolean
		if a.priority ~= b.priority then
			return a.priority < b.priority
		end
		return a.name < b.name
	end)
	return function()
		removeNamed(pipeline.modifiers, name)
	end
end

-- Tên các bước điều chỉnh theo đúng thứ tự chạy (để kiểm và gỡ lỗi).
function Pipeline.order(pipeline: Pipeline): { string }
	local names: { string } = {}
	for _, modifier in pipeline.modifiers do
		table.insert(names, modifier.name)
	end
	return names
end

-- Chỉ chạy chặng kiểm, không đổi gì. Dùng khi cần hỏi trước "làm được không".
function Pipeline.check(pipeline: Pipeline, command: any): string?
	local base = pipeline.spec.validate
	if base then
		local reason = base(command)
		if reason ~= nil then
			return reason
		end
	end
	for _, validator in pipeline.validators do
		local reason = validator.run(command)
		if reason ~= nil then
			return reason
		end
	end
	return nil
end

-- Chạy một lệnh qua bốn chặng.
-- Được: trả về true và bản ghi kết quả của chặng ghi. Bị từ chối: trả về false và lý do.
-- Chặng ghi báo lỗi thì lỗi đi thẳng ra nơi gọi (đó là bug, không nuốt), và không phát tin.
function Pipeline.run(pipeline: Pipeline, command: any): (boolean, any)
	local reason = Pipeline.check(pipeline, command)
	if reason ~= nil then
		pipeline.rejects += 1
		return false, reason
	end
	-- Chép danh sách: một bước điều chỉnh tự gỡ mình giữa chừng không làm lệch vòng lặp.
	for _, modifier in table.clone(pipeline.modifiers) do
		modifier.run(command)
	end
	local result = pipeline.spec.commit(command)
	pipeline.runs += 1
	local spec = pipeline.spec
	if spec.event and spec.bus then
		EventBus.emit(spec.bus, spec.event, result)
	end
	return true, result
end

return Pipeline
