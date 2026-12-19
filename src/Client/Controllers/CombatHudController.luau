--!strict
-- Gắn tâm ngắm và ô vũ khí (UI/CombatHud) vào màn hình, cập nhật từ CombatController.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Items = require(ReplicatedStorage.Shared.Data.Items)
local Weapons = require(ReplicatedStorage.Shared.Data.Weapons)

local CameraController = require(script.Parent.CameraController)
local CombatController = require(script.Parent.CombatController)
local CombatHud = require(script.Parent.Parent.UI.CombatHud)
local UIState = require(script.Parent.Parent.UI.UIState)

local CombatHudController = { Places = { "raid" } } -- chỉ chạy ở place trận (docs/places.md)

function CombatHudController:Start()
	local player = Players.LocalPlayer :: Player
	local hud = CombatHud.create(player:WaitForChild("PlayerGui"))

	CombatController.onState(function(state)
		local def = if state.item then Items.byId[state.item] else nil
		local gun = if def and def.weapon then Weapons.guns[def.weapon] else nil
		hud.setWeapon({
			item = state.item,
			mag = state.mag,
			reserve = state.reserve,
			reloadEnds = state.reloadEnds,
			reloadTotal = if gun then gun.reloadTime else nil,
		})
	end)
	CombatController.onHit(function(headshot: boolean, killed: boolean)
		hud.flashHit(headshot, killed)
	end)

	RunService.RenderStepped:Connect(function()
		local visible = CameraController.mouseLocked() and not UIState.anyOpen()
		hud.setSpread(CombatController.currentSpread(), visible)
		hud.tick()
	end)
end

return CombatHudController
