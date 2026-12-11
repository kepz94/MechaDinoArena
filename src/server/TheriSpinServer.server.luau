-- TheriSpinServer v1.4 (Mecha Dino Arena) — the Therizinosaurus' Spin Dive (Corkscrew): its JUMP leap cuts every dino it
-- passes. MDA-208, plan docs/plans/THERIZINO_SPIN_STATS_v1.0.md Task 2, mockup docs/mockups/therizino_spin_dive_v0.1.html
-- (Kepu 2026-11-02 "show more slicing ... a different jump" -> "Spin Dive"; 2026-11-03 "Corkscrew", damage "Yes, tune it in
-- Studio").
-- Who: player characters with Species "Therizino" and the model attribute TheriSpinEnabled == true (TherizinoModelData 1.5,
--   which also turns the teno landing slam off: TenoLeapEnabled / TenoLeapOnJump false). The leap itself (charges, launch)
--   stays JumpServer 1.3 / JumpTest's.
-- When: each new JumpStartedAt (JumpServer 1.3 sets it on an accepted leap). The dive is live from JumpStartedAt +
--   JumpWindup (the lift-off) until the landing or LIVE_MAX s after the take-off point (whichever is first). Landing = the root's
--   height above the ground under it was at least LEFT_UP studs above its height at the start, and is back within LAND_UP
--   (the teno's jumpSlam pattern, with lower thresholds: the therizino's leap is only ~2.6 studs high); a leap that never
--   leaves the ground ends at LIVE_MAX.
-- Cuts: every Heartbeat while live, each allowed target (TheriAttackServer 1.0's rules: players / Workspace.DinoIsland.Bots
--   with Hitboxes + Bitable + Species or IsBot, not self / KO / dead, ModeRules.canAffect, never a squadmate) whose nearest
--   hitbox is within TheriSpinRadius x the character's scale of the root (at this frame's position or halfway back to the last
--   one) takes TheriSpinDamage x takenMul (nothing while EnergyShieldUntil > now), at most TheriSpinMaxCuts times per dive and
--   at least TheriSpinCutGap s apart. Damage only (no shove, no stun).
-- Stamps (character): TheriSpinStartedAt (the dive's JumpStartedAt), per cut TheriSpinCuts (cuts this dive), TheriSpinCutTarget,
--   TheriSpinCutPoint (the target's nearest hitbox point), TheriSpinCutAt (last: TheriFX / poses react to it); at the end
--   TheriSpinLandedAt (0 when it timed out without landing). Kills: KilledWith "therispin".
-- Switches (script attributes): TheriSpinServerEnabled (default true, read at start), TheriSpinModeRulesEnabled (default true),
--   TheriSpinSquadEnabled (default true).
-- Diagnostics (script): TheriSpinServerVersion, TheriSpinDives, TheriSpinCutsTotal, TheriSpinTimeouts, TheriSpinSquadSkips,
--   TheriSpinMode.
-- v1.1 (MDA-208 acceptance 3 "No cuts before lift-off", found in the MDA-212 Studio check: with the root held on the ground a
--   JUMP still cut a bot 3 times, because 1.0 went live on the clock, JumpStartedAt + JumpWindup): cuts count only once the
--   root is airborne (its height above the ground is more than LEFT_UP above the start height). A leap that never leaves
--   the ground cuts nothing. Switch: script attribute TheriSpinNeedAirEnabled (default true, read each frame; false = 1.0).
--   Diagnostic: script TheriSpinGroundSkips (frames skipped before lift-off while live).
-- v1.2 (MDA-153, Kepu 2026-11-03 "Yes respect back plates"): a Spin Dive cut on a Herrera with Back Plating slotted, from behind
--   (the attacker's root in the target's back half-space) is x the target's PlatingRearMul (0.9 / 0.85 / 0.78 / 0.7) through
--   BoneCrest 1.5 plating() (stamps PlatingHits / PlatingLastMul / PlatingHitAt for HerreraPartsFX). Front hits unchanged.
--   Switch: script attribute TheriSpinPlatingEnabled (default true, read at each hit; false = 1.1).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local VERSION = "1.0"
VERSION = "1.1" -- v1.1 cuts need the root airborne
VERSION = "1.2" -- v1.2 Back Plating
VERSION = "1.3" -- v1.3 Sap Wall stops spin cuts through it
-- v1.3 (MDA-353) Sap Wall: a live Sap Wall on the attacker (or splash centre) -> target line stops the hit (ServerStorage.DinoArcade
--   SapWallBlock.between). Switch: script attribute TheriSpinServerSapWallEnabled (default true, read at each hit). Diagnostics: script
--   TheriSpinServerSapWallBlocks (count), TheriSpinServerSapWallBlockedAt (server time).
VERSION = "1.4" -- v1.4 armor on every hit (MDA-366)
-- v1.4 (MDA-366, plan docs/plans/BALANCE_PASS_v1.0.md; Kepu 2026-11-09 "Every attack"): armor (Thick Hide / Armored Hide /
--   Wiry Frame = the victim's StatDamageTakenMul) now cuts Spin Dive cuts (takeHealth):
--   damage x BoneCrest.armor(victim) (ServerStorage.DinoArcade.BoneCrest 1.7, one shared call). Switch: script attribute
--   TheriSpinServerArmorAllEnabled (default true, read at each hit; false = 1.3). Diagnostic: script TheriSpinServerArmorCuts (count of hits cut).
local sapBlocked do
	local mod
	sapBlocked = function(from, to)
		if script:GetAttribute("TheriSpinServerSapWallEnabled") == false then return false end
		if mod == nil then mod = false; pcall(function() mod = require(game:GetService("ServerStorage").DinoArcade.SapWallBlock) end) end
		if not (mod and mod.between and mod.between(from, to)) then return false end
		script:SetAttribute("TheriSpinServerSapWallBlocks", (script:GetAttribute("TheriSpinServerSapWallBlocks") or 0) + 1)
		script:SetAttribute("TheriSpinServerSapWallBlockedAt", workspace:GetServerTimeNow())
		return true
	end
	if script:GetAttribute("TheriSpinServerSapWallEnabled") == nil then script:SetAttribute("TheriSpinServerSapWallEnabled", true) end
end
local DEFAULTS = {TheriSpinDamage = 7, TheriSpinMaxCuts = 3, TheriSpinCutGap = 0.16, TheriSpinRadius = 7, JumpWindup = 0.27}
local LIVE_MAX = 1.6   -- s after the take-off point the dive ends at the latest
local LEFT_UP = 0.8    -- studs above the start height that count as airborne
local LAND_UP = 0.4    -- studs above the start height that count as landed again

script:SetAttribute("TheriSpinServerVersion", VERSION)
for _, k in ipairs({"TheriSpinDives", "TheriSpinCutsTotal", "TheriSpinTimeouts", "TheriSpinSquadSkips"}) do script:SetAttribute(k, 0) end
if script:GetAttribute("TheriSpinNeedAirEnabled") == nil then script:SetAttribute("TheriSpinNeedAirEnabled", true) end -- v1.1
script:SetAttribute("TheriSpinGroundSkips", 0) -- v1.1
for _, k in ipairs({"TheriSpinServerEnabled", "TheriSpinModeRulesEnabled", "TheriSpinSquadEnabled"}) do
	if script:GetAttribute(k) == nil then script:SetAttribute(k, true) end
end
local enabled = script:GetAttribute("TheriSpinServerEnabled") ~= false

local function now() return workspace:GetServerTimeNow() end
local function count(k, n) script:SetAttribute(k, (script:GetAttribute(k) or 0) + (n or 1)) end
local function num(m, k, d) return tonumber(m:GetAttribute(k)) or d end
local function get(char, k) return num(char, k, DEFAULTS[k]) end
local function rootOf(m) return m:FindFirstChild("HumanoidRootPart") end

-- mode + squad rules (TheriAttackServer 1.0 / TenoAttackServer 1.4) ----------------------------------------------------------
local ModeRules = require(ServerStorage:WaitForChild("DinoArcade"):WaitForChild("ModeRules"))
local MODE = ModeRules.currentMode()
script:SetAttribute("TheriSpinMode", MODE)
local squadMod
local function squadmate(a, b)
	if script:GetAttribute("TheriSpinSquadEnabled") == false then return false end
	if not squadMod then
		local arc = ServerStorage:FindFirstChild("DinoArcade")
		local m = arc and arc:FindFirstChild("SquadRules")
		if not m then return false end
		local ok, mod = pcall(require, m)
		if not ok then return false end
		squadMod = mod
	end
	if squadMod.sameChar(a, b) then
		count("TheriSpinSquadSkips")
		return true
	end
	return false
end
-- TheriSpinServer v1.5 (Troodon Parts Rework v1.0 Task 3, MDA-655; Kepu 2026-12-11 15:33 "nobody able to hit it"): a target whose
--   TrooRiftHiddenUntil (server time, TrooMovesServer 1.17: a troodon placing a Portal Rift, anyone travelling one) is ahead is
--   skipped. Switch: script attribute TheriSpinRiftHiddenEnabled (default true, read per check; false = the previous version).
if script:GetAttribute("TheriSpinRiftHiddenEnabled") == nil then script:SetAttribute("TheriSpinRiftHiddenEnabled", true) end
local function riftHidden(m)
	return script:GetAttribute("TheriSpinRiftHiddenEnabled") ~= false and typeof(m) == "Instance"
		and (tonumber(m:GetAttribute("TrooRiftHiddenUntil")) or 0) > workspace:GetServerTimeNow()
end
local function mayAffect(source, target)
	if riftHidden(target) then return false end -- v1.5
	if squadmate(source, target) then return false end
	if script:GetAttribute("TheriSpinModeRulesEnabled") == false then return true end
	local tpl = Players:GetPlayerFromCharacter(target)
	local spl = Players:GetPlayerFromCharacter(source)
	local inMenu = tpl ~= nil and tpl:GetAttribute("InMenu") == true
	return ModeRules.canAffect(spl ~= nil, tpl ~= nil, inMenu, MODE)
end

-- targets (TheriAttackServer 1.0 rules) ------------------------------------------------------------------------------------------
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
local function nearest(m, pos) -- nearest distance from a point to the target's hitboxes, and that point
	local best, bestP = math.huge, nil
	local hb = m:FindFirstChild("Hitboxes")
	for _, p in ipairs(hb and hb:GetChildren() or {}) do
		if p:IsA("BasePart") then
			local lp = p.CFrame:PointToObjectSpace(pos)
			local h = p.Size / 2
			local c = Vector3.new(math.clamp(lp.X, -h.X, h.X), math.clamp(lp.Y, -h.Y, h.Y), math.clamp(lp.Z, -h.Z, h.Z))
			local d = (lp - c).Magnitude
			if d < best then best, bestP = d, p.CFrame * c end
		end
	end
	if best == math.huge then
		local r = rootOf(m)
		if r then best, bestP = (r.Position - pos).Magnitude, r.Position end
	end
	return best, bestP
end
local function shielded(m, t) return num(m, "EnergyShieldUntil", 0) > t end
local function takenMul(m, t)
	local mul = 1
	local u, dm = m:GetAttribute("DebuffUntil"), m:GetAttribute("DebuffDamageTakenMul")
	if typeof(u) == "number" and typeof(dm) == "number" and t < u then mul = dm end
	if num(m, "DazedUntil", 0) > t then mul *= math.max(1, num(m, "DazedDamageMul", 1)) end
	if num(m, "StunBreakImmuneUntil", 0) > t then mul = 0 end
	return mul
end
local armorMul do -- v1.4 (MDA-366): armor on every attack, ServerStorage.DinoArcade.BoneCrest 1.7 armor()
	local mod
	armorMul = function(victim)
		if script:GetAttribute("TheriSpinServerArmorAllEnabled") == false then return 1 end
		if mod == nil then mod = false; pcall(function() mod = require(game:GetService("ServerStorage"):WaitForChild("DinoArcade", 5):WaitForChild("BoneCrest", 5)) end) end
		local a = mod and mod.armor and mod.armor(victim) or 1
		if a ~= 1 then script:SetAttribute("TheriSpinServerArmorCuts", (script:GetAttribute("TheriSpinServerArmorCuts") or 0) + 1) end
		return a
	end
	if script:GetAttribute("TheriSpinServerArmorAllEnabled") == nil then script:SetAttribute("TheriSpinServerArmorAllEnabled", true) end
end
local function takeHealth(m, d, char, player, t)
	d *= armorMul(m) -- v1.4 (MDA-366): armor
	local hp = m:GetAttribute("DummyHealth")
	if typeof(hp) ~= "number" or d <= 0 then return end
	local after = math.max(0, hp - d)
	m:SetAttribute("DummyHealth", after)
	if hp > 0 and after <= 0 then
		m:SetAttribute("KilledBy", char.Name)
		m:SetAttribute("KilledByUserId", player.UserId)
		m:SetAttribute("KilledWith", "therispin")
		m:SetAttribute("KilledAt", t) -- last: KillRegenServer reacts to this one
	end
end
-- v1.2: Back Plating (MDA-153; see the header)
if script:GetAttribute("TheriSpinPlatingEnabled") == nil then script:SetAttribute("TheriSpinPlatingEnabled", true) end
do
	local crestCache
	local takeHealthV11 = takeHealth
	takeHealth = function(m, d, char, ...)
		if script:GetAttribute("TheriSpinPlatingEnabled") ~= false and typeof(d) == "number" and d > 0 and typeof(char) == "Instance" then
			if crestCache == nil then
				crestCache = false
				pcall(function() crestCache = require(ServerStorage:WaitForChild("DinoArcade", 5):WaitForChild("BoneCrest", 5)) end)
			end
			local root = char:FindFirstChild("HumanoidRootPart")
			if crestCache and crestCache.plating and root then d = d * crestCache.plating(m, root.Position) end
		end
		return takeHealthV11(m, d, char, ...)
	end
end

-- ground height under a point (ignores characters and bots)
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local function heightAbove(char, pos)
	local ex = {char}
	local isl = workspace:FindFirstChild("DinoIsland")
	local b = isl and isl:FindFirstChild("Bots")
	if b then table.insert(ex, b) end
	for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ex, pl.Character) end end
	rayParams.FilterDescendantsInstances = ex
	local hit = workspace:Raycast(pos, Vector3.new(0, -80, 0), rayParams)
	return hit and (pos.Y - hit.Position.Y) or nil
end

-- the dive ---------------------------------------------------------------------------------------------------------------------
local diving = setmetatable({}, {__mode = "k"}) -- char -> the JumpStartedAt of its live dive
local function dive(player, char, t0)
	diving[char] = t0
	count("TheriSpinDives")
	char:SetAttribute("TheriSpinCuts", 0)
	char:SetAttribute("TheriSpinStartedAt", t0)
	local hum = char:FindFirstChildOfClass("Humanoid")
	local liveFrom = t0 + math.max(0, get(char, "JumpWindup"))
	local cuts, lastCut = {}, {}
	local total = 0
	local h0, left, landed = nil, false, false
	local lastPos
	while char.Parent and diving[char] == t0 do
		local t = now()
		local root = rootOf(char)
		if not (root and hum and hum.Health > 0) then break end
		local pos = root.Position
		if t >= liveFrom then
			local h = heightAbove(char, pos)
			if h then
				h0 = h0 or h
				if not left and h > h0 + LEFT_UP then left = true end
				if left and h <= h0 + LAND_UP then landed = true end
			end
			if t - liveFrom > LIVE_MAX then break end
			local s = char:GetScale()
			local radius = math.max(0, get(char, "TheriSpinRadius")) * s
			local maxCuts = math.max(0, math.floor(get(char, "TheriSpinMaxCuts")))
			local cutGap = math.max(0, get(char, "TheriSpinCutGap"))
			local dmg = math.max(0, get(char, "TheriSpinDamage"))
			local mid = lastPos and (lastPos + pos) / 2 or pos
			local airOk = left or script:GetAttribute("TheriSpinNeedAirEnabled") == false -- v1.1
			if not airOk then count("TheriSpinGroundSkips") end
			for _, m in ipairs(airOk and candidates(char) or {}) do
				local n = cuts[m] or 0
				if n < maxCuts and t - (lastCut[m] or -math.huge) >= cutGap then
					local d1, p1 = nearest(m, pos)
					local d2, p2 = nearest(m, mid)
					local d, p = d1, p1
					if d2 < d1 then d, p = d2, p2 end
					if d <= radius and not sapBlocked(char, m) then -- v1.3: Sap Wall
						cuts[m], lastCut[m] = n + 1, t
						total += 1
						count("TheriSpinCutsTotal")
						if not shielded(m, t) then takeHealth(m, dmg * takenMul(m, t), char, player, t) end
						char:SetAttribute("TheriSpinCuts", total)
						char:SetAttribute("TheriSpinCutTarget", m.Name)
						char:SetAttribute("TheriSpinCutPoint", p)
						char:SetAttribute("TheriSpinCutAt", t) -- last: FX
					end
				end
			end
			if landed then break end
		end
		lastPos = pos
		RunService.Heartbeat:Wait()
	end
	if diving[char] == t0 then
		diving[char] = nil
		if char.Parent then
			if not landed then count("TheriSpinTimeouts") end
			char:SetAttribute("TheriSpinLandedAt", landed and now() or 0)
		end
	end
end

local function watch(player, char)
	char:GetAttributeChangedSignal("JumpStartedAt"):Connect(function()
		if not enabled or char:GetAttribute("Species") ~= "Therizino" or char:GetAttribute("TheriSpinEnabled") ~= true then return end
		local t0 = num(char, "JumpStartedAt", nil)
		if not t0 or diving[char] == t0 then return end
		task.spawn(dive, player, char, t0)
	end)
end
local function onPlayer(p)
	p.CharacterAdded:Connect(function(c) watch(p, c) end)
	if p.Character then watch(p, p.Character) end
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in ipairs(Players:GetPlayers()) do onPlayer(p) end
script:SetAttribute("TheriSpinServerVersion", "1.5") -- v1.5 rift-hidden targets skipped (MDA-655)
