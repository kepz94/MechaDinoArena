-- PickupServer v1.0 (Mecha Dino Arena) — power-up pickups on the island's risky spots (Island 4.3; Kepu 2026-12-15 17:11
-- picks "Gameplay reasons", 17:3x "Power-up pickups (Recommended)", 17:44 "A" on mockup docs/mockups/risky_pickups_v0.1.html
-- "A · One buff per place"). Level-design practice: risk / reward (the reward sits where it is hard or dangerous to be).
-- Spots (found at start on workspace.DinoIsland; only when its IslandVersion has a major number of 4 or more):
--   * "peak"    Titan Peak top: the ground under (0, 0)                                  -> heal BIG_HEAL (0.5) of MaxHealth, respawn 60 s
--   * "mesa"    the ground under each MESA_TOPS point (island_v4_generator 1.1 MESA_TABLES, the 3 highest: (560, 330),
--               (450, 560), (286, 165)), used only when that ground is a "Mesa" part      -> speed x SPEED_MUL (1.3) for SPEED_TIME (10) s, 45 s
--   * "swamp"   next to SWAMP (-600, -250) (the Grand Mangrove): the first clear point on 18 / 26 / 34-stud rings
--               (no collidable Trees / Rocks part within 7 studs)                         -> shield for SHIELD_TIME (4) s, 60 s
--   * "lookout" each Rocks "Lookout_<n>_*" group (island_v4_look 1.2): the top centre of its highest level collidable part
--                                                                                         -> heal SMALL_HEAL (0.2) of MaxHealth, 45 s
-- Pickup look (folder DinoIsland.Pickups, all CanCollide / CanQuery / CanTouch false, so no ray, overlap, bot or climb sees
--   them): a Neon ball "PickupOrb" 3.2 studs floating ORB_UP (4) studs over the spot and bobbing, a thin Neon beam "PickupBeam"
--   BEAM_H (70) studs tall above it (Transparency 0.55: seen from across the island), a PointLight; colour by buff (heal
--   5FD38A, speed FFD23C, shield 58B8FF). Taken: orb and beam Transparency 1 until the respawn.
-- Take (server, every TICK 0.1 s): the first living player character whose HumanoidRootPart is within TAKE_R (6) studs flat
--   and TAKE_DY (10) up / down of the orb. Bots never take. Effect:
--   * heal: Humanoid.Health = min(MaxHealth, Health + frac x MaxHealth) (as KillRegenServer).
--   * speed: character PickupSpeedUntil = now + SPEED_TIME, PickupSpeedMul = SPEED_MUL (SprintTest 1.28 applies it).
--   * shield: a ForceField "PickupShieldField" (Visible false) in the character (every Humanoid:TakeDamage, so ArenaPvP's
--     bridge and bot bites, does nothing), a Highlight "PickupShieldGlow" (58B8FF), and EnergyShieldUntil = max(its own,
--     now + SHIELD_TIME) so the move scripts' shielded() checks (knock-back, stun, pin) treat it as the Energy Shield;
--     PickupShieldUntil = that time (SprintTest 1.28 then leaves out a raptor's Energy Shield slow). Removed at the end, on
--     death or when the character goes.
--   Every take writes character PickupLastKind ("heal" / "speed" / "shield"), PickupLastAmount (healed HP, whole, or the
--   seconds), PickupLastSpot (spot name) and, last, PickupLastAt (server time; PickupToast 1.0 shows it).
-- Switch: script attribute PickupsEnabled (default true, read every tick: false = every pickup hidden, nothing taken).
-- Diagnostics: script PickupServerVersion, PickupServerState ("running" / "disabled" / "noIsland" / "oldMap"), PickupSpots
--   ("peak 1 · mesa n · swamp 1 · lookout n"), PickupTakes (count).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local VERSION = "1.0"
local TICK = 0.1
local BIG_HEAL, SMALL_HEAL = 0.5, 0.2
local SPEED_MUL, SPEED_TIME, SHIELD_TIME = 1.3, 10, 4
local ORB_UP, BEAM_H, TAKE_R, TAKE_DY = 4, 70, 6, 10
local MESA_TOPS = {Vector3.new(560, 0, 330), Vector3.new(450, 0, 560), Vector3.new(286, 0, 165)}
local SWAMP = Vector3.new(-600, 0, -250)
local COLOURS = {heal = Color3.fromHex("5FD38A"), speed = Color3.fromHex("FFD23C"), shield = Color3.fromHex("58B8FF")}
local KINDS = {
	peak = {buff = "heal", amount = BIG_HEAL, respawn = 60, name = "Titan Peak"},
	mesa = {buff = "speed", amount = SPEED_TIME, respawn = 45, name = "Mesa top"},
	swamp = {buff = "shield", amount = SHIELD_TIME, respawn = 60, name = "Deep swamp"},
	lookout = {buff = "heal", amount = SMALL_HEAL, respawn = 45, name = "Lookout"},
}

script:SetAttribute("PickupServerVersion", VERSION)
if script:GetAttribute("PickupsEnabled") == nil then script:SetAttribute("PickupsEnabled", true) end
script:SetAttribute("PickupTakes", 0)

local island = workspace:WaitForChild("DinoIsland", 30)
local ground = island and island:WaitForChild("Ground", 10)
if not ground then
	script:SetAttribute("PickupServerState", "noIsland")
	return
end
local major = tonumber(string.match(tostring(island:GetAttribute("IslandVersion") or ""), "^(%d+)")) or 0
if major < 4 then
	script:SetAttribute("PickupServerState", "oldMap")
	return
end

local function now() return workspace:GetServerTimeNow() end

local groundRay = RaycastParams.new()
groundRay.FilterType = Enum.RaycastFilterType.Include
groundRay.FilterDescendantsInstances = {ground}
local function groundAt(x, z)
	local r = workspace:Raycast(Vector3.new(x, 400, z), Vector3.new(0, -500, 0), groundRay)
	return r
end

-- spots ---------------------------------------------------------------------------------------------------------------
local spots = {} -- {kind, pos (orb centre), orb, beam, readyAt}
local counts = {peak = 0, mesa = 0, swamp = 0, lookout = 0}
local function addSpot(kind, top, label)
	table.insert(spots, {kind = kind, base = top, pos = top + Vector3.new(0, ORB_UP, 0), readyAt = 0, label = label})
	counts[kind] += 1
end
do
	local r = groundAt(0, 0)
	if r then addSpot("peak", r.Position, KINDS.peak.name) end
	for _, p in ipairs(MESA_TOPS) do
		local h = groundAt(p.X, p.Z)
		if h and h.Instance.Name == "Mesa" then addSpot("mesa", h.Position, KINDS.mesa.name) end
	end
	-- 1.0 (Studio 2026-12-15: the point itself is the Grand Mangrove's trunk and roots, a dino stopped 7.4 studs from the orb):
	-- the first point on rings of 18 / 26 / 34 studs (12 directions) with no collidable Trees / Rocks part within CLEAR_R (7)
	local CLEAR_R = 7
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Include
	op.FilterDescendantsInstances = {island:FindFirstChild("Trees"), island:FindFirstChild("Rocks")}
	local found
	for _, r in ipairs({18, 26, 34}) do
		for k = 0, 11 do
			local a = k * math.pi / 6
			local h = groundAt(SWAMP.X + math.cos(a) * r, SWAMP.Z + math.sin(a) * r)
			if h then
				local hits = workspace:GetPartBoundsInRadius(h.Position + Vector3.new(0, 4, 0), CLEAR_R, op)
				local blocked = false
				for _, p in ipairs(hits) do if p.CanCollide then blocked = true break end end
				if not blocked then found = h.Position break end
			end
		end
		if found then break end
	end
	if found then addSpot("swamp", found, KINDS.swamp.name) end
	local rocks = island:FindFirstChild("Rocks")
	local best = {}
	for _, p in ipairs(rocks and rocks:GetChildren() or {}) do
		-- level parts only (UpVector.Y > 0.95): a log ramp's tilted log is left out, its rock is used
		local n = p:IsA("BasePart") and p.CanCollide and p.CFrame.UpVector.Y > 0.95 and tonumber(p.Name:match("^Lookout_(%d+)_"))
		if n then
			local top = p.Position.Y + p.Size.Y / 2
			if not best[n] or top > best[n].top then best[n] = {top = top, part = p} end
		end
	end
	local ids = {}
	for n in pairs(best) do table.insert(ids, n) end
	table.sort(ids)
	for _, n in ipairs(ids) do
		local p = best[n].part
		addSpot("lookout", Vector3.new(p.Position.X, best[n].top, p.Position.Z), KINDS.lookout.name .. " " .. n)
	end
end
script:SetAttribute("PickupSpots", ("peak %d · mesa %d · swamp %d · lookout %d"):format(counts.peak, counts.mesa, counts.swamp, counts.lookout))

-- looks ---------------------------------------------------------------------------------------------------------------
local folder = island:FindFirstChild("Pickups") or Instance.new("Folder")
folder.Name = "Pickups"
folder.Parent = island
local function decorPart(name, shape, size, cf, color, alpha)
	local p = Instance.new("Part")
	p.Name = name
	p.Shape = shape
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = Enum.Material.Neon
	p.Transparency = alpha
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.CastShadow = false
	p.Parent = folder
	return p
end
for i, s in ipairs(spots) do
	local c = COLOURS[KINDS[s.kind].buff]
	s.orb = decorPart("PickupOrb", Enum.PartType.Ball, Vector3.new(3.2, 3.2, 3.2), CFrame.new(s.pos), c, 0)
	s.orb:SetAttribute("PickupKind", s.kind)
	s.orb:SetAttribute("PickupBuff", KINDS[s.kind].buff)
	s.orb:SetAttribute("PickupIndex", i)
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = c, 14, 2
	light.Parent = s.orb
	s.light = light
	s.beam = decorPart("PickupBeam", Enum.PartType.Block, Vector3.new(0.8, BEAM_H, 0.8), CFrame.new(s.pos + Vector3.new(0, BEAM_H / 2 + 2, 0)), c, 0.55)
end

local function setShown(s, on)
	s.shown = on
	s.orb.Transparency = on and 0 or 1
	s.beam.Transparency = on and 0.55 or 1
	s.light.Enabled = on
end
for _, s in ipairs(spots) do setShown(s, true) end

-- effects -------------------------------------------------------------------------------------------------------------
local shields = {} -- [char] = {field, glow, untilT}
local function endShield(char)
	local st = shields[char]
	if not st then return end
	shields[char] = nil
	if st.field.Parent then st.field:Destroy() end
	if st.glow.Parent then st.glow:Destroy() end
end

local function stamp(char, kind, amount, label)
	char:SetAttribute("PickupLastKind", kind)
	char:SetAttribute("PickupLastAmount", amount)
	char:SetAttribute("PickupLastSpot", label)
	char:SetAttribute("PickupLastAt", now()) -- last: PickupToast reacts to this one
end

local function give(char, hum, s)
	local k = KINDS[s.kind]
	local t = now()
	if k.buff == "heal" then
		local before = hum.Health
		hum.Health = math.min(hum.MaxHealth, before + k.amount * hum.MaxHealth)
		stamp(char, "heal", math.floor(hum.Health - before + 0.5), s.label)
	elseif k.buff == "speed" then
		char:SetAttribute("PickupSpeedMul", SPEED_MUL)
		char:SetAttribute("PickupSpeedUntil", t + k.amount)
		stamp(char, "speed", k.amount, s.label)
	elseif k.buff == "shield" then
		endShield(char)
		local untilT = math.max(tonumber(char:GetAttribute("EnergyShieldUntil")) or 0, t + k.amount)
		local field = Instance.new("ForceField")
		field.Name = "PickupShieldField"
		field.Visible = false
		field.Parent = char
		local glow = Instance.new("Highlight")
		glow.Name = "PickupShieldGlow"
		glow.FillColor, glow.OutlineColor = COLOURS.shield, COLOURS.shield
		glow.FillTransparency, glow.OutlineTransparency = 0.8, 0
		glow.Parent = char
		shields[char] = {field = field, glow = glow, untilT = untilT}
		char:SetAttribute("PickupShieldUntil", untilT)
		char:SetAttribute("EnergyShieldUntil", untilT)
		stamp(char, "shield", k.amount, s.label)
	end
	script:SetAttribute("PickupTakes", (script:GetAttribute("PickupTakes") or 0) + 1)
end

-- loop ----------------------------------------------------------------------------------------------------------------
local acc, wasOn, clock0 = 0, nil, os.clock()
RunService.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < TICK then return end
	acc = 0
	local on = script:GetAttribute("PickupsEnabled") ~= false
	if on ~= wasOn then
		wasOn = on
		script:SetAttribute("PickupServerState", on and "running" or "disabled")
		if not on then for _, s in ipairs(spots) do setShown(s, false) end end
	end
	local t = now()
	for char, st in pairs(shields) do
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not char.Parent or not hum or hum.Health <= 0 or t >= st.untilT then endShield(char) end
	end
	if not on then return end
	local bob = math.sin((os.clock() - clock0) * 2.6) * 0.6
	local chars = {}
	for _, pl in ipairs(Players:GetPlayers()) do
		local c = pl.Character
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		local hrp = c and c:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 then table.insert(chars, {c = c, hum = hum, hrp = hrp}) end
	end
	for _, s in ipairs(spots) do
		if not s.shown and t >= s.readyAt then setShown(s, true) end
		if s.shown then
			s.orb.CFrame = CFrame.new(s.pos + Vector3.new(0, bob, 0))
			for _, e in ipairs(chars) do
				local d = e.hrp.Position - s.pos
				if Vector3.new(d.X, 0, d.Z).Magnitude <= TAKE_R and math.abs(d.Y) <= TAKE_DY then
					give(e.c, e.hum, s)
					s.readyAt = t + KINDS[s.kind].respawn
					setShown(s, false)
					break
				end
			end
		end
	end
end)
