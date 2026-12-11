-- SkillTreeDiloRework.spec v1.0 (Mecha Dino Arena) — SkillTree 2.3 Dilo Parts Rework (MDA-640, plan
-- docs/plans/DILO_PARTS_REWORK_v1.0.md Task 1). Run in Studio Edit (copy in ServerStorage.DinoArcadeTools, clone + require);
-- returns "PASS n" or "FAIL ...". Two clones: the live one (DILO_REWORK true) and one with DILO_REWORK false (= 2.2).
local function setSrc(c, s) -- SkillTree is over the 200000-char Source limit: write through ScriptEditorService
	game:GetService("ScriptEditorService"):UpdateSourceAsync(c, function() return s end)
end
local function load(off)
	local src = game.ServerStorage.DinoArcade.SkillTree
	local c = src:Clone()
	c.Parent = src.Parent
	if off then
		local s = c.Source
		local a, b = s:find("SkillTree.DILO_REWORK = true", 1, true)
		if not a then error("DILO_REWORK line not found") end
		setSrc(c, s:sub(1, a - 1) .. "SkillTree.DILO_REWORK = false" .. s:sub(b + 1))
	end
	c.Parent = src.Parent
	local m = require(c)
	c:Destroy()
	return m
end
local ok, ST = pcall(load, false)
if not ok then return "FAIL require: " .. tostring(ST) end
local ok2, OFF = pcall(load, true)
if not ok2 then return "FAIL require off: " .. tostring(OFF) end
local fails, passes = {}, 0
local function eq(name, got, want, tol)
	local good
	if type(want) == "number" and type(got) == "number" then good = math.abs(got - want) <= (tol or 1e-9) else good = got == want end
	if good then passes += 1 else table.insert(fails, ("%s: got %s want %s"):format(name, tostring(got), tostring(want))) end
end
eq("switch", ST.DILO_REWORK, true)
eq("off switch", OFF.DILO_REWORK, false)
local NAMES = {dspine = {"Barb Nova", "Spine Burst"}, dpump = {"Antidote Blast", "Antivenom Pump"}, djets = {"Venom Wake", "Spring Jets"}}
for id, n in pairs(NAMES) do
	eq(id .. " name", ST.PATHS[id].name, n[1])
	eq(id .. " off name", OFF.PATHS[id].name, n[2])
	eq(id .. " steps", #ST.PATHS[id].steps, 4)
	eq(id .. " step 2", ST.PATHS[id].steps[2], "No upgrade (parts are unlocked whole)")
	eq(id .. " text no em dash", ST.PATHS[id].steps[1]:find("\u{2014}", 1, true) == nil, true)
	eq(id .. " still live", ST.LIVE_MECH[id], true)
	eq(id .. " owner", ST.OWNER[id], "Dilo")
end
local function E(steps, dino) return ST.effects(steps, dino or "Dilo") end
local all = {dspine = 4, dpump = 4, djets = 4}
local e = E(all)
local WANT = {dSpineCount = 12, dSpineDamage = 7, dSpineRange = 44, dSpineVenom = false, dSpineCooldown = 12, dNovaRings = 2,
	dNovaGap = 0.4, dNovaKnock = 14, dNovaKnockRadius = 14, dNovaSlowMul = 0.7, dNovaSlowTime = 1.5, dNovaMaxHits = 3,
	dPumpHeal = 20, dPumpImmune = 0, dPumpCooldown = 18, dBlastRadius = 25, dBlastKnock = 16, dBlastKnockRadius = 14, dBlastDaze = 0.5,
	dJetsTrail = 5, dWakeSlowMul = 0.7, dWakeSlowTime = 1}
for k, v in pairs(WANT) do eq("on " .. k, e[k], v) end
eq("step 1 same as 4", E({dspine = 1}).dNovaKnock, 14)
local e0 = E({})
local OFFV = {dSpineCount = 0, dNovaRings = 0, dNovaSlowMul = 1, dPumpHeal = 0, dBlastRadius = 0, dJetsTrail = 0, dWakeSlowMul = 1}
for k, v in pairs(OFFV) do eq("unbought " .. k, e0[k], v) end
local er = E(all, "Raptor")
eq("raptor dNovaKnock", er.dNovaKnock, 0); eq("raptor dBlastRadius", er.dBlastRadius, 0); eq("raptor dWakeSlowMul", er.dWakeSlowMul, 1)
-- the dash itself unchanged
local o = OFF.effects(all, "Dilo")
for _, k in ipairs({"dJetsDist", "dJetsCharges", "dJetsCooldown"}) do eq("dash " .. k, e[k], o[k]) end
-- off clone = 2.2 numbers and no rework fields
eq("off dSpineCount", o.dSpineCount, 12); eq("off dSpineDamage", o.dSpineDamage, 4); eq("off dPumpImmune", o.dPumpImmune, 4)
eq("off dNovaKnock", o.dNovaKnock, nil); eq("off dJetsTrail", o.dJetsTrail, 6)
-- other dinos: every field except the new d* ones identical between the clones
for _, dino in ipairs({"Raptor", "Pachy", "Teno", "Therizino", "Herrera", "TRex"}) do
	local a, b = ST.effects({}, dino), OFF.effects({}, dino)
	local diff = {}
	for k, v in pairs(b) do if a[k] ~= v then table.insert(diff, k) end end
	for k in pairs(a) do if b[k] == nil and not k:match("^d[A-Z]") then table.insert(diff, k .. "(new)") end end
	eq(dino .. " unchanged", #diff == 0 and "same" or table.concat(diff, ","), "same")
end
if #fails > 0 then return "FAIL " .. #fails .. "/" .. (#fails + passes) .. "\n" .. table.concat(fails, "\n") end
return "PASS " .. passes
