-- MineServer v1.14 (Mecha Dino Arena) — Shock Mine, the raptor's trap part (path "traps"). MDA-80, plan
-- docs/plans/RAPTOR_TRAPS_v1.0.md Task 3, mockup docs/mockups/raptor_traps_options.html option B "Shock mine"
-- (Kepu 2026-10-29: "scrap it and introduce traps"; the damage hurts players too; bots trigger mines and are slowed).
-- Settings come from the character (SkillEffects 1.9): MineEnabled (bought AND slotted), MineDamage (15), MineSlow
--   (0.5 speed multiplier), MineSlowTime (2 s), MineCooldown (12; 8.8 from III), MineMax (1; 2 from II), MineJam (star).
-- Client -> server: ReplicatedStorage.DinoMineRequest:FireServer(clientServerTime) (MechaButtons 1.11). Checks, first
--   failing wins: "badArg", "dead", "disabled" (MineServerEnabled false or MineEnabled ~= true), "stunned"
--   (StunnedUntil > now), "latched" (PounceLatched), "cooldown" (now < MineReadyAt), "ok".
--   ok: MineReadyAt = now + MineCooldown, MineCount + 1, MineStartedAt = now (last; CloakServer 1.5 ends your cloak).
-- Throw: the landing point is THROW_DIST (30) studs ahead along the flat facing, pulled back to 2 studs before a wall
--   in the way (raycast that respects CanCollide), then dropped onto the ground below it. The mine flies there on an arc
--   (ARC_TIME 0.6 s, ARC_HEIGHT 8) and arms ARM_TIME (0.5) s after landing.
-- Mine: Model "ShockMine" (attributes MineOwner = owner name, MineState "flying" / "arming" / "armed"): "Base" (dark
--   disc, 3 studs), "Ring" (cyan neon ring, 3.6 studs), "Mast" (dark post 1.6 studs) with "Light" on top (cyan neon
--   ball 1.3 with a PointLight; steady while arming, blinking every 0.25 s once armed) and "TriggerRing" (faint cyan
--   ring on the ground, TRIGGER x 2 wide; Play: the flat disc alone was hard to see from the default camera at 30
--   studs); all anchored, no collide / query / touch.
-- Trigger: an armed mine goes off when a dino other than its owner (another player's character or a bot in
--   DinoIsland.Bots, alive) has its HumanoidRootPart within TRIGGER (6) studs + half its smaller width, flat, and
--   between 2 studs below and its height + 4 above the mine. Only the first dino found is hit.
--   * Damage MineDamage: a player: Humanoid:TakeDamage (Energy Shield's block applies), LastHitBy = owner name,
--     LastHitAt = now; a bot: DummyHealth -= damage, a killing blow stamps KilledBy / KilledByUserId / KilledWith "mine"
--     / KilledAt (last).
--   * Slow: MineSlowUntil = now + MineSlowTime, MineSlowMul = MineSlow on the target. Players: SprintTest 1.8 applies it.
--     Bots: this script scales the bot's Humanoid.WalkSpeed on every Stepped while slowed (it remembers the speed the
--     bot's AI last set, so the AI's own changes still land) and puts it back after; BotServer is not changed.
--   * star (owner's MineJam): PartsJammedAt = now on the target (AdrenalineServer / EnergyShieldServer / MechaButtons).
--   * Look: a cyan neon burst "MineBurst" (14 studs, 0.35 s) with sparks.
--   Target diagnostics: MineHitBy, MineHitCount; bots MineSlowed (true / false).
-- Removal: over MineMax the oldest is removed ("replaced"); after LIFETIME (60) s ("expired"); when the owner dies, leaves,
--   or MineEnabled turns false ("removed"); a hit ("hit").
-- Settings: script attribute MineServerEnabled (default true; false removes every mine and refuses throws).
-- Diagnostics: script MineServerVersion, MineRequests, MineThrown, MineHits; owner character MineServerResult,
--   MineCount, MineOut (mines on the ground), MineLastEnd ("hit" / "expired" / "replaced" / "removed"), MineLastHit.
-- v1.1 (MDA-81; Kepu 2026-10-29 after v84: "a bot walked on it but it didn't do anything to the bot noticeably ... I need
--   to see some effects on the player and make this an actual useful gadget" -> "Blast + launch", damage "25", feedback
--   "Zap on the dino", "Damage number", "Zap sound"). Launch mode (script attribute MineLaunchEnabled, default true;
--   false = the 1.0 slow), with the owner's MineLaunch (25 studs) and MineDaze (1 s) (SkillEffects 1.10):
--   * the hit dino takes MineDamage (SkillTree 1.13: 25) as in 1.0, then is thrown MineLaunch studs away from the mine:
--     a player through the game's stun toss (StunTossFrom = the mine, StunTossDistance, StunTossAt = now, then
--     StunnedUntil = now + TOSS_TIME 0.6 + MineDaze; StunClient flings, flips and lays it down, StunFX shows the stars,
--     Thick Hide's stun rules apply); a bot by this script (anchored arc TOSS_TIME s, TOSS_HEIGHT 8, one backward flip,
--     kept inside the island's IslandWanderLimit), then StunnedUntil = landing + MineDaze so BotServer lays it down; a
--     bot that is already anchored or busy (BotState pounce / latch / ram / pinned / ko / tossed / stunned / getup /
--     shake) is only dazed (MineDaze). No slow in launch mode. Bot diagnostic MineLaunchResult ("tossed" / "stunOnly").
--   * Zap: while thrown + dazed the target's root carries sparks "MineZapSparks", a light "MineZapLight" and 4
--     crackling Beams "MineZapArc_1..4" re-drawn every 0.06 s across its body.
--   * Damage number: a BillboardGui "MineDamagePop" over the target ("-25", or "BLOCKED" when a player's health did not
--     drop, e.g. Energy Shield) that rises and fades in 0.9 s.
--   * Sound: script attribute MineSoundId (default rbxassetid://138132512434499 "sfx impactlightning", Creator Store,
--     free; "" = silent) plays from "MineZapSound" at the blast.
-- v1.2 (MDA-82; Kepu 2026-10-29: "Yes energy shield blocks it"): a player whose Energy Shield is up (EnergyShieldUntil >
--   now) is not thrown or dazed by a mine (the shield already blocked the damage); the pop reads "BLOCKED", the zap
--   flickers 0.3 s, target diagnostic MineBlockedAt. The star jam does not land either (Kepu: "It shouldn't break the
--   shield if the shield was equipped before stepping on it").
-- v1.3 (test hook, Kepu: "have a bot drop one in front of you then you test it with a shield"): BindableFunction
--   "MineTestDrop" under this script (server only; clients cannot reach it). MineTestDrop:Invoke(owner, groundPos, opts)
--   places a mine owned by owner (a bot model or a character) at groundPos, arming ARM_TIME s later, with opts.dmg (25),
--   opts.launch (25), opts.daze (1), opts.jam (false); everything else as a thrown mine (the owner is never hit; any
--   player character and every other bot is a target). Returns "ok" / "badArg". Diagnostic: script MineTestDrops.
-- v1.4 (Main Menu, MDA-88, plan docs/plans/MAIN_MENU_v1.0.md Task 4, ADR-005; Kepu: Sandbox = no player damage, Arena =
--   PvP): before a mine goes off on a target, ModeRules 1.0 canAffect(owner is a player, target is a player, target's player
--   InMenu, ModeRules.currentMode() at start) must be true. false -> the mine ignores that target (it stays armed, no damage
--   / throw / daze / jam); once per mine per target: target ModeBlockedAt (server time), owner ModeBlockedTarget (target
--   name), script MineModeBlocks + 1. So in the Sandbox a player's mine hits bots only, a bot-owned test mine
--   (MineTestDrop) still hits players, nobody's mine hits a player in the menu; in the Arena player mines hit players.
--   Switch: script attribute MineModeRulesEnabled (default true; false = v1.3, read on every check). Diagnostic: script
--   MineMode ("sandbox" / "arena").
-- v1.5 (Lab, MDA-96, plan docs/plans/LAB_v1.0.md Task 1; Kepu 2026-10-29: "Add a preview builder"): BindableFunction
--   "BuildPreview" under this script (server only). Invoke() builds one mine with the same makeMine code at the
--   origin, takes it out of Workspace (it is never armed or tracked) and returns its Model "ShockMine" without the
--   TriggerRing. LabPreviewServer 1.0 turns it into the Lab card model. Switch: script attribute MineServerPreviewEnabled
--   (default true; false -> returns nil).
-- v1.6 (PvP pin, Kepu 2026-10-30: "When I pounce it makes you hang on the other raptor" -> "Pinned down, no escape"; "The counters for Pounce is to shield and use adrenaline mid pounce" -> only Shield + Adrenaline while pinned):
--   Shock Mine throws is refused while you are pinned by another player ("pinned": character PinHeld == true, set by PounceServer
--   1.8), checked right after "stunned". Script attribute MinePinnedBlockEnabled (default true; false = v1.5).
--   Also in v1.6 (Kepu 2026-10-30: "for the mine I need at least 3 to be dropped down" -> "3 charges, drop
--   back-to-back"; "Enemy mines will be red friendly mines blue" -> "Yours blue, enemies' red"):
--   * charges: while script attribute MineChargesEnabled ~= false, a player holds max(MineCharges (script attribute,
--     default 3), MineMax) charges (full at spawn). A throw needs 1 charge ("cooldown" at 0) and uses it; empty charges
--     refill one at a time, MineCooldown s each (the first starts when a throw leaves the charges below full). Up to
--     that many mines stay on the ground (oldest "replaced" past it). Published on the character (also every 0.2 s while
--     refilling): MineChargesLeft, MineChargesMax, MineNextChargeAt (server time, 0 when full), and MineReadyAt = 0 while
--     a charge is left, else MineNextChargeAt (so the buttons show ready / cooling as before). false = 1.5: one throw per
--     MineCooldown, MineMax on the ground.
--   * colours: every mine model and its "MineBurst" carry MineOwner (owner name); MineColors 1.0 (StarterPlayerScripts)
--     paints them on each screen: your own blue, everyone else's red. The server still builds them cyan.
-- v1.7 (Herrera Strobe Frill daze, MDA-155, plan docs/plans/HERRERA_PARTS_v1.0.md "Pass 2 — build map"): a request while
--   the character's DazedUntil (HerreraMovesServer 1.0) is in the future is refused ("dazed"), right after "stunned". Switch:
--   script attribute MineDazeEnabled (default true, read at each request; false = 1.6).
-- v1.8 (Arena squads, MDA-159, plan docs/plans/SQUADS_v1.0.md Task S2, ADR-006; Kepu 2026-10-31 "turning friendly fire off",
--   picked "Everything harmful"): mayAffect(source, target) is also false for a squadmate (wraps the ModeRules check), so no squadmate is ever picked, hit or slowed. Squadmates = SquadRules 1.0 sameChar (same Arena squad; a test target's
--   SquadTestId counts). Switch: script attribute MineServerSquadEnabled (default true, read at each check; false = 1.7).
--   Diagnostic: script MineServerSquadSkips (count of squadmate skips / refusals).
-- v1.12 (Bots v2, MDA-468, plan docs/plans/BOTS_V2_v1.0.md T3; found in Studio 2026-11-11: practice bots frozen at WalkSpeed
--   0.0055 / 0 because several scripts' bot-slow loops each took the other's slowed speed as their base every frame):
--   a practice bot (PracticeBot = true) in the bot-slow loop gets model attributes SlowMul_Mine / SlowUntil_Mine (this slow's
--   multiplier and end, server time) instead of a WalkSpeed write, any speed this loop had set is given back, and it leaves the
--   loop; PracticeBrain 2.0 owns the bot's WalkSpeed (base x the active SlowMul_*). Other bots and players: as before.
--   Switch: script attribute MineServerBotSlowAttrEnabled (default true, read per frame; false = the previous version).
-- v1.13 (Bots v2, MDA-471, plan docs/plans/BOTS_V2_v1.0.md T7; Kepu 2026-11-11 20:39 "the damn bots don't even use their
--   attack buttons or their mecha"): a bot entrance. Every remote handler of this script is connected through botHook(remote)
--   (handler bodies unchanged), which also files it by the remote's name. Server-only BindableFunction "BotMechaUse" (child):
--   Invoke(model, remoteName, ...the remote's own arguments...) runs every handler filed for that remote, in order, with
--   ServerStorage.DinoArcade.BotProxy.of(model) as the player (the model is its Character; PracticeBot models only).
--   Returns "ok" (the handlers ran; their results land on the model as for a player), "off", "badArg", "noHandler" or
--   "botUnsupported" (a handler errored; script attribute MineServerBotMechaError keeps "<remote>: <error>").
--   Switch: script attribute MineServerBotMechaEnabled (default true, read per call).
--   The first call for a bot also runs this script's player-join handlers (Players.PlayerAdded, filed through botJoin) with
--   the proxy and waits 0.2 s, so the bot's character is set up here like a player's (BotProxy 1.1 gives the proxy stub
--   CharacterAdded / CharacterRemoving signals).
local function __prematchLocked(player) -- v1.14: PracticeServer 1.12 pre-match lock (see VERSION 1.14)
	local c = player and player.Character
	return c ~= nil and (tonumber(c:GetAttribute("PrematchLockUntil")) or 0) > workspace:GetServerTimeNow()
end
local __botHandlers = {} -- v1.13: remote name -> handlers (see the header)
local function botHook(remote)
	return {Connect = function(_, fn)
		local list = __botHandlers[remote.Name] or {}
		__botHandlers[remote.Name] = list
		table.insert(list, fn)
		return remote.OnServerEvent:Connect(function(player, ...) -- v1.14: dropped while pre-match locked
			if __prematchLocked(player) then return end
			return fn(player, ...)
		end)
	end}
end
local __botJoiners = {} -- v1.13: player-join handlers (see the header)
local function botJoin(signal)
	return {Connect = function(_, fn)
		table.insert(__botJoiners, fn)
		return signal:Connect(fn)
	end}
end
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local VERSION = "1.8"
VERSION = "1.9" -- v1.9 Sap Wall between the mine and the dino stops the zap
-- v1.9 (MDA-353) Sap Wall: a live Sap Wall on the attacker (or splash centre) -> target line stops the hit (ServerStorage.DinoArcade
--   SapWallBlock.between). Switch: script attribute MineServerSapWallEnabled (default true, read at each hit). Diagnostics: script
--   MineServerSapWallBlocks (count), MineServerSapWallBlockedAt (server time).
VERSION = "1.10" -- v1.10 shot pass: faster shots, strong aim assist
-- v1.10 (Kepu 2026-11-09 "all the projectile shots need to be faster and more auto aim assist on it and longer
--   range" -> 1.5x faster, 2x range, "Strong" assist = snap to a target within 45 degrees of the aim; plan
--   docs/plans/SHOT_PASS_v1.0.md): the mine is thrown THROW_DIST x 2 (30 -> 60 studs) and flies ARC_TIME / 1.5 (0.6
--   -> 0.4 s; per mine, m.arcTime). No snap (a trap is laid ahead). Switch: script attribute ShotPassEnabled
--   (default true, read at each throw; false = 1.9).
VERSION = "1.11" -- v1.11 armor on every hit (MDA-366)
VERSION = "1.12" -- v1.12 practice bot slows as attributes
-- v1.11 (MDA-366, plan docs/plans/BALANCE_PASS_v1.0.md; Kepu 2026-11-09 "Every attack"): armor (Thick Hide / Armored Hide /
--   Wiry Frame = the victim's StatDamageTakenMul) now cuts the Shock Mine zap, on players (Humanoid) and on DummyHealth targets:
--   damage x BoneCrest.armor(victim) (ServerStorage.DinoArcade.BoneCrest 1.7, one shared call). Switch: script attribute
--   MineServerArmorAllEnabled (default true, read at each hit; false = 1.10). Diagnostic: script MineServerArmorCuts (count of hits cut).
local SHOT_SPEED_MUL, SHOT_ASSIST_DEG = 1.5, 45 -- v1.10
local function shotPass() return script:GetAttribute("ShotPassEnabled") ~= false end -- v1.10
if script:GetAttribute("ShotPassEnabled") == nil then script:SetAttribute("ShotPassEnabled", true) end -- v1.10
local sapBlocked do
	local mod
	sapBlocked = function(from, to)
		if script:GetAttribute("MineServerSapWallEnabled") == false then return false end
		if mod == nil then mod = false; pcall(function() mod = require(game:GetService("ServerStorage").DinoArcade.SapWallBlock) end) end
		if not (mod and mod.between and mod.between(from, to)) then return false end
		script:SetAttribute("MineServerSapWallBlocks", (script:GetAttribute("MineServerSapWallBlocks") or 0) + 1)
		script:SetAttribute("MineServerSapWallBlockedAt", workspace:GetServerTimeNow())
		return true
	end
	if script:GetAttribute("MineServerSapWallEnabled") == nil then script:SetAttribute("MineServerSapWallEnabled", true) end
end
local THROW_DIST, ARC_TIME, ARC_HEIGHT, ARM_TIME = 30, 0.6, 8, 0.5
local TRIGGER, LIFETIME, BLINK = 6, 60, 0.25
local VOLT, VOLT_CORE = Color3.fromRGB(127, 233, 255), Color3.fromRGB(225, 250, 255)
local DARK = Color3.fromRGB(46, 52, 62)
local TOSS_TIME, TOSS_HEIGHT = 0.6, 8 -- v1.1: TOSS_TIME matches StunClient's toss
local BUSY = {pounce = true, latch = true, latched = true, ram = true, pinned = true, ko = true, tossed = true,
	stunned = true, getup = true, shake = true} -- v1.1: bot states that are not thrown

script:SetAttribute("MineServerVersion", VERSION)
if script:GetAttribute("MinePinnedBlockEnabled") == nil then script:SetAttribute("MinePinnedBlockEnabled", true) end -- v1.6
if script:GetAttribute("MineServerEnabled") == nil then script:SetAttribute("MineServerEnabled", true) end
script:SetAttribute("MineRequests", 0)
script:SetAttribute("MineThrown", 0)
script:SetAttribute("MineHits", 0)
local function on() return script:GetAttribute("MineServerEnabled") ~= false end
if script:GetAttribute("MineLaunchEnabled") == nil then script:SetAttribute("MineLaunchEnabled", true) end -- v1.1
if script:GetAttribute("MineSoundId") == nil then script:SetAttribute("MineSoundId", "rbxassetid://138132512434499") end -- v1.1
local function launchOn() return script:GetAttribute("MineLaunchEnabled") ~= false end
local function now() return workspace:GetServerTimeNow() end

-- v1.4: ModeRules
local ModeRules = require(game:GetService("ServerStorage"):WaitForChild("DinoArcade"):WaitForChild("ModeRules"))
local MODE = ModeRules.currentMode()
script:SetAttribute("MineMode", MODE)
script:SetAttribute("MineModeBlocks", 0)
if script:GetAttribute("MineModeRulesEnabled") == nil then script:SetAttribute("MineModeRulesEnabled", true) end
-- MineServer v1.16 (Troodon Parts Rework v1.0 Task 3, MDA-655; Kepu 2026-12-11 15:33 "nobody able to hit it"): a target whose
--   TrooRiftHiddenUntil (server time, TrooMovesServer 1.17: a troodon placing a Portal Rift, anyone travelling one) is ahead is
--   skipped. Switch: script attribute MineRiftHiddenEnabled (default true, read per check; false = the previous version).
if script:GetAttribute("MineRiftHiddenEnabled") == nil then script:SetAttribute("MineRiftHiddenEnabled", true) end
local function riftHidden(m)
	return script:GetAttribute("MineRiftHiddenEnabled") ~= false and typeof(m) == "Instance"
		and (tonumber(m:GetAttribute("TrooRiftHiddenUntil")) or 0) > workspace:GetServerTimeNow()
end
local function mayAffect(source, target)
	if riftHidden(target) then return false end -- v1.16
	if script:GetAttribute("MineModeRulesEnabled") == false then
		return true
	else
		local tpl = Players:GetPlayerFromCharacter(target)
		local spl = Players:GetPlayerFromCharacter(source)
		local inMenu = tpl ~= nil and tpl:GetAttribute("InMenu") == true
		return ModeRules.canAffect(spl ~= nil, tpl ~= nil, inMenu, MODE)
	end
end
-- v1.8: squadmates are never targets (SquadRules 1.0, loaded on first use)
local squadMod
local function squadmate(a, b)
	if script:GetAttribute("MineServerSquadEnabled") == false then return false end
	if not squadMod then
		local arc = game:GetService("ServerStorage"):FindFirstChild("DinoArcade")
		local m = arc and arc:FindFirstChild("SquadRules")
		if not m then return false end
		local ok, mod = pcall(require, m)
		if not ok then return false end
		squadMod = mod
	end
	if squadMod.sameChar(a, b) then
		script:SetAttribute("MineServerSquadSkips", (script:GetAttribute("MineServerSquadSkips") or 0) + 1)
		return true
	end
	return false
end
do -- v1.8: wrap the mode check with the squad check
	local modeOnly = mayAffect
	mayAffect = function(source, target)
		if squadmate(source, target) then return false end
		return modeOnly(source, target)
	end
end

local remote = ReplicatedStorage:FindFirstChild("DinoMineRequest")
if not remote then
	remote = Instance.new("RemoteEvent")
	remote.Name = "DinoMineRequest"
	remote.Parent = ReplicatedStorage
end

local chars = {} -- [char] = {hum, mines = {mine...}}
-- mine = {owner, model, light, from, to, t0, landAt, armAt, dieAt, dmg, slow, slowTime, jam, state}
local botSlow = {} -- [bot model] = {hum, base, set}

local function alive(model)
	local hum = model:FindFirstChildOfClass("Humanoid")
	if Players:GetPlayerFromCharacter(model) then return hum ~= nil and hum.Health > 0 end
	local dh = model:GetAttribute("DummyHealth")
	if dh ~= nil then return (tonumber(dh) or 0) > 0 end
	return hum == nil or hum.Health > 0
end

local function targets(owner)
	local out = {}
	for _, pl in ipairs(Players:GetPlayers()) do
		local c = pl.Character
		if c and c ~= owner then table.insert(out, c) end
	end
	local island = workspace:FindFirstChild("DinoIsland")
	local bots = island and island:FindFirstChild("Bots")
	if bots then
		for _, m in ipairs(bots:GetChildren()) do
			if m:IsA("Model") then table.insert(out, m) end
		end
	end
	return out
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.RespectCanCollide = true

local function part(name, size, cf, color, parent, shape, neon)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	if shape then p.Shape = shape end
	if neon then p.Material = Enum.Material.Neon else p.Material = Enum.Material.Metal end
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = parent
	return p
end

-- the mine's parts, placed around a ground point (pos = the disc's bottom centre)
local FLAT = CFrame.Angles(0, 0, math.rad(90)) -- a cylinder's axis is X; stand it up so the disc lies flat
local function placeMine(m, pos)
	m.base.CFrame = CFrame.new(pos + Vector3.new(0, 0.25, 0)) * FLAT
	m.ring.CFrame = CFrame.new(pos + Vector3.new(0, 0.3, 0)) * FLAT
	m.mast.CFrame = CFrame.new(pos + Vector3.new(0, 1.1, 0)) * FLAT
	m.light.CFrame = CFrame.new(pos + Vector3.new(0, 2.0, 0))
	m.zone.CFrame = CFrame.new(pos + Vector3.new(0, 0.08, 0)) * FLAT
end
local function makeMine(owner, pos)
	local model = Instance.new("Model")
	model.Name = "ShockMine"
	model:SetAttribute("MineOwner", owner.Name)
	model:SetAttribute("MineState", "flying")
	local m = {model = model}
	m.base = part("Base", Vector3.new(0.5, 3, 3), CFrame.new(pos), DARK, model, Enum.PartType.Cylinder)
	m.ring = part("Ring", Vector3.new(0.12, 3.6, 3.6), CFrame.new(pos), VOLT, model, Enum.PartType.Cylinder, true)
	m.ring.Transparency = 0.4
	m.mast = part("Mast", Vector3.new(1.6, 0.25, 0.25), CFrame.new(pos), DARK, model, Enum.PartType.Cylinder)
	m.light = part("Light", Vector3.one * 1.3, CFrame.new(pos), VOLT_CORE, model, Enum.PartType.Ball, true)
	m.zone = part("TriggerRing", Vector3.new(0.06, TRIGGER * 2, TRIGGER * 2), CFrame.new(pos), VOLT, model,
		Enum.PartType.Cylinder, true)
	m.zone.Transparency = 0.8
	local li = Instance.new("PointLight")
	li.Color, li.Range, li.Brightness = VOLT, 10, 2
	li.Parent = m.light
	placeMine(m, pos)
	model.Parent = workspace
	return m
end

local function burst(pos, ownerName)
	local p = part("MineBurst", Vector3.one * 2, CFrame.new(pos), VOLT, workspace, Enum.PartType.Ball, true)
	if ownerName then p:SetAttribute("MineOwner", ownerName) end -- v1.6: MineColors paints it
	p.Transparency = 0.15
	local pe = Instance.new("ParticleEmitter")
	pe.Color = ColorSequence.new(VOLT_CORE, VOLT)
	pe.LightEmission = 1
	pe.Lifetime = NumberRange.new(0.2, 0.45)
	pe.Speed = NumberRange.new(20, 34)
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Size = NumberSequence.new(0.8, 0)
	pe.Rate = 0
	pe.Parent = p
	pe:Emit(40)
	TweenService:Create(p, TweenInfo.new(0.35), {Size = Vector3.one * 14, Transparency = 1}):Play()
	Debris:AddItem(p, 0.5)
end

local function setOut(owner)
	local st = chars[owner]
	owner:SetAttribute("MineOut", st and #st.mines or 0)
end

local function removeMine(m, reason)
	if m.done then return end
	m.done = true
	if m.model then m.model:Destroy() end
	local st = chars[m.owner]
	if st then
		for i, x in ipairs(st.mines) do
			if x == m then table.remove(st.mines, i) break end
		end
	end
	if m.owner.Parent then
		m.owner:SetAttribute("MineLastEnd", reason)
		setOut(m.owner)
	end
end
local function removeAll(owner, reason)
	local st = chars[owner]
	if not st then return end
	for i = #st.mines, 1, -1 do removeMine(st.mines[i], reason) end
end

-- v1.1: a bot thrown away from the mine (players use StunClient's toss)
local botGround do -- v1.15: BotGround 1.0 (see the MineSkipTreesEnabled note)
	local mod
	botGround = function()
		if mod == nil then mod = false; pcall(function() mod = require(game:GetService("ServerStorage").DinoArcade.BotGround) end) end
		return mod or nil
	end
	if script:GetAttribute("MineSkipTreesEnabled") == nil then script:SetAttribute("MineSkipTreesEnabled", true) end
end
local function launchBot(model, from, dist, daze)
	local hrp = model:FindFirstChild("HumanoidRootPart")
	local t = now()
	if not hrp or hrp.Anchored or BUSY[tostring(model:GetAttribute("BotState"))] then
		model:SetAttribute("StunnedUntil", math.max(tonumber(model:GetAttribute("StunnedUntil")) or 0, t + daze))
		model:SetAttribute("MineLaunchResult", "stunOnly")
		return
	end
	local start = hrp.Position
	local away = Vector3.new(start.X - from.X, 0, start.Z - from.Z)
	if away.Magnitude < 0.5 then away = -Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z) end
	if away.Magnitude > 1e-3 then away = away.Unit else away = Vector3.zAxis end
	local isl = workspace:FindFirstChild("DinoIsland")
	local limit = (isl and isl:GetAttribute("IslandWanderLimit")) or 230
	local land = Vector3.new(start.X, 0, start.Z) + away * dist
	land = Vector3.new(math.clamp(land.X, -limit, limit), 0, math.clamp(land.Z, -limit, limit))
	local ex = {}
	for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ex, pl.Character) end end
	local bots = isl and isl:FindFirstChild("Bots")
	if bots then table.insert(ex, bots) end
	local tg = isl and isl:FindFirstChild("TallGrass")
	if tg then table.insert(ex, tg) end
	rayParams.FilterDescendantsInstances = ex
	local g0 = workspace:Raycast(start + Vector3.new(0, 2, 0), Vector3.new(0, -60, 0), rayParams)
	local lift = g0 and (start.Y - g0.Position.Y) or 3
	local g1 = workspace:Raycast(Vector3.new(land.X, start.Y + 40, land.Z), Vector3.new(0, -140, 0), rayParams)
	local landY = (g1 and g1.Position.Y or (start.Y - lift)) + lift
	local landPos = Vector3.new(land.X, landY, land.Z)
	local bg = botGround() -- v1.15: trees left out (BotGround 1.0)
	if bg then
		local ly
		lift, ly = bg.fit(script, "Mine", start, land, start.Y + 40, 140, rayParams.FilterDescendantsInstances, lift, landPos.Y, true)
		landY = ly
		landPos = Vector3.new(land.X, ly, land.Z)
	end
	local rot = CFrame.lookAt(Vector3.zero, -away) -- faces the mine, flies backward
	hrp.Anchored = true
	model:SetAttribute("MineLaunchResult", "tossed")
	task.spawn(function()
		local t0 = os.clock()
		while model.Parent do
			local u = math.min(1, (os.clock() - t0) / TOSS_TIME)
			local e = u * u * (3 - 2 * u)
			local pos = start:Lerp(landPos, u) + Vector3.new(0, 4 * TOSS_HEIGHT * u * (1 - u), 0)
			hrp.CFrame = CFrame.new(pos) * rot * CFrame.Angles(2 * math.pi * e, 0, 0) -- one backward flip
			if u >= 1 then break end
			RunService.Heartbeat:Wait()
		end
		if model.Parent then
			hrp.CFrame = CFrame.new(landPos) * rot
			hrp.Anchored = false
			model:SetAttribute("StunnedUntil", math.max(tonumber(model:GetAttribute("StunnedUntil")) or 0, now() + daze))
		end
	end)
end

-- v1.1: crackling arcs, sparks and a light on the hit dino for dur seconds
local function zap(target, dur)
	local root = target:FindFirstChild("HumanoidRootPart")
	if not root or dur <= 0 then return end
	local half = target:GetExtentsSize() / 2
	local made = {}
	local pe = Instance.new("ParticleEmitter")
	pe.Name = "MineZapSparks"
	pe.Color = ColorSequence.new(VOLT_CORE, VOLT)
	pe.LightEmission = 1
	pe.Rate = 90
	pe.Lifetime = NumberRange.new(0.15, 0.35)
	pe.Speed = NumberRange.new(10, 18)
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Size = NumberSequence.new(0.8, 0)
	pe.Parent = root
	table.insert(made, pe)
	local li = Instance.new("PointLight")
	li.Name = "MineZapLight"
	li.Color, li.Range, li.Brightness = VOLT, 16, 4
	li.Parent = root
	table.insert(made, li)
	local arcs = {}
	for i = 1, 4 do
		local a0 = Instance.new("Attachment")
		a0.Name = "MineZapA_" .. i
		a0.Parent = root
		local a1 = Instance.new("Attachment")
		a1.Name = "MineZapB_" .. i
		a1.Parent = root
		local bm = Instance.new("Beam")
		bm.Name = "MineZapArc_" .. i
		bm.Attachment0, bm.Attachment1 = a0, a1
		bm.Color = ColorSequence.new(Color3.new(1, 1, 1), VOLT)
		bm.LightEmission = 1
		bm.FaceCamera = true
		bm.Segments = 10
		bm.Width0, bm.Width1 = 0.45, 0.12
		bm.Transparency = NumberSequence.new(0)
		bm.Parent = root
		table.insert(arcs, {a0 = a0, a1 = a1, bm = bm})
		table.insert(made, a0)
		table.insert(made, a1)
		table.insert(made, bm)
	end
	local function rnd() return Vector3.new((math.random() * 2 - 1) * half.X, (math.random() * 2 - 1) * half.Y, (math.random() * 2 - 1) * half.Z) end
	task.spawn(function()
		local t0 = os.clock()
		while os.clock() - t0 < dur and root.Parent do
			for _, a in ipairs(arcs) do
				a.a0.Position, a.a1.Position = rnd(), rnd()
				a.bm.CurveSize0, a.bm.CurveSize1 = (math.random() - 0.5) * 6, (math.random() - 0.5) * 6
			end
			task.wait(0.06)
		end
		for _, x in ipairs(made) do x:Destroy() end
	end)
end

-- v1.1: a rising damage number over the hit dino
local function pop(target, text)
	local root = target:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local h = target:GetExtentsSize().Y
	local bb = Instance.new("BillboardGui")
	bb.Name = "MineDamagePop"
	bb.Size = UDim2.fromOffset(140, 56)
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.MaxDistance = 300
	bb.StudsOffset = Vector3.new(0, h * 0.5 + 1.5, 0)
	local tl = Instance.new("TextLabel")
	tl.BackgroundTransparency = 1
	tl.Size = UDim2.fromScale(1, 1)
	tl.Font = Enum.Font.GothamBlack
	tl.TextScaled = true
	tl.Text = text
	tl.TextColor3 = VOLT_CORE
	tl.TextStrokeColor3 = Color3.fromRGB(10, 40, 70)
	tl.TextStrokeTransparency = 0
	tl.Parent = bb
	bb.Adornee = root
	bb.Parent = root
	TweenService:Create(bb, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{StudsOffset = bb.StudsOffset + Vector3.new(0, 4, 0)}):Play()
	TweenService:Create(tl, TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, 0.4),
		{TextTransparency = 1, TextStrokeTransparency = 1}):Play()
	Debris:AddItem(bb, 1)
end

-- v1.1: the blast sound
local function zapSound(pos)
	local id = script:GetAttribute("MineSoundId")
	if typeof(id) ~= "string" or id == "" then return end
	local p = part("MineZapSound", Vector3.one * 0.2, CFrame.new(pos), VOLT, workspace)
	p.Transparency = 1
	local snd = Instance.new("Sound")
	snd.SoundId = id
	snd.Volume = 1
	snd.RollOffMaxDistance = 220
	snd.Parent = p
	snd:Play()
	Debris:AddItem(p, 4)
end

local armorMul do -- v1.11 (MDA-366): armor on every attack, ServerStorage.DinoArcade.BoneCrest 1.7 armor()
	local mod
	armorMul = function(victim)
		if script:GetAttribute("MineServerArmorAllEnabled") == false then return 1 end
		if mod == nil then mod = false; pcall(function() mod = require(game:GetService("ServerStorage"):WaitForChild("DinoArcade", 5):WaitForChild("BoneCrest", 5)) end) end
		local a = mod and mod.armor and mod.armor(victim) or 1
		if a ~= 1 then script:SetAttribute("MineServerArmorCuts", (script:GetAttribute("MineServerArmorCuts") or 0) + 1) end
		return a
	end
	if script:GetAttribute("MineServerArmorAllEnabled") == nil then script:SetAttribute("MineServerArmorAllEnabled", true) end
end
local function hit(m, target)
	if sapBlocked(m.to + Vector3.new(0, 1, 0), target) then return end -- v1.9: Sap Wall
	local t = now()
	local owner = m.owner
	local pl = Players:GetPlayerFromCharacter(target)
	local launch = launchOn() and (m.launch or 0) > 0 -- v1.1
	local dmg = m.dmg * armorMul(target) -- v1.11 (MDA-366): armor
	local popText = "-" .. math.floor(dmg + 0.5) -- v1.1
	if pl then
		local hum = target:FindFirstChildOfClass("Humanoid")
		target:SetAttribute("LastHitBy", owner.Name)
		target:SetAttribute("LastHitAt", t)
		if hum then
			local before = hum.Health
			hum:TakeDamage(dmg)
			if hum.Health >= before then popText = "BLOCKED" end
		end
	else
		local hp = target:GetAttribute("DummyHealth")
		if typeof(hp) == "number" then
			target:SetAttribute("DummyHealth", math.max(0, hp - dmg))
			if hp > 0 and hp - dmg <= 0 then -- killing blow
				local killer = Players:GetPlayerFromCharacter(owner)
				target:SetAttribute("KilledBy", owner.Name)
				target:SetAttribute("KilledByUserId", killer and killer.UserId or 0)
				target:SetAttribute("KilledWith", "mine")
				target:SetAttribute("KilledAt", t) -- last: KillRegenServer reacts to this one
			end
		end
		local hum = target:FindFirstChildOfClass("Humanoid")
		if not launch and hum and not botSlow[target] then botSlow[target] = {hum = hum} end
	end
	local fxTime
	local shielded = pl ~= nil and (tonumber(target:GetAttribute("EnergyShieldUntil")) or 0) > t -- v1.2
	if launch and shielded then -- v1.2: Energy Shield blocks the throw too
		popText = "BLOCKED"
		target:SetAttribute("MineBlockedAt", t)
		fxTime = 0.3
	elseif launch then -- v1.1: thrown and dazed
		if pl then
			target:SetAttribute("StunTossFrom", m.to)
			target:SetAttribute("StunTossDistance", m.launch)
			target:SetAttribute("StunTossAt", t)
			target:SetAttribute("StunnedUntil", math.max(tonumber(target:GetAttribute("StunnedUntil")) or 0, t + TOSS_TIME + m.daze))
		else
			launchBot(target, m.to, m.launch, m.daze)
		end
		fxTime = TOSS_TIME + m.daze
	else
		target:SetAttribute("MineSlowMul", m.slow)
		target:SetAttribute("MineSlowUntil", t + m.slowTime)
		fxTime = m.slowTime
	end
	zap(target, fxTime) -- v1.1
	pop(target, popText) -- v1.1
	if m.jam and not shielded then target:SetAttribute("PartsJammedAt", t) end -- v1.2: a shield that was up blocks the jam too
	target:SetAttribute("MineHitBy", owner.Name)
	target:SetAttribute("MineHitCount", (target:GetAttribute("MineHitCount") or 0) + 1)
	if owner.Parent then
		owner:SetAttribute("MineLastHit", target.Name)
		owner:SetAttribute("MineHits", (owner:GetAttribute("MineHits") or 0) + 1)
	end
	script:SetAttribute("MineHits", (script:GetAttribute("MineHits") or 0) + 1)
end

-- v1.6: throw charges
if script:GetAttribute("MineChargesEnabled") == nil then script:SetAttribute("MineChargesEnabled", true) end
if script:GetAttribute("MineCharges") == nil then script:SetAttribute("MineCharges", 3) end
local function chargesOn() return script:GetAttribute("MineChargesEnabled") ~= false end
local function chargesMax(char)
	return math.max(1, math.floor(tonumber(script:GetAttribute("MineCharges")) or 3), math.floor(tonumber(char:GetAttribute("MineMax")) or 1))
end
local function publishCharges(char, st)
	local full = st.charges >= chargesMax(char)
	local nextAt = full and 0 or (st.nextChargeAt or 0)
	if char:GetAttribute("MineChargesLeft") ~= st.charges then char:SetAttribute("MineChargesLeft", st.charges) end
	if char:GetAttribute("MineChargesMax") ~= chargesMax(char) then char:SetAttribute("MineChargesMax", chargesMax(char)) end
	if char:GetAttribute("MineNextChargeAt") ~= nextAt then char:SetAttribute("MineNextChargeAt", nextAt) end
	local ready = st.charges > 0 and 0 or nextAt
	if char:GetAttribute("MineReadyAt") ~= ready then char:SetAttribute("MineReadyAt", ready) end
end
-- brings st.charges up to date at time t; returns the charges left
local function refill(char, st, t)
	local cmax = chargesMax(char)
	if st.charges == nil then st.charges = cmax end
	local cd = math.max(0.1, tonumber(char:GetAttribute("MineCooldown")) or 12)
	while st.charges < cmax and st.nextChargeAt and t >= st.nextChargeAt do
		st.charges += 1
		st.nextChargeAt = st.charges < cmax and st.nextChargeAt + cd or nil
	end
	if st.charges >= cmax then st.charges, st.nextChargeAt = cmax, nil end
	if st.charges < cmax and not st.nextChargeAt then st.nextChargeAt = t + cd end
	publishCharges(char, st)
	return st.charges
end
task.spawn(function()
	while true do
		task.wait(0.2)
		if chargesOn() then
			local t = now()
			for owner, st in pairs(chars) do
				if owner:IsA("Model") and Players:GetPlayerFromCharacter(owner) and owner:GetAttribute("MineEnabled") == true then
					refill(owner, st, t)
				end
			end
		end
	end
end)

RunService.Heartbeat:Connect(function()
	local t = now()
	for owner, st in pairs(chars) do
		for i = #st.mines, 1, -1 do
			local m = st.mines[i]
			if not m.done then
				if t >= m.dieAt then
					removeMine(m, "expired")
				elseif t < m.landAt then -- flying: an arc from the throw point to the ground point
					local k = math.clamp((t - m.t0) / (m.arcTime or ARC_TIME), 0, 1) -- v1.10: per mine
					local p = m.from:Lerp(m.to, k) + Vector3.new(0, ARC_HEIGHT * 4 * k * (1 - k), 0)
					placeMine(m, p)
				else
					if m.state == "flying" then
						placeMine(m, m.to)
						m.state = "arming"
						m.model:SetAttribute("MineState", "arming")
					end
					if m.state == "arming" and t >= m.armAt then
						m.state = "armed"
						m.model:SetAttribute("MineState", "armed")
					end
					if m.state == "armed" then
						local blinkOn = math.floor((t - m.armAt) / BLINK) % 2 == 0
						if blinkOn then m.light.Transparency = 0 else m.light.Transparency = 0.75 end
						for _, d in ipairs(targets(owner)) do
							local root = d:FindFirstChild("HumanoidRootPart")
							if root and alive(d) then
								local size = d:GetExtentsSize()
								local flat = Vector3.new(root.Position.X - m.to.X, 0, root.Position.Z - m.to.Z).Magnitude
								local dy = root.Position.Y - m.to.Y
								if flat <= TRIGGER + math.min(size.X, size.Z) / 2 and dy >= -2 and dy <= size.Y + 4 then
									if mayAffect(owner, d) then -- v1.4
										burst(m.to + Vector3.new(0, 1, 0), owner.Name) -- v1.6: + owner
										zapSound(m.to + Vector3.new(0, 1, 0)) -- v1.1
										hit(m, d)
										removeMine(m, "hit")
										break
									elseif not (m.modeIgnored and m.modeIgnored[d]) then -- v1.4: ignored, noted once
										m.modeIgnored = m.modeIgnored or {}
										m.modeIgnored[d] = true
										d:SetAttribute("ModeBlockedAt", t)
										if owner.Parent then owner:SetAttribute("ModeBlockedTarget", d.Name) end
										script:SetAttribute("MineModeBlocks", (script:GetAttribute("MineModeBlocks") or 0) + 1)
									end
								end
							end
						end
					end
				end
			end
		end
	end
end)

-- bots: scale the AI's WalkSpeed while slowed (BotServer untouched)
RunService.Stepped:Connect(function()
	local t = now()
	for model, s in pairs(botSlow) do
		local hum = s.hum
		if not model.Parent or not hum.Parent then
			botSlow[model] = nil
		elseif model:GetAttribute("PracticeBot") == true and script:GetAttribute("MineServerBotSlowAttrEnabled") ~= false then -- v1.12: practice bots
			model:SetAttribute("SlowMul_Mine", (tonumber(model:GetAttribute("MineSlowMul")) or 1))
			model:SetAttribute("SlowUntil_Mine", (tonumber(model:GetAttribute("MineSlowUntil")) or 0))
			if s.set ~= nil and s.base and math.abs(hum.WalkSpeed - s.set) <= 1e-3 then hum.WalkSpeed = s.base end
			botSlow[model] = nil
		else
			local cur = hum.WalkSpeed
			if s.set == nil or math.abs(cur - s.set) > 1e-3 then s.base = cur end -- the AI set a new speed
			local untilT = tonumber(model:GetAttribute("MineSlowUntil")) or 0
			if t < untilT then
				s.set = s.base * math.clamp(tonumber(model:GetAttribute("MineSlowMul")) or 1, 0.05, 1)
				hum.WalkSpeed = s.set
				if model:GetAttribute("MineSlowed") ~= true then model:SetAttribute("MineSlowed", true) end
			else
				hum.WalkSpeed = s.base
				model:SetAttribute("MineSlowed", false)
				botSlow[model] = nil
			end
		end
	end
end)

botHook(remote):Connect(function(player, stamp)
	local char = player.Character
	local st = char and chars[char]
	if not st then return end
	script:SetAttribute("MineRequests", (script:GetAttribute("MineRequests") or 0) + 1)
	local t = now()
	local hum = st.hum
	local root = char:FindFirstChild("HumanoidRootPart")
	local result
	if typeof(stamp) ~= "number" or stamp ~= stamp then
		result = "badArg"
	elseif not hum or hum.Health <= 0 or not root then
		result = "dead"
	elseif not on() or char:GetAttribute("MineEnabled") ~= true then
		result = "disabled"
	elseif (tonumber(char:GetAttribute("StunnedUntil")) or 0) > t then
		result = "stunned"
	elseif script:GetAttribute("MineDazeEnabled") ~= false and (tonumber(char:GetAttribute("DazedUntil")) or 0) > t then -- v1.7: Strobe Frill daze
		result = "dazed"
	elseif char:GetAttribute("PinHeld") == true and script:GetAttribute("MinePinnedBlockEnabled") ~= false then -- v1.6
		result = "pinned"
	elseif char:GetAttribute("PounceLatched") == true then
		result = "latched"
	elseif chargesOn() and refill(char, st, t) < 1 then -- v1.6: charges
		result = "cooldown"
	elseif not chargesOn() and t < (tonumber(char:GetAttribute("MineReadyAt")) or 0) then
		result = "cooldown"
	else
		result = "ok"
	end
	char:SetAttribute("MineServerResult", result)
	if result ~= "ok" then return end
	-- landing point: ahead along the flat facing, short of walls, dropped onto the ground
	local look = root.CFrame.LookVector
	local dir = Vector3.new(look.X, 0, look.Z)
	dir = dir.Magnitude > 1e-3 and dir.Unit or Vector3.new(0, 0, -1)
	local ex = {char}
	for _, d in ipairs(targets(char)) do table.insert(ex, d) end
	for _, s in pairs(chars) do for _, m in ipairs(s.mines) do table.insert(ex, m.model) end end
	rayParams.FilterDescendantsInstances = ex
	local throwDist = shotPass() and THROW_DIST * 2 or THROW_DIST -- v1.10: 2x range
	local arcTime = shotPass() and ARC_TIME / SHOT_SPEED_MUL or ARC_TIME -- v1.10: 1.5x faster
	local reach = throwDist
	local wall = workspace:Raycast(root.Position, dir * throwDist, rayParams)
	if wall then reach = math.max(2, (wall.Position - root.Position).Magnitude - 2) end
	local ahead = root.Position + dir * reach
	local ground = workspace:Raycast(ahead + Vector3.new(0, 40, 0), Vector3.new(0, -140, 0), rayParams)
	local to
	if ground then to = ground.Position else to = Vector3.new(ahead.X, root.Position.Y - 3, ahead.Z) end
	local from = root.Position + Vector3.new(0, 2, 0)
	local m = makeMine(char, from)
	m.owner, m.from, m.to, m.t0 = char, from, to, t
	m.arcTime = arcTime -- v1.10
	m.landAt = t + arcTime
	m.armAt = m.landAt + ARM_TIME
	m.dieAt = m.landAt + LIFETIME
	m.dmg = math.max(0, tonumber(char:GetAttribute("MineDamage")) or 15)
	m.slow = math.clamp(tonumber(char:GetAttribute("MineSlow")) or 0.5, 0.05, 1)
	m.slowTime = math.max(0, tonumber(char:GetAttribute("MineSlowTime")) or 2)
	m.launch = math.max(0, tonumber(char:GetAttribute("MineLaunch")) or 0) -- v1.1
	m.daze = math.max(0, tonumber(char:GetAttribute("MineDaze")) or 0) -- v1.1
	local jam = false
	if char:GetAttribute("MineJam") == true then jam = true end
	m.jam = jam
	m.state = "flying"
	table.insert(st.mines, m)
	local max = math.max(1, tonumber(char:GetAttribute("MineMax")) or 1)
	if chargesOn() then max = math.max(max, chargesMax(char)) end -- v1.6
	while #st.mines > max do removeMine(st.mines[1], "replaced") end
	setOut(char)
	if chargesOn() then -- v1.6: use a charge
		local cmax = chargesMax(char)
		if st.charges >= cmax then st.nextChargeAt = t + math.max(0, tonumber(char:GetAttribute("MineCooldown")) or 0) end
		st.charges -= 1
		publishCharges(char, st)
	else
		char:SetAttribute("MineReadyAt", t + (tonumber(char:GetAttribute("MineCooldown")) or 0))
	end
	char:SetAttribute("MineCount", (char:GetAttribute("MineCount") or 0) + 1)
	script:SetAttribute("MineThrown", (script:GetAttribute("MineThrown") or 0) + 1)
	char:SetAttribute("MineStartedAt", t) -- last: readers react to this one
end)

-- v1.3: test hook (server only): a mine owned by a bot or a character, dropped at a ground point
local testDrop = script:FindFirstChild("MineTestDrop")
if not testDrop then
	testDrop = Instance.new("BindableFunction")
	testDrop.Name = "MineTestDrop"
	testDrop.Parent = script
end
testDrop.OnInvoke = function(owner, pos, opts)
	if typeof(owner) ~= "Instance" or not owner:IsA("Model") or typeof(pos) ~= "Vector3" then return "badArg" end
	if typeof(opts) ~= "table" then opts = {} end
	if not chars[owner] then chars[owner] = {hum = owner:FindFirstChildOfClass("Humanoid"), mines = {}} end
	local t = now()
	local m = makeMine(owner, pos)
	m.owner, m.from, m.to, m.t0 = owner, pos, pos, t
	m.landAt, m.armAt, m.dieAt = t, t + ARM_TIME, t + LIFETIME
	m.dmg = tonumber(opts.dmg) or 25
	m.slow, m.slowTime = 0.5, 2
	m.launch = tonumber(opts.launch) or 25
	m.daze = tonumber(opts.daze) or 1
	local jam = false
	if opts.jam == true then jam = true end
	m.jam = jam
	m.state = "flying"
	table.insert(chars[owner].mines, m)
	setOut(owner)
	script:SetAttribute("MineTestDrops", (script:GetAttribute("MineTestDrops") or 0) + 1)
	return "ok"
end

local function onCharacter(char)
	if chars[char] then return end
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum then return end
	chars[char] = {hum = hum, mines = {}}
	char:SetAttribute("MineReadyAt", 0)
	char:SetAttribute("MineOut", 0)
	char:GetAttributeChangedSignal("MineEnabled"):Connect(function()
		if char:GetAttribute("MineEnabled") ~= true then removeAll(char, "removed") end
	end)
	hum.Died:Connect(function() removeAll(char, "removed") end)
	char.AncestryChanged:Connect(function(_, parent)
		if not parent then
			removeAll(char, "removed")
			chars[char] = nil
		end
	end)
end

script:GetAttributeChangedSignal("MineServerEnabled"):Connect(function()
	if on() then return end
	for char in pairs(chars) do removeAll(char, "removed") end
end)

local function onPlayer(player)
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then task.spawn(onCharacter, player.Character) end
end
botJoin(Players.PlayerAdded):Connect(onPlayer)
for _, p in ipairs(Players:GetPlayers()) do onPlayer(p) end

-- v1.5: Lab card preview (LabPreviewServer 1.0)
if script:GetAttribute("MineServerPreviewEnabled") == nil then script:SetAttribute("MineServerPreviewEnabled", true) end
local previewFn = script:FindFirstChild("BuildPreview") or Instance.new("BindableFunction")
previewFn.Name = "BuildPreview"
previewFn.Parent = script
previewFn.OnInvoke = function()
	if script:GetAttribute("MineServerPreviewEnabled") == false then return nil end
	local m = makeMine({Name = "Lab"}, Vector3.zero)
	m.model.Parent = nil
	if m.zone then m.zone:Destroy() end
	return m.model
end

-- v1.13: the bot entrance (see the header)
if script:GetAttribute("MineServerBotMechaEnabled") == nil then script:SetAttribute("MineServerBotMechaEnabled", true) end
do
	local proxyModule = game:GetService("ServerStorage"):WaitForChild("DinoArcade"):FindFirstChild("BotProxy")
	local BotProxy = proxyModule and require(proxyModule)
	local fn = script:FindFirstChild("BotMechaUse") or Instance.new("BindableFunction")
	fn.Name = "BotMechaUse"
	local joined = setmetatable({}, {__mode = "k"})
	fn.OnInvoke = function(model, remoteName, ...)
		if script:GetAttribute("MineServerBotMechaEnabled") == false then return "off" end
		if not BotProxy or typeof(model) ~= "Instance" or model:GetAttribute("PracticeBot") ~= true or not model.Parent then return "badArg" end
		local list = __botHandlers[remoteName]
		if not list then return "noHandler" end
		local proxy = BotProxy.of(model)
		if not joined[model] then
			joined[model] = true
			for _, j in ipairs(__botJoiners) do pcall(j, proxy) end
			task.wait(0.2)
		end
		for _, h in ipairs(list) do
			local ok, err = pcall(h, proxy, ...)
			if not ok then
				script:SetAttribute("MineServerBotMechaError", tostring(remoteName) .. ": " .. tostring(err))
				return "botUnsupported"
			end
		end
		return "ok"
	end
	fn.Parent = script
end
script:SetAttribute("MineServerVersion", "1.13") -- v1.13 bot entrance
script:SetAttribute("MineServerVersion", "1.14") -- v1.14 pre-match lock
-- v1.14 (pre-match lock, MDA-528, plan docs/plans/PREMATCH_LOCK_PAN_v1.0.md rule 2; Kepu 2026-11-13 18:23 "all mecha abilities
--   and actions should be unplayable ... during the count down", pick "A · Locked everywhere"): every request from a player whose
--   character PrematchLockUntil (PracticeServer 1.12) is after the server time is dropped before the handler runs (handler
--   bodies unchanged; bots never locked: BotUse / BotMechaUse call the handlers directly).
script:SetAttribute("MineServerVersion", "1.15") -- v1.15 bot launch landing skips trees (MDA-621)
-- v1.15 (MDA-621; Kepu 2026-12-09 17:32 "Yes" to the TenoAttackServer 1.12 ground fix in the other knockback scripts): the bot launch's landing (its start lift, a ray from 2 studs over the root, is kept):
--   ground rays leave out Workspace.DinoIsland.Trees through ServerStorage.DinoArcade.BotGround 1.0 (measured: a bot under
--   JungleTree_57 read its canopy at y 53.0 over a root at 17.7, lift -35.3 -> slid under the map; a landing ray on a canopy
--   sets the bot on the tree top). Switch: script attribute MineSkipTreesEnabled (default true, read per use; false = v1.14).
--   Diagnostics: script MineTreeSkips (uses whose old lift or landing differed by more than 0.5 studs), MineLastLift (studs).
script:SetAttribute("MineServerVersion", "1.16") -- v1.16 rift-hidden targets skipped (MDA-655)
