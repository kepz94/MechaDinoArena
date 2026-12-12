# Mecha Dino Arena v1.0 parts: Troodon new parts (Orbit Pods + Swap Pod)

**Status:** red-teamed 2026-12-11 (Kepu's calls below), ready to file. Planning ticket MDA-663.
**Goal:** two new Troodon mecha parts with new abilities: Orbit Pods (Attack) and Swap Pod (Speed).
**Intent (Kepu 2026-12-11):**
- 19:05: "more mecha parts with new abilites. mocking up some for the troodon". Answers: 2 Attack + 2 Speed, fresh ideas, idea cards first, 3 cards per part.
- 19:18, from the pick sheet: "Attack A2 Orbit Pods; Speed S5 Swap Pod". Then "Just these 2".
- 19:36, looks / animations / effects: Orbit Pods = look B Back drum, animation B Flare, effect C Spore bulbs. Swap Pod = look C Crest beacon, animation B Overhand, effect B Warp streak.
- 19:57, mounts: Orbit Pods mount C (right hip). Swap Pod mount A (top of the head).
- Standing rule (18:39): every hit must show it landed (flash + tag + knockback or badge).

**Mockups:**
| What | File | Artifact | Commit |
|---|---|---|---|
| Pick sheet | docs/mockups/troodon_attack_speed_parts_v0.1.html | 9ziqH4LaZ9F2xpz6JKJxN6 | 6e9750f |
| Looks / animations / effects | docs/mockups/troodon_orbit_swap_v0.1.html | 7jw89jLL4ZhuvaChVncdsM | 18089ca |
| Hardware and mounts | docs/mockups/troodon_part_mounts_v0.1.html | FLsY8avznVBLUEMDB6axZh (version 2 = the red-team changes) | 7a9515f, then the red-team commit |

Sources live in tools/troodon_orbit_swap_mockup: np.js, np2.js, mounts.py, build.py, build_mounts.py.

**Architecture:** the Troodon slot-parts pattern (TROODON_SLOTPARTS_v1.0) plus the Teno v2.1 "unlocked whole" pattern (TENO_PARTS_v2.0):
- **SkillTree:** gains 2 button parts. Owner Troodon, LIVE_MECH. One number set; steps 2-4 read "No upgrade (parts are unlocked whole)".
- **SkillEffects:** publishes `TrooPartOrbit*` and `TrooPartSwap*` when a part is bought AND slotted.
- **TrooSlotServer:** gains the two request handlers. They reuse its check() / ok() / mayHarm() / damage() / botHook() / sleepPick().
- **Looks:** come from the mount mockup rows, through a new generated module. TrooKitLooksV2's Blender-generated rows stay untouched.
- **Client:** poses, effects and hit marks key off the server's stamps, like every Troodon part today.

## Global Constraints
- **Version tags.** Each script bumps from the live version, re-read at build time. Each new version goes in the script header, docs/VERSIONS.md and docs/ATTRIBUTES.md. Seen today in docs/VERSIONS.md:
  - SkillTree 2.6 -> 2.7
  - SkillEffects 1.67 -> 1.68
  - TrooSlotServer 1.4 -> 1.5
  - TrooPartsServer 1.2 -> 1.3
  - TrooKitV2Server 1.0 -> 1.1
  - TrooKitLooksV2 1.0 -> 1.1
  - TrooNewPartLooks 1.0 (new)
  - TrooPose 1.8 -> 1.9
  - TrooNewPartsFX 1.0 (new)
  - MechaButtons 1.58 -> 1.59
  - AbilityBar 1.48 -> 1.49
  - GameSounds 1.26 -> 1.27
  - PracticeKit 1.9 -> 1.10
  - Tutorial 1.17 -> 1.18
  - LabClipRecipes 1.3 -> 1.4
  - HubLockRules 1.2 -> 1.3
- **Switches.** Every change is additive and behind a switch. False = today exactly.
  - Module flag `SkillTree.TROO_NEW_PARTS`.
  - Script attributes, default true: `TrooSlotOrbitEnabled`, `TrooSlotSwapEnabled`, `TrooKitV2OorbitEnabled`, `TrooKitV2OswapEnabled`, `TrooNewPartsFXEnabled`, `TrooPoseNewPartsEnabled`.
- **Copy:** no em dashes in game copy.
- **Units:** studs on the x2 Troodon (MoveRunSpeed as TroodonModelData).
- **Process:**
  - Testing uses Studio tools only, with bots and ZZ_ dummies; no second player.
  - Install by multi_edit / execute_luau and verify by hash.
  - Leave 0 ZZ_ objects behind.
  - Publish only on Kepu's "publish".
- **Hit feedback (Kepu 18:39):** every landing shows the same set as TenoMovesFX 1.13: a white flash and a tag (POP / -10 / SLOW / DAZED / BLOCKED) on the target, plus a knockback or a badge.

## Do-not-touch
- The 10 live Troodon parts' numbers, handlers, looks and effects:
  - TrooSlotServer's Bloom / Burst / Dome / Sleep / Sentry bodies (1.4).
  - TrooMovesServer.
  - TrooKitLooksV2's existing ROWS.
  - TrooPartsFX / TrooSlotFX / TrooReworkFX.
- Glow Pod Toss (TrooAttackServer) and Evade Hop.
- The other dinos' kits. SkillServer wallet math. AimLock's pick rules (used, not changed).
- TenoMovesServer: knockHit is copied, not edited.

## Numbers (one set, the ★ column of the pick sheet; Kepu red-team call 1)
**Orbit Pods (`oorbit`, attack, button):**

| Number | Value |
|---|---|
| Wind-up | 0.32 s (the Flare) |
| Pods out | 0.24 s to 12 studs |
| Pods | 4 |
| Circle | One turn every 1.6 s, for 6 s |
| Pod touch | 10 damage, knocked 6 studs away from the Troodon, 30% slower for 1 s (TrooSlowMul 0.7; call 5) |
| Latch or too close | A dino latched on / grabbing / pinning the Troodon, or within 4 studs of it, pops a pod at once: same hit, and the latch / grab / pin is shaken off (ShakeOffAt / ShakeOffReason "orbitpods"; call 2) |
| End | When the 6 s end, pods still circling fly at the nearest enemy within 40 studs (0.3 s), same pop |
| Recharge | 11.9 s |

**Swap Pod (`oswap`, speed, button):**

| Number | Value |
|---|---|
| Wind-up | 0.34 s (the Overhand throw); the beacon pops the pod into the hands at 0.06 s |
| Flight | 120 studs/s |
| Range | 81 studs |
| Hit on an enemy | Swap places 0.1 s later; target dazed 0.5 s |
| Hit on a squadmate | Swap, no daze |
| Mid-air | Swap exactly as is: the target goes to the Troodon's spot even when that spot is in the air, and falls from there (call 3) |
| Ground or no target | Half the recharge comes back |
| Recharge | 11.9 s |

**Looks (mount mockup rows, exported by mounts.py):**
- `oorbit` mount C: right thigh (LegR) at 0.85 size. 28 pieces, with 4 bulbs (call 1). Rigs: OR_Drum (turns about its axis) and OR_Pod0-3. At rest it is clear of all 10 live looks; the closest is the Feather Shed, 0.32 studs away (0.22 while running).
- `oswap` mount A: head top, nudged 0.2 studs right and 0.1 back (call 4). 13 pieces. Rig: OW_Pod. Closest is the Sleep Dart, 0.18 studs away at rest and in the move (it was 0.02 before the nudge).

## Impact map (grounded 2026-12-11, repo 7a9515f)
| Area | File | Change |
|---|---|---|
| Part list, texts, effects | src/shared/SkillTree.luau | v2.7 block at the end: TROO_NEW_PARTS, part("oorbit", "Orbit Pods", "attack"), part("oswap", "Swap Pod", "speed"), BUTTONS, LIVE_MECH, OWNER Troodon, oOrbit* / oSwap* effects, one text + 3 "No upgrade" |
| Character attributes | src/server/SkillEffects.server.luau (TrooPartSentry row, line 1366) | rows TrooPartOrbit (Pods, Radius, Time, Damage, Knock, SlowTime, SlowMul, Cooldown, Star) and TrooPartSwap (Range, Daze, Cooldown, Squad), each + Enabled, when bought and slotted |
| Server | src/server/TrooSlotServer.server.luau | Remotes DinoTrooOrbitRequest(stamp) and DinoTrooSwapRequest(stamp, aimDir, aimPoint), botHook on both. Orbit: pod clock on the server, contact test every Heartbeat, pop = damage() + knock (TenoMovesServer 1.27 knockHit copy) + TrooSlowUntil / TrooSlowMul (SprintTest reads it; bots: WalkSpeed scale). Swap: the Sleep Dart flight + sleepPick (AimLock), then the place swap (PivotTo on both, feet on the ground by raycast), DazedUntil |
| Looks data | src/shared/TrooNewPartLooks.luau (new, generated by tools/troodon_orbit_swap_mockup/mounts.py --export) | the oorbit / oswap rows (TrooKitLooksV2 row format) |
| Looks builder | src/shared/TrooKitLooksV2.luau 1.1 | if TrooNewPartLooks is present and TrooKitV2NewRowsEnabled: append its rows; the generated ROWS block is not edited |
| Part models | src/server/TrooPartsServer.server.luau 1.3, src/server/TrooKitV2Server.server.luau 1.1 | OPart_oorbit / OPart_oswap (TrooPartOrbitEnabled / TrooPartSwapEnabled), dressed with the kit looks; Lab cards |
| Buttons | src/character/MechaButtons.client.luau (TIMED_PARTS, line 706), src/character/AbilityBar.client.luau (line 375) | ORBIT PODS (no aim), SWAP POD (aim like the Sleep Dart); recharge + "active" while TrooOrbitUntil; PC + gamepad + phone |
| Poses | src/character/IdleAnimation/TrooPose.luau 1.9 | Flare at TrooOrbitAt (mockup keys NA.OF_*), the Overhand throw at TrooSwapAt (THROW_W) + the arrival skid at TrooSwapDoneAt |
| Effects | src/client/TrooNewPartsFX.client.luau 1.0 (new) | drum spin + bulbs leave, Spore bulbs circling (from the server clock), pops, the beacon-to-hands pop, the pod flight, the Warp streak swap, hit marks |
| Sounds | src/client/GameSounds.client.luau 1.27 | reuse current sound ids (call 6): drum spin = osentrydeploy, pod pop = osleephit, Orbit press = osentrythrow, Swap throw = osentrythrow, swap = the Portal Rift oportal sound; no new assets |
| Bots | src/server/PracticeServer/PracticeKit.luau (line 130) | oorbit kind "self" (enemy within 14 studs), oswap kind "target" |
| Cards, clips, hub | Tutorial.client.luau (line 1166), LabClipRecipes.luau (line 288), HubLockRules.luau (line 15) | the two cards, two Lab clips, oorbit in the hub lock list (it deals damage) |
| Tests | tools/tests/SkillTreeTrooNewParts.spec.luau (new) | ids, owner, area, effects, texts, switch off = 2.6 |

## Deterministic map
| State | Condition | Result |
|---|---|---|
| Orbit press | check() passes (alive, Troodon, TrooPartOrbitEnabled, not menu / stunned / pinned / placing a rift / dazed / silenced, ReadyAt passed) | ok(): ReadyAt = t + cooldown; TrooOrbitAt = t; pods live from t + 0.56 to t + 6.56 (TrooOrbitUntil) |
| Orbit refused | any check fails | TrooPartOrbitServerResult = the reason, nothing spent |
| Pod touch | an enemy (mayHarm: not a squadmate, not rift-hidden, mode rules) within 1.2 + its radius of a live pod, vertical within 8 studs | pod gone (TrooOrbitPopIdx / PopAt / PopTarget), damage 10, knock 6 studs (skipped while EnergyShieldUntil / TenoShieldUntil is ahead: BLOCKED), 30% slower for 1 s, KilledWith "orbitpods" |
| Latch / grab / pin / too close | pods live, an enemy latched on (PounceLatched + PounceLatchPart into the Troodon), holding it (HookHeldUntil / TenoGrabHeldUntil / PinHeld by it) or within 4 studs | the nearest live pod pops on it at once (same hit) + ShakeOffAt / ShakeOffReason "orbitpods" on the holder |
| Same enemy again | after its knock (0.3 s) | can pop another pod |
| Troodon dies / respawns | any | pods end (TrooOrbitUntil = now) |
| Troodon stunned / pinned | any | pods keep circling (a defence) |
| ★ end | 6 s up, pods left, enemy within 40 | each flies at it (0.3 s), same pop |
| Swap press | check() passes | ok(); TrooSwapAt; pod leaves at +0.34 from the hand point, flies 120 studs/s up to 81 studs, sleepPick + raycast |
| Swap hit, enemy | swappable (not anchored, not held / latched / pinned / grabbed, not shielded, not rift-hidden, mode allows) | +0.1 s: both swap ground spots, target DazedUntil = +0.5, TrooSwapDoneAt; tags DAZED |
| Swap hit, shielded / held | otherwise | no swap, BLOCKED tag, half recharge back |
| Swap miss | ground / range end / no target | half recharge back (ReadyAt = t + cooldown / 2), TrooSwapResult "miss" |
| Swap hit, squadmate | ★ rule | swap, no daze |
| Swap hit, Troodon in the air | gliding / jumping | swap as is: the target is placed at the Troodon's spot in the air and falls; the Troodon lands on the target's ground spot |
| Troodon dies in flight | any | no swap |

## Tasks (build order)
1. **SkillTree 2.7 + spec** (Logic): parts, effects, texts, switch; the spec fails first.
2. **SkillEffects 1.68** (Wired): the two attribute rows.
3. **TrooSlotServer 1.5: Orbit Pods** (Wired). Tested on bots and a ZZ_ dummy: pop, knock 6 (measured), slow 0.7, a fake latch popped + shaken off, death end, the ★ end.
4. **TrooSlotServer 1.5: Swap Pod** (Wired). Tested: hit on a bot swaps the ground spots (measured), shielded = blocked, miss = half recharge, hits while gliding.
5. **Looks:** TrooNewPartLooks 1.0 + TrooKitLooksV2 1.1 + TrooPartsServer 1.3 + TrooKitV2Server 1.1 (Wired). Fit is re-measured in Play against the 10 live looks.
6. **Client:** TrooPose 1.9 + TrooNewPartsFX 1.0 + MechaButtons 1.59 + AbilityBar 1.49 (Wired). Mockup parity, PC and iPhone 17 Pro emulation.
7. **Bots, cards, clips, hub, sounds** (Wired).
8. **Checks and docs:** Studio = repo by hash, console clean, 0 ZZ_. VERSIONS / ATTRIBUTES. Not published until "publish".

## Red-team (2026-12-11) and Kepu's calls
1. **Numbers.** Every bought Troodon part runs at its ★ numbers (UNLOCK_FULL), but the mockups showed rank I (3 pods). Call: "★ set". Orbit gets 4 pods, 11.9 s and the end fling. Swap gets 81 studs, 11.9 s and squadmates. The drum gets a 4th bulb (mount mockup version 2).
2. **Latched dino inside the ring.** The ring sits at 12 studs, so a raptor latched on the Troodon was never touched. Call: "Pop on latch". Latch / grab / pin / within 4 studs pops a pod at once and shakes the holder off.
3. **Swap mid-air.** A gliding Troodon would put the enemy in the air. Call: "Swap as is".
4. **Head mount touched the Sleep Dart** (0.02 studs). Call: "Nudge to clear". Moved 0.2 right and 0.1 back; now 0.18 studs clear.
5. **Slow amount was missing.** Call: "30% slower" (x0.7, 1 s).
6. **Sounds need uploaded assets.** Call: "Reuse current sounds".
7. **Scope.** Call: "One build", both parts in one publish.
