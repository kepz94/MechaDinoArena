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
-- Undo: ServerStorage.DinoArcade_TestAreaBackup.DinoIsland_v4.3 (built by island_v4_look 1.2, untouched).
-- Usage (Studio Edit): local M = <this chunk>; local T = game.ServerStorage.IslandMeshTemplates
--   M.landmarks(workspace.DinoIsland, T); M.lookouts(workspace.DinoIsland, T)
local M = {}
M.VERSION = "1.1"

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

return M
