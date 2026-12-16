-- island_v4_meshes v1.0 (Mecha Dino Arena) — AI textured models on Island 4.3 (Kepu 2026-12-15 picks "B · AI textured models",
-- then the model picks on docs/reference/island_v4/gen/*.jpg, then "Make them solid (Recommended)" and
-- "AI look, keep tested steps (Recommended)").
-- Templates: ServerStorage.IslandMeshTemplates (one MeshPart each, from Roblox AI generate_mesh, published to Kepu's account):
--   Frost (ice crystal rock), Redwood (stump 139102612788281), Mesa (rock pillar 92139915843373), Jungle (temple gate
--   81592622037208), Swamp (ribcage 115529262399101), Lookout (stone lookout 85207902125825), Arch (stone arch 119059133675603).
-- M.landmarks(island, T): DinoIsland.Landmarks = 5 template clones at the 4.3 landmark points (58 studs from each Hardpoint
--   point toward Titan Peak, facing the point), uniform scale to HEIGHT. SOLID: CanCollide + CanQuery true, CanTouch false,
--   Plastic physical properties (same as island_v4_look solid() rocks). CollisionFidelity stays Default (a script set of
--   PreciseConvexDecomposition did not stick in Studio 2026-12-15); Default keeps the openings: Play test, a Raptor ran
--   straight under the temple gate; side rays find the gate open in the middle and the ribcage open between ribs.
--   They stay in DinoIsland.Landmarks, NOT Rocks: StuckServer 1.0 counts "inside" by a point-in-BOX test over Ground /
--   MountainSteps / Rocks / EdgeWalls, so a gate or ribcage in Rocks would flag a dino walking under it as stuck. Landmarks is
--   read by no script (grep 2026-12-15), so bot feel rays (PracticeBrain), Hardpoint spot checks and Tether do not see them.
-- M.lookouts(island, T): the Rocks "Lookout_n_*" collision parts (island_v4_look 1.2 highGround) are NOT moved or resized.
--   Each collidable one gets Transparency 1 and a no-collide / no-query / no-touch MeshPart "LookoutMesh_n_*" with the same
--   CFrame and Size (Lookout template; the arch's pillarA + pillarB + lintel get one Arch template over their joint box).
--   The decoration caps / moss on top (Lookout_n_cap / _moss, CanCollide false) get Transparency 1. The log ramp log stays.
--   PickupServer 1.0 reads Lookout_n_* (collidable, level) parts: they keep names, boxes and CanCollide, so its spots stay.
-- 1.1 (Kepu 2026-12-15 "All three (Recommended)", snow moss fix): a lookout group standing on "Snow" ground (ray down at its
--   first part over DinoIsland.Ground) uses template LookoutSnow (AI snowy stone, asset 122644337824834) instead of Lookout,
--   whose green moss looked wrong on snow. Everything else as 1.0.
-- 1.2 (Kepu 2026-12-15 "AI trees + props (Recommended)", keeps: jungle, palm, pine, snowy pine, mangrove, rock, ice spire, log;
--   redwood regenerated): AI looks over the trees and props. No collision / query / climb / tree-top shape changes:
--   * M.trees: every Trees model keeps every part (names, boxes, CanCollide / CanQuery / CanTouch); its BaseParts get
--     Transparency 1 and one no-collide / no-query / no-touch MeshPart "TreeLook_<tree name>" goes in DinoIsland.TreeLooks
--     (a folder no script reads), stretched to the tree's bounding box (so the canopy sits where TreeTopServer's stand proxies
--     are), yaw from the tree name (stable). Templates: JungleTree -> TreeJungle, CoconutPalm -> TreePalm, Redwood ->
--     TreeRedwood, Pine -> TreePine (TreePineSnow when the ground under it is "Snow"), Mangrove -> TreeMangrove.
--     The 1.1-look "LookNeedles" WedgeParts (decoration, CanCollide / CanQuery / CanTouch false, read by no script) are
--     destroyed: hidden anyway, and they free 2064 parts for the 25000 limit.
--   * M.props: Rocks parts named Rock_*, IceSpire_*, Log_* (boulders, ice spires, fallen logs; not Lookout_*) keep their box
--     and get Transparency 1; a MeshPart "PropLook_<name>" (PropRock / PropLog) in DinoIsland.PropLooks has the same CFrame and
--     Size (a log's long side, Y or X, gets the template's long side, Z, turned onto it); an ice spire (4 parts IceSpire_n,
--     _mid, _tip, _shard) gets one PropIceSpire look "PropLook_IceSpire_n" over the group's world box.
--   Code facts (grep 2026-12-15): no script compares a map part's Transparency (only dino bodies); scripts read Trees parts by
--   name (Trunk*, Root, Canopy*, Leaves1-4, Crown, Frond, Tuft) and CanCollide / CanQuery; TreeLooks / PropLooks are read by none.
-- 1.3 (Kepu 2026-12-15 "Mix in a broadleaf tree (Recommended)": the jungle read as one big palm field): a JungleTree whose
--   name hash (h = h * 31 + byte, mod 100) is below JUNGLE_BROAD_PCT (55) uses template TreeJungleBroad (AI rainforest
--   broadleaf, layered crown, vines) when it exists; the rest keep TreeJungle. Everything else as 1.2.
-- 1.4 (Kepu 2026-12-15 "AI bushes, cactus, reeds, grass (Recommended)"; keeps: bushes, fern, cactus, reeds, tall grass
--   stretched; lily pad and driftwood regenerated):
--   * M.plants: DinoIsland.Decor (island_v4_look 1.1 understory: decoration only, CanCollide / CanQuery / CanTouch false, read
--     by no script) is rebuilt with one AI MeshPart per plant, same flags, and the primitive parts are destroyed:
--     Fern (4 WedgeParts from one point: grouped within FERN_R 7 studs of a seed) -> PlantFern over the group's flat box,
--     3 studs tall; Cactus (a 2-wide trunk + 4 arm parts within 4.5 studs) -> PlantCactus, trunk height, trunk yaw;
--     Reed (3 stems within 4 studs) -> PlantReeds, tallest stem height; Bush -> PlantBush (PlantBushFlower when a Flower part
--     sits within the bush radius; the Flower part goes too), same CFrame and Size; Lily -> PlantLily (d x 0.3 x d);
--     Driftwood (long side Y) -> PlantDriftwood with its long side (Z) turned onto it.
--   * M.grass: every TallGrass model (AmbushGrass / TallGrass, read by BotServer / GrassCover through the model's bounding box
--     and attributes, and left out of rays by folder) keeps every Blade part, name, box and flag; the blades get Transparency
--     1. Looks go in DinoIsland.GrassLooks (read by no script): per GRASS_CELL (7) stud square of blades one PlantGrass clump,
--     GRASS_W (8) wide, as tall as the cell's tallest blade, its foot at the cell's lowest blade foot, yaw from the cell.
--   Part count: Decor 1338 parts -> one per plant; grass adds one per cell.
-- 1.5 (Kepu 2026-12-15 "Ground, water, mountain"; ground test: AI materials for Grass / Meadow kept (MaterialVariant
--   MDA_Grass, MaterialService.AssistantMaterials), AI mesa / snow / sand / mud / path materials rejected (pink / icy blue);
--   peak: an AI mountain dome sat ~11 studs off the climb steps (measured), so "Rock ledges on the steps (Recommended)"):
--   * M.groundTextures: Ground parts named Grass / Meadow get MaterialVariant "MDA_Grass" (Material stays Grass; the
--     CustomPhysicalProperties = Plastic's from island_v4_look 1.2 stay, so walking does not change).
--   * M.ledges: every Ground part named RockGround (Titan Peak columns and rock ground, 16-stud columns from y -50 up to
--     their top) keeps its box, flags and name, gets Transparency 1 (Material back to Slate, no variant), and gets in
--     DinoIsland.LedgeLooks (read by no script; no collide / query / touch):
--     "LedgeTop": template RockLedge (AI rock slab) over the column's top LEDGE_TOP (12) studs, same X / Z size and yaw;
--     "LedgeWall": when the lowest neighbouring ground top (rays down over Ground at 9 studs out from each side's centre
--     and corners) is more than LEDGE_TOP below the top, one more RockLedge from there up to the top ledge.
--     The stand surface is the column's own top, so feet sit on the ledge top exactly as before.
-- 1.6 (Kepu 2026-12-16 phone performance, "start with the first 2": shadows off on grass / plants / rocks / ledges, and
--   about half as many grass clumps; trees keep their shadows):
--   * M.shadowsOff: CastShadow false on every BasePart in DinoIsland.GrassLooks, Decor, PropLooks and LedgeLooks.
--   * M.grass: GRASS_CELL 7 -> 10 and GRASS_W 8 -> 11 (one clump per 10-stud square of blades, wider to cover the same
--     ground; about half the clumps), and the clumps are made with CastShadow false. The Blade parts (what hiding uses)
--     are not touched.
-- Undo: ServerStorage.DinoArcade_TestAreaBackup.DinoIsland_v4.3 (built by island_v4_look 1.2, untouched).
-- Usage (Studio Edit): local M = <this chunk>; local T = game.ServerStorage.IslandMeshTemplates
--   M.landmarks(workspace.DinoIsland, T); M.lookouts(workspace.DinoIsland, T)
local M = {}
M.VERSION = "1.6"

local PLASTIC_PHYS = PhysicalProperties.new(Enum.Material.Plastic)
local POINTS = {{"Frost", 0, -380}, {"Redwood", 330, -210}, {"Mesa", 240, 320}, {"Jungle", -250, 300}, {"Swamp", -360, -120}}
M.HEIGHT = {Frost = 60, Redwood = 45, Mesa = 80, Jungle = 54, Swamp = 42}

local groundParams
local function groundAt(island, x, z)
	if not groundParams then
		groundParams = RaycastParams.new()
		groundParams.FilterType = Enum.RaycastFilterType.Include
	end
	groundParams.FilterDescendantsInstances = {island.Ground}
	local r = workspace:Raycast(Vector3.new(x, 300, z), Vector3.new(0, -400, 0), groundParams)
	if not r then return 0, nil end
	return r.Position.Y, r.Instance.Name
end

local function template(T, name)
	local t = T:FindFirstChild(name)
	assert(t and t:IsA("MeshPart"), "IslandMeshTemplates." .. name .. " missing")
	return t
end

function M.landmarks(island, T)
	local f = island:FindFirstChild("Landmarks")
	if not f then
		f = Instance.new("Folder")
		f.Name = "Landmarks"
		f.Parent = island
	end
	f:ClearAllChildren()
	local out = {}
	for _, pt in ipairs(POINTS) do
		local name, px, pz = pt[1], pt[2], pt[3]
		local m = template(T, name):Clone()
		m.Size *= M.HEIGHT[name] / m.Size.Y
		local at = Vector3.new(px, 0, pz) + Vector3.new(-px, 0, -pz).Unit * 58
		local y = groundAt(island, at.X, at.Z) + m.Size.Y / 2 - 0.5
		m.CFrame = CFrame.lookAt(Vector3.new(at.X, y, at.Z), Vector3.new(px, y, pz))
		m.Anchored = true
		m.CanCollide, m.CanQuery, m.CanTouch = true, true, false
		m.CustomPhysicalProperties = PLASTIC_PHYS
		m.Name = "LandmarkMesh_" .. name
		m.Parent = f
		table.insert(out, ("%s %.0f tall"):format(name, m.Size.Y))
	end
	return "landmarks: " .. table.concat(out, ", ")
end

local function lookMesh(tpl, name, cf, size, parent)
	local m = tpl:Clone()
	m.Name = name
	m.Size = size
	m.CFrame = cf
	m.Anchored = true
	m.CanCollide, m.CanQuery, m.CanTouch = false, false, false
	m.Parent = parent
	return m
end

function M.lookouts(island, T)
	local rocks = island.Rocks
	for _, c in ipairs(rocks:GetChildren()) do if c.Name:match("^LookoutMesh_") then c:Destroy() end end
	local look, arch = template(T, "Lookout"), template(T, "Arch")
	local groups = {}
	for _, p in ipairs(rocks:GetChildren()) do
		local n = p:IsA("BasePart") and tonumber(p.Name:match("^Lookout_(%d+)_"))
		if n then
			groups[n] = groups[n] or {}
			table.insert(groups[n], p)
		end
	end
	local meshes = 0
	for n, g in pairs(groups) do
		local byName = {}
		for _, p in ipairs(g) do byName[p.Name] = p end
		local _, gname = groundAt(island, g[1].Position.X, g[1].Position.Z)
		local tpl = gname == "Snow" and template(T, "LookoutSnow") or look
		local A, B, Lt = byName[("Lookout_%d_pillarA"):format(n)], byName[("Lookout_%d_pillarB"):format(n)], byName[("Lookout_%d_lintel"):format(n)]
		for _, p in ipairs(g) do
			local suffix = p.Name:match("^Lookout_%d+_(.+)$")
			if suffix == "cap" or suffix == "moss" then
				p.Transparency = 1
			elseif p.CanCollide and suffix ~= "log" and not (A and (p == A or p == B or p == Lt)) then
				lookMesh(tpl, ("LookoutMesh_%d_%s"):format(n, suffix), p.CFrame, p.Size, rocks)
				p.Transparency = 1
				meshes += 1
			end
		end
		if A and B and Lt then
			-- one arch over the joint box of the two pillars and the lintel (all built on the same base CFrame)
			local base = A.CFrame * CFrame.new(13, -9.5, 0) -- island_v4_look high.arch: pillarA at base * (-13, 9.5, 0)
			lookMesh(arch, ("LookoutMesh_%d_arch"):format(n), base * CFrame.new(0, 12, 0), Vector3.new(36, 26, 11), rocks) -- y -1 .. 25
			A.Transparency, B.Transparency, Lt.Transparency = 1, 1, 1
			meshes += 1
		end
	end
	return ("lookouts: %d meshes over the tested steps"):format(meshes)
end

-- 1.2 trees and props ----------------------------------------------------------------------------------------------------
local TREE_TEMPLATE = {JungleTree = "TreeJungle", CoconutPalm = "TreePalm", Redwood = "TreeRedwood", Pine = "TreePine",
	Mangrove = "TreeMangrove"}
M.JUNGLE_BROAD_PCT = 55
local function nameYaw(name)
	local h = 0
	for i = 1, #name do h = (h * 31 + string.byte(name, i)) % 3600 end
	return math.rad(h / 10)
end
local function looksFolder(island, name)
	local f = island:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = island
	end
	f:ClearAllChildren()
	return f
end
local function lookPart(tpl, name, cf, size, parent)
	local m = tpl:Clone()
	m.Name = name
	m.Size = size
	m.CFrame = cf
	m.Anchored = true
	m.CanCollide, m.CanQuery, m.CanTouch = false, false, false
	m.Parent = parent
	return m
end

function M.trees(island, T)
	local f = looksFolder(island, "TreeLooks")
	local counts, needles, n = {}, 0, 0
	for _, tree in ipairs(island.Trees:GetChildren()) do
		local kind = tree.Name:match("^(%a+)_")
		local tname = kind and TREE_TEMPLATE[kind]
		if tname and tree:IsA("Model") then
			if kind == "JungleTree" and T:FindFirstChild("TreeJungleBroad") then
				local h = 0
				for i = 1, #tree.Name do h = (h * 31 + string.byte(tree.Name, i)) % 100 end
				if h < M.JUNGLE_BROAD_PCT then tname = "TreeJungleBroad" end
			end
			if kind == "Pine" then
				local _, g = groundAt(island, tree:GetPivot().Position.X, tree:GetPivot().Position.Z)
				if g == "Snow" then tname = "TreePineSnow" end
			end
			local cf, size = tree:GetBoundingBox()
			lookPart(template(T, tname), "TreeLook_" .. tree.Name, CFrame.new(cf.Position) * CFrame.Angles(0, nameYaw(tree.Name), 0), size, f)
			for _, d in ipairs(tree:GetDescendants()) do
				if d:IsA("BasePart") then
					if d.Name == "LookNeedles" and not d.CanCollide and not d.CanQuery then
						d:Destroy()
						needles += 1
					else
						d.Transparency = 1
					end
				end
			end
			counts[tname] = (counts[tname] or 0) + 1
			n += 1
			if n % 100 == 0 then task.wait() end
		end
	end
	local out = {}
	for k, v in pairs(counts) do table.insert(out, k .. " " .. v) end
	table.sort(out)
	return ("trees: %d looks (%s), %d LookNeedles removed"):format(n, table.concat(out, ", "), needles)
end

function M.props(island, T)
	local f = looksFolder(island, "PropLooks")
	local rock, ice, log = template(T, "PropRock"), template(T, "PropIceSpire"), template(T, "PropLog")
	local counts = {rock = 0, ice = 0, log = 0}
	for _, p in ipairs(island.Rocks:GetChildren()) do
		if p:IsA("BasePart") then
			local s = p.Size
			if p.Name:match("^Rock_") then
				lookPart(rock, "PropLook_" .. p.Name, p.CFrame, s, f)
				counts.rock += 1
				p.Transparency = 1
			elseif p.Name:match("^IceSpire_") then
				-- a spire is 4 parts (IceSpire_n, _mid, _tip, _shard): one look over the group, below
				p.Transparency = 1
			elseif p.Name:match("^Log_") then
				if s.Y >= s.X and s.Y >= s.Z then
					-- long side Y (island_v4_look 1.0 turned logs): the template's long side (Z) onto the part's Y
					lookPart(log, "PropLook_" .. p.Name, p.CFrame * CFrame.Angles(math.rad(90), 0, 0), Vector3.new(s.X, s.Z, s.Y), f)
				elseif s.X > s.Z then
					-- long side X: the template's Z turned onto the part's X
					lookPart(log, "PropLook_" .. p.Name, p.CFrame * CFrame.Angles(0, math.rad(90), 0), Vector3.new(s.Z, s.Y, s.X), f)
				else
					lookPart(log, "PropLook_" .. p.Name, p.CFrame, s, f)
				end
				counts.log += 1
				p.Transparency = 1
			end
		end
	end
	-- ice spires: one look per IceSpire_<n> group, over the group's world box
	local groups = {}
	for _, p in ipairs(island.Rocks:GetChildren()) do
		local n = p:IsA("BasePart") and p.Name:match("^IceSpire_(%d+)")
		if n then
			local c, h = p.Position, p.Size / 2
			local e = Vector3.new(math.abs(p.CFrame.RightVector.X) * h.X + math.abs(p.CFrame.UpVector.X) * h.Y + math.abs(p.CFrame.LookVector.X) * h.Z,
				math.abs(p.CFrame.RightVector.Y) * h.X + math.abs(p.CFrame.UpVector.Y) * h.Y + math.abs(p.CFrame.LookVector.Y) * h.Z,
				math.abs(p.CFrame.RightVector.Z) * h.X + math.abs(p.CFrame.UpVector.Z) * h.Y + math.abs(p.CFrame.LookVector.Z) * h.Z)
			local g = groups[n] or {min = c - e, max = c + e}
			g.min, g.max = g.min:Min(c - e), g.max:Max(c + e)
			groups[n] = g
		end
	end
	for n, g in pairs(groups) do
		local size = g.max - g.min
		lookPart(ice, "PropLook_IceSpire_" .. n, CFrame.new((g.min + g.max) / 2) * CFrame.Angles(0, nameYaw("IceSpire_" .. n), 0), size, f)
		counts.ice += 1
	end
	return ("props: rock %d, ice spire %d, log %d"):format(counts.rock, counts.ice, counts.log)
end

-- 1.4 plants and grass ---------------------------------------------------------------------------------------------------
M.FERN_R, M.GRASS_CELL, M.GRASS_W = 7, 10, 11
local function plantPart(tpl, name, cf, size, parent, shadow)
	local m = lookPart(tpl, name, cf, size, parent)
	m.CastShadow = shadow ~= false
	return m
end
-- greedy groups: take the first free part, add every free part within r of it
local function groupNear(list, r)
	local used, groups = {}, {}
	for i, p in ipairs(list) do
		if not used[i] then
			used[i] = true
			local g = {p}
			for j = i + 1, #list do
				if not used[j] then
					local d = list[j].Position - p.Position
					if Vector3.new(d.X, 0, d.Z).Magnitude <= r then
						used[j] = true
						table.insert(g, list[j])
					end
				end
			end
			table.insert(groups, g)
		end
	end
	return groups
end
function M.plants(island, T)
	local f = island.Decor
	local byKind = {}
	for _, p in ipairs(f:GetChildren()) do
		if p:IsA("BasePart") and not p.Name:match("^Plant") then
			byKind[p.Name] = byKind[p.Name] or {}
			table.insert(byKind[p.Name], p)
		end
	end
	local new, gone, counts = {}, {}, {}
	local function add(kind, tpl, cf, size, shadow)
		table.insert(new, {kind = kind, tpl = template(T, tpl), cf = cf, size = size, shadow = shadow})
		counts[kind] = (counts[kind] or 0) + 1
	end
	local function drop(list) for _, p in ipairs(list) do table.insert(gone, p) end end
	-- ferns
	for _, g in ipairs(groupNear(byKind.Fern or {}, M.FERN_R)) do
		local c = Vector3.zero
		for _, p in ipairs(g) do c += p.Position end
		c /= #g
		local w = 0
		for _, p in ipairs(g) do w = math.max(w, (Vector3.new(p.Position.X - c.X, 0, p.Position.Z - c.Z)).Magnitude + p.Size.Z / 2) end
		local y = groundAt(island, c.X, c.Z)
		add("Fern", "PlantFern", CFrame.new(c.X, y + 1.4, c.Z) * CFrame.Angles(0, nameYaw(("%d,%d"):format(math.floor(c.X), math.floor(c.Z))), 0), Vector3.new(w * 2, 3, w * 2), false)
		drop(g)
	end
	-- cactus: trunks are the 2-wide parts; arms go to the nearest trunk within 4.5
	local trunks, arms = {}, {}
	for _, p in ipairs(byKind.Cactus or {}) do
		if math.abs(p.Size.X - 2) < 0.01 then table.insert(trunks, p) else table.insert(arms, p) end
	end
	for _, t in ipairs(trunks) do
		local h = t.Size.Y
		local tpl = template(T, "PlantCactus")
		local k = h / tpl.Size.Y
		local bottom = t.Position.Y - h / 2
		add("Cactus", "PlantCactus", CFrame.new(t.Position.X, bottom + h / 2, t.Position.Z) * CFrame.Angles(0, select(2, t.CFrame:ToEulerAnglesYXZ()), 0), tpl.Size * k, true)
	end
	drop(trunks)
	drop(arms)
	-- reeds
	for _, g in ipairs(groupNear(byKind.Reed or {}, 4)) do
		local c, top, bottom = Vector3.zero, -math.huge, math.huge
		for _, p in ipairs(g) do
			c += p.Position
			top = math.max(top, p.Position.Y + p.Size.Y / 2)
			bottom = math.min(bottom, p.Position.Y - p.Size.Y / 2)
		end
		c /= #g
		local h = top - bottom
		add("Reed", "PlantReeds", CFrame.new(c.X, bottom + h / 2, c.Z) * CFrame.Angles(0, nameYaw(("%d,%d"):format(math.floor(c.X), math.floor(c.Z))), 0), Vector3.new(4, h, 4), true)
		drop(g)
	end
	-- bushes (+ flowers on them)
	local flowers = byKind.Flower or {}
	for _, b in ipairs(byKind.Bush or {}) do
		local r = b.Size.X / 2
		local flowered = false
		for _, q in ipairs(flowers) do
			local d = q.Position - b.Position
			if Vector3.new(d.X, 0, d.Z).Magnitude <= r then flowered = true end
		end
		add("Bush", flowered and "PlantBushFlower" or "PlantBush", b.CFrame, b.Size, true)
	end
	drop(byKind.Bush or {})
	drop(flowers)
	-- lily pads
	for _, l in ipairs(byKind.Lily or {}) do
		add("Lily", "PlantLily", CFrame.new(l.Position) * CFrame.Angles(0, nameYaw(("%d,%d"):format(math.floor(l.Position.X), math.floor(l.Position.Z))), 0), Vector3.new(l.Size.X, 0.3, l.Size.Z), false)
	end
	drop(byKind.Lily or {})
	-- driftwood (long side Y)
	for _, d in ipairs(byKind.Driftwood or {}) do
		local s = d.Size
		add("Driftwood", "PlantDriftwood", d.CFrame * CFrame.Angles(math.rad(90), 0, 0), Vector3.new(s.X * 1.6, s.Z * 1.2, s.Y), true)
	end
	drop(byKind.Driftwood or {})
	for _, p in ipairs(gone) do p:Destroy() end
	for i, e in ipairs(new) do
		plantPart(e.tpl, "Plant" .. e.kind, e.cf, e.size, f, e.shadow)
		if i % 200 == 0 then task.wait() end
	end
	island:SetAttribute("IslandDecorParts", #f:GetChildren())
	local out = {}
	for k, v in pairs(counts) do table.insert(out, k .. " " .. v) end
	table.sort(out)
	return ("plants: %d primitive parts -> %d looks (%s)"):format(#gone, #new, table.concat(out, ", "))
end

function M.grass(island, T)
	local f = looksFolder(island, "GrassLooks")
	local tpl = template(T, "PlantGrass")
	local n, blades = 0, 0
	for _, m in ipairs(island.TallGrass:GetChildren()) do
		if m:IsA("Model") then
			local cells = {}
			for _, b in ipairs(m:GetDescendants()) do
				if b:IsA("BasePart") then
					blades += 1
					b.Transparency = 1
					local key = ("%d,%d"):format(math.floor(b.Position.X / M.GRASS_CELL), math.floor(b.Position.Z / M.GRASS_CELL))
					local c = cells[key] or {sum = Vector3.zero, n = 0, foot = math.huge, top = -math.huge}
					c.sum += b.Position
					c.n += 1
					local h = b.Size.Y / 2 * math.abs(b.CFrame.UpVector.Y)
					c.foot = math.min(c.foot, b.Position.Y - h)
					c.top = math.max(c.top, b.Position.Y + h)
					cells[key] = c
				end
			end
			for key, c in pairs(cells) do
				local p = c.sum / c.n
				local h = math.max(2, c.top - c.foot)
				local clump = lookPart(tpl, "GrassLook_" .. m.Name, CFrame.new(p.X, c.foot + h / 2, p.Z) * CFrame.Angles(0, nameYaw(m.Name .. key), 0),
					Vector3.new(M.GRASS_W, h, M.GRASS_W), f)
				clump.CastShadow = false
				n += 1
			end
			if n % 300 == 0 then task.wait() end
		end
	end
	return ("grass: %d blades hidden, %d clumps"):format(blades, n)
end

-- 1.6 shadows off on the small looks --------------------------------------------------------------------------------------
function M.shadowsOff(island)
	local counts = {}
	for _, name in ipairs({"GrassLooks", "Decor", "PropLooks", "LedgeLooks"}) do
		local f = island:FindFirstChild(name)
		local n = 0
		if f then
			for _, d in ipairs(f:GetDescendants()) do
				if d:IsA("BasePart") and d.CastShadow then
					d.CastShadow = false
					n += 1
				end
			end
		end
		table.insert(counts, name .. " " .. n)
	end
	return "shadows off: " .. table.concat(counts, ", ")
end

-- 1.5 ground textures and rock ledges --------------------------------------------------------------------------------------
M.LEDGE_TOP = 12
function M.groundTextures(island)
	local n = 0
	for _, p in ipairs(island.Ground:GetChildren()) do
		if p:IsA("BasePart") and (p.Name == "Grass" or p.Name == "Meadow") then
			p.MaterialVariant = "MDA_Grass"
			n += 1
		end
	end
	return ("ground textures: %d grass parts"):format(n)
end

function M.ledges(island, T)
	local f = looksFolder(island, "LedgeLooks")
	local tpl = template(T, "RockLedge")
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = {island.Ground}
	local tops, walls = 0, 0
	for i, p in ipairs(island.Ground:GetChildren()) do
		if p:IsA("BasePart") and p.Name == "RockGround" then
			local s = p.Size
			local top = p.Position.Y + s.Y / 2
			local low = top
			for _, o in ipairs({{1, 0}, {-1, 0}, {0, 1}, {0, -1}, {1, 1}, {1, -1}, {-1, 1}, {-1, -1}}) do
				local q = (p.CFrame * CFrame.new(o[1] * (s.X / 2 + 1), 0, o[2] * (s.Z / 2 + 1))).Position
				local r = workspace:Raycast(Vector3.new(q.X, top + 1, q.Z), Vector3.new(0, -300, 0), rp)
				low = math.min(low, r and r.Position.Y or -2)
			end
			local rot = p.CFrame - p.Position
			lookPart(tpl, "LedgeTop", CFrame.new(p.Position.X, top - M.LEDGE_TOP / 2, p.Position.Z) * rot, Vector3.new(s.X + 0.4, M.LEDGE_TOP, s.Z + 0.4), f)
			tops += 1
			local wallTop = top - M.LEDGE_TOP + 1
			if low < wallTop - 0.5 then
				local h = wallTop - low
				lookPart(tpl, "LedgeWall", CFrame.new(p.Position.X, low + h / 2, p.Position.Z) * rot, Vector3.new(s.X + 0.2, h, s.Z + 0.2), f)
				walls += 1
			end
			p.Material = Enum.Material.Slate
			p.MaterialVariant = ""
			p.Transparency = 1
		end
		if i % 400 == 0 then task.wait() end
	end
	return ("ledges: %d tops, %d walls"):format(tops, walls)
end

return M
