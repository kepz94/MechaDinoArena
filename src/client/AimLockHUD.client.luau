-- AimLockHUD v1.0 (Mecha Dino Arena) — the red lock bracket on the dino your next snapping shot goes to (LocalScript,
-- StarterPlayerScripts). Kepu 2026-12-08 21:47 "Some just shoot from Hella far and some feel aimless"; 21:55 "A" on mockup
-- docs/mockups/aim_rules_v0.1 "A · Lock marker"; answers "40 for everything", "Never lock hidden dinos".
-- Rule: ReplicatedStorage.AimLockShared.AimLock (AimLock 1.0, AimLockShare 1.0) pick() from your HumanoidRootPart along its
--   flat facing (shots fire where the dino faces, MechaButtons 1.42): the nearest enemy within AimLockCone (30) degrees and
--   AimLockReach (40) studs, not cloaked / Hidden, clear line. The shot servers make the same pick at the shot.
-- Shown while: AimLock is on (AimLockEnabled), script attribute AimLockHUDEnabled ~= false (read per tick), you are out of the
--   menu (InMenu ~= true), alive, and have a snapping move: you are a Dilo or a Troodon (main attack), or one of SkillSlot1..4
--   (player attributes) is a snapping part (screech, hookarm, ink, quills, goo, tmortar, zhook, zsnare, dgatling, dmortar,
--   olantern, osleep).
-- Enemies: in a match (ReplicatedStorage.Hardpoint HpLive and your HardpointTeam "A" / "B"): the other team (players:
--   HardpointTeam, bots in DinoIsland.Bots: HardpointBotTeam); Free for All (HpMode "ffa"): everyone else. Off a match: every
--   other player not in your squad (SquadId) and every bot. Alive: Humanoid Health > 0, else DummyHealth > 0 and DummyState ~= "ko".
-- Look: a Frame "AimLockMark" in the ScreenGui "AimLockHUD" (PlayerGui, ResetOnSpawn false, IgnoreGuiInset, DisplayOrder 5,
--   under the HUD's 6) placed every frame at the camera's WorldToViewportPoint of the target's root (+1 stud up), AnchorPoint
--   0.5 (AlwaysOnTop BillboardGuis do not draw in this game: TeamTags 1.1's note); hidden behind the camera / off the screen.
--   58 x 58 px (phone 50), four red corner brackets rgb(255, 77, 94), a gentle pulse (UIScale 1 .. 1.1, 1 s).
--   Dilo / Troodon: the ArenaTouch main button (DiloMain / TrooMain) gets a red UIStroke "AimLockGlow" while locked.
-- The pick runs every TICK (0.1 s); the bracket follows the target every frame.
-- Diagnostics: script AimLockHUDVersion, AimLockHUDState ("off" / "none" / "lock"), AimLockHUDTarget (name or "").
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local VERSION = "1.0"
VERSION = "1.1" -- v1.1 Raptor pounce counts (PounceMain glow) + AimLockTarget ObjectValue (MDA-620)
script:SetAttribute("AimLockHUDVersion", VERSION)
if script:GetAttribute("AimLockHUDEnabled") == nil then script:SetAttribute("AimLockHUDEnabled", true) end
local function setState(s, n)
	if script:GetAttribute("AimLockHUDState") ~= s then script:SetAttribute("AimLockHUDState", s) end
	if script:GetAttribute("AimLockHUDTarget") ~= (n or "") then script:SetAttribute("AimLockHUDTarget", n or "") end
end
setState("off")

local player = Players.LocalPlayer
local shared = ReplicatedStorage:WaitForChild("AimLockShared", 60)
local mod = shared and shared:WaitForChild("AimLock", 10)
if not mod then return end
local ok, AL = pcall(require, mod)
if not ok or type(AL) ~= "table" then return end

local TICK = 0.1
local RED = Color3.fromRGB(255, 77, 94)
local SNAP = {screech = true, hookarm = true, ink = true, quills = true, goo = true, tmortar = true, zhook = true, zsnare = true,
	dgatling = true, dmortar = true, olantern = true, osleep = true}
local MAIN = {Dilo = "DiloMain", Troodon = "TrooMain"}
-- v1.1 (MDA-620; Kepu 2026-12-09 15:18 "it would show the lock on thingy for my pounce attack but it doesn't actually hit" -> 15:27
--   "Pounce steers to lock"): the Raptor's main attack (the pounce, PounceTest 1.11) now steers to this lock, so the Raptor counts as
--   having a snapping move and its ATTACK button ("PounceMain") glows while locked. The locked model is also published in an
--   ObjectValue "AimLockTarget" (child of this script; nil = no lock) for PounceTest to read at launch. Switch: script attribute
--   AimLockHUDRaptorEnabled (default true, read per tick; false = 1.0: the Raptor shows the bracket only with a snapping part).
if script:GetAttribute("AimLockHUDRaptorEnabled") == nil then script:SetAttribute("AimLockHUDRaptorEnabled", true) end
local function mainOf(char) -- v1.1
	local sp = char:GetAttribute("Species")
	if sp == "Raptor" and script:GetAttribute("AimLockHUDRaptorEnabled") ~= false then return "PounceMain" end
	return MAIN[sp]
end
-- v1.2 (Kepu 2026-12-09 18:00 screen recording, the Troodon "shooting at nothing" past the 40-stud lock; picks "Each shot's own
--   range", "Straight ahead as now"): while AimLock.ownRange() (AimLockShared AimLockOwnRangeEnabled ~= false, AimLock 1.1) and
--   script attribute AimLockHUDOwnRangeEnabled ~= false (default true, read per tick), the bracket for a Troodon or a Dilo uses
--   its main attack's own range, the same number its server locks with: Troodon TrooPodRange (22.5) x TrooStatEyesReach (1) x
--   scale (TrooAttackServer 1.14; assumes its TrooAttackStatsEnabled is on, the default), Dilo DiloDartRange (30) x scale
--   (DiloAttackServer 1.17). Every other dino (Raptor pounce, parts only) keeps AimLockReach (40). Diagnostic: script
--   AimLockHUDReach (studs used by the last pick).
if script:GetAttribute("AimLockHUDOwnRangeEnabled") == nil then script:SetAttribute("AimLockHUDOwnRangeEnabled", true) end
script:SetAttribute("AimLockHUDVersion", "1.2")
local function ownReach(char)
	if script:GetAttribute("AimLockHUDOwnRangeEnabled") == false or not (AL.ownRange and AL.ownRange()) then return nil end
	local sp = char:GetAttribute("Species")
	local okS, s = pcall(function() return char:GetScale() end)
	s = okS and s or 1
	local r
	if sp == "Troodon" then
		r = math.max(0, tonumber(char:GetAttribute("TrooPodRange")) or 22.5) * math.max(0, tonumber(char:GetAttribute("TrooStatEyesReach")) or 1) * s
	elseif sp == "Dilo" then
		r = math.max(0, tonumber(char:GetAttribute("DiloDartRange")) or 30) * s
	end
	if r then script:SetAttribute("AimLockHUDReach", math.floor(r * 10 + 0.5) / 10) end
	return r
end
local targetRef = script:FindFirstChild("AimLockTarget") or Instance.new("ObjectValue") -- v1.1
targetRef.Name = "AimLockTarget"
targetRef.Parent = script

local gui = Instance.new("ScreenGui")
gui.Name = "AimLockHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 5
gui.Parent = player:WaitForChild("PlayerGui")
local mark = Instance.new("Frame")
mark.Name = "AimLockMark"
mark.AnchorPoint = Vector2.new(0.5, 0.5)
mark.BackgroundTransparency = 1
mark.Size = UDim2.fromOffset(58, 58)
mark.Visible = false
mark.Parent = gui
local lockRoot = nil -- the locked target's root (placed every frame)
local box = Instance.new("Frame")
box.Name = "Box"
box.AnchorPoint = Vector2.new(0.5, 0.5)
box.Position = UDim2.fromScale(0.5, 0.5)
box.Size = UDim2.fromScale(1, 1)
box.BackgroundTransparency = 1
box.Parent = mark
local pulse = Instance.new("UIScale")
pulse.Parent = box
for i, c in ipairs({{0, 0}, {1, 0}, {0, 1}, {1, 1}}) do
	for _, horiz in ipairs({true, false}) do
		local f = Instance.new("Frame")
		f.Name = ("C%d%s"):format(i, horiz and "H" or "V")
		f.BorderSizePixel = 0
		f.BackgroundColor3 = RED
		f.AnchorPoint = Vector2.new(c[1], c[2])
		f.Position = UDim2.fromScale(c[1], c[2])
		f.Size = horiz and UDim2.new(0.32, 0, 0, 4) or UDim2.new(0, 4, 0.32, 0)
		f.Parent = box
	end
end

local function now() return workspace:GetServerTimeNow() end
local function alive(m)
	local h = m:FindFirstChildOfClass("Humanoid")
	if h then return h.Health > 0 end
	local hp = m:GetAttribute("DummyHealth")
	return m:GetAttribute("DummyState") ~= "ko" and (typeof(hp) ~= "number" or hp > 0)
end
local function hasSnap(char)
	if mainOf(char) then return true end -- v1.1 (1.0: MAIN[species])
	for n = 1, 4 do
		if SNAP[player:GetAttribute("SkillSlot" .. n)] then return true end
	end
	return false
end
local function enemies(char)
	local hp = ReplicatedStorage:FindFirstChild("Hardpoint")
	local myTeam = player:GetAttribute("HardpointTeam")
	local inMatch = hp ~= nil and hp:GetAttribute("HpLive") == true and (myTeam == "A" or myTeam == "B")
	local ffa = inMatch and hp:GetAttribute("HpMode") == "ffa"
	local mySquad = player:GetAttribute("SquadId")
	local out = {}
	for _, pl in ipairs(Players:GetPlayers()) do
		local c = pl.Character
		if pl ~= player and c and alive(c) then
			local enemy
			if inMatch then enemy = ffa or pl:GetAttribute("HardpointTeam") ~= myTeam
			else enemy = not (type(mySquad) == "string" and mySquad ~= "" and pl:GetAttribute("SquadId") == mySquad) end
			if enemy then table.insert(out, c) end
		end
	end
	local isl = workspace:FindFirstChild("DinoIsland")
	local bots = isl and isl:FindFirstChild("Bots")
	if bots then
		for _, b in ipairs(bots:GetChildren()) do
			if b:IsA("Model") and b ~= char and alive(b) then
				local t = b:GetAttribute("HardpointBotTeam")
				if not inMatch or ffa or (t ~= nil and t ~= myTeam) then table.insert(out, b) end
			end
		end
	end
	return out
end
local glowOn = nil -- the button carrying the glow
local btnCache = {} -- [button name] = the ArenaTouch button found last
local function glow(char, on)
	local want = nil
	if on and char then
		local name = mainOf(char) -- v1.1 (1.0: MAIN[species])
		if name and not (btnCache[name] and btnCache[name]:IsDescendantOf(player.PlayerGui)) then
			btnCache[name] = player.PlayerGui:FindFirstChild(name, true)
		end
		want = name and btnCache[name] or nil
	end
	if glowOn and glowOn ~= want then
		local s = glowOn:FindFirstChild("AimLockGlow")
		if s then s:Destroy() end
		glowOn = nil
	end
	if want and not want:FindFirstChild("AimLockGlow") then
		local s = Instance.new("UIStroke")
		s.Name = "AimLockGlow"
		s.Color = RED
		s.Thickness = 4
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = want
		glowOn = want
	end
end

local acc = 0
RunService.RenderStepped:Connect(function(dt)
	pulse.Scale = 1 + 0.05 * (1 + math.sin(os.clock() * 2 * math.pi))
	local cam = workspace.CurrentCamera
	if lockRoot and lockRoot.Parent and cam then
		local v, onScreen = cam:WorldToViewportPoint(lockRoot.Position + Vector3.new(0, 1, 0))
		mark.Visible = onScreen and v.Z > 0
		mark.Position = UDim2.fromOffset(v.X, v.Y)
	else
		mark.Visible = false
	end
	acc += dt
	if acc < TICK then return end
	acc = 0
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local on = AL.on() and script:GetAttribute("AimLockHUDEnabled") ~= false and player:GetAttribute("InMenu") ~= true
		and hum ~= nil and hum.Health > 0 and root ~= nil and hasSnap(char)
	if not on then
		lockRoot = nil
		targetRef.Value = nil -- v1.1
		glow(char, false)
		setState("off")
		return
	end
	local target = AL.pick(enemies(char), root.Position, root.CFrame.LookVector)
	local own = ownReach(char) -- v1.2: the main attack's own range (Troodon / Dilo)
	if own then target = AL.pick(enemies(char), root.Position, root.CFrame.LookVector, nil, own) end
	local tr = target and AL.rootOf(target)
	if tr then
		local phone = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
		local px = phone and 50 or 58
		if mark.Size.X.Offset ~= px then mark.Size = UDim2.fromOffset(px, px) end
		lockRoot = tr
		targetRef.Value = target -- v1.1
		glow(char, true)
		setState("lock", target.Name)
	else
		lockRoot = nil
		targetRef.Value = nil -- v1.1
		glow(char, false)
		setState("none")
	end
end)
