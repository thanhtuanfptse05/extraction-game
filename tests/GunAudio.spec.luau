--!strict
local Banks = require("../src/Shared/Config/GunAudioData")
local Config = require("../src/Shared/Config/GunAudio")
local Guns = require("../src/Shared/Config/Guns")
local Combat = require("../src/Shared/Config/Combat")
local Defs = require("../src/Shared/Data/GunDefs")
local Clip = require("../src/Shared/Models/GunClip")
local Timeline = require("../src/Shared/View/GunAudioTimeline")
local TestKit = require("./TestKit")

local function library(id: string): Clip.Library
	return require("../src/Shared/Models/GunClips/" .. id)
end

return function(t: TestKit.T)
	t.test("338 lựa chọn và khoảng cách giữa các đoạn trong 7 tệp", function()
		local files: { [string]: { { number } } } = {}
		local total, groups, silenced = 0, 0, 0
		for id, bank in Banks do
			t.ok(Config.banks[bank.name], id)
			if not files[bank.name] then
				files[bank.name] = {}
				groups += 1
			end
			if bank.cues.sup then
				silenced += 1
			end
			for key, cue in bank.cues do
				local name, first, duration, peak = Timeline.lookup(id, key)
				t.eq(name, bank.name)
				t.ok(first > 0 and duration > peak and peak >= 0, key)
				t.ok(cue[4] == "A" or cue[4] == "B" or cue[4] == "C")
				table.insert(files[bank.name], { first, first + duration })
				total += 1
			end
		end
		for _, file in files do
			table.sort(file, function(a, b)
				return a[1] < b[1]
			end)
			for i = 2, #file do
				t.ok(file[i][1] - file[i - 1][2] >= 0.24 - 1 / Config.samples)
			end
		end
		t.eq(groups, 7)
		t.eq(total, 338)
		t.eq(silenced, 17)
		t.eq(Banks.m4a1.cues.reloadEmpty[4], "A")
		t.eq(Banks.m4a1.cues.magout[4], "C")
		t.eq(Banks.m4a1.cues.magin[4], "B")
	end)

	t.test("Chọn tiếng theo phát thật, không chạy sẵn cả loạt", function()
		t.eq(#Defs, 20)
		for _, def in Defs do
			local id = Guns.byItem[def.id]
			t.eq(Timeline.shot(id, false, false, false), "live")
			t.eq(Timeline.shot(id, false, false, true), "far")
			t.eq(Timeline.shot(id, true, false, false), if Banks[id].cues.sup then "sup" else "live")
			t.ok(Banks[id].cues.live and Banks[id].cues.far)
			if def.fireModes and #def.fireModes > 1 then
				t.ok(Banks[id].cues.selector, id)
			end
		end
		t.eq(Timeline.shot("hai_nong", false, true, false), "both")
		t.eq(Timeline.shot("wpn_knife", false, false, false), nil)
		t.eq(Timeline.lookup("m4a1", "unknown"), nil)
		t.eq(Timeline.material("Metal"), "steel")
		t.eq(Timeline.material("WoodPlanks"), "wood")
		t.eq(Timeline.material("Mud"), "soil")
		t.eq(Timeline.material("Brick"), "concrete")
	end)

	for _, id in Guns.order do
		t.test(id .. " · mốc hình, bù âm và quét từng khung", function()
			local clips = library(id).clips
			local used: { [string]: boolean } = {}
			for _, name in { "draw", "inspect", "dry", "mode", "reload", "reloadEmpty" } do
				local clip = clips[name]
				if not clip then
					continue
				end
				local kind = if name == "reloadEmpty" then "reload" else name
				for _, rate in { 0.5, 1, 2 } do
					for _, fps in { 15, 30, 60 } do
						local plan = Timeline.action(id, kind, clip, rate)
						t.ok(#plan.events > 0, name)
						local seen = 0
						for frame = 0, math.ceil(plan.duration * fps) do
							local now = frame / fps
							local function play(key: string, skip: number)
								seen += 1
								local event = plan.events[seen]
								local bank, _, length, peak = Timeline.lookup(id, key)
								t.ok(bank and skip >= 0 and skip < length, key)
								t.eq(event.key, key)
								t.ok(
									math.abs(now + peak - skip - event.contact) <= 1 / math.max(Clip.FPS, fps) + 1e-6,
									key
								)
								used[key] = true
							end
							Timeline.advance(plan, now, play, 1 / fps)
							Timeline.advance(plan, now, play, 1 / fps)
						end
						t.eq(seen, #plan.events, name)
					end
				end
			end
			t.ok(used.draw and used.dry)
			local cycle = Timeline.cycle(id, 1)
			if cycle then
				for _, event in cycle.events do
					used[event.key] = true
				end
				t.eq(#cycle.events, if id == "awm" or id == "kar98k" then 5 else 2)
			end
			if not clips.mode then
				used.selector = true
			end
			if Guns.spin[id] then
				used.hold = true
			end
			for key in Banks[id].cues do
				if key == "live" or key == "sup" or key == "far" or key == "both" or key == "cancel" then
					continue
				end
				if key == "spinShot" or key == "racks" or key == "interrupted" or key == "cycle" then
					continue
				end
				if string.match(key, "%d$") or string.match(key, "^reload") or key == "inspect" then
					continue
				end
				t.ok(used[key], "thiếu " .. key)
			end
		end)
	end
	t.test("Nạp từng viên khớp ShellIn kể cả khi lặp hoặc ngắt", function()
		for _, def in Defs do
			if not def.reloadPerShell then
				continue
			end
			local id = Guns.byItem[def.id]
			local clips = library(id).clips
			for _, clip in { clips.reload, clips.reloadEmpty or clips.reload } do
				local frames = {}
				for _, m in clip.marks do
					if m[2] == "ShellIn" then
						table.insert(frames, m[1])
					end
				end
				for count = 1, def.magazine do
					local open = Combat.shellReloadOpen
					local rate = Clip.seconds(clip) / (open + count * def.reloadTime)
					local plan = Timeline.action(id, "reload", clip, rate, count, open, def.reloadTime)
					local shells = 0
					for _, event in plan.events do
						if event.key == "shell" then
							shells += 1
							t.eq(Timeline.frame(plan, event.contact, 0), frames[math.min(shells, #frames)])
						end
					end
					t.eq(shells, count)
					local played = 0
					for i = 0, math.floor((open + def.reloadTime) * 60) do
						Timeline.advance(plan, i / 60, function(key)
							if key == "shell" then
								played += 1
							end
						end)
					end
					t.eq(played, 1)
				end
			end
		end
	end)
	t.test("Inspect đến muộn không dồn mốc đã qua", function()
		local plan = Timeline.action("mp5", "inspect", library("mp5").clips.inspect, 1)
		local played = 0
		Timeline.advance(plan, plan.duration + 1, function()
			played += 1
		end)
		t.eq(played, 0)
		t.eq(plan.next, #plan.events + 1)
	end)
end
