# Mecha Dino Arena v1.0 parts — Dilo Parts Rework (Barb Nova, Antidote Blast, Venom Wake)

**Goal:** the Dilo's two defense parts and Spring Jets stop being passive or weak: Spine Burst becomes Barb Nova, Antivenom Pump becomes Antidote Blast, Spring Jets becomes Venom Wake. Each one gets a new mecha part look, a body animation and new effects.
**Intent (Kepu):** 2026-12-10 19:09 "some of these mecha parts need to be reworked for their abilities" (defense parts + Spring Jets; "Too passive / boring, Too weak / not worth a slot"). 19:19 ability picks from `docs/mockups/dilo_parts_rework_v0.1.html`: Spine Burst B Barb Nova, Antivenom Pump C Antidote Blast, Spring Jets B Venom Wake. "They need to be quality animations as well as proper vfx". 19:29: the bar is the shipped Dilo Kit v1.0 (Blender parts and films).
**Chosen direction:** 22:44 "A A A. Build it" from `docs/mockups/dilo_rework_films_v0.1` (artifact 8fpaHmSjHJmBDQztFPGaeu v14, commit 11c38f4):
- Barb Nova A **Nova Carousel**: a two-deck barb turret on the back.
- Antidote Blast A **Bloom Vent**: a petal turbine vent.
- Venom Wake A **Venom Ramjets**: two hip ramjet pods.

Clash fix: Kepu picked "Fit all three". Layout (checked in Blender with Venom Overdrive on, `/home/claude/dilokit/rework/fit/L2_sheet.jpg`):
- The Overdrive fins stay where they ship.
- The Carousel moves 1.8 studs back to mid-back.
- The Bloom Vent rides the tail root (Tail1, the old Tail Booster slot).
- The Ramjets sit on the hips.

**Tickets:** MDA-639 (epic), plus the build tickets filed from the Tasks below.
**Architecture:** the Dilo Kit v1.0 + Teno Parts v2.0 pattern.
- **Part ids:** they stay dspine / dpump / djets. Owners keep their unlocks, loadouts and bots, with no refund.
- **SkillTree:** renames the three parts, rewrites their texts and adds the new effect numbers.
- **SkillEffects:** publishes them as DiloPart* attributes.
- **DiloMovesServer:** runs the new rules behind one switch per part. Off = the 1.20 handlers exactly.
- **Looks:** the Blender designs are exported with the Kit v1.0 tools into new DiloKitLooksV2 keys (dnova / dblast / dwake). DiloKitV2Server dresses DPart_dspine / dpump / djets with them while each part's rework switch is on.
- **Client:** one new LocalScript, DiloReworkFX 1.0, moves the new rigs and draws the new effects. The old spine / pump / jets effects stay silent because the reworked handlers write new stamps.
  - **Venom Wake exception:** it keeps DiloJetsAt / From / To / Time, because DiloJetsLaunch moves the player from them. So DiloMovesFX / DiloPartsVFX / DiloKitV2FX's jets effects get a skip flag.
- **Animation and sound:** DiloPose gets three new tracks and GameSounds new keys.

## Global Constraints
- **Version tags:** next versions at build time, each in the script header + docs/VERSIONS.md + docs/ATTRIBUTES.md.
  - SkillTree 2.3, SkillEffects 1.67, DiloMovesServer 1.21, DiloKitLooksV2 1.1, DiloKitV2Server 1.1, DiloReworkFX 1.0 (new).
  - DiloKitV2FX 1.1, DiloMovesFX 1.10, DiloPartsVFX 1.3, DiloPose 1.6, GameSounds 1.26, MechaButtons 1.58.
  - Tutorial 1.17, PracticeKit 1.10.
- **Additive, behind switches.**
  - SkillTree.DILO_REWORK (false = the 2.2 texts and numbers).
  - DiloMovesServer script attributes DiloReworkNovaEnabled / DiloReworkBlastEnabled / DiloReworkWakeEnabled (false = the 1.20 handler).
  - DiloKitV2Server DiloKitV2NovaEnabled / BlastEnabled / WakeEnabled (false = the Kit v1.0 looks).
  - DiloReworkFX DiloReworkFXEnabled plus one per part.
- **Server timings (the films match them):** Barb Nova rings 0.42 s and 0.82 s after the press; Antidote Blast jolt 0.62 s; Venom Wake dash at once, trail 5 s from the dash's end.
- **Copy:** no em dashes in game copy. Parts are unlocked whole (one number set; steps 2-4 "No upgrade (parts are unlocked whole)").
- **Units:** studs (the x2 Dilo, the Kit v1.0 space).
- **Testing:** Studio tools only, no second player. Install by multi_edit / execute_luau, verified by hash. Publish only on Kepu's "Publish".

## Do-not-touch
- The other five Dilo parts' handlers, looks and effects (Gatling, Mortar, Hiss, Overdrive, Scope).
- DiloAttackServer, DiloJetsLaunch (the dash movement), SprintTest (the slow uses the existing TenoSlowUntil / TenoSlowMul channel, as Fault Line does), HeadbuttShove, BotServer targeting.
- The Kit v1.0 looks rows of the old Barb Crown / Back Pump / Tail Booster stay in DiloKitLooksV2 (used when a switch is off).
- d0_scene.py / d_dilo.py / a_dcommon.py (shipped Blender pipeline): the export reads them unchanged.

## Numbers (Kepu's picks, MDA-639 starting numbers)
- **Barb Nova (dspine, defense).**
  - Wind-up 0.42 s.
  - Ring 1: 12 spines evenly round, 7 damage per spine that hits (the 1.0 line rule, width 1.5, range 44). Every enemy within 14 studs (flat, 12 up / down) is pushed 14 studs away (the Hiss shove).
  - Ring 2, 0.4 s later: 12 spines offset 15°, 7 damage each, and every dino a ring-2 spine hits is slowed 30% for 1.5 s.
  - Venom: none. The 2.2 star "spines add dart venom" is dropped (red-team 3).
  - Cooldown 12 s.
- **Antidote Blast (dpump, defense).**
  - Usable while stunned or dazed (break free, as 1.2).
  - Jolt at 0.62 s: the Dilo and every squadmate player within 25 studs is healed 20 and cleared, with the pump's clear list incl. bleeds and the roar debuff.
  - Shockwave: every enemy within 14 studs is pushed 16 studs away and dazed 0.5 s.
  - No 4 s immunity (red-team 2).
  - Cooldown 18 s.
- **Venom Wake (djets, speed).**
  - The dash is unchanged: 65 studs, 3 charges, 4.2 s each, instant.
  - Every dash leaves a trail 4 studs wide (x scale / 2) for 5 s from the dash's end. Each 0.5 s tick, an enemy on it gets dart venom and is slowed 30% until now + 1.5 s (on it + 1 s).

## File structure
| File | New / extend | Responsibility |
|---|---|---|
| src/shared/SkillTree.luau | extend (2.3 block at the end) | names "Barb Nova" / "Antidote Blast" / "Venom Wake", texts, effects dNova* / dBlast* / dWake* (Dilo only) |
| src/server/SkillEffects.server.luau | extend | DiloPartSpine* / Pump* / Jets* rows gain the new fields |
| src/server/DiloMovesServer.server.luau | extend (1.21 block) | reworked handlers behind DiloRework*Enabled; slow + daze helpers; new stamps |
| tools/dilo_kit/rw_export.py (new) + rw_*_parts.py + fit offsets | new | export NA_ / DBA_ / WA_ pieces at their fitted places to rework_spec.json |
| src/shared/DiloKitLooksV2.luau | extend (1.1 rows) | keys dnova / dblast / dwake + rig pivots |
| src/server/DiloKitV2Server.server.luau | extend | DPart_dspine / dpump / djets -> the new keys; anchors moved; Lab cards |
| src/client/DiloReworkFX.client.luau | new | rig motion + every new effect, keyed off the new stamps |
| src/client/DiloKitV2FX / DiloMovesFX / DiloPartsVFX | extend | skip the old jets effects while DiloWakeOn (char attribute) |
| src/character/IdleAnimation/DiloPose.luau | extend | p_nova / p_blast / p_wake tracks from the films |
| src/client/GameSounds.client.luau | extend | nova ring 1 / 2, blast prime / jolt, wake ignite / brake |
| src/character/MechaButtons.client.luau, src/client/Tutorial.client.luau | extend | labels "BARB NOVA" / "ANTIDOTE" / "VENOM WAKE"; ability cards |
| src/server/PracticeServer/PracticeKit.luau | extend | dspine radius 14 (ring 1 knock), dpump also when a squadmate nearby is debuffed / low |

## Deterministic map
| State | Condition | Result |
|---|---|---|
| Nova press | check() ok (as 1.0) | DiloNovaAt (press), DiloNovaWindup 0.42, DiloNovaGap 0.4, DiloNovaCount 12, DiloNovaRange; cooldown from the press |
| Nova ring 1 | press + 0.42, canStill | judged lines (12, first ahead): 7 x spines that hit; shove 14 every enemy within 14 (flat, 12 up / down, not sapBlocked, shove's own player / bot / latched rules); DiloNovaRing1At, DiloNovaHits1 |
| Nova ring 2 | ring 1 + 0.4, canStill | 12 lines offset 15°: 7 x spines; each dino hit slowed 0.7 until +1.5 s (TenoSlow channel for players, SlowMul_DiloMoves for practice bots, WalkSpeed for other bots); DiloNovaRing2At, DiloNovaHits2 |
| Nova cut short | dead / stunned / dazed / pinned before a ring | "cancelled"; a ring already fired stays; recharge stays |
| Nova squad / mode / shield | SquadRules / ModeRules / EnergyShieldUntil | not a target / no damage / no slow (as every hit) |
| Blast press | check() ok; stunned / dazed allowed (break free) | DiloBlastAt, DiloBlastWindup 0.62 |
| Blast jolt | press + 0.62, canStill(free) | for the Dilo and each squadmate player alive within 25 studs (flat, 12 up / down): clear tags + heal 20 (capped); enemies within 14: shove 16 + DazedUntil max(old, +0.5) (DazedBy / DazedAt); DiloBlastHealed ("name=hp|..."), DiloBlastHits, DiloBlastJoltAt |
| Blast no squadmates | none in range | only the Dilo is healed / cleared |
| Wake dash | as 1.20 (charges, ray, blocked) | stamps as 1.20 + DiloWakeOn true; trail always (5 s, not the old III rule) |
| Wake tick | every 0.5 s while the trail lives | each enemy root within the width: venom + slow 0.7 until now + 1.5 s; DiloWakeTicks |
| Switch off | DiloRework<Part>Enabled false | that part runs the 1.20 handler and stamps exactly |
| Old look | DiloKitV2<Part>Enabled false | the Kit v1.0 look (Barb Crown / Back Pump / Tail Booster) |

## Tasks (build order)
1. **SkillTree 2.3 + SkillEffects 1.67** · Logic + Wired. Renames, texts, effects (dNovaDamage 7, dNovaKnock 14, dNovaKnockRadius 14, dNovaSlowMul 0.7, dNovaSlowTime 1.5, dNovaGap 0.4; dBlastHeal 20, dBlastRadius 25, dBlastKnock 16, dBlastKnockRadius 14, dBlastDaze 0.5, cooldown 18; dWakeTrail 5, dWakeSlowMul 0.7, dWakeSlowTime 1). Spec: effects at step 4, other dinos 0, switch off = 2.2.
2. **DiloMovesServer 1.21** · Wired. The three reworked handlers per the map; slow / daze helpers; diagnostics DiloReworkHits / DiloReworkSlows / DiloReworkHeals.
3. **Looks** · Wired. Builder offsets + Tail1 for the vent in rw_*_parts.py; rw_export.py; conv.py -> DiloKitLooksV2 1.1 rows; DiloKitV2Server 1.1 mapping; Lab cards. Part-count trim on the Ramjets (8 petals -> 6, 7 blades -> 5).
4. **DiloReworkFX 1.0** · Wired. Rigs (Carousel lift + decks, Vent petals + rotor + tanks, Ramjet fans + gimbals + iris) and the film effects with their Roblox mapping (agents' notes in MDA-639), within DRAW_DIST.
5. **DiloPose 1.6** · Wired. p_nova (brace, recoil x2, settle), p_blast (stunned sway, gather, rear + roar, settle), p_wake (lean + hover, brake + skid, settle); keys from the films.
6. **Sounds, buttons, cards, bots** · Wired. GameSounds, MechaButtons labels, Tutorial cards, PracticeKit.
7. **Studio verify + captures** · Wired. Every map row on held bots; the fresh first-time flow; captures to Kepu before any publish.

## Red-team (2026-12-10) and Kepu's calls (23:10)
1. **Point-blank Barb Nova.** The line rule counts every spine whose line passes a hugging dino, so 2 rings x 12 x 7 can reach ~168 damage (Spine Burst topped out at 48). Call: **cap 3 spines per dino per ring** (at most 21 per ring, 42 for both). The cap is on DiloMovesServer script attribute DiloNovaMaxPerRing 3.
2. **Antidote Blast immunity.** The old star's 4 s immunity is not in the pick. Call: **drop it** (dBlast has no immune field, and AbilityBar's DiloImmuneUntil row stays harmless).
3. **Owners.** Call: **keep the ids** (dspine / dpump / djets). Owners get the new parts, with no refund, and loadouts unchanged. The old star "spines add dart venom" is gone with the rework.
4. **Ramjets piece count.** 92 pieces. Call: **trim** the iris from 8 petals to 6 and the fan from 7 blades to 5 (about 60 pieces).
5. **Accepted risk: shared slow channel.** Players are slowed through TenoSlowUntil / TenoSlowMul (Fault Line's channel). It is min-mul / max-until, so overlaps never stack past the strongest slow, and the Antidote cleanse clears it.

## Stamp contract (DiloMovesServer 1.21 → DiloReworkFX / DiloPose / GameSounds)
All times are workspace:GetServerTimeNow(). Character attributes on the Dilo unless "target" is said. The "last" stamp is written after its group.
- **Barb Nova** (switch on):
  - Press: DiloNovaWindup 0.42, DiloNovaGap 0.4, DiloNovaCount 12, DiloNovaRange 44, DiloNovaKnockRadius 14, DiloNovaFlight (spine flight s), then DiloNovaAt (the press, last).
  - Ring 1 (press + windup): DiloNovaDir (Vector3, flat facing; spine i of ring 1 at yaw i x 30 deg, i = 0 straight ahead), DiloNovaHits1 ("name=n|..."), DiloNovaKnocked ("name|..."), then DiloNovaRing1At.
  - Ring 2 (ring 1 + gap): spines at yaw 15 + i x 30 deg from the same DiloNovaDir, DiloNovaHits2, DiloNovaSlowed ("name|..."), then DiloNovaRing2At.
  - On each slowed target: DiloFrostUntil, then DiloFrostAt (last).
  - Cut short: DiloPartSpineServerResult "cancelled".
- **Antidote Blast** (switch on):
  - Press: DiloBlastWindup 0.62, DiloBlastRadius 25, DiloBlastKnockRadius 14, then DiloBlastAt (the press, last).
  - Jolt: DiloBlastHealed ("name=hp|...", the Dilo first), DiloBlastHits ("name|...", enemies thrown), DiloBlastCleared ("Tag|..."), then DiloBlastJoltAt.
  - Each healed squadmate: DiloBlastHealHp, then DiloBlastHealAt (last).
  - Thrown enemies: HeadbuttShove* (players) / anchored glide (bots), plus DazedUntil / DazedBy / DazedAt.
- **Venom Wake** (switch on):
  - Every 1.20 jets stamp as before (DiloJetsFrom / To / Delay / Time / Result, DiloJetsAt last; DiloJetsLaunch moves the player). DiloWakeOn = true is written before DiloJetsAt.
  - DiloJetsTrailUntil is written at the dash's end (trail 5 s).
  - Each slowed target: DiloWakeSlowUntil, then DiloWakeSlowAt (last).
  - The old jets effects (DiloMovesFX / DiloPartsVFX / DiloKitV2FX) skip a dash while the Dilo's DiloWakeOn is true.
- **Looks rigs** (DiloKitLooksV2 1.1, KitJoint_<rig> welds on the segment, KitRestC0 attribute):
  - dnova (Torso): NA_Lift (rises on local +Y in Roblox space), NA_Deck1 / NA_Deck2 (spin about the lift axis), NA_D1Barb0-11 / NA_D2Barb0-11.
  - dblast (Tail1): DBA_Rotor (spins), DBA_Petal0-3 (hinge open), pieces DBA_Fluid* (scale down / up).
  - dwake (Torso): WA_GimbalL/R (pitch), WA_FanL/R (spin), WA_PetalL0-5 / WA_PetalR0-5 (flare).
  - Nested pivots (deck on lift, fan / petal on gimbal) are flattened: every rig welds to its segment, and the FX composes parent motion × own motion.
