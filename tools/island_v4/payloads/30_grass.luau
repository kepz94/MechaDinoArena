-- payload 30_grass (island_v4_generator 1.0 -> DinoIsland 4.0); generated, do not edit
local STAGE, DATA = "grass", {radius=15,fields=9,patches={{1,1,-402.5,324.6},{2,1,-406.6,350.1},{3,1,-425.6,332.7},{4,1,-378.8,336.5},{5,1,-407,300.3},{6,1,-387.8,369.9},{7,2,-382,664.3},{8,2,-394,635.7},{9,2,-425.6,655},{10,2,-412.9,680.8},{11,2,-404.7,613.8},{12,2,-432.1,630.9},{13,3,-712.6,357.2},{14,3,-721.8,382.9},{15,3,-693.6,383.7},{16,3,-736.5,349},{17,3,-712.3,328.6},{18,3,-687.2,333.8},{19,4,-386.2,-431.3},{20,4,-415.3,-418.1},{21,4,-383.5,-386.7},{22,4,-418.9,-392.6},{23,4,-355.2,-412.9},{24,4,-400,-453.2},{25,5,-636.2,-451.5},{26,5,-663,-445.2},{27,5,-631.4,-424.2},{28,5,-607.2,-449.9},{29,5,-657.8,-478.5},{30,5,-615.3,-476.1},{31,6,556.8,-127.7},{32,6,580.8,-100.6},{33,6,557.2,-93.9},{34,6,595.4,-122.2},{35,6,533.5,-114.7},{36,6,574.8,-157.2},{37,7,737.8,5.1},{38,7,767.4,7.3},{39,7,737.6,39.7},{40,7,753,-21.4},{41,7,781.8,29.9},{42,7,710.4,40},{43,8,412.4,314.6},{44,8,396.3,336.3},{45,8,424.7,335.4},{46,8,388.1,295.7},{47,8,423.6,287},{48,8,447,319.3},{49,9,291.9,524.9},{50,9,321.6,554.2},{51,9,282.2,549.1},{52,9,331.3,524.1},{53,9,311.9,505.4},{54,9,267.3,518.7}}}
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

return "unknown STAGE " .. tostring(STAGE)
