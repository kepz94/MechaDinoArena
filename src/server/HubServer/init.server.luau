-- HubServer v1.0 (Mecha Dino Arena) — the island hub: the portal islet, the safe area, islet spawns and portal trips (Script,
-- ServerScriptService; MDA-457, plan docs/plans/ISLAND_HUB_v1.0.md Task 6, ADR-011, mockup docs/mockups/island_portals_v0.1.html
-- layout "C · Portal Islet"). Kepu 2026-11-11: "when you spawn on the main island there will be portals that lead you to arena,
-- hard point v bots ... if you're squaded up and enter into a game mode your squad queues with you"; picks: PvP on outside,
-- the leader walks in and the whole squad goes, 3 s guard both ways, no hub bots, private bots match.
-- Rules and numbers: ServerStorage.DinoArcade.HubRules 1.0 (cloned to ReplicatedStorage.HubShared for clients). Trips:
--   child module HubTravel 1.0.
-- At start (every kind): ReplicatedStorage attributes ServerKind = ModeRules 1.2 serverKind() ("hub" / "practice" / "arena")
--   and HubOn = ModeRules.hubOn() (this script on). Kind "hub" with ServerStorage.PortalIslet present: a copy goes into
--   Workspace ("PortalIslet") and ReplicatedStorage HubLive = true (ModeRules 1.2 canAffect: players hurt players; SquadRules
--   1.3: a HubSafe character can't hurt or be hurt). Other kinds: HubState "notHub", nothing else (HubTravel still serves
--   ModeServer).
-- Safe area (every HubRules.POLL (0.2) s, each player's character): HubInZone = the HumanoidRootPart is inside a SafeZone part
--   of the islet (attribute HubSafeZone; HubZoneShape "cyl" / "box"), alive, not InMenu. Leaving the zone sets HubGuardUntil =
--   now + HubRules.GUARD (3). HubSafe = HubRules.protected(HubInZone, HubGuardUntil, now). Character attributes HubInZone,
--   HubGuardUntil, HubSafe (written when they change).
-- Islet spawns: InMenu turning false (PLAY) -> after PLACE_DELAY (0.15) s, and every new character while not InMenu (respawn,
--   dino swap, the first body after a trip) -> after RESPAWN_DELAY (0.3) s: the character stands on a HubSpawn marker (the one
--   farthest from other players; ties / alone -> the marker after the last one used), facing the portals, camera turned the
--   same way (character ShoulderCamLookAt, cleared 1 s later). A fresh body starts with HubGuardUntil cleared. Player
--   attributes HubSpawnIndex, HubSpawnAt.
-- Portals: a root inside a portal Trigger (attribute HubPortal "arena" / "bots") — on entering it:
--   * already in a trip -> nothing;
--   * HubRules.tripParty(player, the squad: SquadRules SquadId / members / leaderOf) -> nil "notLeader": player HubLastResult
--     "notLeader", HubLastLeader (the leader's name); else a trip: every listed player on this server gets HubTripMode (mode),
--     HubTripEndsAt (now + HubRules.TRIP_TIME (5)), HubTripLeader (the starter's name when in a squad, else ""), HubTripMembers
--     (names, comma list), HubTripState "count".
--   * cancel ("cancelled" for everyone in it): the starter's root leaves the trigger, the starter dies / opens the menu, its
--     SquadId changes, or it quits. A member whose SquadId changes or who quits is dropped (HubTripState ""); the rest go.
--   * at 0: HubTripState "saving" while HubTravel.saveWait waits, then "teleporting" and HubTravel.go(players, mode,
--     HubRules.tripData(mode, key, leader UserId, member UserIds, "hub")). Studio -> "studio"; errors -> "failed" (also on
--     TeleportService.TeleportInitFailed). HubLastResult = the same word. Trip attributes stay until the next trip.
-- Switch: script attribute HubEnabled (default true, read at start; false = today's Sandbox: ModeRules.hubOn() is false, so
--   the server is "practice"). Diagnostics: script HubServerVersion, HubState ("off" / "notHub" / "noIslet" / "on"), HubKind,
--   HubTrips, HubTripsFailed, HubPlaced.
-- Test hook (server-only BindableFunction HubTest): Invoke("trip", player, mode) starts a trip as if the player walked into
--   that portal (no "left the portal" cancel); Invoke("cancel", player); Invoke("state") -> a one-line summary.
-- v1.1 (Kepu 2026-11-11 18:48: "When you step in a portal in Fortnite it goes straight to the loading"): with HubRules 1.1
--   TRIP_TIME 0 a portal goes straight to "saving" / "teleporting" (no countdown). Once the countdown part is over the trip is
--   in its "go" phase: the cancel / drop rules above apply only during the countdown, and every traveller who is not in the
--   menu has its HumanoidRootPart anchored where it stands (so walking through the portal doesn't carry it away while the
--   loading screen is up). "studio" / "failed" / "cancelled", and a teleport that hasn't happened 20 s after it was sent,
--   un-anchor them again. Switch: script attribute HubAnchorTripEnabled (default true, read per trip; false = no anchoring).
-- v1.2 (Kepu 2026-11-11 19:02: the bots trip landed on a hub): ModeRules 1.3 decides the kind on live servers after the first
--   player's trip (so this script may start once the first player is in); ReplicatedStorage ServerKindWhy =
--   ModeRules.serverKindWhy() ("reservedId" / "tripBots" / "public" / ...), for checking a server in the live console.
-- v1.3 (Rift Gates, MDA-476, plan docs/plans/RIFT_GATES_v1.0.md T3): when a trip starts from a portal (not noPortal), the
--   portal model Workspace.PortalIslet.Portal_<mode> gets attribute PortalFlareAt = server time; PortalFX 1.0 plays the flare on
--   every client. Switch: script attribute HubPortalFlareEnabled (default true, read per trip; false = 1.2).
-- v1.4 (Arena queue, MDA-490, plan docs/plans/PREGAME_LINEUP_v1.0.md T5, ADR-012, mockup docs/mockups/arena_queue_v0.1.html pick
--   "A · Top pill"; Kepu: queue up to 30 s then 4v4 with bots filling (D6), nobody joins a running Arena match (D4), you can walk
--   around while queued):
--   * Walking into the ARENA portal joins this hub server's Arena queue instead of travelling: the same party rule as a trip
--     (HubRules.tripParty: the squad leader brings the squad; others -> "notLeader"); party members already queued or in a trip
--     are left out. The group {ids, at = now} goes in the queue; each member gets HubQueueState "queued", HubQueueSince (the
--     group's at), HubQueueCount (humans queued on this server, kept current), HubQueueNeed (HubRules.QUEUE_SIZE). The portal
--     flares as for a trip. Walking away, the menu, dying: you stay queued.
--   * Leaving: RemoteEvent ReplicatedStorage.HubQueueRequest ("leave") drops the whole group (you and your squad). A member who
--     quits or whose SquadId changes is dropped alone; an empty group goes. Walking into the BOTS portal while queued leaves
--     the queue first, then starts that trip.
--   * Every QUEUE_TICK (0.5) s: HubRules.queueTake(groups, now) -> a match: those groups leave the queue; teams =
--     HubRules.packTeams; members get HubQueueState "found" for HubRules.FOUND_SHOW (1.5) s, then a trip as v1.0's (mode
--     "arena", no countdown, no portal cancel) whose teleport is HubTravel "arenaMatch" with TeleportData mdaTrip + teams
--     {A = {UserId}, B = {UserId}} + matchId (the trip key). HubQueueState "" once the trip starts.
--   * Test hook: Invoke("queue", player) joins as the portal would; Invoke("leaveQueue", player); "state" adds "queued n".
--   Switch: script attribute HubArenaQueueEnabled (default true, read per portal entry / tick; false = 1.3: the ARENA portal
--   travels to a public Arena server). Diagnostics: HubQueued (humans queued), HubQueueMatches.
-- v1.5 (bug, Kepu 2026-11-13 12:58 "Some dinos land at the previous spawn instead of the portal area", "Right after joining"):
--   PLAY moves the dino twice: ModeServer's unpark pivots it to the old SpawnLocation and unanchors it (the client then owns
--   it), and 0.15 s later the islet spawn pivots it again while it is client-owned. Not reproduced in Studio (all 8 dinos,
--   PLAY and death, 0.25 s replication lag: always on the islet); the live client can send its SpawnLocation position back
--   over the server's move. Now, per islet spawn (switch HubPlaceSafeEnabled, default true, read per spawn):
--   * the root is anchored and its network owner set to the server for the move, then after HubPlaceHold (0.3) s unanchored
--     (and ownership back to auto) unless the player is in the menu again (the menu parks and anchors it itself);
--   * checks at HubPlaceCheckA (1) s and HubPlaceCheckB (3) s after the spawn: when this spawn is still the latest (HubSpawnAt
--     unchanged), the dino is alive, out of the menu and its root is within HubPlaceFixRadius (60) studs (flat) of the
--     SpawnLocation, it is placed on the islet again, at most HubPlaceFixMax (2) times per spawn.
--   Diagnostics: script HubPlaceFixes (re-placements); player HubPlaceLast ("placed <i>" / "fixed <i> from spawn").
-- v1.6 (island dino swap, MDA-543, plan docs/plans/ISLAND_DINO_SWAP_v1.0.md rule 3, mockup docs/mockups/island_dino_swap_v0.1.html
--   "A · Dino button"; Kepu 2026-11-15 10:53 "when i load on to the main island there is no option at all to change dino"): on the
--   hub, a new body that replaces a live body (Humanoid alive) that had been the player's body for at least HubSwapMinAge (1) s,
--   while out of the menu, is a dino swap (DinoSpeciesRequest; the T-Rex step of a death respawn is younger and does not count).
--   For a swap the islet placement is skipped; when the new body is more than HubSwapKeepDist (6) studs (flat) from the old
--   root (the T-Rex, built by LoadCharacter at the SpawnLocation), it is moved there: same ground height (old root - its half
--   height - HipHeight), same flat facing, root anchored and server-owned for HubPlaceHold (0.3) s. A swap is used once, and only
--   within HubSwapWindow (3) s of the new body. The old body's last live state (alive, root CFrame, ground height) is kept
--   every Heartbeat, since it is already destroyed when the deferred CharacterAdded runs (Studio: Humanoid gone). Switch: script attribute HubSwapKeepEnabled (default true, read per body; false
--   = 1.5, every new body goes to the islet). Diagnostics: script HubSwapsKept; player HubPlaceLast "kept swap" / "moved swap".
-- v1.8 (Kepu 2026-11-24 15:21 "Let's remove the arena vs bots portal and just make it one portal"; picks "Keep ARENA only",
--   "Move it to the center"): one portal on the islet. When the islet copy is made (before it goes into Workspace), the copy's
--   Portal_bots model is removed and Portal_arena is pivoted to the midpoint of the two portals' pivots (same facing: both
--   face the bridge), so ARENA stands where the gap between the two gates was; every CFrame attribute inside the portal
--   (PortalFX 1.0 BaseCFrame / LegacyCFrame) moves with it. ServerStorage.PortalIslet is not changed; the
--   "bots" trip, HubTravel, PracticeServer and the private bots match are untouched (only the portal into it is gone).
--   Switch: script attribute HubOnePortalEnabled (default true, read when the islet is made; false = 1.7, both portals).
--   Diagnostic: script HubPortalCount (portals on the islet after the step).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local VERSION = "1.2"
VERSION = "1.3" -- v1.3 portal flare
VERSION = "1.4" -- v1.4 Arena queue
VERSION = "1.5" -- v1.5 islet spawn hold + check
VERSION = "1.6" -- v1.6 island dino swap stays put
VERSION = "1.7" -- v1.7 tutorial lanes skip the islet
VERSION = "1.8" -- v1.8 one portal (ARENA, centered)
VERSION = "1.9" -- v1.9 island respawn + return to pad
VERSION = "1.10" -- v1.10 HubQueueRequest "join" (the lobby PLAY button)
VERSION = "1.11" -- v1.11 island respawn farther out
-- v1.11 (Kepu 2026-12-09 20:02 "You're spawning us way too damn close together on the island. It's just a big dog pile, it should
--   be evenly spaced"; pick "Spread bots, keep you near action"): while script attribute IslandRespawnSpreadEnabled ~= false
--   (default true, read per spot search) the v1.9 island respawn picks its point IslandRespawnSpreadMin (150) ..
--   IslandRespawnSpreadMax (250) studs (flat) from the random anchor dino instead of IslandRespawnMin..IslandRespawnMax (60..110).
--   Every other v1.9 rule is the same (dry flat ground, no Trees / Rocks / MountainSteps / EdgeWalls within 18 studs, outside the
--   SafeZones, every live dino >= IslandRespawnClear (45) away, IslandRespawnTries (40), no spot -> the islet pad). false = 1.10.
-- v1.10 (First Steps v1.0, Kepu 2026-11-27 14:15 pick "A" on docs/mockups/first_steps_v0.1.html, the island lobby's PLAY button,
--   FirstSteps 1.0): RemoteEvent HubQueueRequest also takes "join": the same as walking into the ARENA portal (joinQueue: the squad
--   leader brings the squad, others get HubLastResult "notLeader"; already queued / in a trip -> nothing), only while the queue is on
--   (queueOn()), the player is not InMenu and its character is alive. Switch: script attribute HubQueueJoinRequestEnabled (default
--   true, read per request; false = 1.9, "join" ignored). Diagnostic: player HubJoinLast ("ok" / "busy" / "notLeader" / "off" /
--   "menu" / "dead").
-- v1.9 (Kepu 2026-11-26 12:11 "WHEN A DINOSAUR DIES ON THE ISLAND, AUTO SPAWN ON THE ISLAND ITSELF NEAR OTHER DINOS NOT TOO CLOSE BUT ON THE ISLAND STILL SO PEOPLE CAN CONTINUALLY FIGHT ... GIVE A POP UP AFTER A RESPAWN FOR 2 SECONDS TO RETURN TO SPAWN PAD"): on the hub, a player whose dino dies OFF the islet (character HubInZone not true, not InMenu, not
--   in a tutorial lane) comes back ON the island instead of the islet pad:
--   * Death: Humanoid.Died -> diedAt[player] (opening the menu drops it). The next islet placement within IslandRespawnWindow (20) s that is a new spawn (not a
--     v1.5 re-place) goes to an island spot instead (the v1.6 dino-swap rule and the v1.7 tutorial rule sit inside, so a swapped
--     body keeps its place). The death stays pending until a body that is the player's own dino (Species == DinoSpecies) is placed
--     (SpeciesServer may swap the first body); a body placed within 4 s of the last island spot reuses that spot.
--   * Spot: anchors = live dinos on the island (other players: alive, not InMenu, not HubInZone; Workspace.DinoIsland.Bots: alive);
--     up to IslandRespawnTries (40) random points IslandRespawnMin..IslandRespawnMax (60..110) studs (flat) from a random anchor:
--     ground is Workspace.DinoIsland.Ground, dry (y >= 0), flat (normal Y > 0.9), no Trees / Rocks / MountainSteps / EdgeWalls part
--     within 18 studs, outside every SafeZone, and every live dino at least IslandRespawnClear (45) studs away (not too close).
--     No anchor -> random points over the island's ground. Facing: toward the anchor (camera too, ShoulderCamLookAt for 1 s).
--     No spot -> the islet pad as before.
--   * Placed like the islet spawn (root server-owned + anchored for HubPlaceHold s, then free); a check at 1 s puts it back on the
--     spot once if it is near the old SpawnLocation (the v1.5 client echo). Player attributes IslandRespawnAt (server time, set
--     when the own dino is placed; IslandRespawnClient 1.0 shows the button), HubPlaceLast "island <anchor>", IslandRespawnNear.
--   * RemoteEvent ReplicatedStorage.HubIslandRequest ("pad"): within IslandPadWindow (2.5) s of IslandRespawnAt and alive -> the
--     islet pad placement (the 1.8 chain), HubPlaceLast "pad", player IslandPadAt. Else ignored.
--   Switch: script attribute IslandRespawnEnabled (true, read per death / placement). Diagnostics: IslandRespawns, IslandPadReturns,
--   IslandRespawnFallbacks (no spot found).
local PLACE_DELAY, RESPAWN_DELAY = 0.15, 0.3

script:SetAttribute("HubServerVersion", VERSION)
if script:GetAttribute("HubEnabled") == nil then script:SetAttribute("HubEnabled", true) end
if script:GetAttribute("HubAnchorTripEnabled") == nil then script:SetAttribute("HubAnchorTripEnabled", true) end -- v1.1
script:SetAttribute("HubTrips", 0)
script:SetAttribute("HubTripsFailed", 0)
script:SetAttribute("HubPlaced", 0)

local arcade = ServerStorage:WaitForChild("DinoArcade")
local ModeRules = require(arcade:WaitForChild("ModeRules"))
local HubRules = require(arcade:WaitForChild("HubRules"))
local SquadRules = require(arcade:WaitForChild("SquadRules"))
local Travel = require(script:WaitForChild("HubTravel"))

local KIND = ModeRules.serverKind()
script:SetAttribute("HubKind", KIND)
ReplicatedStorage:SetAttribute("ServerKind", KIND)
ReplicatedStorage:SetAttribute("ServerKindWhy", ModeRules.serverKindWhy and ModeRules.serverKindWhy() or "") -- v1.2
ReplicatedStorage:SetAttribute("HubOn", ModeRules.hubOn())

-- client copy of the rules
local shared = ReplicatedStorage:FindFirstChild("HubShared")
if not shared then
	shared = Instance.new("Folder")
	shared.Name = "HubShared"
	shared.Parent = ReplicatedStorage
end
if shared:FindFirstChild("HubRules") then shared.HubRules:Destroy() end
arcade.HubRules:Clone().Parent = shared

if script:GetAttribute("HubEnabled") == false then
	script:SetAttribute("HubState", "off")
	return
end
Travel.track()
if KIND ~= "hub" then
	script:SetAttribute("HubState", "notHub")
	return
end
local src = ServerStorage:FindFirstChild("PortalIslet")
if not src then
	script:SetAttribute("HubState", "noIslet")
	return
end
local islet = src:Clone()
-- v1.8: one portal (see the header)
if script:GetAttribute("HubOnePortalEnabled") == nil then script:SetAttribute("HubOnePortalEnabled", true) end
if script:GetAttribute("HubOnePortalEnabled") ~= false then
	local pa, pb = islet:FindFirstChild("Portal_arena"), islet:FindFirstChild("Portal_bots")
	if pa and pb and pa:IsA("Model") and pb:IsA("Model") then
		local ca, cb = pa:GetPivot(), pb:GetPivot()
		local target = ca.Rotation + ca.Position:Lerp(cb.Position, 0.5)
		pa:PivotTo(target)
		-- saved CFrame attributes inside the portal (PortalFX's BaseCFrame / LegacyCFrame) move with it
		local delta = target * ca:Inverse()
		for _, d in ipairs(pa:GetDescendants()) do
			for k, v in pairs(d:GetAttributes()) do
				if typeof(v) == "CFrame" then d:SetAttribute(k, delta * v) end
			end
		end
		pb:Destroy()
	end
end
do
	local n = 0
	for _, d in ipairs(islet:GetChildren()) do if d:IsA("Model") and d:GetAttribute("HubPortal") then n += 1 end end
	script:SetAttribute("HubPortalCount", n)
end
islet.Parent = workspace
ReplicatedStorage:SetAttribute("HubLive", true)
script:SetAttribute("HubState", "on")

local zones, portals, spawns = {}, {}, {}
for _, d in ipairs(islet:GetDescendants()) do
	if d:IsA("BasePart") then
		if d:GetAttribute("HubSafeZone") == true then
			table.insert(zones, {cf = d.CFrame, size = d.Size, shape = d:GetAttribute("HubZoneShape") == "cyl" and "cyl" or "box"})
		elseif d.Name == "Trigger" and type(d:GetAttribute("HubPortal")) == "string" then
			table.insert(portals, {part = d, mode = d:GetAttribute("HubPortal")})
		elseif d:GetAttribute("HubSpawn") == true then
			table.insert(spawns, d)
		end
	end
end
table.sort(spawns, function(a, b) return a.Name < b.Name end)

local function now() return workspace:GetServerTimeNow() end
local function setIf(inst, k, v) if inst:GetAttribute(k) ~= v then inst:SetAttribute(k, v) end end
local function rootOf(p)
	local c = p.Character
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if r and hum and hum.Health > 0 then return r, c end
	return nil, c
end

-- ---------- islet spawns ----------
-- v1.5: hold + check (see the header)
for k, v in pairs({HubPlaceSafeEnabled = true, HubPlaceHold = 0.3, HubPlaceCheckA = 1, HubPlaceCheckB = 3, HubPlaceFixRadius = 60,
	HubPlaceFixMax = 2}) do
	if script:GetAttribute(k) == nil then script:SetAttribute(k, v) end
end
local function placeSafe() return script:GetAttribute("HubPlaceSafeEnabled") ~= false end
local function nearOldSpawn(pos)
	local sl = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	if not sl then return false end
	local d = Vector3.new(pos.X - sl.Position.X, 0, pos.Z - sl.Position.Z).Magnitude
	return d <= (tonumber(script:GetAttribute("HubPlaceFixRadius")) or 60)
end
local lastSpawn = 0
local place
local function holdAndCheck(p, c, hrp, at, fixes)
	task.delay(tonumber(script:GetAttribute("HubPlaceHold")) or 0.3, function()
		if hrp.Parent and hrp.Anchored and p:GetAttribute("InMenu") ~= true then
			hrp.Anchored = false
			pcall(function() hrp:SetNetworkOwnershipAuto() end)
		end
	end)
	for _, key in ipairs({"HubPlaceCheckA", "HubPlaceCheckB"}) do
		task.delay(tonumber(script:GetAttribute(key)) or 1, function()
			if not placeSafe() or p.Parent ~= Players or p.Character ~= c or p:GetAttribute("HubSpawnAt") ~= at then return end
			if p:GetAttribute("InMenu") == true or fixes >= (tonumber(script:GetAttribute("HubPlaceFixMax")) or 2) then return end
			local hum = c:FindFirstChildOfClass("Humanoid")
			if not (hrp.Parent and hum and hum.Health > 0) or not nearOldSpawn(hrp.Position) then return end
			script:SetAttribute("HubPlaceFixes", (script:GetAttribute("HubPlaceFixes") or 0) + 1)
			place(p, fixes + 1)
		end)
	end
end
function place(p, fixes) -- v1.5: fixes = re-placements of this spawn so far (nil = a new spawn)
	local c = p.Character
	local hrp = c and c:FindFirstChild("HumanoidRootPart")
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	if not (hrp and hum) or #spawns == 0 or p:GetAttribute("InMenu") == true then return end
	local best, bestD = nil, -1
	for i, s in ipairs(spawns) do
		local nearest = math.huge
		for _, o in ipairs(Players:GetPlayers()) do
			local r = o ~= p and rootOf(o)
			if r then nearest = math.min(nearest, (r.Position - s.Position).Magnitude) end
		end
		if nearest ~= math.huge and nearest > bestD then best, bestD = i, nearest end
	end
	if not best then best = lastSpawn % #spawns + 1 end
	lastSpawn = best
	local s = spawns[best]
	local pos = s.Position + Vector3.new(0, s.Size.Y / 2 + hrp.Size.Y / 2 + hum.HipHeight, 0)
	local look = Vector3.new(s.CFrame.LookVector.X, 0, s.CFrame.LookVector.Z).Unit
	local safe = placeSafe() -- v1.5: server-held move
	if safe then
		pcall(function() hrp:SetNetworkOwner(nil) end) -- before anchoring (the ownership API refuses anchored parts)
		hrp.Anchored = true
	end
	c:PivotTo(CFrame.lookAt(pos, pos + look))
	c:SetAttribute("HubGuardUntil", nil)
	c:SetAttribute("ShoulderCamLookAt", pos + look * 500)
	task.delay(1, function()
		if c.Parent then c:SetAttribute("ShoulderCamLookAt", nil) end
	end)
	p:SetAttribute("HubSpawnIndex", best)
	p:SetAttribute("HubSpawnAt", now())
	script:SetAttribute("HubPlaced", (script:GetAttribute("HubPlaced") or 0) + 1)
	if safe then -- v1.5
		p:SetAttribute("HubPlaceLast", (fixes and fixes > 0) and ("fixed " .. best .. " from spawn") or ("placed " .. best))
		holdAndCheck(p, c, hrp, p:GetAttribute("HubSpawnAt"), fixes or 0)
	end
end

-- v1.6: island dino swap stays put (see the header)
for k, v in pairs({HubSwapKeepEnabled = true, HubSwapMinAge = 1, HubSwapKeepDist = 6, HubSwapWindow = 3, HubSwapsKept = 0}) do
	if script:GetAttribute(k) == nil then script:SetAttribute(k, v) end
end
local bodyOf = {} -- [player] = {c = character, at = os.clock() it became the body}
local swapOf = {} -- [player] = {c = the new body, at, cf = old root CFrame, ground = old ground height}
-- the old body is already destroyed when CharacterAdded runs (deferred events), so each body's last live state is kept per frame
local lastSeen = setmetatable({}, {__mode = "k"}) -- [character] = {alive, cf, ground}
game:GetService("RunService").Heartbeat:Connect(function()
	if KIND ~= "hub" then return end
	for _, pl in ipairs(Players:GetPlayers()) do
		local ch = pl.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if hum and hrp then
			lastSeen[ch] = {alive = hum.Health > 0, cf = hrp.CFrame, ground = hrp.Position.Y - (hrp.Size.Y / 2 + hum.HipHeight)}
		end
	end
end)
local function trackSwap(p, c)
	local prev = bodyOf[p]
	bodyOf[p] = {c = c, at = os.clock()}
	swapOf[p] = nil
	if KIND ~= "hub" or script:GetAttribute("HubSwapKeepEnabled") == false or not prev or prev.c == c then return end
	if p:GetAttribute("InMenu") == true then return end
	if os.clock() - prev.at < (tonumber(script:GetAttribute("HubSwapMinAge")) or 1) then return end
	local seen = lastSeen[prev.c]
	if not (seen and seen.alive) then return end
	swapOf[p] = {c = c, at = os.clock(), cf = seen.cf, ground = seen.ground}
end
Players.PlayerAdded:Connect(function(p)
	p.CharacterAdded:Connect(function(c) trackSwap(p, c) end)
end)
for _, p in ipairs(Players:GetPlayers()) do
	if p.Character then bodyOf[p] = {c = p.Character, at = os.clock()} end
	p.CharacterAdded:Connect(function(c) trackSwap(p, c) end)
end
Players.PlayerRemoving:Connect(function(p) bodyOf[p], swapOf[p] = nil, nil end)
do
	local rawPlaceHub = place
	place = function(p, fixes)
		local sw = swapOf[p]
		local c = p.Character
		if sw and not fixes and sw.c == c and os.clock() - sw.at <= (tonumber(script:GetAttribute("HubSwapWindow")) or 3)
			and script:GetAttribute("HubSwapKeepEnabled") ~= false and p:GetAttribute("InMenu") ~= true then
			swapOf[p] = nil
			local hrp = c:FindFirstChild("HumanoidRootPart")
			local hum = c:FindFirstChildOfClass("Humanoid")
			if hrp and hum then
				local old = sw.cf.Position
				local flat = Vector3.new(hrp.Position.X - old.X, 0, hrp.Position.Z - old.Z).Magnitude
				if flat > (tonumber(script:GetAttribute("HubSwapKeepDist")) or 6) then
					local pos = Vector3.new(old.X, sw.ground + hrp.Size.Y / 2 + hum.HipHeight, old.Z)
					local look = Vector3.new(sw.cf.LookVector.X, 0, sw.cf.LookVector.Z)
					if look.Magnitude < 1e-3 then look = Vector3.new(0, 0, -1) end
					pcall(function() hrp:SetNetworkOwner(nil) end)
					hrp.Anchored = true
					c:PivotTo(CFrame.lookAt(pos, pos + look.Unit))
					hrp.AssemblyLinearVelocity = Vector3.zero
					task.delay(tonumber(script:GetAttribute("HubPlaceHold")) or 0.3, function()
						if hrp.Parent and hrp.Anchored and p:GetAttribute("InMenu") ~= true then
							hrp.Anchored = false
							pcall(function() hrp:SetNetworkOwnershipAuto() end)
						end
					end)
					p:SetAttribute("HubPlaceLast", "moved swap")
				else
					p:SetAttribute("HubPlaceLast", "kept swap")
				end
				script:SetAttribute("HubSwapsKept", (script:GetAttribute("HubSwapsKept") or 0) + 1)
			end
			return
		end
		return rawPlaceHub(p, fixes)
	end
end

-- v1.7 (first-time flow, MDA-562, plan docs/plans/FIRST_TIME_FLOW_v1.0.md Task 4, ADR-013): while a player has TutLane > 0
-- (TutorialServer 1.0 put them in a training lane), no islet placement and no re-place checks for their spawns: TutorialServer
-- places the body in the lane itself. Switch: script attribute HubTutorialSkipEnabled (default true, read per spawn; false = 1.6).
-- Diagnostic: player HubPlaceLast "tutorial".
if script:GetAttribute("HubTutorialSkipEnabled") == nil then script:SetAttribute("HubTutorialSkipEnabled", true) end
do
	local rawPlaceV16 = place
	place = function(p, fixes)
		if script:GetAttribute("HubTutorialSkipEnabled") ~= false and (tonumber(p:GetAttribute("TutLane")) or 0) > 0 then
			p:SetAttribute("HubPlaceLast", "tutorial")
			return
		end
		return rawPlaceV16(p, fixes)
	end
end

-- v1.9: island respawn (see the header)
for k, v in pairs({IslandRespawnEnabled = true, IslandRespawnWindow = 20, IslandRespawnTries = 40, IslandRespawnMin = 60,
	IslandRespawnMax = 110, IslandRespawnClear = 45, IslandPadWindow = 2.5}) do
	if script:GetAttribute(k) == nil then script:SetAttribute(k, v) end
end
for k, v in pairs({IslandRespawnSpreadEnabled = true, IslandRespawnSpreadMin = 150, IslandRespawnSpreadMax = 250}) do -- v1.11
	if script:GetAttribute(k) == nil then script:SetAttribute(k, v) end
end
do
	local function islandOn() return KIND == "hub" and script:GetAttribute("IslandRespawnEnabled") ~= false end
	local function bumpI(k) script:SetAttribute(k, (script:GetAttribute(k) or 0) + 1) end
	local diedAt, lastSpot = {}, {}
	local function watchDeaths(p)
		p:GetAttributeChangedSignal("InMenu"):Connect(function() -- the menu drops a pending island respawn
			if p:GetAttribute("InMenu") == true then diedAt[p], lastSpot[p] = nil, nil end
		end)
		p.CharacterAdded:Connect(function(c)
			local hum = c:WaitForChild("Humanoid", 10)
			if not hum then return end
			hum.Died:Connect(function()
				if not islandOn() or p:GetAttribute("InMenu") == true then return end
				if (tonumber(p:GetAttribute("TutLane")) or 0) > 0 or c:GetAttribute("HubInZone") == true then return end
				diedAt[p] = os.clock()
			end)
		end)
	end
	Players.PlayerAdded:Connect(watchDeaths)
	for _, p in ipairs(Players:GetPlayers()) do watchDeaths(p) end
	Players.PlayerRemoving:Connect(function(p) diedAt[p], lastSpot[p] = nil, nil end)

	local function liveDinos(except)
		local list = {}
		for _, o in ipairs(Players:GetPlayers()) do
			local r, c = rootOf(o)
			if o ~= except and r and o:GetAttribute("InMenu") ~= true and c:GetAttribute("HubInZone") ~= true then
				table.insert(list, {pos = r.Position, name = o.Name})
			end
		end
		local island = workspace:FindFirstChild("DinoIsland")
		local bots = island and island:FindFirstChild("Bots")
		if bots then
			for _, b in ipairs(bots:GetChildren()) do
				local r = b:IsA("Model") and (b:FindFirstChild("HumanoidRootPart") or b.PrimaryPart)
				local h = b:FindFirstChildOfClass("Humanoid")
				local hp = b:GetAttribute("DummyHealth")
				if r and ((h and h.Health > 0) or (typeof(hp) == "number" and hp > 0)) then table.insert(list, {pos = r.Position, name = b.Name}) end
			end
		end
		return list
	end
	local groundBox -- v1.9: {centre CFrame, size} of Workspace.DinoIsland.Ground, built on first use
	local function findSpot(p)
		local island = workspace:FindFirstChild("DinoIsland")
		local groundF = island and island:FindFirstChild("Ground")
		if not groundF then return nil end
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Include
		rp.FilterDescendantsInstances = {groundF}
		local op = OverlapParams.new()
		op.FilterType = Enum.RaycastFilterType.Include
		local block = {}
		for _, n in ipairs({"Trees", "Rocks", "MountainSteps", "EdgeWalls"}) do
			local f = island:FindFirstChild(n)
			if f then table.insert(block, f) end
		end
		op.FilterDescendantsInstances = block
		local live = liveDinos(p)
		local mn, mx = tonumber(script:GetAttribute("IslandRespawnMin")) or 60, tonumber(script:GetAttribute("IslandRespawnMax")) or 110
		local clearD = tonumber(script:GetAttribute("IslandRespawnClear")) or 45
		if script:GetAttribute("IslandRespawnSpreadEnabled") ~= false then -- v1.11: farther from the anchor
			mn = tonumber(script:GetAttribute("IslandRespawnSpreadMin")) or 150
			mx = tonumber(script:GetAttribute("IslandRespawnSpreadMax")) or 250
		end
		if not groundBox then -- v1.9: Ground is a Folder of parts (Studio check 2026-11-26): one box over all of them, cached
			local mn, mx = Vector3.one * 1e9, Vector3.one * -1e9
			for _, d in ipairs(groundF:GetDescendants()) do
				if d:IsA("BasePart") then
					local h = d.Size / 2
					mn, mx = mn:Min(d.Position - h), mx:Max(d.Position + h)
				end
			end
			if mx.X < mn.X then return nil end
			groundBox = {CFrame.new((mn + mx) / 2), mx - mn}
		end
		local gcf, gsize = groundBox[1], groundBox[2]
		for _ = 1, math.max(1, math.floor(tonumber(script:GetAttribute("IslandRespawnTries")) or 40)) do
			local anchor, x, z
			if #live > 0 then
				anchor = live[math.random(1, #live)]
				local a = math.random() * 2 * math.pi
				local d = mn + math.random() * (mx - mn)
				x, z = anchor.pos.X + math.cos(a) * d, anchor.pos.Z + math.sin(a) * d
			else
				x = gcf.Position.X + (math.random() - 0.5) * gsize.X * 0.8
				z = gcf.Position.Z + (math.random() - 0.5) * gsize.Z * 0.8
			end
			local hit = workspace:Raycast(Vector3.new(x, gcf.Position.Y + gsize.Y / 2 + 300, z), Vector3.new(0, -2000, 0), rp)
			if hit and hit.Position.Y >= 0 and hit.Normal.Y > 0.9 and not HubRules.inZone(hit.Position, zones)
				and #workspace:GetPartBoundsInBox(CFrame.new(hit.Position + Vector3.new(0, 12, 0)), Vector3.new(36, 22, 36), op) == 0 then
				local ok = true
				for _, o in ipairs(live) do
					if Vector3.new(o.pos.X - x, 0, o.pos.Z - z).Magnitude < clearD then ok = false break end
				end
				if ok then
					local look
					if anchor then
						local d = Vector3.new(anchor.pos.X - x, 0, anchor.pos.Z - z)
						if d.Magnitude > 1 then look = d.Unit end
					end
					if not look then
						local d = Vector3.new(gcf.Position.X - x, 0, gcf.Position.Z - z)
						look = d.Magnitude > 1 and d.Unit or Vector3.new(0, 0, -1)
					end
					return hit.Position, look, anchor and anchor.name or ""
				end
			end
		end
		return nil
	end
	local function standAt(p, c, ground, look)
		local hrp = c:FindFirstChild("HumanoidRootPart")
		local hum = c:FindFirstChildOfClass("Humanoid")
		if not (hrp and hum) then return false end
		local pos = ground + Vector3.new(0, hrp.Size.Y / 2 + hum.HipHeight, 0)
		pcall(function() hrp:SetNetworkOwner(nil) end)
		hrp.Anchored = true
		c:PivotTo(CFrame.lookAt(pos, pos + look))
		hrp.AssemblyLinearVelocity = Vector3.zero
		c:SetAttribute("HubGuardUntil", nil)
		c:SetAttribute("ShoulderCamLookAt", pos + look * 500)
		task.delay(1, function() if c.Parent then c:SetAttribute("ShoulderCamLookAt", nil) end end)
		task.delay(tonumber(script:GetAttribute("HubPlaceHold")) or 0.3, function()
			if hrp.Parent and hrp.Anchored and p:GetAttribute("InMenu") ~= true then
				hrp.Anchored = false
				pcall(function() hrp:SetNetworkOwnershipAuto() end)
			end
		end)
		task.delay(1, function() -- the v1.5 client echo: back on the spot once
			if p.Character == c and hrp.Parent and hum.Health > 0 and nearOldSpawn(hrp.Position) then
				c:PivotTo(CFrame.lookAt(pos, pos + look))
				bumpI("HubPlaceFixes")
			end
		end)
		return true
	end
	local rawPlaceV18 = place
	place = function(p, fixes)
		local c = p.Character
		local t0 = diedAt[p]
		if not fixes and c and t0 and islandOn() and p:GetAttribute("InMenu") ~= true
			and os.clock() - t0 <= (tonumber(script:GetAttribute("IslandRespawnWindow")) or 20)
			and (tonumber(p:GetAttribute("TutLane")) or 0) <= 0 then
			local spot, look, near
			local ls = lastSpot[p]
			if ls and os.clock() - ls.at <= 4 then spot, look, near = ls.ground, ls.look, ls.near else spot, look, near = findSpot(p) end
			if spot and standAt(p, c, spot, look) then
				lastSpot[p] = {ground = spot, look = look, near = near, at = os.clock()}
				local want = p:GetAttribute("DinoSpecies")
				p:SetAttribute("HubPlaceLast", "island " .. tostring(near))
				p:SetAttribute("IslandRespawnNear", near)
				if want == nil or c:GetAttribute("Species") == want then
					diedAt[p] = nil
					bumpI("IslandRespawns")
					p:SetAttribute("IslandRespawnAt", now()) -- last: the client shows the button
				end
				return
			end
			bumpI("IslandRespawnFallbacks")
			diedAt[p] = nil
		end
		return rawPlaceV18(p, fixes)
	end
	local req = ReplicatedStorage:FindFirstChild("HubIslandRequest")
	if not req then
		req = Instance.new("RemoteEvent")
		req.Name = "HubIslandRequest"
		req.Parent = ReplicatedStorage
	end
	req.OnServerEvent:Connect(function(p, action)
		if action ~= "pad" or not islandOn() then return end
		local at = tonumber(p:GetAttribute("IslandRespawnAt"))
		if not at or now() - at > (tonumber(script:GetAttribute("IslandPadWindow")) or 2.5) then return end
		local r = rootOf(p)
		if not r or p:GetAttribute("InMenu") == true then return end
		p:SetAttribute("IslandRespawnAt", nil)
		lastSpot[p] = nil
		rawPlaceV18(p, nil)
		p:SetAttribute("HubPlaceLast", "pad")
		p:SetAttribute("IslandPadAt", now())
		bumpI("IslandPadReturns")
	end)
end

-- ---------- trips ----------
local tripOf = {} -- [player] = trip
local function clearTrip(p, state)
	tripOf[p] = nil
	p:SetAttribute("HubTripState", state)
end
local function unanchor(trip) -- v1.1
	for p, hrp in pairs(trip.anchored or {}) do
		if hrp.Parent and p.Parent and p:GetAttribute("InMenu") ~= true then hrp.Anchored = false end
	end
	trip.anchored = {}
end
local function finish(trip, state)
	trip.dead = true
	unanchor(trip) -- v1.1
	for _, p in ipairs(trip.players) do
		if tripOf[p] == trip then clearTrip(p, state) end
		if p.Parent then
			p:SetAttribute("HubLastResult", state)
			p:SetAttribute("HubLastAt", now())
		end
	end
end
local function drop(trip, p)
	for i, q in ipairs(trip.players) do
		if q == p then table.remove(trip.players, i) break end
	end
	if tripOf[p] == trip then clearTrip(p, "") end
	if p == trip.starter then finish(trip, "cancelled") end
end

local function runTrip(trip)
	while not trip.dead and now() < trip.endsAt do task.wait(0.1) end
	if trip.dead then return end
	trip.phase = "go" -- v1.1: no more cancels; hold the travellers where they stand
	trip.anchored = {}
	if script:GetAttribute("HubAnchorTripEnabled") ~= false then
		for _, p in ipairs(trip.players) do
			local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if hrp and p:GetAttribute("InMenu") ~= true and not hrp.Anchored then
				hrp.Anchored = true
				trip.anchored[p] = hrp
			end
		end
	end
	for _, p in ipairs(trip.players) do p:SetAttribute("HubTripState", "saving") end
	local here = Travel.saveWait(trip.players)
	if trip.dead then return end
	trip.players = here
	for _, p in ipairs(here) do p:SetAttribute("HubTripState", "teleporting") end
	local ids = {}
	for _, p in ipairs(here) do table.insert(ids, p.UserId) end
	local leader = trip.squadId ~= "" and trip.starter.UserId or nil
	local data = HubRules.tripData(trip.mode, trip.key, leader, ids, "hub")
	for k, v in pairs(trip.extra or {}) do data.mdaTrip[k] = v end -- v1.4: Arena teams / matchId
	local ok, why = Travel.go(here, trip.travelMode or trip.mode, data) -- v1.4: travelMode
	script:SetAttribute("HubTrips", (script:GetAttribute("HubTrips") or 0) + 1)
	if ok then
		trip.dead = true
		for _, p in ipairs(here) do
			p:SetAttribute("HubLastResult", "teleporting")
			p:SetAttribute("HubLastAt", now())
		end
		task.delay(20, function() -- still here after 20 s: free them for a new trip
			unanchor(trip) -- v1.1
			for _, p in ipairs(here) do
				if p.Parent and tripOf[p] == trip then clearTrip(p, "failed") end
			end
		end)
	else
		if why ~= "studio" then script:SetAttribute("HubTripsFailed", (script:GetAttribute("HubTripsFailed") or 0) + 1) end
		finish(trip, why == "studio" and "studio" or "failed")
	end
end

local function startTrip(p, mode, noPortal)
	if tripOf[p] or not HubRules.MODES[mode] or mode == "island" then return "busy" end
	local sid = SquadRules.idOfPlayer(p)
	local ids, members = {}, {}
	if sid ~= "" then
		for _, m in ipairs(SquadRules.members(sid)) do table.insert(ids, m.UserId) end
	end
	local leader = sid ~= "" and SquadRules.leaderOf(sid) or nil
	local party, why = HubRules.tripParty(p.UserId, {squadId = sid, leaderId = leader and leader.UserId, members = ids})
	if not party then
		p:SetAttribute("HubLastLeader", leader and leader.Name or "")
		p:SetAttribute("HubLastResult", why)
		p:SetAttribute("HubLastAt", now())
		return why
	end
	for _, id in ipairs(party) do
		local m = Players:GetPlayerByUserId(id)
		if m and not tripOf[m] then table.insert(members, m) end
	end
	local names = {}
	for _, m in ipairs(members) do table.insert(names, m.Name) end
	local trip = {mode = mode, starter = p, players = members, endsAt = now() + HubRules.TRIP_TIME, squadId = sid,
		key = HttpService:GenerateGUID(false), noPortal = noPortal == true, phase = "count"} -- v1.1: phase
	for _, m in ipairs(members) do
		tripOf[m] = trip
		m:SetAttribute("HubTripMode", mode)
		m:SetAttribute("HubTripEndsAt", trip.endsAt)
		m:SetAttribute("HubTripLeader", sid ~= "" and p.Name or "")
		m:SetAttribute("HubTripMembers", table.concat(names, ","))
		m:SetAttribute("HubTripState", "count")
	end
	-- v1.3: the portal flares for everyone (PortalFX 1.0)
	if not trip.noPortal and script:GetAttribute("HubPortalFlareEnabled") ~= false then
		local isl = workspace:FindFirstChild("PortalIslet")
		local pm = isl and isl:FindFirstChild("Portal_" .. mode)
		if pm then pm:SetAttribute("PortalFlareAt", now()) end
	end
	task.spawn(runTrip, trip)
	return "ok"
end

-- ---------- v1.4: the Arena queue ----------
local QUEUE_TICK = 0.5
if script:GetAttribute("HubArenaQueueEnabled") == nil then script:SetAttribute("HubArenaQueueEnabled", true) end
local function queueOn() return script:GetAttribute("HubArenaQueueEnabled") ~= false and HubRules.queueTake ~= nil end
local groups = {} -- {key, ids = {UserId}, at, squadId}
local queuedOf = {} -- [player] = group
local function queueCount()
	local n = 0
	for _, g in ipairs(groups) do n += #g.ids end
	script:SetAttribute("HubQueued", n)
	for p in pairs(queuedOf) do setIf(p, "HubQueueCount", n) end
	return n
end
local function unqueue(p, state)
	queuedOf[p] = nil
	if p.Parent then
		p:SetAttribute("HubQueueState", state or "")
		p:SetAttribute("HubQueueSince", nil)
	end
end
local function removeGroup(g, state)
	local i = table.find(groups, g)
	if i then table.remove(groups, i) end
	for _, id in ipairs(g.ids) do
		local m = Players:GetPlayerByUserId(id)
		if m and queuedOf[m] == g then unqueue(m, state) end
	end
	queueCount()
end
local function dropQueued(p) -- one member gone (quit / new squad)
	local g = queuedOf[p]
	if not g then return end
	local k = table.find(g.ids, p.UserId)
	if k then table.remove(g.ids, k) end
	unqueue(p, "")
	if #g.ids == 0 then removeGroup(g, "") else queueCount() end
end
local function joinQueue(p)
	if queuedOf[p] or tripOf[p] then return "busy" end
	local sid = SquadRules.idOfPlayer(p)
	local ids = {}
	if sid ~= "" then
		for _, m in ipairs(SquadRules.members(sid)) do table.insert(ids, m.UserId) end
	end
	local leader = sid ~= "" and SquadRules.leaderOf(sid) or nil
	local party, why = HubRules.tripParty(p.UserId, {squadId = sid, leaderId = leader and leader.UserId, members = ids})
	if not party then
		p:SetAttribute("HubLastLeader", leader and leader.Name or "")
		p:SetAttribute("HubLastResult", why)
		p:SetAttribute("HubLastAt", now())
		return why
	end
	local g = {key = HttpService:GenerateGUID(false), ids = {}, at = now(), squadId = sid}
	for _, id in ipairs(party) do
		local m = Players:GetPlayerByUserId(id)
		if m and not tripOf[m] and not queuedOf[m] then
			table.insert(g.ids, id)
			queuedOf[m] = g
			m:SetAttribute("HubQueueState", "queued")
			m:SetAttribute("HubQueueSince", g.at)
			m:SetAttribute("HubQueueNeed", HubRules.QUEUE_SIZE)
		end
	end
	if #g.ids == 0 then return "busy" end
	table.insert(groups, g)
	queueCount()
	if script:GetAttribute("HubPortalFlareEnabled") ~= false then
		local isl = workspace:FindFirstChild("PortalIslet")
		local pm = isl and isl:FindFirstChild("Portal_arena")
		if pm then pm:SetAttribute("PortalFlareAt", now()) end
	end
	return "ok"
end
local function leaveQueue(p)
	local g = queuedOf[p]
	if not g then return "notQueued" end
	removeGroup(g, "")
	return "ok"
end
local function startArenaMatch(taken)
	local teams = HubRules.packTeams(taken)
	if not teams then return end
	local players = {}
	for _, g in ipairs(taken) do
		local i = table.find(groups, g)
		if i then table.remove(groups, i) end
		for _, id in ipairs(g.ids) do
			local m = Players:GetPlayerByUserId(id)
			if m then
				queuedOf[m] = nil
				m:SetAttribute("HubQueueState", "found")
				table.insert(players, m)
			end
		end
	end
	queueCount()
	script:SetAttribute("HubQueueMatches", (script:GetAttribute("HubQueueMatches") or 0) + 1)
	task.delay(HubRules.FOUND_SHOW or 1.5, function()
		local here, names = {}, {}
		for _, m in ipairs(players) do
			if m.Parent and not tripOf[m] then table.insert(here, m) table.insert(names, m.Name) end
		end
		for _, m in ipairs(players) do
			if m.Parent then m:SetAttribute("HubQueueState", "") m:SetAttribute("HubQueueSince", nil) end
		end
		if #here == 0 then return end
		local key = HttpService:GenerateGUID(false)
		local trip = {mode = "arena", travelMode = "arenaMatch", starter = here[1], players = here, endsAt = now(), squadId = "",
			key = key, noPortal = true, phase = "go", extra = {teams = teams, matchId = key}} -- "go": no cancels
		for _, m in ipairs(here) do
			tripOf[m] = trip
			m:SetAttribute("HubTripMode", "arena")
			m:SetAttribute("HubTripEndsAt", trip.endsAt)
			m:SetAttribute("HubTripLeader", "")
			m:SetAttribute("HubTripMembers", table.concat(names, ","))
			m:SetAttribute("HubTripState", "count")
		end
		task.spawn(runTrip, trip)
	end)
end
do
	local qr = ReplicatedStorage:FindFirstChild("HubQueueRequest")
	if not qr then
		qr = Instance.new("RemoteEvent")
		qr.Name = "HubQueueRequest"
		qr.Parent = ReplicatedStorage
	end
	local lastQ = {}
	qr.OnServerEvent:Connect(function(p, action)
		if os.clock() - (lastQ[p] or 0) < 0.3 then return end
		lastQ[p] = os.clock()
		if action == "leave" then leaveQueue(p) end
		if action == "join" then -- v1.10: the lobby PLAY button
			local r
			if script:GetAttribute("HubQueueJoinRequestEnabled") == false or not queueOn() then
				r = "off"
			elseif p:GetAttribute("InMenu") == true then
				r = "menu"
			else
				local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
				if not hum or hum.Health <= 0 then r = "dead" else r = joinQueue(p) end
			end
			p:SetAttribute("HubJoinLast", r)
		end
	end)
end
task.spawn(function()
	while script.Parent do
		if queueOn() and #groups > 0 then
			local taken = HubRules.queueTake(groups, now())
			if taken then startArenaMatch(taken) end
		end
		task.wait(QUEUE_TICK)
	end
end)

TeleportService.TeleportInitFailed:Connect(function(p)
	if p and p.Parent and p:GetAttribute("HubTripState") == "teleporting" then
		local t = tripOf[p] -- v1.1: free this one
		local hrp = t and t.anchored and t.anchored[p]
		if hrp and hrp.Parent and p:GetAttribute("InMenu") ~= true then hrp.Anchored = false end
		if t and t.anchored then t.anchored[p] = nil end
		clearTrip(p, "failed")
		p:SetAttribute("HubLastResult", "failed")
		p:SetAttribute("HubLastAt", now())
		script:SetAttribute("HubTripsFailed", (script:GetAttribute("HubTripsFailed") or 0) + 1)
	end
end)

-- ---------- players ----------
local inPortal = {} -- [player] = mode or nil
local wasIn = {} -- [player] = inZone last poll
local function onPlayer(p)
	p:GetAttributeChangedSignal("InMenu"):Connect(function()
		if p:GetAttribute("InMenu") ~= true then
			task.delay(PLACE_DELAY, function()
				if p.Parent and p:GetAttribute("InMenu") ~= true then place(p) end
			end)
		end
	end)
	p.CharacterAdded:Connect(function(c)
		wasIn[p] = nil
		task.delay(RESPAWN_DELAY, function()
			if p.Parent and p.Character == c and p:GetAttribute("InMenu") ~= true then place(p) end
		end)
	end)
end
Players.PlayerAdded:Connect(onPlayer)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(onPlayer, p) end
Players.PlayerRemoving:Connect(function(p)
	local t = tripOf[p]
	if t then drop(t, p) end
	dropQueued(p) -- v1.4
	inPortal[p], wasIn[p] = nil, nil
end)

-- ---------- the poll ----------
task.spawn(function()
	while script.Parent do
		local t = now()
		for _, p in ipairs(Players:GetPlayers()) do
			local root, c = rootOf(p)
			local menu = p:GetAttribute("InMenu") == true
			local inZone = root ~= nil and not menu and HubRules.inZone(root.Position, zones)
			if c then
				if wasIn[p] == true and not inZone and root then c:SetAttribute("HubGuardUntil", t + HubRules.GUARD) end
				wasIn[p] = inZone
				setIf(c, "HubInZone", inZone)
				setIf(c, "HubSafe", HubRules.protected(inZone, c:GetAttribute("HubGuardUntil"), t))
			end
			-- portals
			local here
			if root and not menu then
				for _, po in ipairs(portals) do
					if HubRules.inShape(root.Position, po.part.CFrame, po.part.Size, "box") then here = po.mode break end
				end
			end
			if here and inPortal[p] ~= here then
				if here == "arena" and queueOn() then -- v1.4: the Arena portal queues
					joinQueue(p)
				else
					if queuedOf[p] then leaveQueue(p) end -- v1.4: another portal leaves the queue first
					startTrip(p, here)
				end
			end
			local qg = queuedOf[p] -- v1.4: a member whose squad changed is dropped
			if qg and SquadRules.idOfPlayer(p) ~= qg.squadId then dropQueued(p) end
			inPortal[p] = here
			-- cancels / drops
			local trip = tripOf[p]
			if trip and not trip.dead and trip.phase == "count" then -- v1.1: only during the countdown
				if p == trip.starter then
					if (not trip.noPortal and here ~= trip.mode) or not root or menu
						or SquadRules.idOfPlayer(p) ~= trip.squadId then
						finish(trip, "cancelled")
					end
				elseif SquadRules.idOfPlayer(p) ~= trip.squadId then
					drop(trip, p)
				end
			end
		end
		task.wait(HubRules.POLL)
	end
end)

-- ---------- test hook (server only) ----------
local hook = script:FindFirstChild("HubTest")
if not hook then
	hook = Instance.new("BindableFunction")
	hook.Name = "HubTest"
	hook.Parent = script
end
hook.OnInvoke = function(action, p, mode)
	if action == "trip" then
		if typeof(p) ~= "Instance" or not p:IsA("Player") then return "badArg" end
		return startTrip(p, mode, true)
	elseif action == "cancel" then
		local t = typeof(p) == "Instance" and tripOf[p]
		if t then finish(t, "cancelled") return "ok" end
		return "noTrip"
	elseif action == "state" then
		local n = 0
		for _ in pairs(tripOf) do n += 1 end
		return ("state %s kind %s zones %d portals %d spawns %d inTrips %d queued %d"):format(script:GetAttribute("HubState"), KIND, #zones,
			#portals, #spawns, n, script:GetAttribute("HubQueued") or 0) -- v1.4: + queued
	elseif action == "queue" then -- v1.4
		if typeof(p) ~= "Instance" or not p:IsA("Player") then return "badArg" end
		return joinQueue(p)
	elseif action == "leaveQueue" then -- v1.4
		if typeof(p) ~= "Instance" or not p:IsA("Player") then return "badArg" end
		return leaveQueue(p)
	end
	return "badArg"
end
