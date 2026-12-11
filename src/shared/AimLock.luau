-- AimLock v1.0 (Mecha Dino Arena) — one lock rule for every snapping shot, shared by the servers and the lock marker.
-- Kepu 2026-12-08 21:47 "I can't tell the difference when playing. Some just shoot from Hella far and some feel aimless";
-- 21:55 "A" on mockup docs/mockups/aim_rules_v0.1 "A · Lock marker"; answers "40 for everything", "Never lock hidden dinos".
-- Lives in ServerStorage.DinoArcade.AimLock; AimLockShare 1.0 clones it to ReplicatedStorage.AimLockShared (a Folder) and
-- mirrors its settings there as attributes, so both sides read the same numbers:
--   AimLockEnabled (true; false = every shot uses its own pre-AimLock assist), AimLockCone (30, degrees each side of the aim),
--   AimLockReach (40, studs, flat, not scaled).
-- pick(list, origin, fwd, ok, maxRange) -> model, distance | nil
--   list: models (dinos); origin: Vector3 (the shooter's root); fwd: the aim (flattened here; zero = nil result).
--   A model counts when: it is not hidden (hidden(m)); its HumanoidRootPart (else PrimaryPart) is within the cone of the flat
--   aim and within min(reach, maxRange) studs flat of origin; ok(m) is truthy when given (the caller's own rules: squad, mode,
--   alive ...); and the line from origin (+2 up) to its root is clear of the world (clear()). The nearest (flat) wins.
-- hidden(m): CloakedUntil (server time) in the future, or Hidden == true (BotServer's cover rule).
-- clear(from, to): a world raycast that skips every player character, DinoIsland.Bots / TallGrass / Bushes, Workspace
--   DinoFX_Local / DinoFX and parts with CanCollide false.
-- Pure apart from reading the shared folder's attributes and the raycast.
-- v1.1 (Kepu 2026-12-09 18:00, screen recording: "The troodon is literally shooting at nothing and I can't do anything about it
--   unless the aim thingy comes on which I have to step into a way shorter range to do which doesn't make sense with the troodon
--   being long ranged"; then picks "Each shot's own range", "Straight ahead as now"). Measured: the Troodon's Glow Pod flies
--   TrooPodRange 80 studs (TroodonModelData 1.7) but every lock was capped at AimLockReach 40, so past 40 the pod flew straight
--   to 80 with no lock. While the shared folder's attribute AimLockOwnRangeEnabled ~= false (AimLockShare 1.1, default true):
--   M.ownRange() is true and pick() with a maxRange locks out to that maxRange (the shot's own range) instead of
--   min(AimLockReach, maxRange); pick() without a maxRange still uses AimLockReach (40). false = 1.0 exactly.
-- v1.2 (Troodon Parts Rework v1.0 Task 3, MDA-655; Kepu 2026-12-11 15:33 + "Lock-on / targeting"): hidden(m) is also true while
--   the model's TrooRiftHiddenUntil (server time, TrooMovesServer 1.17: a troodon placing a Portal Rift, anyone travelling one) is
--   in the future, while the shared folder's attribute AimLockRiftHiddenEnabled ~= false (AimLockShare 1.2, default true).
--   false = 1.1 exactly. Servers that call hidden(m) in their own target picks get the same rule.
local M = {}
M.Version = "1.0"
M.Version = "1.1" -- v1.1 own-range lock (see the note above)
M.Version = "1.2" -- v1.2 rift-hidden dinos are hidden
M.CONE = 30
M.REACH = 40

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local function folder() return ReplicatedStorage:FindFirstChild("AimLockShared") end
function M.on()
	local f = folder()
	return f ~= nil and f:GetAttribute("AimLockEnabled") ~= false
end
function M.cone()
	local f = folder()
	return math.clamp(tonumber(f and f:GetAttribute("AimLockCone")) or M.CONE, 1, 89)
end
function M.reach()
	local f = folder()
	return math.max(1, tonumber(f and f:GetAttribute("AimLockReach")) or M.REACH)
end
function M.ownRange() -- v1.1
	local f = folder()
	return f ~= nil and f:GetAttribute("AimLockOwnRangeEnabled") ~= false
end

local function now() return workspace:GetServerTimeNow() end
function M.hidden(m)
	if typeof(m) ~= "Instance" then return true end
	local cu = tonumber(m:GetAttribute("CloakedUntil"))
	if cu and cu > now() then return true end
	local ru = tonumber(m:GetAttribute("TrooRiftHiddenUntil")) -- v1.2
	if ru and ru > now() then
		local f = folder()
		if not (f and f:GetAttribute("AimLockRiftHiddenEnabled") == false) then return true end
	end
	return m:GetAttribute("Hidden") == true
end

local function rootOf(m)
	return m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
end
M.rootOf = rootOf

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.RespectCanCollide = true
params.IgnoreWater = true
function M.clear(from, to)
	local ex = {}
	for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ex, pl.Character) end end
	local isl = workspace:FindFirstChild("DinoIsland")
	for _, n in ipairs({"Bots", "TallGrass", "Bushes"}) do
		local f = isl and isl:FindFirstChild(n)
		if f then table.insert(ex, f) end
	end
	for _, n in ipairs({"DinoFX_Local", "DinoFX"}) do
		local f = workspace:FindFirstChild(n)
		if f then table.insert(ex, f) end
	end
	params.FilterDescendantsInstances = ex
	return workspace:Raycast(from, to - from, params) == nil
end

function M.pick(list, origin, fwd, ok, maxRange)
	if typeof(origin) ~= "Vector3" or typeof(fwd) ~= "Vector3" then return nil end
	local f = Vector3.new(fwd.X, 0, fwd.Z)
	if f.Magnitude < 1e-3 then return nil end
	f = f.Unit
	local cosA = math.cos(math.rad(M.cone()))
	local reach = M.reach()
	if tonumber(maxRange) then reach = math.min(reach, maxRange) end
	if tonumber(maxRange) and M.ownRange() then reach = math.max(1, tonumber(maxRange)) end -- v1.1: the shot's own range
	local best, bestD = nil, nil
	for _, m in ipairs(list or {}) do
		local r = typeof(m) == "Instance" and rootOf(m)
		if r and not M.hidden(m) then
			local v = r.Position - origin
			v = Vector3.new(v.X, 0, v.Z)
			local d = v.Magnitude
			if d > 1e-3 and d <= reach and v.Unit:Dot(f) >= cosA and (not bestD or d < bestD)
				and (ok == nil or ok(m)) and M.clear(origin + Vector3.new(0, 2, 0), r.Position) then
				best, bestD = m, d
			end
		end
	end
	return best, bestD
end

return M
