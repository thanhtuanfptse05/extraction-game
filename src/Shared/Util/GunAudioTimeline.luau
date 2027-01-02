--!strict
-- Đồng hồ âm thanh thuần. Mốc theo khung của clip đang chiếu, không có timer tồn tại sau khi đổi action.
local Banks = require("../Config/GunAudioData")
local Config = require("../Config/GunAudio")
local Clip = require("../Models/GunClip")

local Timeline = {}
export type Event = { at: number, contact: number, key: string }
export type Plan = { events: { Event }, next: number, duration: number, frames: { { number } }? }
local function resolve(id: string, key: string): (Banks.Bank, Banks.Cue?)
	local own = Banks[id]
	if own and own.cues[key] then
		return own, own.cues[key]
	end
	return Banks.kit, Banks.kit.cues[key]
end

function Timeline.lookup(id: string, key: string): (string?, number, number, number)
	local bank, cue = resolve(id, key)
	if not cue then
		return nil, 0, 0, 0
	end
	return bank.name,
		(cue[1] :: number) / Config.samples,
		(cue[2] :: number) / Config.samples,
		(cue[3] :: number) / Config.samples
end

function Timeline.shot(id: string, muted: boolean, both: boolean, far: boolean): string?
	local bank = Banks[id]
	if not bank then
		return nil
	end
	if muted and bank.cues.sup then
		return "sup"
	end
	if far then
		return "far"
	end
	if both and bank.cues.both then
		return "both"
	end
	return "live"
end

local function add(plan: Plan, gun: string, time: number, key: string?)
	if not key then
		return
	end
	local bank, _, _, peak = Timeline.lookup(gun, key)
	if not bank then
		return
	end
	table.insert(plan.events, { at = time - peak, contact = time, key = key })
end

local function finish(plan: Plan): Plan
	table.sort(plan.events, function(a, b)
		return a.at < b.at
	end)
	return plan
end

-- Nạp từng viên. Cùng đường thời gian điều khiển cả khung tay và tiếng gài,
-- kể cả khi số viên cần nạp lớn hơn số động tác dựng sẵn trong clip.
local function shells(plan: Plan, id: string, clip: Clip.Clip, count: number, open: number, perShell: number)
	local frames: { { number } } = { { 0, 0 } }
	local inserts: { number } = {}
	local bolt: number? = nil
	for _, m in clip.marks do
		if m[2] == "ShellIn" then
			table.insert(inserts, m[1])
		elseif m[2] == "BoltRelease" then
			bolt = m[1]
		end
	end
	if #inserts == 0 then
		return
	end
	local multiple = plan.duration / (open + count * perShell)
	local interval = perShell * multiple
	local start = open * multiple
	add(plan, id, start * 0.55, "gate")
	local first = inserts[1]
	local step = if #inserts > 1 then inserts[2] - first else 18
	table.insert(frames, { start, first - step * 0.7 })
	for i = 1, count do
		local frame = inserts[math.min(i, #inserts)]
		local t = start + (i - 0.15) * interval
		if i > #inserts then
			-- Quay lại đầu nhịp ở khoảng tay rời cửa nạp.
			local reset = t - interval * 0.72
			table.insert(frames, { reset, frame + step * 0.28 })
			table.insert(frames, { reset, frame - step * 0.72 })
		end
		table.insert(frames, { t, frame })
		add(plan, id, t, "shell")
		-- Khi chỉ nạp 1–2 viên, bỏ qua các lần đưa tay vào cửa nạp còn thừa.
		if i == count and count < #inserts then
			local leave = t + interval * 0.02
			table.insert(frames, { leave, frame + step * 0.02 })
			table.insert(frames, { leave, inserts[#inserts] + step * 0.02 })
		end
	end
	if bolt then
		local t = plan.duration - 0.046 * interval
		table.insert(frames, { t, bolt })
		add(plan, id, t, "bolt")
	end
	table.insert(frames, { plan.duration, clip.n - 1 })
	plan.frames = frames
end

function Timeline.frame(plan: Plan, seconds: number, normal: number): number
	local frames = plan.frames
	if not frames then
		return normal
	end
	for i = 2, #frames do
		local b = frames[i]
		if seconds < b[1] then
			local a = frames[i - 1]
			return a[2] + (b[2] - a[2]) * math.clamp((seconds - a[1]) / (b[1] - a[1]), 0, 1)
		end
	end
	return frames[#frames][2]
end

function Timeline.action(
	id: string,
	kind: string,
	clip: Clip.Clip,
	rate: number,
	count: number?,
	open: number?,
	perShell: number?
): Plan
	local d = Clip.seconds(clip) / rate
	local plan: Plan = { events = {}, next = 1, duration = d }
	local bank = Banks[id]
	if not bank then
		return plan
	end
	if kind == "draw" then
		add(plan, id, d * 0.42, "draw")
	elseif kind == "reload" and count and count > 0 and open and perShell then
		shells(plan, id, clip, count, open, perShell)
	elseif kind == "reload" and id == "kar98k" and #clip.marks == 0 then
		for _, m in Config.karReload do
			add(plan, id, m[1] / Clip.FPS / rate, m[2])
		end
	elseif kind == "mode" or kind == "dry" or kind == "inspect" or kind == "reload" then
		for _, m in clip.marks do
			local tag: string = m[2]
			local key: string? = bank.marks[tag]
			if kind == "dry" and tag == "DryFire" then
				key = "dry"
			elseif kind == "mode" then
				key = if tag == "ModeButton" then "modebutton" else "selector"
			elseif tag == "ShellTouch" then
				key = "gate"
			elseif tag == "BoltClose" and id == "spas_12" then
				key = nil
			end
			add(plan, id, m[1] / Clip.FPS / rate, key)
		end
		if #plan.events == 0 and kind == "mode" then
			add(plan, id, 0, "selector")
		end
	end
	return finish(plan)
end

function Timeline.fireRate(clip: Clip.Clip, interval: number): number
	if #clip.shots < 2 then
		return 1
	end
	return math.max(1, (clip.shots[2] - clip.shots[1]) / Clip.FPS / interval)
end

function Timeline.cycle(id: string, rate: number): Plan?
	local points = Config.cycle[id]
	if not points then
		return nil
	end
	local plan: Plan = { events = {}, next = 1, duration = 0 }
	for _, point in points do
		add(plan, id, point[1] / Clip.FPS / rate, point[2])
	end
	return finish(plan)
end

function Timeline.advance(plan: Plan, elapsed: number, play: (string, number, number) -> (), dt: number?)
	-- Dưới 30 FPS, lấy khung gần nhất cho tiếng rất ngắn. Không đặt hẹn vượt sang hành động sau.
	local lead = math.clamp((dt or 0) - 1 / Clip.FPS, 0, 1 / Clip.FPS)
	while true do
		local ev = plan.events[plan.next]
		if not ev or ev.at > elapsed + lead then
			break
		end
		plan.next += 1
		if elapsed - ev.contact <= Config.late then
			-- Trễ một khung vẫn phải nghe được cú chạm, không tua qua cả tiếng ngắn.
			play(ev.key, math.max(0, math.min(elapsed, ev.contact) - ev.at), ev.contact - elapsed)
		end
	end
end

function Timeline.material(name: string): string
	if name == "Glass" or name == "Ice" then
		return "glass"
	end
	if name == "Water" then
		return "water"
	end
	if name == "Wood" or name == "WoodPlanks" then
		return "wood"
	end
	if name == "Metal" or name == "DiamondPlate" or name == "CorrodedMetal" or name == "Foil" then
		return "steel"
	end
	if
		name == "Grass"
		or name == "Ground"
		or name == "Mud"
		or name == "Sand"
		or name == "Snow"
		or name == "LeafyGrass"
	then
		return "soil"
	end
	return "concrete"
end
return Timeline
