"""Tutorial step-8 dead end fix (Kepu 2026-12-04 15:5x pick "Straight to match"). Run: python3 -I tools/launch_patch.py <outdir> <this file>"""
SSS = 'game:GetService("ServerScriptService").'
SPS = 'game:GetService("StarterPlayer").StarterPlayerScripts.'
JOBS = {}
S = []
a = 'VERSION = "1.2" -- v1.2 lessons need a hit on the bot, lane leash\n'
S.append((a, a + '''VERSION = "1.3" -- v1.3 no spend step: the kill goes to TRAINING COMPLETE
-- v1.3 (Kepu 2026-12-04: average new-user session 2.4 min; Studio check the same day: every new player stopped at step 8 "SPEND YOUR
--   POINT", 1:55 into the flow. Since SkillServer 1.18 (v1048) the stat rows are maxed and the STATS tab hidden, and with 1.19 the free
--   dino owns every part, so SkillSpent never rises and step 8 never ends; no skip, a rejoin resumes at step 3. Pick "Straight to
--   match"): while script attribute TutSkipSpendEnabled ~= false (default true, read per request) "next" at step 7 (bot killed) goes to
--   step 10 (TRAINING COMPLETE / PLAY YOUR FIRST MATCH), and "next" at step 8 or 9 goes to 10 too. TutPtsStart is still written. Steps
--   8 / 9 stay in the code for the switch-off path. false = 1.2.
'''))
a = 'local function setStep(p, n) p:SetAttribute("TutStep", n) end\n'
S.append((a, a + '''if script:GetAttribute("TutSkipSpendEnabled") == nil then script:SetAttribute("TutSkipSpendEnabled", true) end -- v1.3
local function skipSpend() return script:GetAttribute("TutSkipSpendEnabled") ~= false end -- v1.3
'''))
a = '''		p:SetAttribute("TutPtsStart", p:GetAttribute("SkillSpent") or 0)
		setStep(p, 8)
'''
S.append((a, '''		p:SetAttribute("TutPtsStart", p:GetAttribute("SkillSpent") or 0)
		setStep(p, skipSpend() and 10 or 8) -- v1.3
	elseif (s == 8 or s == 9) and skipSpend() then setStep(p, 10) -- v1.3
'''))
JOBS["TutorialServer"] = ("src/server/TutorialServer.server.luau", SSS + "TutorialServer", S)

C = []
a = 'VERSION = "1.10" -- v1.10 unlock-only copy + level-1 ability cards\n'
C.append((a, a + '''VERSION = "1.11" -- v1.11 no spend step: LEVEL UP -> NEXT, 4 training steps
-- v1.11 (Kepu 2026-12-04 pick "Straight to match"; TutorialServer 1.3 skips steps 8 / 9): while script attribute TutSkipSpendUiEnabled
--   ~= false (default true, read per draw) the LEVEL UP screen's button reads NEXT (1.10: SPEND IT), the objective box reads
--   "STEP n/4" with 4 bars (1.10: /5, 5 bars) and the equip coach chip "STEP 2/4". false = 1.10.
'''))
a = '				add(cta(col, "SPEND IT", function() send("next") end))\n'
C.append((a, '				add(cta(col, script:GetAttribute("TutSkipSpendUiEnabled") ~= false and "NEXT" or "SPEND IT", function() send("next") end)) -- v1.11\n'))
a = '''	local idx = s - 3
	text(body, ("STEP %d/5"):format(idx), "title", px(1.4, 12), C.yellow, {LayoutOrder = 1})
'''
C.append((a, '''	local idx = s - 3
	local nSteps = script:GetAttribute("TutSkipSpendUiEnabled") ~= false and 4 or 5 -- v1.11
	text(body, ("STEP %d/%d"):format(idx, nSteps), "title", px(1.4, 12), C.yellow, {LayoutOrder = 1})
'''))
a = '''	for k = 1, 5 do
		local b = make("Frame", {BackgroundColor3 = k < idx and C.green or k == idx and C.yellow or C.white,
			BackgroundTransparency = k > idx and 0.85 or 0, Size = UDim2.new(0.2, -px(0.3, 3), 1, 0), LayoutOrder = k}, segs)
'''
C.append((a, '''	for k = 1, nSteps do -- v1.11 (1.10: 5)
		local b = make("Frame", {BackgroundColor3 = k < idx and C.green or k == idx and C.yellow or C.white,
			BackgroundTransparency = k > idx and 0.85 or 0, Size = UDim2.new(1 / nSteps, -px(0.3, 3), 1, 0), LayoutOrder = k}, segs)
'''))
a = 'text(chip, s == 5 and "STEP 2/5" or "STEP 5/5",'
C.append((a, 'text(chip, s == 5 and (script:GetAttribute("TutSkipSpendUiEnabled") ~= false and "STEP 2/4" or "STEP 2/5") or "STEP 5/5", -- v1.11\n\t\t'))
JOBS["Tutorial"] = ("src/client/Tutorial.client.luau", SPS + "Tutorial", C)
