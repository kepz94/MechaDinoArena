-- payload 10_water (island_v4_generator 1.1 -> DinoIsland 4.1); generated, do not edit
local STAGE, DATA = "water", {wade={86,16,1,16,38,17,3,3,85,17,1,3,37,18,1,1,41,18,2,3,43,19,1,7,87,20,1,11,42,21,1,8,44,21,1,3,88,24,1,5,28,26,2,3,41,26,1,5,27,27,1,2,30,27,2,2,40,28,1,5,28,29,1,1,32,29,1,4,34,29,3,1,85,29,1,4,33,30,3,2,39,30,1,11,84,30,1,4,83,31,1,15,33,32,1,1,82,32,1,15,38,33,1,6,81,34,1,14,20,38,1,13,30,38,1,20,19,39,1,11,29,39,1,19,31,39,1,19,40,39,1,2,18,40,1,8,28,40,1,13,41,40,1,2,21,41,2,6,32,41,1,19,42,41,3,1,17,42,1,6,23,42,1,2,27,42,1,3,33,42,4,3,43,42,4,1,16,43,1,5,37,43,2,3,45,43,3,1,39,44,2,2,46,44,3,1,80,44,1,5,15,45,1,2,33,45,3,3,41,45,2,2,47,45,3,1,79,45,1,7,27,46,1,6,37,46,1,1,40,46,1,1,43,46,1,1,48,46,2,1,78,46,1,6,14,47,1,1,21,47,1,4,36,47,1,1,49,47,2,2,34,48,2,1,51,48,1,4,77,48,1,4,22,49,2,2,33,49,1,5,43,49,4,2,50,49,1,1,42,50,1,1,52,50,1,3,74,50,3,3,23,51,1,1,44,51,4,1,53,51,2,3,72,51,2,3,25,52,1,2,45,52,1,1,55,52,1,3,71,52,1,3,11,53,2,4,47,53,2,5,56,53,2,2,70,53,1,2,74,53,1,1,13,54,1,2,28,54,1,5,49,54,1,4,72,54,1,1,50,55,1,2,56,55,1,1,51,56,2,1,11,57,1,2,25,57,3,1,33,57,1,6,10,58,1,1,19,58,3,1,27,58,1,1,34,58,2,10,47,58,1,1,20,59,3,9,36,59,1,11,13,60,2,2,37,60,1,4,45,60,2,4,44,61,1,4,47,61,1,4,12,62,2,3,19,62,1,8,23,62,1,5,14,63,1,5,16,63,3,5,24,63,4,2,48,63,3,1,15,64,1,4,28,64,1,2,33,64,1,4,46,64,1,2,51,64,1,1,13,65,1,2,24,65,1,1,26,65,2,1,43,66,1,1,52,67,1,2,18,68,1,3,20,68,1,1,35,68,1,1,37,68,1,2,50,68,2,2,53,68,1,1,74,68,1,3,87,68,8,3,25,69,6,3,48,69,2,2,75,69,2,3,84,69,3,3,95,69,2,4,23,70,2,4,31,70,2,3,47,70,1,3,77,70,7,3,97,70,1,4,22,71,1,4,33,71,1,3,46,71,1,3,48,71,1,1,87,71,1,1,94,71,1,1,98,71,2,3,103,71,6,2,21,72,1,4,25,72,1,1,30,72,1,1,34,72,2,3,45,72,1,3,76,72,1,1,84,72,1,1,100,72,3,2,109,72,2,3,10,73,6,3,19,73,2,4,32,73,1,1,36,73,2,3,44,73,1,3,80,73,1,1,103,73,3,1,108,73,1,1,16,74,3,3,23,74,1,1,38,74,3,3,42,74,2,2,111,74,1,6,28,75,1,1,41,75,1,2,63,75,3,3,110,75,1,2,10,76,1,1,15,76,1,1,42,76,1,1,112,76,1,12,62,77,1,14,63,78,2,3,61,79,1,14,113,80,1,12,63,81,1,2,60,82,1,12,114,89,1,3,59,91,1,4,58,93,1,3,57,94,1,3,55,95,2,2,54,96,1,3,53,97,1,3,55,97,1,1,52,98,1,6,51,100,1,1,53,102,1,3,54,104,1,3,55,105,1,2,56,106,1,3,57,107,1,2,58,108,1,2,59,109,1,2,60,110,2,2,62,111,1,3,61,112,1,1,63,112,1,8,64,114,1,4,62,118,1,4,61,120,1,2}}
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

local groundParams = RaycastParams.new()
groundParams.FilterType = Enum.RaycastFilterType.Include
local function groundAt(x, z)
	local hit = workspace:Raycast(Vector3.new(x, 120, z), Vector3.new(0, -200, 0), groundParams)
	return hit and hit.Position.Y or 0
end

local function stage(name)
	build:SetAttribute("IslandBuildStage", name)
end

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

if not build then return "no " .. BUILD .. " (run the 00_begin payload first)" end
groundParams.FilterDescendantsInstances = {build.Ground}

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

return "unknown STAGE " .. tostring(STAGE)
