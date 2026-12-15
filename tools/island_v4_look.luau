-- island_v4_look v1.0 (Mecha Dino Arena) — Island 4.2 "look pass" for the 4.1 island (Kepu 2026-12-15 16:12 "Better models",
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
-- Usage (Studio Edit, plugin context): local L = <this chunk>; L.dressIsland(workspace.DinoIsland) -> counts table.
local L = {}
L.VERSION = "1.0"

local H = function(n) return Color3.fromHex(n) end
L.C = {
	bark = H("6B4A2E"), barkDark = H("553A23"), barkLight = H("80593A"),
	redBark = H("8A4B2E"), redBarkDark = H("6E3A22"),
	leaf = H("3E8E3A"), leafDark = H("2F7A30"), leafLight = H("58A845"),
	mangBark = H("6B5A3E"), mangLeaf = H("4E7A3A"), mangLeafDark = H("3F6630"),
	palmTrunk = H("B08A5A"), palmRing = H("8F6D43"), frond = H("4FA83C"), frondDark = H("3D8F2F"), coconut = H("5A3D22"),
	log = H("6B4A2E"), logRed = H("8A4B2E"),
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

function dress.Pine(m, rng)
	for _, p in ipairs(m:GetChildren()) do
		if p:IsA("BasePart") and p.Name:match("^Trunk%d") then
			cyl(p)
			p.Color = p.Name == "Trunk2" and C.barkDark or C.bark
		end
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
		end
	end
	return n
end

function L.dressTree(m)
	local kind = m.Name:match("^(%a+)_%d+$")
	local f = kind and dress[kind]
	if not f then return nil end
	local idx = tonumber(m.Name:match("_(%d+)$")) or 0
	f(m, Random.new(9100 + idx * 7 + #kind))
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

return L
