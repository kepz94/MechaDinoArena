-- SkillTreeUnlockFull.spec v1.0 (Mecha Dino Arena) — SkillTree 1.99 fullSteps / UNLOCK_FULL (Kepu 2026-12-07 "2.": unlocked parts at
-- full power). Run in Studio Edit (clone + require of ServerStorage.DinoArcade.SkillTree); returns "PASS n" or "FAIL ...".
local ok, ST = pcall(function()
	local src = game.ServerStorage.DinoArcade.SkillTree
	local c = src:Clone()
	c.Parent = src.Parent
	local m = require(c)
	c:Destroy()
	return m
end)
if not ok then return "FAIL require: " .. tostring(ST) end
local fails, passes = {}, 0
local function eq(name, got, want)
	if got == want then passes += 1 else table.insert(fails, ("%s: got %s want %s"):format(name, tostring(got), tostring(want))) end
end
eq("flag", ST.UNLOCK_FULL, true)
eq("step", ST.UNLOCK_FULL_STEP, 4)
local f = ST.fullSteps({a = 1, b = 0, c = 3, d = "x"})
eq("1 -> 4", f.a, 4)
eq("0 stays 0", f.b, 0)
eq("3 -> 4", f.c, 4)
eq("non-number -> 0", f.d, 0)
eq("nil -> empty", next(ST.fullSteps(nil)), nil)
-- unlockSteps itself unchanged
local u = ST.unlockSteps({thrusters = 1, regen = 4}, "Raptor")
eq("unlockSteps thrusters", u.thrusters, 1)
eq("unlockSteps regen (stat row)", u.regen, 0)
local full = ST.fullSteps(u)
eq("full thrusters", full.thrusters, 4)
eq("full regen", full.regen, 0)
eq("full cloak unowned", full.cloak, 0)
local e1 = ST.effects(u, "Raptor")
local e4 = ST.effects(full, "Raptor")
eq("level 1 charges", e1.dashCharges, 1)
eq("full charges", e4.dashCharges, 2)
eq("full dist", e4.dashDist, 50)
eq("full hop", e4.dashHop, 25)
for _, dino in ipairs({"Raptor", "Pachy", "Herrera", "Teno", "Therizino", "Dilo", "Troodon"}) do
	local all = {}
	for _, id in ipairs(ST.PATH_ORDER) do all[id] = 1 end
	local okE, e = pcall(ST.effects, ST.fullSteps(ST.unlockSteps(all, dino)), dino)
	eq("effects " .. dino, okE and type(e) == "table", true)
end
-- switch off = plain copy
ST.UNLOCK_FULL = false
eq("off: 1 stays 1", ST.fullSteps({a = 1}).a, 1)
ST.UNLOCK_FULL = true
if #fails > 0 then return "FAIL " .. #fails .. ": " .. table.concat(fails, " | ") end
return "PASS " .. passes
