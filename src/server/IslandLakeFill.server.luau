-- IslandLakeFill v1.0 (Mecha Dino Arena) — the island's inland lakes become flat grass (Script, ServerScriptService).
-- Kepu 2026-12-09 20:19 "Let's remove the water on the island, there's no point for that"; picks "Inland lakes only" (the ocean
--   around the island stays) and "Fill with grass, flat".
-- Found in Studio 2026-12-09: the lakes are 48 parts "LakeWater" (SmoothPlastic, no collide, top -0.8, no rotation) directly in
--   Workspace.DinoIsland.Ground over pits of "Shallows" floors (tops -2 .. -45.8); WaterSwim 1.1 fills Terrain water in columns
--   under every "Water" / "LakeWater" surface at start. The ocean is the separate "Water" / "Seabed" parts (left alone).
-- At start, while script attribute IslandLakeFillEnabled ~= false (default true, read at start only):
--   * every BasePart named "LakeWater" that is a direct child of Workspace.DinoIsland.Ground is moved into the Folder
--     ServerStorage.IslandLakesRemoved (kept, not destroyed), so nothing finds a lake any more (WaterSwim surfaces, Survival /
--     IdleAnimation drinking, HardpointServer / BotServer water checks);
--   * for each one a Part "LakeFill" goes into Workspace.DinoIsland.Ground: the lake's X / Z footprint, from IslandLakeFillBottom
--     (-50) up to IslandLakeFillTop (0, the Meadow ground height), anchored, collidable, Material and Color of the first "Grass"
--     part in Ground (fallback Plastic rgb(90, 154, 59)), so it is ground for every ground ray that includes Ground;
--   * Terrain water inside each lake box (footprint, y IslandLakeFillBottom - 4 .. IslandLakeFillTop + 4, grid-aligned to 4) is
--     replaced with Air now and again 5, 15 and 30 s later, so WaterSwim's lake columns are gone whichever script ran first.
--   The ocean "Water" parts and the Terrain water outside the lake boxes are not touched.
-- false at start = nothing happens (the lakes stay as before). Diagnostics: IslandLakeFillVersion, IslandLakeFillState ("off" /
--   "on" / "noGround"), IslandLakeFillLakes (lakes filled), IslandLakeFillVoxels (lake boxes cleared of Terrain water).
local ServerStorage = game:GetService("ServerStorage")

local VERSION = "1.0"
script:SetAttribute("IslandLakeFillVersion", VERSION)
for k, v in pairs({IslandLakeFillEnabled = true, IslandLakeFillTop = 0, IslandLakeFillBottom = -50}) do
	if script:GetAttribute(k) == nil then script:SetAttribute(k, v) end
end
script:SetAttribute("IslandLakeFillState", "off")
if script:GetAttribute("IslandLakeFillEnabled") == false then return end

local island = workspace:WaitForChild("DinoIsland", 60)
local ground = island and island:WaitForChild("Ground", 60)
if not ground then
	script:SetAttribute("IslandLakeFillState", "noGround")
	return
end

local top = tonumber(script:GetAttribute("IslandLakeFillTop")) or 0
local bottom = tonumber(script:GetAttribute("IslandLakeFillBottom")) or -50
local material, color = Enum.Material.Plastic, Color3.fromRGB(90, 154, 59)
local grass = ground:FindFirstChild("Grass")
if grass and grass:IsA("BasePart") then material, color = grass.Material, grass.Color end

local store = ServerStorage:FindFirstChild("IslandLakesRemoved")
if not store then
	store = Instance.new("Folder")
	store.Name = "IslandLakesRemoved"
	store.Parent = ServerStorage
end

local lakes = {}
for _, p in ipairs(ground:GetChildren()) do
	if p:IsA("BasePart") and p.Name == "LakeWater" then table.insert(lakes, p) end
end

local cleared = 0
local function snap(v, down) -- to the 4-stud Terrain grid
	if down then return math.floor(v / 4) * 4 end
	return math.ceil(v / 4) * 4
end
for _, p in ipairs(lakes) do
	local cx, cz, sx, sz = p.Position.X, p.Position.Z, p.Size.X, p.Size.Z
	local fill = Instance.new("Part")
	fill.Name = "LakeFill"
	fill.Anchored = true
	fill.CanCollide = true
	fill.Material = material
	fill.Color = color
	fill.TopSurface, fill.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	fill.Size = Vector3.new(sx, top - bottom, sz)
	fill.CFrame = CFrame.new(cx, (top + bottom) / 2, cz)
	fill.Parent = ground
	p.Parent = store
	local ok = pcall(function()
		local region = Region3.new(Vector3.new(snap(cx - sx / 2, true), snap(bottom - 4, true), snap(cz - sz / 2, true)),
			Vector3.new(snap(cx + sx / 2, false), snap(top + 4, false), snap(cz + sz / 2, false)))
		workspace.Terrain:ReplaceMaterial(region, 4, Enum.Material.Water, Enum.Material.Air)
	end)
	if ok then cleared += 1 end
end

-- WaterSwim may fill its columns after this script: clear the lake boxes again at 5, 15 and 30 s
for _, delayS in ipairs({5, 15, 30}) do task.delay(delayS, function()
	for _, f in ipairs(ground:GetChildren()) do
		if f.Name == "LakeFill" and f:IsA("BasePart") then
			pcall(function()
				local mn, mx = f.Position - f.Size / 2, f.Position + f.Size / 2
				workspace.Terrain:ReplaceMaterial(Region3.new(Vector3.new(snap(mn.X, true), snap(mn.Y - 4, true), snap(mn.Z, true)),
					Vector3.new(snap(mx.X, false), snap(mx.Y + 4, false), snap(mx.Z, false))), 4, Enum.Material.Water, Enum.Material.Air)
			end)
		end
	end
end) end

script:SetAttribute("IslandLakeFillLakes", #lakes)
script:SetAttribute("IslandLakeFillVoxels", cleared)
script:SetAttribute("IslandLakeFillState", "on")
