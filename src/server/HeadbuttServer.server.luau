-- HeadbuttServer v1.22 (Mecha Dino Arena) — the pachy's headbutt charge (server side). MDA-119, plan
-- docs/plans/PACHY_PLAYABLE_v1.0.md Task 5, mockup docs/mockups/pachy_charge_options.html (option A pips).
-- Kepu 2026-10-30: "a headbutt charge that speeds it up a bit and knocks opponents back with a debuff to their speed. it
--   should come with two charges and max out at 3 charges fully statted up. the downside is if you use all your headbutt
--   charges it debuffs your speed for a couple of seconds"; damage "at least 20"; knockback "shoved maybe 40 studs and the
--   opponent is debuffed at the same time"; numbers "yes".
-- Who: every character with HeadbuttEnabled = true (PachyModelData 1.1). Settings are character attributes (defaults in
--   DEFAULTS): HeadbuttCharges (max charges, 2), HeadbuttExtraCharges (added by upgrades, 0), HeadbuttWindup, HeadbuttMaxTime,
--   HeadbuttDamage, HeadbuttShove, HeadbuttShoveTime, HeadbuttSlowMul, HeadbuttSlowTime, HeadbuttRefill,
--   HeadbuttRefillMul (upgrades, 1), HeadbuttSelfSlowMul, HeadbuttSelfSlowTime, HeadbuttReach.
-- Charges (server-owned): published as HeadbuttChargesNow / HeadbuttChargesMax; a spent charge refills after
--   HeadbuttRefill x HeadbuttRefillMul s, one at a time (HeadbuttRefillStart / HeadbuttRefillAt = server times of the
--   charge that is refilling, 0 when full). A new character starts full.
-- Remotes (ReplicatedStorage):
--   DinoHeadbuttRequest(stamp) -> checks in order: "badArg" (stamp not a number), "dead", "disabled" (HeadbuttEnabled not
--     true or the script switch off), "menu" (player InMenu), "stunned" (StunnedUntil), "pinned" (PinHeld), "busy" (a charge
--     running), "empty" (no charge) -> "ok": a charge is spent, the charge runs until HeadbuttWindup + HeadbuttMaxTime +
--     END_SLACK s; HeadbuttStartedAt (server time) is set last. Result in HeadbuttServerResult (+ HeadbuttServerResultAt).
--   DinoHeadbuttHit(stamp, model) -> the client's contact claim. Accepted when: the charge with that stamp runs and has not
--     hit yet; model is a workspace Model with a Hitboxes folder, Bitable true, a Species or IsBot, not the attacker, not
--     KO (DummyState "ko"); the attacker's head (Hitboxes part with HitboxSegment "Head", else the HRP) is within
--     HIT_TOLERANCE x the attacker's scale of the closest point of one of the target's hitbox parts. Result in
--     HeadbuttHitResult ("hit" / "noCharge" / "used" / "badTarget" / "self" / "ko" / "far").
--     A hit: damage = HeadbuttDamage x the target's roar debuff (DebuffDamageTakenMul while DebuffUntil), rounded, off the
--     target's DummyHealth (ArenaPvP turns that into Humanoid damage for players; the Energy Shield's ForceField blocks it
--     there); a killing blow stamps KilledBy, KilledByUserId, KilledWith "headbutt", KilledAt (last). Unless the target's
--     Energy Shield is up (EnergyShieldUntil), it is shoved and slowed at the same time: a player's character gets
--     HeadbuttShoveFrom (attacker position), HeadbuttShoveDist, HeadbuttShoveTime, HeadbuttShoveAt (last; HeadbuttShove
--     client 1.0 pushes the body on its feet) and HeadbuttSlowMul / HeadbuttSlowUntil (SprintTest 1.9); a bot is slid on the
--     ground by this script (anchored glide over HeadbuttShoveTime, then released) and its WalkSpeed is scaled while
--     HeadbuttSlowUntil. Target diagnostics: HeadbuttHitBy, HeadbuttShoveResult ("shoved" / "shielded" / "botBusy").
--     Attacker: HeadbuttHitDamage, HeadbuttHitTarget (model name), HeadbuttHitCount, HeadbuttHitAt (last). The charge ends.
--   DinoHeadbuttEnd(stamp, reason) -> the client ended the charge (time out / cancelled); the server also ends it at the
--     deadline. End: HeadbuttEndedAt, HeadbuttResult ("hit" / "ended" / "timeout" / "died"). If no charge is left, the
--     pachy is slowed: HeadbuttSelfSlowMul / HeadbuttSelfSlowUntil (SprintTest 1.9), HeadbuttSelfSlowCount.
-- v1.1 (pachy Drop 2, Battering Dome; SkillEffects 1.13): with script attribute HeadbuttDomeEnabled (default true, read
--   at start) the hit damage is HeadbuttDamage x HeadbuttDamageMul (default 1) x the roar debuff, and the shove distance
--   HeadbuttShove x HeadbuttShoveMul (default 1). HeadbuttRefillMul / HeadbuttExtraCharges were already read (1.0).
--   false = 1.0 numbers.
-- v1.2 (Grappling Hook, MDA-122): a request while the pachy's hook shot runs (HookBusyUntil, HookServer 1.0, in the
--   future) is "busy". Switch: script attribute HeadbuttHookBusyEnabled (default true, read at start).
--   Tiered refill (Kepu 2026-10-30: "Base refill for the first ram used. Slightly longer once you use two and once you
--   use 3 it's longer to refill. This way it punishes spammers"; picked 1x / 1.3x / 1.6x, self-slow kept): a refill's
--   length = HeadbuttRefill x HeadbuttRefillMul x (1 while 1 charge is missing; character attribute HeadbuttRefillTier2
--   (default 1.3) while 2 are missing; HeadbuttRefillTier3 (default 1.6) while 3 are missing). Spending another charge
--   while a refill runs stretches that refill to the new tier (its start stays, progress kept); the next refill after it
--   is priced by the charges missing then. Studio check of the first version: a refill always started at "1 missing",
--   so the tiers never applied; fixed before release.
--   Diagnostic HeadbuttRefillTierUsed (2 / 3, the last tier above 1). Switch: script attribute HeadbuttRefillTiersEnabled
--   (default true, read at start; false = one refill time).
-- v1.3 (Kepu 2026-10-30: "if i headbutt right in front of someone it should be less damage cause theres no charge up so
--   lets set a reasonable range and damage for that"): the hit damage scales with the run-up, the flat distance the
--   pachy's HumanoidRootPart moved from the request to the hit (st.active.startPos): up to HeadbuttCloseRun (default 6)
--   studs x scale = HeadbuttCloseMul (default 0.5) of the damage (20 -> 10), from HeadbuttFullRun (default 15) studs x
--   scale = full damage, in between it climbs in a straight line. Applied before the dome and roar multipliers. The
--   shove and slow are unchanged. Diagnostics (attacker): HeadbuttHitRun (studs, 0.1), HeadbuttHitRunMul (0.01). Switch:
--   script attribute HeadbuttRunUpEnabled (default true, read at start; false = full damage at any distance, = 1.2).
-- v1.4 (Studio check of 1.3): the server sees the pachy's body late (it is moved by its own client), so the measured
--   run-up came out short: a hit after a real ~18-stud charge measured 0.4 studs (head 17.9 studs from the target on the
--   server) and got half damage. Now the run-up also counts by charge time: charged = hit time - (start + HeadbuttWindup);
--   up to HeadbuttCloseTime (default 0.15 s) = HeadbuttCloseMul, from HeadbuttFullTime (default 0.45 s, about 28 studs at
--   the 63 studs/s charge) = full, straight line between. The damage uses the larger of the distance and time values, so
--   lag never lowers it. Diagnostics: HeadbuttHitChargeTime (s, 0.01), HeadbuttHitRunMul (the one used). Switch: script
--   attribute HeadbuttRunTimeEnabled (default true, read at start; false = distance only, = 1.3).
-- v1.5 (pachy Blood Rush, MDA-124, plan docs/plans/PACHY_BLOODRUSH_v1.0.md; Kepu 2026-10-30: "you can sacrifice 25% of
--   your life for another headbutt. This caps out at 50% so you could get two extra head butts after emptying your
--   charges"): with 0 charges, a request is a sacrifice instead of "empty" when the character attribute BloodRushEnabled
--   is true (SkillEffects 1.17: Blood Rush bought and slotted). Checks, after the 1.4 ones: "empty" (Blood Rush off),
--   "spent" (BloodRushMax, default 2, sacrifices since the charges ran out), "lowHealth" (Humanoid.Health at or below
--   half of MaxHealth). Accepted: Humanoid.Health is set to Health - BloodRushCost (default 0.25) x MaxHealth, at least 1
--   (set directly: TakeDamage would be blocked by an Energy Shield ForceField); no charge is spent; the charge runs
--   like any other with st.active.sacrifice = true. Stamps: HeadbuttSacrificeCost (health taken, 0.1), HeadbuttSacrifices
--   (used since the charges ran out), HeadbuttSacrificeCount (total), HeadbuttSacrificeAt (before HeadbuttStartedAt).
--   The count resets to 0 when a charge refills. A sacrifice that misses still cost the health.
--   On a sacrifice hit: damage x BloodRushDamageMul (default 1; II 1.25), HeadbuttHitSacrifice = true (false on a normal
--   hit); when BloodRushSlowMul (★ 0.45) is below the normal slow, the target's slow is BloodRushSlowMul for
--   BloodRushSlowTime (★ 4) s instead (players and bots, the same headbutt slow). At the end of a sacrifice charge the
--   self-slow is skipped while BloodRushNoSelfSlow is true (III). Switch: script attribute HeadbuttSacrificeEnabled
--   (default true, read at start; false = 1.4, "empty" at 0 charges).
-- v1.6 (Kepu 2026-10-30: "don't allow for blood rush to be used again until full health is restored. I was spamming it
--   ... my health kept restoring quick" -> "2, then wait for full health"): the sacrifice count (HeadbuttSacrifices) no
--   longer resets when a charge refills; it resets to 0 only once Humanoid.Health is back at MaxHealth (checked every
--   frame). So 2 sacrifices, then none until the pachy is at full health again. Switch: script attribute
--   HeadbuttSacrificeFullResetEnabled (default true, read at start; false = 1.5, reset on a refill).
-- v1.7 (Kepu 2026-10-30: "when i click on the 4th and 5th headrush ... my base headrushes were filling in the background
--   so it allows for a 6th and maybe even 7th headrush ... refill should be only on the current empty slot"; answer "A
--   Blood Rush restarts the refill"): a sacrifice press restarts the running refill: refillStart = now, refillAt = now +
--   the refill time for the charges missing now (tiers as before). So the next normal charge comes a full refill after
--   the last Blood Rush press. Normal presses are unchanged. Switch: script attribute HeadbuttSacrificeRestartsRefill
--   (default true, read at start; false = 1.6, the refill keeps running). Diagnostic: character
--   HeadbuttRefillRestarts (count).
-- v1.8 (pachy Servo Dash star, MDA-126; ServoDashServer 1.0): a new character attribute HeadbuttGiveChargeAt gives one
--   charge back at once (capped at the max); when that fills the charges the running refill stops, otherwise the running
--   refill keeps going. Diagnostic: character HeadbuttChargesGiven (count). Switch: script attribute
--   HeadbuttGiveChargeEnabled (default true, read each time; false = 1.7, ignored).
-- v1.9 (pachy Dome Visor, MDA-127; BoneCrest 1.2): a headbutt that would hit a pachy whose visor is up, from the front
--   (BoneCrest.visorFront with the attacker's root position), does nothing: no damage, no shove, no slow; the charge
--   ends with HeadbuttHitResult / HeadbuttResult "visor" (the charge is spent, so the self-slow rule applies as for a
--   miss) and BoneCrest.visorBlock(target, attacker, "headbutt") runs (BLOCK look; star knockback). Switch: script
--   attribute HeadbuttVisorEnabled (default true, read each hit; false = 1.8).
-- v1.10 (Kepu 2026-10-30: the headbutt-beats-pounce rules "should apply to bots"; BotServer 1.21): every hit that is not
--   blocked by the target's Energy Shield also stamps the target with HeadbuttTakenFrom (attacker root position),
--   HeadbuttTakenDist (the shove distance) and HeadbuttTakenAt (server time, last), so BotServer can knock a raptor bot
--   out of a pounce (its body is anchored mid-leap, which this script's ground glide skips: "botBusy"). Switch: script
--   attribute HeadbuttTakenStampEnabled (default true, read each hit; false = 1.9).
-- Switch: script attribute HeadbuttServerEnabled (default true, read at start; false = every request "disabled").
-- Diagnostics: script HeadbuttServerVersion, HeadbuttRequests, HeadbuttHits.
-- v1.11 (Herrera Strobe Frill daze, MDA-155, plan docs/plans/HERRERA_PARTS_v1.0.md "Pass 2 — build map"): a request while
--   the character's DazedUntil (HerreraMovesServer 1.0) is in the future is refused ("dazed"), right after "stunned". A hit's damage is also x the target's DazedDamageMul while its DazedUntil is in the future (star 1.2) and x 0 while
--   its StunBreakImmuneUntil is in the future (Stun Breaker star, MDA-156). Switch:
--   script attribute HeadbuttDazeEnabled (default true, read at each request; false = 1.10).
-- v1.12 (Kepu 2026-10-31: "when you do the dash ability on pachy and charge during the dash have it do max damage with a
--   1.5x multiplier"): a headbutt charge that starts while the pachy's Servo Dash runs (ServoDashUntil > now at the
--   request, ServoDashServer 1.0), or whose hit lands while it runs, is a dash charge: its hit uses the full run-up
--   (runMul 1, as if charged the whole HeadbuttFullRun / HeadbuttFullTime) and is x HeadbuttDashChargeMul (script
--   attribute, default 1.5), with the other multipliers (Bone Dome, Blood Rush, debuff, daze) as before. Attacker
--   diagnostics HeadbuttHitDashCharge (true / false), HeadbuttHitDashMul. Switch: script attribute
--   HeadbuttDashChargeEnabled (default true, read at each request / hit; false = 1.11).
-- v1.13 (Arena squads, MDA-159, plan docs/plans/SQUADS_v1.0.md Task S2, ADR-006; Kepu 2026-10-31 "turning friendly fire off",
--   picked "Everything harmful"): a hit claim on a squadmate is refused (HeadbuttHitResult "squad") before the Dome Visor
--   check, so no damage, slow, shove or visor knockback between squadmates. Squadmates = SquadRules 1.0 sameChar (same Arena squad; a test target's
--   SquadTestId counts). Switch: script attribute HeadbuttServerSquadEnabled (default true, read at each check; false = 1.12).
--   Diagnostic: script HeadbuttServerSquadSkips (count of squadmate skips / refusals).
-- v1.14 (MDA-153, Kepu 2026-11-03 "153- fix it"): a headbutt hit on a Herrera with Back Plating slotted, from behind (the
--   pachy's root in the target's back half-space), is x the target's PlatingRearMul (0.9 / 0.85 / 0.78 / 0.7) through
--   BoneCrest 1.5 plating() (stamps PlatingHits / PlatingLastMul / PlatingHitAt for HerreraPartsFX). Front hits unchanged.
--   Switch: script attribute HeadbuttPlatingEnabled (default true, read at each hit; false = 1.13).
-- v1.16 (MDA-303, plan docs/plans/PACHY_MOVES_ANIM_v1.0.md Task 1; Kepu 2026-11-05 "A for everything" + victim stagger, red-team
--   "Look only"): each accepted hit stamps on the hit model StaggerFrom (this pachy's name), StaggerPower ("big"), StaggerAt
--   (server time, last); StaggerPose 1.0 (IdleAnimation 1.46) plays the stagger on every client. Looks only: no other
--   change. Switch: script attribute HeadbuttStaggerStampEnabled (default true, read at each hit; false = 1.15).
-- v1.15 (MDA-233, plan docs/plans/PACHY_STATS_v1.0.md Task 4; SkillTree 1.59 Last Stand III): a refill that starts while the
--   pachy's Humanoid.Health is under PachyLastStandBelow x MaxHealth runs x PachyLastStandRefillMul (0.714 = 40% faster; both
--   written by SkillEffects 1.40, off values 0 / 1). The factor is taken whenever a refill length is set (a refill
--   starting, a Blood Rush restart, or a running refill re-stretched by a new press, 1.2's tiers); health changes in between
--   do not change a running refill. On top of HeadbuttRefillMul and the tiers. Switch: script attribute
--   HeadbuttLastStandEnabled (default true, read at each refill; false = 1.14).
--   Diagnostic: character HeadbuttRefillLowMul (the factor the last refill used, 1 = none).
-- v1.21 (Bots v2, MDA-468, plan docs/plans/BOTS_V2_v1.0.md T3; found in Studio 2026-11-11: practice bots frozen at WalkSpeed
--   0.0055 / 0 because several scripts' bot-slow loops each took the other's slowed speed as their base every frame):
--   a practice bot (PracticeBot = true) in the bot-slow loop gets model attributes SlowMul_Headbutt / SlowUntil_Headbutt (this slow's
--   multiplier and end, server time) instead of a WalkSpeed write, any speed this loop had set is given back, and it leaves the
--   loop; PracticeBrain 2.0 owns the bot's WalkSpeed (base x the active SlowMul_*). Other bots and players: as before.
--   Switch: script attribute HeadbuttServerBotSlowAttrEnabled (default true, read per frame; false = the previous version).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local VERSION = "1.13"
VERSION = "1.14" -- v1.14 Back Plating on headbutt hits
VERSION = "1.15" -- v1.15 Last Stand III refill while low
VERSION = "1.16" -- v1.16 victim stagger stamps
VERSION = "1.17" -- v1.17 Sap Wall stops headbutts through it
VERSION = "1.18" -- v1.18 snare block + tight hit gap
-- v1.18 (MDA-355 + MDA-356; Kepu 2026-11-08 "Hits from too far" -> "Front, short reach", server tight gap; "No movement
--   moves" while caught by the Therizino's Snare Wires / Reaper Hook):
--   * snare block: a press is refused "snared" while the attacker's TheriSnaredUntil or HookHeldUntil is after now; a hit
--     claim from a snared attacker is refused "snared" and ends the charge (result "snared"); a client end with reason
--     "snared" ends it as "snared". Switch: script attribute HeadbuttSnareBlockEnabled (default true, read at each request
--     / hit). Diagnostic: script HeadbuttSnareRefusals (count).
--   * tight gap: a claim is "far" when the gap from the head's centre to the target's nearest hitbox is more than half the
--     head box's diagonal + HeadbuttReach x scale + the charge speed x HeadbuttHitLag (script attribute, default 0.3 s);
--     charge speed = the larger of MoveRunSpeed x HeadbuttSpeedMul and the root's flat velocity (the server sees a
--     charging pachy ~0.25 s behind its client, ~20 studs, with a near-zero velocity) (1.17: (HIT_TOLERANCE 16 + reach) x scale = 36 studs at 2x). Switch: script attribute HeadbuttTightGapEnabled
--     (default true, read at each hit; false = 1.17). Diagnostic: character HeadbuttHitAllow (the limit used, 0.1 steps).
VERSION = "1.19" -- v1.19 armor on every hit (MDA-366)
-- v1.19 (MDA-366, plan docs/plans/BALANCE_PASS_v1.0.md; Kepu 2026-11-09 "Every attack"): armor (Thick Hide / Armored Hide /
--   Wiry Frame = the victim's StatDamageTakenMul) now cuts the headbutt hit (Blood Rush's own HP cost is not armor):
--   damage x BoneCrest.armor(victim) (ServerStorage.DinoArcade.BoneCrest 1.7, one shared call). Switch: script attribute
--   HeadbuttServerArmorAllEnabled (default true, read at each hit; false = 1.18). Diagnostic: script HeadbuttServerArmorCuts (count of hits cut).
for k, v in pairs({HeadbuttSnareBlockEnabled = true, HeadbuttTightGapEnabled = true, HeadbuttHitLag = 0.3}) do -- v1.18
	if script:GetAttribute(k) == nil then script:SetAttribute(k, v) end
end
local function snaredNow(char, t) -- v1.18
	if script:GetAttribute("HeadbuttSnareBlockEnabled") == false then return false end
	return (tonumber(char:GetAttribute("TheriSnaredUntil")) or 0) > t or (tonumber(char:GetAttribute("HookHeldUntil")) or 0) > t
end
local function snareRefused() -- v1.18
	script:SetAttribute("HeadbuttSnareRefusals", (script:GetAttribute("HeadbuttSnareRefusals") or 0) + 1)
end
-- v1.17 (MDA-353) Sap Wall: a live Sap Wall on the attacker (or splash centre) -> target line stops the hit (ServerStorage.DinoArcade
--   SapWallBlock.between). Switch: script attribute HeadbuttServerSapWallEnabled (default true, read at each hit). Diagnostics: script
--   HeadbuttServerSapWallBlocks (count), HeadbuttServerSapWallBlockedAt (server time).
local sapBlocked do
	local mod
	sapBlocked = function(from, to)
		if script:GetAttribute("HeadbuttServerSapWallEnabled") == false then return false end
		if mod == nil then mod = false; pcall(function() mod = require(game:GetService("ServerStorage").DinoArcade.SapWallBlock) end) end
		if not (mod and mod.between and mod.between(from, to)) then return false end
		script:SetAttribute("HeadbuttServerSapWallBlocks", (script:GetAttribute("HeadbuttServerSapWallBlocks") or 0) + 1)
		script:SetAttribute("HeadbuttServerSapWallBlockedAt", workspace:GetServerTimeNow())
		return true
	end
	if script:GetAttribute("HeadbuttServerSapWallEnabled") == nil then script:SetAttribute("HeadbuttServerSapWallEnabled", true) end
end
if script:GetAttribute("HeadbuttStaggerStampEnabled") == nil then script:SetAttribute("HeadbuttStaggerStampEnabled", true) end -- v1.16
if script:GetAttribute("HeadbuttLastStandEnabled") == nil then script:SetAttribute("HeadbuttLastStandEnabled", true) end -- v1.15
if script:GetAttribute("HeadbuttPlatingEnabled") == nil then script:SetAttribute("HeadbuttPlatingEnabled", true) end -- v1.14
if script:GetAttribute("HeadbuttSacrificeFullResetEnabled") == nil then script:SetAttribute("HeadbuttSacrificeFullResetEnabled", true) end -- v1.6
local SAC_FULL_RESET = script:GetAttribute("HeadbuttSacrificeFullResetEnabled") ~= false
if script:GetAttribute("HeadbuttSacrificeRestartsRefill") == nil then script:SetAttribute("HeadbuttSacrificeRestartsRefill", true) end -- v1.7
local SAC_RESTARTS_REFILL = script:GetAttribute("HeadbuttSacrificeRestartsRefill") ~= false
if script:GetAttribute("HeadbuttSacrificeEnabled") == nil then script:SetAttribute("HeadbuttSacrificeEnabled", true) end -- v1.5
local SAC_ON = script:GetAttribute("HeadbuttSacrificeEnabled") ~= false
for k, v in pairs({HeadbuttDashChargeEnabled = true, HeadbuttDashChargeMul = 1.5}) do -- v1.12
	if script:GetAttribute(k) == nil then script:SetAttribute(k, v) end
end
if script:GetAttribute("HeadbuttRunTimeEnabled") == nil then script:SetAttribute("HeadbuttRunTimeEnabled", true) end -- v1.4
local RUNTIME_ON = script:GetAttribute("HeadbuttRunTimeEnabled") ~= false
if script:GetAttribute("HeadbuttRunUpEnabled") == nil then script:SetAttribute("HeadbuttRunUpEnabled", true) end -- v1.3
local RUNUP_ON = script:GetAttribute("HeadbuttRunUpEnabled") ~= false
if script:GetAttribute("HeadbuttHookBusyEnabled") == nil then script:SetAttribute("HeadbuttHookBusyEnabled", true) end -- v1.2
local HOOK_BUSY = script:GetAttribute("HeadbuttHookBusyEnabled") ~= false
if script:GetAttribute("HeadbuttRefillTiersEnabled") == nil then script:SetAttribute("HeadbuttRefillTiersEnabled", true) end -- v1.2
local TIERS_ON = script:GetAttribute("HeadbuttRefillTiersEnabled") ~= false
local END_SLACK = 0.5     -- s after windup + max time the server waits for the client's end
local HIT_TOLERANCE = 16  -- studs (x attacker scale) between the head and the target's hitbox for a claim
local DEFAULTS = {HeadbuttEnabled = false, HeadbuttCharges = 2, HeadbuttExtraCharges = 0, HeadbuttWindup = 0.15,
	HeadbuttMaxTime = 1.8, HeadbuttDamage = 20, HeadbuttShove = 40, HeadbuttShoveTime = 0.35, HeadbuttSlowMul = 0.65,
	HeadbuttSlowTime = 3, HeadbuttRefill = 5, HeadbuttRefillMul = 1, HeadbuttSelfSlowMul = 0.65, HeadbuttSelfSlowTime = 2.5,
	HeadbuttReach = 2, HeadbuttCloseRun = 6, HeadbuttFullRun = 15, HeadbuttCloseMul = 0.5, -- v1.3: + run-up
	HeadbuttCloseTime = 0.15, HeadbuttFullTime = 0.45} -- v1.4: + run-up by charge time

local armorMul do -- v1.19 (MDA-366): armor on every attack, ServerStorage.DinoArcade.BoneCrest 1.7 armor()
	local mod
	armorMul = function(victim)
		if script:GetAttribute("HeadbuttServerArmorAllEnabled") == false then return 1 end
		if mod == nil then mod = false; pcall(function() mod = require(game:GetService("ServerStorage"):WaitForChild("DinoArcade", 5):WaitForChild("BoneCrest", 5)) end) end
		local a = mod and mod.armor and mod.armor(victim) or 1
		if a ~= 1 then script:SetAttribute("HeadbuttServerArmorCuts", (script:GetAttribute("HeadbuttServerArmorCuts") or 0) + 1) end
		return a
	end
	if script:GetAttribute("HeadbuttServerArmorAllEnabled") == nil then script:SetAttribute("HeadbuttServerArmorAllEnabled", true) end
end
script:SetAttribute("HeadbuttServerVersion", VERSION)
script:SetAttribute("HeadbuttRequests", 0)
script:SetAttribute("HeadbuttHits", 0)
if script:GetAttribute("HeadbuttServerEnabled") == nil then script:SetAttribute("HeadbuttServerEnabled", true) end
if script:GetAttribute("HeadbuttVisorEnabled") == nil then script:SetAttribute("HeadbuttVisorEnabled", true) end -- v1.9
local visorModCache -- v1.9: Dome Visor (ServerStorage.DinoArcade.BoneCrest 1.2), loaded on first use
local function visorMod()
	if visorModCache == nil then
		visorModCache = false
		pcall(function() visorModCache = require(game:GetService("ServerStorage"):WaitForChild("DinoArcade", 5):WaitForChild("BoneCrest", 5)) end)
	end
	return visorModCache or nil
end
if script:GetAttribute("HeadbuttDomeEnabled") == nil then script:SetAttribute("HeadbuttDomeEnabled", true) end -- v1.1
local DOME_ON = script:GetAttribute("HeadbuttDomeEnabled") ~= false
local function domeMul(char, k) -- v1.1
	if not DOME_ON then return 1 end
	return math.max(0, tonumber(char:GetAttribute(k)) or 1)
end
local enabled = script:GetAttribute("HeadbuttServerEnabled") ~= false

local function remoteOf(name)
	local r = ReplicatedStorage:FindFirstChild(name)
	if not r then
		r = Instance.new("RemoteEvent")
		r.Name = name
		r.Parent = ReplicatedStorage
	end
	return r
end
local requestRemote = remoteOf("DinoHeadbuttRequest")
local hitRemote = remoteOf("DinoHeadbuttHit")
local endRemote = remoteOf("DinoHeadbuttEnd")

local function now() return workspace:GetServerTimeNow() end
local function get(char, k)
	local v = char:GetAttribute(k)
	if v == nil then v = DEFAULTS[k] end
	return v
end

local chars = {} -- [char] = {charges, active = {stamp, startAt, deadline, hit} or nil}

local function maxCharges(char)
	return math.max(1, math.floor((tonumber(get(char, "HeadbuttCharges")) or 2) + (tonumber(get(char, "HeadbuttExtraCharges")) or 0)))
end
local function refillTime(char, missing) -- v1.2: + missing (tiered refill)
	local base = math.max(0.5, (tonumber(get(char, "HeadbuttRefill")) or 5) * (tonumber(get(char, "HeadbuttRefillMul")) or 1))
	do -- v1.15: Last Stand III (under the line when the refill starts)
		local lowMul = 1
		local below, mul = tonumber(char:GetAttribute("PachyLastStandBelow")) or 0, tonumber(char:GetAttribute("PachyLastStandRefillMul")) or 1
		local hum = char:FindFirstChildOfClass("Humanoid")
		if script:GetAttribute("HeadbuttLastStandEnabled") ~= false and below > 0 and mul > 0 and mul < 1 and hum
			and hum.Health > 0 and hum.Health < below * hum.MaxHealth then
			lowMul = mul
		end
		base *= lowMul
		char:SetAttribute("HeadbuttRefillLowMul", lowMul)
	end
	if not TIERS_ON or not missing or missing < 2 then return base end
	local k = missing >= 3 and (tonumber(char:GetAttribute("HeadbuttRefillTier3")) or 1.6)
		or (tonumber(char:GetAttribute("HeadbuttRefillTier2")) or 1.3)
	char:SetAttribute("HeadbuttRefillTierUsed", missing >= 3 and 3 or 2)
	return base * k
end

local function publish(char, st)
	char:SetAttribute("HeadbuttChargesMax", maxCharges(char))
	char:SetAttribute("HeadbuttChargesNow", st.charges)
	char:SetAttribute("HeadbuttRefillStart", st.refillStart or 0)
	char:SetAttribute("HeadbuttRefillAt", st.refillAt or 0)
end

local function track(char)
	if chars[char] or char:GetAttribute("HeadbuttEnabled") ~= true then return end
	local st = {charges = maxCharges(char), active = nil}
	chars[char] = st
	publish(char, st)
	char.AncestryChanged:Connect(function(_, parent)
		if not parent then chars[char] = nil end
	end)
	for _, a in ipairs({"HeadbuttCharges", "HeadbuttExtraCharges"}) do
		char:GetAttributeChangedSignal(a):Connect(function()
			local m = maxCharges(char)
			if st.charges > m then st.charges = m end
			if st.charges < m and not st.refillAt then
				st.refillStart, st.refillAt = now(), now() + refillTime(char, m - st.charges)
			end
			publish(char, st)
		end)
	end
end

local function finish(char, st, result)
	if not st.active then return end
	local wasSacrifice = st.active.sacrifice == true -- v1.5
	st.active = nil
	local t = now()
	char:SetAttribute("HeadbuttResult", result)
	char:SetAttribute("HeadbuttEndedAt", t)
	if st.charges <= 0 and not (wasSacrifice and char:GetAttribute("BloodRushNoSelfSlow") == true) then -- the downside: every charge used (v1.5: not after a sacrifice with Blood Rush III)
		char:SetAttribute("HeadbuttSelfSlowMul", get(char, "HeadbuttSelfSlowMul"))
		char:SetAttribute("HeadbuttSelfSlowUntil", t + get(char, "HeadbuttSelfSlowTime"))
		char:SetAttribute("HeadbuttSelfSlowCount", (char:GetAttribute("HeadbuttSelfSlowCount") or 0) + 1)
	end
end

local function setResult(char, r)
	char:SetAttribute("HeadbuttServerResult", r)
	char:SetAttribute("HeadbuttServerResultAt", now())
end

local function onRequest(player, stamp) -- v1.20: named so BotUse can call it (body unchanged)
	script:SetAttribute("HeadbuttRequests", (script:GetAttribute("HeadbuttRequests") or 0) + 1)
	local char = player.Character
	if not char then return end
	track(char)
	local st = chars[char]
	local hum = char:FindFirstChildOfClass("Humanoid")
	local t = now()
	local result
	local sacrifice = false -- v1.5
	if typeof(stamp) ~= "number" or stamp ~= stamp then
		result = "badArg"
	elseif not hum or hum.Health <= 0 then
		result = "dead"
	elseif not enabled or not st or char:GetAttribute("HeadbuttEnabled") ~= true then
		result = "disabled"
	elseif player:GetAttribute("InMenu") == true then
		result = "menu"
	elseif (tonumber(char:GetAttribute("StunnedUntil")) or 0) > t then
		result = "stunned"
	elseif script:GetAttribute("HeadbuttDazeEnabled") ~= false and (tonumber(char:GetAttribute("DazedUntil")) or 0) > t then -- v1.11: Strobe Frill daze
		result = "dazed"
	elseif char:GetAttribute("PinHeld") == true then
		result = "pinned"
	elseif snaredNow(char, t) then -- v1.18
		result = "snared"
		snareRefused()
	elseif st.active or (HOOK_BUSY and (tonumber(char:GetAttribute("HookBusyUntil")) or 0) > t) then -- v1.2: + hook
		result = "busy"
	elseif st.charges < 1 then
		result = "empty"
		if SAC_ON and char:GetAttribute("BloodRushEnabled") == true then -- v1.5: Blood Rush sacrifice
			if (st.sacrifices or 0) >= (tonumber(char:GetAttribute("BloodRushMax")) or 2) then
				result = "spent"
			elseif hum.Health <= hum.MaxHealth * 0.5 then
				result = "lowHealth"
			else
				result = nil
				sacrifice = true
			end
		end
	end
	if result then
		setResult(char, result)
		return
	end
	if sacrifice then -- v1.5: pay health, no charge
		local before = hum.Health
		hum.Health = math.max(1, before - (tonumber(char:GetAttribute("BloodRushCost")) or 0.25) * hum.MaxHealth)
		st.sacrifices = (st.sacrifices or 0) + 1
		char:SetAttribute("HeadbuttSacrificeCost", math.floor((before - hum.Health) * 10 + 0.5) / 10)
		char:SetAttribute("HeadbuttSacrifices", st.sacrifices)
		char:SetAttribute("HeadbuttSacrificeCount", (char:GetAttribute("HeadbuttSacrificeCount") or 0) + 1)
		char:SetAttribute("HeadbuttSacrificeAt", t)
		if SAC_RESTARTS_REFILL and st.refillAt then -- v1.7: a Blood Rush press puts the refilling charge back to 0 s
			st.refillStart, st.refillAt = t, t + refillTime(char, maxCharges(char) - st.charges)
			char:SetAttribute("HeadbuttRefillRestarts", (char:GetAttribute("HeadbuttRefillRestarts") or 0) + 1)
		end
	else
	st.charges -= 1
	if not st.refillAt then
		st.refillStart, st.refillAt = t, t + refillTime(char, maxCharges(char) - st.charges)
	elseif TIERS_ON then -- v1.2 fix: the running refill stretches to the tier of the charges missing now
		st.refillAt = st.refillStart + refillTime(char, maxCharges(char) - st.charges)
	end
	end
	st.active = {stamp = stamp, startAt = t, deadline = t + get(char, "HeadbuttWindup") + get(char, "HeadbuttMaxTime") + END_SLACK,
		hit = false}
	local hrp0 = char:FindFirstChild("HumanoidRootPart") -- v1.3: where the run-up starts
	st.active.startPos = hrp0 and hrp0.Position or nil
	st.active.sacrifice = sacrifice -- v1.5
	st.active.dashed = (tonumber(char:GetAttribute("ServoDashUntil")) or 0) > t -- v1.12: charge started during the Servo Dash
	publish(char, st)
	char:SetAttribute("HeadbuttCount", (char:GetAttribute("HeadbuttCount") or 0) + 1)
	setResult(char, "ok")
	char:SetAttribute("HeadbuttStartedAt", t) -- last: clients react to this one
end
local function __prematchLocked(player) -- v1.22: PracticeServer 1.12 pre-match lock (see VERSION 1.22)
	local c = player and player.Character
	return c ~= nil and (tonumber(c:GetAttribute("PrematchLockUntil")) or 0) > workspace:GetServerTimeNow()
end
requestRemote.OnServerEvent:Connect(function(player, ...) if __prematchLocked(player) then return end return onRequest(player, ...) end) -- v1.20


local function onEnd(player, stamp, reason) -- v1.20: named so BotUse can call it (body unchanged)
	local char = player.Character
	local st = char and chars[char]
	if not st or not st.active or st.active.stamp ~= stamp then return end
	if reason == "snared" and script:GetAttribute("HeadbuttSnareBlockEnabled") ~= false then -- v1.18
		finish(char, st, "snared")
		return
	end
	finish(char, st, reason == "timeout" and "timeout" or "ended")
end
endRemote.OnServerEvent:Connect(function(player, ...) if __prematchLocked(player) then return end return onEnd(player, ...) end) -- v1.20


-- v1.13: squadmates are never targets (SquadRules 1.0, loaded on first use)
local squadMod
local function squadmate(a, b)
	if script:GetAttribute("HeadbuttServerSquadEnabled") == false then return false end
	if not squadMod then
		local arc = game:GetService("ServerStorage"):FindFirstChild("DinoArcade")
		local m = arc and arc:FindFirstChild("SquadRules")
		if not m then return false end
		local ok, mod = pcall(require, m)
		if not ok then return false end
		squadMod = mod
	end
	if squadMod.sameChar(a, b) then
		script:SetAttribute("HeadbuttServerSquadSkips", (script:GetAttribute("HeadbuttServerSquadSkips") or 0) + 1)
		return true
	end
	return false
end
-- target checks
-- HeadbuttServer v1.24 (Troodon Parts Rework v1.0 Task 3, MDA-655; Kepu 2026-12-11 15:33 "nobody able to hit it"): a target whose
--   TrooRiftHiddenUntil (server time, TrooMovesServer 1.17: a troodon placing a Portal Rift, anyone travelling one) is ahead is
--   skipped. Switch: script attribute HeadbuttRiftHiddenEnabled (default true, read per check; false = the previous version).
if script:GetAttribute("HeadbuttRiftHiddenEnabled") == nil then script:SetAttribute("HeadbuttRiftHiddenEnabled", true) end
local function riftHidden(m)
	return script:GetAttribute("HeadbuttRiftHiddenEnabled") ~= false and typeof(m) == "Instance"
		and (tonumber(m:GetAttribute("TrooRiftHiddenUntil")) or 0) > workspace:GetServerTimeNow()
end
local function targetOk(model)
	if riftHidden(model) then return false end -- v1.24
	if typeof(model) ~= "Instance" or not model:IsA("Model") or not model:IsDescendantOf(workspace) then return false end
	local hb = model:FindFirstChild("Hitboxes")
	if not hb then return false end
	if model:GetAttribute("Bitable") ~= true then return false end
	if model:GetAttribute("Species") == nil and model:GetAttribute("IsBot") ~= true then return false end
	return true, hb
end

local function headPos(char)
	local hb = char:FindFirstChild("Hitboxes")
	if hb then
		for _, p in ipairs(hb:GetChildren()) do
			if p:IsA("BasePart") and p:GetAttribute("HitboxSegment") == "Head" then return p.Position end
		end
	end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	return hrp and hrp.Position
end

local function gapTo(pos, hb)
	local best = math.huge
	for _, p in ipairs(hb:GetChildren()) do
		if p:IsA("BasePart") then
			local lp = p.CFrame:PointToObjectSpace(pos)
			local h = p.Size / 2
			local c = Vector3.new(math.clamp(lp.X, -h.X, h.X), math.clamp(lp.Y, -h.Y, h.Y), math.clamp(lp.Z, -h.Z, h.Z))
			best = math.min(best, (lp - c).Magnitude)
		end
	end
	return best
end

-- bots: slow (scale the AI's WalkSpeed while slowed) and ground glide
local botSlow = {} -- [model] = {hum, base, set}
local function slowBot(model, mul, untilT)
	local hum = model:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	model:SetAttribute("HeadbuttSlowMul", mul)
	model:SetAttribute("HeadbuttSlowUntil", untilT)
	if not botSlow[model] then botSlow[model] = {hum = hum} end
end
RunService.Stepped:Connect(function()
	local t = now()
	for model, s in pairs(botSlow) do
		local hum = s.hum
		if not model.Parent or not hum.Parent then
			botSlow[model] = nil
		elseif model:GetAttribute("PracticeBot") == true and script:GetAttribute("HeadbuttServerBotSlowAttrEnabled") ~= false then -- v1.21: practice bots
			model:SetAttribute("SlowMul_Headbutt", (tonumber(model:GetAttribute("HeadbuttSlowMul")) or 1))
			model:SetAttribute("SlowUntil_Headbutt", (tonumber(model:GetAttribute("HeadbuttSlowUntil")) or 0))
			if s.set ~= nil and s.base and math.abs(hum.WalkSpeed - s.set) <= 1e-3 then hum.WalkSpeed = s.base end
			botSlow[model] = nil
		else
			local cur = hum.WalkSpeed
			if s.set == nil or math.abs(cur - s.set) > 1e-3 then s.base = cur end
			if t < (tonumber(model:GetAttribute("HeadbuttSlowUntil")) or 0) then
				s.set = s.base * math.clamp(tonumber(model:GetAttribute("HeadbuttSlowMul")) or 1, 0.05, 1)
				hum.WalkSpeed = s.set
			else
				hum.WalkSpeed = s.base
				botSlow[model] = nil
			end
		end
	end
end)

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local botGround do -- v1.23: BotGround 1.0 (see the HeadbuttSkipTreesEnabled note)
	local mod
	botGround = function()
		if mod == nil then mod = false; pcall(function() mod = require(game:GetService("ServerStorage").DinoArcade.BotGround) end) end
		return mod or nil
	end
	if script:GetAttribute("HeadbuttSkipTreesEnabled") == nil then script:SetAttribute("HeadbuttSkipTreesEnabled", true) end
end
local function shoveBot(model, from, dist, time)
	local hrp = model:FindFirstChild("HumanoidRootPart")
	if not hrp or hrp.Anchored then return "botBusy" end
	local start = hrp.Position
	local away = Vector3.new(start.X - from.X, 0, start.Z - from.Z)
	if away.Magnitude < 0.5 then away = -Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z) end
	away = away.Magnitude > 1e-3 and away.Unit or Vector3.zAxis
	local isl = workspace:FindFirstChild("DinoIsland")
	local limit = (isl and isl:GetAttribute("IslandWanderLimit")) or 230
	local land = Vector3.new(start.X, 0, start.Z) + away * dist
	land = Vector3.new(math.clamp(land.X, -limit, limit), 0, math.clamp(land.Z, -limit, limit))
	local ex = {model}
	for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ex, pl.Character) end end
	local tg = isl and isl:FindFirstChild("TallGrass")
	if tg then table.insert(ex, tg) end
	local bots = isl and isl:FindFirstChild("Bots")
	if bots then table.insert(ex, bots) end
	rayParams.FilterDescendantsInstances = ex
	local g0 = workspace:Raycast(start + Vector3.new(0, 2, 0), Vector3.new(0, -60, 0), rayParams)
	local lift = g0 and (start.Y - g0.Position.Y) or 3
	local g1 = workspace:Raycast(Vector3.new(land.X, start.Y + 40, land.Z), Vector3.new(0, -140, 0), rayParams)
	local landPos = Vector3.new(land.X, (g1 and g1.Position.Y or (start.Y - lift)) + lift, land.Z)
	local bg = botGround() -- v1.23: trees left out (BotGround 1.0)
	if bg then
		local ly
		lift, ly = bg.fit(script, "Headbutt", start, land, start.Y + 40, 140, rayParams.FilterDescendantsInstances, lift, landPos.Y, true)
		landPos = Vector3.new(land.X, ly, land.Z)
	end
	local rot = hrp.CFrame - hrp.Position
	hrp.Anchored = true
	task.spawn(function()
		local t0 = os.clock()
		while os.clock() - t0 < time do
			local u = math.clamp((os.clock() - t0) / time, 0, 1)
			local e = 1 - (1 - u) * (1 - u) -- ease out: fast push, then slows
			if not hrp.Parent then return end
			hrp.CFrame = CFrame.new(start:Lerp(landPos, e)) * rot
			RunService.Heartbeat:Wait()
		end
		if hrp.Parent then
			hrp.CFrame = CFrame.new(landPos) * rot
			hrp.Anchored = false
		end
	end)
	return "shoved"
end

local function onHit(player, stamp, model) -- v1.20: named so BotUse can call it (body unchanged)
	local char = player.Character
	local st = char and chars[char]
	local t = now()
	local result
	local ok, hb = targetOk(model)
	if not st or not st.active or st.active.stamp ~= stamp or t > st.active.deadline then
		result = "noCharge"
	elseif st.active.hit then
		result = "used"
	elseif not ok then
		result = "badTarget"
	elseif model == char then
		result = "self"
	elseif squadmate(char, model) then -- v1.13
		result = "squad"
	elseif model:GetAttribute("DummyState") == "ko" then
		result = "ko"
	elseif sapBlocked(char, model) then -- v1.17: Sap Wall
		result = "wall"
	elseif snaredNow(char, t) then -- v1.18: caught mid-charge
		result = "snared"
		snareRefused()
	else
		local hp = headPos(char)
		local scale = char:GetScale()
		local gap = hp and gapTo(hp, hb) or math.huge
		char:SetAttribute("HeadbuttHitGap", math.floor(gap * 10 + 0.5) / 10)
		local allow = (HIT_TOLERANCE + get(char, "HeadbuttReach")) * scale
		if script:GetAttribute("HeadbuttTightGapEnabled") ~= false then -- v1.18
			local half = 0
			local hbs = char:FindFirstChild("Hitboxes")
			for _, p in ipairs(hbs and hbs:GetChildren() or {}) do
				if p:IsA("BasePart") and p:GetAttribute("HitboxSegment") == "Head" then half = p.Size.Magnitude / 2 break end
			end
			local r0 = char:FindFirstChild("HumanoidRootPart")
			local v = r0 and r0.AssemblyLinearVelocity or Vector3.zero
			local spd = math.max(Vector3.new(v.X, 0, v.Z).Magnitude,
				(tonumber(char:GetAttribute("MoveRunSpeed")) or 30) * (tonumber(char:GetAttribute("HeadbuttSpeedMul")) or 1.4))
			allow = half + get(char, "HeadbuttReach") * scale + spd * math.max(0, tonumber(script:GetAttribute("HeadbuttHitLag")) or 0.3)
			char:SetAttribute("HeadbuttHitAllow", math.floor(allow * 10 + 0.5) / 10)
		end
		if gap > allow then result = "far" end
	end
	if not result and script:GetAttribute("HeadbuttVisorEnabled") ~= false then -- v1.9: Dome Visor
		local VM = visorMod()
		local aRoot = char:FindFirstChild("HumanoidRootPart")
		if VM and aRoot and VM.visorFront(model, aRoot.Position) then
			char:SetAttribute("HeadbuttHitResult", "visor")
			st.active.hit = true
			VM.visorBlock(model, char, "headbutt")
			finish(char, st, "visor")
			return
		end
	end
	char:SetAttribute("HeadbuttHitResult", result or "hit")
	if result == "snared" then finish(char, st, "snared") return end -- v1.18
	if result then return end
	st.active.hit = true
	-- damage
	local mul = 1
	local untilT, dmul = model:GetAttribute("DebuffUntil"), model:GetAttribute("DebuffDamageTakenMul")
	if typeof(untilT) == "number" and typeof(dmul) == "number" and t < untilT then mul = dmul end
	if script:GetAttribute("HeadbuttDazeEnabled") ~= false then -- v1.11: daze star / Stun Breaker star
		if (tonumber(model:GetAttribute("DazedUntil")) or 0) > t then mul *= math.max(1, tonumber(model:GetAttribute("DazedDamageMul")) or 1) end
		if (tonumber(model:GetAttribute("StunBreakImmuneUntil")) or 0) > t then mul = 0 end
	end
	if script:GetAttribute("HeadbuttPlatingEnabled") ~= false then -- v1.14: Back Plating from behind
		local VM = visorMod()
		local aRoot = char:FindFirstChild("HumanoidRootPart")
		if VM and VM.plating and aRoot then mul *= VM.plating(model, aRoot.Position) end
	end
	local runMul = 1 -- v1.3: less damage without a run-up
	if RUNUP_ON then
		local hrpNow = char:FindFirstChild("HumanoidRootPart")
		local run = 0
		if st.active.startPos and hrpNow then
			local dv = hrpNow.Position - st.active.startPos
			run = Vector3.new(dv.X, 0, dv.Z).Magnitude
		end
		local sc = char:GetScale()
		local close, full = get(char, "HeadbuttCloseRun") * sc, math.max(get(char, "HeadbuttFullRun") * sc, get(char, "HeadbuttCloseRun") * sc + 0.01)
		local cm = math.clamp(get(char, "HeadbuttCloseMul"), 0, 1)
		runMul = cm + (1 - cm) * math.clamp((run - close) / (full - close), 0, 1)
		if RUNTIME_ON then -- v1.4: charge time too (the server sees the body late); the larger counts
			local charged = math.max(0, t - st.active.startAt - get(char, "HeadbuttWindup"))
			local ct, ft = get(char, "HeadbuttCloseTime"), math.max(get(char, "HeadbuttFullTime"), get(char, "HeadbuttCloseTime") + 0.01)
			runMul = math.max(runMul, cm + (1 - cm) * math.clamp((charged - ct) / (ft - ct), 0, 1))
			char:SetAttribute("HeadbuttHitChargeTime", math.floor(charged * 100 + 0.5) / 100)
		end
		char:SetAttribute("HeadbuttHitRun", math.floor(run * 10 + 0.5) / 10)
		char:SetAttribute("HeadbuttHitRunMul", math.floor(runMul * 100 + 0.5) / 100)
	end
	local dashMul = 1 -- v1.12: a charge during the Servo Dash = full run-up x HeadbuttDashChargeMul
	local dashed = script:GetAttribute("HeadbuttDashChargeEnabled") ~= false
		and (st.active.dashed == true or (tonumber(char:GetAttribute("ServoDashUntil")) or 0) > t)
	if dashed then
		runMul = 1
		dashMul = math.max(0, tonumber(script:GetAttribute("HeadbuttDashChargeMul")) or 1.5)
	end
	char:SetAttribute("HeadbuttHitDashCharge", dashed)
	char:SetAttribute("HeadbuttHitDashMul", dashMul)
	local sacMul = 1 -- v1.5: Blood Rush II
	if st.active.sacrifice then sacMul = math.max(0, tonumber(char:GetAttribute("BloodRushDamageMul")) or 1) end
	char:SetAttribute("HeadbuttHitSacrifice", st.active.sacrifice == true)
	local d = math.floor(get(char, "HeadbuttDamage") * runMul * sacMul * domeMul(char, "HeadbuttDamageMul") * mul * dashMul + 0.5) -- v1.1: x dome; v1.3: x run-up; v1.5: x Blood Rush; v1.12: x dash charge
	d *= armorMul(model) -- v1.19 (MDA-366): armor
	local hp = model:GetAttribute("DummyHealth")
	if typeof(hp) == "number" then model:SetAttribute("DummyHealth", math.max(0, hp - d)) end
	if typeof(hp) == "number" and hp > 0 and hp - d <= 0 then
		model:SetAttribute("KilledBy", char.Name)
		model:SetAttribute("KilledByUserId", player.UserId)
		model:SetAttribute("KilledWith", "headbutt")
		model:SetAttribute("KilledAt", t) -- last: KillRegenServer reacts to this one
	end
	-- shove + slow at the same time (blocked by an Energy Shield)
	local root = char:FindFirstChild("HumanoidRootPart")
	local from = root and root.Position or model:GetPivot().Position
	local shielded = (tonumber(model:GetAttribute("EnergyShieldUntil")) or 0) > t
	local slowMul, slowUntil = get(char, "HeadbuttSlowMul"), t + get(char, "HeadbuttSlowTime")
	local bSlow = tonumber(char:GetAttribute("BloodRushSlowMul")) -- v1.5: Blood Rush star, a harder slow
	if st.active.sacrifice and bSlow and bSlow < slowMul then
		slowMul, slowUntil = bSlow, t + (tonumber(char:GetAttribute("BloodRushSlowTime")) or get(char, "HeadbuttSlowTime"))
	end
	local shoveResult
	if shielded then
		shoveResult = "shielded"
	elseif Players:GetPlayerFromCharacter(model) then
		model:SetAttribute("HeadbuttSlowMul", slowMul)
		model:SetAttribute("HeadbuttSlowUntil", slowUntil)
		model:SetAttribute("HeadbuttShoveFrom", from)
		model:SetAttribute("HeadbuttShoveDist", get(char, "HeadbuttShove") * domeMul(char, "HeadbuttShoveMul")) -- v1.1
		model:SetAttribute("HeadbuttShoveTime", get(char, "HeadbuttShoveTime"))
		model:SetAttribute("HeadbuttShoveAt", t) -- last: HeadbuttShove client reacts to this one
		shoveResult = "shoved"
	else
		slowBot(model, slowMul, slowUntil)
		shoveResult = shoveBot(model, from, get(char, "HeadbuttShove") * domeMul(char, "HeadbuttShoveMul"), get(char, "HeadbuttShoveTime")) -- v1.1
	end
	model:SetAttribute("HeadbuttShoveResult", shoveResult)
	if shoveResult ~= "shielded" and script:GetAttribute("HeadbuttTakenStampEnabled") ~= false then -- v1.10
		model:SetAttribute("HeadbuttTakenFrom", from)
		model:SetAttribute("HeadbuttTakenDist", get(char, "HeadbuttShove") * domeMul(char, "HeadbuttShoveMul"))
		model:SetAttribute("HeadbuttTakenAt", t)
	end
	model:SetAttribute("HeadbuttHitBy", char.Name)
	if script:GetAttribute("HeadbuttStaggerStampEnabled") ~= false then -- v1.16: the victim's stagger (looks only)
		model:SetAttribute("StaggerFrom", char.Name)
		model:SetAttribute("StaggerPower", "big")
		model:SetAttribute("StaggerAt", t) -- last
	end
	char:SetAttribute("HeadbuttHitDamage", d)
	char:SetAttribute("HeadbuttHitTarget", model.Name)
	char:SetAttribute("HeadbuttHitCount", (char:GetAttribute("HeadbuttHitCount") or 0) + 1)
	char:SetAttribute("HeadbuttHitAt", t) -- last: ArenaPvP / SkillEffects / clients react to this one
	script:SetAttribute("HeadbuttHits", (script:GetAttribute("HeadbuttHits") or 0) + 1)
	finish(char, st, "hit")
end
hitRemote.OnServerEvent:Connect(function(player, ...) if __prematchLocked(player) then return end return onHit(player, ...) end) -- v1.20

-- v1.20 BotUse (practice bots, MDA-410, plan docs/plans/PRACTICE_MATCH_v1.0.md Task 6, ADR-010; Kepu 2026-11-10 "Real abilities"):
--   server-only BindableFunction "BotUse" (child): Invoke(model, action, ...the remote's arguments...), action "request" / "end" / "hit", runs
--   that remote's handler (named above, bodies unchanged) with ServerStorage.DinoArcade.BotProxy.of(model) for the player. The
--   bot's motion (the client's part for a player) is PracticeServer's. Only models with PracticeBot = true. Returns "ok" (the
--   handler ran; its result is on the model as usual), "off", "badArg" or "botUnsupported" (it errored; script attribute
--   HeadbuttBotUseError keeps the message). Switch: script attribute HeadbuttBotUseEnabled (default true).
do
	if script:GetAttribute("HeadbuttBotUseEnabled") == nil then script:SetAttribute("HeadbuttBotUseEnabled", true) end
	script:SetAttribute("HeadbuttServerVersion", "1.20")
	local proxyModule = game:GetService("ServerStorage"):WaitForChild("DinoArcade"):FindFirstChild("BotProxy")
	local BotProxy = proxyModule and require(proxyModule)
	local ACTIONS = {request = onRequest, ["end"] = onEnd, hit = onHit}
	local fn = script:FindFirstChild("BotUse") or Instance.new("BindableFunction")
	fn.Name = "BotUse"
	fn.OnInvoke = function(model, action, ...)
		if script:GetAttribute("HeadbuttBotUseEnabled") == false then return "off" end
		local f = ACTIONS[action]
		if not f or not BotProxy or typeof(model) ~= "Instance" or model:GetAttribute("PracticeBot") ~= true or not model.Parent then return "badArg" end
		local ok, err = pcall(f, BotProxy.of(model), ...)
		if not ok then
			script:SetAttribute("HeadbuttBotUseError", tostring(err))
			return "botUnsupported"
		end
		return "ok"
	end
	fn.Parent = script
end


-- refills and deadlines
RunService.Heartbeat:Connect(function()
	local t = now()
	for char, st in pairs(chars) do
		if st.refillAt and t >= st.refillAt then
			st.charges = math.min(maxCharges(char), st.charges + 1)
			if not SAC_FULL_RESET and (st.sacrifices or 0) > 0 then st.sacrifices = 0; char:SetAttribute("HeadbuttSacrifices", 0) end -- v1.5: a refill resets Blood Rush (v1.6: only with the switch off)
			if st.charges < maxCharges(char) then
				st.refillStart, st.refillAt = t, t + refillTime(char, maxCharges(char) - st.charges)
			else
				st.refillStart, st.refillAt = nil, nil
			end
			publish(char, st)
		end
		if st.active and t > st.active.deadline then finish(char, st, "timeout") end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if st.active and hum and hum.Health <= 0 then finish(char, st, "died") end
		if SAC_FULL_RESET and (st.sacrifices or 0) > 0 and hum and hum.Health > 0 and hum.Health >= hum.MaxHealth - 0.01 then -- v1.6
			st.sacrifices = 0
			char:SetAttribute("HeadbuttSacrifices", 0)
		end
	end
end)

-- characters
local function onCharacter(char)
	task.defer(function()
		if char.Parent then track(char) end
	end)
	char:GetAttributeChangedSignal("HeadbuttEnabled"):Connect(function() track(char) end)
	char:GetAttributeChangedSignal("HeadbuttGiveChargeAt"):Connect(function() -- v1.8: Servo Dash star
		if script:GetAttribute("HeadbuttGiveChargeEnabled") == false then return end
		local st = chars[char]
		if not st then return end
		local m = maxCharges(char)
		if st.charges >= m then return end
		st.charges += 1
		if st.charges >= m then st.refillStart, st.refillAt = nil, nil end
		char:SetAttribute("HeadbuttChargesGiven", (char:GetAttribute("HeadbuttChargesGiven") or 0) + 1)
		publish(char, st)
	end)
end
local function onPlayer(player)
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then onCharacter(player.Character) end
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in ipairs(Players:GetPlayers()) do onPlayer(p) end
script:SetAttribute("HeadbuttServerVersion", "1.21") -- v1.21 practice bot slows as attributes
script:SetAttribute("HeadbuttServerVersion", "1.22") -- v1.22 pre-match lock
-- v1.22 (pre-match lock, MDA-528, plan docs/plans/PREMATCH_LOCK_PAN_v1.0.md rule 2; Kepu 2026-11-13 18:23 "all mecha abilities
--   and actions should be unplayable ... during the count down", pick "A · Locked everywhere"): every request from a player whose
--   character PrematchLockUntil (PracticeServer 1.12) is after the server time is dropped before the handler runs (handler
--   bodies unchanged; bots never locked: BotUse / BotMechaUse call the handlers directly).
script:SetAttribute("HeadbuttServerVersion", "1.23") -- v1.23 bot shove landing skips trees (MDA-621)
-- v1.23 (MDA-621; Kepu 2026-12-09 17:32 "Yes" to the TenoAttackServer 1.12 ground fix in the other knockback scripts): the bot shove's landing (its start lift, a ray from 2 studs over the root, is kept):
--   ground rays leave out Workspace.DinoIsland.Trees through ServerStorage.DinoArcade.BotGround 1.0 (measured: a bot under
--   JungleTree_57 read its canopy at y 53.0 over a root at 17.7, lift -35.3 -> slid under the map; a landing ray on a canopy
--   sets the bot on the tree top). Switch: script attribute HeadbuttSkipTreesEnabled (default true, read per use; false = v1.22).
--   Diagnostics: script HeadbuttTreeSkips (uses whose old lift or landing differed by more than 0.5 studs), HeadbuttLastLift (studs).
script:SetAttribute("HeadbuttServerVersion", "1.24") -- v1.24 rift-hidden targets skipped (MDA-655)
