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

-- v1.3 (MDA-622; Kepu 2026-12-09 18:21 "A" on mockup docs/mockups/aim_lock_parts_v0.1 "A · Ring on each button that reaches"):
--   while script attribute AimLockHUDPartRingsEnabled ~= false (default true, read per tick), AimLock.ownRange() and
--   AimLockHUDOwnRangeEnabled ~= false:
--   * reaches: the main attack (mainOf: Troodon / Dilo = ownReach, Raptor pounce = AimLockReach 40) and every snapping part in
--     SkillSlot1..4 at its own range, the same number its server locks with (PART_REACH below; studs, flat; "x s" = x the
--     dino's scale). Shock Cannon assumes ScreechServer's ScreechShockCannonEnabled (default on: always the full range).
--   * the bracket: AimLock pick out to the longest of those reaches (the nearest enemy in the cone wins, as before);
--   * the main ATTACK glow and the AimLockTarget ObjectValue (the Raptor pounce steering, MDA-620) only when the target is
--     within the main attack's reach;
--   * part buttons (MechaButtons Slot_1 / Slot_2): a red ring (a Frame "AimLockRing_<n>" laid over the button, UICorner 0.22,
--     red UIStroke 4) while the tap part (slot n) reaches the target; the button's "Pull" label turns red while the pull part
--     (slot n + 2) reaches it (only when the label shows its normal colour, so MechaButtons' white while pulling and the Teno
--     grab green still win; put back to its normal colour after).
--   false = 1.2 exactly (no rings). Diagnostics: script AimLockHUDMaxReach (studs), AimLockHUDRings ("1,p2" style list of
--   lit buttons: n = tap ring, pn = pull label).
if script:GetAttribute("AimLockHUDPartRingsEnabled") == nil then script:SetAttribute("AimLockHUDPartRingsEnabled", true) end
script:SetAttribute("AimLockHUDVersion", "1.3")
local function attrN(char, k, d) return tonumber(char:GetAttribute(k)) or d end
local PART_REACH = { -- id -> function(char, s): the server's lock range for that part
	screech = function(c) return math.max(8, attrN(c, "ScreechRange", 50)) end, -- ScreechServer: maxR (Shock Cannon = full range)
	hookarm = function(c) return attrN(c, "HookRange", 60) end, -- HookServer
	ink = function(c) return attrN(c, "InkRange", 60) end, -- InkServer
	quills = function(c, s) return math.max(1, attrN(c, "QuillRange", 40)) * s end, -- HerreraMovesServer quills
	goo = function(c, s) return attrN(c, "GooAssistMax", 45) * s end, -- HerreraMovesServer 1.16 Goo
	tmortar = function(c) return attrN(c, "TenoMortarRange", 60) end, -- TenoMovesServer mortar
	zhook = function(c) return math.max(0, attrN(c, "TheriHookRange", 50)) end, -- TheriMovesServer hook
	zsnare = function(c) return math.max(0, attrN(c, "TheriSnareRange", 35)) end, -- TheriMovesServer snare
	dgatling = function(c, s) return math.max(1, attrN(c, "DiloDartRange", 30)) * s end, -- DiloMovesServer gatling
	dmortar = function(c) return math.max(1, attrN(c, "DiloPartMortarRange", 40)) end, -- DiloMovesServer mortar
	olantern = function(c) return math.max(1, attrN(c, "TrooPartLanternRange", 40)) end, -- TrooMovesServer lantern
	osleep = function(c) return math.max(1, attrN(c, "TrooPartSleepRange", 120)) end, -- TrooSlotServer sleep dart
}
-- v1.6 (Kepu 2026-12-15 15:01 "A" on mockup docs/mockups/micro_missiles_aim_v0.1 "A · Follow the lock"; MicroMissileServer 1.2):
--   while script attribute AimLockHUDMicroEnabled ~= false (default true, read at start) the Raptor's Micro Missiles ("mmissile")
--   is a snapping part: SNAP.mmissile (a Raptor with it slotted has a lock) and PART_REACH.mmissile = MicroRange (80, the number
--   MicroMissileServer 1.2 locks out to), so the bracket reaches out to 80 while the missiles are ready (1.4 ready rule: the
--   button's label not dimmed / the PC tile "ready") and the Micro Missiles button (and PC tile) gets the red ring while they
--   reach the bracketed dino. false = 1.5 exactly.
if script:GetAttribute("AimLockHUDMicroEnabled") == nil then script:SetAttribute("AimLockHUDMicroEnabled", true) end
if script:GetAttribute("AimLockHUDMicroEnabled") ~= false then
	SNAP.mmissile = true
	PART_REACH.mmissile = function(c) return math.max(0, attrN(c, "MicroRange", 80)) end -- MicroMissileServer 1.2
end
local PULL_NORMAL = Color3.fromRGB(255, 217, 168) -- MechaButtons PULL_COLOR
local function ringsOn()
	return script:GetAttribute("AimLockHUDPartRingsEnabled") ~= false and script:GetAttribute("AimLockHUDOwnRangeEnabled") ~= false
		and AL.ownRange ~= nil and AL.ownRange()
end
local function reachPlan(char)
	local okS, s = pcall(function() return char:GetScale() end)
	s = okS and s or 1
	local plan = {slots = {}, max = 0}
	if mainOf(char) then
		plan.main = ownReach(char) or AL.reach()
		plan.max = plan.main
	end
	for n = 1, 4 do
		local f = PART_REACH[player:GetAttribute("SkillSlot" .. n)]
		local r = f and f(char, s)
		if r and r > 0 then
			plan.slots[n] = r
			if r > plan.max then plan.max = r end
		end
	end
	return plan
end
local ringFrames = {}
local function partBtn(n)
	local g = player.PlayerGui:FindFirstChild("MechaButtons")
	return g and g:FindFirstChild("Slot_" .. n)
end
local function setRing(n, on)
	local b = partBtn(n)
	local r = ringFrames[n]
	if on and b and b.Visible then
		if not (r and r.Parent == b.Parent) then
			if r then r:Destroy() end
			r = Instance.new("Frame")
			r.Name = "AimLockRing_" .. n
			r.BackgroundTransparency = 1
			r.Active = false
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0.22, 0)
			c.Parent = r
			local st = Instance.new("UIStroke")
			st.Color = RED
			st.Thickness = 4
			st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			st.Parent = r
			r.Parent = b.Parent
			ringFrames[n] = r
		end
		r.AnchorPoint, r.Position, r.Size, r.SizeConstraint, r.ZIndex = b.AnchorPoint, b.Position, b.Size, b.SizeConstraint, b.ZIndex + 1
		r.Visible = true
	elseif r then
		r.Visible = false
	end
	local l = b and b:FindFirstChild("Pull")
	return l
end
local function setPull(l, on)
	if not (l and l:IsA("TextLabel")) then return end
	if on then
		if l.TextColor3 == PULL_NORMAL then l.TextColor3 = RED end
	elseif l.TextColor3 == RED then
		l.TextColor3 = PULL_NORMAL
	end
end
local function clearRings()
	for n = 1, 2 do setPull(setRing(n, false), false) end
	if script:GetAttribute("AimLockHUDRings") ~= "" then script:SetAttribute("AimLockHUDRings", "") end
end
-- v1.4 (MDA-622; Kepu 2026-12-09 18:47 "I have a problem with the aim marker showing even tho my attack is on cool down";
--   pick "Hide it"): while script attribute AimLockHUDReadyOnlyEnabled ~= false (default true, read per tick) the 1.3 plan keeps
--   only the moves that are ready to fire right now, so the marker, the ATTACK glow, the button rings and the pull-label tint
--   come only from ready moves, and nothing ready = no marker. Ready means what the buttons already show:
--   * Troodon pod: a charge left (TrooLocalLeft, else TrooPodLeft) > 0 (ArenaTouch 1.18 dims the ATTACK at 0);
--   * Dilo spit: not reloading (DiloLocalSpitReloadAt in the past while DiloLocalSpitMag >= 1) and the dart refilled:
--     now - DiloLocalDartAt >= DiloDartCooldown (DiloSpitGap while DiloSpitOnly), or DiloDartReadyAt newer than DiloLocalDartAt
--     (ArenaTouch's "ready" rule);
--   * Raptor pounce: PouncePredictedAt + PounceCooldown (3) <= now (ArenaTouch's move timer);
--   * a part: its MechaButtons label is not dimmed (Slot_n.Main / Slot_n.Pull TextTransparency < 0.45; MechaButtons sets 0.5
--     while the part is not ready); no MechaButtons button = counted ready (1.3).
--   false = 1.3 exactly. Diagnostic: script AimLockHUDReady ("main,1,p2" style list of ready reaching moves considered).
if script:GetAttribute("AimLockHUDReadyOnlyEnabled") == nil then script:SetAttribute("AimLockHUDReadyOnlyEnabled", true) end
script:SetAttribute("AimLockHUDVersion", "1.4")
local function mainReady(char)
	local sp = char:GetAttribute("Species")
	local now = workspace:GetServerTimeNow()
	if sp == "Troodon" then
		local maxC = math.clamp(math.floor(tonumber(char:GetAttribute("TrooPodCharges")) or 2), 1, 3)
		local nowC = math.floor(tonumber(char:GetAttribute("TrooLocalLeft")) or tonumber(char:GetAttribute("TrooPodLeft")) or maxC)
		return nowC > 0
	elseif sp == "Dilo" then
		local mag = math.floor(tonumber(char:GetAttribute("DiloLocalSpitMag")) or 0)
		if mag >= 1 and (tonumber(char:GetAttribute("DiloLocalSpitReloadAt")) or 0) > now then return false end
		local cd = math.max(0.01, tonumber(char:GetAttribute("DiloDartCooldown")) or 1.5)
		if char:GetAttribute("DiloSpitOnly") == true then cd = math.max(0.01, tonumber(char:GetAttribute("DiloSpitGap")) or 0.35) end
		local last = tonumber(char:GetAttribute("DiloLocalDartAt")) or -math.huge
		if (tonumber(char:GetAttribute("DiloDartReadyAt")) or -math.huge) > last then return true end
		return now - last >= cd
	elseif sp == "Raptor" then
		local st = char:GetAttribute("PouncePredictedAt")
		local cd = tonumber(char:GetAttribute("PounceCooldown")) or 3
		return not (typeof(st) == "number" and st + cd > now)
	end
	return true
end
local pcSlotReady = nil -- v1.5: set below (PC ability bar readiness)
local function labelReady(n, which)
	if pcSlotReady then local r = pcSlotReady(which == "Main" and n or n + 2) if r ~= nil then return r end end -- v1.5
	local b = partBtn(n)
	local l = b and b:FindFirstChild(which)
	if not (l and l:IsA("TextLabel")) then return true end
	return l.TextTransparency < 0.45
end
local function applyReady(char, plan)
	if script:GetAttribute("AimLockHUDReadyOnlyEnabled") == false then return end
	local ready = {}
	if plan.main and not mainReady(char) then plan.main = nil end
	if plan.main then table.insert(ready, "main") end
	for n = 1, 4 do
		if plan.slots[n] then
			local ok = n <= 2 and labelReady(n, "Main") or (n > 2 and labelReady(n - 2, "Pull"))
			if not ok then plan.slots[n] = nil else table.insert(ready, n <= 2 and tostring(n) or ("p" .. (n - 2))) end
		end
	end
	plan.max = plan.main or 0
	for n = 1, 4 do if plan.slots[n] and plan.slots[n] > plan.max then plan.max = plan.slots[n] end end
	local s = table.concat(ready, ",")
	if script:GetAttribute("AimLockHUDReady") ~= s then script:SetAttribute("AimLockHUDReady", s) end
end
-- v1.5 (MDA-622; Kepu 2026-12-09 19:07 "Do it for pc too"; "A" on mockup docs/mockups/aim_lock_pc_v0.1 "A · Parts and
--   ATTACK"): while script attribute AimLockHUDPcRingsEnabled ~= false (default true, read per tick) and the PC ability bar is
--   up (PlayerGui.AbilityBar enabled with its "Bar", character AbilityBarState == "on"; AbilityBar draws on non-touch only):
--   * slot tiles Bar.Slot_1..Slot_4 (keys R / C / T / V): a red ring (a Frame "AimLockRing_<tile>" laid over the tile inside
--     Bar, UICorner 0.22, red UIStroke 4, ZIndex tile + 1) while that slot's part reaches the target (1.3 reach plan);
--   * the main attack tile (Raptor "Pounce", Dilo "DiloAttack", Troodon "TrooAttack"): the same ring while the main attack
--     reaches the target (the phone's ATTACK glow; same mainOk);
--   * ready (the 1.4 rule on PC; MechaButtons draws no buttons on PC, so 1.4 counted every PC part ready): a slot part counts
--     only while its tile state (character AbilityBar_Slot_<n>) is "ready"; the main attack keeps 1.4's mainReady.
--   No bar (touch, bar off, SKILLS screen open) = 1.4 exactly. false = 1.4 exactly. Diagnostic: script AimLockHUDPcRings
--   ("ATTACK,R,T" style list of ringed tiles).
if script:GetAttribute("AimLockHUDPcRingsEnabled") == nil then script:SetAttribute("AimLockHUDPcRingsEnabled", true) end
script:SetAttribute("AimLockHUDVersion", "1.5")
local PC_KEYS = {"R", "C", "T", "V"} -- AbilityBar SLOT_KEYS (slot n)
local MAIN_TILE = {Raptor = "Pounce", Dilo = "DiloAttack", Troodon = "TrooAttack"} -- AbilityBar SPECIES_MOVES tile ids
local function pcBar(char)
	if script:GetAttribute("AimLockHUDPcRingsEnabled") == false or not char then return nil end
	if char:GetAttribute("AbilityBarState") ~= "on" then return nil end
	local g = player.PlayerGui:FindFirstChild("AbilityBar")
	if not (g and g:IsA("ScreenGui") and g.Enabled) then return nil end
	return g:FindFirstChild("Bar")
end
pcSlotReady = function(slot)
	local char = player.Character
	if not pcBar(char) then return nil end
	return char:GetAttribute("AbilityBar_Slot_" .. slot) == "ready"
end
local pcRings = {} -- [tile name] = the ring Frame
local function setPcRing(bar, name, on)
	local t = bar and bar:FindFirstChild(name)
	local r = pcRings[name]
	if on and t and t:IsA("GuiObject") and t.Visible then
		if not (r and r.Parent == bar) then
			if r then r:Destroy() end
			r = Instance.new("Frame")
			r.Name = "AimLockRing_" .. name
			r.BackgroundTransparency = 1
			r.Active = false
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0.22, 0)
			c.Parent = r
			local st = Instance.new("UIStroke")
			st.Color = RED
			st.Thickness = 4
			st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			st.Parent = r
			r.Parent = bar
			pcRings[name] = r
		end
		r.AnchorPoint, r.Position, r.Size, r.ZIndex = t.AnchorPoint, t.Position, t.Size, t.ZIndex + 1
		r.Visible = true
		return true
	elseif r then
		r.Visible = false
	end
	return false
end
local function clearPcRings()
	for _, r in pairs(pcRings) do r.Visible = false end
	if script:GetAttribute("AimLockHUDPcRings") ~= "" then script:SetAttribute("AimLockHUDPcRings", "") end
end
local function paintPc(char, plan, d, mainOk)
	local bar = pcBar(char)
	if not bar then clearPcRings() return end
	local lit = {}
	local mt = MAIN_TILE[char:GetAttribute("Species")]
	if mt and mainOf(char) and setPcRing(bar, mt, mainOk) then table.insert(lit, "ATTACK") end
	for n = 1, 4 do
		if setPcRing(bar, "Slot_" .. n, plan.slots[n] ~= nil and d <= plan.slots[n]) then table.insert(lit, PC_KEYS[n]) end
	end
	local s = table.concat(lit, ",")
	if script:GetAttribute("AimLockHUDPcRings") ~= s then script:SetAttribute("AimLockHUDPcRings", s) end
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
		clearRings() -- v1.3
		clearPcRings() -- v1.5
		setState("off")
		return
	end
	local target = AL.pick(enemies(char), root.Position, root.CFrame.LookVector)
	local own = ownReach(char) -- v1.2: the main attack's own range (Troodon / Dilo)
	if own then target = AL.pick(enemies(char), root.Position, root.CFrame.LookVector, nil, own) end
	local mainOk = true -- v1.3: the main attack reaches the target (always true in 1.2)
	local plan = ringsOn() and reachPlan(char) or nil -- v1.3
	if plan then applyReady(char, plan) end -- v1.4: only moves ready to fire
	if plan then
		script:SetAttribute("AimLockHUDMaxReach", math.floor(plan.max * 10 + 0.5) / 10)
		target = plan.max > 0 and AL.pick(enemies(char), root.Position, root.CFrame.LookVector, nil, plan.max) or nil
		local tr0 = target and AL.rootOf(target)
		local d = tr0 and Vector3.new(tr0.Position.X - root.Position.X, 0, tr0.Position.Z - root.Position.Z).Magnitude or math.huge
		mainOk = plan.main ~= nil and d <= plan.main
		local lit = {}
		for n = 1, 2 do
			local tapHit = plan.slots[n] ~= nil and d <= plan.slots[n]
			local pullHit = plan.slots[n + 2] ~= nil and d <= plan.slots[n + 2]
			setPull(setRing(n, tapHit), pullHit)
			if tapHit then table.insert(lit, tostring(n)) end
			if pullHit then table.insert(lit, "p" .. n) end
		end
		local s = table.concat(lit, ",")
		if script:GetAttribute("AimLockHUDRings") ~= s then script:SetAttribute("AimLockHUDRings", s) end
		paintPc(char, plan, d, mainOk) -- v1.5
	else
		clearRings()
		clearPcRings() -- v1.5
	end
	local tr = target and AL.rootOf(target)
	if tr then
		local phone = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
		local px = phone and 50 or 58
		if mark.Size.X.Offset ~= px then mark.Size = UDim2.fromOffset(px, px) end
		lockRoot = tr
		targetRef.Value = mainOk and target or nil -- v1.1; v1.3: only when the main attack reaches it
		glow(char, mainOk) -- v1.3: (1.2: true)
		setState("lock", target.Name)
	else
		lockRoot = nil
		targetRef.Value = nil -- v1.1
		glow(char, false)
		setState("none")
	end
end)
script:SetAttribute("AimLockHUDVersion", "1.6") -- v1.6 Micro Missiles lock (see the v1.6 note)
