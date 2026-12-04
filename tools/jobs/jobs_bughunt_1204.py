"""Bug hunt 2026-12-04 fixes (Kepu 16:09 "fix the rest"). Run: python3 -I tools/launch_patch.py <outdir> <this file>"""
SSS = 'game:GetService("ServerScriptService").'
SPS = 'game:GetService("StarterPlayer").StarterPlayerScripts.'
JOBS = {}

# --- First Steps step 2: SWAP A PART IN THE LAB (bug hunt item 2)
F = []
a = 'local VERSION = "1.0"\nscript:SetAttribute("FirstStepsServerVersion", VERSION)\n'
F.append((a, '''local VERSION = "1.0"
VERSION = "1.1" -- v1.1 step 2 also done by swapping a part
-- v1.1 (bug hunt 2026-12-04 item 2, Kepu 16:09 "fix the rest"): a new player can't UNLOCK a part (the free dino owns every part,
--   SkillServer 1.19 answers "owned"), so step 2 and the +3 bonus were out of reach. While script attribute FsSwapStepEnabled ~= false
--   (default true, read per request) step 2 is also done by a SkillRequest("slot", n, partId) with a part id (not a clear) whose
--   SkillLastResult reads "ok" 0.3 s later, while TutStep is 0 (FsLastEvent "swap"). The "buy" path is unchanged. false = 1.0.
script:SetAttribute("FirstStepsServerVersion", VERSION)
'''))
a = '''	skillRemote.OnServerEvent:Connect(function(player, action)
		if action ~= "buy" then return end
'''
F.append((a, '''	skillRemote.OnServerEvent:Connect(function(player, action, a1, a2)
		if action == "slot" and script:GetAttribute("FsSwapStepEnabled") ~= false then -- v1.1: a part put on a slot counts for step 2
			if (tonumber(player:GetAttribute("TutStep")) or 0) > 0 or type(a2) ~= "string" or a2 == "" then return end
			task.delay(0.3, function()
				if player.Parent == Players and player:GetAttribute("SkillLastResult") == "ok" then mark(player, 2, "swap") end
			end)
			return
		end
		if action ~= "buy" then return end
'''))
JOBS["FirstStepsServer"] = ("src/server/FirstStepsServer.server.luau", SSS + "FirstStepsServer", F)

FC = []
a = 'VERSION = "1.2" -- v1.2 unlock-only: step 2 copy\n'
FC.append((a, a + '''VERSION = "1.3" -- v1.3 step 2: SWAP A PART IN THE LAB
-- v1.3 (bug hunt 2026-12-04 item 2; FirstStepsServer 1.1): while script attribute FsSwapCopyEnabled ~= false (default true, read when
--   the copy is set) step 2 reads "SWAP A PART IN THE LAB" (1.2: "UNLOCK A PART IN THE LAB"). false = 1.2.
'''))
a = '''		and "UNLOCK A PART IN THE LAB" or "SPEND A POINT IN THE LAB"
end
'''
FC.append((a, '''		and "UNLOCK A PART IN THE LAB" or "SPEND A POINT IN THE LAB"
	if script:GetAttribute("FsSwapCopyEnabled") ~= false then STEPS[2][1] = "SWAP A PART IN THE LAB" end -- v1.3
end
'''))
JOBS["FirstSteps"] = ("src/client/FirstSteps.client.luau", SPS + "FirstSteps", FC)

# --- Lab DINO badge only when something can be bought (item 5)
L = []
a = 'VERSION = "2.5" -- v2.5 unlock-only layout (C)\n'
L.append((a, a + '''VERSION = "2.6" -- v2.6 DINO badge only when something can be bought
-- v2.6 (bug hunt 2026-12-04 item 5): the DINO button's points badge showed whenever SkillLeft > 0 (after the tutorial: "1" with
--   nothing that costs 1). While SkillUnlockOnly and script attribute LabBadgeAffordEnabled ~= false (read each 0.5 s) it shows only
--   when SkillLeft >= SkillPartPrice and the active dino's kit is not complete (SkillKitOwned < SkillKitTotal), or SkillLeft >= 40
--   (the dino unlock) with ReplicatedStorage DinoUnlockGate true and a dino not in OwnedDinos nor DinoComingSoon. Parts of another
--   owned dino are not counted (the client only has the active dino's steps). The number is still SkillLeft. false = 2.5.
'''))
a = 'function L5.on() return player:GetAttribute("SkillUnlockOnly") == true and script:GetAttribute("LabUnlockLayoutEnabled") ~= false end\n'
L.append((a, a + '''function L5.badgeOn(left) -- v2.6: the DINO badge only when something can be bought now (see the header)
	if script:GetAttribute("LabBadgeAffordEnabled") == false or player:GetAttribute("SkillUnlockOnly") ~= true then return left > 0 end
	local price = tonumber(player:GetAttribute("SkillPartPrice")) or 10
	local own, total = tonumber(player:GetAttribute("SkillKitOwned")) or 0, tonumber(player:GetAttribute("SkillKitTotal")) or 0
	if left >= price and own < total then return true end
	if left >= 40 and ReplicatedStorage:GetAttribute("DinoUnlockGate") == true then
		local owned = "," .. tostring(player:GetAttribute("OwnedDinos") or "") .. ","
		local soon = "," .. tostring(ReplicatedStorage:GetAttribute("DinoComingSoon") or "") .. ","
		for _, d in ipairs({"Raptor", "TRex", "Pachy", "Herrera", "Teno", "Therizino", "Dilo", "Troodon"}) do
			if not string.find(owned, "," .. d .. ",", 1, true) and not string.find(soon, "," .. d .. ",", 1, true) then return true end
		end
	end
	return false
end
'''))
a = '''		lbBadge.Text = tostring(left)
		lbBadge.Visible = left > 0
'''
L.append((a, a + '''		if L5.badgeOn then lbBadge.Visible = L5.badgeOn(left) end -- v2.6
'''))
JOBS["Lab"] = ("src/client/Lab.client.luau", SPS + "Lab", L)

# --- old wording (item 6)
P = []
a = 'VERSION = "1.12" -- v1.12 unlock-only: FULL KIT · R$149\n'
P.append((a, a + '''VERSION = "1.13" -- v1.13 unlock-only: UNLOCK IN THE LAB
-- v1.13 (bug hunt 2026-12-04 item 6): while the player's SkillUnlockOnly is true and script attribute PregameUnlockCopyEnabled ~= false
--   (read per draw / tap) a part the player doesn't own reads "UNLOCK IN THE LAB" and its toast "UNLOCK <PART> IN THE LAB FIRST" (1.12:
--   BUY). false = 1.12.
'''))
a = 'text(b, {text = own and (at and ("SLOT " .. at) or "EQUIP") or "BUY IN THE LAB", size = 6,'
P.append((a, 'text(b, {text = own and (at and ("SLOT " .. at) or "EQUIP") or ((player:GetAttribute("SkillUnlockOnly") == true and script:GetAttribute("PregameUnlockCopyEnabled") ~= false) and "UNLOCK IN THE LAB" or "BUY IN THE LAB"), size = 6, -- v1.13\n\t\t\t'))
a = 'showToast("BUY " .. string.upper(partName(id)) .. " IN THE LAB FIRST")'
P.append((a, 'showToast(((player:GetAttribute("SkillUnlockOnly") == true and script:GetAttribute("PregameUnlockCopyEnabled") ~= false) and "UNLOCK " or "BUY ") .. string.upper(partName(id)) .. " IN THE LAB FIRST") -- v1.13'))
JOBS["PregameScreen"] = ("src/client/PregameScreen.client.luau", SPS + "PregameScreen", P)

E = []
a = '	dino = "PICK IT WITH THE DINO BUTTON · ALL PARTS MAXED", points = "ADDED TO YOUR SKILL POINTS"}\n'
E.append((a, a + '''-- v1.1 (bug hunt 2026-12-04 item 6): with script attribute FavEggUnlockCopyEnabled ~= false (default true, read at start) the dino
--   prize hint reads "... · ALL PARTS UNLOCKED" (1.0: MAXED; parts have no levels since SkillServer 1.19). false = 1.0.
if script:GetAttribute("FavEggUnlockCopyEnabled") ~= false then HINT.dino = "PICK IT WITH THE DINO BUTTON · ALL PARTS UNLOCKED" end -- v1.1
'''))
a = 'local VERSION = "1.0"\nscript:SetAttribute("FavEggClientVersion", VERSION)\n'
E.append((a, 'local VERSION = "1.0"\nVERSION = "1.1" -- v1.1 dino prize hint: ALL PARTS UNLOCKED\nscript:SetAttribute("FavEggClientVersion", VERSION)\n'))
JOBS["FavEggClient"] = ("src/client/FavEggClient.client.luau", SPS + "FavEggClient", E)

T = []
a = 'VERSION = "1.11" -- v1.11 no spend step: LEVEL UP -> NEXT, 4 training steps\n'
T.append((a, a + '''VERSION = "1.12" -- v1.12 LEVEL UP reads +1 POINT
-- v1.12 (bug hunt 2026-12-04 item 6): with script attribute TutPointCopyEnabled ~= false (read per draw) the LEVEL UP screen reads
--   "+1 POINT" (1.11: "+1 skill point"; every other screen says PT / PTS). false = 1.11.
'''))
a = '				add(text(col, "+1 skill point", "body", px(1.9, 17), C.text))\n'
T.append((a, '				add(text(col, script:GetAttribute("TutPointCopyEnabled") ~= false and "+1 POINT" or "+1 skill point", "body", px(1.9, 17), C.text)) -- v1.12\n'))
JOBS["Tutorial"] = ("src/client/Tutorial.client.luau", SPS + "Tutorial", T)

# --- PC kill feed under the First Steps card (item 8)
K = []
a = 'VERSION = "1.6" -- v1.6 Free for All: no team colours\n'
K.append((a, a + '''VERSION = "1.7" -- v1.7 PC: under the First Steps card
-- v1.7 (bug hunt 2026-11-27 item 4, 2026-12-04 item 8): on PC the feed (left, under the HardpointHUD) drew over the First Steps
--   card (left, y 150). While script attribute KillFeedBelowFirstStepsEnabled ~= false (read per frame) and PlayerGui.FirstSteps.Card
--   is shown, the feed's top is at least 6 px under the card. The phone feed (top-right, v1.2) is unchanged. false = 1.6.
'''))
a = '''		if bottom then y = bottom + 6 end
	end
	feed.Position = UDim2.fromOffset(16, y)
'''
K.append((a, '''		if bottom then y = bottom + 6 end
	end
	do -- v1.7: under the First Steps card
		local fs = script:GetAttribute("KillFeedBelowFirstStepsEnabled") ~= false and pg:FindFirstChild("FirstSteps")
		local card = fs and fs:IsA("ScreenGui") and fs.Enabled and fs:FindFirstChild("Card")
		if card and card:IsA("GuiObject") and card.Visible and card.AbsoluteSize.Y > 0 then
			y = math.max(y, card.AbsolutePosition.Y + card.AbsoluteSize.Y - gui.AbsolutePosition.Y + 6)
		end
	end
	feed.Position = UDim2.fromOffset(16, y)
'''))
JOBS["KillFeed"] = ("src/client/KillFeed.client.luau", SPS + "KillFeed", K)

# --- Studio guard for settings stores (item 8)
C1 = []
a = 'local VERSION = "1.0"\nlocal STORE = "MDA_Settings_v1"\nlocal SAVE_GAP = 6\nlocal MODES'
C1.append((a, '''local VERSION = "1.0"
VERSION = "1.1" -- v1.1 save switch (Studio test set)
-- v1.1 (bug hunt 2026-11-27 item 6 / 2026-12-04 item 8): script attribute CameraSaveEnabled (default true, read at each save; false =
--   nothing written, CameraSaveState "off", the change stays pending) so Studio tests don't write the live settings store. false = no
--   writes; true = 1.0.
local STORE = "MDA_Settings_v1"
local SAVE_GAP = 6
local MODES'''))
a = '''	if not (st and store and st.changed) then return end
	local v = {camTouch'''
C1.append((a, '''	if not (st and store and st.changed) then return end
	if script:GetAttribute("CameraSaveEnabled") == false then script:SetAttribute("CameraSaveState", "off") return end -- v1.1
	local v = {camTouch'''))
JOBS["CameraSettings"] = ("src/server/CameraSettings.server.luau", SSS + "CameraSettings", C1)

M = []
a = 'local VERSION = "1.0"\nlocal STORE = "MDA_Settings_v1"\nlocal SAVE_GAP = 6\n\nscript:SetAttribute("MusicServerVersion", VERSION)'
M.append((a, '''local VERSION = "1.0"
VERSION = "1.1" -- v1.1 save switch (Studio test set)
-- v1.1 (bug hunt 2026-11-27 item 6 / 2026-12-04 item 8): script attribute MusicSaveEnabled (default true, read at each save; false =
--   nothing written, MusicSaveState "off") so Studio tests don't write the live settings store. true = 1.0.
local STORE = "MDA_Settings_v1"
local SAVE_GAP = 6

script:SetAttribute("MusicServerVersion", VERSION)'''))
a = '''	if not (st and store) or st.value == st.savedValue then return end
'''
M.append((a, a + '''	if script:GetAttribute("MusicSaveEnabled") == false then script:SetAttribute("MusicSaveState", "off") return end -- v1.1
'''))
JOBS["MusicServer"] = ("src/server/MusicServer.server.luau", SSS + "MusicServer", M)
