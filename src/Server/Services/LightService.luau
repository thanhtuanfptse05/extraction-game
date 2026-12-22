--!strict
-- Đèn pin cầm tay và mũ có đèn trong trận (phiếu docs/demos/GD1.5-phan-con-lai.md mục 9; D-014, D-020, D-057, D-083).
--   * Đèn pin không có ô riêng, nằm trong balo hoặc túi đeo ngực (D-083, D-084 đến D-087): bấm phím ngăn dùng nhanh
--     có đèn pin là lấy ra cầm (WeaponService.hold, súng lên lưng, không bắn được); bấm lại là cất, cầm lại vũ khí.
--     Đèn pin đang cầm hiện trên tay phải (model "HeldLight").
--   * Phím đèn (Remote ToggleLight): đang cầm đèn pin thì bật tắt đèn pin, không thì bật tắt mũ có đèn ở ô đội đầu
--     (Util/Light.activeSource). Hết độ bền thì không bật được.
--   * Bật đèn: chùm sáng thật (SpotLight, tầm, độ sáng, góc theo `light` của món) mà mọi người đều thấy; thuộc tính
--     LightOn = true trên nhân vật để lính thấy người bật đèn từ xa hơn (luồng giáp, Light.detectRange) và để máy
--     người chơi kéo dài vùng nhìn rõ (VisionController).
--   * Bật thì hao độ bền theo `light.drain` mỗi giây; hết thì tự tắt. Độ bền sửa thẳng trên món (như đạn trong băng),
--     RaidService ghi túi đồ vào hồ sơ khi hết trận. Máy người chơi thấy độ bền qua túi đồ, gửi lại mỗi nấc 5%.
--   * Đèn đang bật mà món đó không còn là đèn của phím đèn (cất đèn pin, vứt, tháo mũ) thì tắt.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Config = require(ReplicatedStorage.Shared.Config.Light)
local Items = require(ReplicatedStorage.Shared.Data.Items)
local Light = require(ReplicatedStorage.Shared.Util.Light)
local Log = require(ReplicatedStorage.Shared.Util.Log)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Spawner = require(ReplicatedStorage.Shared.Models.Spawner)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)

local CombatService = require(script.Parent.CombatService)
local InventoryService = require(script.Parent.InventoryService)
local ItemUseService = require(script.Parent.ItemUseService)
local WeaponService = require(script.Parent.WeaponService)

local HELD_NAME = "HeldLight" -- khác "HeldItem" của HeldVisualService (nó xóa HeldItem khi tay không cầm vũ khí)
local BEAM_NAME = "LightBeam"
local BEAM_COLOR = Color3.fromRGB(255, 244, 214)

local LightService = { Places = { "base", "raid" } } -- căn cứ và trận (docs/places.md)

type State = {
	uid: string?, -- món đèn đang bật; nil là đang tắt
	step: number?, -- nấc độ bền đã gửi cho máy người chơi
	beam: Attachment?,
	held: Model?, -- model đèn pin trên tay
	heldUid: string?,
	stopReady: (() -> ())?,
}

local states: { [Player]: State } = {}

local function stateOf(player: Player): State
	local found = states[player]
	if found then
		return found
	end
	local created: State = {}
	states[player] = created
	return created
end

local function sourceOf(player: Player): Light.Source?
	local character = player.Character
	if character == nil then
		return nil
	end
	return Light.activeSource(
		InventoryService.get(player),
		character:GetAttribute(Attributes.Held),
		character:GetAttribute(Attributes.HeldItem),
		Items.byId
	)
end

local function maxOf(source: Light.Source): number?
	return source.stack.maxDurability or source.def.durability
end

local function turnOff(player: Player)
	local state = stateOf(player)
	if state.beam then
		state.beam:Destroy()
		state.beam = nil
	end
	if state.uid == nil then
		return
	end
	state.uid = nil
	local character = player.Character
	if character then
		character:SetAttribute(Attributes.LightOn, nil)
	end
end

local function turnOn(player: Player, source: Light.Source): boolean
	local character = player.Character
	local partName = if source.where == "hand" then "HumanoidRootPart" else "Head"
	local part = character and character:FindFirstChild(partName)
	if character == nil or part == nil or not part:IsA("BasePart") then
		return false
	end
	turnOff(player)
	local mount = if source.where == "hand" then Config.hand else Config.head
	local beam = Instance.new("Attachment")
	beam.Name = BEAM_NAME
	beam.CFrame = CFrame.new(mount.x, mount.y, mount.z) * CFrame.Angles(math.rad(-mount.tilt), 0, 0)
	local spot = Instance.new("SpotLight")
	spot.Face = Enum.NormalId.Front
	spot.Range = source.light.range
	spot.Brightness = source.light.brightness
	spot.Angle = source.light.angle
	spot.Color = BEAM_COLOR
	spot.Shadows = true
	spot.Parent = beam
	beam.Parent = part
	local state = stateOf(player)
	state.beam = beam
	state.uid = source.stack.uid
	state.step = Light.step(source.stack.durability, maxOf(source), Config.syncSteps)
	character:SetAttribute(Attributes.LightOn, true)
	return true
end

local function clearHeld(state: State)
	if state.stopReady then
		state.stopReady()
		state.stopReady = nil
	end
	if state.held then
		state.held:Destroy()
		state.held = nil
	end
	state.heldUid = nil
end

-- Đèn pin đang cầm hiện trên tay phải: model thật nếu có, không thì khối xám đúng cỡ (Models/Spawner).
local function refreshHeld(player: Player, source: Light.Source?)
	local state = stateOf(player)
	local character = player.Character
	local holding = if source and source.where == "hand" then source else nil
	if holding == nil or character == nil then
		clearHeld(state)
		return
	end
	if state.heldUid == holding.stack.uid and state.held and state.held.Parent == character then
		return
	end
	clearHeld(state)
	local model = Spawner.spawnForItem(holding.def)
	if model == nil then
		return
	end
	model.Name = HELD_NAME
	model:SetAttribute("ItemUid", holding.stack.uid)
	if not Spawner.attach(model, character) then
		Log.warn(`LightService: thiếu điểm gắn khi cầm {holding.def.id}`)
	end
	state.held = model
	state.heldUid = holding.stack.uid
	-- Model thật nạp sau: dựng lại để thay khối xám.
	local modelId = holding.def.model
	if modelId and not Spawner.isReal(model) then
		local uid = holding.stack.uid
		state.stopReady = Spawner.onReady(modelId, function()
			if state.heldUid == uid then
				state.heldUid = nil
				refreshHeld(player, sourceOf(player))
			end
		end)
	end
end

-- Món trên tay, túi đồ hay nhân vật vừa đổi: dựng lại đèn pin trên tay, tắt đèn đang bật nếu món đó không còn
-- là đèn của phím đèn.
local function evaluate(player: Player)
	local source = sourceOf(player)
	refreshHeld(player, source)
	local state = stateOf(player)
	if state.uid ~= nil and (source == nil or source.stack.uid ~= state.uid) then
		turnOff(player)
	end
end

local function onToggle(player: Player)
	local character = player.Character
	if character == nil or not CombatService.isAlive(character) then
		return
	end
	local state = stateOf(player)
	if state.uid ~= nil then
		turnOff(player)
		return
	end
	local source = sourceOf(player)
	if source == nil or not Light.canTurnOn(source.stack.durability) then
		return
	end
	turnOn(player, source)
end

-- Dùng món đèn pin: lấy ra cầm, hoặc cất nếu đang cầm. Bấm phím ngăn dùng nhanh (`source`, hợp đồng v5) thì cầm
-- đúng món trong ngăn đó; nút Dùng của màn túi đồ (không có `source`) thì chọn món theo Light.pickToHold.
-- WeaponService.hold với uid đang cầm là cất đèn.
local function onUseLight(player: Player, def: Types.ItemDef, source: ItemUseService.Source?)
	local character = player.Character
	local inv = InventoryService.get(player)
	if character == nil or inv == nil then
		return
	end
	local current = sourceOf(player)
	local stack: Types.Stack? = nil
	if source and source.place == "quick" then
		local inPouch = inv.quick[source.key]
		stack = if inPouch and inPouch.id == def.id then inPouch else nil
	elseif current and current.where == "hand" and current.def.id == def.id then
		stack = current.stack
	else
		stack = Light.pickToHold(inv, def.id)
	end
	if stack then
		WeaponService.hold(player, stack.uid)
	end
end

local function drainAll(dt: number)
	for player, state in states do
		if state.uid == nil then
			continue
		end
		local source = sourceOf(player)
		if source == nil or source.stack.uid ~= state.uid then
			turnOff(player)
			continue
		end
		local after, emptied = Light.drain(source.stack.durability or 0, dt, source.light.drain, Config)
		source.stack.durability = after
		local step = Light.step(after, maxOf(source), Config.syncSteps)
		if emptied then
			turnOff(player)
			Log.info(`{player.Name}: {source.def.id} hết độ bền, tự tắt`)
		end
		if emptied or step ~= state.step then
			state.step = step
			InventoryService.changed(player)
		end
	end
end

local function watch(player: Player, character: Model)
	local state = stateOf(player)
	-- Nhân vật mới: đèn cũ, model cũ đã mất cùng nhân vật cũ.
	clearHeld(state)
	state.beam = nil
	state.uid = nil
	character:SetAttribute(Attributes.LightOn, nil)
	evaluate(player)
end

function LightService:Init()
	ItemUseService.registerUse("light", { replace = onUseLight })
end

function LightService:Start()
	Net.on("ToggleLight", onToggle)
	WeaponService.onHeldChanged(evaluate)
	InventoryService.onChanged(evaluate)
	CombatService.onKilled(function(model: Model)
		local player = Players:GetPlayerFromCharacter(model)
		if player then
			turnOff(player)
			clearHeld(stateOf(player))
		end
	end)

	local function onPlayer(player: Player)
		player.CharacterAdded:Connect(function(character: Model)
			watch(player, character)
		end)
		if player.Character then
			watch(player, player.Character)
		end
	end
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
	Players.PlayerAdded:Connect(onPlayer)
	Players.PlayerRemoving:Connect(function(player: Player)
		local state = states[player]
		if state then
			clearHeld(state)
		end
		states[player] = nil
	end)

	task.spawn(function()
		local last = os.clock()
		while true do
			task.wait(Config.tick)
			local now = os.clock()
			drainAll(now - last)
			last = now
		end
	end)
end

return LightService
