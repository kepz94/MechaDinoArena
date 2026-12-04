-- SkillTree 1.97 spec: Scent Sense removed from the Raptor (run in Studio Edit: require ServerStorage.DinoArcade.SkillTree).
local ST = require(game:GetService("ServerStorage").DinoArcade.SkillTree)
local fails, n = {}, 0
local function eq(name, got, want) n += 1 if got ~= want then table.insert(fails, name .. ": got " .. tostring(got) .. " want " .. tostring(want)) end end
eq("flag", ST.RAPTOR_SCENT_GONE, true)
eq("sees raptor", ST.seesPath("scent", "Raptor"), false)
eq("sees all", ST.seesPath("scent", "All"), false)
eq("isPart", ST.isPart("scent", "Raptor"), false)
eq("live", ST.LIVE_MECH.scent, nil)
local u = ST.unlockSteps({scent = 4, screech = 2}, "Raptor", {scent = true})
eq("unlock scent", u.scent, 0)
eq("unlock screech", u.screech, 1)
local kit = 0
for _, id in ipairs(ST.PATH_ORDER) do if ST.isPart(id, "Raptor") then kit += 1 end end
eq("raptor kit", kit, 7)
for _, id in ipairs({"adrenaline", "blade", "screech", "shield", "cloak", "thrusters", "traps"}) do eq(id .. " part", ST.isPart(id, "Raptor"), true) end
local e = ST.effects(ST.unlockSteps({}, "Raptor", {scent = true}), "Raptor")
eq("effects radius", e.scentRadius, 0)
return (#fails == 0 and "PASS " or "FAIL ") .. n .. (#fails > 0 and ("\n" .. table.concat(fails, "\n")) or "")
