# Mecha Dino Arena v1.0: Teno Bruiser (base kit)

**Goal:** the Teno plays like an aggressive bruiser, not a wall. It gets less health, runs faster, and has a base attack you can see from your own camera and land from farther away.
**Chosen direction:** A · Brawler, base kit only (Kepu 2026-12-09 21:04 "Let's Do A. We have to go over the mecha kit separately"). The attack is the rear-up **Claw Slam** (Kepu 20:58 "Rear-up claw slam").
- Prototype: docs/mockups/teno_bruiser_v0.2/index.html (v0.3 page, artifact https://claude.ai/artifact/3ZTF3NgVfEUKduBPRu2d2K).
- Reference clip: TenoBruiser_A2_v0.2.mp4. Blender scene: scripts/b_A2.py, the `slam(t)` pose.

**Architecture:** every number lives on the Teno model as attributes, in a new flagged block in TenoModelData. The existing scratch request ("scratch" kind on DinoTenoAttack) becomes the Claw Slam when the character's `TenoClawSlamEnabled` is true, so the input, remote, bot path and tutorial hooks all stay.
- The client plays a new pose and drives the 8-stud lunge.
- The server checks hits at the claws' landing point.
- A new FX block draws claw streaks, ground gouges, dust and a ring.
- Every change sits behind a switch. Switch off = today's scratch, exactly.

## Global Constraints
- Version tags:
  - TenoModelData 1.7, TenoAttackServer 1.13, TenoAttackTest 1.7 (1.6 was already taken by the island spawn lock; corrected at build), TenoPose 1.x+1, IdleAnimation (next), TenoFX (next).
  - Copy: Tutorial.client (next), TutorialRules (next), KillFeedServer (next).
  - Every header carries "Teno Bruiser v1.0".
- Additive only. Each script gets a new `-- vX.Y` block plus guarded hooks. Nothing existing is removed.
- Install with ScriptEditorService:UpdateSourceAsync using pre- and post-hash. Studio = repo before any publish.
- Distances on the model are scale-1 numbers multiplied by the character scale (the Teno is 2) unless a row says "world".
- Copy rules: no em dashes in game text, short lines, the existing button names (ATTACK).
- Mecha parts (tgrab, tmortar, tstomp, tbellow, tchallenge, tleap, tmud) are out of scope: separate session.
- Publish only on Kepu's "Publish", with the full pre-publish routine (fresh flow on the iPhone 17 Pro emulation).

## Do-not-touch
- The rear tail slam (ATTACK hold): TenoSlam*, TenoSlamAim, the Buck Off / Brace stat code.
- The Space leap and Hydraulic Leap: JumpTest / JumpServer, TenoLeap*.
- All 7 Teno mecha parts and their servers: TenoMovesServer, TenoPartsServer, TenoKitV2Server, TenoMovesFX.
- DinoHealthServer, StatServer and GrowthServer logic. They already read `DinoMaxHealth` and `MoveRunSpeed`; only the values change.
- AimLock / AimLockHUD (the Teno main attack is not a lock-on move).
- Every other dino's model data and attack scripts.

## Attribute names (TenoModelData 1.7 block, model attributes)

`TenoClaw*` is already taken by the Front Claws stat row (TenoClawGap / Cone / Bonus / Slow / SlowTime), so the new names use `TenoClawSlam*`.

| Attribute | Value | Meaning |
|---|---|---|
| TenoClawSlamEnabled | true | the ATTACK tap is the Claw Slam (false = the scratch) |
| DinoMaxHealth | 110 | was 150 |
| MoveRunSpeed | 76 | was 66 (walk stays 38) |
| TenoClawSlamDamage | 14 | per hit target |
| TenoClawSlamWindup | 0.22 | s, rear-up |
| TenoClawSlamTime | 0.14 | s, the slam; the hit lands at Windup + Time = 0.36 s |
| TenoClawSlamRecover | 0.30 | s, back to stand; the whole move is 0.66 s |
| TenoClawSlamGap | 0.66 | s, the earliest next tap |
| TenoClawSlamLunge | 4 | x scale = 8 studs forward during the slam |
| TenoClawSlamAhead | 4 | x scale = the landing point 8 studs ahead of the root at the hit |
| TenoClawSlamReach | 4 | x scale = 8-stud radius around the landing point (nearest hitbox point) |
| TenoClawSlamCone | 120 | degrees in front of the root (target root inside the cone) |
| TenoClawSlamShove | 6 | x scale, shove away from the landing point |

The geometry gives about 16 studs of reach from where the tap started: 8 of lunge plus 8 ahead, with an 8-stud radius around that point.

## Files
| File | New / extend | Responsibility |
|---|---|---|
| src/shared/Models/TenoModelData.luau | extend (1.7 block) | the numbers above |
| src/server/TenoAttackServer.server.luau | extend (1.13) | server authority: checks, the hit at the landing, damage, shove, stamps, the bot lunge |
| src/character/TenoAttackTest.client.luau | extend (1.7) | the tap goes to the Claw Slam; local state and gap; the player lunge |
| src/character/IdleAnimation/TenoPose.luau + init.server.luau | extend | the "claw" pose phase and who plays it |
| src/client/TenoFX.client.luau | extend | streaks, gouges, dust, ring, pops |
| src/client/Tutorial.client.luau, src/shared/TutorialRules.luau, src/server/KillFeedServer.server.luau | extend | copy: "Claw Slam" |

## Deterministic map (new states)
| Condition | Result |
|---|---|
| Tap (released before TenoSlamHoldMin), `TenoClawSlamEnabled` true, `TenoClawSlamClientEnabled` ~= false | client: TenoLocalState "claw", TenoLocalAt = press time, lunge starts at +Windup; FireServer("scratch", stamp) |
| Same with `TenoClawSlamEnabled` false or the switch off | today's scratch, exactly |
| Tap within TenoClawSlamGap of the last Claw Slam | TenoInputResult "cooldown", no pose, no request |
| Server, kind "scratch", `TenoClawSlamEnabled` true and `TenoClawSlamServerEnabled` ~= false | the refusal checks in today's order ("dead", "disabled", "menu", "stunned", "dazed", "pinned", "busy", then "cooldown" against TenoClawSlamGap); else "ok", TenoClawSlamAt = stamp, impact scheduled at stamp + Windup + Time |
| Impact | P = HRP + flat LookVector x Ahead x s; targets = today's target rule, nearest hitbox point within Reach x s of P and root inside Cone/2 of the facing. Each takes Damage x the scratch's modifiers (Energy Shield, armor, Back Plating, Sap Wall line from P) and a Shove x s away from P. Writes TenoClawSlamHitAt, TenoClawSlamLand (Vector3), TenoClawSlamTargets, and also TenoScratchHitAt / TenoScratchTargets (tutorial and pop compatibility) |
| The Teno dies, is stunned, pinned or opens the menu between the press and the impact | no impact (as the scratch); the client stops the lunge and the pose |
| Lunge (player): from Windup to Windup + Time | the client sets the flat HRP velocity to look x (Lunge x s / Time), keeping Y. It stops early when a shapecast 3 x s wide, 2 studs ahead, hits a dino hitbox or a collidable wall. |
| Lunge (bot, BotUse) | the server slides the bot root the same distance (the scratch-shove anchored slide pattern, landing height from BotGround) |
| Server lunge sanity | if the root at impact is more than (Lunge x s + 4) studs from the press position along the facing, P is taken from the press position + (Lunge + Ahead) x s instead. Diagnostic TenoClawSlamClamped. |

## Tasks

### Task 1: Numbers on the model · Mode: Wired (Studio)
**Files:** Modify `src/shared/Models/TenoModelData.luau` (append a 1.7 flagged block after the attributes table: `TENO_BRUISER = true`; when true, write the 13 attributes above into the attributes).
**Interfaces:**
- Produces: the model attributes above on every Teno character and Teno bot built from TenoModelData.
- Consumes: DinoHealthServer reads `DinoMaxHealth`; SprintTest reads `MoveRunSpeed`.
**Steps:**
- [ ] Add the block and the version.
- [ ] Install, then Play as a Teno.
- [ ] Read Humanoid.MaxHealth, DinoMaxHealthSet and StatBase_MaxHealth.
- [ ] Sprint 3 s and measure the flat speed.
- [ ] Commit.
**Acceptance:**
- A fresh Teno: MaxHealth 110 and Health 110.
- Sprint speed 76 within 2 studs/s.
- `TENO_BRUISER = false` gives MaxHealth 150 and run 66.
- Teno practice bots get 110 too (PracticeBots reads DinoMaxHealth).
**Out of scope:** StatServer / GrowthServer logic.

### Task 2: Server Claw Slam · Mode: Wired (Studio)
**Files:** Modify `src/server/TenoAttackServer.server.luau` (1.13 block plus a guarded branch in the "scratch" handler, beside doScratch, which stays unchanged).
**Interfaces:**
- Consumes: Task 1 attributes.
- Produces:
  - character TenoClawSlamAt, TenoClawSlamHitAt, TenoClawSlamLand (Vector3), TenoClawSlamTargets (comma names), TenoClawSlamClamped;
  - TenoScratchHitAt / TenoScratchTargets set at the impact too;
  - script switch TenoClawSlamServerEnabled.
**Steps:**
- [ ] Branch.
- [ ] Impact geometry.
- [ ] Modifiers reused from doScratch's damage path.
- [ ] Bot slide.
- [ ] Sanity clamp.
- [ ] Studio checks.
- [ ] Commit.
**Acceptance:**
- Held bot 14 studs ahead: a tap hits for 14 at 0.36 s ± 0.03.
- Bot 22 studs ahead: miss.
- Bot 70° to the side at 12 studs: miss.
- Energy Shield: 0 damage.
- Refusals measured: stunned / pinned / menu / cooldown.
- A Teno practice bot's claw slam (BotUse) slides it 8 studs on the ground (not into a tree: BotGround).
- Switch off = today's scratch: hit at 0.17 s, about 11 studs.

### Task 3: Client tap and lunge · Mode: Wired (Studio, PC and the iPhone emulation)
**Files:** Modify `src/character/TenoAttackTest.client.luau` (1.7).
**Interfaces:**
- Consumes: Task 1 attributes; Task 2 results.
- Produces: TenoLocalState "claw", TenoLocalAt, TenoClawSlamLungeDist (diagnostic); switch TenoClawSlamClientEnabled.
**Steps:**
- [ ] Tap branch.
- [ ] Gap.
- [ ] Lunge drive on Heartbeat with the shapecast stop.
- [ ] Cancel on death / stun / pin / menu.
- [ ] Studio checks.
- [ ] Commit.
**Acceptance:**
- An open-field tap moves the root 8 ± 1 studs.
- Lunging at a held bot 10 studs ahead stops in front of it (no overlap).
- Lunging at a wall stops at the wall.
- A stun during the windup gives no lunge.
- Taps faster than 0.66 s do nothing extra.
- Hold-and-release still does the tail slam.

### Task 4: Claw Slam pose · Mode: Wired (Studio capture for Kepu)
**Files:** Modify `src/character/IdleAnimation/TenoPose.luau` (CLAW_UP / CLAW_DOWN poses and the "claw" phase) and `src/character/IdleAnimation/init.server.luau` (play it for TenoLocalState "claw" on the owner, TenoClawSlamAt on others).
**Interfaces:**
- Consumes: TenoLocalState / TenoLocalAt (Task 3), TenoClawSlamAt (Task 2), and the Windup / Time / Recover attributes.
- Produces: the "claw" phase in attack(phase, t, hold, s, now).
**Layout (the pose):** match b_A2.py slam(t).
- **Up, at Windup:** body reared 40°, neck -12, head -10, both arms up 150° and splayed 18° out, hind legs crouched.
- **Down, at Windup + Time:** body pitched forward 16°, arms -45° (claws on the ground ahead), left leg forward.
- **Hold:** 0.06 s at 90%.
- **Return:** back to rest over Recover.

The angles are Blender degrees; map them to the Motor6D axes and tune in Studio until a side capture matches the clip.
**Acceptance:**
- A side capture and a game-camera capture match the clip's beats: the claws show over the back during the rear-up, and the slam lands at 0.36 s.
- Other clients see the same pose.
- Kepu approves the capture before publish.

### Task 5: Claw Slam effects · Mode: Wired (Studio capture)
**Files:** Modify `src/client/TenoFX.client.luau` (new block; the scratch streaks stay for switch off).
**Interfaces:**
- Consumes: TenoLocalState "claw" / TenoLocalAt (own), TenoClawSlamAt / TenoClawSlamHitAt / TenoClawSlamLand / TenoClawSlamTargets (all).
- Produces: switch TenoClawSlamFxEnabled.
**Layout:**
- **Streaks:** 3 Trails per claw (Attachments on each hand), from Windup x 0.55 to the hit + 0.04 s.
  - Centre trail: FFF5E0, width 0.5 x s.
  - Two side trails: F9B248, 0.35 x s.
  - Lifetime 0.15 s.
- **At the hit (TenoClawSlamLand):**
  - 2 x 3 ground gouges at ±1.7 x s sideways. Each is 0.26 x s wide, 8.4 x s long, colour 3A2A1C, on the ground; it stays 1.4 s, then fades 0.5 s.
  - A Neon glow strip over each gouge for 0.6 s.
  - An 8-puff dust burst.
  - A thin ring growing to 7 x s over 0.5 s.
  - "-14" pops on the targets (the existing pop path).
**Acceptance:**
- From the game camera on PC and phone the streaks are visible during the rear-up and the slam, and the gouges sit on the ground (not floating, not buried).
- Others see the same at the impact.
- Switch off = today's FX.

### Task 6: Copy · Mode: Wired (Studio)
**Files:** Modify `src/client/Tutorial.client.luau` (hatch card row: "Claw Slam", "tap", "Rear up and slam your claws down.", DMG 14), `src/shared/TutorialRules.luau` (training step n "Claw Slam", line "Rears up and slams in front of you."), `src/server/KillFeedServer.server.luau` (weapon "Claw Slam"). Each is guarded by the Teno's TenoClawSlamEnabled / a script switch.
**Acceptance:**
- The fresh flow with a Teno hatch shows "Claw Slam" on the hatch card and the training step.
- The step completes on a Claw Slam hit.
- The kill feed says "Claw Slam".

### Task 7: In-game capture and sign-off · Mode: Wired
**Steps:**
- [ ] Record the Claw Slam in Studio from the game camera (phone + PC) and from the side.
- [ ] Send it to Kepu next to the clip.
- [ ] Fix what he flags.
- [ ] Then the pre-publish routine on his "Publish".

## Self-review
- **Coverage:** health, run speed, attack visibility, reach and animation each map to a task (T1 / T1 / T4 + T5 / T2 + T3 / T4). The parts are deferred by Kepu.
- **Placeholders:** none.
- **Names:** the TenoClawSlam* names are the same in every task.
- **Fence:** no task touches the tail slam, the leap, the parts, AimLock or the health servers.

## Red-team (Kepu 2026-12-09, all four recommended answers)
- **Hit timing:** keep 0.36 s, readable over fast. The timing numbers stay tunable attributes, so tune after play.
- **Lunge on the client:** OK as planned. It stops at walls and dinos, and the server caps the distance (TenoClawSlamClamped).
- **Health 110:** just 110, no armor. This is an accepted risk (the Teno dies more often in melee); retune after playtests.
- **Joint mapping:** an in-game capture next to the clip goes to Kepu before publish (Task 7).
