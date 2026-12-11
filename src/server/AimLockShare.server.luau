-- AimLockShare v1.0 (Mecha Dino Arena) — gives clients the shot lock rule and keeps its settings in one place.
-- Kepu 2026-12-08 21:55 "A" on mockup docs/mockups/aim_rules_v0.1 (one 30 degree / 40 stud lock for every snapping shot, a
-- lock marker on screen). Pattern: TeamTagShare 1.0.
-- Clones ServerStorage.DinoArcade.AimLock into a Folder ReplicatedStorage.AimLockShared (made once; an existing one is kept)
-- and mirrors this script's attributes onto the folder at start and on every change:
--   AimLockEnabled (default true: the shot servers use AimLock.pick; false = each shot's pre-AimLock assist, no marker),
--   AimLockCone (30, degrees each side), AimLockReach (40, studs).
-- Servers (DiloAttack, TrooAttack, DiloMoves, TrooMoves, TrooSlot, HerreraMoves, Hook, Ink, Screech, TenoMoves, TheriMoves)
-- and AimLockHUD 1.0 (client) read the folder's attributes through AimLock.on / cone / reach.
-- Diagnostics: AimLockShareVersion, AimLockShareState ("ok" / "noModule").
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local VERSION = "1.0"
script:SetAttribute("AimLockShareVersion", VERSION)
for k, v in pairs({AimLockEnabled = true, AimLockCone = 30, AimLockReach = 40}) do
	if script:GetAttribute(k) == nil then script:SetAttribute(k, v) end
end
local mod = ServerStorage:WaitForChild("DinoArcade"):WaitForChild("AimLock", 30)
if not mod then
	script:SetAttribute("AimLockShareState", "noModule")
	return
end
local f = ReplicatedStorage:FindFirstChild("AimLockShared")
if not f then
	f = Instance.new("Folder")
	f.Name = "AimLockShared"
	mod:Clone().Parent = f
	f.Parent = ReplicatedStorage
end
local function mirror()
	for _, k in ipairs({"AimLockEnabled", "AimLockCone", "AimLockReach"}) do
		if f:GetAttribute(k) ~= script:GetAttribute(k) then f:SetAttribute(k, script:GetAttribute(k)) end
	end
end
mirror()
script.AttributeChanged:Connect(mirror)
-- v1.1 (Kepu 2026-12-09 18:00 "Each shot's own range", see AimLock 1.1): one more mirrored setting, AimLockOwnRangeEnabled
--   (default true: a shot locks out to its own range; false = AimLock 1.0's min(AimLockReach, range)). Same mirror rule.
script:SetAttribute("AimLockShareVersion", "1.1")
if script:GetAttribute("AimLockOwnRangeEnabled") == nil then script:SetAttribute("AimLockOwnRangeEnabled", true) end
local function mirrorOwn()
	if f:GetAttribute("AimLockOwnRangeEnabled") ~= script:GetAttribute("AimLockOwnRangeEnabled") then
		f:SetAttribute("AimLockOwnRangeEnabled", script:GetAttribute("AimLockOwnRangeEnabled"))
	end
end
mirrorOwn()
script:GetAttributeChangedSignal("AimLockOwnRangeEnabled"):Connect(mirrorOwn)
script:SetAttribute("AimLockShareState", "ok")
-- v1.2 (Troodon Parts Rework v1.0 Task 3, MDA-655, AimLock 1.2): one more mirrored setting, AimLockRiftHiddenEnabled (default
--   true: a dino with TrooRiftHiddenUntil ahead is hidden to every lock; false = AimLock 1.1). Same mirror rule.
script:SetAttribute("AimLockShareVersion", "1.2")
if script:GetAttribute("AimLockRiftHiddenEnabled") == nil then script:SetAttribute("AimLockRiftHiddenEnabled", true) end
local function mirrorRift()
	if f:GetAttribute("AimLockRiftHiddenEnabled") ~= script:GetAttribute("AimLockRiftHiddenEnabled") then
		f:SetAttribute("AimLockRiftHiddenEnabled", script:GetAttribute("AimLockRiftHiddenEnabled"))
	end
end
mirrorRift()
script:GetAttributeChangedSignal("AimLockRiftHiddenEnabled"):Connect(mirrorRift)
