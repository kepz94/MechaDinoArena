-- HardpointServer v1.0 (Mecha Dino Arena) — Arena Hardpoint: teams, the point rotation, occupancy, score, match clock, results,
-- the state every client draws from, the spawn pick and a server-only test hook. MDA-399, plan docs/plans/HARDPOINT_v1.0.md
-- Task 4, ADR-009, mockups docs/mockups/arena_hardpoint_v0.1.html + hardpoint_point_look_v0.1.html.
-- Kepu 2026-11-10: Call of Duty Hardpoint "but with dinos"; 2 auto-balanced teams; spawns "in relation to the hard point like how
--   call of duty does it"; layout B · Summit; radius 45; a cloaked dino counts; 250 to win; team wins over squad; the Arena
--   plays Hardpoint only while this is on.
-- Every number and rule: ServerStorage.DinoArcade.HardpointRules 1.0 (cloned to ReplicatedStorage.HardpointShared for clients).
-- Runs only in the Arena (ModeRules.currentMode() == "arena"; Studio: Workspace ModeTestArena) with script attribute
--   HardpointEnabled ~= false (read at start and live: false stops the match, HpLive false, teams cleared).
-- Phases (ReplicatedStorage.Hardpoint HpPhase): "waiting" (fewer than HpMinPlayers players out of the menu) -> "warmup" (match
--   start; point 1 shows LOCKED for FIRST s) -> "live" -> "results" (RESULTS s; HpWinner "A" / "B" / "draw") -> a new match:
--   teams rebalanced (squads as groups, HardpointRules.assignGroups), scores 0, clock CLOCK, point 1.
-- Every TICK s while live: occupancy = HardpointRules.occupancy over the counted dinos on the current point (alive, not in the
--   menu, a team, HumanoidRootPart within RADIUS flat / DY vertical of the point centre; cloaked dinos count; test dummies
--   tagged through the hook count the same); state = HardpointRules.step(state, occ, TICK); HardpointRules.winner -> results.
-- Points: HardpointRules.LAYOUT_B; each centre's height = the top of DinoIsland.Ground / MountainSteps under it (ray down).
-- Teams: player attribute HardpointTeam ("A" / "B"), given when the player leaves the menu without one
--   (HardpointRules.pickTeam; a squadmate's team when it keeps the gap <= MAX_GAP) and at every match start; cleared when
--   Hardpoint stops. SquadRules 1.1 turns friendly fire off by team while ReplicatedStorage HardpointLive is true.
-- State (ReplicatedStorage folder "Hardpoint", attributes; times are workspace:GetServerTimeNow()): HpLive, HpPhase,
--   HpMatchStartAt, HpIndex, HpNextIndex, HpShowNext, HpPointEndsAt, HpOcc ("N" / "A" / "B" / "C"), HpScoreA, HpScoreB, HpClock
--   (whole seconds left), HpClockPaused, HpWinner, HpResultsEndAt, HpPoints (JSON [{name, x, y, z}]), HpCountA, HpCountB.
--   ReplicatedStorage HardpointLive mirrors HpLive.
-- Spawns: BindableFunction HardpointPickSpawn (child of this script): Invoke(player) -> ground point (Vector3) and the point
--   centre, or nil. HardpointRules.ringSpots round the current point (warmup: point 1) with the ground check (DinoIsland.Ground /
--   MountainSteps under the spot, dry y >= 0, flat normal Y > 0.9, no Trees / Rocks / EdgeWalls in a 36 x 22 x 36 box), then
--   HardpointRules.pickSpawn(spots, enemies, mates). ArenaSpawnServer 1.3 calls it.
-- Test hook (server-only BindableFunction HardpointTest, child of this script): Invoke(action, ...):
--   "team", model, "A"/"B"/nil  tag a dummy model (HardpointTestTeam; counted like a player of that team)
--   "skip"                      jump to the next point's start      "start"   a new match now
--   "score", a, b               set the scores                       "clock", s  set the clock
--   "state"                     -> a one-line summary
-- Diagnostics: script HardpointServerVersion, HardpointState ("off" / "sandbox" / "running"), HpTicks.
-- v1.1 (practice match, MDA-407, plan docs/plans/PRACTICE_MATCH_v1.0.md Task 3; Kepu 2026-11-10: the Sandbox is a Hardpoint
--   practice match vs bots "for now"):
--   * Also runs in the Sandbox while the practice match is set up there (PRACTICE: ServerScriptService.PracticeServer exists,
--     Enabled, PracticeEnabled not false, and this script's HardpointPracticeEnabled not false; read once at start). In
--     practice PracticeServer owns the teams (player HardpointTeam, bot HardpointBotTeam) and the start: no auto team pick,
--     no rebalance, no auto match; HpPhase "lobby" between matches; after the results the match ends (no new match) and the
--     BindableEvent HardpointPracticeEnded (child) fires with the winner.
--   * Bot models: server-only BindableFunction HardpointPractice (child): Invoke("start") a new match; ("bot", model, "A" / "B")
--     registers a bot (counted like a player of that team, needs HardpointBotTeam on the model too); ("unbot", model);
--     ("stop") ends the match now (lobby); ("stat", id, name, team, species, isBot, field "k" / "d") adds 1 to that stat.
--   * HardpointPickSpawn also takes a model (a bot): its team = HardpointBotTeam; itself is left out of mates.
--   * Scoreboard (Arena and practice): per participant {id, name, team, species, bot, k, d, pt (seconds on the point)} for
--     the current match, reset at its start; ReplicatedStorage.Hardpoint HpBoard (JSON array) at most every 0.5 s.
--     Participant id: "u<UserId>" for a player, "b<model name>" for a bot.
--   Switch: script attribute HardpointPracticeEnabled (default true; false = 1.0 in the Sandbox: off). Diagnostic
--   HardpointState "practice" while running there.
-- v1.2 (spawns v2, MDA-422, plan docs/plans/HARDPOINT_SPAWNS_MARKER_v1.0.md Task 2; Kepu 2026-11-10 "B · Scored ring",
--   420–600): HardpointPickSpawn uses HardpointRules 1.1:
--   * bands: H.bandSpots(point centre, the 1.0 ground check) per point at start (24 directions x 420 / 480 / 540 / 600;
--     fewer than 8 -> + 360 / 300). Diagnostic HpBandSpots ("n1,n2,..").
--   * warm-up (the match's first 5 s): opening anchors, once per match: H.pickOpening(point 1's band, its centre, seesFn) with
--     seesFn = a ray between the two spots (+6 studs) that hits nothing in the world; team A the first, B the second. A spawn
--     during the warm-up = H.pickNear(point 1's band, its team's anchor, taken within the last 3 s). No pair -> the rule below.
--     Diagnostic HpOpening ("A x,z | B x,z" or "none").
--   * after the warm-up: H.pickScored(the current point's band, living enemies, mates, seenFn) with seenFn(spot) = any living
--     enemy within H.SIGHT_MAX (700, flat) has a clear ray from its root + 6 to the spot + 6 (dinos left out: player
--     characters and DinoIsland.Bots; trees, rocks, ground block). Nothing -> the 1.1 ring pick.
--   Diagnostics HpSpawnLast ("open A" / "scored 512 seen=false" / "ring" / "none"), HpSpawnCount.
--   Switch: script attribute HardpointScoredSpawnsEnabled (default true, read per pick; false = 1.1 ring pick).
-- v1.3 (far spawns + fair start sides, MDA-426, plan docs/plans/HUD_SLIM_SPAWNS_FAR_v1.0.md Task 2; Kepu 2026-11-11 "make the
--   distance even further for spawns", picks "700–900" and "Equal running distance"), HardpointRules 1.2:
--   * band 2 per point at start: H.bandSpots(centre, the ground check, H.BAND2_RADII, H.BAND2_EXTRA_RADII) (24 directions x
--     700 / 750 / 800 / 850 / 900; fewer than 8 -> + 650 / 600). Diagnostic HpBandSpots2 ("n1,n2,..").
--   * while far spawns are on: picks use band 2, and sight rays come from enemies within H.SIGHT_MAX2 (1000).
--   * run lengths: in the background at start, a server path (PathfindingService, agent radius HpRunAgentRadius 4, height
--     HpRunAgentHeight 10, can jump, waypoint spacing 8) from every band-2 spot of point 1 (then every 1.2 band spot of
--     point 1) to the point centre, summed waypoint to waypoint; no path (status not Success) = no run. Diagnostic HpRunPaths
--     ("<ok> ok / <tried> of <total>" for band 2, then " | 1.2 ..." once that band is done).
--   * opening (once per match, first warm-up pick): with run openings on and that band's runs all worked out,
--     H.pickOpeningByRun(point 1's band, the ray seesFn, run, band 2 ? H.OPEN_MIN_APART2 : H.OPEN_MIN_APART); no pair (or runs
--     not ready) -> the 1.2 straight-line H.pickOpening on the same band. HpOpening: "A x,z run r | B x,z run r" or
--     "flat A x,z | B x,z" or "none".
--   Switches (script attributes, read per pick): HardpointFarSpawnsEnabled (default true; false = 1.2 band, sight 700) and
--   HardpointRunOpeningEnabled (default true; false = 1.2 straight-line pair). Diagnostic HpSpawnLast gets " far" on band-2 picks.
-- v1.4 (island hub, MDA-454, plan docs/plans/ISLAND_HUB_v1.0.md Task 3, ADR-011; Kepu 2026-11-11: the hub island is free roam):
--   when ModeRules 1.2 serverKind() == "hub" nothing starts (HardpointState "hub"; no HpLive, no teams). Kinds "practice" /
--   "arena": exactly 1.3. Switch: script attribute HardpointHubEnabled (default true; false = 1.3). Read once at start.
-- v1.5 (match end, MDA-464, plan docs/plans/MATCH_END_v1.0.md Task 4, mockup docs/mockups/match_end_v0.1.html; Kepu 2026-11-11
--   19:43 "Build with all the recs"):
--   * Scoreboard rows get pk (player kills): the practice hook's "stat" also takes field "pk" (KillFeedServer 1.1 sends it when a
--     player kills a player); HpBoard rows carry pk.
--   * Awards, once per match, the moment the winner is decided (match.awarded): the board rows go through
--     ServerStorage.DinoArcade.MatchAwards 1.0 compute(rows, winner, PRACTICE, cfg) (MVP / SVP one per team; XP lines). For each
--     human row "u<UserId>" whose Player is in the server and whose total > 0: ServerScriptService.SkillServer.SkillGrantXp
--     (SkillServer 1.10) Invoke(player, total, "match") (skill XP to the dino being played). Then ReplicatedStorage.Hardpoint
--     HpAwards = JSON {mvp, svp, practice, winner, rows = {[id] = {kill, point, win, mvp, svp, total, granted (the grant's
--     result), lvB, inB, nxB, lvA, inA, nxA}}} (levels from the grant; 0 when not granted). newMatch / the practice lobby / stop
--     set HpAwards "".
--   * cfg from script attributes (read at each award): HpXpKill 50, HpXpPerSec 1, HpXpWin 100, HpXpDraw 50, HpXpMvp 50, HpXpSvp
--     25, HpXpPracticeMul 0.1, HpMvpKillPts 100, HpMvpSecPts 10.
--   Switch: script attribute HardpointAwardsEnabled (default true, read at each award; false = 1.4: no awards, HpAwards "").
--   Diagnostics: HpAwardsLast ("mvp <id> svp <id> rows n granted n" / "off" / "noModule"), HpAwardsCount.
-- v1.7 (Kepu 2026-11-12 18:04 XP "doesn't feel rewarding"; pick "50% of a real match"): HpXpPracticeMul default 0.5 (was 0.1):
--   a bots match's point / win / MVP / SVP lines pay half a real match's (PracticeServer 1.8 makes bot kills 50% too).
-- v1.11 (filler bots, plan docs/plans/FILLER_BOTS_v1.0.md T6, MDA-579, option A): a bot row whose model (DinoIsland.Bots child
--   named as its id after the "b") has FillerPersona = true gets p = true (kept once seen). HpBoard rows and the award rows carry
--   p; clients draw those rows like players (no BOT tag) and MatchAwards 1.x gives them display-only XP lines. Switch: script
--   attribute HpPersonaEnabled (default true, read when a row is made / published; false = no p, as 1.10).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local VERSION = "1.1"
VERSION = "1.2" -- v1.2 spawns v2
VERSION = "1.3" -- v1.3 far spawns + start sides by run
VERSION = "1.4" -- v1.4 off on the hub
VERSION = "1.5" -- v1.5 match awards
VERSION = "1.6" -- v1.6 score per teammate on the point
VERSION = "1.7" -- v1.7 bots match XP 50%
VERSION = "1.8" -- v1.8 practice start lead (pre-match countdown)
VERSION = "1.9" -- v1.9 victory titles
VERSION = "1.10" -- v1.10 every winner gets a title
VERSION = "1.11" -- v1.11 persona bots on the board (p)
VERSION = "1.12" -- v1.12 Team Deathmatch
-- v1.12 (Team Deathmatch, Kepu 2026-11-26 "How about other game modes like team death match for arena like how apex does it or free for all" -> "Let's do 1. 2 3 like you suggested"; 17:00 "Vote mode should be a quick screen before we even go into the Dino lineups like this. Like 15 seconds max to vote"; 19:21 "Build" on mockup docs/mockups/arena_modes_v0.3.html; numbers: the recommended ones):
--   * HardpointPractice("start", lead, mode): mode "tdm" (and script attribute HpTdmEnabled ~= false, read per start) makes the
--     new match Team Deathmatch; anything else = Hardpoint as 1.11. match.mode; ReplicatedStorage.Hardpoint HpMode ("hardpoint" /
--     "tdm") and HpTdmLimit (script attribute HpTdmLimit, 30) are set at every new match. A TDM match starts its clock at
--     HpTdmClock (600) s.
--   * TDM live tick: no point scoring and no point seconds (HpOcc "N", HpClockPaused false); the clock always runs down by TICK.
--     The practice hook's "stat" field "k" with team "A" / "B" (warm-up or live; not in the results) adds 1 to that team's score
--     (HpScoreA /
--     HpScoreB = team kills; no kill counts once a team is at HpTdmLimit). Winner: a team at HpTdmLimit kills, or the clock at
--     0: more kills wins, equal = "draw". Then the
--     same results as Hardpoint (titles, awards, HpWinner, HpResultsEndAt). Warm-up, rotations (the hidden point still drives the
--     spawns), the board and the practice end are unchanged.
--   Diagnostics: script attributes HpModeLast (the last match's mode), HpTdmLast ("<winner> <a>-<b> clock <s>").
VERSION = "1.13" -- v1.13 Free for All
VERSION = "1.14" -- v1.14 layout by island (Biome Wheel)
-- v1.14 (Island 4.0 Biome Wheel, MDA-675, plan docs/plans/ISLAND_V4_BIOME_WHEEL_v1.0.md Task 3): the points come from
--   HardpointRules.layoutFor(DinoIsland IslandVersion, DinoIsland HardpointLayoutAuto ~= false): layout C on Island 4.x, else
--   layout B exactly as 1.13 (also when HardpointRules has no layoutFor). Diagnostic: script attribute HardpointLayout ("B" / "C").
-- v1.13 (Free for All, Kepu 2026-11-26 "Let's do 1. 2 3 like you suggested" (3 = Free for All); 19:21 "Build" on mockup docs/mockups/arena_modes_v0.3.html (FFA: 8 dinos, first to 20 kills or most at 10:00, tie = fewer deaths, top 3 count as a win, bots hunt anyone); 19:59 lineup pick "B" (docs/mockups/ffa_lineup_v0.1/B_two_rows.jpg)):
--   * HardpointPractice("start", lead, "ffa") (script attribute HpFfaEnabled ~= false, read per start) makes the new match Free
--     for All: match.mode / HpMode "ffa", clock HpFfaClock (600), HpFfaLimit (20) published at every new match, HpFfaPlaces ""
--     until live. The two seat groups ("A" / "B") stay as they are (roster, spawn rows); ReplicatedStorage attribute HardpointFFA
--     is true while a FFA match exists (set at newMatch and every publish), which SquadRules 1.4 reads: nobody is anyone's
--     teammate. No team opening spawns (match.opening false); the spawn pick counts every other dino as an enemy.
--   * FFA live tick: no point scoring (HpOcc "N", clock always runs). Every counted dino gets a board row (0 / 0) so all 8 are
--     placed. Places: kills (more first), then deaths (fewer first), then name, then id; ReplicatedStorage.Hardpoint HpFfaPlaces =
--     JSON list of ids in place order (every tick, set on change); HpScoreA / HpScoreB = the 1st / 2nd place kills. A kill past
--     HpFfaLimit is not counted. End: the leader at HpFfaLimit kills, or the clock at 0. Results as Hardpoint, with HpWinner
--     "ffa"; inside, match.winner = "A" and the top HpFfaTopWin (3) are seat "A" for the titles (VictoryTitles.assign) and the
--     awards (MatchAwards.compute: kill / win XP, MVP among them, SVP among the rest), the rest seat "B" (both modules only know
--     "A" / "B"); titles only while HpFfaTitlesEnabled ~= false (read per results).
--   Diagnostic: script attribute HpFfaLast ("<1st id> <kills> clock <s> n <dinos>").
-- v1.10 (victory titles, MDA-554; Studio bots-match test 2026-11-16): a board row only exists after a stat (kill, death, point
--   second, heal, ability), so a winner with none (e.g. stood off the point all match) got no title. At results every counted
--   member of the winning team without a row is added to the title pick with zeros (k, d, pt, heal, ab = 0; name / species from
--   the player / bot), so CARRIED can go to them. Only the title pick sees these rows: the scoreboard (HpBoard) is unchanged.
--   Switch: script attribute HpTitlesAllWinnersEnabled (default true, read per results; false = 1.9).
-- v1.9 (victory titles, MDA-554, plan docs/plans/VICTORY_TITLES_v1.0.md Task 2, mockup docs/mockups/victory_titles_v0.1.html;
--   Kepu 2026-11-16 19:00 "Let's implement them"):
--   * the practice hook's "stat" also takes fields "heal" (HP healed on teammates) and "ab" (abilities used) with an amount
--     (8th argument, a number > 0; default 1); board rows carry heal and ab (HpBoard too). VictoryTitlesServer 1.0 sends them.
--   * results start (a winner "A" / "B"): the board rows go through ServerStorage.DinoArcade.VictoryTitles 1.0
--     assign(rows, winner, cfg) (cfg max HpTitleMax 4). Each title holder's display model goes to ReplicatedStorage
--     VictoryTitleModels (Folder, child named by the row id; attributes Species, Title): a clone of the player's living
--     character / the bot model (scripts, sounds, billboards, prompts removed), else the bare dino from Models.<Species>ModelData
--     (DinoModelBuilder, x2 for every dino but the T-Rex). No model -> the title is left out. ReplicatedStorage.Hardpoint
--     HpTitles = JSON {key = HpResultsEndAt, list = {{id, name, species, title, stat, len}}}; HpTitlesLen = the show's length
--     (sum of VictoryTitles.LEN + HpTitleGap 0.3 each). The results then last H.RESULTS + max(0, HpTitleBannerSec 2 +
--     HpTitlesLen + HpTitleBoardSec 7 − H.RESULTS) s; HpResultsLen = that length. A draw / no titles: HpTitles "",
--     HpTitlesLen 0, HpResultsLen = H.RESULTS (1.8). newMatch / lobby / stop clear HpTitles and the models.
--   Switch: script attribute HardpointTitlesEnabled (default true, read per results; false = 1.8). Diagnostics:
--     HpTitlesLast ("n <count> <id>:<title> ..." / "off" / "draw" / "noModule"), HpTitlesCount.
-- v1.8 (pre-match countdown, MDA-499, plan docs/plans/PREMATCH_AND_SAVED_LOADOUT_v1.0.md A1; Kepu 2026-11-13 "10 second count
--   down"): HardpointPractice("start", lead) with a number lead (0..HpLeadMax 30) sets HpMatchStartAt = now + lead, so the
--   warm-up (HardpointRules.FIRST 5 s, phaseAt counts from HpMatchStartAt) lasts lead + 5 s; rotations, the clock and scoring
--   start when P1 goes live as before; HpPointEndsAt counts the lead too (P1 IN 0:10). No lead / not a number = 1.7.
--   Switch: script attribute HpStartLeadEnabled (default true, read per start).
script:SetAttribute("HardpointServerVersion", VERSION)
if script:GetAttribute("HardpointEnabled") == nil then script:SetAttribute("HardpointEnabled", true) end
for k, v in pairs({HpFfaEnabled = true, HpFfaLimit = 20, HpFfaClock = 600, HpFfaTopWin = 3}) do -- v1.13
	if script:GetAttribute(k) == nil then script:SetAttribute(k, v) end
end
for k, v in pairs({HpTdmEnabled = true, HpTdmLimit = 30, HpTdmClock = 600}) do -- v1.12
	if script:GetAttribute(k) == nil then script:SetAttribute(k, v) end
end
if script:GetAttribute("HpMinPlayers") == nil then script:SetAttribute("HpMinPlayers", 1) end
if script:GetAttribute("HardpointPracticeEnabled") == nil then script:SetAttribute("HardpointPracticeEnabled", true) end -- v1.1
script:SetAttribute("HpTicks", 0)
-- v1.5: awards switch + numbers (see the header)
if script:GetAttribute("HardpointAwardsEnabled") == nil then script:SetAttribute("HardpointAwardsEnabled", true) end
if script:GetAttribute("HpXpPracticeMul") == nil then script:SetAttribute("HpXpPracticeMul", 0.5) end -- v1.7 (was 0.1)
for k, v in pairs({HpXpKill = 50, HpXpPerSec = 1, HpXpWin = 100, HpXpDraw = 50, HpXpMvp = 50, HpXpSvp = 25, HpXpPracticeMul = 0.1,
	HpMvpKillPts = 100, HpMvpSecPts = 10}) do
	if script:GetAttribute(k) == nil then script:SetAttribute(k, v) end
end
script:SetAttribute("HpAwardsCount", script:GetAttribute("HpAwardsCount") or 0)
-- v1.9: victory titles (see the header)
for k, v in pairs({HardpointTitlesEnabled = true, HpTitleMax = 4, HpTitleGap = 0.3, HpTitleBannerSec = 2, HpTitleBoardSec = 7}) do
	if script:GetAttribute(k) == nil then script:SetAttribute(k, v) end
end
script:SetAttribute("HpTitlesCount", script:GetAttribute("HpTitlesCount") or 0)

local arcade = ServerStorage:WaitForChild("DinoArcade")
local ModeRules = require(arcade:WaitForChild("ModeRules"))
local rulesModule = arcade:WaitForChild("HardpointRules")
local H = require(rulesModule)
local MODE = ModeRules.currentMode()

-- client copy of the rules
local shared = ReplicatedStorage:FindFirstChild("HardpointShared")
if not shared then
	shared = Instance.new("Folder")
	shared.Name = "HardpointShared"
	shared.Parent = ReplicatedStorage
end
local oldCopy = shared:FindFirstChild("HardpointRules")
if oldCopy then oldCopy:Destroy() end
rulesModule:Clone().Parent = shared

local stateFolder = ReplicatedStorage:FindFirstChild("Hardpoint")
if not stateFolder then
	stateFolder = Instance.new("Folder")
	stateFolder.Name = "Hardpoint"
	stateFolder.Parent = ReplicatedStorage
end
local function set(k, v)
	if stateFolder:GetAttribute(k) ~= v then stateFolder:SetAttribute(k, v) end
end
local function setLive(v)
	set("HpLive", v)
	if ReplicatedStorage:GetAttribute("HardpointLive") ~= v then ReplicatedStorage:SetAttribute("HardpointLive", v) end
end
setLive(false)

local function now() return workspace:GetServerTimeNow() end

-- v1.6 (Kepu 2026-11-12 15:48): the holding team scores 1 a second per teammate on the point when uncontested
--   (HardpointRules 1.3 stepCount with nA / nB). Switch: script attribute HpScorePerMateEnabled (default true, read per tick;
--   false = 1.5, 1 a second).
-- v1.1: the practice match in the Sandbox
local PRACTICE = false
do
	local ps = game:GetService("ServerScriptService"):FindFirstChild("PracticeServer")
	PRACTICE = MODE == "sandbox" and script:GetAttribute("HardpointPracticeEnabled") ~= false and ps ~= nil and ps:IsA("BaseScript")
		and ps.Enabled and ps:GetAttribute("PracticeEnabled") ~= false
end

if script:GetAttribute("HardpointHubEnabled") == nil then script:SetAttribute("HardpointHubEnabled", true) end -- v1.4
if MODE == "sandbox" and script:GetAttribute("HardpointHubEnabled") ~= false and ModeRules.serverKind
	and ModeRules.serverKind() == "hub" then -- v1.4
	script:SetAttribute("HardpointState", "hub")
	return
end
if MODE ~= "arena" and not PRACTICE then -- v1.1: + not PRACTICE
	script:SetAttribute("HardpointState", "sandbox")
	return
end

-- ---------- points ----------
local island = workspace:WaitForChild("DinoIsland", 30)
local groundF = island and island:FindFirstChild("Ground")
local stepsF = island and island:FindFirstChild("MountainSteps")
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances = {groundF, stepsF}
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Include
do
	local block = {}
	for _, n in ipairs({"Trees", "Rocks", "EdgeWalls"}) do
		local f = island and island:FindFirstChild(n)
		if f then table.insert(block, f) end
	end
	op.FilterDescendantsInstances = block
end
local WATER = {Water = true, LakeWater = true, Seabed = true, Shallows = true}

local POINTS = {}
local LAYOUT, LAYOUT_KEY = H.LAYOUT_B, "B" -- v1.14
if H.layoutFor then
	LAYOUT, LAYOUT_KEY = H.layoutFor(island and island:GetAttribute("IslandVersion"), not (island and island:GetAttribute("HardpointLayoutAuto") == false))
end
script:SetAttribute("HardpointLayout", LAYOUT_KEY)
for i, p in ipairs(LAYOUT) do
	local hit = workspace:Raycast(Vector3.new(p.x, 900, p.z), Vector3.new(0, -1200, 0), rp)
	POINTS[i] = {name = p.name, centre = Vector3.new(p.x, hit and hit.Position.Y or 0, p.z)}
end
do
	local list = {}
	for _, p in ipairs(POINTS) do
		table.insert(list, {name = p.name, x = p.centre.X, y = math.floor(p.centre.Y * 10 + 0.5) / 10, z = p.centre.Z})
	end
	set("HpPoints", HttpService:JSONEncode(list))
end

local function groundOk(v)
	local hit = workspace:Raycast(Vector3.new(v.X, 900, v.Z), Vector3.new(0, -1200, 0), rp)
	if not hit or WATER[hit.Instance.Name] or hit.Position.Y < 0 or hit.Normal.Y <= 0.9 then return nil end
	if #workspace:GetPartBoundsInBox(CFrame.new(hit.Position + Vector3.new(0, 12, 0)), Vector3.new(36, 22, 36), op) > 0 then return nil end
	return hit.Position
end
local RINGS = {}
for i, p in ipairs(POINTS) do
	RINGS[i] = H.ringSpots(p.centre, groundOk)
end
script:SetAttribute("HpRingSpots", (function() local s = {} for i, r in ipairs(RINGS) do s[i] = tostring(#r) end return table.concat(s, ",") end)())
-- v1.2: the 420–600 bands (see the header)
if script:GetAttribute("HardpointScoredSpawnsEnabled") == nil then script:SetAttribute("HardpointScoredSpawnsEnabled", true) end
local BANDS = {}
for i, p in ipairs(POINTS) do
	BANDS[i] = H.bandSpots and H.bandSpots(p.centre, groundOk) or {}
end
script:SetAttribute("HpBandSpots", (function() local s = {} for i, r in ipairs(BANDS) do s[i] = tostring(#r) end return table.concat(s, ",") end)())
script:SetAttribute("HpSpawnCount", 0)
-- v1.3: band 2 + run lengths (see the header)
if script:GetAttribute("HardpointFarSpawnsEnabled") == nil then script:SetAttribute("HardpointFarSpawnsEnabled", true) end
if script:GetAttribute("HardpointRunOpeningEnabled") == nil then script:SetAttribute("HardpointRunOpeningEnabled", true) end
if script:GetAttribute("HpRunAgentRadius") == nil then script:SetAttribute("HpRunAgentRadius", 4) end
if script:GetAttribute("HpRunAgentHeight") == nil then script:SetAttribute("HpRunAgentHeight", 10) end
local BANDS2 = {}
for i, p in ipairs(POINTS) do
	BANDS2[i] = (H.BAND2_RADII and H.bandSpots(p.centre, groundOk, H.BAND2_RADII, H.BAND2_EXTRA_RADII)) or {}
end
script:SetAttribute("HpBandSpots2", (function() local s = {} for i, r in ipairs(BANDS2) do s[i] = tostring(#r) end return table.concat(s, ",") end)())
local RUNS = {} -- [band table] = {done = bool, [spot] = studs}
task.spawn(function()
	local PathfindingService = game:GetService("PathfindingService")
	local path = PathfindingService:CreatePath({
		AgentRadius = tonumber(script:GetAttribute("HpRunAgentRadius")) or 4,
		AgentHeight = tonumber(script:GetAttribute("HpRunAgentHeight")) or 10,
		AgentCanJump = true,
		WaypointSpacing = 8,
	})
	local diag = ""
	for _, band in ipairs({BANDS2[1] or {}, BANDS[1] or {}}) do
		local r = {done = false}
		RUNS[band] = r
		local okN, tried = 0, 0
		local goal = POINTS[1] and POINTS[1].centre
		for _, spot in ipairs(band) do
			tried += 1
			if goal then
				local ok = pcall(function() path:ComputeAsync(spot + Vector3.new(0, 3, 0), goal) end)
				if ok and path.Status == Enum.PathStatus.Success then
					local wps = path:GetWaypoints()
					local len = 0
					for k = 2, #wps do len += (wps[k].Position - wps[k - 1].Position).Magnitude end
					if #wps >= 2 then r[spot] = len okN += 1 end
				end
			end
			if tried % 8 == 0 then
				script:SetAttribute("HpRunPaths", diag .. ("%d ok / %d of %d"):format(okN, tried, #band))
				task.wait()
			end
		end
		r.done = true
		diag ..= ("%d ok / %d of %d"):format(okN, tried, #band)
		script:SetAttribute("HpRunPaths", diag)
		diag ..= " | 1.2 "
	end
end)

-- ---------- teams ----------
local testModels = {} -- [model] = true (hook-tagged dummies)
local botModels = {} -- v1.1: [model] = true (practice bots)

local function teamCounts()
	local a, b = 0, 0
	for _, pl in ipairs(Players:GetPlayers()) do
		local t = pl:GetAttribute("HardpointTeam")
		if t == "A" then a += 1 elseif t == "B" then b += 1 end
	end
	return a, b
end

local match -- {startAt, state, phase, winner, resultsEndAt}

local function squadTeamOf(player)
	local id = player:GetAttribute("SquadId")
	if type(id) ~= "string" or id == "" then return nil end
	for _, pl in ipairs(Players:GetPlayers()) do
		if pl ~= player and pl:GetAttribute("SquadId") == id then
			local t = pl:GetAttribute("HardpointTeam")
			if t == "A" or t == "B" then return t end
		end
	end
	return nil
end

local function giveTeam(player)
	if PRACTICE then return end -- v1.1: PracticeServer owns the teams
	if player:GetAttribute("HardpointTeam") == "A" or player:GetAttribute("HardpointTeam") == "B" then return end
	local a, b = teamCounts()
	local s = match and match.state or H.newState()
	player:SetAttribute("HardpointTeam", H.pickTeam(a, b, s.scoreA, s.scoreB, squadTeamOf(player)))
end

local function rebalance()
	if PRACTICE then return end -- v1.1
	local groups, members = {}, {}
	for _, pl in ipairs(Players:GetPlayers()) do
		if pl:GetAttribute("InMenu") ~= true then
			local id = pl:GetAttribute("SquadId")
			id = (type(id) == "string" and id ~= "") and ("squad:" .. id) or ("solo:" .. pl.UserId)
			if not members[id] then
				members[id] = {}
				table.insert(groups, {id = id, n = 0})
			end
			table.insert(members[id], pl)
		else
			pl:SetAttribute("HardpointTeam", nil)
		end
	end
	for _, g in ipairs(groups) do
		g.n = #members[g.id]
		table.sort(members[g.id], function(x, y) return x.UserId < y.UserId end)
	end
	local split = H.assignGroups(groups)
	for _, g in ipairs(groups) do
		local s = split[g.id]
		for k, pl in ipairs(members[g.id]) do
			pl:SetAttribute("HardpointTeam", k <= s.A and "A" or "B")
		end
	end
end

local function clearTeams()
	for _, pl in ipairs(Players:GetPlayers()) do pl:SetAttribute("HardpointTeam", nil) end
end

-- ---------- occupancy ----------
local function alive(model)
	local hum = model:FindFirstChildOfClass("Humanoid")
	if hum then return hum.Health > 0 end
	local dh = model:GetAttribute("DummyHealth")
	return dh == nil or dh > 0
end

local function rootOf(model)
	return model:FindFirstChild("HumanoidRootPart") or (model:IsA("Model") and model.PrimaryPart) or nil
end

-- every counted dino: {team, pos}
local function counted()
	local list = {}
	for _, pl in ipairs(Players:GetPlayers()) do
		local t = pl:GetAttribute("HardpointTeam")
		local c = pl.Character
		local r = c and rootOf(c)
		if (t == "A" or t == "B") and r and pl:GetAttribute("InMenu") ~= true and alive(c) then
			table.insert(list, {team = t, pos = r.Position, player = pl})
		end
	end
	for m in pairs(testModels) do
		local t = m:GetAttribute("HardpointTestTeam")
		local r = m.Parent and rootOf(m)
		if (t == "A" or t == "B") and r and alive(m) then table.insert(list, {team = t, pos = r.Position}) end
	end
	for m in pairs(botModels) do -- v1.1
		local t = m:GetAttribute("HardpointBotTeam")
		local r = m.Parent and rootOf(m)
		if (t == "A" or t == "B") and r and alive(m) then table.insert(list, {team = t, pos = r.Position, model = m}) end
	end
	return list
end

-- ---------- spawn pick ----------
local pickFn = script:FindFirstChild("HardpointPickSpawn")
if not pickFn then
	pickFn = Instance.new("BindableFunction")
	pickFn.Name = "HardpointPickSpawn"
	pickFn.Parent = script
end

local function currentIndex()
	if not match or match.phase == "results" then return nil end
	return H.phaseAt(now() - match.startAt, #POINTS).index
end

pickFn.OnInvoke = function(player)
	if stateFolder:GetAttribute("HpLive") ~= true or typeof(player) ~= "Instance" then return nil end
	local team = player:GetAttribute("HardpointTeam")
	if not player:IsA("Player") then team = player:GetAttribute("HardpointBotTeam") end -- v1.1: a bot model
	local idx = currentIndex()
	if (team ~= "A" and team ~= "B") or not idx then return nil end
	local enemies, mates = {}, {}
	for _, d in ipairs(counted()) do
		if d.player ~= player and d.model ~= player then -- v1.1: + a bot leaves itself out
			if d.team == team then table.insert(mates, d.pos) else table.insert(enemies, d.pos) end
		end
	end
	if match and match.mode == "ffa" then -- v1.13: everyone is an enemy
		for _, p in ipairs(mates) do table.insert(enemies, p) end
		mates = {}
	end
	-- v1.2: spawns v2 (see the header)
	local far = script:GetAttribute("HardpointFarSpawnsEnabled") ~= false and H.SIGHT_MAX2 ~= nil and #(BANDS2[idx] or {}) > 0 -- v1.3
	local useBands = far and BANDS2 or BANDS
	local sightMax = far and H.SIGHT_MAX2 or H.SIGHT_MAX
	if script:GetAttribute("HardpointScoredSpawnsEnabled") ~= false and H.pickScored and #(useBands[idx] or {}) > 0 then
		local function spawned(spot, how)
			script:SetAttribute("HpSpawnLast", far and (how .. " far") or how) -- v1.3: " far"
			script:SetAttribute("HpSpawnCount", (script:GetAttribute("HpSpawnCount") or 0) + 1)
			local keep = {}
			for _, k in ipairs(match.taken or {}) do if os.clock() - k.at < 3 then table.insert(keep, k) end end
			table.insert(keep, {spot = spot, at = os.clock()})
			match.taken = keep
			return spot, POINTS[idx].centre
		end
		-- sight rays leave every dino out
		local sp = RaycastParams.new()
		sp.FilterType = Enum.RaycastFilterType.Exclude
		local ex = {}
		for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ex, pl.Character) end end
		local botsF = island and island:FindFirstChild("Bots")
		if botsF then table.insert(ex, botsF) end
		for m in pairs(testModels) do table.insert(ex, m) end
		sp.FilterDescendantsInstances = ex
		sp.IgnoreWater = true
		local UP = Vector3.new(0, 6, 0)
		local function clear(a, b) return workspace:Raycast(a + UP, (b + UP) - (a + UP), sp) == nil end
		local ph = H.phaseAt(now() - match.startAt, #POINTS)
		if ph.warmup then
			if match.opening == nil then
				-- v1.3: start sides by run length first (see the header)
				local band1 = useBands[1]
				local runs = RUNS[band1]
				local a, b
				if script:GetAttribute("HardpointRunOpeningEnabled") ~= false and H.pickOpeningByRun and runs and runs.done then
					a, b = H.pickOpeningByRun(band1, function(x, y) return clear(x, y) end, function(s) return runs[s] end,
						far and H.OPEN_MIN_APART2 or H.OPEN_MIN_APART)
					if a then
						script:SetAttribute("HpOpening", ("A %d,%d run %d | B %d,%d run %d"):format(a.X, a.Z, runs[a], b.X, b.Z, runs[b]))
					end
				end
				if not a then
					a, b = H.pickOpening(band1, POINTS[1].centre, function(x, y) return clear(x, y) end)
					script:SetAttribute("HpOpening", a and ("flat A %d,%d | B %d,%d"):format(a.X, a.Z, b.X, b.Z) or "none")
				end
				match.opening = a and {A = a, B = b, band = band1} or false
			end
			if match.opening then
				local t = os.clock()
				local spot = H.pickNear(match.opening.band or BANDS[1], match.opening[team], function(s)
					for _, k in ipairs(match.taken or {}) do
						if k.spot == s and t - k.at < 3 then return true end
					end
					return false
				end)
				if spot then return spawned(spot, "open " .. team) end
			end
		end
		local seenMap = {}
		local spot, score = H.pickScored(useBands[idx], enemies, mates, function(s) -- v1.3: useBands / sightMax
			for _, e in ipairs(enemies) do
				local dx, dz = e.X - s.X, e.Z - s.Z
				if dx * dx + dz * dz <= sightMax * sightMax and clear(e, s) then seenMap[s] = true return true end
			end
			return false
		end)
		if spot then
			return spawned(spot, ("scored %d seen=%s"):format(math.floor(score + 0.5), tostring(seenMap[spot] == true)))
		end
	end
	local spot = H.pickSpawn(RINGS[idx], enemies, mates)
	if not spot then
		script:SetAttribute("HpSpawnLast", "none") -- v1.2
		return nil
	end
	script:SetAttribute("HpSpawnLast", "ring") -- v1.2
	return spot, POINTS[idx].centre
end

-- ---------- v1.1: scoreboard ----------
-- v1.11: filler bot personas on the board (see the header)
local function personaOf(id)
	if script:GetAttribute("HpPersonaEnabled") == false or type(id) ~= "string" or id:sub(1, 1) ~= "b" then return nil end
	local island = workspace:FindFirstChild("DinoIsland")
	local f = island and island:FindFirstChild("Bots")
	local m = f and f:FindFirstChild(id:sub(2))
	return (m and m:GetAttribute("FillerPersona") == true) and true or nil
end
local board = {} -- [id] = {id, name, team, species, bot, k, d, pt}
local boardDirty, boardAt = false, 0
local function boardRow(id, name, team, species, isBot)
	local r = board[id]
	if not r then
		r = {id = id, name = name, team = team, species = species, bot = isBot == true, k = 0, d = 0, pt = 0, heal = 0, ab = 0} -- v1.9: + heal, ab
		board[id] = r
	end
	r.name, r.team = name or r.name, team or r.team
	if r.bot and not r.p then r.p = personaOf(id) end -- v1.11
	if species then r.species = species end
	boardDirty = true
	return r
end
local function publishBoard(force)
	if not boardDirty and not force then return end
	if not force and os.clock() - boardAt < 0.5 then return end
	boardAt, boardDirty = os.clock(), false
	local list = {}
	for _, r in pairs(board) do
		table.insert(list, {id = r.id, name = r.name, team = r.team, species = r.species, bot = r.bot, k = r.k, d = r.d,
			pt = math.floor(r.pt + 0.5), pk = r.pk or 0, heal = math.floor((r.heal or 0) + 0.5), ab = r.ab or 0, p = r.p}) -- v1.5: + pk; v1.9: + heal, ab; v1.11: + p
	end
	table.sort(list, function(x, y) if x.k ~= y.k then return x.k > y.k end return x.name < y.name end)
	set("HpBoard", HttpService:JSONEncode(list))
end
local function idOf(d)
	if d.player then return "u" .. d.player.UserId, d.player.DisplayName, d.player.Character and d.player.Character:GetAttribute("Species"), false end
	if d.model then return "b" .. d.model.Name, d.model:GetAttribute("DisplayName") or d.model.Name, d.model:GetAttribute("Species"), true end
	return nil
end

-- ---------- v1.9: victory titles (see the header) ----------
local VictoryTitles
do
	local m = arcade:FindFirstChild("VictoryTitles")
	if m then
		local ok, mod = pcall(require, m)
		if ok then VictoryTitles = mod end
	end
end
local function titleModelsFolder()
	local f = ReplicatedStorage:FindFirstChild("VictoryTitleModels")
	if not f then
		f = Instance.new("Folder")
		f.Name = "VictoryTitleModels"
		f.Parent = ReplicatedStorage
	end
	return f
end
local function clearTitles()
	set("HpTitles", "")
	set("HpTitlesLen", 0)
	set("HpResultsLen", H.RESULTS)
	titleModelsFolder():ClearAllChildren()
end
local function cleanCopy(copy)
	for _, d in ipairs(copy:GetDescendants()) do
		if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("BillboardGui") or d:IsA("ProximityPrompt") or d:IsA("ForceField") then
			d:Destroy()
		end
	end
	return copy
end
local function titleModel(id, species)
	local uid = tonumber(string.match(id, "^u(%d+)$") or "")
	local src
	if uid then
		local pl = Players:GetPlayerByUserId(uid)
		local chr = pl and pl.Character
		local hum = chr and chr:FindFirstChildOfClass("Humanoid")
		if chr and hum and hum.Health > 0 and chr:FindFirstChild("HumanoidRootPart") then src = chr end
	else
		local name = string.match(id, "^b(.+)$")
		for m in pairs(botModels) do
			if name and m.Name == name and m.Parent and m:FindFirstChild("HumanoidRootPart") then src = m end
		end
	end
	if src then
		local was = src.Archivable
		src.Archivable = true
		local ok, copy = pcall(function() return src:Clone() end)
		src.Archivable = was
		if ok and copy then return cleanCopy(copy) end
	end
	-- fallback: the bare dino from its model data
	local ok, copy = pcall(function()
		local Builder = require(arcade:WaitForChild("DinoModelBuilder"))
		local data = require(arcade:WaitForChild("Models"):WaitForChild(tostring(species) .. "ModelData"))
		local m = Builder.build(data, {name = id})
		if species ~= "TRex" then m:ScaleTo(2) end
		return m
	end)
	return ok and copy and cleanCopy(copy) or nil
end
-- returns the extra results seconds the show needs
local function titlesAtResults(m)
	clearTitles()
	if script:GetAttribute("HardpointTitlesEnabled") == false then script:SetAttribute("HpTitlesLast", "off") return 0 end
	if not VictoryTitles then script:SetAttribute("HpTitlesLast", "noModule") return 0 end
	if m.mode == "ffa" and script:GetAttribute("HpFfaTitlesEnabled") == false then script:SetAttribute("HpTitlesLast", "ffaOff") return 0 end -- v1.13
	if m.winner ~= "A" and m.winner ~= "B" then script:SetAttribute("HpTitlesLast", "draw") return 0 end
	local rows = {}
	for _, r in pairs(board) do
		table.insert(rows, {id = r.id, team = r.team, bot = r.bot, k = r.k, d = r.d, pt = r.pt, heal = r.heal or 0, ab = r.ab or 0})
	end
	if m.mode == "ffa" then -- v1.13: the top 3 are seat "A" (the winner), the rest "B"
		for _, x in ipairs(rows) do x.team = (m.topSet and m.topSet[x.id]) and "A" or "B" end
	end
	local zeroRows = {} -- v1.10: winners with no board row yet
	if script:GetAttribute("HpTitlesAllWinnersEnabled") ~= false then
		for _, d in ipairs(counted()) do
			local id, name, species, isBot = idOf(d)
			if id and d.team == m.winner and not board[id] and not zeroRows[id] then
				zeroRows[id] = {id = id, name = name, team = d.team, species = species, bot = isBot == true, k = 0, d = 0, pt = 0, heal = 0, ab = 0}
				table.insert(rows, {id = id, team = d.team, bot = isBot == true, k = 0, d = 0, pt = 0, heal = 0, ab = 0})
			end
		end
	end
	local picks = VictoryTitles.assign(rows, m.winner, {max = script:GetAttribute("HpTitleMax")})
	local folder, list, total, diag = titleModelsFolder(), {}, 0, {}
	local gap = tonumber(script:GetAttribute("HpTitleGap")) or 0.3
	for _, p in ipairs(picks) do
		local r = board[p.id] or zeroRows[p.id] -- v1.10: + zeroRows
		local model = r and titleModel(p.id, r.species)
		if model then
			model.Name = p.id
			model:SetAttribute("Species", r.species)
			model:SetAttribute("Title", p.title)
			model.Parent = folder
			local len = (VictoryTitles.LEN[p.title] or 5.5) + gap
			total += len
			table.insert(list, {id = p.id, name = r.name, species = r.species, title = p.title, stat = p.stat, len = len})
			table.insert(diag, p.id .. ":" .. p.title)
		end
	end
	script:SetAttribute("HpTitlesLast", ("n %d %s"):format(#list, table.concat(diag, " ")))
	script:SetAttribute("HpTitlesCount", (script:GetAttribute("HpTitlesCount") or 0) + 1)
	if #list == 0 then return 0 end
	local need = (tonumber(script:GetAttribute("HpTitleBannerSec")) or 2) + total + (tonumber(script:GetAttribute("HpTitleBoardSec")) or 7)
	local extra = math.max(0, need - H.RESULTS)
	set("HpTitlesLen", total)
	set("HpResultsLen", H.RESULTS + extra)
	m.titleList = list
	return extra
end

-- ---------- the match ----------
local FFA = {} -- v1.13: Free for All (see the header)
function FFA.limit() return tonumber(script:GetAttribute("HpFfaLimit")) or 20 end
function FFA.places()
	for _, d in ipairs(counted()) do -- every dino in the match is placed (0 / 0 until it kills or dies)
		local id, name, species, isBot = idOf(d)
		if id and not board[id] then boardRow(id, name, d.team, species, isBot) end
	end
	local list = {}
	for _, r in pairs(board) do table.insert(list, r) end
	table.sort(list, function(x, y)
		if x.k ~= y.k then return x.k > y.k end
		if x.d ~= y.d then return x.d < y.d end
		if tostring(x.name) ~= tostring(y.name) then return tostring(x.name) < tostring(y.name) end
		return tostring(x.id) < tostring(y.id)
	end)
	return list
end
function FFA.publish(list)
	local ids = {}
	for i, r in ipairs(list) do ids[i] = r.id end
	set("HpFfaPlaces", HttpService:JSONEncode(ids))
end
function FFA.flag()
	local on = match ~= nil and match.mode == "ffa"
	if ReplicatedStorage:GetAttribute("HardpointFFA") ~= on then ReplicatedStorage:SetAttribute("HardpointFFA", on) end
end
local nextMode = nil -- v1.12: the mode the next match plays ("tdm" / "hardpoint"; nil = hardpoint)
local function newMatch()
	match = {startAt = now(), state = H.newState(), phase = "warmup", winner = nil, resultsEndAt = nil, acc = 0}
	match.mode = nextMode == "tdm" and "tdm" or "hardpoint" -- v1.12
	if nextMode == "ffa" then -- v1.13
		match.mode = "ffa"
		match.state.clock = tonumber(script:GetAttribute("HpFfaClock")) or 600
		match.opening = false -- no team opening spots: everyone spawns away from everyone
	end
	set("HpFfaLimit", FFA.limit())
	set("HpFfaPlaces", "")
	FFA.flag()
	if match.mode == "tdm" then match.state.clock = tonumber(script:GetAttribute("HpTdmClock")) or 600 end
	set("HpMode", match.mode)
	set("HpTdmLimit", tonumber(script:GetAttribute("HpTdmLimit")) or 30)
	script:SetAttribute("HpModeLast", match.mode)
	board = {} -- v1.1
	publishBoard(true)
	rebalance()
	set("HpMatchStartAt", match.startAt)
	set("HpWinner", "")
	set("HpResultsEndAt", 0)
	set("HpAwards", "") -- v1.5
	clearTitles() -- v1.9
end

-- ---------- v1.5: awards (see the header) ----------
local MatchAwards
do
	local m = arcade:FindFirstChild("MatchAwards")
	if m then
		local ok, mod = pcall(require, m)
		if ok then MatchAwards = mod end
	end
end
local function awardsCfg()
	local function n(k, dflt) local v = script:GetAttribute(k) return type(v) == "number" and v or dflt end
	return {kill = n("HpXpKill", 50), sec = n("HpXpPerSec", 1), win = n("HpXpWin", 100), draw = n("HpXpDraw", 50),
		mvp = n("HpXpMvp", 50), svp = n("HpXpSvp", 25), practiceMul = n("HpXpPracticeMul", 0.1), mvpKill = n("HpMvpKillPts", 100),
		mvpSec = n("HpMvpSecPts", 10)}
end
local function award(m)
	if not m or m.awarded then return end
	m.awarded = true
	if script:GetAttribute("HardpointAwardsEnabled") == false then
		script:SetAttribute("HpAwardsLast", "off")
		return
	end
	if not MatchAwards then
		script:SetAttribute("HpAwardsLast", "noModule")
		return
	end
	local rows = {}
	for _, r in pairs(board) do
		table.insert(rows, {id = r.id, team = r.team, bot = r.bot, k = r.k, d = r.d, pt = r.pt, pk = r.pk or 0, p = r.p}) -- v1.11: + p
	end
	if m.mode == "ffa" then -- v1.13: the top 3 get the win XP (seat "A" = the winner), the rest "B"
		for _, x in ipairs(rows) do x.team = (m.topSet and m.topSet[x.id]) and "A" or "B" end
	end
	local res = MatchAwards.compute(rows, m.winner, PRACTICE, awardsCfg())
	task.spawn(function()
		local grantFn = game:GetService("ServerScriptService"):FindFirstChild("SkillServer")
		grantFn = grantFn and grantFn:FindFirstChild("SkillGrantXp")
		local out, nRows, nGranted = {}, 0, 0
		for id, l in pairs(res.rows) do
			nRows += 1
			local row = {kill = l.kill, point = l.point, win = l.win, mvp = l.mvp, svp = l.svp, total = l.total, granted = "none",
				lvB = 0, inB = 0, nxB = 0, lvA = 0, inA = 0, nxA = 0}
			local uid = tonumber(string.match(id, "^u(%d+)$") or "")
			local pl = uid and Players:GetPlayerByUserId(uid)
			if not pl then
				row.granted = "left"
			elseif l.total > 0 and grantFn then
				local ok, why, b, a = pcall(function() return grantFn:Invoke(pl, l.total, "match") end)
				row.granted = ok and tostring(why) or "error"
				if ok and why == "ok" and type(b) == "table" and type(a) == "table" then
					nGranted += 1
					row.lvB, row.inB, row.nxB = b.level or 0, b.into or 0, b.next or 0
					row.lvA, row.inA, row.nxA = a.level or 0, a.into or 0, a.next or 0
				end
			elseif not grantFn then
				row.granted = "noGrant"
			end
			out[id] = row
		end
		if match ~= m then return end -- a new match started meanwhile
		set("HpAwards", HttpService:JSONEncode({mvp = res.mvp, svp = res.svp, practice = PRACTICE == true, winner = m.winner,
			rows = out}))
		script:SetAttribute("HpAwardsLast", ("mvp %s svp %s rows %d granted %d"):format(res.mvp, res.svp, nRows, nGranted))
		script:SetAttribute("HpAwardsCount", (script:GetAttribute("HpAwardsCount") or 0) + 1)
	end)
end

local function playingCount()
	local n = 0
	for _, pl in ipairs(Players:GetPlayers()) do
		if pl:GetAttribute("InMenu") ~= true and pl.Character then n += 1 end
	end
	return n
end

local function publish()
	FFA.flag() -- v1.13
	local a, b = teamCounts()
	set("HpCountA", a)
	set("HpCountB", b)
	publishBoard(false) -- v1.1
	if not match then
		set("HpPhase", PRACTICE and "lobby" or "waiting") -- v1.1: "lobby" in practice
		return
	end
	local s = match.state
	set("HpScoreA", s.scoreA)
	set("HpScoreB", s.scoreB)
	set("HpClock", math.ceil(s.clock - 1e-6))
	if match.phase == "results" then
		set("HpPhase", "results")
		set("HpOcc", "N")
		return
	end
	local ph = H.phaseAt(now() - match.startAt, #POINTS)
	set("HpPhase", ph.warmup and "warmup" or "live")
	set("HpIndex", ph.index)
	set("HpNextIndex", ph.nextIndex)
	set("HpShowNext", ph.showNext)
	set("HpPointEndsAt", (ph.warmup and now() < match.startAt) and (match.startAt + H.FIRST) or (now() + ph.remaining)) -- v1.8: the lead counts too
end

local practiceEnded = script:FindFirstChild("HardpointPracticeEnded") -- v1.1
if not practiceEnded then
	practiceEnded = Instance.new("BindableEvent")
	practiceEnded.Name = "HardpointPracticeEnded"
	practiceEnded.Parent = script
end

local ticks = 0
local function tick()
	if not match then
		if not PRACTICE and playingCount() >= (tonumber(script:GetAttribute("HpMinPlayers")) or 1) then newMatch() end -- v1.1: + not PRACTICE
		publish()
		return
	end
	if match.phase == "results" then
		if now() >= match.resultsEndAt then
			if PRACTICE then -- v1.1: back to the lobby
				local w = match.winner
				match = nil
				set("HpAwards", "") -- v1.5
				clearTitles() -- v1.9
				publish()
				practiceEnded:Fire(w)
				return
			end
			newMatch()
		end
		publish()
		return
	end
	local ph = H.phaseAt(now() - match.startAt, #POINTS)
	if ph.warmup then
		match.phase = "warmup"
		set("HpOcc", "N")
		set("HpClockPaused", false)
		publish()
		return
	end
	match.phase = "live"
	if match.mode == "ffa" then -- v1.13: Free for All (see the header)
		match.state.clock = math.max(0, match.state.clock - H.TICK)
		set("HpOcc", "N")
		set("HpClockPaused", false)
		local list = FFA.places()
		FFA.publish(list)
		match.state.scoreA = list[1] and list[1].k or 0
		match.state.scoreB = list[2] and list[2].k or 0
		if (list[1] and list[1].k >= FFA.limit()) or match.state.clock <= 0 then
			local topN = tonumber(script:GetAttribute("HpFfaTopWin")) or 3
			match.topSet = {}
			for i, r in ipairs(list) do if i <= topN then match.topSet[r.id] = true end end
			match.phase = "results"
			match.winner = "A" -- the top 3 (seat "A" for titles / awards)
			local extra = titlesAtResults(match)
			match.resultsEndAt = now() + H.RESULTS + extra
			set("HpWinner", "ffa")
			set("HpResultsEndAt", match.resultsEndAt)
			if match.titleList then set("HpTitles", HttpService:JSONEncode({key = match.resultsEndAt, list = match.titleList})) end
			award(match)
			script:SetAttribute("HpFfaLast", ("%s %d clock %d n %d"):format(list[1] and tostring(list[1].id) or "-",
				list[1] and list[1].k or 0, math.ceil(match.state.clock - 1e-6), #list))
		end
		ticks += 1
		if ticks % 20 == 0 then script:SetAttribute("HpTicks", ticks) end
		publish()
		return
	end
	if match.mode == "tdm" then -- v1.12: Team Deathmatch (see the header)
		match.state.clock = math.max(0, match.state.clock - H.TICK)
		set("HpOcc", "N")
		set("HpClockPaused", false)
		local s, lim = match.state, tonumber(script:GetAttribute("HpTdmLimit")) or 30
		if s.scoreA >= lim or s.scoreB >= lim or s.clock <= 0 then
			local w = (s.scoreA > s.scoreB) and "A" or ((s.scoreB > s.scoreA) and "B" or "draw")
			match.phase = "results"
			match.winner = w
			local extra = titlesAtResults(match)
			match.resultsEndAt = now() + H.RESULTS + extra
			set("HpWinner", w)
			set("HpResultsEndAt", match.resultsEndAt)
			if match.titleList then set("HpTitles", HttpService:JSONEncode({key = match.resultsEndAt, list = match.titleList})) end
			award(match)
			script:SetAttribute("HpTdmLast", ("%s %d-%d clock %d"):format(w, s.scoreA, s.scoreB, math.ceil(s.clock - 1e-6)))
		end
		ticks += 1
		if ticks % 20 == 0 then script:SetAttribute("HpTicks", ticks) end
		publish()
		return
	end
	local centre = POINTS[ph.index].centre
	local nA, nB = 0, 0
	for _, d in ipairs(counted()) do
		if H.inPoint(d.pos, centre) then
			if d.team == "A" then nA += 1 else nB += 1 end
			local id, name, species, isBot = idOf(d) -- v1.1: seconds on the point
			if id then
				local r = boardRow(id, name, d.team, species, isBot)
				r.pt += H.TICK
			end
		end
	end
	local occ = H.occupancy(nA, nB)
	if H.stepCount and script:GetAttribute("HpScorePerMateEnabled") ~= false then -- v1.6
		match.state = H.stepCount(match.state, occ, nA, nB, H.TICK)
	else
		match.state = H.step(match.state, occ, H.TICK)
	end
	set("HpOcc", occ)
	set("HpClockPaused", occ ~= "N")
	local w = H.winner(match.state)
	if w then
		match.phase = "results"
		match.winner = w
		local extra = titlesAtResults(match) -- v1.9
		match.resultsEndAt = now() + H.RESULTS + extra
		set("HpWinner", w)
		set("HpResultsEndAt", match.resultsEndAt)
		if match.titleList then set("HpTitles", HttpService:JSONEncode({key = match.resultsEndAt, list = match.titleList})) end -- v1.9
		award(match) -- v1.5
	end
	ticks += 1
	if ticks % 20 == 0 then script:SetAttribute("HpTicks", ticks) end
	publish()
end

-- ---------- players ----------
local function onPlayer(player)
	player:GetAttributeChangedSignal("InMenu"):Connect(function()
		if stateFolder:GetAttribute("HpLive") == true and player:GetAttribute("InMenu") == false then giveTeam(player) end
	end)
	if stateFolder:GetAttribute("HpLive") == true and player:GetAttribute("InMenu") == false then giveTeam(player) end
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(onPlayer, p) end

-- ---------- test hook ----------
local test = script:FindFirstChild("HardpointTest")
if not test then
	test = Instance.new("BindableFunction")
	test.Name = "HardpointTest"
	test.Parent = script
end
test.OnInvoke = function(action, a, b)
	if action == "team" then
		if typeof(a) ~= "Instance" then return "badArg" end
		a:SetAttribute("HardpointTestTeam", (b == "A" or b == "B") and b or nil)
		testModels[a] = (b == "A" or b == "B") or nil
		return "ok"
	elseif action == "skip" then
		if not match or match.phase == "results" then return "noMatch" end
		local ph = H.phaseAt(now() - match.startAt, #POINTS)
		match.startAt -= (ph.warmup and ph.remaining or ph.remaining)
		set("HpMatchStartAt", match.startAt)
		return "ok"
	elseif action == "start" then
		newMatch()
		return "ok"
	elseif action == "score" then
		if not match then return "noMatch" end
		match.state.scoreA, match.state.scoreB = tonumber(a) or 0, tonumber(b) or 0
		return "ok"
	elseif action == "clock" then
		if not match then return "noMatch" end
		match.state.clock = tonumber(a) or H.CLOCK
		return "ok"
	elseif action == "state" then
		local f = stateFolder
		return ("live %s phase %s P%s next P%s shown %s occ %s score %s-%s clock %s paused %s winner %s teams %s/%s"):format(
			tostring(f:GetAttribute("HpLive")), tostring(f:GetAttribute("HpPhase")), tostring(f:GetAttribute("HpIndex")),
			tostring(f:GetAttribute("HpNextIndex")), tostring(f:GetAttribute("HpShowNext")), tostring(f:GetAttribute("HpOcc")),
			tostring(f:GetAttribute("HpScoreA")), tostring(f:GetAttribute("HpScoreB")), tostring(f:GetAttribute("HpClock")),
			tostring(f:GetAttribute("HpClockPaused")), tostring(f:GetAttribute("HpWinner")), tostring(f:GetAttribute("HpCountA")),
			tostring(f:GetAttribute("HpCountB")))
	end
	return "badArg"
end

-- ---------- v1.1: practice hook ----------
local practiceFn = script:FindFirstChild("HardpointPractice")
if not practiceFn then
	practiceFn = Instance.new("BindableFunction")
	practiceFn.Name = "HardpointPractice"
	practiceFn.Parent = script
end
practiceFn.OnInvoke = function(action, a, b, c, d, e2, f, g)
	if action == "bot" then
		if typeof(a) ~= "Instance" or (b ~= "A" and b ~= "B") then return "badArg" end
		botModels[a] = true
		a:SetAttribute("HardpointBotTeam", b)
		a.AncestryChanged:Connect(function() if not a.Parent then botModels[a] = nil end end)
		return "ok"
	elseif action == "unbot" then
		if typeof(a) == "Instance" then botModels[a] = nil end
		return "ok"
	elseif action == "start" then
		if not PRACTICE then return "notPractice" end
		nextMode = (b == "tdm" and script:GetAttribute("HpTdmEnabled") ~= false) and "tdm" or "hardpoint" -- v1.12
		if b == "ffa" and script:GetAttribute("HpFfaEnabled") ~= false then nextMode = "ffa" end -- v1.13
		newMatch()
		if type(a) == "number" and a > 0 and script:GetAttribute("HpStartLeadEnabled") ~= false then -- v1.8: lead
			match.startAt = now() + math.min(a, tonumber(script:GetAttribute("HpLeadMax")) or 30)
			set("HpMatchStartAt", match.startAt)
		end
		return "ok"
	elseif action == "stop" then
		match = nil
		set("HpAwards", "") -- v1.5
		clearTitles() -- v1.9
		publish()
		return "ok"
	elseif action == "stat" then
		-- ("stat", id, name, team, species, isBot, field)
		if type(a) ~= "string" or (f ~= "k" and f ~= "d" and f ~= "pk" and f ~= "heal" and f ~= "ab") or not match then return "badArg" end -- v1.5: + "pk"; v1.9: + "heal", "ab"
		local r = boardRow(a, b, c, d, e2)
		if f == "k" and match.mode == "ffa" and (r.k or 0) >= FFA.limit() then return "ok" end -- v1.13: none past the limit
		local amt = 1
		if (f == "heal" or f == "ab") and type(g) == "number" and g == g and g > 0 then amt = g end -- v1.9
		r[f] = (r[f] or 0) + amt
		local lim = tonumber(script:GetAttribute("HpTdmLimit")) or 30
		if f == "k" and match.mode == "tdm" and match.phase ~= "results" and (c == "A" or c == "B") -- v1.12: a kill scores
			and match.state.scoreA < lim and match.state.scoreB < lim then -- (none past the limit; the tick ends the match)
			if c == "A" then match.state.scoreA += 1 else match.state.scoreB += 1 end
		end
		return "ok"
	end
	return "badArg"
end

-- ---------- run ----------
local running = false
local acc = 0
local conn
local function start()
	if running then return end
	running = true
	setLive(true)
	script:SetAttribute("HardpointState", PRACTICE and "practice" or "running") -- v1.1
	for _, pl in ipairs(Players:GetPlayers()) do
		if pl:GetAttribute("InMenu") == false then giveTeam(pl) end
	end
	conn = RunService.Heartbeat:Connect(function(dt)
		acc += dt
		while acc >= H.TICK do
			acc -= H.TICK
			tick()
		end
	end)
end
local function stop()
	if not running then return end
	running = false
	if conn then conn:Disconnect() conn = nil end
	match = nil
	setLive(false)
	set("HpAwards", "") -- v1.5
	clearTitles() -- v1.9
	set("HpPhase", "off")
	clearTeams()
	script:SetAttribute("HardpointState", "off")
end
local function apply()
	if script:GetAttribute("HardpointEnabled") ~= false then start() else stop() end
end
script:GetAttributeChangedSignal("HardpointEnabled"):Connect(apply)
apply()
