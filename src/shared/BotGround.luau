-- BotGround v1.0 (Mecha Dino Arena) — ground under a knocked-back bot, with the island's trees left out.
-- ServerStorage.DinoArcade.BotGround (ModuleScript). MDA-621. Kepu 2026-12-09 17:02 "I was watching a patchy fight a teno and
-- it's sinking through the map as it's walking totally disappears then pops up out of nowhere somewhere else"; 17:32 "Yes"
-- (apply the TenoAttackServer 1.12 fix to the other knockback scripts, each behind its own switch).
-- Why (Studio 2026-12-09): a ground ray cast from 40-60 studs over a bot stops on a tree canopy when the bot stands under a
--   tree (JungleTree_57: canopy y 53.0 over a root at 17.7 -> lift -35.3); the bot is then slid to landing ground + a negative
--   lift = under the map. A landing ray that stops on a canopy sets the bot on top of the tree.
-- API (every ray: Exclude filter = the caller's own exclude list + Workspace.DinoIsland.Trees; nothing else changes):
--   BotGround.lift(start, exclude) -> number: the root's height over the ground right under it (a ray down from 1 stud over
--     the root, 160 studs), never under 0; 3 when nothing is below.
--   BotGround.groundY(x, z, topY, len, exclude, fallback) -> number: the ground's Y on the column (x, z), ray down from topY
--     for len studs; fallback when nothing is hit.
--   BotGround.fit(owner, prefix, start, land, topY, len, exclude, oldLift, oldLandY, keepLift) -> lift, landY: the caller's
--     own lift and root landing height recomputed: lift = BotGround.lift (or oldLift when keepLift is true), landY =
--     groundY(land.X, land.Z, topY, len, exclude, start.Y - lift) + lift. When the owner script's attribute
--     <prefix>SkipTreesEnabled is false it returns oldLift, oldLandY unchanged (the caller's previous version). Diagnostics on
--     the owner script: <prefix>TreeSkips (count of calls whose lift or landing differed from the old by more than 0.5 studs),
--     <prefix>LastLift (studs, the last lift used).
local M = {}
M.Version = "1.0"

local UP1 = Vector3.new(0, 1, 0)
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude

local function withTrees(exclude)
	local list = exclude and table.clone(exclude) or {}
	local isl = workspace:FindFirstChild("DinoIsland")
	local trees = isl and isl:FindFirstChild("Trees")
	if trees then table.insert(list, trees) end
	params.FilterDescendantsInstances = list
	return params
end

function M.lift(start, exclude)
	local g = workspace:Raycast(start + UP1, Vector3.new(0, -160, 0), withTrees(exclude))
	return math.max(0, g and (start.Y - g.Position.Y) or 3)
end

function M.groundY(x, z, topY, len, exclude, fallback)
	local g = workspace:Raycast(Vector3.new(x, topY, z), Vector3.new(0, -len, 0), withTrees(exclude))
	return g and g.Position.Y or fallback
end

function M.fit(owner, prefix, start, land, topY, len, exclude, oldLift, oldLandY, keepLift)
	if owner:GetAttribute(prefix .. "SkipTreesEnabled") == false then return oldLift, oldLandY end
	local lift = keepLift and oldLift or M.lift(start, exclude)
	local landY = M.groundY(land.X, land.Z, topY, len, exclude, start.Y - lift) + lift
	if math.abs(lift - oldLift) > 0.5 or math.abs(landY - oldLandY) > 0.5 then
		owner:SetAttribute(prefix .. "TreeSkips", (owner:GetAttribute(prefix .. "TreeSkips") or 0) + 1)
	end
	owner:SetAttribute(prefix .. "LastLift", math.floor(lift * 10 + 0.5) / 10)
	return lift, landY
end

return M
