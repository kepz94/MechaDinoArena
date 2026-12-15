-- payload 10_water (island_v4_generator 1.0 -> DinoIsland 4.0); generated, do not edit
local STAGE, DATA = "water", {wade={91,17,3,2,90,18,1,5,94,18,1,1,27,19,1,5,89,19,1,12,91,19,2,1,26,20,1,3,88,20,1,16,91,20,1,1,25,21,1,1,28,21,1,4,29,22,2,3,31,23,3,3,87,23,1,16,34,24,3,3,30,25,1,1,37,25,2,3,33,26,1,1,39,26,2,3,27,27,1,2,36,27,1,1,41,27,2,3,21,28,1,4,28,28,2,1,43,28,1,5,22,29,1,2,28,29,1,1,32,29,1,4,40,29,1,1,44,29,1,6,20,30,1,2,33,30,3,2,42,30,1,1,45,30,1,9,36,31,1,1,86,31,1,9,33,32,1,1,46,32,1,12,47,35,1,11,85,36,1,6,20,38,1,13,30,38,1,20,84,38,1,5,17,39,3,9,29,39,1,19,31,39,1,19,48,39,1,9,83,39,1,4,28,40,1,13,82,40,1,4,16,41,1,8,21,41,2,6,32,41,1,19,81,41,1,4,15,42,1,7,23,42,1,2,27,42,1,3,33,42,6,4,42,42,1,5,80,42,1,3,49,43,1,7,78,43,2,3,39,44,3,2,43,44,1,3,77,44,1,4,14,45,1,4,75,45,2,3,27,46,1,6,33,46,5,1,40,46,2,1,50,46,1,5,74,46,1,4,78,46,1,1,21,47,1,4,33,47,4,1,51,47,1,5,73,47,1,4,19,48,1,2,34,48,2,1,52,48,1,5,72,48,1,5,75,48,1,1,22,49,2,2,33,49,1,5,43,49,3,2,71,49,1,5,42,50,1,1,46,50,1,4,53,50,1,4,70,50,1,5,23,51,1,1,44,51,2,1,54,51,2,4,25,52,1,2,45,52,1,1,47,52,1,11,56,52,1,4,69,52,1,2,12,53,1,4,48,53,1,5,57,53,1,2,13,54,1,2,28,54,1,5,49,54,1,4,50,55,1,2,55,55,1,1,51,56,1,1,11,57,1,2,25,57,3,1,33,57,1,6,19,58,3,15,27,58,1,1,34,58,2,11,17,59,2,9,22,59,1,13,36,59,1,9,46,59,1,5,13,60,4,1,37,60,1,4,45,60,1,4,13,61,2,1,16,61,1,1,44,61,1,3,12,62,2,3,23,62,1,5,14,63,1,5,16,63,1,5,24,63,4,2,15,64,1,4,28,64,1,8,33,64,1,7,13,65,1,2,24,65,1,1,26,65,2,2,47,66,6,3,27,67,1,1,43,67,4,3,53,67,1,1,74,67,2,3,18,68,1,4,29,68,1,4,32,68,1,4,41,68,2,3,76,68,2,3,30,69,2,3,34,69,1,1,40,69,1,4,78,69,4,3,23,70,1,1,38,70,2,3,43,70,1,1,82,70,16,3,37,71,1,4,41,71,1,1,98,71,2,3,36,72,1,4,100,72,2,3,27,73,1,1,35,73,1,4,38,73,1,1,102,73,1,4,34,74,1,4,99,74,1,1,103,74,1,4,8,75,10,3,32,75,2,3,62,75,3,11,101,75,1,1,104,75,1,5,18,76,3,3,31,76,1,3,105,76,1,5,21,77,10,3,106,77,1,5,8,78,1,1,17,78,1,1,32,78,1,1,107,79,1,4,108,80,1,4,109,81,1,4,110,82,2,3,119,82,1,1,112,83,7,2,111,85,7,1,61,86,3,3,60,89,3,2,59,91,3,2,58,93,3,2,57,94,1,15,58,95,2,2,56,96,1,11,58,97,1,3,55,100,1,3,58,103,1,8,59,106,1,7,60,108,1,7,61,110,1,8,62,112,1,10,63,114,1,8,64,118,1,2,61,120,1,2}}
local ServerStorage = game:GetService("ServerStorage")
local INSTALL_VERSION = "1.0"
local ISLAND_VERSION = "4.0"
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
	iceDark = Color3.fromHex("BFDDEB"),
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
