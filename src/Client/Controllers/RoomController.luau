--!strict
-- Phòng riêng phía máy người chơi (phiếu docs/demos/GD2.2-phong-rieng.md; bản vẽ GĐ2.6 bảng 3a, 3b, Tuán duyệt
-- 22/12). Server: RoomService.
--   * Nhắc bấm F (ProximityPrompt do server tạo, chữ trống): thang máy ở sảnh, cửa thang máy trong phòng (chủ phòng:
--     "Thang máy" mở bảng; khách: "Ra sảnh" đi thẳng), giường trong phòng mình ("Nằm nghỉ"). Chữ đặt theo ngôn ngữ
--     người chơi. Nhắc của giường người khác tắt trên máy này (khách chỉ nhìn).
--   * Bảng thang máy (UI/ElevatorPanel): mở khi server gửi ElevatorList sau khi mình bấm; F là vào phòng mình, Esc đóng.
--     Phím F của bảng và của lúc nằm nghỉ nhận qua ContextActionService ưu tiên cao (nhắc bấm và phím nhặt đồ cũng dùng
--     F, nên InputBegan nhận F đã bị xử lý). Esc thì Roblox giữ để mở menu: bảng đóng khi menu Roblox mở.
--   * Nhãn phòng, nút Sắp xếp phòng (B), bảng nằm nghỉ (UI/RoomHud); chế độ sắp xếp (UI/ArrangeScreen): nhân vật đứng
--     yên, R xoay, B hay Xong thoát.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Attributes = require(ReplicatedStorage.Shared.Contracts.Attributes)
local Net = require(ReplicatedStorage.Shared.Util.Net)
local Text = require(ReplicatedStorage.Shared.Util.Text)
local Types = require(ReplicatedStorage.Shared.Contracts.Types)
local Medical = require(ReplicatedStorage.Shared.Systems.Medical)
local PartReach = require(ReplicatedStorage.Shared.Util.PartReach)

local Travel = require(ReplicatedStorage.Shared.Core.Travel)
local RoomConfig = require(ReplicatedStorage.Shared.Config.Room)
local Places = require(ReplicatedStorage.Shared.Config.Places)
local BuildRoomScreen = require(script.Parent.Parent.UI.BuildRoomScreen)
local ArrangeScreen = require(script.Parent.Parent.UI.ArrangeScreen)
local ElevatorPanel = require(script.Parent.Parent.UI.ElevatorPanel)
local RoomHud = require(script.Parent.Parent.UI.RoomHud)
local UIState = require(script.Parent.Parent.UI.UIState)
local MovementController = require(script.Parent.MovementController)

local RoomController = { Places = { "base" } } -- chỉ chạy ở place căn cứ (docs/places.md)

local F_ACTION = "RoomPanelKey"
local STILL_ACTION = "RoomArrangeStill"
-- Phím đi lại và nhảy bị giữ lúc sắp xếp phòng (MovementController đặt WalkSpeed mỗi khung, nên chặn từ phím).
local STILL_KEYS: { Enum.PlayerActions | Enum.KeyCode } = {
	Enum.PlayerActions.CharacterForward,
	Enum.PlayerActions.CharacterBackward,
	Enum.PlayerActions.CharacterLeft,
	Enum.PlayerActions.CharacterRight,
	Enum.PlayerActions.CharacterJump,
	Enum.KeyCode.W,
	Enum.KeyCode.A,
	Enum.KeyCode.S,
	Enum.KeyCode.D,
	Enum.KeyCode.Up,
	Enum.KeyCode.Down,
	Enum.KeyCode.Left,
	Enum.KeyCode.Right,
	Enum.KeyCode.Space,
	Enum.KeyCode.Thumbstick1,
	Enum.KeyCode.ButtonA,
}
local F_PRIORITY = Enum.ContextActionPriority.High.Value + 10 -- trên phím nhặt đồ (LootController)

local player = Players.LocalPlayer :: Player
local roomState: any = nil -- RoomState mới nhất (nil: không ở phòng nào)
local awaitingList = false
local elevatorAt: BasePart? = nil -- thang máy hay cửa đang mở bảng; đi xa thì bảng tự đóng
local resting = false
-- Nhắc bấm của phòng riêng và thang máy đang có trên máy này. Bảng giữ chặt (không dùng khóa yếu: Roblox có thể
-- thu gom vỏ Lua của Instance làm khóa yếu dù Instance còn trong game, nhắc rơi khỏi bảng thì không tắt được khi
-- bảng mở và không đổi chữ theo ngôn ngữ); nhắc bị xóa thì tự bỏ khỏi bảng.
local prompts: { [ProximityPrompt]: boolean } = {}

local elevator: ElevatorPanel.Panel
local arrange: ArrangeScreen.Screen
local hud: RoomHud.Hud

-- Điều khiển di chuyển mặc định của Roblox (PlayerModule): tắt khi sắp xếp để nhân vật đứng yên.
local function controls(): any
	local scripts = player:FindFirstChild("PlayerScripts")
	local module = scripts and scripts:FindFirstChild("PlayerModule")
	if module and module:IsA("ModuleScript") then
		local ok, playerModule = pcall(require, module)
		if ok and type(playerModule) == "table" and (playerModule :: any).GetControls then
			return (playerModule :: any):GetControls()
		end
	end
	return nil
end

local function here(): number
	return if roomState then roomState.owner else 0
end

local function inOwnRoom(): boolean
	return roomState ~= nil and roomState.owner == player.UserId
end

local function promptKind(prompt: ProximityPrompt): string?
	local kind = prompt:GetAttribute("RoomPrompt")
	return if type(kind) == "string" then kind else nil
end

local function ownerOf(prompt: ProximityPrompt): number
	local parent = prompt.Parent
	local owner = parent and parent:GetAttribute(Attributes.RoomOwner)
	return if type(owner) == "number" then owner else 0
end

-- Chữ và bật tắt của một nhắc bấm theo người đang xem.
local function label(prompt: ProximityPrompt)
	local kind = promptKind(prompt)
	if kind == nil then
		return
	end
	prompt.AutoLocalize = false
	local mine = ownerOf(prompt) == player.UserId
	if kind == "elevator" then
		prompt.ActionText = Text.get("room.prompt.elevator")
		prompt.Enabled = not elevator.isOpen()
	elseif kind == "door" then
		prompt.ActionText = Text.get(if mine then "room.prompt.elevator" else "room.prompt.to_lobby")
		prompt.Enabled = not elevator.isOpen() and not resting and not arrange.isOpen()
	elseif kind == "craft" then
		prompt.ActionText = Text.get("craft.interact")
		prompt.Enabled = mine and not resting and not arrange.isOpen()
	elseif kind == "bed" then
		prompt.ActionText = Text.get("room.prompt.rest")
		prompt.Enabled = mine and not resting and not arrange.isOpen()
	end
end

local closeElevator: () -> ()

local function onKeyF()
	if resting then
		Net.event("BedRest"):FireServer(false)
	elseif elevator.isOpen() and here() ~= player.UserId then
		Net.event("ElevatorGo"):FireServer(player.UserId)
		closeElevator()
	end
end

local keyBound = false
-- F riêng của phòng chỉ giữ khi bảng thang máy mở hoặc đang nằm nghỉ; ngoài lúc đó F về nhắc bấm như thường.
local function bindKeys()
	local want = resting or elevator.isOpen()
	if want == keyBound then
		return
	end
	keyBound = want
	if want then
		ContextActionService:BindActionAtPriority(
			F_ACTION,
			function(_: string, state: Enum.UserInputState, _input: InputObject): Enum.ContextActionResult
				if state ~= Enum.UserInputState.Begin then
					return Enum.ContextActionResult.Pass
				end
				onKeyF()
				return Enum.ContextActionResult.Sink
			end,
			false,
			F_PRIORITY,
			Enum.KeyCode.F
		)
	else
		ContextActionService:UnbindAction(F_ACTION)
	end
end

local function labelAll()
	bindKeys()
	for prompt in prompts do
		if prompt.Parent then
			label(prompt)
		else
			prompts[prompt] = nil
		end
	end
end

function closeElevator()
	awaitingList = false
	elevatorAt = nil
	elevator.hide()
	UIState.set("elevator", false)
	labelAll()
end

local REOPEN_WAIT = 3 -- giây chờ phòng mới tải về sau khi nâng bậc
-- Trả phím di chuyển và cờ màn hình sau khi đóng chế độ Xây dựng.
local function afterArranging()
	ContextActionService:UnbindAction(STILL_ACTION)
	local ctl = controls()
	if ctl then
		ctl:Enable()
	end
	UIState.set("arrange", false)
	hud.setRoom(here(), not inOwnRoom(), false, resting)
	labelAll()
end

-- Phòng đổi bậc khi đang mở chế độ Xây dựng: server dựng lại cả phòng, nên lưới, camera và mô hình phải lấy lại từ
-- phòng mới. Phòng mới không về kịp thì đóng hẳn, không để người chơi kẹt phím.
local reopening = false
local function reopenArranging()
	if reopening then
		return
	end
	reopening = true
	arrange.hide()
	local deadline = os.clock() + REOPEN_WAIT
	while not arrange.isOpen() and inOwnRoom() and roomState and os.clock() < deadline do
		arrange.show(roomState)
		if not arrange.isOpen() then
			task.wait(0.1)
		end
	end
	reopening = false
	if not arrange.isOpen() then
		afterArranging()
	end
end

local function setArranging(on: boolean)
	if on == arrange.isOpen() then
		return
	end
	local ctl = controls()
	if on then
		-- Đang mở màn khác (túi đồ...) thì không mở chồng; bảng thang máy thì đóng ngay dưới đây.
		if not inOwnRoom() or resting or UIState.anyOpenExcept({ "elevator" }) then
			return
		end
		closeElevator()
		arrange.show(roomState)
		if not arrange.isOpen() then
			return
		end
		if ctl then
			ctl:Disable()
		end
		ContextActionService:BindActionAtPriority(STILL_ACTION, function(): Enum.ContextActionResult
			return Enum.ContextActionResult.Sink
		end, false, F_PRIORITY, table.unpack(STILL_KEYS))
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid:Move(Vector3.zero)
		end
	else
		arrange.hide()
		afterArranging()
		return
	end
	UIState.set("arrange", on)
	hud.setRoom(here(), not inOwnRoom(), on, resting)
	labelAll()
end

local function onTriggered(prompt: ProximityPrompt)
	local kind = promptKind(prompt)
	if kind == "elevator" or (kind == "door" and ownerOf(prompt) == player.UserId) then
		awaitingList = true
		-- Nhắc ở sảnh nằm trong một Attachment của khối thang máy, nhắc ở cửa phòng nằm thẳng trong khối.
		elevatorAt = prompt:FindFirstAncestorWhichIsA("BasePart")
		Net.event("ElevatorOpen"):FireServer()
	elseif kind == "door" then
		Net.event("ElevatorGo"):FireServer(nil)
	elseif kind == "bed" and ownerOf(prompt) == player.UserId then
		Net.event("BedRest"):FireServer(true)
	end
end

local function watchCharacter(character: Model)
	resting = false

	labelAll()
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid == nil or not humanoid:IsA("Humanoid") then
		return
	end
	local function refresh()
		resting = character:GetAttribute(Attributes.Resting) == true
		hud.setRoom(here(), roomState ~= nil and not inOwnRoom(), arrange.isOpen(), resting)
		labelAll()
	end
	character:GetAttributeChangedSignal(Attributes.Resting):Connect(refresh)
	humanoid.Died:Connect(function()
		setArranging(false)
	end)
	refresh()
end

function RoomController:Start()
	-- D-100: nằm giường thì thể lực hồi thêm (máu hồi ở server, RoomService).
	local moveReleased = false -- phải thả phím đi một lần sau khi nằm, rồi đi lại mới là muốn dậy
	RunService.Heartbeat:Connect(function(dt: number)
		local body = player.Character
		local root = body and body:FindFirstChild("HumanoidRootPart")
		local at = elevatorAt
		if at and elevator.isOpen() and root and root:IsA("BasePart") then
			-- Cùng khoảng với server (RoomService.atElevator).
			local limit = RoomConfig.interactRange + RoomConfig.interactSlack
			if at.Parent == nil or PartReach(at, root.Position) > limit then
				closeElevator()
			end
		end
		local humanoid = body and body:FindFirstChildOfClass("Humanoid")
		local moving = humanoid ~= nil and humanoid.MoveDirection.Magnitude > 0.1
		if not resting then
			moveReleased = false
		elseif not moving then
			moveReleased = true
		elseif moveReleased then
			moveReleased = false
			Net.event("BedRest"):FireServer(false)
		end
		if resting then
			local c = player.Character
			MovementController.addStamina(
				Medical.bedStats(if c then (c:GetAttribute("BedLevel") :: number?) or 1 else 1).staminaPerSecond * dt
			)
		end
	end)
	elevator = ElevatorPanel.create({
		go = function(owner: number?)
			Net.event("ElevatorGo"):FireServer(owner)
			closeElevator()
		end,
		invite = function(userId: number)
			Net.event("RoomInvite"):FireServer(userId)
		end,
		uninvite = function(userId: number)
			Net.event("RoomUninvite"):FireServer(userId)
		end,
		close = closeElevator,
	})
	local arrangeActions = {
		move = function(uid: string, x: number, y: number, turn: number)
			Net.event("RoomMoveObject"):FireServer(uid, x, y, turn)
		end,
		done = function()
			setArranging(false)
		end,
	}
	local buildMode = Travel.isDev(Places, game.PlaceId, RunService:IsStudio())
	if buildMode then
		arrange = BuildRoomScreen.create({
			move = arrangeActions.move,
			done = arrangeActions.done,
			upgrade = function(uid)
				Net.event("CraftAction"):FireServer("upgrade", uid, "view")
			end,
			upgradeRoom = function()
				Net.event("RoomUpgrade"):FireServer()
			end,
			build = function(kind, x, y, turn)
				Net.event("RoomBuildStation"):FireServer(kind, x, y, turn)
			end,
		}) :: any -- cùng giao diện với ArrangeScreen.Screen; kiểu Room của màn này có thêm cấp bàn
	else
		arrange = ArrangeScreen.create(arrangeActions)
	end
	hud = RoomHud.create({
		arrange = function()
			setArranging(true)
		end,
		titleKey = if buildMode then "buildroom.title" else "arrange.title",
	})

	Net.event("ElevatorList").OnClientEvent:Connect(function(rooms: any, people: any)
		if type(rooms) ~= "table" then
			closeElevator()
			return
		end
		if not awaitingList and not elevator.isOpen() then
			return -- danh sách gửi lại khi bảng đã đóng trên máy này
		end
		awaitingList = false
		elevator.show(rooms :: { Types.RoomEntry }, if type(people) == "table" then people else {}, here())
		UIState.set("elevator", true)
		labelAll()
	end)

	Net.event("RoomState").OnClientEvent:Connect(function(state: any)
		local levelBefore = if roomState then roomState.level else nil
		roomState = if type(state) == "table" then state else nil
		if not inOwnRoom() then
			setArranging(false)
		elseif arrange.isOpen() then
			if roomState and levelBefore and roomState.level ~= levelBefore then
				task.spawn(reopenArranging)
			else
				arrange.update(roomState)
			end
		end
		hud.setRoom(here(), roomState ~= nil and not inOwnRoom(), arrange.isOpen(), resting)
		labelAll()
	end)

	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt, who: Player)
		if who == player then
			onTriggered(prompt)
		end
	end)
	local function track(descendant: Instance)
		if descendant:IsA("ProximityPrompt") then
			task.defer(function()
				if promptKind(descendant) and prompts[descendant] == nil then
					prompts[descendant] = true
					label(descendant)
					descendant.Destroying:Connect(function()
						prompts[descendant] = nil
					end)
				end
			end)
		end
	end
	for _, descendant in workspace:GetDescendants() do
		track(descendant)
	end
	workspace.DescendantAdded:Connect(track)
	Text.onLanguageChanged(labelAll)

	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if processed then
			return
		end
		local key = input.KeyCode
		if key == Enum.KeyCode.B and not UIState.anyOpenExcept({ "arrange", "elevator" }) then
			setArranging(not arrange.isOpen())
		elseif key == Enum.KeyCode.R and arrange.isOpen() then
			arrange.rotate()
		end
	end)
	-- Esc mở menu Roblox, game không nhận được phím: đóng bảng thang máy khi menu mở.
	GuiService.MenuOpened:Connect(function()
		setArranging(false)
		if elevator.isOpen() then
			closeElevator()
		end
	end)

	player.CharacterAdded:Connect(watchCharacter)
	if player.Character then
		task.spawn(watchCharacter, player.Character)
	end
end

return RoomController
