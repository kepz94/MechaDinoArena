# Mecha Dino Arena v1.0 parts: Troodon Parts Rework (10 animations, 7 effects, Portal Rift rules)

**Goal:** the Troodon's parts stop feeling weightless and weak. All 10 parts get the body animations Kepu picked, 7 get the effects he picked, and the Portal Rift gets new rules: hidden + untouchable, and a third longer.
**Intent (Kepu):**
- 2026-12-11 14:09: "okay now to work on the troodon kit", "Same as the Dilo". Animations: "Not enough impact / weight", "Effects too weak".
- 14:30, animation picks (docs/mockups/troodon_parts_anim_v0.1.html): Mender B Call it, Lantern B Sidearm whip, Sap A Heave, Shed A Explode out, Portal A Tail plant, Bloom Tank C Bowl, Burst B Fastball, Dome C Plant, Sleep A Blowgun, Sentry B Shot put. Plus: the effects of the Portal Rift, Bloom Tank, Bloom Burst, Sleep Dart, Sentry Pod, Sap Wall and Arc Lantern "need to be more dramatic and detailed".
- 14:53, effect picks (docs/mockups/troodon_vfx_v0.1.html): Arc Lantern A Tesla tower, Sap Wall B Resin crystal, Portal Rift B Space tear, Bloom Tank B Bubbling pool, Bloom Burst A Giant flower, Sleep Dart A Dream mist, Sentry Pod C Laser sentry.
- 15:33: "once the troodon enters its portal animation it should be invisible and nobody able to hit it. Anyone who enters the portal when they travel to the exit should also be hidden and unable to be hit" + "make the portal distance a third longer". Answers: "Placing run + travel", "Nothing at all", blocks "Damage, Stuns slows pins, Lock-on / targeting", "247 / 333", run trail "Hide both", own view "Ghosted".
- 16:05: "all good" on docs/mockups/troodon_vfx_films_v0.1 (artifact D2A7TE5U1RDotXmjnDo7Jy v2, commit 15d3929).
**Chosen direction:** the films are the spec for every curve, size and colour. The animations page (tools/troodon_parts_anim_mockup/app.js) is the spec for the 10 body tracks; the films use its poses frame by frame (troo_rw_tracks.json).
**Not in this plan:** "New abilities for parts" (Kepu's first answer at 14:09). He has not named which parts, so no ability, number or look changes here apart from the Portal Rift rules and length.
**Tickets:** MDA-651 (effects / films), MDA-652 (Portal Rift rules + length), plus the build tickets filed from the Tasks below.
**Architecture:** the Dilo Parts Rework pattern, with no new looks (the kit stays TrooKitLooksV2 1.0):
- **Body:** TrooPose gets the 10 picked tracks behind one switch, each keyed off the stamps it already listens to. The Portal Rift track keys off TrooRiftAt / TrooRiftOpenAt, because today's TrooPortalAt is never written by the rift.
- **Effects:** one new LocalScript, TrooReworkFX 1.0, draws the 7 picked effects off today's server stamps. The old scripts (TrooPartsFX, TrooSlotFX, TrooFX) skip a part's old look while TrooReworkFX owns it, through one flag per part.
- **Portal Rift rules:** TrooMovesServer 1.17 writes a hidden window (TrooRiftHiddenUntil) on the troodon while it places and on every traveller. It also gives back damage and pushes back debuff tags inside that window (the Dilo immunity-watcher pattern).
  - AimLock 1.2 treats the window like a cloak, so lock-on skips them.
  - A new client, TrooRiftHideFX 1.0 (the CloakFX pattern, CloakFX not edited), draws them: nothing for others, ghosted at 0.6 for the owner.
- **Length:** SkillTree 2.4 changes oRiftLength to 247 / 333, plus the text. TrooMovesServer riftLen becomes 333.

## Global Constraints
- **Version tags:** next versions at build time, each in the script header + docs/VERSIONS.md + docs/ATTRIBUTES.md. SkillTree 2.4, TrooMovesServer 1.17, AimLock 1.2 (+ AimLockShare 1.2 for its switch), TrooPose 1.8, TrooReworkFX 1.0 (new), TrooRiftHideFX 1.0 (new), TrooPartsFX 1.8, TrooSlotFX 1.2, TrooFX 1.4, plus the servers in Task 3 (one minor version each).
- **Additive, behind switches (default true; false = today's version exactly):**
  - SkillTree.TROO_RIFT_LONG.
  - TrooMovesServer: TrooRiftHideEnabled, TrooRiftLongEnabled.
  - AimLockShared: AimLockRiftHiddenEnabled.
  - TrooPose: TrooPoseReworkEnabled, plus one per part.
  - TrooReworkFX: TrooReworkFXEnabled, plus one per part.
  - TrooRiftHideFX: TrooRiftHideFXEnabled.
  - Each Task 3 server: <Server>RiftHiddenEnabled.
- **Server timings do not change:**
  - TrooMovesServer 1.12 / TrooSlotServer 1.3 / TrooAttackServer 1.7: throw wind-up 0.34 s and pod flights as today.
  - Lantern: wind-up 0.42, flight 0.55, chain 0.12 s.
  - Sleep: wind-up 0.3, 150 studs/s.
  - Sentry: opens 0.15 s after landing, first shot +0.5 s, then every 0.5 s.
  - Bloom zone: 3 s. The films match these.
- **Sizes:** the films' studs are the x2 Troodon; in game x s2 = Model scale / 2 (as DiloReworkFX).
- **Roblox pieces only:** Neon parts, Beams, Trails, ParticleEmitters, PointLights, Highlights, BillboardGuis; every short-lived piece goes through Debris.
- **Testing:** Studio tools only, no second player (bots / ZZ_ dummies). Install by multi_edit / execute_luau, verified by hash. 0 ZZ_ objects and no test attributes left. Publish only on Kepu's "publish".
- **Copy:** no em dashes in game copy.

## Do-not-touch
- Every Troodon number except the rift length: damage, stuns, heals, radii, cooldowns, charges (SkillTree 2.3 values).
- TrooKitLooksV2 1.0 rows and TrooKitV2Server (no new looks); TrooKitV2FX 1.0 rig motion (kept; TrooReworkFX adds effects beside it).
- CloakFX / CloakServer (the cloak keeps its own look; TrooRiftHideFX copies the pattern into a new script).
- The rift's travel carry itself (anchored pivot along the path, speed 5 x run, riftLock 1 s) and its open time / recharge.
- The other dinos' kits, GameSounds (no new sounds were asked for; the films are silent), BotServer behaviour except its target pick (Task 3).
- The effects not picked keep today's looks: Mender Drone, Feather Shed, Shield Dome (their new animations only).

## Numbers
- **Rift length:** II 247 studs, star 333 (SkillTree oRiftLength; 185 / 250 today). TrooMovesServer riftLen 333 (used when the part gives no length).
  - riftPlaceMax stays 15 s: the Troodon runs 86 x 1.25-1.55 studs/s, so 333 studs takes about 3 s.
- **Placing cap (red-team 1):** while TrooRiftHideEnabled, placing ends at riftHidePlaceMax 4 s (was riftPlaceMax 15), and a cancel while hidden (< 10 studs, no free end B) uses the full recharge (TrooPartPortalReadyAt = now + the rift cooldown, TrooPartPortalRechargeUsed set) instead of nothing used. Death still cancels free.
- **Hidden window, owner:** from end A opening (TrooRiftAt + riftHideDelay 0.15 s, the tail slap in the film) to end B opening (TrooRiftOpenAt), or to the cancel (TrooRiftCancelAt).
- **Hidden window, travellers:** from the trip's start (TrooRiftTravelAt) to its end (TrooRiftTravelEndAt). The window is TrooRiftHiddenUntil, kept at the window's end + 0.1 s and set to now when the window ends early.
- **Own view:** LocalTransparencyModifier 0.6 (CloakFX SELF_LTM). Others: 1.0 on every part, decal and texture. Shadows, BillboardGuis, Highlights and the Humanoid name / health display are off.

## File structure
| File | New / extend | Responsibility |
|---|---|---|
| src/shared/SkillTree.luau | extend (2.4 block) | TROO_RIFT_LONG: oRiftLength 247 / 333, RIFT_TEXTS "The rift reaches 333 studs" |
| src/server/TrooMovesServer.server.luau | extend (1.13 block) | riftLen 333; hidden window stamps; untouchable inside it (damage given back, debuff tags pushed back, pins refused); travel streak stamp unchanged |
| src/shared/AimLock.luau (+ AimLockShare) | extend (1.2) | hidden(m) also true while TrooRiftHiddenUntil is ahead |
| servers in Task 3 | extend (1 line each) | skip a target whose TrooRiftHiddenUntil is ahead (pins, grabs, homing, chains, bots) |
| src/client/TrooRiftHideFX.client.luau | new | draws hidden dinos: nothing for others, ghost for the owner; their guis, highlights, shadows off |
| src/character/IdleAnimation/TrooPose.luau | extend (1.8) | the 10 picked tracks (app.js keys) + rift stamps |
| src/client/TrooReworkFX.client.luau | new | the 7 picked effects off today's stamps |
| src/client/TrooPartsFX / TrooSlotFX / TrooFX | extend | skip a part's old look while TrooReworkFX owns it; rift trail / streak off while hidden |

## Deterministic map
| State | Condition | Result |
|---|---|---|
| Rift press 1 | today's checks pass | as 1.12 + TrooRiftHiddenUntil = press + 0.15 + riftPlaceMax + 0.1 at press + 0.15 (stamp TrooRiftHideAt) |
| Placing, hidden | TrooRiftHiddenUntil > now on the owner | others draw nothing; owner ghosted; every health drop given back; debuff tags pushed back to now; no lock-on; Task 3 servers skip it |
| Press 2 / max length / 15 s | end B placed | TrooRiftHiddenUntil = now at TrooRiftOpenAt; troodon visible at end B |
| Cancel | < 10 studs, no free end B, death | TrooRiftHiddenUntil = now at TrooRiftCancelAt; < 10 studs / no free end B while hidden: full recharge used (TrooRiftCancelWhy as today) |
| Placing time up | 4 s since press 1 (hidden on) | finish() as today at riftPlaceMax: end B at the last point, or the cancel row |
| Travel | a dino enters an end (today's rules) | TrooRiftHiddenUntil = travel end + 0.1 (with today's ForceField / refund); TrooRiftHiddenUntil = now at TrooRiftTravelEndAt |
| Debuff landing while hidden | a listed tag moves into the future | task.defer: set back to now; TrooRiftBlockAt stamp; count TrooRiftBlocks |
| Death while hidden | Humanoid dies (refund missed / switch off) | window ends (now); restore drawn |
| Pass-through | owner client, TrooRiftHiddenUntil ahead on its own dino | its parts in collision group "TrooRiftHidden" (Default's collisions except DinoHitbox and itself, the SlashDash pattern): passes through dinos, not walls / ground; back to their own group at the window end |
| Shove / pull | HeadbuttShove / HookPull on a hidden dino's own client | ignored (no velocity) |
| Cosmetic trail | TrailFX on any client, that dino hidden | trail not drawn; back at the window end |
| Switch off | TrooRiftHideEnabled false | 1.12 behaviour exactly (travel still refunds damage as 1.10) |
| Old client | TrooRiftHideFXEnabled false | nothing hidden on that client; server rules unchanged |

## Tasks (build order)
1. **SkillTree 2.4 + rift length** · Logic + Wired. TROO_RIFT_LONG block: oRiftLength 247 / 333 + RIFT_TEXTS; TrooMovesServer riftLen 333 behind TrooRiftLongEnabled. Acceptance: SkillEffects writes TrooPartPortalRiftLength 333 at star (247 at II); a 333-stud run places in Play; switch off = 185 / 250.
2. **TrooMovesServer 1.17: hidden + untouchable** · Wired.
   - Steps:
     1. Grep every server writer of a target-side "*Until" debuff tag and list it in the header: stuns, dazes, inks, sleeps, slows, snares, holds, tethers, marks, bleeds, venom.
     2. Write the hidden window stamps per the map.
     3. Extend the 1.10 health refund to TrooRiftHiddenUntil.
     4. Add the tag watcher (the DiloMovesServer 1.21 watchImmune pattern) for the listed tags.
     5. Pins and grabs are two-sided (the pinner is held too), so they are refused at their source in Task 3 (PounceServer, HookServer, TetherServer, Teno grab, Theri snare), not reverted here.
   - Acceptance: every map row in Play on ZZ_ bots; Arc Lantern / Shock Cannon / Sleep Dart / Antidote-style daze on a hidden dummy leave no tag; 0 damage taken.
3. **Lock-on + target picks skip hidden** · Wired.
   - AimLock 1.2 hidden(m).
   - One guarded line in each server that picks its own target, each listed by grep at build: PounceServer, HookServer, TetherServer, TenoMovesServer grab, TheriMovesServer snare, MicroMissileServer, HerreraMissileServer, TrooMovesServer lantern chain, TrooSlotServer sleep split + sentry, ScreechServer cone, BotServer target.
   - Acceptance: lock bracket never on a hidden dino (AimLockHUD); each listed system ignores a hidden dummy in Play.
4. **TrooRiftHideFX 1.0 + give-aways** · Wired.
   - The owner's client puts its own parts in collision group "TrooRiftHidden" while hidden (TrooMovesServer 1.17 registers it as SlashServer 1.2 registers SlashDash: Default's collisions except DinoHitbox and itself).
   - HeadbuttShove / HookPull (client receivers) ignore a shove / pull on their own hidden dino; TrailFX skips a hidden dino's trail. Footsteps / sounds unchanged (Kepu did not pick silent). The CloakFX loop with LTM 1 / 0.6.
   - Off on the hidden model: every BillboardGui; every Highlight whose Adornee is in it (scan the workspace FX folders); CastShadow; Humanoid DisplayDistanceType.
   - TrooPartsFX 1.8: no placing feather trail and no travel streak while hidden.
   - Restore exactly at the window end.
   - Acceptance: captures from a second camera (dummy) and the owner's view; no gui / highlight left floating.
5. **TrooPose 1.8** · Wired. The 10 tracks from app.js keys (picked versions), TrooRiftAt → portal plant A, TrooRiftOpenAt → plant B, Bloom Tank owners' Glow Pod Toss → Bowl. Acceptance: each track side by side with its film frame at the same times.
6. **TrooReworkFX 1.0 part 1: Arc Lantern, Sap Wall, Portal Rift** · Wired. Tesla tower (coil spike + ball + forked chain bolts + scorch), Resin crystal (amber rise in 5 segments, harden sweep, hex facets, shards), Space tear (jagged rim, dark core, crackles, distortion rings, the line at end B). TrooPartsFX 1.8 skip flags for those three looks.
7. **TrooReworkFX 1.0 part 2: Bloom Burst, Sleep Dart, Sentry Pod** · Wired. Giant flower (8 petals, pollen ring, heal spirals, +20), Dream mist (puff ring at the head, spiral trail, mist + Zs + stars), Laser sentry (stamp-in legs, scan fan, laser beam per TrooSentryShotAt, 2.5 hit marks). TrooSlotFX 1.2 skip flags.
8. **TrooReworkFX 1.0 part 3: Bloom Tank pool** · Wired. Bubbling pool on every Bloom Tank owner's zone (bubbles, pops, ripples, vapour, rim, end heave). TrooFX 1.4 skip flag for the zone look while TrooPartBloomEnabled.
9. **Studio verify + captures** · Wired. Every map row; each part's in-game capture next to its film; the fresh first-time flow; captures to Kepu before any publish.

## Ship order (red-team 4)
- **Publish 1:** Tasks 1-4 (Portal Rift rules + length). Captures first.
- **Publish 2:** Task 5 (the 10 animations). Captures first.
- **Publish 3:** Tasks 6-9 (the 7 effects). Captures first.
- Each publishes only on Kepu's "publish".

## Red-team (2026-12-11) and Kepu's calls (16:11)
1. **Free 15 s invisibility.** After press 1 the troodon could stand still hidden and unhittable for up to 15 s, then cancel under 10 studs with nothing used and repeat (or capture a point unseen). Call: **4 s cap + cancel costs**.
2. **The body gives it away.** Call: **No bumping** (pass-through collision group) + **No cosmetic trail**. Footsteps stay (not picked).
3. **Shoves.** A player's own client moves its body, so knockbacks still pushed the hidden troodon. Call: **skip shoves** (HeadbuttShove / HookPull receivers).
4. **Build size / live risk.** One line in about 12 other servers could break another dino's ability. Call: **3 publishes** (rules, animations, effects).
5. **Accepted risk: client-side hiding.** Hiding is drawn by each client (as the Cloak), so an exploiting client could still draw the troodon; the server rules (no damage, no debuffs, no lock-on, Task 3 picks) do not depend on it.

## Stamp sources (today's, unchanged)
- **Arc Lantern** (TrooMovesServer): TrooLanternAt (press), TrooLanternTo / TrooLanternTrack / flight, zaps on each target (TrooLanternStunUntil, StunnedUntil).
- **Sap Wall:** TrooSapAt, TrooSapHeight, wall parts (SapWallUntil).
- **Portal Rift:** TrooRiftAt, TrooRiftA, TrooRiftPlacing, TrooRiftOpenAt, TrooRiftB, TrooRiftPath, TrooRiftUntil, TrooRiftTravelAt / From / To / Until, TrooRiftEndAt, TrooRiftCancelAt. New: TrooRiftHideAt, TrooRiftHiddenUntil, TrooRiftBlockAt.
- **Bloom Tank** (TrooFX zone): TrooZoneAt / TrooZoneCenter / TrooZoneRadius / TrooZoneUntil; star TrooBloomPulseAt.
- **Bloom Burst:** TrooBurstAt, TrooBurstFrom / To / Flight, TrooBurstLandAt; TrooBoostUntil on squadmates.
- **Sleep Dart:** TrooSleepAt, TrooSleepFireAt, From / To / Flight, TrooSleepSplitAt; TrooSleepUntil / TrooSleepWokeAt on the target.
- **Sentry Pod:** TrooSentryAt, From / To / Flight, the turret's TrooSentryShotAt, TrooSentryEndAt.
