-- AdminServer v1.0 (Mecha Dino Arena) — owner-only test tools: UNLOCK EVERYTHING and RESET TO FRESH. Kepu 2026-12-04 23:02
-- "My account specifically needs to have an admin button on the main screen where I can toggle between everything unlocked /
-- reset my account to fresh so the next time I open everything is wiped for me" -> mockup docs/mockups/admin_button_v0.1,
-- 23:08 pick "A" (bottom-left corner). The button is AdminMenu (client); this script does the work and checks the account.
-- Who: UserIds in the script attribute AdminUserIds (comma list, default "8595585713" = BloxSolidYT, the game's owner) and,
--   while AdminCreatorEnabled (default true), game.CreatorId when the game is owned by a user. Player attribute IsAdmin = true
--   for them (AdminMenu shows the button only then). Every request is checked again here; anyone else gets "notAdmin".
-- ReplicatedStorage.AdminRequest (RemoteFunction): InvokeServer(action) -> result, message
--   "unlock": every dino owned + maxed (DinoOwnership OwnGrant(player, dino, true) for each TutorialRules.ALL_DINOS; maxed =
--     every mecha part, SkillServer 1.16), +100 points (SkillServer SkillGrantPoints), every skin (SkinServer SkinGrant, each
--     UniversalSkins.ORDER), emote (EmoteServer EmoteGrant, EmoteCatalog.ORDER) and trail (TrailServer TrailGrant,
--     TrailCatalog.ORDER). Uses the game's own grant hooks, so it is written to the real save like any other grant. Result "ok";
--     a dino the tutorial holds back ("notReady") is reported in the message. An account that already owns every dino with no
--     saved list (DinoOwnership state "grand" / ownership off: OwnGrant answers "allOwned" and saves no "maxed") gets every
--     part for this visit instead: player attribute MaxedDinos = every dino (SkillServer 1.16 gives their parts).
--   "reset": marks the account for a wipe (player attribute AdminResetPending = true; store AdminStoreName key "u<id>" =
--     {resetPending = true, at = os.time()}). Result "ok". Nothing is deleted while the player is in the game.
--   "cancel": clears the mark. Result "ok".
-- The wipe: AdminWipeDelay (8) s after a marked admin leaves (every other script has written its leave save by then), and
--   again at server close (BindToClose waits for running wipes): RemoveAsync("u" .. UserId) on every save store, read from
--   each script's own store-name attribute at wipe time:
--     SkillServer SkillSaveStoreName, DinoOwnership OwnStoreName, DinoUnlockServer DinoUnlockStoreName, EmoteServer
--     EmoteStoreName, SkinServer SkinStoreName, TrailServer TrailStoreName, FavEggServer FavEggStoreName, SkinStats
--     SkinStatsStoreName, ArenaRecordServer ArenaRecordStoreName, QuestServer QuestStoreName, FirstStepsServer FsStoreName,
--     "MDA_Settings_v1" (SpeciesServer / DinoOwnership / CameraSettings / MusicServer), LeaderboardServer LbStoreName
--     (OrderedDataStore), PlaytimeServer PlaytimeStoreName (MemoryStore hash map).
--   A store whose script runs in its Studio test mode (TestMemoryStore true, or its save switch false) is skipped, so a Studio
--   test never wipes the live save: SkillSaveEnabled, EmoteTestMemoryStore, SkinTestMemoryStore, TrailTestMemoryStore,
--   FavEggTestMemoryStore, SkinStatsSaveEnabled, ArenaRecordSaveEnabled (also the leaderboard), QuestSaveEnabled,
--   FsSaveEnabled, SpeciesRememberEnabled (settings). Then the mark is cleared. Next join = a brand-new player.
--   If the mark is still set when the admin joins (a wipe that did not finish), the player is kicked with
--   "Finishing your reset. Open the game again." and the wipe runs AdminWipeDelay s later.
-- Switches (script attributes): AdminEnabled (true), AdminWipeDryRun (false: true = list what would be wiped, delete nothing),
--   AdminStoreName ("MDA_Admin_v1"), AdminWipeDelay (8). A dry run also clears the mark.
-- Diagnostics: script AdminServerVersion, AdminLastWipe ("<userId> <store>:<result>, ..."), AdminWipes; player AdminLastResult.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local DataStoreService = game:GetService("DataStoreService")
local MemoryStoreService = game:GetService("MemoryStoreService")

local VERSION = "1.0"
script:SetAttribute("AdminServerVersion", VERSION)
local DEFAULTS = {AdminEnabled = true, AdminUserIds = "8595585713", AdminCreatorEnabled = true, AdminWipeDryRun = false,
	AdminStoreName = "MDA_Admin_v1", AdminWipeDelay = 8}
for k, v in pairs(DEFAULTS) do
	if script:GetAttribute(k) == nil then script:SetAttribute(k, v) end
end
local function A(k) local v = script:GetAttribute(k) if v == nil then return DEFAULTS[k] end return v end

local function isAdmin(player)
	if A("AdminEnabled") == false or typeof(player) ~= "Instance" or not player:IsA("Player") then return false end
	for id in string.gmatch(tostring(A("AdminUserIds")), "%d+") do
		if tonumber(id) == player.UserId then return true end
	end
	return A("AdminCreatorEnabled") ~= false and game.CreatorType == Enum.CreatorType.User and game.CreatorId == player.UserId
end

local adminStore
local function admin()
	if adminStore then return adminStore end
	local ok, s = pcall(function() return DataStoreService:GetDataStore(tostring(A("AdminStoreName"))) end)
	if ok then adminStore = s end
	return adminStore
end
local function setMark(userId, on)
	local s = admin()
	if not s then return false end
	return pcall(function()
		if on then s:SetAsync("u" .. userId, {resetPending = true, at = os.time()}) else s:RemoveAsync("u" .. userId) end
	end)
end
local function readMark(userId)
	local s = admin()
	if not s then return nil end
	local ok, v = pcall(function() return s:GetAsync("u" .. userId) end)
	return ok and type(v) == "table" and v.resetPending == true
end

local function scr(name) return ServerScriptService:FindFirstChild(name, true) end
local function attr(name, key) local s = scr(name) return s and s:GetAttribute(key) end
-- {label, kind, storeName(), testMode()}
local STORES = {
	{"skills", "ds", function() return attr("SkillServer", "SkillSaveStoreName") or "MDA_Skills_v4" end, function() return attr("SkillServer", "SkillSaveEnabled") == false end},
	{"owned", "ds", function() return attr("DinoOwnership", "OwnStoreName") or "MDA_Owned_v3" end, function() return false end},
	{"unlocks", "ds", function() return attr("DinoUnlockServer", "DinoUnlockStoreName") or "MDA_DinoUnlock_v1" end, function() return false end},
	{"emotes", "ds", function() return attr("EmoteServer", "EmoteStoreName") or "MDA_Emotes_v2" end, function() return attr("EmoteServer", "EmoteTestMemoryStore") == true end},
	{"skins", "ds", function() return attr("SkinServer", "SkinStoreName") or "MDA_Skins_v2" end, function() return attr("SkinServer", "SkinTestMemoryStore") == true end},
	{"trails", "ds", function() return attr("TrailServer", "TrailStoreName") or "MDA_Trails_v2" end, function() return attr("TrailServer", "TrailTestMemoryStore") == true end},
	{"favegg", "ds", function() return attr("FavEggServer", "FavEggStoreName") or "MDA_FavEgg_v1" end, function() return attr("FavEggServer", "FavEggTestMemoryStore") == true end},
	{"skinstats", "ds", function() return attr("SkinStats", "SkinStatsStoreName") or "MDA_SkinStats_v2" end, function() return attr("SkinStats", "SkinStatsSaveEnabled") == false end},
	{"record", "ds", function() return attr("ArenaRecordServer", "ArenaRecordStoreName") or "MDA_ArenaRecord_v3" end, function() return attr("ArenaRecordServer", "ArenaRecordSaveEnabled") == false end},
	{"quests", "ds", function() return attr("QuestServer", "QuestStoreName") or "MDA_Quests_v2" end, function() return attr("QuestServer", "QuestSaveEnabled") == false end},
	{"firststeps", "ds", function() return attr("FirstStepsServer", "FsStoreName") or "MDA_FirstSteps_v1" end, function() return attr("FirstStepsServer", "FsSaveEnabled") == false end},
	{"settings", "ds", function() return "MDA_Settings_v1" end, function() return attr("SpeciesServer", "SpeciesRememberEnabled") == false end},
	{"wins", "ods", function() return attr("LeaderboardServer", "LbStoreName") or "MDA_ArenaWins_v2" end, function() return attr("ArenaRecordServer", "ArenaRecordSaveEnabled") == false end},
	{"playtime", "mem", function() return attr("PlaytimeServer", "PlaytimeStoreName") or "MDA_Playtime_v1" end, function() return false end},
}

local running = 0
local function wipe(userId)
	running += 1
	local key = "u" .. userId
	local dry = A("AdminWipeDryRun") == true
	local parts, failed = {}, 0
	for _, s in ipairs(STORES) do
		local label, kind, nameOf, testMode = s[1], s[2], s[3], s[4]
		local name = tostring(nameOf())
		local res
		if testMode() then
			res = "test"
		elseif dry then
			res = "dry"
		else
			local ok, err
			for _ = 1, 3 do
				ok, err = pcall(function()
					if kind == "ds" then DataStoreService:GetDataStore(name):RemoveAsync(key)
					elseif kind == "ods" then DataStoreService:GetOrderedDataStore(name):RemoveAsync(key)
					else MemoryStoreService:GetHashMap(name):RemoveAsync(key) end
				end)
				if ok then break end
				task.wait(1)
			end
			res = ok and "wiped" or "fail"
			if not ok then failed += 1 warn("AdminServer wipe " .. label .. " (" .. name .. "): " .. tostring(err)) end
		end
		parts[#parts + 1] = label .. "(" .. name .. "):" .. res
	end
	if failed == 0 then setMark(userId, false) end
	script:SetAttribute("AdminLastWipe", userId .. " " .. table.concat(parts, ", "))
	script:SetAttribute("AdminWipes", (script:GetAttribute("AdminWipes") or 0) + 1)
	running -= 1
	return failed == 0
end

local function grantAll(player)
	local function fn(scriptName, fnName)
		local s = scr(scriptName)
		return s and s:FindFirstChild(fnName)
	end
	local da = ServerStorage:FindFirstChild("DinoArcade")
	local function mod(n)
		local m = da and da:FindFirstChild(n)
		if not m then return nil end
		local ok, r = pcall(require, m)
		return ok and r or nil
	end
	local lines, held, visitOnly = {}, 0, false
	local R = mod("TutorialRules")
	local own = fn("DinoOwnership", "OwnGrant")
	if R and own then
		local got = 0
		for _, dino in ipairs(R.ALL_DINOS or {}) do
			local r = own:Invoke(player, dino, true)
			if r == "ok" or r == "owned" then got += 1
			elseif r == "allOwned" then got += 1 visitOnly = true
			elseif r == "notReady" or r == "notLoaded" then held += 1 end
		end
		if visitOnly then
			-- an account that owns every dino without a saved list ("grand" / ownership off) gets no saved "maxed" from OwnGrant:
			-- every part is given for this visit through MaxedDinos (SkillServer 1.16 republishes on the change)
			player:SetAttribute("MaxedDinos", table.concat(R.ALL_DINOS, ","))
		end
		lines[#lines + 1] = got .. "/" .. #(R.ALL_DINOS or {}) .. " dinos + all parts" .. (visitOnly and " (parts for this visit)" or "")
	end
	local pts = fn("SkillServer", "SkillGrantPoints")
	if pts then
		local r = pts:Invoke(player, 100, "admin")
		if r == "ok" then lines[#lines + 1] = "+100 points" end
	end
	for _, g in ipairs({{"SkinServer", "SkinGrant", "UniversalSkins", "skins"}, {"EmoteServer", "EmoteGrant", "EmoteCatalog", "emotes"},
		{"TrailServer", "TrailGrant", "TrailCatalog", "trails"}}) do
		local f, cat = fn(g[1], g[2]), mod(g[3])
		if f and cat and type(cat.ORDER) == "table" then
			local got = 0
			for _, id in ipairs(cat.ORDER) do
				local ok, r = pcall(function() return f:Invoke(player, id, "admin") end)
				if ok and (r == "ok" or r == "owned") then got += 1 end
			end
			lines[#lines + 1] = got .. "/" .. #cat.ORDER .. " " .. g[4]
		end
	end
	local msg = "Unlocked: " .. table.concat(lines, ", ") .. "."
	if held > 0 then msg ..= " Finish the tutorial first for the rest." end
	return "ok", msg
end

local remote = ReplicatedStorage:FindFirstChild("AdminRequest")
if not remote then
	remote = Instance.new("RemoteFunction")
	remote.Name = "AdminRequest"
	remote.Parent = ReplicatedStorage
end
remote.OnServerInvoke = function(player, action)
	if not isAdmin(player) then return "notAdmin", "" end
	local res, msg
	if action == "unlock" then
		res, msg = grantAll(player)
	elseif action == "reset" then
		local ok = setMark(player.UserId, true)
		player:SetAttribute("AdminResetPending", true)
		res = "ok"
		msg = ok and "Reset set. Leave the game: your save is wiped and you start fresh next time."
			or "Reset set for this visit (the mark could not be saved). Leave the game to wipe."
	elseif action == "cancel" then
		setMark(player.UserId, false)
		player:SetAttribute("AdminResetPending", false)
		res, msg = "ok", "Reset cancelled."
	else
		res, msg = "badArg", ""
	end
	player:SetAttribute("AdminLastResult", action .. ":" .. tostring(res))
	return res, msg
end

local function onPlayer(player)
	if not isAdmin(player) then return end
	player:SetAttribute("IsAdmin", true)
	player:SetAttribute("AdminResetPending", false)
	if readMark(player.UserId) then
		player:SetAttribute("AdminResetPending", true)
		player:Kick("Finishing your reset. Open the game again.")
	end
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(onPlayer, p) end

Players.PlayerRemoving:Connect(function(player)
	if player:GetAttribute("AdminResetPending") ~= true or not isAdmin(player) then return end
	local id = player.UserId
	running += 1
	task.delay(tonumber(A("AdminWipeDelay")) or 8, function()
		running -= 1
		wipe(id)
	end)
end)
game:BindToClose(function()
	local t = os.clock()
	while running > 0 and os.clock() - t < 25 do task.wait(0.2) end
end)
