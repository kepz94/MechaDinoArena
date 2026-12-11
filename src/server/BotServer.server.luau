-- BotServer v1.28 (Dino Arcade) — TEST bot dinosaurs on the island (Workspace.DinoIsland, tools/island_install.luau).
-- Bots: one per marker in DinoIsland.BotSpawns (attribute Species: 3 x "Raptor", 1 x "TRex"), parented to
--   DinoIsland.Bots as "Bot_<Species>_<n>".
--   Raptor = DinoModelBuilder build of ServerStorage.DinoArcade.Models.RaptorModelData (as SpeciesServer 1.0 does);
--   TRex = a clone of StarterPlayer.StarterCharacter. Each gets clones of StarterCharacterScripts.IdleAnimation and
--   StatusBadges (animation + badges on every client, like the display dinos), and the attributes IsBot = true,
--   BotSpecies, Bitable = true, DummyMaxHealth (Raptor 60, TRex 200), DisplayName ("Raptor Bot" / "T-Rex Bot") and
--   BiteEnabled = true (so IdleAnimation shows the bot's bites). DinoHitboxes 1.1 / BiteTargetHealth 1.1 give it
--   hitboxes and the health bar, so player bites (BiteServer) and pounces (PounceServer: latch onto the T-Rex bot,
--   pin a raptor bot) work on bots as on the display dinos. Movement: Humanoid:MoveTo, server-owned physics.
-- Behaviour (every TICK s):
--   wander  - walk (MoveWalkSpeed) to a random point within BotWanderRadius of its spawn (inside the island's
--             IslandWanderLimit), pause 1-3 s ("idle"), repeat.
--   chase   - the nearest player dino within BotSightRange that is not hidden: run at MoveRunSpeed x BotChaseSpeedMul.
--             Lost when farther than BotLoseRange, dead, or hidden for longer than BotHiddenLoseTime (while hidden
--             it heads for the last seen spot).
--   bite    - when the bot's snout (front of Head_mouth) is within the species bite reach of the target's nearest
--             hitbox and the cooldown is over: BiteStartedAt = server time (the bite pose on every client); after
--             BITE_HIT_DELAY s (wind-up + strike) the reach is checked again (+1 stud) and the target's Humanoid
--             takes the bite damage; BiteHitAt = server time (head thrash).
--   pinned  - while PinnedAt is set (PounceServer 1.1): the bot stops, its HumanoidRootPart is anchored and it rolls
--             onto its side over ROLL_TIME; when the pin ends it rolls back up (GETUP_TIME) and carries on.
--   ko      - DummyState = "ko" (BiteTargetHealth): it rolls onto its side and stays down (also through a
--             BiteTargetHealth reset), is removed BotKORemoveTime s later (or when a pin on it ends, whichever is
--             later), and a new bot of the same species spawns at the same marker after BotRespawnTime s.
-- Hiding: a player whose HumanoidRootPart is inside a bush (DinoIsland.Bushes models with DinoBush = true; the
--   bush's bounding box + 0.5 studs) is hidden: character attribute Hidden = true (shown by HealthBar 1.0). Bots
--   neither see nor keep chasing (after BotHiddenLoseTime) a hidden player.
-- Species settings (bite damage / cooldown / reach, health, lying half width): SPECIES below. Tunables: attributes
--   on this script override BotSightRange 60, BotLoseRange 90, BotHiddenLoseTime 2, BotWanderRadius 60,
--   BotChaseSpeedMul 0.9, BotRespawnTime 10, BotKORemoveTime 2.5.
-- Diagnostics: bot attributes BotState (wander/idle/chase/search/bite/pinned/ko/getup), BotTarget (player name or
--   ""), BotBites (hits landed), BotSpawnedAt; player character Hidden, LastHitBy, LastHitDamage, LastHitAt;
--   script attributes BotServerVersion, BotServerState ("running" / "noIsland" / "noTemplates"), BotCount.
-- v1.1: hiding spots are read from DinoIsland.TallGrass too (island 1.1 tall-grass patches, DinoBush = true), as well
--   as DinoIsland.Bushes.
-- v1.2 (user: unbitable raptor in front, raptor flung when the T-Rex jumps, T-Rex shake-off by tree ram / water):
--   * bite dip: a bot's bite swings its mouth down (0 .. 60 degrees about the neck, like BiteTest 1.3) to reach a low
--     target; the angle is written to BiteDip before BiteStartedAt (BitePose 1.1 lowers the head) and the hit check
--     uses the dipped snout. So the T-Rex bot can bite a raptor.
--   * fling guard: every Heartbeat a free (not anchored) bot's velocity is capped (horizontal 1.5 x MoveRunSpeed,
--     up 30, down 80 studs/s) and its spin to 10 rad/s, so a T-Rex landing on a raptor bot no longer launches it.
--     Diagnostic BotFlingClamps (times capped).
--   * raptor bot pounce: a raptor bot chasing a dino at least PounceSizeRatio (1.5) x its size, 8-22 studs away,
--     every BotPounceCooldown (6) s: PounceStartedAt (crouch BOT_POUNCE_WINDUP s), then a kinematic 70 studs/s lunge
--     (anchored, 2.7-stud arc) toward the target; a sphere at its snout touching one of the target's hitboxes latches
--     it there (up = surface normal, PounceTest's latch frame) and it rides that hitbox (part.CFrame * offset every
--     Heartbeat). Latched: PounceLatched / PounceLatchedAt / PounceMode "latch" / PounceLatchTarget / ObjectValue
--     PounceLatchPart (read by ShakeOffServer 1.0), damage 8 then 4 every 0.5 s to the target's Humanoid
--     (PounceHitDamage / PounceBiteAt: PounceFX 1.0 is cloned into raptor bots for the chomp + numbers). It leaps off
--     after BotLatchTime (6.7 s = a player's 100 stamina at 15/s), when the target dies, or when shaken off.
--   * shake-off (ShakeOffServer 1.0 sets ShakeOffReason / ShakeOffAt on the latched raptor): "water" = leap off;
--     "rammed" = drops off and is stunned until StunnedUntil (3 s), lying on its side like a pin, then gets up.
--     A bot with StunnedUntil in the future lies down and does nothing ("stunned").
--   * T-Rex bot shake run: while a player raptor is latched on it, the T-Rex bot runs (chase speed) for the nearest
--     tree trunk (aiming 6 studs past it, so it rams) or the nearest shore, whichever is closer ("shake").
--   Ground under a bot for lying down is found by a ray (dinos ignored), so a bot knocked off a T-Rex drops to it.
-- v1.3 (user: dedicated tree-ram button, raptors "tossed off a reasonable distance with the stun animation"):
--   * StunFX 1.0 is cloned into every bot (dizzy stars while StunnedUntil).
--   * T-Rex bot ram: while a player raptor is latched on it, when RamEnabled is true, BOT_RAM.cooldown s have passed
--     since its last ram and a tree trunk (Trunk1 / palm Trunk) is within BOT_RAM.range studs, it rams like a player:
--     RamTargetTree, RamCount + 1, RamStartedAt = server time (the ram pose on every client, IdleAnimation 1.19), stops
--     and turns to the trunk for BOT_RAM.windup s, then runs at it (Humanoid:Move, MoveRunSpeed x BOT_RAM.speedMul).
--     Contact (HumanoidRootPart or a blocking hitbox grown BOT_RAM.reach studs overlapping the tree's Trunk* / Root
--     parts, or blocked: slower than 0.3 x the charge speed after 0.25 s within 14 studs) -> RamImpactPoint,
--     RamImpactCount + 1, RamImpactAt, RamResult "hit", RamEndedAt (ShakeOffServer 1.1 knocks the raptors off),
--     a short push back and BOT_RAM.recoil s standing. No contact within BOT_RAM.maxCharge s -> RamResult "miss",
--     RamEndedAt. Cancelled (KO / pinned / stunned / tree gone) -> RamResult "cancel", RamEndedAt. Otherwise
--     (cooldown, no tree in range) the v1.2 shake run. BotState "ram"; BotRamPhase "windup" / "charge" / "recoil" /
--     "none".
--   * Raptor bot tossed: a "rammed" release with StunTossFrom / StunTossDistance / StunTossAt (ShakeOffServer 1.1) flings
--     the bot like StunClient 1.1: anchored, TOSS_TIME s along a TOSS_HEIGHT arc to StunTossDistance studs farther
--     from StunTossFrom (inside TOSS_LIMIT), facing the tree, one backward flip and a roll onto its side as it lands;
--     it then lies there until StunnedUntil and gets up as before. BotState "tossed" in the air, then "stunned".
--     Diagnostic BotTossDist (studs, 0.1 steps). Without toss attributes: the v1.2 drop.
--   * Latched bots do not collide: while a raptor bot is latched (anchored, moved onto the target every Heartbeat) its
--     colliding parts have CanCollide = false, put back when the latch ends. Before, the anchored body sat in the
--     target's way and a T-Rex player with a raptor bot on it could barely move (a 42-stud ram charge took 2.7 s
--     instead of ~0.8 s). Diagnostic BotLatchNoCollide (parts switched off for the current latch, 0 after it).
-- v1.4 (user: "there should be a pack of raptors ... traveling in groups of 3. they should try to avoid the t-rex
--   unless attacked then they gang up on him", raptors "would prefer side swipes or latches not head", "they keep
--   jumping into the water try to make this avoidable"; answers: 2 packs = 6 raptors; only the bitten raptor's pack,
--   20 s; keep ~40 studs from any T-Rex, raptor players attacked as before; flank + latch mix):
--   * Packs (script attribute BotPacksEnabled, default true; false = v1.3, one raptor per marker): PACK_COUNT packs
--     of PACK_SIZE raptors. Raptor markers sorted by name; pack k spawns at the k-th, its members on a
--     PACK_SPAWN_RING-stud ring around it (slot 1..PACK_SIZE); raptor markers after the last pack get no bot (marker
--     attribute BotPackUnused = true, false on the used ones). The T-Rex marker is unchanged. A member that is removed
--     respawns at its pack's marker in its own slot after BotRespawnTime. Bot attributes BotPack ("Pack1" ...),
--     BotPackSlot, BotPackRole ("leader" / "follower"; leader = the lowest slot that is up: not removed, KO'd, lying
--     down, pouncing or latched). Script attribute BotPacks (packs spawned).
--   * Travel together: the leader wanders as before; each other up member walks to its formation spot behind the
--     leader (follower 1 back-left, follower 2 back-right: FORMATION studs back, 0.7 x FORMATION to the side, turned
--     with the leader) at 1.15 x MoveWalkSpeed, or MoveRunSpeed when farther than CATCH_UP studs; within FOLLOW_STOP
--     studs it stands ("idle"). BotState "follow". A follower with a chase target chases it as before.
--   * Avoid the T-Rex: a pack member with a T-Rex (a player character with Species "TRex" that is not hidden, or a
--     T-Rex bot that is not KO'd) within AVOID_RADIUS studs (flat; once avoiding, until it is farther than
--     AVOID_RADIUS + AVOID_HOLD, so it does not stop and turn back at the edge) runs (MoveRunSpeed) AVOID_FLEE studs away from it:
--     of the directions 0 / +-45 / +-90 / +-135 degrees off straight away (each cut short of water), the goal that
--     ends farthest from it. BotState "avoid", BotAvoiding (its name, "" otherwise), BotTarget "". Pack members never
--     pick or keep a T-Rex player as a chase target; raptor players are chased and bitten as before. A pack leader's
--     wander goal is redrawn when it lies within AVOID_RADIUS + AVOID_HOLD of a T-Rex (diagnostic BotWanderRexSkips).
--   * Grudge: when a T-Rex player's BiteHitAt changes (BiteServer, set last on a landed bite) and its BiteHitTarget is
--     a pack member (within GRUDGE_MATCH s of server time), that pack only takes a grudge against him for GRUDGE_TIME
--     (20) s; every new bite on a member restarts it, the newest biter replaces an older one. Ends early when he dies
--     or leaves. Member attributes BotPackGrudge (player name / ""), BotPackGrudgeUntil (server time / 0).
--   * Gang up (grudge; never the head: hitbox segments Head / Neck / Jaw are left out of every reach, hit and latch
--     test): run (MoveRunSpeed x BotChaseSpeedMul) to the member's flank spot - slot 1 left / slot 2 right of his
--     Torso hitbox (FLANK_SIDE studs out from its side), slot 3 behind his Tail1 hitbox (FLANK_REAR studs back);
--     BotState "flank". Any time its snout is in reach of an allowed hitbox and the bite cooldown is over: a side bite
--     (BotState "bite"; it keeps on him for BITE_HIT_DELAY s), then it dashes RETREAT_DIST studs straight out from
--     him for RETREAT_TIME s ("retreat") and goes back to the flank spot. At the spot (within FLANK_NEAR studs, he is
--     not in water): pounce when its pounce cooldown is over, fewer than LATCH_MAX members of its pack are latched on
--     him or pouncing at him and his nearest Torso / Tail1 / Tail2 point (seen from POUNCE_AIM_UP studs above it) is
--     within BOT_POUNCE_RANGE[2] studs: the lunge flies (3D) at that point and can only latch onto his Torso /
--     Tail1-5 hitboxes (LATCH_SEGMENTS: back, flank, tail; it passes through the legs); otherwise, when the bite cooldown is over, it darts in ("dart") at his
--     nearest allowed hitbox for up to DART_MAX s.
--   * Water (raptor bots; script attribute BotAvoidWater, default true): a spot is water when the ground ray there
--     (DinoIsland.Ground only, cached per WATER_CELL-stud cell) hits "Shallows" / "Seabed", ends below WATER_Y (-0.8,
--     the water surface) or hits nothing. Every goal (wander, follow, flee, chase, search, flank, dart, retreat) is
--     cut at the last dry sample (WATER_STEP studs apart, SHORE_MARGIN samples back) before the first water on the
--     straight way there; a wander goal whose way crosses water is redrawn (up to 8 times, then the cut way home;
--     diagnostic BotWanderWetSkips). A chase / follow / flank / dart whose way is cut waits there (BotState
--     "shore"); when the cut is within DETOUR_NEAR studs of the bot and the goal itself is dry, it takes a dry
--     DETOUR_STEP-stud step instead: on one side, the smallest turn off the straight way (DETOUR_TURN .. 180
--     degrees) that is dry, so it follows the shore around a lake; the side (the smaller turn) is kept DETOUR_KEEP s
--     after each step (BotState "detour", BotDetourSide 1 / -1). No
--     pounce at a target in water or whose lunge would end in water. A leap off a latch goes the first way (0 / +-45
--     ... 180 degrees off the v1.3 way) whose LEAP_LAND-stud landing spot and way are dry. A raptor bot standing in
--     water runs to the nearest dry spot ("leaveWater"). Diagnostic BotWaterAvoids (times BotState turned "shore" /
--     "detour" / "leaveWater").
--   * Ram toss distance (user: "when i ram into a tree when latched the raptors fly so far. lets keep it nearby
--     relevant to the player"): the toss landing point was clamped to |X|, |Z| <= TOSS_LIMIT (230, the v1.0 island);
--     on the current island (IslandHalfSize 940) that dragged a raptor tossed farther out up to hundreds of studs
--     toward the middle. The clamp now uses the island's IslandWanderLimit (TOSS_LIMIT only when it is missing), so
--     the raptor lands StunTossDistance (15) studs from where it was, away from the tree. A raptor bot whose landing
--     point is water lands at the last dry point on the way (dryLine).
-- v1.5 (user: "yes fix those" - the T-Rex bot's shake run aimed at the old island's shore, and it wandered into water):
--   * Shake run to water: the "water" goal was the point 222 studs from the island centre in the bot's direction (the
--     v1.0 island's shore; on the current island that is inland, so the run never reached water). It is now the
--     nearest water spot (isWater: the same test ShakeOffServer uses - Shallows / Seabed / below the water top) on
--     rings WATER_RING_STEP .. WATER_SEARCH studs around the bot (24 directions), SHAKE_INTO studs farther in so its
--     HumanoidRootPart is over the water; searched again every SHAKE_REFRESH s or after it moved SHAKE_MOVED studs.
--     None within WATER_SEARCH: toward the island edge at IslandWanderLimit. The tree / water choice is unchanged
--     (whichever is closer). Diagnostic BotShakeWaterDist (studs to the water goal, whole).
--   * T-Rex bot keeps out of water when it is not chasing or shaking (script attribute BotTRexAvoidWater, default
--     true): wander goals are dry like the raptors' (randomDryGoal), and when it stands in water with no chase target
--     it walks to the nearest dry spot (BotState "leaveWater", BotWaterAvoids). Its chase (it may follow a player into
--     water) and the shake run (it goes into water on purpose) are unchanged.
--   * Climb out: lake beds are 10-stud terraces (Shallows tops -6.8 / -16.8 / -26.8 ...) and bots cannot jump
--     (JumpPower 0), so a bot in a lake could never walk out (the T-Rex bot was found stuck at Y -7). A bot in
--     "leaveWater" that gets less than HOP_STUCK_SPEED studs/s farther over HOP_STUCK_TIME s scrambles up: anchored, it
--     rises (first HOP_RISE of HOP_TIME s) to HOP_ARC studs above the higher of its spot and the ground HOP_DIST
--     studs (x model scale) toward the dry goal, then moves there and drops onto that ground, faced along the way;
--     repeated until it is out. BotState "hop", diagnostic BotWaterHops. Applies to raptor and T-Rex bots.
-- v1.6 (growth DINO-9, plan docs/plans/GROWTH_v1.0.md Task 5; red-team answer "size-aware bots"): bots stay adults but
--   react to a player's growth stage. A player counts as grown-up (today's behaviour) unless its character has
--   GrowthState "ready" and a GrowthStage number (GrowthServer 1.0); growth off = adult. Script attribute
--   BotSizeAwareEnabled (default true; false = v1.5 behaviour exactly).
--   * A T-Rex player below BOT_AVOID_MIN_STAGE (2 = Juvenile) is not a T-Rex to keep away from: nearestRex (pack
--     avoid) and rexNear (pack wander goals) skip it. Diagnostics: bot BotAvoidSkipSmall (times nearestRex skipped
--     one), script BotWanderSkipSmall (times rexNear skipped one).
--   * Pack members may pick and keep such a Hatchling T-Rex player as a chase target (normal chase / bite / pounce,
--     head allowed), instead of leaving every T-Rex player alone.
--   * Damage a bot deals to a player that has a growth stage, per bite / latch land / latch tick, is capped at
--     BOT_PLAYER_HIT_CAP (0.4) x that player's MaxHealth (a Hatchling raptor, 24 HP, loses 9.6 to the T-Rex bot's 25
--     bite). Diagnostic: bot BotLastHitCapped (true / false); LastHitDamage / PounceHitDamage carry the damage dealt.
-- v1.7 (ambush DINO-26, plan docs/plans/AMBUSH_v1.0.md Task 3, ADR-004; user: "This is the reason for grass and creep
--   walk"; picked option A of docs/mockups/ambush_options.html): a player's Hidden comes from ServerStorage.DinoArcade.
--   GrassCover 1.0 instead of "root inside a grass box": hidden when the head (GrassCover.top: species x
--   char:GetScale(), lower while Creeping) is at or below the grass height of the patch (attribute GrassHeight; none =
--   17), or while creeping within GrassCover.EDGE (4) studs of a patch. So a standing adult T-Rex (head 20) is seen in
--   tall grass (17) and hidden when it creeps (14). Script attribute AmbushRulesEnabled (default true; false = the v1.6
--   box test exactly, HiddenReason "legacy"). The patch list is read once at start, as the bush list.
--   Character attributes (every TICK): Hidden (same as before, new rule), HiddenReason ("inside" / "edge" / "tooTall" /
--   "open" / "legacy"), HiddenTop (head height used, 0.1), HiddenGrassHeight (grass height used, 0 = none), CoverHint
--   (true when standing in / next to grass that would hide this dino if it crept; CoverHint 1.0 shows the line).
--   Script attributes: AmbushPatches, AmbushPatchesTall (height >= 17), AmbushPatchesShort.
-- v1.8 (roaming DINO-29, plan docs/plans/ROAMING_v1.0.md Task 2, ADR-005; user: "lets just forget the scale with your growth
--   thingy and just have roaming bots on the map"; option B of docs/mockups/roaming_options.html, random spots): 9 more
--   bots in ROAM_GROUPS travel the island; the 7 marker bots above are unchanged. Groups: Roam1 / Roam2 raptor packs of
--   3, Roam3 / Roam4 lone raptors (packs of 1, so they keep the pack rules: avoid a grown T-Rex, grudge, flank; red-team
--   answer), Roam5 T-Rex (no pack). Each group has a marker part in DinoIsland.RoamMarkers (made here, invisible, not in
--   BotSpawns) that spawnBot uses, and a moving home (b.home of every member = the group's spot), so the wander, follow,
--   avoid and chase code is unchanged. Per group every TICK (ServerStorage.DinoArcade.BotRoam 1.0 picks the spots; the
--   ground is sampled with groundHit / isWater):
--     spawn  - at BotRoam.respawnSpot (>= 150 studs from every player, >= ROAM_SPAWN_AVOID 250 from the SpawnLocation),
--              then "stay";
--     stay   - ROAM_STAY 20-40 s around the spot; then BotRoam.pickSpot from the lead bot (250-650 studs, straight way dry,
--              no rise over 3 per 4 studs, >= 250 from the spawn) -> "travel"; no spot -> stay 10 s more (BotRoamPickFails);
--     travel - until the lead bot is within ROAM_ARRIVE 40 of the spot -> "stay" (BotRoamTrips); the lead moving less than
--              ROAM_STUCK_DIST 20 studs in ROAM_STUCK_TIME 25 s -> a new spot (BotRoamStuck);
--     lead   - pack: packLeader; lone bot / T-Rex: the bot; none up -> the timers wait.
--   Removed roam bot (KO -> despawn): after BotRespawnTime a pack member comes back at the group's spot when no player is
--   within 150 studs of it, else at a respawnSpot (it then catches up with its leader); a pack of 1 / the T-Rex comes back
--   at a respawnSpot, which becomes the group's spot.
--   Script attribute BotRoamEnabled (default true): false -> every roam bot is removed (no respawn), BotRoamState "off";
--   true -> the groups spawn again. Diagnostics: bot BotRoamGroup, BotRoamState ("stay" / "travel"), BotRoamSpot ("x, z"),
--   BotRoamGroupTrips (trips of its group);
--   script BotRoamState ("on" / "off"), BotRoamGroups, BotRoamBots, BotRoamTrips, BotRoamPicks, BotRoamPickFails,
--   BotRoamStuck.
--   Obstacles (found in the 5-minute Play check: a Roam1 follower stood against JungleTree_63 for over a minute, its
--   straight way to the leader blocked by the trunk; the marker bots never walk far enough to meet this):
--     sidestep - a roam bot that is wandering / following, has its walk-to point more than 12 studs away and moved less
--                than ROAM_PROBE_DIST 3 studs in ROAM_PROBE_TIME 1.5 s walks to a point ROAM_SIDESTEP_DIST 12 studs to
--                the side (+4 forward; sides alternate; a side in water is skipped) for ROAM_SIDESTEP_TIME 1.5 s, then
--                carries on (the wander / follow MoveTo goes through roamDetour). Bot BotRoamSidestepAt, script
--                BotRoamSidesteps.
--     regroup  - a pack member that is up, not the leader, and farther than ROAM_REGROUP_DIST 150 studs from its leader
--                for ROAM_REGROUP_TIME 20 s is moved to a spot 10 studs behind the leader, only when no player is within
--                150 studs of either place (nobody sees it). Script BotRoamRegroups.
-- v1.9 (bot hunting and fights DINO-31, plan docs/plans/BOTHUNT_v1.0.md, ADR-006; user: "the bots need to hunt too tho when
--   theyre in range of prey or fight if they get in range of other bot animals"; answers: predator rules, the loser flees
--   at low health, the killer eats after a kill, the nearest target wins). Who may attack whom: ServerStorage.DinoArcade.
--   BotHunt 1.0 (prey: every bot; T-Rex bot: any bot; raptor bot: raptors of another pack, a T-Rex bot only when it is its
--   pack's grudge target; no bot targets below 30% health). The player path above is unchanged; huntStep runs after
--   packStep and before it, every step:
--     flee     - DummyHealth / DummyMaxHealth < 0.3 and a bot that may attack it within FLEE_RADIUS 40: run FLEE_DIST 35
--                studs straight away (dry cut), drop the animal target (BotState "flee", BotFleeing, script BotFlees).
--     animal   - keep it while it is up, within BotLoseRange, still hostile and no allowed player is nearer; else pick when
--                there is no player target: the nearest of the allowed players (the same checks as the player pick) and
--                the hostile prey (DinoIsland.Prey) / bots within BotSightRange. A player -> the player path; an animal ->
--                chase (dryGoal) and bite when dipFor reaches it (bite only, no pounce / latch on animals; BotState "hunt"
--                for prey, "fight" for bots). The bite lands BITE_HIT_DELAY s later if the snout is still within reach + 1:
--                target DummyHealth -= the bot's bite damage, LastHitBy / LastHitDamage / LastHitAt; a bitten pack member's
--                pack takes a grudge on the biter for GRUDGE_TIME s (botGrudge: the pack fights it and nearestRex no longer
--                makes it flee from that T-Rex bot). From above 0 to 0: KilledBy = the bot's name, KilledByUserId 0,
--                KilledWith "bite", then KilledAt (players only are credited by GrowthServer / GoalServer / KillRegen).
--     eat      - after a kill, with no target: walk to the kill spot; within EAT_REACH 8 studs SurvivalKind "eat",
--                SurvivalPhase "lowering" (EAT_ENTER 1.5 s) -> "eating" (EAT_TIME 8 s) -> "rising" (EAT_RISE 0.5 s) -> "none"
--                with SurvivalPhaseAt / SurvivalEnterTime / SurvivalRiseTime (IdleAnimation 1.21 plays the eat pose) and
--                SurvivalNearCarcass = the carcass whose CarcassFrom is the kill (when it appears); a target, a hit or 25 s
--                ends it (BotState "toFood" / "eat", BotEatState).
--     regen    - huntTick: a bot not hit (DummyHealth not lowered) for 10 s heals 1% of DummyMaxHealth per second
--                (BotRegenEnabled); a hit also ends eating.
--     give up  - chasing one animal: moved < HUNT_STUCK_MOVE 3 studs in HUNT_STUCK_TIME 3 s with no bite started, or
--                HUNT_MAX_CHASE 20 s with no bite landing -> drop it and skip it for HUNT_SKIP_TIME 15 s (Play test: a
--                chicken on a 4-stud ledge held a raptor in place forever). The eat end clears SurvivalNearCarcass.
--   Script attributes: BotHuntEnabled (prey, default true), BotFightEnabled (bots, default true), BotRegenEnabled (true).
--   Diagnostics: bot BotAnimalTarget, BotAnimalBites, BotAnimalKills, BotAnimalGiveUps, BotFleeing, BotEatState; script
--   BotHuntKills, BotFightKills, BotFightBites, BotFlees, BotEats, BotHuntGiveUps.
-- v1.10 (Mecha Dino Arena class stats, MDA-3, plan docs/plans/CLASSSTATS_v1.0.md Task 3, ADR-001): Defense on bot hits.
--   hitDamage (every bot hit on a player: bite, latch land, latch tick) multiplies the damage, after the growth cap, by the
--   player character's StatDamageTakenMul (StatServer 1.0; missing -> 1) while script attribute BotDefenseEnabled (default
--   true) is not false. Diagnostic: bot BotLastHitDefenseMul.
-- v1.11 (Mecha Dino Arena scope, plan docs/plans/ARENASCOPE_v1.0.md; Kepu: ambush grass + creep off, "its not a survival
--   game anymore"): script attribute BotHidingEnabled (default true = v1.10). false -> every player gets Hidden = false,
--   HiddenReason "off", CoverHint false; neither the v1.7 grass rule nor the legacy bush rule runs.
-- v1.12 (Mecha Dino Arena territories, MDA-19, plan docs/plans/TERRITORIES_v1.0.md Task 3; Kepu: "turn off bots fighting
--   against each other and being in the same areas lets do territories basically so youre only running into t-rexes in
--   one area and only running into raptors in another"; layout A, a chasing bot stops at the border): script attribute
--   BotTerritoryEnabled (default true; false = v1.11). Zones: ServerStorage.DinoArcade.Territory 1.0 (T-Rex: the left
--   half; raptors: the right half; nobody within 300 studs of the spawn). While on:
--     home    - a marker bot whose marker is outside its species' zone stands at Territory.home (the marker mirrored
--               across x = 0) on dry ground, else on the nearest dry ground inside (rings of 20 studs, up to 400);
--     wander  - wander points outside the zone are not used (the home is the fallback);
--     roam    - roamOpts(g).inside keeps every roam group's spots and paths inside its species' zone, at least
--               ROAM_BORDER_MARGIN (15) studs from its edge (a pack spawns on a 6-stud ring) (BotRoam 1.1);
--     chase   - a player is only picked while inside the bot's zone; a chased player who leaves it is dropped
--               (BotState "border", bot BotBorderDrops, script BotBorderDrops) and the bot goes back to wandering;
--     packs   - a pack's grudge on a player outside the zone is dropped; an avoid run never picks a point outside
--               (none inside -> the home).
--   Bot fights: BotFightEnabled is false in Mecha (place attribute + BotServer.meta.json); the code is unchanged.
--   Diagnostics: bot BotTerritory (zone name, "none" while off); script BotTerritoryState ("on" / "off").
-- v1.13 (raptor pack section, MDA-23, plan docs/plans/PACKSECTION_v1.0.md Task 2, map docs/mockups/pack_section_options.png
--   option A; Kepu 2026-10-28: "how am i supposed to kill a pack of raptors. maybe just have there be individual ones in
--   the beginning" / "packs are in their own later section of the raptor half"; about 7 lone raptors; keep 4 packs of 3):
--   script attribute BotPackSectionEnabled (default true; false = v1.12, one raptor zone). While it and
--   BotTerritoryEnabled are on, a raptor's zone is a band of the raptor zone (Territory 1.1):
--     RaptorPack - bots of a pack of more than 1 (Pack1 / Pack2 at the markers, Roam1 / Roam2): z <= -190, the far half;
--     RaptorSolo - lone raptors (Roam3 / Roam4 and the extra Solo<n> groups): z > -190, the half nearer the spawn.
--   Every v1.12 territory rule (home, wander, roam spots / paths with the 15-stud margin, chase pick / border drop, pack
--   grudge, avoid runs) uses the bot's band instead of "Raptor"; a chase stops at the band line like at the border.
--   Extra lone raptors: BotSoloExtra (default 5) more roam groups Solo1..SoloN of 1 raptor, made at start while
--   BotPackSectionEnabled is on (2 + 5 = 7 lone raptors). Pack tables carry size (marker packs PACK_SIZE, roam groups
--   their size). Diagnostics: bot BotTerritory ("RaptorPack" / "RaptorSolo"); script BotPackSectionState ("on" / "off").
-- v1.14 (game speed, MDA-37; Kepu: "turn the whole speed of the game down a little bit" -> "x0.65 everyone", players and
--   bots): at spawn each bot's MoveWalkSpeed / MoveRunSpeed / MoveCreepSpeed (its template's value, else 16 / 28 / 10) is
--   kept as BotSpeedBase_<key> and written as base x ServerScriptService.ArenaRules' ArenaSpeedScale (ArenaRules 1.3,
--   default 0.65; missing -> 1), rounded to 0.1; every speed rule below reads those attributes, so walks, chases
--   (x BotChaseSpeedMul), runs and the fling guard all slow down together. A change of ArenaSpeedScale rescales the bots
--   in the game. Diagnostic: bot BotSpeedScale.
-- v1.15 (Cloak Field, MDA-51, plan docs/plans/CLOAK_v1.0.md Task 3; Kepu: bots lose you at once): a player whose
--   character CloakedUntil (server time, CloakServer 1.0) is in the future is cloaked. Script attribute BotCloakEnabled
--   (default true; false = v1.14). While on: a cloaked player is never picked as a target (target search and
--   playerAllowed, as Hidden), and a chased target that becomes cloaked is dropped on the next tick (no BotHiddenLoseTime
--   grace; BotState goes back to wandering). The T-Rex avoid checks (rexNear, nearestRex) are unchanged: only raptors
--   cloak. Diagnostics: bot BotCloakDrops; script BotCloakDrops.
-- v1.16 (pachy Bone Crest, SkillTree 1.30; Kepu 2026-10-30: "Whoever bites your dome does 40% less damage"): every bot
--   bite / pounce hit on a player (hitDamage) also takes BoneCrest.factor(player character, bot root position): a bot in
--   front of a pachy with Bone Crest does 0.80 / 0.70 / 0.60 of the damage (after the growth cap and Defense), and the
--   hit calls BoneCrest.after (CLANK; star: the bot takes 5 back off DummyHealth, once per 0.4 s). Bot diagnostic
--   BotLastHitCrestMul. Switch: script attribute BotCrestEnabled (default true, read each hit; false = 1.15).
-- v1.17 (Kepu 2026-10-30: "It only takes 5 damage back for biters. Not slashers."): hitDamage takes the hit kind: the
--   bot bite passes "bite", the bot pounce latch and its ticks pass "pounce" (BoneCrest 1.1 only reflects bites). The
--   damage maths is unchanged.
-- v1.18 (pachy Ink Shooter, MDA-128; Kepu 2026-10-30: "bots lose you"): a bot whose own InkedUntil (server time,
--   InkServer 1.0) is in the future is inked: it drops its player target on the next tick and picks no player (target
--   search, playerAllowed and the hunt picks) until the ink wears off; it wanders / hunts animals as usual meanwhile.
--   Diagnostics: bot BotInkDrops; script BotInkDrops. Switch: script attribute BotInkEnabled (default true, read each
--   tick; false = 1.17).
-- v1.19 (pachy bots; Kepu 2026-10-30: "have some pachys in the beginning right section instead of solo raptors", "They
--   will just have the basic head butt charge only 2 of them"; answers: 2 charges, 3 pachys + 4 lone raptors, a hit = 12
--   damage + shove + slow, health 90): species "Pachy" = DinoModelBuilder build of Models.PachyModelData, SPECIES.Pachy
--   (health 90, "Pachy Bot"). Roam groups Pachy1..Pachy<BotPachyCount> (size 1) take the place of the last
--   BotPachyCount lone-raptor Solo groups (5 Solo - 3 = 2, + Roam3 / Roam4 = 4 lone raptors). Zone: RaptorSolo (the
--   raptor zone when BotPackSectionEnabled is false). Water: kept dry like a raptor. No bite, no pounce, no pack /
--   hunt logic (packStep / huntStep are skipped): it chases players by the usual target rules and headbutts:
--   charges     BotPachyCharges (2); a spent charge refills after BotPachyRefill (5) s, one at a time. Next charge
--               no sooner than BotPachyCooldown (1.5) s after the last ended.
--   charge      target within BotPachyChargeRange (35) studs (flat), way dry, a charge ready -> windup BotPachyWindup
--               (0.45) s standing and turning to the target ("windup"), then a straight run at MoveRunSpeed x
--               BotPachySpeedMul (1.7) for up to BotPachyChargeTime (1.0) s ("charge"). Model stamps HeadbuttWindup /
--               HeadbuttMaxTime (= those settings), HeadbuttStartedAt (start), HeadbuttEndedAt (miss) or HeadbuttHitAt
--               (hit): IdleAnimation's HeadbuttPose and HeadbuttFX 1.2 show it on every client.
--   hit         the bot's head (Head hitbox front, else HRP front) within BotPachyReach (3) studs of the target's
--               nearest hitbox. Dome Visor up and the bot in front (BoneCrest.visorFront): BoneCrest.visorBlock(target,
--               bot, "headbutt"), nothing else ("visor"). Else damage = hitDamage(BotPachyDamage 12, "headbutt") (growth
--               cap, Defense, Bone Crest) by Humanoid:TakeDamage (an Energy Shield ForceField blocks it); unless
--               EnergyShieldUntil is in the future the player is shoved and slowed like a pachy headbutt:
--               HeadbuttSlowMul BotPachySlowMul (0.65) until + BotPachySlowTime (3) s, HeadbuttShoveFrom (bot root),
--               HeadbuttShoveDist BotPachyShove (40), HeadbuttShoveTime BotPachyShoveTime (0.35), HeadbuttShoveAt (last).
--   end         hit / visor / missed (time up) / water (dry ground ends ahead) / lost (target gone) / interrupted (KO,
--               pinned, stunned, anchored by a shove or knock).
--   no charge   target closer than BotPachyBackoff (18) studs -> walks away ("backoff"); up to 12 studs beyond it it
--               holds ("hold"); farther it closes in ("chase").
--   BotPachyNeutral (default true): other bots neither fight nor flee from pachy bots (huntStep candidates / threats).
-- Diagnostics: bot BotHeadbuttCharges, BotHeadbutts, BotHeadbuttHits, BotHeadbuttResult, HeadbuttHitDamage,
--   HeadbuttHitTarget; player HeadbuttHitBy, HeadbuttShoveResult ("shoved" / "shielded"), LastHitBy / LastHitDamage /
--   LastHitAt; script BotHeadbutts, BotHeadbuttHits, BotPachyGroups, BotPachyState ("on" / "off").
-- Switch: script attribute BotPachyEnabled (default true, read at start for the template and the groups; false = 1.18,
--   7 lone raptors).
-- v1.20 (RaptorScale 1.2 doubles the pachy bots; Studio check: a 2x pachy bot ran head-on to 7.3 studs (root to root)
--   from a 2x player pachy and still "missed" — its head went past / over the target's hitboxes without its front
--   point coming within 3 studs): the hit test takes the nearer of the head front point and the Head hitbox centre, and
--   the reach is BotPachyReach x the bot's model scale (3 -> 6 at 2x), like the player headbutt's tolerance x scale.
--   Diagnostic: bot BotHeadbuttGap (the gap at the hit / at the end of the charge, 0.1). Switch: script attribute
--   BotPachyReachScaled (default true, read each check; false = 1.19 test). Studio at 2x with reach 3 (6): hits at gaps
--   5.4 - 5.9, misses where the bodies stopped at 7.0 -> BotPachyReach default 4 (8 at 2x).
-- v1.21 (Kepu 2026-10-30: the PounceServer 1.11 headbutt-beats-pounce rules "should apply to bots"): a raptor bot's pounce
--   (its start = server time when the pounce began) ends at once, with no latch and no damage, when
--   * charging: at lunge contact the target's headbutt charge is running (HeadbuttStartedAt .. HeadbuttWindup +
--     HeadbuttMaxTime + 0.5 s, no HeadbuttEndedAt / HeadbuttHitAt since) and the bot is inside its 60-degree front cone
--     (= BoneCrest.CONE): the bot drops out of the air (unanchored) in front of the pachy, whose headbutt hits it; or
--   * headbutted: the bot's HeadbuttTakenAt (HeadbuttServer 1.10) is at or after the pounce start (wind-up or lunge): it
--     is slid back along the ground HeadbuttTakenDist studs away from HeadbuttTakenFrom over HEADBUTT_KNOCK_TIME (0.35)
--     s (anchored glide; the AI waits), then carries on.
--   Either way the pounce cooldown starts. Diagnostics: bot BotPounceCancel ("charging" / "headbutted"); script
--   BotPounceChargeBlocks, BotPounceHeadbuttCancels. Switches (script, read each check): BotPounceChargeBlockEnabled,
--   BotPounceHeadbuttCancelEnabled (default true; false = 1.20).
-- v1.22 (Herrera parts pass 2, plan docs/plans/HERRERA_PARTS_v1.0.md "Pass 2 — build map"):
--   * Strobe Frill daze (MDA-155): a bot whose DazedUntil (HerreraMovesServer 1.0) is in the future starts no bite (chase
--     and flank), no pounce (chase and flank) and no pachy charge; it keeps moving. A bite / pounce / charge already
--     running finishes. Script attribute BotDazeEnabled (default true, read each step; false = 1.21). Diagnostic: bot
--     BotDazedSkips; script BotDazedSkips.
--   * Smoke Pods (MDA-152): a player character whose SmokeHidden is true (inside its own smoke cloud) is dropped at once
--     (like a cloak) and is not picked as a target. Script attribute BotSmokeEnabled (default true, read each step; false
--     = 1.21). Diagnostics: bot BotSmokeDrops; script BotSmokeDrops.
-- v1.23 (Kepu 2026-11-02, the teno's Stomp star; TenoMovesServer 1.1): while a bot is latched, a new StaminaDrainAt on the
--   bot (set after the latch began) cuts its latch time: endAt -= StaminaDrainAmount / PounceLatchDrain (15 per s, the
--   player's stamina drain; 50 -> 3.3 s sooner), so it lets go ("tired") like a player raptor whose stamina ran out.
--   Script attribute BotLatchDrainEnabled (default true, read each step; false = 1.22). Diagnostic: bot BotLatchDrains.
-- v1.24 (teno abilities build 2, plan docs/plans/TENO_ABILITIES_v1.0.md Task 2, MDA-174; TenoMovesServer 1.3 Challenge
--   Call): a bot tagged Weak (TenoWeakUntil > now, the debuff tag; nobody is tracked):
--   * its hits on players (hitDamage: bites, latch / pin bites, pachy headbutts) x TenoWeakMul (clamped 0..1);
--   * before each step its target becomes the player whose character is named TenoMarkedBy (alive, within BotLoseRange),
--     so "bots go for you"; the usual keep / lose rules still apply after that.
--   Bot-on-bot bites are not weakened. Slows on bots stay with TenoMovesServer (its WalkSpeed scaling, as for the mortar).
--   Script attribute BotTenoTagsEnabled (default true, read at each hit / step; false = 1.23). Diagnostics: bot BotWeakMul
--   (the last weakened hit's multiplier), BotMarkedTarget (the player name, "" when none); script BotWeakHits, BotMarkRetargets.
-- v1.25 (MDA-215, plan docs/plans/TENO_TAIL_GRAB_v1.0.md Task 1; Kepu 2026-11-03 "it lags the dinos when I toss them",
--   "when I land on dinos they start to glitch"). Three guards, each its own script attribute (default true, read each step):
--   * BotGrabHoldEnabled: while the bot's TenoGrabHeldUntil (server time, TenoMovesServer 1.7) is in the future, the step does
--     nothing but BotState "grabbed" (stops walking, no lie-down, no AI; the teno's grab owns it). 1.24 lay it down at once on the grab's
--     stun (it sank for 0.3 s) and remembered the grab spot as where to get up.
--   * BotDownRefreshEnabled: standUp of a bot whose root is more than 1 stud (flat) from where it lay down re-reads the spot
--     (downFrom position, downGround) from where it is now, so a bot moved while down gets up there (1.24 rolled it back up
--     at the old spot). Diagnostic: bot BotDownRefreshes.
--   * BotOwnerGuardEnabled: a not-anchored bot whose root has a network owner (a player's client, after an anchor /
--     unanchor cycle hands it to automatic ownership) is given back to the server (SetNetworkOwner(nil)). Diagnostic:
--     script BotOwnerFixes.
--   * BotStandFixEnabled: a bot rolled onto its side (lie down, toss) went into the Humanoid FallingDown state, which it kept
--     after standUp unanchored it: the root sat HipHeight lower (sunk to its belly) for about 1.6 s, then popped up (Studio
--     log 2026-11-03: y 608.6 -> 604.4 -> 608.6 after every stun). At standUp the bot's FallingDown and Ragdoll states are
--     turned off (they stay off; bots lie down with their own roll) and a bot still in one of them is set to GettingUp.
--     Diagnostic: script BotStandFixes.
-- v1.26 (MDA-325, plan docs/plans/FIXES_2026-11-06_v1.0.md Fix 3; Kepu 2026-11-06 "A" Back Pluck): a latched bot whose
--   ShakeOffReason is "grabbed" keeps riding at its latch point while its TenoGrabPluckAt (TenoMovesServer 1.12, the teno's
--   catch time) is in the future; then the latch ends with reason "grabbed" and the bot stays anchored where it clung (no
--   leap-off velocity; BotState "grabbed") for the teno's clamp. Script attribute BotLatchGrabHoldEnabled (default true,
--   read at each step / release; false = 1.25: leap off at once). Diagnostic: script BotGrabPlucks.
-- v1.28 (MDA-357, plan docs/plans/BALANCE_PASS_v1.0.md; Kepu 2026-11-09 raptor bots "Yes, same as players"): the bot latch
--   matches the player latch (PounceServer 1.16 + RaptorModelData 1.14): it lasts BotLatchMaxTime (2.5) s and bites
--   BotLatchTickDamage (5) every BotLatchTickInterval (0.5) s after the BotLatchLandDamage (8) landing bite = 8 + 5 x 5 = 33 on a
--   target without Defense. The tick due at the end time lands first, then the latch ends ("tired"), so the 2.5 s tick counts
--   (as PounceServer 1.16's cap; 1.27 checked the end before the tick). The Teno Stomp cut (v1.23) still divides by the bot
--   model's PounceLatchDrain (32 in RaptorModelData 1.14). Switch: script attribute BotLatchBalanceEnabled (default true, read
--   at each latch; false = 1.27: BotLatchTime 6.7 s, land 8, 4 every 0.5 s, end checked first). Numbers are script attributes
--   (defaults above, read at each latch). Diagnostic: bot BotLatchTicks (tick hits in the current / last latch).
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local RunService = game:GetService("RunService")

local VERSION = "1.24"
VERSION = "1.25" -- v1.25 grab hold, get-up refresh, ownership guard
VERSION = "1.26" -- v1.26 grabbed latch: ride to the pluck, no leap-off
VERSION = "1.27" -- v1.27 Sap Wall stops bot bites / headbutts through it
VERSION = "1.28" -- v1.28 bot latch 2.5 s, 5 per tick (MDA-357)
VERSION = "1.29" -- v1.29 tree toss landing skips trees (MDA-621)
-- v1.29 (MDA-621; Kepu 2026-12-09 17:32 "Yes" to the TenoAttackServer 1.12 ground fix in the other knockback scripts): the raptor bot's toss off a rammed tree (landing only; knockBot reads DinoIsland.Ground only and is unchanged):
--   ground rays leave out Workspace.DinoIsland.Trees through ServerStorage.DinoArcade.BotGround 1.0 (measured: a bot under
--   JungleTree_57 read its canopy at y 53.0 over a root at 17.7, lift -35.3 -> slid under the map; a landing ray on a canopy
--   sets the bot on the tree top). Switch: script attribute BotServerSkipTreesEnabled (default true, read per use; false = v1.28).
--   Diagnostic: script BotServerTreeSkips (tosses whose old landing ground differed by more than 0.5 studs).
-- v1.27 (MDA-353) Sap Wall: a live Sap Wall on the attacker (or splash centre) -> target line stops the hit (ServerStorage.DinoArcade
--   SapWallBlock.between). Switch: script attribute BotServerSapWallEnabled (default true, read at each hit). Diagnostics: script
--   BotServerSapWallBlocks (count), BotServerSapWallBlockedAt (server time).
VERSION = "1.30" -- v1.30 a burrowed Teno is hidden
-- v1.30 (Teno Parts v2.0 build 2, MDA-634, plan docs/plans/TENO_PARTS_v2.0.md "Burrow hiding"; TenoMovesServer 1.25): in the "who is
--   hidden" pass, a player whose character TenoDrillUnder is true (Drill Burrow, underground) is Hidden (HiddenReason "burrow"),
--   whatever the grass says, so bots don't pick it and drop it after BotHiddenLoseTime, as any hidden player. Switch: script
--   attribute BotBurrowHiddenEnabled (default nil = on, read each tick; false = 1.29).
local sapBlocked do
	local mod
	sapBlocked = function(from, to)
		if script:GetAttribute("BotServerSapWallEnabled") == false then return false end
		if mod == nil then mod = false; pcall(function() mod = require(game:GetService("ServerStorage").DinoArcade.SapWallBlock) end) end
		if not (mod and mod.between and mod.between(from, to)) then return false end
		script:SetAttribute("BotServerSapWallBlocks", (script:GetAttribute("BotServerSapWallBlocks") or 0) + 1)
		script:SetAttribute("BotServerSapWallBlockedAt", workspace:GetServerTimeNow())
		return true
	end
	if script:GetAttribute("BotServerSapWallEnabled") == nil then script:SetAttribute("BotServerSapWallEnabled", true) end
end
if script:GetAttribute("BotLatchGrabHoldEnabled") == nil then script:SetAttribute("BotLatchGrabHoldEnabled", true) end -- v1.26
local function grabHoldOn() return script:GetAttribute("BotLatchGrabHoldEnabled") ~= false end -- v1.26
for _, k in ipairs({"BotGrabHoldEnabled", "BotDownRefreshEnabled", "BotOwnerGuardEnabled", "BotStandFixEnabled"}) do -- v1.25
	if script:GetAttribute(k) == nil then script:SetAttribute(k, true) end
end
if script:GetAttribute("BotLatchDrainEnabled") == nil then script:SetAttribute("BotLatchDrainEnabled", true) end -- v1.23
if script:GetAttribute("BotTenoTagsEnabled") == nil then script:SetAttribute("BotTenoTagsEnabled", true) end -- v1.24
local TICK = 0.1
local BITE_HIT_DELAY = 0.25
local ROLL_TIME = 0.4
local GETUP_TIME = 0.5
local BUSH_MARGIN = 0.5
local DEFAULTS = {BotSightRange = 60, BotLoseRange = 90, BotHiddenLoseTime = 2, BotWanderRadius = 60,
	BotChaseSpeedMul = 0.9, BotRespawnTime = 10, BotKORemoveTime = 2.5}
local BOT_POUNCE_WINDUP = 0.1 -- v1.2
local BOT_POUNCE_SPEED = 70   -- v1.2: studs/s
local BOT_POUNCE_RANGE = {8, 22} -- v1.2: studs (flat) to the target's HumanoidRootPart
local BOT_POUNCE_ARC = 2.7    -- v1.2: studs the lunge rises
local LATCH_STANDOFF = 2.4    -- v1.2
local DIP_MAX, DIP_STEP = 60, 5 -- v1.2
DEFAULTS.BotPounceCooldown = 6 -- v1.2
DEFAULTS.BotLatchTime = 6.7    -- v1.2
DEFAULTS.BotLatchBalanceEnabled = true -- v1.28 (MDA-357)
DEFAULTS.BotLatchMaxTime = 2.5         -- v1.28
DEFAULTS.BotLatchLandDamage = 8        -- v1.28 (= 1.27's hard-coded 8)
DEFAULTS.BotLatchTickDamage = 5        -- v1.28 (1.27: 4)
DEFAULTS.BotLatchTickInterval = 0.5    -- v1.28 (= 1.27's hard-coded 0.5)
local BOT_RAM = {windup = 0.4, range = 60, cooldown = 6, speedMul = 1.15, maxCharge = 3.5, reach = 1.5,
	recoil = 0.45, push = 12} -- v1.3 (= RamPose 1.0 / RamTest 1.0)
local TOSS_TIME, TOSS_HEIGHT, TOSS_LIMIT, TOSS_FRESH = 0.6, 6, 230, 1 -- v1.3 (= StunClient 1.1)
-- v1.4: raptor packs, T-Rex avoidance, grudge, flank attack, water
DEFAULTS.BotPacksEnabled = true
DEFAULTS.BotAvoidWater = true
local PACK_COUNT, PACK_SIZE, PACK_SPAWN_RING = 2, 3, 6
local FORMATION, CATCH_UP, FOLLOW_STOP = 7, 20, 3
local AVOID_RADIUS, AVOID_FLEE, AVOID_HOLD = 40, 35, 15
local GRUDGE_TIME, GRUDGE_MATCH = 20, 1
local FLANK_SIDE, FLANK_REAR, FLANK_NEAR = 7.5, 6, 6
local LATCH_MAX, POUNCE_AIM_UP = 2, 4
local DART_MAX = 2.5
local RETREAT_DIST, RETREAT_TIME = 10, 0.9
local NO_HEAD = {Head = true, Neck = true, Jaw = true} -- hitbox segments raptors leave alone on a T-Rex
local AIM_SEGMENTS = {Torso = true, Tail1 = true, Tail2 = true} -- what a flank pounce flies at
local LATCH_SEGMENTS = {Torso = true, Tail1 = true, Tail2 = true, Tail3 = true, Tail4 = true, Tail5 = true} -- what it can latch onto
local WATER_Y, WATER_CELL, WATER_STEP, SHORE_MARGIN = -0.8, 2, 4, 1
local LEAP_LAND = 12
local DETOUR_STEP, DETOUR_NEAR, DETOUR_TURN, DETOUR_KEEP = 20, 6, 20, 3
-- v1.5: T-Rex bot shake run to the nearest water; T-Rex bot keeps out of water while wandering
DEFAULTS.BotTRexAvoidWater = true
local WATER_RING_STEP, WATER_SEARCH, SHAKE_INTO, SHAKE_REFRESH, SHAKE_MOVED = 8, 400, 6, 2, 30
local HOP_STUCK_SPEED, HOP_STUCK_TIME, HOP_DIST, HOP_ARC, HOP_TIME, HOP_RISE = 3, 0.6, 8, 2, 0.5, 0.4
-- v1.6: size-aware bots
DEFAULTS.BotSizeAwareEnabled = true
DEFAULTS.AmbushRulesEnabled = true -- v1.7
local GrassCover = require(ServerStorage:WaitForChild("DinoArcade"):WaitForChild("GrassCover")) -- v1.7
DEFAULTS.BotRoamEnabled = true -- v1.8
local BotRoam = require(ServerStorage:WaitForChild("DinoArcade"):WaitForChild("BotRoam")) -- v1.8
DEFAULTS.BotHuntEnabled = true -- v1.9
DEFAULTS.BotFightEnabled = true -- v1.9
DEFAULTS.BotRegenEnabled = true -- v1.9
DEFAULTS.BotDefenseEnabled = true -- v1.10
DEFAULTS.BotHidingEnabled = true -- v1.11
local BotHunt = require(ServerStorage:WaitForChild("DinoArcade"):WaitForChild("BotHunt")) -- v1.9
DEFAULTS.BotTerritoryEnabled = true -- v1.12
local Territory = require(ServerStorage:WaitForChild("DinoArcade"):WaitForChild("Territory")) -- v1.12
DEFAULTS.BotPackSectionEnabled = true -- v1.13
DEFAULTS.BotSoloExtra = 5 -- v1.13
-- v1.19: pachy bots
DEFAULTS.BotPachyEnabled = true
DEFAULTS.BotPachyCount = 3
DEFAULTS.BotPachyNeutral = true
DEFAULTS.BotPachyCharges = 2
DEFAULTS.BotPachyRefill = 5
DEFAULTS.BotPachyCooldown = 1.5
DEFAULTS.BotPachyWindup = 0.45
DEFAULTS.BotPachyChargeTime = 1.0
DEFAULTS.BotPachyChargeRange = 35
DEFAULTS.BotPachySpeedMul = 1.7
DEFAULTS.BotPachyReach = 4 -- v1.20: was 3
DEFAULTS.BotPachyDamage = 12
DEFAULTS.BotPachyShove = 40
DEFAULTS.BotPachyShoveTime = 0.35
DEFAULTS.BotPachySlowMul = 0.65
DEFAULTS.BotPachySlowTime = 3
DEFAULTS.BotPachyBackoff = 18
DEFAULTS.BotPachyReachScaled = true -- v1.20
local BOT_AVOID_MIN_STAGE = 2
local BOT_PLAYER_HIT_CAP = 0.4
local SPECIES = {
	Raptor = {health = 60, biteDamage = 8, biteCooldown = 1.0, biteReach = 3, halfWidth = 0.9, displayName = "Raptor Bot"},
	TRex = {health = 200, biteDamage = 25, biteCooldown = 1.6, biteReach = 6, halfWidth = 4.5, displayName = "T-Rex Bot"},
}
SPECIES.Pachy = {health = 90, biteDamage = 0, biteCooldown = 1.0, biteReach = 0, halfWidth = 1.2, displayName = "Pachy Bot"} -- v1.19

script:SetAttribute("BotServerVersion", VERSION)
if script:GetAttribute("BotCloakEnabled") == nil then script:SetAttribute("BotCloakEnabled", true) end -- v1.15
if script:GetAttribute("BotInkEnabled") == nil then script:SetAttribute("BotInkEnabled", true) end -- v1.18
if script:GetAttribute("BotDazeEnabled") == nil then script:SetAttribute("BotDazeEnabled", true) end -- v1.22
if script:GetAttribute("BotSmokeEnabled") == nil then script:SetAttribute("BotSmokeEnabled", true) end -- v1.22
-- v1.22: Strobe Frill daze on this bot (no new attacks); counted when it holds one back
local function dazed(b)
	if script:GetAttribute("BotDazeEnabled") == false then return false end
	local u = b.model and b.model:GetAttribute("DazedUntil")
	return typeof(u) == "number" and u > workspace:GetServerTimeNow()
end
local function dazedSkip(b)
	if not dazed(b) then return false end
	b.model:SetAttribute("BotDazedSkips", (b.model:GetAttribute("BotDazedSkips") or 0) + 1)
	script:SetAttribute("BotDazedSkips", (script:GetAttribute("BotDazedSkips") or 0) + 1)
	return true
end
-- v1.22: inside its own Smoke Pods cloud
local function smoked(char)
	return script:GetAttribute("BotSmokeEnabled") ~= false and char:GetAttribute("SmokeHidden") == true
end

local function get(k)
	local v = script:GetAttribute(k)
	if v == nil then v = DEFAULTS[k] end
	return v
end
local PACHY_ON = get("BotPachyEnabled") ~= false -- v1.19 (read at start)
script:SetAttribute("BotPachyState", PACHY_ON and "on" or "off")

local island = workspace:WaitForChild("DinoIsland", 10)
if not island then
	script:SetAttribute("BotServerState", "noIsland")
	return
end
local botFolder = island:FindFirstChild("Bots")
if not botFolder then
	botFolder = Instance.new("Folder")
	botFolder.Name = "Bots"
	botFolder.Parent = island
end
local wanderLimit = island:GetAttribute("IslandWanderLimit") or 165

-- templates
local templates = {}
do
	local ok, err = pcall(function()
		local folder = ServerStorage:WaitForChild("DinoArcade", 10)
		local Builder = require(folder:WaitForChild("DinoModelBuilder"))
		local data = require(folder:WaitForChild("Models"):WaitForChild("RaptorModelData"))
		templates.Raptor = Builder.build(data, {name = "Raptor"})
	end)
	if not ok then warn("BotServer: raptor template: " .. tostring(err)) end
	if PACHY_ON then -- v1.19
		local okP, errP = pcall(function()
			local folder = ServerStorage:WaitForChild("DinoArcade", 10)
			local Builder = require(folder:WaitForChild("DinoModelBuilder"))
			local data = require(folder:WaitForChild("Models"):WaitForChild("PachyModelData"))
			templates.Pachy = Builder.build(data, {name = "Pachy"})
		end)
		if not okP then warn("BotServer: pachy template: " .. tostring(errP)) end
	end
	local sc = StarterPlayer:FindFirstChild("StarterCharacter")
	if sc then
		local was = sc.Archivable
		sc.Archivable = true
		templates.TRex = sc:Clone()
		sc.Archivable = was
	end
end
if not templates.Raptor and not templates.TRex then
	script:SetAttribute("BotServerState", "noTemplates")
	return
end

-- bushes (static): bounding boxes
local bushes = {}
for _, folderName in ipairs({"Bushes", "TallGrass"}) do -- v1.1: + TallGrass
	local bushFolder = island:FindFirstChild(folderName)
	if bushFolder then
		for _, m in ipairs(bushFolder:GetChildren()) do
			if m:IsA("Model") and m:GetAttribute("DinoBush") == true then
				local cf, size = m:GetBoundingBox()
				table.insert(bushes, {cf = cf, half = size / 2 + Vector3.new(BUSH_MARGIN, BUSH_MARGIN, BUSH_MARGIN)})
			end
		end
	end
end
-- v1.7: the same boxes with a grass height, for GrassCover
local coverPatches = {}
do
	local tall, short = 0, 0
	for _, folderName in ipairs({"Bushes", "TallGrass"}) do
		local bushFolder = island:FindFirstChild(folderName)
		if bushFolder then
			for _, m in ipairs(bushFolder:GetChildren()) do
				if m:IsA("Model") and m:GetAttribute("DinoBush") == true then
					local cf, size = m:GetBoundingBox()
					local h = m:GetAttribute("GrassHeight")
					local patch = GrassCover.patch(cf, size, type(h) == "number" and h or nil)
					table.insert(coverPatches, patch)
					if patch.height >= GrassCover.DEFAULT_HEIGHT then tall += 1 else short += 1 end
				end
			end
		end
	end
	script:SetAttribute("AmbushPatches", #coverPatches)
	script:SetAttribute("AmbushPatchesTall", tall)
	script:SetAttribute("AmbushPatchesShort", short)
end
local function inBush(pos)
	for _, b in ipairs(bushes) do
		local p = b.cf:PointToObjectSpace(pos)
		if math.abs(p.X) <= b.half.X and math.abs(p.Y) <= b.half.Y and math.abs(p.Z) <= b.half.Z then return true end
	end
	return false
end

local function flat(v) return Vector3.new(v.X, 0, v.Z) end

local function closestPoint(part, p)
	local lp = part.CFrame:PointToObjectSpace(p)
	local h = part.Size / 2
	return part.CFrame * Vector3.new(math.clamp(lp.X, -h.X, h.X), math.clamp(lp.Y, -h.Y, h.Y), math.clamp(lp.Z, -h.Z, h.Z))
end

-- the bot's snout point (front of the mouth; the server sees the rest pose)
local function snoutPoint(model)
	local head = model:FindFirstChild("Head")
	local mouth = head and head:FindFirstChild("Head_mouth")
	if mouth and mouth:IsA("BasePart") then return mouth.CFrame * Vector3.new(mouth.Size.X / 2, 0, 0) end
	local hrp = model:FindFirstChild("HumanoidRootPart")
	return hrp and hrp.Position or model:GetPivot().Position
end

-- distance from a point to a player character's nearest hitbox (HumanoidRootPart if it has none)
local function distanceTo(char, p, skip) -- v1.4: skip = set of HitboxSegment names left out
	local best = math.huge
	local hb = char:FindFirstChild("Hitboxes")
	if hb then
		for _, part in ipairs(hb:GetChildren()) do
			if part:IsA("BasePart") and not (skip and skip[part:GetAttribute("HitboxSegment")]) then
				best = math.min(best, (closestPoint(part, p) - p).Magnitude)
			end
		end
	end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if best == math.huge and hrp then best = (closestPoint(hrp, p) - p).Magnitude end
	return best
end

local function aliveChar(player)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if char and char.Parent and hum and hum.Health > 0 and hrp then return char, hum, hrp end
	return nil
end

-- v1.4: water --------------------------------------------------------------------------------------------------------
local waterParams = RaycastParams.new()
waterParams.FilterType = Enum.RaycastFilterType.Include
waterParams.FilterDescendantsInstances = {island:FindFirstChild("Ground") or island}
local waterCache = {}
local function groundHit(x, z)
	return workspace:Raycast(Vector3.new(x, 400, z), Vector3.new(0, -500, 0), waterParams)
end
local function isWater(p)
	local cx, cz = math.floor(p.X / WATER_CELL), math.floor(p.Z / WATER_CELL)
	local key = cx .. ":" .. cz
	local v = waterCache[key]
	if v == nil then
		local hit = groundHit((cx + 0.5) * WATER_CELL, (cz + 0.5) * WATER_CELL)
		v = (hit == nil) or hit.Instance.Name == "Shallows" or hit.Instance.Name == "Seabed" or hit.Position.Y < WATER_Y
		waterCache[key] = v
	end
	return v
end
-- (point, clear): `to` and true when the straight way from -> to is dry; else the dry sample SHORE_MARGIN samples
-- before the first water (flat) and false
local function dryLine(from, to)
	local a = flat(from)
	local d = flat(to) - a
	local len = d.Magnitude
	if len < 1e-3 then return to, not isWater(to) end
	local dir = d / len
	local kept = {a}
	local s = 0
	while s < len do
		s = math.min(len, s + WATER_STEP)
		local q = a + dir * s
		if isWater(q) then return kept[math.max(1, #kept - SHORE_MARGIN)], false end
		table.insert(kept, q)
	end
	return to, true
end
local function nearestDry(p)
	for r = WATER_STEP, 120, WATER_STEP do
		for i = 0, 15 do
			local a = i * math.pi / 8
			local dir = Vector3.new(math.cos(a), 0, math.sin(a))
			local q = flat(p) + dir * r
			if not isWater(q) then return q + dir * WATER_STEP end
		end
	end
	return nil
end
local function avoidsWater(b)
	return (b.species == "Raptor" or b.species == "Pachy") and get("BotAvoidWater") ~= false -- v1.19: + pachy
end
local function trexWandersDry(b) -- v1.5
	return b.species == "TRex" and get("BotTRexAvoidWater") ~= false
end
-- v1.5: nearest water spot (rings around p), SHAKE_INTO studs farther in; nil when none within WATER_SEARCH
local function nearestWater(p)
	for r = WATER_RING_STEP, WATER_SEARCH, WATER_RING_STEP do
		for i = 0, 23 do
			local a = i * math.pi / 12
			local dir = Vector3.new(math.cos(a), 0, math.sin(a))
			local q = flat(p) + dir * r
			if math.abs(q.X) <= wanderLimit + 20 and math.abs(q.Z) <= wanderLimit + 20 and isWater(q) then
				return q + dir * SHAKE_INTO
			end
		end
	end
	return nil
end
local function dryLeapDir(pos, away)
	for _, deg in ipairs({0, 45, -45, 90, -90, 135, -135, 180}) do
		local dir = CFrame.Angles(0, math.rad(deg), 0):VectorToWorldSpace(away)
		local q = flat(pos) + dir * LEAP_LAND
		local _, clear = dryLine(pos, q)
		if clear then return dir end
	end
	local q = nearestDry(pos)
	if q and flat(q - pos).Magnitude > 1e-3 then return flat(q - pos).Unit end
	return away
end
-- a dry DETOUR_STEP-stud step around water toward a dry `to`: on one side, the smallest turn off the straight way
-- (DETOUR_TURN .. 180 degrees in DETOUR_TURN steps) whose step is dry, so it follows the shore. The side is the one
-- needing the smaller turn, kept by the bot (b.detourSide) for DETOUR_KEEP s after each detour step so it does not
-- swap sides along the way; nil when no step is dry
local function detour(from, to, b)
	local base = flat(to - from)
	if base.Magnitude < 1e-3 then return nil end
	base = base.Unit
	local function first(side)
		for deg = DETOUR_TURN, 180, DETOUR_TURN do
			local dir = CFrame.Angles(0, math.rad(deg * side), 0):VectorToWorldSpace(base)
			local q = flat(from) + dir * DETOUR_STEP
			local _, clear = dryLine(from, q)
			if clear then return q, deg end
		end
		return nil, nil
	end
	local side = b and b.detourSide and os.clock() < (b.detourUntil or 0) and b.detourSide or nil
	local q = side and first(side) or nil
	if not q then
		local qa, da = first(1)
		local qb, db = first(-1)
		if qa and (not qb or da <= db) then q, side = qa, 1 else q, side = qb, -1 end
	end
	if q and b then
		b.detourSide, b.detourUntil = side, os.clock() + DETOUR_KEEP
		if b.shown.BotDetourSide ~= side then -- (show() is declared further down)
			b.shown.BotDetourSide = side
			b.model:SetAttribute("BotDetourSide", side)
		end
	end
	return q
end
-- (goal, clear, detoured): dryLine; when the way is cut within DETOUR_NEAR studs of `from` and `to` itself is dry,
-- a detour step instead of standing at the shore
local function dryGoal(from, to, b)
	local goal, clear = dryLine(from, to)
	if clear then return goal, true, false end
	if flat(goal - from).Magnitude < DETOUR_NEAR and not isWater(to) then
		local d = detour(from, to, b)
		if d then return d, false, true end
	end
	return goal, false, false
end

local bots = {} -- list of bot records
local nextIndex = {}
local packs = {} -- v1.4: {name, members = {[slot] = record}, grudge = Player?, grudgeUntil (os.clock), grudgeUntilServer}
local roamRespawn -- v1.8: set in the roam section below (despawn calls it for roam bots)
local roamDetour -- v1.8: set in the roam section below (a roam bot's sidestep point, or nil)
local botGrudgeOn -- v1.9: set before step (the bot model a pack has a grudge on, or nil)

local groundParams = RaycastParams.new() -- v1.2: ground below a bot (dinos and grass ignored)
groundParams.FilterType = Enum.RaycastFilterType.Exclude
local function groundY(hrp, hum)
	local ignore = {botFolder}
	for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ignore, pl.Character) end end
	local tg = island:FindFirstChild("TallGrass")
	if tg then table.insert(ignore, tg) end
	groundParams.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -80, 0), groundParams)
	if hit then return hit.Position.Y end
	return hrp.Position.Y - (hrp.Size.Y / 2 + hum.HipHeight)
end

-- anchored roll between standing (k = 0) and lying on its side (k = 1)
local function rollCF(b, k)
	local hrp, hum = b.hrp, b.hum
	local look = flat(b.downFrom.LookVector)
	if look.Magnitude < 1e-3 then look = Vector3.new(0, 0, -1) end
	local stand = CFrame.lookAt(b.downFrom.Position, b.downFrom.Position + look.Unit)
	local ground = b.downGround
	local lyingPos = Vector3.new(stand.X, ground + b.cfg.halfWidth, stand.Z)
	local standPos = Vector3.new(stand.X, ground + hrp.Size.Y / 2 + hum.HipHeight, stand.Z)
	local pos = standPos:Lerp(lyingPos, k)
	return CFrame.new(pos) * stand.Rotation * CFrame.Angles(0, 0, math.pi / 2 * k)
end

local function animateRoll(b, from, to, duration, done)
	local t0 = os.clock()
	local token = {}
	b.rollToken = token
	task.spawn(function()
		while b.rollToken == token and b.model.Parent do
			local u = math.min(1, (os.clock() - t0) / duration)
			local s = u * u * (3 - 2 * u)
			b.hrp.CFrame = rollCF(b, from + (to - from) * s)
			if u >= 1 then break end
			RunService.Heartbeat:Wait()
		end
		if b.rollToken == token and done then done() end
	end)
end

local function lieDown(b)
	if b.down then return end
	b.down = true
	b.hum:Move(Vector3.zero)
	b.downFrom = b.hrp.CFrame
	b.downGround = groundY(b.hrp, b.hum)
	b.hrp.Anchored = true
	animateRoll(b, 0, 1, ROLL_TIME)
end

local function standUp(b)
	b.gettingUp = true
	animateRoll(b, 1, 0, GETUP_TIME, function()
		b.hrp.Anchored = false
		pcall(function() b.hrp:SetNetworkOwner(nil) end)
		b.down, b.gettingUp = false, false
	end)
end
-- v1.25: a bot moved while it lay down gets up where it is now (see the header)
do
	local standUpV124 = standUp
	standUp = function(b)
		if script:GetAttribute("BotDownRefreshEnabled") ~= false and b.downFrom and b.hrp.Parent then
			local p, q = b.hrp.Position, b.downFrom.Position
			if Vector3.new(p.X - q.X, 0, p.Z - q.Z).Magnitude > 1 then
				b.downFrom = CFrame.new(p.X, q.Y, p.Z) * b.downFrom.Rotation
				b.downGround = groundY(b.hrp, b.hum)
				b.model:SetAttribute("BotDownRefreshes", (b.model:GetAttribute("BotDownRefreshes") or 0) + 1)
			end
		end
		if script:GetAttribute("BotStandFixEnabled") ~= false then
			pcall(function()
				local hum, ST = b.hum, Enum.HumanoidStateType
				hum:SetStateEnabled(ST.FallingDown, false)
				hum:SetStateEnabled(ST.Ragdoll, false)
				local st = hum:GetState()
				if st == ST.FallingDown or st == ST.Ragdoll then hum:ChangeState(ST.GettingUp) end
			end)
			script:SetAttribute("BotStandFixes", (script:GetAttribute("BotStandFixes") or 0) + 1)
		end
		return standUpV124(b)
	end
end

local spawnBot -- forward
local startRam -- v1.3: forward

local function despawn(b)
	b.removed = true
	b.rollToken = nil
	if b.model then b.model:Destroy() end
	if b.roamGroup and roamRespawn then roamRespawn(b) return end -- v1.8
	task.delay(get("BotRespawnTime"), function()
		if b.marker and b.marker.Parent then spawnBot(b.marker, b.pack, b.slot) end -- v1.4: + pack, slot
	end)
end

-- v1.12: territories -------------------------------------------------------------------------------------------------
local function territoryOn() return get("BotTerritoryEnabled") ~= false end
local function inZone(species, p) return not territoryOn() or Territory.inside(species, p.X, p.Z) end
-- v1.13: a raptor's band (packs far, lone raptors near); other species: their v1.12 zone
local function packSectionOn() return get("BotPackSectionEnabled") ~= false end
local function zoneFor(species, multi)
	if species == "Pachy" then return packSectionOn() and "RaptorSolo" or "Raptor" end -- v1.19
	if species == "Raptor" and packSectionOn() then return multi and "RaptorPack" or "RaptorSolo" end
	return species
end
local function botZone(b) return zoneFor(b.species, b.pack ~= nil and (b.pack.size or 1) > 1) end
script:SetAttribute("BotPackSectionState", packSectionOn() and "on" or "off")
script:GetAttributeChangedSignal("BotPackSectionEnabled"):Connect(function()
	script:SetAttribute("BotPackSectionState", packSectionOn() and "on" or "off")
end)
-- where a marker bot stands: its marker inside its zone, else the mirror, else the nearest dry ground inside
local function territoryBase(species, base)
	local h = Territory.home(species, base)
	if h == base then return base end
	if h then
		local hit = groundHit(h.X, h.Z)
		if hit and not isWater(hit.Position) then return hit.Position end
	end
	local c = h or base
	for r = 20, 400, 20 do
		for k = 0, 11 do
			local a = k * math.pi / 6
			local x, z = c.X + math.cos(a) * r, c.Z + math.sin(a) * r
			if Territory.inside(species, x, z) and math.abs(x) <= wanderLimit and math.abs(z) <= wanderLimit then
				local hit = groundHit(x, z)
				if hit and not isWater(hit.Position) then return hit.Position end
			end
		end
	end
	return base
end
script:SetAttribute("BotTerritoryState", territoryOn() and "on" or "off")
script:GetAttributeChangedSignal("BotTerritoryEnabled"):Connect(function()
	script:SetAttribute("BotTerritoryState", territoryOn() and "on" or "off")
end)
local function borderDrop(b)
	b.model:SetAttribute("BotBorderDrops", (b.model:GetAttribute("BotBorderDrops") or 0) + 1)
	script:SetAttribute("BotBorderDrops", (script:GetAttribute("BotBorderDrops") or 0) + 1)
	b.model:SetAttribute("BotState", "border")
	if b.shown then b.shown.BotState = "border" end
end

-- v1.14: game speed (ArenaRules 1.3 ArenaSpeedScale)
local BOT_SPEED_DEFAULTS = {MoveWalkSpeed = 16, MoveRunSpeed = 28, MoveCreepSpeed = 10}
local function arenaSpeedScale()
	local ar = game:GetService("ServerScriptService"):FindFirstChild("ArenaRules")
	local v = ar and tonumber(ar:GetAttribute("ArenaSpeedScale"))
	if not v or v ~= v or v <= 0 then return 1 end
	return v
end
local function botSpeedScale(model)
	local sc = arenaSpeedScale()
	for k, d in pairs(BOT_SPEED_DEFAULTS) do
		local base = model:GetAttribute("BotSpeedBase_" .. k)
		if type(base) ~= "number" then
			base = model:GetAttribute(k)
			if type(base) ~= "number" then base = d end
			model:SetAttribute("BotSpeedBase_" .. k, base)
		end
		model:SetAttribute(k, math.floor(base * sc * 10 + 0.5) / 10)
	end
	model:SetAttribute("BotSpeedScale", sc)
end
do
	local ar = game:GetService("ServerScriptService"):FindFirstChild("ArenaRules")
	if ar then
		ar:GetAttributeChangedSignal("ArenaSpeedScale"):Connect(function()
			for _, b in ipairs(bots) do
				if b.model and b.model.Parent then botSpeedScale(b.model) end
			end
		end)
	end
end

function spawnBot(marker, pack, slot) -- v1.4: + pack, slot (nil: v1.3)
	local species = marker:GetAttribute("Species")
	local template = templates[species]
	local cfg = SPECIES[species]
	if not template or not cfg then return end
	nextIndex[species] = (nextIndex[species] or 0) + 1
	local model = template:Clone()
	model.Name = ("Bot_%s_%d"):format(species, nextIndex[species])
	for _, name in ipairs({"IdleAnimation", "StatusBadges", "PounceFX", "StunFX"}) do -- v1.2: + PounceFX; v1.3: + StunFX
		local s = StarterPlayer.StarterCharacterScripts:FindFirstChild(name)
		if s then s:Clone().Parent = model end
	end
	model:SetAttribute("IsBot", true)
	model:SetAttribute("BotSpecies", species)
	model:SetAttribute("Bitable", true)
	model:SetAttribute("DummyMaxHealth", cfg.health)
	model:SetAttribute("DisplayName", cfg.displayName)
	model:SetAttribute("BiteEnabled", true)
	model:SetAttribute("BotBites", 0)
	model:SetAttribute("BotState", "idle")
	model:SetAttribute("BotTarget", "")
	if species == "Pachy" then -- v1.19: headbutt only
		model:SetAttribute("BiteEnabled", false)
		model:SetAttribute("HeadbuttWindup", get("BotPachyWindup"))
		model:SetAttribute("HeadbuttMaxTime", get("BotPachyChargeTime"))
		model:SetAttribute("BotHeadbuttCharges", math.max(1, math.floor(tonumber(get("BotPachyCharges")) or 2)))
		model:SetAttribute("BotHeadbutts", 0)
		model:SetAttribute("BotHeadbuttHits", 0)
	end
	local hrp = model:FindFirstChild("HumanoidRootPart")
	local hum = model:FindFirstChildOfClass("Humanoid")
	if not (hrp and hum) then model:Destroy() return end
	hrp.Anchored = false
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.BreakJointsOnDeath = false
	hum.UseJumpPower = true
	hum.JumpPower = 0
	hum.AutoRotate = true
	botSpeedScale(model) -- v1.14
	hum.WalkSpeed = model:GetAttribute("MoveWalkSpeed") or 16
	-- stand at the marker, random facing
	local yaw = math.rad(math.random(0, 359))
	local base = marker.Position - Vector3.new(0, marker.Size.Y / 2, 0)
	local zone = zoneFor(species, pack ~= nil and (pack.size or 1) > 1) -- v1.13: the raptor band
	if territoryOn() and marker:GetAttribute("BotRoam") ~= true then base = territoryBase(zone, base) end -- v1.12; v1.13: zone
	model:SetAttribute("BotTerritory", territoryOn() and Territory.ZONES[zone] and zone or "none") -- v1.12; v1.13: zone
	local home = flat(base) -- v1.4: a pack's home is its marker
	if pack and slot then -- v1.4: members stand on a ring around the marker
		local a = (slot - 1) * 2 * math.pi / PACK_SIZE
		local q = flat(base) + Vector3.new(math.cos(a), 0, math.sin(a)) * PACK_SPAWN_RING
		local hit = groundHit(q.X, q.Z)
		if hit and not isWater(q) then base = hit.Position end
		model:SetAttribute("BotPack", pack.name)
		model:SetAttribute("BotPackSlot", slot)
	end
	local want = CFrame.new(base + Vector3.new(0, hrp.Size.Y / 2 + hum.HipHeight + 0.2, 0)) * CFrame.Angles(0, yaw, 0)
	local offset = model:GetPivot():ToObjectSpace(hrp.CFrame)
	model:PivotTo(want * offset:Inverse())
	model:SetAttribute("BotSpawnedAt", workspace:GetServerTimeNow())
	model.Parent = botFolder
	pcall(function() hrp:SetNetworkOwner(nil) end)
	local lv = Instance.new("ObjectValue") -- v1.2: what it is latched onto (ShakeOffServer)
	lv.Name = "PounceLatchPart"
	lv.Parent = model
	table.insert(bots, {model = model, hrp = hrp, hum = hum, species = species, cfg = cfg, marker = marker,
		home = flat(base), nextBite = 0, nextPounce = 0, shown = {}})
	if pack then -- v1.4
		local rec = bots[#bots]
		rec.home, rec.pack, rec.slot = home, pack, slot
		pack.members[slot] = rec
	end
	script:SetAttribute("BotCount", #botFolder:GetChildren())
end

local function show(b, k, v)
	if b.shown[k] ~= v then
		b.shown[k] = v
		b.model:SetAttribute(k, v)
	end
end

-- v1.6: the growth stage of a player character, nil when growth does not apply to it (treated as adult)
local function growthStage(char)
	if get("BotSizeAwareEnabled") == false or char:GetAttribute("GrowthState") ~= "ready" then return nil end
	local st = char:GetAttribute("GrowthStage")
	return type(st) == "number" and st or nil
end
-- v1.6: a T-Rex player too small to be avoided (and fair game for a pack)
local function smallRex(char)
	if char:GetAttribute("Species") ~= "TRex" then return false end
	local st = growthStage(char)
	return st ~= nil and st < BOT_AVOID_MIN_STAGE
end
-- v1.6: damage a bot deals to a player character, capped by its growth (see the header)
local function hitDamage(b, char, hum, dmg, kind) -- v1.17: + kind ("bite" default / "pounce")
	local capped = false
	if growthStage(char) ~= nil then
		local cap = BOT_PLAYER_HIT_CAP * hum.MaxHealth
		if dmg > cap then dmg, capped = cap, true end
	end
	show(b, "BotLastHitCapped", capped)
	local mul = 1 -- v1.10: Defense (StatServer's StatDamageTakenMul)
	if get("BotDefenseEnabled") ~= false then
		local m = char:GetAttribute("StatDamageTakenMul")
		if type(m) == "number" and m == m and m >= 0 then mul = m end
	end
	show(b, "BotLastHitDefenseMul", mul)
	-- v1.16: Bone Crest (a bot biting a pachy's dome from the front)
	local crestMul = 1
	if get("BotCrestEnabled") ~= false then
		local ok, BC = pcall(function() return require(ServerStorage:WaitForChild("DinoArcade", 5):WaitForChild("BoneCrest", 5)) end)
		local bRoot = b.model and b.model:FindFirstChild("HumanoidRootPart")
		if ok and BC and bRoot then
			local front
			crestMul, front = BC.factor(char, bRoot.Position)
			if front and crestMul < 1 then BC.after(char, b.model, dmg * mul, dmg * mul * crestMul, kind or "bite") end
		end
	end
	show(b, "BotLastHitCrestMul", crestMul)
	return dmg * mul * crestMul
end
-- v1.24: the Weak tag (Challenge Call) cuts a bot's hits on players
local function tenoWeakMul(model)
	if script:GetAttribute("BotTenoTagsEnabled") == false or not model then return 1 end
	local u, m = model:GetAttribute("TenoWeakUntil"), model:GetAttribute("TenoWeakMul")
	if typeof(u) ~= "number" or typeof(m) ~= "number" or m ~= m or workspace:GetServerTimeNow() >= u then return 1 end
	return math.clamp(m, 0, 1)
end
do
	local hitDamageV123 = hitDamage
	hitDamage = function(b, char, hum, dmg, kind)
		local d = hitDamageV123(b, char, hum, dmg, kind)
		local wm = tenoWeakMul(b.model)
		if wm < 1 then
			d *= wm
			show(b, "BotWeakMul", wm)
			script:SetAttribute("BotWeakHits", (script:GetAttribute("BotWeakHits") or 0) + 1)
		end
		return d
	end
end

local function randomGoal(b)
	local r = get("BotWanderRadius")
	for _ = 1, 8 do
		local a = math.random() * 2 * math.pi
		local d = math.sqrt(math.random()) * r
		local p = b.home + Vector3.new(math.cos(a) * d, 0, math.sin(a) * d)
		if math.abs(p.X) <= wanderLimit and math.abs(p.Z) <= wanderLimit and inZone(botZone(b), p) then return p end -- v1.12: + zone; v1.13: band
	end
	return b.home
end

-- v1.4: is a T-Rex (player not hidden / bot not KO'd) within r studs (flat) of p?
local function rexNear(p, r)
	for _, pl in ipairs(Players:GetPlayers()) do
		local char, _, thrp = aliveChar(pl)
		if char and char:GetAttribute("Species") == "TRex" and char:GetAttribute("Hidden") ~= true
			and flat(thrp.Position - p).Magnitude <= r then
			if not smallRex(char) then return true end
			script:SetAttribute("BotWanderSkipSmall", (script:GetAttribute("BotWanderSkipSmall") or 0) + 1) -- v1.6
		end
	end
	for _, o in ipairs(bots) do
		if o.species == "TRex" and not o.removed and o.model.Parent and not o.koAt and flat(o.hrp.Position - p).Magnitude <= r then
			return true
		end
	end
	return false
end

-- v1.4: a wander goal whose straight way is dry (pack members: and not within AVOID_RADIUS + AVOID_HOLD of a T-Rex)
local function randomDryGoal(b)
	for _ = 1, 8 do
		local p = randomGoal(b)
		local _, clear = dryLine(b.hrp.Position, p)
		if clear and b.pack and rexNear(p, AVOID_RADIUS + AVOID_HOLD) then
			clear = false
			b.model:SetAttribute("BotWanderRexSkips", (b.model:GetAttribute("BotWanderRexSkips") or 0) + 1)
		elseif not clear then
			b.model:SetAttribute("BotWanderWetSkips", (b.model:GetAttribute("BotWanderWetSkips") or 0) + 1)
		end
		if clear then return p end
	end
	local cut = dryLine(b.hrp.Position, b.home)
	return cut
end

-- v1.2: snout point swung down by dip degrees about the neck (rest pose)
local function dippedSnout(model, dip)
	local p = snoutPoint(model)
	if dip <= 0 then return p end
	local neck = model:FindFirstChild("Neck")
	local pivotPart = neck and neck:FindFirstChild("Root")
	local hrp = model:FindFirstChild("HumanoidRootPart")
	if not (pivotPart and hrp) then return p end
	local fwd = flat(hrp.CFrame.LookVector)
	if fwd.Magnitude < 1e-3 then return p end
	local rot = CFrame.fromAxisAngle(fwd.Unit:Cross(Vector3.yAxis), -math.rad(dip))
	return pivotPart.Position + rot:VectorToWorldSpace(p - pivotPart.Position)
end

-- v1.2: smallest dip (degrees) that brings the snout within reach of the target; nil when none does
local function dipFor(b, char, skip) -- v1.4: + skip
	for deg = 0, DIP_MAX, DIP_STEP do
		if distanceTo(char, dippedSnout(b.model, deg), skip) <= b.cfg.biteReach then return deg end
	end
	return nil
end

local function bite(b, player, dip, skip) -- v1.4: + skip
	local now = workspace:GetServerTimeNow()
	dip = dip or 0
	b.nextBite = os.clock() + b.cfg.biteCooldown
	b.model:SetAttribute("BiteDip", dip) -- v1.2: before the start stamp
	b.model:SetAttribute("BiteStartedAt", now)
	show(b, "BotState", "bite")
	task.delay(BITE_HIT_DELAY, function()
		if b.removed or not b.model.Parent or b.down then return end
		local char, hum = aliveChar(player)
		if not char then return end
		if distanceTo(char, dippedSnout(b.model, dip), skip) > b.cfg.biteReach + 1 then return end -- v1.2: dipped; v1.4: skip
		if sapBlocked(b.model, char) then show(b, "BotBiteResult", "wall") return end -- v1.27: Sap Wall
		local dmg = hitDamage(b, char, hum, b.cfg.biteDamage) -- v1.6: growth cap
		hum:TakeDamage(dmg)
		local at = workspace:GetServerTimeNow()
		b.model:SetAttribute("BiteHitAt", at)
		b.model:SetAttribute("BotBites", (b.model:GetAttribute("BotBites") or 0) + 1)
		char:SetAttribute("LastHitBy", b.model.Name)
		char:SetAttribute("LastHitDamage", dmg)
		char:SetAttribute("LastHitAt", at)
	end)
end

-- v1.2: trunks (ram goals) and shore goal for the T-Rex bot's shake run
local trunks = {}
do
	local trees = island:FindFirstChild("Trees")
	if trees then
		for _, d in ipairs(trees:GetDescendants()) do
			if d:IsA("BasePart") and (d.Name == "Trunk1" or (d.Name == "Trunk" and d.Parent.Name:find("^Palm"))) then
				table.insert(trunks, d)
			end
		end
	end
end
local function shakeGoal(b)
	local pos = flat(b.hrp.Position)
	local best, bestD = nil, math.huge
	for _, t in ipairs(trunks) do
		if t.Parent and t.Parent.Name:find("^JungleTree") or t.Name == "Trunk" then
			local d = (flat(t.Position) - pos).Magnitude
			if d < bestD then best, bestD = t, d end
		end
	end
	local out = pos.Magnitude > 1 and pos.Unit or Vector3.new(0, 0, 1)
	-- v1.5: the nearest water (was out * 222, the v1.0 island's shore), searched again every SHAKE_REFRESH s or
	-- SHAKE_MOVED studs; none in range: toward the island edge
	local sw = b.shakeWater
	if not sw or os.clock() - sw.at > SHAKE_REFRESH or (flat(sw.from) - pos).Magnitude > SHAKE_MOVED then
		sw = {at = os.clock(), from = pos, goal = nearestWater(pos) or out * wanderLimit}
		b.shakeWater = sw
	end
	local shore = sw.goal
	local shoreD = (shore - pos).Magnitude
	show(b, "BotShakeWaterDist", math.floor(shoreD + 0.5))
	if best and bestD < shoreD then
		local tp = flat(best.Position)
		local dir = (tp - pos).Magnitude > 1 and (tp - pos).Unit or out
		return tp + dir * 6, "tree"
	end
	return shore, "water"
end

-- v1.2: is a player raptor latched onto this bot?
local function latchedByPlayer(b)
	for _, pl in ipairs(Players:GetPlayers()) do
		local c = pl.Character
		local v = c and c:FindFirstChild("PounceLatchPart")
		if c and c:GetAttribute("PounceLatched") == true and v and v.Value and v.Value:IsDescendantOf(b.model) then return true end
	end
	return false
end

-- v1.2: raptor bot pounce
local function canPounce(b, char)
	if b.species ~= "Raptor" or os.clock() < b.nextPounce then return false end
	local thrp = char:FindFirstChild("HumanoidRootPart")
	if not thrp or not char:FindFirstChild("Hitboxes") then return false end
	if char:GetExtentsSize().Magnitude < b.model:GetExtentsSize().Magnitude * (b.model:GetAttribute("PounceSizeRatio") or 1.5) then return false end
	local d = flat(thrp.Position - b.hrp.Position).Magnitude
	if avoidsWater(b) and d > 1e-3 then -- v1.4: not at a target in water, nor a lunge that would end in water
		if isWater(thrp.Position) then return false end
		local _, clear = dryLine(b.hrp.Position, b.hrp.Position + flat(thrp.Position - b.hrp.Position).Unit * math.min(d + 4, BOT_POUNCE_RANGE[2] + 4))
		if not clear then return false end
	end
	return d >= BOT_POUNCE_RANGE[1] and d <= BOT_POUNCE_RANGE[2]
end

local function startPounce(b, char, skip) -- v1.4: + skip (flank pounce: hitbox segments left out)
	b.pounce = {phase = "windup", t0 = os.clock(), char = char, skip = skip}
	b.hum:Move(Vector3.zero)
	b.model:SetAttribute("PounceStartedAt", workspace:GetServerTimeNow())
	b.pounce.startAt = workspace:GetServerTimeNow() -- v1.21
	show(b, "BotState", "pounce")
end

-- v1.3: T-Rex bot ram
local function treeParts(tree)
	local list = {}
	for _, d in ipairs(tree:GetDescendants()) do
		if d:IsA("BasePart") and (d.Name:find("^Trunk") or d.Name == "Root") then table.insert(list, d) end
	end
	return list
end

startRam = function(b)
	local model, hrp = b.model, b.hrp
	if model:GetAttribute("RamEnabled") ~= true or os.clock() < (b.nextRam or 0) then return false end
	local pos = flat(hrp.Position)
	local best, bestD = nil, BOT_RAM.range
	for _, t in ipairs(trunks) do
		if t.Parent then
			local d = (flat(t.Position) - pos).Magnitude
			if d <= bestD then best, bestD = t, d end
		end
	end
	if not best then return false end
	local look = flat(hrp.CFrame.LookVector)
	b.ram = {phase = "windup", t0 = os.clock(), trunk = best, parts = treeParts(best.Parent),
		face = look.Magnitude > 1e-3 and look.Unit or Vector3.new(0, 0, -1)}
	b.nextRam = os.clock() + BOT_RAM.cooldown
	b.hum:Move(Vector3.zero)
	model:SetAttribute("RamTargetTree", best.Parent.Name)
	model:SetAttribute("RamCount", (model:GetAttribute("RamCount") or 0) + 1)
	model:SetAttribute("RamStartedAt", workspace:GetServerTimeNow())
	show(b, "BotState", "ram")
	show(b, "BotRamPhase", "windup")
	return true
end

local function ramTouching(b)
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Include
	op.FilterDescendantsInstances = b.ram.parts
	local parts = {b.hrp}
	local hb = b.model:FindFirstChild("Hitboxes")
	if hb then
		for _, p in ipairs(hb:GetChildren()) do
			if p:IsA("BasePart") and p:GetAttribute("HitboxBlocks") == true then table.insert(parts, p) end
		end
	end
	local r = BOT_RAM.reach
	for _, p in ipairs(parts) do
		if #workspace:GetPartBoundsInBox(p.CFrame, p.Size + Vector3.new(r, r, r) * 2, op) > 0 then return true end
	end
	return false
end

local function endRam(b, result)
	local model = b.model
	local now = workspace:GetServerTimeNow()
	if result == "hit" then
		local tp = b.ram.trunk.Position
		model:SetAttribute("RamImpactPoint", Vector3.new(tp.X, b.hrp.Position.Y, tp.Z))
		model:SetAttribute("RamImpactCount", (model:GetAttribute("RamImpactCount") or 0) + 1)
		model:SetAttribute("RamImpactAt", now)
	end
	model:SetAttribute("RamResult", result)
	model:SetAttribute("RamEndedAt", now)
end

-- v1.3: raptor bot flung away from the tree (like StunClient 1.1); returns true when tossed
local botGround do -- v1.29: BotGround 1.0 (see the BotServerSkipTreesEnabled note)
	local mod
	botGround = function()
		if mod == nil then mod = false; pcall(function() mod = require(game:GetService("ServerStorage").DinoArcade.BotGround) end) end
		return mod or nil
	end
	if script:GetAttribute("BotServerSkipTreesEnabled") == nil then script:SetAttribute("BotServerSkipTreesEnabled", true) end
end
local function tossOff(b)
	local model, hrp = b.model, b.hrp
	local at, from, dist = model:GetAttribute("StunTossAt"), model:GetAttribute("StunTossFrom"), model:GetAttribute("StunTossDistance")
	if typeof(at) ~= "number" or typeof(from) ~= "Vector3" or typeof(dist) ~= "number"
		or math.abs(workspace:GetServerTimeNow() - at) > TOSS_FRESH then return false end
	local start = hrp.Position
	local away = flat(start - from)
	if away.Magnitude < 0.5 then away = -flat(hrp.CFrame.LookVector) end
	away = away.Magnitude > 1e-3 and away.Unit or Vector3.zAxis
	local land = flat(start) + away * dist
	local tossLimit = island:GetAttribute("IslandWanderLimit") or TOSS_LIMIT -- v1.4: the current island, not 230
	land = Vector3.new(math.clamp(land.X, -tossLimit, tossLimit), 0, math.clamp(land.Z, -tossLimit, tossLimit))
	if avoidsWater(b) and isWater(land) then land = flat((dryLine(start, land))) end -- v1.4: not into water
	local ignore = {botFolder}
	for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(ignore, pl.Character) end end
	local tg = island:FindFirstChild("TallGrass")
	if tg then table.insert(ignore, tg) end
	groundParams.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(Vector3.new(land.X, start.Y + 40, land.Z), Vector3.new(0, -140, 0), groundParams)
	local ground = hit and hit.Position.Y or (start.Y - (hrp.Size.Y / 2 + b.hum.HipHeight))
	if botGround() and script:GetAttribute("BotServerSkipTreesEnabled") ~= false then -- v1.29: trees left out (BotGround 1.0)
		local g2 = botGround().groundY(land.X, land.Z, start.Y + 40, 140, groundParams.FilterDescendantsInstances, start.Y - (hrp.Size.Y / 2 + b.hum.HipHeight))
		if math.abs(g2 - ground) > 0.5 then script:SetAttribute("BotServerTreeSkips", (script:GetAttribute("BotServerTreeSkips") or 0) + 1) end
		ground = g2
	end
	local landPos = Vector3.new(land.X, ground + b.cfg.halfWidth, land.Z)
	local rot = CFrame.lookAt(Vector3.zero, -away)
	b.down = true
	b.hum:Move(Vector3.zero)
	b.downFrom = CFrame.new(Vector3.new(land.X, ground, land.Z)) * rot
	b.downGround = ground
	hrp.Anchored = true
	show(b, "BotTossDist", math.floor((flat(landPos) - flat(start)).Magnitude * 10 + 0.5) / 10)
	show(b, "BotState", "tossed")
	local t0 = os.clock()
	local token = {}
	b.rollToken = token
	task.spawn(function()
		while b.rollToken == token and model.Parent do
			local u = math.min(1, (os.clock() - t0) / TOSS_TIME)
			local e = u * u * (3 - 2 * u)
			local pos = start:Lerp(landPos, u) + Vector3.new(0, 4 * TOSS_HEIGHT * u * (1 - u), 0)
			hrp.CFrame = CFrame.new(pos) * rot * CFrame.Angles(0, 0, math.pi / 2 * e) * CFrame.Angles(2 * math.pi * e, 0, 0)
			if u >= 1 then break end
			RunService.Heartbeat:Wait()
		end
		if b.rollToken == token and model.Parent then
			hrp.CFrame = rollCF(b, 1)
			show(b, "BotState", "stunned")
		end
	end)
	return true
end

-- v1.4: packs ---------------------------------------------------------------------------------------------------------
local function waterState(b, st)
	if b.shown.BotState ~= st then
		b.model:SetAttribute("BotWaterAvoids", (b.model:GetAttribute("BotWaterAvoids") or 0) + 1)
	end
	show(b, "BotState", st)
end

local function upMember(m)
	return m ~= nil and not m.removed and m.model.Parent ~= nil and not m.koAt and not m.down and not m.pounce and not m.latch
end

local function packLeader(pk)
	for slot = 1, PACK_SIZE do
		local m = pk.members[slot]
		if upMember(m) then return m end
	end
	return nil
end

local function showPack(pk)
	for _, m in pairs(pk.members) do
		if not m.removed and m.model.Parent then
			show(m, "BotPackGrudge", pk.grudge and pk.grudge.Name or "")
			show(m, "BotPackGrudgeUntil", pk.grudge and math.floor(pk.grudgeUntilServer * 10 + 0.5) / 10 or 0)
		end
	end
end

-- nearest point on a character's hitboxes: only segments in `only` (when given), never those in `skip`
local function nearestAllowed(char, p, only, skip)
	local hb = char:FindFirstChild("Hitboxes")
	if not hb then return nil end
	local best, bestD = nil, math.huge
	for _, part in ipairs(hb:GetChildren()) do
		if part:IsA("BasePart") then
			local seg = part:GetAttribute("HitboxSegment")
			if (only == nil or only[seg]) and not (skip and skip[seg]) then
				local cp = closestPoint(part, p)
				local d = (cp - p).Magnitude
				if d < bestD then best, bestD = cp, d end
			end
		end
	end
	return best, bestD
end

local function hitboxOf(char, seg)
	local hb = char:FindFirstChild("Hitboxes")
	if not hb then return nil end
	for _, part in ipairs(hb:GetChildren()) do
		if part:IsA("BasePart") and part:GetAttribute("HitboxSegment") == seg then return part end
	end
	return nil
end

local function halfAlong(part, dir) -- half extent of a part's box along a world direction
	local cf, h = part.CFrame, part.Size / 2
	return math.abs(cf.RightVector:Dot(dir)) * h.X + math.abs(cf.UpVector:Dot(dir)) * h.Y + math.abs(cf.LookVector:Dot(dir)) * h.Z
end

-- slot 1 left / slot 2 right of his Torso, slot 3 behind his Tail1 (flat)
local function flankSpot(b, char, thrp)
	local look = flat(thrp.CFrame.LookVector)
	look = look.Magnitude > 1e-3 and look.Unit or Vector3.new(0, 0, -1)
	local right = look:Cross(Vector3.yAxis)
	if b.slot == 3 then
		local tail = hitboxOf(char, "Tail1") or thrp
		return flat(tail.Position) - look * (halfAlong(tail, look) + FLANK_REAR)
	end
	local torso = hitboxOf(char, "Torso") or thrp
	local side = b.slot == 1 and -right or right
	return flat(torso.Position) + side * (halfAlong(torso, side) + FLANK_SIDE)
end

local function nearestRex(b)
	local pos = b.hrp.Position
	local best, bestD, bestPos = nil, AVOID_RADIUS + (b.avoiding and AVOID_HOLD or 0), nil
	for _, pl in ipairs(Players:GetPlayers()) do
		local char, _, thrp = aliveChar(pl)
		if char and char:GetAttribute("Species") == "TRex" and char:GetAttribute("Hidden") ~= true then
			local d = flat(thrp.Position - pos).Magnitude
			if d <= bestD then
				if smallRex(char) then -- v1.6: a Hatchling T-Rex is not avoided
					b.model:SetAttribute("BotAvoidSkipSmall", (b.model:GetAttribute("BotAvoidSkipSmall") or 0) + 1)
				else
					best, bestD, bestPos = char.Name, d, thrp.Position
				end
			end
		end
	end
	for _, o in ipairs(bots) do
		if o.species == "TRex" and not o.removed and o.model.Parent and not o.koAt
			and not (botGrudgeOn and b.pack and botGrudgeOn(b.pack) == o.model) then -- v1.9: not the T-Rex bot it fights
			local d = flat(o.hrp.Position - pos).Magnitude
			if d <= bestD then best, bestD, bestPos = o.model.Name, d, o.hrp.Position end
		end
	end
	return best, bestPos
end

local function clampLimit(p)
	return Vector3.new(math.clamp(p.X, -wanderLimit, wanderLimit), p.Y, math.clamp(p.Z, -wanderLimit, wanderLimit))
end

local function canFlankPounce(b, char)
	if os.clock() < b.nextPounce or not char:FindFirstChild("Hitboxes") then return false end
	local n = 0
	for _, m in pairs(b.pack.members) do
		if not m.removed and ((m.latch and m.latch.char == char) or (m.pounce and m.pounce.char == char)) then n += 1 end
	end
	if n >= LATCH_MAX then return false end
	local pt = nearestAllowed(char, b.hrp.Position + Vector3.new(0, POUNCE_AIM_UP, 0), AIM_SEGMENTS)
	return pt ~= nil and (pt - b.hrp.Position).Magnitude <= BOT_POUNCE_RANGE[2]
end

local function flankStep(b, player, char, thrp, now)
	local model, hum, hrp = b.model, b.hum, b.hrp
	b.target = player
	show(b, "BotTarget", player.Name)
	b.goal, b.waitUntil = nil, nil
	hum.WalkSpeed = (model:GetAttribute("MoveRunSpeed") or 28) * get("BotChaseSpeedMul")
	local f = b.flank or {phase = "spot", t0 = now}
	b.flank = f
	local wet = isWater(thrp.Position)
	if f.phase == "bite" then -- keep on him while the bite lands, then dash out
		hum:MoveTo(nearestAllowed(char, snoutPoint(model), nil, NO_HEAD) or thrp.Position)
		if now >= f.t0 + BITE_HIT_DELAY + 0.05 then
			local out = flat(hrp.Position - thrp.Position)
			out = out.Magnitude > 1e-3 and out.Unit or -flat(hrp.CFrame.LookVector).Unit
			local goal = clampLimit(flat(hrp.Position) + out * RETREAT_DIST)
			if avoidsWater(b) then goal = dryLine(hrp.Position, goal) end
			f.phase, f.t0, f.goal = "retreat", now, goal
		end
		return true
	end
	if f.phase == "retreat" then
		hum:MoveTo(f.goal)
		show(b, "BotState", "retreat")
		if now >= f.t0 + RETREAT_TIME then f.phase, f.t0 = "spot", now end
		return true
	end
	-- a side bite whenever the snout is in reach of an allowed hitbox
	if now >= b.nextBite and not dazedSkip(b) then -- v1.22: + daze
		local dip = dipFor(b, char, NO_HEAD)
		if dip then
			bite(b, player, dip, NO_HEAD)
			f.phase, f.t0 = "bite", now
			return true
		end
	end
	if f.phase == "dart" then
		local pt = nearestAllowed(char, snoutPoint(model), nil, NO_HEAD)
		if not pt or wet or now > f.t0 + DART_MAX then
			f.phase, f.t0 = "spot", now
		else
			local goal, clear, detoured = pt, true, false
			if avoidsWater(b) then goal, clear, detoured = dryGoal(hrp.Position, pt, b) end
			hum:MoveTo(goal)
			if clear then show(b, "BotState", "dart") else waterState(b, detoured and "detour" or "shore") end
			return true
		end
	end
	local spot = clampLimit(flankSpot(b, char, thrp))
	local goal, clear, detoured = spot, true, false
	if avoidsWater(b) then goal, clear, detoured = dryGoal(hrp.Position, spot, b) end
	hum:MoveTo(goal)
	if flat(spot - hrp.Position).Magnitude <= FLANK_NEAR and not wet then
		if canFlankPounce(b, char) and not dazedSkip(b) then -- v1.22: + daze
			startPounce(b, char, NO_HEAD)
			return true
		end
		if now >= b.nextBite then f.phase, f.t0 = "dart", now end
	end
	if clear then show(b, "BotState", "flank") else waterState(b, detoured and "detour" or "shore") end
	return true
end

-- grudge -> flank; a T-Rex near -> avoid; returns true when it handled this tick
local function packStep(b, now)
	local model, hum, hrp = b.model, b.hum, b.hrp
	local pk = b.pack
	if pk.grudge then
		local gChar, _, gHrp = aliveChar(pk.grudge)
		if gChar and not inZone(botZone(b), gHrp.Position) then gChar = nil end -- v1.12: not over the border; v1.13: band
		if gChar then
			show(b, "BotAvoiding", "")
			return flankStep(b, pk.grudge, gChar, gHrp, now)
		end
		pk.grudge = nil
	end
	b.flank = nil
	local rex, rexPos = nearestRex(b)
	b.avoiding = rex
	show(b, "BotAvoiding", rex or "")
	if not rex then return false end
	local away = flat(hrp.Position - rexPos)
	if away.Magnitude < 1e-3 then away = -flat(hrp.CFrame.LookVector) end
	away = away.Magnitude > 1e-3 and away.Unit or Vector3.zAxis
	local best, bestScore = nil, -math.huge
	for _, deg in ipairs({0, 45, -45, 90, -90, 135, -135}) do
		local dir = CFrame.Angles(0, math.rad(deg), 0):VectorToWorldSpace(away)
		local goal = clampLimit(flat(hrp.Position) + dir * AVOID_FLEE)
		if avoidsWater(b) then goal = dryLine(hrp.Position, goal) end
		local score = flat(goal - rexPos).Magnitude
		if score > bestScore + 0.5 and inZone(botZone(b), goal) then best, bestScore = goal, score end -- v1.12: + zone; v1.13: band
	end
	best = best or b.home -- v1.12
	b.goal, b.waitUntil, b.target = nil, nil, nil
	show(b, "BotTarget", "")
	hum.WalkSpeed = model:GetAttribute("MoveRunSpeed") or 28
	hum:MoveTo(best)
	show(b, "BotState", "avoid")
	return true
end

-- v1.5: scramble up out of a lake toward goal (see the header)
local function hopToward(b, goal)
	local model, hrp, hum = b.model, b.hrp, b.hum
	local from = hrp.Position
	local d = flat(goal - from)
	if d.Magnitude < 1e-3 then return end
	local dir = d.Unit
	local q = flat(from) + dir * math.min(HOP_DIST * (model:GetScale() or 1), d.Magnitude)
	local hit = groundHit(q.X, q.Z)
	if not hit then return end
	local to = Vector3.new(q.X, hit.Position.Y + hrp.Size.Y / 2 + hum.HipHeight + 0.2, q.Z)
	local peakY = math.max(from.Y, to.Y) + HOP_ARC
	local rot = CFrame.lookAt(Vector3.zero, dir).Rotation
	b.hopping = true
	hum:Move(Vector3.zero)
	hrp.Anchored = true
	model:SetAttribute("BotWaterHops", (model:GetAttribute("BotWaterHops") or 0) + 1)
	show(b, "BotState", "hop")
	local t0 = os.clock()
	task.spawn(function()
		while model.Parent and not b.removed do
			local u = math.min(1, (os.clock() - t0) / HOP_TIME)
			local pos
			if u < HOP_RISE then
				local k = u / HOP_RISE
				pos = Vector3.new(from.X, from.Y + (peakY - from.Y) * k * (2 - k), from.Z)
			else
				local k = (u - HOP_RISE) / (1 - HOP_RISE)
				local xz = flat(from):Lerp(flat(to), k)
				pos = Vector3.new(xz.X, peakY + (to.Y - peakY) * k * k, xz.Z)
			end
			hrp.CFrame = CFrame.new(pos) * rot
			if u >= 1 then break end
			RunService.Heartbeat:Wait()
		end
		if model.Parent and not b.removed and not b.down then
			hrp.Anchored = false
			pcall(function() hrp:SetNetworkOwner(nil) end)
		end
		b.hopping = false
	end)
end

-- a follower walks to its spot behind the leader
local function followStep(b, leader)
	local hum, hrp = b.hum, b.hrp
	local look = flat(leader.hrp.CFrame.LookVector)
	look = look.Magnitude > 1e-3 and look.Unit or Vector3.new(0, 0, -1)
	local right = look:Cross(Vector3.yAxis)
	local rank = 0
	for slot = 1, PACK_SIZE do
		local m = b.pack.members[slot]
		if m == b then break end
		if m ~= leader and upMember(m) then rank += 1 end
	end
	local side = (rank % 2 == 0) and -1 or 1
	local back = 1 + math.floor(rank / 2)
	local spot = clampLimit(flat(leader.hrp.Position) - look * (FORMATION * back) + right * (side * FORMATION * 0.7))
	local goal, clear, detoured = spot, true, false
	if avoidsWater(b) then goal, clear, detoured = dryGoal(hrp.Position, spot, b) end
	b.goal, b.waitUntil = nil, nil
	local d = flat(goal - hrp.Position).Magnitude
	if d <= FOLLOW_STOP then
		hum:Move(Vector3.zero)
		show(b, "BotState", "idle")
		return
	end
	local walk = b.model:GetAttribute("MoveWalkSpeed") or 16
	hum.WalkSpeed = d > CATCH_UP and (b.model:GetAttribute("MoveRunSpeed") or 28) or walk * 1.15
	hum:MoveTo(roamDetour and roamDetour(b) or goal) -- v1.8: roam sidestep
	if clear then show(b, "BotState", "follow") else waterState(b, detoured and "detour" or "shore") end
end

-- v1.9: hunting prey and fighting bots ----------------------------------------------------------------------------
local FLEE_RADIUS, FLEE_DIST = 40, 35
local EAT_REACH, EAT_ENTER, EAT_TIME, EAT_RISE, EAT_GIVEUP = 8, 1.5, 8, 0.5, 25
local HUNT_STUCK_TIME, HUNT_STUCK_MOVE, HUNT_MAX_CHASE, HUNT_SKIP_TIME = 3, 3, 20, 15
local function hbump(k) script:SetAttribute(k, (script:GetAttribute(k) or 0) + 1) end
for _, k in ipairs({"BotHuntKills", "BotFightKills", "BotFightBites", "BotFlees", "BotEats", "BotHuntGiveUps"}) do
	script:SetAttribute(k, 0)
end
local function skipped(b, model, now)
	return b.huntSkip ~= nil and (b.huntSkip[model] or 0) > now
end
local function hpFracOf(model)
	local max = model:GetAttribute("DummyMaxHealth") or 0
	if max <= 0 then return 1 end
	return math.clamp((model:GetAttribute("DummyHealth") or max) / max, 0, 1)
end
botGrudgeOn = function(pk)
	if pk and pk.botGrudge and pk.botGrudge.Parent and os.clock() < (pk.botGrudgeUntil or 0) then return pk.botGrudge end
	return nil
end
local function recOf(model)
	for _, o in ipairs(bots) do
		if o.model == model and not o.removed then return o end
	end
	return nil
end
local function botDesc(o)
	local g = botGrudgeOn(o.pack)
	return {kind = "bot", id = o.model.Name, species = o.species, pack = o.pack and o.pack.name, hpFrac = hpFracOf(o.model),
		grudge = g and g.Name}
end
local function animalUp(model)
	return model ~= nil and model.Parent ~= nil and model:GetAttribute("DummyState") ~= "ko"
		and (model:GetAttribute("DummyHealth") or 1) > 0 and model:FindFirstChild("HumanoidRootPart") ~= nil
end
local function animalDesc(model)
	if model:GetAttribute("IsPrey") == true then
		if get("BotHuntEnabled") == false then return nil end
		return {kind = "prey", id = model.Name, species = model:GetAttribute("PreyKind")}
	end
	if get("BotFightEnabled") == false then return nil end
	local o = recOf(model)
	return o and botDesc(o) or nil
end
-- v1.15: Cloak Field active on this character
local function cloaked(char)
	if script:GetAttribute("BotCloakEnabled") == false then return false end
	local u = char:GetAttribute("CloakedUntil")
	return typeof(u) == "number" and u > workspace:GetServerTimeNow()
end
-- v1.18: this bot is inked (Ink Shooter)
local function inked(b)
	if script:GetAttribute("BotInkEnabled") == false then return false end
	local u = b.model and b.model:GetAttribute("InkedUntil")
	return typeof(u) == "number" and u > workspace:GetServerTimeNow()
end
-- v1.31 (Troodon Parts Rework v1.0 Task 3, MDA-655): a player whose TrooRiftHiddenUntil (server time, TrooMovesServer 1.17: placing
--   or travelling a Portal Rift) is ahead is not a target, at any range. Switch: script attribute BotRiftHiddenEnabled (default
--   true, read per check; false = 1.30).
if script:GetAttribute("BotRiftHiddenEnabled") == nil then script:SetAttribute("BotRiftHiddenEnabled", true) end
local function riftHidden(char)
	return script:GetAttribute("BotRiftHiddenEnabled") ~= false
		and (tonumber(char:GetAttribute("TrooRiftHiddenUntil")) or 0) > workspace:GetServerTimeNow()
end
local function playerAllowed(b, char)
	return char:GetAttribute("Hidden") ~= true and not cloaked(char) -- v1.15
		and not riftHidden(char) -- v1.31
		and not smoked(char) -- v1.22
		and not inked(b) -- v1.18
		and not (b.pack and get("BotPacksEnabled") and char:GetAttribute("Species") == "TRex" and not smallRex(char))
end
local function nearestPlayerDist(b)
	local best = math.huge
	for _, player in ipairs(Players:GetPlayers()) do
		local char, _, thrp = aliveChar(player)
		if char and playerAllowed(b, char) then best = math.min(best, flat(thrp.Position - b.hrp.Position).Magnitude) end
	end
	return best
end
local function setEatPhase(b, phase)
	local m = b.model
	m:SetAttribute("SurvivalKind", "eat")
	m:SetAttribute("SurvivalEnterTime", EAT_ENTER)
	m:SetAttribute("SurvivalRiseTime", EAT_RISE)
	m:SetAttribute("SurvivalPhaseAt", workspace:GetServerTimeNow())
	m:SetAttribute("SurvivalPhase", phase)
	show(b, "BotEatState", phase)
end
local function stopEat(b)
	local e = b.eat
	if not e then return end
	b.eat = nil
	if e.phase and e.phase ~= "none" then setEatPhase(b, "none") else show(b, "BotEatState", "none") end
	b.model:SetAttribute("SurvivalNearCarcass", nil)
end
local function eatStep(b, now)
	local e = b.eat
	local hum, hrp = b.hum, b.hrp
	if now - e.at > EAT_GIVEUP and not e.phase then stopEat(b) return false end
	if not e.phase then
		if flat(hrp.Position - e.pos).Magnitude > EAT_REACH then
			hum.WalkSpeed = b.model:GetAttribute("MoveWalkSpeed") or 16
			hum:MoveTo(e.pos)
			b.goal, b.waitUntil = nil, nil
			show(b, "BotState", "toFood")
			show(b, "BotEatState", "toFood")
			return true
		end
		e.phase, e.phaseAt = "lowering", now
		setEatPhase(b, "lowering")
		hbump("BotEats")
	end
	if not e.carcass then
		local f = workspace:FindFirstChild("DinoCarcasses")
		for _, c in ipairs(f and f:GetChildren() or {}) do
			if c:GetAttribute("CarcassFrom") == e.from then
				e.carcass = c.Name
				b.model:SetAttribute("SurvivalNearCarcass", c.Name)
				break
			end
		end
	end
	if e.phase == "lowering" and now - e.phaseAt >= EAT_ENTER then
		e.phase, e.phaseAt = "eating", now
		setEatPhase(b, "eating")
	elseif e.phase == "eating" and now - e.phaseAt >= EAT_TIME then
		e.phase, e.phaseAt = "rising", now
		setEatPhase(b, "rising")
	elseif e.phase == "rising" and now - e.phaseAt >= EAT_RISE then
		e.phase = "none"
		setEatPhase(b, "none")
		b.eat = nil
		b.model:SetAttribute("SurvivalNearCarcass", nil)
		return false
	end
	hum:Move(Vector3.zero)
	hum:MoveTo(hrp.Position)
	b.goal, b.waitUntil = nil, nil
	show(b, "BotState", "eat")
	return true
end
local function biteAnimal(b, target, dip, fight)
	b.nextBite = os.clock() + b.cfg.biteCooldown
	b.animalBiteAt = os.clock()
	b.model:SetAttribute("BiteDip", dip)
	b.model:SetAttribute("BiteStartedAt", workspace:GetServerTimeNow())
	show(b, "BotState", "bite")
	task.delay(BITE_HIT_DELAY, function()
		if b.removed or not b.model.Parent or b.down or b.koAt then return end
		if not animalUp(target) then return end
		if distanceTo(target, dippedSnout(b.model, dip)) > b.cfg.biteReach + 1 then return end
		if sapBlocked(b.model, target) then return end -- v1.27: Sap Wall
		local hp = target:GetAttribute("DummyHealth") or 0
		local dmg = b.cfg.biteDamage
		local at = workspace:GetServerTimeNow()
		target:SetAttribute("LastHitBy", b.model.Name)
		target:SetAttribute("LastHitDamage", dmg)
		target:SetAttribute("LastHitAt", at)
		b.model:SetAttribute("BiteHitAt", at)
		b.animalHitAt = os.clock()
		b.model:SetAttribute("BotAnimalBites", (b.model:GetAttribute("BotAnimalBites") or 0) + 1)
		if fight then hbump("BotFightBites") end
		local trec = recOf(target)
		if trec and trec.pack then
			trec.pack.botGrudge = b.model
			trec.pack.botGrudgeUntil = os.clock() + GRUDGE_TIME
		end
		local left = math.max(0, hp - dmg)
		target:SetAttribute("DummyHealth", left)
		if hp > 0 and left <= 0 then
			target:SetAttribute("KilledBy", b.model.Name)
			target:SetAttribute("KilledByUserId", 0)
			target:SetAttribute("KilledWith", "bite")
			target:SetAttribute("KilledAt", workspace:GetServerTimeNow())
			b.model:SetAttribute("BotAnimalKills", (b.model:GetAttribute("BotAnimalKills") or 0) + 1)
			hbump(fight and "BotFightKills" or "BotHuntKills")
			local thrp = target:FindFirstChild("HumanoidRootPart")
			b.eat = {pos = thrp and thrp.Position or b.hrp.Position, from = target.Name, at = os.clock()}
		end
	end)
end
local function pachyNeutral(o) return o.species == "Pachy" and get("BotPachyNeutral") ~= false end -- v1.19
local function huntStep(b, now)
	local hunt, fightOn = get("BotHuntEnabled") ~= false, get("BotFightEnabled") ~= false
	if not hunt and not fightOn then
		if b.animal then b.animal = nil show(b, "BotAnimalTarget", "") end
		stopEat(b)
		return false
	end
	local hum, hrp = b.hum, b.hrp
	local me = botDesc(b)
	-- flee
	if fightOn and BotHunt.shouldFlee(me.hpFrac) then
		local threat, td = nil, FLEE_RADIUS
		for _, o in ipairs(bots) do
			if o ~= b and not o.removed and o.model.Parent and not o.koAt and not pachyNeutral(o) then -- v1.19: + neutral
				local d = flat(o.hrp.Position - hrp.Position).Magnitude
				if d <= td and BotHunt.hostile(botDesc(o), me) then threat, td = o, d end
			end
		end
		if threat then
			b.animal = nil
			show(b, "BotAnimalTarget", "")
			stopEat(b)
			local away = flat(hrp.Position - threat.hrp.Position)
			away = away.Magnitude > 1e-3 and away.Unit or Vector3.xAxis
			local goal = clampLimit(flat(hrp.Position) + away * FLEE_DIST)
			if avoidsWater(b) then goal = dryLine(hrp.Position, goal) end
			hum.WalkSpeed = b.model:GetAttribute("MoveRunSpeed") or 28
			hum:MoveTo(goal)
			b.goal, b.waitUntil = nil, nil
			show(b, "BotState", "flee")
			if not b.fleeing then
				b.fleeing = true
				show(b, "BotFleeing", true)
				hbump("BotFlees")
			end
			return true
		end
	end
	if b.fleeing then
		b.fleeing = false
		show(b, "BotFleeing", false)
	end
	-- keep / lose the animal target
	local t = b.animal
	if t then
		local tdesc = animalUp(t) and animalDesc(t) or nil
		local tdist = tdesc and flat(t.HumanoidRootPart.Position - hrp.Position).Magnitude or math.huge
		if not tdesc or tdist > get("BotLoseRange") or not BotHunt.hostile(me, tdesc) or nearestPlayerDist(b) < tdist then
			t = nil
		end
	end
	if not t and b.target then
		b.animal = nil
		show(b, "BotAnimalTarget", "")
		return false
	end
	-- pick: the nearest of the allowed players and the hostile animals
	if not t then
		local cands = {}
		for _, player in ipairs(Players:GetPlayers()) do
			local char, _, thrp = aliveChar(player)
			if char then
				table.insert(cands, {desc = {kind = "player", id = player.Name}, dist = flat(thrp.Position - hrp.Position).Magnitude,
					allowed = playerAllowed(b, char)})
			end
		end
		if hunt then
			local pf = island:FindFirstChild("Prey")
			for _, m in ipairs(pf and pf:GetChildren() or {}) do
				if m:IsA("Model") and animalUp(m) and not skipped(b, m, now) then
					table.insert(cands, {desc = {kind = "prey", id = m.Name, species = m:GetAttribute("PreyKind")},
						dist = flat(m.HumanoidRootPart.Position - hrp.Position).Magnitude, model = m})
				end
			end
		end
		if fightOn then
			for _, o in ipairs(bots) do
				if o ~= b and not o.removed and o.model.Parent and not o.koAt and animalUp(o.model)
					and not skipped(b, o.model, now) and not pachyNeutral(o) then -- v1.19: + neutral
					table.insert(cands, {desc = botDesc(o), dist = flat(o.hrp.Position - hrp.Position).Magnitude, model = o.model})
				end
			end
		end
		local i = BotHunt.nearest(me, cands, get("BotSightRange"))
		if i and cands[i].model then t = cands[i].model end
	end
	b.animal = t
	show(b, "BotAnimalTarget", t and t.Name or "")
	if not t then
		if b.eat and not b.target and nearestPlayerDist(b) > get("BotSightRange") then return eatStep(b, now) end
		return false
	end
	stopEat(b)
	-- give up on an animal it cannot reach
	local hc = b.huntCheck
	if not hc or hc.target ~= t then
		b.huntCheck = {target = t, at = now, pos = hrp.Position, since = now}
	elseif now - hc.at >= HUNT_STUCK_TIME then
		local stuck = flat(hrp.Position - hc.pos).Magnitude < HUNT_STUCK_MOVE and (b.animalBiteAt or -math.huge) < hc.at
		local long = now - hc.since >= HUNT_MAX_CHASE and (b.animalHitAt or -math.huge) < now - HUNT_MAX_CHASE
		if stuck or long then
			b.huntSkip = b.huntSkip or {}
			for k, v in pairs(b.huntSkip) do
				if v <= now then b.huntSkip[k] = nil end
			end
			b.huntSkip[t] = now + HUNT_SKIP_TIME
			b.huntCheck, b.animal = nil, nil
			show(b, "BotAnimalTarget", "")
			b.model:SetAttribute("BotAnimalGiveUps", (b.model:GetAttribute("BotAnimalGiveUps") or 0) + 1)
			hbump("BotHuntGiveUps")
			return false
		end
		hc.at, hc.pos = now, hrp.Position
	end
	b.goal, b.waitUntil = nil, nil
	hum.WalkSpeed = (b.model:GetAttribute("MoveRunSpeed") or 28) * get("BotChaseSpeedMul")
	local tp = t.HumanoidRootPart.Position
	local goal, clear, detoured = tp, true, false
	if avoidsWater(b) then goal, clear, detoured = dryGoal(hrp.Position, tp, b) end
	hum:MoveTo(goal)
	local fight = t:GetAttribute("IsPrey") ~= true
	local dip = now >= b.nextBite and dipFor(b, t) or nil
	if dip then
		biteAnimal(b, t, dip, fight)
	elseif now >= b.nextBite - b.cfg.biteCooldown + 0.6 then
		if clear then show(b, "BotState", fight and "fight" or "hunt") else waterState(b, detoured and "detour" or "shore") end
	end
	return true
end
-- regen + hits end eating (main loop)
local function huntTick()
	local now = os.clock()
	local regenOn = get("BotRegenEnabled") ~= false
	for _, o in ipairs(bots) do
		if not o.removed and o.model.Parent and not o.koAt then
			local m = o.model
			local hp, max = m:GetAttribute("DummyHealth"), m:GetAttribute("DummyMaxHealth")
			if type(hp) == "number" and type(max) == "number" then
				if o.lastHp and hp < o.lastHp - 1e-6 then
					o.lastHitAt = now
					stopEat(o)
				end
				if regenOn and hp > 0 and hp < max then
					local nh = BotHunt.regen(hp, max, now - (o.lastHitAt or -math.huge), TICK)
					if nh ~= hp then m:SetAttribute("DummyHealth", nh) hp = nh end
				end
				o.lastHp = hp
			end
		end
	end
end

-- v1.19: pachy bot headbutt ------------------------------------------------------------------------------------------
local function pachyMax() return math.max(1, math.floor(tonumber(get("BotPachyCharges")) or 2)) end
local function pachyRefill(b, now)
	local max = pachyMax()
	if b.hbCharges == nil then b.hbCharges = max end
	if b.hbCharges < max then
		if not b.hbRefillAt then b.hbRefillAt = now + get("BotPachyRefill") end
		if now >= b.hbRefillAt then
			b.hbCharges += 1
			b.hbRefillAt = b.hbCharges < max and now + get("BotPachyRefill") or nil
		end
	else
		b.hbCharges, b.hbRefillAt = max, nil
	end
	show(b, "BotHeadbuttCharges", b.hbCharges)
end
local function botHeadPos(b)
	local fwd = flat(b.hrp.CFrame.LookVector)
	fwd = fwd.Magnitude > 1e-3 and fwd.Unit or Vector3.zAxis
	local hb = b.model:FindFirstChild("Hitboxes")
	if hb then
		for _, p in ipairs(hb:GetChildren()) do
			if p:IsA("BasePart") and p:GetAttribute("HitboxSegment") == "Head" then
				return p.Position + fwd * (math.max(p.Size.X, p.Size.Y, p.Size.Z) / 2)
			end
		end
	end
	return b.hrp.Position + fwd * (b.hrp.Size.Z / 2)
end
local pachyCrest -- BoneCrest, loaded on first use
local function crestMod()
	if pachyCrest == nil then
		pachyCrest = false
		pcall(function() pachyCrest = require(ServerStorage:WaitForChild("DinoArcade", 5):WaitForChild("BoneCrest", 5)) end)
	end
	return pachyCrest or nil
end
local function pachyHit(b, char, hum)
	local model, root = b.model, b.hrp
	local t = workspace:GetServerTimeNow()
	if sapBlocked(root, char) then return "wall" end -- v1.27: Sap Wall
	local BC = crestMod()
	if BC and BC.visorFront(char, root.Position) then -- Dome Visor up, bot in front
		BC.visorBlock(char, model, "headbutt")
		return "visor"
	end
	local dmg = hitDamage(b, char, hum, get("BotPachyDamage"), "headbutt")
	hum:TakeDamage(dmg)
	local shielded = (tonumber(char:GetAttribute("EnergyShieldUntil")) or 0) > t
	if not shielded then
		char:SetAttribute("HeadbuttSlowMul", get("BotPachySlowMul"))
		char:SetAttribute("HeadbuttSlowUntil", t + get("BotPachySlowTime"))
		char:SetAttribute("HeadbuttShoveFrom", root.Position)
		char:SetAttribute("HeadbuttShoveDist", get("BotPachyShove"))
		char:SetAttribute("HeadbuttShoveTime", get("BotPachyShoveTime"))
		char:SetAttribute("HeadbuttShoveAt", t) -- last: HeadbuttShove client pushes the body
	end
	char:SetAttribute("HeadbuttShoveResult", shielded and "shielded" or "shoved")
	char:SetAttribute("HeadbuttHitBy", model.Name)
	char:SetAttribute("LastHitBy", model.Name)
	char:SetAttribute("LastHitDamage", dmg)
	char:SetAttribute("LastHitAt", t)
	model:SetAttribute("HeadbuttHitDamage", math.floor(dmg + 0.5))
	model:SetAttribute("HeadbuttHitTarget", char.Name)
	model:SetAttribute("BotHeadbuttHits", (model:GetAttribute("BotHeadbuttHits") or 0) + 1)
	model:SetAttribute("HeadbuttHitAt", t) -- last: HeadbuttPose impact / HeadbuttFX 1.2 react to this one
	script:SetAttribute("BotHeadbuttHits", (script:GetAttribute("BotHeadbuttHits") or 0) + 1)
	return shielded and "shielded" or "hit"
end
local function endPachyCharge(b, c, result)
	if b.charge ~= c then return end
	b.charge = nil
	b.nextHeadbutt = os.clock() + get("BotPachyCooldown")
	if b.hum.Parent and b.hrp.Parent then
		b.hum.WalkSpeed = b.model:GetAttribute("MoveRunSpeed") or 28
		b.hum:MoveTo(b.hrp.Position)
	end
	show(b, "BotHeadbuttResult", result)
	if result ~= "hit" and result ~= "shielded" and b.model.Parent then
		b.model:SetAttribute("HeadbuttEndedAt", workspace:GetServerTimeNow())
	end
end
local function startPachyCharge(b, player)
	local model, hum, hrp = b.model, b.hum, b.hrp
	local c = {}
	b.charge = c
	b.hbCharges = math.max(0, (b.hbCharges or pachyMax()) - 1)
	if not b.hbRefillAt then b.hbRefillAt = os.clock() + get("BotPachyRefill") end
	show(b, "BotHeadbuttCharges", b.hbCharges)
	model:SetAttribute("BotHeadbutts", (model:GetAttribute("BotHeadbutts") or 0) + 1)
	script:SetAttribute("BotHeadbutts", (script:GetAttribute("BotHeadbutts") or 0) + 1)
	local windup, maxTime = math.max(0, get("BotPachyWindup")), math.max(0.1, get("BotPachyChargeTime"))
	model:SetAttribute("HeadbuttWindup", windup)
	model:SetAttribute("HeadbuttMaxTime", maxTime)
	hum:MoveTo(hrp.Position)
	show(b, "BotState", "windup")
	model:SetAttribute("HeadbuttStartedAt", workspace:GetServerTimeNow()) -- last: clients start the pose
	task.spawn(function()
		local function up()
			return b.charge == c and not b.removed and model.Parent ~= nil and not b.koAt and not b.down
				and model:GetAttribute("DummyState") ~= "ko" and model:GetAttribute("PinnedAt") == nil
				and (model:GetAttribute("StunnedUntil") or 0) <= workspace:GetServerTimeNow()
		end
		local dir
		local t0 = os.clock()
		while os.clock() - t0 < windup do
			if not up() then endPachyCharge(b, c, "interrupted") return end
			local tc, _, thrp = aliveChar(player)
			if not tc then endPachyCharge(b, c, "lost") return end
			local v = flat(thrp.Position - hrp.Position)
			if v.Magnitude > 1e-3 and not hrp.Anchored then
				dir = v.Unit
				hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + dir)
			end
			RunService.Heartbeat:Wait()
		end
		if not dir then
			local f = flat(hrp.CFrame.LookVector)
			dir = f.Magnitude > 1e-3 and f.Unit or Vector3.zAxis
		end
		hum.WalkSpeed = (model:GetAttribute("MoveRunSpeed") or 28) * get("BotPachySpeedMul")
		show(b, "BotState", "charge")
		b.hbGap = nil -- v1.20
		local t1 = os.clock()
		while os.clock() - t1 < maxTime do
			if not up() or hrp.Anchored then endPachyCharge(b, c, "interrupted") return end
			local tc, th = aliveChar(player)
			if not tc then endPachyCharge(b, c, "lost") return end
			if avoidsWater(b) and isWater(hrp.Position + dir * 4) then endPachyCharge(b, c, "water") return end
			local reach, gap = get("BotPachyReach"), distanceTo(tc, botHeadPos(b))
			if get("BotPachyReachScaled") ~= false then -- v1.20: head centre too, reach x scale
				local hb = model:FindFirstChild("Hitboxes")
				for _, p in ipairs(hb and hb:GetChildren() or {}) do
					if p:IsA("BasePart") and p:GetAttribute("HitboxSegment") == "Head" then
						gap = math.min(gap, distanceTo(tc, p.Position))
						break
					end
				end
				reach *= math.max(1, model:GetScale())
			end
			if gap < (b.hbGap or math.huge) then b.hbGap = gap end
			if gap <= reach then
				show(b, "BotHeadbuttGap", math.floor(gap * 10 + 0.5) / 10)
				endPachyCharge(b, c, pachyHit(b, tc, th))
				return
			end
			hum:MoveTo(hrp.Position + dir * 50)
			RunService.Heartbeat:Wait()
		end
		if b.hbGap then show(b, "BotHeadbuttGap", math.floor(b.hbGap * 10 + 0.5) / 10) end -- v1.20
		endPachyCharge(b, c, "missed")
	end)
end
-- chase step for a pachy bot (target picked by step); true when it handled the move
local function pachyChase(b, player, thrp, clear, now)
	local hrp, hum = b.hrp, b.hum
	local d = flat(thrp.Position - hrp.Position).Magnitude
	local ready = (b.hbCharges or 0) > 0 and now >= (b.nextHeadbutt or 0)
	if ready and dazedSkip(b) then ready = false end -- v1.22: dazed, no charge
	if ready and clear and d <= get("BotPachyChargeRange") then
		startPachyCharge(b, player)
		return true
	end
	if ready then return false end
	local back = get("BotPachyBackoff")
	if d < back then
		local away = flat(hrp.Position - thrp.Position)
		if away.Magnitude < 1e-3 then away = -flat(hrp.CFrame.LookVector) end
		away = away.Magnitude > 1e-3 and away.Unit or Vector3.zAxis
		local goal = clampLimit(flat(hrp.Position) + away * back)
		if avoidsWater(b) then goal = dryLine(hrp.Position, goal) end
		if not inZone(botZone(b), goal) then goal = b.home end
		hum:MoveTo(goal)
		show(b, "BotState", "backoff")
		return true
	elseif d <= back + 12 then
		hum:MoveTo(hrp.Position)
		show(b, "BotState", "hold")
		return true
	end
	return false
end

local function step(b)
	local model, hum, hrp = b.model, b.hum, b.hrp
	if b.removed then return end
	if not model.Parent then b.removed = true return end
	if b.pounce or b.latch then return end -- v1.2: the Heartbeat drives a pounce / latch
	if b.ram then return end -- v1.3: the Heartbeat drives a ram
	if b.charge then return end -- v1.19: the pachy charge loop drives it
	if b.hopping then return end -- v1.5: climbing out of a lake
	if b.knock then return end -- v1.21: slid back by a headbutt
	if model:GetAttribute("DummyState") == "ko" and not b.koAt then b.koAt = os.clock() end
	local ko = b.koAt ~= nil -- once knocked out it stays down (BiteTargetHealth's reset is ignored) until removed
	local pinned = model:GetAttribute("PinnedAt") ~= nil
	local stunned = (model:GetAttribute("StunnedUntil") or 0) > workspace:GetServerTimeNow() -- v1.2
	if ko or pinned or stunned then
		lieDown(b)
		b.target = nil
		show(b, "BotTarget", "")
		show(b, "BotState", pinned and "pinned" or (ko and "ko" or "stunned"))
		if ko and not pinned and os.clock() - b.koAt >= get("BotKORemoveTime") then despawn(b) end
		return
	end
	if b.down then
		if not b.gettingUp then standUp(b) end
		show(b, "BotState", "getup")
		return
	end
	local now = os.clock()
	local isPachy = b.species == "Pachy" -- v1.19
	if isPachy then pachyRefill(b, now) end
	-- v1.2: T-Rex bot with a player raptor on it runs for a tree or the water
	if b.species == "TRex" and latchedByPlayer(b) then
		if startRam(b) then return end -- v1.3: dedicated ram when a tree is in range and it is ready
		local goal, kind = shakeGoal(b)
		hum.WalkSpeed = (model:GetAttribute("MoveRunSpeed") or 28) * get("BotChaseSpeedMul")
		hum:MoveTo(goal)
		b.goal, b.waitUntil = nil, nil
		show(b, "BotState", "shake")
		show(b, "BotShakeGoal", kind)
		return
	end
	-- v1.4: a raptor bot in water gets out; pack members gang up (grudge) or keep away from a T-Rex
	if (avoidsWater(b) or (trexWandersDry(b) and not b.target)) and isWater(hrp.Position) then -- v1.5: + T-Rex bot not chasing
		local p = nearestDry(hrp.Position) or b.home
		hum.WalkSpeed = model:GetAttribute("MoveRunSpeed") or 28
		hum:MoveTo(p)
		b.goal, b.waitUntil, b.target, b.flank = nil, nil, nil, nil
		show(b, "BotTarget", "")
		waterState(b, "leaveWater")
		-- v1.5: stuck below a lake terrace (moved less than HOP_STUCK_SPEED studs/s over HOP_STUCK_TIME s; its
		-- velocity is no use: it runs into the bank and bounces off) -> scramble up
		local w = b.stuckWindow
		if not w then
			b.stuckWindow = {pos = hrp.Position, at = now}
		elseif now - w.at >= HOP_STUCK_TIME then
			b.stuckWindow = nil
			if flat(hrp.Position - w.pos).Magnitude < HOP_STUCK_SPEED * (now - w.at) then hopToward(b, p) end
		end
		return
	end
	b.stuckWindow = nil -- v1.5
	if b.pack and get("BotPacksEnabled") and not isPachy then -- v1.19: not a pachy
		show(b, "BotPackRole", packLeader(b.pack) == b and "leader" or "follower")
		if packStep(b, now) then return end
	end
	if not isPachy and huntStep(b, now) then return end -- v1.9: flee / hunt prey / fight bots / eat; v1.19: not a pachy
	-- keep / lose the current target
	local target = b.target
	if target then
		local char, _, thrp = aliveChar(target)
		if not char or flat(thrp.Position - hrp.Position).Magnitude > get("BotLoseRange") then
			target = nil
		elseif not inZone(botZone(b), thrp.Position) then -- v1.12: stop at the border; v1.13: band
			target = nil
			borderDrop(b)
		elseif b.pack and get("BotPacksEnabled") and char:GetAttribute("Species") == "TRex" and not smallRex(char) then -- v1.4: packs leave a T-Rex alone; v1.6: not a Hatchling one
			target = nil
		elseif inked(b) then -- v1.18: inked, lost at once
			target = nil
			show(b, "BotInkDrops", (b.shown.BotInkDrops or 0) + 1)
			script:SetAttribute("BotInkDrops", (script:GetAttribute("BotInkDrops") or 0) + 1)
		elseif smoked(char) then -- v1.22: in the smoke, lost at once
			target = nil
			show(b, "BotSmokeDrops", (b.shown.BotSmokeDrops or 0) + 1)
			script:SetAttribute("BotSmokeDrops", (script:GetAttribute("BotSmokeDrops") or 0) + 1)
		elseif cloaked(char) then -- v1.15: lost at once
			target = nil
			show(b, "BotCloakDrops", (b.shown.BotCloakDrops or 0) + 1)
			script:SetAttribute("BotCloakDrops", (script:GetAttribute("BotCloakDrops") or 0) + 1)
		elseif char:GetAttribute("Hidden") == true then
			b.hiddenSince = b.hiddenSince or now
			if now - b.hiddenSince > get("BotHiddenLoseTime") then target = nil end
		else
			b.hiddenSince = nil
			b.lastSeen = thrp.Position
		end
	end
	-- look for one
	if not target and not inked(b) then -- v1.18: an inked bot picks no one
		b.hiddenSince = nil
		local best, bestD = nil, get("BotSightRange")
		for _, player in ipairs(Players:GetPlayers()) do
			local char, _, thrp = aliveChar(player)
			if char and char:GetAttribute("Hidden") ~= true and not cloaked(char) -- v1.15
				and not smoked(char) -- v1.22
				and not (b.pack and get("BotPacksEnabled") and char:GetAttribute("Species") == "TRex" and not smallRex(char)) then -- v1.4; v1.6: a Hatchling T-Rex may be hunted
				local d = flat(thrp.Position - hrp.Position).Magnitude
				if d <= bestD and inZone(botZone(b), thrp.Position) then best, bestD = player, d end -- v1.12: + zone; v1.13: band
			end
		end
		target = best
		if target then
			local _, _, thrp = aliveChar(target)
			b.lastSeen = thrp.Position
		end
	end
	b.target = target
	show(b, "BotTarget", target and target.Name or "")
	if target then
		b.goal, b.waitUntil = nil, nil
		local run = model:GetAttribute("MoveRunSpeed") or 28
		hum.WalkSpeed = run * get("BotChaseSpeedMul")
		local char = aliveChar(target)
		if b.hiddenSince then
			hum:MoveTo(avoidsWater(b) and (dryLine(hrp.Position, b.lastSeen)) or b.lastSeen) -- v1.4: not into water
			if os.clock() >= b.nextBite - b.cfg.biteCooldown + 0.6 then show(b, "BotState", "search") end
		else
			local _, _, thrp = aliveChar(target)
			local goal, clear, detoured = thrp.Position, true, false -- v1.4: not into water
			if avoidsWater(b) then goal, clear, detoured = dryGoal(hrp.Position, thrp.Position, b) end
			hum:MoveTo(goal)
			if isPachy then -- v1.19: headbutt instead of bite / pounce
				if not pachyChase(b, target, thrp, clear, now) then
					if clear then show(b, "BotState", "chase") else waterState(b, detoured and "detour" or "shore") end
				end
				return
			end
			local dip = (now >= b.nextBite and char) and dipFor(b, char) or nil -- v1.2: dipped bite
			if dip and dazed(b) then dip = nil; dazedSkip(b) end -- v1.22: dazed, no bite
			if dip then
				bite(b, target, dip)
			elseif char and not dazed(b) and canPounce(b, char) then -- v1.2; v1.22: + daze
				startPounce(b, char)
			elseif now >= b.nextBite - b.cfg.biteCooldown + 0.6 then
				if clear then show(b, "BotState", "chase") else waterState(b, detoured and "detour" or "shore") end -- v1.4
			end
		end
		return
	end
	-- v1.4: pack followers keep formation behind their leader
	if b.pack and get("BotPacksEnabled") then
		local leader = packLeader(b.pack)
		if leader and leader ~= b then
			followStep(b, leader)
			return
		end
	end
	-- wander
	hum.WalkSpeed = model:GetAttribute("MoveWalkSpeed") or 16
	if b.goal and (flat(hrp.Position - b.goal).Magnitude < 5 or now > b.goalUntil) then
		b.goal = nil
		b.waitUntil = now + 1 + math.random() * 2
		hum:Move(Vector3.zero)
	end
	if not b.goal then
		if not b.waitUntil or now >= b.waitUntil then
			b.goal = (avoidsWater(b) or trexWandersDry(b)) and randomDryGoal(b) or randomGoal(b) -- v1.4: dry; v1.5: + T-Rex bot
			b.goalUntil = now + 12
			b.waitUntil = nil
		else
			show(b, "BotState", "idle")
			return
		end
	end
	hum:MoveTo(roamDetour and roamDetour(b) or b.goal) -- v1.8: roam sidestep
	show(b, "BotState", "wander")
end
-- v1.25: ownership guard + grab hold before the 1.24 step (see the header)
do
	local stepV124 = step
	local ownerFixes = 0
	step = function(b)
		if b.removed or not b.model.Parent then return stepV124(b) end
		if script:GetAttribute("BotOwnerGuardEnabled") ~= false and not b.hrp.Anchored then
			local ok, owner = pcall(function() return b.hrp:GetNetworkOwner() end)
			if ok and owner ~= nil and pcall(function() b.hrp:SetNetworkOwner(nil) end) then
				ownerFixes += 1
				script:SetAttribute("BotOwnerFixes", ownerFixes)
			end
		end
		if script:GetAttribute("BotGrabHoldEnabled") ~= false then
			local held = b.model:GetAttribute("TenoGrabHeldUntil")
			if typeof(held) == "number" and held > workspace:GetServerTimeNow() then
				if b.shown.BotState ~= "grabbed" then b.hum:MoveTo(b.hrp.Position) end -- stop walking once
				b.target = nil
				show(b, "BotTarget", "")
				show(b, "BotState", "grabbed")
				return
			end
		end
		return stepV124(b)
	end
end

-- v1.24: a bot marked by a teno's Challenge Call goes for that teno
do
	local stepV123 = step
	step = function(b)
		if not b.removed and b.model and b.model.Parent and tenoWeakMul(b.model) < 1 then
			local by = b.model:GetAttribute("TenoMarkedBy")
			local pick
			if typeof(by) == "string" and by ~= "" then
				for _, pl in ipairs(Players:GetPlayers()) do
					local char, _, thrp = aliveChar(pl)
					if char and char.Name == by and b.hrp and flat(thrp.Position - b.hrp.Position).Magnitude <= get("BotLoseRange") then pick = pl end
				end
			end
			if pick and b.target ~= pick then
				b.target = pick
				script:SetAttribute("BotMarkRetargets", (script:GetAttribute("BotMarkRetargets") or 0) + 1)
			end
			show(b, "BotMarkedTarget", pick and pick.Name or "")
		elseif b.shown and b.shown.BotMarkedTarget and b.shown.BotMarkedTarget ~= "" then
			show(b, "BotMarkedTarget", "")
		end
		return stepV123(b)
	end
end

-- v1.2: latch release (leap off, or drop + stun)
local function endLatch(b, reason)
	local l = b.latch
	b.latch = nil
	if b.noCollide then -- v1.3: collide again
		for _, part in ipairs(b.noCollide) do
			if part.Parent then part.CanCollide = true end
		end
		b.noCollide = nil
		show(b, "BotLatchNoCollide", 0)
	end
	local model, hrp = b.model, b.hrp
	if model.Parent then
		model.PounceLatchPart.Value = nil
		model:SetAttribute("PounceLatched", false)
		model:SetAttribute("PounceReleasedAt", workspace:GetServerTimeNow())
		model:SetAttribute("PounceReleaseReason", reason)
	end
	b.nextPounce = os.clock() + get("BotPounceCooldown")
	if reason == "rammed" and tossOff(b) then return end -- v1.3: flung away from the tree, then lies stunned
	if reason == "grabbed" and grabHoldOn() then -- v1.26: stays where it clung for the teno's clamp (TenoMovesServer owns it)
		if l and l.part.Parent then hrp.CFrame = l.part.CFrame * l.offset end
		hrp.Anchored = true
		hrp.AssemblyLinearVelocity = Vector3.zero
		script:SetAttribute("BotGrabPlucks", (script:GetAttribute("BotGrabPlucks") or 0) + 1)
		show(b, "BotState", "grabbed")
		return
	end
	if reason == "rammed" then
		-- stunned: drop to the ground and lie on its side (step() keeps it down until StunnedUntil)
		b.down = false
		hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + (flat(hrp.CFrame.LookVector).Magnitude > 1e-3 and flat(hrp.CFrame.LookVector).Unit or Vector3.zAxis))
		lieDown(b)
		show(b, "BotState", "stunned")
		return
	end
	local up = l and (l.part.CFrame * l.offset).UpVector or Vector3.yAxis
	local away = flat(up).Magnitude > 1e-3 and flat(up).Unit or -flat(hrp.CFrame.LookVector).Unit
	if avoidsWater(b) then away = dryLeapDir(hrp.Position, away) end -- v1.4: leap toward dry land
	hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + away)
	hrp.Anchored = false
	pcall(function() hrp:SetNetworkOwner(nil) end)
	hrp.AssemblyLinearVelocity = away * 30 + Vector3.new(0, 35, 0)
	show(b, "BotState", "leapoff")
end

local function latchOn(b, part, front, dir)
	local cp = closestPoint(part, front)
	local n = front - cp
	n = n.Magnitude > 1e-3 and n.Unit or -dir
	local pos = cp + n * LATCH_STANDOFF
	local f = Vector3.yAxis - n * n.Y
	if f.Magnitude < 0.3 then f = dir end
	local cf = CFrame.lookAt(pos, pos + f.Unit, n)
	local now = workspace:GetServerTimeNow()
	local char = b.pounce.char
	b.pounce = nil
	b.latch = {part = part, offset = part.CFrame:ToObjectSpace(cf), char = char, at = now, nextTick = now + 0.5,
		endAt = now + get("BotLatchTime")}
	if get("BotLatchBalanceEnabled") ~= false then -- v1.28: the player latch's numbers (MDA-357)
		local iv = math.max(0.05, tonumber(get("BotLatchTickInterval")) or 0.5)
		b.latch.bal = {interval = iv, tick = math.max(0, tonumber(get("BotLatchTickDamage")) or 5)}
		b.latch.nextTick = now + iv
		b.latch.endAt = now + math.max(0, tonumber(get("BotLatchMaxTime")) or 2.5)
	end
	b.model:SetAttribute("BotLatchTicks", 0) -- v1.28
	local model = b.model
	model.PounceLatchPart.Value = part
	model:SetAttribute("PounceMode", "latch")
	model:SetAttribute("PounceLatchTarget", char.Name)
	model:SetAttribute("PounceLatchedAt", now)
	model:SetAttribute("PounceLatched", true)
	b.hrp.CFrame = cf
	b.noCollide = {} -- v1.3: out of the target's way while riding it
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and d.CanCollide then
			d.CanCollide = false
			table.insert(b.noCollide, d)
		end
	end
	show(b, "BotLatchNoCollide", #b.noCollide)
	local hum = char:FindFirstChildOfClass("Humanoid")
	local land = b.latch.bal and math.max(0, tonumber(get("BotLatchLandDamage")) or 8) or 8 -- v1.28
	local dmg = hum and hitDamage(b, char, hum, land, "pounce") or land -- v1.6: growth cap; v1.17: kind
	if hum then hum:TakeDamage(dmg) end
	model:SetAttribute("PounceHitDamage", dmg)
	model:SetAttribute("PounceBiteAt", now)
	char:SetAttribute("LastHitBy", model.Name)
	char:SetAttribute("LastHitDamage", dmg)
	char:SetAttribute("LastHitAt", now)
	show(b, "BotState", "latched")
end

-- v1.21: headbutt beats a bot pounce ------------------------------------------------------------------------------------
local HEADBUTT_KNOCK_TIME = 0.35
local function chargingFront(model, pos)
	local now = workspace:GetServerTimeNow()
	local s = model:GetAttribute("HeadbuttStartedAt")
	if typeof(s) ~= "number" or now < s - 0.05 then return false end
	local windup = tonumber(model:GetAttribute("HeadbuttWindup")) or 0.15
	local maxT = tonumber(model:GetAttribute("HeadbuttMaxTime")) or 1.8
	if now > s + windup + maxT + 0.5 then return false end
	local e, h = model:GetAttribute("HeadbuttEndedAt"), model:GetAttribute("HeadbuttHitAt")
	if typeof(e) == "number" and e >= s - 0.001 then return false end
	if typeof(h) == "number" and h >= s - 0.001 then return false end
	local root = model:FindFirstChild("HumanoidRootPart")
	if not root then return false end
	local d = flat(pos - root.Position)
	local look = flat(root.CFrame.LookVector)
	if look.Magnitude < 1e-3 then return false end
	return d.Magnitude < 1e-3 or look.Unit:Dot(d.Unit) >= math.cos(math.rad(60))
end
local function cancelPounce(b, why)
	b.pounce = nil
	b.hrp.Anchored = false
	pcall(function() b.hrp:SetNetworkOwner(nil) end)
	b.nextPounce = os.clock() + get("BotPounceCooldown")
	show(b, "BotPounceCancel", why)
	local k = why == "charging" and "BotPounceChargeBlocks" or "BotPounceHeadbuttCancels"
	script:SetAttribute(k, (script:GetAttribute(k) or 0) + 1)
end
-- slide a bot back along the ground (anchored glide, like HeadbuttServer's bot shove)
local function knockBot(b, from, dist)
	local hrp = b.hrp
	local start = hrp.Position
	local away = flat(start - (typeof(from) == "Vector3" and from or start))
	if away.Magnitude < 0.5 then away = -flat(hrp.CFrame.LookVector) end
	away = away.Magnitude > 1e-3 and away.Unit or Vector3.zAxis
	local land = clampLimit(flat(start) + away * (tonumber(dist) or 40))
	local g0 = groundHit(start.X, start.Z)
	local g1 = groundHit(land.X, land.Z)
	local lift = g0 and (start.Y - g0.Position.Y) or (hrp.Size.Y / 2 + b.hum.HipHeight)
	local landPos = Vector3.new(land.X, (g1 and g1.Position.Y or (start.Y - lift)) + lift, land.Z)
	local rot = hrp.CFrame - hrp.Position
	b.knock = true
	hrp.Anchored = true
	task.spawn(function()
		local t0 = os.clock()
		while os.clock() - t0 < HEADBUTT_KNOCK_TIME and hrp.Parent and not b.removed do
			local u = math.clamp((os.clock() - t0) / HEADBUTT_KNOCK_TIME, 0, 1)
			local e = 1 - (1 - u) * (1 - u)
			hrp.CFrame = CFrame.new(start:Lerp(landPos, e)) * rot
			RunService.Heartbeat:Wait()
		end
		if hrp.Parent then
			hrp.CFrame = CFrame.new(landPos) * rot
			if not b.down then hrp.Anchored = false end
			pcall(function() hrp:SetNetworkOwner(nil) end)
		end
		b.knock = nil
	end)
end

local flingClamps = 0
RunService.Heartbeat:Connect(function(dt)
	local now = workspace:GetServerTimeNow()
	for _, b in ipairs(bots) do
		local model, hrp = b.model, b.hrp
		if b.removed or not model.Parent then continue end
		local ok, err = pcall(function()
			-- fling guard (free bots only)
			if not hrp.Anchored and not b.pounce and not b.latch then
				local v = hrp.AssemblyLinearVelocity
				local h = flat(v)
				local maxH = (model:GetAttribute("MoveRunSpeed") or 28) * 1.5
				local clamped = false
				if h.Magnitude > maxH then h = h.Unit * maxH; clamped = true end
				local vy = v.Y
				if vy > 30 then vy = 30; clamped = true elseif vy < -80 then vy = -80; clamped = true end
				if clamped then
					hrp.AssemblyLinearVelocity = Vector3.new(h.X, vy, h.Z)
					flingClamps += 1
					model:SetAttribute("BotFlingClamps", (model:GetAttribute("BotFlingClamps") or 0) + 1)
				end
				local w = hrp.AssemblyAngularVelocity
				if w.Magnitude > 10 then hrp.AssemblyAngularVelocity = w.Unit * 10 end
			end
			-- v1.3: T-Rex bot ram
			local r = b.ram
			if r then
				local hum = b.hum
				local stunned = (model:GetAttribute("StunnedUntil") or 0) > now
				if model:GetAttribute("DummyState") == "ko" or model:GetAttribute("PinnedAt") ~= nil or stunned
					or hum.Health <= 0 or not r.trunk.Parent then
					if r.phase ~= "recoil" then endRam(b, "cancel") end
					b.ram = nil
					show(b, "BotRamPhase", "none")
					return
				end
				local d = flat(r.trunk.Position - hrp.Position)
				local dir = d.Magnitude > 1e-3 and d.Unit or r.face
				local t = os.clock() - r.t0
				if r.phase == "windup" then
					hum:Move(Vector3.zero)
					local f = r.face:Lerp(dir, math.min(1, dt * 12))
					r.face = f.Magnitude > 1e-3 and f.Unit or dir
					hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + r.face)
					if t >= BOT_RAM.windup then
						r.phase, r.t0, r.speed = "charge", os.clock(), (model:GetAttribute("MoveRunSpeed") or 28) * BOT_RAM.speedMul
						hum.WalkSpeed = r.speed
						show(b, "BotRamPhase", "charge")
					end
				elseif r.phase == "charge" then
					hum.WalkSpeed = r.speed
					hum:Move(dir)
					local v = flat(hrp.AssemblyLinearVelocity).Magnitude
					local hitIt = ramTouching(b) or (t > 0.25 and v < r.speed * 0.3 and d.Magnitude < 14)
					if hitIt then
						endRam(b, "hit")
						r.phase, r.t0 = "recoil", os.clock()
						hum:Move(Vector3.zero)
						hrp.AssemblyLinearVelocity = -dir * BOT_RAM.push + Vector3.new(0, hrp.AssemblyLinearVelocity.Y, 0)
						show(b, "BotRamPhase", "recoil")
					elseif t > BOT_RAM.maxCharge then
						endRam(b, "miss")
						b.ram = nil
						show(b, "BotRamPhase", "none")
					end
				else
					hum:Move(Vector3.zero)
					if t >= BOT_RAM.recoil then
						b.ram = nil
						show(b, "BotRamPhase", "none")
					end
				end
				return
			end
			-- pounce
			local p = b.pounce
			if p then
				local char = p.char
				local thrp = char and char.Parent and char:FindFirstChild("HumanoidRootPart")
				local thum = char and char:FindFirstChildOfClass("Humanoid")
				if not thrp or not thum or thum.Health <= 0 or model:GetAttribute("DummyState") == "ko" or model:GetAttribute("PinnedAt") ~= nil then
					b.pounce = nil
					hrp.Anchored = false
					b.nextPounce = os.clock() + get("BotPounceCooldown")
					return
				end
				local ta = model:GetAttribute("HeadbuttTakenAt") -- v1.21: knocked out of the pounce
				if get("BotPounceHeadbuttCancelEnabled") ~= false and typeof(ta) == "number" and ta >= (p.startAt or math.huge) - 0.001 then
					cancelPounce(b, "headbutted")
					knockBot(b, model:GetAttribute("HeadbuttTakenFrom"), model:GetAttribute("HeadbuttTakenDist"))
					return
				end
				local t = os.clock() - p.t0
				if p.phase == "windup" then
					if t >= BOT_POUNCE_WINDUP then
						local from = hrp.Position
						local to = flat(thrp.Position) + Vector3.new(0, from.Y, 0)
						local d = flat(to - from)
						local len = math.min(d.Magnitude + 4, BOT_POUNCE_RANGE[2] + 4)
						p.dir = d.Magnitude > 1e-3 and d.Unit or flat(hrp.CFrame.LookVector).Unit
						p.from, p.len, p.dur, p.t1 = from, len, len / BOT_POUNCE_SPEED, os.clock()
						p.phase = "lunge"
						p.targets = {}
						for _, hb in ipairs(char.Hitboxes:GetChildren()) do if hb:IsA("BasePart") then table.insert(p.targets, hb) end end
						if p.skip then -- v1.4: flank pounce: no head / neck / jaw; flies (3D) at his back / flank / tail
							local kept = {}
							for _, hb in ipairs(p.targets) do
								local seg = hb:GetAttribute("HitboxSegment")
								if not p.skip[seg] and LATCH_SEGMENTS[seg] then table.insert(kept, hb) end
							end
							p.targets = kept
							local aim = nearestAllowed(char, from + Vector3.new(0, POUNCE_AIM_UP, 0), AIM_SEGMENTS)
							if aim and (aim - from).Magnitude > 1e-3 then
								p.dir = (aim - from).Unit
								p.len = math.min((aim - from).Magnitude + 2, BOT_POUNCE_RANGE[2] + 4)
								p.dur = p.len / BOT_POUNCE_SPEED
							end
						end
						hrp.Anchored = true
					end
				else
					local u = math.min(1, (os.clock() - p.t1) / p.dur)
					local pos = p.from + p.dir * (p.len * u) + Vector3.new(0, 4 * BOT_POUNCE_ARC * u * (1 - u), 0)
					hrp.CFrame = CFrame.lookAt(pos, pos + p.dir)
					local front = pos + p.dir * (model:GetExtentsSize().Magnitude * 0.3)
					local op = OverlapParams.new()
					op.FilterType = Enum.RaycastFilterType.Include
					op.FilterDescendantsInstances = p.targets
					local touching = workspace:GetPartBoundsInRadius(front, 2.2, op)
					if #touching == 0 then touching = workspace:GetPartBoundsInRadius(pos, 2.6, op) end
					if #touching > 0 and get("BotPounceChargeBlockEnabled") ~= false and chargingFront(char, pos) then
						cancelPounce(b, "charging") -- v1.21: head-on into a headbutt charge
						show(b, "BotState", "chase")
					elseif #touching > 0 then
						latchOn(b, touching[1], front, p.dir)
					elseif u >= 1 then
						b.pounce = nil
						hrp.Anchored = false
						pcall(function() hrp:SetNetworkOwner(nil) end)
						b.nextPounce = os.clock() + get("BotPounceCooldown")
						show(b, "BotState", "chase")
					end
				end
				return
			end
			-- latched
			local l = b.latch
			if l then
				local char = l.char
				local thum = char and char:FindFirstChildOfClass("Humanoid")
				local shakeAt = model:GetAttribute("ShakeOffAt")
				local pluckAt = model:GetAttribute("TenoGrabPluckAt") -- v1.26
				if typeof(shakeAt) == "number" and shakeAt >= l.at and model:GetAttribute("ShakeOffReason") == "grabbed" and grabHoldOn()
					and typeof(pluckAt) == "number" and pluckAt > workspace:GetServerTimeNow() and pluckAt < workspace:GetServerTimeNow() + 2 then
					-- v1.26: keep riding at the latch point (no bite ticks) until the teno's clamp
					if l.part.Parent then hrp.CFrame = l.part.CFrame * l.offset end
				elseif typeof(shakeAt) == "number" and shakeAt >= l.at then
					endLatch(b, model:GetAttribute("ShakeOffReason") or "shaken")
				elseif not (char and char.Parent and l.part.Parent and thum and thum.Health > 0) then
					endLatch(b, "gone")
				elseif model:GetAttribute("DummyState") == "ko" then
					endLatch(b, "ko")
				elseif script:GetAttribute("BotLatchDrainEnabled") ~= false and typeof(model:GetAttribute("StaminaDrainAt")) == "number"
					and model:GetAttribute("StaminaDrainAt") >= l.at and model:GetAttribute("StaminaDrainAt") ~= l.drainSeen then -- v1.23
					l.drainSeen = model:GetAttribute("StaminaDrainAt")
					l.endAt -= math.max(0, tonumber(model:GetAttribute("StaminaDrainAmount")) or 0) / math.max(1, tonumber(model:GetAttribute("PounceLatchDrain")) or 15)
					show(b, "BotLatchDrains", (model:GetAttribute("BotLatchDrains") or 0) + 1)
				elseif now >= l.endAt and not (l.bal and l.nextTick <= l.endAt + 1e-3) then -- v1.28: a tick due at the end lands first
					endLatch(b, "tired")
				else
					hrp.CFrame = l.part.CFrame * l.offset
					if now >= l.nextTick then
						l.nextTick += l.bal and l.bal.interval or 0.5 -- v1.28
						local dmg = hitDamage(b, char, thum, l.bal and l.bal.tick or 4, "pounce") -- v1.6: growth cap; v1.17: kind; v1.28
						thum:TakeDamage(dmg)
						model:SetAttribute("PounceHitDamage", dmg)
						model:SetAttribute("PounceBiteAt", now)
						model:SetAttribute("BotLatchTicks", (model:GetAttribute("BotLatchTicks") or 0) + 1) -- v1.28
						char:SetAttribute("LastHitBy", model.Name)
						char:SetAttribute("LastHitDamage", dmg)
						char:SetAttribute("LastHitAt", now)
					end
					if l.bal and now >= l.endAt and l.nextTick > l.endAt + 1e-3 and b.latch == l then endLatch(b, "tired") end -- v1.28
				end
			end
		end)
		if not ok then warn("BotServer heartbeat: " .. tostring(err)) end
	end
end)

-- spawn one bot per marker
local spawnFolder = island:FindFirstChild("BotSpawns")
if spawnFolder then
	local raptorMarkers = {} -- v1.4: packs
	for _, marker in ipairs(spawnFolder:GetChildren()) do
		if marker:IsA("BasePart") and get("BotPacksEnabled") and marker:GetAttribute("Species") == "Raptor" then
			table.insert(raptorMarkers, marker)
		elseif marker:IsA("BasePart") then spawnBot(marker) end
	end
	table.sort(raptorMarkers, function(x, y) return x.Name < y.Name end)
	for k, marker in ipairs(raptorMarkers) do
		if k <= PACK_COUNT then
			local pack = {name = "Pack" .. k, members = {}, grudge = nil, grudgeUntil = 0, grudgeUntilServer = 0, size = PACK_SIZE} -- v1.13: + size
			table.insert(packs, pack)
			marker:SetAttribute("BotPackUnused", false)
			for slot = 1, PACK_SIZE do spawnBot(marker, pack, slot) end
		else
			marker:SetAttribute("BotPackUnused", true)
		end
	end
	script:SetAttribute("BotPacks", #packs)
end

-- v1.8: roaming groups ---------------------------------------------------------------------------------------------
local ROAM_GROUPS = {
	{name = "Roam1", species = "Raptor", size = 3},
	{name = "Roam2", species = "Raptor", size = 3},
	{name = "Roam3", species = "Raptor", size = 1},
	{name = "Roam4", species = "Raptor", size = 1},
	{name = "Roam5", species = "TRex", size = 0},
}
local PACHY_COUNT = (PACHY_ON and templates.Pachy) and math.max(0, math.floor(tonumber(get("BotPachyCount")) or 0)) or 0 -- v1.19
if packSectionOn() then -- v1.13: more lone raptors for the solo band
	for i = 1, math.max(0, math.floor(tonumber(get("BotSoloExtra")) or 0) - PACHY_COUNT) do -- v1.19: - the pachys
		table.insert(ROAM_GROUPS, {name = "Solo" .. i, species = "Raptor", size = 1})
	end
end
for i = 1, PACHY_COUNT do -- v1.19: lone pachys in the solo band
	table.insert(ROAM_GROUPS, {name = "Pachy" .. i, species = "Pachy", size = 1})
end
script:SetAttribute("BotPachyGroups", PACHY_COUNT)
local ROAM_STAY, ROAM_ARRIVE, ROAM_STUCK_TIME, ROAM_STUCK_DIST, ROAM_SPAWN_AVOID = {20, 40}, 40, 25, 20, 250
local roamRng = Random.new()
local roamFolder = island:FindFirstChild("RoamMarkers")
if not roamFolder then
	roamFolder = Instance.new("Folder")
	roamFolder.Name = "RoamMarkers"
	roamFolder.Parent = island
end
local spawnLocation = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
local roamAvoid = spawnLocation and {{pos = spawnLocation.Position, dist = ROAM_SPAWN_AVOID}} or {}
local roamGroups = {}

local function bump(k) script:SetAttribute(k, (script:GetAttribute(k) or 0) + 1) end
local function roamSample(x, z)
	local hit = groundHit(x, z)
	if not hit or hit.Instance.Name == "LakeWater" or isWater(Vector3.new(x, 0, z)) then return nil end
	return hit.Position.Y
end
local function playerPositions()
	local t = {}
	for _, pl in ipairs(Players:GetPlayers()) do
		local char, _, thrp = aliveChar(pl)
		if char then table.insert(t, thrp.Position) end
	end
	return t
end
local ROAM_BORDER_MARGIN = 15 -- v1.12
local function roamOpts(g) -- v1.12: + g (the group's species zone)
	local o = {avoid = roamAvoid, limit = wanderLimit}
	local gz = g and zoneFor(g.species, (g.size or 0) > 1) -- v1.13: the raptor band
	if g and territoryOn() and Territory.ZONES[gz] then
		local sp, m = gz, ROAM_BORDER_MARGIN -- spots stay ROAM_BORDER_MARGIN inside (a pack spawns on a ring)
		o.inside = function(x, z)
			return Territory.inside(sp, x, z) and Territory.inside(sp, x + m, z) and Territory.inside(sp, x - m, z)
				and Territory.inside(sp, x, z + m) and Territory.inside(sp, x, z - m)
		end
	end
	return o
end
local function roamSpotText(p) return ("%d, %d"):format(math.floor(p.X + 0.5), math.floor(p.Z + 0.5)) end
local function placeMarker(g, p) g.marker.Position = p + Vector3.new(0, g.marker.Size.Y / 2, 0) end
local function setRoamSpot(g, p)
	g.spot = p
	placeMarker(g, p)
	for _, b in ipairs(bots) do
		if b.roamGroup == g and not b.removed then
			b.home = flat(p)
			show(b, "BotRoamSpot", roamSpotText(p))
		end
	end
end
local function spawnRoamBot(g, slot, at)
	if at then placeMarker(g, at) end
	local before = #bots
	spawnBot(g.marker, g.pack, slot)
	if at then placeMarker(g, g.spot) end
	if #bots == before then return end
	local rec = bots[#bots]
	rec.roamGroup = g
	rec.home = flat(g.spot)
	rec.model:SetAttribute("BotRoamGroup", g.name)
	show(rec, "BotRoamSpot", roamSpotText(g.spot))
end
local function startStay(g, now)
	g.state = "stay"
	g.stayUntil = now + roamRng:NextNumber(ROAM_STAY[1], ROAM_STAY[2])
end
local function spawnGroup(g)
	local spot = BotRoam.respawnSpot(roamRng, roamSample, playerPositions(), roamOpts(g))
	if not spot then g.state = "noSpot" return end
	setRoamSpot(g, spot)
	if g.size > 0 then
		for slot = 1, g.size do spawnRoamBot(g, slot) end
	else
		spawnRoamBot(g, nil)
	end
	startStay(g, os.clock())
end
local function roamLead(g)
	if g.pack then return packLeader(g.pack) end
	for _, b in ipairs(bots) do
		if b.roamGroup == g and not b.removed and b.model.Parent and not b.koAt and not b.down then return b end
	end
	return nil
end
roamRespawn = function(b)
	local g = b.roamGroup
	local slot = b.slot
	task.delay(get("BotRespawnTime"), function()
		if not g.active then return end
		local players = playerPositions()
		local at
		if g.pack and g.size > 1 and g.spot then
			local near = false
			for _, p in ipairs(players) do
				if flat(p - g.spot).Magnitude < BotRoam.PLAYER_DIST then near = true break end
			end
			if not near then at = g.spot end
		end
		if not at then at = BotRoam.respawnSpot(roamRng, roamSample, players, roamOpts(g)) end
		if not at then return end
		if g.size <= 1 then
			setRoamSpot(g, at)
			spawnRoamBot(g, g.pack and slot or nil)
			startStay(g, os.clock())
		else
			spawnRoamBot(g, slot, at ~= g.spot and at or nil)
		end
	end)
end
local ROAM_PROBE_TIME, ROAM_PROBE_DIST, ROAM_SIDESTEP_TIME, ROAM_SIDESTEP_DIST = 1.5, 3, 1.5, 12
local ROAM_REGROUP_DIST, ROAM_REGROUP_TIME = 150, 20
roamDetour = function(b)
	if b.roamSidestepUntil and os.clock() < b.roamSidestepUntil then return b.roamSidestepTo end
	return nil
end
local function roamUnstick(b, now)
	local st = b.shown.BotState
	if st ~= "wander" and st ~= "follow" then b.roamProbeAt = nil return end
	if b.roamSidestepUntil and now < b.roamSidestepUntil then return end
	local pos = b.hrp.Position
	if not b.roamProbeAt then b.roamProbeAt, b.roamProbePos = now, pos return end
	if now - b.roamProbeAt < ROAM_PROBE_TIME then return end
	local moved = flat(pos - b.roamProbePos).Magnitude
	local to = flat(b.hum.WalkToPoint - pos)
	b.roamProbeAt, b.roamProbePos = now, pos
	if moved >= ROAM_PROBE_DIST or to.Magnitude <= 12 then return end
	local dir = to.Unit
	local right = dir:Cross(Vector3.yAxis)
	for _ = 1, 2 do
		b.roamSide = -(b.roamSide or -1)
		local q = flat(pos) + right * (b.roamSide * ROAM_SIDESTEP_DIST) + dir * 4
		if not isWater(q) then
			b.roamSidestepTo = q
			b.roamSidestepUntil = now + ROAM_SIDESTEP_TIME
			bump("BotRoamSidesteps")
			show(b, "BotRoamSidestepAt", math.floor(workspace:GetServerTimeNow() * 10) / 10)
			return
		end
	end
end
local function roamRegroup(g, lead, now)
	if not g.pack or g.size < 2 then return end
	for _, m in pairs(g.pack.members) do
		if m ~= lead and upMember(m) then
			if flat(m.hrp.Position - lead.hrp.Position).Magnitude <= ROAM_REGROUP_DIST then
				m.roamFarSince = nil
			elseif not m.roamFarSince then
				m.roamFarSince = now
			elseif now - m.roamFarSince >= ROAM_REGROUP_TIME then
				local seen = false
				for _, p in ipairs(playerPositions()) do
					if flat(p - m.hrp.Position).Magnitude < BotRoam.PLAYER_DIST or flat(p - lead.hrp.Position).Magnitude < BotRoam.PLAYER_DIST then
						seen = true
						break
					end
				end
				local look = flat(lead.hrp.CFrame.LookVector)
				look = look.Magnitude > 1e-3 and look.Unit or Vector3.new(0, 0, -1)
				local q = flat(lead.hrp.Position) - look * 10
				local hit = groundHit(q.X, q.Z)
				if not seen and hit and not isWater(q) then
					local offset = m.model:GetPivot():ToObjectSpace(m.hrp.CFrame)
					local at = hit.Position + Vector3.new(0, m.hrp.Size.Y / 2 + m.hum.HipHeight + 0.2, 0)
					m.model:PivotTo(CFrame.lookAt(at, at + look) * offset:Inverse())
					m.hrp.AssemblyLinearVelocity = Vector3.zero
					m.roamFarSince = nil
					bump("BotRoamRegroups")
				end
			end
		end
	end
end
local function removeRoamBots(g)
	for _, b in ipairs(bots) do
		if b.roamGroup == g and not b.removed then
			b.removed = true
			b.rollToken = nil
			if b.model then b.model:Destroy() end
		end
	end
	if g.pack then g.pack.members = {} end
end
local function roamTick()
	local on = get("BotRoamEnabled") ~= false
	local now = os.clock()
	local live = 0
	for _, g in ipairs(roamGroups) do
		if not on then
			if g.active then
				g.active = false
				removeRoamBots(g)
				g.state = "off"
			end
		else
			if not g.active then
				g.active = true
				spawnGroup(g)
			elseif g.state == "noSpot" then
				spawnGroup(g)
			end
			local lead = roamLead(g)
			if lead and g.spot then roamRegroup(g, lead, now) end
			if not lead or not g.spot then
				if g.stayUntil then g.stayUntil += TICK end
				if g.lastMoveAt then g.lastMoveAt += TICK end
			elseif g.state == "stay" then
				if now >= g.stayUntil then
					bump("BotRoamPicks")
					local spot = BotRoam.pickSpot(roamRng, lead.hrp.Position, roamSample, roamOpts(g))
					if spot then
						setRoamSpot(g, spot)
						g.state = "travel"
						g.lastPos, g.lastMoveAt = lead.hrp.Position, now
					else
						bump("BotRoamPickFails")
						g.stayUntil = now + 10
					end
				end
			elseif g.state == "travel" then
				if flat(lead.hrp.Position - g.spot).Magnitude <= ROAM_ARRIVE then
					g.trips += 1
					bump("BotRoamTrips")
					startStay(g, now)
				elseif flat(lead.hrp.Position - g.lastPos).Magnitude >= ROAM_STUCK_DIST then
					g.lastPos, g.lastMoveAt = lead.hrp.Position, now
				elseif now - g.lastMoveAt >= ROAM_STUCK_TIME then
					bump("BotRoamStuck")
					local spot = BotRoam.pickSpot(roamRng, lead.hrp.Position, roamSample, roamOpts(g))
					g.lastPos, g.lastMoveAt = lead.hrp.Position, now
					if spot then setRoamSpot(g, spot) else startStay(g, now) end
				end
			end
		end
		for _, b in ipairs(bots) do
			if b.roamGroup == g and not b.removed then
				live += 1
				show(b, "BotRoamState", g.state)
				show(b, "BotRoamGroupTrips", g.trips)
				if b.model.Parent then roamUnstick(b, now) end
			end
		end
	end
	if script:GetAttribute("BotRoamBots") ~= live then script:SetAttribute("BotRoamBots", live) end
	local st = on and "on" or "off"
	if script:GetAttribute("BotRoamState") ~= st then script:SetAttribute("BotRoamState", st) end
end
for _, def in ipairs(ROAM_GROUPS) do
	local marker = Instance.new("Part")
	marker.Name = def.name
	marker.Size = Vector3.new(2, 1, 2)
	marker.Anchored = true
	marker.CanCollide = false
	marker.CanQuery = false
	marker.CanTouch = false
	marker.Transparency = 1
	marker:SetAttribute("Species", def.species)
	marker:SetAttribute("BotRoam", true)
	marker.Parent = roamFolder
	local g = {name = def.name, species = def.species, size = def.size, marker = marker, active = false, state = "off", trips = 0}
	if def.size > 0 then
		g.pack = {name = def.name, members = {}, grudge = nil, grudgeUntil = 0, grudgeUntilServer = 0, roam = true, size = def.size} -- v1.13: + size
		table.insert(packs, g.pack)
	end
	table.insert(roamGroups, g)
end
script:SetAttribute("BotRoamGroups", #roamGroups)
for _, k in ipairs({"BotRoamTrips", "BotRoamPicks", "BotRoamPickFails", "BotRoamStuck", "BotRoamSidesteps", "BotRoamRegroups"}) do
	script:SetAttribute(k, 0)
end
script:SetAttribute("BotServerState", "running")

local lastBiteSeen = {} -- v1.4: [player] = BiteHitAt last looked at
Players.PlayerRemoving:Connect(function(pl) lastBiteSeen[pl] = nil end)

while true do
	task.wait(TICK)
	-- who is hidden
	for _, player in ipairs(Players:GetPlayers()) do
		local char, _, thrp = aliveChar(player)
		if char then
			local hidden
			if get("BotHidingEnabled") == false then -- v1.11: nobody hides
				hidden = false
				if char:GetAttribute("HiddenReason") ~= "off" then char:SetAttribute("HiddenReason", "off") end
				if char:GetAttribute("CoverHint") ~= false then char:SetAttribute("CoverHint", false) end
			elseif get("AmbushRulesEnabled") ~= false then -- v1.7
				local reason, height, hint
				local creeping = char:GetAttribute("Creeping") == true
				local scale = char:GetScale()
				local species = char:GetAttribute("Species")
				hidden, reason, height, hint = GrassCover.check(coverPatches, thrp.Position, species, scale, creeping)
				local top = math.floor(GrassCover.top(species, scale, creeping) * 10 + 0.5) / 10
				if char:GetAttribute("HiddenReason") ~= reason then char:SetAttribute("HiddenReason", reason) end
				if char:GetAttribute("HiddenTop") ~= top then char:SetAttribute("HiddenTop", top) end
				if char:GetAttribute("HiddenGrassHeight") ~= height then char:SetAttribute("HiddenGrassHeight", height) end
				if char:GetAttribute("CoverHint") ~= hint then char:SetAttribute("CoverHint", hint) end
			else
				hidden = inBush(thrp.Position)
				if char:GetAttribute("HiddenReason") ~= "legacy" then char:SetAttribute("HiddenReason", "legacy") end
				if char:GetAttribute("CoverHint") ~= false then char:SetAttribute("CoverHint", false) end
			end
			if get("BotBurrowHiddenEnabled") ~= false and char:GetAttribute("TenoDrillUnder") == true then -- v1.30: Drill Burrow
				hidden = true
				if char:GetAttribute("HiddenReason") ~= "burrow" then char:SetAttribute("HiddenReason", "burrow") end
			end
			if char:GetAttribute("Hidden") ~= hidden then char:SetAttribute("Hidden", hidden) end
		end
	end
	-- v1.4: grudges (a T-Rex player's bite landed on a pack member: only that pack)
	for _, player in ipairs(Players:GetPlayers()) do
		local char = aliveChar(player)
		local at = char and char:GetAttribute("BiteHitAt")
		if char and typeof(at) == "number" and at ~= lastBiteSeen[player] then
			lastBiteSeen[player] = at
			if char:GetAttribute("Species") == "TRex" and math.abs(workspace:GetServerTimeNow() - at) <= GRUDGE_MATCH then
				local name = char:GetAttribute("BiteHitTarget")
				for _, b in ipairs(bots) do
					if b.pack and not b.removed and b.model.Name == name then
						b.pack.grudge = player
						b.pack.grudgeUntil = os.clock() + GRUDGE_TIME
						b.pack.grudgeUntilServer = workspace:GetServerTimeNow() + GRUDGE_TIME
					end
				end
			end
		end
	end
	for _, pk in ipairs(packs) do
		if pk.grudge and (os.clock() > pk.grudgeUntil or not aliveChar(pk.grudge)) then pk.grudge = nil end
		showPack(pk)
	end
	local okRoam, errRoam = pcall(roamTick) -- v1.8
	local okHunt, errHunt = pcall(huntTick) -- v1.9
	if not okHunt then warn("BotServer hunt: " .. tostring(errHunt)) end
	if not okRoam then warn("BotServer roam: " .. tostring(errRoam)) end
	-- bots
	for i = #bots, 1, -1 do
		local b = bots[i]
		local ok, err = pcall(step, b)
		if not ok then warn("BotServer step: " .. tostring(err)) end
		if b.removed then table.remove(bots, i) end
	end
	script:SetAttribute("BotCount", #botFolder:GetChildren())
end
script:SetAttribute("BotServerVersion", "1.31") -- v1.31 rift-hidden players are not targets (MDA-655)
