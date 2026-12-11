-- KillFeedServer v1.0 (Mecha Dino Arena) — who killed whom, for the kill feed and the scoreboard. MDA-411, plan
-- docs/plans/PRACTICE_MATCH_v1.0.md Task 7, mockup docs/mockups/practice_match_v0.1.html (v0.2; Kepu 2026-11-10 "Make sure you
-- have the kill feed down", phone rules "Yes, like that").
-- Victims watched:
--   * player characters while ArenaPvPBridged is true (ArenaPvP 1.3: the Arena, and the Sandbox during the practice match);
--   * practice bots: models with PracticeBot = true in Workspace.DinoIsland.Bots (PracticeBots 1.0).
-- A kill = a new KilledAt on the victim (every attack stamps KilledBy / KilledByUserId / KilledWith / KilledAt on the killing
--   blow). Fallback when a victim dies without a new KilledAt within FALLBACK_WAIT (0.4) s (player: Humanoid.Died; bot:
--   DummyHealth from above 0 to 0 or less): killer = LastHitBy when LastHitAt is at most KillFeedLastHitWindow (5) s old,
--   how = "". No killer -> no feed line; the death is still counted (KillFeedNoKiller += 1).
-- Names: KilledBy / LastHitBy is a name: a player in Players -> that player (DisplayName, team = player HardpointTeam, id =
--   UserId); else a model of that name in DinoIsland.Bots -> a bot (DisplayName attribute, team = HardpointBotTeam, id 0); else
--   the name with "PBot_" taken off, team "", bot = the prefix was there.
-- how = HOW[KilledWith] or KilledWith with its first letter capitalised; "" when none.
-- Out: RemoteEvent ReplicatedStorage.KillFeed:FireAllClients(entry), entry = {k, kTeam, kBot, kId, kSp, how, v, vTeam, vBot,
--   vId, vSp, at} (k / v display names; kId / vId UserId or 0; kSp / vSp species; at = server time). Then
--   HardpointServer.HardpointPractice("stat", id, name, team, species, isBot, "k" / "d") for the killer (k, when known and not
--   the victim) and the victim (d); ids as HardpointServer 1.1 ("u<UserId>" / "b<model name>"). HardpointServer ignores stats
--   outside a match.
-- One line per death: a victim model is counted once per KilledAt value and once per life (seen[model] = the KilledAt used).
-- Switch: script attribute KillFeedEnabled (default true, read at every death; false = nothing sent, nothing counted).
-- Settings: KillFeedLastHitWindow (5). Diagnostics: KillFeedServerVersion, KillFeedSent, KillFeedNoKiller, KillFeedLast
--   ("<k> > <how> > <v>").
-- v1.1 (match end, MDA-463, plan docs/plans/MATCH_END_v1.0.md Task 3; Kepu 2026-11-11 19:43 "Build with all the recs", XP for
--   player kills): after the killer's "k" stat, when killer and victim are both players (stat ids "u<UserId>"; bots and unknown names are not) the killer also gets the
--   stat field "pk" (player kills; HardpointServer 1.5 pays kill XP from it at the end of the match). Switch: script attribute
--   KillFeedPlayerKillStatEnabled (default true, read per kill; false = 1.0, no "pk").
-- v1.2 (universal skins, MDA-567, plan docs/plans/UNIVERSAL_SKINS_v0.1.md Task 2; Kepu 2026-11-24 kills = "Arena + island bots"):
--   a kill with a player as the killer also fires the BindableEvent KillCredit (child of this script) with (killer UserId, victim
--   model, the KilledAt counted or true for a fallback) for SkinStats 1.0. Nothing else changes.
-- v1.3 (filler bots, plan docs/plans/FILLER_BOTS_v1.0.md T6, MDA-579, option A): a bot model with FillerPersona = true (FillerServer
--   hub bots, Arena match fill bots) gives who.p = true; the entry also carries kP / vP (killer / victim is a persona bot), so
--   clients draw it like a player. Stats, ids and kBot / vBot unchanged. Switch: script attribute KillFeedPersonaEnabled
--   (default true, read per kill; false = no kP / vP, as 1.2).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local VERSION = "1.0"
VERSION = "1.1" -- v1.1 player-kill stat
VERSION = "1.2" -- v1.2 KillCredit for SkinStats
VERSION = "1.3" -- v1.3 kP / vP for filler bot personas
VERSION = "1.4" -- v1.4 "Claw Slam" for KilledWith "clawslam" (see below)
local FALLBACK_WAIT = 0.4
local HOW = {bite = "Bite", pounce = "Pounce", headbutt = "Headbutt", slash = "Slash", bleed = "Bleed", dilobite = "Bite",
	dilodart = "Venom Dart", dilovenom = "Venom", troopod = "Pod", troozone = "Zone", scratch = "Scratch", thericlaw = "Claws",
	therispin = "Spin", crest = "Bone Crest", cannon = "Cannon", mine = "Mine", hook = "Hook"}
-- v1.4 Teno Bruiser v1.0 (MDA-628, plan docs/plans/TENO_BRUISER_v1.0.md Task 6): TenoAttackServer 1.13's Claw Slam kills carry
--   KilledWith "clawslam" -> "Claw Slam" (without it the fallback read "Clawslam"). Switch: script attribute
--   KillFeedClawSlamLabelEnabled (default true, read at start; false = the fallback).
if script:GetAttribute("KillFeedClawSlamLabelEnabled") == nil then script:SetAttribute("KillFeedClawSlamLabelEnabled", true) end
if script:GetAttribute("KillFeedClawSlamLabelEnabled") ~= false then HOW.clawslam = "Claw Slam" end
VERSION = "1.5" -- v1.5 "Fault Line" / "Saw Claw" (Teno Parts v2.0)
-- v1.5 (Teno Parts v2.0 build 1, MDA-633; TenoMovesServer 1.24): KilledWith "faultline" -> "Fault Line", "sawclaw" -> "Saw Claw".
--   Switch: script attribute KillFeedTenoV2LabelsEnabled (default true, read at start; false = the fallback "Faultline" / "Sawclaw").
if script:GetAttribute("KillFeedTenoV2LabelsEnabled") == nil then script:SetAttribute("KillFeedTenoV2LabelsEnabled", true) end
if script:GetAttribute("KillFeedTenoV2LabelsEnabled") ~= false then HOW.faultline, HOW.sawclaw = "Fault Line", "Saw Claw" end
VERSION = "1.6" -- v1.6 "Drill Burrow" (Teno Parts v2.0 build 2)
-- v1.6 (MDA-634; TenoMovesServer 1.25): KilledWith "drillburrow" -> "Drill Burrow". Same switch as 1.5 (KillFeedTenoV2LabelsEnabled).
if script:GetAttribute("KillFeedTenoV2LabelsEnabled") ~= false then HOW.drillburrow = "Drill Burrow" end

script:SetAttribute("KillFeedServerVersion", VERSION)
if script:GetAttribute("KillFeedEnabled") == nil then script:SetAttribute("KillFeedEnabled", true) end
if script:GetAttribute("KillFeedPlayerKillStatEnabled") == nil then script:SetAttribute("KillFeedPlayerKillStatEnabled", true) end -- v1.1
if script:GetAttribute("KillFeedLastHitWindow") == nil then script:SetAttribute("KillFeedLastHitWindow", 5) end
script:SetAttribute("KillFeedSent", 0)
script:SetAttribute("KillFeedNoKiller", 0)

local remote = ReplicatedStorage:FindFirstChild("KillFeed")
if not remote then
	remote = Instance.new("RemoteEvent")
	remote.Name = "KillFeed"
	remote.Parent = ReplicatedStorage
end

local killCredit = script:FindFirstChild("KillCredit") -- v1.2
if not killCredit then
	killCredit = Instance.new("BindableEvent")
	killCredit.Name = "KillCredit"
	killCredit.Parent = script
end

local function now() return workspace:GetServerTimeNow() end
local function bump(k) script:SetAttribute(k, (script:GetAttribute(k) or 0) + 1) end

local hpFn
local function stat(id, name, team, species, isBot, field)
	if not hpFn then
		local hs = ServerScriptService:FindFirstChild("HardpointServer")
		hpFn = hs and hs:FindFirstChild("HardpointPractice")
	end
	if hpFn then pcall(function() hpFn:Invoke("stat", id, name, team, species, isBot, field) end) end
end

local botFolder
local function bots()
	if botFolder and botFolder.Parent then return botFolder end
	local island = workspace:FindFirstChild("DinoIsland")
	botFolder = island and island:FindFirstChild("Bots")
	return botFolder
end

-- who = {name, team, bot, id (UserId or 0), sp, key (stat id)}
local function whoOfName(name)
	if type(name) ~= "string" or name == "" then return nil end
	local pl = Players:FindFirstChild(name)
	if pl and pl:IsA("Player") then
		local c = pl.Character
		return {name = pl.DisplayName, team = pl:GetAttribute("HardpointTeam") or "", bot = false, id = pl.UserId,
			sp = (c and c:GetAttribute("Species")) or pl:GetAttribute("DinoSpecies") or "", key = "u" .. pl.UserId}
	end
	local f = bots()
	local m = f and f:FindFirstChild(name)
	if m then
		return {name = m:GetAttribute("DisplayName") or name, team = m:GetAttribute("HardpointBotTeam") or "", bot = true, id = 0,
			sp = m:GetAttribute("Species") or "", key = "b" .. name, p = m:GetAttribute("FillerPersona") == true} -- v1.3: + p
	end
	local short = name:match("^PBot_(.+)$")
	return {name = short or name, team = "", bot = short ~= nil, id = 0, sp = "", key = (short and "b" or "n") .. name}
end

local function howOf(w)
	if type(w) ~= "string" or w == "" then return "" end
	return HOW[w] or (w:sub(1, 1):upper() .. w:sub(2))
end

local seen = setmetatable({}, {__mode = "k"}) -- [victim model] = the KilledAt counted (or true for a fallback)

local function report(victim, vWho, killerName, how)
	if script:GetAttribute("KillFeedEnabled") == false then return end
	local kWho = whoOfName(killerName)
	if kWho and kWho.key == vWho.key then kWho = nil end -- no self-kill credit
	stat(vWho.key, vWho.name, vWho.team, vWho.sp, vWho.bot, "d")
	if not kWho then
		bump("KillFeedNoKiller")
		return
	end
	stat(kWho.key, kWho.name, kWho.team, kWho.sp, kWho.bot, "k")
	if (tonumber(kWho.id) or 0) > 0 then killCredit:Fire(kWho.id, victim, seen[victim]) end -- v1.2
	if script:GetAttribute("KillFeedPlayerKillStatEnabled") ~= false and tostring(kWho.key):sub(1, 1) == "u" and tostring(vWho.key):sub(1, 1) == "u" then -- v1.1
		stat(kWho.key, kWho.name, kWho.team, kWho.sp, kWho.bot, "pk")
	end
	local e = {k = kWho.name, kTeam = kWho.team, kBot = kWho.bot, kId = kWho.id, kSp = kWho.sp, how = how, v = vWho.name,
		vTeam = vWho.team, vBot = vWho.bot, vId = vWho.id, vSp = vWho.sp, at = now()}
	if script:GetAttribute("KillFeedPersonaEnabled") ~= false then e.kP, e.vP = kWho.p == true, vWho.p == true end -- v1.3
	remote:FireAllClients(e)
	bump("KillFeedSent")
	script:SetAttribute("KillFeedLast", ("%s > %s > %s"):format(e.k, how, e.v))
end

local function onKilledAt(model, vWhoFn)
	local at = model:GetAttribute("KilledAt")
	if type(at) ~= "number" or seen[model] ~= nil then return end
	seen[model] = at
	report(model, vWhoFn(), model:GetAttribute("KilledBy"), howOf(model:GetAttribute("KilledWith")))
end

local function fallback(model, vWhoFn)
	task.delay(FALLBACK_WAIT, function()
		if seen[model] ~= nil then return end
		seen[model] = true
		local by, hitAt = model:GetAttribute("LastHitBy"), tonumber(model:GetAttribute("LastHitAt"))
		local win = tonumber(script:GetAttribute("KillFeedLastHitWindow")) or 5
		if not (hitAt and now() - hitAt <= win) then by = nil end
		report(model, vWhoFn(), by, "")
	end)
end

-- players
local function watchCharacter(pl, c)
	local function vWho()
		return {name = pl.DisplayName, team = pl:GetAttribute("HardpointTeam") or "", bot = false, id = pl.UserId,
			sp = c:GetAttribute("Species") or "", key = "u" .. pl.UserId}
	end
	local startAt = c:GetAttribute("KilledAt") -- a stamp already there is not this life's
	if startAt ~= nil then seen[c] = startAt end
	c:GetAttributeChangedSignal("KilledAt"):Connect(function()
		if c:GetAttribute("ArenaPvPBridged") == true then onKilledAt(c, vWho) end
	end)
	local hum = c:WaitForChild("Humanoid", 10)
	if hum then
		hum.Died:Connect(function()
			if c:GetAttribute("ArenaPvPBridged") == true then fallback(c, vWho) end
		end)
	end
end
local function onPlayer(pl)
	pl.CharacterAdded:Connect(function(c) watchCharacter(pl, c) end)
	if pl.Character then task.spawn(watchCharacter, pl, pl.Character) end
end
Players.PlayerAdded:Connect(onPlayer)
for _, pl in ipairs(Players:GetPlayers()) do task.spawn(onPlayer, pl) end

-- practice bots
local function watchBot(m)
	if not m:IsA("Model") or m:GetAttribute("PracticeBot") ~= true then return end
	local function vWho()
		return {name = m:GetAttribute("DisplayName") or m.Name, team = m:GetAttribute("HardpointBotTeam") or "", bot = true, id = 0,
			sp = m:GetAttribute("Species") or "", key = "b" .. m.Name, p = m:GetAttribute("FillerPersona") == true} -- v1.3: + p
	end
	local startAt = m:GetAttribute("KilledAt")
	if startAt ~= nil then seen[m] = startAt end
	m:GetAttributeChangedSignal("KilledAt"):Connect(function() onKilledAt(m, vWho) end)
	local last = tonumber(m:GetAttribute("DummyHealth")) or 1
	m:GetAttributeChangedSignal("DummyHealth"):Connect(function()
		local h = tonumber(m:GetAttribute("DummyHealth")) or 0
		if last > 0 and h <= 0 then fallback(m, vWho) end
		last = h
	end)
end
task.spawn(function()
	local island = workspace:WaitForChild("DinoIsland", 60)
	local f = island and island:WaitForChild("Bots", 60)
	if not f then return end
	botFolder = f
	f.ChildAdded:Connect(watchBot)
	for _, m in ipairs(f:GetChildren()) do watchBot(m) end
end)
