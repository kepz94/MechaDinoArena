-- payload 11_rocks (island_v4_generator 1.0 -> DinoIsland 4.0); generated, do not edit
local STAGE, DATA = "rocks", {boulders={{452.8,162,6.1,4.8,8.8,24.7,0,1},{271.7,822.1,8.2,6.7,8.2,62.3,1,0},{359,600.6,9.1,3.7,9.8,68.6,1,0},{176.5,172.9,10.4,3,5.2,41.6,1,1},{285.6,452.9,8.7,3.4,7.8,15.7,0,0},{39.6,553.6,7.7,4.7,9.8,20.4,0,1},{470.8,716.7,5.6,5.2,8.2,0.7,0,0},{161.9,557.4,7.2,4.2,6.6,78.9,1,1},{29.1,394.2,7.6,5.2,9,21.3,1,1},{34.6,780,9.1,6.7,9.6,36.7,0,0},{137.7,792,10.9,5.5,7.3,4.9,1,0},{151.9,275.3,10.2,6,7,63.6,0,0},{526.6,223.8,7.4,3.2,8.2,72.1,0,0},{233.4,636.5,8.3,4,8.5,47.9,0,1},{451.1,439.9,9.9,6.1,5.1,28.4,1,0},{166,700.7,11,4.5,5.5,34.4,0,0},{77.4,684.5,10.6,6.6,6.5,66.2,1,0},{628.6,451.3,11.4,5,5,31.3,1,0},{474.1,556.6,8.9,4.2,7.6,23.5,0,1},{419.1,256.2,5.7,6,7.9,16.2,1,0},{146.1,421.8,7.2,4.1,7.8,30.6,1,1},{464,348.2,10.3,6.6,5.4,37.8,0,0},{70.3,186,9,4,9,18.6,1,0},{740.6,394.7,9.3,6.5,8.4,8,1,0},{43.7,272.7,11.1,3.9,6.5,10.5,0,1},{312.1,220.6,6.8,6,5.6,71.8,0,0},{370.8,743.9,7.9,6.3,6.3,72.2,1,0},{327.9,343.8,7.5,6.3,6.6,18.2,1,1},{611.1,338,10.4,3.2,5.9,32.4,1,1},{761.4,245.1,11.5,5.6,5.9,27.9,1,1},{539.8,422,8.6,3.7,7,9.7,1,0},{373.7,501,6.1,4,8.3,7.3,0,0},{191.3,876.8,9,5.3,6.8,89.8,1,0},{538.8,655.7,9.2,4.4,8.5,70.6,0,1},{860.2,280.8,8.9,5.2,9.4,62.5,1,0},{675.1,535.6,5.4,5.6,8.9,46.2,0,0},{282.9,712.2,5.7,3.9,9.3,66.3,0,0},{633.6,-586,9.3,7,8.7,86.4,0,0},{-344.4,491.6,9.3,3.2,8.7,33.9,1,0},{541.1,-193.3,7.9,5.8,9.7,38.2,0,0},{-234.3,809.2,9.6,4.4,6.4,63,1,0},{868.7,238.5,5.4,3.1,8.2,89,0,1},{-558.7,652.6,10.3,6.4,9.7,85.2,1,1},{782.7,-349.6,5.1,3.8,7.2,88.5,1,0},{-237.2,223.5,5.2,3.9,7.2,19.6,1,1},{343.4,59.6,5.7,3.8,9.1,11.4,0,1},{-795,386.3,8.6,6.9,7.6,82.2,1,1},{642.1,65.1,11.3,7,7.7,73.9,1,1},{232.1,-160.4,10.5,6,9.3,5.7,0,0},{-482.1,293.7,5.6,3.4,9.1,13.6,1,1},{-2.7,734.7,10,6.8,7.7,44.9,1,1},{884,-36.8,5.5,6.6,8.1,84.4,0,0},{464.6,-414.1,10.5,5.9,8.9,27.3,1,1},{-99.7,433.8,5.6,4.1,5.9,2.3,1,0}},spires={{-199.8,-331,25.7,355},{-254.6,-500.5,23.3,317},{-133.9,-521.8,37,85},{162.7,-596.3,21.1,209},{-335.5,-663,30.7,69},{-31.5,-656.3,23,8},{167.3,-325.7,33.4,286},{75,-478.8,37.1,11},{-209.9,-731.1,33.4,298},{57,-784.1,21.9,205},{-220,-861,23.7,194},{300.7,-674,26.3,277},{-93.5,-259.2,30.4,277},{331.2,-509.4,39.7,253},{163.9,-840.3,28.2,185},{61.3,-259.9,37.4,126},{213,-473,35.2,64},{-18.2,-882,26.6,76},{466.1,-670.1,39.8,188},{-405.5,-779.3,44.1,244},{-456.8,-662,36.7,75},{-43.1,-438.5,25.9,228},{294.2,-797.4,30.3,75},{-94.3,-768.3,20.6,135},{158.9,-716.4,30.4,345}}}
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
	build:SetAttribute("IslandBoulders", #DATA.boulders)
	build:SetAttribute("IslandIceSpires", #(DATA.spires or {}))
	stage("rocks")
	return ("rocks: %d boulders, %d ice spires (%d parts) hash %d"):format(#DATA.boulders, #(DATA.spires or {}), countParts(folder), dataHash(DATA.boulders))
end

return "unknown STAGE " .. tostring(STAGE)
