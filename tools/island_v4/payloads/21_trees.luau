-- payload 21_trees (island_v4_generator 1.0 -> DinoIsland 4.0); generated, do not edit
local STAGE, DATA = "trees", {chunk="2/2",trees={{1,91,-225.4,640.9,0.7,114},{1,92,-374.2,696.8,0.7,128},{1,93,-214.4,854.5,0.5,102},{1,94,-293.2,767,0.8,351},{1,95,-764.3,297.5,0.8,238},{1,96,-10.5,684.1,0.5,169},{1,97,-396.7,197.5,0.2,192},{1,98,-66.2,846.7,0.4,249},{1,99,-55,184,0.3,360},{1,100,-64.4,380.8,0.7,63},{1,101,-129.4,711.7,0.9,106},{1,102,-507.2,447.8,0.7,230},{6,1,-832.3,-122.3,0.8,194},{6,2,-847,270.2,0.4,163},{6,3,-748.9,-235.6,0.6,55},{6,4,-620.1,-79.3,0.9,317},{6,5,-706.4,33.1,0.7,89},{6,6,-228.8,-171.1,0.9,227},{6,7,-604.1,-512.2,0.8,242},{6,8,-636.2,-221.6,0.5,176},{6,9,-592,172.5,0.7,10},{6,10,-492,-279.9,0.8,306},{6,11,-328.9,-354.1,0.6,338},{6,12,-495.9,-71.3,0.7,340},{6,13,-355.8,-263.3,0.5,20},{6,14,-695.8,-551.4,0.6,254},{6,15,-795.7,68.4,1,112},{6,16,-561.8,31.1,0.2,269},{6,17,-446.7,-147.2,0.9,129},{6,18,-814.8,159,0.2,98},{6,19,-457.4,12.7,0.9,249},{6,20,-489.2,-438,0.2,30},{6,21,-638.8,97.5,0.7,196},{6,22,-245.3,-62.6,0.2,276},{6,23,-722,-326.3,0.4,243},{6,24,-763,-428.7,0.1,78},{6,25,-146.2,-90.9,0,333},{6,26,-766,-29.7,0.4,168},{6,27,-351.4,-464.6,0.4,155},{6,28,-541.5,-352.9,0.4,336},{6,29,-432.4,-504.5,0.5,334},{6,30,-639.9,-388.7,0.2,208},{6,31,-632.2,-634.7,0.7,232},{6,32,-530.2,-202.1,0.7,229},{6,33,-317.8,15.3,0.4,168},{6,34,-701.2,161.9,0.3,210},{6,35,-498.5,143.8,0.3,47},{6,36,-527,-705.1,0.8,325},{6,37,-741.9,-115.4,0.4,338},{6,38,-515.4,-574.5,0.6,116},{6,39,-315.9,-177.6,0.3,348},{6,40,-853,-10.7,0.1,26},{6,41,-180.2,8.9,0.4,336},{6,42,-681.2,-465.3,0.9,35},{6,43,-420.3,-342,0.9,358},{6,44,-383.9,-51.2,0.9,186},{4,1,924.4,-50.7,0.5,-112},{4,2,-569.5,-707.4,0.6,20},{4,3,-797,-412.6,0.7,77},{4,4,370.5,805.4,0.5,-159},{4,5,-822.8,-303.5,0.7,88},{4,6,890.4,-195.7,0.9,-89},{4,7,615.2,-646.2,0.5,-23},{4,8,774.9,-447.9,0.4,-92},{4,9,909.3,175.8,0.8,-74},{4,10,-288.7,872.6,0,176},{4,11,119.1,-909.7,0.9,-31},{4,12,-119.7,922.8,0.1,148},{4,13,-891.7,2.7,0.8,124},{4,14,733.1,831.5,0.8,-144},{4,15,-419.5,817.9,0.4,164},{4,16,-888.9,166.8,0.4,72},{4,17,-648.9,-655,0.6,63},{4,18,350.3,-820.1,0.5,-28},{4,19,569.8,682.1,0.5,-173},{4,20,-765.9,494.4,0.3,148},{4,21,-119.9,-919.8,0.9,-16},{4,22,741.9,500.6,0.6,-94},{4,23,811.3,718.2,0,-150},{4,24,-685.2,598.6,0.3,104},{4,25,848.9,-276,0.6,-75},{4,26,242.9,-865.3,0.7,-25},{4,27,847,391.9,0.7,-80},{4,28,226.6,884.3,0,-159},{4,29,17.6,-916.1,1,-7},{4,30,-718.2,-575.2,0.2,20},{4,31,-859.4,318.8,0.5,142},{4,32,-227.8,-897.5,0.6,29},{4,33,714,622.6,0.2,-126},{4,34,-454.2,-797.1,0,21},{4,35,-315.4,-876.6,0.5,14},{4,36,658.6,736.5,0.4,-133},{4,37,-607.3,689.8,0.6,136},{4,38,512.8,-706.2,0.6,-7},{4,39,702,-561.4,0.3,-21},{4,40,467.4,753.7,0,-121},{4,41,-803.2,405.9,0.2,112},{4,42,887.1,263.5,0.8,-118},{4,43,-871.8,-180.3,0.2,109},{4,44,856.2,815.5,0.8,-99},{4,45,-521.9,777.7,0.3,146},{4,46,1.4,923.8,0.9,-160},{4,47,816,-361,1,-59},{4,48,420,-758.1,0.3,-18},{4,49,913.1,74.2,0.8,-103}}}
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

if STAGE == "trees" then
	local folder = build.Trees
	local made = {0, 0, 0, 0}
	local slot = {[1] = 1, [4] = 2, [5] = 3, [6] = 4}
	for n, t in ipairs(DATA.trees) do
		local kind, idx, x, z = t[1], t[2], t[3], t[4]
		local gy = groundAt(x, z)
		if kind == 1 then jungleTree(folder, idx, x, z, gy)
		elseif kind == 4 then coconutPalm(folder, idx, x, z, gy, t[5] or 0, t[6] or 0)
		elseif kind == 5 then redwoodTree(folder, idx, x, z, gy, t[5] or 0, t[6] or 0)
		elseif kind == 6 then mangroveTree(folder, idx, x, z, gy, t[5] or 0, t[6] or 0)
		else return ("trees refused: unknown kind %s"):format(tostring(kind)) end
		made[slot[kind]] += 1
		if n % 10 == 0 then task.wait() end
	end
	for k, a in ipairs({"IslandJungleTrees", "IslandPalms", "IslandRedwoods", "IslandMangroves"}) do
		build:SetAttribute(a, (build:GetAttribute(a) or 0) + made[k])
	end
	build:SetAttribute("IslandTrees", #folder:GetChildren())
	stage("trees")
	return ("trees chunk %s: jungle %d, palm %d, redwood %d, mangrove %d (folder now %d trees, %d parts) hash %d"):format(DATA.chunk,
		made[1], made[2], made[3], made[4], #folder:GetChildren(), countParts(folder), dataHash(DATA.trees))
end

return "unknown STAGE " .. tostring(STAGE)
