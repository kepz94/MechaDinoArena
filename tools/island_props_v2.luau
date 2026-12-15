-- island_props_v2 v1.0 (Mecha Dino Arena) — upgraded part models for Island 4.x (Kepu 2026-12-15 16:12 "Better models", pick
-- "Upgraded part models": built from round parts, cylinders and wedges like the dinos; no uploads).
-- Same game contract as island_v4_install 1.1: trees are Models with collidable "Trunk*" / "Root" parts (BotServer / ShakeOff /
-- climb scripts read those names), foliage is non-collidable; rocks, ice and logs are BaseParts that collide; understory
-- (ferns, shrubs) is decoration only: CanCollide / CanQuery / CanTouch false so no script, ray or bot sees it.
-- Every builder: fn(parent, idx, cf, t, rng) -> Model / parts. cf = ground position + yaw; t 0..1 (size / age; > 1 for landmarks).
-- Practice notes (gamedeveloper.com "Art tips for building forests"): small plants at the base of big ones, trunks that read
-- as grown (taper, lean, buttress roots), foliage in clumps of different sizes, dead wood, rocks in clusters.
-- This file is pasted into the installer's trees / rocks stages (island_v4_install 1.2) and into the Studio sample run.
local P = {}

local H = function(n) return Color3.fromHex(n) end
P.C = {
	bark = H("6B4A2E"), barkDark = H("553A23"), barkLight = H("80593A"),
	redBark = H("8A4B2E"), redBarkDark = H("6E3A22"), redBarkLight = H("A0603C"),
	leaf = H("3E8E3A"), leafDark = H("2F7A30"), leafLight = H("58A845"), leafYellow = H("7DB83E"),
	needle = H("2E6B3E"), needleDark = H("24573A"), needleLight = H("3F7F4A"),
	mangBark = H("6B5A3E"), mangLeaf = H("4E7A3A"), mangLeafDark = H("3F6630"),
	palmTrunk = H("B08A5A"), palmRing = H("8F6D43"), frond = H("4FA83C"), frondDark = H("3D8F2F"), coconut = H("5A3D22"),
	snow = H("F4F8FB"), ice = H("D6EEF8"), iceDeep = H("A9D6EC"), iceGlow = H("EAF8FF"),
	rock = H("8A8D91"), rockDark = H("6E7175"), rockLight = H("A3A6AA"), moss = H("5E8B45"),
	mesaRock = H("B0623A"), mesaRockDark = H("944F2E"),
	fern = H("4C9A3C"), fernDark = H("3B8030"), shrub = H("4A8F3A"), flower = H("E8C84A"), flowerPink = H("E07FA0"),
	stumpTop = H("C9A374"),
}
local C = P.C

-- one part; shape "Block" / "Ball" / "Blob" (ellipsoid) / "Cylinder" / "Wedge" / "Corner"; opts.collide, opts.decor (no collide / query / touch),
-- opts.mat (Enum.Material), opts.alpha, opts.studs
function P.part(parent, name, shape, size, cf, color, opts)
	opts = opts or {}
	local p
	if shape == "Wedge" then p = Instance.new("WedgePart")
	elseif shape == "Corner" then p = Instance.new("CornerWedgePart")
	else
		p = Instance.new("Part")
		if shape == "Ball" then p.Shape = Enum.PartType.Ball elseif shape == "Cylinder" then p.Shape = Enum.PartType.Cylinder end
		if shape == "Blob" then -- an ellipsoid: a Ball part is always round, so a block with a sphere mesh fills its box
			local sm = Instance.new("SpecialMesh")
			sm.MeshType = Enum.MeshType.Sphere
			sm.Parent = p
		end
	end
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = opts.mat or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = opts.collide == true and not opts.decor
	p.CanQuery = not opts.decor
	p.CanTouch = false
	p.CastShadow = opts.shadow ~= false
	if opts.alpha then p.Transparency = opts.alpha end
	local s = opts.studs and Enum.SurfaceType.Studs or Enum.SurfaceType.Smooth
	p.TopSurface, p.BottomSurface = s, Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
local part = P.part
local UP = CFrame.Angles(0, 0, math.rad(90)) -- a Cylinder's axis is X: this turns it upright

-- a tapered, gently curving trunk of upright cylinders; returns the top CFrame and the list of segment CFrames
local function trunk(m, base, segs, rng, colorA, colorB, lean, name)
	local cf = base
	local joints = {}
	for k, s in ipairs(segs) do -- s = {diameter, height}
		cf = cf * CFrame.Angles(math.rad(rng:NextNumber(-lean, lean)), 0, math.rad(rng:NextNumber(-lean, lean)))
		part(m, (name or "Trunk") .. k, "Cylinder", Vector3.new(s[2] + 0.4, s[1], s[1]), cf * CFrame.new(0, s[2] / 2, 0) * UP,
			k % 2 == 1 and colorA or colorB, {collide = true})
		cf = cf * CFrame.new(0, s[2], 0)
		joints[k] = cf
	end
	return cf, joints
end

-- a foliage clump: one big ball + 2..4 smaller balls around it, colours mixed
local function clump(m, at, r, rng, cols, name)
	part(m, name or "Leaves", "Ball", Vector3.new(r * 2, r * 2, r * 2), CFrame.new(at), cols[1])
	for k = 1, rng:NextInteger(2, 4) do
		local a = rng:NextNumber(0, 2 * math.pi)
		local rr = r * rng:NextNumber(0.5, 0.75)
		local off = Vector3.new(math.cos(a) * r * 0.8, rng:NextNumber(-0.3, 0.5) * r, math.sin(a) * r * 0.8)
		part(m, name or "Leaves", "Ball", Vector3.new(rr * 2, rr * 2, rr * 2), CFrame.new(at + off), cols[1 + (k % #cols)])
	end
end

-- flared root wedges around a trunk foot
local function rootFlare(m, base, d, n, rng, color)
	for k = 1, n do
		local a = k * 2 * math.pi / n + rng:NextNumber(-0.3, 0.3)
		local len = d * rng:NextNumber(0.6, 0.9)
		local h = d * rng:NextNumber(0.5, 0.8)
		part(m, "Root", "Wedge", Vector3.new(d * 0.28, h, len), base * CFrame.Angles(0, a, 0) * CFrame.new(0, h / 2 - 0.3, -(d * 0.35 + len / 2))
			* CFrame.Angles(0, math.pi, 0), color, {collide = true})
	end
end

-- a conifer tier: four full-width wedges, tall faces meeting in the middle (reads as a cone from every side)
local function pyramid(m, cf, w, h, colA, colB, name)
	for k = 0, 3 do
		part(m, name or "Leaves", "Wedge", Vector3.new(w, h, w / 2), cf * CFrame.Angles(0, k * math.pi / 2, 0) * CFrame.new(0, h / 2, -w / 4),
			k % 2 == 0 and colA or colB)
	end
end

---------------------------------------------------------------- trees
-- Redwood: straight tall tapered trunk with buttress roots, bare lower trunk, branch stubs, a crown of 4 low-poly cone tiers
function P.redwood(parent, i, base, t, rng)
	local m = Instance.new("Model")
	m.Name = "Redwood_" .. i
	local D, Hh = 8 + 4 * t, 64 + 26 * t
	local n = 4
	local segs = {}
	for k = 1, n do table.insert(segs, {D * (1 - 0.16 * (k - 1)), Hh / n}) end
	local top, joints = trunk(m, base, segs, rng, C.redBark, C.redBarkDark, 1.2)
	rootFlare(m, base, D, 5, rng, C.redBarkDark)
	for k = 2, 3 do -- dead branch stubs low on the trunk
		local a = rng:NextNumber(0, 2 * math.pi)
		part(m, "Branch", "Cylinder", Vector3.new(D * 0.6, D * 0.14, D * 0.14), joints[k] * CFrame.new(0, -Hh / n * 0.4, 0) * CFrame.Angles(0, a, 0)
			* CFrame.new(D * 0.45, 0, 0) * CFrame.Angles(0, 0, math.rad(20)), C.redBarkDark)
	end
	local levels = 4
	for k = 1, levels do
		local u = (k - 1) / (levels - 1)
		local w = D * (3.4 - 2.2 * u)
		local cf = base * CFrame.new(rng:NextNumber(-0.6, 0.6), Hh * (0.42 + 0.17 * (k - 1)), rng:NextNumber(-0.6, 0.6)) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0)
		pyramid(m, cf, w, Hh * 0.3, k % 2 == 1 and C.needle or C.needleDark, C.needleDark)
	end
	m.Parent = parent
	return m
end

-- Broadleaf jungle tree: curving trunk, 3-4 branches each ending in a leaf clump, a big top clump, hanging vines
function P.jungle(parent, i, base, t, rng)
	local m = Instance.new("Model")
	m.Name = "JungleTree_" .. i
	local D = 3.6 + 2 * t
	local top, joints = trunk(m, base, {{D, 9}, {D * 0.85, 8}, {D * 0.7, 7}}, rng, C.bark, C.barkDark, 6)
	rootFlare(m, base, D * 1.4, 4, rng, C.barkDark)
	local cols = {C.leaf, C.leafDark, C.leafLight}
	for b = 1, rng:NextInteger(3, 4) do
		local from = joints[rng:NextInteger(2, 3)]
		local a = b * 2 * math.pi / 4 + rng:NextNumber(-0.4, 0.4)
		local len = rng:NextNumber(8, 12) * (0.8 + 0.4 * t)
		local start = from * CFrame.Angles(0, a, 0) * CFrame.Angles(0, 0, math.rad(rng:NextNumber(45, 62)))
		part(m, "Branch", "Cylinder", Vector3.new(len, D * 0.38, D * 0.38), start * CFrame.new(len / 2, 0, 0), C.barkDark)
		local tip = (start * CFrame.new(len, 0, 0)).Position
		clump(m, tip + Vector3.new(0, 2, 0), rng:NextNumber(5, 7) * (0.85 + 0.3 * t), rng, cols)
	end
	clump(m, top.Position + Vector3.new(0, 3, 0), 8 + 3 * t, rng, cols)
	for v = 1, rng:NextInteger(2, 4) do
		local a = rng:NextNumber(0, 2 * math.pi)
		local len = rng:NextNumber(6, 11)
		part(m, "Vine", "Cylinder", Vector3.new(len, 0.45, 0.45), CFrame.new(top.Position + Vector3.new(math.cos(a) * 8, -len / 2, math.sin(a) * 8)) * UP, C.leafDark,
			{decor = true})
	end
	m.Parent = parent
	return m
end

-- Pine: thin trunk, 3-4 low-poly cone tiers (pyramid()) shrinking upward; snow caps on every tier when snowy
function P.pine(parent, i, base, t, rng, snowy)
	local m = Instance.new("Model")
	m.Name = "Pine_" .. i
	local s = 0.75 + 0.55 * t
	local Hh = 26 * s
	trunk(m, base, {{2.6 * s, Hh * 0.5}, {1.8 * s, Hh * 0.45}}, rng, C.bark, C.barkDark, 1.5)
	local tiers = rng:NextInteger(3, 4)
	for k = 1, tiers do
		local u = (k - 1) / math.max(1, tiers - 1)
		local w = (16 - 9 * u) * s
		local cf = base * CFrame.new(0, Hh * (0.22 + 0.24 * (k - 1)), 0) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0)
		pyramid(m, cf, w, 11 * s, k % 2 == 1 and C.needle or C.needleLight, C.needleDark)
		if snowy then
			pyramid(m, cf * CFrame.new(0, 11 * s * 0.4, 0), w * 0.75, 11 * s * 0.62, C.snow, C.snow, "Snow")
		end
	end
	m.Parent = parent
	return m
end

-- Mangrove: 5-7 arched prop roots (two cylinders each) meeting at a knot, short trunk, wide flat clumped canopy
function P.mangrove(parent, i, base, t, rng)
	local m = Instance.new("Model")
	m.Name = "Mangrove_" .. i
	local knot = 7 + 3 * t
	for r = 1, rng:NextInteger(5, 7) do
		local a = r * 2 * math.pi / 6 + rng:NextNumber(-0.3, 0.3)
		local reach = rng:NextNumber(6, 10) * (0.9 + 0.3 * t)
		local foot = base * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -reach)
		local mid = base * CFrame.Angles(0, a, 0) * CFrame.new(0, knot * 0.75, -reach * 0.55)
		local top = base * CFrame.new(0, knot, 0)
		for _, seg in ipairs({{foot.Position, mid.Position}, {mid.Position, top.Position}}) do
			local p0, p1 = seg[1], seg[2]
			local len = (p1 - p0).Magnitude
			part(m, "Root", "Cylinder", Vector3.new(len + 0.6, 2.2, 2.2), CFrame.lookAt((p0 + p1) / 2, p1) * CFrame.Angles(0, math.rad(90), 0), C.mangBark,
				{collide = true})
		end
	end
	local th = 9 + 5 * t
	trunk(m, base * CFrame.new(0, knot, 0), {{2.8, th * 0.6}, {2.2, th * 0.4}}, rng, C.mangBark, C.mangBark, 4)
	local cy = (base * CFrame.new(0, knot + th, 0)).Position
	local cols = {C.mangLeaf, C.mangLeafDark, C.leafDark}
	for k = 1, 4 do
		local a = k * math.pi / 2 + rng:NextNumber(-0.4, 0.4)
		local d = rng:NextNumber(8, 12)
		local r = rng:NextNumber(7, 9)
		part(m, "Leaves", "Blob", Vector3.new(r * 2.4, r * 1.2, r * 2.4), CFrame.new(cy + Vector3.new(math.cos(a) * d, rng:NextNumber(-1, 1), math.sin(a) * d)),
			cols[1 + (k % 3)])
	end
	part(m, "Leaves", "Blob", Vector3.new(24, 9, 24), CFrame.new(cy + Vector3.new(0, 2, 0)), C.mangLeaf)
	m.Parent = parent
	return m
end

-- Coconut palm: ringed curving trunk of cylinders, 8 drooping fronds of two wedges each, coconuts
function P.palm(parent, i, base, t, rng, leanYaw)
	local m = Instance.new("Model")
	m.Name = "CoconutPalm_" .. i
	local segs = 8 + math.floor(t * 3 + 0.5)
	local cf = base * CFrame.Angles(0, math.rad((leanYaw or 0) + rng:NextNumber(-10, 10)), 0)
	local bend = 1.4 + 3.4 * t
	for k = 1, segs do
		cf = cf * CFrame.Angles(math.rad(-(bend * (0.4 + 0.12 * k))), 0, 0)
		local w = (3.8 - 2 * t) * (1 - 0.45 * (k - 1) / segs)
		part(m, "Trunk", "Cylinder", Vector3.new(4.6, w, w), cf * CFrame.new(0, 2.3, 0) * UP, k % 2 == 0 and C.palmRing or C.palmTrunk, {collide = true})
		cf = cf * CFrame.new(0, 4.3, 0)
	end
	local crown = CFrame.new(cf.Position) * CFrame.Angles(0, rng:NextNumber(0, 2 * math.pi), 0)
	part(m, "Crown", "Ball", Vector3.new(3.4, 3.4, 3.4), crown, C.palmRing)
	for f = 1, 8 do
		local fy = (f / 8) * 2 * math.pi + rng:NextNumber(-0.15, 0.15)
		local seg = crown * CFrame.Angles(0, fy, 0) * CFrame.Angles(math.rad(rng:NextNumber(8, 18)), 0, 0)
		for k, piece in ipairs({{3, 8}, {1.8, 7}}) do
			part(m, "Frond", "Wedge", Vector3.new(piece[1], 0.5, piece[2]), seg * CFrame.new(0, 0, -piece[2] / 2) * CFrame.Angles(0, math.pi, 0),
				f % 2 == 0 and C.frondDark or C.frond)
			seg = seg * CFrame.new(0, 0, -piece[2]) * CFrame.Angles(math.rad(-30 - k * 10), 0, 0)
		end
	end
	for k = 1, 3 do
		local a = k * 2.1
		part(m, "Coconut", "Ball", Vector3.new(1.6, 1.6, 1.6), crown * CFrame.new(math.cos(a) * 1.6, -1.6, math.sin(a) * 1.6), C.coconut)
	end
	m.Parent = parent
	return m
end

---------------------------------------------------------------- understory (decoration only)
function P.fern(parent, i, base, t, rng)
	local m = Instance.new("Model")
	m.Name = "Fern_" .. i
	for k = 1, 6 do
		local a = k * math.pi / 3 + rng:NextNumber(-0.25, 0.25)
		local len = rng:NextNumber(5, 8) * (0.8 + 0.4 * t)
		part(m, "Frond", "Wedge", Vector3.new(2, 0.35, len), base * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.9, -len / 2) * CFrame.Angles(math.rad(-25), math.pi, 0),
			k % 2 == 0 and C.fernDark or C.fern, {decor = true})
	end
	m.Parent = parent
	return m
end

function P.shrub(parent, i, base, t, rng, flowers)
	local m = Instance.new("Model")
	m.Name = "Shrub_" .. i
	local r = 2.6 + 1.6 * t
	for k = 1, rng:NextInteger(3, 5) do
		local a = rng:NextNumber(0, 2 * math.pi)
		local rr = r * rng:NextNumber(0.6, 1)
		part(m, "Leaves", "Blob", Vector3.new(rr * 2, rr * 1.6, rr * 2), base * CFrame.new(math.cos(a) * r * 0.6, rr * 0.7, math.sin(a) * r * 0.6),
			k % 2 == 0 and C.leafDark or C.shrub, {decor = true})
	end
	if flowers then
		for k = 1, 4 do
			local a = rng:NextNumber(0, 2 * math.pi)
			part(m, "Flower", "Ball", Vector3.new(0.9, 0.9, 0.9), base * CFrame.new(math.cos(a) * r * 0.9, r * 1.2, math.sin(a) * r * 0.9),
				k % 2 == 0 and C.flower or C.flowerPink, {decor = true, shadow = false})
		end
	end
	m.Parent = parent
	return m
end

---------------------------------------------------------------- rocks, ice, dead wood (collide; BaseParts straight in the folder)
-- low-poly boulder: a core block + 2-3 smaller blocks, all turned on three axes and overlapping; mossy cap in green biomes
function P.boulder(folder, n, base, size, rng, palette, mossy)
	local cA, cB = palette and palette[1] or C.rock, palette and palette[2] or C.rockDark
	local function rot() return CFrame.Angles(math.rad(rng:NextNumber(-35, 35)), rng:NextNumber(0, math.pi), math.rad(rng:NextNumber(-35, 35))) end
	local core = part(folder, "Rock_" .. n, "Block", size, base * CFrame.new(0, size.Y * 0.35, 0) * rot(), cA, {collide = true})
	for k = 1, rng:NextInteger(2, 3) do
		local s = size * rng:NextNumber(0.55, 0.8)
		local a = rng:NextNumber(0, 2 * math.pi)
		part(folder, "Rock_" .. n .. "_chunk", "Block", s, base * CFrame.new(math.cos(a) * size.X * 0.3, s.Y * 0.35, math.sin(a) * size.Z * 0.3) * rot(),
			k % 2 == 0 and cA or cB, {collide = true})
	end
	if mossy then
		part(folder, "Rock_" .. n .. "_moss", "Ball", Vector3.new(1, 1, 1) * math.min(size.X, size.Z) * 0.7, core.CFrame * CFrame.new(0, size.Y * 0.32, 0), C.moss,
			{decor = true})
	end
	return core
end

-- ice crystal cluster: 3-6 tall prisms (blocks + a wedge tip), leaning out from a common foot, glassy
function P.iceCluster(folder, n, base, h, rng)
	local count = rng:NextInteger(3, 6)
	for k = 1, count do
		local a = k * 2 * math.pi / count + rng:NextNumber(-0.4, 0.4)
		local hh = h * (k == 1 and 1 or rng:NextNumber(0.35, 0.75))
		local w = 3 + hh * 0.1
		local tilt = k == 1 and rng:NextNumber(-4, 4) or rng:NextNumber(12, 28)
		local cf = base * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, k == 1 and 0 or -w * 0.6) * CFrame.Angles(math.rad(-tilt), 0, 0)
		part(folder, "IceSpire_" .. n .. "_" .. k, "Block", Vector3.new(w, hh, w), cf * CFrame.new(0, hh / 2 - 1, 0) * CFrame.Angles(0, math.rad(45), 0),
			k % 2 == 0 and C.iceDeep or C.ice, {collide = true, mat = Enum.Material.Glass, alpha = 0.08})
		part(folder, "IceSpire_" .. n .. "_" .. k .. "_tip", "Wedge", Vector3.new(w * 0.98, w * 1.4, w * 0.7), cf * CFrame.new(0, hh - 1 + w * 0.7, -w * 0.15),
			C.iceGlow, {collide = true, mat = Enum.Material.Glass, alpha = 0.08})
	end
end

-- fallen log: horizontal cylinder with lighter cut ends, a broken branch stub and a moss strip; stump: short cylinder + top ring
function P.log(folder, n, base, len, d, rng, red)
	local bark = red and C.redBark or C.bark
	local cf = base * CFrame.new(0, d / 2 - 0.4, 0) * CFrame.Angles(0, 0, math.rad(rng:NextNumber(-3, 3)))
	part(folder, "Log_" .. n, "Cylinder", Vector3.new(len, d, d), cf, bark, {collide = true})
	for s = -1, 1, 2 do
		part(folder, "Log_" .. n .. "_end", "Cylinder", Vector3.new(0.3, d * 0.9, d * 0.9), cf * CFrame.new(s * len / 2, 0, 0), C.stumpTop, {decor = true})
	end
	part(folder, "Log_" .. n .. "_stub", "Cylinder", Vector3.new(d * 1.1, d * 0.3, d * 0.3), cf * CFrame.new(len * 0.2, d * 0.45, 0) * UP
		* CFrame.Angles(math.rad(25), 0, 0), bark, {decor = true})
	part(folder, "Log_" .. n .. "_moss", "Block", Vector3.new(len * 0.6, 0.4, d * 0.5), cf * CFrame.new(-len * 0.1, d * 0.48, 0), C.moss, {decor = true})
end

function P.stump(folder, n, base, h, d, rng, red)
	local bark = red and C.redBark or C.bark
	part(folder, "Stump_" .. n, "Cylinder", Vector3.new(h, d, d), base * CFrame.new(0, h / 2 - 0.3, 0) * UP, bark, {collide = true})
	part(folder, "Stump_" .. n .. "_top", "Cylinder", Vector3.new(0.3, d * 0.9, d * 0.9), base * CFrame.new(0, h - 0.15, 0) * UP, C.stumpTop, {decor = true})
	for k = 1, 3 do
		local a = k * 2.1 + rng:NextNumber(-0.3, 0.3)
		part(folder, "Stump_" .. n .. "_root", "Wedge", Vector3.new(d * 0.25, h * 0.45, d * 0.5),
			base * CFrame.Angles(0, a, 0) * CFrame.new(0, h * 0.2, -d * 0.6) * CFrame.Angles(0, math.pi, 0), bark, {collide = true})
	end
end

return P
