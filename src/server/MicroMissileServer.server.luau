-- MicroMissileServer v1.0 (Mecha Dino Arena) — the Raptor's Micro Missiles (mecha part mmissile): the volley, the homing
-- missiles, the hits. Raptor Kit v1.0 pass 3; Kepu 2026-12-04 "I want C" -> mockup docs/mockups/raptor_micro_missiles_v0.3
-- ("This looks great": 4 homing missiles, 6 damage each, 80 studs, 14 s recharge) -> 19:11 "Okay let's build these".
-- Built on the HerreraMissileServer 1.2 pattern (rules, targets, damage, pre-match lock).
-- Remote ReplicatedStorage.DinoMicroMissileRequest(stamp) (MechaButtons 1.x timed-part press). Checks, first failing wins:
--   "badArg" (stamp not a number), "dead", "disabled" (MicroEnabled ~= true, SkillEffects 1.65), "menu" (player InMenu),
--   "stunned" (StunnedUntil > now), "latched" (PounceLatched), "pinned" (PinHeld), "dazed" (DazedUntil > now), "firing" (a
--   volley still leaving the pod), "cooldown" (now < MicroReadyAt), "ok".
-- ok: MicroReadyAt = now + MicroCooldown (14), MicroVolleyCount + 1, MicroTarget (the locked target's name, "" = none), then
--   MicroStartedAt = now (last; RaptorKitV2FX opens the pod, CloakServer 1.10 ends your cloak).
-- Volley: after MicroOpenDelay (0.25) s, MicroCount (4) missiles leave one by one every MicroStagger (0.12) s from the pod's tube
--   mouths (Mecha_MicroMissiles.KitV2_missiles.Pod_TubeHole0..3; without the pod, a point above the left shoulder).
-- Target: the nearest target dino (players + bots in DinoIsland.Bots; squad + mode rules = no teammates, as HerreraMissileServer)
--   whose root is within MicroRange (80) studs of the shooter's root and within MicroCone (70) degrees of its flat facing; none in
--   the cone -> the nearest within range; none at all -> the missiles fly ahead and burst at the end of their range.
-- Missile: an anchored, non-colliding Model "MicroMissile" in Workspace.MicroMissileFX (attribute MicroOwner), moved here every
--   Heartbeat: starts along the pod's facing tilted up MicroLaunchPitch (35) degrees and spread a little, speed MicroSpeed0 (45) ->
--   MicroSpeed1 (95) studs/s over 0.6 s, turning toward the target's root at MicroTurn (7) rad/s (full homing after 0.15 s).
--   It ends when it comes within MicroHitRadius (2.5) studs of any target dino's hitboxes (that dino takes MicroDamage (6): energy
--   shield = 0, the roar debuff / daze / Stun Breaker taken multipliers and armor as every part hit, KilledWith "micromissile"),
--   when it hits the world (raycast, players / bots / tall grass / FX folders ignored), or after MicroMaxFlight (2.4) s / flying
--   MicroRange + 20 studs. Each end leaves a Part "MicroBoom" in Workspace.MicroMissileFX for 1 s (attributes MicroOwner,
--   MicroHit = target name or "", MicroDamage = damage dealt) that RaptorKitV2FX draws (explosion, debris, the damage number).
-- Shooter stamps: MicroHits (count, this volley), MicroLastHitAt. Players only (no bot entrance). The volley stops if the shooter
--   dies or leaves.
-- Switch: script attribute MicroMissileServerEnabled (default true, read per request). Numbers: script attributes MicroOpenDelay,
--   MicroStagger, MicroCone, MicroLaunchPitch, MicroSpeed0, MicroSpeed1, MicroTurn, MicroHitRadius, MicroMaxFlight (the part's
--   count / damage / range / cooldown come from the character). Diagnostics: script MicroMissileServerVersion, MicroVolleys,
--   MicroFired, MicroHitsTotal, MicroDamageTotal; character MicroServerResult / MicroServerResultAt.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")

local VERSION = "1.0"
script:SetAttribute("MicroMissileServerVersion", VERSION)
local CFG = {MicroMissileServerEnabled = true, MicroOpenDelay = 0.25, MicroStagger = 0.12, MicroCone = 70, MicroLaunchPitch = 35,
	MicroSpeed0 = 45, MicroSpeed1 = 95, MicroTurn = 7, MicroHitRadius = 2.5, MicroMaxFlight = 2.4}
for k, v in pairs(CFG) do
	if script:GetAttribute(k) == nil then script:SetAttribute(k, v) end
end
for _, k in ipairs({"MicroVolleys", "MicroFired", "MicroHitsTotal", "MicroDamageTotal"}) do script:SetAttribute(k, 0) end
local function cfg(k) return tonumber(script:GetAttribute(k)) or CFG[k] end
local function now() return workspace:GetServerTimeNow() end
local function count(k, n) script:SetAttribute(k, (script:GetAttribute(k) or 0) + (n or 1)) end
local function num(m, k, d) return tonumber(m:GetAttribute(k)) or d end
local function rootOf(m) return m:FindFirstChild("HumanoidRootPart") end
local function flat(v) return Vector3.new(v.X, 0, v.Z) end

local fx = workspace:FindFirstChild("MicroMissileFX")
if not fx then
	fx = Instance.new("Folder")
	fx.Name = "MicroMissileFX"
	fx.Parent = workspace
end

-- rules (HerreraMissileServer 1.2's: mode + squad) -----------------------------------------------------------------------------
local ModeRules = require(ServerStorage:WaitForChild("DinoArcade"):WaitForChild("ModeRules"))
local MODE = ModeRules.currentMode()
local squadMod
local function squadmate(a, b)
	if not squadMod then
		local m = ServerStorage:FindFirstChild("DinoArcade") and ServerStorage.DinoArcade:FindFirstChild("SquadRules")
		if not m then return false end
		local ok, mod = pcall(require, m)
		if not ok then return false end
		squadMod = mod
	end
	return squadMod.sameChar(a, b)
end
-- MicroMissileServer v1.1 (Troodon Parts Rework v1.0 Task 3, MDA-655; Kepu 2026-12-11 15:33 "nobody able to hit it"): a target whose
--   TrooRiftHiddenUntil (server time, TrooMovesServer 1.17: a troodon placing a Portal Rift, anyone travelling one) is ahead is
--   skipped. Switch: script attribute MicroMissileRiftHiddenEnabled (default true, read per check; false = the previous version).
if script:GetAttribute("MicroMissileRiftHiddenEnabled") == nil then script:SetAttribute("MicroMissileRiftHiddenEnabled", true) end
local function riftHidden(m)
	return script:GetAttribute("MicroMissileRiftHiddenEnabled") ~= false and typeof(m) == "Instance"
		and (tonumber(m:GetAttribute("TrooRiftHiddenUntil")) or 0) > workspace:GetServerTimeNow()
end
local function mayAffect(source, target)
	if riftHidden(target) then return false end -- v1.1
	if squadmate(source, target) then return false end
	local tpl = Players:GetPlayerFromCharacter(target)
	local spl = Players:GetPlayerFromCharacter(source)
	local inMenu = tpl ~= nil and tpl:GetAttribute("InMenu") == true
	return ModeRules.canAffect(spl ~= nil, tpl ~= nil, inMenu, MODE)
end
local function isTarget(m, self)
	if not (m:IsA("Model") and m ~= self and m:IsDescendantOf(workspace)) then return false end
	if not m:FindFirstChild("Hitboxes") or m:GetAttribute("Bitable") ~= true then return false end
	if m:GetAttribute("Species") == nil and m:GetAttribute("IsBot") ~= true then return false end
	if m:GetAttribute("DummyState") == "ko" then return false end
	local hum = m:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health <= 0 then return false end
	return rootOf(m) ~= nil
end
local function bots()
	local isl = workspace:FindFirstChild("DinoIsland")
	local f = isl and isl:FindFirstChild("Bots")
	return f and f:GetChildren() or {}
end
local function candidates(self)
	local list = {}
	for _, pl in ipairs(Players:GetPlayers()) do
		local c = pl.Character
		if c and isTarget(c, self) and mayAffect(self, c) then table.insert(list, c) end
	end
	for _, b in ipairs(bots()) do
		if isTarget(b, self) and mayAffect(self, b) then table.insert(list, b) end
	end
	return list
end
local function gap(m, pos) -- nearest distance from a point to the target's hitboxes
	local best = math.huge
	local hb = m:FindFirstChild("Hitboxes")
	for _, p in ipairs(hb and hb:GetChildren() or {}) do
		if p:IsA("BasePart") then
			local lp = p.CFrame:PointToObjectSpace(pos)
			local h = p.Size / 2
			local c = Vector3.new(math.clamp(lp.X, -h.X, h.X), math.clamp(lp.Y, -h.Y, h.Y), math.clamp(lp.Z, -h.Z, h.Z))
			best = math.min(best, (lp - c).Magnitude)
		end
	end
	if best == math.huge then
		local r = rootOf(m)
		best = r and (r.Position - pos).Magnitude or math.huge
	end
	return best
end
local function takenMul(m, t)
	local mul = 1
	local u, dm = m:GetAttribute("DebuffUntil"), m:GetAttribute("DebuffDamageTakenMul")
	if typeof(u) == "number" and typeof(dm) == "number" and t < u then mul = dm end
	if num(m, "DazedUntil", 0) > t then mul *= math.max(1, num(m, "DazedDamageMul", 1)) end
	if num(m, "StunBreakImmuneUntil", 0) > t then mul = 0 end
	return mul
end
local armorMod
local function armorMul(victim)
	if armorMod == nil then armorMod = false; pcall(function() armorMod = require(ServerStorage:WaitForChild("DinoArcade", 5):WaitForChild("BoneCrest", 5)) end) end
	return armorMod and armorMod.armor and armorMod.armor(victim) or 1
end
local function damage(char, player, m, base, t)
	if num(m, "EnergyShieldUntil", 0) > t then return 0 end
	local d = math.max(0, base) * takenMul(m, t) * armorMul(m)
	local hp = m:GetAttribute("DummyHealth")
	if typeof(hp) ~= "number" or d <= 0 then return 0 end
	local after = math.max(0, hp - d)
	m:SetAttribute("DummyHealth", after)
	if hp > 0 and after <= 0 then
		m:SetAttribute("KilledBy", char.Name)
		m:SetAttribute("KilledByUserId", player.UserId)
		m:SetAttribute("KilledWith", "micromissile")
		m:SetAttribute("KilledAt", t) -- last
	end
	return d
end
local worldParams = RaycastParams.new()
worldParams.FilterType = Enum.RaycastFilterType.Exclude
local function worldOnly()
	local ex = {fx}
	for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ex, pl.Character) end end
	for _, b in ipairs(bots()) do table.insert(ex, b) end
	local isl = workspace:FindFirstChild("DinoIsland")
	local tg = isl and isl:FindFirstChild("TallGrass")
	if tg then table.insert(ex, tg) end
	for _, n in ipairs({"DinoFX_Local", "DinoFX", "HerreraPartsFX", "HerreraMovesFX", "HerreraMissileFX"}) do
		local f = workspace:FindFirstChild(n)
		if f then table.insert(ex, f) end
	end
	for _, f in ipairs(workspace:GetChildren()) do
		if f:IsA("Folder") and f.Name:sub(1, 13) == "RaptorKitFX_" then table.insert(ex, f) end
	end
	worldParams.FilterDescendantsInstances = ex
	return worldParams
end

-- the look of a flying missile (server parts, replicated) --------------------------------------------------------------------
local BODY = Color3.fromRGB(201, 210, 220)
local NOSE = Color3.fromRGB(240, 70, 60)
local BAND = Color3.fromRGB(127, 233, 255)
local function part(name, size, color, mat, parent, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = mat
	p.Shape = shape or Enum.PartType.Block
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.CastShadow = false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
local function missileModel(ownerName, cf)
	local m = Instance.new("Model")
	m.Name = "MicroMissile"
	m:SetAttribute("MicroOwner", ownerName)
	-- body along -Z (the way it flies): cylinders lie on X, so each is turned 90 degrees about Y
	local body = part("Body", Vector3.new(1.3, 0.42, 0.42), BODY, Enum.Material.Metal, m, Enum.PartType.Cylinder)
	local nose = part("Nose", Vector3.new(0.4, 0.36, 0.36), NOSE, Enum.Material.Neon, m, Enum.PartType.Ball)
	local band = part("Band", Vector3.new(0.12, 0.46, 0.46), BAND, Enum.Material.Neon, m, Enum.PartType.Cylinder)
	local a0 = Instance.new("Attachment")
	a0.Name = "TrailA"
	a0.Position = Vector3.new(0.65, 0.12, 0)
	a0.Parent = body
	local a1 = Instance.new("Attachment")
	a1.Name = "TrailB"
	a1.Position = Vector3.new(0.65, -0.12, 0)
	a1.Parent = body
	local tr = Instance.new("Trail")
	tr.Attachment0, tr.Attachment1 = a0, a1
	tr.Lifetime = 0.45
	tr.WidthScale = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 4)})
	tr.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 200, 120)), ColorSequenceKeypoint.new(0.15, Color3.fromRGB(235, 235, 240)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(180, 182, 190))})
	tr.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1)})
	tr.LightEmission = 0.3
	tr.FaceCamera = true
	tr.Parent = body
	local fl = Instance.new("PointLight")
	fl.Color, fl.Range, fl.Brightness = Color3.fromRGB(255, 160, 80), 6, 1.5
	fl.Parent = body
	local st = {model = m, body = body, nose = nose, band = band}
	m.Parent = fx
	return st
end
local function placeMissile(st, cf)
	local turn = CFrame.Angles(0, math.rad(90), 0)
	st.body.CFrame = cf * turn
	st.nose.CFrame = cf * CFrame.new(0, 0, -0.7)
	st.band.CFrame = cf * CFrame.new(0, 0, -0.35) * turn
end
local function boom(ownerName, pos, hitName, dealt)
	local p = part("MicroBoom", Vector3.one * 0.4, NOSE, Enum.Material.Neon, nil, Enum.PartType.Ball)
	p.Transparency = 1
	p.CFrame = CFrame.new(pos)
	p:SetAttribute("MicroOwner", ownerName)
	p:SetAttribute("MicroHit", hitName or "")
	p:SetAttribute("MicroDamage", math.floor((dealt or 0) * 10 + 0.5) / 10)
	p.Parent = fx
	Debris:AddItem(p, 1)
end

-- the remote + state ---------------------------------------------------------------------------------------------------------
local remote = ReplicatedStorage:FindFirstChild("DinoMicroMissileRequest")
if not remote then
	remote = Instance.new("RemoteEvent")
	remote.Name = "DinoMicroMissileRequest"
	remote.Parent = ReplicatedStorage
end
local firing = {} -- [char] = true while a volley is leaving
local missiles = {} -- list of flying missiles
local function result(char, r) char:SetAttribute("MicroServerResult", r) char:SetAttribute("MicroServerResultAt", now()) end

local function pickTarget(char, root)
	local range = math.max(0, num(char, "MicroRange", 80))
	local fwd = flat(root.CFrame.LookVector)
	fwd = fwd.Magnitude > 1e-3 and fwd.Unit or -Vector3.zAxis
	local cone = math.cos(math.rad(cfg("MicroCone")))
	local bestIn, dIn, bestAny, dAny = nil, math.huge, nil, math.huge
	for _, m in ipairs(candidates(char)) do
		local r = rootOf(m)
		local d = r and (r.Position - root.Position).Magnitude or math.huge
		if d <= range then
			local dir = flat(r.Position - root.Position)
			local inCone = dir.Magnitude < 1e-3 or dir.Unit:Dot(fwd) >= cone
			if inCone and d < dIn then bestIn, dIn = m, d end
			if d < dAny then bestAny, dAny = m, d end
		end
	end
	return bestIn or bestAny, fwd
end
-- v1.2 (Kepu 2026-12-15 14:46 "have the micro missiles aim better cause right now they shoot randomly"; 15:01 "A" on mockup
--   docs/mockups/micro_missiles_aim_v0.1 "A · Follow the lock"): while ReplicatedStorage.AimLockShared AimLockEnabled ~= false
--   (AimLockShare) and script attribute MicroAimLockEnabled ~= false (default true, read per volley), the volley's target is the
--   AimLock pick (ServerStorage.DinoArcade.AimLock 1.2 pick(), the rule the red bracket uses): the nearest allowed dino (squad +
--   mode rules, alive, not cloaked / Hidden / rift-hidden) within AimLockCone (30) degrees of the dino's flat facing, with a clear
--   line, out to MicroRange (80; AimLock.ownRange() on, else min(AimLockReach 40, MicroRange)). No dino in that cone = no target:
--   the missiles fly straight ahead (no more "nearest anywhere", so never behind you). AimLockHUD 1.6 shows the same lock on the
--   Micro Missiles button. false = 1.1 exactly (70 degree cone, else the nearest within range). Character diagnostic: MicroAimLock
--   (the locked name, "" = none; written before MicroTarget).
if script:GetAttribute("MicroAimLockEnabled") == nil then script:SetAttribute("MicroAimLockEnabled", true) end
local aimLockMod
local function aimLock()
	if script:GetAttribute("MicroAimLockEnabled") == false then return nil end
	if aimLockMod == nil then
		aimLockMod = false
		pcall(function() aimLockMod = require(ServerStorage:WaitForChild("DinoArcade"):WaitForChild("AimLock", 5)) end)
	end
	if aimLockMod and aimLockMod.on() then return aimLockMod end
	return nil
end
local pickTarget11 = pickTarget
pickTarget = function(char, root)
	local al = aimLock()
	if not al then return pickTarget11(char, root) end
	local fwd = flat(root.CFrame.LookVector)
	fwd = fwd.Magnitude > 1e-3 and fwd.Unit or -Vector3.zAxis
	local snap = al.pick(candidates(char), root.Position, fwd, nil, math.max(0, num(char, "MicroRange", 80)))
	char:SetAttribute("MicroAimLock", snap and snap.Name or "")
	return snap, fwd
end
local function tubeMouth(char, i, root)
	local pod = char:FindFirstChild("Mecha_MicroMissiles")
	local box = pod and pod:FindFirstChild("KitV2_missiles")
	local hole = box and box:FindFirstChild("Pod_TubeHole" .. ((i - 1) % 4))
	if hole and hole:IsA("BasePart") then
		local tube = box:FindFirstChild("Pod_Shell")
		local look = tube and tube.CFrame.LookVector or root.CFrame.LookVector -- the pod is built facing the model's -Z = its LookVector
		return hole.Position, look
	end
	-- no pod: above the left shoulder (the root's -X side is the raptor's left)
	return root.CFrame * Vector3.new(-1.6, 2.2, -0.8), root.CFrame.LookVector
end
local function launchOne(char, player, i, target, fwd)
	local root = rootOf(char)
	if not root then return end
	local pos, look = tubeMouth(char, i, root)
	local pitch = math.rad(cfg("MicroLaunchPitch"))
	local f = flat(look)
	f = f.Magnitude > 1e-3 and f.Unit or fwd
	local side = Vector3.yAxis:Cross(f)
	local spread = ((i - 1) % 4 - 1.5) * 0.12
	local dir = (f * math.cos(pitch) + Vector3.yAxis * math.sin(pitch) + side * spread).Unit
	local st = missileModel(char.Name, CFrame.lookAt(pos, pos + dir))
	st.char, st.player, st.target, st.pos, st.dir, st.t0, st.dist = char, player, target, pos, dir, os.clock(), 0
	placeMissile(st, CFrame.lookAt(pos, pos + dir))
	table.insert(missiles, st)
	count("MicroFired")
end
local function endMissile(st, idx, hitName, dealt)
	boom(st.char and st.char.Name or "", st.pos, hitName, dealt)
	if st.model then st.model:Destroy() end
	table.remove(missiles, idx)
end

local function request(player, stamp)
	if script:GetAttribute("MicroMissileServerEnabled") == false then return end
	local char = player.Character
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = rootOf(char)
	local t = now()
	local r
	if typeof(stamp) ~= "number" or stamp ~= stamp then r = "badArg"
	elseif not hum or hum.Health <= 0 or not root then r = "dead"
	elseif char:GetAttribute("MicroEnabled") ~= true then r = "disabled"
	elseif player:GetAttribute("InMenu") == true then r = "menu"
	elseif num(char, "StunnedUntil", 0) > t then r = "stunned"
	elseif char:GetAttribute("PounceLatched") == true then r = "latched"
	elseif char:GetAttribute("PinHeld") == true then r = "pinned"
	elseif num(char, "DazedUntil", 0) > t then r = "dazed"
	elseif firing[char] then r = "firing"
	elseif t < num(char, "MicroReadyAt", 0) then r = "cooldown" end
	if r then result(char, r) return end
	char:SetAttribute("MicroReadyAt", t + math.max(0.5, num(char, "MicroCooldown", 14)))
	local target, fwd = pickTarget(char, root)
	firing[char] = true
	count("MicroVolleys")
	result(char, "ok")
	char:SetAttribute("MicroVolleyCount", (char:GetAttribute("MicroVolleyCount") or 0) + 1)
	char:SetAttribute("MicroTarget", target and target.Name or "")
	char:SetAttribute("MicroHits", 0)
	char:SetAttribute("MicroStartedAt", t) -- last
	local n = math.clamp(math.floor(num(char, "MicroCount", 4)), 1, 12)
	task.spawn(function()
		task.wait(cfg("MicroOpenDelay"))
		for i = 1, n do
			local h = char:FindFirstChildOfClass("Humanoid")
			if not char.Parent or not h or h.Health <= 0 or not player.Parent then break end
			if target and not isTarget(target, char) then target = nil end
			launchOne(char, player, i, target, fwd)
			if i < n then task.wait(cfg("MicroStagger")) end
		end
		firing[char] = nil
	end)
end

local function __prematchLocked(player) -- PracticeServer 1.12 pre-match lock (as HerreraMissileServer 1.2)
	local c = player and player.Character
	return c ~= nil and (tonumber(c:GetAttribute("PrematchLockUntil")) or 0) > workspace:GetServerTimeNow()
end
remote.OnServerEvent:Connect(function(player, stamp)
	if __prematchLocked(player) then return end
	local ok, err = pcall(request, player, stamp)
	if not ok then warn("MicroMissileServer: " .. tostring(err)) end
end)

-- flight ---------------------------------------------------------------------------------------------------------------------
RunService.Heartbeat:Connect(function(dt)
	if #missiles == 0 then return end
	local t = now()
	local params = worldOnly()
	local hitR = cfg("MicroHitRadius")
	local s0, s1, turn, maxT = cfg("MicroSpeed0"), cfg("MicroSpeed1"), cfg("MicroTurn"), cfg("MicroMaxFlight")
	for i = #missiles, 1, -1 do
		local st = missiles[i]
		local age = os.clock() - st.t0
		local char = st.char
		local range = (char and num(char, "MicroRange", 80) or 80) + 20
		-- steer
		local tgt = st.target
		if tgt and not (tgt.Parent and isTarget(tgt, char)) then tgt = nil st.target = nil end
		if tgt and age > 0.15 then
			local tr = rootOf(tgt)
			if tr then
				local want = (tr.Position - st.pos)
				if want.Magnitude > 1e-3 then
					local k = math.clamp(turn * dt * math.min(1, (age - 0.15) / 0.2 + 0.3), 0, 1)
					st.dir = (st.dir + (want.Unit - st.dir) * k).Unit
				end
			end
		elseif not tgt and age > 0.3 then
			-- no target: level out and fly on
			local lv = flat(st.dir)
			if lv.Magnitude > 1e-3 then st.dir = (st.dir + (lv.Unit - st.dir) * math.clamp(3 * dt, 0, 1)).Unit end
		end
		local speed = s0 + (s1 - s0) * math.clamp(age / 0.6, 0, 1)
		local step = st.dir * speed * dt
		local from = st.pos
		local done, hitName, dealt = false, nil, 0
		-- world
		local w = workspace:Raycast(from, step, params)
		local to = w and w.Position or (from + step)
		st.pos = to
		st.dist += (to - from).Magnitude
		-- dinos (the end of the step and its middle)
		if char then
			for _, m in ipairs(candidates(char)) do
				if gap(m, to) <= hitR or gap(m, (from + to) / 2) <= hitR then
					local d = damage(char, st.player, m, num(char, "MicroDamage", 6), t)
					hitName, dealt, done = m.Name, d, true
					count("MicroHitsTotal")
					count("MicroDamageTotal", d)
					if char.Parent then
						char:SetAttribute("MicroHits", (char:GetAttribute("MicroHits") or 0) + 1)
						char:SetAttribute("MicroLastHitAt", t)
					end
					break
				end
			end
		end
		if not done and (w or age > maxT or st.dist > range or not (char and char.Parent)) then done = true end
		if done then
			endMissile(st, i, hitName, dealt)
		else
			placeMissile(st, CFrame.lookAt(st.pos, st.pos + st.dir))
		end
	end
end)
script:SetAttribute("MicroMissileServerVersion", "1.1") -- v1.1 rift-hidden targets skipped (MDA-655)
script:SetAttribute("MicroMissileServerVersion", "1.2") -- v1.2 the volley follows the AimLock (30 degrees, MicroRange)
