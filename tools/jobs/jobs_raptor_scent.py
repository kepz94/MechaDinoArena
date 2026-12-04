"""Raptor kit: Scent Sense removed (Kepu 2026-12-04 16:56). Run: python3 -I tools/launch_patch.py <outdir> <this file>"""
JOBS = {}
T = []
a = '''	return out
end

return SkillTree
'''
T.append((a, '''	return out
end

-- v1.97 (Raptor kit, Kepu 2026-12-04 16:56 "let's work on some Dino kits, the Raptor specifically. The scent thingy is unnecessary"):
--   with SkillTree.RAPTOR_SCENT_GONE (true) Scent Sense ("scent") is shown to nobody, like Dart Launcher / Pack Beacon (dino and OWNER
--   "none"), and is no live part (LIVE_MECH.scent = nil). So seesPath("scent", "Raptor") = false, isPart = false, unlockSteps gives 0,
--   the Raptor's kit is 7 parts (KIT n/7), loadouts drop it (sanitizeLoadout with step 0), the Lab / pregame / tutorial lists and
--   PracticeKit bots skip it. Its path data, effects and ScentServer stay (unused). false = 1.96.
SkillTree.RAPTOR_SCENT_GONE = true
if SkillTree.RAPTOR_SCENT_GONE and SkillTree.PATHS.scent then
	SkillTree.PATHS.scent.dino = "none"
	SkillTree.OWNER.scent = "none"
	SkillTree.LIVE_MECH.scent = nil
end

return SkillTree
'''))
JOBS["SkillTree"] = ("src/shared/SkillTree.luau", 'game:GetService("ServerStorage").DinoArcade.SkillTree', T)
