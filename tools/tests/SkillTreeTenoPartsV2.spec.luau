-- SkillTree 2.1 / 2.2 spec (Teno Parts v2.0 builds 1 + 2, MDA-634; MDA-630 / MDA-631 / MDA-638): run in Studio Edit (loadstring(Source)()); requires a
-- clone of ServerStorage.DinoArcade.SkillTree so the live module's cache is untouched. Returns "PASS n" or "FAIL n" + lines.
local ok, ST = pcall(function()
	local src = game:GetService("ServerStorage").DinoArcade.SkillTree
	local c = src:Clone()
	c.Parent = src.Parent
	local m = require(c)
	c:Destroy()
	return m
end)
if not ok then return "FAIL require: " .. tostring(ST) end
local fails, n = {}, 0
local function eq(name, got, want) n += 1 if got ~= want then table.insert(fails, name .. ": got " .. tostring(got) .. " want " .. tostring(want)) end end
eq("flag", ST.TENO_PARTS_V2, true)
local DL = ST.TENO_DRILL_LIVE == true -- SkillTree 2.2: true (build 2)
eq("drill flag is a bool", type(ST.TENO_DRILL_LIVE), "boolean")
-- retired
for _, id in ipairs({"tstomp", "tbellow", "tchallenge"}) do
	eq(id .. " sees teno", ST.seesPath(id, "Teno"), false)
	eq(id .. " isPart", ST.isPart(id, "Teno"), false)
	eq(id .. " live", ST.LIVE_MECH[id], nil)
end
local u = ST.unlockSteps({tstomp = 1, tbellow = 1, tchallenge = 1, tgrab = 1, tfault = 1, tsaw = 1}, "Teno", {})
eq("unlock tstomp", u.tstomp or 0, 0)
eq("unlock tbellow", u.tbellow or 0, 0)
eq("unlock tchallenge", u.tchallenge or 0, 0)
eq("unlock tgrab", u.tgrab, 1)
eq("unlock tfault", u.tfault, 1)
eq("unlock tsaw", u.tsaw, 1)
local lo = ST.sanitizeLoadout({"tstomp", "tfault", "tbellow", "tsaw"}, {tstomp = 1, tbellow = 1, tfault = 1, tsaw = 1}, "Teno")
local has = {}
for _, id in pairs(lo) do has[id] = true end
eq("loadout drops tstomp", has.tstomp, nil)
eq("loadout drops tbellow", has.tbellow, nil)
eq("loadout keeps tfault", has.tfault, true)
eq("loadout keeps tsaw", has.tsaw, true)
-- new parts
for _, id in ipairs({"tfault", "tsaw", "tdrill"}) do
	local c = 0
	for _, p in ipairs(ST.PATH_ORDER) do if p == id then c += 1 end end
	eq(id .. " in order once", c, 1)
	eq(id .. " teno sees", ST.seesPath(id, "Teno"), true)
	for _, d in ipairs({"TRex", "Raptor", "Pachy", "Herrera", "Dilo", "Therizino", "Troodon"}) do eq(id .. " not " .. d, ST.isPart(id, d), false) end
	eq(id .. " button", ST.BUTTONS[id], true)
	eq(id .. " no em dash", (table.concat(ST.PATHS[id].steps, " ")):find("\u{2014}") == nil, true)
end
eq("tfault isPart", ST.isPart("tfault", "Teno"), true)
eq("tsaw isPart", ST.isPart("tsaw", "Teno"), true)
eq("tfault live", ST.LIVE_MECH.tfault, true)
eq("tsaw live", ST.LIVE_MECH.tsaw, true)
eq("tdrill live", ST.LIVE_MECH.tdrill, DL and true or nil)
eq("tdrill soon", ST.PATHS.tdrill.soon, (not DL) and true or nil)
eq("tdrill isPart", ST.isPart("tdrill", "Teno"), DL)
eq("tfault area", ST.PATHS.tfault.area, "attack")
eq("tsaw area", ST.PATHS.tsaw.area, "attack")
eq("tdrill area", ST.PATHS.tdrill.area, "speed")
-- effects at step 1 and step 4 are the same
for _, st in ipairs({1, 4}) do
	local e = ST.effects({tfault = st, tsaw = st, tdrill = st}, "Teno")
	eq("faultDamage " .. st, e.faultDamage, 15) eq("faultLength " .. st, e.faultLength, 40) eq("faultWidth " .. st, e.faultWidth, 6)
	eq("faultSpeed " .. st, e.faultSpeed, 100) eq("faultSlowMul " .. st, e.faultSlowMul, 0.6) eq("faultSlowTime " .. st, e.faultSlowTime, 2)
	eq("faultCooldown " .. st, e.faultCooldown, 12)
	eq("sawDamage " .. st, e.sawDamage, 10) eq("sawRange " .. st, e.sawRange, 50) eq("sawCooldown " .. st, e.sawCooldown, 9)
	if DL then
		eq("drillRunMul " .. st, e.drillRunMul, 1.5) eq("drillTime " .. st, e.drillTime, 2.6) eq("drillDamage " .. st, e.drillDamage, 10)
		eq("drillRadius " .. st, e.drillRadius, 10) eq("drillKnockUp " .. st, e.drillKnockUp, 1) eq("drillPopStun " .. st, e.drillPopStun, 1)
		eq("drillCooldown " .. st, e.drillCooldown, 14)
	else
		eq("drill off " .. st, e.drillTime, 0) eq("drillRunMul off " .. st, e.drillRunMul, 1)
	end
end
local e0 = ST.effects({}, "Teno")
eq("drill off", e0.drillTime, 0) eq("drill mul off", e0.drillRunMul, 1)
eq("fault off", e0.faultDamage, 0) eq("fault slow off", e0.faultSlowMul, 1) eq("saw off", e0.sawDamage, 0)
local eR = ST.effects({tfault = 1, tsaw = 1}, "Raptor")
eq("raptor drill 0", ST.effects({tdrill = 1}, "Raptor").drillTime or 0, 0)
eq("raptor fault 0", eR.faultDamage, 0) eq("raptor saw 0", eR.sawDamage, 0)
local eS = ST.effects({tstomp = 1, tbellow = 1, tchallenge = 1}, "Teno")
eq("stomp effects 0", eS.stompDamage or 0, 0) eq("bellow effects 0", eS.bellowRange or 0, 0)
-- Front Claws (Claw Slam slow only)
eq("frontclaws star", ST.PATHS.frontclaws.steps[4], "A Claw Slam hit slows the target 30% for 1.5 s")
for i = 1, 4 do eq("frontclaws no scratch " .. i, ST.PATHS.frontclaws.steps[i]:lower():find("scratch hits") == nil, true) end
-- refund
eq("refund 2", ST.tenoV2Refund({tstomp = 1, tbellow = 3, tgrab = 1}), 20)
eq("refund 3", ST.tenoV2Refund({tstomp = 1, tbellow = 1, tchallenge = 1}), 30)
eq("refund 0", ST.tenoV2Refund({tgrab = 1}), 0)
eq("refund nil", ST.tenoV2Refund(nil), 0)
eq("refund price", ST.tenoV2Refund({tstomp = 1}, 12), 12)
return (#fails == 0 and "PASS " or "FAIL ") .. n .. (#fails > 0 and ("\n" .. table.concat(fails, "\n")) or "")
