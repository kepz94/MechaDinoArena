-- PickupToast v1.0 (Mecha Dino Arena) — the on-screen note when this player takes an island pickup (PickupServer 1.0; Kepu
-- 2026-12-15 17:44 "A" on docs/mockups/risky_pickups_v0.1.html, toast layout as the mockup's "In the game" scene).
-- Reads the local character's PickupLastAt (server time, written last by PickupServer) with PickupLastKind / PickupLastAmount /
-- PickupLastSpot. A new PickupLastAt -> a toast at the top centre for SHOW (2.2) s: a dark panel with a 2 px border in the
-- buff colour, title by kind ("+<n> HP" / "SPEED SURGE · <n> s" / "SHIELD · <n> s") and the spot name under it. A newer take
-- replaces the toast at once. ScreenGui "PickupToastGui" (ResetOnSpawn false, DisplayOrder 20, IgnoreGuiInset false).
-- Switch: script attribute PickupToastEnabled (default true, read at each take). Diagnostic: script PickupToastShown (count).
local Players = game:GetService("Players")

local VERSION = "1.0"
local SHOW = 2.2
local COLOURS = {heal = Color3.fromHex("5FD38A"), speed = Color3.fromHex("FFD23C"), shield = Color3.fromHex("58B8FF")}
script:SetAttribute("PickupToastVersion", VERSION)
if script:GetAttribute("PickupToastEnabled") == nil then script:SetAttribute("PickupToastEnabled", true) end
script:SetAttribute("PickupToastShown", 0)

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "PickupToastGui"
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.new(0.5, 0, 0, 72)
panel.Size = UDim2.fromOffset(300, 58)
panel.BackgroundColor3 = Color3.fromRGB(6, 16, 24)
panel.BackgroundTransparency = 0.22
panel.Visible = false
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)
local stroke = Instance.new("UIStroke")
stroke.Thickness = 2
stroke.Parent = panel
local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Size = UDim2.new(1, -16, 0, 30)
title.Position = UDim2.fromOffset(8, 5)
title.Font = Enum.Font.GothamBlack
title.TextSize = 22
title.TextColor3 = Color3.new(1, 1, 1)
title.Parent = panel
local sub = Instance.new("TextLabel")
sub.BackgroundTransparency = 1
sub.Size = UDim2.new(1, -16, 0, 18)
sub.Position = UDim2.fromOffset(8, 34)
sub.Font = Enum.Font.GothamMedium
sub.TextSize = 14
sub.TextColor3 = Color3.fromRGB(159, 184, 198)
sub.Parent = panel

local token = 0
local function show(char)
	if script:GetAttribute("PickupToastEnabled") == false then return end
	local kind = tostring(char:GetAttribute("PickupLastKind") or "")
	local amount = tonumber(char:GetAttribute("PickupLastAmount")) or 0
	local c = COLOURS[kind]
	if not c then return end
	title.Text = kind == "heal" and ("+%d HP"):format(amount) or kind == "speed" and ("SPEED SURGE · %d s"):format(amount)
		or ("SHIELD · %d s"):format(amount)
	sub.Text = "picked up · " .. tostring(char:GetAttribute("PickupLastSpot") or "")
	stroke.Color = c
	panel.Visible = true
	token += 1
	local mine = token
	script:SetAttribute("PickupToastShown", (script:GetAttribute("PickupToastShown") or 0) + 1)
	task.delay(SHOW, function() if token == mine then panel.Visible = false end end)
end

local function onCharacter(char)
	panel.Visible = false
	char:GetAttributeChangedSignal("PickupLastAt"):Connect(function() show(char) end)
end
if player.Character then onCharacter(player.Character) end
player.CharacterAdded:Connect(onCharacter)
