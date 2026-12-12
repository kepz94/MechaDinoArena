-- SkillTreeTrooNewParts.spec v1.0 (Mecha Dino Arena) — the Troodon's new parts in ServerStorage.DinoArcade.SkillTree 2.7
-- (plan docs/plans/TROODON_NEW_PARTS_v1.0.md Task 1, MDA-664): Orbit Pods (oorbit, attack) and Swap Pod (oswap, speed), button
-- parts unlocked whole (one number set = the pick sheet's star column, Kepu red-team call 1). Run in Studio Edit (copy in
-- ServerStorage.DinoArcadeTools.SkillTreeTrooNewParts_spec, clone + require); returns "PASS n" or "FAIL ...".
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
local function eq(name, got, want, tol)
	local good
	if type(want) == "number" and type(got) == "number" then good = math.abs(got - want) <= (tol or 1e-9) else good = got == want end
	if good then passes += 1 else table.insert(fails, ("%s: got %s want %s"):format(name, tostring(got), tostring(want))) end
end
local P = ST.PATHS
local NO_UP = "No upgrade (parts are unlocked whole)"

eq("TROO_NEW_PARTS", ST.TROO_NEW_PARTS, true)
local ROWS = {oorbit = {"Orbit Pods", "attack"}, oswap = {"Swap Pod", "speed"}}
for id, w in pairs(ROWS) do
	eq(id .. " exists", P[id] ~= nil, true)
	if P[id] then
		eq(id .. " name", P[id].name, w[1])
		eq(id .. " area", P[id].area, w[2])
		eq(id .. " mech", P[id].mech, true)
		eq(id .. " not soon", P[id].soon == true, false)
		eq(id .. " dino", P[id].dino, "Troodon")
		eq(id .. " live", ST.LIVE_MECH[id], true)
		eq(id .. " owner", ST.OWNER[id], "Troodon")
		eq(id .. " button", ST.BUTTONS[id], true)
		eq(id .. " steps", #P[id].steps, 4)
		for i = 2, 4 do eq(id .. " step " .. i, P[id].steps[i], NO_UP) end
		eq(id .. " step 1 no em dash", P[id].steps[1]:find("\u{2014}") == nil, true)
		eq(id .. " in order", table.find(ST.PATH_ORDER, id) ~= nil, true)
		local inArea = false
		for _, a in ipairs(ST.AREAS) do
			if a.id == w[2] then for _, p in ipairs(a.paths) do if p.id == id then inArea = true end end end
		end
		eq(id .. " in area", inArea, true)
		eq(id .. " canBuy troodon", (ST.canBuy({}, id, 5, "Troodon")), true)
		eq(id .. " canBuy raptor", select(2, ST.canBuy({}, id, 5, "Raptor")), "otherDino")
	end
end
eq("oorbit text", P.oorbit and P.oorbit.steps[1], "Button: your hip drum flings 4 spore pods that circle you 12 studs out for 6 s. An enemy that touches one pops it: 10 damage, knocked 6 studs back, 30% slower for 1 s. A dino latched on or within 4 studs pops one at once and is shaken off. When the 6 s end, pods left fly at the nearest enemy within 40 studs. Recharges in 11.9 s")
eq("oswap text", P.oswap and P.oswap.steps[1], "Button: your head beacon loads a swap pod and you throw it up to 81 studs. Hit a dino and you swap places: enemies are dazed 0.5 s, squadmates are not. A miss gives back half the recharge. Recharges in 11.9 s")

-- effects: bought (any step >= 1) = the one set; unbought / other dinos = off values
local ON = {oOrbitPods = 4, oOrbitRadius = 12, oOrbitTime = 6, oOrbitDamage = 10, oOrbitKnock = 6, oOrbitSlowMul = 0.7, oOrbitSlowTime = 1,
	oOrbitClose = 4, oOrbitFling = 40, oOrbitCooldown = 11.9, oSwapRange = 81, oSwapSpeed = 120, oSwapDaze = 0.5, oSwapSquad = true, oSwapCooldown = 11.9}
local OFF = {oOrbitPods = 0, oOrbitRadius = 0, oOrbitTime = 0, oOrbitDamage = 0, oOrbitKnock = 0, oOrbitSlowMul = 1, oOrbitSlowTime = 0,
	oOrbitClose = 0, oOrbitFling = 0, oOrbitCooldown = 0, oSwapRange = 0, oSwapSpeed = 0, oSwapDaze = 0, oSwapSquad = false, oSwapCooldown = 0}
local e1 = ST.effects({oorbit = 1, oswap = 1}, "Troodon")
for k, v in pairs(ON) do eq("on " .. k, e1[k], v) end
local e4 = ST.effects({oorbit = 4, oswap = 4}, "Troodon")
for k, v in pairs(ON) do eq("star " .. k, e4[k], v) end
local e0 = ST.effects({}, "Troodon")
for k, v in pairs(OFF) do eq("unbought " .. k, e0[k], v) end
local er = ST.effects({oorbit = 1, oswap = 1}, "Raptor")
for k, v in pairs(OFF) do eq("raptor " .. k, er[k], v) end
-- only one bought: the other stays off
local eo = ST.effects({oorbit = 1}, "Troodon")
eq("orbit only pods", eo.oOrbitPods, 4)
eq("orbit only swap", eo.oSwapRange, 0)
-- switch off at run time: no new fields (2.6 exactly)
ST.TROO_NEW_PARTS = false
local ex = ST.effects({oorbit = 1, oswap = 1}, "Troodon")
eq("off oOrbitPods nil", ex.oOrbitPods, nil)
eq("off oSwapRange nil", ex.oSwapRange, nil)
ST.TROO_NEW_PARTS = true
-- the live Troodon parts are unchanged
local el = ST.effects({osleep = 1, osentry = 1}, "Troodon")
eq("sleep range kept", el.oSleepRange, 120)
eq("sentry total kept", el.oSentryTotal, 20)

if #fails > 0 then return "FAIL " .. #fails .. " / " .. (#fails + passes) .. ": " .. table.concat(fails, " | ") end
return "PASS " .. passes
