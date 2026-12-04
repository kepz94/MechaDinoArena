"""Points unlock = dino + all its parts (Kepu 2026-12-04 16:41 "2. Yes all its parts"). Run: python3 -I tools/launch_patch.py <outdir> <this file>"""
SSS = 'game:GetService("ServerScriptService").'
SPS = 'game:GetService("StarterPlayer").StarterPlayerScripts.'
JOBS = {}
D = []
a = 'local VERSION = "1.0"\nscript:SetAttribute("DinoUnlockServerVersion", VERSION)\n'
D.append((a, '''local VERSION = "1.0"
VERSION = "1.1" -- v1.1 a points unlock gives every part; earlier points unlocks filled in
-- v1.1 (bug hunt 2026-12-04 item 4; Kepu 16:41 "2. Yes all its parts"): while script attribute DinoUnlockFullKitEnabled ~= false
--   (default true, read per request) ("points", dino) grants with OwnGrant(player, dino, true): owned and maxed, so SkillServer 1.19
--   gives it every live part at level 1, like the free dino / a Robux unlock (1.0: false, no parts). While script attribute
--   DinoUnlockBackfillEnabled ~= false (default true, read per player) a player whose TutState is "done" (a DinoOwnership record;
--   grandfathered "grand" players have none and are skipped) gets OwnGrant(player, d, true) once per join for every dino in
--   OwnedDinos that is not FreeDino and not in MaxedDinos: those can only have come from a 1.0 points unlock (rolls set FreeDino,
--   egg and Robux grants are maxed). Parts bought on those dinos are not refunded. Diagnostic DinoUnlockBackfills (count).
script:SetAttribute("DinoUnlockServerVersion", VERSION)
'''))
a = '	local okG, g = pcall(function() return grant:Invoke(player, dino, false) end)\n'
D.append((a, '	local okG, g = pcall(function() return grant:Invoke(player, dino, script:GetAttribute("DinoUnlockFullKitEnabled") ~= false) end) -- v1.1 (1.0: false)\n'))
a = 'Players.PlayerRemoving:Connect(function(p) busy[p] = nil intents[p] = nil end)'
D.append((a, a + '''

-- v1.1: earlier points unlocks get their parts (see the header)
local function backfill(player)
	if script:GetAttribute("DinoUnlockBackfillEnabled") == false then return end
	local t0 = os.clock()
	while player.Parent == Players and os.clock() - t0 < 60 do
		local ts = player:GetAttribute("TutState")
		if ts ~= nil and ts ~= "wait" then break end
		task.wait(1)
	end
	if player.Parent ~= Players or player:GetAttribute("TutState") ~= "done" then return end
	local grant = hook("DinoOwnership", "OwnGrant")
	if not grant then return end
	local free, maxed = player:GetAttribute("FreeDino"), player:GetAttribute("MaxedDinos")
	for _, d in ipairs(string.split(tostring(player:GetAttribute("OwnedDinos") or ""), ",")) do
		if d ~= "" and d ~= free and not has(maxed, d) then
			local ok, g = pcall(function() return grant:Invoke(player, d, true) end)
			if ok and (g == "ok" or g == "owned") then bump("DinoUnlockBackfills") end
		end
	end
end
Players.PlayerAdded:Connect(function(p) task.spawn(backfill, p) end)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(backfill, p) end'''))
JOBS["DinoUnlockServer"] = ("src/server/DinoUnlockServer.server.luau", SSS + "DinoUnlockServer", D)

P = []
a = 'VERSION = "1.13" -- v1.13 unlock-only: UNLOCK IN THE LAB\n'
P.append((a, a + '''VERSION = "1.14" -- v1.14 locked dino: UNLOCK · R$149
-- v1.14 (Kepu 2026-12-04 16:41 "all its parts"; DinoUnlockServer 1.1): a 40-point unlock now gives the full kit too, so while script
--   attribute PregameRobuxUnlockTextEnabled ~= false (read per draw) a locked dino's Robux button reads "UNLOCK · R$149" next to
--   "UNLOCK · 40 PTS" (1.13: "FULL KIT · R$149"). Same purchase. false = 1.13.
'''))
a = '			and "FULL KIT · R$149" or "MAXED · R$149" -- v1.12\n'
P.append((a, a + '''		if player:GetAttribute("SkillUnlockOnly") == true and script:GetAttribute("PregameRobuxUnlockTextEnabled") ~= false then maxBtn.Text = "UNLOCK · R$149" end -- v1.14
'''))
JOBS["PregameScreen"] = ("src/client/PregameScreen.client.luau", SPS + "PregameScreen", P)
