-- island_v4_install v1.0 (Mecha Dino Arena) — builds Workspace.DinoIsland 4.0, the Biome Wheel (run in Studio Edit via
-- execute_luau). MDA-674, plan docs/plans/ISLAND_V4_BIOME_WHEEL_v1.0.md Task 2. Do not run this file alone:
-- tools/island_v4/island_v4_generator.py writes tools/island_v4/payloads/NN_<stage>.luau, each = "local STAGE, DATA = ..." +
-- the sections of this file that stage needs ("--@section" markers), without full-line comments. Paste them in order.
-- Copied from tools/island_v3_install.luau 1.3 (kept unchanged for island 3.x). Same contract: folders Ground / Rocks / Trees /
-- TallGrass / BotSpawns / Bots / EdgeWalls (+ an empty MountainSteps), ground names Grass / Meadow / RockGround / Sand /
-- Shallows / Seabed / Water, tree models with Trunk* / Root parts, TallGrass models with DinoBush + DinoTallGrass, markers
-- with Species. Changes from island_v3_install 1.3:
--   * ground kinds 8 "Snow", 9 "Mesa", 10 "Mud", 11 "Creek" (new names: no script reads them, so they are ordinary dry
--     ground) and 12 "Grass" in the redwood colours. Creek / swamp-pool beds have top -0.4 (above every water test's -0.8).
--   * water stage: no lakes. DATA.wade rectangles -> "WadeWater" parts from -0.4 up to WADE_TOP (+1.0): CanCollide,
--     CanQuery, CanTouch false, transparency 0.35 (Kepu 2026-12-15 "Shallow wading water": walk through, no swim; not
--     named Water / LakeWater, so WaterSwim and IslandLakeFill skip them).
--   * rocks stage: + DATA.spires {x, z, height, yaw} -> ice spires as BaseParts directly in Rocks ("IceSpire_n",
--     "IceSpire_n_mid", "IceSpire_n_tip", "IceSpire_n_shard"), like the boulders' "Rock_n_top".
--   * trees: kind 5 "Redwood_n" (Trunk1..3 collide, 9-12 wide, 70-90 tall, Root flares, crown), kind 6 "Mangrove_n"
--     (5 arched Root parts that collide, Trunk1 from the root knot, canopy). Kinds 1 / 4 as v3; no pines.
--   * begin: + empty MountainSteps folder (StepAssistCore / HardpointServer / PracticeClimb look it up).
--   * finish: IslandVersion "4.0", counts IslandWadeBlocks / IslandIceSpires / IslandRedwoods / IslandMangroves; also sets
--     ReplicatedStorage attribute IslandMapVersion "4.0" (EggLoader / PracticeLobby read it, plan Task 4).
-- 1.1 (island_v4_generator 1.1, natural placement; Kepu 2026-12-15 15:53 "nothing looks natural"): ISLAND_VERSION "4.1"; ground
--   kind 13 "Path" (dirt, colour alternates per 2-stud step; no script reads the name); trees kind 2 = pine (v3 pineTree) again;
--   rocks stage + DATA.logs {x, z, length, width, yaw, stump, redwood}: fallen logs (a long block lying down, tilted a little) and
--   stumps (a short upright block) as BaseParts in Rocks ("Log_n" / "Stump_n"); finish checks logs; IslandLogs / IslandPines.
--@section common
local ServerStorage = game:GetService("ServerStorage")
local INSTALL_VERSION = "1.0"
INSTALL_VERSION = "1.1" -- 1.1 paths, pines, logs
local ISLAND_VERSION = "4.0"
ISLAND_VERSION = "4.1" -- 1.1
local BUILD = "DinoIsland4_Build"
local CELL, HALF, BOTTOM = 16, 1024, -50 -- begin checks these against DATA
local WATER_TOP = -0.8
local WADE_BED, WADE_TOP, WADE_TRANSPARENCY = -0.4, 1.0, 0.35

local C = { -- island 1.0 COLORS + island 1.1 C (same hex values)
	grass = Color3.fromHex("6AAE45"), grassDark = Color3.fromHex("5A9A3B"), sand = Color3.fromHex("E6D29A"),
	sandWet = Color3.fromHex("C9B57E"), water = Color3.fromHex("3FA7D6"), seabed = Color3.fromHex("A8955F"),
	rock = Color3.fromHex("8A8D91"), rockDark = Color3.fromHex("6E7175"),
	meadow = Color3.fromHex("93BE4E"), meadowDark = Color3.fromHex("82B548"),
	trail = Color3.fromHex("D6B270"), trailDark = Color3.fromHex("C4A062"), -- v1.2: mountain trail (dirt path)
	lakeMurky = Color3.fromHex("52693B"), -- v1.3: murky olive-green lake water (crocodiles hide under it)
	trunk = Color3.fromHex("6B4A2E"), trunkDark = Color3.fromHex("553A23"), root = Color3.fromHex("5E4129"),
	leaf = Color3.fromHex("3E8E3A"), leafDark = Color3.fromHex("2F7A30"), leafLight = Color3.fromHex("58A845"),
	palmTrunk = Color3.fromHex("B08A5A"), palmRing = Color3.fromHex("8F6D43"), frond = Color3.fromHex("4FA83C"),
	frondDark = Color3.fromHex("3D8F2F"), coconut = Color3.fromHex("5A3D22"),
	snow = Color3.fromHex("F2F6F8"), snowDark = Color3.fromHex("E1EAEF"), mesa = Color3.fromHex("C8794A"),
	mesaDark = Color3.fromHex("B5683D"), mud = Color3.fromHex("5E5034"), mudDark = Color3.fromHex("54482F"),
	creek = Color3.fromHex("8C8A80"), creekDark = Color3.fromHex("7E7C73"), wade = Color3.fromHex("3E8FBF"),
	redGrass = Color3.fromHex("34683D"), redGrassDark = Color3.fromHex("2D5C35"), redwood = Color3.fromHex("8A4B2E"),
	redwoodDark = Color3.fromHex("743D25"), redLeaf = Color3.fromHex("2F6B3A"), redLeafDark = Color3.fromHex("265A30"),
	mangrove = Color3.fromHex("6B5A3E"), mangroveLeaf = Color3.fromHex("4E7A3A"), ice = Color3.fromHex("E8F4FA"),
	iceDark = Color3.fromHex("BFDDEB"), path = Color3.fromHex("C9A46A"), pathDark = Color3.fromHex("B8935B"), -- 1.1
	log = Color3.fromHex("6B4A2E"), logRed = Color3.fromHex("743D25"),
	blades = {Color3.fromHex("6FB84A"), Color3.fromHex("5EA63E"), Color3.fromHex("82C455"), Color3.fromHex("93BE4E")},
}

-- island 1.0 block(): top studs (or all sides), collides by default
local function block(parent, name, size, cf, color, opts)
	opts = opts or {}
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = typeof(cf) == "Vector3" and CFrame.new(cf) or cf
	p.Color = color
	p.Material = Enum.Material.Plastic
	p.Anchored = true
	p.CanCollide = opts.collide ~= false
	p.CanQuery = opts.query ~= false
	p.CanTouch = false
	p.Transparency = opts.transparency or 0
	p.TopSurface = opts.studs == false and Enum.SurfaceType.Smooth or Enum.SurfaceType.Studs
	p.BottomSurface = Enum.SurfaceType.Smooth
	if opts.all then
		for _, f in ipairs({"Top", "Front", "Back", "Left", "Right"}) do p[f .. "Surface"] = Enum.SurfaceType.Studs end
	end
	if opts.shadow == false then p.CastShadow = false end
	p.Parent = parent
	return p
end

-- island 1.1 part(): no collision unless asked, studs on every side when asked
local function part(parent, name, size, cf, color, opts)
	opts = opts or {}
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = Enum.Material.Plastic
	p.Anchored = true
	p.CanCollide = opts.collide == true
	p.CanQuery = opts.query ~= false
	p.CanTouch = false
	p.CastShadow = opts.shadow ~= false
	local surf = opts.studs and Enum.SurfaceType.Studs or Enum.SurfaceType.Smooth
	for _, f in ipairs({"Top", "Front", "Back", "Left", "Right"}) do p[f .. "Surface"] = surf end
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function countParts(inst)
	local n = 0
	for _, d in ipairs(inst:GetDescendants()) do if d:IsA("BasePart") then n += 1 end end
	return n
end

local build = workspace:FindFirstChild(BUILD)

-- ground height under (x, z): ray down onto the Ground folder only
local groundParams = RaycastParams.new()
groundParams.FilterType = Enum.RaycastFilterType.Include
local function groundAt(x, z)
	local hit = workspace:Raycast(Vector3.new(x, 120, z), Vector3.new(0, -200, 0), groundParams)
	return hit and hit.Position.Y or 0
end

local function stage(name)
	build:SetAttribute("IslandBuildStage", name)
end

-- data hash (same as island_v3_generator data_hash): every number in order, x10 rounded; each stage returns it so the
-- pasted data can be checked against tools/island_v3/manifest.json ("hashes")
local function dataHash(t, h)
	h = h or 7
	for _, v in ipairs(t) do
		if type(v) == "table" then
			h = dataHash(v, h)
		elseif type(v) == "number" then
			h = (h * 31 + math.floor(v * 10 + 0.5) % 1000003 + 1000003) % 2147483647
		end
	end
	return h
end

--@section begin
---------------------------------------------------------------- begin
if STAGE == "begin" then
	local cur = workspace:FindFirstChild("DinoIsland")
	if cur and cur:GetAttribute("IslandVersion") == ISLAND_VERSION then return "DinoIsland is already " .. ISLAND_VERSION end
	if build then return "a " .. BUILD .. " already exists (delete it to start over)" end
	build = Instance.new("Model")
	build.Name = BUILD
	build:SetAttribute("IslandGeneratorVersion", DATA.generator)
	build:SetAttribute("IslandInstallVersion", INSTALL_VERSION)
	if DATA.half ~= HALF or DATA.cell ~= CELL or DATA.bottom ~= BOTTOM then return "begin refused: data size does not match this installer" end
	build:SetAttribute("IslandSpawnPos", Vector3.new(DATA.spawn[1], DATA.spawn[2], DATA.spawn[3]))
	for _, n in ipairs({"Ground", "Rocks", "Trees", "TallGrass", "BotSpawns", "Bots", "EdgeWalls", "MountainSteps"}) do
		local f = Instance.new("Folder")
		f.Name = n
		f.Parent = build
	end
	local ground = build.Ground
	if type(DATA.seabed) ~= "table" or #DATA.seabed == 0 or #DATA.seabed % 4 ~= 0 then
		build:Destroy()
		return "begin refused: DATA.seabed missing (generator 1.1+ payload needed)"
	end
	local sb = DATA.seabed -- v1.1: sea floor rectangles {x0, z0, x1, z1} that leave the lakes open
	for k = 1, #sb, 4 do
		local x0, z0, x1, z1 = sb[k], sb[k + 1], sb[k + 2], sb[k + 3]
		block(ground, "Seabed", Vector3.new(x1 - x0, 2, z1 - z0), Vector3.new((x0 + x1) / 2, -9, (z0 + z1) / 2), C.seabed, {studs = false})
	end
	build:SetAttribute("IslandSeabedBlocks", #sb // 4)
	for k = 1, #sb, 4 do -- v1.3: sea "Water" over the same rectangles as the seabed (1.0-1.2: four 1700 x 1700 quadrants,
		-- which also covered the lakes, so their blue surface hid the lake water)
		local x0, z0, x1, z1 = sb[k], sb[k + 1], sb[k + 2], sb[k + 3]
		local water = block(ground, "Water", Vector3.new(x1 - x0, 7.2, z1 - z0), Vector3.new((x0 + x1) / 2, WATER_TOP - 3.6, (z0 + z1) / 2), C.water,
			{collide = false, query = false, transparency = 0.35, studs = false, shadow = false})
		water.Material = Enum.Material.SmoothPlastic
	end
	local wall = HALF + 60
	for _, s in ipairs({1, -1}) do
		block(build.EdgeWalls, "Wall_X", Vector3.new(2, 120, 2 * wall + 4), Vector3.new(s * (wall + 1), 50, 0), C.water,
			{query = false, transparency = 1, studs = false, shadow = false})
		block(build.EdgeWalls, "Wall_Z", Vector3.new(2 * wall + 4, 120, 2), Vector3.new(0, 50, s * (wall + 1)), C.water,
			{query = false, transparency = 1, studs = false, shadow = false})
	end
	for i, b in ipairs(DATA.bots) do
		local p = block(build.BotSpawns, "BotSpawn_" .. i .. "_" .. b[1], Vector3.new(4, 1, 4), Vector3.new(b[2], b[3] + 0.5, b[4]),
			C.sand, {collide = false, query = false, transparency = 1, studs = false})
		p:SetAttribute("Species", b[1])
	end
	build.Parent = workspace
	stage("begin")
	return ("begin: %s created (%d sea + %d seabed blocks, 4 walls at +/-%d, %d bot spawns) hash %d"):format(BUILD, #sb // 4, #sb // 4,
		wall + 1, #DATA.bots, dataHash(DATA.seabed))
end

--@section guard
if not build then return "no " .. BUILD .. " (run the 00_begin payload first)" end
groundParams.FilterDescendantsInstances = {build.Ground}

--@section ground
---------------------------------------------------------------- ground
-- DATA.rects: flat {i0, j0, w, d, kind, top x 10, ...}; kind 1 Grass, 2 Meadow, 3 RockGround, 4 Sand, 5 Shallows (sea),
-- 8 Snow, 9 Mesa, 10 Mud, 11 Creek, 12 Grass (redwood colours)
if STAGE == "ground" then
	local ground = build.Ground
	local r = DATA.rects
	local made = 0
	for k = 1, #r, 6 do
		local i0, j0, w, d, kind, top = r[k], r[k + 1], r[k + 2], r[k + 3], r[k + 4], r[k + 5] / 10
		local h = top - BOTTOM -- v3: from BOTTOM (lake beds reach below the seabed)
		local cx = -HALF + (i0 + w / 2) * CELL
		local cz = -HALF + (j0 + d / 2) * CELL
		local step = math.floor(top / 2 + 0.5) % 2 -- colour alternates per 2-stud step
		local name, color, opts
		if kind == 1 then
			name, color = "Grass", step == 0 and C.grass or C.grassDark
		elseif kind == 2 then
			name, color = "Meadow", step == 0 and C.meadow or C.meadowDark
		elseif kind == 3 then
			name, color, opts = "RockGround", step == 0 and C.rock or C.rockDark, {all = true}
		elseif kind == 4 then
			name, color = "Sand", C.sand
		elseif kind == 5 then
			name, color = "Shallows", C.sandWet
		elseif kind == 8 then
			name, color = "Snow", step == 0 and C.snow or C.snowDark
		elseif kind == 9 then
			name, color, opts = "Mesa", step == 0 and C.mesa or C.mesaDark, {all = true}
		elseif kind == 10 then
			name, color = "Mud", step == 0 and C.mud or C.mudDark
		elseif kind == 11 then
			name, color = "Creek", (i0 + j0) % 2 == 0 and C.creek or C.creekDark
		elseif kind == 12 then
			name, color = "Grass", step == 0 and C.redGrass or C.redGrassDark
		elseif kind == 13 then -- 1.1
			name, color = "Path", step == 0 and C.path or C.pathDark
		else
			return ("ground refused: unknown kind %s"):format(tostring(kind))
		end
		block(ground, name, Vector3.new(w * CELL, h, d * CELL), Vector3.new(cx, top - h / 2, cz), color, opts)
		made += 1
		if made % 300 == 0 then task.wait() end
	end
	build:SetAttribute("IslandGroundBlocks", (build:GetAttribute("IslandGroundBlocks") or 0) + made)
	stage("ground")
	return ("ground chunk %s: %d blocks (total %d) hash %d"):format(DATA.chunk, made, build:GetAttribute("IslandGroundBlocks"), dataHash(DATA.rects))
end

--@section water
---------------------------------------------------------------- water (wading surfaces over creeks and swamp pools)
-- DATA.wade: flat {i0, j0, w, d, ...}
if STAGE == "water" then
	local ground = build.Ground
	local r = DATA.wade
	local made = 0
	local hgt = WADE_TOP - WADE_BED
	for k = 1, #r, 4 do
		local i0, j0, w, d = r[k], r[k + 1], r[k + 2], r[k + 3]
		local cx = -HALF + (i0 + w / 2) * CELL
		local cz = -HALF + (j0 + d / 2) * CELL
		local p = block(ground, "WadeWater", Vector3.new(w * CELL, hgt, d * CELL), Vector3.new(cx, WADE_BED + hgt / 2, cz), C.wade,
			{collide = false, query = false, transparency = WADE_TRANSPARENCY, studs = false, shadow = false})
		p.Material = Enum.Material.SmoothPlastic
		made += 1
	end
	build:SetAttribute("IslandWadeBlocks", made)
	stage("water")
	return ("water: %d wading surface blocks hash %d"):format(made, dataHash(DATA.wade))
end

--@section rocks
---------------------------------------------------------------- rocks (boulders)
-- DATA.boulders: {x, z, sx, sy, sz, yaw, dark, two}
if STAGE == "rocks" then
	local folder = build.Rocks
	for n, b in ipairs(DATA.boulders) do
		local x, z, sx, sy, sz, yaw, dark, two = table.unpack(b)
		local gy = groundAt(x, z)
		local cf = CFrame.new(x, gy + sy / 2 - 0.5, z) * CFrame.Angles(0, math.rad(yaw), 0)
		block(folder, "Rock_" .. n, Vector3.new(sx, sy, sz), cf, dark == 1 and C.rockDark or C.rock, {all = true})
		if two == 1 then
			local s2 = Vector3.new(sx * 0.6, sy * 0.7, sz * 0.6)
			block(folder, "Rock_" .. n .. "_top", s2, cf * CFrame.new(sx * 0.12, sy / 2 + s2.Y / 2, -sz * 0.1) * CFrame.Angles(0, math.rad(25), 0),
				dark == 1 and C.rock or C.rockDark, {all = true})
		end
	end
	-- ice spires {x, z, height, yaw}: stacked tilted blocks, BaseParts straight in Rocks (no models)
	for n, sp in ipairs(DATA.spires or {}) do
		local x, z, h, yaw = sp[1], sp[2], sp[3], sp[4]
		local rng = Random.new(6000 + n)
		local gy = groundAt(x, z)
		local base = CFrame.new(x, gy, z) * CFrame.Angles(0, math.rad(yaw), 0)
		local w = 6 + h * 0.12
		local h1, h2, h3 = h * 0.45, h * 0.35, h * 0.3
		local lean = CFrame.Angles(math.rad(rng:NextNumber(-6, 6)), 0, math.rad(rng:NextNumber(-6, 6)))
		block(folder, "IceSpire_" .. n, Vector3.new(w, h1 + 1, w), base * CFrame.new(0, h1 / 2 - 0.5, 0), C.ice, {all = true})
		local c2 = base * CFrame.new(0, h1, 0) * lean
		block(folder, "IceSpire_" .. n .. "_mid", Vector3.new(w * 0.65, h2 + 1, w * 0.65), c2 * CFrame.new(0, h2 / 2, 0) * CFrame.Angles(0, math.rad(20), 0),
			C.iceDark, {all = true})
		local c3 = c2 * CFrame.new(0, h2, 0) * lean
		block(folder, "IceSpire_" .. n .. "_tip", Vector3.new(w * 0.3, h3 + 1, w * 0.3), c3 * CFrame.new(0, h3 / 2, 0) * CFrame.Angles(0, math.rad(40), 0),
			C.ice, {all = true})
		local a = rng:NextNumber(0, 2 * math.pi)
		local sh = h * rng:NextNumber(0.25, 0.4)
		block(folder, "IceSpire_" .. n .. "_shard", Vector3.new(w * 0.35, sh, w * 0.35),
			base * CFrame.new(math.cos(a) * w * 0.75, sh / 2 - 1, math.sin(a) * w * 0.75) * CFrame.Angles(math.rad(14), a, 0), C.iceDark, {all = true})
	end
	-- 1.1: fallen logs and stumps {x, z, length, width, yaw, stump, redwood}
	for n, l in ipairs(DATA.logs or {}) do
		local x, z, ln, w, yaw, stump, red = l[1], l[2], l[3], l[4], l[5], l[6], l[7]
		local gy = groundAt(x, z)
		local col = red == 1 and C.logRed or C.log
		if stump == 1 then
			block(folder, "Stump_" .. n, Vector3.new(w * 1.6, ln, w * 1.6), CFrame.new(x, gy + ln / 2 - 0.4, z) * CFrame.Angles(0, math.rad(yaw), 0), col, {all = true})
		else
			block(folder, "Log_" .. n, Vector3.new(w, w, ln), CFrame.new(x, gy + w / 2 - 0.6, z) * CFrame.Angles(0, math.rad(yaw), 0)
				* CFrame.Angles(math.rad(((n * 37) % 7) - 3), 0, math.rad(((n * 53) % 9) - 4)), col, {all = true})
		end
	end
	build:SetAttribute("IslandLogs", #(DATA.logs or {}))
	build:SetAttribute("IslandBoulders", #DATA.boulders)
	build:SetAttribute("IslandIceSpires", #(DATA.spires or {}))
	stage("rocks")
	return ("rocks: %d boulders, %d ice spires (%d parts) hash %d"):format(#DATA.boulders, #(DATA.spires or {}), countParts(folder), dataHash(DATA.boulders))
end

--@section trees
---------------------------------------------------------------- trees
-- island 1.1 jungle tree (unchanged apart from the ground height gy)
local function jungleTree(parent, i, x, z, gy)
	local rng = Random.new(2000 + i)
	local m = Instance.new("Model")
	m.Name = "JungleTree_" .. i
	local base = CFrame.new(x, gy, z) * CFrame.Angles(0, rng:NextNumber(0, 2 * math.pi), 0)
	local SEGS = {{5.6, rng:NextNumber(11, 13), C.trunk}, {4.6, rng:NextNumber(10, 12), C.trunkDark}, {3.6, rng:NextNumber(9, 11), C.trunk}}
	local cf = base
	local joints = {}
	for k, sgm in ipairs(SEGS) do
		part(m, "Trunk" .. k, Vector3.new(sgm[1], sgm[2] + 0.6, sgm[1]), cf * CFrame.new(0, sgm[2] / 2, 0), sgm[3], {collide = true, studs = true})
		cf = cf * CFrame.new(0, sgm[2], 0) * CFrame.Angles(math.rad(rng:NextNumber(-5, 5)), 0, math.rad(rng:NextNumber(-5, 5)))
		joints[k] = cf
	end
	local top = cf
	for r = 1, 5 do
		local yaw = r * 2 * math.pi / 5 + rng:NextNumber(-0.25, 0.25)
		part(m, "Root", Vector3.new(1.8, 4.5, 5), base * CFrame.Angles(0, yaw, 0) * CFrame.new(0, 1.4, 3.4) * CFrame.Angles(math.rad(38), 0, 0),
			C.root, {collide = true, studs = true})
	end
	for b = 1, 3 do
		local yaw = b * 2 * math.pi / 3 + rng:NextNumber(-0.35, 0.35)
		local from = (b == 3) and joints[1] or joints[2]
		local len = rng:NextNumber(9, 11)
		local start = from * CFrame.Angles(0, yaw, 0) * CFrame.Angles(math.rad(rng:NextNumber(38, 48)), 0, 0)
		part(m, "Branch", Vector3.new(1.8, 1.8, len), start * CFrame.new(0, 0, -len / 2), C.trunkDark, {studs = true})
		local tip = (start * CFrame.new(0, 0, -len)).Position
		local spin = CFrame.Angles(0, rng:NextNumber(0, 1.5), 0)
		part(m, "Leaves", Vector3.new(11, 5, 11), CFrame.new(tip + Vector3.new(0, 1.5, 0)) * spin, b % 2 == 0 and C.leafDark or C.leaf, {studs = true})
		part(m, "LeavesTop", Vector3.new(7, 3.5, 7), CFrame.new(tip + Vector3.new(rng:NextNumber(-1, 1), 5, rng:NextNumber(-1, 1))) * spin,
			C.leafLight, {studs = true})
	end
	local cy = top.Position
	local spin = CFrame.Angles(0, rng:NextNumber(0, 1.5), 0)
	part(m, "Canopy", Vector3.new(22, 7, 22), CFrame.new(cy + Vector3.new(0, 2.5, 0)) * spin, C.leaf, {studs = true})
	part(m, "Canopy2", Vector3.new(15, 6, 15), CFrame.new(cy + Vector3.new(rng:NextNumber(-2, 2), 8, rng:NextNumber(-2, 2))) * spin, C.leafLight, {studs = true})
	part(m, "Canopy3", Vector3.new(8, 4, 8), CFrame.new(cy + Vector3.new(rng:NextNumber(-2, 2), 12.5, rng:NextNumber(-2, 2))) * spin, C.leafDark, {studs = true})
	for k = 1, 2 do
		local a = rng:NextNumber(0, 2 * math.pi)
		part(m, "CanopySide", Vector3.new(11, 5, 11), CFrame.new(cy + Vector3.new(math.cos(a) * 10, 1, math.sin(a) * 10)) * spin, C.leafDark, {studs = true})
	end
	for v = 1, 4 do
		local a = rng:NextNumber(0, 2 * math.pi)
		local len = rng:NextNumber(6, 10)
		part(m, "Vine", Vector3.new(0.5, len, 0.5), CFrame.new(cy + Vector3.new(math.cos(a) * 9.5, -1 - len / 2, math.sin(a) * 9.5)), C.leafDark)
	end
	m.Parent = parent
end

-- island 1.1 palm (unchanged; leans away from the island centre)
local function palmTree(parent, i, x, z, groundY)
	local rng = Random.new(3000 + i)
	local m = Instance.new("Model")
	m.Name = "Palm_" .. i
	local yaw = math.atan2(-x, -z) + rng:NextNumber(-0.6, 0.6)
	local cf = CFrame.new(x, groundY, z) * CFrame.Angles(0, yaw, 0)
	local segH = 3
	for s = 1, 8 do
		cf = cf * CFrame.Angles(math.rad(-2.5 - s * 0.5), 0, 0)
		local w = 2.5 - s * 0.1
		part(m, "Trunk", Vector3.new(w, segH + 0.3, w), cf * CFrame.new(0, segH / 2, 0), s % 2 == 0 and C.palmRing or C.palmTrunk,
			{collide = true, studs = true})
		cf = cf * CFrame.new(0, segH, 0)
	end
	local crown = CFrame.new(cf.Position)
	part(m, "Crown", Vector3.new(2.8, 2, 2.8), crown, C.palmRing, {studs = true})
	for f = 1, 9 do
		local fy = (f / 9) * 2 * math.pi + rng:NextNumber(-0.12, 0.12)
		local color = f % 2 == 0 and C.frondDark or C.frond
		local seg = crown * CFrame.new(0, 0.6, 0) * CFrame.Angles(0, fy, 0) * CFrame.Angles(math.rad(rng:NextNumber(8, 16)), 0, 0)
		for k, piece in ipairs({{2.4, 5}, {2, 5}, {1.3, 4}}) do
			part(m, "Frond", Vector3.new(piece[1], 0.45, piece[2]), seg * CFrame.new(0, 0, -piece[2] / 2), color, {studs = true})
			seg = seg * CFrame.new(0, 0, -piece[2]) * CFrame.Angles(math.rad(-22 - k * 6), 0, 0)
		end
	end
	for t = 1, 3 do
		local seg = crown * CFrame.Angles(0, t * 2.1, 0) * CFrame.Angles(math.rad(55), 0, 0)
		part(m, "Tuft", Vector3.new(1.4, 0.4, 4), seg * CFrame.new(0, 0, -2), C.frond, {studs = true})
	end
	for k = 1, 4 do
		local a = k * 1.6
		part(m, "Coconut", Vector3.new(1.3, 1.3, 1.3), crown * CFrame.new(math.cos(a) * 1.5, -1.5, math.sin(a) * 1.5), C.coconut, {studs = true})
	end
	m.Parent = parent
end

-- new: blocky conifer for the dense forest (7 parts, ~32 studs tall: above the 17-23-stud grass like the jungle trees)
local function pineTree(parent, i, x, z, gy)
	local rng = Random.new(4000 + i)
	local m = Instance.new("Model")
	m.Name = "Pine_" .. i
	local base = CFrame.new(x, gy, z) * CFrame.Angles(0, rng:NextNumber(0, math.pi / 2), 0)
	local h1 = rng:NextNumber(7, 9)
	part(m, "Trunk1", Vector3.new(3.4, h1 + 0.6, 3.4), base * CFrame.new(0, h1 / 2, 0), C.trunk, {collide = true, studs = true})
	part(m, "Trunk2", Vector3.new(2.4, 12, 2.4), base * CFrame.new(0, h1 + 6, 0), C.trunkDark, {collide = true, studs = true})
	local scale = rng:NextNumber(0.9, 1.12)
	local TIERS = {{16, C.leafDark}, {12.5, C.leaf}, {9, C.leafDark}, {5.5, C.leaf}}
	local y = h1 + 2.5
	for k, t in ipairs(TIERS) do
		local w = t[1] * scale
		part(m, "Leaves" .. k, Vector3.new(w, 4.5, w), base * CFrame.new(0, y, 0) * CFrame.Angles(0, (k % 2) * math.pi / 4, 0), t[2], {studs = true})
		y += 5
	end
	part(m, "LeavesTip", Vector3.new(2.6, 3, 2.6), base * CFrame.new(0, y - 1, 0), C.leafLight, {studs = true})
	m.Parent = parent
end

-- v3 new: coconut palm. t = 0 thick-based tall (base ~4.6, 7 segments, ~34 studs, nearly straight) .. 1 skinny long
-- (base ~2, 10 segments, ~52 studs, strongly curved). leanYaw (degrees): the way the trunk curves.
local function coconutPalm(parent, i, x, z, gy, t, leanYaw)
	local rng = Random.new(5000 + i)
	local m = Instance.new("Model")
	m.Name = "CoconutPalm_" .. i
	local segs = 7 + math.floor(t * 3 + 0.5)
	local segH = 4.6 + 0.6 * t
	local baseW, topW = 4.6 - 2.6 * t, 1.8 - 0.6 * t
	local bend = 1.2 + 3.6 * t -- degrees per segment, growing towards the top
	local cf = CFrame.new(x, gy, z) * CFrame.Angles(0, math.rad(leanYaw + rng:NextNumber(-10, 10)), 0)
	for k = 1, segs do
		cf = cf * CFrame.Angles(math.rad(-(bend * (0.4 + 0.12 * k)) + rng:NextNumber(-0.5, 0.5)), 0, 0)
		local u = (k - 1) / math.max(1, segs - 1)
		local w = baseW + (topW - baseW) * u
		if k == 1 then w = w * (1.12 + 0.1 * (1 - t)) end -- flared foot (thick palms most)
		part(m, "Trunk", Vector3.new(w, segH + 0.3, w), cf * CFrame.new(0, segH / 2, 0), k % 2 == 0 and C.palmRing or C.palmTrunk,
			{collide = true, studs = true})
		cf = cf * CFrame.new(0, segH, 0)
	end
	local crown = CFrame.new(cf.Position) * CFrame.Angles(0, rng:NextNumber(0, 2 * math.pi), 0)
	local size = 1.15 - 0.25 * t -- thick palms carry bigger crowns
	part(m, "Crown", Vector3.new(3.2, 2.2, 3.2) * size, crown, C.palmRing, {studs = true})
	for f = 1, 8 do
		local fy = (f / 8) * 2 * math.pi + rng:NextNumber(-0.15, 0.15)
		local color = f % 2 == 0 and C.frondDark or C.frond
		local seg = crown * CFrame.new(0, 0.6, 0) * CFrame.Angles(0, fy, 0) * CFrame.Angles(math.rad(rng:NextNumber(6, 16)), 0, 0)
		for k, piece in ipairs({{2.8, 7.5}, {1.8, 6}}) do
			local len = piece[2] * size
			part(m, "Frond", Vector3.new(piece[1] * size, 0.5, len), seg * CFrame.new(0, 0, -len / 2), color, {studs = true})
			seg = seg * CFrame.new(0, 0, -len) * CFrame.Angles(math.rad(-30 - k * 8), 0, 0)
		end
	end
	for k = 1, 2 do
		local seg = crown * CFrame.Angles(0, k * 3.1, 0) * CFrame.Angles(math.rad(55), 0, 0)
		part(m, "Tuft", Vector3.new(1.6, 0.45, 4.5) * size, seg * CFrame.new(0, 0, -2.2 * size), C.frond, {studs = true})
	end
	for k = 1, 3 do
		local a = k * 2.1
		part(m, "Coconut", Vector3.new(1.5, 1.5, 1.5), crown * CFrame.new(math.cos(a) * 1.7, -1.7, math.sin(a) * 1.7), C.coconut, {studs = true})
	end
	m.Parent = parent
end

-- v4 new: redwood giant. t 0..1 -> trunk 9..12 wide, 70..90 tall; 3 trunk sections (collide), 4 root flares, crown tiers
local function redwoodTree(parent, i, x, z, gy, t, yaw)
	local rng = Random.new(7000 + i)
	local m = Instance.new("Model")
	m.Name = "Redwood_" .. i
	local base = CFrame.new(x, gy, z) * CFrame.Angles(0, math.rad(yaw), 0)
	local W, H = 9 + 3 * t, 70 + 20 * t
	local secs = {{W, H * 0.4, C.redwood}, {W * 0.82, H * 0.35, C.redwoodDark}, {W * 0.62, H * 0.25, C.redwood}}
	local y = 0
	for k, sc in ipairs(secs) do
		part(m, "Trunk" .. k, Vector3.new(sc[1], sc[2] + 0.6, sc[1]), base * CFrame.new(0, y + sc[2] / 2, 0), sc[3], {collide = true, studs = true})
		y += sc[2]
	end
	for r = 1, 4 do
		local a = r * math.pi / 2 + rng:NextNumber(-0.3, 0.3)
		part(m, "Root", Vector3.new(W * 0.35, W * 0.7, W * 0.9), base * CFrame.Angles(0, a, 0) * CFrame.new(0, W * 0.25, W * 0.55) * CFrame.Angles(math.rad(35), 0, 0),
			C.redwoodDark, {collide = true, studs = true})
	end
	local tiers = {{W * 3.2, 0.55, C.redLeafDark}, {W * 2.6, 0.7, C.redLeaf}, {W * 1.9, 0.83, C.redLeafDark}, {W * 1.1, 0.95, C.redLeaf}}
	for k, tr in ipairs(tiers) do
		part(m, "Leaves" .. k, Vector3.new(tr[1], 7, tr[1]), base * CFrame.new(0, H * tr[2], 0) * CFrame.Angles(0, (k % 2) * math.pi / 4, 0), tr[3], {studs = true})
	end
	m.Parent = parent
end

-- v4 new: mangrove. 5 arched roots (collide) meet at a knot 9 studs up; trunk above; flat canopy
local function mangroveTree(parent, i, x, z, gy, t, yaw)
	local rng = Random.new(8000 + i)
	local m = Instance.new("Model")
	m.Name = "Mangrove_" .. i
	local base = CFrame.new(x, gy, z) * CFrame.Angles(0, math.rad(yaw), 0)
	local knot = 8 + 3 * t
	for r = 1, 5 do
		local a = r * 2 * math.pi / 5 + rng:NextNumber(-0.25, 0.25)
		local reach = rng:NextNumber(7, 10)
		local len = math.sqrt(reach * reach + knot * knot)
		local tilt = math.atan2(reach, knot)
		part(m, "Root", Vector3.new(1.6, len, 1.6), base * CFrame.Angles(0, a, 0) * CFrame.new(0, knot / 2, reach / 2) * CFrame.Angles(tilt, 0, 0),
			C.mangrove, {collide = true, studs = true})
	end
	local th = 10 + 6 * t
	part(m, "Trunk1", Vector3.new(3, th + 0.6, 3), base * CFrame.new(0, knot + th / 2, 0), C.mangrove, {collide = true, studs = true})
	local cy = knot + th
	local spin = CFrame.Angles(0, rng:NextNumber(0, 1.5), 0)
	part(m, "Canopy", Vector3.new(24, 5, 24), base * CFrame.new(0, cy + 1, 0) * spin, C.mangroveLeaf, {studs = true})
	part(m, "Canopy2", Vector3.new(15, 4, 15), base * CFrame.new(rng:NextNumber(-2, 2), cy + 5, rng:NextNumber(-2, 2)) * spin, C.leafDark, {studs = true})
	for v = 1, 3 do
		local a = rng:NextNumber(0, 2 * math.pi)
		local len = rng:NextNumber(5, 9)
		part(m, "Vine", Vector3.new(0.5, len, 0.5), base * CFrame.new(math.cos(a) * 10, cy - 1.5 - len / 2, math.sin(a) * 10), C.leafDark)
	end
	m.Parent = parent
end

-- DATA.trees: {kind (1 jungle, 4 coconut palm, 5 redwood, 6 mangrove), index, x, z, shape t, yaw}
if STAGE == "trees" then
	local folder = build.Trees
	local made = {0, 0, 0, 0, 0}
	local slot = {[1] = 1, [4] = 2, [5] = 3, [6] = 4, [2] = 5} -- 1.1: + pine
	for n, t in ipairs(DATA.trees) do
		local kind, idx, x, z = t[1], t[2], t[3], t[4]
		local gy = groundAt(x, z)
		if kind == 1 then jungleTree(folder, idx, x, z, gy)
		elseif kind == 4 then coconutPalm(folder, idx, x, z, gy, t[5] or 0, t[6] or 0)
		elseif kind == 5 then redwoodTree(folder, idx, x, z, gy, t[5] or 0, t[6] or 0)
		elseif kind == 6 then mangroveTree(folder, idx, x, z, gy, t[5] or 0, t[6] or 0)
		elseif kind == 2 then pineTree(folder, idx, x, z, gy) -- 1.1
		else return ("trees refused: unknown kind %s"):format(tostring(kind)) end
		made[slot[kind]] += 1
		if n % 10 == 0 then task.wait() end
	end
	for k, a in ipairs({"IslandJungleTrees", "IslandPalms", "IslandRedwoods", "IslandMangroves", "IslandPines"}) do
		build:SetAttribute(a, (build:GetAttribute(a) or 0) + made[k])
	end
	build:SetAttribute("IslandTrees", #folder:GetChildren())
	stage("trees")
	return ("trees chunk %s: jungle %d, palm %d, redwood %d, mangrove %d (folder now %d trees, %d parts) hash %d"):format(DATA.chunk,
		made[1], made[2], made[3], made[4], #folder:GetChildren(), countParts(folder), dataHash(DATA.trees))
end

--@section grass
---------------------------------------------------------------- tall grass (island 1.1 blades, radius DATA.radius)
-- DATA.patches: {index, field, x, z}
if STAGE == "grass" then
	local folder = build.TallGrass
	local RADIUS, STEP = DATA.radius, 3
	local blades = 0
	for _, pt in ipairs(DATA.patches) do
		local idx, field, cx, cz = pt[1], pt[2], pt[3], pt[4]
		local rng = Random.new(1000 + idx)
		local m = Instance.new("Model")
		m.Name = "TallGrass_" .. idx
		m:SetAttribute("DinoBush", true)
		m:SetAttribute("DinoTallGrass", true)
		m:SetAttribute("TallGrassField", field)
		m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		for gx = -RADIUS, RADIUS, STEP do
			for gz = -RADIUS, RADIUS, STEP do
				local x = gx + rng:NextNumber(-1.2, 1.2)
				local z = gz + rng:NextNumber(-1.2, 1.2)
				local edge = RADIUS - rng:NextNumber(0, 3)
				if x * x + z * z <= edge * edge then
					local h = rng:NextNumber(17, 23)
					local gy = groundAt(cx + x, cz + z)
					local cf = CFrame.new(cx + x, gy, cz + z)
						* CFrame.Angles(0, rng:NextNumber(0, math.pi), 0)
						* CFrame.Angles(math.rad(rng:NextNumber(-9, 9)), 0, math.rad(rng:NextNumber(-9, 9)))
						* CFrame.new(0, h / 2, 0)
					part(m, "Blade", Vector3.new(rng:NextNumber(0.9, 1.4), h, 0.45), cf, C.blades[rng:NextInteger(1, #C.blades)])
					blades += 1
				end
			end
		end
		m.Parent = folder
		task.wait()
	end
	build:SetAttribute("IslandTallGrassPatches", #folder:GetChildren())
	build:SetAttribute("IslandTallGrassFields", DATA.fields)
	stage("grass")
	return ("grass: %d patches in %d fields, %d blades hash %d"):format(#folder:GetChildren(), DATA.fields, blades, dataHash(DATA.patches))
end

--@section finish
---------------------------------------------------------------- finish
if STAGE == "finish" then
	-- check the build against the generator's manifest
	local e = DATA.expect
	local got = {
		ground = build:GetAttribute("IslandGroundBlocks"), wade = build:GetAttribute("IslandWadeBlocks"),
		spires = build:GetAttribute("IslandIceSpires"), logs = build:GetAttribute("IslandLogs"), -- 1.1
		boulders = build:GetAttribute("IslandBoulders"), trees = #build.Trees:GetChildren(), patches = #build.TallGrass:GetChildren(),
		spawns = #build.BotSpawns:GetChildren(), seabed = build:GetAttribute("IslandSeabedBlocks"), -- v1.1: seabed
	}
	local bad = {}
	for k, v in pairs(e) do
		if got[k] ~= v then table.insert(bad, ("%s %s~=%s"):format(k, tostring(got[k]), tostring(v))) end
	end
	if #bad > 0 then return "finish refused, build incomplete: " .. table.concat(bad, ", ") end
	-- back up the current island (not deleted)
	local backup = ServerStorage:FindFirstChild("DinoArcade_TestAreaBackup")
	if not backup then
		backup = Instance.new("Folder")
		backup.Name = "DinoArcade_TestAreaBackup"
		backup.Parent = ServerStorage
	end
	local old = workspace:FindFirstChild("DinoIsland")
	local oldName = "none"
	if old then
		oldName = "DinoIsland_v" .. tostring(old:GetAttribute("IslandVersion") or "?")
		old.Name = oldName
		old.Parent = backup
	end
	build.Name = "DinoIsland"
	build:SetAttribute("IslandVersion", ISLAND_VERSION)
	build:SetAttribute("IslandHalfSize", 940)
	build:SetAttribute("IslandWanderLimit", 920)
	build:SetAttribute("IslandParts", countParts(build))
	game:GetService("ReplicatedStorage"):SetAttribute("IslandMapVersion", ISLAND_VERSION) -- v4: EggLoader / PracticeLobby
	stage("done")
	local spawn = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	local sp = build:GetAttribute("IslandSpawnPos")
	if spawn and sp then spawn.CFrame = CFrame.new(sp.X, sp.Y + spawn.Size.Y / 2, sp.Z) end
	return ("DinoIsland %s installed: %d parts; old island -> ServerStorage.DinoArcade_TestAreaBackup.%s; spawn %s")
		:format(ISLAND_VERSION, build:GetAttribute("IslandParts"), oldName, spawn and tostring(spawn.Position) or "none")
end

--@section tail
return "unknown STAGE " .. tostring(STAGE)
