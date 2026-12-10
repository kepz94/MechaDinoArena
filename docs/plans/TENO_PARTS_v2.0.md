# Mecha Dino Arena v2.0 parts — Teno Parts Rework (DRAFT, pre red-team)

**Goal:** make the Teno's mecha kit more mobile and more attacking (Kepu 2026-12-09 20:35 "way too passive ... a little more mobile and have more attacking options").
**Chosen direction:** swap out Stomp Shockwave, Herd Bellow and Challenge Call (points refunded) for Fault Line (B Rock Wave), Saw Claw (C) and Drill Burrow (A Nose Dive). Keep Tail Grab & Fling, Boulder Mortar, Hydraulic Leap, Shield Armor. Front Claws is re-pointed to the Claw Slam.
Mockup: docs/mockups/teno_parts_anim_v0.5.html (artifact 8fpaHmSjHJmBDQztFPGaeu). Picks: Kepu 2026-12-10 13:04.
**Architecture:** the same pattern as Raptor Kit v1.0. SkillTree retires the 3 parts (RAPTOR_SCENT_GONE pattern: dino "none", no LIVE_MECH) and adds 3 button parts (RAPTOR_MICRO pattern: unlocked whole, one number set). SkillEffects publishes TenoFault* / TenoSaw* / TenoDrill*. TenoMovesServer gets 3 new request handlers. The looks go through TenoKitV2Server / TenoKitLooksV2. The client poses, FX and sounds key off the server's *StartedAt / *At stamps, as every Teno part does now.

## Global Constraints
- Version tags: SkillTree 2.1, SkillServer 1.21, SkillEffects (next), TenoMovesServer 1.23, TenoAttackServer 1.14, TenoKitV2Server 1.1, TenoKitLooksV2 (next), MechaButtons (next), TenoPose 1.15, TenoMovesFX (next), GameSounds (next), PracticeKit (next). Each one goes in its script header + docs/VERSIONS.md + docs/ATTRIBUTES.md.
- Every change is additive and behind a switch: SkillTree.TENO_PARTS_V2 (false = 2.0 kit exactly), plus a script attribute per server feature.
- No em dashes in game copy. Parts are unlocked whole (ADR-016, SkillTree 1.96 / 1.99): one number set, steps 2-4 read "No upgrade (parts are unlocked whole)".
- Units: studs. Teno MoveRunSpeed 76 (TenoModelData 1.7).

## Do-not-touch
- Tail Grab & Fling, Boulder Mortar, Hydraulic Leap, Shield Armor handlers in TenoMovesServer (1.22 bodies).
- The Claw Slam impact rule, lag fill and lunge (TenoAttackServer 1.13), except where Front Claws is re-pointed.
- The retired parts' handlers, effects and look data stay in place (unused, like Scent Sense).
- SkillServer wallet math other than the one-time refund. ArenaPvP, HardpointServer, BotServer targeting core.

## Impact map (grounded 2026-12-10, repo d989158)
| Area | File | Change |
|---|---|---|
| Part list, texts, effects | src/shared/SkillTree.luau (2.0, 3769 lines) | v2.1 block at the end: retire tstomp / tbellow / tchallenge; add tfault / tsaw / tdrill; effects |
| Refund | src/server/SkillServer.server.luau (1.20) | one-time pspend refund per retired part bought (saved step >= 1, not given) |
| Character attributes | src/server/SkillEffects.server.luau | TenoFault*, TenoSaw*, TenoDrill* rows (the tstomp row pattern, line 456) |
| Moves | src/server/TenoMovesServer.server.luau (1.22, 1886 lines) | 3 remotes + handlers through check() / ok() / damage() / slow() / botHook |
| Burrow knock-out | src/server/TenoAttackServer.server.luau (1.13) | an enemy Teno's rear tail slam zone surfaces a burrowed Teno, stunned 1 s |
| Front Claws | TenoAttackServer + SkillTree frontclaws texts | Claw Slam reads TenoClawBonus / TenoClawSlow (stat rows are maxed for everyone, SkillTree 1.18) |
| Looks | src/shared/TenoKitLooksV2.luau, src/server/TenoKitV2Server.server.luau, src/server/TenoPartsServer.server.luau | TPart_tfault (claw spikes), TPart_tsaw (forearm buzz saw), TPart_tdrill (3 drill wedges: snout + both forearms); Lab cards |
| Buttons | src/character/MechaButtons.client.luau (TIMED_PARTS, line 630) | FAULT, SAW, DRILL (tap again = surface) |
| Poses | src/character/IdleAnimation/TenoPose.luau | Rock Wave stamp, saw wind / throw / catch, drill chin-lock / dive / burst |
| FX | src/client/TenoMovesFX.client.luau, src/client/TenoKitV2FX.client.luau, src/client/TenoPartsAnim.client.luau | v0.5 mockup effects: slabs + molten seam, saw + trail + sparks, drill lock + dive column + mound + eruption |
| Sounds | src/client/GameSounds.client.luau | tfault, tsaw (throw / hit / catch), tdrill (lock / dive / surface) |
| Bots | src/server/PracticeServer/PracticeKit.luau (line 140) | tfault ranged line, tsaw ranged, tdrill mobility |
| Burrow hiding | BotServer reads Hidden (line 1773) | burrowed Teno sets Hidden true, so bots drop it as a target |
| Tests | tools/tests/SkillTreeTenoParts.spec.luau, tools/tests/TenoPartsLooksV2.spec.luau | new part ids, retired ids, effects, refund |

Retire side effects (automatic once dino = "none"): seesPath false, isPart false, unlockSteps 0, sanitizeLoadout drops the slots, Lab / pregame / tutorial lists and PracticeKit bots skip them (the Scent Sense precedent, SkillTree 1.97).

## Numbers (from the v0.3-v0.5 pick pages)
- **Fault Line (tfault, attack):** claws stamp, a rock wave runs 40 studs straight ahead at 100 studs/s; 15 damage + slowed 40% for 2 s to every enemy on it (width 6 studs). Recharge 12 s.
- **Saw Claw (tsaw, attack):** a buzz saw thrown 50 studs along the aim, curves back to the Teno; 10 damage going out, 10 coming back (each enemy at most once per pass). Recharge 9 s.
- **Drill Burrow (tdrill, speed):** pieces lock (0.35 s), hop and dive (0.5 s); underground up to 4 s, immune, hidden; tap again to surface: 10 damage + knock-up within 10 studs. An enemy Teno's tail slam on it pops it out stunned 1 s. Recharge 14 s. Speed: see open question 1.

## Tasks (build order)
1. **SkillTree 2.1** (Logic): retire 3, add 3, effects, texts; spec tests.
2. **SkillServer 1.21 refund** (Logic + Wired): one-time per Teno record, flag `tenoV2Refund`; pspend -= 10 per retired part with saved step >= 1; never below 0; given parts are not refunded; SkillLastPoints "refund +N".
3. **SkillEffects** (Wired): publish the 3 attribute groups when bought and slotted.
4. **TenoMovesServer 1.23 Fault Line + Saw Claw** (Wired): handlers, wall stops, squad / mode rules, KilledWith "faultline" / "sawclaw".
5. **TenoMovesServer 1.23 Drill Burrow + TenoAttackServer 1.14 knock-out** (Wired): ForceField + DummyHealth refund (PachyStatsServer Last Stand pattern), Hidden, surfacing hit, tail-slam pop-out.
6. **Looks** (Wired): 3 part models + Lab cards.
7. **Client: buttons, poses, FX, sounds** (Wired): v0.5 parity, checked on the iPhone 17 Pro emulation and PC.
8. **Bots** (Wired): PracticeKit entries.
9. **Front Claws re-point** (Wired): see open question 3.
