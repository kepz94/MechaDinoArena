-- island_v4_look v1.2 (Mecha Dino Arena) — Island 4.2 "look pass" for the 4.1 island (Kepu 2026-12-15 16:12 "Better models",
-- 16:25 "This map needs more work. Keep making it better").
-- Rule: every collision / query / climb shape stays EXACTLY as island_v4_install 1.1 built it. This pass adds no part and moves no
-- part's box: it only adds a mesh child (CylinderMesh / SpecialMesh) to change how a part is drawn, and sets Color.
--   * Size / CFrame / CanCollide / CanQuery / CanTouch / Material / Transparency / names: unchanged, except "turn" below.
--   * "turn": a Branch / Log box whose long side is Z is re-expressed with its long side on Y (Size (a,b,c) at cf ==
--     Size (a,c,b) at cf * Angles(-90deg,0,0): the same box in space), so a CylinderMesh (always drawn along Y) fits it.
--     Branch is not read by any script; Log_n is a collidable rock whose box does not change.
--   * One shape fix: mangrove "Root" parts are mirrored about the vertical (fixMangroveRoot below); nothing else moves.
-- Code facts this relies on (grep 2026-12-15):
--   ClimbTest.client.luau trunkCentreAt: rays only at Trees descendants named ^Trunk, needs Size.Y longest -> trunks stay Blocks.
--   TreeTopServer: proxies from Canopy* / Leaves1-4 / Crown + Frond / Tuft CFrame and Size at server start -> boxes unchanged.
--   BotServer 1237/1308, ShakeOffServer 64, RamServer 102/115: Trunk* / Root BaseParts -> unchanged.
-- Undo: ServerStorage.DinoArcade_TestAreaBackup.DinoIsland_v4.1 (copy taken before the pass), or delete every child named
-- "Look" and restore colours from that copy.
-- 1.1 (Kepu 2026-12-15 "Raise to 25,000 (Recommended)" on the part limit): adds parts, all decoration only
--   (CanCollide / CanQuery / CanTouch false, so no ray, overlap, bot or climb test sees them):
--   * pointy pine and redwood tiers: each Leaves1-4 slab keeps its box (TreeTopServer pine proxies) and draws one face of a
--     4-sided cone through a SpecialMesh Wedge; 3 "LookNeedles" WedgeParts draw the other faces. Pine LeavesTip: Transparency 1.
--     Pines standing on "Snow" ground get snow-white top tiers.
--   * understory in a new folder DinoIsland.Decor (BaseParts only, no Models): ferns and bushes at tree feet, reeds and lily
--     pads in the swamp, cacti by mesa boulders, flowers in meadows, driftwood on beaches. Clusters at the base of big plants
--     (gamedeveloper.com "Art tips for building forests"); none on Path ground, near a Hardpoint point or near the spawn.
--     Deterministic (fixed seed, trees sorted by name) and capped by L.PART_LIMIT for the whole island.
-- 1.2 (Kepu 2026-12-15 17:11 "what else could be improved", picks "Point landmarks + biome mood", "Smooth ground + materials",
--   "More high ground", "Gameplay reasons"; this file does the first three on the map side, BiomeMood.client does the mood):
--   * L.groundLook: Ground parts get smooth faces and a biome Material (Grass / Snow / Sand / Sandstone / Slate / Mud / Pebble /
--     Ground) with CustomPhysicalProperties = Plastic's own (density 0.7, friction 0.3, elasticity 0.5), so walking, sliding
--     and knockback stay as 1.1. Scripts only compare FloorMaterial with Air and ray hits with Water (grep 2026-12-15), so a
--     new material changes no rule. Water / LakeWater / Seabed / WadeWater keep everything.
--   * L.landmarks: one decoration landmark per Hardpoint point (LAYOUT_C, HardpointRules 1.4), 58 studs from its centre on
--     the side facing Titan Peak, in DinoIsland.Landmarks (BaseParts, CanCollide / CanQuery / CanTouch false), so a point
--     can be told from far away (Epic "Level design best practices": landmarks / distinct POIs). Frost Horns: two ice horns;
--     Redwood Giants: a hollow giant stump; Red Mesa: a balanced-rock hoodoo; Fern Jungle: a vine-hung stone gate; Mangrove
--     Swamp: a dino ribcage.
--   * L.highGround: 8 climbable vantage pieces in Rocks (collidable like boulders; names Lookout_n_*, no script reads them):
--     stepped rock lookouts (tiers 7 / 14 / 21 studs, every step <= 7 so every dino jumps it: ledge test 2026-12-15 cleared
--     14), a mesa rock arch, and fallen-log ramps onto a rock (log top slope ~15 deg). Spots from island_v4_generator data:
--     flat (range <= 2) one-biome ground, >= 110 studs from a point, >= 320 from the spawn, >= 30 from trees / rocks.
-- Usage (Studio Edit, plugin context): local L = <this chunk>; L.dressIsland(workspace.DinoIsland); L.plantIsland(workspace.DinoIsland)
--   then (1.2) L.groundLook(island); L.landmarks(island); L.highGround(island)
local L = {}
L.VERSION = "1.2"
L.PART_LIMIT = 25000 -- whole DinoIsland BaseParts (Kepu 2026-12-15, was 22000)

local H = function(n) return Color3.fromHex(n) end
L.C = {
	bark = H("6B4A2E"), barkDark = H("553A23"), barkLight = H("80593A"),
	redBark = H("8A4B2E"), redBarkDark = H("6E3A22"),
	leaf = H("3E8E3A"), leafDark = H("2F7A30"), leafLight = H("58A845"),
	mangBark = H("6B5A3E"), mangLeaf = H("4E7A3A"), mangLeafDark = H("3F6630"),
	palmTrunk = H("B08A5A"), palmRing = H("8F6D43"), frond = H("4FA83C"), frondDark = H("3D8F2F"), coconut = H("5A3D22"),
	log = H("6B4A2E"), logRed = H("8A4B2E"),
	needle = H("2E6B3E"), needleDark = H("24573A"), needleLight = H("3F7F4A"), snow = H("F4F8FB"), snowShade = H("DCE6EE"),
	redNeedle = H("3A6B3A"), redNeedleDark = H("2C5A30"),
	fern = H("4C9A3C"), fernDark = H("3B8030"), shrub = H("4A8F3A"), flower = H("E8C84A"), flowerPink = H("E07FA0"),
	reed = H("7FA04A"), reedDry = H("B8A060"), lily = H("4E9A3A"), cactus = H("5E8F4A"), cactusDark = H("4C7A3C"),
	drift = H("C8B79A"),
	rock = H("8A8D91"), rockDark = H("6E7175"), mesaRock = H("B0623A"), mesaRockDark = H("944F2E"),
	snowRock = H("A9B4BE"), snowRockDark = H("8C98A3"),
}
local C = L.C

local function clearLook(p)
	local old = p:FindFirstChild("Look")
	if old then old:Destroy() end
	-- the 1.1 parts carry Studs surfaces; a mesh shows them as a dotted texture, so the dressed part goes smooth (looks only)
	for _, f in ipairs({"Top", "Bottom", "Front", "Back", "Left", "Right"}) do p[f .. "Surface"] = Enum.SurfaceType.Smooth end
end

-- a round trunk / root / branch drawn in its own box (CylinderMesh is drawn along the part's Y axis)
local function cyl(p, sx, sz)
	clearLook(p)
	local m = Instance.new("CylinderMesh")
	m.Name = "Look"
	m.Scale = Vector3.new(sx or 1, 1, sz or sx or 1)
	m.Parent = p
end

-- an ellipsoid foliage clump. Taller than its box (yScale) and lifted so its top is `rise` studs above the box top: the cross
-- section at the box top (where TreeTopServer's proxy top is) then covers ~80 % of the box width.
local function blob(p, xzScale, yScale, rise)
	clearLook(p)
	local m = Instance.new("SpecialMesh")
	m.Name = "Look"
	m.MeshType = Enum.MeshType.Sphere
	local h = p.Size.Y
	local b = h / 2 * yScale
	m.Scale = Vector3.new(xzScale, yScale, xzScale)
	m.Offset = Vector3.new(0, h / 2 + (rise or 0) - b, 0)
	m.Parent = p
end

local function wedge(p)
	clearLook(p)
	local m = Instance.new("SpecialMesh")
	m.Name = "Look"
	m.MeshType = Enum.MeshType.Wedge
	m.Parent = p
end

-- same box, long side moved from Z to Y
local function turnZtoY(p)
	local s = p.Size
	if s.Z > s.Y then
		local cf = p.CFrame
		p.Size = Vector3.new(s.X, s.Z, s.Y)
		p.CFrame = cf * CFrame.Angles(math.rad(-90), 0, 0)
	end
end

local function shade(c, k) return c:Lerp(Color3.new(0, 0, 0), k) end

local dress = {}

function dress.JungleTree(m, rng)
	for _, p in ipairs(m:GetChildren()) do
		if not p:IsA("BasePart") then continue end
		local n = p.Name
		if n:match("^Trunk%d") then
			cyl(p)
			p.Color = n == "Trunk2" and C.barkDark or C.bark
		elseif n == "Root" then
			wedge(p)
			p.Color = C.barkDark
		elseif n == "Branch" then
			turnZtoY(p)
			cyl(p, 0.75)
			p.Color = C.barkDark
		elseif n == "Vine" then
			cyl(p)
		elseif n == "Canopy" or n == "Canopy2" or n == "Canopy3" or n == "CanopySide" then
			local rise = math.max(1, p.Size.Y * 0.22)
			blob(p, 1.12, 1.6, rise)
			p.Color = shade(n == "Canopy2" and C.leafLight or n == "Canopy" and C.leaf or C.leafDark, rng:NextNumber(0, 0.08))
		elseif n == "Leaves" or n == "LeavesTop" then
			blob(p, 1.12, 1.6, math.max(1, p.Size.Y * 0.22))
			p.Color = shade(n == "LeavesTop" and C.leafLight or C.leaf, rng:NextNumber(0, 0.1))
		end
	end
end

-- 1.1 bug (island_v4_install mangroveTree): Angles(tilt) with tilt = atan2(reach, knot) puts each root's TOP end outward, so the
-- five roots fan up from the foot like a broom. Fix: mirror the root's lean about the vertical (same centre, same size, same
-- right axis), so its foot is outward on the ground and its top meets the trunk knot. Only roots whose up axis points outward
-- are mirrored, so a second run changes nothing. Roots are Ram / ShakeOff / BotServer "Root" parts; climbing never reads them.
local function fixMangroveRoot(p, axis)
	local up = p.CFrame.UpVector
	local out = Vector3.new(p.Position.X - axis.X, 0, p.Position.Z - axis.Z)
	if out.Magnitude < 1e-3 or up:Dot(out) <= 0 then return false end
	p.CFrame = CFrame.fromMatrix(p.Position, p.CFrame.RightVector, Vector3.new(-up.X, up.Y, -up.Z))
	return true
end

function dress.Mangrove(m, rng)
	local trunk = m:FindFirstChild("Trunk1")
	for _, p in ipairs(m:GetChildren()) do
		if trunk and p:IsA("BasePart") and p.Name == "Root" then fixMangroveRoot(p, trunk.Position) end
	end
	for _, p in ipairs(m:GetChildren()) do
		if not p:IsA("BasePart") then continue end
		local n = p.Name
		if n == "Root" or n:match("^Trunk%d") then
			cyl(p)
			p.Color = C.mangBark
		elseif n == "Vine" then
			cyl(p)
		elseif n == "Canopy" or n == "Canopy2" then
			blob(p, 1.1, 1.9, math.max(1, p.Size.Y * 0.22))
			p.Color = shade(n == "Canopy" and C.mangLeaf or C.mangLeafDark, rng:NextNumber(0, 0.06))
		end
	end
end

function dress.CoconutPalm(m, rng)
	local k = 0
	for _, p in ipairs(m:GetChildren()) do
		if not p:IsA("BasePart") then continue end
		local n = p.Name
		if n == "Trunk" then
			k += 1
			cyl(p)
		elseif n == "Crown" or n == "Coconut" then
			blob(p, 1, 1, 0)
			if n == "Coconut" then p.Color = C.coconut end
		elseif n == "Frond" or n == "Tuft" then
			blob(p, 1, 1, 0) -- a leaflet: an ellipsoid of the frond's own box
		end
	end
end

-- 1.1: a decoration-only part (no collide / query / touch)
local function decor(parent, name, class, size, cf, color, shadow)
	local p = Instance.new(class)
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.CastShadow = shadow ~= false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- 1.1: a 4-sided cone tier on a Leaves slab. The slab draws face 0 (SpecialMesh Wedge, its box unchanged); 3 LookNeedles
-- WedgeParts draw faces 1-3. by = cone base height relative to the slab centre; wv / hv = cone width / height.
local function coneTier(m, p, wv, hv, by, colA, colB)
	clearLook(p)
	local mesh = Instance.new("SpecialMesh")
	mesh.Name = "Look"
	mesh.MeshType = Enum.MeshType.Wedge
	mesh.Scale = Vector3.new(wv / p.Size.X, hv / p.Size.Y, wv / 2 / p.Size.Z)
	mesh.Offset = Vector3.new(0, by + hv / 2, -wv / 4)
	mesh.Parent = p
	p.Color = colA
	for k = 1, 3 do
		decor(m, "LookNeedles", "WedgePart", Vector3.new(wv, hv, wv / 2),
			p.CFrame * CFrame.new(0, by, 0) * CFrame.Angles(0, k * math.pi / 2, 0) * CFrame.new(0, hv / 2, -wv / 4), k % 2 == 0 and colA or colB)
	end
end

local function clearNeedles(m)
	for _, c in ipairs(m:GetChildren()) do if c.Name == "LookNeedles" then c:Destroy() end end
end

-- ground part name under a point (Ground folder only; WadeWater has CanQuery false so a ray finds the bed under it)
local groundParams
local function groundAt(island, x, z)
	if not groundParams then
		groundParams = RaycastParams.new()
		groundParams.FilterType = Enum.RaycastFilterType.Include
	end
	local ground = island:FindFirstChild("Ground")
	if not ground then return nil, 0 end
	groundParams.FilterDescendantsInstances = {ground}
	local r = workspace:Raycast(Vector3.new(x, 300, z), Vector3.new(0, -400, 0), groundParams)
	if not r then return nil, 0 end
	return r.Instance.Name, r.Position.Y
end

function dress.Pine(m, rng, island)
	for _, p in ipairs(m:GetChildren()) do
		if p:IsA("BasePart") and p.Name:match("^Trunk%d") then
			cyl(p)
			p.Color = p.Name == "Trunk2" and C.barkDark or C.bark
		end
	end
	clearNeedles(m)
	local t1 = m:FindFirstChild("Trunk1")
	local snowy = t1 and island and groundAt(island, t1.Position.X, t1.Position.Z) == "Snow"
	for k = 1, 4 do
		local p = m:FindFirstChild("Leaves" .. k)
		if p then
			local white = snowy and k >= 3
			coneTier(m, p, p.Size.X * 1.15, k == 4 and 11 or 9, -0.5, white and C.snow or (k % 2 == 1 and C.needle or C.needleLight),
				white and C.snowShade or C.needleDark)
		end
	end
	local tip = m:FindFirstChild("LeavesTip")
	if tip then
		tip.Transparency = 1
		tip.CastShadow = false
	end
end

function dress.Redwood(m, rng)
	for _, p in ipairs(m:GetChildren()) do
		if not p:IsA("BasePart") then continue end
		if p.Name:match("^Trunk%d") then
			cyl(p)
			p.Color = p.Name == "Trunk2" and C.redBarkDark or C.redBark
		elseif p.Name == "Root" then
			wedge(p)
			p.Color = C.redBarkDark
		end
	end
	-- 1.1: pointy crown tiers (redwoods have no TreeTopServer proxies; the slab boxes stay as they are)
	clearNeedles(m)
	local t1 = m:FindFirstChild("Trunk1")
	local H = 0
	for _, p in ipairs(m:GetChildren()) do
		if p:IsA("BasePart") and p.Name:match("^Trunk%d") then H = math.max(H, p.Position.Y + p.Size.Y / 2) end
	end
	H -= t1 and (t1.Position.Y - t1.Size.Y / 2) or 0
	for k, f in ipairs({0.26, 0.24, 0.22, 0.22}) do
		local p = m:FindFirstChild("Leaves" .. k)
		if p then coneTier(m, p, p.Size.X, H * f, -p.Size.Y / 2, k % 2 == 1 and C.redNeedle or C.needle, C.redNeedleDark) end
	end
end

-- rocks folder: logs round (same box turned to Y), stumps round; boulders and ice keep their blocks
function L.dressRocks(folder)
	local n = {logs = 0, stumps = 0}
	for _, p in ipairs(folder:GetChildren()) do
		if not p:IsA("BasePart") then continue end
		if p.Name:match("^Log_%d+$") then
			turnZtoY(p)
			cyl(p)
			n.logs += 1
		elseif p.Name:match("^Stump_%d+$") then
			cyl(p)
			n.stumps += 1
		elseif p.Name:match("^Rock_%d+") then
			-- 1.1: boulders keep their blocks; smooth faces and a colour from the ground under them (looks only)
			clearLook(p)
			local g = folder.Parent and groundAt(folder.Parent, p.Position.X, p.Position.Z)
			local pal = g == "Mesa" and {C.mesaRock, C.mesaRockDark} or g == "Snow" and {C.snowRock, C.snowRockDark} or {C.rock, C.rockDark}
			local idx = tonumber(p.Name:match("^Rock_(%d+)")) or 0
			p.Color = pal[1 + (idx + (p.Name:find("_top") and 1 or 0)) % 2]
			n.rocks = (n.rocks or 0) + 1
		elseif p.Name:match("^IceSpire_") then
			clearLook(p)
		end
	end
	return n
end

function L.dressTree(m)
	local kind = m.Name:match("^(%a+)_%d+$")
	local f = kind and dress[kind]
	if not f then return nil end
	local idx = tonumber(m.Name:match("_(%d+)$")) or 0
	f(m, Random.new(9100 + idx * 7 + #kind), m.Parent and m.Parent.Parent)
	return kind
end

function L.dressIsland(island)
	local counts = {}
	for i, m in ipairs(island.Trees:GetChildren()) do
		local kind = L.dressTree(m)
		if kind then counts[kind] = (counts[kind] or 0) + 1 end
		if i % 40 == 0 then task.wait() end
	end
	local r = L.dressRocks(island.Rocks)
	counts.logs, counts.stumps = r.logs, r.stumps
	island:SetAttribute("IslandLookVersion", L.VERSION)
	return counts
end

---------------------------------------------------------------- 1.1 understory (DinoIsland.Decor, decoration only)
-- Hardpoint LAYOUT_C points (HardpointRules 1.4) and the spawn (island_v4_generator SPAWN): keep plants off them
local KEEP_CLEAR = {{0, -380, 45}, {330, -210, 45}, {240, 320, 45}, {-250, 300, 45}, {-360, -120, 45}, {88, 904, 40}}

local function clearSpot(x, z)
	for _, k in ipairs(KEEP_CLEAR) do
		if (x - k[1]) ^ 2 + (z - k[2]) ^ 2 < k[3] ^ 2 then return false end
	end
	return true
end

local plant = {}

function plant.fern(f, x, y, z, rng)
	local spin = rng:NextNumber(0, 2 * math.pi)
	for k = 1, 4 do
		local a = spin + k * math.pi / 2 + rng:NextNumber(-0.3, 0.3)
		local len = rng:NextNumber(4.5, 7)
		decor(f, "Fern", "WedgePart", Vector3.new(1.8, 0.35, len),
			CFrame.new(x, y, z) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0.9, -len / 2) * CFrame.Angles(math.rad(-22), math.pi, 0),
			k % 2 == 0 and C.fernDark or C.fern, false)
	end
	return 4
end

function plant.bush(f, x, y, z, rng, flowers)
	local r = rng:NextNumber(2.2, 3.6)
	local p = decor(f, "Bush", "Part", Vector3.new(r * 2, r * 1.4, r * 2), CFrame.new(x, y + r * 0.5, z) * CFrame.Angles(0, rng:NextNumber(0, 3), 0),
		rng:NextNumber() < 0.5 and C.shrub or C.leafDark)
	local mesh = Instance.new("SpecialMesh")
	mesh.Name = "Look"
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	if flowers then
		local q = decor(f, "Flower", "Part", Vector3.new(r * 1.4, 0.5, r * 1.4), CFrame.new(x + rng:NextNumber(-0.5, 0.5), y + r * 1.15, z + rng:NextNumber(-0.5, 0.5)),
			rng:NextNumber() < 0.5 and C.flower or C.flowerPink, false)
		q.Transparency = 0
		local fm = Instance.new("SpecialMesh")
		fm.Name = "Look"
		fm.MeshType = Enum.MeshType.Sphere
		fm.Parent = q
		return 2
	end
	return 1
end

function plant.reeds(f, x, y, z, rng)
	for k = 1, 3 do
		local h = rng:NextNumber(4.5, 8)
		local p = decor(f, "Reed", "Part", Vector3.new(0.45, h, 0.45),
			CFrame.new(x + rng:NextNumber(-1.5, 1.5), y + h / 2 - 0.3, z + rng:NextNumber(-1.5, 1.5)) * CFrame.Angles(math.rad(rng:NextNumber(-10, 10)), 0, math.rad(rng:NextNumber(-10, 10))),
			k == 3 and C.reedDry or C.reed, false)
		local mesh = Instance.new("CylinderMesh")
		mesh.Name = "Look"
		mesh.Parent = p
	end
	return 3
end

function plant.lily(f, x, y, z, rng)
	local d = rng:NextNumber(3, 4.5)
	local p = decor(f, "Lily", "Part", Vector3.new(d, 0.2, d), CFrame.new(x, 1.08, z), C.lily, false)
	local mesh = Instance.new("CylinderMesh")
	mesh.Name = "Look"
	mesh.Parent = p
	return 1
end

function plant.cactus(f, x, y, z, rng)
	local h = rng:NextNumber(7, 11)
	local n = 0
	local function col(name, size, cf, color)
		local p = decor(f, name, "Part", size, cf, color)
		local mesh = Instance.new("CylinderMesh")
		mesh.Name = "Look"
		mesh.Parent = p
		n += 1
	end
	local base = CFrame.new(x, y, z) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0)
	col("Cactus", Vector3.new(2, h, 2), base * CFrame.new(0, h / 2 - 0.3, 0), C.cactus)
	for s = -1, 1, 2 do
		local ay = h * rng:NextNumber(0.35, 0.55)
		local ah = h * rng:NextNumber(0.3, 0.45)
		col("Cactus", Vector3.new(1.3, 2.6, 1.3), base * CFrame.new(s * 1.6, ay, 0) * CFrame.Angles(0, 0, math.rad(90)), C.cactusDark)
		col("Cactus", Vector3.new(1.3, ah, 1.3), base * CFrame.new(s * 2.6, ay + ah / 2 - 0.4, 0), C.cactus)
	end
	return n
end

function plant.drift(f, x, y, z, rng)
	local len = rng:NextNumber(6, 10)
	local p = decor(f, "Driftwood", "Part", Vector3.new(1.2, len, 1.2),
		CFrame.new(x, y + 0.4, z) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0) * CFrame.Angles(math.rad(88), 0, 0), C.drift)
	local mesh = Instance.new("CylinderMesh")
	mesh.Name = "Look"
	mesh.Parent = p
	return 1
end

-- what grows at a tree foot, by tree kind and the ground under the spot: {kind, chance} tried in order
local AT_TREE = {
	JungleTree = {{"fern", 0.55, {Grass = true, Meadow = true}}, {"bush", 0.35, {Grass = true, Meadow = true}}},
	Redwood = {{"fern", 0.5, {Grass = true}}, {"bush", 0.3, {Grass = true}}},
	Pine = {{"bush", 0.3, {Grass = true, Meadow = true}}},
	Mangrove = {{"reeds", 0.5, {Mud = true}}, {"lily", 0.6, {Creek = true}}, {"lily", 0.4, {Creek = true}}},
	CoconutPalm = {{"bush", 0.3, {Sand = true, Grass = true}}},
}

function L.plantIsland(island)
	local old = island:FindFirstChild("Decor")
	if old then old:Destroy() end
	local f = Instance.new("Folder")
	f.Name = "Decor"
	local rng = Random.new(42042)
	local used = 0
	for _, d in ipairs(island:GetDescendants()) do if d:IsA("BasePart") then used += 1 end end
	local budget = L.PART_LIMIT - used - 40
	local made = {}
	local function try(kind, x, z, allowed, ...)
		if budget <= 6 or not clearSpot(x, z) then return end
		local g, y = groundAt(island, x, z)
		if not g or g == "Path" or not allowed[g] then return end
		local n = plant[kind](f, x, y, z, rng, ...)
		budget -= n
		made[kind] = (made[kind] or 0) + 1
	end
	-- 1) tree feet (trees sorted by name: same result every run)
	local trees = island.Trees:GetChildren()
	table.sort(trees, function(a, b) return a.Name < b.Name end)
	for i, m in ipairs(trees) do
		local kind = m.Name:match("^(%a+)_%d+$")
		local rules = kind and AT_TREE[kind]
		local t1 = m:FindFirstChild("Trunk1") or m:FindFirstChild("Trunk")
		if rules and t1 then
			local c = t1.Position
			for _, rule in ipairs(rules) do
				if rng:NextNumber() < rule[2] then
					local a = rng:NextNumber(0, 2 * math.pi)
					local r = rng:NextNumber(5, 10) + t1.Size.X / 2
					try(rule[1], c.X + math.cos(a) * r, c.Z + math.sin(a) * r, rule[3], false)
				end
			end
		end
		if i % 60 == 0 then task.wait() end
	end
	-- 2) cacti beside mesa boulders, 3) flowers in meadows and driftwood on beaches by a fixed scan
	local rocks = island.Rocks:GetChildren()
	table.sort(rocks, function(a, b) return a.Name < b.Name end)
	for _, p in ipairs(rocks) do
		if p:IsA("BasePart") and p.Name:match("^Rock_%d+$") and rng:NextNumber() < 0.7 then
			local a = rng:NextNumber(0, 2 * math.pi)
			local r = math.max(p.Size.X, p.Size.Z) * 0.6 + rng:NextNumber(3, 6)
			try("cactus", p.Position.X + math.cos(a) * r, p.Position.Z + math.sin(a) * r, {Mesa = true})
		end
	end
	for k = 1, 900 do
		local x, z = rng:NextNumber(-900, 900), rng:NextNumber(-900, 900)
		local roll = rng:NextNumber()
		if roll < 0.5 then try("bush", x, z, {Meadow = true}, true)
		elseif roll < 0.6 then try("drift", x, z, {Sand = true})
		end
	end
	-- 4) lily pads on creek / pool water and more driftwood on the beach ring (measured 1.1 first run: lily 2, drift 4)
	for k = 1, 4000 do
		local x, z = rng:NextNumber(-940, 940), rng:NextNumber(-940, 940)
		if (made.lily or 0) < 110 and rng:NextNumber() < 0.5 then try("lily", x, z, {Creek = true})
		elseif (made.drift or 0) < 24 then try("drift", x, z, {Sand = true}) end
	end
	-- 5) more cacti across the mesa (measured: 26 by boulders only)
	for k = 1, 3000 do
		if (made.cactus or 0) >= 64 then break end
		try("cactus", rng:NextNumber(-940, 940), rng:NextNumber(-940, 940), {Mesa = true})
	end
	f.Parent = island
	island:SetAttribute("IslandDecorParts", #f:GetChildren())
	local s = {}
	for k, v in pairs(made) do table.insert(s, k .. "=" .. v) end
	table.sort(s)
	return ("decor parts %d (%s), island parts %d / %d"):format(#f:GetChildren(), table.concat(s, " "), used + #f:GetChildren(), L.PART_LIMIT)
end

---------------------------------------------------------------- 1.2 ground materials
local GROUND_MAT = {
	Grass = Enum.Material.Grass, Meadow = Enum.Material.Grass, Snow = Enum.Material.Snow, Sand = Enum.Material.Sand,
	Shallows = Enum.Material.Sand, Mesa = Enum.Material.Sandstone, RockGround = Enum.Material.Slate, Mud = Enum.Material.Mud,
	Creek = Enum.Material.Pebble, Path = Enum.Material.Ground,
}
local PLASTIC_PHYS = PhysicalProperties.new(Enum.Material.Plastic)

function L.groundLook(island)
	local n, skip = 0, 0
	for i, p in ipairs(island.Ground:GetChildren()) do
		local mat = p:IsA("BasePart") and GROUND_MAT[p.Name]
		if mat then
			p.CustomPhysicalProperties = PLASTIC_PHYS
			p.Material = mat
			for _, f in ipairs({"Top", "Bottom", "Front", "Back", "Left", "Right"}) do p[f .. "Surface"] = Enum.SurfaceType.Smooth end
			n += 1
		else
			skip += 1
		end
		if i % 400 == 0 then task.wait() end
	end
	return ("ground look: %d parts, %d left as they are"):format(n, skip)
end

---------------------------------------------------------------- 1.2 point landmarks (decoration only)
local LANDMARK_POINTS = {{"Frost Horns", 0, -380}, {"Redwood Giants", 330, -210}, {"Red Mesa", 240, 320}, {"Fern Jungle", -250, 300},
	{"Mangrove Swamp", -360, -120}}
local LM = {
	ice = H("CFEAF7"), iceDeep = H("9FD0EA"), stump = H("6E3A22"), stumpIn = H("8A5A36"), moss = H("5E8B45"),
	hoodoo = H("B0623A"), hoodooDark = H("8E4A2A"), hoodooCap = H("C98A5A"), stone = H("8F938A"), stoneDark = H("70746C"),
	vine = H("3B7A33"), bone = H("E8E0C8"), boneDark = H("C9BFA3"),
}

local landmark = {}
local LANDMARK_SCALE = {["Frost Horns"] = 1.5, ["Redwood Giants"] = 1.6, ["Red Mesa"] = 2.0, ["Fern Jungle"] = 1.5, ["Mangrove Swamp"] = 2.2}

-- two curved horns of stacked, bending blocks
landmark["Frost Horns"] = function(f, base)
	for s = -1, 1, 2 do
		local cf = base * CFrame.new(s * 9, 0, 0) * CFrame.Angles(0, 0, math.rad(-s * 6))
		local w = 9
		for k = 1, 5 do
			local h = 10
			decor(f, "Horn", "Part", Vector3.new(w, h + 1, w), cf * CFrame.new(0, h / 2, 0), k % 2 == 0 and LM.iceDeep or LM.ice)
			cf = cf * CFrame.new(0, h, 0) * CFrame.Angles(0, 0, math.rad(s * 11))
			w *= 0.78
		end
		decor(f, "Horn", "WedgePart", Vector3.new(w, 7, w), cf * CFrame.new(0, 3.5, 0), LM.ice)
	end
end

-- a hollow giant stump: a ring of tall bark blocks around a lighter heart, mossy rim, buttress roots
landmark["Redwood Giants"] = function(f, base)
	for k = 0, 7 do
		local a = k * math.pi / 4
		local h = 20 + (k % 3) * 4
		decor(f, "Stump", "Part", Vector3.new(9, h, 4), base * CFrame.Angles(0, a, 0) * CFrame.new(0, h / 2 - 1, -11), k % 2 == 0 and LM.stump or LM.stumpIn)
	end
	decor(f, "Stump", "Part", Vector3.new(20, 2, 20), base * CFrame.new(0, 14, 0), LM.stumpIn)
	decor(f, "Stump", "Part", Vector3.new(26, 1, 26), base * CFrame.new(0, 20.5, 0) * CFrame.Angles(0, math.rad(22.5), 0), LM.moss).Transparency = 0.3
end

-- a balanced-rock hoodoo: a tapering column with a wide cap stone
landmark["Red Mesa"] = function(f, base)
	local y = 0
	for k, s in ipairs({{16, 12}, {12, 12}, {9, 10}, {7, 8}}) do
		decor(f, "Hoodoo", "Part", Vector3.new(s[1], s[2] + 1, s[1]), base * CFrame.new(0, y + s[2] / 2, 0) * CFrame.Angles(0, k * 0.4, 0),
			k % 2 == 0 and LM.hoodooDark or LM.hoodoo)
		y += s[2]
	end
	decor(f, "Hoodoo", "Part", Vector3.new(22, 7, 16), base * CFrame.new(1.5, y + 3, 0) * CFrame.Angles(0, 0.3, math.rad(6)), LM.hoodooCap)
end

-- a stone gate: two pillars, a lintel, hanging vines
landmark["Fern Jungle"] = function(f, base)
	for s = -1, 1, 2 do
		decor(f, "Gate", "Part", Vector3.new(7, 30, 7), base * CFrame.new(s * 12, 15, 0), LM.stone)
		decor(f, "Gate", "Part", Vector3.new(9, 3, 9), base * CFrame.new(s * 12, 1.5, 0), LM.stoneDark)
	end
	decor(f, "Gate", "Part", Vector3.new(36, 6, 9), base * CFrame.new(0, 33, 0), LM.stoneDark)
	for k = -2, 2 do
		local len = 8 + (k % 2) * 6
		local p = decor(f, "Vine", "Part", Vector3.new(0.6, len, 0.6), base * CFrame.new(k * 5, 30 - len / 2, 4.6), LM.vine, false)
		local m = Instance.new("CylinderMesh") m.Name = "Look" m.Parent = p
	end
end

-- a dino ribcage: a spine with paired curved ribs
landmark["Mangrove Swamp"] = function(f, base)
	local L0 = 44
	local spine = decor(f, "Bone", "Part", Vector3.new(3, L0, 3), base * CFrame.new(0, 17, 0) * CFrame.Angles(math.rad(90), 0, 0), LM.bone)
	local m = Instance.new("CylinderMesh") m.Name = "Look" m.Parent = spine
	for k = 0, 5 do
		local z = -L0 / 2 + 5 + k * 7
		local h = 17 - math.abs(k - 2.5) * 1.6
		for s = -1, 1, 2 do
			local rib = decor(f, "Bone", "Part", Vector3.new(1.6, h + 2, 1.6),
				base * CFrame.new(s * 5, h / 2 + 0.5, z) * CFrame.Angles(0, 0, math.rad(s * 24)), k % 2 == 0 and LM.bone or LM.boneDark)
			local mm = Instance.new("CylinderMesh") mm.Name = "Look" mm.Parent = rib
		end
	end
end

function L.landmarks(island)
	local old = island:FindFirstChild("Landmarks")
	if old then old:Destroy() end
	local f = Instance.new("Folder")
	f.Name = "Landmarks"
	local out = {}
	for _, pt in ipairs(LANDMARK_POINTS) do
		local name, px, pz = pt[1], pt[2], pt[3]
		local toPeak = Vector3.new(-px, 0, -pz).Unit
		local at = Vector3.new(px, 0, pz) + toPeak * 58
		local _, gy = groundAt(island, at.X, at.Z)
		local base = CFrame.lookAt(Vector3.new(at.X, gy - 0.5, at.Z), Vector3.new(px, gy - 0.5, pz))
		local tmp = Instance.new("Folder")
		landmark[name](tmp, base)
		-- scaled about the base after building (Studio look 2026-12-15: at 1x they did not read from across a biome)
		local k = LANDMARK_SCALE[name] or 1
		for _, p in ipairs(tmp:GetChildren()) do
			local rel = base:ToObjectSpace(p.CFrame)
			p.Size *= k
			p.CFrame = base * CFrame.new(rel.Position * k) * (rel - rel.Position)
		end
		table.insert(out, ("%s %d x%.1f"):format(name, #tmp:GetChildren(), k))
		for _, p in ipairs(tmp:GetChildren()) do p.Parent = f end
		tmp:Destroy()
	end
	f.Parent = island
	return "landmarks: " .. table.concat(out, ", ") .. (" (%d parts)"):format(#f:GetChildren())
end

---------------------------------------------------------------- 1.2 high ground (collidable, Rocks folder)
-- {x, z, kind, palette}: from island_v4_generator 1.1 data (see the header)
local HIGH_SPOTS = {
	{178, -721, "lookout", "snow"}, {147, -439, "lookout", "snow"}, {487, -299, "logramp", "redwood"},
	{82, 425, "arch", "mesa"}, {320, 659, "lookout", "mesa"}, {371, 351, "lookout", "mesa"},
	{-403, 346, "lookout", "jungle"}, {-696, -178, "logramp", "swamp"},
}
local HG_PAL = {
	snow = {H("A9B4BE"), H("8C98A3"), C.snow}, mesa = {H("B0623A"), H("944F2E"), H("C98A5A")},
	jungle = {H("8F938A"), H("70746C"), H("5E8B45")}, redwood = {H("8A8D91"), H("6E7175"), H("5E8B45")},
	swamp = {H("7A7D70"), H("5F6358"), H("5E8B45")},
}

local function solid(f, name, size, cf, color, mat)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat or Enum.Material.Slate
	p.CustomPhysicalProperties = PLASTIC_PHYS
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch = true, true, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = f
	return p
end

local high = {}

-- three tiers stepping up 7 studs each, offset so they read as a natural stair of slabs
function high.lookout(f, n, base, pal)
	local tiers = {{30, 7, 0}, {21, 7, 5}, {13, 7, 9}}
	local y = 0
	for k, t in ipairs(tiers) do
		solid(f, ("Lookout_%d_%d"):format(n, k), Vector3.new(t[1], t[2] + 1, t[1] * 0.85), base * CFrame.new(t[3], y + t[2] / 2 - 0.5, -t[3] * 0.4)
			* CFrame.Angles(0, k * 0.25, 0), k % 2 == 1 and pal[1] or pal[2])
		y += t[2]
	end
	local cap = decor(f, ("Lookout_%d_cap"):format(n), "Part", Vector3.new(11, 0.6, 9), base * CFrame.new(9, y + 0.6, -3.6) * CFrame.Angles(0, 0.75, 0), pal[3], false)
	cap.Material = pal[3] == C.snow and Enum.Material.Snow or Enum.Material.Grass
end

-- a rock arch: two pillars and a lintel (top 25); a 7 / 14 step block beside one pillar gets a dino up
function high.arch(f, n, base, pal)
	solid(f, ("Lookout_%d_pillarA"):format(n), Vector3.new(9, 21, 9), base * CFrame.new(-13, 9.5, 0), pal[1])
	solid(f, ("Lookout_%d_pillarB"):format(n), Vector3.new(9, 21, 9), base * CFrame.new(13, 9.5, 0), pal[2])
	solid(f, ("Lookout_%d_lintel"):format(n), Vector3.new(36, 5, 11), base * CFrame.new(0, 22.5, 0) * CFrame.Angles(0, 0, math.rad(3)), pal[3])
	solid(f, ("Lookout_%d_step1"):format(n), Vector3.new(12, 8, 12), base * CFrame.new(-25, 3.5, 0), pal[2])
	solid(f, ("Lookout_%d_step2"):format(n), Vector3.new(9, 15, 9), base * CFrame.new(-20, 7, 7), pal[1])
end

-- a fallen giant log ramp: a rock (top 16) with a log leaning onto it from the ground
function high.logramp(f, n, base, pal, island)
	solid(f, ("Lookout_%d_rock"):format(n), Vector3.new(16, 17, 16), base * CFrame.new(0, 7.5, 0) * CFrame.Angles(0, 0.3, 0), pal[1])
	local top = Vector3.new(0, 16, 6)
	local a = (base * CFrame.new(top)).Position
	local b = (base * CFrame.new(0, 0, 62)).Position
	local _, fy = groundAt(island, b.X, b.Z)
	b = Vector3.new(b.X, fy + 1.5, b.Z) -- the foot rests on the ground where it lands
	local len = (a - b).Magnitude
	local log = solid(f, ("Lookout_%d_log"):format(n), Vector3.new(6, len + 4, 6), CFrame.lookAt((a + b) / 2, a) * CFrame.Angles(math.rad(-90), 0, 0), C.bark, Enum.Material.Wood)
	local m = Instance.new("CylinderMesh") m.Name = "Look" m.Parent = log
	local moss = decor(f, ("Lookout_%d_moss"):format(n), "Part", Vector3.new(14, 0.6, 12), base * CFrame.new(0, 16.3, 0) * CFrame.Angles(0, 0.3, 0), pal[3], false)
	moss.Material = Enum.Material.Grass
end

function L.highGround(island)
	local f = island.Rocks
	for _, c in ipairs(f:GetChildren()) do if c.Name:match("^Lookout_") then c:Destroy() end end
	local out = {}
	for n, s in ipairs(HIGH_SPOTS) do
		local _, gy = groundAt(island, s[1], s[2])
		local base = CFrame.new(s[1], gy, s[2]) * CFrame.Angles(0, math.rad((n * 47) % 360), 0)
		high[s[3]](f, n, base, HG_PAL[s[4]], island)
		table.insert(out, ("%d %s y%.0f"):format(n, s[3], gy))
	end
	local parts = 0
	for _, c in ipairs(f:GetChildren()) do if c.Name:match("^Lookout_") then parts += 1 end end
	return ("high ground: %s (%d parts)"):format(table.concat(out, ", "), parts)
end

return L
