# Character attributes

**Where to change them:** in Studio, select `StarterPlayer > StarterCharacter` and scroll the Properties panel
to **Attributes** (values there apply to every new spawn). While playing, select your character model under
`Workspace` (your player name) to change them live for that session only.

All tuning lives in attributes on the character model (`StarterPlayer.StarterCharacter`), so values can be
changed in Studio's Properties panel without touching code. Defaults below are the current values.

## Movement (test values — SRD speeds not decided yet)
| Attribute | Value | Meaning |
|---|---|---|
| MoveWalkSpeed | 20 | Walk speed (studs/s) (was 16) |
| MoveRunSpeed | 44 | Run speed while Shift is held (was 34, before that 28) |
| MoveRoarSpeed | 4 | Speed while roaring |
| MoveCreepSpeed | 10 | Speed while C is held (creep) |

Speed priority (SprintTest 1.2): roar > run > creep > walk. SprintTest 1.4: roar > exhausted (creep speed) > run > creep > walk.

## Stamina (StaminaServer 1.1 / StaminaBar 1.0)
| Attribute | Value | Meaning |
|---|---|---|
| StaminaEnabled | true | false = always full, never exhausted |
| StaminaMax | 100 | Full bar |
| StaminaRunTime | 15 | Seconds of running from full to empty |
| StaminaRefillTime | 5 | Seconds to refill from empty |
| StaminaBiteCost | 10 | Stamina per accepted bite (bites are never blocked; clamped at 0) |
| StaminaRegenDelay | 0.75 | Seconds after the last run, bite or leap before refilling starts |
| StaminaRecoverFraction | 0.25 | Exhausted until the bar refills to this share (25%) |
| StaminaTiredBiteMul | 0.6 | Damage × for a bite started while exhausted (BiteServer 1.4, every target incl. the dummy): torso 15, head 23, tail 8 |

Drains only while the dino really runs (run key held, not exhausted, horizontal speed above halfway between walk and run speed).
At 0: `Exhausted` = true → creep crouch (CreepServer 1.1) at MoveCreepSpeed, no running (SprintTest 1.4), red pulsing bar.
Curve (replicated): `StaminaValue`, `StaminaRate` (per s), `StaminaAt` (server time); stamina = clamp(Value + Rate × (now − At), 0, Max).
Diagnostics: server `StaminaState` (full/running/delay/refilling/exhausted/disabled), `StaminaLastEvent`, `StaminaRunWanted`,
`StaminaBiteCount`, `StaminaJumpCount` (1.1), `StaminaExhaustCount`, `Exhausted`, `CreepWanted`; client `StaminaBarState` (waiting/normal/low/exhausted), `StaminaShown`.

Pounce-only stamina (StaminaServer 1.4 / StaminaBar 1.1; TRexModelData 1.22 / RaptorModelData 1.12): `StaminaPounceOnly` = true →
no run drain, never `Exhausted`; costs `StaminaBiteCost` 0, `JumpStaminaCost` 0, `RamStaminaCost` 0; `PounceStaminaCost` 15 and
`PounceLatchDrain` 15/s unchanged (a latch / pin starts at 85 and releases at 0 after about 5.7 s; balance pass 1, RaptorModelData 1.14: drain 32 + PounceLatchMaxTime 2.5 s); refill hidden at the normal rate.
The bar shows only while `PounceLatched` (latch or pin); client `StaminaBarState` adds "ground" (hidden on the ground) and
"disabled" (StaminaEnabled false). Verified in Play: pin → bar 85 → 0 in 5.69 s, release "stamina", bar hidden after; three T-Rex
bites left stamina at 100.

## Kill regen (KillRegenServer 1.0 / BiteServer 1.6 / PounceServer 1.3)
| Attribute (character) | Value | Meaning |
|---|---|---|
| KillRegenEnabled | true | Heal after a kill |
| KillRegenFraction | 0.25 | Share of MaxHealth given back per kill (T-Rex 50, raptor 15) |
| KillRegenTime | 5 | Seconds the heal is spread over (evenly, capped at MaxHealth; each kill stacks its own stream) |

Kill = the killing blow on a bot (`IsBot`): the bite or pounce hit that takes `DummyHealth` from above 0 to 0 stamps the bot with
`KilledBy` (player name), `KilledByUserId`, `KilledWith` ("bite" / "pounce") and, last, `KilledAt`; the bot gets
`KillRegenCredited` (player name / "noPlayer" / "dead" / "disabled").
Diagnostics: character `KillCount`, `LastKillTarget`, `LastKillWith`, `KillRegenActive`, `KillRegenRemaining`, `KillRegenLastAmount`,
`KillRegenLastAt`, `KillRegenHealed` (+ `KillRegenHealedExact`); player `DinoKills`; script `KillRegenServerVersion`, `KillRegenKills`.
Verified in Play: T-Rex bite kill 100 → 150; raptor pin kill 30 → 45 in a straight line over 5.00 s.

KillRegenServer 1.1 (Kepu 2026-10-30, every dino): script attribute `KillRegenHealEnabled` (default false) — false = no kill heal; kills still
counted, the bot's `KillRegenCredited` reads "healOff". true = 1.0. The heal after 8 s without damage is SkillEffects 1.19 (below).

## Hunger and thirst (SurvivalServer 1.0 / SurvivalBars 1.0)
Modelled on The Isle (Evrima): two meters that drain over time; an empty meter damages health until the dino eats /
drinks or dies. No link to stamina; no passive regen (KillRegenServer 1.0 unchanged).

| Attribute (character) | Value | Meaning |
|---|---|---|
| SurvivalEnabled | true | Meters run; false = frozen, HUD hidden, E not taken |
| HungerMax / ThirstMax | 100 / 100 | Meter size (both species) |
| HungerDrainTime / ThirstDrainTime | 480 / 360 | Seconds from full to empty at drain mul 1 (Arcade pace) |
| SurvivalDrainMul | by Species | TRex 1, Raptor 1.25 (raptor: 384 s / 288 s); set to override |
| StarveDamageRate / DehydrateDamageRate | 0.01 / 0.01 | Share of MaxHealth lost per second while that meter is 0 (both empty = both) |
| EatRate / DrinkRate | 10 / 15 | Meter points per second while holding E |
| EatRange | 8 | Flat (X/Z) studs from the head to the carcass box |
| EatHeight | 20 | Head at most this far above the carcass box top / below its bottom |
| SurvivalWarnFraction | 0.2 | Below this share of max: warning (red pulsing bar) |

| Attribute (SurvivalServer script) | Value | Meaning |
|---|---|---|
| SurvivalCarcassEnabled | true | KO'd / killed bots leave a carcass |
| SurvivalCarcassTime | 90 | Seconds a carcass stays (or until eaten) |

State (character, server): `Hunger`, `Thirst` (exact), `HungerState` / `ThirstState` (ok / warning / empty), `SurvivalState`
(ok / warning / starving / dehydrating / starvingAndDehydrating / dead / disabled), `SurvivalCanEat`, `SurvivalNearCarcass`,
`SurvivalCanDrink`, `SurvivalWaterSource` (lake / sea / none), `SurvivalAction` (none / eating / drinking).
Diagnostics (character, server): `SurvivalVersion`, `SurvivalLastChange` + `SurvivalLastChangeAt` (meter state from → to and the
value that triggered it), `SurvivalActionResult` (started / released / full / outOfRange / notInLake / dead / disabled / switched /
badArg), `SurvivalActionStartedAt` / `SurvivalActionStoppedAt`, `LastAteAt`, `LastDrankAt`, `SurvivalFoodEaten`, `SurvivalWaterDrunk`,
`StarveDamageTaken` / `DehydrateDamageTaken` (exact), `SurvivalDamageTaken` (whole), `SurvivalDiedOf`.
Diagnostics (character, client): `SurvivalBarsVersion`, `SurvivalBarsState` (normal / warning / empty / disabled), `SurvivalHint`,
`SurvivalInputBound`, `SurvivalHolding`.
Carcass (Workspace.DinoCarcasses.Carcass_<Species>_<n>): `Carcass`, `CarcassSpecies`, `CarcassFood`, `CarcassFoodMax`, `CarcassFrom`,
`CarcassKilledBy`, `CarcassCreatedAt`, `CarcassExpiresAt`. Script: `SurvivalServerVersion`, `SurvivalCarcasses`, `SurvivalCarcassesMade`,
`SurvivalCarcassesEaten`, `SurvivalCarcassesExpired`, `SurvivalCarcassLastRemoved`, `SurvivalCarcassLastSkipped`.
Verified in Play (T-Rex): drain 0.208 / 0.278 per s; lake drink 40 → full ("full"); sea shallows = "sea", no drink, E not bound;
raptor carcass 60 food eaten at 10/s, carcass removed ("eaten"), action stopped "outOfRange"; Hunger 0 → 2 HP/s (1% of 200);
Ram not triggered while E ate / drank.

## Camera (CameraZoom)
| Attribute | Value | Meaning |
|---|---|---|
| CameraStartZoom | 35 | Camera distance (studs) set on every spawn; scroll / pinch still zooms |

## Shoulder camera (ShoulderCam 1.0 / TurnLimit 1.1 aim mode)
Fixed over-the-shoulder camera on the owner's client (Scriptable camera, cursor locked to the centre, small white
centre dot). Mouse / right stick / touch drag (right 60% of the screen) aims; the body turns toward the camera yaw at
`TurnLimitRate` (TurnLimit 1.1 `TurnLimitMode` = "aim", set by ShoulderCam): W/S move along the aim, A/D strafe.
Q / gamepad R3 / touch **Shoulder** swaps shoulders (starts right = dino on the left of the screen). Hold Left Alt (or
open the Roblox menu) for a free cursor. Scroll / pinch zooms 0.6–1.5× of the distance. The camera is pulled in to just
before world geometry (dinos, hitboxes and this dino ignored); Humanoid.CameraOffset (bite punch, roar shake) still applies.
Framing defaults are measured from the model at spawn; any attribute below overrides.

| Attribute | Default | Meaning |
|---|---|---|
| ShoulderCamEnabled | true | false = Roblox's camera (Custom), mouse free, TurnLimitMode "move" |
| ShoulderCamDistance | CameraStartZoom (T-Rex 35, raptor 16) | Camera distance behind the focus (studs, × zoom) |
| ShoulderCamFocusHeight | 0.75 × model top above the HRP (T-Rex 8.1, raptor 1.7) | Focus point above the HumanoidRootPart |
| ShoulderCamSide | max(0.6 × width, 0.9 × top + 1) (T-Rex 10.7, raptor 3) | Sideways offset toward the shoulder |
| ShoulderCamHeight | 0.35 × top (T-Rex 3.8) | Extra camera height |
| ShoulderCamSensitivity | 0.25 | Degrees per mouse pixel |
| ShoulderCamPadSpeed | 240 | Right-stick turn speed (°/s at full tilt; 0.15 deadzone) |
| ShoulderCamTouchSensitivity | 0.35 | Degrees per touch-drag pixel |
| ShoulderCamPitchMin / Max / Start | −55 / 65 / −12 | Pitch limits and start (°) |
| ShoulderCamZoomMin / Max | 0.6 / 1.5 | Zoom range (wheel step 0.1) |
| ShoulderCamSwapTime | 0.2 | Seconds the shoulder swap slides |
| TurnLimitMode | "move" (ShoulderCam sets "aim") | TurnLimit 1.1: "aim" = body turns to the camera yaw, camera-relative movement |

Test hook: `ShoulderCamLookAt` (Vector3) turns the camera to look at that point once, then is cleared.
Diagnostics, owner client: `ShoulderCamState` (aim/free/off), `ShoulderSide` (right/left), `ShoulderCamYaw`,
`ShoulderCamPitch`, `ShoulderCamZoom`, `ShoulderCamBlocked`, `ShoulderCamNowDistance`, `ShoulderCamNowFocusHeight`,
`ShoulderCamNowSide`, `ShoulderCamNowHeight`; TurnLimit 1.1 `TurnLimitState` adds aiming/aimAligned.

## Idle (IdlePose)
| Attribute | Value | Meaning |
|---|---|---|
| IdleEnabled | true | Animation on/off |
| IdlePeriod | 1.0 | Seconds per breathing loop |
| IdleBob | 0.3 | Body dip (studs) |
| IdleHead | 1.0 | Head/jaw motion multiplier |
| IdleTailSway | 1.0 | Tail sway multiplier |
| IdleTailPeriod | 2.0 | Seconds per idle tail sway loop (was tied to the 1 s breath) |
| IdleLookEnabled | true | Occasional head turn |
| IdleLookAngle | 30 | Head turn (degrees) |
| IdleLookMinGap / MaxGap | 3 / 7 | Random wait between turns (s) |
| IdleLookHold | 1.2 | Time held to the side (s) |

## Walk / Run (WalkPose) — every Walk* has a Run* twin; speed blends between them
| Walk | Run | Meaning |
|---|---|---|
| WalkStepLength 6 | RunStepLength 6.5 (default) | Distance a planted foot travels per step |
| WalkDuty 0.6 | **RunDuty 0.48** | Share of the cycle each foot is planted (higher = heavier) |
| WalkLift 1.6 | RunLift 2.4 | Foot lift (studs) |
| WalkCrouch 0.5 | RunCrouch 1.0 | Knee bend / body lowered |
| WalkFootForward 1.2 | RunFootForward 1.6 | Foot path shifted forward |
| WalkToeDrop 25 | RunToeDrop 35 | Toes pointing down mid-swing (°) |
| WalkSway 1.0 | RunSway 0.6 | Body side roll/yaw |
| WalkBounce 0.35 | **RunBounce 0.3** | Body spring |
| WalkBodyRock 4 | RunBodyRock 6 | Forward/back pitch per step (°) |
| WalkHeadBob 6 | RunHeadBob 8 | Neck/head nod (°) |
| WalkTailWhip 1.0 | RunTailWhip 0.7 | Tail swing + whip |
| WalkArmSwing 25 | RunArmSwing 10 | Arm swing (°) |
| — | **RunLean 11** | Forward lean while running (°) |
| — | RunArmTuck 35 | Arms folded while running (°) |
| WalkTailRate 0.5 | — | Tail swing speed while moving, as a share of the step rate (all gaits) |

Bold = "heavier, more powerful T-Rex" preset (set on the character). `WalkLegSwing` is unused since WalkPose v2.0.

## Creep (WalkPose 3.1 / CreepTest / CreepServer) — every gait value above also has a Creep* twin
| Attribute | Value | Meaning |
|---|---|---|
| CreepEnabled | true | Creep allowed (server-checked) |
| CreepStepLength | 5.5 | Step length while creeping |
| CreepDuty | 0.7 | Feet planted most of the cycle (careful steps) |
| CreepLift | 1.3 | Foot lift |
| CreepCrouch | 2.2 | Body lowered (studs) |
| CreepFootForward | 1.4 | Foot path shifted forward |
| CreepToeDrop | 15 | Toes down mid-swing (°) |
| CreepSway | 0.3 | Body side roll/yaw |
| CreepBounce | 0.05 | Body spring |
| CreepBodyRock | 1.5 | Forward/back pitch per step (°) |
| CreepHeadBob | 1.5 | Neck/head nod (°) |
| CreepTailWhip | 0.35 | Tail swing + whip |
| CreepArmSwing | 5 | Arm swing (°) |
| CreepLean | 5 | Body pitched nose-down (°) |
| CreepArmTuck | 20 | Arms folded (°) |
| CreepNeckDrop | 28 | Neck lowered (°); head tilts back 60% of it so the snout points ahead |
| CreepTailDrop | 6 | Tail held lower (°) |

## Roar (RoarPose / RoarFX / RoarServer)
| Attribute | Value | Meaning |
|---|---|---|
| RoarEnabled | true | Roar allowed |
| RoarDuration | 1.4 | Whole roar (s) |
| RoarCooldown | 3 | Seconds between roars (server-checked) |
| RoarRadius | 30 | How far the sound waves travel (studs) |
| RoarWaveSize | 18 | Wave diameter at full reach (studs) |
| RoarJawOpen | 40 | Jaw opening (°) |
| RoarShake | 2.5 | Head shake (°) |
| RoarShakeCamera | 0.35 | Camera shake for players inside the radius |
| RoarSoundId | rbxassetid://105842146042073 | Roar audio (TRex_Roar_v1.0.mp3) |
| RoarDebuffEnabled | true | Roar debuff on (RoarServer 1.1) |
| RoarConeAngle | 90 | Roar hit cone in front of the mouth (°; 45 each side); range = RoarRadius |
| RoarDebuffDuration | 8 | Seconds the debuff lasts; a new roar hit refreshes it (no stacking) |
| RoarDebuffDamageTaken | 1.25 | Damage taken while debuffed (×; +25%) |
| RoarDebuffSpeed | 1.1 | Move speed while debuffed (×; +10%; players via SprintTest, the display T-Rex via WalkTest 1.3) |

Roar debuff: a dino (Species attribute; not the roarer, not the dummy) is hit when it is within RoarRadius of the mouth front,
inside the cone, and a ring is passing it (rings stream out from 20% to 80% of the roar and fly 30 studs in 0.75 s).
Target state (replicated): `DebuffUntil` (server time), `DebuffDamageTakenMul`, `DebuffSpeedMul`, `DebuffBy`, `DebuffSource` (roar),
`DebuffCount`, `DebuffState` (roared/none). Roarer diagnostics: `RoarEffectState` (sweeping/done/disabled), `RoarHits`, `RoarHitNames`.
Speed: SprintTest 1.3 multiplies the chosen speed by `DebuffSpeedMul` while debuffed (`MoveSpeedMul` diagnostic). The display T-Rex
(WalkTest 1.3) runs its walk clock at `DebuffSpeedMul` (`WalkTestClockRate` diagnostic), so its walk, turns and pauses run 10% faster.
Badges (StatusBadges 1.0, every client): above the dino while `DebuffUntil` is in the future — blue `▼ DEF` when `DebuffDamageTakenMul` > 1,
red `▲ SPD` when `DebuffSpeedMul` > 1 (players and NPCs, StatusBadges 1.1); a timer bar empties over the effect and the badge pops on apply/refresh.
Diagnostics (client): `StatusBadgesState` (none/def/spd/def,spd), `StatusBadgesVersion`.

## Bite (BitePose / BiteTest / BiteServer / BiteFX)
| Attribute | Value | Meaning |
|---|---|---|
| BiteEnabled | true | Bite allowed (client + server checked) |
| BiteWindup | 0.15 | Seconds: neck rears up, jaw gapes |
| BiteStrike | 0.10 | Seconds: neck drives forward/down, jaws shut (contact at the end) |
| BiteRecover | 0.30 | Seconds back to the base pose (head thrash on a hit) |
| BiteJawOpen | 45 | Jaw gape (°) |
| BiteRear | 14 | Neck rear-up in the wind-up (°) |
| BiteLunge | 20 | Neck drive-down at the strike (°) |
| BiteReach | 1.2 | Neck slides forward at the strike (studs) |
| BiteShake | 14 | Head thrash after a hit (°) |
| BiteShakeTime | 0.30 | Thrash length (s) |
| BiteHitStop | 0.06 | Pose freeze on a hit (s) |
| BiteCooldown | 0.8 | Seconds between bites (server-checked) |
| BiteDamage | 25 | Damage per bite (dummies only for now) |
| BiteRange | 5 | Hit capsule radius (studs); the capsule line runs from BiteReachBack behind the mouth front to BiteRange/2 ahead |
| BiteReachBack | 8 | Studs the hit capsule reaches back along the snout (targets the head has pushed into still count) |
| BiteLungeDist | 3 | Forward push during the strike (studs) |
| BiteSoundId | rbxassetid://108790087307118 | Chomp sound (Creator Store placeholder) |

### Raptor bite (RaptorModelData 1.11 / raptor_generator 1.11)
The player raptor's bite = the raptor bot's bite (BotServer SPECIES Raptor: 8 dmg / 1 s / reach 3). Same BiteTest 1.4 /
BiteServer 1.5 path as the T-Rex; only these values differ (everything else inherited from TRexModelData).

| Attribute | Raptor value | Meaning |
|---|---|---|
| BiteEnabled | true | Bite on (was false since RaptorModelData 1.0) |
| BiteDamage | 8 | Base damage (× hit zone: head 12, torso 8, tail 4) |
| BiteCooldown | 1 | Seconds between bites |
| BiteRange | 3 | Capsule radius = the bot's reach |
| BiteReachBack | 0 | Capsule runs from the mouth front to 1.5 studs ahead: a 3-stud ball around the snout |

Reach (rest pose, HRP space): mouth front 5.2 ahead → capsule tip 6.7 → hit surface up to ~9.7 ahead, plus the 3-stud
BiteLungeDist. Verified in Play (RaptorModelData 1.11): raptor bot torso 60 → 52, tail 52 → 48 (×0.5), arm 48 → 40;
cooldown blocks a second click 0.4 s later; bot 19 studs ahead (nearest hitbox ≥ 16) = miss; T-Rex bot leg (LegL) 200 → 192.

## Hit zones (BiteServer 1.3) — read from the bitten dino
| Attribute | Value | Zone (hitbox segments) |
|---|---|---|
| HitZoneHeadMul | 1.5 | head: Head, Jaw, Neck (25 → 38) |
| HitZoneTorsoMul | 1 | torso: Torso, legs, shins, feet, arms (25) |
| HitZoneTailMul | 0.5 | tail: Tail1–5 (25 → 13) |

Damage = round(BiteDamage × zone × debuff). Zone = the target hitbox nearest the bite tip (server check) or nearest the claimed point
(client claim). The training dummy has no zones and no debuff (always BiteDamage). Debuffed: torso 31, head 47, tail 16.
Diagnostics (attacker): `BiteHitZone` (head/torso/tail/dummy), `BiteHitSegment`, `BiteHitZoneMul`, `BiteHitDebuffMul`, `BiteHitBaseDamage`;
`BiteHitDamage` = final damage. BiteServer 1.4 adds `BiteHitTiredMul` (1, or 0.6 for an exhausted bite).

Bite diagnostics: client `BiteState` (none/windup/strike/recover, `-hit`), `BiteSource` (server/predicted),
`BiteInputResult`, `BiteLungeMoved`, `BiteClaim` (sent/none), `BiteFXHits`, `BiteSoundLoaded`, `BitePredictedAt`; server `BiteStartedAt`,
`BiteCount`, `BiteLastResult` (ok/cooldown/roaring/disabled/dead/badArg), `BiteLastContact` (hit/miss), `BiteStartLag`,
`BiteHitSource` (client/server), `BiteClaimResult` (ok/noBite/stale/resolved/late/badTarget/offTarget/far/badArg), `BiteClaimDist`,
`BiteHitAt`, `BiteHitPos`, `BiteHitDamage`, `BiteHitTarget`, `BiteHitCount`. Dummy: `DummyHealth`, `DummyMaxHealth`,
`DummyState` (ready/ko), `DummyKOs`.

## Species (SpeciesServer 1.0 / SpeciesPicker 1.0) and the Raptor
The raptor's own values live in `RaptorModelData` (see `docs/STYLE_Raptor.md`): walk 30, run 52, TurnLimitRate 540,
CameraStartZoom 16, roar / bite / creep off, its gait values and RunNeckDrop 20.
Since RaptorModelData 1.11 the bite is on (see "Raptor bite" under Bite).
WalkPose 3.3 settings (defaults keep the T-Rex unchanged):

| Attribute | Default | Meaning |
|---|---|---|
| WalkStrideStretch / RunStrideStretch / CreepStrideStretch | 1 | × ground covered per gait cycle: > 1 = fewer steps, planted feet glide by (1 − 1/stretch) of the speed |
| RunNeckDrop | 0 | Degrees the neck lowers at full run (head dips when sprinting) |

Diagnostics: player `DinoSpecies`, `SpeciesLastResult` (ok/same/badArg/cooldown/noTemplate); SpeciesServer script attribute
`SpeciesTemplate` (ready/missing); client `SpeciesPickerState`, `SpeciesPickerLast`.

## Leap (JumpTest 1.0 / JumpServer 1.0 / JumpPose 1.0 / StaminaServer 1.1)
Only dinos with `JumpEnabled = true` (the Raptor) use it; the T-Rex keeps the default Roblox jump.
Press jump → 0.12 s crouch → launch 11 studs high (JumpPower 59, measured 11.0 studs and 0.67 s in the air; the Humanoid's
floor push adds speed during liftoff, so the height is above JumpPower² / 2g).
If moving faster than 2 studs/s at takeoff, +10 studs/s along the body's forward. While move input is held in the
air, the boosted speed is kept (a client-side LinearVelocity constraint in Plane mode holds the horizontal velocity;
Humanoid.WalkSpeed is not touched) and the leap steers at the body's turn rate; no input = Roblox air control.
Measured (raptor, open ground): standing leap 11.0 studs / 0.67 s; running leap takeoff 52 → 62 held to landing,
41.1 studs long; W+A mid-air turns the path 45°; releasing input slows 62 → 3 in 0.35 s; held key = 7 leaps from full
stamina, then "stamina".
Holding the key re-leaps on landing. Each accepted leap costs 15 stamina; no leap while exhausted or below 15.

| Attribute | Raptor value (default) | Meaning |
|---|---|---|
| JumpEnabled | true (false) | Leap instead of the default jump |
| JumpWindup | 0.12 | Crouch seconds before the launch |
| JumpLaunchPower | 59 | Humanoid.JumpPower at the launch (59 → 11.0 studs measured) |
| JumpBoost | 10 | Forward studs/s added at takeoff |
| JumpBoostMinSpeed | 2 | Horizontal studs/s needed at takeoff for the boost |
| JumpAirHold | true | Keep the leap speed in the air while input is held (steerable) |
| JumpStaminaCost | 15 | Stamina per accepted leap; also the minimum needed to leap |
| JumpCooldown | 0.5 | Seconds between accepted leaps (server and client) |

JumpPose 1.0 shape values (defaults; studs × geo.scale, foot targets as shares of leg reach): `JumpPoseEnabled` true;
crouch `JumpCrouch` 3, `JumpCrouchLean` 12, `JumpCrouchNeck` 18, `JumpCrouchTail` 10, `JumpCrouchArms` 25; push
`JumpPushBack` 22, `JumpPushExtend` 0.97, `JumpPushToe` 45, `JumpLaunchPitch` 14, `JumpPushTime` 0.15; tuck
`JumpTuckFwd` 0.14, `JumpTuckDown` 0.5, `JumpTuckToe` 30, `JumpAirTail` 10, `JumpAirArms` 35, `JumpAirPitch` 10,
`JumpAirNeck` 10; reach `JumpReachFwd` 0.24, `JumpReachDown` 0.84, `JumpReachToe` −10; land `JumpLandTime` 0.22,
`JumpLandCrouch` 2.5, `JumpLandLean` 8, `JumpLandNeck` 12, `JumpLandTail` 8.

Diagnostics: owner client `JumpTestState` (disabled/ready/crouch/air/dead), `JumpInputResult`
(sent/air/exhausted/stamina/cooldown/dead/denied/noLiftoff), `JumpInputSource` (inputAction/humanoid), `JumpPredictedAt`,
`JumpLaunchCount`, `JumpTakeoffSpeed`, `JumpBoostApplied`, `JumpLeapSpeed`, `JumpAirSpeed`, `JumpPeakHeight`, `JumpAirTime`,
`JumpAirHoldState` (off/holding/released), `JumpAirDistance`.
Server (replicated): `JumpStartedAt`, `JumpServerResult` (ok/badArg/dead/disabled/exhausted/stamina/cooldown), `JumpCount`,
`JumpDenyCount`, `JumpDeniedAt`, `JumpDenyReason`. Every client (jump-enabled dinos): `JumpState`
(none/crouch/push/rise/fall/land), `JumpBlend`, `JumpSource` (server/predicted), `JumpGroundDist`.

## Pounce (PounceTest 1.0 / PounceServer 1.0 / PouncePose 1.0 / StaminaServer 1.2)
Only dinos with `PounceEnabled = true` (the Raptor). F / gamepad X / touch Pounce button → 0.1 s crouch → flat lunge
(20 studs, 70 studs/s, ~0.3 s, 2.7 studs high). Touching a hitbox of a larger dino (Bitable + Species, extents ≥ 1.5× the
raptor's: the display T-Rex now; player T-Rex once PvP damage exists) latches on: the raptor clings to that body part,
riding its animation, and bites. Damage 8 on landing + 4 every 0.5 s (× roar debuff, no hit zones). Stamina −15 for the
pounce, −15/s while latched. Lets go on jump (leaps off), stamina 0, target KO. Miss = lands ~22 studs ahead.

| Attribute | Raptor value (default) | Meaning |
|---|---|---|
| PounceEnabled | true (false) | Has the pounce (and the Pounce button) |
| PounceWindup | 0.1 | Crouch seconds before the lunge |
| PounceDistance | 20 | Studs the lunge covers on flat ground |
| PounceUpSpeed | 28 | Upward studs/s at the launch (sets the arc; JumpPower is set to this for the launch) |
| PounceReach | 1.6 | Radius of the contact sweep at the snout |
| PounceCooldown | 3 | Seconds between pounces (client + server) |
| PounceStaminaCost | 15 | Stamina per pounce; also the minimum needed |
| PounceLatchDrain | 15 (32 in RaptorModelData 1.14, MDA-357) | Stamina per second while latched |
| PounceLatchMaxTime | none (2.5 in RaptorModelData 1.14) | PounceServer 1.16: seconds a latch / pin lasts at most (after the tick due then) |
| PounceLandDamage | 8 | Damage when it latches |
| PounceTickDamage / PounceTickInterval | 4 / 0.5 (5 / 0.5 in RaptorModelData 1.14) | Damage per bite / seconds between bites while latched |
| PounceSizeRatio | 1.5 | Target must be at least this many times the raptor's size |
| PounceClaimWindow | 0.9 | Seconds after the start a latch claim is accepted |
| PounceLatchStandoff | 2.4 | Studs the body sits off the gripped surface |
| PounceLeapOffSpeed / PounceLeapOffUp | 30 / 35 | Studs/s away from the surface / up when jumping off |

PouncePose 1.0 shape values (defaults): `PouncePoseEnabled` true; lunge `PounceLungePitch` 18, `PounceLungeLegFwd` 0.55,
`PounceLungeLegDown` 0.45, `PounceLungeToe` −20, `PounceLungeArms` 45, `PounceLungeJaw` 28; latched `PounceLatchCrouch` 2.6,
`PounceLatchLean` 22, `PounceLatchNeck` 60, `PounceLatchHead` −20 (snout into the body), `PounceLatchArms` 55,
`PounceLatchJawOpen` 22, `PounceChompTime` 0.22, `PounceThrash` 10.

Diagnostics: owner client `PounceTestState` / `PounceLocalState` (off/ready/windup/lunge/latched/dead), `PounceInputResult`
(sent/air/exhausted/stamina/cooldown/latched/dead/denied), `PounceContact` (hit/miss/noTargets), `PounceContactSegment`,
`PounceLungeSpeed`, `PounceLatchSource` (predicted/server), `PounceLetGo` (jump/rejected/server:<reason>/gone/dead/orphan),
`PounceTargets`, `PouncePredictedAt`. Server (replicated): `PounceStartedAt`, `PounceServerResult`, `PounceDeniedAt`,
`PounceDenyReason`, `PounceClaimResult` (ok/badArg/noPounce/late/badTarget/small/far/badOffset/dead), `PounceClaimDist`,
`PounceLatched`, `PounceLatchedAt`, `PounceLatchOffset`, ObjectValue `PounceLatchPart`, `PounceLatchTarget`,
`PounceLatchSegment`, `PounceBiteAt`, `PounceHitDamage`, `PounceDamageTotal`, `PounceReleasedAt`, `PounceReleaseReason`
(jump/stamina/ko/gone/dead/disabled/timeout), `PounceCount`, `PounceLatchCount`, `StaminaPounceCount`, StaminaState
`latched`. Every client: `PounceState` (none/windup/lunge/latched/release), `PounceBlend`, `PounceSource`.

### Pin (PounceTest 1.1–1.2 / PounceServer 1.1 / WalkTest 1.5)
A pounce on a Bitable + Species dino smaller than `PounceSizeRatio` × the raptor's size (same size or smaller: the
display raptor now; player dinos once PvP damage exists) pins it: the target is knocked onto its side (WalkTest 1.5
"pinned"), the raptor stands on top of it (upright, facing the lunge direction, at the target's HumanoidRootPart X/Z and
`PouncePinRideHeight` above the ground under it — default own hip height + 0.9 × the target's thickness) and bites with
the latch pose. Damage and stamina are the same as a latch (8 on landing + 4 every 0.5 s, −15/s). The pin ends only when
the raptor jumps off or its stamina runs out (also gone / dead / disabled / timeout) — not on the target's KO. The target
then rolls back up over 0.5 s ("getup") and walks on. Contact (PounceTest 1.2): when the front sweep misses, a
`PounceReach` sphere is swept straight down from the front point to feet level against pin targets only (a same-size
target sits under the lunge arc).

Attributes: `PouncePinRideHeight` (optional override). Diagnostics: owner client `PounceKind` (latch/pin),
`PounceContactProbe` (front/column); server `PounceMode` (latch/pin), `PounceClaimResult` adds busy (target already
pinned; "small" no longer used), `PounceReleaseReason` ko applies to latches only; on the target `PinnedAt` (server time),
`PinnedBy` (raptor name), `PinReleasedAt`; WalkTest `WalkTestState` adds pinned/getup.

### Pounce effects (PounceFX 1.0)
Every client, on each `PounceBiteAt`: the bite chomp (`BiteSoundId`) on the head at a higher pitch, a small flash at the
jaws and a damage number — landing hit (`PounceBiteAt` == `PounceLatchedAt`) big yellow (0.8 s, as a bite's), each 0.5 s
bite smaller orange (0.55 s, 0.65×). No chunks, wobble or camera punch.

| Attribute | Default | Meaning |
|---|---|---|
| PounceSoundPitch | 1.35 | Chomp PlaybackSpeed (higher = smaller, sharper chomp) |
| PounceSoundVolume | 0.7 | Chomp volume |

Diagnostics (client): `PounceFXHits`, `PounceFXLast` (land/bite), `PounceSoundLoaded`.

## Display raptor (tools/display_raptor_install.luau 1.0, WalkTest 1.4–1.5)
`Workspace.DinoArcade_Raptor.Raptor_v1.0_Display`, built from RaptorModelData with DinoModelBuilder (anchored, PivotOffset
90° so WalkTest's path follows the raptor's forward). Bitable, `DummyMaxHealth` 60, `DisplayName` "Display Raptor",
`WalkTestSpeed` 30 (walk out), `WalkTestReturnSpeed` 52 (run back), `WalkTestDistance` 100, `WalkTestTurnTime` 0.5,
`WalkTestKOHalfWidth` 0.9; route (−60, 0, 120) → (40, 0, 120). WalkTest 1.4 settings default to the 1.3 behaviour.

## Move direction (IdleAnimation 1.17 / WalkPose 3.4)
Steps follow the direction the body actually moves (body frame): backing up runs the step cycle in reverse, strafing
side-steps (hip roll, foot kept flat), diagonals mix both. Below 2 studs/s the step direction eases back to forward.

| Attribute | Default (Raptor) | Meaning |
|---|---|---|
| WalkDirectional | true | false = forward-only stepping (IdleAnimation 1.16 behaviour) |
| WalkSideStepReach | 1 (1.6) | Most side step × the hip's distance from the centre line (1 = feet meet it; > 1 = feet cross) |

Diagnostic (every client): `MoveDir` (degrees, 0 forward, 90 right, -90 left, ±180 back).
Raptor crouch walk (RaptorModelData 1.4; 1.5: CreepEnabled true, so C / B / touch crouches it too, besides exhaustion): CreepCrouch 4.3, CreepStepLength 12, CreepDuty 0.65,
CreepStrideStretch 1.15, CreepLift 2, CreepFootForward 1, CreepLean 6, CreepNeckDrop 20, CreepTailDrop 10,
CreepTailWhip 0.15, CreepArmTuck 35. T-Rex creep values unchanged.

## Island, bots and health (Island 1.0 / BotServer 1.0 / DinoHealthServer 1.0 / HealthBar 1.0 / BushView 1.0)
Island: `Workspace.DinoIsland` (tools/island_install.luau) — attributes `IslandVersion`, `IslandHalfSize` 185,
`IslandWanderLimit` 165; bushes = models with `DinoBush` = true; bot spawn markers carry `Species`.
Island 1.1: hiding spots are `DinoIsland.TallGrass` patches (`DinoBush` = true, `DinoTallGrass` = true, ModelStreamingMode Atomic),
blades 17–23 studs tall, so the T-Rex can hide too; trees in `DinoIsland.Trees` (JungleTree_n, Palm_n).
Bots (`DinoIsland.Bots`, "Bot_<Species>_<n>"): `IsBot`, `BotSpecies`, `Bitable`, `DummyMaxHealth` (Raptor 60, T-Rex 200),
`DisplayName`, `BiteEnabled` true. BotServer script attributes override: `BotSightRange` 60, `BotLoseRange` 90,
`BotHiddenLoseTime` 2, `BotWanderRadius` 60, `BotChaseSpeedMul` 0.9, `BotRespawnTime` 10, `BotKORemoveTime` 2.5.
Bite per species (BotServer SPECIES): Raptor 8 dmg / 1 s / reach 3; T-Rex 25 dmg / 1.6 s / reach 6.
Player health: Humanoid.MaxHealth = `DinoMaxHealth` or T-Rex 200 / Raptor 60; no regen; respawn 3 s.
Diagnostics: bot `BotState` (wander/idle/chase/search/bite/pinned/ko/getup), `BotTarget`, `BotBites`, `BotSpawnedAt`;
player character `Hidden`, `LastHitBy`, `LastHitDamage`, `LastHitAt`, `DiedAt`, `RespawnTime`, `DinoHealthVersion`,
`DinoMaxHealthSet`; client `HealthBarState` (normal/low/dead), `HealthShown`, `BushInside`; player `DinoDeaths`;
BotServer `BotServerVersion`, `BotServerState`, `BotCount`; BiteDummy `BiteDummyState` "island".

## Island 2.0 (island_v2_generator 1.0 / island_v2_install 1.0)
`Workspace.DinoIsland` 2.0 keeps the 1.x contract (folders Ground / Rocks / Trees / TallGrass / BotSpawns / Bots / EdgeWalls,
`Ground.Water` = the sea, top −0.8; `Trees` models with `Trunk*` / `Root` parts; `TallGrass` models with `DinoBush` +
`DinoTallGrass`; markers with `Species`), so BotServer / BushView / ShakeOffServer / RamServer / RamTest / StunClient are unchanged.

| Attribute (DinoIsland) | Value | Meaning |
|---|---|---|
| IslandVersion | "2.0" | Map version |
| IslandHalfSize | 470 | Land reaches about ±470 studs (edge walls at ±561) |
| IslandWanderLimit | 460 | BotServer keeps wander targets inside abs(x), abs(z) ≤ this |
| IslandGeneratorVersion / IslandInstallVersion | "1.0" / "1.0" | Tools that built it |
| IslandBuildStage | "done" | Last install stage (begin / ground / water / rocks / trees / grass / done) |
| IslandGroundBlocks / IslandLakeBlocks / IslandBoulders | 2283 / 45 / 102 | Built counts (checked against tools/island_v2/manifest.json) |
| IslandTrees / IslandJungleTrees / IslandPines / IslandPalms | 405 / 126 / 255 / 24 | Trees |
| IslandTallGrassPatches / IslandTallGrassFields | 38 / 6 | Hunting fields; each patch also has `TallGrassField` (1–6) |
| IslandParts | 11012 | BaseParts in the island |
| IslandSpawnPos | (44, −0.4, 452) | Player spawn (south beach) |

Ground part names: `Grass` (forest floor), `Meadow`, `RockGround`, `Sand`, `Shallows` (sea shelf and every lake bed — the name
ShakeOffServer's water test reads), `LakeWater` (lake surfaces: no collision / queries), `Water`, `Seabed`. Verified in Play: bots
spawn and wander; `Hidden` true inside a patch, false 60 studs out; ShakeOffServer's ray reads all three lakes and the sea as water,
meadow and beach as dry; `ShakeOffTrunks` 1710.

## Island 3.0 (island_v3_generator 1.1 / island_v3_install 1.1)
Same contract as 2.0 (folders, part names, `Ground.Water` top −0.8, tree `Trunk*` / `Root` parts, `DinoBush` + `DinoTallGrass`
patches, `Species` markers), so no game script changed. New tree model `CoconutPalm_n` (ringed `Trunk` parts collide, `Crown`,
`Frond`, `Tuft`, `Coconut`). Lake beds are still named `Shallows`; the sea floor is several `Seabed` blocks around the lakes.

| Attribute (DinoIsland) | Value | Meaning |
|---|---|---|
| IslandVersion | "3.0" | Map version |
| IslandHalfSize | 940 | Land reaches about ±940 studs (edge walls at ±1085) |
| IslandWanderLimit | 920 | BotServer keeps wander targets inside abs(x), abs(z) ≤ this |
| IslandGeneratorVersion / IslandInstallVersion | "1.1" / "1.1" | Tools that built it (installed with 1.0 payloads + the 1.1 seabed, identical result) |
| IslandBuildStage | "done" | Last install stage |
| IslandGroundBlocks / IslandLakeBlocks / IslandBoulders | 4725 / 49 / 109 | Built counts (checked against tools/island_v3/manifest.json) |
| IslandSeabedBlocks | 88 | Sea floor blocks (top −8) that leave the lakes open (1.1) |
| IslandTrees / IslandJungleTrees / IslandPines / IslandPalms | 405 / 114 / 21 / 270 | Trees (IslandPalms = coconut palms) |
| IslandTallGrassPatches / IslandTallGrassFields | 54 / 9 | Hunting fields; each patch also has `TallGrassField` (1–9) |
| IslandParts | 19849 | BaseParts in the island |
| IslandSpawnPos | (88, −0.4, 904) | Player spawn (south beach) |

Verified in Play: 4 bots spawn and wander; `Hidden` true inside a field patch; a dino in the middle lake stands on the bed at
−30.8 (no Seabed above it); ridge top 54 walkable; `ShakeOffTrunks` 3247; every column of ±1700 hits ground (no holes).

## Island 3.1 (island_v3_generator 1.2 / island_v3_install 1.2)
Same contract as 3.0. New ground part name `Trail` (the mountain trail; collides, studded top, no script reads it). The
middle and south lakes are one lake; the mountain's cliffs are `RockGround` in 14-stud bands up to the 200-stud summit.

| Attribute (DinoIsland) | Value | Meaning |
|---|---|---|
| IslandVersion | "3.1" | Map version |
| IslandHalfSize / IslandWanderLimit | 940 / 920 | Unchanged |
| IslandGeneratorVersion / IslandInstallVersion | "1.2" / "1.2" | Tools that built it |
| IslandGroundBlocks / IslandLakeBlocks / IslandBoulders / IslandSeabedBlocks | 4578 / 48 / 120 / 89 | Built counts (tools/island_v3/manifest.json) |
| IslandTrees / IslandJungleTrees / IslandPines / IslandPalms | 357 / 100 / 6 / 251 | Trees |
| IslandTallGrassPatches / IslandTallGrassFields | 52 / 9 | Hunting fields |
| IslandParts | 18534 | BaseParts in the island |
| IslandSpawnPos | (88, −0.4, 904) | Player spawn (south beach) |

Verified in Play: a T-Rex player (40 studs long) walked the trail from the foot (8) to the summit (200) in 52 s; off the
trail a raptor's 11-stud leap reaches only the lowest bands (48); the joined lake reads as water all the way across (beds
−19 … −31); `Hidden` true in three fields; 4 bots; `ShakeOffTrunks` 2940.

## Island 3.2 (island_v3_generator 1.3 / island_v3_install 1.3)
Same contract and attributes as 3.1, with `IslandVersion` "3.2", `IslandGeneratorVersion` / `IslandInstallVersion` "1.3",
`IslandGroundBlocks` 4578, `IslandLakeBlocks` 48, `IslandParts` 18619. Lakes: beds (`Shallows`) −2.8 rim, then down to a
45-stud pit at −45.8; `LakeWater` parts are murky (52693B, transparency 0.1) from −0.8 to −46.2. Sea `Water` parts now
follow the 89 seabed rectangles (top −0.8 unchanged; ShakeOffServer still reads the first one's top).
Verified: pit beds −45.8 (joined lake 30 cells, north-east 15); a T-Rex in the pit stands at HRP −36 (fully under);
a 12 × 10 × 40 block 8 studs under the surface is invisible from the shore; `Hidden` in fields; 4 bots; trunks 2940.

## Island 4.0 Biome Wheel (island_v4_generator 1.0 / island_v4_install 1.0)
Same contract as 3.x (folders Ground / Rocks / Trees / TallGrass / BotSpawns / Bots / EdgeWalls + an empty MountainSteps; ground
names Grass / Meadow / RockGround / Sand / Shallows / Seabed / Water; tree models with Trunk* / Root parts; TallGrass models with
DinoBush + DinoTallGrass; markers with Species). New ground names no script reads (ordinary dry ground): `Snow`, `Mesa`, `Mud`,
`Creek`. `WadeWater` parts (CanCollide / CanQuery / CanTouch false, transparency 0.35) sit from -0.4 to +1.0 over Creek beds and
swamp pools (Mud, top -0.4). Ice spires are BaseParts in Rocks (`IceSpire_n`, `_mid`, `_tip`, `_shard`); `Redwood_n` and
`Mangrove_n` models in Trees.

| Attribute (DinoIsland) | Value | Meaning |
|---|---|---|
| IslandVersion | "4.0" | Map version (HardpointServer 1.14 picks layout C from it) |
| IslandHalfSize / IslandWanderLimit | 940 / 920 | Unchanged |
| IslandGeneratorVersion / IslandInstallVersion | "1.0" / "1.0" | tools/island_v4 |
| IslandGroundBlocks / IslandWadeBlocks / IslandSeabedBlocks | 1940 / 201 / 12 | Built counts (tools/island_v4/manifest.json) |
| IslandBoulders / IslandIceSpires | 54 / 25 | Rocks |
| IslandTrees / IslandJungleTrees / IslandPalms / IslandRedwoods / IslandMangroves | 245 / 102 / 49 / 50 / 44 | Trees |
| IslandTallGrassPatches / IslandTallGrassFields | 54 / 9 | Hunting fields (+ ambush grass: IslandAmbushGrassTall 18, Short 90, Blades 4453) |
| IslandParts | 11009 | BaseParts at install (before the ambush grass) |
| IslandSpawnPos | (88, -0.4, 904) | Player spawn (south beach) |
| HardpointLayoutAuto | (unset) | false = HardpointServer keeps layout B on Island 4.x |

### Island 4.2 look pass (tools/island_v4_look.luau 1.1, run on the 4.1 island in Studio Edit)
New folder `DinoIsland.Decor`: decoration BaseParts only (Fern, Bush, Flower, Reed, Lily, Cactus, Driftwood), CanCollide /
CanQuery / CanTouch false. New `LookNeedles` WedgeParts inside Pine_n / Redwood_n models (same three flags false). Mesh children
named `Look` (CylinderMesh / SpecialMesh) on existing parts change only how they are drawn. Names no script reads.

| Attribute (DinoIsland) | Value | Meaning |
|---|---|---|
| IslandVersion | "4.2" | Map version (major 4: HardpointServer layout C unchanged) |
| IslandLookVersion | "1.1" | island_v4_look version applied |
| IslandDecorParts | 1338 | Parts in DinoIsland.Decor |

ReplicatedStorage attribute IslandMapVersion = "4.2". Whole island 24 769 BaseParts in Edit (limit 25 000, Kepu 2026-12-15).

### Island 4.3 (island_v4_look 1.2 + BiomeMood 1.0)
- `DinoIsland.Landmarks`: decoration BaseParts (Horn, Stump, Hoodoo, Gate, Vine, Bone), CanCollide / CanQuery / CanTouch false.
- `Rocks.Lookout_<n>_*`: collidable climbable rock tiers / arch / log ramps (CustomPhysicalProperties = Plastic's). Names no script reads.
- Ground parts (not Water / Seabed / WadeWater): biome Material, smooth faces, CustomPhysicalProperties = Plastic's.
- IslandVersion "4.3", IslandLookVersion "1.2"; ReplicatedStorage IslandMapVersion "4.3".

| Attribute (BiomeMood LocalScript, StarterPlayerScripts) | Value | Meaning |
|---|---|---|
| BiomeMoodEnabled | true | false = the place's own Lighting look |
| BiomeMoodVersion | "1.0" | Script version |
| BiomeMoodNow | biome name / "none" | Mood applied on this client |

ReplicatedStorage `IslandMapVersion` "4.0" (set by the installer): EggLoader 1.11 (`EggLoaderWheelMapEnabled`, default true) draws
the wheel on the briefing map; PracticeLobby 1.10 reads "HARDPOINT · BIOME WHEEL". HardpointServer diagnostic `HardpointLayout`
("B" / "C").

## Bite dip, bot pounce and shake-off (BiteTest 1.3 / BiteServer 1.5 / BitePose 1.1 / BotServer 1.2 / ShakeOffServer 1.0 / StunClient 1.0)
Bite dip: at the press the bite looks for the smallest downward swing of the mouth about the neck (0–`BiteDipMax` 60°,
5° steps) that reaches a hitbox of another bitable dino; sent with the request, replicated as `BiteDip` (own client
`BiteDipPredicted`, `BiteDipChosen`); BitePose lowers the neck by `BiteDip − BiteLunge`; the server capsule is rotated
down by it. BiteTest 1.4 scores each dip by the whole rotated capsule (own client `BiteDipProbe` "capsule"). Bots do the same (T-Rex bot vs raptors).
Raptor bots pounce onto dinos ≥ 1.5× their size, 8–22 studs away, every 6 s (BotServer `BotPounceCooldown`); latched
8 + 4 / 0.5 s to the target's Humanoid for up to `BotLatchTime` 6.7 s. Bot attributes: `PounceStartedAt`, `PounceLatched`,
`PounceLatchedAt`, `PounceMode`, `PounceLatchTarget`, ObjectValue `PounceLatchPart`, `PounceBiteAt`, `PounceHitDamage`,
`PounceReleaseReason` (tired/gone/ko/water/rammed), `BotFlingClamps`, `BotShakeGoal` (tree/water); BotState adds
pounce/latched/leapoff/stunned/shake.
Shake-off (ShakeOffServer): on the raptor `ShakeOffReason` (water/rammed), `ShakeOffAt`, `StunnedUntil` (ram, 3 s); on
the shaking dino `ShakeOffCount`, `ShakeOffLast`, `ShakeOffLastAt`, `RamSpeed`, `InWater`. Ram = ≥ 0.75 × MoveRunSpeed
within the last 0.5 s and a blocking hitbox / HRP within 1.5 studs of a tree Trunk*/Root. Stun (StunClient): own client
`StunState` (none/stunned/getup), `StunLeft`; PounceInputResult / PounceServerResult "stunned".

## Tree ram and toss stun (RamTest 1.0 / RamServer 1.0 / RamPose 1.0 / IdleAnimation 1.19 / ShakeOffServer 1.1 / StunClient 1.1 / StunFX 1.0 / BotServer 1.3)
Settings (character): `RamEnabled` (T-Rex true, raptor false), `RamWindup` 0.4, `RamRange` 60, `RamStaminaCost` 20,
`RamCooldown` 6, `RamSpeedMul` 1.15, `RamMaxCharge` 3.5. Keys: E / gamepad DPadUp / touch "Ram".
Replicated (server): `RamStartedAt`, `RamTargetTree`, `RamCount`, `RamServerResult`, `RamDeniedAt` + `RamDenyReason`,
`RamImpactResult` (hit/waiting/farImpact/miss/noRam/late), `RamImpactDist`, `RamImpactPoint`, `RamImpactAt`,
`RamImpactCount`, `RamEndedAt`, `RamResult` (hit/miss/timeout; bots also cancel); StaminaServer `StaminaRamCount`,
`StaminaLastEvent` "ram".
Owner client: `RamTestState` / `RamLocalState` (off/ready/windup/charge/recoil/dead), `RamInputResult`
(sent/noTree/dead/stunned/latched/busy/air/exhausted/stamina/cooldown/denied), `RamTargetDist`, `RamContact`
(trunk/blocked/miss), `RamChargeSpeed`, `RamWalkSpeed` (charge/restored), `RamPredictedAt`, `RamLocalImpactAt`,
`RamLocalEndAt`. Every client (IdleAnimation): `RamState` (none/windup/charge/impact/fade), `RamSource`, `StunPose`
(none/kicking), `StunBlend`; StunFX `StunFXState` (none/stars/fading), `StunFXShown`.
Shake-off by ram (ShakeOffServer 1.1): on the raptor `StunTossFrom` (Vector3), `StunTossDistance` 15, `StunTossAt`, then
`StunnedUntil` (+3 s), `ShakeOffReason` "rammed", `ShakeOffAt`; on the rammer `ShakeOffRamImpacts`, `ShakeOffLastTossed`.
Script attribute `ShakeOffPassiveRam` (default false: running into a tree no longer shakes) + `ShakeOffPassiveRamOn`.
Toss: own client `StunState` adds "tossed", `StunTossDist`; bots `BotState` "tossed", `BotTossDist`. T-Rex bot:
`BotState` "ram", `BotRamPhase` (windup/charge/recoil/none). Latched raptor bots: `BotLatchNoCollide` (parts switched off).

## Ram only while latched on (RamServer 1.1 / RamTest 1.1)
User: "ram should only be able to happen when latched by a dino".
| Attribute (character) | Value | Meaning |
|---|---|---|
| RamRequiresLatchOn | true | Ram only while a raptor is latched on this dino; false = RamTest / RamServer 1.0 behaviour |

Server: `LatchedOnCount` (every player character, every 0.1 s) = raptors (players + DinoIsland.Bots) with `PounceLatched`, not a pin,
`PounceLatchPart` inside this character. Request result / `RamDenyReason` adds "notLatchedOn". Owner client: `RamInputResult` adds
"notLatchedOn", `RamLatchGate` (open / closed / off). The Ram key (E / DPadUp) and touch button are bound only while the gate is open,
so E does nothing (or eats / drinks, SurvivalBars) when no raptor is on. Bot rams unchanged (BotServer 1.3 already needs a latched raptor).
Verified in Play: not latched → not bound, direct request denied "notLatchedOn"; latched (test latcher) → bound, ram "ok" → "hit".

## Eat / drink animation (EatPose 1.0 / IdleAnimation 1.20)
User: "currently there is no drinking or eating animation". Driven by `SurvivalAction` (SurvivalServer 1.0) on every client.
| Attribute (model) | Value | Meaning |
|---|---|---|
| EatPoseEnabled | true | Layer on / off |
| EatBlendRate | 6 | Blend in / out per second |
| EatCrouch / EatLean | 0.8 / 8 | Body lowers (studs × scale) and pitches nose-down (°), feet planted |
| EatNeckDip / EatHeadDip | 20 / 20 | Eating neck / head dip (°) before the reach |
| EatTugRate / EatTug / EatShake / EatJawOpen | 1.2 / 14 / 10 / 35 | Tears per s, neck tug up (°), head shake (°), jaw open (°) |
| DrinkNeckDip / DrinkHeadDip | 18 / 14 | Drinking neck / head dip (°) before the reach |
| DrinkLapRate / DrinkLap / DrinkJawOpen | 2.4 / 5 / 14 | Laps per s, head bob (°), jaw open (°) |
| EatTailLift | 10 | Tail lift (°) |

Reach (IdleAnimation 1.20): extra neck dip that brings the lowest Head + Jaw point to the lake surface − 0.3 (drink) or the carcass
top (eat): 6° per stud off, at 3/s, −35..40°. Diagnostics (client): `EatPoseState` (none/eating/drinking/fade), `EatPoseBlend`,
`EatReach`, `EatMouthGap`. Verified in Play: T-Rex drinking at the lake rim settles at reach −2..−4° (mouth ±1 stud of −1.1);
raptor drinking settles at reach 0 (mouth −1.03); T-Rex eating a raptor carcass: head down, jaw opening / tug cycle.

## Eat / drink phases, vulnerability and dead look (SurvivalServer 1.1 / SurvivalBars 1.1 / EatPose 1.1 / DeadPose 1.0 / IdleAnimation 1.21)
User: drinking should take longer to get the head in; no refill until the mouth is in; eating "takes time to get into rendering the
player vulnerable"; dead dinos clearly dead; an eat prompt. Answers: move + turn locked (bite / roar / pounce cancel); drink 1 s, eat
1.5 s, up 0.5 s; dead pose; carcasses + KO'd bots + dead players.
| Attribute (character) | Value | Meaning |
|---|---|---|
| DrinkEnterTime / EatEnterTime | 1.0 / 1.5 | Seconds from the press until the mouth is in (no refill before) |
| SurvivalRiseTime | 0.5 | Seconds getting back up after letting go (still locked) |
| DeadPoseEnabled / DeadBlendRate | true / 4 | Dead look on / blend speed (model attribute) |
| DeadLegSwing / DeadKnee / DeadAnkle / DeadArm | 38 / −18 / 25 / 45 | Dead pose limbs (°) |
| DeadNeck / DeadHead / DeadHeadRoll / DeadJaw / DeadTail | −18 / −12 / 10 / −32 / 6 | Dead pose neck, head, jaw, tail (°) |

Server (character): `SurvivalPhase` (none / lowering / eating / drinking / rising), `SurvivalPhaseAt`, `SurvivalKind` (eat / drink),
`SurvivalEnterTime`, `SurvivalRiseTime`, `SurvivalLocked`, `SurvivalLockAt`, `SurvivalInterruptedBy`; `SurvivalActionResult` adds
"interrupted". Carcass: `CarcassDeadPose`. Owner client: `SurvivalLockState` (none / predicted / locked / released),
`SurvivalEatPrompt`. Every client: `EatPoseState` adds lowering / rising, `EatReachIn`, `EatReachHover`, `EatAim`, `DeadPoseState`,
`DeadPoseBlend`.
Verified in Play: drink lowering 1.0 s with no refill → drinking refills → rising 0.5 s → none; W held during the lock = 0 studs moved,
21 studs in 0.8 s after it; T-Rex facing into the lake: snout under the surface; eat lowering 1.5 s no refill → eating refills, neck turned
35° into a carcass placed to the side; a roar during eating → "interrupted", lock off at once; KO'd raptor bot, carcass and a dead
T-Rex player all show the dead pose; eat prompt "[E] EAT / food 60 / 60" over the carcass.

## Eating visible + clearly dead (SurvivalBars 1.2 / SurvivalServer 1.2–1.3 / DeadPose 1.1 / IdleAnimation 1.22 / CarcassFlies 1.0)
User: "the eating animation hasnt shown up once"; dead dinos "lay on their side eyes open not even obvious that theyre dead".
Cause found: the eat animation played (SurvivalPhase eating, EatPoseBlend 1, hunger refilling) but the shoulder camera sits
behind and above the dino, so the lowered head and the carcass were hidden behind its own body. Answers: side view while eating;
X eyes + stronger pose + flies.
| Attribute | Value | Meaning |
|---|---|---|
| SurvivalSideCam (character) | true | Camera swings to a 3/4 side view while locked (lowering / eating / drinking / getting up) |
| DeadEyesEnabled (model) | true | X eyes while dead |
| CarcassFliesEnabled (player) | true | Flies over carcasses |

Diagnostics: `SurvivalCamBlend` (owner client), `SurvivalHeadPos` (server), `DeadEyes` (every client: none / x / noHead), carcass
`CarcassDeadEyes`, `CarcassFliesVersion` / `CarcassFliesSwarms` (owner client).
Verified in Play (no teleport of the player, real bites): raptor bot killed by 3 bites → carcass → "[E] Hold to eat" → hold E → the
camera swings to the side, the T-Rex's head goes down into the carcass, hunger 27 → 56 → 83, the camera returns after getting up;
KO'd bot and carcass show X eyes (4 bars) and the jaw wide open; 6 flies over the carcass.

## Raptor packs, T-Rex avoidance, grudge flank, water (BotServer 1.4) and toss distance fix (StunClient 1.2)
User: "there should be a pack of raptors ... traveling in groups of 3. they should try to avoid the t-rex unless attacked then
they gang up on him", raptors "would prefer side swipes or latches not head", "they keep jumping into the water"; then "when i
ram into a tree when latched the raptors fly so far. lets keep it nearby relevant to the player". Answers: 2 packs = 6 raptors;
only the bitten raptor's pack, 20 s; keep ~40 studs from any T-Rex, raptor players attacked as before; flank + latch mix.

| Attribute (BotServer script) | Default | Meaning |
|---|---|---|
| BotPacksEnabled | true | Raptor bots in packs (false = v1.3: one raptor per marker, no pack behaviour) |
| BotAvoidWater | true | Raptor bots keep out of water |

Constants (BotServer): PACK_COUNT 2, PACK_SIZE 3, PACK_SPAWN_RING 6; FORMATION 7, CATCH_UP 20, FOLLOW_STOP 3; AVOID_RADIUS 40,
AVOID_FLEE 35, AVOID_HOLD 15; GRUDGE_TIME 20, GRUDGE_MATCH 1; FLANK_SIDE 7.5, FLANK_REAR 6, FLANK_NEAR 6; LATCH_MAX 2,
POUNCE_AIM_UP 4; DART_MAX 2.5; RETREAT_DIST 10, RETREAT_TIME 0.9; NO_HEAD = Head / Neck / Jaw; AIM_SEGMENTS = Torso / Tail1 /
Tail2; LATCH_SEGMENTS = Torso / Tail1–5; WATER_Y −0.8, WATER_CELL 2, WATER_STEP 4, SHORE_MARGIN 1; LEAP_LAND 12; DETOUR_STEP 20,
DETOUR_NEAR 6, DETOUR_TURN 20, DETOUR_KEEP 3. Water = ground ray (DinoIsland.Ground) hits Shallows / Seabed, ends below −0.8 or
hits nothing. Toss landing clamp: DinoIsland `IslandWanderLimit` (920) instead of 230 (BotServer tossOff, StunClient).

Diagnostics — bot: `BotPack` (Pack1/Pack2), `BotPackSlot` (1–3), `BotPackRole` (leader/follower), `BotPackGrudge` (player /
""), `BotPackGrudgeUntil` (server time / 0), `BotAvoiding` (T-Rex name / ""), `BotWaterAvoids`, `BotWanderWetSkips`,
`BotWanderRexSkips`, `BotDetourSide` (1/−1); `BotState` adds follow / avoid / flank / dart / retreat / shore / detour /
leaveWater. Marker: `BotPackUnused`. Script: `BotPacks`. StunClient (owner client): `StunClientVersion`, `StunTossLimit`.
Verified in Play: 6 raptors in Pack1 / Pack2, followers in formation; with the user playing the T-Rex, a real bite on Bot_Raptor_1
turned only Pack1 hostile; bites landed nearest Tail2 / LegL / Torso / ShinL and latches on legs (then restricted to torso / tail:
Tail3 / Torso after the change), never Head / Neck / Jaw; Pack2 fled at 38–39 studs and stayed ≥40 for 25 s; a bot put in the
shallows walked out (leaveWater); a follower 252 studs across a lake went around it along the shore with 0 of 100 samples in
water; a rammed latched raptor at z −487 landed 15.0 studs away (before: clamped to z −230).

## T-Rex bot water fixes and lake climb-out (BotServer 1.5)
User: "yes fix those" (the T-Rex bot's shake run aimed at the old island's shore; it was found stuck in a lake).
| Attribute (BotServer script) | Default | Meaning |
|---|---|---|
| BotTRexAvoidWater | true | T-Rex bot wanders on dry land and walks out of water when not chasing / shaking |

Constants: WATER_RING_STEP 8, WATER_SEARCH 400, SHAKE_INTO 6, SHAKE_REFRESH 2, SHAKE_MOVED 30; HOP_STUCK_SPEED 3, HOP_STUCK_TIME 0.6,
HOP_DIST 8, HOP_ARC 2, HOP_TIME 0.5, HOP_RISE 0.4. Shake water goal = nearest water spot (same test as ShakeOffServer) + 6 studs
in; none within 400: toward the island edge at IslandWanderLimit. Climb-out: a bot in leaveWater that gets less than 3 studs/s
farther over 0.6 s scrambles up (anchored rise, then over to the ground 8 studs toward dry land).
Diagnostics — bot: `BotShakeWaterDist`, `BotWaterHops`; `BotState` adds hop.
Verified in Play: T-Rex bot dropped on the −26.8 lake terrace got out in 4.4 s with 2 hops and stayed dry for 26 s; with a
raptor latched on (ram off for the test) its shake run found water 18 studs away and reached it in 1.2 s (InWater).

## Step-up assist (StepAssist 1.0 / StepAssistCore 1.0 / StepAssistServer 1.0) and IdleAnimation 1.25
Why: the DINO-7 terrain gate. The island is a 16-stud tile grid; between adjacent land tiles the step is 0 (9000 edges),
2 studs (8038), up to 3 (409), up to 5 (166) or more (2035, cliffs). Sand → Grass and Shallows → land are 2–2.4.
User's answers: step-up assist; all dinos.
| Attribute (DinoIsland) | Default | Meaning |
|---|---|---|
| StepAssistEnabled | true | false = no lifts anywhere (client and server) |
| StepAssistMax | 2.6 | Highest ledge (studs above the ground under the root part) the assist lifts onto |

Rule: StepAssistCore header. Diagnostics (model attributes, written where it runs: owner client for player dinos, server
for bots / prey): `StepAssistState` (idle / blocked / lift / wall / stuck / off), `StepAssistCount`, `StepAssistLastHeight`,
`StepAssistLastAt`, `StepAssistWalls`, `StepAssistVersion` (character); script `StepAssistServerVersion`,
`StepAssistServerState`, `StepAssistTracked`.
Measured in Play (2.0 and 2.4 steps found by scanning the tile tops; a step = run-up cell, low cell, high cell, high cell):
- Correction to the first terrain report: that test walked the player with Humanoid:MoveTo from the client, which TurnLimit
  leaves at MoveDirection 0, so "Hatchling T-Rex 0/6" was the test, not the dino. With real W input and the assist off the
  Hatchling T-Rex (HipHeight 1.98) climbed 3 of 4 (2.0, 2.0, 2.4; one 2.4 not).
- Hatchling raptor (0.84), real W input: assist off 0 of 3 (stops at the face); assist on 6 of 6, one lift each.
- Raptor clone at scale 0.4 walked by server MoveTo (as bots / prey move): assist off 0 of 4; assist on 6 of 6, one lift
  each (a fixed 0.6-stud forward nudge needed two lifts; the nudge is now the ledge distance + 0.4).
- Real bots over one Play session: Bot_Raptor_1 2 lifts (2.0), Bot_Raptor_4/5/6 2 lifts each (2.4), no walls.
- Steps of 3 studs and more are not lifted (StepAssistMax 2.6); raise StepAssistMax to include them.
IdleAnimation 1.25: the template copy in StarterCharacterScripts (RunContext Client) errored every frame in v1.24's
refitScale; it now returns unless the parent is a Model. Client and server logs had 0 errors from it after the fix.

## Size-aware bots (BotServer 1.6, DINO-9)
Red-team answer "size-aware bots": bots stay adults but react to the player's growth stage. A player counts as adult
unless its character has GrowthState "ready" and a GrowthStage number.
| Attribute (BotServer script) | Default | Meaning |
|---|---|---|
| BotSizeAwareEnabled | true | false = BotServer 1.5 behaviour and damage exactly |

Constants: BOT_AVOID_MIN_STAGE 2 (a T-Rex player below Juvenile is not avoided; packs may chase / bite / pounce it),
BOT_PLAYER_HIT_CAP 0.4 (bot damage per bite / latch land / latch tick ≤ 0.4 × the player's MaxHealth). Diagnostics: bot
`BotAvoidSkipSmall`, `BotLastHitCapped`; script `BotWanderSkipSmall`; `LastHitDamage` / `PounceHitDamage` carry the damage
actually dealt.
Verified in Play:
- Hatchling T-Rex player (80 HP) 30 studs from Pack1: all three targeted him (BotAvoidSkipSmall counting), bit 8 each
  (uncapped, 8 < 32): 80 → 56; they lost him when the bites knocked him into a bush (Hidden, unchanged rule).
- Same player at Lv6 Juvenile, pack moved 25 studs away: BotState "avoid", BotAvoiding = the player.
- Hatchling raptor (24 HP) in front of the T-Rex bot: bite 25 → 9.60 (BotLastHitCapped true), 24 → 14.4.
- BotSizeAwareEnabled false: the next bite dealt 25 (capped false) and killed it.
- Seen, not changed: the chasing T-Rex bot walked onto the hatchling raptor (0.8 studs flat, mouth 18.5 studs above its
  hitboxes) and could not bite it until the raptor was in front of its snout (v1.2 chase / dipped bite).

## Bite auto-aim (BiteTest 1.5 / BiteServer 1.7 / BitePose 1.2 / IdleAnimation 1.23)
User: "the t-rex bite isnt consistent enough. i can have raptors laying right in front of me and i bite and it misses";
"maybe a target lock system?". Answers: auto-aim each bite, ±45° cone.
Root cause (measured): the bite capsule (radius BiteRange 5 around the line BiteReachBack 8 behind the mouth front to 2.5
ahead) only dipped about the neck, never turned, so it reached about ±6 studs either side of the T-Rex's centre line; a
lying raptor 12 ahead / 7 to the side was a miss (dip 0, nothing in reach). The dip chosen was also the smallest that just
reached (the capsule's edge), so movement during the 0.25 s wind-up + strike and the 3-stud lunge could push it out.

| Attribute (character) | Default | Meaning |
|---|---|---|
| BiteAimAssist | true | Auto-aim each bite (false = BiteTest 1.4 dip only) |
| BiteAimCone | 45 | Degrees either side of the facing a target may be |
| BiteAimMax | 45 | Most degrees the bite turns (client, server and pose) |
| BiteAimSlack | 2 | Extra studs the server allows for the aimed target |

Constants (BiteTest): AIM_SCAN 45 (studs to a target's HumanoidRootPart), AIM_YAW_WEIGHT 0.05, AIM_DIST_WEIGHT 0.02, DIP_STEP 5.
Diagnostics — owner client: `BiteAimTarget`, `BiteAimGap`, `BiteAimYawChosen`, `BiteAimYawPredicted`, `BiteTestVersion`;
server (replicated): `BiteAimYaw`, `BiteAimTargetName`, `BiteHitSource` adds "aim"; script `BiteServerVersion`.
Verified in Play (real clicks, T-Rex player standing still): lying raptor 12 ahead / 7 right — v1.6 miss, v1.7 hit (yaw −28.6,
client claim); 14 / 10 left hit (yaw 29.8); 9 / 9 right hit (yaw −45); 20 / 12 right hit (tail, gap 2.8); standing, fleeing
raptor 14 / 5 hit (source "aim"); 3 ahead / 15 to the side (outside the cone) — no aim, miss. The mouth swings toward the
aimed side (+4.6 studs right for a target on the right).

## Food and water heal (SurvivalServer 1.4)
User: "when you fill up your hunger meter it fills up your health by half. if you fill up your drink meter it fills it also
by half". Answers: as you eat / drink; capped at max health, no other limits.
| Attribute (character) | Default | Meaning |
|---|---|---|
| SurvivalHealEnabled | true | Eating / drinking heals |
| EatHealFraction | 0.5 | Share of max health a full 0 → HungerMax meal heals (per meter point: 0.5 % for 100) |
| DrinkHealFraction | 0.5 | Share of max health a full 0 → ThirstMax drink heals |

Heal per tick = meter points added × fraction / meter max × MaxHealth, only in the eating / drinking phase (same ticks as the
refill), never above MaxHealth. Diagnostics: `SurvivalHealed`, `SurvivalEatHealed`, `SurvivalDrinkHealed`, `SurvivalLastHeal`,
`SurvivalLastHealAt`.
Verified in Play (real hold E): T-Rex 40 / 200, thirst 0.9 → drank to full (+101.4 water) → healed exactly 101.4 (a T-Rex bot
bite of 25 landed meanwhile: 116.4); hunger 1, ate a whole raptor carcass (60 food) → 40 → 100 (+60).

## Prey (PreyModels 1.0 / PreyHop 1.0 / IslandWater 1.0 / PreyServer 1.0 / BiteTest 1.6 / BiteTargetHealth 1.2)
Plan: docs/plans/PREY_v1.0.md (DINO-11 → 14); looks: docs/mockups/prey_looks.jpg.
| Prey | Health = meat | Walk / run | Group | Alarm | Behaviour |
|---|---|---|---|---|---|
| Compy | 15 | 14 / 30 | 3–5 | 30 | whole group flees 4 s, tired 3 s, repeat while threatened |
| Chicken | 8 | 6 / 10 | 2–4 | 15 | hops away 3 s |
| Crab | 8 | 6 / 10 | 2–4 | 15 | hops away 3 s, sideways |

| Attribute (PreyServer script) | Default | Meaning |
|---|---|---|
| PreyEnabled | true | false = every prey removed, nothing spawns |

Diagnostics: model `PreyState` (graze / flee / tired / hop / ko / pinned / getup), `PreyGroup`, `PreyWaterCuts`,
`PreySpawnedAt`, `PreyKind`, `IsPrey`, `PreyHopState` (client), `TargetBarSkipped`; script `PreyServerVersion`,
`PreyServerState`, `PreyCount`, `PreyCompies`, `PreyGroups`, `PreyZones`, `PreyZonesActive`, `PreySpawned`,
`PreyDespawned`, `PreyKOs`.
Plan changes found while building: PreyHop is `PreyHop.server.luau` + RunContext Client meta (a `.client.luau` becomes a
LocalScript, which does not run inside a Workspace model); the snack legs / feet are a second segment "LegL" (with them
in the Torso segment the blocking Torso hitbox sat on the ground and chickens dragged at 1–2 studs/s instead of 10).
Verified in Play:
- Zones "Compy 6 · Chicken 6 · Crab 6"; near the player 5 compies + 3 chickens at 138–156 studs; hitboxes 17 (compy) /
  2 (snacks); no bars on prey; 0 errors.
- Player 25 studs from compies: whole group flee at 30 for 4 s, tired at 14 for 3 s, then graze.
- Player 10 studs from a crab: hop at 10 for 3 s, then graze. 0 of 478 prey position samples in water over 50 s.
- Hatchling T-Rex (real click): auto-aim chose the chicken, 10 damage → KO, +10 damage XP +4 kill XP; carcass 8 food;
  eating it: hunger +8. A compy: 2 bites of 11 → KO, +7.5 kill XP.
- Hatchling raptor (real F): pin on a chicken, KO while pinned, stays down; Space releases → removed → carcass 8.
- PreyEnabled false → 0 prey, counters 0, no carcasses; true → back at the next 20 s top-up.
- Player moved ~420 studs away: two groups (8 prey) removed at the 30 s mark; the group still within 250 stayed.
- 15 compies animating near the player: client 60 fps (16.7 ms avg, 19.4 ms worst; same as with 5). Studio caps at
  60 fps, so the headroom above that is not measured.
Not tested: a real chase (only bites on held prey); other players seeing the hop animation.

## Level-up celebration (LevelUpFX 1.0 / GrowthBar 1.1 / GrowthServer 1.1)
User: "for growth leveling up we need an animation because when i was playing i was totally unaware that i leveled up to
level 6". Picked option C of docs/mockups/levelup_options.html (effect on the dino + screen banner + smooth grow); sound: a
chime found in the Creator Store ("UI - Level Up" by SodaBreadle, rbxassetid://112485797063762, 1.54 s).
| Attribute | On | Default | Meaning |
|---|---|---|---|
| LevelUpFXEnabled | character | true | false = no effect on the dino |
| LevelUpSoundId | character | rbxassetid://112485797063762 | chime; "" = silent |
| GrowthBarBanner | character | true | false = GrowthBar 1.0 small messages |
| GrowSmoothTime | GrowthServer script | 0.8 | seconds a stage-up takes to grow the body; 0 = instant |

Diagnostics: `LevelUpFXVersion`, `LevelUpFXCount`, `LevelUpFXLast`, `LevelUpFXLastAt`, `LevelUpSoundLoaded` (client);
`GrowthBarBannerShown`, `GrowthBarBannerAt` (client); `GrowthGrowing` (server).
Verified in Play (Hatchling T-Rex, screenshots): +16 food → "LEVEL UP!" banner + "LV 2 · +1 skill point · 86 max health",
gold column, ring segments, sparkles and glow on the dino; +109 → "JUVENILE!" + "Bigger body · 112 max health · bite 14",
scale on the server 0.400 → 0.492 → 0.555 → 0.585 → 0.598 → 0.600 over 0.8 s, feet on the ground after (0.01 studs),
33 client re-fit steps, chime loaded, effect folders cleaned up, 0 errors on client and server.

## Heal per fill (SurvivalServer 1.5)
Bug (user): "when i fill up both meters of hunger and thirst then get in a fight and go fill up my meters immediately
afterwards, it caps my dino health regen ... everytime i fill both of the meters it should make me full health".
Cause: v1.4 healed per meter point (amount / Max × 0.5 × MaxHealth); meters drain slowly (480 s / 360 s full → empty), so
a refill after a fight added only the few points that had drained (12.5 points after a minute = +6 %).
| Attribute (character) | Default | Meaning |
|---|---|---|
| SurvivalHealPerFill | true | Each fill heals its fraction however full the meter was; false = v1.4 per-point rule |

Per tick: heal = (fraction − this fill's healed share) × points added / (Max − meter before the tick) × MaxHealth; the share
resets when the meter reaches Max. Diagnostics: `SurvivalEatFillHealed`, `SurvivalDrinkFillHealed`, `SurvivalHealMode`,
`SurvivalFillsCompleted`.
Verified in Play (Hatchling T-Rex, 80 max): HP 20, Hunger 90, Thirst 88 → ate a raptor carcass to full: 20 → 60 (27.3,
34.1, 41.9, 53.0 on the way) → drank to full: 60 → 86 / 86 (max had grown to 86 from the eat / drink XP; capped at max).
Thirst 70, HP 10: three presses (stop, press again, to full) → fill shares 0.192, 0.373, then 0.5 total = one 50 %.

## Goals (GoalDefs 1.0, DINO-18)
User: "something about it makes the game boring off the bat. feels like im just freely running around unless i walk into
range of a bot dinosaur". Picked option A of docs/mockups/goals_options.html (3 goals listed, any order). Plan
docs/plans/GOALS_v1.0.md, ADR-003. GoalDefs is maths only (no attributes); GoalServer 1.0 applies it.
| Stage | Goals (pick order; T-Rex only / Raptor only marked) |
|---|---|
| 1 Hatchling | Catch 2 chickens or crabs (m) · Eat 25 food (s) · Drink 25 water (s) · Hide in a bush or tall grass for 10 s (s) · Pounce-kill a chicken or crab (m, Raptor) |
| 2 Juvenile | Catch 3 compies (m) · Land 5 bites (s) · Eat 50 food (s) · Drink 50 water (s) · Roar 3 times (s, T-Rex) |
| 3 Sub-adult | Down a raptor (b) · Deal 150 bite damage (m) · Catch 5 prey (m) |
| 4 Adult | Down 3 raptors (b, T-Rex) · Down the T-Rex (b, Raptor) · Deal 300 bite damage (m) · Eat 100 food (s) |

Reward XP = floor(share × xpToNext(min(level, 19)) + 0.5), share s 0.35 / m 0.6 / b 1 (Lv 2 medium = 12, Lv 17 big = 280).
Verified in Studio Edit: GoalDefs.spec 1.0 PASS 46.

## Goal XP (GrowthServer 1.2, DINO-19)
| Attribute | On | Default | Meaning |
|---|---|---|---|
| GoalXpEarned | character | 0 | Cumulative goal XP written by GoalServer 1.0; each increase is given as XP |
| XpPerGoal | GrowthServer script | 1 | Multiplier on goal XP; 0 = goals pay nothing |

`GrowthLastXp` reads "goal +n". Verified in Play (Hatchling T-Rex): GoalXpEarned 0 → 12 = "goal +12", XP 0 → 12, no repeat
next tick; +12 while GrowthEnabled false = nothing, also not after re-enabling; +12 with XpPerGoal 0 = nothing; unchanged:
food +3 = "eat +3" (level 2), bite 4 = "bite +4", water +4 = "drink +2", crab kill (8 HP) = "kill +4".

## Goal server (GoalServer 1.0, DINO-20)
| Attribute | On | Default | Meaning |
|---|---|---|---|
| GoalsEnabled | GoalServer script | true | false = slot attributes removed, GoalState "disabled", nothing counted (records kept) |
| GoalReplaceDelay | GoalServer script | 2.5 | Seconds a finished goal stays (done) before the next one takes its slot |

State (player, server): `GoalState` (waiting / running / paused / disabled), `GoalStageName`, per slot i = 1..3: `Goal<i>Id`,
`Goal<i>Text`, `Goal<i>Have`, `Goal<i>Need`, `Goal<i>Xp` (reward at the current level), `Goal<i>Size` (s / m / b), `Goal<i>Done`,
`Goal<i>DoneAt`. Character: `GoalXpEarned` (cumulative goal XP, read by GrowthServer 1.2).
Diagnostics: player `GoalsCompleted`, `GoalLastDone` ("<text> +n"), `GoalLastDoneAt`, `GoalLastEvent` ("fill TRex stage 1",
"h_eat +20", "done h_eat +7", "replace h_eat -> h_hide", "stage 1->2 kept 0"); script `GoalServerVersion`, `GoalCompletedTotal`.
Verified in Play (Hatchling T-Rex): spawn h_snack / h_eat / h_drink (XP 9 / 5 / 5 at Lv 1, rewritten as the level rose);
food +20 → 20/25, +10 → done "+7" (Lv 2: 0.35 × 20), GrowthLastXp "goal +7", replaced by h_hide 2.5 s later; a Compy kill
and another player's chicken kill did not count, two own chicken / crab kills → done "+15"; standing in tall grass (real
BotServer Hidden) counted 1 … 10 s → done; finished h_snack replaced by h_eat (not h_snack again); +120 XP → Lv 6, "stage
1->2 kept 0", j_compy / j_bites / j_eat (XP 69 / 40 / 40); death → Lv 1, "stage 2->1 kept 0", h_* again; respawn at the same
stage kept h_eat 10/25; GoalsEnabled off → 0 slot attributes, food eaten meanwhile not counted, on → 10/25 again; growth off
→ "paused", not counted; switch to Raptor → its own record ("fill Raptor stage 1"), back to T-Rex → h_eat 10/25 kept; a
KilledAt 5 s old when first seen → not counted; goal finished 0.25 s before death → the dead character still credited
"goal +9"; replace ran after the respawn. No GoalServer warnings.

## Goal tracker (GoalTracker 1.0 / GoalServer 1.1, DINO-21)
| Attribute | On | Default | Meaning |
|---|---|---|---|
| GoalPopEnabled | character | true | false = no "GOAL DONE!" pop (the list still updates) |

Diagnostics (character, client): `GoalTrackerVersion`, `GoalTrackerState` (shown / hidden), `GoalPopShownAt` (server time of
the finished goal last popped). GoalServer 1.1: a done row's `Goal<i>Xp` = the XP paid.
Verified in Play (Hatchling T-Rex, 1676 × 736 viewport, screenshots): list on the right below the player-list area with
3 rows, progress strips filling (12/25, 5/25); finishing "Eat 25 food" → gold outline + ✓, "GOAL DONE! · Eat 25 food · +5 XP"
at 20% and the "LEVEL UP!" banner at 34% at the same moment without overlap; 2.5 s later "Hide in a bush or tall grass for
10 s" slid into the slot (text shrunk to fit); GoalPopEnabled false → no pop for the drink goal; GoalsEnabled false →
GoalTrackerState hidden; respawn → one GoalTracker gui, 3 rows shown, no stale pop. Not checked: the Roblox player list
itself (not in Studio screen captures, and Studio Play has one player).

## Grass cover maths (GrassCover 1.0, DINO-24)
User: "This is the reason for grass and creep walk. Allow a way for that mechanic to be used for ambushing that's why I
want more tall grass". Option A of docs/mockups/ambush_options.html; plan docs/plans/AMBUSH_v1.0.md; ADR-004.
GrassCover is maths only (BotServer 1.7 applies it). Constants: TOP T-Rex 20.0 standing / 14.0 creeping, raptor 5.5 / 3.3
(top of the head above the ground at scale 1, measured in Play), × the growth scale; DEFAULT_HEIGHT 17 (a patch without
GrassHeight = today's tall grass); EDGE 4 studs (creeping only); MARGIN 0.5 (as the v1.6 box test).
| Dino | Top standing / creeping | Tall grass 17 | Short grass 10 |
|---|---|---|---|
| T-Rex Hatchling (0.4) | 8.0 / 5.6 | hidden | hidden |
| T-Rex Juvenile (0.6) | 12.0 / 8.4 | hidden | creep to hide |
| T-Rex Sub-adult (0.8) | 16.0 / 11.2 | hidden | seen |
| T-Rex Adult (1.0) | 20.0 / 14.0 | creep to hide | seen |
| Raptor (any stage) | ≤ 5.5 / ≤ 3.3 | hidden | hidden |
Verified in Studio Edit: GrassCover.spec 1.0 PASS 64.

## Ambush grass (grass_ambush_install 1.0, DINO-25)
| Attribute | On | Meaning |
|---|---|---|
| GrassKind | patch model | "tall" / "short" |
| GrassHeight | patch model | 17 / 10: the height GrassCover compares the head with (island patches without it count as 17) |
| GrassBatch | patch model | "ambush1" (remove mode deletes exactly these) |
| GrassSpot | patch model | "pack BotSpawn_n_Raptor" / "lake" / "open" |
| IslandAmbushGrassVersion, IslandAmbushGrassTall, IslandAmbushGrassShort, IslandAmbushGrassBlades | DinoIsland | "1.0", 34, 90, 5427 |

Verified in Studio Edit (2026-10-27): plan → place → second place refused → remove (TallGrass back to 52) → place again with the
denser short grass (2.5-stud grid; the planned 3.5 looked like a thin clump, ~25 blades): tall 34 (BotSpawn_1 6, BotSpawn_2 6,
BotSpawn_3 4, lake 18), short 90 (avg 36.7 blades, box ~20 × 14 × 20), parts 18,621 → 24,048 (+5,427). Spots rejected while
planning: water / rock 1200, slope 395, tree 122, boulder 14, other patches 312. Screenshots: a lake shore lined with tall
grass and short clumps on the open field; a short patch next to a tree.

## Ambush hiding (BotServer 1.7 / CoverHint 1.0, DINO-26 / DINO-27)
| Attribute | On | Default | Meaning |
|---|---|---|---|
| AmbushRulesEnabled | BotServer script | true | false = v1.6 rule (root inside a grass box), HiddenReason "legacy" |
| CoverHintEnabled | character | true | false = the hint line never shows |

State (character, server, every 0.1 s): `Hidden` (new rule), `HiddenReason` (inside / edge / tooTall / open / legacy), `HiddenTop`
(head height used), `HiddenGrassHeight` (grass height used, 0 = none), `CoverHint`. Script: `AmbushPatches` (176),
`AmbushPatchesTall` (86 = 52 island + 34 new), `AmbushPatchesShort` (90). Client: `CoverHintVersion`, `CoverHintShown`.
Verified in Play (2026-10-27):
- Adult T-Rex (growth off): standing in a new tall patch → Hidden false, tooTall, top 20, grass 17, hint; creeping → Hidden
  true, inside, top 14; creeping 3 studs outside an isolated new tall patch and an island patch → Hidden true, "edge";
  standing there → open + hint; beach → open, grass 0, no hint; short patch standing / creeping → tooTall (20 / 14 > 10), no
  hint; AmbushRulesEnabled false → Hidden true "legacy"; back on → tooTall.
- Hatchling T-Rex (0.4) in short grass → Hidden true (top 8 ≤ 10); hatchling raptor → true (top 2.2); juvenile T-Rex (0.6)
  in short grass standing → tooTall + hint (screenshot: the line sits above "LV 6 · JUVENILE" with no overlap), creeping →
  hidden, hint gone; CoverHintEnabled false → line not shown.
- Real pack (BotSpawn_2, 3 raptors): a creeping adult T-Rex in AmbushGrass_tall_7 stayed Hidden while the raptors wandered
  and idled 13–18 studs away (no avoid, 12 s); standing up with the nearest raptor at 30 studs → all three "avoid"
  (BotAvoiding = the player) within 0.75 s and ran to 55–94 studs. BushView made the new patch see-through
  (LocalTransparencyModifier 0.65). No new warnings.

## Roaming spot maths (BotRoam 1.0, DINO-28)
User: "lets just forget the scale with your growth thingy and just have roaming bots on the map". Option B of
docs/mockups/roaming_options.html (random spots); plan docs/plans/ROAMING_v1.0.md; ADR-005. BotRoam is maths only (no
attributes; BotServer 1.8 applies it). Constants: STEP 4, MAX_RISE 3, MIN_TOP −0.8, MAX_TOP 20, LIMIT 920, MIN_DIST 250,
MAX_DIST 650, TRIES 40, PLAYER_DIST 150, RESPAWN_TRIES 200. Verified in Studio Edit: BotRoam.spec 1.0 PASS 32 (the spec is
also kept as ServerStorage.DinoArcadeTools.BotRoam_spec).

## Roaming bots (BotServer 1.8, DINO-29)
| Attribute | On | Default | Meaning |
|---|---|---|---|
| BotRoamEnabled | BotServer script | true | false = the 9 roam bots are removed (no respawn); true = they spawn again. The 7 marker bots are never touched |

Bot: `BotRoamGroup` (Roam1..Roam5), `BotRoamState` (stay / travel), `BotRoamSpot` ("x, z"), `BotRoamGroupTrips`,
`BotRoamSidestepAt`; roam packs use `BotPack` Roam1..Roam4. Script: `BotRoamState` (on / off), `BotRoamGroups` (5), `BotRoamBots`,
`BotRoamTrips`, `BotRoamPicks`, `BotRoamPickFails`, `BotRoamStuck`, `BotRoamSidesteps`, `BotRoamRegroups`.
Constants: ROAM_STAY 20–40 s, ROAM_ARRIVE 40, ROAM_STUCK 20 studs / 25 s, ROAM_SPAWN_AVOID 250, sidestep 12 studs for 1.5 s
after < 3 studs in 1.5 s, regroup > 150 studs from the leader for 20 s (only out of every player's 150-stud range).
Verified in Play (2026-10-27, BotSightRange 0, adult T-Rex at the spawn):
- 16 bots (7 marker + 9 roam), roam groups spawned at -213,-355 / -335,844 / 834,-328 / 495,357 / -661,344.
- First run: 8 trips in 90 s, but a Roam1 follower stood 60 s+ against JungleTree_63 (straight follow line blocked) →
  added sidestep + regroup. Second run, 5 minutes: 32 trips, 1 pick fail, 0 stuck, 42 sidesteps, 0 regroups, no roam bot
  below Y 0; net moves 108–766 studs; packs together (members within 25 studs). Third run: every group 2 trips in 117 s.
- KO of a Roam2 follower with no player near → back 6 studs from the group spot (ring); KO of the lone Roam3 with the
  player 30 studs away → back 601 studs from the player.
- BotRoamEnabled false → 0 roam / 7 marker bots, nothing respawned in 12 s; true → 9 back.
- BotSightRange 60, hatchling T-Rex (Lv 1) placed 45 studs from Roam1 → all three chased and bit within 1 s (killed it:
  the v1.6 hit cap is 0.4 × 80 per bite). No new warnings.

## Bot hunt rules (BotHunt 1.0, DINO-30)
User: "the bots need to hunt too tho when theyre in range of prey or fight if they get in range of other bot animals";
answers: predator rules, the loser flees at low health, the killer eats after a kill, the nearest target wins. Plan
docs/plans/BOTHUNT_v1.0.md, ADR-006. Maths only (BotServer 1.9 applies it). Constants: FLEE_FRAC 0.3, REGEN_WAIT 10 s,
REGEN_RATE 0.01 / s. Verified in Studio Edit: BotHunt.spec 1.0 PASS 29 (copy in ServerStorage.DinoArcadeTools.BotHunt_spec).

## Bot hunting and fights (BotServer 1.9, DINO-31)
Script `BotServer` (toggles, default true; read live):
- `BotHuntEnabled` — bots hunt prey (DinoIsland.Prey). `BotFightEnabled` — bots fight bots (BotHunt 1.0 rules) and flee.
- `BotRegenEnabled` — a bot not hit for 10 s heals 1% of DummyMaxHealth per second.
Script counters (reset to 0 at start): `BotHuntKills`, `BotFightKills`, `BotFightBites`, `BotFlees` (flee entries),
`BotEats` (meals started), `BotHuntGiveUps` (unreachable animals dropped).
Bot model:
- `BotAnimalTarget` (string, the prey / bot model name or ""), `BotAnimalBites`, `BotAnimalKills`, `BotAnimalGiveUps`.
- `BotFleeing` (bool), `BotEatState` ("toFood" / "lowering" / "eating" / "rising" / "none").
- `BotState` adds "hunt" (chasing prey), "fight" (chasing a bot), "flee", "toFood", "eat".
- Eat pose (IdleAnimation 1.21 clone on the bot): `SurvivalKind` "eat", `SurvivalPhase`, `SurvivalPhaseAt`, `SurvivalEnterTime`
  1.5, `SurvivalRiseTime` 0.5, `SurvivalNearCarcass` (the carcass whose CarcassFrom = the kill; cleared when the meal ends).
Bitten animal (prey or bot): `DummyHealth` -= the bot's bite damage, `LastHitBy` (bot name), `LastHitDamage`, `LastHitAt`.
Kill by a bot: `KilledBy` = bot name, `KilledByUserId` 0, `KilledWith` "bite", `KilledAt` (no player credit).
Conditions: flee = DummyHealth / DummyMaxHealth < 0.3 and a bot that may attack it within 40; give-up = moved < 3 studs in
3 s with no bite started, or 20 s chasing with no bite landing (skip that animal 15 s). A bitten pack member's pack gets a
grudge on the biter for 20 s (fights it; nearestRex does not flee from it).

## Stat sheet (StatSheet 1.0, MDA-1, Mecha Dino Arena)
Pure module with no attributes of its own. StatServer 1.0 (MDA-2) writes the character attributes it computes.
- Stats: Health, Attack, Defense, Speed, Support. Stamina is not a stat (StaminaPounceOnly: running never drains).
- Natural build types: T-Rex = Bulky (start 9/7/7/4/1), Raptor = Roamer (start 3/4/3/9/1).
- Per added point (placeholders until the stat trees):
  - Health: +15 MaxHealth.
  - Attack: BiteDamage +2, PounceLandDamage +2, PounceTickDamage +1.
  - Speed: MoveWalkSpeed / MoveRunSpeed / MoveCreepSpeed +10% of the species' own value.
  - Defense: StatDamageTakenMul −0.05.
  - Support: none.
- Cap: +10 added per stat.

## Class stats on player dinos (StatServer 1.0, MDA-2, Mecha Dino Arena)
Script `StatServer`:
- `StatEnabled` (default true): false writes the base values back.
- `ArenaAdultSpawns` (default true): sets GrowthServer `GrowthEnabled = false` at start.
- Diagnostics: `ArenaAdultSpawnsApplied` (true / false / "noGrowthServer"), `StatServerVersion`, `StatApplies` (count).
Player input (written by the stat trees in part 3): `StatAdded_Health`, `StatAdded_Attack`, `StatAdded_Defense`,
`StatAdded_Speed`, `StatAdded_Support` (ints; clamped by StatSheet 1.0; a change re-applies live).
Character:
- `StatState` ("waiting" / "noSheet" / "noHealth" / "growthOn" / "disabled" / "ready").
- `StatClass` ("Bulky" / "Roamer"), `StatAbilities` (comma list, e.g. "Roar,Ram").
- `StatPoints_<Stat>` (start + added), `StatAdded_<Stat>` (after clamping), `StatAddedClamped`.
- `StatBase_<key>` / `StatBase_MaxHealth` (adult base), `StatDamageTakenMul` (Defense), `StatAppliedAt`, `StatServerVersion`.
- Written stats: Humanoid.MaxHealth (health fraction kept after spawn), `BiteDamage`, `PounceLandDamage`,
  `PounceTickDamage`, `MoveWalkSpeed`, `MoveRunSpeed`, `MoveCreepSpeed` (only those the character has).
While GrowthState is "ready" (growth on), nothing is written. A `StatDamageTakenMul` already written stays as it was.

## Defense on bot hits (BotServer 1.10, MDA-3, Mecha Dino Arena)
- Script `BotServer` `BotDefenseEnabled` (default true): bot damage to a player (bite, latch land, latch tick) is
  multiplied, after the growth cap, by the player character's `StatDamageTakenMul` (StatServer 1.0). Missing / invalid → 1.
- Bot diagnostic: `BotLastHitDefenseMul` (the multiplier used on the last hit).

## Class card (ClassCard 1.0, MDA-4, Mecha Dino Arena)
Character attributes (this client):
- `ClassCardEnabled` (default true): false hides the card.
- `ClassCardFullTime` (default 8 s): how long the full card stays open after it first appears.
- Diagnostics: `ClassCardVersion`, `ClassCardState` ("waiting" / "noSheet" / "hidden" / "full" / "collapsed").
Reads (from StatServer 1.0): `Species`, `StatState`, `StatClass`, `StatAbilities`, `StatPoints_*`, `StatAdded_*`,
`StatDamageTakenMul`, `BiteDamage`, `MoveWalkSpeed`, `MoveRunSpeed`, and Humanoid.MaxHealth.

## Arena scope (ArenaScope 1.0, BotServer 1.11, Mecha Dino Arena)
- Script `ArenaScope` (check only): `ArenaScopeVersion`, `ArenaScopeMismatches`; `ArenaScope_<ScriptName>` = "on" /
  "off" / "mismatch" / "missing"; `ArenaScope_BotHiding` = "off" / "mismatch".
- Switched off in Mecha (script `Enabled = false`; repo `.meta.json`): SurvivalServer, SurvivalBars, PreyServer,
  CarcassFlies, GoalServer, GoalTracker, CreepServer, CreepTest, CoverHint, BushView, RoarServer, RoarTest, RoarFX,
  BiteDummy, ClassCard. Their attributes are no longer written in Mecha.
- Script `BotServer` `BotHidingEnabled` (default true; Mecha false): false → every player `Hidden = false`,
  `HiddenReason = "off"`, `CoverHint = false`.

## Arena HUD (ArenaStatus 1.0, ArenaTouch 1.0, ArenaRules 1.0, ArenaScope 1.1; MDA-6..9, Mecha Dino Arena)
Character attributes (this client):
- ArenaStatus: `ArenaStatusVersion`, `ArenaStatusMenu` ("closed" / "open"), `ArenaStatusLastPick` (species sent),
  `ArenaStatusStamina` ("shown" while PounceLatched / "hidden").
- ArenaTouch: `ArenaTouchVersion`, `ArenaTouchState` ("off" without touch / "on"), `ArenaTouchLastPress` (Bite / Run /
  Ram / Pounce / Leap), `ArenaTouchCASMode` ("overlay" / "noGui"), `ArenaTouchJumpHidden` (true / "notFound").
Server:
- Script `ArenaRules`: `ArenaRulesVersion`, `ArenaNoDefaultJump` (default true).
- Character `ArenaJumpRule`: "blocked" (JumpPower 0), "leap" (JumpEnabled), "off".
Switched off in Mecha (Arena scope 1.1): HealthBar, SpeciesPicker, StaminaBar.

## Auto-run (SprintTest 1.5, ArenaRules 1.1, ArenaTouch 1.1; Mecha Dino Arena)
- Character `AutoRun` (set by ArenaRules from its script attribute `ArenaAutoRun`, default true): SprintTest runs
  without the key; `Sprinting` true, `MoveSpeedSource` "run". Roar / exhausted still take priority.
- ArenaTouch hides the RUN button while `AutoRun` is true.

## Mobile mouse-delta guard (ShoulderCam 1.2)

On touch devices `UserInputService:GetMouseDelta()` also reports touch drags while MouseBehavior is LockCenter, so in 1.1
the movement thumbstick (and any touch) turned the camera through the mouse-aim path. 1.2 applies the mouse delta only
when no touch is down and a MouseMovement InputChanged arrived since the last frame. Touch look (right 60% drag,
`ShoulderCamTouchSensitivity`) is unchanged; it is now the only path that turns the camera from a touch.

| Attribute (character) | Default | Effect |
|---|---|---|
| ShoulderCamMouseTouchGuard | true | false = 1.1 behaviour (mouse delta always applied) |

Diagnostic, owner client: `ShoulderCamMouseGate` — "applied" (mouse delta used), "touch" (a touch is down, delta
ignored), "idle" (no mouse movement this frame), "off" (guard off), "free" (Left Alt / menu). `ShoulderCamVersion` "1.2".

## Vertical camera lock on phones / tablets (ShoulderCam 1.3)

On a touch device without a mouse (`UserInputService.TouchEnabled and not MouseEnabled`) the camera pitch is set every
frame to `ShoulderCamTouchPitch`, after all look input. Touch drags, the thumbstick and the ShoulderCamLookAt hook cannot
tilt it up or down there. Left / right turning (yaw) is unchanged. PC and touch laptops keep free pitch.

| Attribute (character) | Default | Effect |
|---|---|---|
| ShoulderCamTouchPitchLock | false (1.5; 1.3–1.4: true) | true = lock the pitch on touch devices at ShoulderCamTouchPitch |
| ShoulderCamTouchPitch | -30 (1.4; 1.3: -20) | Locked pitch (degrees; more negative = camera higher, looking down more) |
| ShoulderCamTouchPitchLockTest | nil | Test hook: true treats this device as touch-only (Studio's emulator keeps MouseEnabled true) |

Diagnostic, owner client: `ShoulderCamPitchLock` — "locked" (touch device, pitch fixed), "free" (mouse device), "off"
(lock off). `ShoulderCamVersion` "1.3".

## One attack button per dino (ArenaRules 1.2 / ArenaTouch 1.2)

Kepu 2026-10-28: "each dino will have one attack button, the rest will be mecha add ons". The raptor's attack is POUNCE;
its bite is off.

| Attribute | Where | Default | Effect |
|---|---|---|---|
| ArenaRaptorNoBite | ArenaRules (script) | true | Sets BiteEnabled = false on player characters with Species "Raptor"; false gives the bite back |
| ArenaBiteRule | character (diagnostic) | — | "raptorNoBite" / "raptorBite" (rule off) / "notRaptor" |
| ArenaTouchMainButton | character (diagnostic, client) | — | "Bite" / "Pounce" / "none": which move is the big yellow button |

ArenaTouch 1.2 hides BITE while BiteEnabled is false and draws POUNCE big and yellow in BITE's place (PounceMain, dimmed
while PounceTestState is not "ready").

## Skill tree data (SkillTree 1.0)

Pure module, no attributes. `ServerStorage.DinoArcade.SkillTree`; SkillServer 1.0 copies it to
`ReplicatedStorage.SkillShared` for the client. Effects (`SkillTree.effects`) → what SkillEffects 1.0 writes:
attackPts / defensePts / speedPts → player `StatAdded_Attack` / `_Defense` / `_Speed`; regenDelay / regenRate;
killRegenAdd → `KillRegenFraction`; lifesteal; shieldMax / shieldTime → `SkillShield`; mainCdMul → `BiteCooldown` or
`PounceCooldown`; moveCdMul → `PounceCooldown` / `RamCooldown` / `JumpCooldown`; bleedDps / bleedTime; crushStun /
crushCooldown → bot `StunnedUntil`; tossMul → `StunTossDistance`; stunMul / stunImmuneAbove → `StunnedUntil`.

## Skill points and saving (SkillServer 1.0)

| Attribute | Where | Meaning |
|---|---|---|
| SkillEnabled | script | true; false = no XP, requests answered "disabled" |
| SkillKillXpFraction | script | 0.5: kill XP = bot DummyMaxHealth × this (raptor bot 30, T-Rex bot 100) |
| SkillSaveEnabled | script | true; false = session only (SkillSaveState "off") |
| SkillServerVersion, SkillKillsCounted | script | diagnostics |
| SkillLevel, SkillXP, SkillXPInto, SkillXPNext | player | level and XP (SkillXPNext 0 at level 61) |
| SkillPoints, SkillSpent, SkillLeft | player | points earned (level − 1, cap 60), spent, left |
| SkillPath_&lt;pathId&gt; | player | steps bought on that path, 0–4 (all 15 paths) |
| SkillLastResult | player | "ok" / "noPoints" / "soon" / "maxed" / "unknownPath" / "badArg" / "busy" / "disabled" |
| SkillLastXp | player | "kill +30" |
| SkillSaveState | player | "loading" / "loaded" / "new" / "saved" / "failed" / "noApi" / "off" |
| SkillLevelUpAt | player | server time of the last level-up from XP |
| SkillXpCredited | bot | the credited player's name, or "noPlayer" |

Remote: `ReplicatedStorage.SkillRequest` (RemoteEvent) — `("buy", pathId)` or `("respec")`. DataStore `MDA_Skills_v1`,
key `"u" .. UserId`, value `{v = 1, xp, steps}`; saved on change (≤ every 10 s, failed retried every 30 s), on leave
and on server close.

## Skill effects (SkillEffects 1.0)

| Attribute | Where | Meaning |
|---|---|---|
| SkillEffectsEnabled | script | true; false = every effect off, bases written back |
| SkillEffectsVersion | script | diagnostic |
| StatAdded_Attack / _Defense / _Speed | player (written) | stat points from the paths; StatServer applies them |
| SkillBase_BiteCooldown / _PounceCooldown / _RamCooldown / _JumpCooldown / _KillRegenFraction | character | values captured at spawn |
| BiteCooldown, PounceCooldown, RamCooldown, JumpCooldown, KillRegenFraction | character (written) | base × skill multiplier |
| SkillEffectsState | character | "ready" / "off" |
| SkillRegenActive | character | true while regenerating |
| SkillLastHeal | character | "regen +2" / "lifesteal +4" |
| SkillEffectsIdleRegenEnabled | script (SkillEffects) | SkillEffects 1.19 switch, default true: every dino heals after SkillIdleRegenDelay s without a health drop (false = 1.18) |
| SkillIdleRegenDelay | script (SkillEffects) | 8: seconds without any health drop (hit, bleed, Blood Rush payment) before the heal starts |
| SkillIdleRegenRate | script (SkillEffects) | 0.05 (SkillEffects 1.21; 1.19-1.20: 0.20): share of MaxHealth healed per second, never past MaxHealth (no shield); the bigger of this and Regeneration wins |
| SkillIdleRegenActive | character | SkillEffects 1.19: true while healing this way; SkillLastHeal reads "idle +N" |
| SkillEffectsRaptorLifestealEnabled | script (SkillEffects) | SkillEffects 1.20 switch, default true: a raptor heals 20 / 35 / 50% of damage at Lifesteal I-III (false = 1.19, 5 / 10 / 15%) |
| SkillLifestealRate | character | SkillEffects 1.20: share of damage healed on the last hit |
| SkillTree.RAPTOR_LIFESTEAL_STRONG | SkillTree module constant | true: SkillTree 1.28 e.lifestealRaptor + raptor step texts (false = 1.27) |
| LabStepsForEnabled | script (Lab) | Lab 1.8 switch, default true (nil = on): per-dino step texts from path.stepsFor (false = 1.7) |
| ArenaStatusBloodOutline | script (ArenaStatus) | ArenaStatus 1.7 switch, default true: Blood Rush cost preview is a red outline over the green (false = 1.6 solid chunk) |
| ArenaStatusBloodHatched | script (ArenaStatus) | ArenaStatus 1.8 switch, default true: hatched stripes + "NEXT -N" tag on the Blood Rush preview (false = 1.7 outline only) |
| HeadbuttSacrificeRestartsRefill | script (HeadbuttServer) | HeadbuttServer 1.7 switch, default true: a Blood Rush press restarts the running charge refill (false = 1.6) |
| HeadbuttRefillRestarts | character | HeadbuttServer 1.7: refills restarted by Blood Rush presses (count) |
| SkillShield, SkillShieldUntil | character | overheal shield HP and its end time (server time) |
| SkillStunTrimmed | character | "immune" / "trimmed" / "tossTrimmed" |
| SkillBleedUntil, SkillBleedBy, SkillCrushedAt | bot | bleed end time, who made it bleed, last crushing hit |

A bleed kill stamps the bot like BiteServer: `KilledBy`, `KilledByUserId`, `KilledWith` = "bleed", then `KilledAt`.

## Skill tree screen (SkillScreen 1.0)

Client only. Reads the player's Skill* attributes (SkillServer 1.0) and `ReplicatedStorage.SkillShared.SkillTree`; sends
`ReplicatedStorage.SkillRequest` ("buy", pathId) / ("respec"). ScreenGuis: `SkillButton` (DisplayOrder 6),
`SkillScreenDim` (20), `SkillScreen` (21). Named parts: `SkillButton.Skills`, `SkillScreen.Root.Top.Close / Respec`,
`Root.Body.Rail.Area_<id>`, `Root.Body.Cols.Col_<pathId>.Stack.Node_<n>`, `Root.Body.Detail.Buy`, `Root.Confirm.Yes / No`.

| Attribute (character, this client) | Meaning |
|---|---|
| SkillScreenVersion | "1.0" |
| SkillScreenOpen | true / false ("noServer" when SkillServer's remote never appeared) |
| SkillScreenArea | the open area id |
| SkillScreenLastPress | "open" / "close" / "area:&lt;id&gt;" / "node:&lt;pathId&gt;:&lt;n&gt;" / "buy:&lt;pathId&gt;" / "respec" / "respecYes" / "respecNo" |

## Shield in the health bar (ArenaStatus 1.1)

| Attribute (character) | Default | Meaning |
|---|---|---|
| ArenaStatusShieldEnabled | true | false = no shield section (1.0 look) |
| ArenaStatusShield | — | diagnostic, this client: "shown" / "hidden" |

Reads `SkillShield` (SkillEffects 1.0). The blue section is `SkillShield / MaxHealth` of the bar wide, drawn after the green
fill and moved left just enough to stay inside the bar.

## Territories (Territory 1.0 / BotRoam 1.1)

Pure modules, no attributes. `Territory.inside(species, x, z)`: TRex x <= -40; Raptor x >= 40 and z <= 560; both at least
300 studs from the spawn (88, 904); other species anywhere. `Territory.home` mirrors a marker across x = 0 when it is in
the wrong half. BotRoam 1.1 takes `opts.inside` so roaming spots and paths stay in the zone.

## Bot territories (BotServer 1.12)

| Attribute | On | Default | Meaning |
|---|---|---|---|
| BotTerritoryEnabled | script BotServer | true | false = v1.11 (bots go anywhere) |
| BotTerritoryState | script BotServer | — | diagnostic: "on" / "off" |
| BotBorderDrops | script BotServer and bot | 0 | chases dropped because the player left the bot's zone |
| BotTerritory | bot | — | diagnostic: "TRex" / "Raptor" (zone used), "none" while off |
| BotState "border" | bot | — | the bot just dropped a chase at its border |

`ROAM_BORDER_MARGIN` (15, code constant): roam spots and paths stay at least 15 studs inside the zone edge.
`BotFightEnabled` is false in Mecha (place attribute + BotServer.meta.json).

## Raptor pack section (Territory 1.1 / BotServer 1.13)

| Attribute | On | Default | Meaning |
|---|---|---|---|
| BotPackSectionEnabled | script BotServer | true | false = v1.12 (one raptor zone for packs and lone raptors) |
| BotSoloExtra | script BotServer | 5 | extra lone roam raptors (groups Solo1..SoloN), read at server start |
| BotPackSectionState | script BotServer | — | diagnostic: "on" / "off" |
| BotTerritory | bot | — | now "RaptorPack" (pack of more than 1) / "RaptorSolo" (lone) / "TRex" |

Bands (Territory 1.1, split `PACK_SPLIT_Z` -190): RaptorSolo z > -190 (nearer the spawn), RaptorPack z <= -190 (far half).
A chase stops at the band line exactly like at the territory border (BotBorderDrops, BotState "border").

## Mecha parts: loadout + Thrusters (SkillTree 1.1 / SkillServer 1.1 / SkillEffects 1.1 / MechaServer 1.0 / MechaButtons 1.0 / SkillScreen 1.1)

| Attribute | On | Default | Meaning |
|---|---|---|---|
| SkillSlot1 / SkillSlot2 | player | "" | loadout slot: path id ("thrusters") or "" (SkillServer 1.1, saved) |
| SkillLoadoutEnabled | script SkillServer | true | false = slot requests "disabled", buys don't auto-slot |
| DashEnabled | character | false | Thrusters bought AND in a slot AND SkillEffects on |
| DashCharges | character | 0 | 1 at I, 2 from II (0 while off) |
| DashDistance | character | 0 | 35 studs, 50 from III |
| DashHop | character | 0 | 25 studs at star (0 while off) |
| DashTime / DashRecharge | character | 1 (1.35 from III) / 8 | from script SkillEffects SkillDashTime / SkillDashRecharge |
| DashChargesLeft / DashNextChargeAt | character | 0 / 0 | MechaServer: charges left; server time the next one comes back (0 = full) |
| DashStartedAt / DashCount | character | — | MechaServer: accepted dash (server time, clamped stamp) / count |
| DashServerResult / DashDenyReason / DashDeniedAt / DashDenyCount | character | — | "ok" / "badArg" / "dead" / "disabled" / "stunned" / "latched" / "charges" |
| MechaThrustersLook | character | "none" | "none" / "I" / "III" / "star" / "noTorso" |
| MechaEnabled | script MechaServer | true | false = every dash "disabled", parts removed |
| MechaServerVersion / MechaDashes | script MechaServer | — | diagnostics |
| MechaButtonsVersion / MechaButtonsState / MechaButtonsLastPress / MechaDashLocal / MechaDashLocalCount | character (client) | — | "on" touch / "keys" PC; "slot1:thrusters"; "idle" / "dashing" |
| MechaButtonsForceTouch | script MechaButtons | nil | test hook: true draws the touch buttons on PC |
| SkillScreenLoadoutEnabled | script SkillScreen | true | false = no loadout bar |

| DashSpeedMul | character | 1.75 | v1.2: boost speed = this x run speed (script SkillEffects SkillDashSpeedMul; 2 in 1.2, 3 in 1.3, 1.75 from 1.4) |
| MechaFlame | character | false | MechaServer 1.1: true while the thruster fire is on |
| MechaBoostDir | character (client) | — | MechaButtons 1.1: "move" (steering with movement) / "keep" (last direction) |
| MechaNewsShown | character (client) | — | MechaButtons 1.1: path id of the last "NEW" popup |

| MechaBoostSoundId | script MechaServer | rbxassetid://9114554567 | v1.2: boost roar sound (placeholder) |
| MechaBoostFxEnabled | script MechaButtons | true | v1.2: false = no camera punch / speed lines |
| MechaBoostFx | character (client) | 0 | v1.2: boost effect strength k (0.1 steps) |
| STRONG | SkillTree constant | true | v1.3: the 35% rule numbers (false = 1.2 numbers) |
| MAX_ADDED_BY | StatSheet constant | {Speed = 16} | v1.1: per-stat added-point cap (others 10) |

v1.1 changes (Kepu after trying it on PC): Thrusters is a steerable boost (DashTime 1.5 s, 2 s from III, at 2x run speed);
PC keys are R (slot 1) and C (slot 2); a "⚙ NEW: <PART>" popup shows how to use a newly bought part; the fire is visible
(fire particles, neon jets, glow) for the whole boost. DashDistance is no longer used by the boost.

Remote `ReplicatedStorage.DinoDashRequest:FireServer(serverTime)`; SkillRequest ("slot", n, id or ""). The dash costs no
stamina (Kepu). The Thrusters part is on the dino only while it is in a slot (Kepu).

## Game speed (ArenaRules 1.3 / StatServer 1.1 / BotServer 1.14)

| Attribute | On | Default | Meaning |
|---|---|---|---|
| ArenaSpeedScale | script ArenaRules | 0.65 | every dino's walk / run / creep speed x this (players and bots; 1 = as before; live) |
| StatSpeedScale | player character | — | diagnostic: the scale StatServer used |
| BotSpeedBase_MoveWalkSpeed / _MoveRunSpeed / _MoveCreepSpeed | bot | — | the bot's unscaled speeds |
| BotSpeedScale | bot | — | diagnostic: the scale applied |

T-Rex run 60 -> 39; maxed Sprint Legs (x2.6) 101; maxed + Thrusters boost (x1.75) 177 studs/s.

## Per-dino trees, Mastery and Cloak data (SkillTree 1.5 / SkillServer 1.3 / SkillEffects 1.5)

| Attribute | On | Meaning |
|---|---|---|
| SkillLastResult "otherDino" | player | a buy / slot of a path the current dino doesn't have |
| SkillLastResult "masteryFull" | player | step III of a 4th line while 3 lines are mastered (step III or higher) |
| SkillSlot3 / SkillSlot4 | player | loadout slots 3 (button 1 pull / T) and 4 (button 2 pull / V); path id or "" |
| CloakEnabled | character | Cloak Field bought and in any of the 4 slots |
| CloakTime / CloakCooldown | character | cloak length (3 s; 4.1 s from II) / cooldown (12 s, counted from the cloak's end) |
| CloakPounceMul | character | 1.35 from step III (added with other same-hit bonuses), else 1 |
| CloakStill | character | star: standing still keeps the cloak (up to 2 x CloakTime) |

SkillTree module flags: BUILD_LIMITS (true: 40 points, level cap 41, MASTERY_MAX 3), SLOTS 4. Path ownership and the
per-dino lists: docs/plans/CLOAK_v1.0.md.

## Cloak Field (CloakServer 1.0 / PounceServer 1.5 / BotServer 1.15)
Request: `ReplicatedStorage.DinoCloakRequest:FireServer(serverTime)`.

| Attribute | On | Default | Meaning |
|---|---|---|---|
| CloakServerEnabled | script CloakServer | true | false = every request "disabled" |
| CloakServerVersion / CloakRequests | script CloakServer | — | "1.0" / requests received |
| CloakResult | character | — | badArg / dead / disabled / stunned / latched / active / cooldown / ok (checked in that order) |
| CloakState | character | "off" | "on" while cloaked |
| CloakStartedAt / CloakedUntil | character | — / 0 | server time the cloak began / ends (CloakedUntil = end time once off) |
| CloakReadyAt | character | 0 | server time the next cloak is allowed (end + CloakCooldown) |
| CloakEndReason | character | — | dead / pounce / damage (health drop) / part (DashStartedAt changed, or CloakEnabled went false) / time |
| CloakCount | character | — | accepted cloaks this life |
| CloakPounceArmed | character | — | PounceStartedAt of the pounce that broke the cloak; cleared when that pounce lands |
| CloakLook | character | "none" | "on" (Mecha_Cloak fins built) / "none" / "noTorso" |
| PounceCloakBonusEnabled | script PounceServer | true | false = no cloak landing bonus |
| PounceCloakBonus | character | — | part added to the landing multiplier (CloakPounceMul - 1, e.g. 0.35), 0 = none |
| BotCloakEnabled | script BotServer | true | false = bots ignore the cloak (v1.14) |
| BotCloakDrops | bot / script BotServer | — | chases dropped because the target cloaked |

Star (CloakStill): while flat speed < 1 stud/s, CloakedUntil keeps moving to now + 0.25, capped at CloakStartedAt +
2 x CloakTime. Landing multiplier: 1 + (CloakPounceMul - 1) + (DebuffDamageTakenMul - 1), additive. Hardware: Model
`Mecha_Cloak` (Fin_L / Fin_R grey metal, Strip_L / Strip_R neon cyan, Transparency 0.7, 0.2 while cloaked) welded to
the Torso segment's Root while CloakEnabled is true.

## Cloak look (CloakFX 1.0, every client)

| Attribute | On | Default | Meaning |
|---|---|---|---|
| CloakFXEnabled | script CloakFX (PlayerScripts) | true | false = no cloak look, everything restored |
| CloakFXVersion | character (owner client) | — | "1.0" |
| CloakFXSeen | character (owner client) | — | cloaks this client has seen start (any dino) |
| CloakFXShown | character (owner client) | — | dinos drawn cloaked right now |
| CloakFXSelf | character (owner client) | — | true while your own dino is drawn cloaked |

Look: LocalTransparencyModifier on every BasePart but HumanoidRootPart; own 0.6; others 0.91 +- 0.03 on a 0.6 s sine,
their BillboardGuis off and Humanoid DisplayDistanceType None. Restored to 0 / each gui's own Enabled / the Humanoid's
own DisplayDistanceType when the cloak ends or the dino dies.

## 4 slots and tap-and-pull (MechaButtons 1.4 / AbilityBar 1.2)

| Slot | Phone | PC |
|---|---|---|
| 1 | button 1 tap | R |
| 2 | button 2 tap | C |
| 3 | button 1 pull down | T |
| 4 | button 2 pull down | V |

| Attribute | On | Default | Meaning |
|---|---|---|---|
| MechaButtonsPullEnabled | script MechaButtons | true | false = touch buttons fire slot 1 / 2 on press as 1.3; slots 3 / 4 by T / V only |
| MechaButtonsLastGesture | character (owner client) | — | "tap" / "pull" (fired on release) / "press" (fired on InputBegan, no pull part) |
| MechaButtonsPullPx | character (owner client) | — | pull distance used: clamp(0.22 x button height, 14, 24) px |
| MechaButtonsLastPress | character (owner client) | — | now also "slot3:<id>" / "slot4:<id>" |
| AbilityBar_Slot_3 / AbilityBar_Slot_4 | character (owner client) | — | tile states; cloak tiles: off / active / cooling / ready |
| AbilityBarTiles | character (owner client) | — | R, T, C, V slot tiles first, e.g. "R:DASH,T:CLOAK FIELD,C:+,V:+,F:POUNCE,Space:LEAP" |

Button look: the tap part big; the pull part "▼ NAME" along the bottom (rgb(255, 217, 168), 0.5 while not ready); white
4 px stroke while pulling. The Cloak button reads "CLOAK" with the cooldown fill from CloakReadyAt / CloakCooldown.

## Skill tree screen: tier rows + Mastery (SkillScreen 1.3)

| Attribute | On | Default | Meaning |
|---|---|---|---|
| SkillScreenTierRowsEnabled | script SkillScreen | true | classic tier-row tree; false = the 1.2 area rail + columns (both per dino via pathsFor) |
| SkillScreenLayout | character (owner client) | — | "tiers" / "rail" |
| SkillScreenTreeLines | character (owner client) | — | path ids in tree order (Raptor: regen ... decoy, 14; T-Rex: lifesteal ... roaramp, 12) |
| SkillScreenTreeScale | character (owner client) | — | tree scale s (0.01; at least 0.75 = node radius 9) |
| SkillScreenTreeScroll | character (owner client) | — | "none" / "x" / "y" / "xy" (the tree pane scrolls when the canvas is bigger) |
| SkillScreenMastery | character (owner client) | — | "n/3": mastered lines (step >= 3) of this dino |

Node states: own (filled, area colour) / next (white outline) / lock (dark) / soon (dashed, 0.6) / mlock (step III or
star of an unmastered line while 3 lines are mastered: 0.4 with a lock; BUY "MASTERY FULL · RESPEC TO CHANGE" and the
gold reason in the detail panel). Mastered lines: gold rings + gold halo under the lit links. Instances:
SkillScreen.Root.Body.Cols.Tree.Canvas.Col_<pathId>.Node_<1-4>; Root.Top.Mastery; Root.Body.Detail.Why;
Root.Body.Loadout.Slot_1..4.

## Test unlock (SkillServer 1.4)

| Attribute | On | Default | Meaning |
|---|---|---|---|
| SkillTestCloakEnabled | script SkillServer | false (code) / **true in the place** (testing, 2026-10-29) | raptor shows Cloak Field at star in slot 1 (R); display layer only, never saved; points not charged |
| SkillTestCloak | player | — | "on" while the layer is shown (Raptor + switch on), else "off" |

Turn SkillTestCloakEnabled off on ServerScriptService.SkillServer before a public publish.
SkillServer 1.5: the layer counts the Cloak as owned for the loadout and places it once in the first empty slot; nothing is hidden, so bought parts and the SKILLS tiles work as normal.

## Always-run gait + raptor speed (IdleAnimation 1.26 / RaptorModelData 1.13)

| Attribute | On | Value | Meaning |
|---|---|---|---|
| GaitAlwaysRun | dino model (Raptor data, T-Rex StarterCharacter) | true | IdleAnimation shows the run gait at every moving speed (no walk animation); false / missing = 1.25 walk-to-run blend |
| MoveWalkSpeed / MoveRunSpeed | raptor (data) | 41.6 / 78 | 1.3 x the T-Rex's 32 / 60; in play x ArenaSpeedScale 0.65 = 27 / 50.7 (T-Rex 20.8 / 39). Raptor bots use the same values |

## Cloak look: camo plates + turn-on animation (CloakServer 1.1 / CloakFX 1.1)

| Attribute | On | Default | Meaning |
|---|---|---|---|
| CloakLookStyle | script CloakServer | "plates" | "plates" = 4 black hex plates with cyan rims on the spine; "fins" = the 1.0 grey fins |
| CloakLookStyle (1.2) | script CloakServer | "flanks" | 1.2 default: 4 plates flat on each flank (upper half), Plate_1..4 right / 5..8 left; CloakLook "flanks" |
| PlateOrder | Weld PlateHinge | 1..4 | 1.2: the plate's row front to back; CloakFX 1.3 flip timing |
| CloakLook | character | — | now also "plates" ("on" = fins) |
| BaseC0 | Weld PlateHinge (Plate_n_Body_0) | — | the plate's resting C0; CloakFX turns the plate from it |
| CloakFXAnimEnabled | script CloakFX | true | false = the 1.0 instant cloak look (no flip, no dissolve) |
| CloakFXPhase | each dino (this client) | — | "turningOn" (0.56 s) / "on" / "turningOff" (0.35 s) / "off" |
| CloakFXShadowOff | script CloakFX | true | 1.2: cloaked parts cast no shadow on this client; false = shadows as 1.1 |

Turn-on: plates flip front to back (0.06 s apart, 0.12 s each) and show teal rgb(18, 58, 68); body blocks flash neon cyan
for 0.08 s and fade in order of distance from the plates (0.12 - 0.56 s). Turn-off reverses it. Hitboxes and invisible
parts never flash.

## Thrusters boost lean + booster swivel (MechaServer 1.3 / IdleAnimation 1.27 / BoostPose 1.0)

| Attribute | On | Default | Meaning |
|---|---|---|---|
| MechaSwivelHinge | script MechaServer | true | true: each booster hangs on a Weld "BoosterHinge" (the group turns with it); false: the 1.2 fixed build |
| MechaHinge | character | — | "hinge" / "fixed": how the current Mecha_Thrusters was built |
| BaseC0 | Weld BoosterHinge | — | the hinge's rest C0 (booster frame in Torso.Root's frame); clients return to it after a boost |
| BoostLeanEnabled / BoostSwivelEnabled | dino model | true / true | false: no body lean / boosters stay fixed |
| BoostLeanForward / BoostLeanBack / BoostLeanSide | dino model | 10 / 15 / 12 | degrees: chest down (forward boost) / chest up (backward) / bank (sideways; right travel = left side down) |
| BoostSwivelOver | dino model | 160 | degrees the boosters swing up and over for a straight-back boost (100..179) |
| BoostEaseIn / BoostEaseOut | dino model | 0.15 / 0.25 | s: blend in from DashStartedAt, out after DashStartedAt + DashTime |
| BoostDirRate / BoostDirMinSpeed | dino model | 12 / 2 | how fast the travel direction follows the movement (per s); studs/s below which it is held |
| BoostSwivelGap | dino model | 1.15 | x booster width: minimum gap between the two booster axes (they slide apart along the back) |
| BoostLeanBlend | dino model (client) | — | boost weight 0..1 (0.1 steps) |
| BoostDir | dino model (client) | — | travel direction in degrees, atan2(right, forward): 0 forward, 90 right, ±180 back |
| BoostLeanPitch / BoostLeanRoll | dino model (client) | — | applied lean in degrees (+ pitch = chest up, + roll = right side down) |
| BoostSwivel | dino model (client) | — | "none" / "on" / "noHinge" (Mecha_Thrusters without hinges) / "off" (BoostSwivelEnabled false) |
| BoostSwivelAngle / BoostStagger | dino model (client) | — | booster turn in degrees; studs the two boosters are slid apart |

## Raptor parts batch 1 (SkillTree 1.6 / SkillEffects 1.6 / PounceServer 1.6 / BladeServer, AdrenalineServer, EnergyShieldServer 1.0)

| Attribute | On | Default / values | Meaning |
|---|---|---|---|
| BladeLook | character | false / true | Blade Claws bought (SkillEffects); BladeServer shows the sickles |
| BladeLandBonus / BladeTickMul | character | 0 / 0.35; 1 / 0.74 | pounce landing bonus (additive); latch / pin bite interval multiplier |
| BladeBleedDps / BladeBleedTime | character | 0 / 3; 0 / 4 | bleed on pounce hits (stronger of Jaws / Blade) |
| BladePinRefund | character | 0 / 0.5 | share of PounceStaminaCost given back on a pin kill |
| PounceBladeEnabled | script PounceServer | true | false: no Blade numbers in pounces |
| PounceBladeBonus / PounceBladeRefunds | character | — | Blade part of the last landing; pin-kill refunds count |
| StaminaRefundAmount / StaminaRefundAt | character | — | refund stamp read by StaminaServer 1.5 (StaminaRefundCount, StaminaLastEvent "refund") |
| BladeServerEnabled | script BladeServer | true | false: no sickles / flick / slash |
| BladeLookState / BladeFlick | character | "none" / "on" / "noFeet"; "down" / "up" | diagnostics |
| AdrenalineEnabled / Heal / Time / SpeedMul / Cooldown / StunClear | character | false; 0.20 / 0.27; 3; 1.3; 20 / 14.8; star true | Adrenaline settings (only while slotted) |
| AdrenalineStartedAt / Until / ReadyAt | character | — | server state (cooldown from the end) |
| AdrenalineServerResult | character | badArg / dead / disabled / stunned / latched / active / cooldown / ok | last request |
| AdrenalineHealed / AdrenalineEndReason / AdrenalineStunCleared / AdrenalineLook | character | — | diagnostics |
| AdrenalineServerEnabled | script AdrenalineServer | true | off switch |
| EnergyShieldEnabled / Time / Cooldown / SpeedMul | character | false; 1.5 / 2.05 / star 2.77; 16 / 11.8; 0.5 / star 0.68 | Energy Shield settings (only while slotted) |
| EnergyShieldStartedAt / Until / ReadyAt / State | character | — | server state; "on" while blocking |
| EnergyShieldServerResult / Blocks / BlockAt / EndReason / Look | character | — | diagnostics (blocks = LastHitAt stamps while up) |
| EnergyShieldServerEnabled | script EnergyShieldServer | true | off switch |
| MoveSpeedParts | character (client) | "none" / "adrenaline" / "shield" / "adrenaline+shield" | SprintTest 1.6: which part multipliers apply |

Jaws is not for raptors (SkillTree 1.6 notFor Raptor; refunded on load).
BladeServer 1.1: script BladeSizeMul (3; hook size multiplier), BladeOuterSide (true; false = the inner side as 1.0).
SkillServer 1.6: SkillTestCloakEnabled now gives every live mecha part of the active dino at star; player SkillTestParts lists them.

### Looks upgrade (SkillTree 1.7 / AdrenalineServer 1.1 / EnergyShieldServer 1.1 / BladeServer 1.2)

| Attribute | On | Default / values | Meaning |
|---|---|---|---|
| AdrenalineHeal / AdrenalineSpeedMul | character | 0.25 / 0.34 from II; 1.4 | SkillTree 1.7 numbers (were 0.20 / 0.27; 1.3) |
| AdrenalineLookStyle | script AdrenalineServer | "tanks" / "neck" | look style; "neck" = the 1.0 canister |
| AdrenalineLook | character | "none" / "tanks" / "on" (neck) / "noTorso" / "noNeck" | diagnostics |
| AdrenalineLookStep / AdrenalineTanks | character | 0-4; 1 / 1 / 2 / 3 | step the tanks were built from; tank count |
| AdrenalineGlow | Highlight under the character | — | whole boost, destroyed at the end |
| AdrenalineHealPop | BillboardGui under the HumanoidRootPart | "+N" | every 0.5 s while healing, gone after 0.85 s |
| EnergyShieldLookStyle | script EnergyShieldServer | "dome" / "shell" | look style; "shell" = the 1.0 Highlight + chest emitter |
| EnergyShieldLook | character | "none" / "dome" / "on" (shell) / "noTorso" | diagnostics |
| EnergyShieldLookStep | character | 1-4 | step the shoulder emitters were built from |
| EnergyShieldRipples | character | count | blocks that drew a ripple on the dome |
| EnergyShieldDome / EnergyShieldDome2 / EnergyShieldDomeTint / EnergyShieldRipple | workspace parts | — | the dome while up (outside the character: its size stays the same) |
| BladeArmBladesEnabled | script BladeServer | true | false: no forearm blades |
| EnergyShieldLookStyle (1.2) | script EnergyShieldServer | "shell" / "dome" | 1.2 default back to the 1.0 shell |
| EnergyShieldEmitterStyle | script EnergyShieldServer | "shoulders" / "chest" | emitter look (1.2) |
| EnergyShieldShellRefreshes | character | count | shell rebuilt to stay the newest Highlight while up (1.2) |
| AdrenalineTankState | character | "full" / "draining" / "refilling" | tank fluid (AdrenalineServer 1.2; star ring removed) |
| AdrenalineTankFullAt | character | server time / 0 | when the tanks will be full again |
| DashTime / DashSpeedMul (thrusters) | character | 1.37 / 1.85 s from III; 2 | SkillTree 1.8 / SkillEffects 1.7 (were 1.0 / 1.35; 1.75) |
| MechaAirUpEnabled / MechaAirUpHeight / MechaAirUpTime | script MechaButtons | true; 30; 0.6 | straight-up boost in the air with no move input (1.6) |
| MechaBoostMode / MechaAirUpCount | character (client) | "ground" / "air" / "up"; count | which boost the last press gave |
| MechaAirUpPhase | character (client) | "rise" / "hover" / "done" | straight-up boost: rising, holding the height until DashTime ends, ended |
| BladeLookStep / BladeArmBlades / BladeTrails | character | 0-4; 0 / 2; "off" / "on" | diagnostics (trails only at star) |

## Skills per dino (SkillServer 1.2 / SkillScreen 1.2)

| Attribute | On | Default | Meaning |
|---|---|---|---|
| SkillPerDinoEnabled | script SkillServer | true | each dino (character Species) has its own XP, level, steps and loadout; false = one shared record "All" |
| SkillDino | player | — | diagnostic: the dino whose record the Skill* player attributes show now |
| SkillScreenDinoTitleEnabled | script SkillScreen | true | the SKILLS screen title shows the dino name (T-REX / RAPTOR); false = "SKILLS" |
| SkillScreenTitle | character (owner client) | — | diagnostic: the title text shown |

Save: DataStore "MDA_Skills_v2", key "u" .. UserId, value {v = 2, dinos = {[dino] = {xp, steps, loadout}}}. The 1.1 store
"MDA_Skills_v1" (one shared build) is no longer used and is kept as it was (Kepu: reset all).

## Ability bar (AbilityBar 1.0, PC)

| Attribute | On | Default | Meaning |
|---|---|---|---|
| AbilityBarEnabled | script AbilityBar | true | false = no bar (AbilityBarState "off") |
| AbilityBarVersion | character (owner client) | — | "1.0" |
| AbilityBarState | character (owner client) | — | "on" / "touch" (touch device, no bar) / "off" / "skills" (1.1: hidden while the SKILLS screen is open) |
| AbilityBarHideOnSkills | script AbilityBar | true | 1.1: hide the bar while SkillScreenOpen is true |
| AbilityBarTiles | character (owner client) | — | key:name list, e.g. "R:DASH,C:+,F:POUNCE,Space:LEAP" |
| AbilityBar_<Tile> | character (owner client) | — | Slot_1 / Slot_2 / Pounce / Leap / Bite / Ram: "empty" / "off" / "active" / "cooling" / "ready" / "stunned"; Ram without a tile "hidden" |

Reads only: SkillSlot1 / SkillSlot2 (player), DashEnabled, DashCharges, DashChargesLeft, DashNextChargeAt, DashRecharge,
MechaDashLocal, BitePredictedAt / PouncePredictedAt / JumpPredictedAt / RamPredictedAt + BiteCooldown / PounceCooldown /
JumpCooldown / RamCooldown, PounceTestState / JumpTestState / RamTestState, StunnedUntil, RamLatchGate, Species, the
moves' Enabled attributes. Layout and the state map: docs/plans/ABILITY_BAR_v1.0.md.

## Air pounce (PounceTest 1.4 / MechaButtons 1.3)

| Attribute | On | Default | Meaning |
|---|---|---|---|
| PounceAirEnabled | character | true | F / X / touch Pounce also works in the air, once per time in the air (any launch uses it; back after landing) |
| PounceLaunchFrom | character (owner client) | — | diagnostic: "ground" / "air" for the last launch |
| PounceInputResult "airUsed" | character (owner client) | — | diagnostic: a second press in the same air time |
| MechaBoostPounceEnds | script MechaButtons | true | a Thrusters boost ends when a pounce starts (wind-up / lunge); false = 1.2 behaviour |
| MechaBoostEnd | character (owner client) | — | diagnostic: "pounce" when a pounce ended the boost |

The lunge is the ground one (PounceUpSpeed up + PounceDistance / flight time forward, 140 studs/s at RaptorScale 2) from
wherever the raptor is; gravity brings it down. Launched far above a target, it carries you past it (Play: from 66 studs
up and 23 studs behind, landed 105 studs beyond).

## Pounce claim scale (PounceServer 1.4)

| Attribute | On | Default | Meaning |
|---|---|---|---|
| PounceScaleClaimEnabled | script PounceServer | true | "far" limit = 24 × the raptor's Model:GetScale() and offset margin = 8 × the same (never below × 1); false = 24 / 8 as in 1.3 |
| PounceServerVersion | script PounceServer | — | "1.4" |
| PounceClaimTolerance | raptor | — | diagnostic: studs the last claim was checked against (48 at RaptorScale 2) |

Cause: RaptorScale 1.0 doubled the raptor and its lunge (140 studs/s) but not the claim limit. Play-measured with a target
running 33.8 studs/s: 1.3 rejected "far" at 24.1 (from behind, Tail5) and 26.8 (head-on, Head) → PounceTest let go
("rejected"); 1.4 accepted 22.7 and 26.6 and held the pin.

## T-Rex step rate (TRexModelData 1.23)

| Attribute (StarterCharacter, T-Rex) | Value | Meaning |
|---|---|---|
| WalkStrideStretch | 2 (was default 1) | walk: ground covered per gait cycle x2 = half the steps; planted feet glide 50% of the speed |
| RunStrideStretch | 2 (was default 1) | run: same |
| CreepStrideStretch | default 1 | unchanged |

Step rate = ground speed / stride (distance-driven, WalkPose 3.3). Play-measured at run 39 studs/s: stretch 1 = 17.7 studs per
cycle, 2.17 cycles/s; stretch 2 = 33.5 studs per cycle, 1.17 cycles/s. The T-Rex bot clones StarterCharacter, so it matches.

## Bigger raptors (RaptorScale 1.0)

| Attribute | On | Default | Meaning |
|---|---|---|---|
| RaptorScaleEnabled | script RaptorScale | true | false = new raptors keep scale 1 (already scaled ones stay) |
| RaptorScale | script RaptorScale | 2 | size factor for every raptor (player and bot) |
| RaptorScaleVersion | script RaptorScale | "1.0" | diagnostic |
| RaptorScaleCount | script RaptorScale | 0 | diagnostic: models scaled since start |
| RaptorScaleApplied | raptor model | — | diagnostic: factor applied (set once; blocks a second scale) |
| RaptorScaleLift | raptor model | — | diagnostic: studs lifted to stand on the ground (0.1 steps) |

Multiplied by the factor: the GrowthCurve distance keys the raptor has (BiteReachBack, BiteLungeDist, PounceDistance,
PounceReach, PounceLatchStandoff, EatRange, EatHeight, CameraStartZoom, ShoulderCamDistance; missing keys use GrowthServer's
FALLBACK, keys with neither are left alone). Health, speeds and damage are unchanged.

## Arena scope (ArenaScope 1.3)
- Expects `RaptorScale` on. Script `ArenaScope` `ArenaScope_BotFight` = "off" (BotServer `BotFightEnabled` false) /
  "mismatch" (counted in `ArenaScopeMismatches`).

## Arena scope (ArenaScope 1.6)
- Also expects `CloakServer` (ServerScriptService) and `CloakFX` (StarterPlayer.StarterPlayerScripts) on:
  `ArenaScope_CloakServer`, `ArenaScope_CloakFX` = "on" / "mismatch" / "missing".

## Growth (GrowthCurve 1.0 — maths only; GrowthServer applies it)
Plan: docs/plans/GROWTH_v1.0.md (ADR-001). GrowthCurve has no attributes of its own; these are the character attributes it
scales from the adult values (GrowthServer stores the adult value as `GrowthBase_<name>` and writes the scaled one):
| Group | Attributes | Multiplier |
|---|---|---|
| Speed | MoveWalkSpeed, MoveRunSpeed, MoveCreepSpeed | stage 0.80 / 0.87 / 0.93 / 1.00 (0.1 steps) |
| Strength | BiteDamage, PounceLandDamage, PounceTickDamage (and max health) | 0.4 + 0.6 × (level − 1) / 19 (whole numbers) |
| Distance | ~~BiteRange~~ (1.1: not scaled), BiteReachBack, BiteLungeDist, PounceDistance, PounceReach, PounceLatchStandoff, EatRange, EatHeight, CameraStartZoom, ShoulderCamDistance | stage size 0.4 / 0.6 / 0.8 / 1.0 (0.01 steps) |

GrowthCurve 1.1: BiteRange (the hit radius around the snout line, i.e. the bite's forgiveness) keeps the species value at
every stage. Measured: a Hatchling raptor's radius had become 1.2 studs; auto-aim chose the lying T-Rex bot but its Torso
was 3.6 studs from the mouth (beyond 1.2 + BiteAimSlack 2), so both bites missed. With 3 both hit.

## Growth (GrowthServer 1.0, DINO-7)
Plan: docs/plans/GROWTH_v1.0.md (ADR-001). Records live for the server session only (DataStore saving = DINO-10).
| Attribute (GrowthServer script) | Default | Meaning |
|---|---|---|
| GrowthEnabled | true | false: every character gets its adult values back (scale 1, attributes, max health), no XP; true again: re-applied |
| XpPerFood | 1 | XP per food point eaten (SurvivalFoodEaten increase) |
| XpPerWater | 0.5 | XP per water point drunk (SurvivalWaterDrunk increase) |
| XpPerDamage | 1 | XP per damage point (BiteHitDamage / PounceHitDamage) × size ratio |
| KillXpFraction | 0.5 | Kill XP = target max health (DummyMaxHealth, else Humanoid.MaxHealth) × this × size ratio |

Size ratio = target body length / own body length, clamped 1–10 (GrowthBodyLength, else the largest extent). A T-Rex bot
(40.13) bitten by a Hatchling raptor (5.09) = ×7.88.
Character attributes: `GrowthLevel`, `GrowthStage` (1–4), `GrowthStageName`, `GrowthXP`, `GrowthXPNext`, `GrowthSkillPoints`
(level − 1, banked for the skill tree), `GrowthScale`, `GrowthLevelUpAt`, `GrowthStageUpAt`, `GrowthBodyLength`,
`GrowthState` (waiting / ready / disabled), `GrowthLastXp` ("eat +n" / "drink" / "bite" / "pounce" / "kill"), `GrowthXpTotal`,
`GrowthApplied`, `GrowthBase_<key>`, `GrowthBaseMaxHealth`, `GrowthBaseLength`. Player: `GrowthSaveState` ("session"),
`GrowthDeathDrop` ("Lv a -> Lv b"), `GrowthDeathDropAt`. Script: `GrowthServerVersion`, `GrowthKillsCounted`.
Verified in Play:
- T-Rex spawn: Lv1 Hatchling, scale 0.4, 80 / 80 HP, bite 10, run 48 (place run 60 × 0.8), zoom 14, eat range 3.2, length 16.05.
- +60 food → Lv4 (0 / 30); +70 water XP → Lv6 Juvenile, scale 0.6, run 52.2, bite 14, 112 HP; client re-fit correct.
- T-Rex: 3 real bites + a kill on a stunned raptor bot → +79 XP (damage 49 + kill 30), GrowthKillsCounted 1.
- Switch to Raptor: own record, Lv1, scale 0.4, 24 HP, length 5.09. 2 real bites on the lying T-Rex bot, 3 damage each →
  +47.3 XP (6 × 7.88) → Lv3 (12.3 / 25).
- Death at Lv7 Juvenile (7.3 XP) → respawn Lv2 Hatchling, 7.3 XP kept, scale 0.6 → 0.4, species kept.
- Raptor at 0.4 walks 25 studs/s (WalkSpeed 24), lowest foot 0.00–0.07 studs above the ground under it.
- GrowthEnabled false → scale 1, 60 / 60 HP, run 52, bite 8, eat range 8, zoom 16, GrowthState disabled; 10 food + 10 water
  while off = no XP, and none credited after true again; +4 food after that → +4 XP.

## Growth bar (GrowthBar 1.0, DINO-8)
No settings. Position `UDim2.new(0.5, 0, 1, -198)` instead of the plan's −176: SurvivalBars draws its "[E] Hold to eat /
drink" hint 22 px above its holder (−192 … −174), so −176 would cover it. Diagnostics (owner client): character
`GrowthBarState` (shown / hidden), `GrowthBarMessage` ("title | line"), `GrowthBarMessageAt`, `GrowthBarCompact`,
`GrowthBarVersion`; player `GrowthBarDropShownAt`.
Verified in Play (1676 × 736 viewport): bar 436–480 px, hint row 486–504, SurvivalBars 508–552 (6 px clear); +16 food →
"Level 2 | +1 skill point"; +109 → "You grew into a juvenile! | Bigger body · 112 max health · bite 14" (stage message
replaces the level one); death at Lv6 → "Dropped to Lv 1 · hatchling | Lv 6 -> Lv 1"; holder forced to 260 px at
"LV 15 · SUB-ADULT" / "249 / 250 XP" / "14 skill pts" → compact, 8 px between title and value, chip inside the holder;
Lv20 → "MAX", full bar; GrowthEnabled false → hidden, true → shown again.

## Re-fit on scale (IdleAnimation 1.24 / ShoulderCam 1.1 / CameraZoom 1.1, DINO-6)
Why: `Model:ScaleTo` on the server shrinks parts, but the client animator kept full-size joint rest frames, so a scaled dino
came apart (0.5 scale: client Neck C0 6.3 vs server 3.15, extents 32 instead of 20). Now each client re-fits when
`Model:GetScale()` changes. No settings. Diagnostics: `IdleRefitCount`, `IdleRefitScale`, `IdleAnimationVersion` (every client,
model attributes); `ShoulderCamScale`, `ShoulderCamVersion`, `CameraZoomApplied`, `CameraZoomVersion` (owner client).
Verified in Play (server ScaleTo 0.5 → 0.4 → 0.6 → 0.8 → 1.0 → 0.4): client Neck C0 equals the server's at 0.4 (2.52, 1.04),
extents 16.1 studs long (0.4 × 40.1), feet stay on the ground while walking at 0.4 (lowest foot −0.08 … 0.00 studs).

## Turning (TurnPose)
| Attribute | Value | Meaning |
|---|---|---|
| TurnHeadEnabled | true | Head leans into turns while moving |
| TurnHeadMax | 20 | Most head yaw into a turn (°) |
| TurnHeadGain | 0.06 | Head yaw (°) per °/s of turning |
| TurnHeadRoll | 0.4 | Head tilt into the turn, as a share of the yaw |
| TurnHeadSmooth | 8 | How fast the turn rate is followed (per second) |

Diagnostics: `TurnRate` (°/s, positive = left), `TurnHead` (°).

## Heavy turning (TurnLimit 1.0) and head lead (HeadLeadPose 1.0)
The body turns toward the move input at most `TurnLimitRate` °/s (Humanoid.AutoRotate is off while this runs) and
moves where the body faces, so sharp turns swing wide (radius = speed / turn rate: walk 20 ≈ 6.4 studs, run 44 ≈ 14 studs).
The neck and head turn toward the input direction first (the turn still to go, clamped), moving or standing;
the lead fades out during the roar and the bite.

| Attribute | Value | Meaning |
|---|---|---|
| TurnLimitEnabled | true | false = Roblox's own turning (AutoRotate) again |
| TurnLimitRate | 180 | Most body turn (°/s); 180 = a 90° turn in 0.5 s |
| HeadLeadEnabled | true | Head turns into the turn before the body |
| HeadLeadMax | 45 | Most neck + head lead (°) |
| HeadLeadSmooth | 10 | How fast the head follows (per second) |
| HeadLeadNeckShare | 0.45 | Share of the lead on the neck (rest on the head) |

Diagnostics, owner client: `TurnLimitState` (disabled/noControls/dead/holding/turning/aligned), `TurnInputSource`
(inputAction/controlModule/none), `TurnBodyYaw`, `TurnTargetYaw`, `TurnErrorLocal` (° still to turn, positive = left),
`TurnErrorSent`, `TurnRemote` (ok/missing). Server (replicated): `TurnError`, `TurnErrorLastResult`
(ok/badArg/rateLimited/dead). Every client: `HeadLead` (°), `HeadLeadSource` (local/server/none),
`HeadLeadState` (off/none/leading/suppressed).

## Hitboxes (DinoHitboxes) and bitable dinos
Every dino gets a `Hitboxes` folder: one box per body part, welded to the part so it follows the animation.
Red (blocks, CanCollide): Torso, Neck, Head, Tail1-5. Blue (bite-only): Jaw, legs, feet, arms. Head and Jaw
boxes end at the middle of the mouth, so only the front half of the jaws can sink into things.
Press **H** in Play to show/hide them (HumanoidRootPart shown in yellow).

| Attribute (on a display dino) | Value | Meaning |
|---|---|---|
| Bitable | true | Can be bitten (only its hitboxes count) |
| DummyMaxHealth | 200 | Health; DummyHealth / DummyState (ready/ko) / DummyKOs are runtime |
| DisplayName | Display T-Rex | Name over its health bar |

## Diagnostics (set at runtime, client-side)
`IdleState`, `IdleJointCount`, `IdleLookState`, `MoveState` (idle/walking/running/creeping/crouched), `MoveSpeed`, `WalkBlend`,
`GaitBlend`, `WalkState`, `RigLegLength`, `RigHeelX`, `RigToeX`, `RigFootToe`, `RigAnkleHeight`, `RoarState`,
`Roaring`, `Sprinting`, `MoveSpeedSource` (roar/run/creep/walk), `CreepBlend`, `CreepInput`, `CreepRequested`,
`RoarFXCount`, `RoarRingsShot`, `RoarSoundLoaded`, `CameraZoomState` (zooming/set/timeout). Server: `RoarStartedAt`, `RoarCount`,
`RoarLastResult`, `Creeping`, `CreepLastResult` (on/off/disabled/dead/badArg).

## Raptor parts batch 2 (SkillTree 1.9 / SkillEffects 1.8 / ScentServer 1.0 / ScentFX 1.0 / ScreechServer 1.0)

| Attribute | On | Default / values | Meaning |
|---|---|---|---|
| ScentEnabled / Radius / Memory / Time / Cooldown / Fresh / Blood | character | false; 60 / 81; 8 / 10.8; 6; 16; III; star | Scent Sense settings (only while slotted) |
| ScentStartedAt / Until / ReadyAt / State / EndReason / ServerResult / Count | character | — | ScentServer state and diagnostics |
| ScentServerEnabled | script ScentServer | true | off switch |
| ScentFXEnabled | script ScentFX (client) | true | off switch for the drawing |
| ScentFXVersion / State / Prints / Tracked / BloodPrints / Pulses | character (client) | — | ScentFX diagnostics |
| ScreechEnabled / Range / Flinch / Cooldown / Jam | character | false; 50 / 67.5; 0.5; 14 / 10.3; star | Raptor Screech settings (only while slotted) |
| ScreechStartedAt / ReadyAt / ServerResult / Count / LastRange / LastHit / LastEnd | character (shooter) | — | ScreechServer state and diagnostics |
| ScreechHitAt / HitBy / HitCount | character or bot (target) | — | a screech hit (CloakServer 1.4 ends the cloak) |
| ScreechSlowUntil | character (T-Rex target) | server time | SprintTest 1.7 halves speed until then |
| PartsJammedAt | character (target, star) | server time | ends Adrenaline, Shield and a boost ("jammed") |
| ScreechServerEnabled / ScreechRequests / Hits / Misses | script ScreechServer | true; counts | off switch and counters |
| MechaScreechAim / MechaScreechHeld / MechaScreechFired | character (client) | "idle" / "aiming"; studs; count | hold-to-aim diagnostics |

Dart Launcher and Pack Beacon stay in the tree data with OWNER "none" (shown to nobody).

## Shock Dart + loadout picker (SkillTree 1.10 / ScreechServer 1.1 / MechaButtons 1.9 / SkillScreen 1.4)

Raptor Screech is shown as **Shock Dart**; its path id and every Screech* attribute keep the old name.

| Attribute | On | Default / values | Meaning |
|---|---|---|---|
| ScreechRange | character | 100 (I) / 135 (II+) | was 50 / 67.5 |
| SkillScreenSlotPickerEnabled | script SkillScreen | true | tap a slot then a part (picker row); false = the 1.3 tap-to-cycle |
| SkillScreenPickSlot | character (owner client) | 0 / 1-4 | diagnostic: the slot being filled (0 = none) |
| SkillScreenLastPress | character (owner client) | "pick:n", "slot:n:<id>" / "slot:n:empty" | 1.4 adds the picker presses |

Instances: SkillScreen.Root.Body.LoadoutPicker.Chips.Chip_<id> / Chip_empty; Root.Body.LoadoutDim. Dart parts in workspace:
ScreechBolt (body), ScreechDartTip, ScreechDartTip.ScreechDartGlow.

## Shock Cannon (SkillTree 1.11 / ScreechServer 1.2 / MechaButtons 1.10)

| Attribute | On | Default / values | Meaning |
|---|---|---|---|
| ScreechShockCannonEnabled | script ScreechServer | true | Shock Cannon mode; false = the 1.1 Shock Dart (held range, dart, T-Rex slow) |
| ScreechFlinch | character | 1.1 (I) / 1.5 (star) | stun length on a hit (any dino) |
| ScreechFullRange | character | true while Shock Cannon mode is on | MechaButtons draws the full aim line and fires the full range |
| ScreechCannon | character | "on" / "none" / "noTorso" | the shoulder cannon model state |
| ScreechCannonReady | character | true / false | MuzzleGlow bright (ready) / dim (recharging) |
| ScreechStunTime | target character or bot | seconds | stun actually applied (after Thick Hide) |

Instances: character Mecha_ShockCannon (Pod with Attachment ShockMuzzle, Barrel, Coil_1, Coil_2, MuzzleRing, MuzzleGlow);
workspace ShockBall (+ ShockBallShell, Arc_1-5 Beams), ShockMuzzleFlash, ScreechBurst (cyan); target root ShockStunSparks,
ShockStunLight while stunned.

## Shock Mine (SkillTree 1.12 / SkillEffects 1.9 / MineServer 1.0 / SprintTest 1.8 / CloakServer 1.5)

Grapple Hook is scrapped (shown to nobody). The "traps" path is the raptor's Shock Mine.

| Attribute | On | Default / values | Meaning |
|---|---|---|---|
| MineEnabled / Damage / Slow / SlowTime / Cooldown / Max / Jam | character | false; 15; 0.5; 2; 12 / 8.8; 1 / 2; star | Shock Mine settings (only while slotted) |
| MineReadyAt / StartedAt / ServerResult / Count / Out / LastEnd / LastHit / Hits | character (owner) | — | MineServer state and diagnostics; LastEnd "hit" / "expired" / "replaced" / "removed" |
| MineSlowUntil / MineSlowMul | target character or bot | server time; 0.5 | speed multiplier until then (SprintTest for players, MineServer for bots) |
| MineHitBy / MineHitCount | target | — | a mine hit |
| MineSlowed | bot | true / false | MineServer is scaling the bot's WalkSpeed |
| MineServerEnabled / MineRequests / MineThrown / MineHits | script MineServer | true; counts | off switch and counters |
| MineOwner / MineState | ShockMine model | owner name; "flying" / "arming" / "armed" | each mine |

Instances: workspace ShockMine (Base, Ring, Mast, Light, TriggerRing), MineBurst.

### Blast + launch (SkillTree 1.13 / SkillEffects 1.10 / MineServer 1.1)
| Attribute | On | Default / values | Meaning |
|---|---|---|---|
| MineLaunch / MineDaze | character | 25 studs; 1 s (0 when off) | how far a hit dino is thrown and how long it lies dazed |
| MineLaunchEnabled | script MineServer | true | false = the 1.0 slow instead of the throw |
| MineSoundId | script MineServer | rbxassetid://138132512434499 | blast sound ("" = silent) |
| MineLaunchResult | bot | "tossed" / "stunOnly" | thrown, or only dazed (already anchored or busy) |
| StunTossFrom / StunTossDistance / StunTossAt | target player | mine position; 25; server time | the existing StunClient toss, set by MineServer |

Instances on the hit dino's root while thrown + dazed: MineZapSparks, MineZapLight, MineZapArc_1-4 (+ attachments),
MineDamagePop (BillboardGui, 1 s); workspace MineZapSound (4 s).
MineServer 1.2: a player whose Energy Shield is up is not thrown, dazed or jammed (pop "BLOCKED"); target diagnostic MineBlockedAt (server time).
MineServer 1.3 test hook: ServerScriptService.MineServer.MineTestDrop (BindableFunction, server only) :Invoke(ownerModel, groundPos, {dmg, launch, daze, jam}); script diagnostic MineTestDrops.

## Shock Cannon heavy shot (SkillTree 1.14 / SkillEffects 1.11 / ScreechServer 1.3)
| Attribute | On | Default / values | Meaning |
|---|---|---|---|
| ScreechDamage | character | 0; 30 at star | damage the cannon's hit deals (stun stays ScreechFlinch 1.1; ScreechJam is false at every step) |

Instance: ScreechDamagePop (BillboardGui on the hit dino's root, 1 s). Decoy Hologram is hidden from every dino (OWNER "none").
SkillTree 1.15: Grapple Hook, Dart Launcher, Pack Beacon and Decoy Hologram no longer exist (no SkillPath_grapple / _dart / _beacon / _decoy attributes).

## Modes (ModeRules 1.0, Main Menu v1.0)
| Attribute | On | Default / values | Meaning |
|---|---|---|---|
| ModeTestArena | Workspace | nil (off) | Studio only: true makes ModeRules.currentMode() return "arena" (teleports and the Arena place id do not exist in a Studio test); ignored in live servers |

ModeRules: "arena" when the server's PlaceId is 75433819286625 (or the Studio test switch), else "sandbox". canAffect: non-player targets always; players in the menu never; bots / test hooks on players always; player on player only in "arena".

PlaceGate 1.0 (ServerScriptService.PlaceGate, script attributes):
| Attribute | Default / values | Meaning |
|---|---|---|
| PlaceGateEnabled | true | false = BotServer turned on in both places (read at start) |
| PlaceMode | "sandbox" / "arena" | ModeRules.currentMode() at start |
| PlaceGateState | "sandboxBotsOn" / "arenaNoBots" / "noBotServer" / "off" | what the gate did |
| PlaceGateRemoved | 0.. | arena: non-player bot / dummy / bitable models removed |
| PlaceGateVersion | "1.0" | |

BotServer.Enabled is now false in the place file and BotServer.meta.json; PlaceGate starts it.

ModeServer 1.0 (ServerScriptService.ModeServer):
| Attribute | On | Default / values | Meaning |
|---|---|---|---|
| ModeServerEnabled | script | true | false = no menu state, no pad, today's spawn (read at start) |
| ModeServerState | script | "on" / "off" | |
| ModeServerMode | script | "sandbox" / "arena" | ModeRules.currentMode() at start |
| ModeServerVersion | script | "1.0" | |
| DinoMode | player | "sandbox" / "arena" | this server's mode |
| InMenu | player | true on join | in the main menu: parked on MenuLobbyPad, nobody can affect them (ModeRules) |
| ModeLastResult | player | "ok" / "badArg" / "busy" / "saving" / "teleporting" / "teleportFailed" / "studio" / "noArenaPlace" | last DinoModeRequest result |
| ModeLastAt | player | server time | set last; clients react to it |
| ModeParkSlot | player | 0 / 1.. | parking slot on the pad (0 = not parked) |

RemoteEvent ReplicatedStorage.DinoModeRequest:FireServer("play" / "sandbox" / "arena" / "menu"). Part Workspace.MenuLobbyPad (invisible, anchored, 400 x 2 x 400, 600 studs above the SpawnLocation).

MineServer 1.4 / ScreechServer 1.4 (ModeRules check, MDA-88):
| Attribute | On | Default / values | Meaning |
|---|---|---|---|
| MineModeRulesEnabled / ScreechModeRulesEnabled | script | true | false = v1.3 (no mode check), read on every check |
| MineMode / ScreechMode | script | "sandbox" / "arena" | ModeRules.currentMode() at start |
| MineModeBlocks / ScreechModeBlocks | script | 0.. | targets ignored by the mode check |
| ModeBlockedAt | target character | server time | a mine / bolt ignored this target (once per mine / bolt) |
| ModeBlockedTarget | owner / shooter character | name | the last target the mode check protected from you |

ArenaPvP 1.0 (ServerScriptService.ArenaPvP, MDA-89):
| Attribute | On | Default / values | Meaning |
|---|---|---|---|
| ArenaPvPEnabled | script | true | false = no player is bridged (read at start) |
| ArenaPvPState | script | "arena" / "sandbox" / "off" | |
| ArenaPvPHits / ArenaPvPBlocked | script | 0.. | DummyHealth drops that hurt / that the shield blocked |
| ArenaPvPVersion | script | "1.0" | |
| ArenaPvPBridged | character | true | DummyHealth is bridged to the Humanoid |
| ArenaPvPLastDelta | character | number | last damage passed to TakeDamage |
| Bitable / DummyHealth / DummyMaxHealth | character (Arena) | | set by ArenaPvP: Bitable false while InMenu |
| ArenaPvPTestTarget | test model | true | the ArenaPvPTest "target" T-Rex (PlaceGate keeps it) |

BindableFunction ArenaPvP.ArenaPvPTest (server only): Invoke("hit", character, dmg) / Invoke("target", nearCharacter).

MainMenu 1.0 (StarterPlayerScripts.MainMenu, MDA-90; LocalPlayer attributes set by this client):
| Attribute | On | Default / values | Meaning |
|---|---|---|---|
| MainMenuEnabled | script | true | false = no menu (read at start) |
| MainMenuVersion | player (local) | "1.0" | |
| MainMenuOpen | player (local) | true / false | the menu is showing (follows InMenu) |
| MainMenuView | player (local) | "plain" / "mech" | preview view |
| MainMenuPickSlot | player (local) | 0 / 1..4 | slot whose picker row is open |
| MainMenuLastPress | player (local) | "flip" / "prev" / "next" / "slot:n" / "part:n:id" / "sandbox" / "arena" | last press |
| MainMenuToast | player (local) | text / "" | toast shown |
| MainMenuPreviewParts | player (local) | number | visible parts in the preview copy |

ArenaStatus 1.2: script attribute ArenaMenuButtonEnabled (default true; false = the 1.1 species pill); ArenaStatusLastPick "menu". PC key M opens the menu.
ArenaScope 1.10: ArenaScope_PlaceGate / _ModeServer / _ArenaPvP / _MainMenu / _ModeRules, ArenaScopeGateState.

EggLoader 1.0 (ReplicatedFirst.EggLoader, MDA-93; LocalPlayer attributes set by this client):
| Attribute | On | Default / values | Meaning |
|---|---|---|---|
| EggLoaderEnabled | script | true | false = Roblox's default loading screen (read at start) |
| EggLoaderVersion | player (local) | "1.0" | |
| EggLoaderState | player (local) | "loading" / "hatching" / "hatched" / "fading" / "done" / "travel" / "off" | |
| EggLoaderProgress | player (local) | 0..1 | gauge value |
| EggLoaderCracks | player (local) | 0..5 | cracks shown |
| EggLoaderLoadReason | player (local) | "loaded" / "timeout" | why it hatched |
| EggLoaderShownFor | player (local) | s | time on screen at the hatch |
| EggLoaderTrip | player (local) | "" / "Arena" / "Sandbox" | trip caption in use |
| EggLoaderTarget | EggLoader ScreenGui | "Arena" / "Sandbox" | read on arrival from GetArrivingTeleportGui |

BindableFunctions under EggLoader: Show(target) -> ScreenGui, Hide(), Replay().
MainMenu 1.1: script attribute MainMenuTravelLoaderEnabled (default true); player (local) MainMenuTravelLoader "shown" / "hidden" / "none".
ArenaScope 1.11: ArenaScope_EggLoader.

## Lab (Lab 1.0 / LabPreviewServer 1.0 / MainMenu 1.2, MDA-96..99)
Part preview hooks (script attributes, read on every Invoke; default true; false = BuildPreview returns nil and the card shows "?"):
AdrenalineServerPreviewEnabled (AdrenalineServer 1.4), ScreechServerPreviewEnabled (ScreechServer 1.5), EnergyShieldServerPreviewEnabled (EnergyShieldServer 1.4), CloakServerPreviewEnabled (CloakServer 1.6), BladeServerPreviewEnabled (BladeServer 1.3), MechaServerPreviewEnabled (MechaServer 1.4), MineServerPreviewEnabled (MineServer 1.5). Each script has a child BindableFunction BuildPreview (server only): Invoke(dinoModel) -> the Mecha_* model built on it (MineServer: Invoke() -> a mine model).

LabPreviewServer 1.0 (ServerScriptService.LabPreviewServer, script attributes):
| Attribute | Default / values | Meaning |
|---|---|---|
| LabPreviewServerEnabled | true | false = no previews (read at start) |
| LabPreviewServerVersion | "1.0" | |
| LabPreviewState | "building" / "ready" / "off" / "noTemplate" | |
| LabPreviewCount | 0..8 | models in ReplicatedStorage.LabPreviews |
| LabPreviewMissing | comma list / "" | parts whose preview failed |

Folder ReplicatedStorage.LabPreviews: one Model per path id (adrenaline, screech, shield, cloak, blade, thrusters, traps, scent) with attributes PathId (string) and LabPreviewSize (Vector3, bounding box).

Lab 1.0 (StarterPlayerScripts.Lab; LocalPlayer attributes set by this client unless noted):
| Attribute | On | Default / values | Meaning |
|---|---|---|---|
| LabEnabled | script | true | false = no Lab and no SKILLS button (read at start) |
| LabVersion | player (local) | "1.0" | |
| LabOpen | player (local) | "closed" / "full" / "compact" | |
| LabTab | player (local) | "parts" / "stats" | |
| LabSelected | player (local) | path id / "" | card shown in the detail panel |
| LabSlotSel | player (local) | 0 / 1..4 | selected slot (0 = none) |
| LabLastPress | player (local) | "tab:parts" / "tab:stats" / "card:<id>" / "slot:n" / "buy:<id>" / "equip:<id>:<n>" / "full" (EQUIP with all slots full) / "unequip:<id>" / "close" / "skills" / "key:K" | last press |
| LabToast | player (local) | text | last toast ("Slots full · tap a slot to replace", ...) |
| LabCards | player (local) | number | cards drawn |
| LabModels | player (local) | number | card models drawn at the last full card draw |
| SkillScreenOpen | character | true while the compact Lab is open | read by AbilityBar 1.1 (hides its bar) |

BindableFunctions under Lab: Open("full" / "compact"), Close(). ScreenGuis: "Lab" (DisplayOrder 45), "LabButton" (DisplayOrder 6, the SKILLS pill: hidden while InMenu and while the compact Lab is open). PC key K toggles the compact Lab while InMenu ~= true.
MainMenu 1.2: script attribute MainMenuLabEnabled (default true; false = the 1.1 picker); MainMenuLastPress "lab".
ArenaScope 1.12: ArenaScope_Lab, ArenaScope_LabPreviewServer (ArenaScope_SkillScreen no longer reported).

### Lab 1.1 / 1.2, MainMenu 1.3, EggLoader 1.1, ModeServer 1.1 (dedicated menu, Kepu 2026-10-29)
| Attribute | On | Default / values | Meaning |
|---|---|---|---|
| LabBarClearEnabled | Lab script | true | false = the 1.0 bar height (may sit under the Roblox buttons) |
| LabBarH | player (local) | px | full Lab top bar height |
| LabSplitTabsEnabled | Lab script | true | false = 1.1 tabs (every mech part on MECH PARTS); read at start |
| LabPassiveCards | player (local) | 0.. | always-on part cards on the STATS tab |
| LabSlotShowsPartEnabled | Lab script | true | Lab 1.3: a slot tap also shows that slot's part on the right; false = 1.2; read at start |
| MainMenuHangarEnabled | MainMenu script | true | false = 1.2 see-through menu; read at start |
| MainMenuHangarParts | player (local) | number | parts in the hangar room |
| MainMenuPlayLoaderEnabled | MainMenu script | true | false = no egg after SANDBOX / ARENA |
| MainMenuMechFirstEnabled | MainMenu script | true | MainMenu 1.4: open in the mech view; false = plain first; read at start |
| MainMenuHintTopEnabled | MainMenu script | true | MainMenu 1.4: stage hint above the dino (hangar on); false = 1.3 bottom hint |
| MainMenuPlayLoader | player (local) | "shown" / "hidden" / "none" | play egg state |
| EggLoaderSplashEnabled | EggLoader script | true | false = the 1.0 egg on join; read at start |
| EggLoaderMode | player (local) | "splash" / "join" / "play" / "arrive" / "travel" | current screen kind |
| EggLoaderState | player (local) | adds "splash" | |
| ModeTripPlayEnabled | ModeServer script | true | false = 1.0 (menu on every join, no teleport data); read at start |
| ModeArrivedPlay | player | true / false | the menu was skipped for a trip arrival |

BindableFunction ReplicatedFirst.EggLoader.Play(target "Sandbox" / "Arena"). ScreenGui "MainMenuHangar" (DisplayOrder 39). Teleport data on hops: {mdaPlay = true, mdaFrom = "sandbox" / "arena"}.

### Scent mask, long claws (ScentServer 1.1, BladeServer 1.4, LabPreviewServer 1.1)
| Attribute | On | Default / values | Meaning |
|---|---|---|---|
| ScentMaskEnabled | ScentServer script | true | false = no mask |
| ScentServerPreviewEnabled | ScentServer script | true | false = BuildPreview returns nil (Lab card falls back to the 1.0 sensor) |
| ScentMaskState | character | "none" / "on" / "noHead" | mask state |
| BladeLongClawsEnabled | BladeServer script | true | false = 1.3 hooks + forearm blades |
| BladeFootClawMul / BladeHandClawMul | BladeServer script | 8 / 3.5 | claw extension length x the claw's longest side |
| BladeClaws | character | number | lengthened claws (raptor: 12) |

BindableFunction ScentServer.BuildPreview (server only). Model Mecha_Scent: MaskPlate, MaskTop, MaskVent, MaskCanL/R, MaskCoreL/R, MaskChin, MaskChinVent. Mecha_Blade (long claws): Claw_<Seg>_<n>, ClawTip_<Seg>_<n>.

### Music (Music 1.0, MusicServer 1.0, MainMenu 1.5)
| Attribute | On | Default / values | Meaning |
|---|---|---|---|
| MusicEnabled | Music script (ReplicatedFirst) | true | false = no music; read at start |
| MusicVersion | player (local) | "1.0" | |
| MusicState | player (local) | "menu" / "island" / "lab" / "off" | which song should play |
| MusicTrack | player (local) | song name / "" | playing song |
| MusicLoaded | player (local) | true / false | playing song's TimeLength > 0 |
| MusicMuted | player | true / false | MUSIC OFF (set by MusicServer) |
| MusicServerEnabled | MusicServer script | true | false = no remote, music always on; read at start |
| MusicSaveState | MusicServer script | "ok" / "readFailed" / "writeFailed" / "noStore" | last DataStore result |
| MusicSettingRequests | MusicServer script | 0.. | remote calls |
| MainMenuMusicButtonEnabled | MainMenu script | true | false = no MUSIC button |
| MainMenuCreditEnabled | MainMenu script | true | MainMenu 1.6: false = no music credit line |
| MusicIdAirshipSerenity / MusicIdBitQuest / MusicIdDungeonLevel / MusicIdLevelUp | Music script (ReplicatedFirst) | "80098348329545" / "" (upload rejected: Violation) / "127870243903338" / "83762989764778" | Music 1.1 new default song ids; "" = keep the 1.0 song (island: the other playlist song alone) |
| MusicNewDefaults | Music script | true (read at start) | Music 1.1: false = 1.0 songs everywhere |
| MusicPlaylistIndex | player (local) | number | Music 1.1: island playlist position (0 = single song) |
| MainMenuCreditsButtonEnabled | MainMenu script | true (read at start) | MainMenu 1.13: CREDITS button bottom-right + CREDITS panel; hides the 1.6 credit line; false = 1.12 |
| MainMenuCreditsOpen | player (local) | bool | MainMenu 1.13: CREDITS panel up |
| MainMenuCreditsHideMissing | MainMenu script | true (read at start) | MainMenu 1.14: leave out new-default song rows whose Music id is "" |
| MainMenuCreditsRows | player (local) | number | MainMenu 1.14: song rows in the CREDITS panel |

RemoteEvent ReplicatedStorage.MusicSetting:FireServer(muted). Sounds: SoundService.MDA_Music (menu / island / lab), client-side.
Songs: menu rbxassetid://120675586878082 (Gymnopedie No. 2, Erik Satie, performed by Kevin MacLeod, CC BY), island rbxassetid://1835450413 (Little Toys, APM), lab rbxassetid://1845556724 (Crazy Daisy, APM "Afro 8 Bit").

### Enemy bar, bottom-left bars, claw slashes (TargetHUD 1.0, ArenaStatus 1.3, PounceServer 1.7, PouncePose 1.1, PounceSlash 1.0, IdleAnimation 1.28, PounceFX 1.1)
| Attribute | On | Default / values | Meaning |
|---|---|---|---|
| TargetHUDEnabled | TargetHUD script | true | false = no enemy bar; read at start |
| TargetHUDVersion | character (local) | "1.0" | |
| TargetHUDTarget | character (local) | model name / "" | model of your newest hit |
| TargetHUDSource | character (local) | "bite" / "pounce" / "lastHit" / "bleed" | where that hit came from |
| TargetHUDShown | character (local) | "shown" / "hidden" | bar on screen |
| TargetHUDHits | character (local) | 0.. | hits counted |
| TargetHUDHealth | character (local) | "hp/max" | shown health |
| ArenaStatusBottomLeftEnabled | ArenaStatus script | true | false = the 1.2 top-right bars |
| ArenaStatusLayout | character (local) | "bottomLeft" / "topRight" | |
| PounceSlashTimingEnabled | PounceServer script | true | false = no PounceHitCount / PounceNextHitAt (clients fall back to the bite latch) |
| PounceHitCount | raptor (server) | 0.. | hits this latch (landing = 1); odd = left arm, even = right |
| PounceNextHitAt | raptor (server) | server time | when the next tick hit lands |
| PounceSlashEnabled | raptor (model) | true | false = PouncePose.latch bite + 1.0 jaw effects |
| PounceSlashWindup / Strike / RakeTime / Recover | raptor (model) | 0.22 / 0.07 / 0.07 / 0.16 s | slash timing (wind-up capped at 70% of the hit interval) |
| PounceSlashCocked / Splay / RakeEnd / Cross | raptor (model) | 160 / 50 / −15 / 10 ° | arm angles: raised, out to the side, end of the rake, across |
| PounceSlashDrag / Tremble / Dip / Lean / HeadTurn / PounceSnarl | raptor (model) | 6° / 3° / 0.8 (× scale) / 6° / 8° / 3° | rake drag, cocked tremble, body dip + lean per strike, head turn, jaw flutter |
| PounceSlashSoundPitch / Volume | raptor (model) | 1.15 / 0.6 | slash swish (rbxasset://sounds/swordslash.wav) |
| PounceSlashState | raptor (local) | "L:<phase> R:<phase>" / "" | diagnostic: arm phases |
| PounceSlashStrikes / PounceSlashHits | raptor (local) | 0.. | strikes shown / hit count seen this latch |
| PounceFXSlashes | raptor (local) | 0.. | slash effects shown |
| PounceSlashSoundLoaded | raptor (local) | true / false | swish loaded |
| TargetHUDTopBarEnabled | TargetHUD script | false | TargetHUD 1.1: true = the 1.0 top-centre bar |
| TargetHUDFloatEnabled | TargetHUD script | true | TargetHUD 1.1: false = the target's floating bar stays over its head (may leave the screen) |
| TargetHUDFloat | character (local) | "head" / "visible" / "edge" / "off" / "noBar" | TargetHUD 1.1: where the target's floating bar is drawn |

### Default raptor, facing the island, no switch flash (SpeciesServer 1.1, ModeServer 1.2, HurtFlashGuard 1.0)
| Attribute | On | Default / values | Meaning |
|---|---|---|---|
| SpeciesDefault | SpeciesServer script | "Raptor" | dino for a player without DinoSpecies ("TRex" = 1.0) |
| SpeciesServerVersion | SpeciesServer script | "1.1" | |
| SpeciesDefaulted | player | true | the default was applied on join |
| ModeFaceIslandEnabled | ModeServer script | true | false = 1.1 (no facing, no camera turn) |
| ModeFaceDir | player | Vector3 | direction the dino faced when leaving the menu |
| HurtFlashGuardEnabled | HurtFlashGuard script | true | false = Roblox's red flash on every dino switch; read at start |
| HurtFlashGuardVersion / State / Count | player (local) | "1.0" / "guarding" / "idle" / "off", 0.. | diagnostics |

### PvP pin hold, mine charges + colours, test-run stats (PounceServer 1.8, StunClient 1.3, JumpServer 1.1, MechaServer 1.5, CloakServer 1.7, ScreechServer 1.6, ScentServer 1.2, MineServer 1.6, MineColors 1.0, SkillServer 1.7, Lab 1.4)
| Attribute | On | Default / values | Meaning |
|---|---|---|---|
| PinHeld | player character (server) | true / nil | pinned by another player's raptor (PounceServer 1.8) |
| PouncePinHoldEnabled | PounceServer script | true | false = a player pin holds nothing (1.7) |
| PouncePinPlayer | raptor (server) | true / false | pinning a player now |
| StunPinHoldEnabled | StunClient script | true | false = PinHeld ignored on the client |
| JumpPinnedBlockEnabled / MechaPinnedBlockEnabled / CloakPinnedBlockEnabled / ScreechPinnedBlockEnabled / ScentPinnedBlockEnabled / MinePinnedBlockEnabled | each server script | true | false = that move / part works while pinned |
| MineChargesEnabled / MineCharges | MineServer script | true / 3 | throw charges on / how many |
| MineChargesLeft / MineChargesMax / MineNextChargeAt | character (server) | 0..3 / 3 / server time (0 = full) | mine charges |
| MineOwner | ShockMine model, MineBurst | owner name | for MineColors |
| MineColorsEnabled | MineColors script | true | false = all mines cyan |
| MineColorsVersion / MineColorsPainted | player (local) | "1.0" / 0.. | diagnostics |
| SkillTestFreeGivenEnabled | SkillServer script | true | false = given test parts count as spent / mastered (1.6) |
| LabTestFreeGivenEnabled | Lab script | true | false = 1.3 BUY judge |
| MechaThumbAimEnabled | MechaButtons script | true | MechaButtons 1.12: false = Shock Cannon aims with the facing only |
| MechaScreechAimMode / MechaScreechAimDeg | character (local) | "ahead" / "thumb", degrees | thumb aim diagnostics |
| ScreechAimDirEnabled | ScreechServer script | true | ScreechServer 1.7: false = ignore the aim direction |
| ScreechAimUsed | character (server) | true / false | last shot used the aim direction |
| MechaAimConeEnabled | MechaButtons script | true | MechaButtons 1.13: thumb aim is a smooth cone (+/-30 sides, +/-15 up/down); false = 1.12 full-circle flat aim |
| MechaScreechAimDeg / MechaScreechAimPitch | character (local) | signed degrees (+ = right) / degrees (+ = up) | 1.13 cone diagnostics (AimDeg is signed from 1.13) |
| MechaAimKeepCamEnabled / MechaScreechCamMoved | MechaButtons script / character (local) | true / true-false | MechaButtons 1.14: the camera stays put when the cannon fires; false = 1.13 (camera turns to the shot) |
| ArenaCornerEnabled / ArenaStatusCorner | ArenaStatus script / character (local) | true / true-false | ArenaStatus 1.4: MENU in the top-right corner (DeviceSafeInsets, y 8); false = 1.3 |
| ArenaLeaveConfirmEnabled | ArenaStatus script | true | ArenaStatus 1.4: MENU / M asks "Leave the island?" first; false = leave at once (1.2) |
| ArenaLeaveConfirm / ArenaLeaveAsks | character (local) | "open" / "stay" / "leave", 0.. | leave check diagnostics |
| LabCornerEnabled | Lab script | true | Lab 1.5: SKILLS in the top-right corner row; false = 1.4 |
| EnergyShieldWhileLatchedEnabled / EnergyShieldRaisedLatched | EnergyShieldServer script / character (server) | true / true-false | EnergyShieldServer 1.5: shield can be raised while latched; false = 1.4 ("latched" refused) |
| CloakFXFaintEnabled / CloakFXBarsHiddenEnabled | CloakFX script | true / true | CloakFX 1.4: others' cloaked dinos ~1% visible / their bars kept off every frame; false = 1.3 |
| TargetHUDHidden | BillboardGui "TargetBar" (local) | true / nil | TargetHUD 1.2 hid this bar (CloakFX 1.4 restores it as enabled) |
| TargetHUDHideCloakedEnabled / TargetHUDCloaked | TargetHUD script / character (local) | true / true-false | TargetHUD 1.2: no marker on a cloaked target |
| SkillTree.MINE_FOURTH | SkillTree module constant | true | SkillTree 1.17: Shock Mine rank II = 4 charges / 4 mines; false = 1.16 |
| ShoulderCamTurnTo / ShoulderCamTurnTime | character (local) | Vector3 / 0.3 | ShoulderCam 1.6: ease the camera yaw toward that point |
| ShoulderCamTurnEnabled / ShoulderCamTurn / ShoulderCamTurnCount | ShoulderCam script / character (local) | true / "turning"-"idle" / 0.. | ShoulderCam 1.6 eased turn switch + diagnostics |
| RamBackUpEnabled / RamRunUp / RamRunUpFromFront / RamCamTurnEnabled | character | true / 30 / true / true | RamTest 1.2: back up to a uniform run-up (from the body's front) / turn the camera to an off-screen tree |
| RamBackUp / RamBackUpDist / RamRunUpNeed / RamChargeDist / RamCamTurned | character (local) | "none"-"done"-"blocked"-"timeout"-"cancelled" / studs / studs / studs / true-false | RamTest 1.2 diagnostics |
| SkinServerEnabled / SkinTestForceLoadFail | SkinServer script | true / false | SkinServer 1.0 switch / test: every skin load fails (no-write rule check) |
| SkinServerVersion / SkinRequests | SkinServer script | "1.0" / 0.. | diagnostics |
| SkinRole / SkinBaseMaterial | dino body parts | role name / Material name | set once per body by SkinServer (colour role, original material) |
| SkinParts / SkinApplied | character | count / skin id | parts tagged / skin painted (set last; clients react to it) |
| SkinEquipped_<Species> | player | skin id | equipped skin per dino (saved in MDA_Skins_v1) |
| SkinSaveState / SkinWrites | player | "loading" / "loaded" / "new" / "loadFailed" / "noApi" / "saved" / "saveFailed" / 0.. | skin save diagnostics |
| SkinServerResult / SkinServerResultAt | player | "ok" / "same" / "locked" / "unknown" / "notInMenu" / "noBody" / "badArg" / server time | last equip request |
| LabSkinsEnabled | Lab script | true | Lab 1.6: SKINS tab in the full Lab; false = 1.5 |
| LabSkinSelected / LabSkinCards | player (local) | skin id / count | Lab 1.6 diagnostics; LabTab gains "skins" |
| MainMenuSkinRecopyEnabled | MainMenu script | true | MainMenu 1.7: hangar re-copies on SkinApplied |
| PounceLeftClickEnabled | character | true | PounceTest 1.5: left mouse button = attack (pounce) on PC; false = F / X only |
| PounceClickBound / PounceLastInput | character (local) | true-false / "click" | PounceTest 1.5 diagnostics (click binding active / last pounce came from a click) |
| AbilityBarAttackEnabled | AbilityBar script | true | AbilityBar 1.6: Bite / Pounce tiles read ATTACK, Pounce key LMB; false = 1.5 names |
| ArenaTouchAttackLabelEnabled | ArenaTouch script | true | ArenaTouch 1.3: big main attack button reads ATTACK; false = BITE / POUNCE |
| SkillTree.ATTACK_WORDING | SkillTree module constant | true | SkillTree 1.18: step texts say attack instead of pounce; false = 1.17 texts |
| SkinBuyEnabled | SkinServer script | true | SkinServer 1.1 buying (read at start); false = 1.0 ("buy" -> badArg, no receipt handler) |
| SkinTestMemoryStore / SkinTestReceipt / SkinTestReceiptRepeat / SkinTestReceiptResult | SkinServer script | false / "" / false / decision name | Studio-only tests: in-memory store; run a receipt for "RARE" / "EPIC" / "LEGENDARY"; re-send the last one |
| SkinStoreKind / SkinReceipts / SkinReceiptsDeferred | SkinServer script | "datastore" / "memory" / "none" / 0.. / 0.. | SkinServer 1.1 diagnostics |
| SkinOwned_<Species> / SkinCredits_<RARITY> / SkinPrice_<RARITY> | player | comma ids / n / Robux | owned paid skins, unlock credits, live product price |
| SkinLastBought / SkinLastBoughtAt | player | skin id / server time | last skin unlocked by a purchase or credit |
| SkinServerResult (1.1 values) | player | "prompted" / "bought" / "boughtNotEquipped" / "credit" / "cancelled" / "free" / "notLoaded" / "owned" / "noProduct" / "noCredit" / "saveFailed" / "promptFailed" | buy results (added to 1.0's) |
| LabSkinBuyEnabled | Lab script | true | Lab 1.7: GET / UNLOCK buttons live; false = 1.6 greyed GET |
| LabSkinBuy | player (local) | "get" / "credit" / "loading" / "soon" / "wait" | Lab 1.7 diagnostic: button state shown |
| MountainStepsVersion / MountainStepsClimb / MountainStepsMaxFix / MountainStepsFaces / MountainStepsParts / MountainStepsUnreachBefore / MountainStepsUnreachAfter / MountainStepsUnreachTopAfter | Workspace.DinoIsland.MountainSteps folder | "1.0" / 10 / 30 / 920 / 959 / 786 / 0 / 0 | Island 3.3 mountain shelves (tools/mountain_steps_v1.luau); StepFace on each shelf = "low cell > high cell D<studs>" |
| PachySpikes / PachyModelVersion | pachy model | false / "1.0" | PachyModelData 1.0: spikes shown (the fully upgraded attack look; wired by the abilities plan) |
| DisplayPachyVersion | Workspace.DinoArcade_Pachy + its models | "1.0" | Studio-only pachy display models |
| SpeciesPachyEnabled / SpeciesPachyTemplate | SpeciesServer script | true / "ready" | SpeciesServer 1.2 pachy species |
| RaptorScalePachyEnabled / PachyScale | RaptorScale script | true / 2 | RaptorScale 1.1 pachy scaling |
| MainMenuPachyEnabled | MainMenu script | true | MainMenu 1.8 PACHY card |
| Headbutt* (Enabled, Charges, Windup, SpeedMul, MaxTime, TurnMul, Damage, Shove, ShoveTime, SlowMul, SlowTime, Refill, SelfSlowMul, SelfSlowTime, Reach) | pachy character | true, 2, 0.15, 1.4, 1.8, 2, 20, 40, 0.35, 0.65, 3, 5, 0.65, 2.5, 2 | PachyModelData 1.1 headbutt settings (HeadbuttServer / HeadbuttTest) |
| HeadbuttExtraCharges / HeadbuttRefillMul | pachy character | 0 / 1 | added charges and refill time multiplier (upgrades, Drop 2) |
| HeadbuttServerEnabled | HeadbuttServer script | true | HeadbuttServer 1.0; false = every request "disabled" |
| HeadbuttServerVersion / HeadbuttRequests / HeadbuttHits | HeadbuttServer script | "1.0" / 0.. / 0.. | server diagnostics |
| HeadbuttChargesNow / HeadbuttChargesMax | pachy character (server) | 0..max / 2 (+extra) | charges ready / max |
| HeadbuttRefillStart / HeadbuttRefillAt | pachy character (server) | server time / 0 | the charge refilling now (0 when full) |
| HeadbuttServerResult / HeadbuttServerResultAt | pachy character (server) | ok / badArg / dead / disabled / menu / stunned / pinned / busy / empty | last request result |
| HeadbuttStartedAt / HeadbuttCount | pachy character (server) | server time / 0.. | charge started (set last) / charges used |
| HeadbuttResult / HeadbuttEndedAt | pachy character (server) | hit / ended / timeout / died | how the last charge ended |
| HeadbuttSelfSlowMul / HeadbuttSelfSlowUntil / HeadbuttSelfSlowCount | pachy character (server) | 0.65 / server time / 0.. | slow after the last charge (SprintTest 1.9) |
| HeadbuttHitResult / HeadbuttHitGap | pachy character (server) | hit / noCharge / used / badTarget / self / ko / far; studs | last hit claim |
| HeadbuttHitDamage / HeadbuttHitTarget / HeadbuttHitCount / HeadbuttHitAt | pachy character (server) | 20 / model name / 0.. / server time | last hit (HitAt set last) |
| HeadbuttSlowMul / HeadbuttSlowUntil | hit dino (server) | 0.65 / server time | hit slow (players: SprintTest 1.9; bots: HeadbuttServer) |
| HeadbuttShoveFrom / HeadbuttShoveDist / HeadbuttShoveTime / HeadbuttShoveAt | hit player's dino (server) | Vector3 / 40 / 0.35 / server time | shove stamp (At set last) for HeadbuttShove |
| HeadbuttShoveResult / HeadbuttHitBy | hit dino (server) | shoved / shielded / botBusy; name | shove outcome / attacker |
| HeadbuttTestVersion / HeadbuttLocalState / HeadbuttTestState | pachy character (client) | "1.0" / ready / windup / charge / recover | client state |
| HeadbuttLastInput / HeadbuttInputResult | pachy character (client) | click / key / touch; sent / disabled / dead / stunned / busy / empty / denied:<r> | last press |
| HeadbuttPredictedAt / HeadbuttLocalEndAt / HeadbuttSteer / HeadbuttContact / HeadbuttClickBound | pachy character (client) | stamp / time / input / straight / model name / bool | client diagnostics |
| HeadbuttLeftClickEnabled | pachy character | true | false = no left-click headbutt (F / touch stay) |
| HeadbuttShoveEnabled / HeadbuttShoveAccel | hit player's dino | true / 20000 | HeadbuttShove 1.0 switch / push force limit per mass |
| HeadbuttShoveVersion / HeadbuttShoveState / HeadbuttShoveMoved | hit player's dino (client) | "1.0" / idle / pushed / studs | push diagnostics |
| SprintHeadbuttSlowEnabled | SprintTest script | true | SprintTest 1.9 headbutt slows; false = 1.8 |
| MoveSpeedParts | character (client) | + "headbutt" / "headbuttSelf" (1.9) | active speed parts |
| HeadbuttPoseEnabled | pachy character | true | HeadbuttPose 1.0 switch (false = IdleAnimation 1.28 look) |
| HeadbuttPoseState / HeadbuttPoseSource | pachy character (client) | none / windup / charge / impact / fade; local / server | IdleAnimation 1.29 diagnostics |
| HeadbuttFXEnabled | pachy character | true | HeadbuttFX 1.0 switch |
| HeadbuttFXVersion / HeadbuttFXCharging / HeadbuttFXHits | pachy character (client) | "1.0" / bool / 0.. | HeadbuttFX diagnostics |
| AbilityBarHeadbuttEnabled | AbilityBar script | true | AbilityBar 1.7 pachy ATTACK tile (false = 1.6) |
| AbilityBar_Headbutt / AbilityBarHeadbuttPips / AbilityBarHeadbuttSlowed | pachy character (client) | stunned / active / empty / ready; "n/max"; bool | AbilityBar 1.7 diagnostics |
| ArenaTouchHeadbuttEnabled | ArenaTouch script | true | ArenaTouch 1.5 headbutt button (false = 1.4) |
| ArenaTouchHeadbuttPips / ArenaTouchMainButton | pachy character (client) | "n/max"; + "Headbutt" | ArenaTouch 1.5 diagnostics |
| ArenaPvPHeadbuttEnabled | ArenaPvP script | true | ArenaPvP 1.1 headbutt credit (false = 1.0) |
| SkillEffectsHeadbuttEnabled | SkillEffects script | true | SkillEffects 1.12 headbutt onHit (false = 1.11) |
| SkillTree.PACHY_NO_JAWS | SkillTree module constant | true | SkillTree 1.19: no Jaws path for the pachy; false = 1.18 |
| ArenaScope_HeadbuttServer / _HeadbuttTest / _HeadbuttShove / _HeadbuttFX | ArenaScope script | "on" | ArenaScope 1.18 checks |
| StatusBadgesSlowEnabled | StatusBadges script | true | StatusBadges 1.2 SLOW badge (false = 1.1) |
| HeadbuttDamageMul / HeadbuttShoveMul | pachy character (server) | 1 / 1.25; 1 / 1.3 | Battering Dome I / II (SkillEffects 1.13 -> HeadbuttServer 1.1) |
| HeadbuttRefillMul / HeadbuttExtraCharges | pachy character (server) | 1 / 0.7; 0 / 1 | Battering Dome III / star |
| PachySpikes / PachySpikesShown | pachy character (server) | false / true; 0 / 10 | Battering Dome star; PachyLook 1.0 shows the spikes |
| SkillEffectsDomeEnabled / HeadbuttDomeEnabled / PachyLookEnabled | SkillEffects / HeadbuttServer / PachyLook scripts | true | Drop 2 switches |
| SkillTree.BATTERING_DOME | SkillTree module constant | true | SkillTree 1.20 Battering Dome line (false = 1.19) |
| HookEnabled / HookRange / HookCooldown / HookDamage / HookLook | pachy character (server) | bool / 60-80 / 8-6 / 10-15 / bool | SkillEffects 1.14 -> HookServer 1.0 |
| HookServerResult / HookResult / HookTargetName / HookSmashResult | pachy character (server) | ok / badArg / dead / disabled / menu / stunned / pinned / busy / cooldown; hit / miss / blocked / shielded; name; smash / escaped / gone | hook diagnostics |
| HookStartedAt / HookLaunchAt / HookContactAt / HookSmashAt / HookBusyUntil / HookReadyAt / HookAimDir / HookAimEnd / HookCount | pachy character (server) | server times / Vector3 / count | hook timeline (StartedAt set last) |
| HookHitDamage / HookHitTarget / HookHitCount / HookHitAt | pachy character (server) | 10-15 / name / count / time | smash (HitAt last) |
| HookPullBy / HookPullGap / HookPullTime / HookPullAt / HookHeldUntil / HookSmashedBy | grabbed dino (server) | name / studs / 0.5 / time | pull stamps (HookPull 1.0) |
| HookPullState / HookPullMoved / HookFXState / HookPoseState | characters (client) | idle / pulled; studs; none / out / reel / back; none / raise / hold / smash / lower | client diagnostics |
| HookServerEnabled / HookPullEnabled / HookFXEnabled / HookPoseEnabled / SkillEffectsHookEnabled | scripts / characters | true | hook switches |
| SkillTree.HOOK_ARM | SkillTree module constant | true | SkillTree 1.21 hook line (false = 1.20) |
| HookArmReplaceEnabled | HookServer script | true | HookServer 1.3: prosthesis replaces the right forearm (false = 1.1 launcher) |
| HookArmHidden / HookLookBuilt | pachy character (server) | 0 / 5; bool | HookServer 1.3: real arm parts hidden; look built |
| HookArmOrigT | ArmR_fore / ArmR_hand / ArmR_claw1-3 (server) | number | HookServer 1.3: the part's Transparency before it was hidden (restored and cleared when the look goes) |
| HookArmLevel | pachy character | degrees (default 56) | HookPose 1.1: arm lift that brings the forearm level |
| HookFXShapeEnabled | character (client) | true | HookFX 1.2: hook-shaped claw + arm hook hidden in flight (false = 1.1 block claw) |
| SkillBase_JumpBoost / SkillBase_JumpLaunchPower | pachy character (server) | 10 / 59 | SkillEffects 1.15: leap values before Mecha Legs |
| JumpDoubleEnabled / JumpDoubleMul / MechaLegsLook | pachy character (server) | bool / 0.894 / bool | SkillEffects 1.15 (star) |
| JumpDoubleAt / JumpDoubleCount / JumpDoubleResult | character (server) | time / count / ok, badArg, dead, disabled, pinned, noLeap, used | JumpServer 1.2 |
| JumpDoublePredictedAt / JumpDoubleLocal / JumpDoubleLocalCount | own character (client) | time / ready, used / count | JumpTest 1.1 |
| MechaLegsBuilt / MechaLegsFXCount / MechaLegsFXVersion | character | 0 / 6; count; 1.0 | MechaLegsServer 1.0 / MechaLegsFX 1.0 diagnostics |
| SkillEffectsLegsEnabled / JumpDoubleServerEnabled / MechaLegsServerEnabled / MechaLegsFXEnabled | scripts / character | true | Mecha Legs switches |
| SkillTree.MECHA_LEGS | SkillTree module constant | true | SkillTree 1.22 line (false = 1.21) |
| HookArmSide | HookServer script | "ArmL" | HookServer 1.4: the rig segment that gets the hook (ArmL = the dino's right arm; "ArmR" = 1.3) |
| HookArmSeg | pachy character (server) | ArmL / ArmR | HookServer 1.4 -> HookPose 1.2: which arm joint lifts |
| MechaLegsEnabled | pachy character (server) | bool | SkillEffects 1.16: Mecha Legs on (bought, slotted, pachy) |
| JumpDoubleForward | pachy character (server) | 0 / 15 studs/s | SkillEffects 1.16 -> JumpTest 1.2 double-jump forward burst |
| MechaLegsFXLeapEnabled / MechaLegsFXLeapCount | character (client) | true / count | MechaLegsFX 1.1 leap fire + speed lines |
| SkillEffectsLegsSlotEnabled / AbilityBarLegsEnabled / MechaButtonsLegsEnabled | scripts | true | Mecha Legs slot switches |
| SkillTree.MECHA_LEGS_SLOT / SkillTree.MECHA_LEGS_STRONG | SkillTree module constants | true | SkillTree 1.23 (slot; stronger numbers) |
| HeadbuttRefillTier2 / HeadbuttRefillTier3 / HeadbuttRefillTierUsed | pachy character | 1.3 / 1.6 / 2-3 | HeadbuttServer 1.2 tiered refill |
| HeadbuttRefillTiersEnabled / HeadbuttHookBusyEnabled | HeadbuttServer script | true | HeadbuttServer 1.2 switches |
| HeadbuttCloseRun / HeadbuttFullRun / HeadbuttCloseMul | pachy character | 6 / 15 (studs x scale) / 0.5 | HeadbuttServer 1.3 run-up damage |
| HeadbuttHitRun / HeadbuttHitRunMul | pachy character (server) | studs / 0.5-1 | HeadbuttServer 1.3 last hit's run-up |
| HeadbuttRunUpEnabled | HeadbuttServer script | true | HeadbuttServer 1.3 switch (false = full damage at any distance) |
| HeadbuttCloseTime / HeadbuttFullTime / HeadbuttHitChargeTime | pachy character | 0.15 / 0.45 s; last hit's charge time | HeadbuttServer 1.4 run-up by time |
| HeadbuttRunTimeEnabled | HeadbuttServer script | true | HeadbuttServer 1.4 switch (false = distance only) |
| SpeciesFromSave / SpeciesSaved | player (server) | bool / species | SpeciesServer 1.3 remembered dino |
| SpeciesSaveState / SpeciesRememberEnabled | SpeciesServer script | ok, readFailed, writeFailed, noStore / true | SpeciesServer 1.3 |
| BloodRushEnabled / BloodRushCost / BloodRushMax / BloodRushDamageMul / BloodRushNoSelfSlow / BloodRushSlowMul / BloodRushSlowTime | pachy character (server) | bool / 0.25 / 2 / 1.25 / bool / 0.45 / 4 | SkillEffects 1.17 Blood Rush |
| HeadbuttSacrifices / HeadbuttSacrificeCost / HeadbuttSacrificeCount / HeadbuttSacrificeAt / HeadbuttHitSacrifice | pachy character (server) | 0-2 / health / count / time / bool | HeadbuttServer 1.5 |
| HeadbuttSacrificeEnabled / SkillEffectsBloodEnabled / ArenaStatusBloodEnabled / AbilityBarBloodEnabled / ArenaTouchBloodEnabled / MechaButtonsBloodEnabled | scripts | true | Blood Rush switches |
| HeadbuttSacrificeInputEnabled / HeadbuttFXBloodEnabled | character | true | HeadbuttTest 1.1 / HeadbuttFX 1.1 switches |
| HeadbuttSacrificeInput / AbilityBarBloodLeft / ArenaTouchBloodLeft / ArenaStatusBlood / HeadbuttFXSacrifices | character (client) | count / -1..2 / shown, hidden / count | Blood Rush diagnostics |
| SkillTree.BLOOD_RUSH | SkillTree module constant | true | SkillTree 1.24 line (false = 1.23) |
| SkillBleedPlayersEnabled / SkillBleedPlayerTime | SkillEffects script | true / 2 s | SkillEffects 1.18: bleed on players' dinos (Arena) and its length |
| HeadbuttSacrificeFullResetEnabled | HeadbuttServer script | true | HeadbuttServer 1.6: Blood Rush count resets at full health only (false = on a refill) |
| SkillTree.PACHY_NO_REGEN | SkillTree module constant | true | SkillTree 1.26: no Regeneration line for the pachy (false = 1.25) |
| SkillTree.PACHY_NO_LIFESTEAL | SkillTree module constant | true | SkillTree 1.27: no Lifesteal line for the pachy (false = 1.26) |
| HurtFlashGuardHideRobloxHealth / HurtFlashGuardRobloxHealth | HurtFlashGuard script / LocalPlayer | true / hidden, shown | HurtFlashGuard 1.1: Roblox's own health bar kept off |
| StatusBadgesSlowLeft / StatusBadgesState | dino (client) | seconds (0.1 steps); + "slow" | StatusBadges 1.2 diagnostics |
| ScreechAimPitchEnabled | ScreechServer script | true | ScreechServer 1.8: the shot keeps the aim's pitch (clamped +/-20); false = flat (1.7) |
| ScreechAimPitch | character (server) | degrees, + = up | last shot's pitch (0 when not aimed) |
| ShakeOffShieldBlockEnabled | ShakeOffServer script | true | ShakeOffServer 1.2: a latched raptor with Energy Shield up is just dismounted by a ram ("shielded", no stun, no toss); false = 1.1 |
| ShakeOffShieldBlocks | raptor (server) | 0.. | rams its shield blocked |
| ShakeOffLastShielded | ramming dino (server) | 0.. | raptors whose shield blocked its last ram |
| ShakeOffReason | raptor (server) | + "shielded" (1.2) | dismounted by a ram while shielded |
| SkillTree.LEGS_GENTLE | SkillTree module constant | true | SkillTree 1.16: Sprint Legs +10% / +20% / +40% (speedPts 1 / 2 / 4); false = 1.15 (+40% / +90% / +160%) |

## Med-Station (SkillTree 1.29 / SkillEffects 1.22 / MedStationServer 1.0 / MechaButtons 1.18 / AbilityBar 1.11, MDA-125)
| Attribute | Where | Meaning |
|---|---|---|
| SkillTree.PACHY_MEDSTATION | SkillTree module constant | true: "medstation" is the pachy's live slot part (false = 1.28, shown to nobody) |
| MedEnabled | character | SkillEffects 1.22: bought AND slotted on a pachy |
| MedRadius / MedTime / MedRate / MedCooldown | character | 12 (18 from II) studs / 5 (7 from III, 10 at star) s / 0.10 of MaxHealth per s / 30 s |
| MedReadyAt | character | MedStationServer: server time the next drop is allowed (drop + MedCooldown) |
| MedActiveUntil | character | server time the running pad ends (set to now on an early end) |
| MedDroppedAt | character | server time of the last drop (set last) |
| MedInside | character | true / false while a pad runs (owner root within MedRadius, flat); nil after |
| MedHealed / MedHealedTotal | character | HP added by the current pad / all pads (0.1 steps) |
| MedServerResult (+ MedServerResultAt) | character | ok / badArg / dead / disabled / menu / stunned / pinned / cooldown |
| MedCount, MedEndReason | character | drops made; time / dead / removed / disabled / replaced |
| MedStationServerEnabled | script (MedStationServer) | default true; false refuses drops and removes running pads |
| MedStationServerVersion, MedRequests, MedDrops | script (MedStationServer) | diagnostics |
| SkillEffectsMedEnabled | script (SkillEffects) | default true; false = 1.21 (Med* not written, 8 s heal not skipped) |
| MechaButtonsMedEnabled / AbilityBarMedEnabled | script | default true; false = no Med-Station entry on the buttons / bar |
Pad: Workspace.MedStations.MedPad (MedOwner, MedState) with Base, Rim, Core (+ PointLight Glow), Edge_1..24, MedWave; owner gets MedHealPop "+N".

## Lab card models, plug and play (LabPreviewServer 1.2)
Every new mech part, for any dino, ships its Lab card model by adding under its own server script:
`BindableFunction "BuildPreview_<pathId>"` — Invoke(mannequin) builds the part on the given body with the same code as the live part and returns its Model (or nil).
| Attribute | Where | Meaning |
|---|---|---|
| PreviewBody | the BindableFunction | dino name ("Raptor" / "TRex" / "Pachy" / any Models.<Dino>ModelData) or "none" (Invoke() with no body); not set = the path's owner dino |
| LabPreviewPlugEnabled | script (LabPreviewServer) | default true; false = 1.1 (SOURCES list only) |
| LabPreviewPlugged | script (LabPreviewServer) | ids built through BuildPreview_<id> |
| LabPreviewBodies | script (LabPreviewServer) | mannequins built (one per dino, on first use) |
| LabPreviewMissing | script (LabPreviewServer) | live parts (LIVE_MECH, not soon) still without a model — empty = every live card has one |
| HookServerPreviewEnabled / MechaLegsServerPreviewEnabled / MedStationServerPreviewEnabled | script | default true; false = that card shows "?" |

## Blood Rush vials (BloodVialServer 1.0 / 1.1)
| Attribute | Where | Meaning |
|---|---|---|
| BloodVialServerEnabled | script | default true; false = no vials, no Lab card model |
| BloodVialHorizontal | script | 1.1, default true: vials stick straight out sideways (false = 1.0 upright along the neck) |
| BloodVialsBuilt | character | parts made (0 when off) |
| BloodVialsFull | character | vials full now (vial i full while HeadbuttSacrifices < i) |
| BloodVialSprays | character | sprays shown (one per Blood Rush press) |
Model Mecha_BloodVials: Glass_L/R, Blood_L/R (FluidHinge, FullHeight), CapTop/CapBottom_L/R, Nozzle_L/R with ParticleEmitter Spray. Lab card: BuildPreview_bloodrush.

## Bone Crest (SkillTree 1.30 / SkillEffects 1.23 / BoneCrest 1.0 / BiteServer 1.8 / PounceServer 1.9 / BotServer 1.16)
| Attribute | Where | Meaning |
|---|---|---|
| SkillTree.PACHY_BONE_CREST | SkillTree constant | true: pachy Defense line "crest", Thick Hide hidden on the pachy (false = 1.29) |
| BoneCrestMul / BoneCrestReflect | character (pachy) | 0.80 / 0.70 / 0.60 (1 off); 5 at star (0 off) |
| BoneCrestBlocked, BoneCrestLastSaved, BoneCrestLastKind, BoneCrestBlockAt | character (victim) | reduced front bites: count, HP saved, "bite" / "pounce", server time |
| BoneCrestReflectedAt | attacker | server time of the last star reflect |
| BoneCrestEnabled / BoneCrestDefenseEnabled | BoneCrest module | default true; false = no dome cut / no Thick Hide vs players |
| BoneCrestReflectBitesOnly / BoneCrestReflectSkipped | BoneCrest module / victim | 1.1: star reflect only for non-raptor bites (default true); last skip reason "slash" / "raptor" |
| BiteCrestEnabled / PounceCrestEnabled / BotCrestEnabled | script | default true; false = that damage path skips Bone Crest (and, for bite / pounce, the Thick Hide fix) |
| BiteHitCrestMul / BiteHitDefenseMul, PounceHitCrestMul / PounceHitDefenseMul, BotLastHitCrestMul | attacker / bot | multipliers used on the last hit |
Look: BoneCrestSpark (Attachment + sparks) and BoneCrestPop ("CLANK") on the victim's head.

## Overclocked Servo Dash (SkillTree 1.32 / SkillEffects 1.24 / ServoDashServer 1.0 / ServoDashLaunch 1.0 / SprintTest 1.10 / HeadbuttServer 1.8, MDA-126)
| Attribute | Where | Meaning |
|---|---|---|
| SkillTree.PACHY_SERVO_DASH / PACHY_DOME_VISOR / PACHY_INK_SHOOTER | SkillTree constants | true: the batch 3 pachy parts exist (false = 1.31) |
| SkillEffectsBatch3Enabled | SkillEffects script | default true; false = no ServoDash* / Visor* / Ink* attributes |
| ServoDashEnabled / ServoDashTime / ServoDashCooldown / ServoDashSpeedMul / ServoDashRefill / ServoDashLook | character (pachy) | bought AND slotted; 1.5 / 2 s, 12 / 8 s, 1.6, star, look on |
| ServoDashUntil / ServoDashReadyAt / ServoDashStartedAt | character | dash end, next press (from the press), press time (set last) |
| ServoDashServerResult / ServoDashServerResultAt, ServoDashCount, ServoDashEndReason, ServoDashRefills, ServoDashLookBuilt | character | badArg / dead / disabled / menu / stunned / pinned / active / cooldown / ok; dashes; time / dead / disabled; star refills; thrusters built |
| ServoDashServerEnabled / ServoDashServerVersion / ServoDashRequests | ServoDashServer script | switch (default true), version, request count |
| ServoDashLaunchEnabled / ServoDashLaunchDist / ServoDashLaunchTime / ServoDashLaunchAccel | character | shove switch (default true), 22 studs, 0.25 s, 20000 |
| ServoDashLaunchVersion / ServoDashLaunchState / ServoDashLaunchMoved | character (client) | version, idle / launching, studs moved by the last shove |
| SprintServoDashEnabled | SprintTest script | default true; false = no dash speed, the self-slow stays |
| HeadbuttGiveChargeAt / HeadbuttChargesGiven | character | a new time adds one headbutt charge (capped) / count given |
| HeadbuttGiveChargeEnabled | HeadbuttServer script | default true; false = HeadbuttGiveChargeAt ignored |
Look: Mecha_ServoDash on Torso.Root, Housing_L/R + Bell_L/R, Exhaust.Flame and SpeedLine on only while dashing.

## Dome Visor (SkillEffects 1.24 / VisorServer 1.0 / BoneCrest 1.2 / HeadbuttServer 1.9 / HookServer 1.6 / ScreechServer 1.9 / PounceServer 1.10, MDA-127)
| Attribute | Where | Meaning |
|---|---|---|
| VisorEnabled / VisorTime / VisorCooldown / VisorKnock / VisorLook | character (pachy) | bought AND slotted; 1.5 / 2 s, 14 / 10 s, star, look on |
| VisorUntil / VisorReadyAt / VisorStartedAt | character | visor up until, next press (from the press), press time (set last) |
| VisorServerResult / VisorServerResultAt, VisorCount, VisorEndReason, VisorLookBuilt, VisorDown | character | badArg / dead / disabled / menu / stunned / pinned / active / cooldown / ok; presses; time / dead / disabled; faceplate built; plate in front of the face |
| VisorBlocked, VisorLastKind, VisorBlockAt, VisorKnocks, VisorKnockSkipped | character (victim) | blocked hits, bite / pounce / headbutt / hook / cannon, server time; star knocks, shield / busy / gap / error |
| VisorKnockedAt | attacker | server time of the last star knockback |
| UpC0 / DownC0 | Mecha_DomeVisor.Plate.VisorHinge | the hinge's stowed / down C0 |
| VisorServerEnabled / VisorServerVersion / VisorRequests | VisorServer script | switch (default true), version, request count |
| BoneCrestVisorEnabled / BoneCrestVisorKnockEnabled / BoneCrestVisorKnockDist / BoneCrestVisorKnockTime | BoneCrest module | default true / true / 24 / 0.35 |
| HeadbuttVisorEnabled / HookVisorEnabled / ScreechVisorEnabled / PounceVisorEnabled | script | default true; false = that path ignores the visor |
Results: HeadbuttHitResult / HeadbuttResult "visor", HookSmashResult "visor", ScreechLastHit "visor:<name>", PounceClaimResult "visor".
Look: Mecha_DomeVisor (Plate, Slit, Rim) on Head.Root; VisorBlockSpark + VisorBlockPop ("BLOCK") on a blocked hit.

## Ink Shooter (SkillEffects 1.24 / InkServer 1.0 / InkBlind 1.0 / BotServer 1.18, MDA-128)
| Attribute | Where | Meaning |
|---|---|---|
| InkEnabled / InkRange / InkCooldown / InkBlindTime / InkSplash / InkLook | character (pachy) | bought AND slotted; 60 / 80 studs, 15 / 11 s, 2 s, 6 at star (0 off), look on |
| InkReadyAt, InkAimDir, InkAimEnd, InkResult, InkHitTarget, InkArriveAt, InkCount, InkStartedAt, InkSplashCount | character (shooter) | next shot; aim; hit / miss / blocked / shielded; target name; arrival; shots; press time (last); dinos splashed |
| InkServerResult / InkServerResultAt, InkLookBuilt | character | badArg / dead / disabled / menu / stunned / pinned / cooldown / ok; tank built |
| InkedUntil / InkedBy / InkedAt | target (player or bot) | blind until (server time), shooter name, time (last) |
| InkServerEnabled / InkModeRulesEnabled / InkServerVersion / InkShots / InkHits / InkMode | InkServer script | switches (default true), version, counts, sandbox / arena |
| InkBlindEnabled / InkBlindVersion / InkBlindShowing / InkBlindCount | character (client) | switch (default true), version, black screen showing, times shown |
| BotInkEnabled / BotInkDrops | BotServer script / bot + script | default true; targets dropped because inked |
| InkVisorEnabled / InkVisorBlocks | InkServer script / shooter | 1.1: default true (false = the visor doesn't stop ink); ink globs stopped by a Dome Visor (InkResult "visor", VisorLastKind "ink") |
Look: Mecha_InkTank (Tank, Window, Cap, Barrel.Muzzle) on Neck.Root; Workspace.DinoFX.InkFX InkGlob / InkSplat; ScreenGui InkBlind (Black, Msg "INKED").

## Pachy batch 3 redo (SkillTree 1.33 / ServoDashServer 1.1 / ServoDashLaunch 1.1 / VisorServer 1.1 / InkServer 1.2)
| Attribute | Where | Meaning |
|---|---|---|
| SkillTree.SERVO_DASH_2X / SkillTree.VISOR_GOGGLES | SkillTree constants | true: dash x2 for 1 / 1.5 s; goggles step text (false = 1.32) |
| ServoDashBurstEnabled | ServoDashServer script | default true; launch blast, glow, ground ring + dust |
| ServoDashBursts | character | bursts shown |
| ServoDashFxEnabled / ServoDashFx | character (owner client) | default true; camera punch + speed lines envelope k (0.1 steps) |
| VisorGogglesLook | VisorServer script | default true: goggles + force field (false = the 1.0 faceplate) |
| Goggles | Mecha_DomeVisor model | true when built as goggles |
| InkBellyMount | InkServer script | default true: tank under the belly (false = the 1.1 neck mount) |
Look: Mecha_DomeVisor (Rim_L/R, Lens_L/R with LensGlow, ForceField.Panel_1..9 while up); Mecha_ServoDash Exhaust.Blast + bell Glow; Workspace.DinoFX.ServoDashFX ServoDashRing / ServoDashDust; ScreenGui ServoDashSpeedLines; Mecha_InkTank on Torso.Root.

## Tether Spike (SkillTree 1.34 / SkillEffects 1.25 / TetherServer 1.0 / MechaButtons 1.20 / AbilityBar 1.13, MDA-129)
| Attribute | Where | Meaning |
|---|---|---|
| TetherEnabled / TetherRange / TetherSplash / TetherReach / TetherTime / TetherCooldown / TetherYank / TetherYankReach / TetherLook | character (pachy) | bought AND slotted; 60, 8, 10, 2.5 / 3.5 s, 14 / 10 s, star, 5, look on |
| TetherReadyAt, TetherAimPos, TetherLandAt, TetherCount, TetherStartedAt | character (shooter) | next shot; landing point; landing time; shots; press time (last) |
| TetherServerResult / TetherServerResultAt, TetherResult, TetherHitTarget, TetherHits, TetherLastShielded, TetherLookBuilt | character | badArg / dead / disabled / menu / stunned / pinned / cooldown / ok; hit / miss / shielded; chained name; hits; shielded name; launcher built |
| TetheredUntil, TetheredBy, TetherAnchor, TetherReachNow, TetheredAt, TetherEndReason | target (player or bot) | chain end (server time), shooter, spike position, flat reach now, time (last); time / dead / gone / replaced |
| TetherServerEnabled / TetherModeRulesEnabled / TetherServerVersion / TetherShots / TetherHits / TetherMode | TetherServer script | switches (default true), version, counts, sandbox / arena |
| SkillEffectsTetherEnabled / MechaButtonsTetherEnabled / AbilityBarTetherEnabled | script | default true; false = that script ignores the tether |
| MechaTetherAim / MechaTetherAimDist / MechaTetherFired | character (client) | idle / aiming; circle distance (flat); shots fired |
Look: Mecha_TetherLauncher (Base, Barrel.Muzzle, Tip, Drum) on Tail1.Root; Workspace.DinoFX.TetherFX TetherSpike (ChainTrail, TetherChain rope) / TetherRing; client TetherAim disc.

## Ink Shooter 1.3 (shoulder mount + hit look)
| Attribute | Where | Meaning |
|---|---|---|
| InkShoulderMount | InkServer script | default true: tank on the left shoulder, aim down to -20 degrees (false = InkBellyMount / neck) |
| InkHitLookEnabled | InkServer script | default true: InkHit splash + drip on the inked dino's head and the "BLINDED" tag; the flat splat disc only on misses |
Look: <head>.InkHit (InkSplash, InkDrip); model.InkBlindedTag (Blot, Text "BLINDED").

## Tether aim 1.21 / TetherServer 1.1
| Attribute | Where | Meaning |
|---|---|---|
| SkillTree.TETHER_RANGE_90 | SkillTree constant | true: tetherRange 90 (false = 60) |
| MechaTetherTiltAim | MechaButtons script | default true: camera tilt sets the circle distance, ground-only placement (false = 1.20 crosshair ray) |
| TetherGroundOnly | TetherServer script | default true: the landing ray skips Trees / Rocks / EdgeWalls |

## Tether aim mode (MechaButtons 1.22 / SprintTest 1.11)
| Attribute | Where | Meaning |
|---|---|---|
| MechaTetherAimMode | MechaButtons script | default true: tap = top-down aim mode, tap again = fire (false = hold-to-aim) |
| TetherAiming | character (client) | true while in aim mode (SprintTest walks only) |
| MechaTetherAim / MechaTetherAimEnd | character (client) | tactical / idle; fired / cancel / timeout / gone / cooldown |
| SprintTetherAimEnabled | SprintTest script | default true; false = running allowed while aiming |
Look: ScreenGui TetherAimHud (Tag, Timer, Cancel); TetherAim disc + TetherAimLine (client only).

## Tether 1.36 / aim 1.23 / Ink assist 1.4
| Attribute | Where | Meaning |
|---|---|---|
| SkillTree.TETHER_BIGGER | SkillTree constant | true: 15-stud circle, chained 4 / 5 s (false = 8, 2.5 / 3.5) |
| MechaTetherAimKeepCam | MechaButtons script | default true: the camera returns to its pre-aim look after the tether aim mode |
| InkAimAssistEnabled / InkAimAssistDeg | InkServer script | default true / 12: snap the shot to the closest dino within that angle |
| InkAssisted / InkAssistDeg | character (shooter) | the last shot snapped / the angle snapped (0 = not) |

## Pachy bots (BotServer 1.19 / HeadbuttFX 1.2)
| Attribute | On | Meaning |
|---|---|---|
| BotPachyEnabled | BotServer script | default true (read at start): Pachy Bot template + groups Pachy1..N; false = 1.18 |
| BotPachyCount | BotServer script | default 3: pachy roam groups (taken off the Solo raptor groups) |
| BotPachyNeutral | BotServer script | default true: other bots neither fight nor flee from pachy bots |
| BotPachyCharges / BotPachyRefill / BotPachyCooldown | BotServer script | 2 / 5 s per charge / 1.5 s between charges |
| BotPachyWindup / BotPachyChargeTime / BotPachyChargeRange / BotPachySpeedMul / BotPachyReach | BotServer script | 0.45 s / 1.0 s / 35 studs / 1.7 x run speed / 3 studs |
| BotPachyDamage / BotPachyShove / BotPachyShoveTime / BotPachySlowMul / BotPachySlowTime | BotServer script | 12 / 40 studs / 0.35 s / 0.65 / 3 s |
| BotPachyBackoff | BotServer script | 18: out of charges and closer than this -> back off; up to +12 -> hold |
| BotPachyState / BotPachyGroups / BotHeadbutts / BotHeadbuttHits | BotServer script | "on" / "off"; groups made; charges started; hits |
| BotHeadbuttCharges / BotHeadbutts / BotHeadbuttHits / BotHeadbuttResult | pachy bot | charges left; charges; hits; hit / shielded / visor / missed / water / lost / interrupted |
| HeadbuttStartedAt / HeadbuttEndedAt / HeadbuttHitAt / HeadbuttHitDamage / HeadbuttHitTarget / HeadbuttWindup / HeadbuttMaxTime | pachy bot | the charge stamps (pose + FX on every client) |
| HeadbuttFXBotsEnabled | HeadbuttFX script | default true: pachy bots get the headbutt effects |

## Pachy skins (SkinCatalog 1.3)
No new attributes. The pachy skins use the SkinServer 1.1 ones: SkinEquipped_Pachy (pachy_riverstone / pachy_fossil / pachy_thunderhead / pachy_ember / pachy_obsidian / classic), SkinOwned_Pachy (comma list of owned pachy_* ids), SkinCredits_<RARITY>, SkinServerResult.

## Pachy bots 2x (RaptorScale 1.2 / BotServer 1.20)
| Attribute | On | Meaning |
|---|---|---|
| RaptorScalePachyBotsEnabled | RaptorScale script | default true: pachy bots are scaled by PachyScale (2) |
| BotPachyReachScaled | BotServer script | default true: headbutt hit test uses the Head hitbox centre too and reach x model scale |
| BotPachyReach | BotServer script | default 4 (was 3): studs at scale 1 |
| BotHeadbuttGap | pachy bot | head-to-target gap at the hit / closest gap of a missed charge (0.1) |

## Headbutt beats pounce head-on (PounceServer 1.11 / PounceTest 1.6)
| Attribute | On | Meaning |
|---|---|---|
| PounceChargeBlockEnabled | PounceServer script | default true: a dino charging a headbutt can't be pounced from its front ("charging") |
| PounceHeadbuttCancelEnabled | PounceServer script / character | default true: a headbutt shove after the pounce start cancels it ("headbutted"; client ends the leap) |
| PounceChargeBlocks | target dino | pounces refused by its charge |
| PounceHeadbuttCancels | raptor | pounces cancelled by a headbutt |
| PounceTestVersion | raptor (client) | "1.6" |

## Headbutt beats pounce for bots (HeadbuttServer 1.10 / BotServer 1.21)
| Attribute | On | Meaning |
|---|---|---|
| HeadbuttTakenStampEnabled | HeadbuttServer script | default true: stamp the hit target with HeadbuttTakenFrom / HeadbuttTakenDist / HeadbuttTakenAt |
| HeadbuttTakenFrom / HeadbuttTakenDist / HeadbuttTakenAt | hit target (player or bot) | attacker position / shove studs / server time of an unshielded headbutt hit |
| BotPounceChargeBlockEnabled / BotPounceHeadbuttCancelEnabled | BotServer script | default true: raptor bot pounces refused head-on into a charge / cancelled by a headbutt |
| BotPounceCancel | raptor bot | "charging" / "headbutted" (last cancelled pounce) |
| BotPounceChargeBlocks / BotPounceHeadbuttCancels | BotServer script | counts |

## Herrerasaurus model (HerreraModelData 1.0 / SkinCatalog 1.4)
| Attribute | On | Meaning |
|---|---|---|
| Species / DisplayName / HerreraModelVersion | herrera model | "Herrera" / "Herrera" / "1.0": HerreraModelData 1.0 (moves off; T-Rex gameplay attributes inherited) |
| DisplayHerreraVersion | Workspace.DinoArcade_Herrera + Herrera_Display | "1.0": Studio-only herrera display model |

## Herrerasaurus scurry (ScurryPose 1.0 / IdleAnimation 1.31 / ScurryHitbox 1.0 / HerreraModelData 1.1)
| Attribute | On | Meaning |
|---|---|---|
| GaitScurry / ScurryPoseVersion | herrera model | true / "1.0": IdleAnimation uses ScurryPose instead of WalkPose (idle stays two-legged) |
| ScurryPoseEnabled | dino model | default (nil) on; false = the WalkPose path even with GaitScurry |
| Scurry* tuning (BodyPitch -24, Neck 6, Head 16, Jaw -3, ArmTuck 30, LegTuck 48, Knee -48, Foot 24, Tail1..5 26/4/8/14/20, ArmSwing 34, ArmSprawl 18, ArmLiftSprawl 10, LegSwing 30, LegSprawl 16, KneeLift -34, FootLift 20, BodyYaw 11, BodyRoll 4, NeckYaw -9, HeadYaw -6, TailWhip 8, TailWhipGrow 4, TailLag 0.75, Bounce 0.12, Stride 3.2, MaxHz 5) | dino model (override) | ScurryPose.Defaults: degrees, studs at scale 1, stride studs per cycle, max steps per second |
| ScurryState / ScurryBlend / ScurryHz / ScurryDrop | dino model (client) | "off" / "noGeo" / "idle" / "blend" / "scurry"; blend 0..1; step rate; RootJoint ground-fit drop (studs) |
| ScurryHitboxEnabled / ScurryHitboxVersion | ScurryHitbox script | default true / "1.0" |
| ScurryHitboxState / ScurryHitboxCount / ScurryHitboxBlend / ScurryHitboxDrop | herrera model (server) | "ready" / "noPose" / "noGeo"; boxes moved; crouch weight 0..1; Torso box centre drop at full crouch (studs) |

## Herrerasaurus kit — climbing (HerreraModelData 1.2 / TreeTopServer 1.0 / ClimbServer 1.0 / ClimbTest 1.8 / ClimbPose 1.0 / IdleAnimation 1.32 / ScurryHitbox 1.1)
| Attribute | On | Meaning |
|---|---|---|
| DinoMaxHealth / MoveRunSpeed / MoveWalkSpeed / CameraStartZoom / TurnLimitRate | herrera model | 40 / 90 / 48 / 16 / 540 |
| SlashEnabled / SlashCharges / SlashRefill / SlashDist / SlashTime / SlashDamage / SlashBleedDps / SlashBleedTime / SlashBurstMul / SlashBurstTime / SlashDiveRange / SlashDiveCone / SlashReach | herrera model | true / 2 / 4 s / 12.5 studs (scale 1) / 0.3 s / 8 / 3 per s / 4 s / x1.4 / 0.5 s / 20 studs / 35 deg / 2 studs (used from SlashServer 1.0) |
| ClimbEnabled / ClimbSpeed / ClimbGrabDist / ClimbTopGap / ClimbHopSpeed | herrera model | true / 10 studs/s / 1.5 / 2 / 12 (scale 1) |
| ClimbHeadReach / ClimbHopTime | herrera model (override) | ClimbTest defaults 4.5 studs (scale 1) / 0.35 s |
| ClimbBodyPitch / ClimbRoll / ClimbBodyIn / ClimbStride | herrera model (override) | ClimbPose defaults 90 / 6 deg / 1.2 / 2.4 studs |
| ClimbTestVersion / ClimbLocalState / ClimbReason / ClimbTreeLocal / ClimbInputSource / ClimbTrunkCount | herrera model (owner client) | "1.8"; ground / climbing / clinging / top; ClimbLogic reason; tree name; "inputAction" / "controlModule" / "none"; trunk parts in the ray filter |
| ClimbState / ClimbTree / ClimbAt | herrera model (server) | stamped by ClimbServer from DinoClimbState |
| ClimbServerEnabled / ClimbServerVersion / ClimbServerResult | ClimbServer script | default true / "1.0" / last check result (ok / badArg / disabled / dead / menu / noTree / far) |
| ClimbPoseEnabled / ClimbPoseBlend | herrera model | default on / client blend 0..1 |
| ScurryHitboxClimb | herrera model (server) | climb box weight 0..1 |
| TreeTopEnabled / TreeTopVersion / TreeTopState / TreeTopTrees / TreeTopCountJungle / TreeTopCountPine / TreeTopCountPalm | TreeTopServer script | default true / "1.0" / state / trees / proxies per kind |
| TreeTopOf / TreeTopKind / TreeTopTopY | tree-top proxy | tree name / jungle / pine / palm / top surface Y |
| TreeTopBody | herrera model | true: HRP in the HerreraBody collision group |
| SpeciesHerreraEnabled / SpeciesHerreraTemplate | SpeciesServer script | default true / template state |
| HerreraScale / RaptorScaleHerreraEnabled | RaptorScale script | 2 / default true |

## Herrerasaurus kit — slash (SlashServer 1.2 / SlashTest 1.2 / SprintTest 1.12 / SlashPose 1.0 / IdleAnimation 1.33 / SlashFX 1.0 / AbilityBar 1.14 / MainMenu 1.9)
| Attribute | On | Meaning |
|---|---|---|
| SlashChargesNow / SlashChargesMax / SlashRefillStart / SlashRefillAt | herrera (server) | charges; refill window (server times, 0 when full) |
| SlashKind / SlashFrom / SlashDir / SlashTo / SlashDashTime / SlashDiveTarget / SlashDiveCheck / SlashCount / SlashStartedAt | herrera (server) | the accepted dash (path, time, dive target / check: ok / none / badTarget / self / ko / far / notBelow) |
| SlashServerResult / SlashServerResultAt | herrera (server) | ok / badArg / dead / disabled / menu / stunned / pinned / busy / empty / noTree |
| SlashHitResult / SlashHitGap / SlashHitDamage / SlashHitTarget / SlashHitCount / SlashHitAt | herrera (server) | hit / noDash / used / badTarget / self / ko / far; studs to the path; last hit |
| SlashBurstMul / SlashBurstUntil / SlashEndedAt | herrera (server) | speed burst after the dash (SprintTest 1.12) |
| SlashHitBy / SlashTakenDamage / SlashTakenAt / SlashBleedUntil / SlashBleedBy / SlashBleedDps / SlashBleedResult / SlashBleedTickDamage / SlashBleedTickAt | target (server) | hit + bleed (bleeding / shielded) |
| SlashBleedTick | herrera (override) | bleed tick seconds (default 1) |
| SlashServerEnabled / SlashPassThroughEnabled / SlashServerVersion / SlashDashGroup / SlashRequests / SlashHits / SlashBleedTicks | SlashServer script | switches; "1.2"; ready / off / failed; counters |
| SlashTestVersion / SlashLocalState / SlashLocalKind / SlashLocalTarget / SlashInputResult / SlashLastInput / SlashContact / SlashContacts / SlashLocalEndAt / SlashClickBound / SlashPredictedAt / SlashPassThrough / SlashNoCollide | herrera (owner client) | "1.2"; ready / dash / recover; ground / dive / leap; press result; parts moved; no-collide constraints |
| SlashLeftClickEnabled / SlashPassThroughEnabled | herrera | default true |
| SlashPoseEnabled / SlashPoseState / SlashPoseKind / SlashPoseSource | herrera (client) | default on; none / dash / fade; ground / dive; local / server |
| SlashFXEnabled / SlashFXVersion / SlashFXHits / SlashFXTicks | model (client) | default on; attacker "1.0"; target counters |
| SprintSlashBurstEnabled | SprintTest script | default true |
| AbilityBarHerreraEnabled / AbilityBar_Slash / AbilityBar_Hop / AbilityBarSlashPips | AbilityBar script / herrera | default true; stunned / active / empty / ready; ready / ground; "n/max" |
| MainMenuHerreraEnabled | MainMenu script | default true |
| ClimbHopTime | herrera (override) | ClimbTest hop push seconds (0.35) |
| ArenaTouchSlashEnabled / ArenaTouchJumpForAllEnabled / ArenaTouchForceTouch | ArenaTouch script | true / true / unset | ArenaTouch 1.7 switches; ForceTouch = draw the phone layout without a touch screen (Studio test hook) |
| ArenaTouchSlashPips / ArenaTouchJumpLit | character (client) | "n/max" / bool | ArenaTouch 1.7 diagnostics |
| ClimbHopSource | herrera (owner client) | "action" / "humanoid" | ClimbTest 1.11: which input made the last hop |
| AbilityBarJumpNameEnabled | AbilityBar script | true | AbilityBar 1.15: Leap / Hop tiles read JUMP (false = LEAP / HOP) |
| TRexJumpEnabled / TRexJumpVersion / TRexJumpApplied | TRexJump script; character | true / "1.0" / count | TRexJump 1.0: T-Rex jump settings (written only where unset: JumpEnabled true, JumpWindup 0.2, JumpLaunchPower 50, JumpBoost 6, JumpBoostMinSpeed 2, JumpAirHold true, JumpStaminaCost 0, JumpCooldown 1) |
| AbilityBarTRexJumpEnabled | AbilityBar script | true | AbilityBar 1.16: T-Rex JUMP tile (false = row Bite, Ram) |
| ClimbTrunkTopEnabled / ClimbTrunkFollowEnabled | ClimbTest script | true / true | ClimbTest 1.12 switches: trunk end only at the trunk top; follow the climbed trunk's axis |
| ClimbTrunkTopY / ClimbEndCheck / ClimbFollow | herrera (owner client) | studs / "probe", "belowTop" / "on", "off" | ClimbTest 1.12 diagnostics |
| HerreraJumpEnabled / HerreraJump_<Jump setting> / HerreraJumpVersion / HerreraJumpApplied | HerreraJump script; character | true / numbers / "1.0" / count | HerreraJump 1.0 |
| JumpSuppressed | character (owner client) | bool | ClimbTest 1.13 writes (on a tree); JumpTest 1.3 reads (refuse / end the leap) |
| JumpSuppressEnabled / ClimbJumpSuppressEnabled | JumpTest / ClimbTest scripts | true / true | switches |
| HerreraJumpPoseEnabled / HJumpPoseScale / HJumpPitch / HJumpArmReach / HJumpLegTrail / HJumpTailCurl / HJumpPushTime / HJumpReachTime / HJumpLandTime | herrera model | true / 1 / 28 / 100 / 70 / 1 / 0.14 / 0.2 / 0.18 | IdleAnimation 1.34 + HerreraJumpPose 1.0 |
| JumpPoseKind | model (client) | "herrera" / "biped" | IdleAnimation 1.34 diagnostic |
| AbilityBarHerreraJumpEnabled | AbilityBar script | true | AbilityBar 1.17 |
| ArenaTouchJumpHoldEnabled / ArenaTouchJumpHeld | ArenaTouch script / character | true / bool | ArenaTouch 1.8 |
| ClimbThroughEnabled / ClimbTopJumpEnabled | ClimbTest script | true / true | ClimbTest 1.14: climb through the leaves; JUMP on a tree top = the leap |
| ClimbThrough | herrera (owner client) | "off" / "moving" / "done" / "timeout" | ClimbTest 1.14 diagnostic |
| HerreraJumpClockEnabled | herrera model | true | IdleAnimation 1.35: time-driven air pose |
| HJumpHoldReach / HJumpHoldPitch | herrera model | 1 / 0.5 | HerreraJumpPose 1.1: hold the branch reach the whole jump (0 = 1.0 falling pose) |
| HERRERA_STATS (module flag) | SkillTree | true | SkillTree 1.37: per-dino row names / steps + Tree Stalker / Blood Frenzy |
| LabNameForEnabled / LabNameFor | Lab script / player | true / "<id>=<name>" | Lab 1.9 |
| SkillEffectsHerreraEnabled | SkillEffects script | true | SkillEffects 1.26 |
| SkillEffectsDino | character | "Herrera" / "" | SkillEffects 1.26 diagnostic |
| SkillBase_SlashRefill / SlashCharges / SlashBleedDps / SlashBleedTime / SlashDiveRange / ClimbSpeed | herrera | 4 / 2 / 3 / 4 / 20 / 10 (model values) | SkillEffects 1.26 bases |
| SlashDiveRefill / SlashDiveStun / SlashBleedBonus / SlashKillRefill / SlashFrenzyMul | herrera | false / 0 / 0 / false / 1 | SkillEffects 1.26 writes, SlashServer 1.3 reads |
| TreeTopHidden | herrera | false | SkillEffects 1.26 writes, TreeTopHide 1.0 reads |
| SlashSkillsEnabled / SlashSkillEvents | SlashServer script | true / count | SlashServer 1.3 |
| SlashFrenzyRange | herrera (optional) | 40 | SlashServer 1.3 |
| SlashFrenzyUntil / SlashFrenzyActive | herrera | server time / bool | SlashServer 1.3 (SprintTest 1.13 reads Until) |
| SlashBleedDealt / SlashBleedDealtAt | herrera (attacker) | damage / server time | SlashServer 1.3 (SkillEffects 1.26 lifesteal) |
| SlashSkillLast | herrera | "diveRefill" / "diveStun" / "bleedBonus" / "killRefill" | SlashServer 1.3 diagnostic |
| SprintFrenzyEnabled | SprintTest script | true | SprintTest 1.13 |
| TreeTopHideEnabled / TreeTopHideVersion / TreeTopHidCount | TreeTopHide script (+ player version) | true / "1.0" / count | TreeTopHide 1.0 |
| HERRERA_PARTS (module flag) | SkillTree | true | SkillTree 1.38 |
| SkillEffectsHerreraPartsEnabled | SkillEffects script | true | SkillEffects 1.27 |
| IronClawEnabled / IronClawDamageMul / IronClawSpeedMul / IronClawDust | herrera | false / 1 / 1 / false | SkillEffects 1.27 (Iron Claw, slotted) |
| PlatingEnabled / PlatingRearMul | herrera | false / 1 | SkillEffects 1.27 (Back Plating) |
| SiphonEnabled / SiphonRate / SiphonRange / SiphonKillHeal | herrera | false / 0 / 0 / 0 | SkillEffects 1.27 (Blood Siphon) |
| GliderEnabled / GliderFall / GliderDrop / GliderDropMul / GliderBurst | herrera | false / 0 / false / 1 / 0 | SkillEffects 1.27 (pass 2 reads them) |
| QuillEnabled / QuillCount / QuillDamage / QuillRange / QuillCooldown | herrera | false / 0 / 0 / 0 / 0 | SkillEffects 1.27 (pass 2) |
| SmokeEnabled / SmokeRadius / SmokeTime / SmokeRunMul / SmokeSlowMul / SmokeCooldown | herrera | false / 0 / 0 / 1 / 1 / 0 | SkillEffects 1.27 (pass 2) |
| StrobeEnabled / StrobeAngle / StrobeRange / StrobeDaze / StrobeDazedMul / StrobeCooldown | herrera | false / 0 / 0 / 0 / 1 / 0 | SkillEffects 1.27 (pass 2) |
| BreakerEnabled / BreakerPush / BreakerCooldown / BreakerImmune | herrera | false / 0 / 0 / 0 | SkillEffects 1.27 (pass 2) |
| SiphonBleeding / SiphonHealAt / SiphonKillAt | herrera | count / server time | SkillEffects 1.27 diagnostics |
| HerreraPartsServerEnabled / HerreraParts_<id>Enabled / HerreraPartsServerVersion | HerreraPartsServer script | true / true / "1.1" | HerreraPartsServer 1.1 |
| HerreraPartsBuilt | herrera | "<id>=<pieces>,..." | HerreraPartsServer diagnostic |
| HPartRole / HPartBaseColor | part look pieces | role / Color3 | HerreraPartsServer (read by HerreraPartsFX) |
| HPartsOldTransparency | Torso_quill1..7 | number | HerreraPartsServer (quills hidden) |
| HerreraPartsFXEnabled / HerreraPartsFXVersion / HerreraPartsFXEvents | HerreraPartsFX script | true / "1.0" / count | HerreraPartsFX 1.0 |
| SlashIronClawEnabled / SlashIronClawMul | SlashServer script / herrera | true / number | SlashServer 1.4 |
| SprintIronClawEnabled | SprintTest script | true | SprintTest 1.14 |
| IronClawPoseMul / SlashPoseIronClawEnabled | herrera model | 1.35 / true | SlashPose 1.1 |
| BoneCrestPlatingEnabled | BoneCrest module | true | BoneCrest 1.3 |
| PlatingHits / PlatingLastMul / PlatingHitAt | herrera (victim) | count / mul / server time | BoneCrest 1.3 |
| HERRERA_PASS2_SOON (module flag) | SkillTree | true | SkillTree 1.39: pass-2 parts SOON |
| HERRERA_PASS2_SOON = false (module flag) | SkillTree | false | SkillTree 1.40: pass-2 parts live |
| HerreraMovesServerEnabled / HerreraMoves_quillsEnabled / _smokeEnabled / _strobeEnabled / _breakerEnabled / _gliderEnabled / HerreraMovesModeRulesEnabled | HerreraMovesServer script | true | HerreraMovesServer 1.0 |
| QuillServerResult / SmokeServerResult / StrobeServerResult / BreakerServerResult (+ ...ResultAt) | herrera | "ok" / "badArg" / "dead" / "disabled" / "menu" / "stunned" / "pinned" / "dazed" / "notStunned" / "cooldown" | HerreraMovesServer 1.0 |
| QuillReadyAt / SmokeReadyAt / StrobeReadyAt / BreakerReadyAt | herrera | server time | HerreraMovesServer 1.0 |
| QuillResult / QuillTarget / QuillShot / QuillAimEnd / QuillFlightTime / QuillStartedAt / QuillLanded / QuillTotalDamage / QuillLandedAt | herrera | "hit"/"miss" / name / count / Vector3 / s / time / count / damage / time | HerreraMovesServer 1.0 |
| QuillHitBy / QuillHitAt | target | name / time | HerreraMovesServer 1.0 |
| SmokeCenter / SmokeRadiusNow / SmokeUntil / SmokeStartedAt | herrera | Vector3 / studs / time / time | HerreraMovesServer 1.0 |
| SmokeHidden | herrera | true inside its own cloud | HerreraMovesServer 1.0 (read by BotServer 1.22, TreeTopHide 1.1) |
| SmokeRunUntil | herrera | cloud end / 0 | HerreraMovesServer 1.0 (SprintTest 1.15) |
| SmokeSlowUntil / SmokeSlowMul | enemy player | cloud end or 0 / 0.75 | HerreraMovesServer 1.0 (SprintTest 1.15) |
| SmokeSlowed / SmokeLostAt | bot | bool / time | HerreraMovesServer 1.0 |
| StrobeStartedAt / StrobeAt / StrobeHits | herrera | time / time / count | HerreraMovesServer 1.0 |
| DazedUntil / DazedDamageMul / DazedBy / DazedAt | any dino | time / 1 or 1.2 / name / time | HerreraMovesServer 1.0 (refused "dazed" by the attack servers; mul read by BoneCrest 1.4, SlashServer 1.5, HeadbuttServer 1.11, HookServer 1.7, quills) |
| BreakerAt / BreakerPushed | herrera | time / count | HerreraMovesServer 1.0 |
| StunBreakImmuneUntil | herrera | time | HerreraMovesServer 1.0 (damage 0) |
| StunBreakBlocked | herrera | count | BoneCrest 1.4 |
| Gliding / GlideStartedAt / GlideEndedAt | herrera | bool / time / time | HerreraMovesServer 1.0 |
| GliderTestEnabled | GliderTest script | true | GliderTest 1.0 |
| GliderTestVersion / GlideLocal / GlideLocalReason / GlideCount / GlideFallSpeed | herrera (owner client) | | GliderTest 1.0 |
| HerreraMovesFXEnabled / HerreraMovesFXVersion / HerreraMovesFXEvents | HerreraMovesFX script | true / "1.0" / count | HerreraMovesFX 1.0 |
| GlidePoseEnabled / StrobePoseEnabled / GlideArmRoll / GlideArmPitch / GlideLegTrail / GlideTailKeep / GlidePitch | herrera model | true / true / 55 / 20 / 45 / 0.2 / 14 | HerreraMovesPose 1.0 |
| GlidePoseBlend / StrobePoseState | herrera model (client) | 0-1 / "none"/"rear" | IdleAnimation 1.36 |
| SlashDazeEnabled / SlashGlideEnabled | SlashServer script | true | SlashServer 1.5 |
| SlashGlideDive / SlashGlideBurstCount | herrera | bool / count | SlashServer 1.5 |
| SlashGlideDiveEnabled | SlashTest script | true | SlashTest 1.4 |
| BiteDazeEnabled / PounceDazeEnabled / HeadbuttDazeEnabled / RamDazeEnabled / HookDazeEnabled / InkDazeEnabled / MineDazeEnabled / TetherDazeEnabled / ScreechDazeEnabled | each server script | true | BiteServer 1.9, PounceServer 1.12, HeadbuttServer 1.11, RamServer 1.2, HookServer 1.7, InkServer 1.5, MineServer 1.7, TetherServer 1.2, ScreechServer 1.10 |
| BoneCrestHerreraMovesEnabled | BoneCrest module | true | BoneCrest 1.4 |
| BotDazeEnabled / BotSmokeEnabled | BotServer script | true | BotServer 1.22 |
| BotDazedSkips / BotSmokeDrops | bot + BotServer script | count | BotServer 1.22 |
| SprintSmokeEnabled | SprintTest script | true | SprintTest 1.15 |
| TreeTopHideSmokeEnabled | TreeTopHide script | true | TreeTopHide 1.1 |
| MechaButtonsHerreraEnabled | MechaButtons script | true | MechaButtons 1.24 |
| AbilityBarHerreraPartsEnabled | AbilityBar script | true | AbilityBar 1.18 |
| HerreraPartsGlideOpenEnabled / HPartOpen | HerreraPartsServer script / HPart_glider | true / bool | HerreraPartsServer 1.2 |
| SkillLoadoutKeepTestEnabled | SkillServer script | true | SkillServer 1.8 |
| SkillLoadoutRestored | player | "saved" / "" | SkillServer 1.8 |
| SkillSaveRaceFixEnabled | SkillServer script | true | SkillServer 1.8 |
| HerreraMovesFX_SmokePuffs / _SmokePuffScale / _SmokeOwnTransparency / _SmokeOtherTransparency | HerreraMovesFX script | 260 / 2.2 / 0.4 / 0 | HerreraMovesFX 1.1 |
| HERRERA_TUNE_1 / HERRERA_QUILL_COUNTS / HERRERA_SMOKE_RADIUS (module flags) | SkillTree | true / {3,4,5,6} / 28 | SkillTree 1.41 |
| HeadbuttRefill | pachy model | 3 (was 5) | PachyModelData 1.3 |
| HeadbuttDashChargeEnabled / HeadbuttDashChargeMul | HeadbuttServer script | true / 1.5 | HeadbuttServer 1.12 |
| HeadbuttHitDashCharge / HeadbuttHitDashMul | pachy | bool / mul | HeadbuttServer 1.12 |
| ALL_UNLOCKED (module flag) | SkinCatalog | true | SkinCatalog 1.5 |
| ArenaSpawnsEnabled / ArenaSpawnServerVersion / ArenaSpawnMode / ArenaSpawnPoints / ArenaSpawnMoves | ArenaSpawnServer script | true / "1.0" / mode / count / count | ArenaSpawnServer 1.0 |
| ArenaSpawnIndex / ArenaSpawnReason / ArenaSpawnAt | player | n / "play"/"respawn"/"join" / time | ArenaSpawnServer 1.0 |
| ArenaSpawnIndex | Workspace.ArenaSpawns parts | 1-8 | tools/arena_spawns_install.luau |
| ArenaSpawnNearEnabled / ArenaSpawnNearMaxPlayers | ArenaSpawnServer script | true / 4 | ArenaSpawnServer 1.1 |
| ArenaSpawnKind / ArenaSpawnNearTo | player | "near"/"ring" / name | ArenaSpawnServer 1.1 |
| HERRERA_SIPHON_PASSIVE / HERRERA_IRONCLAW_PASSIVE (module flags) | SkillTree | true / true | SkillTree 1.42 |
| SkillEffectsHerreraPassiveEnabled | SkillEffects script | true | SkillEffects 1.28 |
| HERRERA_PLATING_PASSIVE (module flag) | SkillTree | true | SkillTree 1.42 |
| HerreraMovesFXSmokeOutlineEnabled / HerreraMovesFX_SmokeOwnOutlineTransparency / _SmokeOutlineTransparency | HerreraMovesFX script | true / 0.92 / 0.15 | HerreraMovesFX 1.2 |
| SquadId / SquadLeftReason | player | "" or "<userId>_<n>" / "leave"/"switch"/"menu"/"quit"/"dissolved" | SquadServer 1.0 |
| SquadInviteFrom / SquadInviteFromName / SquadInviteUntil | player | UserId / name / server time | SquadServer 1.0 |
| SquadInvitedAt_<userId> | player (sender) | server time | SquadServer 1.0 |
| SquadResult / SquadResultAt | player | result / server time (last) | SquadServer 1.0 |
| SquadTestId | model (ArenaPvP test target) | squad id | SquadServer 1.0 test hook |
| SquadsLive | ReplicatedStorage | bool | SquadServer 1.0 |
| SquadServerEnabled / SquadServerVersion / SquadServerMode / SquadRequests / SquadSquads | SquadServer script | true / "1.0" / mode / count / count | SquadServer 1.0 |
| <Script>SquadEnabled / <Script>SquadSkips (Bite/Pounce/Slash/Headbutt/Hook/Roar/Ink/Tether/Mine/Screech/HerreraMovesServer, SkillEffects) | each script | true / count | Squads S2 (MDA-159) |
| BiteClaimResult / PounceClaimResult / SlashHitResult / HeadbuttHitResult "squad", SlashDiveCheck "squad" | character | result | Squads S2 |
| BiteTestSquadEnabled / PounceTestSquadEnabled / SlashTestSquadEnabled / HeadbuttTestSquadEnabled / TreeTopHideSquadEnabled | each script | true | Squads S3 (MDA-160) |
| MedStationSquadHealEnabled | MedStationServer script | true | MedStationServer 1.2 |
| MedSquadInside / MedSquadHealed | character (squadmate) | bool or nil / HP | MedStationServer 1.2 |
| ArenaSpawnSquadEnabled | ArenaSpawnServer script | true | ArenaSpawnServer 1.2 |
| ArenaSpawnKind "squad" | player | | ArenaSpawnServer 1.2 |
| SquadHUDEnabled | SquadHUD script | true | SquadHUD 1.0 |
| SquadHUDVersion / SquadHUDPanel / SquadHUDRows / SquadHUDInvite / SquadHUDLastPress | player (client) | "1.0" / "open"/"closed" / count / "shown"/"hidden" / last press | SquadHUD 1.0 |
| CaltropEnabled / CaltropCount / CaltropRadius / CaltropTime / CaltropHidden / CaltropBleedDps / CaltropBleedTime / CaltropSlowMul / CaltropSlowTime / CaltropCooldown | character | bool / 6,10 / 5,7 / 8,14 s / star bool / 3 / 3 s / 0.7 / 1 s / 16 s | SkillTree 1.43 -> SkillEffects 1.30 |
| GooEnabled / GooToss / GooRadius / GooTime / GooCount / GooSlowMul / GooCooldown / GooAssistAngle / GooAssistMin / GooAssistMax | character | bool / 30 / 8,11 / 5,8 s / 1,2 / 0.6 / 14 s / 30 deg / 15 / 45 studs | SkillTree 1.43 -> SkillEffects 1.30 |
| HerreraAdrenEnabled / AdrenalineSlashRefill | character | bool / star bool | SkillEffects 1.30 |
| SkillEffectsHerreraPass3Enabled | SkillEffects script | true | SkillEffects 1.30 |
| CaltropDroppedAt / CaltropHits | character (owner) | server time / count | HerreraMovesServer 1.2 |
| CaltropBleedUntil / CaltropBleedBy / CaltropHitAt / CaltropBleedTickAt / CaltropSlowMul / CaltropSlowUntil | character or bot (target) | server time / name / server time / server time / mul / server time | HerreraMovesServer 1.2 |
| GooLand / GooAssistTarget / GooFiredAt | character (owner) | Vector3 / name or "" / server time | HerreraMovesServer 1.2 |
| GooSlowMul / GooSlowUntil | character (target) | mul / server time | HerreraMovesServer 1.2 |
| Patch_<UserId>: Owner / OwnerUserId / Until / Hidden / Scale / Spikes / DroppedAt | ReplicatedStorage.CaltropPatches Configuration | name / id / time / bool / scale / JSON [[x,y,z,used]] / time | HerreraMovesServer 1.2 |
| HerreraMoves_caltropsEnabled / HerreraMoves_gooEnabled / HerreraMoves_gooAssistEnabled / CaltropDrops / CaltropTriggers / GooShots | HerreraMovesServer script | true / count | HerreraMovesServer 1.2 |
| AdrenalineHerreraLookOff / SlashRefillAllAt | AdrenalineServer script / character | bool / server time | AdrenalineServer 1.5 |
| SlashSkillLast "adrenRefill" | character | | SlashServer 1.7 |
| SprintPass3SlowEnabled / MoveSpeedParts "caltrop" / "goo" | SprintTest script / character | true / names | SprintTest 1.16 |
| AbilityBarHerreraPass3Enabled / MechaButtonsHerreraPass3Enabled | each script | true | AbilityBar 1.19 / MechaButtons 1.25 |
| HerreraPartsFluidEnabled / HPartRole "fluid" | HerreraPartsServer script / part | true / role | HerreraPartsServer 1.3 |
| HerreraMovesFXCaltropsEnabled | HerreraMovesFX script | true | HerreraMovesFX 1.3 |
| ArmGap / ArmFly | ReplicatedStorage.CaltropPatches Configuration | 0.035 / 0.42 s (0 / 0 with the switch off) | HerreraMovesServer 1.3 |
| HerreraMoves_caltropArmOnLandEnabled | HerreraMovesServer script | true | HerreraMovesServer 1.3 |
| HerreraMovesFXCaltropDropEnabled / HerreraMovesFXCaltropKickEnabled / CaltropFlights / CaltropKicks | HerreraMovesFX script | true / true / count / count | HerreraMovesFX 1.4 |
| MainMenuHPartsEnabled | MainMenu script | true | MainMenu 1.11 |
| SkillTree.RAPTOR_BLADE_STAT | SkillTree module | true | SkillTree 1.44 |
| DinoMaxHealth / MoveWalkSpeed / MoveRunSpeed / CameraStartZoom / TurnLimitRate | teno model | 150 / 30 / 52 / 24 / 240 | TenoModelData 1.1 |
| TenoAttackEnabled / TenoPoseEnabled | teno model | true / true (read by TenoAttackServer / TenoPose, Tasks 5–7) | TenoModelData 1.1 |
| TenoScratchDamage / TenoScratchGap / TenoScratchReach / TenoScratchShove | teno model | 8 / 0.5 s / 5.5 (x scale) / 6 | TenoModelData 1.1 |
| TenoSlamDamage / TenoSlamCharges / TenoSlamRefill / TenoSlamHoldMin / TenoSlamRange / TenoSlamArc / TenoSlamToss / TenoSlamStun / TenoSlamDropTime | teno model | 40 / 3 / 8 s / 0.22 s / 15 (x scale) / 220° / 35 studs / 1 s / 0.13 s | TenoModelData 1.1 |
| JumpEnabled / JumpWindup / JumpLaunchPower / JumpBoost / JumpBoostMinSpeed / JumpAirHold / JumpStaminaCost / JumpCooldown | teno model | true / 0.28 / 54 / 14 / 2 / true / 0 / 1 | TenoModelData 1.1 |
| TenoScratchDamage / TenoSlamDamage in ATTACK_KEYS | StatSheet module | +1 / +2 per Attack point | StatSheet 1.4 |
| SpeciesTenoEnabled / SpeciesTenoTemplate | SpeciesServer script | default true / "ready" / "missing <reason>" / "off" | SpeciesServer 1.5 |
| RaptorScaleTenoEnabled / TenoScale | RaptorScale script | true / 2 | RaptorScale 1.4 |
| MainMenuTenoEnabled | MainMenu script | true (read at start) | MainMenu 1.12 |
| TenoPoseEnabled / TenoLeapAirBlend / TenoLeapLandTime / TenoScratchUp / TenoScratchDown / TenoScratchRecover / TenoSlamRecover / TenoHoldRise | teno model (TenoPose defaults) | true / 0.34 / 0.4 / 0.12 / 0.10 / 0.25 / 0.7 / 0.55 | TenoPose 1.0 |
| JumpPoseKind adds "teno"; TenoPoseState / TenoPoseSource | character (each client) | "none" / "hold" / "scratch" / "slam"; "local" / "server" / "off" | IdleAnimation 1.37 |
| TenoAttackServerEnabled / TenoAttackModeRulesEnabled / TenoAttackSquadEnabled | TenoAttackServer script | true / true / true | TenoAttackServer 1.0 |
| TenoAttackServerVersion / TenoAttackRequests / TenoAttackScratches / TenoAttackSlams / TenoAttackHits / TenoAttackBucked / TenoAttackSquadSkips / TenoAttackMode | TenoAttackServer script | diagnostics | TenoAttackServer 1.0 |
| TenoSlamChargesMax / TenoSlamLeft / TenoSlamRefillStart / TenoSlamRefillAt | character (server) | 3 / 0..3 / server times (0 = full) | TenoAttackServer 1.0 |
| TenoHoldSince / TenoScratchAt / TenoScratchHitAt / TenoScratchHits / TenoScratchTargets / TenoSlamAt / TenoSlamHold / TenoSlamImpactAt / TenoSlamPoint / TenoSlamHits / TenoSlamBucked / TenoSlamTargets / TenoSlamBuckedNames | character (server) | stamps / counts / "|"-joined names | TenoAttackServer 1.0 |
| TenoAttackServerResult / TenoAttackServerResultAt / TenoScratchCount / TenoSlamCount / TenoAttackServerVersion | character (server) | "ok" / "emptyScratch" / refusal; time; counts | TenoAttackServer 1.0 |
| TenoTossResult | tossed bot | "tossed" / "stunOnly" | TenoAttackServer 1.0 |
| TenoLeftClickEnabled | character | true (false = R2 / touch only) | TenoAttackTest 1.0 |
| TenoLocalState / TenoLocalAt / TenoLocalHold / TenoInputResult / TenoLastInput / TenoClickBound / TenoNoChargeAt / TenoAttackTestVersion | character (owner client) | "none" / "press" / "hold" / "scratch" / "slam"; time; seconds; result; source; bool; time | TenoAttackTest 1.0 |
| TenoFXEnabled / TenoFXVersion / TenoFXEvents / TenoFXLast | TenoFX script | true / "1.0" / count / "scratch" / "slam" / "land" / "launch" | TenoFX 1.0 |
| ArenaTouchTenoEnabled / ArenaTouchTenoPips; ArenaTouchMainButton adds "Teno" | ArenaTouch script / character | true / "n/max" | ArenaTouch 1.9 |
| AbilityBarTenoEnabled / AbilityBar_TenoAttack / AbilityBarTenoPips | AbilityBar script / character | true / state / "n/max" | AbilityBar 1.20 |
| TenoSlamDamage | teno model | 20 (was 40 in 1.1) | TenoModelData 1.2 |
| TenoFXLeapEnabled | TenoFX script | false (true = 1.0 leap dust / landing ring / shake) | TenoFX 1.1 |
| SkillTree.TENO_STATS | SkillTree module | true | SkillTree 1.45 |
| TenoChargeMul1 / TenoChargeMul2 / TenoChargeNoShove / TenoChargeBump / TenoChargeBumpStun | teno character (SkillEffects) | 1.1 / 1.2 / true / 10 / 0.5 when bought (off 1 / 1 / false / 0 / 0) | SkillEffects 1.31 |
| TenoBraceMul / TenoBraceNoStun / TenoBraceStack / TenoBraceHeal | teno character (SkillEffects) | 0.8 / true / 3 / 0.05 when bought (off 1 / false / 0 / 0) | SkillEffects 1.31 |
| TenoBuckBonus / TenoBuckFree / TenoBuckImmune / TenoBuckDps | teno character (SkillEffects) | 10 / true / 2 / 3 when bought (off 0 / false / 0 / 0) | SkillEffects 1.31 |
| SkillEffectsTenoEnabled; SkillStunTrimmed adds "braced" | SkillEffects script / character | true | SkillEffects 1.31 |
| TenoStatsServerEnabled / TenoStatsServerVersion / TenoStatsBumps / TenoStatsRepelled / TenoStatsTicks | TenoStatsServer script | true / "1.0" / counts | TenoStatsServer 1.0 |
| TenoChargeLevel / TenoChargeMul / TenoBumpCount / TenoBumpLast | teno character (server) | 0-2 / 1-1.2 / count / name | TenoStatsServer 1.0 |
| TenoBraceHits / TenoBraceBonus / TenoBraceRefunded / TenoBraceHealed | teno character (server) | count / damage / total / last heal | TenoStatsServer 1.0 |
| TenoLatchedCount / TenoLatchImmuneUntil / TenoBuckTicks | teno character (server) | count / server time / count | TenoStatsServer 1.0 |
| HeadbuttShoveEnabled (written false / nil) | teno character | false while charged (II) or holding with Brace II | TenoStatsServer 1.0 |
| TenoAttackStatsEnabled / TenoSlamFree | TenoAttackServer script / character | true / bool | TenoAttackServer 1.1 |
| TenoAttackTestBuckEnabled | TenoAttackTest script | true | TenoAttackTest 1.1 |
| SprintTenoChargeEnabled; MoveSpeedParts adds "charge" | SprintTest script / character | true | SprintTest 1.17 |
| SlashDamage / SlashBleedDps | herrera model | 7 / 2 (were 8 / 3) | HerreraModelData 1.3 |
| TenoLeapSmoothEnabled / TenoLeapAirBlend2 / TenoLeapReachStart / TenoLeapReachTime / TenoLeapReach / TenoLeapLandIn / TenoLeapLandTime2 / TenoLeapFilterRate | teno model (TenoPose defaults) | true / 0.4 / 0.25 / 0.35 / 0.45 / 0.35 / 0.55 / 16 (smooth on: TenoLeapLandTime read as TenoLeapLandTime2) | TenoPose 1.1 |
| IdleAnimationVersion | model | "1.38" | IdleAnimation 1.38 |
| TenoModelVersion / RigHipHeight | teno model | "1.3" / 3.381 (were "1.2" / 3.298) | TenoModelData 1.3 |
| LabHPartsEnabled | Lab script (StarterPlayerScripts) | true (false = Lab 1.9: only Mecha_* children refresh the stage) | Lab 1.10 |
| LabVersion | player (this client) | "1.10" | Lab 1.10 |
| TenoSlamDamage / TenoSlamStun | teno model | 15 / 0.5 (were 20 / 1) | TenoModelData 1.4 |
| TenoSlamReach / TenoSlamAimMax / TenoSlamCone | teno model | 18.5 (× scale) / 35 / 70 | TenoModelData 1.4, TenoAttackServer 1.2 |
| TenoAttackRearAimEnabled; TenoAttackAimMode | TenoAttackServer script | true; "aim" / "arc" | TenoAttackServer 1.2 |
| TenoSlamAimYaw / TenoSlamAimTarget / TenoSlamFrontLatched | teno character | degrees (+ left) / name / count | TenoAttackServer 1.2 |
| TenoSlamExtraCharges | teno character | 0 / 1 (Buck Off ★) | SkillEffects 1.32 |
| TenoLocalSlamYaw; TenoAttackTestAimEnabled | teno character (owner); TenoAttackTest script | degrees; true | TenoAttackTest 1.2 |
| TenoSlamYawEnabled | teno model (TenoPose default) | true | TenoPose 1.2 |
| ArenaTouchTeno4thPip / AbilityBarTeno4thPip | ArenaTouch / AbilityBar scripts | true / true | ArenaTouch 1.10 / AbilityBar 1.21 |
| SkillEffectsTenoChargeEnabled | SkillEffects script | true | SkillEffects 1.32 |
| SkillTree.TENO_STATS_2 | SkillTree module | true | SkillTree 1.50 |
| TenoSurvivorKillHeal / TenoSurvivorNearHeal / TenoSurvivorNearRange / TenoSurvivorRefill | teno character (SkillEffects) | 0.15 (I) / 0.25 (II+); 0.10 / 25 (III+); true (★) (off 0 / 0 / 0 / false) | SkillEffects 1.34 |
| TenoHeavyBonus / TenoHeavyRefillMul / TenoHeavyReachMul / TenoHeavySlow / TenoHeavySlowTime | teno character (SkillEffects) | 3 / 0.75 (II+) / 1.2 (III+) / 0.3 / 3 (★) (off 0 / 1 / 1 / 0 / 0) | SkillEffects 1.34 |
| TenoClawBonus / TenoClawCone / TenoClawGap / TenoClawSlow / TenoClawSlowTime | teno character (SkillEffects) | 3 / 130 (II+) / 0.35 (III+) / 0.3 / 1.5 (★) (off 0 / 0 / 0 / 0 / 0) | SkillEffects 1.34 |
| SkillEffectsTenoStats2Enabled | SkillEffects script | true | SkillEffects 1.34 |
| TenoAttackStats2Enabled; TenoAttackSlows / TenoAttackAddCharges; BindableEvent TenoAddCharge | TenoAttackServer script | true; counts | TenoAttackServer 1.3 |
| TenoSlowUntil / TenoSlowMul | slowed player character | server time / 0.7 | TenoAttackServer 1.3 (read by SprintTest 1.18) |
| TenoSlowed | slowed bot | true while its WalkSpeed is scaled | TenoAttackServer 1.3 |
| TenoAttackTestClawGapEnabled | TenoAttackTest script | true | TenoAttackTest 1.3 |
| SprintTenoSlowEnabled; MoveSpeedParts adds "tenoSlow" | SprintTest script / character | true | SprintTest 1.18 |
| TenoStatsSurvivorEnabled; TenoStatsSurvivorHeals | TenoStatsServer script | true; count | TenoStatsServer 1.1 |
| TenoSurvivorHeals / TenoSurvivorLast | teno character (server) | count / "kill" / "near" | TenoStatsServer 1.1 |
| SkillTree.TENO_PARTS / SkillTree.TENO_PARTS_SUPPORT_SOON | SkillTree module | true / true (build 1: tbellow / tchallenge / tmud soon) | SkillTree 1.49 |
| TenoGrabEnabled / Range / Fling / Damage / Stun / Big / Crash / CrashRadius / Cooldown (prefix TenoGrab) | teno character (SkillEffects) | true / 12 / 30 (II 45) / 8 / 1 / III true / ★ 8 / ★ 8 / 16 when bought + slotted (off false / 0 / false / 0) | SkillEffects 1.33 |
| TenoMortarEnabled / Range / Miss / Cone / Damage / Splash / Count / SlowMul / SlowTime / Rubble / Cooldown | teno character (SkillEffects) | true / 60 / 45 / 30 / 12 / 10 (II 14) / 1 (III 2) / 0.7 / 2 / ★ 4 / 14 (off false / 0 / 1 for SlowMul) | SkillEffects 1.33 |
| TenoStompEnabled / Range / Damage / Stun / NoJump / Cooldown | teno character (SkillEffects) | true / 14 (III 20) / 6 / 0.5 (II 1) / ★ 3 / 15 (off false / 0) | SkillEffects 1.33 |
| TenoLeapEnabled / Dist / Damage / Radius / Stun / Charges / Cooldown | teno character (SkillEffects) | true / 40 (II 55) / 10 / 12 / III 0.5 / 1 (★ 2) / 14 (off false / 0) | SkillEffects 1.33 |
| TenoBellow* / TenoChallenge* / TenoMud* (build 2, soon) | teno character (SkillEffects) | off values until build 2 | SkillEffects 1.33 |
| SkillEffectsTenoPartsEnabled | SkillEffects script | true | SkillEffects 1.33 |
| TenoPartsServerEnabled / TenoParts_<id>Enabled; TenoPartsServerVersion | TenoPartsServer script | true / true; "1.0" | TenoPartsServer 1.0 |
| TenoPartsBuilt | teno character | "<id>=<pieces>,..." | TenoPartsServer 1.0 |
| TPartId (Model "TPart_<id>"), TPartRole / TPartBaseColor (pieces) | teno part models | id; role ("jaw", "rock", "heat", ...); colour | TenoPartsServer 1.0 |
| LabTPartsEnabled | Lab script | true | Lab 1.11 |
| MainMenuTPartsEnabled | MainMenu script | true | MainMenu 1.15 |
| TenoMovesServerEnabled / TenoMoves_<id>Enabled / TenoMovesModeRulesEnabled / TenoMovesServerSquadEnabled | TenoMovesServer script | true each | TenoMovesServer 1.0 |
| TenoMovesServerVersion / TenoMovesMode / TenoMovesGrabs / TenoMovesMortars / TenoMovesStomps / TenoMovesLeaps / TenoMovesHits / TenoMovesSlows / TenoMovesSquadSkips | TenoMovesServer script | "1.0" / mode / counts | TenoMovesServer 1.0 |
| <Prefix>ServerResult / <Prefix>ServerResultAt / <Prefix>ReadyAt (TenoGrab, TenoMortar, TenoStomp, TenoLeap) | teno character (server) | "ok" / "badArg" / "dead" / "disabled" / "menu" / "stunned" / "pinned" / "dazed" / "active" / "cooldown" / "noTarget"; times | TenoMovesServer 1.0 |
| TenoGrabTarget / TenoGrabThrowAt / TenoGrabLand / TenoGrabLandAt / TenoGrabCrashHits / TenoGrabStartedAt | teno character (server) | name / time / Vector3 / time / count / time | TenoMovesServer 1.0 |
| TenoGrabbedBy / TenoGrabbedAt | grabbed dino | teno name / time | TenoMovesServer 1.0 |
| TenoMortarTarget / TenoMortarLand / TenoMortarFiredAt / TenoMortarLandedAt / TenoMortarHits / TenoMortarStartedAt | teno character (server) | name / Vector3 / time / time / count / time | TenoMovesServer 1.0 |
| TenoStompCenter / TenoStompHits / TenoStompStartedAt / TenoStompAt | teno character (server) | Vector3 / count / time / time | TenoMovesServer 1.0 |
| NoJumpUntil | stomped dino | server time (★; no reader yet) | TenoMovesServer 1.0 |
| TenoLeapChargesLeft / TenoLeapRefillAt / TenoLeapDistNow / TenoLeapFlightTime / TenoLeapUntil / TenoLeapStartedAt / TenoLeapLandedAt / TenoLeapHits | teno character (server) | count / time / studs / 0.9 / time / time / time / count | TenoMovesServer 1.0 |
| TenoMoveSlowed | slowed bot | true while TenoMovesServer scales its WalkSpeed | TenoMovesServer 1.0 |
| TenoLeapLaunchEnabled; TenoLeapLaunchVersion / TenoLeapLaunchState / TenoLeapLaunchMoved | teno character (owner client) | true; "1.0" / "idle" / "launching" / studs | TenoLeapLaunch 1.0 |
| MechaButtonsTenoEnabled | MechaButtons script | true | MechaButtons 1.26 |
| TenoAbilityPoseEnabled; TenoPoseState adds "tgrab" / "tmortar" / "tstomp" / "tleap" | teno model | true | TenoPose 1.3 |
| TenoMovesFXEnabled; TenoMovesFXVersion / TenoMovesFXEvents / TenoMovesFXLast | TenoMovesFX script; LocalPlayer | true; "1.0" / count / event | TenoMovesFX 1.0 |
| TenoFXHoldRingEnabled | TenoFX script | false (true = the 1.1 yellow ring under the hips during the slam hold) | TenoFX 1.2 |
| ShoulderCamTenoFlipEnabled; ShoulderCamFlipTime / ShoulderCamFlipHold | ShoulderCam script; character | true; 0.25 / 0.35 s | ShoulderCam 1.7 |
| ShoulderCamSlamFlip / ShoulderCamSlamYaw | character (owner client) | 0..1 / degrees (+ = the teno's left) | ShoulderCam 1.7 |
| TurnLimitAimLook; TurnLimitAimLookEnabled | character (owner client); TurnLimit script | Vector3 while the slam view is flipped; true | ShoulderCam 1.7 / TurnLimit 1.2 |
| TenoAttackTestCamAimEnabled | TenoAttackTest script | true | TenoAttackTest 1.4 |
| TenoAttackCamAimEnabled; TenoSlamAimPref | TenoAttackServer script; character | true; degrees sent with the slam (or nil) | TenoAttackServer 1.4 |
| SkillTree.TENO_STOMP_DRAIN / SkillTree.TENO_MORTAR_AIM | SkillTree module | true / true | SkillTree 1.52 / 1.53 |
| TenoStompLatchDrain; SkillEffectsStompDrainEnabled | teno character (SkillEffects); SkillEffects script | 50 at Stomp star (off 0); true | SkillEffects 1.35 |
| TenoMovesStompDrainEnabled; TenoStompDrained | TenoMovesServer script; character | true; count of latched raptors drained | TenoMovesServer 1.1 |
| StaminaDrainAt / StaminaDrainAmount | latched raptor (player or bot) | server time / 50 | TenoMovesServer 1.1 (read by StaminaServer 1.6 / BotServer 1.23) |
| StaminaDrainEnabled; StaminaDrainCount, StaminaLastEvent "drain" | StaminaServer script; player character | true; count | StaminaServer 1.6 |
| BotLatchDrainEnabled; BotLatchDrains | BotServer script; bot | true; count | BotServer 1.23 |
| TenoMovesGrabAnyDirEnabled / TenoMovesMortarAimEnabled | TenoMovesServer script | true / true | TenoMovesServer 1.2 |
| TenoMortarMin / TenoMortarSnap (optional overrides); TenoMortarAimMode | teno character | 15 / 8; "crosshair" / "snap" / "auto" | TenoMovesServer 1.2 |
| MechaButtonsMortarPointEnabled | MechaButtons script | true | MechaButtons 1.27 |
| TenoMortarFastPoseEnabled | teno model | true | TenoPose 1.4 |
| SkillTree.TENO_SUPPORT_LIVE | SkillTree module | true | SkillTree 1.54 |
| TenoMoves_tbellowEnabled / TenoMoves_tchallengeEnabled / TenoMoves_tmudEnabled | TenoMovesServer script | true | TenoMovesServer 1.3 |
| TenoBellowStartedAt, TenoBellowAt, TenoBellowTargets, TenoBellowCount, TenoBellowCleared; TenoBellowServerResult / ReadyAt | teno character | server time / "|"-joined names / counts | TenoMovesServer 1.3 |
| TenoBellowedUntil / TenoBellowedDamageMul / TenoBellowedRunMul / TenoBellowedBy; TenoBellowRefunded | buffed character (teno + squadmates) | until / 0.5 / 1.5 / name; total refunded | TenoMovesServer 1.3 (read by SprintTest 1.19) |
| TenoChallengeStartedAt, TenoChallengeAt, TenoChallengeTargets, TenoChallengeHits | teno character | server time / names / count | TenoMovesServer 1.3 |
| TenoMarkedBy / TenoMarkedByUserId / TenoWeakMul / TenoWeakUntil (debuff tags) | marked enemy (player or bot) | teno name / user id / 0.6 / until | TenoMovesServer 1.3 (read by StatServer 1.2, BotServer 1.24, TenoMovesFX 1.1) |
| TenoMudStartedAt, TenoMudCoatAt, TenoMudUntil, TenoMudHitsLeft, TenoMudBlocks, TenoMudBlockAt, TenoMudEndReason ("hits"/"time"/"dead"/"disabled"), TenoMudEndedAt, TenoMudSplashHits, TenoMudSplashAt | teno character | — | TenoMovesServer 1.3 |
| ForceField "TenoMudShield" (Visible false) | teno character while the coat is on | — | TenoMovesServer 1.3 |
| script TenoMovesBellows / TenoMovesChallenges / TenoMovesMuds / TenoMovesMudBlocks | TenoMovesServer script | counts | TenoMovesServer 1.3 |
| StatWeakEnabled; StatWeakApplies; StatWeakMul | StatServer script; script; player character | true; count; 1 = none | StatServer 1.2 |
| BotTenoTagsEnabled; BotWeakHits, BotMarkRetargets; BotWeakMul, BotMarkedTarget | BotServer script; script; bot | true; counts; last mul / player name | BotServer 1.24 |
| SprintTenoBellowEnabled; MoveSpeedParts "bellow" | SprintTest script; character | true | SprintTest 1.19 |
| TenoSupportPoseEnabled; TenoPoseState "tbellow"/"tchallenge"/"tmud" | teno model | true | TenoPose 1.5 |
| TenoMovesFXSupportEnabled; parts TenoBellowAura, TenoMarkReticle, TenoPaintBeam, TenoMudCoat, TenoMudPuff | TenoMovesFX script; Workspace.DinoFX_Local.TenoMovesFX | true | TenoMovesFX 1.1 |
| SkillEffectsTenoDinoEnabled | SkillEffects script | true | SkillEffects 1.36 |
| TenoPartsStompBootEnabled | TenoPartsServer script | true (false = 1.0 hoof plates) | TenoPartsServer 1.1 |
| TenoPoseFix16Enabled | teno model | true (false = 1.5 stomp / leap poses) | TenoPose 1.6 |
| TenoMovesFXV12Enabled; parts TenoWave, TenoBellowAura2, TenoMudCoat2 (+ local mud tint on body parts) | TenoMovesFX script; Workspace.DinoFX_Local.TenoMovesFX | true | TenoMovesFX 1.2 |
| JumpCharges; JumpChargesLeft, JumpChargeRefillAt; JumpChargesLocal | character (SkillEffects 1.37 writes JumpCharges; JumpServer 1.3 the rest; JumpTest 1.4 local) | 0 = plain cooldown; >= 1 = leap charges | JumpServer 1.3 / JumpTest 1.4 |
| JumpChargesServerEnabled; JumpChargesEnabled | JumpServer script; JumpTest script | true | JumpServer 1.3 / JumpTest 1.4 |
| TenoLeapOnJump | teno character | true while Hydraulic Leap is bought + slotted | SkillEffects 1.37 |
| SkillEffectsTenoLeapJumpEnabled | SkillEffects script | true | SkillEffects 1.37 |
| TenoMovesLeapOnJumpEnabled; TenoMovesJumpLeaps; TenoLeapServerResult "onJump" | TenoMovesServer script; script; character | true; count | TenoMovesServer 1.4 |
| MechaButtonsTenoJumpEnabled | MechaButtons script | true | MechaButtons 1.28 |
| AbilityBarTenoJumpEnabled | AbilityBar script | true | AbilityBar 1.22 |
| TenoPoseFix17Enabled; TenoPoseState "tland" | teno model | true | TenoPose 1.7 |
| TenoMovesFXShieldEnabled; parts TenoShieldPlate, TenoShieldFlash (+ TenoWave purple) | TenoMovesFX script; Workspace.DinoFX_Local.TenoMovesFX | true | TenoMovesFX 1.3 |
| TenoPartsShieldPylonsEnabled; TPartRole pylon / band / tip | TenoPartsServer script; TPart_tmud parts | true | TenoPartsServer 1.2 |
| TenoMovesMortarBigEnabled; TenoMovesShieldFastEnabled; TenoMovesShieldCoatAt | TenoMovesServer script | true; true; 0.2 | TenoMovesServer 1.5 |
| TenoMortarBigPoseEnabled | teno model | true | TenoPose 1.8 |
| TenoMovesFXMortarBigEnabled; part TenoMortarFlash | TenoMovesFX script; Workspace.DinoFX_Local.TenoMovesFX | true | TenoMovesFX 1.4 |
| ShoulderCamTenoFlipEnabled | ShoulderCam script | false (was true in 1.7) | ShoulderCam 1.8 |
| TherizinoModelVersion | therizino model | "1.2" (was "1.0"; 1.1 never published) | TherizinoModelData 1.2: arm stance C3 Low flare, open hand (Kepu 2026-11-02; 1.1 = C2 palms up, replaced). Every other therizino attribute unchanged (carried from 1.0). |

## Therizino kit (TherizinoModelData 1.3, MDA-197; plan docs/plans/THERIZINO_KIT_v1.0.md)
| Attribute | Where | Value | Meaning |
|---|---|---|---|
| DinoMaxHealth / MoveRunSpeed / MoveWalkSpeed | therizino model | 80 / 66 / 36 | 80 HP slasher; run between the raptor (78) and the teno (52) |
| TheriAttackEnabled | therizino model | true | TheriAttackServer 1.0 takes this character's ATTACK taps |
| TheriHitDamage1 / 2 / 3 | therizino model | 9 / 9 / 20 | combo hits: right cut, left cut, rear-up double chop |
| TheriHitDelay1 / 2 / 3 | therizino model | 0.30 / 0.33 / 0.55 s | tap -> contact (the mockup v0.3's measured contacts) |
| TheriReach / TheriReach3 / TheriCone | therizino model | 9 / 10 (x scale; 1.3 had 7 / 8) / 100° | hit zone in front, root to the target's nearest hitbox (finisher a little longer) |
| TheriMinGap / TheriChainWindow / TheriFinisherRecover | therizino model | 0.33 / 0.8 / 0.9 s | earliest next tap / latest chaining tap / pause after the finisher |
| JumpEnabled / JumpCharges / JumpCooldown / JumpStaminaCost | therizino model | true / 2 / 6 s / 0 | Diving Rake leap through JUMP (JumpServer 1.3 charges) |
| JumpBoost / JumpLaunchPower / JumpWindup | therizino model | 14 / 54 / 0.27 | leap physics (JumpTest); tuned in the Studio check |
| TenoLeapEnabled / TenoLeapOnJump | therizino model | true / true | TenoMovesServer's landing slam on each JUMP leap (reused) |
| TenoLeapDamage / TenoLeapRadius / TenoLeapStun | therizino model | 18 / 16 / 0 | landing rake damage and radius |
| TenoLeapArc | therizino model | 180° | front half only (TenoMovesServer 1.5; unset = all around) |
| HitboxSkipSegments | therizino model | "HandL\|HandR" | no hitbox on the claws (DinoHitboxes 1.2) |
| TherizinoModelVersion | therizino model | "1.4" | 1.3 elbow / wrist rig + kit attributes; 1.4 reach 9 / 10 |
| SpeciesTherizinoEnabled; SpeciesTherizinoTemplate | SpeciesServer script | true; diagnostic "ready" | SpeciesServer 1.6 (Therizino selectable) |
| RaptorScaleTheriEnabled; TherizinoScale | RaptorScale script | true; 2 | RaptorScale 1.6 |
| MainMenuTheriEnabled | MainMenu script | true | MainMenu 1.16 (THERIZINO entry) |
| SkillEffectsTheriLeapKeepEnabled | SkillEffects script | true (false = 1.37: the leap writer overwrites the therizino's leap values) | SkillEffects 1.38 |
| DinoHitboxesSkipEnabled; HitboxSkipped | DinoHitboxes script; character | true; "\|" joined skipped segments | DinoHitboxes 1.2 |
| TenoMovesLeapArcEnabled; TenoLeapArcSkips | TenoMovesServer script; character | true; count | TenoMovesServer 1.6 (TenoLeapArc filter) |
| TheriAttackServerEnabled / TheriAttackModeRulesEnabled / TheriAttackSquadEnabled | TheriAttackServer script | true / true / true | TheriAttackServer 1.0 switches |
| TheriAttackServerVersion; TheriAttackRequests / Taps / Hits / Cancels / SquadSkips; TheriAttackMode | TheriAttackServer script | "1.0"; counts; mode | TheriAttackServer 1.0 diagnostics |
| TheriAttackServerResult / TheriAttackServerResultAt | therizino character | "ok" / "badArg" / "dead" / "disabled" / "menu" / "stunned" / "dazed" / "pinned" / "recover" / "cooldown"; time | TheriAttackServer 1.0 |
| TheriComboStep / TheriComboAt / TheriComboCancelAt | therizino character | 1-3; time (set last); time | TheriAttackServer 1.0 (poses / FX read these on other clients) |
| TheriHitStep / TheriHitTargets / TheriHitPoint / TheriHitCount / TheriHitAt | therizino character | step; "\|" joined names; Vector3; count; time (set last) | TheriAttackServer 1.0 (hit FX) |
| TheriLeftClickEnabled | therizino character | true (false = R2 / touch only) | TheriAttackTest 1.0 |
| TheriLocalStep / TheriLocalAt / TheriInputResult / TheriLastInput / TheriClickBound / TheriAttackTestVersion | therizino character (owner client) | 0-3 (set last); time; "hit1-3" / "cooldown" / "recover" / "dead" / "stunned" / "dazed" / "pinned" / "menu" / "denied:<reason>"; "click" / "key" / "touch"; bool; "1.0" | TheriAttackTest 1.0 |
| AbilityBarTheriEnabled; AbilityBarTheriStep / AbilityBarTheriLeapPips | AbilityBar script; character | true; 0-3 / "<left>/<max>" | AbilityBar 1.23 (ATTACK + JUMP tiles) |
| ArenaTouchTheriEnabled; ArenaTouchTheriStep | ArenaTouch script; character | true; 0-3 | ArenaTouch 1.11 (TheriMain ATTACK + 3 step pips; ArenaTouchMainButton "Theri") |
| TheriPoseEnabled / TheriRunPoseEnabled / TheriLeapPoseEnabled / TheriGroundLockEnabled / TheriDragEnabled / TheriClawFloorEnabled | therizino model (switches) | true each | TheriPose 1.0 layers (IdleAnimation 1.39) |
| TheriChainHold / TheriFadeTime / TheriLeapLandTime / TheriDragClearance / TheriClawFloor | therizino model | 0.8 / 0.5 / 1.4 s / 0.15 / 0.1 studs | TheriPose 1.0 timings and claw heights |
| TheriPoseTestKey | therizino model (test hook) | unset; a key name shows that key exactly | TheriPose 1.0 tip parity check |
| TheriPoseVersion / TheriPoseState / TheriPoseSource / TheriPoseWeight / TheriLeapPhase / TheriRunBlend / TheriGroundShift / TheriDragGap / TheriDragBend / TheriClawLift | therizino model (each client) | diagnostics | TheriPose 1.0 |
| TheriRunOwnUpperEnabled / TheriDragShoulderEnabled / TheriClawRecastEnabled | therizino model (switches) | true each | TheriPose 1.2 run fixes (upper body owned by the run layer, shoulder reach, ground re-measured) |
| TheriDragShoulder | therizino model (each client) | degrees | TheriPose 1.2 diagnostic: ArmR roll added by the drag solver |
| TheriSpinEnabled / TheriSpinDamage / TheriSpinMaxCuts / TheriSpinCutGap / TheriSpinRadius / TheriSpinTurns | therizino model | true / 7 / 3 / 0.16 s / 7 (x scale) / 2 | Spin Dive (TherizinoModelData 1.5; TheriSpinServer 1.0, TheriPose 1.3) |
| TenoLeapEnabled / TenoLeapOnJump | therizino model | false / false (were true in 1.3-1.4) | TherizinoModelData 1.5: no teno landing slam on the therizino's JUMP |
| TheriSpinServerEnabled / TheriSpinModeRulesEnabled / TheriSpinSquadEnabled | TheriSpinServer script | true each | TheriSpinServer 1.0 switches |
| TheriSpinServerVersion; TheriSpinDives / CutsTotal / Timeouts / SquadSkips; TheriSpinMode | TheriSpinServer script | "1.0"; counts; mode | TheriSpinServer 1.0 diagnostics |
| TheriSpinStartedAt / TheriSpinCuts / TheriSpinCutTarget / TheriSpinCutPoint / TheriSpinCutAt / TheriSpinLandedAt | therizino character | time; count; name; Vector3; time (set last); time (0 = no landing) | TheriSpinServer 1.0 (FX + poses) |
| TheriSpinPoseEnabled / TheriSpinTurns / TheriSpinAirTime | therizino model (TheriPose defaults) | true / 2 / 0.6 s | TheriPose 1.3 Corkscrew leap |
| TheriSpinRoll | therizino model (each client) | degrees | TheriPose 1.3 diagnostic |
| SkillTree.THERI_STATS | SkillTree module | true (false = 1.56: the therizino sees the shared rows) | SkillTree 1.57 (five therizino rows, notFor.Therizino on regen / lifesteal / jaws / hide / legs) |
| SkillTree.THERI_FOURTH | SkillTree module | false (true once the Fourth Cut mockup is picked, MDA-213) | SkillTree 1.57: false = the Fourth Cut row has dino "none" (hidden, no effects) |
| SkillEffectsTheriStatsEnabled | SkillEffects script | true (false = 1.38) | SkillEffects 1.39: therizino effects read with dino "Therizino" + THERI_ATTRS written |
| TheriFlowWindow / TheriFlowGap / TheriFlowRecover / TheriFlowRefill | therizino character | 0 / 0 / 0 / false off; I 1.0 s, II 0.26 s, III 0.55 s, star true | SkillEffects 1.39 (Flowing Cuts); 0 = model value |
| TheriFuryHit2 / TheriFuryFinisher / TheriFuryStack / TheriFuryFullMul | therizino character | 0 / 0 / 0 / 1 off; I 12, II 26, III 2, star 1.5 | SkillEffects 1.39 (Building Fury); 0 = model value |
| TheriFourthDamage / TheriFourthReachMul / TheriFourthFast | therizino character | 0 / 1 / false (always while SkillTree.THERI_FOURTH is false) | SkillEffects 1.39 (Fourth Cut, MDA-213) |
| TheriGuardTakenMul / TheriGuardFinisherNoStun / TheriGuardShoveMul / TheriGuardKeepChain | therizino character | 1 / false / 1 / false off; I 0.85, II true, III 0.5, star true | SkillEffects 1.39 (Flow Guard) |
| TheriHarvestHeal / TheriHarvestKillHeal / TheriHarvestLowDouble | therizino character | 0 / 0 / false off; I 0.04, II 0.06, III 0.15, star true | SkillEffects 1.39 (Reaper's Harvest) |
| SkillEffectsTheriRows | therizino character | "flow=n,fury=n,fourth=n,guard=n,harvest=n" ("" off) | SkillEffects 1.39 diagnostic (sanitized steps) |
| TheriAttackStatsEnabled | TheriAttackServer script | true (false = 1.0) | TheriAttackServer 1.1: the therizino rows act on the combo |
| TheriAttackStatsRefills / TheriAttackStatsRefunds / TheriAttackStatsHeals | TheriAttackServer script | counts | TheriAttackServer 1.1 diagnostics |
| TheriFuryLastBonus / TheriChainLive / TheriGuardRefunded / TheriGuardStunCleared / TheriGuardShoved / TheriHarvestHealed / TheriHarvestLast / TheriKeepChainCount / TheriRefillResult | therizino character | "+stack xfull"; bool; total; count; studs; total; "finisher" / "kill"; count; "fired" / "noHook" | TheriAttackServer 1.1 diagnostics |
| TheriLocalStatsEnabled | therizino character | true (false = 1.0) | TheriAttackTest 1.1: local prediction uses the Flowing Cuts windows |
| JumpAddChargeEnabled; JumpAddCharges | JumpServer script | true; count | JumpServer 1.4 hook (BindableEvent ServerStorage.JumpAddCharge) |
| JumpAddChargeResult / JumpAddChargeAt | character the hook was fired for | "ok" / "full" / "noCharges" / "disabled"; time | JumpServer 1.4 diagnostics |
| TheriSpinNeedAirEnabled; TheriSpinGroundSkips | TheriSpinServer script | true (false = 1.0: cuts from JumpStartedAt + JumpWindup); count | TheriSpinServer 1.1: cuts only once the root is airborne |
| TheriFXEnabled / TheriFXSpinEnabled | TheriFX script (StarterPlayerScripts) | true / true | TheriFX 1.0 switches (Spin Dive trails, cut flash + sparks + pops, landing skid dust) |
| TheriFXVersion; TheriFXEvents; TheriFXLast; TheriFXTrails | TheriFX script (each client) | "1.0"; count; "dive" / "cut" / "cutBig" / "land"; trails on now | TheriFX 1.0 diagnostics |
| TheriFXComboEnabled / TheriFXCameraEnabled | TheriFX script (StarterPlayerScripts) | true / true | TheriFX 1.1 switches (combo trails, hit flash / sparks / claw marks / damage numbers, finisher impact, Fourth Cut ring + dust; your own camera shake + FOV punch) |
| TheriFXComboHits; TheriFXComboTrails; TheriFXLive; TheriFXLast (1.1 values) | TheriFX script (each client) | count; therizinos with combo trails on; combo effect objects alive; "combo1".."combo4" / "hit" / "hitBig" / "hitSweep" / "impact" / "scytheRing" | TheriFX 1.1 diagnostics |
| TheriHitStopEnabled; TheriHitStops | therizino model (TheriPose default); each client | true; count | TheriPose 1.5 owner-only hit-stop (combo clock x0.04 for 0.08 / 0.08 / 0.15 / 0.06 s) + its count |
| SkillTree.THERI_FOURTH_LIVE | SkillTree module | true (false = 1.57: Fourth Cut hidden) | SkillTree 1.58: THERI_FOURTH true, the fourth row is the therizino's |
| TheriAttackFourthEnabled; TheriAttackFourths | TheriAttackServer script | true (false = 1.1); count | TheriAttackServer 1.2 the Fourth Cut (step 4) |
| TheriFourthDelay / TheriFourthRecover | therizino character (optional) | 0.3 s / 0.8 s (defaults) | TheriAttackServer 1.2: tap -> sweep hit; refuse window after a non-star 4th |
| TheriLocalFourthEnabled | therizino character | true (false = 1.1) | TheriAttackTest 1.2: local step 4 prediction |
| TheriFourthPoseEnabled; TheriFourthYaw | therizino model (TheriPose default); each client | true; degrees | TheriPose 1.4 Ground Scythe (step 4) + its whole-body yaw diagnostic |
| AbilityBarTheriHitsLeftEnabled; AbilityBarTheriHitsLeft | AbilityBar script; character (this client) | true (false = 1.23 step count); "<left>/<max>" | AbilityBar 1.24: therizino ATTACK pips = hits left |
| ArenaTouchTheriHitsLeftEnabled; ArenaTouchTheriHitsLeft | ArenaTouch script; character (this client) | true (false = 1.11 step count); "<left>/<max>" | ArenaTouch 1.12: touch ATTACK pips = hits left (same as AbilityBar 1.24) |
| TheriLeapAirAfterWindup | therizino model | true (false = IdleAnimation 1.39) | IdleAnimation 1.40: airborne during the crouch does not start the leap's air phase (running jumps spin) |
| ArenaTouchTheriJumpPipsEnabled; ArenaTouchTheriJumpPips | ArenaTouch script; character (this client) | true (false = 1.12); "<left>/<max>" | ArenaTouch 1.13: touch JUMP charge pips (therizino) |
| AbilityBarTenoJumpPipsEnabled; AbilityBarTenoLeapPips | AbilityBar script; character (this client) | true (false = 1.24); "<left>/<max>" | AbilityBar 1.25: the teno's PC JUMP tile shows Hydraulic Leap charges |
| ArenaTouchTenoJumpPipsEnabled | ArenaTouch script | true (false = 1.13, therizino only) | ArenaTouch 1.14: the teno's touch JUMP shows its charges (diagnostic ArenaTouchTheriJumpPips) |
| BotGrabHoldEnabled; TenoGrabHeldUntil; BotState "grabbed" | BotServer script; bot (set by TenoMovesServer 1.7) | true (false = 1.24) | BotServer 1.25: a held bot stops walking and does nothing else (no lie-down) until TenoGrabHeldUntil |
| BotDownRefreshEnabled; BotDownRefreshes | BotServer script; bot | true (false = 1.24) | BotServer 1.25: a bot moved while down gets up where it is |
| BotOwnerGuardEnabled; BotOwnerFixes | BotServer script | true (false = 1.24) | BotServer 1.25: unanchored bots owned by a client go back to the server |
| BotStandFixEnabled; BotStandFixes | BotServer script | true (false = 1.24) | BotServer 1.25: FallingDown / Ragdoll off at get-up (no sink-and-pop after a stun) |
| TenoMovesGrabOverTopEnabled; TenoMovesGrabsFront / Back | TenoMovesServer script | true (false = 1.6) | TenoMovesServer 1.7: Over-the-Top grab timeline |
| TenoGrabSide; TenoGrabCatchAt; TenoGrabThrowAtPlan; TenoGrabFlight; TenoGrabLandLift; TenoGrabTargetRef (ObjectValue) | teno character (server) | — | TenoMovesServer 1.7 grab stamps (read by TenoPose 1.9, TenoBotMotion 1.0, TenoMovesFX 1.5) |
| TenoMovesLeapOnDinoEnabled; TenoLeapLandedOn | TenoMovesServer script; character | true; "ground" / "dino" | TenoMovesServer 1.7: the JUMP leap lands on a dino (0.15 s look-ahead) |
| TenoMovesLeapShoveEnabled; TenoLeapShoves; TenoMoveFrom / To / At / Time / Peak | TenoMovesServer script; character; bot | true | TenoMovesServer 1.7: dinos under the landing body are shoved sideways clear (bots drawn by TenoBotMotion) |
| TenoBotMotionEnabled; TenoBotMotionVersion / Active / Jobs | TenoBotMotion script; local player | true (false = nothing drawn) | TenoBotMotion 1.0: client-drawn grab carry / flight and shoves |
| TenoMovesFXGrabCatchEnabled | TenoMovesFX script | true (false = 1.4, flash at 0.3 s) | TenoMovesFX 1.5: grab flash at the catch |
| TenoGrabIKEnabled; TenoGrabIKMiss | teno model; teno model (this client) | true (false = TenoPose 1.8 keyframes) | TenoPose 1.9 + IdleAnimation 1.41: the tail IK reaches the grabbed dino |
| TenoBotMotionLandThroughEnabled; TenoLandThroughs | TenoBotMotion script; local player | true (false = 1.0) | TenoBotMotion 1.1: the own slam leap comes down through the dino under it (local no-collide 1 s) |
| SlashPlatingEnabled | SlashServer script | true | SlashServer 1.8: Back Plating on slash hits from behind |
| HeadbuttPlatingEnabled | HeadbuttServer script | true | HeadbuttServer 1.14: Back Plating on headbutt hits from behind |
| GooPosePoseEnabled; GooKickPoseState | Herrera model; each client | true; "kick" / "none" | HerreraMovesPose 1.1 / IdleAnimation 1.42 goo recoil |
| HerreraMovesFXGooKickEnabled; GooKicks | HerreraMovesFX script | true; count | HerreraMovesFX 1.5 mortar kick + THUMP |
| TheriFXScrapeEnabled; TheriFXGrooves; TheriFXScraping | TheriFX script | true; strips alive; therizinos scraping | TheriFX 1.2 run scrape |
| TenoAttackPlatingEnabled / TheriAttackPlatingEnabled / TheriSpinPlatingEnabled | TenoAttackServer / TheriAttackServer / TheriSpinServer scripts | true | Back Plating on teno and therizino hits from behind (1.5 / 1.3 / 1.2) |
| DinoMaxHealth 70 / MoveRunSpeed 66 / MoveWalkSpeed 36 / JumpCharges 0 / JumpCooldown 0.5 / JumpStaminaCost 0 / JumpBoost 14 / JumpLaunchPower 54 / JumpWindup 0.27 | dilo model (DiloModelData 1.1) | as listed | Dilo stats + Cobra Leap (raptor-style, no refill) |
| DiloAttackEnabled; DiloBiteDamage / DiloBiteDelay / DiloBiteReach / DiloBiteCone; DiloHoldTime; DiloDartDamage / DiloVenomDps / DiloVenomTime / DiloDartRange / DiloDartSpeed / DiloDartCooldown; DiloAssistAngle / DiloAssistMin / DiloAssistMax; DiloMinGap | dilo model (DiloModelData 1.1) | true; 10 / 0.18 s / 5 / 70 deg; 0.4 s; 6 / 2 / 3 s / 30 / 45 (DiloModelData 1.3; 60 in 1.1-1.2) / 1.5 s; 30 deg / 0 / 30; 1.0 s (DiloModelData 1.2; 0.35 in 1.1) | DiloAttackServer 1.0 + DiloAttackTest 1.0 tuning (ranges x scale) |
| SpeciesDiloEnabled; SpeciesDiloTemplate | SpeciesServer script | true; "ready" | SpeciesServer 1.7 dilo spawn |
| RaptorScaleDiloEnabled; DiloScale | RaptorScale script | true; 2 | RaptorScale 1.7 |
| MainMenuDiloEnabled | MainMenu script | true | MainMenu 1.17 DILO entry |
| DiloAttackServerEnabled / DiloAttackModeRulesEnabled / DiloAttackSquadEnabled / DiloAttackPlatingEnabled; DiloAttackServerVersion / DiloAttackRequests / DiloAttackHits / DiloVenomTicks / DiloAttackSquadSkips / DiloAttackMode | DiloAttackServer script | true each; diagnostics | DiloAttackServer 1.0 |
| DiloAttackServerResult / DiloAttackServerResultAt; DiloBiteAt; DiloDartFrom / DiloDartTo / DiloDartTarget / DiloDartFlight / DiloDartAt; DiloHitKind / DiloHitTargets / DiloHitPoint / DiloHitAt | dilo character (server) | stamps | DiloAttackServer 1.0 (read by DiloPose / DiloFX) |
| VenomUntil / VenomDps / VenomBy; VenomTicks | target (server) | stamps; count | DiloAttackServer 1.0 venom |
| DiloLeftClickEnabled; DiloAttackTestVersion / DiloLocalState / DiloLocalAt / DiloHoldStart / DiloLocalBiteAt / DiloLocalDartAt / DiloInputResult / DiloLastInput / DiloClickBound | dilo character (owner client) | true; diagnostics + local stamps | DiloAttackTest 1.0 |
| ArenaTouchDiloEnabled; ArenaTouchDiloHold / ArenaTouchDiloDart | ArenaTouch script; dilo character (diagnostics) | true; diagnostics | ArenaTouch 1.15 DiloMain |
| AbilityBarDiloEnabled | AbilityBar script | true | AbilityBar 1.26 dilo tiles |
| DiloPoseEnabled / DiloLeapPoseEnabled / DiloGroundLockEnabled / DiloFrillEnabled / DiloFrillPopEnabled / DiloSacEnabled; DiloLeapLandTime / DiloSacSwell | dilo model (switches, each client) | true each; 1.0 s / 1.55 | DiloPose 1.0 (IdleAnimation 1.43) |
| DiloPoseTestKey; DiloFrillTest | dilo model (test hooks) | unset; key name / "open" / "fold" | DiloPose 1.0 key and frill checks |
| DiloPoseVersion / DiloPoseState / DiloPoseSource / DiloLeapPhase / DiloFrillState / DiloFrillScale / DiloFrillParts / DiloSacScale / DiloGroundShift | dilo model (each client) | diagnostics | DiloPose 1.0 |
| HeadbuttCloseMul | pachy model (PachyModelData 1.5) | 0.72 (HeadbuttServer default 0.5) | share of HeadbuttDamage a short run-up deals (25 x 0.72 = 18) |
| DiloFXEnabled / DiloFXDartEnabled / DiloFXHitEnabled / DiloFXVenomEnabled / DiloFXRingEnabled / DiloFXBigDart (1.1); DiloFXVersion / DiloFXEvents / DiloFXLast / DiloFXParts / DiloFXVenomed / DiloFXRingTarget | DiloFX script (each client) | true each; diagnostics | DiloFX 1.0 |
| PachyLastStandMul / PachyLastStandBelow / PachyLastStandRefillMul / PachyLastStandStar / PachyLastStandTime; PachyHeadDownMul / PachyHeadDownNoShove / PachyHeadDownNoStun | pachy character (SkillEffects 1.40) | 1 / 0 / 1 / false / 0; 1 / false / false (off) | Last Stand + Head Down rows (SkillTree 1.59), read by PachyStatsServer 1.0 / HeadbuttServer 1.15 |
| SkillEffectsPachyStatsEnabled; SkillEffectsPachyRows | SkillEffects script; pachy character | true; "laststand=n,headdown=n" | SkillEffects 1.40 |
| PachyStatsServerEnabled; PachyStatsServerVersion / PachyStatsRefunds | PachyStatsServer script | true; diagnostics | PachyStatsServer 1.0 |
| PachyStatsCut / PachyStatsRefunded / PachyStatsLow / PachyStatsCharging / PachyLastStandUsed / PachyLastStandUntil | pachy character (server) | diagnostics | PachyStatsServer 1.0 |
| HeadbuttLastStandEnabled; HeadbuttRefillLowMul | HeadbuttServer script; pachy character | true; 1 = no low-health factor | HeadbuttServer 1.15 |
| DiloVenomBiteDps / DiloVenomBiteTime; DiloToxicDps / DiloToxicTime; DiloFeastFrac; DiloColdMul / DiloColdBelow / DiloColdVenom / DiloColdReset | dilo character (SkillEffects 1.41) | 0 / 0; 0 / 0; 0; 1 / 0 / false / false (off) | Dilo stat rows (SkillTree 1.60), read by DiloAttackServer 1.1 |
| SkillDiloBase_DiloHoldTime / _DiloDartCooldown / _DiloDartRange / _DiloAssistMax / _DiloDartSpeed | dilo character (SkillEffects 1.41) | the model values (0.4 / 1.5 / 30 / 30 / 45) | captured once per character; the spit attributes are written from them |
| SkillEffectsDiloStatsEnabled; SkillEffectsDiloRows | SkillEffects script; dilo character | true; "venombite=n,longspit=n,toxicblood=n,venomfeast=n,quickdraw=n,coldblood=n" | SkillEffects 1.41 |
| DiloAttackStatsEnabled; DiloAttackStatsVersion, DiloToxicHits, DiloFeastHeals, DiloDartResets | DiloAttackServer script | true; "1.1", counts | DiloAttackServer 1.1 |
| DiloVenomFeastHealed / DiloToxicHits / DiloColdActive / DiloDartResetCount / DiloDartResetAt | dilo character (server) | diagnostics; DiloDartResetAt = the Cold Blood star stamp | DiloAttackServer 1.1 |
| DiloDartReadyAt; DiloAttackTestResetEnabled | dilo character (owner client); DiloAttackTest script | server time of a Cold Blood reset; true | DiloAttackTest 1.1 |
| ArenaTouchDiloResetEnabled; AbilityBarDiloResetEnabled | ArenaTouch / AbilityBar scripts | true | ArenaTouch 1.16 / AbilityBar 1.27: dart pip full while DiloDartReadyAt > DiloLocalDartAt |
| DiloAttackBodyHitEnabled; DiloDartBodyHits | DiloAttackServer script | true; count | DiloAttackServer 1.2: a locked dart also hits when the glob lands within 1.5 x scale studs of the target's hitboxes |
| DiloDartHitRule | dilo character (server) | "root" / "body" / "miss" | DiloAttackServer 1.2: the last locked dart's arrival rule |
| TheriHook* / TheriFeather* / TheriField* / TheriGrapple* / TheriDeflect* / TheriClock* / TheriSnare* (+ Enabled) | therizino character (SkillEffects 1.42) | off: 0 / 1 (muls) / false | therizino button parts (SkillTree 1.61), read by TheriPartsServer 1.0 / TheriMovesServer 1.1 / MechaButtons 1.29 |
| <Prefix>ReadyAt, <Prefix>ServerResult(At) for TheriHook / TheriFeather / TheriField / TheriSnare | therizino character (server) | server time; reason | TheriMovesServer 1.1 |
| TheriHookAimEnd / TheriHookTarget / TheriHookResult / TheriHookPullTime / TheriHookCutResult / TheriHookAt; TheriFeatherDir / TheriFeatherHits / TheriFeatherAt; TheriFieldCenter / TheriFieldRadiusNow / TheriFieldUntil / TheriFieldAt; TheriSnareCount / TheriSnareAt / TheriSnareHitTarget / TheriSnareHitAt | therizino character (server) | stamps (… At last) | TheriMovesServer 1.1, read by TheriMovesFX 1.0 |
| TheriSnaredUntil / TheriSnaredBy; TheriMoveSlowed | target (server) | snare hold; bot slowed by this script | TheriMovesServer 1.1 |
| TheriMovesServerEnabled, TheriMoves_<id>Enabled, TheriMovesModeRulesEnabled, TheriMovesSquadEnabled, TheriMovesFlatBladesEnabled | TheriMovesServer script | true | switches |
| TheriPartsServerEnabled, TheriParts_<id>Enabled; TheriPartsBuilt; ZPartRole | TheriPartsServer script; character; part pieces | true; "<id>=<n>,..."; role name | TheriPartsServer 1.0 |
| TheriAttackHookCutEnabled; TheriAttackHookCuts | TheriAttackServer script | true; count | TheriAttackServer 1.4 TheriStartCut |
| MechaButtonsTheriEnabled; AbilityBarTheriPartsEnabled; LabZPartsEnabled; MainMenuZPartsEnabled; SkillEffectsTheriPartsEnabled; TheriMovesFXEnabled / TheriMovesFX_<hook|feather|field>Enabled | scripts | true | switches |
| TheriGrappleAnchor / TheriGrappleTo / TheriGrappleTime / TheriGrappleResult ("zip" / "noAnchor") / TheriGrappleAt; TheriGrappleLeft / TheriGrappleReadyAt; TheriGrappleServerResult(At) ("ok" / "noAnchor" / "cooldown" / check reasons) | therizino character (server) | stamps (TheriGrappleAt last); charges left; server time (now while a charge is left) | TheriMovesServer 1.2 (build 2), read by TheriGrappleZip 1.0 / TheriMovesFX 1.1 / TheriPose 1.7 / MechaButtons 1.30 |
| TheriDeflectUntil / TheriDeflectAt; TheriClockUntil / TheriClockAt; TheriDeflect / TheriClock ReadyAt + ServerResult(At) | therizino character (server) | server times | TheriMovesServer 1.2 |
| TheriMoves_zgrappleEnabled / _zdeflectEnabled / _zclockEnabled | TheriMovesServer script | true | switches (1.2) |
| TheriDeflectBlocks / TheriDeflectBlockKind ("dart" / "boulder" / "cannon") / TheriDeflectBlockFrom / TheriDeflectBlockAt | deflecting character (server) | count; last block (At last) | DeflectRules 1.0, read by TheriMovesFX 1.1 (flash) |
| DiloAttackDeflectEnabled; TenoMovesDeflectEnabled; ScreechDeflectEnabled | DiloAttackServer / TenoMovesServer / ScreechServer scripts | true | switches: DiloAttackServer 1.3 (DiloDartHitRule can be "deflected"), TenoMovesServer 1.8, ScreechServer 1.12 (ScreechLastHit "deflect:<name>") |
| TheriGrappleZipEnabled; TheriGrappleZipVersion / TheriGrappleZipState ("idle" / "zip") / TheriGrappleZipMoved | therizino character (owner client) | true; diagnostics | TheriGrappleZip 1.0 |
| TheriAttackClockEnabled; TheriAttackTestClockEnabled; SprintTheriClockEnabled | TheriAttackServer / TheriAttackTest / SprintTest scripts | true | switches: TheriAttackServer 1.5 / TheriAttackTest 1.3 (TheriMinGap x TheriClockTapMul while TheriClockUntil), SprintTest 1.20 (x TheriClockRunMul; MoveSpeedParts "overclock", "+noSlow" at the star) |
| TheriMovesFX_<grapple | deflect | clock>Enabled; TheriPartsPose can be "grapple" / "deflect" | TheriMovesFX script; character | true | TheriMovesFX 1.1 / TheriPose 1.7 |
| TheriPartsLooksV2Enabled; TheriPartsDetail ("full" / "lite") | TheriPartsServer script | true; "full" | TheriPartsServer 1.1 (v2 looks; lite skips detail pieces) |
| ZPartLooks ("v2"), ZPartBuiltScale, ZPartId | ZPart_<id> model | set at build | TheriPartsServer 1.1, read by TheriPartsAnim 1.0 / TheriMovesFX 1.2 |
| ZPartType ("spin" / "swing" / "slide"), ZPartAxis, ZPartAmt, ZPartRestC0, ZPartBuiltScale, ZPartPartId | Weld ZPartJoint_<group> | set at build | TheriPartsServer 1.1, read by TheriPartsAnim 1.0 |
| ZPartRole, ZPartBaseColor, ZPartFilm | v2 part pieces | role name; colour; true on the shield film | TheriPartsServer 1.1, read by TheriPartsAnim 1.0 / TheriMovesFX 1.2 |
| TheriPartsAnimEnabled; TheriPartsAnimVersion / TheriPartsAnimJoints | TheriPartsAnim script (client) | true; "1.0" / joints written last frame | TheriPartsAnim 1.0 |
| TheriPartsAnimActive ("<id>,..."); TheriPartsAnimTarget (Studio test) | character / model (this client); test model | parts moving now; true = animate this model too | TheriPartsAnim 1.0 |
| TheriMovesFXV2Enabled; TheriMovesFXLast can be "hook:<result>:v2" / "deflect:v2" | TheriMovesFX script | true | TheriMovesFX 1.2 |
| TheriMovesGrappleV2Enabled; TheriMovesClockPassiveEnabled | TheriMovesServer script | true; true | TheriMovesServer 1.3 (grapple v2; passive Overclock) |
| TheriGrappleAir; TheriGrappleAirLatch | therizino character (server) | true when the last zip latched in the air; = the grapple v2 switch | TheriMovesServer 1.3, read by TheriGrappleZip 1.1 (marker) |
| TheriClockPassive; TheriClockServerResult can be "passive" | therizino character (server) | true while Overclock is slotted (TheriClockUntil = now + 1e6) | TheriMovesServer 1.3, read by AbilityBar 1.30 / MechaButtons 1.31 / TheriMovesFX 1.3 / TheriPartsAnim 1.1 |
| TheriGrappleZipV2Enabled; TheriGrappleMarkerEnabled; TheriGrappleMarkerState ("off" / "surface" / "air" / "none") | therizino character (owner client) | true; true; diagnostics | TheriGrappleZip 1.1 |
| AbilityBarTheriClockPassiveEnabled; AbilityBar_Slot_<n> can be "passive" | AbilityBar script; character | true | AbilityBar 1.30 |
| MechaButtonsTheriClockPassiveEnabled | MechaButtons script | true | MechaButtons 1.31 |
| TheriMovesFXClockSteadyEnabled; TheriPartsAnimClockMoveEnabled | TheriMovesFX / TheriPartsAnim scripts | true; true | TheriMovesFX 1.3 / TheriPartsAnim 1.1 |
| TheriGrappleLockOnEnabled; TheriGrappleHolding; TheriGrappleLockState ("off" / "target" / "air"), TheriGrappleLockTarget, TheriGrappleLockDist; BindableFunction TheriGrapplePick | therizino character (owner client) | true; set by MechaButtons while held; diagnostics | TheriGrappleZip 1.2 |
| MechaButtonsGrappleHoldEnabled; MechaGrappleFired | MechaButtons script; character | true; count | MechaButtons 1.32 |
| SkillTree.THERI_GRAPPLE_LOCKON | SkillTree module | true | SkillTree 1.64 (grapple text) |
| SkillTree.THERI_VORTEX; THERI_BOLA; THERI_DASH; THERI_REEL | SkillTree module | true each | SkillTree 1.65 (rework numbers + texts; zgrapple name "Dash") |
| TheriSnareRange; SkillEffectsTheriBolaRangeEnabled | therizino character (server); SkillEffects script | bola reach 35 / 45 (0 off); true | SkillEffects 1.43 |
| TheriMovesVortexEnabled; TheriMovesBolaEnabled; TheriMovesDashEnabled; TheriMovesReelEnabled; TheriMovesVortexes, TheriMovesBolaHits, TheriMovesReelHits, TheriMovesDashes | TheriMovesServer script | true each; diagnostics | TheriMovesServer 1.4 |
| TheriVortexCenter, TheriVortexRadius, TheriVortexStart, TheriVortexAt (+ TheriFieldUntil) | therizino character (server) | the vortex stamps | TheriMovesServer 1.4, read by TheriMovesFX2 / TheriPose 1.8 |
| TheriVortexBy, TheriVortexCenter, TheriVortexPull, TheriVortexUntil; TheriVortexPullEnabled, TheriVortexPullVersion, TheriVortexPulled | victim player character (server stamps; own client) | pull stamps; true; diagnostics | TheriMovesServer 1.4 -> TheriVortexPull 1.0 |
| TheriBolaTarget, TheriBolaEnd, TheriBolaFlight, TheriBolaResult ("thrown" / "hit" / "missed" / "shielded" / "noTarget"), TheriBolaAt, TheriBolaHitAt; TheriSnareLeft | therizino character (server) | bola stamps; charges left | TheriMovesServer 1.4 |
| TheriDashMode; TheriDashFrom, TheriDashTo, TheriDashDelay, TheriDashTime, TheriDashResult ("dash" / "blocked"), TheriDashAt | therizino character (server) | = the Dash switch; dash stamps | TheriMovesServer 1.4, read by MechaButtons 1.33 / TheriGrappleZip 1.3 / TheriMovesFX2 / TheriPose 1.8 / TheriPartsAnim 1.2 |
| TheriReelTarget, TheriReelEnd, TheriReelBrace, TheriReelFly, TheriReelTime, TheriReelGap, TheriReelResult ("hit" / "missed" / "shielded" / "noTarget" / "blocked"), TheriReelAt, TheriReelHitAt | therizino character (server) | reel stamps | TheriMovesServer 1.4 |
| TheriDashZipEnabled; TheriReelZipEnabled; TheriGrappleZipState can be "charge" / "dash" / "reel"; TheriDashMoved, TheriReelMoved | therizino character (owner client) | true; true; diagnostics | TheriGrappleZip 1.3 |
| MechaButtonsDashEnabled; MechaDashFired | MechaButtons script; character | true; count | MechaButtons 1.33 |
| TheriReworkPoseEnabled; TheriReworkPose ("none" / "vortex" / "bola" / "dash" / "reel"), TheriReworkPoseWeight | therizino model | true; diagnostics | TheriPose 1.8 |
| TheriPartsAnimReworkEnabled | TheriPartsAnim script | true | TheriPartsAnim 1.2 |
| TheriMovesFX2Enabled; TheriMovesFX2_<vortex / bola / dash / reel>Enabled; TheriMovesFX2Version, TheriMovesFX2Events, TheriMovesFX2Last | TheriMovesFX2 script | true each; diagnostics | TheriMovesFX2 1.0 |
| SkillTree.THERI_CLOCK_JUMP | SkillTree module | true | SkillTree 1.66 (Overclock III extra jump) |
| TheriClockJump; SkillEffectsTheriClockJumpEnabled | therizino character (server); SkillEffects script | extra jump charges (1 from Overclock III, 0 off); true | SkillEffects 1.44 |
| TheriMovesClockJumpEnabled; TheriClockJumpAdded, TheriClockJumpBase | TheriMovesServer script; therizino character (server) | true; diagnostics (JumpCharges before the extra) | TheriMovesServer 1.5 |
| JumpProbeIgnoreDinosEnabled; IdleAnimationVersion | character model (any client sets it locally to test) | true (nil = true): the leap ground probe ignores other dinos (players, DinoIsland.Bots) and FX folders; false = only the own model (1.43); diagnostics | IdleAnimation 1.44 / TheriPose 1.9 |
| TheriMovesFeatherVolleyEnabled; TheriMovesVolleys, TheriMovesVolleyHits | TheriMovesServer script | switch (default true; false = the 1.5 Feather Barrage); diagnostics counters | TheriMovesServer 1.6 |
| TheriFeatherVolley, TheriFeatherOrigin, TheriVolleyRelease, TheriVolleyFlight, TheriVolleyResult ("windup" / "fired" / "cancelled"), TheriVolleyDarts ("i=name\|..."), TheriVolleyFiredAt, TheriVolleyLanded ("name=blades\|..."), TheriVolleyLandedAt | therizino character (server) | the Wing Volley stamps; every client follows TheriFeatherVolley | TheriMovesServer 1.6 |
| TheriPoseVolleyEnabled | character model | switch (nil = true; false = the 1.6 FEATHER pose); TheriPartsPose shows "volley" | TheriPose 1.10 |
| TheriMovesFX2_volleyEnabled | TheriMovesFX2 script | switch (default true) | TheriMovesFX2 1.1 |
| SkillTree.THERI_FEATHER_RANGE2 | SkillTree module flag | true = Feather Barrage range 35 / 40 / 50 (false = 20 / 25 / 30); feeds TheriFeatherRange | SkillTree 1.67 |
| TheriMovesDeflectWallEnabled | TheriMovesServer script | switch (default true; false = the 1.6 Deflector look) | TheriMovesServer 1.7 |
| TheriDeflectWall | therizino character (server, each Deflector press) | true = every client draws the Shield Wall look | TheriMovesServer 1.7 |
| TheriPoseGuardEnabled | character model | switch (nil = true; false = ARMS_FWD); TheriPartsPose shows "guard" | TheriPose 1.11 |
| TheriMovesFX2_wallEnabled, TheriMovesFX2_steamEnabled | TheriMovesFX2 script | switches (default true); TheriMovesFX2Last shows wall / wallBlock(:back) / slowIgnored / thirdJump | TheriMovesFX2 1.2 |
| TenoPartsLooksV2Enabled; TenoPartsDetail ("full" / "lite") | TenoPartsServer script | true; "full" | TenoPartsServer 1.3 (v2 looks from TenoPartsLooksV2; lite skips detail pieces) |
| TPartLooks ("v2"), TPartBuiltScale, TPartBuiltAt | TPart_<id> model | set at build | TenoPartsServer 1.3 |
| TPartType / TPartAxis / TPartAmt / TPartRestC0 / TPartBuiltScale / TPartPartId; TPartAimAnchor, TPartAimPoint (aim struts) | Weld TPartJoint_<group> | set at build | TenoPartsServer 1.3 (read by TenoPartsAnim 1.0) |
| TPartRole (muzzle, rock, charge1..4, flash, puff, sac, dome, lens, flashball, gauge1..5, disc, rim, pincer, tip, ram), TPartFilm, TPartHidden, TPartAlpha, TPartBaseSize | TPart_<id> pieces | set at build | TenoPartsServer 1.3 |
| TenoPartsAnimEnabled; TenoPartsAnimVersion, TenoPartsAnimJoints | TenoPartsAnim script | switch (default true); diagnostics | TenoPartsAnim 1.0 |
| TenoPartsAnimActive | character model (each client) | "<id>,..." parts moving now | TenoPartsAnim 1.0 |
| TenoPartsAnimTarget | workspace model (Studio test hook) | true = animate this model's TPart_ looks | TenoPartsAnim 1.0 |
| TenoMovesMortarMuzzleEnabled | TenoMovesServer script | switch (default true; false = boulder from Tail3 as 1.8) | TenoMovesServer 1.9 |
| TenoMovesFXMuzzleEnabled | TenoMovesFX script | switch (default true; false = launch flash at the rock as 1.5) | TenoMovesFX 1.6 |
| TenoTailClipEnabled; TenoLocalLandEnabled; TenoPoseFixVersion | TenoPoseFix script | switches (default true each); diagnostic | TenoPoseFix 1.0 |
| TenoTailClipActive | character model (owner client) | true while the tail hitboxes pass through the world | TenoPoseFix 1.0 |
| TenoLocalLandAt | character model (owner client, not replicated) | server time of the local touchdown after a Teno leap | TenoPoseFix 1.0 |
| TenoLocalLandEnabled | character model | switch (nil = true; false = tland from the server's TenoLeapLandedAt as 1.9) | TenoPose 1.10 |
| TenoGrabClampAttrEnabled | character model | switch (nil = true; false = CLAMP_X -2.6 as 1.9) | TenoPose 1.10 |
| TenoGrabClampX | character model (server) | grab clamp x in the Tail5_main frame: -3.7 with the v2 Pincer Tail, nil otherwise | TenoPartsServer 1.4 |
| TenoPartsGrabClampEnabled | TenoPartsServer script | switch (default true; false = no TenoGrabClampX) | TenoPartsServer 1.4 |
| TenoBotMotionClampAttrEnabled | TenoBotMotion script | switch (default true; false = hold point at CLAMP_X -2.6 as 1.1) | TenoBotMotion 1.2 |
| TenoMovesGrabScorpionEnabled | TenoMovesServer script | switch (default true; false = Over-the-Top 1.9 timings) | TenoMovesServer 1.10 |
| TenoMovesGrabsScorpion | TenoMovesServer script | diagnostic: Scorpion grabs | TenoMovesServer 1.10 |
| TenoGrabStyle | character model (server) | "scorpion" / "overtop" | TenoMovesServer 1.10 |
| TenoGrabFlightPeak | character model (server) | thrown bot arc peak in studs (8), nil = 16 | TenoMovesServer 1.10 |
| TenoGrabScorpionEnabled | character model | switch (nil = true; false = the 1.10 Over-the-Top path) | TenoPose 1.11 |
| TenoGrabStepWant; TenoGrabStepFor | character model (owner client, not replicated) | reach step (world vector) for the grab started at TenoGrabStepFor | TenoPose 1.11 |
| TenoGrabStepEnabled | TenoPoseFix script | switch (default true) | TenoPoseFix 1.1 |
| TenoGrabStepDone | character model (owner client) | studs moved by the last reach step | TenoPoseFix 1.1 |
| TenoBotMotionPeakAttrEnabled | TenoBotMotion script | switch (default true; false = arc 16 and pull 0.12 s as 1.2) | TenoBotMotion 1.3 |
| TenoMovesMortarAnchorEnabled; TenoMovesStompQuakeEnabled; TenoMovesChallengeAimEnabled | TenoMovesServer script | switches (default true; mortar 0.70 / stomp 0.60 / challenge aim) | TenoMovesServer 1.11 |
| TenoChallengeAimYaw | character model (server) | degrees to the nearest candidate, + = root +X, ±40, 0 = none | TenoMovesServer 1.11 |
| TenoMortarAnchorPoseEnabled; TenoStompQuakePoseEnabled; TenoBellowShriekPoseEnabled; TenoChallengeAlarmPoseEnabled; TenoShieldPulsePoseEnabled; TenoLeapPistonEnabled | character model | switches (nil = true; false = the 1.11 poses) | TenoPose 1.12 |
| TenoPartsAnimShriekEnabled | TenoPartsAnim script | switch (default true; false = 1.0 sacs) | TenoPartsAnim 1.1 |
| TenoMovesFXMortarSmokeEnabled; TenoMovesFXStompCracksEnabled; TenoMovesFXChallengeScanEnabled; TenoMovesFXLeapSteamEnabled; TenoMovesFXShieldPulseEnabled | TenoMovesFX script | switches (default true) | TenoMovesFX 1.7 |
| HerreraPartsLooksV2Enabled | HerreraPartsServer script | switch (default true, read at each build; false = the 1.3 looks, quill hiding and glide rebuild) | HerreraPartsServer 1.4 |
| HerreraPartsDetail | HerreraPartsServer script | "full" (default) / "lite" (skips detail pieces) | HerreraPartsServer 1.4 |
| HerreraPartsBladeTrailEnabled | HerreraPartsServer script | switch (default true; false = Iron Claw trail on the hand as 1.3) | HerreraPartsServer 1.4 |
| HPartLooks; HPartBuiltScale; HPartBuiltAt; HPartHidesQuills; HPartId | HPart_<id> model | "v2"; scale at build; server time of the build (older stamps ignored); hides the 7 back quills; part id | HerreraPartsServer 1.4 |
| HPartType; HPartAxis; HPartAmt; HPartRestC0; HPartBuiltScale; HPartPartId | HPartJoint_<group> Weld | moving group: swing / slide / spin, axis, amount (deg / units), rest C0 | HerreraPartsServer 1.4 (read by HerreraPartsAnim 1.0) |
| HPartGroup; HPartFilm; HPartAlpha; HPartBaseSize; HPartHidden | v2 pieces | group root name; film (shown only while used); rest opacity; size at build; hidden at rest | HerreraPartsServer 1.4 |
| HerreraPartsAnimEnabled | HerreraPartsAnim script | switch (default true; false = every group at rest) | HerreraPartsAnim 1.0 |
| HerreraPartsAnimVersion; HerreraPartsAnimJoints | HerreraPartsAnim script | diagnostics: version, joints written last frame | HerreraPartsAnim 1.0 |
| HerreraPartsAnimActive | character model (client) | diagnostic: "<id>,..." parts moving now on this client | HerreraPartsAnim 1.0 |
| HerreraMoves_gooMuzzleEnabled | HerreraMovesServer script | switch (default true; false = goo blob from above the hump as 1.3) | HerreraMovesServer 1.4 |
| GooMuzzleShots | HerreraMovesServer script | diagnostic: goo blobs started at an HPart_goo "muzzle" piece | HerreraMovesServer 1.4 |
| HerreraMoves_windupsEnabled | HerreraMovesServer script | switch (default true; false = 1.4 timing, strobe 0.15 s) | HerreraMovesServer 1.5 |
| HerreraMoves_quillWindup / _smokeWindup / _strobeWindup / _gooWindup / _breakerWindup | HerreraMovesServer script | wind-up seconds (0.35 / 0.25 / 0.40 / 0.35 / 0.30) | HerreraMovesServer 1.5 |
| HerreraMovesWindups; HerreraMovesWindupCancels | HerreraMovesServer script | diagnostics: wind-ups started; cancelled (death / removal in the wait) | HerreraMovesServer 1.5 |
| QuillWindupAt, SmokeWindupAt, GooWindupAt, BreakerWindupAt (+ <P>WindupTime, <P>WindupResult "winding" / "fired" / "cancelled"); StrobeWindupTime | character | the press stamp of a move's wind-up (server time); fire stamps (QuillStartedAt, SmokeStartedAt, StrobeAt, GooFiredAt, BreakerAt) come after it | HerreraMovesServer 1.5 |
| AdrenalineHerreraWindupEnabled; AdrenalineHerreraWindup | AdrenalineServer script | switch (default true; false = 1.5 on a Herrera too); wind-up seconds (0.45) | AdrenalineServer 1.6 |
| AdrenalineWindupAt, AdrenalineWindupTime, AdrenalineWindupUntil, AdrenalineWindupResult | character (Herrera) | the jab wind-up stamps; a request in the wind-up -> AdrenalineServerResult "windup" | AdrenalineServer 1.6 |
| SlashCoilEnabled; SlashCoilTime | character | switch (default true; false = SlashTest 1.5); coil seconds (default 0.15) | SlashTest 1.6 |
| SlashLocalCoilAt, SlashLocalCoilTime; SlashLocalState "coil"; SlashInputResult "coil" / "coilCancelled" | character (owner client) | the coil before the dash | SlashTest 1.6 |
| SlashPoseCrossRakeEnabled | character model | switch (default true; false = SlashPose 1.1 one-arm rake) | SlashPose 1.2 |
| QuillAnimPoseEnabled, SmokeAnimPoseEnabled, StrobeAnimPoseEnabled, BreakerAnimPoseEnabled, CaltropAnimPoseEnabled, GooAnimPoseEnabled, AdrenAnimPoseEnabled | character model | per-move pose switches (default true; strobe / goo off = the 1.1 rear-up / recoil) | HerreraMovesPose 1.2 |
| GlideBankEnabled; GlideBankGain (0.35); GlideBankMax (26) | character model | Banking Glide switch and tuning | HerreraMovesPose 1.2 |
| GlideCorkscrewEnabled | character model | switch (default true): a drop from a glide rolls one full turn | HerreraMovesPose 1.2 |
| GlideBankRoll; GlideCorkscrews | character model (client) | diagnostics: bank roll degrees (owner); corkscrews played | HerreraMovesPose 1.2 |
| HerreraMovesPoseLayerEnabled | character model | switch (default true; false = IdleAnimation 1.44 layers) | IdleAnimation 1.45 |
| HerreraMovesPoseSet; HerreraMovesPoseLast | character model (client) | diagnostics: pose module version; move pose playing ("" none) | IdleAnimation 1.45 |
| HerreraPartsAnimWindupEnabled | HerreraPartsAnim script | switch (default true; false = 1.0: parts move at the fire stamps) | HerreraPartsAnim 1.1 |
| HerreraMovesFXAnchorEnabled, HerreraMovesFXHazeEnabled, HerreraMovesFXChargeEnabled, HerreraMovesFXArcsEnabled, HerreraMovesFXStimEnabled, HerreraMovesFXCrossEnabled | HerreraMovesFX script | per-effect switches (default true) | HerreraMovesFX 1.6 |
| HerreraMovesFX16Events | HerreraMovesFX script | diagnostic: 1.6 effects played | HerreraMovesFX 1.6 |
| SkillTree.HERRERA_GOO_TUNE | SkillTree module flag | default true: goo gooRadius x 1.3 (10.4 / 14.3), gooSlowMul 0.5, texts 21 / 29 studs, 50%, 3 s after leaving; false = 1.67 | SkillTree 1.68 |
| HerreraMoves_gooLingerEnabled; HerreraMoves_gooLinger (3) | HerreraMovesServer script | switch (default true; false = slow ends 0.3 s after leaving, 1.5); seconds the goo slow lasts after the last puddle tick | HerreraMovesServer 1.6 |
| GooSlowUntil, GooSlowMul (bots) | bot model | goo slow stamps on bots too (the SLOW badge reads them; the bot's speed is still the walk-speed scale) | HerreraMovesServer 1.6 |
| GooSlowTicks | HerreraMovesServer script | diagnostic: goo slow refreshes | HerreraMovesServer 1.6 |
| StatusBadgesGooSlowEnabled | StatusBadges script | switch (default true, read at start): SLOW badge also for GooSlowUntil, no pop on in-puddle refreshes; false = 1.2 | StatusBadges 1.3 |
| DiloAttackAnimStampsEnabled; DiloCoilStamps | DiloAttackServer script | true; count | DiloAttackServer 1.4 (false = 1.3: "coil" / "uncoil" = badArg, no stamps) |
| DiloCoilAt / DiloCoilEndAt | dilo character (server) | server time of the last accepted "coil" / "uncoil" (a dart also sets DiloCoilEndAt) | DiloAttackServer 1.4; read by DiloPose 1.1 / DiloFX 1.2 on other clients |
| DiloToxicTarget / DiloToxicAt | dilo character (server) | model name; server time (last) of each Toxic Blood venom | DiloAttackServer 1.4; DiloFX 1.2 spines |
| DiloFeastFrom / DiloFeastAmount / DiloFeastAt | dilo character (server) | ticking model's name; healed (0.1 steps); server time (last) of each Venom Feast heal | DiloAttackServer 1.4; DiloFX 1.2 motes |
| DiloCoilStampEnabled; DiloCoilSent | dilo character (owner client) | true; count | DiloAttackTest 1.2 |
| DiloCobraStrikeEnabled / DiloHoodFlareEnabled / DiloSpringCoilEnabled | dilo model (each client) | true each (false = the 1.0 bite / coil + spit / leap) | DiloPose 1.1 |
| DiloPoseSet; DiloPoseState "coil:server" / "armed:server" | dilo model (each client) | "1.1"; other clients' coil | DiloPose 1.1 |
| DiloFXStrikeEnabled / DiloFXFlareEnabled / DiloFXBubblesEnabled / DiloFXSpinesEnabled / DiloFXMotesEnabled / DiloFXFrostEnabled; DiloFX12Events | DiloFX script (each client) | true each; count | DiloFX 1.2 (Workspace.DiloFX: DiloArmedGlow part, DiloColdTint Highlight; PlayerGui DiloFrostTint 0.45 s) |
| Publish v479 | Sandbox v479 + Arena | Kepu 2026-11-05 22:57 "Publish": Dilo animation pass (DiloAttackServer 1.4, DiloAttackTest 1.2, DiloPose 1.1, DiloFX 1.2). Pre-checks: hashes = repo, no ZZ_ / TestPad, only BotServer.BotHidingEnabled / BotFightEnabled off. Arena overwrite: "Successfully published!" first try. |

## Pachy animation pass (MDA-303..313; StaggerPose 1.0 / PachyMovesPose 1.1 / PachyMovesFX 1.1 / IdleAnimation 1.46 + server stamps)

| Attribute | Where | Value | Set by |
|---|---|---|---|
| HeadbuttStaggerStampEnabled | HeadbuttServer script | switch (default true; false = 1.15) | HeadbuttServer 1.16 |
| HookStaggerStampEnabled | HookServer script | switch (default true; false = 1.8) | HookServer 1.9 |
| StaggerFrom / StaggerPower / StaggerAt | hit model (player or bot) | attacker name; "big" (headbutt) / "mid" (hook smash, x0.7); server time (last) | HeadbuttServer 1.16 / HookServer 1.9; read by StaggerPose 1.0 |
| StaggerPoseEnabled | any model | switch (default true): the 0.9 s stagger; none while dead / KO | StaggerPose 1.0 |
| StaggerPoseState | model (client) | diagnostic "on" / "none" | IdleAnimation 1.46 |
| PachyAnimLayerEnabled | pachy model | switch (default true; false = IdleAnimation 1.45 layers) | IdleAnimation 1.46 |
| BullChargeEnabled; BloodPactEnabled | pachy model | switches (default true; false = the HeadbuttPose 1.0 charge / no pact pose) | HeadbuttPose 1.1 |
| HookBraceEnabled | pachy model | switch (default true; false = HookPose 1.2) | HookPose 1.3 |
| PachyMovesPoseEnabled; PachyServoPoseEnabled, PachyVisorPoseEnabled, PachyInkPoseEnabled, PachyTetherPoseEnabled, PachyMedPoseEnabled, PachyLastStandPoseEnabled, PachyLeapPoseEnabled | pachy model | switches (default true, read every frame) | PachyMovesPose 1.0 |
| PachyMovesPlantEnabled | pachy model | switch (default true): per-key body drop keeps the feet on the ground; false = 1.0 | PachyMovesPose 1.1 |
| PachyMovesDrop | pachy model (client) | diagnostic: studs the body is moved down now (0.01 steps; negative = up) | PachyMovesPose 1.1 |
| PachyMovesPoseState; PachyLeapAccent | pachy model (client) | diagnostics: move ids playing ("servo+ink", "none"); leap accent "on" / "none" | IdleAnimation 1.46 |
| ServoDashSquatEnabled; ServoDashBlastAt | ServoDashServer script; character | switch (default true; false = 1.1); server time of the blast (press + 0.06); ServoDashUntil = blast + ServoDashTime | ServoDashServer 1.2 |
| ServoDashLaunchWaitEnabled | character | switch (default true): the launch waits for ServoDashBlastAt | ServoDashLaunch 1.2 |
| VisorSequenceEnabled | VisorServer script | switch (default true): panels in middle-out within 0.1 s, fold edge-first 0.25 s; false = 1.1 | VisorServer 1.2 |
| BoneCrestVisorStampEnabled; VisorBlockAt | BoneCrest flag; character | switch; server time of a hit blocked by the visor | BoneCrest 1.6 |
| InkAimDelayEnabled; InkFireAt; InkCancelAt | InkServer script; character | switch (default true; false = 1.6 instant fire); fire = press + 0.1; cancel stamp (death / stun in the wait; refund, InkResult "cancelled"); cooldown from the press | InkServer 1.7 |
| TetherAimStampsEnabled; TetherAimStamps; TetherAimAt / TetherAimEndAt | TetherServer script; character | switch; diagnostic count; aim start / end (remote DinoTetherAim "aim" / "end"; a release also stamps the end) | TetherServer 1.4 |
| MechaTetherAimStampEnabled; TetherAimLocalAt / TetherAimLocalEndAt | MechaButtons script; character (owner client) | switch; the owner's own aim start / end | MechaButtons 1.34 |
| MechaTetherAimStampKeysEnabled | MechaButtons script | switch (default true, read at each change): the 1.34 tether aim stamps on PC (false = 1.52: PC never stamps) | MechaButtons 1.53 |
| MedDeployEnabled; MedDeployAt; MedDeployState | MedStationServer script; character | switch (default true; false = 1.2 instant pad); press stamp; "drop" / "pad" / "fold" — capsule flies 0.3 s to 4 x scale behind, heal from landing | MedStationServer 1.3 |
| PachyLastStandStampEnabled; PachyLastStandAt | PachyStatsServer script; character | switch; server time a drop crossed under PachyLastStandBelow | PachyStatsServer 1.1 |
| PachyMovesFXEnabled; PachyFXBullEnabled, PachyFXPactEnabled, PachyFXPistonEnabled, PachyFXHookEnabled, PachyFXServoEnabled, PachyFXInkEnabled, PachyFXTetherEnabled, PachyFXLastStandEnabled, PachyFXHeadDownEnabled | PachyMovesFX script (each client) | switches (default true) | PachyMovesFX 1.0 |
| PachyFXInkRestoreEnabled | PachyMovesFX script | switch (default true): the ink window gets back its own colour + material; false = 1.0 | PachyMovesFX 1.1 |
| PachyMovesFXVersion; PachyFXEvents; PachyFXParts | PachyMovesFX script | "1.1"; effects played; live parts in Workspace.PachyFX_Local | PachyMovesFX 1.1 |

| Attribute | Where | Value | Set by |
|---|---|---|---|
| Publish v483 | Sandbox v483 + Arena | Kepu 2026-11-06 00:20 "Publish": Pachy animation pass (17 scripts, PachyMovesPose 1.1, PachyMovesFX 1.1). Pre-checks: hashes = repo, no ZZ_ / TestPad, only BotServer.BotHidingEnabled / BotFightEnabled off. Arena overwrite: "Successfully published!" first try; Studio still on the Sandbox place. |

## Dilo parts build 1 (MDA-314..319; plan docs/plans/DILO_PARTS_v1.0.md)
| Attribute | Where | Value | Set by |
|---|---|---|---|
| SkillTree.DILO_PARTS; SkillTree.DILO_PARTS_B2_SOON | SkillTree module flags | true; true (dhiss / dpump / djets soon, not LIVE_MECH) | SkillTree 1.69 |
| SkillEffectsDiloPartsEnabled | SkillEffects script | switch (default true; false = 1.44) | SkillEffects 1.45 |
| DiloPartGatlingEnabled / Count / Damage / Cone / Time / Cooldown | dilo character | while dgatling bought + slotted (★ 8 / 3 / 25 / 1 / 10) | SkillEffects 1.45 |
| DiloPartMortarEnabled / Range / Radius / Time / Cooldown | dilo character | dmortar (★ 60 / 12 / 5 / 16) | SkillEffects 1.45 |
| DiloPartSpineEnabled / Count / Damage / Range / Venom / Cooldown | dilo character | dspine (★ 12 / 4 / 22 / true / 12) | SkillEffects 1.45 |
| DiloPartOverEnabled / Time / VenomMul / Cooldown | dilo character | dover (★ 8 / 2 / 30) | SkillEffects 1.45 |
| DiloPartHiss* / DiloPartPump* / DiloPartJets* | dilo character | written only when the path is not soon (build 2) | SkillEffects 1.45 |
| DiloPartsServerEnabled; DiloParts_<id>Enabled | DiloPartsServer script | switches (default true) | DiloPartsServer 1.0 |
| DiloPartsServerVersion; DiloPartsSegRoots | DiloPartsServer script | "1.0"; segment roots found | DiloPartsServer 1.0 |
| DiloPartsBuilt | dilo character | "id=pieces,..." of the DPart_<id> models shown | DiloPartsServer 1.0 |
| DPartRole; DPartBaseColor; DPartFrill | DPart_<id> pieces | role (glow / core / drum / ...); base colour; hood piece welded to its frill part | DiloPartsServer 1.0 |
| DPartAnim; DPartPivot; DPartBuiltScale | Weld DPartJoint | recoil / mortar / extend / pump / fins; rest pivot; scale at build | DiloPartsServer 1.0 |
| LabDPartsEnabled; MainMenuDPartsEnabled | Lab / MainMenu scripts | switches: DPart_ counts as a mecha part | Lab 1.13 / MainMenu 1.19 |
| DiloAttackVenomApiEnabled; DiloVenomApiCalls | DiloAttackServer script | switch (false = DiloVenomApply returns false); applied count | DiloAttackServer 1.5 |
| DiloAttackOverdriveEnabled; DiloOverdriveDarts | DiloAttackServer script | switch (false = 1.4); darts that skipped the cooldown | DiloAttackServer 1.5 |
| DiloDartResetAt | dilo character | stamped on an overdrive dart (DiloAttackTest clears its recharge) | DiloAttackServer 1.5 |
| DiloMovesServerEnabled; DiloMoves_dgatlingEnabled / dmortar / dspine / dover; DiloMovesModeRulesEnabled; DiloMovesSquadEnabled | DiloMovesServer script | switches (default true) | DiloMovesServer 1.0 |
| DiloMovesServerVersion; DiloMovesMode; DiloMovesHits; DiloMovesVenoms; DiloMovesSquadSkips | DiloMovesServer script | "1.0"; mode; diagnostics | DiloMovesServer 1.0 |
| DiloPartGatling / Mortar / Spine / Over + ServerResult, ServerResultAt, ReadyAt | dilo character | ok / badArg / dead / disabled / menu / stunned / pinned / dazed / silenced / cooldown / cancelled; server time; press + cooldown | DiloMovesServer 1.0 |
| DiloGatlingAt / Count / Windup / Time; DiloGatlingShot; DiloGatlingHit | dilo character | press (last); "i;from;to;flight;target" per dart; "name;i" per hit | DiloMovesServer 1.0 |
| DiloMortarFrom / To / Flight / Radius / Time / At; DiloMortarFireAt; DiloMortarLandAt | dilo character | launch, landing, cloud; press (last); fire; cloud start | DiloMovesServer 1.0 |
| DiloSpineCount / Dir / At; DiloSpineBurstAt; DiloSpineHits | dilo character | burst setup + press (last); burst time; "name=n|..." | DiloMovesServer 1.0 |
| DiloOverdriveAt; DiloOverdriveStartAt; DiloOverdriveUntil | dilo character | press; start (press + 0.7); end | DiloMovesServer 1.0 |
| MechaButtonsDiloEnabled | MechaButtons script | switch (default true, read at start; false = 1.34) | MechaButtons 1.35 |
| DiloPartPosesEnabled | DiloPose module | switch (default true; false = 1.1) | DiloPose 1.2 |
| DiloMovesFXEnabled; PartsFXGatlingEnabled / Mortar / Spine / Over / Motion | DiloMovesFX script (each client) | switches (default true) | DiloMovesFX 1.0 |
| DiloMovesFXVersion; DiloMovesFXEvents; DiloMovesFXParts | DiloMovesFX script | "1.0"; effects played; live parts in Workspace.DiloMovesFX_Local | DiloMovesFX 1.0 |

## Dilo parts build 2 (MDA-320 / 321; DiloMovesServer 1.1 / SkillTree 1.70 / DiloJetsLaunch 1.0 / MechaButtons 1.36 / AbilityBar 1.31 / SprintTest 1.21 / DiloMovesFX 1.1 / DiloPose 1.3)

| Attribute | Where | Value | Set by |
|---|---|---|---|
| SkillTree.DILO_PARTS_B2_LIVE | SkillTree module flag | true: dhiss / dpump / djets not soon, LIVE_MECH (false = 1.69) | SkillTree 1.70 |
| DiloMoves_dhissEnabled, DiloMoves_dpumpEnabled, DiloMoves_djetsEnabled, DiloMovesImmuneWatchEnabled | DiloMovesServer script | switches (default true; false = "disabled" / no immunity watcher) | DiloMovesServer 1.1 |
| DiloMovesSilenced, DiloMovesCleared, DiloMovesImmuneBlocks, DiloMovesJets | DiloMovesServer script | diagnostics (counts) | DiloMovesServer 1.1 |
| DiloPartHiss* / DiloPartPump* / DiloPartJets* (Enabled, Range, Angle, Knock, Silence / Heal, Immune / Dist, Charges, Trail, Cooldown) | dilo character | written while bought + slotted (SkillEffects 1.45; live from SkillTree 1.70) | SkillEffects 1.45 |
| DiloPart<Hiss/Pump/Jets>ServerResult (+ ResultAt), DiloPart<..>ReadyAt | dilo character | "ok" / "badArg" / "dead" / "disabled" / "menu" / "stunned" / "pinned" / "dazed" / "silenced" / "cooldown" / "cancelled" (+ jets "blocked") | DiloMovesServer 1.1 |
| DiloHissWindup, DiloHissRange, DiloHissAngle, DiloHissAt (last); DiloHissHits ("name|..."), DiloHissBlastAt | dilo character | Sonic Hiss press / blast stamps | DiloMovesServer 1.1 |
| SilencedUntil, SilencedBy, SilencedAt (last) | hit model (player or bot) | server time the silence ends (max kept); the dilo's name; the blast | DiloMovesServer 1.1; read by MechaButtons 1.36, AbilityBar 1.31, DiloMovesServer checks |
| HeadbuttShoveFrom / Dist / Time / At | hit player character | Sonic Hiss knock-back through HeadbuttShove 1.0 (Time 0.3) | DiloMovesServer 1.1 |
| DiloPumpWindup, DiloPumpAt (last); DiloPumpCleared ("Tag|..."), DiloPumpHealed, DiloPumpJoltAt | dilo character | Antivenom Pump stamps | DiloMovesServer 1.1 |
| DiloImmuneUntil; DiloImmuneBlockAt | dilo character | star immunity end; last debuff the watcher reset | DiloMovesServer 1.1; read by SprintTest 1.21, DiloMovesFX 1.1 |
| DiloPartJetsLeft | dilo character | charges left (ReadyAt = now while one is left) | DiloMovesServer 1.1 |
| DiloJetsFrom, DiloJetsTo, DiloJetsDelay, DiloJetsTime, DiloJetsResult ("dash" / "blocked"), DiloJetsAt (last); DiloJetsTrailUntil | dilo character | Spring Jets stamps | DiloMovesServer 1.1 |
| DiloJetsLaunchEnabled; DiloJetsLaunchVersion, DiloJetsLaunchState, DiloJetsMoved | dilo character (owner client) | switch (default true); diagnostics | DiloJetsLaunch 1.0 |
| MechaButtonsSilenceEnabled; MechaButtonsSilencedPresses | MechaButtons script | switch (default true; false = 1.35); refused presses | MechaButtons 1.36 |
| AbilityBarSilenceEnabled; AbilityBar_Slot_<n> = "silenced" | AbilityBar script; character | switch (default true; false = 1.30); diagnostic | AbilityBar 1.31 |
| SprintDiloImmuneEnabled; MoveSpeedParts "+immune" | SprintTest script; character | switch (default true; false = 1.20); diagnostic | SprintTest 1.21 |
| PartsFXHissEnabled, PartsFXPumpEnabled, PartsFXJetsEnabled | DiloMovesFX script | switches (default true) | DiloMovesFX 1.1 |
| DiloPoseState "p_hiss" / "p_pump" / "p_jets"; DiloPoseSet "1.3" | dilo model (client) | diagnostics | DiloPose 1.3 |

## Cooldowns on screen (MDA-322; AbilityBar 1.32 / MechaButtons 1.37 / ArenaTouch 1.17)

| Attribute | Where | Value | Set by |
|---|---|---|---|
| AbilityBarTenoDiloTimersEnabled | AbilityBar script | switch (default true, read at start; false = 1.31: teno + dilo part tiles always "ready") | AbilityBar 1.32 |
| AbilityBar_Slot_<n> | character (client) | now also "cooling" / "active" for tgrab, tmortar, tstomp, tbellow, tchallenge, tmud, tleap, dgatling, dmortar, dhiss, dspine, dpump, djets, dover | AbilityBar 1.32 |
| MechaButtonsSecondsEnabled | MechaButtons script | switch (default true, read every frame; false = 1.36, no seconds on the touch slots) | MechaButtons 1.37 |
| ArenaTouchMoveTimersEnabled | ArenaTouch script | switch (default true, read every frame; false = 1.16, BITE / POUNCE / RAM / JUMP only dim) | ArenaTouch 1.17 |
| ArenaTouchMoveTimers | character (client) | diagnostic: moves cooling now ("Pounce 1.7, Jump 1.5" or "") | ArenaTouch 1.17 |

## Four fixes 2026-11-06 (MDA-323..326; HerreraModelData 1.4 / SkillTree 1.71 / TenoMovesServer 1.12 / BotServer 1.26 / PounceServer 1.14 / TenoAttackServer 1.6 / TenoPose 1.13 / TenoFX 1.3)

| Attribute | Where | Value | Set by |
|---|---|---|---|
| ScurryStride; ScurryMaxHz | herrera model | 6 (studs per cycle at scale 1); 3.5 (Hz cap) — the switch is the attributes themselves (removed = ScurryPose defaults 3.2 / 5) | HerreraModelData 1.4 (herrera_generator 1.4) |
| SkillTree.THERI_BOLA_RANGE_V2 | SkillTree module flag | default true: therizino snareRange 60 (I-II) / 80 (III+), step texts; false = 35 / 45 | SkillTree 1.71 |
| TenoGrabPluckEnabled; TenoMovesGrabsPluck | TenoMovesServer script | switch (default true; false = 1.11); diagnostic count | TenoMovesServer 1.12 |
| TenoGrabPluckAt | grabbed raptor (bot or player) | server time of the teno's catch; the latch rides until then (at most 2 s ahead) | TenoMovesServer 1.12; read by BotServer 1.26 / PounceServer 1.14 |
| BotLatchGrabHoldEnabled; BotGrabPlucks | BotServer script | switch (default true; false = leap off at once, 1.25); diagnostic count | BotServer 1.26 |
| PounceGrabHoldEnabled; PounceGrabHolds | PounceServer script | switch (default true; false = released at the press, 1.13); diagnostic frames held | PounceServer 1.14 |
| TenoScratchAlternateEnabled | TenoAttackServer script | switch (default true; false = right arm always, 1.5) | TenoAttackServer 1.6 |
| TenoScratchArm; TenoScratchAlternate | teno character | "R" / "L" (odd / even TenoScratchCount); true while alternating; stamped before TenoScratchAt | TenoAttackServer 1.6; read by TenoPose 1.13 / TenoFX 1.3 |
| TenoPoseScratchMirrorEnabled | teno model | switch (nil = true; false = right-arm pose always) | TenoPose 1.13 |
| TenoFXRakeMarksEnabled; TenoFXRakeSurfaceEnabled | TenoFX script | switches (default true): rake marks + flash on hits / bars at the target's near box surface (false = half its width) | TenoFX 1.3 |

## Antivenom Pump breaks free (MDA-327; DiloMovesServer 1.2)

| Attribute | Where | Value | Set by |
|---|---|---|---|
| DiloPumpBreakFreeEnabled | DiloMovesServer script | switch (default true, read at each press): the pump skips the "stunned" / "dazed" refusals and a stun / daze doesn't cancel its wind-up; false = 1.1 | DiloMovesServer 1.2 |
| DiloPumpClearMoreEnabled | DiloMovesServer script | switch (default true, read at each jolt): the jolt also clears SkillBleedUntil, SlashBleedUntil, CaltropBleedUntil, DebuffUntil (+ DebuffState "none"); false = 1.1 | DiloMovesServer 1.2 |
| DiloMovesBreakFree | DiloMovesServer script | diagnostic: pump presses made while stunned or dazed | DiloMovesServer 1.2 |
| DiloPumpCleared | dilo character | now may also list SkillBleedUntil / SlashBleedUntil / CaltropBleedUntil / DebuffUntil | DiloMovesServer 1.2 |

## Dilo parts fit + Spring Jets instant (MDA-328 / 329; DiloPartsServer 1.1 / DiloMovesServer 1.3 / MechaButtons 1.38 / DiloJetsLaunch 1.1 / DiloPose 1.4 / DiloMovesFX 1.2)

| Attribute | Where | Value | Set by |
|---|---|---|---|
| DiloPartsSeatV2Enabled | DiloPartsServer script | switch (default true, read at each build): the seat layer + mount brackets; false = the 1.0 seats, no brackets | DiloPartsServer 1.1 |
| DPartRole "bracket" | DPart_<id> pieces | the new mount brackets (dark), measured apart from the part | DiloPartsServer 1.1 |
| DiloJetsInstantEnabled | DiloMovesServer script | switch (default true, read at each press): DiloJetsDelay 0; false = the 0.34 s wind-up of 1.2 | DiloMovesServer 1.3 |
| MechaButtonsJetsPressEnabled | MechaButtons script | switch (default true, read at each press): mark the Spring Jets press locally; false = 1.37 | MechaButtons 1.38 |
| DiloJetsPressDir; DiloJetsPressAt | dilo character (owner client, not replicated) | flat press direction; server time of the press (set last) | MechaButtons 1.38 |
| DiloJetsPredictEnabled | dilo character | switch (nil = true, read at each press): start the burst on the press; false = 1.0 (wait for the server stamp) | DiloJetsLaunch 1.1 |
| DiloJetsPredicted; DiloJetsPredictedAt; DiloJetsPressLag | dilo character (owner client) | count of bursts started on the press; = the press stamp (set when the burst starts; read by DiloPose 1.4 / DiloMovesFX 1.2); press -> first move frame (s, 0.001 steps) | DiloJetsLaunch 1.1 |
| DiloJetsInstantPoseEnabled | dilo model | switch (nil = true, read at each start): p_jets_i without the crouch; false = 1.3's p_jets | DiloPose 1.4 |
| DiloJetsThrusterFXEnabled; DiloJetsFlameOn | DiloMovesFX script | switch (default true, read every frame): the Thrusters' flame / light / neon jet / roar + owner boost feel, 1.1 heat + sparks off; false = 1.1. Diagnostic: flame-on count | DiloMovesFX 1.2 |
| DiloJetsFlameAt (Attachment: JetsFlame, PointLight, Sound JetsRoar); DiloJetsJet (part); DiloJetsSpeedLines (ScreenGui); render step DiloJetsBoostCam | Tail1 Root / FX folder / PlayerGui (local) | the burst FX kit | DiloMovesFX 1.2 |

## Troodon kit (TroodonModelData 1.1, MDA-330..339; plan docs/plans/TROODON_KIT_v1.0.md)

| Attribute | Where | Value | Set by |
|---|---|---|---|
| DinoMaxHealth; MoveWalkSpeed / MoveRunSpeed | troodon model (TroodonModelData 1.1) | 55; 39 / 74 | troodon_generator 1.1 |
| MoveWalkSpeed / MoveRunSpeed; TrooPodRange / TrooAssistMax | troodon model (TroodonModelData 1.2) | 46 / 86; 40 / 40 (80 studs in game) | troodon_generator 1.2 (Kepu 2026-11-06 17:38) |
| JumpDoubleMul | troodon model (TroodonModelData 1.4) | 1.13 (flaps ~11 studs; 1.3: 0.8 = 5.6) | troodon_generator 1.4 (Kepu 2026-11-06 19:02) |
| TrooAttackEnabled; TrooPodWindup / TrooPodFlight / TrooPodRange / TrooPodCharges / TrooPodRefill / TrooPodDamage / TrooPodLead; TrooMinGap; TrooAssistAngle / TrooAssistMax | troodon model (TroodonModelData 1.1) | true; 0.34 s / 0.55 s / 22.5 (x scale) / 2 / 3 s / 6 / true; 0.35 s; 30 deg / 22.5 (x scale) | TrooAttackServer 1.0 + TrooAttackTest 1.0 tuning |
| TrooZoneRadius / TrooZoneTime / TrooZoneDps / TrooZoneSlowMul / TrooZoneHeal; TrooSelfHeal | troodon model (TroodonModelData 1.1) | 5 (x scale) / 3 s / 3 per s / 0.75 / 5 (splat + each tick); 2 per enemy hit | TrooAttackServer 1.0 zone tuning |
| JumpHopBack; JumpHopDistance / JumpHopTime / JumpHopWindup / JumpHopPower; JumpCharges / JumpCooldown; JumpStaminaCost; TenoLeapOnJump | troodon model (TroodonModelData 1.1) | true; 9 (x scale) / 0.42 s / 0.1 s / 40 (start value, tuned in MDA-336); 2 / 4 s; 0; false | JumpTest 1.5 Evade Hop; JumpServer 1.3 charges |
| SpeciesTroodonEnabled; SpeciesTroodonTemplate | SpeciesServer script | true (read at start); "ready" / "missing <reason>" / "off" | SpeciesServer 1.8 |
| RaptorScaleTroodonEnabled; TroodonScale | RaptorScale script | true; 2 | RaptorScale 1.8 |
| MainMenuTroodonEnabled | MainMenu script | true (read at start) | MainMenu 1.20: DINOS entry TROODON |
| SkillEffectsTrooLeapKeepEnabled | SkillEffects script | nil = true (read at each write) | SkillEffects 1.46: the leap writer leaves the troodon's JumpCharges / JumpCooldown / JumpHopBack |
| TrooAttackServerEnabled; TrooAttackModeRulesEnabled; TrooAttackSquadEnabled; TrooAttackPlatingEnabled | TrooAttackServer script | true each (Enabled read at start; others at each use) | TrooAttackServer 1.0 switches |
| TrooTestAllyName | TrooAttackServer script | unset (Studio-only test hook; must stay unset at publish) | a bot with this name counts as an ally for the heal path |
| TrooAttackServerVersion; TrooAttackRequests / TrooZoneHits / TrooZoneHeals / TrooSelfHeals / TrooThrowCancels; TrooAttackMode | TrooAttackServer script | "1.0"; counts; mode | TrooAttackServer 1.0 diagnostics |
| TrooAttackServerResult / TrooAttackServerResultAt; TrooPodLeft / TrooPodRefillAt; TrooThrowAt; TrooThrowCancelAt | troodon character (server) | result, server time; charges left, next refill (0 = full); press stamp; wind-up cancel stamp | TrooAttackServer 1.0 |
| TrooPodFrom / TrooPodTo / TrooPodFlight / TrooPodTarget / TrooPodAt; TrooZoneId / TrooZoneCenter / TrooZoneUntil / TrooZoneAt | troodon character (server) | the pod (TrooPodAt last); the zone (TrooZoneAt last) | TrooAttackServer 1.0 (read by TrooPose / TrooFX) |
| TrooHitKind / TrooHitBy / TrooHitAt; TrooHealAmount / TrooHealAt; TrooSlowUntil / TrooSlowMul; TrooZoneOf | target (players and bots; TrooHeal* also on the troodon) | "splat" / "tick", name, time; HP added, time; slow end, 0.75; newest zone id (nil outside) | TrooAttackServer 1.0 |
| TrooLeftClickEnabled | troodon character | nil = true | TrooAttackTest 1.0: LMB binding |
| TrooAttackTestVersion; TrooLocalState / TrooLocalAt; TrooLocalLeft; TrooInputResult; TrooLastInput; TrooClickBound | troodon character (owner client) | "1.0"; "idle" / "throw", time; local pod charges; "throw" / reason / "denied:<r>" / "cancelled"; "click" / "touch" / "key"; bool | TrooAttackTest 1.0 |
| ArenaTouchTrooPipsEnabled; ArenaTouchTrooPips | ArenaTouch script; troodon character | true (ATTACK button read at start, JUMP pips each frame); "<left>/<max>" | ArenaTouch 1.18 |
| AbilityBarTrooEnabled; AbilityBarTrooPips | AbilityBar script; troodon character | true (read at start); "<left>/<max>" | AbilityBar 1.33 |
| SprintTestTrooSlowEnabled | SprintTest script | nil = true (read each apply) | SprintTest 1.22: x TrooSlowMul while TrooSlowUntil |
| StatusBadgesTrooSlowEnabled | StatusBadges script | true (read at start) | StatusBadges 1.4: SLOW badge while TrooSlowUntil |
| TrooFXEnabled; TrooFXPodEnabled / TrooFXZoneEnabled / TrooFXHitEnabled / TrooFXHealEnabled / TrooFXRingEnabled | TrooFX script | true each (read each event / frame) | TrooFX 1.0 switches |
| TrooFXVersion; TrooFXEvents / TrooFXLast / TrooFXParts / TrooFXZones / TrooFXRingTarget | TrooFX script (this client) | "1.0"; diagnostics | TrooFX 1.0 |
| JumpHopBackEnabled | JumpTest script | nil = true (read at each press) | JumpTest 1.5: Evade Hop while the character's JumpHopBack is true |
| JumpHopLocal; JumpHopMoved; JumpHopYawDrift | troodon character (owner client) | "hop" / "landed"; flat studs launch -> landing; deg | JumpTest 1.5 diagnostics |
| TrooPoseEnabled; TrooHopPoseEnabled; TrooEyeFlareEnabled; TrooGroundLockEnabled; TrooHopLandTime | troodon character | nil = true each (read each frame); 0.8 s | TrooPose 1.0 (IdleAnimation 1.47): throw layer / hop layer / eyes flare / foot ground lock; hop land fade |
| TrooPoseTestKey | troodon character (Studio test hook) | nil (unset in play); a key name holds that key exactly | TrooPose 1.0 |
| TrooPoseVersion; TrooPoseState; TrooPoseSource; TrooHopPhase; TrooEyeFlare; TrooGroundShift | troodon character (this client) | "1.0"; "throw" / "cancel" / "none" / "test:<key>"; "local" / "server"; "crouch" / "air" / "land" / "none"; bool; studs | TrooPose 1.0 diagnostics |
| DisplayModelsVersion | Workspace.DinoArcade_<Species> folder and its <Species>_Display model (Studio only) | "1.0" / "1.1" (the installer version that built it) | tools/display_models_install 1.1 |
| JumpAirJumps | character (TroodonModelData 1.3: 2) | missing = 1 (one double jump per leap, the pachy) | JumpTest 1.6 / JumpServer 1.5: air jumps per leap |
| JumpAirJumpsEnabled | JumpTest script | nil = true (read at each air jump) | JumpTest 1.6 |
| JumpAirJumpsLocal; JumpAirJumpsLocalAt | character (owner client) | air jumps used in this leap (0 at launch); os.clock of the last one | JumpTest 1.6 diagnostics (GliderTest 1.1 reads JumpAirJumpsLocal) |
| JumpServerAirJumpsEnabled | JumpServer script | nil = true (read at each request) | JumpServer 1.5 |
| JumpAirJumpsUsed | character (server) | air jumps accepted in the current leap | JumpServer 1.5 diagnostic |
| JumpDoubleEnabled / JumpDoubleMul / JumpDoubleForward / GliderEnabled / GliderAuto / GliderFall | troodon character | true / 0.8 / 0 / true / true / 8 (TroodonModelData 1.3) | the flaps (JumpTest 1.6) and the auto glide (GliderTest 1.1) |
| SkillEffectsTrooFlapKeepEnabled | SkillEffects script | true (read at each write) | SkillEffects 1.47: the troodon keeps its flap / glide values |
| MechaLegsFXTrooSkipEnabled | MechaLegsFX script | true (read at each double jump) | MechaLegsFX 1.2: no Mecha Legs effect on a troodon flap |
| GliderAuto | character (TroodonModelData 1.3: true) | missing = the held glide | GliderTest 1.1: the glide starts by itself at the top of the last air jump |
| GliderAutoEnabled | GliderTest script | nil = true (read each frame) | GliderTest 1.1 |
| GliderAutoState; GlideForwardSpeed | character (owner client) | "off" / "armed" / "gliding"; studs/s of the forward hold | GliderTest 1.1 diagnostics |
| TrooPoseFlapEnabled | troodon character | nil = true (read each frame) | TrooPose 1.1: Flap & Glide layer |
| TrooFlapPhase; TrooFlapBeats | troodon character (this client) | "crouch" / "beat" / "glide" / "land" / "none"; beats this leap | TrooPose 1.1 diagnostics |
| TrooFXPuffEnabled; TrooFXPuffs | TrooFX script | true; count | TrooFX 1.1: down puff per wing beat |
| AbilityBarTrooPlainJumpEnabled | AbilityBar script | true (read at each row build) | AbilityBar 1.34: plain JUMP tile for a troodon without charges |
| GliderFallAutoEnabled; GlideGroundGap | GliderTest script; character (owner client) | true (read each frame); studs (999 = no ground within 200) | GliderTest 1.2: auto glide on a fall (GliderAuto models) |
| TrooPoseFallEnabled | troodon character | nil = true (read each frame) | TrooPose 1.2: fall / glide / landing pose without a leap (TrooFlapPhase "fall") |
| TrooZoneRadius | troodon character | 10 (TroodonModelData 1.5; was 5) | the glow zone radius x scale (40 studs wide) |
| TrooThrowWideEnabled | troodon character | nil = true (read each frame of a throw) | TrooPose 1.3: the 12 deg wider wind-up |

## Troodon parts build 1 (MDA-346..353; plan docs/plans/TROODON_PARTS_v1.0.md)
| Attribute | On | Values / default | Written / read by |
|---|---|---|---|
| SkillTree.TROO_PARTS; SkillTree.TROO_PARTS_B2_SOON | SkillTree module flags | true; true (olastfeather / oplume / ofortify / oricochet soon, not LIVE_MECH) | SkillTree 1.72 |
| SkillEffectsTrooPartsEnabled | SkillEffects script | switch (default true, read at each write; false = 1.47 + off values) | SkillEffects 1.48 |
| TrooPartMenderEnabled / Heal / Time / Range / Hop / Cooldown | troodon character | while omender bought + slotted (I 4 / 4 / 40 / false / 20; ★ 4 / 5.4 / 40 / true / 14.8) | SkillEffects 1.48 |
| TrooPartLanternEnabled / Range / Chain / Targets / Damage / Cooldown | troodon character | while olantern bought + slotted (I 40 / 24 / 2 / 8 / 14; ★ 40 / 32.4 / 3 / 8 / 10.3) | SkillEffects 1.48 |
| TrooPartSapEnabled / Range / Width / Time / Cooldown | troodon character | while osapwall bought + slotted (I 40 / 50 / 2.1 / 18; ★ 40 / 67.5 / 4 / 18) | SkillEffects 1.48 |
| TrooPartShedEnabled / Immune / Cooldown / KnockRadius / SlowMul / SlowTime | troodon character | while oshed bought + slotted (I 1 / 24 / 0 / 1 / 0; ★ 1.4 / 17.7 / 20 / 0.75 / 2) | SkillEffects 1.48 |
| TrooPartPortalEnabled / Range / Time / Squad / Cooldown | troodon character | while oportal bought + slotted (I 40 / 6 / false / 20; ★ 54 / 8.1 / true / 20) | SkillEffects 1.48 |
| TrooPartsSlotted | troodon character | diagnostic: comma list of the part ids written on ("" none) | SkillEffects 1.48 |
| TrooPartsServerEnabled; TrooPartsFitEnabled; TrooParts_<id>Enabled | TrooPartsServer script | true (read at start); true (read at each build; false = the mockup's seats); true per part (read on each apply) | TrooPartsServer 1.0 |
| TrooPartsServerVersion; TrooPartsLooksVersion; TrooPartsSegRoots | TrooPartsServer script | "1.0"; "1.0" / "missing"; 17 | TrooPartsServer 1.0 diagnostics |
| TrooPartsBuilt | troodon character | diagnostic "<id>=<pieces>,..." | TrooPartsServer 1.0 |
| OPartRole / OPartAnim / OPartGlow / OPartBaseColor / OPartIndex (pieces); OPartFrame / OPartBuiltScale (Weld OPartJoint); OPartId (model, marks) | OPart_<id> pieces | role "" / carry / carry1 / carry2 / shed / bracket; anim "" / spin / open / spring; glow key | TrooPartsServer 1.0 -> TrooPartsFX |
| LabOPartsEnabled | Lab script | true (read at each check; false = 1.13) | Lab 1.14 |
| MainMenuOPartsEnabled | MainMenu script | true (read at each check; false = 1.20) | MainMenu 1.21 |
| TrooMovesServerEnabled; TrooMoves_<id>Enabled (omender / olantern / osapwall / oshed / oportal); TrooMovesModeRulesEnabled; TrooMovesSquadEnabled; TrooMovesShedWatchEnabled | TrooMovesServer script | true each (read at each use) | TrooMovesServer 1.0 |
| TrooMoves_menderWindup 0.45 / menderFly 0.75 / menderTick 0.25 / menderHopFly 0.5; lanternWindup 0.42 / lanternFly 0.55 / lanternZapDelay 0.32 / lanternZapRadius 16 / lanternChainStep 0.12; sapWindup 0.34 / sapFly 0.5 / sapHeight 18 / sapThick 2 / sapSegments 5 / sapClear 3; shedWindup 0.15 / shedShoveTime 0.3; portalWindup1 0.4 / portalWindup2 0.52 / portalOpen1 0.35 / portalOpen2 0.8 / portalNear 10 / portalRadius 6 / portalTick 0.1 / portalLock 1 / portalClearW 6 / portalClearH 8 / portalStep 4 | TrooMovesServer script | numbers (read at each use) | TrooMovesServer 1.0 |
| TrooMovesTestAllyName | TrooMovesServer script | Studio-only test hook: a bot's name counts as a squadmate; unset at publish | TrooMovesServer 1.0 |
| TrooMovesServerVersion, TrooMovesHits, TrooMovesHeals, TrooMovesWalls, TrooMovesPortals, TrooMovesShedBlocks, TrooMovesSquadSkips, TrooMovesMode | TrooMovesServer script | diagnostics | TrooMovesServer 1.0 |
| TrooPart<Mender/Lantern/Sap/Shed/Portal>ServerResult (+ ResultAt), ReadyAt | troodon character | ok / badArg / dead / disabled / menu / stunned / pinned / dazed / silenced / cooldown / occupied / blocked / cancelled; press + cooldown | TrooMovesServer 1.0 |
| TrooMenderTarget / ArriveAt / Until / At / HopTo / HopAt / EndAt | troodon character | Mender Drone stamps (FX) | TrooMovesServer 1.0 |
| TrooLanternFrom / To / Flight / At / LandAt / ChainList / ZapAt | troodon character | Arc Lantern stamps (FX); targets TrooHitKind "zap" | TrooMovesServer 1.0 |
| TrooSapFrom / To / Flight / Width / Time / At / SplatAt / Result / EndAt; SapWallOwner / SapWallUntil (wall parts, CollectionService tag "SapWall", Workspace.TrooWalls) | troodon character; wall | Sap Wall stamps; the wall | TrooMovesServer 1.0 |
| TrooShedImmuneUntil; TrooShedBroke / At / BurstAt / Hits / BlockAt | troodon character | Feather Shed: its own immunity (stun / snare / daze / pin), NOT StunBreakImmuneUntil; stamps | TrooMovesServer 1.0 |
| TrooPortalA / B / OpenAt / Open2At / Until / At / EndAt (owner); TrooPortalLockUntil / From / To / UsedAt (user) | troodon character; user | Portal Feathers stamps; per-dino 1 s lock | TrooMovesServer 1.0 |
| TrooAttackSlowApplyEnabled; BindableFunction TrooSlowApply(model, mul, untilT) | TrooAttackServer script | true (read at each call) | TrooAttackServer 1.1 |
| SapWallBlock.ENABLED; SapWallBlockVersion / SapWallBlockChecks / SapWallBlockHits | SapWallBlock module (flag; script attributes) | true; diagnostics | SapWallBlock 1.0 (MDA-353; server hooks still to add) |
| SapWallStampEnabled; WallBlockedAt / WallBlockedPos (on the wall part a blocked check hit) | SapWallBlock module script; Sap Wall parts | true; stamps for TrooPartsFX | SapWallBlock 1.1 (MDA-353) |
| <Server>SapWallEnabled; <Server>SapWallBlocks / <Server>SapWallBlockedAt, Server = BiteServer, PounceServer, SlashServer, HeadbuttServer, HookServer, MineServer, ScreechServer, BotServer, DiloAttackServer, DiloMovesServer, HerreraMovesServer, TenoAttackServer, TenoMovesServer, TenoStatsServer, TheriAttackServer, TheriMovesServer, TheriSpinServer, TrooAttackServer, SkillEffects, TrooMovesServer | each server script | true (read at each hit; false = the previous version); diagnostics | MDA-353 (versions in VERSIONS.md) |
| Result values "wall": BiteLastContact, PounceClaimResult, SlashHitResult, HeadbuttHitResult, HookSmashResult (HookResult "blocked"), BotBiteResult / BotHeadbuttResult, TheriBolaResult, TheriReelResult; ScreechLastHit "wall:<name>"; DiloDartWallAt (dart stopped, rule "miss") | attacker character / bot | a Sap Wall stopped this attack | MDA-353 |
| MechaButtonsTrooEnabled | MechaButtons script | true (read at start; false = 1.38) | MechaButtons 1.39 (MDA-350) |
| AbilityBarTrooPartsEnabled | AbilityBar script | true (read at start; false = 1.34) | AbilityBar 1.35 (MDA-350) |
| TrooPartPoseEnabled | troodon model | true (read each frame; false = TrooPose 1.3) | TrooPose 1.4 (MDA-351) |
| TrooPartsFXEnabled, TrooPartsFX_omenderEnabled / _olanternEnabled / _osapwallEnabled / _oshedEnabled / _oportalEnabled; TrooPartsFX_menderWindup 0.45, _menderFly 0.75, _menderBack 0.75, _menderOrbit 3.5, _menderTick 0.25, _lanternWindup 0.42, _lanternLinger 0.9, _lanternArc 6, _sapWindup 0.34, _sapArc 7, _sapReturn 1.15, _shedWindup 0.15, _shedFling 0.7, _shedRadius 6, _portalWindup1 0.4, _portalWindup2 0.52, _portalFly1 0.35, _portalFly2 0.8, _portalRing 3, _portalUp 3.5; TrooPartsFXVersion / TrooPartsFXLast / TrooPartsFXEvents | TrooPartsFX script (StarterPlayerScripts) | true each; numbers read at each use; diagnostics | TrooPartsFX 1.0 (MDA-351) |
| TrooLanternGrabWideEnabled, TrooLanternGrabWideDeg | troodon model | true; 7 (deg, clamped -30..30, read each frame; false = TrooPose 1.4's grab keys) | TrooPose 1.5 (MDA-351) |
| SapWallArcEnabled, SapWallArcSegments; SapWallArcChecks, SapWallArcHits | SapWallBlock module (ServerStorage.DinoArcade) | true; 16 (1..64); diagnostics | SapWallBlock 1.2 (MDA-353) |
| TrooAttackServerSapArcEnabled, TrooMovesServerSapArcEnabled, TenoMovesServerSapArcEnabled, DiloMovesServerSapArcEnabled, HerreraMovesServerSapArcEnabled; <Server>SapArcBlocks / <Server>SapArcBlockedAt | each server script | true (read at each shot; false = no check of the lob's flight); diagnostics | TrooAttackServer 1.3, TrooMovesServer 1.2, TenoMovesServer 1.14, DiloMovesServer 1.5, HerreraMovesServer 1.8 (MDA-353) |
| TrooAttackPodArc, TrooMoves_lanternArc, DiloMovesMortarArc | TrooAttackServer / TrooMovesServer / DiloMovesServer script | 9 / 6 / 6.5 (studs at the 2x body, x scale / 2; = the FX arc) | MDA-353 |
| DiloMovesSapCloudEnabled | DiloMovesServer script | true (the cloud's venom ticks check cloud centre -> target) | DiloMovesServer 1.5 (MDA-353) |
| TrooPodWallAt / TrooPodWallPos, TrooLanternWallAt, TenoMortarWallAt, DiloMortarWallAt, GooWallAt | attacker character | server time (and hit point) of a lob stopped by a Sap Wall | MDA-353 |
| TrooMovesSapLookEnabled; TrooMoves_sapTransparency 0.08, TrooMoves_sapProfile "0.82,0.94,1,0.9,0.78" | TrooMovesServer script | true; numbers read at each wall | TrooMovesServer 1.3 (MDA-351) |
| TrooPartsFX_sapLookEnabled / _portalLookEnabled / _zapLookEnabled; TrooPartsFX_sapRise 0.3, _sapHardenFrom 0.2, _sapHarden 0.45, _sapWetT 0.45, _sapHardT 0.08, _portalRingR 4.2, _portalTube 0.32, _portalVaneR 5, _portalCentre 4.8, _zapLife 0.32 | TrooPartsFX script | true each; numbers read at each use | TrooPartsFX 1.1 (MDA-351) |
| TrooThrowLanternWideEnabled, TrooThrowLanternWideDeg | troodon model | true; 7 (deg, clamped -30..30, read each frame; applies only while TrooPartLanternEnabled is true; false = TrooPose 1.5's throw wind-up) | TrooPose 1.6 (MDA-351) |
| TrooPartsFX_menderLookEnabled; TrooPartsFX_menderDroneK 1, _menderHalo 3, _menderHaloT 0.88, _menderTrailW 1.1, _menderOrbitR 4.5, _menderOrbitUp 5.5, _menderTether 0.36, _menderPulse 0.75 | TrooPartsFX script | true (read at each press; false = 1.1's drone); numbers read at each use | TrooPartsFX 1.2 (MDA-351) |

## Balance pass 1 (MDA-357..364; plan docs/plans/BALANCE_PASS_v1.0.md) — repo only, not installed / not tested in Studio
Model numbers are generator output (old version = the flag in the last column, byte-identical). Stat rows and parts keep their additions on top (SkillTree 1.73).
| Attribute | Where | Value | Notes |
|---|---|---|---|
| PounceTickDamage / PounceLatchDrain / PounceLatchMaxTime (new) | raptor model (RaptorModelData 1.14, raptor_generator --v113 = 1.13) | 5 / 32 / 2.5 s (were 4 / 15 / none) | MDA-357: from full stamina (85 after the pounce cost) the latch lasts 2.5 s with ticks at 0.5 / 1.0 / 1.5 / 2.0 / 2.5 s: 8 + 5 x 5 = 33 (was 5.67 s, 52). Blade Claws max (land x1.35, interval 0.37 s): 11 + 6 x 5 = 41 + bleed. Drain 32 empties 85 at 2.66 s, so the 2.5 s tick survives a 50 ms hitch; the cap ends it. tools/tests/pounce_latch_sim.py |
| PounceLatchMaxTimeEnabled; PounceLatchCapReleases | PounceServer script | true (read each Heartbeat; false = 1.15, stamina only); count | PounceServer 1.16: release reason "time" once now - PounceLatchedAt >= PounceLatchMaxTime, after a tick due in the same Heartbeat |
| PounceLatchTicks | raptor character | count | PounceServer 1.16 diagnostic: tick hits in the current / last latch (0 at the latch) |
| PounceReleaseReason "time" | raptor character | — | PounceServer 1.16 (PounceTest drops off as for "stamina") |
| JumpCooldown | raptor / pachy / dilo / troodon / teno model | 0.25 (were 0.5 / 0.5 / 0.5 / 0.5 / 1) | MDA-364: RaptorModelData 1.14, PachyModelData 1.6, DiloModelData 1.4, TroodonModelData 1.6, TenoModelData 1.5. Herrera stays 0 (HerreraJump). Sprint Legs III x0.74 still applies; Mecha Legs / Hydraulic Leap write their own when slotted |
| TRexJumpBalanceEnabled; TRexJumpCooldown | TRexJump script | true (read at each apply; false = 1.0: JumpCooldown 1 where unset); 0.25 | TRexJump 1.1 (MDA-364): writes SkillBase_JumpCooldown = TRexJumpCooldown and JumpCooldown = it x SkillEffects' current multiplier, even where set |
| SlashDamage / SlashCharges / SlashRefill / SlashBleedDps | herrera model (HerreraModelData 1.5, --v14 = 1.4) | 15 / 3 / 2.5 s / 4 (were 7 / 2 / 4 / 2) | MDA-358. SlashServer DEFAULTS (8 / 2 / 4 / 3) and SkillEffects HERRERA_BASES (4 / 2 / 3) are fallbacks for a missing attribute only (unchanged). Razor Claws: x0.65 refill (1.63 s), +1 charge (4), III bleed 5 (SkillTree 1.73) |
| TrooPodDamage / TrooZoneDps / TrooPodCharges / TrooPodRefill | troodon model (TroodonModelData 1.6, --v15 = 1.5) | 12 / 6 / 3 / 2 s (were 6 / 3 / 2 / 3 s) | MDA-359. TrooAttackServer DEFAULTS (6 / 3 / 2 / 3) are fallbacks only. AbilityBar / ArenaTouch pips clamp to 3: 3 shown |
| MoveRunSpeed / MoveWalkSpeed; DiloBiteDamage / DiloDartDamage / DiloVenomDps; DiloHoldTime / DiloDartCooldown; JumpCharges | dilo model (DiloModelData 1.4, --v13 = 1.3) | 78 / 42.5; 15 / 10 / 4; 0.25 / 0.75 s; 2 (were 66 / 36; 10 / 6 / 2; 0.4 / 1.5; 0) | MDA-360 (walk x the run ratio 78 / 66). DiloAttackServer DEFAULTS are fallbacks only. Cobra Leap charges: JumpServer / JumpTest refill each after max(0.5, JumpCooldown) = 0.5 s and need 0.5 s between leaps |
| SkillEffectsDiloLeapKeepEnabled | SkillEffects script | nil = true (read at each write; false = 1.49) | SkillEffects 1.50: the 1.37 leap writer leaves a dilo's JumpCharges alone (it wrote 0) |
| MoveRunSpeed; TenoScratchDamage / TenoSlamDamage; JumpLaunchPower | teno model (TenoModelData 1.5, --v14 = 1.4) | 66; 12 / 25; 64 (were 52; 8 / 15; 54) | MDA-361 (walk 30 unchanged). TenoAttackServer DEFAULTS (8 / 40) are fallbacks only |
| MoveRunSpeed; TheriHitDamage1 / 2 / 3; JumpCharges / JumpCooldown | therizino model (TherizinoModelData 1.6, --v15 = 1.5) | 78; 11 / 11 / 24; 3 / 3 s (were 66; 9 / 9 / 20; 2 / 6 s) | MDA-362 (walk 36 unchanged). Overclock III +1 = 4 Spin Dives (pips clamp to 3) |
| MoveRunSpeed / BiteDamage | T-Rex model (TRexModelData 2.1, trex_generator --v20 = 2.0) | 74 / 30 (were 60 / 25) | MDA-363 (walk 32 unchanged). The live T-Rex is StarterPlayer.StarterCharacter: set the two attributes there at install. BotServer's T-Rex bot keeps its own biteDamage 25 |
| BiteDamage (pinned) | pachy / herrera / teno / dilo / troodon models | 25 | the generators copy the T-Rex attributes; the bite is off on these dinos, so the T-Rex's new 30 is not copied |
| SkillTree.BALANCE_PASS1; SkillTree.BAL1 | SkillTree module | true; old / new bases | SkillTree 1.73: Razor Claws III bleed +2 (5), Building Fury 14 / 30, Quick Draw hold 0.22 / 0.19 / 0.19 / 0.16 and recharge 0.63 / 0.5 (same ratio to the new base), step texts (Herrera, Therizino, Dilo, Teno, T-Rex Jaws I) |
| BotLatchBalanceEnabled; BotLatchMaxTime, BotLatchLandDamage, BotLatchTickDamage, BotLatchTickInterval | BotServer script | true (read at each latch; false = 1.27); 2.5 s, 8, 5, 0.5 s (read at each latch) | BotServer 1.28 (MDA-357): raptor bots latch 2.5 s, 8 + 5 x 5 = 33; the tick due at the end lands first. 1.27: BotLatchTime 6.7, 8 + 4 every 0.5 s |
| BotLatchTicks | raptor bot model | count | BotServer 1.28 diagnostic: tick hits in the current / last latch |
| JumpCharges | dilo model (DiloModelData 1.5, --v14 = 1.4) | 0 (1.4: 2) | MDA-360, Kepu 2026-11-09 "Plain 0.25 s": a plain leap, JumpCooldown 0.25. SkillEffectsDiloLeapKeepEnabled (SkillEffects 1.50) withdrawn: SkillEffects stays 1.49 |
| MoveWalkSpeed | teno (TenoModelData 1.6) / therizino (1.7) / T-Rex (TRexModelData 2.2 + StarterPlayer.StarterCharacter) | 38 / 42.5 / 39.5 (were 30 / 36 / 32) | MDA-361 / 362 / 363: walk x the run ratio, rounded to 0.5 |

## Shot pass (2026-11-09, plan docs/plans/SHOT_PASS_v1.0.md)
| Attribute | Where | Value | Meaning |
|---|---|---|---|
| ShotPassEnabled | script (DiloMovesServer, HerreraMovesServer, HookServer, InkServer, MineServer, ScreechServer, TenoMovesServer, TetherServer, TheriMovesServer, TrooMovesServer, DiloMovesFX, HerreraMovesFX) | true | false = the version before the shot pass |
| DiloMortarFlight / DiloMortarAssist | dilo character | 0.77 s / bot or player name ("" = no snap) | Toxin Mortar flight; the enemy it snapped to |
| DiloSpineFlight / DiloSpineRange | dilo character | flight / reach | Spine Burst (DiloMovesFX flies the spines this far) |
| QuillSpeed | herrera character | 135 | quill speed (HerreraMovesFX) |
| HookAssistDeg | pachy character | degrees, -1 | Grappling Hook snap angle (-1 = no snap) |
| ScreechAssistDeg | raptor character | degrees, -1 | Shock Cannon snap angle (-1 = no snap) |
| TenoMortarAimMode | teno character | "assist" | new mode: no dino near the crosshair, snapped to the nearest enemy within 45 degrees |
| TrooLanternFlight / TrooSapFlight / TrooLanternAssist | troodon character | 0.37 s / flight / name | Arc Lantern and sap pod flight; the enemy the lantern snapped to |
| TheriVolleyFlight | therizino character | 0.4 s | Feather Barrage blade flight |

## Camera modes (2026-11-09, plan docs/plans/CAMERA_MODES_v1.0.md)
| Attribute | Where | Value | Meaning |
|---|---|---|---|
| CameraMode | character (this client, CameraModes) | "classic" / "shift" / "shoulder" | the framing ShoulderCam 1.9 uses |
| CameraModeTouch / CameraModeMouse | player (CameraSettings) | "" / mode | saved choice per device type ("" = default: touch classic, mouse shoulder) |
| CameraButtonOff | player (CameraSettings) | false | true = the camera button under MENU is hidden |
| CameraTouchTest | player (test hook, this client) | nil | true = treat this device as touch (Studio phone emulator keeps MouseEnabled) |
| CameraModeNow / CameraModeKind / CameraModeSource | player (this client) | diag | mode in use, "touch" / "mouse", "pick" / "saved" / "default" |
| CameraModesLastPress / CameraButtonShown / CameraSettingsCard / CameraMenuCardHooks / CameraSettingsPill | player (this client) | diag | UI state |
| ShoulderCamShiftHeight | character | 0.6 x model top | Shift Lock camera height (Shoulder 0.35) |
| ShoulderCamMode | character | diag | mode ShoulderCam is framing |
| MechaClassicAimPoint / MechaClassicAimCount | character | diag | the Classic crosshair-point part target |
| ShoulderCamModesEnabled / ShoulderCamClassicClaim | ShoulderCam script | true | false = 1.8 / no Classic claim |
| MechaClassicAimEnabled / MechaTetherCamFixEnabled | MechaButtons script | true | false = 1.39 |
| CameraSettingsEnabled / CameraSettingsClassicMovement | CameraSettings script | true | off switches |
| CameraModesEnabled / CameraModesButtonEnabled / CameraModesMenuCardEnabled / CameraModesSettingsEnabled | CameraModes script | true | off switches |
| DiloSpitOnly / DiloSpitGap | Dilo character (DiloModelData 1.7) | true / 0.35 s | MDA-360: the ATTACK is the spit dart only, fired on the tap; seconds between spits (Quick Draw writes 0.26 / 0.19 / 0.14 / 0.14) |
| DiloSpitVenomAddDps / DiloSpitVenomAddTime | Dilo character (SkillEffects 1.51) | 0 / 0 | Venom Bite = spit poison: + per s / + s on the dart's venom (2 / 2 / 5 / 5, 0 / 1.5 / 0 / 1.5) |
| DiloSpitVenomDps / DiloSpitVenomTime | Dilo character (DiloAttackServer 1.7) | diag | the last spit dart's venom before the venom rule |
| DiloAttackSpitOnlyEnabled / DiloSpitGapGrace | DiloAttackServer script | true / 0.05 s | false = 1.6 (bite + hold dart); grace = how early a spit may arrive; diag DiloSpitOnlyDarts, DiloSpitOnlyBiteRefusals |
| DiloAttackTestSpitOnlyEnabled | DiloAttackTest script | true | false = 1.2 (bite on press, hold then release = dart); diag DiloAttackTestMode, DiloSpitTaps |
| DiloSpitTapPoseEnabled | Dilo model | true | false = DiloPose 1.4's spit track on a tap |
| ArenaTouchDiloSpitEnabled / AbilityBarDiloSpitEnabled | ArenaTouch / AbilityBar scripts | true | false = the dart pip fills over DiloDartCooldown (1.18 / 1.35) |
| SkillEffectsDiloSpitOnlyEnabled | SkillEffects script | true | false = DiloSpitGap = the base, spit venom adds 0 (1.49) |
| SkillTree.DILO_SPIT_ONLY / SkillTree.SPIT | SkillTree constant | true | 1.75: Quick Draw spitGap, Venom Bite = "Venom Spit" (false = 1.74) |

## Teno Tail Grab fix (TenoMovesServer 1.18, StunClient 1.4, MechaButtons 1.43, AbilityBar 1.37; 2026-11-09)

| Attribute | On | Default | Meaning |
|---|---|---|---|
| TenoGrabInRange / TenoGrabInRangeTarget | Teno player character (TenoMovesServer 1.18) | nil | every 0.1 s: true + the model's name when a Tail Grab press would catch a dino now (the press's own pick), false + "" when none; nil while the hint is off |
| TenoGrabSkipTreesEnabled / TenoGrabRangeHintEnabled | TenoMovesServer script | true | false = 1.17's landing ray (trees counted) / no in-range hint; diag TenoMovesGrabTreeSkips |
| StunLateTossEnabled | StunClient script | true | false = 1.3 (a toss that arrives during a stun is ignored); diag character StunLateTosses |
| MechaButtonsGrabHintEnabled | MechaButtons script | true | false = 1.42 look; diag character MechaButtonsGrabHint ("lit" / "dim" / "off") |
| AbilityBarGrabHintEnabled | AbilityBar script | true | false = 1.36 look; diag character AbilityBarGrabHint ("lit" / "dim" / "off") |

## Armor on every attack (MDA-366; BoneCrest 1.7 + SlashServer 1.11, HeadbuttServer 1.19, HookServer 1.12, MineServer 1.11, ScreechServer 1.15, DiloAttackServer 1.8, DiloMovesServer 1.10, HerreraMovesServer 1.10, TenoAttackServer 1.8, TenoMovesServer 1.19, TenoStatsServer 1.3, TheriAttackServer 1.7, TheriMovesServer 1.11, TheriSpinServer 1.4, TrooAttackServer 1.5, TrooMovesServer 1.7, SkillEffects 1.53; 2026-11-09)

| Attribute | On | Default | Meaning |
|---|---|---|---|
| StatDamageTakenMul | player character (StatServer); a Studio test may set it on a held bot | 1 | Thick Hide / Armored Hide / Wiry Frame: now multiplies every attack's damage and every attack DoT tick (BoneCrest.armor), not only bites / pounces. Self-costs, heals, falls, resets are not cut |
| BoneCrestArmorEnabled | BoneCrest module | true | false = armor() returns 1 for everyone (BoneCrestDefenseEnabled false does the same) |
| SlashServerArmorAllEnabled; SlashServerArmorCuts | SlashServer script | true; diag | false = the previous version (no armor on this script's hits); count of hits cut by armor |
| HeadbuttServerArmorAllEnabled; HeadbuttServerArmorCuts | HeadbuttServer script | true; diag | false = the previous version (no armor on this script's hits); count of hits cut by armor |
| HookServerArmorAllEnabled; HookServerArmorCuts | HookServer script | true; diag | false = the previous version (no armor on this script's hits); count of hits cut by armor |
| MineServerArmorAllEnabled; MineServerArmorCuts | MineServer script | true; diag | false = the previous version (no armor on this script's hits); count of hits cut by armor |
| ScreechServerArmorAllEnabled; ScreechServerArmorCuts | ScreechServer script | true; diag | false = the previous version (no armor on this script's hits); count of hits cut by armor |
| DiloAttackServerArmorAllEnabled; DiloAttackServerArmorCuts | DiloAttackServer script | true; diag | false = the previous version (no armor on this script's hits); count of hits cut by armor |
| DiloMovesServerArmorAllEnabled; DiloMovesServerArmorCuts | DiloMovesServer script | true; diag | false = the previous version (no armor on this script's hits); count of hits cut by armor |
| HerreraMovesServerArmorAllEnabled; HerreraMovesServerArmorCuts | HerreraMovesServer script | true; diag | false = the previous version (no armor on this script's hits); count of hits cut by armor |
| TenoAttackServerArmorAllEnabled; TenoAttackServerArmorCuts | TenoAttackServer script | true; diag | false = the previous version (no armor on this script's hits); count of hits cut by armor |
| TenoMovesServerArmorAllEnabled; TenoMovesServerArmorCuts | TenoMovesServer script | true; diag | false = the previous version (no armor on this script's hits); count of hits cut by armor |
| TenoStatsServerArmorAllEnabled; TenoStatsServerArmorCuts | TenoStatsServer script | true; diag | false = the previous version (no armor on this script's hits); count of hits cut by armor |
| TheriAttackServerArmorAllEnabled; TheriAttackServerArmorCuts | TheriAttackServer script | true; diag | false = the previous version (no armor on this script's hits); count of hits cut by armor |
| TheriMovesServerArmorAllEnabled; TheriMovesServerArmorCuts | TheriMovesServer script | true; diag | false = the previous version (no armor on this script's hits); count of hits cut by armor |
| TheriSpinServerArmorAllEnabled; TheriSpinServerArmorCuts | TheriSpinServer script | true; diag | false = the previous version (no armor on this script's hits); count of hits cut by armor |
| TrooAttackServerArmorAllEnabled; TrooAttackServerArmorCuts | TrooAttackServer script | true; diag | false = the previous version (no armor on this script's hits); count of hits cut by armor |
| TrooMovesServerArmorAllEnabled; TrooMovesServerArmorCuts | TrooMovesServer script | true; diag | false = the previous version (no armor on this script's hits); count of hits cut by armor |
| SkillEffectsArmorAllEnabled; SkillEffectsArmorCuts | SkillEffects script | true; diag | false = the previous version (no armor on this script's hits); count of hits cut by armor |

## Movement parts ~30% shorter cooldowns (MDA-365; SkillTree 1.79, SkillEffects 1.54; 2026-11-09)

| Attribute | On | Default | Meaning |
|---|---|---|---|
| SkillTree.MOVE_CD_PASS / MOVE_CD_MAP / MOVE_CD_TEXTS / MOVE_CD_TEXT_MISSES | SkillTree constant | true / table / table / 0 | 1.79: effects() swaps adrenCooldown 20 / 14.8 -> 14 / 10.3, legsCooldown 6 -> 4.2, servoCd 12 / 8 -> 8.4 / 5.6, leapCooldown 6 -> 4.2 (Teno), grappleCooldown 6 / 5 -> 4.2 / 3 (Therizino Dash), dJetsCooldown 6 -> 4.2, oPortalCooldown 20 -> 14; step texts rewritten; false = 1.78 |
| AdrenalineCooldown / ServoDashCooldown / JumpCooldown (Mecha Legs, Hydraulic Leap) / TheriGrappleCooldown / DiloJetsCooldown / TrooPortalCooldown | character (SkillEffects) | from effects() | now the x0.7 values above (Mecha Legs III: 4.2 x 0.65 = 2.73) |
| SkillEffectsMoveCdEnabled / SkillDashRechargeFast | SkillEffects script | true / 5.6 | 1.54: the Thrusters recharge written to DashRecharge = SkillDashRechargeFast while on (and SkillTree.MOVE_CD_PASS); false = SkillDashRecharge 8 |

## Arc Lantern tracking (MDA-376; TrooMovesServer 1.8, TrooPartsFX 1.3; 2026-11-09)
| Attribute | Where | Default | Meaning |
|---|---|---|---|
| TrooMovesLanternTrackEnabled | TrooMovesServer script | true (read at each press) | false = 1.7 (the landing fixed at the press, zap within 16 studs of it) |
| TrooMoves_lanternTrackLeash / TrooMoves_lanternTrackZapDelay | TrooMovesServer script | 1.5 / 0 | the landing follows the locked target while it is within leash x lanternZapRadius of the spot planned at the throw; s from landing to the tracked zap |
| TrooMovesLanternTracked / TrooMovesLanternTrackLost | TrooMovesServer script | diag | tracked first zaps / locks dropped (dead, out of range or past the leash) |
| TrooLanternTrack | troodon character | "" | the locked first target's name (set at the press, before TrooLanternAt); TrooLanternTo is re-stamped at the landing |
| TrooPartsFX_lanternTrackEnabled | TrooPartsFX script | true | the flying lantern homes on TrooLanternTrack; false = 1.2's fixed flight |

## Sap Wall 100 x 30, 8 s (MDA-373; SkillTree 1.81, SkillEffects 1.55, TrooMovesServer 1.9; 2026-11-09)
| Attribute | Where | Default | Meaning |
|---|---|---|---|
| SkillTree.TROO_SAP_PASS / SAP_MAP / SAP_HEIGHT / SAP_TEXTS / SAP_TEXT_MISSES | SkillTree constant | true / table / 30 / table / 0 | oSapWidth 50 / 67.5 -> 74 / 100, oSapTime 2.1 / 2.9 / 4 -> 4.2 / 5.8 / 8, oSapHeight 30; false = 1.80 |
| TrooPartSapHeight | troodon character (SkillEffects 1.55) | 30 while slotted, 0 off | the wall's height (studs) |
| SkillEffectsTrooSapHeightEnabled | SkillEffects script | true (read at start) | false = no TrooPartSapHeight (1.54) |
| TrooMovesSapHeightEnabled | TrooMovesServer script | true (read at each throw) | false = the wall is TrooMoves_sapHeight (18) tall as 1.8 |
| TrooSapHeight | troodon character | stamp | the thrown wall's height (before TrooSapAt) |

## Portal Rift (MDA-375; TrooMovesServer 1.10, TrooPartsFX 1.4, SkillTree 1.82, SkillEffects 1.56, SprintTest 1.24, TrooAttackServer 1.6, TrooAttackTest 1.1, MechaButtons 1.44, AbilityBar 1.38; 2026-11-09)
| Attribute | Where | Default | Meaning |
|---|---|---|---|
| TrooPortalRiftEnabled | TrooMovesServer script | true (read at each press) | false = 1.9's two-ring portal |
| TrooMoves_riftBoostMin / riftBoostMax / riftMinWalk / riftSample / riftPlaceMax / riftRadius / riftLock / riftSpeedMul / riftLen / riftTime / riftCooldown | TrooMovesServer script | 1.25 / 1.55 / 10 / 3 / 15 / 6 / 1 / 5 / 250 / 30 / 45 | placing speed x, cancel under (studs), path sample (studs), placing cap (s), end radius (studs), re-use lock (s), ride speed x run, fallbacks when the skill gives none |
| TrooMoves_riftBotsEnabled / TrooMovesRiftSafeEnabled | TrooMovesServer script | false / true | bots may ride / riders' health drops given back |
| TrooMovesRifts / TrooMovesRiftTrips / TrooMovesRiftCancels / TrooRiftSaves | TrooMovesServer script | diag | counts |
| TrooRiftPlacing, TrooRiftA, TrooRiftMax, TrooRiftSpeedMul, TrooRiftWalked, TrooRiftAt | troodon character | stamps | placing mode (TrooRiftAt last) |
| TrooRiftB, TrooRiftLen, TrooRiftPath, TrooRiftUntil, TrooRiftOpenAt; TrooRiftEndAt; TrooRiftCancelWhy / TrooRiftCancelAt | troodon character | stamps | open rift ("x,y,z;..." ground path) / close / cancel ("short" / "dead") |
| TrooPartPortalRechargeUsed | troodon character | 45 | the recharge the rift used (HUD fill) |
| TrooRiftTravelFrom / To / Speed / By / Until, TrooRiftTravelAt; TrooRiftTravelEndAt, TrooRiftTravelTime; TrooPortalLockUntil | rider | stamps | the ride |
| TrooPartPortalRiftLength / RiftTime / RiftCooldown | troodon character (SkillEffects 1.56) | 185-250 / 22-30 / 61-45 | from SkillTree oRiftLength / oRiftTime / oRiftCooldown |
| SkillTree.TROO_RIFT_PASS / RIFT_TEXTS / RIFT_TEXT_MISSES | SkillTree constant | true / 4 texts / 0 | false = 1.81 |
| SkillEffectsTrooRiftEnabled, SprintTestRiftEnabled, TrooAttackRiftBlockEnabled, TrooAttackTestRiftBlockEnabled, MechaButtonsRiftEnabled, AbilityBarRiftEnabled, TrooPartsFX_riftLookEnabled | each script | true | false = the version before |

## Arc Lantern stun + shock look (MDA-377; TrooMovesServer 1.11, TrooPartsFX 1.5, SkillTree 1.83; 2026-11-09)
| Attribute | Where | Default | Meaning |
|---|---|---|---|
| TrooMovesLanternStunEnabled | TrooMovesServer script | true (read at each zap) | false = 1.10: zaps do not stun |
| TrooLanternStunTime | TrooMovesServer script | 1 | s of stun on every zapped dino (StunnedUntil = max(current, zap + this)) |
| TrooMovesLanternStuns | TrooMovesServer script | diag | count of stuns written |
| TrooLanternStunUntil | zapped dino | stamp | the StunnedUntil the zap wrote (before the troodon's TrooLanternZapAt) |
| TrooLanternStunned | zapped dino | stamp | 0.1 s after the zap: the stun's length from the zap after Thick Hide / immunity rules (0 = immune / broken) |
| SkillTree.TROO_LANTERN_PASS / LANTERN_MAP / LANTERN_TEXTS / LANTERN_TEXT_MISSES | SkillTree constant | true / {oLanternDamage 8 -> 12} / 1 text / 0 | false = 1.82 (8 per zap, old text) |
| TrooPartsFX_lanternShockEnabled | TrooPartsFX script | true (read at each zap) | the Shock Cannon hit look + body arcs on each zapped dino; false = 1.4 |
| TrooPartsFX_shockWait / shockArcRate / shockArcLife | TrooPartsFX script | 0.25 / 24 / 0.16 | s to wait for the stun to replicate; body arcs per s; s each arc lives |
| TrooPartsFXShocks | TrooPartsFX script | diag | count of shock looks started |

## SkillEffects 1.57 (2026-11-10)
- `SkillEffectsTheriNoSlotEnabled` (script, default true): a therizino part that is not a button part (Overclock Joints, SkillTree 1.84 THERI_CLOCK_NOSLOT) is on whenever it is bought, slotted or not. false = 1.56 (slotted only).
- SkillTree module switches: `SkillTree.THERI_CLOCK_NOSLOT` (true = Overclock takes no slot), `SkillTree.TROO_PARTS_B2_LIVE` (now false = the troodon's 4 passives removed / soon).

## Troodon slot parts (2026-11-10, plan docs/plans/TROODON_SLOTPARTS_v1.0.md, MDA-378..383)
- SkillTree 1.85 module switch `SkillTree.TROO_SLOT_PARTS` (true): paths obloom (Bloom Tank, passive, no slot), oburst, odome, osleep, osentry (buttons).
- SkillEffects 1.58 `SkillEffectsTrooSlotEnabled` (script, true). Character attributes written: `TrooPartBloom` Radius / Time / End / EndHeal / EndSlow (when bought), `TrooPartBurst` Range / Heal / Radius / Boost / Time / Cut / Cooldown, `TrooPartDome` Range / Radius / Time / Cooldown, `TrooPartSleep` Range / Time / Cooldown / Split, `TrooPartSentry` Range / Reach / Time / Damage / Rate / Shots / Cooldown (when bought AND slotted), each + `Enabled`; diagnostic `TrooSlotPartsOn`.
- TrooSlotServer 1.0 (script): `TrooSlotServerEnabled`, `TrooSlot_<id>Enabled`, `TrooSlotModeRulesEnabled`, `TrooSlotSquadEnabled`, `TrooSlotHealWatchEnabled`, `TrooSlotSleepWakeEnabled`, `TrooSlotArmorAllEnabled` (all true); numbers `TrooSlot_throwWindup` 0.34, `burstFly` 0.45, `domeFly` 0.45, `domeOpen` 0.2, `domeGrow` 0.35, `domeShrink` 0.3, `sleepWindup` 0.3, `sleepSpeed` 150, `sleepSplitDelay` 0.2, `sentryFly` 0.5, `sentryOpen` 0.15, `sentryFirstShot` 0.5, `sentryScale` 7, `sentryShotSpeed` 220, `sentryPair` 0.07, `healWatchMaxFrac` 0.6; Studio-only `TrooSlotTestAllyName`. Stamps: `TrooBurst*`, `TrooDome*`, `TrooSleep*`, `TrooSentry*`, `TrooBloomPulse*`, `TrooBloomBaseRadius / BaseTime`; on targets `TrooBoostUntil / Mul`, `TrooHealCutUntil / Mul`, `TrooSleepUntil / By / At / WokeAt`.
- SapWallBlock 1.3 `SapWallDomeEnabled` (script, true): live Shield Domes (tag `TrooDome`, `TrooDomeUntil`) block lines / arcs that enter them.
- TrooPartsServer 1.2 `TrooPartsSlotLooksEnabled` (script, true), `TrooParts_<id>Enabled` for the 5 looks.
- TrooSlotFX 1.0 (client script): `TrooSlotFXEnabled`, `TrooSlotFX_<id>Enabled`.
- TrooPose 1.7 module switch `TrooPose.SLOT_POSES` (true).
- MechaButtons 1.45 `MechaButtonsTrooSlotEnabled` (true), `MechaButtons_oburstAimReach` 12, `_odomeAimReach` 12, `_osentryAimReach` 18 (body-aim landing distance). AbilityBar 1.39 `AbilityBarTrooSlotEnabled` (true).
- 1.86 tune (2026-11-10): SkillTree 1.86 module switch `SkillTree.TROO_SLOT_TUNE_186` (true): oBloomRadius 22 / 27 (44 / 54 wide), oDomeRadius 45 / 60.75 (90 / 121.5 wide), oSentryDamage 1.25, new oSentryTotal 20. SkillEffects 1.59 `SkillEffectsTrooSentryTotalEnabled` (script, true) adds character `TrooPartSentryTotal`. TrooSlotServer 1.1 `TrooSlotSentryCapEnabled` (script, true); turret `TrooSentryCap`, `TrooSentryDealt`; script diagnostic `TrooSlotSentryCapped`.
- 2026-11-10 11:30: TroodonModelData 1.11 `TrooPodDamage` 4 (was 6). SkillTree 1.87 module switch `SkillTree.TROO_SOON_REMOVED` (true) + `SkillTree.TROO_SOON_IDS` (the 4 troodon soon parts taken out of the area lists).
- TrooSlotFX 1.1 (client script, 2026-11-10): `TrooSlotFX_domeLatticeEnabled` (true), `TrooSlotFX_burstNovaEnabled` (true); numbers `TrooSlotFX_latticeDetail` 2, `_latticeThick` 0.5, `_latticeBuild` 0.55, `_latticeFall` 0.45, `_latticeScan` 1.4, `_latticePillars` 10, `_latticeRingSegs` 48, `_novaPetals` 6, `_novaOpen` 0.28, `_novaSize` 0.55, `_novaColumn` 40, `_novaDrift` 26, `_novaSwirl` 6; diagnostic `TrooSlotFXLatticeParts`.

## Troodon stat rows (2026-11-10, plan docs/plans/TROODON_STATS_v1.0.md, MDA-387..389)
- SkillTree 1.88 module switch `SkillTree.TROO_STATS` (true): paths tfeeder (Glow Feeder, health), tleech (Spore Leech, health), teyes (Hunter's Eyes, attack), tward (Zone Ward, defense), tfeet (Quick Feet, speed), twatch (Night Watcher, sig), dino "Troodon"; regen / lifesteal / jaws / hide / legs notFor Troodon. effects() fields: feederSelf, feederSquadMul, feederLinger, leechHeal, leechSquad, leechKill, eyesReach, eyesMark, eyesMarkMul, eyesSee, wardMul, wardSquad, wardLinger, feetRun, feetForward, feetAirJumps, feetTrail, feetTrailMul, feetTrailTime, watchRadius, watchSquad, watchDouble.
- SkillEffects 1.60 `SkillEffectsTrooStatsEnabled` (script, true): character `TrooStat<Field>` for each field (e.g. `TrooStatFeederSelf`, `TrooStatFeetTrailOn`, `TrooStatWatchRadius`) when bought; Quick Feet writes `JumpAirJumps` (`TrooFeetBaseAirJumps` + 1 at III) and `JumpDoubleForward` (30 at II); diagnostic `TrooStatsOn`.
- TrooAttackServer 1.7 `TrooAttackStatsEnabled` (script, true). Stamps on targets: `TrooMarkedUntil / By / Mul / Squad / See / At`, `TrooWatchDoubleAt`. Script diagnostics: `TrooStatFeederHeals`, `TrooStatLeechHeals`, `TrooStatLeechKills`, `TrooStatMarks`, `TrooStatWardStamps`, `TrooStatWatchDoubles`.
- BoneCrest 1.8 `BoneCrestMarkEnabled` (module switch, true): armor x `TrooMarkedMul` (cap 2) while `TrooMarkedUntil` is ahead.
- TrooStatsServer 1.0 (new script): `TrooStatsServerEnabled`, `TrooStats_dealtEnabled`, `TrooStats_watchEnabled`, `TrooStats_trailEnabled` (true); numbers `TrooStats_watchTick` 0.25, `_watchHold` 0.45, `_trailGap` 1.5, `_trailReach` 12, `_trailRadius` 10. Remote `DinoTrooTrailRequest`. Stamps: `LastDealtAt`, `TrooSeenUntil / By / Squad`, `TrooTrailUntil / Mul`, owner `TrooTrailPadCenter / Radius / Until / At`, `TrooTrailResult`. Diagnostics `TrooStatsSeenStamps`, `TrooStatsTrails`, `TrooStatsBoosts`.
- TrooStatsFX 1.0 (new client script): `TrooStatsFXEnabled`, `TrooStatsFX_watchEnabled`, `TrooStatsFX_markEnabled`, `TrooStatsFX_trailEnabled` (true); number `TrooStatsFX_maxOutlines` 10; diagnostics `TrooStatsFXOutlines`, `TrooStatsFXLast`.
- SprintTest 1.25 `SprintTestTrooFeetEnabled` (script, true): run x `TrooStatFeetRun` (MoveSpeedParts "quickFeet"), any speed x `TrooTrailMul` while `TrooTrailUntil` is ahead.

## Dilo part effects rework + Cobra Spring (2026-11-10, plan docs/plans/DILO_VFX_v1.0.md, MDA-390..395)
- DiloModelData 1.13 (Cobra Spring): `JumpWindup` 0.12, `TurnLimitRate` 540, `JumpBoost` 45.
- DiloPartsVFX 1.0 (client script): `DiloPartsVFXEnabled`, `DiloPartsVFX_dgatlingEnabled`, `_dmortarEnabled`, `_dhissEnabled`, `_dspineEnabled`, `_dpumpEnabled`, `_djetsEnabled`, `_doverEnabled` (true); numbers `DiloPartsVFX_maxParts` 350, `DiloPartsVFX_rateMul` 1; diagnostics `DiloPartsVFXVersion`, `DiloPartsVFXParts`, `DiloPartsVFXEffects`, `DiloPartsVFXEvents`, `DiloPartsVFXLast`, `DiloPartsVFXTrims`, `DiloPartsVFXError`. Local folder Workspace.DiloPartsVFX_Local.
- DiloMovesFX 1.6: `DiloMovesFXHandoffEnabled` (true; false = 1.5 even with DiloPartsVFX running).
- DiloFX 1.3: `DiloFXOverDartHandoff` (true), `DiloFXTakeoffEnabled` (true); diagnostic `DiloFXTakeoffs`.

## Arena Hardpoint (2026-11-10, plan docs/plans/HARDPOINT_v1.0.md, MDA-396..403)
- HardpointRules 1.0 numbers (module constants): RADIUS 45, DY 40, FIRST 5, POINT_TIME 60, NEXT_SHOWN 10, LIMIT 250, CLOCK 600, RESULTS 15, TICK 0.25, RING_DIRS 12, RING_RADII 300 / 260 / 340 / 220 / 380, NEAR_ENEMY 150, ENEMY_CAP 350, MATE_RANGE 300, MATE_W 0.4, MAX_GAP 2.
- HardpointServer 1.0 (script): `HardpointEnabled` (true), `HpMinPlayers` (1); diagnostics `HardpointServerVersion`, `HardpointState`, `HpTicks`, `HpRingSpots`.
- ReplicatedStorage.Hardpoint (state, read-only for clients): `HpLive`, `HpPhase`, `HpMatchStartAt`, `HpIndex`, `HpNextIndex`, `HpShowNext`, `HpPointEndsAt`, `HpOcc`, `HpScoreA`, `HpScoreB`, `HpClock`, `HpClockPaused`, `HpWinner`, `HpResultsEndAt`, `HpPoints`, `HpCountA`, `HpCountB`. ReplicatedStorage `HardpointLive`. Player `HardpointTeam` ("A" / "B"); test dummy `HardpointTestTeam`.
- SquadRules 1.1: ReplicatedStorage `HardpointTeamRules` (nil / true = the team branch while HardpointLive; false = 1.0).
- ArenaSpawnServer 1.3 (script): `ArenaSpawnHardpointEnabled` (true); player `ArenaSpawnKind` "hardpoint".
- StepAssistCore 1.1 (DinoIsland): `StepAssistMountainEnabled` (true), `StepAssistMountainMax` 17.5; diagnostic `StepAssistLastMountain`. Island `IslandVersion` 3.4, `IslandTrailStepsVersion` 1.1; MountainSteps.TrailSteps `TrailStepsVersion`, `TrailStepsFaces`, `TrailStepsParts`, `TrailStepsSkippedHigh`; parts `StepFace`.
- HardpointPointFX 1.0 (client script): `HardpointPointFXEnabled` (true), `HardpointPointFX_detail` 2 (1 = 36 border blocks, no low beam); diagnostics `HardpointPointFXVersion`, `HardpointPointFXParts`.
- HardpointHUD 1.1 (client script): `HardpointHUDEnabled` (true), `HardpointHUDMarkerFix` (true; false = 1.0 marker placement); diagnostics `HardpointHUDVersion`, `HardpointHUDState`.
- StepAssistCore 1.2 (DinoIsland): `StepAssistMountainScaleEnabled` (true), `StepAssistMountainRefHeight` 11.3, `StepAssistMountainScaleCap` 45; diagnostic (model) `StepAssistMountainMaxUsed`.

## Practice match (2026-11-10, plan docs/plans/PRACTICE_MATCH_v1.0.md, MDA-404..415)
- PracticeRules 1.0 (module constants): SIZE 5, AUTO_START 20, CONE 120, CLIMB_GIVE_UP 25, BOT_LEVEL 30, XP_MUL 0.1; DIFF Easy / Normal / Hard = react 0.8 / 0.5 / 0.3 s, sight 70 / 90 / 110, abil 0.25 / 0.5 / 0.85, retreat false / true / true, aimErr 14 / 8 / 3 degrees; BOT_LIVE {}.
- PracticeServer 1.2 (script): `PracticeEnabled` (true), `PracticeTeamSize` 5, `PrAutoStart` 20, `PrBotRespawn` 5, `PrRefill` 5, `PrBotLevel` 30, `PrBotXpMul` 0.1, `PrDifficultyDefault` "Normal", `PrBotNoCollide` (true), `PrLostEnabled` (true), `PrLostDistance` 2000, `PrLostY` -150; diagnostics `PracticeServerVersion`, `PracticeState`, `PrBots`, `PrServerMs`, `PrBrainError`, `PrBotsLost`, `PrLastLost`.
- ReplicatedStorage.Practice (read-only for clients): `PrPhase`, `PrStartAt`, `PrDifficulty`, `PrSize`, `PrRoster`, `PrResult`; ReplicatedStorage `PracticeLive`. Player: `PrInLobby`, `PrInMatch`, `PrSide`, `PrLastResult`, `PrLastAt`, `PrPlacedAt`.
- Practice bot model: `IsBot`, `PracticeBot`, `Bitable`, `Species`, `BotSpecies`, `DisplayName`, `DummyMaxHealth`, `DummyHealth`, `HardpointBotTeam`, `SkillXpMul` 0.1, `PracticeLoadout`, `SkillPath_<id>`, `BotState`, `BotRole`.
- ModeRules 1.1: reads ReplicatedStorage `PracticeLive`. SquadRules 1.2: reads model `HardpointBotTeam`. SkillServer 1.9: `SkillBotXpMulEnabled` (true), model `SkillXpMul`. PlaceGate 1.1: `PlaceGatePracticeEnabled` (true). ArenaPvP 1.3: `ArenaPvPPracticeEnabled` (true), state "practice". HardpointServer 1.1: `HardpointPracticeEnabled` (true); ReplicatedStorage.Hardpoint `HpBoard`, `HpPhase` "lobby".
- BotUse entrances (script attributes, default true): `BiteBotUseEnabled`, `PounceBotUseEnabled`, `HeadbuttBotUseEnabled`, `SlashBotUseEnabled`, `TrooAttackBotUseEnabled`, `DiloAttackBotUseEnabled`, `TenoAttackBotUseEnabled`, `TheriAttackBotUseEnabled`; diagnostics `<X>BotUseError`.
- KillFeedServer 1.0 (script): `KillFeedEnabled` (true), `KillFeedLastHitWindow` 5; diagnostics `KillFeedServerVersion`, `KillFeedSent`, `KillFeedNoKiller`, `KillFeedLast`.
- KillFeed 1.0 (client script): `KillFeedEnabled` (true), `KillFeedPhoneBanner` (true); diagnostics `KillFeedVersion`, `KillFeedMode`, `KillFeedLines`, `KillFeedLastLine`, `KillFeedBanner`.
- PracticeLobby 1.2 (client script): `PracticeLobbyEnabled` (true); diagnostics `PracticeLobbyVersion`, `PracticeLobbyState`, `PracticeLobbyLastPress`, `PracticeLobbyModeFired`, `PracticeLobbyToast`.
- MainMenu 1.22 (client script): `MainMenuModeChipEnabled` (true); player diagnostics `MainMenuMode`, `MainMenuLastPress` "chip" / "mode:<id>" / "play:<id>".
- HardpointHUD 1.2 (client script): `HardpointHUDBoardEnabled` (true), `HardpointHUDMarkerFeedGap` (true); diagnostics `HardpointHUDBoard`, `HardpointHUDBoardPress`.

## Team Tags (2026-11-10, plan docs/plans/TEAM_TAGS_v1.0.md, MDA-416..419)
- TeamTagRules 1.0 (module constants): FRIEND_MAX 400, CHEVRON_MAX 130, ENGAGE_NEAR 25, HURT_WINDOW 4, HURT_MAX 60. TeamTagShare 1.0 (script): diagnostics `TeamTagShareVersion`, `TeamTagShareState`.
- TeamTags 1.1 (client script): `TeamTagsEnabled` (true), `TeamTagsFriendMax` 400, `TeamTagsChevronMax` 130, `TeamTagsEngageNear` 25, `TeamTagsHurtWindow` 4, `TeamTagsHurtMax` 60; diagnostics `TeamTagsVersion`, `TeamTagsState`, `TeamTagsMode`, `TeamTagsFriends`, `TeamTagsChevrons`, `TeamTagsBars`, `TeamTagsTargets`, `TeamTagsError`. On TargetBar billboards (this client only): `TeamTagsOldMax`, `TeamTagsOldFill`.
- HardpointHUD 1.3 (client script): `HardpointHUDTagsYieldEnabled` (true); diagnostic `HardpointHUDTagsYielding`.

## Spawns v2 + compass + bot size (2026-11-11, plan docs/plans/HARDPOINT_SPAWNS_MARKER_v1.0.md, MDA-420..424)
- RaptorScale 1.9: `RaptorScaleOtherBotsEnabled` (true), `RaptorScalePracticeKeepSpeed` (true); uses HerreraScale / TenoScale / TherizinoScale / DiloScale / TroodonScale (2) for bots too.
- HardpointRules 1.1 constants: BAND_DIRS 24, BAND_RADII {420, 480, 540, 600}, BAND_EXTRA_RADII {360, 300}, BAND_MIN_SPOTS 8, MIN_ENEMY 250, ENEMY_CAP2 600, SEEN_PEN 400, SIGHT_MAX 700, OPEN_MIN_APART 600, OPEN_MAX_DIFF 60.
- HardpointServer 1.2: `HardpointScoredSpawnsEnabled` (true); diagnostics `HpBandSpots`, `HpOpening`, `HpSpawnLast`, `HpSpawnCount`.
- HardpointHUD 1.5: `HardpointHUDCompassEnabled` (true); diagnostics `HardpointHUDCompass`, `HardpointHUDCompassPlace` ("row" / "column").

## Far spawns + fair start + top compass + slim HUD (2026-11-11, plan docs/plans/HUD_SLIM_SPAWNS_FAR_v1.0.md, MDA-425..428)
- HardpointRules 1.2 constants: BAND2_RADII {700, 750, 800, 850, 900}, BAND2_EXTRA_RADII {650, 600}, SIGHT_MAX2 1000, OPEN_MIN_APART2 900, OPEN_RUN_DIFF 60.
- HardpointServer 1.3: `HardpointFarSpawnsEnabled` (true), `HardpointRunOpeningEnabled` (true), `HpRunAgentRadius` 4, `HpRunAgentHeight` 10; diagnostics `HpBandSpots2`, `HpRunPaths`; `HpOpening` gains "run" / "flat"; `HpSpawnLast` gains " far".
- HardpointHUD 1.6: `HardpointHUDCompassTopEnabled` (true), `HardpointHUDCompassBgT` 0.65, `HardpointHUDCompassStrokeT` 0.85, `HardpointHUDScale` 0.8 (1 = 1.5 size); `HardpointHUDCompassPlace` gains "top".

## Practice bot jobs (2026-11-11, plan docs/plans/BOT_JOBS_v1.0.md, MDA-429..432)
- PracticeRules 1.1 constants: BOT_SPECIES (7, no TRex), JOB_OF, HOLD_FIGHT 60, SELF_DEFENSE 20, DUEL_LEASH 250, GUARD_RING 45, GUARD_ZONE 110, GUARD_LEASH 90, TEAM_EVERY 1, FILL_MIN 5, MAX_ON_ONE 2, HOLD_WANT_OPEN 2, HOLD_WANT_HELD 1, RUN_WINDOW 10.
- PracticeServer 1.3: `PrBotNoTRex` (true), `PrJobsEnabled` (true); diagnostics `PrJobsA`, `PrJobsB`, `PrMaxOnOne`. Bot models: `BotJob`, `BotJobWhy`.

## Point marker v3 (2026-11-11, plan docs/plans/POINT_MARKER_v3.md, MDA-433..434)
- HardpointHUD 1.7: `HardpointHUDMarkerV3Enabled` (true), `HardpointHUDMarkerLift` 6, `HardpointHUDMarkerEdge` 28, `HardpointHUDMarkerBottomPhone` 110, `HardpointHUDMarkerBottomPC` 60, `HardpointHUDMarkerFade` 70, `HardpointHUDMarkerBlend` 0.15; diagnostic `HardpointHUDMarker` ("view" / "edge L|R|T|B" / "on point").

## Dilo spit ammo + Sonic Hiss, Troodon double tap (2026-11-11, plan docs/plans/DILO_TROO_TUNE_v1.0.md, MDA-435..440)
- DiloModelData 1.14: `DiloDartSpeed` 40, `DiloSpitMag` 5, `DiloSpitReload` 3.
- DiloAttackServer 1.10: `DiloSpitAmmoEnabled` (true); character `DiloSpitLeft`, `DiloSpitReloadAt`, `DiloSpitRefillWhy`; diagnostics `DiloSpitAmmoUsed`, `DiloSpitReloads`, `DiloSpitRefills`, `DiloSpitReloadRefusals`.
- DiloAttackTest 1.4: `DiloAttackTestAmmoEnabled` (true); character `DiloLocalSpitLeft`, `DiloLocalSpitReloadAt`, `DiloLocalSpitMag`. ArenaTouch 1.20: `ArenaTouchDiloAmmoEnabled` (true). AbilityBar 1.40: `AbilityBarDiloAmmoEnabled` (true).
- DiloMovesServer 1.11: `DiloHissBigEnabled` (true), `DiloPartHissRangeMul` 2, `DiloPartHissAngleMul` 2.
- TrooAttackServer 1.8: `TrooDoubleTapEnabled` (true), `TrooDoubleTap` 0.3, `TrooAllyAngle` 45; character `TrooPodAlly`; diagnostics `TrooAllyMarks`, `TrooAllyThrows`, `TrooAllyFallbacks`. TrooAttackTest 1.2: `TrooDoubleTapEnabled` (true), `TrooDoubleTap` 0.3; character `TrooLocalAllyAt`. TrooFX 1.2: `TrooFXAllyRingEnabled` (true), `TrooAllyAngle` 45; diagnostic `TrooFXRingAlly`.
- Lab 1.15 (MDA-444): Lab script `LabClipEnabled` (true, read at each redraw; false = the 1.14 detail panel); LocalPlayer diagnostics `LabClipVersion` "1.0", `LabClipState` (off / none / playing / error), `LabClipPart`, `LabClipStep` (1-4), `LabClipParts` (BaseParts in the clip scene, 0 when none).
- LabClipPlayer 1.0 (MDA-443): module table `M.CAM` (side 0.55, up 0.85, upH 0.6, back 0.72, backL 0.9, minL 1.8: the clip camera framing). LabClipRecipes 1.0 (MDA-442): per-part numbers live in the module (change them in the same commit as a part's tune).
- SkillTree 1.89 (MDA-441): `SkillTree.DILO_TEXTS_V2` (true; false = the 1.88 dilo texts), `DILO_TEXTS_V2_MISSES` (expected 0). StatSheet 1.8: `StatSheet.DILO_ABILITY_V2` (true; false = "Bite + Spit Dart").
- FontSwap 1.0 (MDA-450): script attribute `FontSwapEnabled` (true, read live; false = every original font and size back). Per text: `FontSwap` ("keep" / "silk" to override the rule); set by the swap: `FontSwapFrom` ("family|weight|style|EnumName"), `FontSwapSize`. LocalPlayer diagnostics `FontSwapVersion`, `FontSwapCount`, `FontSwapKept`, `FontSwapFit`. FontSwapRules 1.0: MAX_CHARS 24, MIN_SIZE 8, FIT_MIN 0.7, FIT_DEFAULT 0.88, LOUD / TITLE / NO_GLYPH tables.

## Island hub (2026-11-11, plan docs/plans/ISLAND_HUB_v1.0.md, MDA-452..460, ADR-011)
- HubRules 1.0 (module numbers): TRIP_TIME 5, GUARD 3, SAVE_WAIT 12, POLL 0.2, KEY_KEEP 60.
- ModeRules 1.2: reads ServerScriptService.HubServer `HubEnabled`, Workspace `ModeTestPractice` (Studio: practice kind; neither test attribute = hub), ReplicatedStorage `HubLive`.
- SquadRules 1.3: ReplicatedStorage `HubSafeRules` (nil/true; false = 1.2 sameChar); reads character `HubSafe`, player `SquadLeader`.
- HubServer 1.0: `HubEnabled` (true, read at start; false = today's Sandbox); diagnostics `HubServerVersion`, `HubState` (off / notHub / noIslet / on), `HubKind`, `HubTrips`, `HubTripsFailed`, `HubPlaced`. Writes ReplicatedStorage `ServerKind`, `HubOn`, `HubLive`; character `HubInZone`, `HubGuardUntil`, `HubSafe`; player `HubSpawnIndex`, `HubSpawnAt`, `HubTripMode`, `HubTripEndsAt`, `HubTripLeader`, `HubTripMembers`, `HubTripState`, `HubLastResult`, `HubLastAt`, `HubLastLeader`. Server-only BindableFunction `HubTest`.
- PortalIslet (ServerStorage model): `PortalIsletVersion` "1.0", `IsletCentre` (930, 0, 930), `IsletRadius` 95, `IsletFacing`; parts `HubSafeZone` + `HubZoneShape`, triggers `HubPortal` ("arena" / "bots"), `HubSpawn`.
- PlaceGate 1.2: `PlaceGateHubEnabled` (true); diagnostic `PlaceKind`, state "hubNoBots". ArenaPvP 1.4: `ArenaPvPHubEnabled` (true); state "hub". HardpointServer 1.4: `HardpointHubEnabled` (true); state "hub". PracticeServer 1.4: `PrHubGateEnabled` (true), `PrPrivateSideEnabled` (true), `PrPrivateTest` (Studio test only); ReplicatedStorage.Practice `PrPrivate`; diagnostic `PrArrivals`; state "hub".
- SquadServer 1.1: `SquadAllKindsEnabled` (true), `SquadMenuKeepEnabled` (true); player `SquadLeader`, `SquadJoinedAt`, `SquadTripKey`; diagnostic `SquadTripArrivals`; SquadTest hook "arrive" / "leader".
- ModeServer 1.3: `ModeIslandEnabled` (true); diagnostic `ModeServerKind`; action "island".
- PortalHUD 1.0: `PortalHUDEnabled` (true); player diagnostics `PortalHUDVersion`, `PortalHUDBanner`, `PortalHUDPanel`, `PortalHUDToast`, `PortalHUDTravel`.
- MainMenu 1.23: `MainMenuHubEnabled` (true). PracticeLobby 1.3: `PracticeLobbyHubEnabled` (true). SquadHUD 1.1: `SquadHUDLeaderStarEnabled` (true).
- Island hub 1.1 (Kepu 18:48 "bigger", "straight to the loading"): HubRules 1.1 TRIP_TIME 0 (TRIP_TIME_V10 5); HubServer 1.1 `HubAnchorTripEnabled` (true); PortalHUD 1.1 `PortalHUDLoadOnSaveEnabled` (true); PortalIslet 1.1 `IsletRadius` 130, portals 50 x ~62, 120 apart.
- Match preview + kind fix (Kepu 19:02): ModeRules 1.3 `M.KIND_WAIT_FIRST_PLAYER` (true), `serverKindWhy()`; ReplicatedStorage `ServerKindWhy` (HubServer 1.2). PracticeServer 1.5 `PrPreviewEnabled` (true), `PrLoadWaitMax` 30, `PrLoadHold` 5; Practice `PrLoading` (JSON); diagnostic `PrLoadingCount`. PracticeLobby 1.4 `PracticeLobbyPreviewEnabled` (true). MainMenu 1.24 `MainMenuPreviewEditEnabled` (true). Client-only player attribute `PrEditing`.
- ForceLandscape 1.0: `ForceLandscapeEnabled` (true, read live); LocalPlayer `ForceLandscapeVersion`, `ForceLandscapeOrientation`.
- MatchAwards 1.0 (ServerStorage.DinoArcade): pure; CFG mvpKill 100, mvpSec 10, kill 50, sec 1, win 100, draw 50, mvp 50, svp 25, practiceMul 0.1.
- SkillServer 1.10: `SkillGrantEnabled` (true); diagnostic `SkillGrants`; BindableFunction SkillGrantXp.
- KillFeedServer 1.1: `KillFeedPlayerKillStatEnabled` (true).
- HardpointServer 1.5: `HardpointAwardsEnabled` (true), `HpXpKill` 50, `HpXpPerSec` 1, `HpXpWin` 100, `HpXpDraw` 50, `HpXpMvp` 50, `HpXpSvp` 25, `HpXpPracticeMul` 0.1, `HpMvpKillPts` 100, `HpMvpSecPts` 10; diagnostics `HpAwardsLast`, `HpAwardsCount`; ReplicatedStorage.Hardpoint `HpAwards` (JSON).
- HardpointHUD 1.8: `HardpointHUDMatchEndEnabled` (true, read at start), `HardpointHUDSpotModelEnabled` (true); diagnostics `HardpointHUDEnd`, `HardpointHUDEndModel`, `HardpointHUDEndSkips`.

## Bots v2 (2026-11-11, plan docs/plans/BOTS_V2_v1.0.md, MDA-466..473)
- WaterSwim 1.1 (Script): `WaterSwimColumnsEnabled` (true, read at fill), `WaterSwimColumnStep` 4, `WaterSwimColumnStepBig` 8, `WaterSwimBigArea` 100000; diagnostics `WaterSwimMode`, `WaterSwimRays`. 1.0: `WaterSwimEnabled` (true, read at start and live), `WaterSwimSurface` -0.85, `WaterSwimFloorBelow` -0.8, `WaterSwimBotAssistEnabled` (true, per frame), `WaterSwimBotDepth` 8, `WaterSwimBotSpeedMul` 0.7, `WaterSwimBotClimbBoost` 30; kept `WaterSwimOld_<Terrain prop>`; diagnostics `WaterSwimVersion`, `WaterSwimState`, `WaterSwimBlocks`, `WaterSwimBotKicks`; bot model `BotSwimming`.
- SwimAssist 1.0 (LocalScript): `SwimAssistEnabled` (true, per frame), `SwimAssistDepth` 8, `SwimAssistSpeedMul` 0.7, `SwimAssistClimbAfter` 0.25, `SwimAssistClimbBoost` 30; player `SwimAssistVersion`, `SwimAssistState` (swim / land), `SwimAssistKicks`.
- Bot slows as attributes (TrooAttackServer 1.9, TenoMovesServer 1.20, TenoAttackServer 1.10, TheriMovesServer 1.12, HerreraMovesServer 1.11, MineServer 1.12, HeadbuttServer 1.21): `<ScriptName>BotSlowAttrEnabled` (true); bot model `SlowMul_<tag>`, `SlowUntil_<tag>` (read by PracticeRules.slowMul, floor 0.25).
- PracticeRules 1.2 (module): TIERS Easy / Normal / Hard / Elite (react, sight, abil, retreat, aimErr, strafe, dodge, kite, focusLow, lead, combo, loseTrack, speedMul, abilDelay), MIX_ORDER {Elite, Hard, Normal, Easy, Normal}.
- PracticeServer 1.7: `PrBrainV2Enabled` (true, per tick), `PrTiersEnabled` (true), `PrKitEnabled` (true, per tick), `PrPathBudget` 3, `PrKitDeny` ("", comma list), `PrKitAsyncEnabled` (true, per fire; PracticeKit), `PrArriveFlatEnabled` (true, per call; PracticeBrain2 2.1), `PrRoamEnabled` (true, per tick; PracticeBrain2 2.1); diagnostics `PrTiersA`, `PrTiersB`, `PrKitError`, `PrBrainError`; Practice `PrDifficulty` "Mixed".
- PracticeBrain2 2.1 (module, numbers in code): NEAR 20, DIRECT 40, REPATH 1.5, WATER_COST 3, CLIMB_NEAR 150, HOLD_TIME 12, ORBIT 8, KITE 22..42, DODGE_PUSH 38, DODGE_EVERY 1.4, ARRIVE_FLAT 4, ROAM_NEAR 6, ROAM_R 10, DUEL_WAIT 3; bot model `BotState`, `BotTarget`, `BotTier`, `BotStuckStep`, `BotStuckCount`, `BotRescues`, `BotLastRescue`, `BotDodges`, `BotLastAttack`, `BotAttacks`, `BotSpeedSet`, `BotSweeps`.
- PracticeKit 1.0 (module): bot model `BotLastPart`, `BotPartsUsed`, `BotPartsTried`; RETRY 2; BROKEN {hookarm}.
- SkillEffects 1.61: `SkillEffectsBotPassEnabled` (true); diagnostics `SkillEffectsBots`, `SkillEffectsBotError`.
- Bot entrance (MechaServer 1.7, CloakServer 1.8, ScreechServer 1.16, EnergyShieldServer 1.6, AdrenalineServer 1.7, ScentServer 1.3, MineServer 1.13, TrooMovesServer 1.12, TrooSlotServer 1.2, DiloMovesServer 1.12, TenoMovesServer 1.21, TheriMovesServer 1.13, HerreraMovesServer 1.12, ServoDashServer 1.4, HookServer 1.13, InkServer 1.9, TetherServer 1.6, VisorServer 1.3, MedStationServer 1.4): `<ScriptName>BotMechaEnabled` (true, per call); diagnostic `<ScriptName>BotMechaError`; child BindableFunction `BotMechaUse`.
- PracticeLobby 1.6: `PracticeLobbyMixedEnabled` (true, per frame).

## Grappling Hook fix (2026-11-12, #36)
- SkillTree 1.90 (module constant): `SkillTree.HOOK_KEEP_OTHERS` (true; false = 1.89, pachy hook range 0). PracticeKit 1.1 reads it for bot loadouts.

## Match end timing + auto island (HardpointHUD 1.9 / 1.10, 2026-11-12)
- `HardpointHUDEndTimingV2Enabled` (true; spotlight length read at start, guard per tap), `HardpointHUDSpotSec` 6, `HardpointHUDSkipGuard` 1.5; diagnostic `HardpointHUDEndSkipsIgnored`.
- `HardpointHUDAutoIslandEnabled` (true, per frame), `HardpointHUDAutoIslandLead` 1; diagnostic `HardpointHUDAutoIsland` ("waiting" / "sent" / "chose:<press>" / "member" / "off").

## Score per teammate (HardpointRules 1.3 / HardpointServer 1.6, 2026-11-12)
- HardpointRules `M.SCORE_PER_MATE` (true). HardpointServer `HpScorePerMateEnabled` (true, per tick; false = 1 a second).

## Climb routes (PracticeClimb 1.0 / PracticeBrain2 2.2, 2026-11-12)
- PracticeServer `PrClimbRoutesEnabled` (true, per tick), `PrClimbEarlySec` 20. PracticeClimb: MIN_Y 40, LINK_FLAT 34, LINK_DOWN 9, MIN_TILES 10, MIN_DROP 60, JOIN_FLAT 24, JOIN_DY 8, REACH 10, OFF_ROUTE 60, STEP_RISE 2.5, JUMP_NEAR 14; diagnostics `PracticeClimbVersion`, `PracticeClimbRoutes`, `PracticeClimbTiles`; bot model `BotClimbIdx`, BotState "climb".

## Loading bar carries over a trip (EggLoader 1.2, 2026-11-12)
- `EggLoaderCarryEnabled` (true, read at start); ScreenGui attribute `EggLoaderCarry`; player diagnostic `EggLoaderArriveFrom`; ARRIVE_FLOOR 0.5 in code.

## Rift Gates (PortalRift.build 1.0 / PortalFX 1.0 / HubServer 1.3, 2026-11-12)
- PortalFX: `PortalFXEnabled` (true, per frame), `PortalFXSpin` 70, `PortalFXChase` 6, `PortalFXFar` 400, `PortalFXPhoneMul` 0.5; player diagnostics `PortalFXVersion`, `PortalFXState`, `PortalFXFlares`.
- HubServer: `HubPortalFlareEnabled` (true, per trip); portal model `PortalFlareAt`.
- Islet parts: `Legacy`, `LegacyTransparency`, `LegacyCollide`, `LegacyLight`, `LegacyCFrame`; Sparks `BaseRate`; VortexHub `BaseCFrame`; models `RiftVersion`, islet `PortalRiftVersion`.

## Mode loading (EggLoader 1.3 / MainMenu 1.25, 2026-11-12)
- EggLoader `EggLoaderBriefingEnabled` (true, read at start); gui `EggLoaderSquad`; player `EggLoaderBrief`.
- EggLoader 1.4 `EggLoaderMatchOnlyEnabled` (true, read at start): map + HOW TO WIN only on ARENA / VS BOTS; PLAY on a hub server shows ISLAND; false = 1.3.
- EggLoader 1.5 `EggLoaderIslandEggEnabled` (true, read at start): non-match loads (ISLAND, PLAY on a hub server) show the egg pod; false = 1.4's slim island screen.
- MainMenu `MainMenuIslandLoaderEnabled` (true, per trip).
- PracticeBrain2 2.3: PracticeServer `PrRushPointEnabled` (true, read per tick): no enemy alive -> every bot onto the point; model `BotRushes`, BotState "rush".
- PracticeBrain2 2.4: PracticeServer `PrFeelersEnabled` (true, read per call): feeler rays; model `BotFeel` (clear / left / right / blocked), `BotFeelSteers`.
- PortalHUD 1.2: `PortalHUDSafeBriefEnabled` (true, per frame), `PortalHUDSafeSec` (5): SAFE AREA / LEAVING SAFE AREA titles for 5 s; PortalHUDBanner + "safeDone" / "leaving" / "leftDone".
- EggLoader 1.6 `EggLoaderWinTextEnabled` (true, read at start): match screens say only how to win; false = 1.3 text.
- DiloFX 1.4 `DiloFXBotsEnabled`, TrooFX 1.3 `TrooFXBotsEnabled` (true, read at start): bot darts / pods drawn.
- PracticeKit 1.2: PracticeServer `PrKitAllEnabled` (true, per think): every slot part used in a fight, no roll. PracticeBrain2 2.5: `PrAttackFirstEnabled` (true, per tick): main attack first.
- PracticeServer 1.8 `PrBotXpMul` default 0.5; HardpointServer 1.7 `HpXpPracticeMul` default 0.5.
- JumpServer 1.7 `JumpServerBotMechaEnabled` (true); PracticeKit 1.3 PracticeServer `PrKitLast4Enabled` (true): bots use Blood Rush / Mecha Legs / Glider / Stun Breaker; model `BotGlides`.

## Pre-game Part 1 (PracticeServer 1.9 / PregameScreen 1.0 / ArenaRecordServer 1.0 / PregameModels 1.0, 2026-11-13)
- PracticeServer 1.9 `PrPregameEnabled` (true, per tick / request): lineup + intro + ready; `PrEliteMixEnabled` (true, read at start): bots 2 Elite + 2 Hard; `PracticeTeamSize` default 4. State: Practice `PgPhase` ("lineup" / "intro" / ""), `PgEndsAt`; player `PgReady`. Requests "ready" / "unready".
- PracticeRules 1.3: `ELITE_MIX`, `ELITE_ORDER`, `PG_LINEUP` 30, `PG_READY` 5, `PG_INTRO` 8.
- ArenaRecordServer 1.0 `ArenaRecordEnabled` (true), `ArenaRecordWriteEnabled` (false in Part 1), `ArenaRecordSaveEnabled` (true; false for Studio tests). Player `ArenaW`, `ArenaL`, `ArenaRecordReady`. Diagnostics ArenaRecordState / Loads / Writes / Fails / Last.
- PregameModels 1.0 `PregameModelsEnabled` (true). Diagnostics PregameModelsState / Bodies / Parts / Missing.
- PregameScreen 1.0 `PregameScreenEnabled` (true, per frame), `PregameFlatIcons` (false). Diagnostics PregameScreenState / Step / LastPress / Draft.
- PracticeLobby 1.7 `PracticeLobbyPregameHide` (true, per frame).

## Pre-game Part 2: Arena queue + Arena 4v4 (HubServer 1.4 / PortalHUD 1.3 / PracticeServer 1.10 / ArenaRecordServer 1.1, 2026-11-13)
- HubRules 1.2: `QUEUE_SIZE` 8, `TEAM_SIZE` 4, `QUEUE_WAIT` 30, `FOUND_SHOW` 1.5. ModeRules 1.4 `TRIP_ARENA_PRACTICE` (true).
- HubServer 1.4 `HubArenaQueueEnabled` (true). Player `HubQueueState` ("queued" / "found" / ""), `HubQueueSince`, `HubQueueCount`, `HubQueueNeed`. RemoteEvent `HubQueueRequest` ("leave"). Diagnostics HubQueued, HubQueueMatches. Test hook HubTest "queue" / "leaveQueue".
- PortalHUD 1.3 `PortalHUDQueueEnabled` (true). Diagnostic player PortalHUDQueue.
- PracticeServer 1.10 `PrArenaMatchEnabled` (true); Studio tests `PrArenaMatchTest`, `PrArenaTestEligible`. Practice `PrArena`. Diagnostics PrArenaState / PrArenaEligible / PrArenaLeft / PrArenaResult. Sets HardpointServer `HpXpPracticeMul` = 1 on Arena match servers.
- ArenaRecordServer 1.1 `ArenaRecordWriteEnabled` default true.

## PracticeKit 1.4: Elite combos (MDA-498)
- PracticeServer `PrKitCombosEnabled` (true, per think): Elite bots chain setup parts (control, closing-in mobility) into payoffs. false = 1.3.
- PracticeServer `PrComboWindow` (2, per setup): seconds the combo window stays open after a setup part is used.
- Bot model (diagnostics): `BotCombos` (setups that opened a window), `BotComboHits` (payoff parts used in a window), `BotComboLast` ("<setup> >" / "<setup> > <payoff>").

## Arena record v1.1 (MDA-493..497)
- ArenaRecordRules 1.1: `LAST_N` 10, `S_MAX` 9999 (module constants); record {w, l, lastMatch, last, s}.
- ArenaRecordServer 1.2 `ArenaRecordMatchAttrsEnabled` (true, per call). Player: `ArenaLast` (string w/l, ≤10), `ArenaStreak` (number), per result `ArenaMatchFrom` ("w-l" / "-"), `ArenaMatchLast`, `ArenaMatchOut` ("w" / "l" / "n"), `ArenaMatchId` (set last).
- MainMenu 1.26 `MainMenuArenaRecordEnabled` (true, per draw). Player diagnostic `MainMenuArenaRecord` ("shown w-l" / "hidden").
- HardpointHUD 1.11 `HardpointHUDRecordLineEnabled` (true, per frame). Diagnostic `HardpointHUDRecordLine` ("w" / "l" / "n" / "none").
- IslandTags 1.0 (new): `IslandTagsEnabled` (true), `IslandTagsMax` (80 studs), `IslandTagsMaxCount` (12), per frame. Diagnostics `IslandTagsVersion`, `IslandTagsState`, `IslandTagsShown`.
- HardpointHUD 1.12 `HardpointHUDArenaLabelEnabled` (true, per frame): Arena 4v4 results read "ARENA". false = 1.11.
- SkillServer 1.11 `SkillTestMaxAllEnabled` (true, per publish; change republishes): every live part + every stat row at step 4 for every dino, never saved. Player diagnostic `SkillTestStats` (stat rows given).
- HubServer 1.5: `HubPlaceSafeEnabled` (true), `HubPlaceHold` (0.3 s), `HubPlaceCheckA` (1 s), `HubPlaceCheckB` (3 s), `HubPlaceFixRadius` (60 studs from the SpawnLocation), `HubPlaceFixMax` (2). Diagnostics: script `HubPlaceFixes`; player `HubPlaceLast`.
- HardpointServer 1.8 `HpStartLeadEnabled` (true, per start), `HpLeadMax` (30 s): practice start lead moves HpMatchStartAt forward.
- PracticeServer 1.11 `PrPrematchEnabled` (true, per match start), `PrPrematchLead` (5 s; warm-up = lead + 5). State: Practice `PrPrematch`. Diagnostic `PrPrematchHeld` (humans held now).
- PrematchCountdown 1.0 (new) `PrematchCountdownEnabled` (true, per frame). Diagnostics `PrematchCountdownVersion`, `PrematchCountdownState` ("off" / "count <n>" / "go").
- SkillServer 1.12 `SkillSavedLoadoutEnabled` (true, per lineup / request). Player `SkillSavedLoadout` (4 ids, comma-joined), `SkillLoadoutFrom` ("saved" / ""); SkillLastResult "saved".
- Lab 1.16 `LabSaveLoadoutEnabled` (true, per layout / draw).
- PregameScreen 1.2 `PregameSavedTagEnabled` (true, per draw).
- TrooMovesServer 1.12 `TrooMovesSapChargesEnabled` (true, per throw), `TrooMoves_sapCharges` (2). Character `TrooPartSapCharges`, `TrooPartSapLeft`.
- SkillTree 1.91 `SkillTree.TROO_SAP_CHARGES_TEXT` (true). Diagnostic `SkillTree.SAP_CHARGES_TEXT_MISSES` (0).
- AbilityBar 1.41 `AbilityBarSapChargesEnabled` (true, at start). MechaButtons 1.46 `MechaButtonsSapChargesEnabled` (true, per draw).
- TrooPartsFX 1.6 `TrooPartsFX_lanternLoudEnabled` (true, per zap); numbers `TrooPartsFX_lanternBoltMul` (2), `_lanternBoltLife` (0.6 s), `_lanternBoltTravel` (0.08 s), `_lanternForks` (3), `_lanternFlashTime` (0.12 s), `_shockTagMax` (150 studs), `_shockTagUp` (5.5 studs). Diagnostic `TrooPartsFXShockMarks`.
- DiloAttackServer 1.11 `DiloSnipeEnabled` (true), `DiloSnipeDamage` (25), `DiloSnipeRangeMul` (2), `DiloSnipeSpeedMul` (2), `DiloSnipeRadius` (1.5), `DiloSnipeMaxOff` (100°). Character `DiloSnipeAt`, `DiloSnipeHitRule`, `DiloSnipeDmg`. Diagnostics `DiloSnipes`, `DiloSnipeHits`.
- DiloAttackTest 1.5 `DiloAttackTestSnipeEnabled` (true), `DiloSnipeHold` (1.5 s). Character `DiloSnipeHolding`, `DiloSnipeHoldStart`, `DiloSnipeAim`, `DiloSnipesSent`.
- DiloSnipeCam 1.0 (new) `DiloSnipeCamEnabled` (true), `DiloSnipeFov` (50), `DiloSnipeEyeUp` (1.0), `DiloSnipeEyeBack` (0.5), `DiloSnipePitchStart` (0), `DiloSnipePitchMin` (-40), `DiloSnipePitchMax` (40), `DiloSnipeMouseSens` (0.2), `DiloSnipeTouchSens` (0.25), `DiloSnipePadSpeed` (160), `DiloSnipeRingAfter` (0.25 s). Character `DiloSnipeCamState`, `DiloSnipeYaw`, `DiloSnipePitch`.
- ShoulderCam 1.10 `ShoulderCamExternalEnabled` (true); character `ShoulderCamExternal`.
- DiloFX 1.5 `DiloFXSnipeEnabled` (true), `DiloFXSnipeScale` (2).
- DiloSnipeCam 1.1 `DiloSnipeScopeEnabled` (true, per frame), `DiloSnipeScopeRadius` (26 px), `DiloSnipeReturnEnabled` (true, at release). DiloAttackServer 1.12 `DiloSnipeSpeedMul` default 6 (was 2).
- SkillTree 1.92 `SkillTree.DILO_SCOPE` (true): part `dscope` effects `dScopeMin` (15), `dScopeMax` (40), `dScopeCharge` (1 s), `dScopeRange` (150 / 200), `dScopeCooldown` (10 / 8), `dScopeMark` (0 / 3).
- SkillEffects 1.62 `SkillEffectsDiloScopeEnabled` (true, at start). Character `DiloPartScopeEnabled`, `DiloPartScopeMin`, `DiloPartScopeMax`, `DiloPartScopeCharge`, `DiloPartScopeRange`, `DiloPartScopeCooldown`, `DiloPartScopeMark`.
- DiloPartsServer 1.3 `DiloPartsScopeEnabled` (true, at start), `DiloPartsScopeUpDeg` (65°), `DiloParts_dscopeEnabled` (true). Model `DPart_dscope`; muzzle Attachment on Head.Root (DPartId "dscope").
- DiloMovesServer 1.13 `DiloMovesScopeEnabled` (true, per request), `DiloMoves_dscopeEnabled`, `DiloScopeRadius` (1.5 x scale), `DiloScopeMaxHold` (10 s). Remote `DinoDiloScopeRequest(stamp, "start" / "fire" / "cancel", dir)`. Character `DiloScoping`, `DiloScopeStartAt`, `DiloScopeShotFrom`, `DiloScopeShotTo`, `DiloScopeTarget`, `DiloScopeDmg`, `DiloScopeCharge`, `DiloScopeRule`, `DiloScopeMarkFor`, `DiloScopeShotAt`, `DiloPartScopeReadyAt`, `DiloPartScopeServerResult(At)`; target `DiloScopeMarkUntil`, `DiloScopeMarkBy`, `DiloScopeMarkSquad`. Diagnostics `DiloScopeShots`, `DiloScopeHits`.
- MechaButtons 1.47 `MechaButtonsScopeEnabled` (true, at start). Character `DiloScopeAim`, `DiloScopeAimAt`, `DiloScopeFiredAt`, `MechaScopeLast`, `MechaScopeFired`.
- AbilityBar 1.42 `AbilityBarScopeEnabled` (true, at start).
- DiloSnipeCam 1.2 `DiloScopeViewEnabled` (true, per frame), `DiloScopeFov` (30), `DiloScopeRaise` (0.2 s), `DiloScopeHole` (0.44), `DiloScopeSensMul` (0.6), `DiloScopeRecoilHold` (0.3 s), `DiloScopeKick` (4°). Character `DiloScopeHoleNow`; state "scope".
- DiloMovesFX 1.7 `PartsFXScopeEnabled` (true), `DiloScopeUpDeg` (65°), `DiloScopeSwing` (0.2 s). Diagnostic `DiloMovesFXScopeShots`.
- DiloAttackTest 1.6 `DiloAttackTestSpitPressEnabled` (true, at start) -> `DiloAttackTestSnipeEnabled` starts false.
- MechaButtons 1.48 `MechaButtonsScopeOnePressEnabled` (true, per press). Character `MechaScopeRepress`.
- DiloMovesFX 1.8 `PartsFXScopeBoltEnabled` (true, per shot), `DiloScopeBoltTime` (0.12 s), `DiloScopeBeamLinger` (0.6 s).
- DiloSnipeCam 1.3 `DiloScopeShotHoldEnabled` (true, per frame), `DiloScopeShotHold` (0.5 s).
- SkillTree 1.93 `SkillTree.HERRERA_CRUISE` (true): part `cmissile` effects `cmDamage` (40), `cmRadius` (45 / 55), `cmCooldown` (25 / 20), `cmCrater` (0 / 4 s), `cmCraterDps` (0 / 8).
- SkillEffects 1.63 `SkillEffectsHerreraCruiseEnabled` (true, at start). Character `CruiseEnabled`, `CruiseDamage`, `CruiseRadius`, `CruiseCooldown`, `CruiseCrater`, `CruiseCraterDps`.
- HerreraPartsServer 1.5 `HerreraPartsCruiseEnabled` (true, at start), `HerreraParts_cmissileEnabled`. Model `HPart_cmissile` (roles base / silo / band / lid / missile / light / hazard).
- HerreraMissileServer 1.0 `HerreraMissileServerEnabled` (true, per request), `CruiseHeight` (250), `CruiseAhead` (40), `CruiseFall` (30 /s), `CruiseSteer` (30 /s), `CruiseBoostMul` (3), `CruiseMaxFlight` (10 s), `CruiseSlack` (2), `CruiseHoldBodyEnabled` (true). Remote `DinoCruiseMissileRequest(stamp, nil/"launch" / "steer" / "boost" / "impact", pos)`. Character `CruiseReadyAt`, `CruiseFlying`, `CruiseDropping`, `CruiseBoosted`, `CruiseStart`, `CruisePos`, `CruiseLaunchAt`, `CruiseBoomPos`, `CruiseBoomRadius`, `CruiseHits`, `CruiseHitCount`, `CruiseCraterUntil`, `CruiseCraterTicks`, `CruiseBoomAt`, `CruiseServerResult(At)`. Diagnostics `CruiseLaunches`, `CruiseBlasts`, `CruiseHitsTotal`, `CruiseClamps`.
- HerreraMissileCam 1.0 `HerreraMissileCamEnabled` (true, per launch), `CruiseFall`/`CruiseSteer`/`CruiseBoostMul` (mirror the server), `CruiseSendGap` (0.1 s), `CruiseMouseSens` (0.12), `CruiseTouchFull` (70 px), `CruisePitch` (-72°), `CruiseFov` (70), `CruiseAfter` (1.6 s), `CruiseAfterUp` (70), `CruiseAfterBack` (70), `CruiseLaunchView` (0.6 s), `CruiseShake` (1.5), `CruiseThermalEnabled` (true), `CruiseMaxFlight` (10). Character `CruiseCamState`, `CruiseLocalImpact`.
- HerreraMissileCam 1.1 `CruiseV11Enabled` (true, per launch / frame: pad, hide other screens, keys-only PC, faster steering), `CruiseSteerV2` (90 /s), `CruisePadRadius` (80 px, at start), `CruiseHideHoldEnabled` (true, per launch: hold self-re-enabling screens off).
- HerreraMissileServer 1.1 `CruiseSteerV2Enabled` (true, per update), `CruiseSteerV2` (90 /s; x 0.5 boosted).
- HerreraMissileFX 1.0 `HerreraMissileFXEnabled` (true). Diagnostic `HerreraMissileFXEvents`.
- MechaButtons 1.49 `MechaButtonsCruiseEnabled` (true, at start). AbilityBar 1.43 `AbilityBarCruiseEnabled` (true, at start).
- PracticeServer 1.12 `PrPrematchLockEnabled` (true, per place / refresh), `PrPrematchLockMax` (15 s). Character `PrematchLockUntil` (server time; locked while > now).
- Move servers (31, MDA-528): no new attributes; they read character `PrematchLockUntil`.
- Move scripts (MDA-529): no new attributes. MechaButtons 1.50 `PrematchLockLookEnabled` (true, per frame), diagnostic character `MechaButtonsLockedPresses`. AbilityBar 1.44 `PrematchLockLookEnabled` (true), diagnostic character `AbilityBarLocked`. ArenaTouch 1.21 `PrematchLockLookEnabled` (true), diagnostic character `ArenaTouchLocked`.
- PrematchCam 1.0 `PrematchCamEnabled` (true, per frame), `PanStart` (9), `PanOrbitAt` (7), `PanBackAt` (5), `PanEndAt` (3), `PanOrbitRadius` (60), `PanOrbitHeight` (70), `PanOrbitSpeed` (0.35 rad/s), `PanHighUp` (80), `PanFov` (60). Diagnostics `PrematchCamVersion`, `PrematchCamState`, `PrematchCamPans`. Character `PrematchPanning`, `ShoulderCamExternal` (while panning).
- PrematchCountdown 1.1 `PrematchChipPanEnabled` (true, per frame).
- PregameModels 1.1: Body / part model attribute `PieceCount`. PregameScreen 1.3 `PregameWaitCompleteEnabled` (true, per check), diagnostic `PregameModelsComplete`.
- HerreraMovesPose 1.3 model attribute `GlideBankFlip` (true by default when nil; read per frame; false = 1.2 lean direction).
- PhoneMenu 1.0 `PhoneHudV2Enabled` (true, per frame), `PhoneMenuY_Skills` (50), `PhoneMenuY_Menu` (50), `PhoneMenuCloseDelay` (0.15 s). Player `PhoneHudV2`, `PhoneMenuOpen`, `PhoneMenuY_Skills`, `PhoneMenuY_Menu`. Diagnostic `PhoneMenuToggles`.
- PhoneLayoutServer 1.0 `PhoneDynamicStickEnabled` (true; change applies to every player). Diagnostic `PhoneDynamicStickPlayers`.
- HardpointHUD 1.13 `HardpointHUDPhoneV2Enabled` (true, per frame), `HardpointHUDPhoneBoxW` (40). KillFeed 1.2 `KillFeedPhoneV2Enabled` (true). Lab 1.17 `LabPhoneDrawerEnabled` (true). ArenaStatus 1.9 `ArenaPhoneV2Enabled` (true), `ArenaPhoneBarsWidth` (160).
- RespawnServer 1.0 `RespawnServerEnabled` (true, per death / tick / request), `RespawnWait` (5 s), `RespawnPickMax` (10 s), `RespawnGrace` (5 s), `RespawnParkY` (3000). Remote `RespawnRequest("open" / "close" / "ready" / "attacked" / "dino", id)`. Player `RespawnHold`, `RespawnDiedAt`, `RespawnAt`, `RespawnPickOpen`, `RespawnGraceUntil`, `RespawnFromGrace`, `RespawnPicked`, `RespawnLastResult`. Diagnostics `RespawnServerVersion`, `RespawnDeaths`, `RespawnSwaps`, `RespawnGraceSwaps`.
- RespawnScreen 1.0 `RespawnScreenEnabled` (true, per frame), `RespawnCamBack` (18), `RespawnCamUp` (8), `RespawnCamEase` (6 /s), `RespawnPillY` (72), `RespawnParkY` (3000), `RespawnBackDist` (12), `RespawnBackUp` (5), `RespawnTagGap` (104), `RespawnTopY` (64), `RespawnTopYPhone` (80). Diagnostics `RespawnScreenVersion`, `RespawnScreenState`, `RespawnCamTarget`. Character `ShoulderCamExternal` (while held).
- PracticeServer 1.13 `PrRespawnParkEnabled` (true, per call). Player `PrParked`.
- SpeciesServer 1.9 `SpeciesRememberPicksEnabled` (true, per pick).
- PregameScreen 1.4 `PregameRespawnPickEnabled` (true, per frame).
- PracticeServer 1.14 `PrRespawnPlaceOnceEnabled` (true, per call), `PrRespawnPlaceGuard` (1 s), counter `PrRespawnRePlaceSkips`. Character `PrRespawnPlacedAt` (server time of the respawn release placement).
- HubServer 1.6 `HubSwapKeepEnabled` (true, per body), `HubSwapMinAge` (1 s), `HubSwapKeepDist` (6 studs), `HubSwapWindow` (3 s), counter `HubSwapsKept`; player `HubPlaceLast` "kept swap" / "moved swap".
- PregameScreen 1.5 `PregameIslandPickEnabled` (true), `PregameFreeMouseEnabled` (true, per frame); diagnostic `PregameIslandHub`. Player (local) `IslandPickOpen`.
- IslandDino 1.0 `IslandDinoEnabled` (true, per frame), `IslandDinoGap` (8 px); diagnostics `IslandDinoVersion`, `IslandDinoShown`, `IslandDinoPresses`.
- HeadbuttShove 1.1 (character) `ShoveBlockEnabled` (true, per push), `ShoveCastScaleXZ` (0.9), `ShoveCastScaleY` (0.6), `ShoveCastAhead` (1.5), `ShoveFloorNormal` (0.6); state "blocked".
- StuckServer 1.0 `StuckServerEnabled` (true, per tick), `StuckTick` (0.5), `StuckLowFrac` (0.25), `StuckInset` (0.25), `StuckUpRange` (400), `StuckFloorRange` (60), `StuckConfirm` (2), `StuckRingStep` (4), `StuckRingMax` (120), `StuckProbeTop` (1000), `StuckFlatNormal` (0.8), `StuckHold` (0.3), `StuckCooldown` (2); counters `StuckFrees`, `StuckNoSpot`; player `StuckLast`, `StuckFreedAt`, `StuckFreeDist`.
- SkillTree 1.94 (module fields) `DILO_MORTAR_BIG` (true), `DILO_MORTAR_RADIUS_MUL2` (1.5), `DILO_MORTAR_BIG_TEXTS`; diagnostic `DILO_MORTAR_BIG_MISSES` (0).
- DiloPartsVFX 1.1 `DiloPartsVFX_mortarAreaRate` (1 on / 0 off), `DiloPartsVFX_mortarRateMax` (3).
- MechaButtons 1.51 `MechaButtonsSapAimEnabled` (true, per press), `MechaButtonsSapAimDots` (20), `MechaButtonsSapAimArc` (7), `MechaButtonsSapAimGhostAlpha` (0.6), `MechaButtonsSapAimMin` (5 studs), `MechaButtonsSapAimYaw` (60 deg), `MechaButtonsSapTapTime` (0.2 s); character diagnostics `MechaSapAim` ("aiming" / "fired" / "tap" / "cancel"), `MechaSapAimDist`, `MechaSapAimBlocked`, `MechaSapAimFired`, `MechaSapAimMode` ("thumb" / "camera"), `MechaSapAimSlideOver`.
- SkillTree 1.95 (module fields) `DILO_MORTAR_BLAST` (true), `DILO_MORTAR_BLAST_DMG` ({10, 15, 15, 20}), `DILO_MORTAR_BLAST_TEXTS`; diagnostic `DILO_MORTAR_BLAST_MISSES` (0).
- SkillEffects 1.64 `SkillEffectsDiloMortarBlastEnabled` (true, at start); character `DiloPartMortarBlast`.
- DiloMovesServer 1.15 `DiloMovesMortarBlastEnabled` (true, per landing), `DiloMovesMortarBlastWait` (4 s); counters `DiloMovesMortarBlasts`, `DiloMovesMortarBlastHits`; character `DiloMortarBlastHits`.
- MechaButtons 1.52 `MechaButtonsSapHoldEnabled` (false = 1.51 hold-to-aim off), `MechaButtonsSapFlashEnabled` (true, per throw), `MechaButtonsSapFlashDots` (20), `MechaButtonsSapFlashTime` (0.9 s), `MechaButtonsSapFlashFade` (0.3 s); character `MechaSapFlashes`.
- GameSounds 1.0 `GameSoundsEnabled` (true), `GameSoundsVolume` (1), `GameSoundsHitGap` (0.07 s), `GameSoundsOccGap` (1 s), `GameSoundsMoveWarn` (5 s), `GameSoundsTickFrom` (3), `GameSoundsClickGuis` (menu ScreenGui names); per event (hit, kill, captured, lost, contested, moving, tick, go, click, win, lose): `GameSounds_<event>Enabled` (true), `GameSoundsId_<event>` ("" = silent), `GameSoundsVol_<event>`; diagnostics `GameSoundsVersion`, `GameSoundsLast`, `GameSoundsCount_<event>`. SoundService SoundGroup `GameSFX`.
- GameSounds 1.2 `GameSoundsHurtGap` (0.15 s), `GameSoundsHurtSpawnIgnore` (1 s); events `hurt` (vol 0.6) and `died` (vol 0.8) get the same per-event `GameSounds_<event>Enabled` / `GameSoundsId_<event>` / `GameSoundsVol_<event>` / `GameSoundsCount_<event>`.
- GameSounds 1.3 `GameSoundsAbilityRange` (200 studs), `GameSoundsAbilityNear` (10 studs); events `cloak` (0.7), `shield` (0.7), `adren` (0.7), `cannon` (0.8), `scent` (0.6) with the per-event attributes; diagnostic `GameSoundsLast3D` ("<event>:<dino>").
- GameSounds 1.4 events `dgatling` (0.6), `dmortar` (0.8), `dspine` (0.7), `dover` (0.7), `dhiss` (0.8), `dpump` (0.7), `dscope` (0.7) with the per-event attributes.
- GameSounds 1.5 `GameSoundsBlastRange` (400 studs), `GameSoundsBlastNear` (20 studs); events `hquills` (0.7), `hsmoke` (0.7), `hstrobe` (0.6), `hbreaker` (0.8), `hcaltrops` (0.6), `hgoo` (0.7), `hglider` (0.6), `hcmlaunch` (0.8), `hcmboom` (1) with the per-event attributes.
- GameSounds 1.6 events `oburst` (0.6), `odome` (0.7), `olantern` (0.7), `omender` (0.6), `oportal` (0.7), `osapwall` (0.7), `osentry` (0.6), `oshed` (0.7), `osleep` (0.6) with the per-event attributes.
- GameSounds 1.7 events `phook`, `pink`, `pdash`, `ptether`, `pvisor`, `pblood` (0.7), `pmed` (0.6) with the per-event attributes; ids are Pro Sound Effects library ids.

## Victory titles (VictoryTitles 1.0 / VictoryTitlesServer 1.0 / HardpointServer 1.9–1.10 / HardpointHUD 1.14 / VictoryTitles client 1.1 / VictoryTitlesAnim 1.1, 2026-11-16, plan docs/plans/VICTORY_TITLES_v1.0.md, MDA-553..557)
- VictoryTitles 1.0 (module fields) `CFG` {max 4, apexK 3, kingPt 30 s, unkillPt 30 s, medicHeal 100 HP, masherAb 20, extinctD 4, carriedFrac 0.5, scoreKill 100, scoreSec 10}, `LEN` {apex 5.4, king 5.4, unkill 5.4, medic 5.4, masher 5.4, carried 6.4, pacifist 5.6, extinct 5.8}.
- HardpointServer 1.9 `HardpointTitlesEnabled` (true, per results), `HpTitleMax` (4), `HpTitleGap` (0.3 s), `HpTitleBannerSec` (2 s), `HpTitleBoardSec` (7 s); diagnostics `HpTitlesLast`, `HpTitlesCount`. ReplicatedStorage.Hardpoint `HpTitles` (JSON), `HpTitlesLen` (s), `HpResultsLen` (s). Folder ReplicatedStorage `VictoryTitleModels` (models named by row id; `Species`, `Title`).
- HardpointServer 1.10 `HpTitlesAllWinnersEnabled` (true, per results).
- VictoryTitlesServer 1.0 `VictoryTitlesServerEnabled` (true, per report), `VictoryAbilityGap` (0.5 s); diagnostics `VictoryTitlesServerVersion`, `VictoryHeals`, `VictoryAbilities`, `VictoryRemotes`, `VictoryLast`. ServerStorage BindableEvent `VictoryHealReport`.
- TrooMovesServer 1.14 `TrooMovesHealReportEnabled` (true, per heal). MedStationServer 1.6 `MedStationHealReportEnabled` (true, per heal tick).
- HardpointHUD 1.14 `HardpointHUDTitlesBeatEnabled` (true, per frame).
- VictoryTitles (LocalScript) 1.0 `VictoryTitlesEnabled` (true, per show), `VictoryBannerSec` (2 s), `VictoryStageY` (3000 studs), `VictoryTapGuard` (1 s); diagnostics `VictoryTitlesVersion`, `VictoryTitlesState`, `VictoryTitlesLast`. Player (test) `VictoryTitlesTest` ("apex,king,..."; reset to "" once read).
- VictoryTitles (LocalScript) 1.1 `VictoryHideHudEnabled` (true, per frame), `VictorySoftFlashEnabled` (true, per title), `VictoryHoldSlotEnabled` (true, per frame).
- VictoryTitlesAnim 1.1 (module field) `SOFT_FLASH` (true; set per title from VictorySoftFlashEnabled).
- VictoryTitles (LocalScript) 1.2 (MDA-552, CARRIED bag fit; Kepu 2026-11-17 16:35): `VictoryCarriedFitEnabled` (true, per title; false = Anim 1.1's bag sized from the carried dino), `VictoryCarriedBagH` (0.42, bag height × the mate's height), `VictoryCarriedBagW` (0.8, bag width × the bag height), `VictoryCarriedBagD` (0.62, bag depth × the bag height), `VictoryCarriedFit` (0.85, how much of the bag's width / depth / height the shrunk dino may fill). Diagnostics on the script: `VictoryCarriedLastK` (the shrink the last CARRIED used), `VictoryCarriedLastInfo` ("mate H … bag w×h×d k …").
- VictoryTitlesAnim 1.2 (module fields) `CARRIED_FIT` (true) and `CARRIED_BAG` ({h, w, d, fit}), set per title from the attributes above; `lastCarriedK`, `lastCarriedInfo` (read only).
- VictoryTitles (LocalScript) 1.3 / VictoryTitlesAudio 1.0 (MDA-552, title music and sound effects; Kepu 2026-11-17 16:48), all on the VictoryTitles script: switches `VictoryAudioEnabled`, `VictoryTitleMusicEnabled`, `VictoryTitleSfxEnabled`, `VictoryCrowdEnabled` (all true, read per play); `VictoryAudioVolume` (1, the VictoryTitlesAudio SoundGroup), `VictoryMusicVolume` (0.4), `VictoryMusicFade` (0.35 s), `VictorySfxShift` (0 s, added to every beat time); `VictoryMusicHero1`..`8` and `VictoryMusicClown1`..`8` (the 16 track ids, docs/sfx/TITLES_SFX_v1.1.md); per cue `VictorySfxId_<cue>` ("" = silent) and `VictorySfxVol_<cue>` (47 cues). Diagnostics `VictoryAudioVersion`, `VictoryAudioLast` ("<cue> @<t>"), `VictoryAudioCount`, `VictoryMusicLast` ("<id> <title>").
- VictoryTitlesAnim 1.3 (runner) `runner.time()` -> the title's clock in seconds (read only).
- Studio test only: Workspace `ModeTestPractice` (true = practice server in Studio; cleared after the test).
- VictoryTitles 1.1 (module field) `CFG.zeroKillCarried` (true; false = 1.0 closest title for zero-kill leftovers).
- GameSounds 1.8 events `tbellow` (0.8), `tchallenge` (0.8), `tgrab` (0.7), `tgrabland` (0.8), `tleap` (0.7), `tleapland` (0.8), `tmortar` (0.7), `tmortarboom` (1), `tmud` (0.7), `tstomp` (0.9) with the per-event attributes (`GameSounds_<event>Enabled`, `GameSoundsId_<event>`, `GameSoundsVol_<event>`, `GameSoundsCount_<event>`); `tgrabland` uses `GameSoundsAbilityRange` / `GameSoundsAbilityNear`, `tmortarboom` `GameSoundsBlastRange` / `GameSoundsBlastNear`.
- GameSounds 1.9 events `zhookfire` (0.7), `zhookwinch` (0.6), `zhookslash` (0.8), `zvortexstart` (0.8), `zvortexloop` (0.6), `zvortexend` (0.7), `zbolathrow` (0.7), `zbolahit` (0.8), `zdash` (0.8), `zvolley` (0.7), `zvolleyhit` (0.7), `zwallup` (0.7), `zwallloop` (0.5), `zwallblock` (0.8), `zwalldown` (0.6) with the per-event attributes; `GameSoundsTheriBeatsEnabled` (true), `GameSoundsTheriLoopFade` (0.08 s), `GameSoundsTheriCutFade` (0.04 s), `GameSoundsTheriWallLoopAt` (0.15 s after TheriDeflectAt), `GameSoundsTheriHitMax` (6 volley hit sounds); diagnostic `GameSoundsTheriLog` (last 24 parts "<event>@<ms late>").
- GameSounds 1.10 events `tngrabwind` (0.6), `tngrabsnap` (0.8), `tngrabthrow` (0.7), `tngrabland` (0.8), `tnmortarbrace` (0.6), `tnmortarfire` (0.8), `tnmortarboom` (1), `tnstomprear` (0.6), `tnstompsmash` (0.9), `tnbellowinhale` (0.5), `tnbellowshriek` (0.8), `tnchallenge` (0.8), `tnleaplaunch` (0.7), `tnleapland` (0.8), `tnshieldup` (0.7), `tnshieldloop` (0.4), `tnshieldblock` (0.8), `tnshielddown` (0.6) with the per-event attributes; `GameSoundsTenoBeatsEnabled` (true; false = the 1.8 Teno sounds), `GameSoundsTenoStrikeLead` (0.15 s), `GameSoundsTenoShriekAt` (0.40 s), `GameSoundsTenoLandDedupe` (1 s).
- GameSounds 1.11 event `phbhit` (0.9) with the per-event attributes (`GameSounds_phbhitEnabled`, `GameSoundsCount_phbhit`).
- GameSounds 1.12 event `pjump` (0.7) with the per-event attributes; read: the character's `JumpWindup` (default 0.12).
- GameSounds 1.13: `GameSoundsPachyDoubleDedupe` (0.5 s); read: `JumpDoubleAt`, own `JumpDoublePredictedAt`.
- GameSounds 1.14 events `phookfire` (0.7), `phookreel` (0.6) with the per-event attributes; `GameSoundsPachyBeatsEnabled` (true; false = 1.13, the 1.7 phook), `GameSoundsPachyHookLead` (0.15 s).
- GameSounds 1.15 events `pdashblast` (0.8), `pdashburn` (0.5, looped), `pdashsteam` (0.7), `pvisorup` (0.7), `pvisorfield` (0.4, looped), `pvisorblock` (0.8), `pvisordown` (0.6), `pinkfire` (0.7), `pinksplat` (0.8), `ptethercock` (0.6), `ptetherthrow` (0.7), `ptetherland` (0.8), `pbloodpact` (0.8), `pmeddrop` (0.7), `pmedhum` (0.4, looped), `pmedfold` (0.6) with the per-event attributes; `GameSoundsId_phookfire` / `_phookreel` defaults now option A (94784187848873 / 130597595260324); `GameSoundsPachyDashBlastLead` (0.06 s), `GameSoundsPachyDashBurnAt` (0.25 s), `GameSoundsPachyVisorFieldAt` (0.10 s), `GameSoundsPachyInkLead` (0.10 s), `GameSoundsPachyCockDedupe` (0.5 s), `GameSoundsPachyMedHumAt` (0.60 s); `GameSoundsPachyBeatsEnabled` false = 1.14 (the 1.7 pink / pmed / pdash / ptether / pvisor / pblood).
- GameSounds 1.16 events `vosecured`, `volost`, `vocontested` (0.8 each) with the per-event attributes (Hardpoint voice callouts, voice A); `GameSoundsPointVoiceEnabled` (true; false = 1.15: captured / lost / contested on every HpOcc change), `GameSoundsVoiceSettle` (1 s the new HpOcc must hold), `GameSoundsVoiceGap` (4 s between callouts).
- GameSounds 1.17 events `vointro1`, `vointro2` (0.8 each) with the per-event attributes (the match intro line, voice A); `GameSoundsIntroEnabled` (true), `GameSoundsIntroAt` (9 s left in the warm-up), `GameSoundsIntroLate` (0.5 s: joined later than that, no line), `GameSoundsIntroLines` ("vointro1,vointro2": the pool, random but not the one before).
- GameSounds 1.18 (MDA-552, the Raptor's buttons on their beats): `GameSoundsRaptorBeatsEnabled` (true, read per part; false = 1.17), `GameSoundsRaptorShieldHumAt` (0.10 s), `GameSoundsRaptorRushAt` (0.30 s), `GameSoundsRaptorAuraAt` (0.60 s), `GameSoundsRaptorChargeMax` (10 s, longest charge loop); per part `GameSounds_<e>Enabled`, `GameSoundsId_<e>`, `GameSoundsVol_<e>` for rcloakon, rcloakoff, rshieldup, rshieldhum, rshielddown, rshieldblock, radreninject, radrenrush, radrenend, rcannoncharge, rcannonfire, rcannonhit, rscentsniff, rscentaura, rscentend.
- GameSounds 1.19 (MDA-552, the Dilo's buttons on their beats): `GameSoundsDiloBeatsEnabled` (true, read per part; false = 1.18), `GameSoundsDiloScopeChargeAt` (0.15 s after DiloScopeStartAt), `GameSoundsDiloScopeHitDelay` (0.03 s after the shot), `GameSoundsDiloCloudAt` (0.15 s after the landing), `GameSoundsDiloSpineHitMax` (6 hit sounds per burst), `GameSoundsDiloLoopMax` (30 s, longest scope-charge / cloud loop); per part `GameSounds_<e>Enabled`, `GameSoundsId_<e>`, `GameSoundsVol_<e>` for dscopein, dscopecharge, dscopeshot, dscopehit, dgatspinup, dgatwhirr, dgatspindown, dgatshot, dgathit, dmortarload, dmortarfire, dmortarland, dmortarcloud, dspineflare, dspineburst, dspinehit, dhisscharge, dhissblast, dpumpprime, dpumpjolt, dovercharge, doverloop, doverend.
- GameSounds 1.20 (MDA-552, the Herrera's buttons on their beats): `GameSoundsHerrBeatsEnabled` (true, read per part; false = 1.19), `GameSoundsHerrCruiseFlyAt` (0.6 s after CruiseLaunchAt), `GameSoundsHerrCraterAt` (0.3 s after the blast), `GameSoundsHerrSmokeLoopAt` (0.5 s after SmokeStartedAt), `GameSoundsHerrCaltropLandAt` (0.42 s, the patch's ArmFly), `GameSoundsHerrGooFlight` (0.567 s, 0.85 / 1.5), `GameSoundsHerrGooGlideFlight` (0.3 s), `GameSoundsHerrGlideLoopAt` (0.15 s); per part `GameSounds_<e>Enabled`, `GameSoundsId_<e>`, `GameSoundsVol_<e>` for hquillsarm, hquillsfire, hquillshit, hcruiselaunch, hcruisefly, hcruiseboost, hcruiseboom, hcruisecrater, hstrobecharge, hstrobeflash, hstrobedaze, hsmokepop, hsmokeburst, hsmokeloop, hsmokeend, hbreakersnap, hbreakerpush, hcaltropsdrop, hcaltropsland, hgoocharge, hgoofire, hgoosplat, hglideropen, hgliderloop, hgliderclose.
- GameSounds 1.21 (MDA-552, the Troodon's buttons on their beats): `GameSoundsTrooBeatsEnabled` (true, read per part; false = 1.20), `GameSoundsTrooMenderLoopAt` (0.1 s after the drone arrives), `GameSoundsTrooMenderHopFly` (0.5 s, the drone's hop flight), `GameSoundsTrooRiftTrailAt` (0.1 s after TrooRiftAt), `GameSoundsTrooDomeLoopAt` (0.2 s after the dome opens), `GameSoundsTrooSnoreAt` (0.6 s after the dart's hit); per part `GameSounds_<e>Enabled`, `GameSoundsId_<e>`, `GameSoundsVol_<e>` for omenderlaunch, omenderarrive, omenderloop, omenderend, olanternthrow, olanternland, olanternzap, osapthrow, osaprise, osapend, oshedsnap, oshedburst, oportaltear, oportaltrail, oportalopen, oportaltravel, oburstthrow, oburstbloom, odomethrow, odomeopen, odomeloop, odomeclose, osleepcoil, osleepfire, osleephit, osleepsnore, osentrythrow, osentrydeploy, osentryshot, osentryfold.

- TutorialRules 1.0: none (pure module).
- DinoOwnership 1.0: `OwnershipEnabled` (true), `OwnSkillWait` (15 s), `OwnRetry` (30 s); diagnostics `OwnershipVersion`, `OwnSaveState`, `OwnGrandfathered`, `OwnRolls`. Player: `TutState` (wait / new / resume / done / grand / off), `TutActive`, `OwnedDinos`, `FreeDino`, `OwnLastResult`. Workspace `TutorialTestForce` (Studio test: every joiner new, nothing written).
- SkillServer 1.13: `SkillFreePartsEnabled` (true). Place values set 2026-11-22: `SkillTestMaxAllEnabled` = false, `SkillTestCloakEnabled` = false.
- HubServer 1.7: `HubTutorialSkipEnabled` (true); player `HubPlaceLast` "tutorial".
- PlaceGate 1.3: `PlaceGateTutorialEnabled` (true).
- TutorialServer 1.0.1: `TutorialEnabled` (true), `TrainingOrigin` ((0, 400, 4000)), `TrainingLanes` (8), `TrainingSpacing` (300), `LanePad` (120), `LaneWall` (30), `TutBotSpecies` (Pachy), `TutBotDistance` (28), `TutBotSafeHealth` (100000), `TutBotFinishHealth` (40), `TutBotLeash` (60), `TutPlaceWait` (10 s), `TutUnlockTextOn` (false; copied to ReplicatedStorage), `TutBotIslandFolder` (true); diagnostics `TutorialServerVersion`, `TutorialState`, `TutLanesUsed`, `TutFinished`, `TutGrants`. Player: `TutStep`, `TutLane`, `TutReplay`, `TutRolled`, `TutHit`, `TutUsed`, `TutNeed`, `TutKilled`, `TutPtsStart`, `TutLastResult`. Bot: `TutBot`, `TutOwner`.
- Tutorial (client) 1.0.2: `TutorialClientEnabled` (true); diagnostics `TutorialClientVersion`, player `TutClientStep`.
- EggLoader 1.7: `EggLoaderTutorialEnabled` (true).
- MainMenu 1.27: `MainMenuTutorialEnabled` (true).
- SkillServer 1.14: `SkillSaveStoreName` ("MDA_Skills_v3"; "MDA_Skills_v2" = the saves before the 2026-11-22 reset).
- ArenaRecordServer 1.3: `ArenaRecordStoreName` ("MDA_ArenaRecord_v2"; "MDA_ArenaRecord_v1" = before the reset).
- SpeciesServer 1.10: `SpeciesSaveField` ("lastSpecies2"; "lastSpecies" = before the reset).
- DinoOwnership 1.1: `OwnStoreName` ("MDA_Owned_v2"; "MDA_Owned_v1" = before the reset), `OwnLastField` ("lastSpecies2").
- TutorialRules 1.1: none (pure module).
- TutorialServer 1.1: `TutAutoNext` (1.2 s). Player: `TutLesson` (current lesson, 1-based), `TutLessonsDone` ("1,2").
- Tutorial (client) 1.1: `TutorialClientEnabled` (true); diagnostics `TutorialClientVersion` ("1.1"), player `TutClientStep`.
- TutorialServer 1.2: `TutLessonNeedsHit` (true), `TutPlayerLeash` (true), `TutLeashInset` (0.5); diagnostics `TutPlayerReturns`, `TutBotReturns`. Player: `TutLessonMiss` (server time of the last miss), `TutLastResult` "returned".
- TutorialRules 1.2: none (pure module).
- Tutorial (client) 1.2: `TutorialIncubatorEnabled` (true), `TutHatchHold` (1.2 s); diagnostics `TutorialClientVersion` "1.2".
- Tutorial (client) 1.3: `TutorialLabCoachEnabled` (true); ScreenGui `TutorialCoach` (DisplayOrder 47). Reads Lab's player attributes LabOpen, LabTab, LabSelected, LabLastPress.
- Tutorial (client) 1.4: `TutorialShowcaseEnabled` (true; false = no dino showcase before the egg). Coach also reads LabSlotSel; diagnostics `TutorialClientVersion` "1.4".
- Tutorial (client) 1.5: `TutorialShowcaseCardsEnabled` (true; false = the 1.4 showcase cards), `TutShowcaseCycle` (5 s per dino; 0 = no cycling), `TutShowcaseHold` (10 s of no cycling after a tap). Player diagnostic `TutShowcaseDino` (the dino shown). `TutorialClientVersion` "1.5".
- HubServer 1.8: `HubOnePortalEnabled` (true; false = both portals, ARENA and HARDPOINT VS BOTS, as 1.7). Diagnostic `HubPortalCount` (portals on the islet).
- IslandTags 1.1: `IslandTagsBarEnabled` (true; false = 1.0 name + orange W-L), `IslandTagsNameSize` 18 / `IslandTagsNameSizePC` 22, `IslandTagsNumSize` 13 / `IslandTagsNumSizePC` 16, `IslandTagsBarW` 98 / `IslandTagsBarWPC` 120, `IslandTagsBarH` 10 / `IslandTagsBarHPC` 12 (px).
- ArenaRecordServer 1.4: `ArenaRecordCountBotsEnabled` (true; false = 1.3, bot-filled matches don't count). Diagnostic `ArenaRecordEligibleIn` ("<action> <eligible as given>").
- LeaderboardServer 1.0 (script): `LbEnabled` (true), `LbWorldEnabled` (true), `LbBoardsEnabled` (true), `LbSaveEnabled` (true; false = no DataStore calls), `LbStoreName` ("MDA_ArenaWins_v1"), `LbRefresh` (60 s), `LbTopN` (100), `LbBoardSide` (60), `LbBoardFwd` (14), `LbBoardAim` (82), `LbGroundY` (1.8); Studio only `LbTestRows` (0), `LbTestMyRank` (0). Diagnostics `LeaderboardServerVersion`, `LbState`, `LbFetches`, `LbFetchFails`, `LbWrites`, `LbWriteFails`, `LbLast`, `LbBoards`. ReplicatedStorage `LbWorldTop` (JSON [[userId, NAME, wins]]), `LbWorldAt`. Player `WorldRank` (1..100 or nil). Board screens: part attribute `LbBoard` ("lobby" / "world").
- LeaderboardBoards 1.0 (client): `LbBoardsClientEnabled` (true), `LbScrollRange` (40 studs, flat), `LbRowH` (62 px). Diagnostics `LeaderboardBoardsVersion`, `LbBoardsState`, `LbBoardsRows`, `LbBoardsScroll`, `LbBoardsYou`, `LbBoardsError`.
- RankBadge 1.0 (module): `RankBadgesEnabled` (true; false = no badge anywhere), `RankBadgeMax` (100). Diagnostic `RankBadgeVersion`.
- IslandTags 1.2: `IslandTagsBadgeEnabled` (true), `IslandTagsBadgeSize` 13 / `IslandTagsBadgeSizePC` 16.
- TeamTags 1.2: `TeamTagsBadgeEnabled` (true), `TeamTagsBadgeSize` 10 / `TeamTagsBadgeSizePC` 12.
- PregameScreen 1.6: `PregameBadgeEnabled` (true), `PregameBadgeSize` (8.5, times TF).
- KillFeed 1.3: `KillFeedBadgeEnabled` (true), `KillFeedBadgeSize` (12).
- LeaderboardServer 1.1: `LbLowBoardEnabled` (true; false = 1.0 board), `LbBoardScale` (1.2), `LbMonLift` (3 studs), `LbRockH` (3 studs), `LbMonTilt` (-8 degrees), `LbClawsEnabled` (false). All read at start (board build).
- LeaderboardBoards 1.1: `LbBigTextEnabled` (true; false = 1.0 sizes), `LbBoardFont` ("builder" / "pixel"), `LbBigRowH` (110), `LbPlaceSize` (44), `LbNameSize` (56), `LbNumSize` (50), `LbSmallSize` (38), `LbBadgeSize` (40), `LbKickerSize` (40), `LbTitleSize` (96), `LbFootSize` (30), `LbYouH` (120) (px on the 810-wide canvas; read when a screen is built), `LbEmptyTextEnabled` (true; read per refresh).
- MainMenu 1.28: `MainMenuHeroLayoutEnabled` (true, read at start; false = the 1.27 layout), `MainMenuHeroEdge` (3, % of width), `MainMenuHeroBottom` (4, % of height), `MainMenuHeroPlayW` (30) / `MainMenuHeroPlayH` (17), `MainMenuHeroRailW` (20), `MainMenuHeroLabH` (14), `MainMenuHeroTutH` (9) (% of height), `MainMenuHeroRecordScale` (1.35). Player diagnostic `MainMenuHeroLayout` ("on" / "off").
- UniversalSkins 1.0 (parts, set by tagModel / paintModel): `SkinRole`, `SkinBaseMaterial`, `SkinBaseHex` (authored hex), `SkinLP` (Vector3, HumanoidRootPart space, longest side 15), `SkinAnim` ("pulse" / "twinkle" / "hue"), `SkinPhase` (0-1), `SkinAnimBase` (hex); CollectionService tag "SkinAnim".
- SkinStats 1.0 (script): `SkinStatsEnabled` (true), `SkinStatsSaveEnabled` (true; false = no DataStore, Studio guard); diagnostics `SkinStatsVersion`, `SkinStatsCounted`, `SkinStatsDupes`. Player: `StatKills`, `StatBestStreak`, `SkinStatsReady`, `SkinStatsState`.
- KillFeedServer 1.2 / KillRegenServer 1.2: child BindableEvent `KillCredit` (killer UserId, victim model, KilledAt).
- SkinServer 1.2 (script): `UniversalSkinsEnabled` (true, read at start); diagnostics `UniversalSkinsOn`, `SkinEarnGrants`. Player: `SkinOwnedU` (comma list), `SkinAllUnlocked` (SkinCatalog.ALL_UNLOCKED), `SkinUnlocked` / `SkinUnlockedAt`, `SkinLastEquipFor`; `SkinServerResult` gains "earned", "earnOnly", "badDino".
- SkinFX 1.0 (script): `SkinFXEnabled` (true, read per tick). Player: `SettingAnimatedSkins` (nil / true = animate, false = off; set by the MDA-572 Settings row), diagnostics `SkinFXVersion`, `SkinFXBlocks`, `SkinFXLive`.
- Lab 1.18 (script): `LabUniversalSkinsEnabled` (true, read at start). Player diagnostics `LabSkinView`, `LabSkinFilter` (plus 1.6's `LabSkinCards`, `LabSkinSelected`).
- UniversalSkins 1.1 (parts): `SkinZF` (0..1 along the body), `SkinYF` (0..1 feet to top), `SkinBig` (bool, biggest 45% of the whole-body blocks), `SkinGlow` / `SkinHi` (hex, lit colours of wave / breathe skins). `SkinAnim` gains "wave", "breathe", "rainbow", "glitch", "storm", "beat", "fire".
- ShopScreen 1.0 (script): `ShopEnabled` (true, read at start), `ShopTestShowAll` (false; Studio looks only). Player: `ShopOpen`, `ShopBadge`, `ShopItems`, `ShopFeatured`, `ShopFeaturedDay`, `ShopSelected`, `ShopView`, `ShopLastBuy`, `ShopLastPress`.
- MainMenu 1.29 (script): `MainMenuShopEnabled` (true, read at start), `MainMenuHeroShopH` (12, % of height).

## Battle emotes (EmoteCatalog 1.0 / EmotePose 1.0 / IdleAnimation 1.48 / EmoteServer 1.0 / SkinServer 1.3 / EmoteFX 1.0 / EmoteWheel 1.0, 2026-11-24, plan docs/plans/EMOTES_v1.0.md)
- EmoteServer 1.0 (script): `EmotesEnabled` (true; false = nothing runs), `EmoteCooldown` (3 s), `EmoteStillSpeed` (2 studs/s flat to start; 2x mid-emote cancels), `EmoteMoveCancel` (0.1 MoveDirection), `EmoteBuyEnabled` (true), `EmoteTestMemoryStore` (false, Studio only). Diagnostics: `EmoteServerVersion`, `EmoteStoreKind`, `EmotePlays`, `EmoteReceipts`.
- Player (EmoteServer): `EmoteSaveState`, `EmoteOwned` (csv), `EmoteWheel` (csv of 8, "" = empty), `EmoteAllUnlocked`, `EmoteCooldownUntil` (server time), `EmoteResult` (playing / cooldown / moving / notOwned / inMenu / noBody / equipped / prompted / bought / cancelled / ...), `EmoteEndReason` (done / move / jump / hit / died / stopped / attack:<attr>), `EmoteUnlocked`.
- Character (EmoteServer): `EmoteId`, `EmoteStartedAt` (server time), `EmoteDuration`. IdleAnimation 1.48 (model): `EmotePoseEnabled` (true), diagnostic `EmotePoseState`.
- SkinServer 1.3 (script): `SkinEmoteReceiptsEnabled` (true), diagnostic `SkinReceiptsToEmotes`.
- EmoteFX 1.0 (script): `EmoteFXEnabled` (true), `EmoteFXRange` (120 studs), `EmoteWordsEnabled` (true), `EmotePropsEnabled` (true). Diagnostics: `EmoteFXVersion`, `EmoteFXActive`, `EmoteFXParts`.
- EmoteWheel 1.0 (script): `EmoteWheelEnabled` (true), `EmoteWheelKey` ("B"), `EmoteWheelRadius` (0.336 x screen height). Diagnostics: `EmoteWheelVersion`, `EmoteWheelPlays`, `EmoteWheelPick`; player `EmoteWheelOpen`.
- ShopScreen 1.1 (script): `ShopEmotesEnabled` (true, read at start). `ShopView` / `ShopSelected` also take the emote category and emote ids.
- Lab 1.19 (script): `LabEmotesEnabled` (true, read at start; needs `LabUniversalSkinsEnabled`). Player diagnostics `LabLooks` ("skins" / "emotes", "" when the LOOKS tab is not showing), `LabEmoteCards`, `LabEmoteSelected`.

## Post-match backdrop, island tag without the bar, top-10 rainbow badge (VictoryTitles 1.4 / VictoryTitlesAnim 1.4 / RespawnServer 1.1 / IslandTags 1.3 / RankBadge 1.1, 2026-11-24, docs/plans/POSTMATCH_TAGS_v0.1.md)
- VictoryTitles 1.4 (script): `VictoryStageHoldEnabled` (true), `VictoryHoldDim` (0.35, black over the stage), `VictoryHoldKeep` ("HardpointHUD,EggLoader": guis left on in the hold), `VictoryHoldTripMax` (15 s on the stage after the results while a trip is saving / teleporting). Diagnostic `VictoryHoldState` ("off" / "stage" / "dino"); `VictoryTitlesState` reads "hold".
- VictoryTitlesAnim 1.4 (module fields): `M.BACKDROP_SWEEP` (0.6 rad), `M.BACKDROP_PERIOD` (14 s), `M.LEN.backdrop` (1e9).
- RespawnServer 1.1 (script): `RespawnHoldInResultsEnabled` (true). Diagnostic `RespawnResultsHeld`.
- IslandTags 1.3 (script): `IslandTagsNoBarEnabled` (true), `IslandTagsNumSizeNoBar` (14), `IslandTagsNumSizeNoBarPC` (16).
- RankBadge 1.1 (module): `RankBadgeRainbowEnabled` (true), `RankBadgeRainbowMax` (10), `RankBadgeRainbowThick` (0.17 x size, min 2 px), `RankBadgeRainbowSpin` (2.4 s a turn; 0 = still). Diagnostic `RankBadgeRainbows`; per badge `RankBadgeRainbowOn`.
- RespawnScreen 1.1 (script): `RespawnCamYieldEnabled` (true); `RespawnCamTarget` reads "yield" while standing aside. VictoryTitles 1.4 player attribute `VictoryCamOwned` (true while a show / test / hold owns the camera).
- PracticeServer 1.15 (script): `PrResultsFreezeEnabled` (true). Diagnostic `PrResultsFrozen` (roots frozen now). Character `PrematchLockUntil` is also set during the results (HpResultsEndAt + 1).
- VictoryTitles 1.4 (script): `VictoryLateCutEnabled` (true), `VictoryLateCut` (0.4 s past a slot end). Diagnostic `VictoryLateCuts`.

## Dino trails (TrailCatalog 1.0 / TrailServer 1.0 / SkinServer 1.4 / TrailLook 1.0 / TrailFX 1.0 / ShopScreen 1.2 / Lab 1.20, 2026-11-25, plan docs/plans/TRAILS_v1.0.md)
- TrailServer 1.0 (script): `TrailsEnabled` (true; false = no remote, no TrailId), `TrailBuyEnabled` (true), `TrailTestMemoryStore` (false, Studio only). Diagnostics: `TrailServerVersion`, `TrailStoreKind`, `TrailReceipts`, `TrailEquips`.
- Player (TrailServer): `TrailSaveState`, `TrailOwned` (csv, catalog order), `TrailEquipped` (id or "none"), `TrailAllUnlocked`, `TrailResult` (equipped / off / prompted / bought / owned / notForSale / notLoaded / noProduct / promptFailed / badArg / ...), `TrailUnlocked` (last id earned or bought).
- Character (TrailServer): `TrailId` (the equipped trail, "none" = off).
- SkinServer 1.4 (script): `SkinTrailReceiptsEnabled` (true), diagnostic `SkinReceiptsToTrails`.
- TrailFX 1.0 (script): `TrailFXEnabled` (true), `TrailFXRange` (150 studs), `TrailMoveSpeed` (2 studs/s flat), `TrailFXMaxBits` (24 a dino), `TrailFXMaxTotal` (120), `TrailFXSoft` ("auto" = soft off the island / "on" / "off"). Diagnostics: `TrailFXVersion`, `TrailFXActive`, `TrailFXParts`.
- TrailLook 1.0 (module code values): ribbon MaxLength 7 x hip height (Comet 5; x0.6 soft); soft look opacity +45%, life x0.6, bits x0.5.
- ShopScreen 1.2 (script): `ShopTrailsEnabled` (true, read at start). Player diagnostic `ShopTrailPreview` (trail id on the preview or "").
- Lab 1.20 (script): `LabTrailsEnabled` (true, read at start; needs `LabEmotesEnabled`), `LabPillFitEnabled` (true, read at start), `LabPillFitPad` (0.5 x the normal pill padding when the row is too wide), `LabPillFitTextMin` (0.7, smallest text scale, steps of 0.1). Player diagnostics `LabTrailCards`, `LabTrailSelected`, `LabPillFit` ("<pad>/<text>").

## Island tag one line (IslandTags 1.4, 2026-11-25, mockup docs/mockups/island_tag_fix_v0.2.html)
- IslandTags 1.4 (script): `IslandTagsOneLineEnabled` (true, read per frame; false = the 1.3 name with the record under it), `IslandTagsOneLineGap` (8 px between the name and the record), `IslandTagsOneLineNumGap` (6 px between "<W>W" and "<L>L").
- IslandTags 1.5 (script): `IslandTagsHideOnEmote` (true, read per frame; no tag over a dino whose character has EmoteId).

## Phone emote button + drawn ☰ (EmoteWheel 1.1 / PhoneMenu 1.1, 2026-11-25, mockup docs/mockups/emote_button_v0.1.html)
- EmoteWheel 1.1 (script): `EmoteWheelPillBigEnabled` (true, read per frame; false = the 1.0 44 x 36 "☻" pill), `EmoteWheelPillW` (84), `EmoteWheelPillH` (44), `EmoteWheelPillText` ("EMOTE"), `EmoteWheelPillTextSize` (15).
- PhoneMenu 1.1 (script): `PhoneMenuBarsEnabled` (true, read per frame; false = the "☰" text), `PhoneMenuBarW` (20 px), `PhoneMenuBarH` (3 px), `PhoneMenuBarGap` (4 px).

## Island shop stand (ShopStandServer 1.0 / ShopStandClient 1.0 / ShopScreen 1.3, 2026-11-25, mockup docs/mockups/shop_stand_v0.1.html)
- ShopStandServer 1.0 (script, read at start): `ShopStandEnabled` (true), `ShopStandSide` (100 studs along the gate's right), `ShopStandFwd` (34 studs along the gate's forward), `ShopStandAim` (82, the point it faces), `ShopStandGroundY` (1.3, plaza top), `ShopStandScale` (1.35), `ShopStandRange` (24 studs), `ShopStandFrontGap` (4). Diagnostics `ShopStandServerVersion`, `ShopStandState`, `ShopStandParts`. Model Workspace.ShopStand attributes `ShopStandFront` (Vector3), `ShopStandRange`.
- ShopStandClient 1.0 (script): `ShopStandClientEnabled` (true, per frame), `ShopStandBtnW` (150), `ShopStandBtnH` (46), `ShopStandBtnGap` (10 px over JUMP), `ShopStandBtnRight` (24), `ShopStandBtnUp` (150, PC corner). Diagnostics `ShopStandClientVersion`, `ShopStandOpens`, `ShopStandBtnSpot` ("jump" / "corner"); player `ShopStandNear`.
- ShopScreen 1.3 (script): `ShopStandOpenEnabled` (true, read per open). Player `ShopOpenFrom` ("menu" / "stand" / "").
- ShopStandServer 1.1 (script, read at start): `ShopStandPlace` ("centre" = face the plaza centre, default; "gate" = the 1.0 spot), `ShopStandAngle` (160 degrees from world +X toward +Z, around the Plaza part), `ShopStandRadius` (85 studs). Diagnostic `ShopStandPlaceUsed` ("centre" / "gate").
- ShopStandClient 1.1 (script): `ShopStandBtnMode` ("prompt" = OPEN SHOP prompt on the stall, default; "screen" = the 1.0 screen button), `ShopStandPromptKey` ("E", read when the prompt is made / shown), `ShopStandPromptPad` ("ButtonX"), `ShopStandPromptUp` (7 studs over the CounterTop), `ShopStandPromptW` (190 px), `ShopStandPromptH` (52 px). Diagnostics `ShopStandPromptShown`, `ShopStandPromptInput` ("Keyboard" / "Gamepad" / "Touch"), `ShopStandBtnSpot` adds "prompt".

## Filler Bots v1.0 (2026-11-25)
- Bot model (PracticeBots 1.2 persona): FillerPersona (true), FillerW, FillerL (made-up record), TrailId, DisplayName (persona name), FillerSkinResult (SkinPaintBot answer).
- SkinServer 1.5: SkinPaintBotEnabled (true). ServerStorage.SkinPaintBot (BindableFunction).
- PlaceGate 1.4: PlaceGateFillerEnabled (true).
- Client effect scripts (Filler Bots T3): BotFXEnabled (true) on EmoteFX, TrailFX, TenoMovesFX, TenoFX, TheriMovesFX2, TheriMovesFX, TheriFX, HerreraMovesFX, HerreraPartsFX, DiloMovesFX, DiloPartsVFX, DiloFX, TrooPartsFX, CloakFX, HookFX, MechaLegsFX.
- FillerServer 1.0 (script): FillerEnabled (true), FillerFillTo (8), FillerTick (0.1), FillerLeaveViaPortal (true), FillerRoamCentre (640,0,640), FillerRoamRadius (200), FillerPathBudget (3), FillerBody (2), FillerLeaveHideDist (120), FillerTestReal (Studio only). Diagnostics FillerServerVersion, FillerState, FillerBots, FillerWanted, FillerReal, FillerLast, FillerMs, FillerBrainError, FillerSpawned, FillerLeft. Bot model: FillerHub (true), BotTier, BotState "leaving".
- IslandTags 1.6: IslandTagsBotsEnabled (true). PersonaPlates 1.0: PersonaPlatesEnabled (true), PersonaPlatesVersion, PersonaPlatesHidden.
- PracticeServer 1.16: FillerArenaPersona (true). HardpointServer 1.11: HpPersonaEnabled (true); HpBoard rows + p. KillFeedServer 1.3: KillFeedPersonaEnabled (true); entries + kP / vP. PrRoster bot entries + p, w, l.
- PregameScreen 1.7 / HardpointHUD 1.15 / KillFeed 1.4: FillerPersonaUI (true).

## Lab 2.0 (Lab Revamp v1.0: Lab 2.0 / LabLayout 1.0 / Tutorial 1.6, 2026-11-25, plan docs/plans/LAB_REVAMP_v1.0.md)
- Lab 2.0 (script, read per draw): `LabTipsEnabled` (true), `LabMinText` (11, the text floor), `LabEmoteGridFrac` (0.45, EMOTES grid share), `LabSlotNameW` (90, slot width that shows part names). LabLayout numbers (script attributes passed through): `LabChMin` (6), `LabMinTap` (44), `LabLeftFrac` (0.42), `LabLeftFracWide` (0.40), `LabWideW` (1000), `LabSlotH` (6 ch), `LabSaveW` (1.25), `LabTwoCardsW` (560), `LabLooksGridFrac` (0.6), `LabArtFrac` (0.26). `LabPillFitEnabled` / `LabPillFitPad` / `LabPillFitTextMin` no longer do anything (the pills are hidden). Diagnostics: script `LabTipStepsDone` ("slot,part,save" 0/1); player `LabTab` (+ "emotes" / "trails"), `LabSheet` (bool), `LabTipDone` (session, GOT IT).
- Tutorial 1.6 (script): `TutorialLab2Enabled` (true, per frame).
- Lab 2.1 (script, read per draw): `LabLooksSortEnabled` (true: no filter row, owned first, locked tiles say why), `LabWheelLeftEnabled` (true: EMOTES wheel on the left, tap a section then an emote). Diagnostic: player `LabWheelSlot` (0 / 1..8).

## Welcome + Passives v1.0 (TutorialRules 1.3 / Tutorial 1.7, 2026-11-26, plan docs/plans/WELCOME_MOVES_v1.0.md)
- TutorialRules 1.3: none (pure module; data PASSIVES, JUMP_PARTS).
- Tutorial 1.7 (script, read per draw unless noted): `TutorialWelcomeEnabled` (true), `TutorialRosterTitleEnabled` (true), `TutorialRosterPassiveEnabled` (true), `TutorialRevealPassiveEnabled` (true), `TutorialJumpPartsEnabled` (true, per draw and per character attribute change), `TutJumpPartSkipAfter` (20 s). Script-global table `WM` (welcomed, jpN, jpSince, jpTapAt, jpTok, markUsed).
- Tutorial 1.7.1 (script, read per draw): `TutorialRevealFitEnabled` (true), `TutRevealFov` (44, the reveal's dino camera FOV).
- KillFeed 1.5 (script, per frame): `KillFeedHideOnMenuEnabled` (true). EggLoader 1.8 (script, per build): `EggLoaderBabyFrontEnabled` (true).
- EggLoader 1.9 (script): `EggLoaderLookAEnabled` (true, per build), `EggLoaderSeamlessEnabled` (true, at start), `EggLoaderStatusEnabled` (true, per frame), `EggLoaderSwapWait` (2 s), `EggLoaderBarRate` (0.6 per s). Gui attribute `EggLoaderTipIdx`. Player diagnostics `EggLoaderArriveCopy` ("kept" / "timeout"), `EggLoaderWaitingFor`.

## Island Spawn Lock v1.0 (2026-11-26, plan docs/plans/SPAWN_LOCK_v1.0.md)
- HubLockRules 1.0: none (pure module; data ATTACK_PARTS 28 ids, ATTACK_MOVES, ATTACK_BUTTONS).
- BiteTest 1.9, PounceTest 1.10, RamTest 1.4, RoarTest 1.2, HeadbuttTest 1.5, SlashTest 1.9, TenoAttackTest 1.6, TheriAttackTest 1.5, DiloAttackTest 1.8, TrooAttackTest 1.4 (script, per press): `HubSafeAttackLockEnabled` (true).
- ArenaTouch 1.22, AbilityBar 1.45, MechaButtons 1.54 (script, per frame / per press): `HubSafeAttackLockEnabled` (true). Character diagnostics `ArenaTouchHubLocked`, `AbilityBarHubLocked`, `MechaButtonsHubLockedPresses`.
- FillerServer 1.2 (script, per tick): `FillerSafeGuardEnabled` (true when unset), `FillerSafeGuard` (s; unset = HubRules.GUARD 3). Diagnostic script attribute `FillerSafeBots`.
- FillerServer 1.3 (script, per pick): `FillerSpreadEnabled` (true; false = 1.2: the FillerRoamCentre / FillerRoamRadius circle and islet respawns), `FillerSpreadTries` (24), `FillerSpreadMin` (Vector3 -900, 0, -900), `FillerSpreadMax` (Vector3 1000, 0, 900). Diagnostics `FillerSpreadGap` (studs, -1 = nothing else), `FillerSpreadLast` ("roam" / "respawn").
- Reads (unchanged): character `HubSafe` (HubServer).

## Universal Skill Points v1.0 (2026-11-26, plan docs/plans/UNIVERSAL_POINTS_v1.0.md)
- SkillPool 1.0: none (pure module; GRANT_MAX 100).
- SkillServer 1.15 (script): `SkillUniversalEnabled` (true, read at each player's load), `SkillGrantPointsEnabled` (true, per call), `SkillBonusMax` (unset = no cap; a number caps the bonus), `SkillPointGrants` (count of "ok" grants). BindableFunction `SkillGrantPoints` (Invoke(player, amount 1..100, reason) -> "ok", before, after | "disabled" | "notLoaded" | "badArg").
- Player: `SkillBonusPoints`, `SkillUniversal` ("on" / "off"), `SkillAccountFrom` ("new" / "max of N dinos" / "uxp of N dinos"), `SkillLastPoints` ("quest +3"). SkillLevel / SkillXP / SkillPoints / SkillLeft now carry the account values (SkillPoints includes the bonus).
- Save value (MDA_Skills_v3): top-level `uxp` (account XP) and `bonus` added; v stays 2.

## Island Kill Streak v1.0 (2026-11-26, plan docs/plans/ISLAND_STREAK_v1.0.md)
- UniversalSkins 1.4: module flag `US.ISLAND_STREAK_UNLOCKS` (true). Earn stat "istreak": Zebra 10, Storm Front 25.
- SkinStats 1.1 (script): `SkinStatsIslandStreakEnabled` (true, per kill). Diagnostics `IslandStreakCounted`, `IslandStreakResets`. Player `IslandStreak` (current), `StatIslandBest` (saved best; DataStore field `ib` in MDA_SkinStats_v1).
- SkinServer 1.6 (script): `SkinIslandStreakEarnEnabled` (true, per earn check).
- Lab 2.2: none (uniStats carries istreak).
- IslandTags 1.7 (script, per frame): `IslandTagsStreakEnabled` (true), `IslandTagsStreakMin` (1), `IslandTagsStreakTier2` (10), `IslandTagsStreakTier3` (25), `IslandTagsStreakFlicker` (0.25 s; 0 = no flicker).

## Quest Stand v1.0 release 1 (2026-11-26, plan docs/plans/QUEST_STAND_v1.0.md)
- QuestRules 1.0: none (data POOL, SPECIALS, PTS 1/2/3).
- QuestServer 1.0 (script): `QuestEnabled` (true), `QuestSaveEnabled` (true; false = memory only), `QuestStoreName` ("MDA_Quests_v1"), `QuestRange` (24), `QuestSaveGap` (10 s), `QuestTestDayOffset` (0). Diagnostics `QuestClaims`, `QuestEvents`, `QuestSaves`. Player `QuestState`, `QuestDay`, `QuestReady`, `QuestLastResult`, `QuestLastClaim`. RemoteFunction ReplicatedStorage.QuestRequest ("state" / "claim", id).
- QuestStandServer 1.0 (script): `QuestStandEnabled` (true), `QuestStandAngle` (unset = mirrored), `QuestStandRange` (24). Model attributes `QuestStandFront`, `QuestStandRange`. Diagnostics `QuestStandState`, `QuestStandAngleUsed`.
- QuestStandClient 1.0 (script): `QuestStandClientEnabled` (true), `QuestStandPromptKey` ("E"), `QuestStandPromptPad` ("ButtonX"), `QuestStandPromptUp` (7), `QuestStandPromptW` (190), `QuestStandPromptH` (52). Player `QuestStandNear` (client).
- QuestScreen 1.0 (script): `QuestScreenEnabled` (true), `QuestPanelW` (900), `QuestPanelH` (520), `QuestFitW` (0.92), `QuestFitH` (0.92), `QuestRefresh` (5 s). Player `QuestOpen`, `QuestOpenFrom`.
- UniversalSkins 1.5: module flag `US.STAND_CLAIMS` (true). SkinServer 1.7: `SkinStandClaimsEnabled` (true); BindableFunction `SkinGrant`; diagnostic `SkinQuestGrants`.
- SkinUnlockPopup 1.0 (script): `SkinPopupEnabled` (true), `SkinPopupTime` (1 s), `SkinPopupTop` (10 px). Diagnostics `SkinPopupShown`, `SkinPopupLast`.
- AchievementRules 1.0 (ServerStorage.DinoArcade): none (data LIST of 17, PTS b/s/g = 2/5/10, MAX_STATS istreak/awstreak, LIVE_STATS dinos/skins/level).
- QuestServer 1.1 (script): adds `QuestAchievementsEnabled` (true, read per use; false = 1.0). Player `AchDoneList` ("NAME|medal;..." of newly done achievements), `AchDoneAt` (server time). Store value gains `ach = {p, c, n}`. Claim ids `a_<id>`.
- QuestScreen 1.1 (script): adds `QuestAchTabEnabled` (true, read at start), `QuestAchHitH` (66 design px, tap area of the tabs and achievement CLAIM, read at start), `QuestTabsAvoidTopbar` (true, read per fit), `QuestTabGap` (8 design px), `QuestFreeMouseEnabled` (true, read per open). Diagnostic `QuestTabX`.
- SkinUnlockPopup 1.1 (script): adds `AchPopupEnabled` (true, per signal). Diagnostic `AchPopupShown`.
- PracticeLobby 1.8 (script): adds `PracticeLobbyEggGuardEnabled` (true, read per PrInLobby change; false = 1.7). Diagnostic `PracticeLobbyEggGuardSkips`.
- EggRules 1.0: none (ODDS 60/30/5/2/3, EXCLUDE zebra/storm, WINDOW_H 48, ALL_OWNED_POINTS 10).
- FavEggServer 1.0 (script): `FavEggEnabled` (true), `FavEggStoreName` ("MDA_FavEgg_v1"), `FavEggWindowH` (48), `FavEggSeenRange` (60), `FavEggRange` (24), `FavEggGrantDelay` (5 s), `FavEggRetry` (15 s), `FavEggReelLen` (40), `FavEggReelAt` (34), `FavEggOddsCommon/Rare/Epic/Legend/Dino` (60/30/5/2/3), `FavEggTestMemoryStore` (false). Diagnostics `FavEggRolls`, `FavEggGrants`, `FavEggStoreKind`. Player `FavEggState`, `FavEggEndsAt`, `FavEggPrize`, `FavEggLastResult`. RemoteFunction ReplicatedStorage.FavEggRequest.
- FavEggStandServer 1.0 (script): `FavEggStandEnabled` (true), `FavEggStandAngle` (315), `FavEggStandRadius` (45), `FavEggStandScale` (2.2), `FavEggPromptRange` (20). Model attributes `FavEggFront`, `FavEggEgg`.
- FavEggClient 1.0 (script): `FavEggClientEnabled` (true), `FavEggReelTime` (4), `FavEggSeenNear` (55), `FavEggFavoriteId` (unset = PlaceId), `FavEggTestFakeFavorite` (false, Studio only). Diagnostics `FavEggFavResult`, `FavEggRevealShown`.
- EmoteServer 1.1: `EmoteGrantEnabled` (true); diagnostic `EmoteGrants`. TrailServer 1.1: `TrailGrantEnabled` (true); `TrailGrants`. DinoOwnership 1.2: `OwnGrantEnabled` (true); `OwnGrants`; player `MaxedDinos`. SkillServer 1.16: `SkillMaxedDinosEnabled` (true).
- Launch batch v1.0 (2026-11-26):
  - SpeciesServer 1.11: `SpeciesComingSoon` ("TRex", csv), `SpeciesUnlockGateEnabled` (true), `SpeciesSaveField` default "lastSpecies3". ReplicatedStorage `DinoComingSoon` (csv), `DinoUnlockGate` (bool). Player `SpeciesLastAllowed`.
  - SkillServer 1.17: `SkillSpendUnlockEnabled` (true), `SkillSaveStoreName` default "MDA_Skills_v4"; diagnostic `SkillUnlockSpends`; player `SkillUnlockSpent`. BindableFunction SkillServer.SkillSpendUnlock.
  - DinoUnlockServer 1.0: `DinoUnlockEnabled` (true), `DinoUnlockCost` (40), `DinoUnlockRarity` ("RARE"), `DinoUnlockRobuxEnabled` (true), `DinoUnlockStoreName` ("MDA_DinoUnlock_v1"); diagnostics `DinoUnlockPoints`, `DinoUnlockRobux`; player `DinoUnlockResult`, `DinoUnlocked`, `DinoUnlockedAt`. RemoteFunction ReplicatedStorage.DinoUnlockRequest, BindableFunction ServerStorage.DinoReceipt.
  - SkinServer 1.8: `SkinDinoReceiptsEnabled` (true), `SkinStoreName` ("MDA_Skins_v2"); diagnostic `SkinReceiptsToDinos`.
  - PregameScreen 1.8: `PregameLocksEnabled` (true). MainMenu 1.30: `MainMenuSkipLockedEnabled` (true).
  - FeedbackStandServer 1.0: `FeedbackStandEnabled` (true), `FeedbackStandAngle` (145), `FeedbackStandRadius` (45), `FeedbackStandScale` (2), `FeedbackPromptRange` (14); diagnostic `FeedbackStandState`.
  - FeedbackClient 1.1: `FeedbackClientEnabled` (true), `FeedbackMouseHold` (1.5), `FeedbackMouseMax` (30), `FeedbackHoldUntilMove` (true); diagnostics `FeedbackClientState`, `FeedbackOpens`, `FeedbackLastResult`.
  - Store names (launch reset; set back to roll back): EmoteServer `EmoteStoreName` ("MDA_Emotes_v2"), TrailServer `TrailStoreName` ("MDA_Trails_v2"), SkinStats `SkinStatsStoreName` ("MDA_SkinStats_v2"), DinoOwnership `OwnStoreName` ("MDA_Owned_v3") + `OwnLastField` ("lastSpecies3"), ArenaRecordServer `ArenaRecordStoreName` ("MDA_ArenaRecord_v3"), QuestServer `QuestStoreName` ("MDA_Quests_v2"), LeaderboardServer `LbStoreName` ("MDA_ArenaWins_v2"). SkinCatalog 1.10: `ALL_UNLOCKED = false` (module constant).
- DiloAttackServer 1.14: `DiloDamageMul` (1.5), `DiloSpitSpeedMul` (1.375), `DiloBuff114Enabled` (true); diagnostic `DiloBuffHits`. DiloMovesServer 1.16: `DiloDamageMul` (1.5), `DiloBuff116Enabled` (true); diagnostic `DiloBuffHits`.
- SkillServer 1.18: `SkillAllStatsMaxEnabled` (true); player `SkillAllStatsMax`. Lab 2.3: `LabHideStatsEnabled` (true). PounceServer 1.20: `RaptorDamageMul` (1.75), `RaptorBuff120Enabled` (true); diagnostic `RaptorBuffHits`. TrooAttackServer 1.11: `TrooDamageMul` (5), `TrooBuff111Enabled` (true); diagnostic `TrooBuffHits`.
- FavEggStandServer 1.1: `FavEggStandAngle` default 239 (was 315), `FavEggStandRadius` default 100 (was 45); adds `FavEggStandFaceEnabled` (true, read at start), `FavEggStandFaceAngle` (225), `FavEggStandFaceRadius` (190). FeedbackStandServer 1.1: `FeedbackStandAngle` default 211 (was 145), `FeedbackStandRadius` default 100 (was 45); adds `FeedbackStandFaceEnabled` (true), `FeedbackStandFaceAngle` (225), `FeedbackStandFaceRadius` (190).
- HubServer 1.9: `IslandRespawnEnabled` (true, read per death / placement), `IslandRespawnWindow` (20 s), `IslandRespawnTries` (40), `IslandRespawnMin` (60 studs), `IslandRespawnMax` (110 studs), `IslandRespawnClear` (45 studs), `IslandPadWindow` (2.5 s). Diagnostics `IslandRespawns`, `IslandRespawnFallbacks`, `IslandPadReturns`. Player `IslandRespawnAt` (server time), `IslandRespawnNear`, `IslandPadAt`; `HubPlaceLast` "island <dino>" / "pad". RemoteEvent ReplicatedStorage.HubIslandRequest ("pad").
- HubServer 1.11 (script, per spot search): `IslandRespawnSpreadEnabled` (true; false = 1.10: 60..110), `IslandRespawnSpreadMin` (150 studs), `IslandRespawnSpreadMax` (250 studs) from the anchor dino.
- IslandRespawnClient 1.0 (script): `IslandRespawnClientEnabled` (true, read at start), `IslandPadShow` (2 s, read per show). Diagnostics `IslandRespawnClientVersion`, `IslandPadShown`, `IslandPadPressed`.
- MenuMouse 1.0 (script): `MenuMouseEnabled` (true, read per frame). Diagnostics `MenuMouseVersion`, `MenuMouseActive`, `MenuMouseWhy`.
- Lab 2.4: `LabIslandHubEnabled` (true; pill text read at start, tabs / CHANGE DINO per draw). Player `LabLastPress` "changeDino"; player `IslandPickToLab` (local, set by CHANGE DINO). Script-global table `L4`. IslandDino 1.1: `IslandDinoYieldEnabled` (true, per frame). PregameScreen 1.9: `PregameIslandToLabEnabled` (true, per press), `PregameToLabWait` (6 s); diagnostic `PregameToLab`. SkinServer 1.9: `SkinIslandEquipEnabled` (true, per request).
- UniversalSkins 1.6 (module constants): `US.SKIN_DROP` (true), `US.HOLIDAY_WINDOW` (true), `US.HOLIDAY_FROM` (1796083200 = 2026-12-01 UTC), `US.HOLIDAY_TO` (1798761600 = 2027-01-01 UTC); unlock fields `window = {from, to}`, `holiday = true`; API `US.windowOpen(sk, now)`. New ids: tiger, leopard, junglecamo, gingerbread, candycane, frostbite, holidaylights, bubblegum, biohazard, deepsea, sunset, galaxy, aurora. EggRules 1.1: `M.EXCLUDE_HOLIDAY` (true).
- PlaytimeServer 1.0 (script): `PlaytimeEnabled` (true), `PlaytimeStoreName` ("MDA_Playtime_v1"), `PlaytimeTTL` (600 s), `PlaytimeSaveGap` (30 s), `PlaytimeTestSpeed` (1), `PlaytimeTestMemory` (false). Diagnostics `PlaytimeServerVersion`, `PlaytimeStoreKind`, `PlaytimeClaims`, `PlaytimeSaves`, `PlaytimeStoreErrors`. Player `PlaytimeBase`, `PlaytimeAt`, `PlaytimeClaimed` ("100000"), `PlaytimeLoaded`, `PlaytimeLast`. RemoteFunction ReplicatedStorage.PlaytimeRequest ("state" / "claim", i). Studio test switches: set `PlaytimeStoreName` = "MDA_Playtime_test" (and optionally `PlaytimeTestSpeed`), restore to nil.
- PlaytimeClient 1.0 (script): `PlaytimeClientEnabled` (true), `PlaytimeChipY` (8), `PlaytimePanelW` (720). Diagnostics `PlaytimeClientVersion`, `PlaytimeChipShown`, `PlaytimeOpen`, `PlaytimeClaimPresses`, `PlaytimeLastToast`.
- UniversalSkins 1.7: `US.PLAYTIME_SKIN` (true); skin id `overtime` (unlock stat "playtime", claim "playtime"); API `US.playtimeSecs()`. EggRules 1.2: `M.EXCLUDE_PLAYTIME` (true).
- PlaytimeServer 1.1 / PlaytimeClient 1.1: `PlaytimeShortTrackEnabled` (true, read at start; false = the 1.0 60 min track). UniversalSkins 1.8: `US.PLAYTIME_NEED` (30).
- Arena modes step 1 (Team Deathmatch + vote, 2026-11-26):
  - HardpointServer 1.12: `HpTdmEnabled` (true, read per start), `HpTdmLimit` (30), `HpTdmClock` (600 s). ReplicatedStorage.Hardpoint `HpMode` ("hardpoint" / "tdm"), `HpTdmLimit`. Practice hook ("start", lead, mode). Diagnostics `HpModeLast`, `HpTdmLast`.
  - PracticeServer 1.17: `PgVoteEnabled` (true), `PgVoteArenaOnly` (true; false = the vote in practice lobbies too, Studio test), `PgVoteSecs` (15), `PgVoteFlash` (1 s), `PgVoteModes` ("hardpoint,tdm"), `PrTdmBotsHuntEnabled` (true). Practice `PgPhase` "vote", `PgVoteModes`, `PgVotes` (JSON), `PgVoteWinner`, `PgVoteHumans`, `PgVoteSecs`, `PrMode`. Player `PgVote`, `PgVoteResult`. RemoteEvent ReplicatedStorage.ModeVote(mode). Diagnostic `PgVoteLast`.
  - VoteScreen 1.0 (script): `VoteScreenEnabled` (true, per frame). Diagnostics `VoteScreenVersion`, `VoteScreenState`, `VoteScreenLastPress`.
  - HardpointHUD 1.16: `HardpointHUDTdmEnabled` (true, per frame). PrematchCountdown 1.2: `PrematchTdmEnabled` (true). PregameScreen 1.10: `PregameModeLineEnabled` (true). HardpointPointFX 1.1: `HardpointPointFXTdmHideEnabled` (true). GameSounds 1.22: `GameSoundsTdmQuietEnabled` (true). PracticeLobby 1.9: `PracticeLobbyVoteHide` (true).
  - Studio test of the vote without an Arena trip: PracticeServer `PgVoteArenaOnly` = false, restore to nil.
- Arena modes step 3 (Free for All, 2026-11-26):
  - HardpointServer 1.13: `HpFfaEnabled` (true, per start), `HpFfaLimit` (20), `HpFfaClock` (600 s), `HpFfaTopWin` (3), `HpFfaTitlesEnabled` (true, per results). ReplicatedStorage.Hardpoint `HpFfaLimit`, `HpFfaPlaces` (JSON ids, place order), `HpWinner` "ffa". ReplicatedStorage `HardpointFFA` (bool). Diagnostic `HpFfaLast`.
  - SquadRules 1.4: ReplicatedStorage `HardpointFfaRules` (switch, default on). PracticeBrain 1.2: enemiesOf(team, bots, self).
  - PracticeServer 1.18: `PgVoteFfaEnabled` (true), `PrFfaBotsHuntEnabled` (true).
  - HardpointHUD 1.17: `HardpointHUDFfaEnabled` (true). PrematchCountdown 1.3: `PrematchFfaEnabled` (true). PregameScreen 1.11: `PregameFfaEnabled` (true). HardpointPointFX 1.2: same `HardpointPointFXTdmHideEnabled`. GameSounds 1.23: `GameSoundsFfaResultEnabled` (true; quiet rules share `GameSoundsTdmQuietEnabled`). TeamTags 1.3: `TeamTagsFfaEnabled` (true). KillFeed 1.6: `KillFeedFfaEnabled` (true).
- IslandRespawnClient 1.1 (script): `IslandPadCompact` (true, read per show; false = the v1.0 300 x 64 layout), `IslandPadW` (230), `IslandPadH` (44, min 44), `IslandPadY` (60). Diagnostic `IslandPadLayout` ("compact" / "v1.0").
- FillerServer (2026-11-27): `FillerEnabled` = false set on the script in Edit (no filler bots on the hub island; true / nil brings them back, read at start).
- LeaderboardServer 1.3: `LbStudioSaveEnabled` (false, read per write; true = a Studio server may write the live wins store). Diagnostics `LbStudioSkips`, `LbLast` "studio skip <name> <w>".
- First Steps v1.0 (2026-11-27):
  - FirstStepsServer 1.0 (script): `FsEnabled` (true, at start), `FsSaveEnabled` (true, at start; false = memory only, Studio test switch), `FsStoreName` ("MDA_FirstSteps_v1"), `FsPts` ("1,1,1,2"), `FsBonus` (3), `FsVetWait` (15 s). Diagnostics `FirstStepsServerVersion`, `FsState`, `FsLoads`, `FsFails`, `FsMarks`, `FsGrants`, `FsGrantFails`, `FsLastEvent`. Player `FsLoaded`, `FsDone` ("0000".."1111"), `FsFinished`, `FsLast` ("<step|bonus>|<pts>|<time>"), `FsVet`. Test hook BindableFunction `FsTest` ("mark" / "state" / "reset").
  - FirstSteps 1.0 (script): `FirstStepsEnabled`, `FirstStepsPlayEnabled`, `FirstStepsCardEnabled` (true, per frame), `FsAutoQueueWait` (40 s). Player diagnostics `FirstStepsVersion`, `FirstStepsShown`, `FirstStepsLastPress`, `FirstStepsToast`; local player attribute `FsAutoQueue` (set by Tutorial 1.8, not replicated).
  - HubServer 1.10: `HubQueueJoinRequestEnabled` (true, per request). Player `HubJoinLast`.
  - Tutorial 1.8: `TutFirstMatchEnabled` (true, per draw). PlaytimeClient 1.2: `PlaytimeChipQueueHideEnabled` (true, per frame).
  - Studio test switch set: add FirstStepsServer `FsSaveEnabled` = false (restore to nil).
- PracticeServer 1.19: `PrFfaRecordSeatsEnabled` (true, per result). FirstSteps 1.1: `FirstStepsStartFolded` (true, at start), `FirstStepsToastEverywhere` (true, per toast); `FirstStepsPlayEnabled` = false set in Edit (PLAY button off).
- TrooAttackServer 1.12: `TrooDamageMul112` (3), `TrooBalance112Enabled` (true; false = 1.11 x5). DiloAttackServer 1.15: `DiloDamageMul115` (1.15), `DiloBalance115Enabled` (true; false = 1.14 x1.5). DiloMovesServer 1.17: `DiloDamageMul115` (1.15), `DiloBalance117Enabled` (true; false = 1.16 x1.5). All read per hit; `TrooBuffHits` / `DiloBuffHits` still count.
- TrooAttackServer 1.12.1: `TrooDamageMul112` default 2.5 (1.12: 3).
- SkinStats 1.3: `SkinStatsStreakEverywhereEnabled` (true, per kill). QuestServer 1.3: `QuestKillsEverywhereEnabled` (true, per kill). Module switches: QuestRules 1.1 `M.ANYWHERE_TEXTS` / `M.STORM_NEED` (15), AchievementRules 1.1 `M.ANYWHERE_TEXTS`, UniversalSkins 1.9 `US.STREAK_ANYWHERE` / `US.STORM_NEED` (15).
- Tutorial 1.9: `TutWelcomeArenaCopyEnabled` (true, per draw). VictoryTitles 1.5: `VictoryCrowdFfaEnabled` (true, per results).
- ArenaPointer 1.0 (client): `ArenaPointerEnabled` (true, at start), `ArenaPointerSignEnabled`, `ArenaPointerArrowsEnabled` (true, per check), `ArenaPointerCamEnabled` (true, per spawn); numbers `ArenaPointerSignY` 13, `ArenaPointerBeamWidth` 5, `ArenaPointerBeamHeight` 170, `ArenaPointerArrowGap` 6, `ArenaPointerArrowStop` 14, `ArenaPointerCamDelay` 0.35, `ArenaPointerCamBack` 22, `ArenaPointerCamUp` 9. Diagnostics `ArenaPointerVersion`, `ArenaPointerState`, `ArenaPointerSign`, `ArenaPointerArrows`, `ArenaPointerCamTurns`.
- SkillServer 1.19: `SkillUnlockOnlyEnabled` (true, per use), `SkillPartPrice` (10). Player: `SkillUnlockOnly`, `SkillPartPrice`, `SkillPartSpent`, `SkillKitOwned`, `SkillKitTotal`; `SkillLeft` = the shared wallet in the mode. Save field `pspend`.
- PracticeKit 1.5: PracticeServer `PrKitUnlockOnlyEnabled` (true, per spec; also needs SkillServer `SkillUnlockOnlyEnabled`).
- PregameScreen 1.12: `PregameFullKitTextEnabled` (true, per draw). FirstSteps 1.2: `FsUnlockCopyEnabled` (true). Tutorial 1.10: `TutUnlockCopyEnabled` (true, per draw: gear sheet, showcase chips, welcome tile).
- Lab 2.5: `LabUnlockLayoutEnabled` (true, per draw; reads player `SkillUnlockOnly`, `SkillPartPrice`, `SkillLeft`, `SkillKitOwned`, `SkillKitTotal`, `FreeDino`, `MaxedDinos`), `LabFullKitEnabled` (true, per draw).
- TutorialServer 1.3: `TutSkipSpendEnabled` (true, per request): the bot kill goes to step 10; steps 8 / 9 go to 10. Tutorial 1.11: `TutSkipSpendUiEnabled` (true, per draw): LEVEL UP -> NEXT, 4 training steps.
- Bug hunt 2026-12-04 switches: FirstStepsServer `FsSwapStepEnabled` (true); FirstSteps `FsSwapCopyEnabled` (true); Lab `LabBadgeAffordEnabled` (true); PregameScreen `PregameUnlockCopyEnabled` (true); FavEggClient `FavEggUnlockCopyEnabled` (true, read at start); Tutorial `TutPointCopyEnabled` (true); KillFeed `KillFeedBelowFirstStepsEnabled` (true); CameraSettings `CameraSaveEnabled` (true; diagnostic CameraSaveState "off"); MusicServer `MusicSaveEnabled` (true; MusicSaveState "off").
- Studio test switch set: add CameraSettings `CameraSaveEnabled` = false and MusicServer `MusicSaveEnabled` = false (restore to nil).
- DinoUnlockServer 1.1: `DinoUnlockFullKitEnabled` (true, per request), `DinoUnlockBackfillEnabled` (true, per player); diagnostic `DinoUnlockBackfills`. PregameScreen 1.14: `PregameRobuxUnlockTextEnabled` (true, per draw).
- SkillTree 1.97: module constant `SkillTree.RAPTOR_SCENT_GONE` (true; false = Scent Sense back in the Raptor's kit).
- RaptorKitV2Server 1.0 (script attributes, read at each dress): `RaptorKitV2Enabled` (true; false = old looks on models built after), `RaptorKitV2ThrustersEnabled` / `CannonEnabled` / `AdrenalineEnabled` / `ShieldEnabled` / `CloakEnabled` / `BladeEnabled` / `MineEnabled` (each `RaptorKitV2<Key>Enabled`, true). Diagnostics: script `RaptorKitV2ServerVersion` ("1.0"), `RaptorKitV2Dressed` (count); character `KitV2_<key>` ("on" / "off" / "noModule" / "notRaptor" / "notTanks" / "noTorsoBody"); hidden old pieces `KitV2HidT` (old Transparency); container `KitV2Pieces`, `KitV2Scale`; kit pieces `KitBaseColor`; pivot welds `KitRestC0`, `KitScale`.
- RaptorKitV2FX 1.0 (StarterPlayerScripts, script attributes): `RaptorKitFXEnabled` (true; false = nothing drawn, joints / colours restored), `RaptorKitFX<Key>Enabled` for Thrusters / Cannon / Adrenaline / Shield / Cloak / Blade / Mine (true). Diagnostics (LocalPlayer, this client): `RaptorKitFXVersion`, `RaptorKitFXChars`, `RaptorKitFXEvents`, `RaptorKitFXLast`, `RaptorKitFXMines`. Kit adrenaline fluid parts: `KitFullLen`.
- RaptorKitV2Server 1.1: `RaptorKitV2LabEnabled` (true, read when a Lab card is stored); diagnostic `RaptorKitV2LabCards`; Lab card models `KitV2Preview` (true).
- Micro Missiles (Raptor Kit pass 3): SkillTree module constant `SkillTree.RAPTOR_MICRO` (true). SkillEffects 1.65 `SkillEffectsRaptorMicroEnabled` (true); character `MicroEnabled`, `MicroCount`, `MicroDamage`, `MicroRange`, `MicroCooldown`. MicroMissileServer 1.0: `MicroMissileServerEnabled` (true), numbers `MicroOpenDelay` 0.25, `MicroStagger` 0.12, `MicroCone` 70, `MicroLaunchPitch` 35, `MicroSpeed0` 45, `MicroSpeed1` 95, `MicroTurn` 7, `MicroHitRadius` 2.5, `MicroMaxFlight` 2.4; diagnostics `MicroMissileServerVersion`, `MicroVolleys`, `MicroFired`, `MicroHitsTotal`, `MicroDamageTotal`; character `MicroReadyAt`, `MicroStartedAt`, `MicroTarget`, `MicroHits`, `MicroLastHitAt`, `MicroVolleyCount`, `MicroServerResult`, `MicroServerResultAt`; Workspace.MicroMissileFX parts `MicroBoom` (`MicroOwner`, `MicroHit`, `MicroDamage`). RaptorKitV2Server 1.2 `RaptorKitV2MissilesEnabled` (true), character `KitV2_missiles`. RaptorKitV2FX 1.1 `RaptorKitFXMissilesEnabled` (true). CloakServer 1.10 `CloakMicroBreakEnabled` (true, read at start). MechaButtons 1.55 `MechaButtonsMicroEnabled`, AbilityBar 1.46 `AbilityBarMicroEnabled` (true, read at start).
- AdminServer 1.0 (script attributes): `AdminEnabled` (true), `AdminUserIds` ("8595585713", comma list), `AdminCreatorEnabled` (true: game.CreatorId counts), `AdminWipeDryRun` (false: true = list, delete nothing), `AdminStoreName` ("MDA_Admin_v1"), `AdminWipeDelay` (8 s). Diagnostics: script `AdminServerVersion`, `AdminLastWipe` ("<userId> <store>:<ok/none/test/dry/err>, ..."), `AdminWipes`; player `IsAdmin`, `AdminResetPending`, `AdminLastResult` ("unlock:ok" etc.), `MaxedDinos` (set for the visit when OwnGrant answers "allOwned"). RemoteFunction ReplicatedStorage.AdminRequest ("unlock" / "reset" / "cancel"). Studio test: set `AdminStoreName` to a test name (restore to nil); with the test switch set every live store is skipped.
- AdminMenu 1.0 (StarterPlayerScripts, script attribute): `AdminMenuEnabled` (true; false = no pill). Diagnostics: script `AdminMenuVersion`; player `AdminMenuShown`, `AdminMenuLastPress`. GUI: MainMenu.Root.AdminPill, MainMenu.AdminPanel (Card, Close, UnlockButton, ResetButton).
- PachyKitV2Server 1.1 (script attributes, default true): `PachyKitV2Enabled`, `PachyKitV2HookEnabled` / `LegsEnabled` / `ServoEnabled` / `VisorEnabled` / `InkEnabled` / `TetherEnabled` / `BloodEnabled` / `MedEnabled` / `LabEnabled`, `PachyKitV2PadWaitEnabled` (1.1; false = 1.0 pad sizing). Diagnostics: script `PachyKitV2ServerVersion`, `PachyKitV2Dressed`, `PachyKitV2LabCards`; character `KitV2_<hook/legs/servo/visor/ink/tether/blood/med>` ("on" / "off" / "noModule" / "notGoggles" / reason); old pieces `KitV2HidT`, `KitV2Guarded`; models `KitV2_<key>` (`KitV2Pieces`, `KitV2Scale`), character model `Mecha_MedCradle`; Lab cards `KitV2Preview`.
- PachyMovesFX 1.2: `PachyFXPistonKitSkipEnabled` (true; false = 1.1 piston copies).
- PachyKitV2FX 1.0 (StarterPlayerScripts, script attributes, default true): `PachyKitFXEnabled`, `PachyKitFXHookEnabled` / `LegsEnabled` / `ServoEnabled` / `VisorEnabled` / `InkEnabled` / `TetherEnabled` / `BloodEnabled` / `MedEnabled`. Diagnostics (LocalPlayer): `PachyKitFXVersion`, `PachyKitFXChars`, `PachyKitFXEvents`, `PachyKitFXLast`, `PachyKitFXPads`. Local: fluid pieces `KitFullLen`, `KitRelCF`; folder Workspace.PachyKitFX_<name> (dome `PachyKitMedDome`); attachment `PachyKitInkDrip` (`Until`).
- PachyKitV2FX 1.1 (MDA-650, StarterPlayerScripts, script attribute, default true, read per call): `PachyKitFXFluidWeldEnabled` (fluid pieces IK_InkFluid / BR_BloodFluidL / R are placed by letting their WeldConstraint go and welding again, so only the piece moves; false = 1.0, the CFrame set moved the whole dino on this client). Diagnostic (LocalPlayer): `PachyKitFXFluidWeldMoves` (pieces placed that way, written at most once a second).
- SkillServer 1.20 (script): `SkillUnlockFullEnabled` (true, read at each use; false = owned parts at level 1 as 1.19). PracticeServer (script): `PrKitUnlockFullEnabled` (true when nil; false = bots' parts at level 1). SkillTree 1.99 constants `UNLOCK_FULL` (true), `UNLOCK_FULL_STEP` (4).
- SkillServer 1.21: player `SkillUnlockFull` (true while unlock-only parts run at full power). Lab 2.7 (script): `LabFullTextEnabled` (true when nil, read per draw; false = INFO sheet shows only the level-1 line).
- HerreraKitV2Server 1.0 (ServerScriptService, script attributes, default true): `HerreraKitV2Enabled`, `HerreraKitV2QuillsEnabled` / `GliderEnabled` / `SmokeEnabled` / `StrobeEnabled` / `PlatingEnabled` / `BreakerEnabled` / `CaltropsEnabled` / `GooEnabled` / `HadrenEnabled` / `CmissileEnabled` / `LabEnabled` / `MoveEnabled` (false = old role pieces stay where they were). Diagnostics (script): `HerreraKitV2ServerVersion`, `HerreraKitV2Dressed`, `HerreraKitV2Moved`, `HerreraKitV2LabCards`. Part attributes: `KitV2Hidden`, `KitV2HidT`, `KitV2Guarded`, `KitV2Preview`.
- HerreraKitV2FX 1.0 (StarterPlayerScripts, script attributes, default true): `HerreraKitFXEnabled`, `HerreraKitFXQuillsEnabled` / `GliderEnabled` / `SmokeEnabled` / `StrobeEnabled` / `BreakerEnabled` / `CaltropsEnabled` / `GooEnabled` / `HadrenEnabled` / `CmissileEnabled` / `HideEnabled`. Diagnostics (LocalPlayer): `HerreraKitFXVersion`, `HerreraKitFXChars`, `HerreraKitFXEvents`, `HerreraKitFXLast` ("<key>:<event>").
- HerreraKitV2FX 1.1 (MDA-650 follow-up, StarterPlayerScripts, script attribute, default true, read per call): `HerreraKitFXFluidWeldEnabled` (AI_Fluid placed by letting its WeldConstraint go and welding again; false = 1.0). Diagnostic (LocalPlayer): `HerreraKitFXFluidWeldMoves` (written at most once a second).
- HerreraKitV2Server 1.1: `HerreraKitV2HipMountEnabled` (script, true; read at each check; false = canisters at the 1.0 spot). Diagnostics: script `HerreraKitV2HipMounts`, character + KitV2_smoke box `KitV2HipMount`.
- TenoKitV2Server 1.0 (ServerScriptService, script attributes, default true): `TenoKitV2Enabled`, `TenoKitV2TgrabEnabled` / `TmortarEnabled` / `TstompEnabled` / `TbellowEnabled` / `TchallengeEnabled` / `TleapEnabled` / `TmudEnabled` / `LabEnabled` / `MoveEnabled` (false = old role pieces stay where they were). Diagnostics (script): `TenoKitV2ServerVersion`, `TenoKitV2Dressed`, `TenoKitV2Moved`, `TenoKitV2LabCards`. Part attributes: `KitV2Hidden`, `KitV2HidT`, `KitV2Guarded`, `KitV2Preview` (same as the Herrera kit).
- TenoKitV2FX 1.0 (StarterPlayerScripts, script attributes, default true): `TenoKitFXEnabled`, `TenoKitFXTgrabEnabled` / `TmortarEnabled` / `TstompEnabled` / `TbellowEnabled` / `TchallengeEnabled` / `TleapEnabled` / `TmudEnabled` / `HideEnabled`. Diagnostics (LocalPlayer): `TenoKitFXVersion`, `TenoKitFXChars`, `TenoKitFXEvents`, `TenoKitFXLast` ("<key>:<event>").
- TheriKitV2Server 1.0 (ServerScriptService, script attributes, default true): `TheriKitV2Enabled`, `TheriKitV2ZhookEnabled` / `ZfeatherEnabled` / `ZharvestEnabled` / `ZgrappleEnabled` / `ZdeflectEnabled` / `ZclockEnabled` / `ZsnareEnabled` / `LabEnabled` / `MoveEnabled` (false = old role pieces stay where they were). Diagnostics (script): `TheriKitV2ServerVersion`, `TheriKitV2Dressed`, `TheriKitV2Moved`, `TheriKitV2LabCards`; character `KitV2_<key>` ("on" / "off" / "noModule" / reason). Part attributes: `KitV2Hidden`, `KitV2HidT`, `KitV2Guarded`, `KitV2Preview` (same as the Teno kit).
- TheriKitV2FX 1.0 (StarterPlayerScripts, script attributes, default true): `TheriKitFXEnabled`, `TheriKitFXZhookEnabled` / `ZfeatherEnabled` / `ZharvestEnabled` / `ZgrappleEnabled` / `ZdeflectEnabled` / `ZclockEnabled` / `ZsnareEnabled` / `HideEnabled`. Diagnostics (LocalPlayer): `TheriKitFXVersion`, `TheriKitFXChars`, `TheriKitFXEvents`, `TheriKitFXLast` ("<key>:<event>").
- DiloKitV2Server 1.0 (ServerScriptService, script attributes, default true): `DiloKitV2Enabled`, `DiloKitV2DgatlingEnabled` / `DmortarEnabled` / `DhissEnabled` / `DspineEnabled` / `DpumpEnabled` / `DjetsEnabled` / `DoverEnabled` / `DscopeEnabled` / `LabEnabled` / `MoveEnabled` (false = old muzzles / role pieces stay where they were) / `HoodEnabled` (false = the hood rigs ride the Neck Root). Diagnostics (script): `DiloKitV2ServerVersion`, `DiloKitV2Dressed`, `DiloKitV2Moved`, `DiloKitV2LabCards`; character `KitV2_<key>` ("on" / "off" / "noModule" / reason). Part attributes: `KitV2Hidden`, `KitV2HidT`, `KitV2Guarded`, `KitV2Preview` (same as the Therizino kit).
- DiloKitV2FX 1.0 (StarterPlayerScripts, script attributes, default true): `DiloKitFXEnabled`, `DiloKitFXDgatlingEnabled` / `DmortarEnabled` / `DhissEnabled` / `DspineEnabled` / `DpumpEnabled` / `DjetsEnabled` / `DoverEnabled` / `DscopeEnabled` / `HoodEnabled` / `HideEnabled`. Diagnostics (LocalPlayer): `DiloKitFXVersion`, `DiloKitFXChars`, `DiloKitFXEvents`, `DiloKitFXLast` ("<key>:<event>").
- TrooKitV2Server 1.0 (ServerScriptService, script attributes, default true): `TrooKitV2Enabled`, `TrooKitV2OmenderEnabled` / `OlanternEnabled` / `OsapwallEnabled` / `OshedEnabled` / `OportalEnabled` / `ObloomEnabled` / `OburstEnabled` / `OdomeEnabled` / `OsleepEnabled` / `OsentryEnabled` / `LabEnabled` / `MoveEnabled` (false = the old carried pieces stay where they were). Diagnostics (script): `TrooKitV2ServerVersion`, `TrooKitV2Dressed`, `TrooKitV2Moved`, `TrooKitV2LabCards`; character `KitV2_<key>` ("on" / "off" / "noModule" / reason). Part attributes: `KitV2Hidden`, `KitV2HidT`, `KitV2Guarded`, `KitV2Preview` (same as the Dilo kit).
- TrooKitV2FX 1.0 (StarterPlayerScripts, script attributes, default true): `TrooKitFXEnabled`, `TrooKitFXOmenderEnabled` / `OlanternEnabled` / `OsapwallEnabled` / `OshedEnabled` / `OportalEnabled` / `ObloomEnabled` / `OburstEnabled` / `OdomeEnabled` / `OsleepEnabled` / `OsentryEnabled` / `FlyEnabled` (false = no flying kit copies, the old stand-ins show). Diagnostics (LocalPlayer): `TrooKitFXVersion`, `TrooKitFXChars`, `TrooKitFXEvents`, `TrooKitFXLast` ("<key>:<event>"), `TrooKitFXFlights`.
- LabClipPlayer 1.2 (StarterPlayerScripts ModuleScript, module attributes, default true, read when a clip is built): `LabClipWornKitEnabled` (false = 1.1: only "DPart_<id>" counts as worn, other worn parts get a second card), `LabClipKitAttachEnabled` (false = an unworn part's card at the recipe's attach instead of kitAttach). LabClipRecipes 1.2: recipe field `kitAttach` (Vector3, rest space at scale 1).
- LabClipPlayer 1.3 (module attribute, default true, read when a clip step is built): `LabClipKitPropsEnabled` (false = 1.2: the thrown parts of omender / olantern / osapwall / oburst / odome / osentry / osleep / zhook / traps clips stay plain shapes).
- PrematchCam 1.1 (StarterPlayerScripts, script attributes): `PrematchCamHeroEnabled` (true, read per take; false = 1.0 point fly-over in TDM / FFA too), `HeroStart` (10), `HeroLateAt` (6), `HeroWideAt` (7), `HeroBackAt` (4), `HeroEndAt` (3), `HeroFov` (52), `HeroSizeRef` (11, character height that counts as size 1), `HeroMinDist` (6). Diagnostics: script `PrematchCamHeroes`, `PrematchCamLast` ("hero" / "point"), states "hero push" / "hero wide" / "hero back"; character `PrematchHero` (true during push + wide).
- PrematchCountdown 1.4 (StarterPlayerScripts, script attributes): `PrematchBannerEnabled` (true, per frame; false = 1.3 centre texts in TDM / FFA), `PrematchFfaTopWin` (3, the "TOP n COUNT AS A WIN" number; keep equal to HardpointServer `HpFfaTopWin`). Diagnostic: `PrematchBannerState` ("off" / "tdm" / "ffa").
- Studio test switch (longer warm-up for captures): PracticeServer `PrPrematchLead` = 70 (restore to nil).
- EggLoader 1.10 (ReplicatedFirst, script attribute): `EggLoaderArenaModesEnabled` (true, read at start; false = 1.9: Arena briefing says Hardpoint with the 5 points, join tip 2 "no bots").
- PortalHUD 1.4 (StarterPlayerScripts, script attribute): `PortalHUDArenaModesEnabled` (true, read at start; false = 1.3 Arena panel line "Hardpoint · players only").
- ServerStorage.PortalIslet (place data, PortalIsletVersion "1.2"): Portal_arena sign middle line "HARDPOINT · TDM · FFA" (edited in place; tools/build/PortalIslet.build.luau 1.2 writes the same).

## Aim Lock v1.0 (AimLock / AimLockShare / AimLockHUD 1.0, 2026-12-08, mockup docs/mockups/aim_rules_v0.1)
- AimLockShare 1.0 (ServerScriptService, script attributes, mirrored onto ReplicatedStorage.AimLockShared at start and on change): `AimLockEnabled` (true; false = every shot server uses its previous assist and the HUD hides), `AimLockCone` (30, degrees either side of the dino's facing), `AimLockReach` (40, studs; a shot with a shorter range uses its own).
- AimLock 1.0 rule (ServerStorage.DinoArcade.AimLock, cloned to ReplicatedStorage.AimLockShared.AimLock): nearest by flat distance within cone and reach, line clear (ignores player characters, bots, tall grass, bushes, FX folders, CanCollide false parts), skips models with `CloakedUntil` in the future or `Hidden` == true.
- AimLockHUD 1.0 (StarterPlayerScripts, script attribute): `AimLockHUDEnabled` (true, per pick; false = no bracket, no button glow). Diagnostics: `AimLockHUDState` ("off" / "none" / "lock"), `AimLockHUDTarget` (locked model name or ""). Shows only with a snapping move: Dilo / Troodon main attack, or a slot in screech, hookarm, ink, quills, goo, tmortar, zhook, zsnare, dgatling, dmortar, olantern, osleep.
- Per-server switches (script attributes, default true, read per shot; false = the version before 1.0 Aim Lock): DiloAttackServer `DiloAttackAimLockEnabled`, TrooAttackServer `TrooAttackAimLockEnabled`, DiloMovesServer `DiloMovesAimLockEnabled`, TrooMovesServer `TrooMovesAimLockEnabled`, TrooSlotServer `TrooSlotAimLockEnabled`, HerreraMovesServer `HerreraMovesAimLockEnabled`, HookServer `HookAimLockEnabled`, InkServer `InkAimLockEnabled`, ScreechServer `ScreechAimLockEnabled`, TenoMovesServer `TenoMovesAimLockEnabled`, TheriMovesServer `TheriMovesAimLockEnabled`.
- Diagnostics on the shooter character: `HookAimLock`, `InkAimLock`, `ScreechAimLock` (locked model name or ""); TenoMovesServer `TenoMortarAimMode` ("lock" / "free").

## Raptor fixes MDA-620 (2026-12-09): pounce lock, 2 s knock-down stuns, pins hold bots
- AimLockHUD 1.1 (StarterPlayerScripts, script attribute): `AimLockHUDRaptorEnabled` (true, per tick; false = 1.0: the Raptor's pounce does not count, no PounceMain glow). ObjectValue child `AimLockTarget` (the locked model or nil; read by PounceTest).
- PounceTest 1.11 (StarterCharacterScripts, script attributes): `PounceAimLockEnabled` (true, at launch and per lunge frame; false = 1.10 straight lunge), `PounceStunPinEnabled` (true, at launch; false = size rule only). Diagnostic: character `PounceAimLock` (locked name at launch or "").
- PounceServer 1.21 (script attributes, read each claim): `PounceStunPinEnabled` (true; a stunned dino is pinned whatever its size), `PounceBotPinHoldEnabled` (true; a pinned PracticeBot gets PinHeld). Diagnostics: `PounceStunPins`, `PounceBotPinHolds` (counts).
- PracticeBrain2 2.8: PracticeServer attribute `PrPinSkipEnabled` (true, per tick; false = a bot with PinHeld keeps acting).
- BotDownHold 1.0 (ServerScriptService, script attribute): `BotDownHoldEnabled` (true, every Heartbeat; false = no pose). Diagnostics: script `BotDownHoldVersion`, `BotDownHolds` (count); bot attribute `BotDownState` ("down" / "getup" / nil).
- SkillTree 2.0 (module constants): `SkillTree.STUN_TWO` (true; false = 1.99 Shock Cannon 1.1 s / Shock Mine 1 s), `SkillTree.STUN_TWO_TIME` (2).
- PrematchCam 1.2 (StarterPlayerScripts, script attributes): `PrematchCamSettleEnabled` (true, per frame; false = 1.1 take at once), `HeroSettle` (0.6 s), `HeroSettleMax` (1.5 s), `PrematchCamFollowEnabled` (true, per frame; false = 1.1 fixed frame), `HeroReanchor` (12 studs x size). Diagnostic: `PrematchCamReanchors` (count). Reads player `PrPlacedAt` (PracticeServer placeHuman).
- HardpointHUD 1.18 (StarterPlayerScripts, script attribute): `HardpointHUDPhoneTopCardEnabled` (true, per frame; false = 1.17 score card top-left on phones in TDM / FFA). Diagnostic: `HardpointHUDCardSpot` ("left" / "top" / "banner").
- DiloMovesServer 1.19 (script attribute): `DiloJetsTrailAsyncEnabled` (true, read per use; false = 1.18 handler waits out the jets trail).
- PracticeKit 1.7 (PracticeServer attributes): `PrJetsStaleGuardEnabled` (true, per use), `PrJetsStaleDist` (12 studs). Diagnostic: PracticeServer `PrJetsStaleFixes` (count).
- BotDownHold 1.1 (script attribute): `BotDownGroundFitEnabled` (true, read when a bot goes down; false = 1.0 lying height). Diagnostic: bot attribute `BotDownLift` (studs added).
- TenoAttackServer 1.12 (script attribute): `TenoAttackSkipTreesEnabled` (true, read at each bot shove / toss; false = 1.11 ground rays). Diagnostics: `TenoAttackTreeSkips` (count where 1.11's lift or landing differed by > 0.5 studs), `TenoAttackLastLift` (studs).
- MDA-621 knockback ground (BotGround 1.0; script attributes, default true, read per use; false = the script's previous version): `TenoStatsSkipTreesEnabled` (TenoStatsServer 1.4), `DiloMovesSkipTreesEnabled` (DiloMovesServer 1.20), `TrooMovesSkipTreesEnabled` (TrooMovesServer 1.16, shove + portal height), `HeadbuttSkipTreesEnabled` (HeadbuttServer 1.23), `HerreraMovesSkipTreesEnabled` (HerreraMovesServer 1.15), `MineSkipTreesEnabled` (MineServer 1.15), `BotServerSkipTreesEnabled` (BotServer 1.29). Diagnostics on each script: `<prefix>TreeSkips` (uses whose old lift or landing differed by > 0.5 studs) and `<prefix>LastLift` (studs; not on BotServer).
- AimLock 1.1 / AimLockShare 1.1: `AimLockOwnRangeEnabled` (AimLockShare script attribute, mirrored to ReplicatedStorage.AimLockShared; default true: a shot locks out to its own range; false = AimLock 1.0's min(AimLockReach 40, range)). AimLockHUD 1.2 (script attribute): `AimLockHUDOwnRangeEnabled` (true; false = 1.1 bracket at 40); diagnostic `AimLockHUDReach` (studs, Troodon / Dilo main).
- AimLockHUD 1.3 (script attribute): `AimLockHUDPartRingsEnabled` (true, read per tick; false = 1.2: no part rings, bracket at the main reach). Diagnostics: `AimLockHUDMaxReach` (studs), `AimLockHUDRings` (lit buttons, e.g. "1,p2").
- AimLockHUD 1.4 (script attribute): `AimLockHUDReadyOnlyEnabled` (true, read per tick; false = 1.3: marker from any reaching move, ready or not). Diagnostic: `AimLockHUDReady` (ready reaching moves considered, e.g. "main,1,p2").
- AimLockHUD 1.5 (script attribute): `AimLockHUDPcRingsEnabled` (true, read per tick; false = 1.4: no rings on the PC ability bar, PC parts counted ready). Diagnostic: `AimLockHUDPcRings` (ringed PC tiles, e.g. "ATTACK,R,T"). Reads the character attributes `AbilityBarState` and `AbilityBar_Slot_<n>` (AbilityBar).
- IslandLakeFill 1.0 (script, read at start): `IslandLakeFillEnabled` (true), `IslandLakeFillTop` (0), `IslandLakeFillBottom` (-50). Diagnostics `IslandLakeFillVersion`, `IslandLakeFillState` ("off" / "on" / "noGround"), `IslandLakeFillLakes`, `IslandLakeFillVoxels`. Runtime only: ServerStorage.IslandLakesRemoved (the moved LakeWater parts), Ground "LakeFill" parts.
- Teno Bruiser v1.0 (TenoModelData 1.7, teno character): `TenoClawSlamEnabled` (true; false = the old scratch everywhere), `DinoMaxHealth` 110, `MoveRunSpeed` 76, `TenoClawSlamDamage` 14, `TenoClawSlamWindup` 0.22 s, `TenoClawSlamTime` 0.14 s, `TenoClawSlamRecover` 0.3 s, `TenoClawSlamGap` 0.66 s, `TenoClawSlamLunge` 4 (x scale), `TenoClawSlamAhead` 4 (x scale), `TenoClawSlamReach` 5.25 (x scale), `TenoClawSlamCone` 120 degrees, `TenoClawSlamShove` 6 (x scale); `TenoClawSlamHitHeight` (default 2.5 x scale, read by the server only).
- TenoAttackServer 1.13 (script): `TenoClawSlamServerEnabled` (true), `TenoClawSlamLagFillEnabled` (true). Character writes: `TenoClawSlamCount`, `TenoClawSlamStart`, `TenoClawSlamAt`, `TenoClawSlamHitAt`, `TenoClawSlamLand`, `TenoClawSlamHits`, `TenoClawSlamTargets`, `TenoClawSlamCancelled`, `TenoClawSlamClamped`, `TenoClawSlamLagFilled` (+ `TenoScratchHits` / `TenoScratchTargets` / `TenoScratchHitAt` for the tutorial). Script diagnostics `TenoAttackClawSlams`, `TenoAttackClawHits`.
- TenoAttackTest 1.7 (script): `TenoClawSlamClientEnabled` (true). Character: `TenoLocalState` "claw", `TenoClawSlamLungeDist`, `TenoClawSlamLungeStop` ("done" / "wall" / "dino" / reason).
- TenoPose 1.14 (teno model): `TenoPoseClawEnabled` (nil = true; false = no claw pose).
- TenoFX 1.5 (script): `TenoClawSlamFxEnabled` (true). TenoFXLast "claw" / "clawhit".
- TutorialRules 1.4 (module, cloned to ReplicatedStorage.TutorialShared): `TenoClawSlamCopyEnabled` (nil = true; false = "Scratch" copy on the lesson and the hatch card).
- KillFeedServer 1.4 (script, read at start): `KillFeedClawSlamLabelEnabled` (true; false = "Clawslam").
- Teno Parts v2.0 build 1 (2026-12-10, plan docs/plans/TENO_PARTS_v2.0.md): SkillTree 2.1 module flags `TENO_PARTS_V2` (true), `TENO_DRILL_LIVE` (false). SkillServer 1.22 (script): `SkillTenoV2RefundEnabled` (true); player `SkillTenoV2Refunded` (points, 0 when none); save field `tenoV2Refund`. SkillEffects 1.66 (script, read at start): `SkillEffectsTenoV2Enabled` (true); character `TenoFaultEnabled` / `Damage` / `Length` / `Width` / `Speed` / `SlowMul` / `SlowTime` / `Cooldown`, `TenoSawEnabled` / `Damage` / `Range` / `Cooldown`, `TenoDrill*` (0 until build 2).
- TenoMovesServer 1.24 (script): `TenoMoves_tfaultEnabled`, `TenoMoves_tsawEnabled` (default on); diagnostics `TenoMovesFaults`, `TenoMovesSaws`. Character writes: `TenoFaultStartedAt`, `TenoFaultAimMode`, `TenoFaultCancelled`, `TenoFaultFrom`, `TenoFaultDir`, `TenoFaultReach`, `TenoFaultWalled`, `TenoFaultAt`, `TenoFaultHitPos`, `TenoFaultHitAt`, `TenoFaultHits`, `TenoFaultTargets`, `TenoFaultEndAt`; `TenoSawStartedAt`, `TenoSawAimMode`, `TenoSawCancelled`, `TenoSawFrom`, `TenoSawFar`, `TenoSawDir`, `TenoSawReleasedAt`, `TenoSawWallAt`, `TenoSawTurn`, `TenoSawTurnAt`, `TenoSawHitPos`, `TenoSawHitAt`, `TenoSawHitsOut`, `TenoSawHitsBack`, `TenoSawTargets`, `TenoSawEnd`, `TenoSawCaughtAt`; plus the usual `TenoFault*` / `TenoSaw*` `ReadyAt`, `ServerResult`, `ServerResultAt`.
- TenoAttackServer 1.14 (script): `TenoClawSlamFrontClawsEnabled` (true). KillFeedServer 1.5 (script, read at start): `KillFeedTenoV2LabelsEnabled` (true). PracticeKit 1.8: module flag `TENO_V2` (true). TenoPartsServer 1.5 (script, read at start): `TenoPartsV2Enabled` (true); parts `TPart_tfault` (roles plate / heat / claw), `TPart_tsaw` (roles mount / saw / hot); per part `TenoParts_tfaultEnabled`, `TenoParts_tsawEnabled`. MechaButtons 1.56 (script, read at start): `MechaButtonsTenoV2Enabled` (true). TenoPose 1.15 (teno model): `TenoPoseV2Enabled` (nil = true). TenoMovesFX 1.9 (script): `TenoMovesFXV2Enabled` (true); TenoMovesFXLast "faultLine" / "faultHit" / "sawClaw" / "sawHit". GameSounds 1.24 (script): `GameSoundsTenoV2Enabled` (true).
- TenoKitLooksV2 1.1 (module): `M.TENO_V2` (true); 1.2: `M.TENO_V2_DRILL` (true; keys "tdrill", "tdrillLock"). TenoKitV2Server 1.1 (script, read at start): `TenoKitV2PartsV2Enabled` (true), per part `TenoKitV2TfaultEnabled`, `TenoKitV2TsawEnabled` (nil = on); character `KitV2_tfault`, `KitV2_tsaw`. TenoMovesFX 1.10: no new switch (under `TenoMovesFXV2Enabled`).
- Teno Parts v2.0 client tables (MDA-636): AbilityBar 1.47 `AbilityBarTenoV2Enabled` (script attribute, default true, read at start; false = no tfault / tsaw tiles fill). Tutorial 1.15 and HubLockRules 1.2: no switch (data rows).
- Teno Parts v2.0 build 2, Drill Burrow (MDA-634): SkillTree module constant `SkillTree.TENO_DRILL_LIVE` (2.2: true). Character (SkillEffects 1.66 TPARTS): `TenoDrillEnabled`, `TenoDrillRunMul`, `TenoDrillTime`, `TenoDrillDamage`, `TenoDrillRadius`, `TenoDrillKnockUp`, `TenoDrillPopStun`, `TenoDrillCooldown`. TenoMovesServer 1.25: remote `DinoTenoDrillRequest(stamp)`; switches `TenoMoves_tdrillEnabled`, `TenoMovesDrillGuardEnabled`; character `TenoDrillState` ("" / lock / dive / under), `TenoDrillStartedAt`, `TenoDrillUnderAt`, `TenoDrillUnderUntil`, `TenoDrillUnder`, `TenoDrillCancelled`, `TenoDrillEndWhy` (tap / time / popped / dead), `TenoDrillPopBy`, `TenoDrillHits`, `TenoDrillTargets`, `TenoDrillUpPos`, `TenoDrillEndAt`, `TenoDrillUpAt`, `TenoDrillReadyAt`, `TenoDrillServerResult` (ok / busy / surface / stunned / badArg / check() reasons), `Hidden` (true underground); other Teno moves' `<Prefix>ServerResult` "burrowed"; ForceField child `TenoDrillField`; script `TenoMovesDrills`, `TenoMovesDrillSurfaces`, `TenoMovesDrillPops`, `TenoMovesDrillRefunds`. TenoAttackServer 1.15 `TenoAttackDrillGuardEnabled` (TenoAttackServerResult "burrowed"). BotServer 1.30 `BotBurrowHiddenEnabled` (HiddenReason "burrow"). SprintTest 1.26 `SprintTestDrillEnabled` (MoveSpeedParts "drill"). MechaButtons 1.57 `MechaButtonsTenoDrillEnabled`. AbilityBar 1.48 `AbilityBarTenoDrillEnabled`. TenoPose 1.16 model `TenoPoseDrillEnabled`. TenoMovesFX 1.11 `TenoMovesFXDrillEnabled`. GameSounds 1.25 `GameSoundsTenoDrillEnabled`. TenoPartsServer 1.6 `TenoPartsDrillEnabled`. TenoKitV2Server 1.2 `TenoKitV2DrillEnabled`, `TenoKitV2TdrillEnabled`; character `KitV2_tdrillLock`; lock pieces `KitV2LockT`. TenoKitLooksV2 1.3 `M.TENO_V2_DRILL_SPIN` (KitJoint_TL_Spin). PracticeKit 1.9 `M.TENO_DRILL`. KillFeedServer 1.6 KilledWith "drillburrow".
- Drill Burrow look B (three drills): TenoKitLooksV2 1.4 module flag `M.TENO_V2_DRILL3` (true), `M.DRILL3_LEN` (Nose 2.4, ArmL 1.77, ArmR 1.77, x2 studs); look key `tdrill3`; rigs `KitGroup_TB_Nose` / `TB_ArmL` / `TB_ArmR` + welds `KitJoint_TB_*`. TenoKitV2Server 1.3 `TenoKitV2Drill3Enabled` (true); character `KitV2_tdrill3`; bit pieces `KitV2LockT`. TenoMovesFX 1.12 drives the KitJoint_TB_* C0 slide (inside `TenoMovesFXDrillEnabled`).
- Dilo Parts Rework v1.0 (MDA-639, plan docs/plans/DILO_PARTS_REWORK_v1.0.md): SkillTree 2.3 module flag `DILO_REWORK` (true; false = 2.2 names, texts, numbers); new effect fields dNovaRings / Gap / Knock / KnockRadius / SlowMul / SlowTime / MaxHits, dBlastRadius / Knock / KnockRadius / Daze, dWakeSlowMul / SlowTime. SkillEffects 1.67 (script, read at start): `SkillEffectsDiloReworkEnabled` (true); character `DiloPartSpineRings`, `DiloPartSpineGap`, `DiloPartSpineKnock`, `DiloPartSpineKnockRadius`, `DiloPartSpineSlowMul`, `DiloPartSpineSlowTime`, `DiloPartSpineMaxHits`, `DiloPartPumpRadius`, `DiloPartPumpKnock`, `DiloPartPumpKnockRadius`, `DiloPartPumpDaze`, `DiloPartJetsSlowMul`, `DiloPartJetsSlowTime`.
- DiloMovesServer 1.21 (script, read per press): `DiloReworkNovaEnabled`, `DiloReworkBlastEnabled`, `DiloReworkWakeEnabled` (true; false = the 1.20 handler), optional `DiloNovaMaxPerRing` (overrides the per-ring cap); diagnostics `DiloReworkNovas`, `DiloReworkBlasts`, `DiloReworkWakes`, `DiloReworkHits`, `DiloReworkSlows`, `DiloReworkHeals`, `DiloReworkDazes`. Character writes: `DiloNovaWindup`, `DiloNovaGap`, `DiloNovaCount`, `DiloNovaRings`, `DiloNovaRange`, `DiloNovaKnockRadius`, `DiloNovaFlight`, `DiloNovaAt`, `DiloNovaDir`, `DiloNovaHits1`, `DiloNovaKnocked`, `DiloNovaRing1At`, `DiloNovaHits2`, `DiloNovaRing2At`, `DiloNovaSlowed`; `DiloBlastWindup`, `DiloBlastRadius`, `DiloBlastKnockRadius`, `DiloBlastAt`, `DiloBlastHealed`, `DiloBlastHits`, `DiloBlastCleared`, `DiloBlastJoltAt`; `DiloWakeOn` (nil when the wake switch is off). Target writes: `DiloFrostUntil` / `DiloFrostAt`, `DiloBlastHealHp` / `DiloBlastHealAt`, `DiloWakeSlowUntil` / `DiloWakeSlowAt`, the TenoSlowUntil / TenoSlowMul slow (players), `SlowMul_DiloMoves` / `SlowUntil_DiloMoves` (practice bots), DazedUntil / DazedBy / DazedAt.
- DiloKitLooksV2 1.1: keys `dnova`, `dblast`, `dwake`. DiloKitV2Server 1.1 (script, read when a model appears): `DiloKitV2NovaEnabled`, `DiloKitV2BlastEnabled`, `DiloKitV2WakeEnabled` (true; false = the Kit v1.0 looks).
- DiloReworkFX 1.0 (script, read live): `DiloReworkFXEnabled`, `DiloReworkFXNovaEnabled`, `DiloReworkFXBlastEnabled`, `DiloReworkFXWakeEnabled` (true); LocalPlayer `DiloReworkFXVersion`, `DiloReworkFXEvents`, `DiloReworkFXLast`. Old jets skips (true): DiloKitV2FX 1.1 `DiloKitFXWakeSkipEnabled`, DiloMovesFX 1.10 `DiloMovesFXWakeSkipEnabled`, DiloPartsVFX 1.3 `DiloPartsVFXWakeSkipEnabled`.
- DiloReworkFX 1.1 (MDA-649, StarterPlayerScripts, script attributes, read every frame): `DiloReworkFXNovaLightCapEnabled` (true; false = 1.0, lamp Brightness up to 10), `DiloReworkFXNovaLightMax` (1.5, the Barb Nova lamp PointLight Brightness cap).
- StunClient 1.5 (MDA-649, StarterCharacterScripts, script attribute, read each frame): `StunBlastStandEnabled` (true; false = 1.4, a stunned Dilo stays on its side through Antidote Blast). Reads character `DiloBlastAt` (DiloMovesServer 1.21). Diagnostics (character): `StunState` adds "blaststand", `StunBlastStands` (count).
- DiloPose 1.6 (model attribute, read per frame): `DiloReworkPoseEnabled` (nil = true; false = 1.5); diagnostics `DiloPoseState` "nova" / "blast" / "wake", `DiloPoseFilmFrame`.
- MechaButtons 1.58 `MechaButtonsDiloReworkEnabled`, GameSounds 1.26 `GameSoundsDiloReworkEnabled`, Tutorial 1.17 `TutDiloReworkCardsEnabled` (script, default true); LabClipRecipes 1.3 module flag `R.DILO_REWORK` (true).
- SkillTree 2.4 (MDA-653, module flags): `SkillTree.TROO_RIFT_LONG` (true: oRiftLength 185 / 250 -> 247 / 333 + texts; false = 2.3), `SkillTree.TROO_RIFT_HIDE_TEXT` (true: step-1 text says hidden + untouchable while running, up to 4 s); diagnostic `SkillTree.RIFT_LONG_TEXT_MISSES` (expected 0).
- TrooMovesServer 1.17 (MDA-653 / MDA-654, script attributes): `TrooRiftLongEnabled` (true; false = riftLen 250 when the part gives no length), `TrooMoves_riftLenLong` (333), `TrooRiftHideEnabled` (true, read at each event; false = 1.16), `TrooMoves_riftHideDelay` (0.15 s), `TrooMoves_riftHidePlaceMax` (4 s, the placing cap while hidden), `TrooMovesRiftHiddenEnabled` (true: mayHarm skips rift-hidden targets). Character stamps: `TrooRiftHiddenUntil` (server time; the hidden window), `TrooRiftHideAt` (last, its start), `TrooRiftBlockTag` / `TrooRiftBlockAt` (a debuff tag set back). Diagnostics (script): `TrooRiftHides`, `TrooRiftBlocks`, `TrooRiftHideCancelCosts`, `TrooRiftHiddenGroup` ("ready" / "failed" / "off"). Collision group `TrooRiftHidden`.
- AimLockShare 1.2 / AimLock 1.2 (MDA-655): script + shared folder attribute `AimLockRiftHiddenEnabled` (true: hidden(m) true while `TrooRiftHiddenUntil` is ahead; false = 1.1).
- Rift-hidden target skips (MDA-655, script attributes, default true, read per check; false = the previous version): `TetherRiftHiddenEnabled` (TetherServer 1.8), `TenoMovesRiftHiddenEnabled` (1.26), `TheriMovesRiftHiddenEnabled` (1.16), `MicroMissileRiftHiddenEnabled` (1.1), `HerreraMissileRiftHiddenEnabled` (1.3), `TrooSlotRiftHiddenEnabled` (1.5), `ScreechRiftHiddenEnabled` (1.19), `TrooAttackRiftHiddenEnabled` (1.15), `DiloAttackRiftHiddenEnabled` (1.18), `DiloMovesRiftHiddenEnabled` (1.22), `HerreraMovesRiftHiddenEnabled` (1.17), `TenoAttackRiftHiddenEnabled` (1.16), `TheriAttackRiftHiddenEnabled` (1.10), `InkRiftHiddenEnabled` (1.12), `MineRiftHiddenEnabled` (1.16), `TheriSpinRiftHiddenEnabled` (1.5), `TenoStatsRiftHiddenEnabled` (1.5), `PounceRiftHiddenEnabled` (1.22), `HookRiftHiddenEnabled` (1.16), `SlashRiftHiddenEnabled` (1.14), `HeadbuttRiftHiddenEnabled` (1.24), `BotRiftHiddenEnabled` (BotServer 1.31); PracticeServer `PracticeRiftHiddenEnabled` (nil = true; PracticeBrain2 2.7).
- TrooRiftHideFX 1.0 (MDA-656, StarterPlayerScripts, script attributes, read every frame): `TrooRiftHideFXEnabled` (true), `TrooRiftHideFXCollideEnabled` (true: your hidden dino's parts in group TrooRiftHidden). Diagnostics (your character): `TrooRiftHideFXVersion`, `TrooRiftHideFXShown`, `TrooRiftHideFXSelf`, `TrooRiftHideFXSeen`.
- TrooPartsFX 1.8 `TrooPartsFX_riftHiddenEnabled` (script, true); TrailFX 1.2 `TrailFXRiftHiddenEnabled` (script, true); HeadbuttShove 1.2 `HeadbuttShoveRiftHiddenEnabled` and HookPull 1.1 `HookPullRiftHiddenEnabled` (character, nil = true; state "riftHidden").
- TrooPose 1.8 (MDA-657, model attributes, read each frame / at each stamp): `TrooPoseReworkEnabled` (nil = true; false = 1.7 tracks), `TrooPoseRework_<part>Enabled` for mender / lantern / sap / shed / portal / bloom / burst / dome / sleep / sentry (nil = true; false = that part's 1.7 track). New `TrooPoseState` values: mender_r, lantern_r, sap_r, shed_r, portal_r1, portal_r2, burst_r, dome_r, sleep_r, sentry_r (the Bloom Tank bowl shows as "throw"). Test keys `TrooPoseTestKey` = any RW_ key.
- TrooReworkFX 1.0 (MDA-658 / 659 / 660, StarterPlayerScripts, script attributes, default true, read at each event / every frame): `TrooReworkFXEnabled`, `TrooReworkFXLanternEnabled`, `TrooReworkFXSapEnabled`, `TrooReworkFXPortalEnabled`, `TrooReworkFXBurstEnabled`, `TrooReworkFXSleepEnabled`, `TrooReworkFXSentryEnabled`, `TrooReworkFXBloomEnabled`; lights `TrooReworkFXLightCapEnabled` (true) + `TrooReworkFXLightMax` (1.5, every PointLight's Brightness cap). LocalPlayer: `TrooReworkFXVersion`, `TrooReworkFXEvents`, `TrooReworkFXLast` ("<part>:<event>"), `TrooReworkFXOwns_<lantern|sap|portal|burst|sleep|sentry|bloom>` (true while that part is switched on here; the old scripts skip their conflicting look while it is true).
- Old-look skips (script attributes, default true, read at each event; false = the previous version): TrooPartsFX 1.9 `TrooPartsFX_reworkSkipEnabled` (lantern landing + zap looks, sap splat + wall look, rift rings / trail / line), TrooSlotFX 1.2 `TrooSlotFX_reworkSkipEnabled` (burst landing, sleep darts, sentry shot bolts, bloom pulse rings), TrooFX 1.4 `TrooFXReworkSkipEnabled` (a Bloom Tank troodon's splat + zone).
- TrooMovesServer 1.18 (MDA-652, script attribute, read at start): `TrooRiftHideCap55Enabled` (true: `TrooMoves_riftHidePlaceMax` defaults to 5.5 s; false = 4 s as 1.17). SkillTree 2.5: `SkillTree.TROO_RIFT_HIDE_55` (true), `SkillTree.RIFT_HIDE_55_MISSES` (expected 0).
- TenoMovesServer 1.27 (Teno fix pass, script attributes, default true, read per event): `TenoMovesShieldAllEnabled` (Shield Armor blocks everything; false = 1.26), `TenoMovesKnockEnabled` + `TenoMoves_knockDist` (15; Fault Line / Saw Claw knockback, Drill toss distance; false = no knockback, toss 2). Character stamps: `TenoShieldUntil` (server time, the Shield Armor window), `TenoShieldBlockTag` (last tag set back), `TenoFaultHitName` / `TenoSawHitName`. Diagnostics (script): `TenoMovesShieldRefunds`, `TenoMovesShieldTagBlocks`, `TenoMovesShieldShakes`, `TenoMovesKnocks`.
- SkillTree 2.6 (module flags): `SkillTree.TENO_FIX_1211` (true: `SkillTree.TENO_FIX_MAP` faultLength 40 -> 80, sawRange 50 -> 100, drillRadius 10 -> 50, mudCooldown 20 -> 30, Teno only; texts `SkillTree.TENO_FIX_TEXTS`); diagnostic `SkillTree.TENO_FIX_MISSES` (expected 0).
- TenoMovesFX 1.13 (script attributes, default true): `TenoMovesFXHitMarkEnabled` (white flash + HIT tag on hit targets, purple BLOCKED tag on TenoMudBlockAt), `TenoMovesFXDrillNoBitEnabled` (drill bit parts hidden), `TenoMovesFXShieldUnderHideEnabled` (shield plates hidden while TenoDrillUnder).
- TenoPoseFix 1.2 (script attribute, default true): `TenoDrillClipEnabled` (owner's CanCollide hitboxes off while burrowing); diagnostic `TenoDrillClipActive`.
- Teno shield skips (default true; false = the previous version): HookServer 1.17 `HookTenoShieldEnabled`, TetherServer 1.9 `TetherTenoShieldEnabled` (script); HeadbuttShove 1.3 `HeadbuttShoveTenoShieldEnabled` (HeadbuttShoveState "shielded"), StunClient 1.6 `StunTenoShieldEnabled`.
- Troodon new parts v1.0 (Orbit Pods oorbit + Swap Pod oswap, MDA-663..670). SkillTree 2.7: `SkillTree.TROO_NEW_PARTS` (true; false = 2.6), `SkillTree.TROO_NEW_PARTS_TEXTS`. SkillEffects 1.68 (script, read per apply): `SkillEffectsTrooNewPartsEnabled`; character rows `TrooPartOrbit{Enabled,Pods,Radius,Time,Damage,Knock,SlowMul,SlowTime,Close,Fling,Cooldown}`, `TrooPartSwap{Enabled,Range,Speed,Daze,Squad,Cooldown}` (bought AND slotted).
- TrooSlotServer 1.6 (script): `TrooSlotNewPartsEnabled` (read at start; false = 1.5), `TrooSlot_oorbitEnabled`, `TrooSlot_oswapEnabled` (read per press); tunables `TrooSlot_orbitWindup` (0.32), `TrooSlot_orbitOut` (0.24), `TrooSlot_orbitTurn` (1.6), `TrooSlot_orbitPodR` (1.2), `TrooSlot_orbitVert` (8), `TrooSlot_orbitRepop` (0.35), `TrooSlot_orbitFlingTime` (0.3), `TrooSlot_swapWindup` (0.34), `TrooSlot_swapDelay` (0.1). Character stamps: `TrooOrbitAt`, `TrooOrbitDepAt`, `TrooOrbitUntil`, `TrooOrbitPods`, `TrooOrbitRadius`, `TrooOrbitTurn`, `TrooOrbitAlive`, `TrooOrbitPopIdx` / `PopPos` / `PopTarget` / `PopAt`, `TrooOrbitFling<k>To` / `Fling<k>Target`, `TrooOrbitFlingPods`, `TrooOrbitFlingAt`; target `TrooOrbitHitKind` / `HitBy` / `HitAt`; `TrooSwapAt`, `TrooSwapFrom` / `To` / `Flight` / `Target` / `FireAt`, `TrooSwapHitAt`, `TrooSwapMeFrom` / `MeTo`, `TrooSwapDoneAt`, `TrooPartSwapResult`; target `TrooSwappedAt`, `TrooSwapBlockedAt`. Diagnostics (script): `TrooSlotOrbits`, `TrooSlotOrbitPops`, `TrooSlotOrbitBlocked`, `TrooSlotOrbitShakes`, `TrooSlotOrbitFlings`, `TrooSlotSwaps`, `TrooSlotSwapMisses`, `TrooSlotSwapBlocked`.
- Looks: TrooKitLooksV2 1.1 module attribute `TrooKitV2NewRowsEnabled` (rows from TrooNewPartLooks 1.0); diagnostic `M.NewRowsVersion`. TrooKitV2Server 1.1 (script): `TrooKitV2NewPartsEnabled` (read at start), `TrooKitV2OorbitEnabled`, `TrooKitV2OswapEnabled`; character `KitV2_oorbit` / `KitV2_oswap` ("on" / "off" / "noModule" / "fail"). TrooPartsServer 1.3 (script): `TrooPartsNewPartsEnabled` (read at start), `TrooParts_oorbitEnabled`, `TrooParts_oswapEnabled`.
- Client: MechaButtons 1.59 `MechaButtonsTrooNewPartsEnabled`, AbilityBar 1.49 `AbilityBarTrooNewPartsEnabled` (script, read at start); TrooPose 1.9 `TrooPoseNewPartsEnabled` (model attribute / Defaults, read at each stamp). TrooNewPartsFX 1.0 (StarterPlayerScripts, script attributes, default true, read at each event / frame): `TrooNewPartsFXEnabled`, `TrooNewPartsFXOrbitEnabled`, `TrooNewPartsFXSwapEnabled`, `TrooNewPartsFXHitMarksEnabled`, `TrooNewPartsFXLightMax` (1.2); LocalPlayer `TrooNewPartsFXVersion`, `TrooNewPartsFXEvents`, `TrooNewPartsFXLast` ("<part>:<event>").
- Bots / cards / clips / hub / sounds: PracticeKit 1.10 `M.TROO_NEW` (module flag); HubLockRules 1.3 `ATTACK_PARTS.oorbit` (no switch); Tutorial 1.18 `TutTrooNewCardsEnabled` (script, read at start); LabClipRecipes 1.4 `R.TROO_NEW` (module flag); GameSounds 1.27 `GameSoundsTrooNewPartsEnabled` (script, read when a dino is first seen) + `GameSoundsTrooOrbitSpinAt` (0.12).
- HubLockRules 1.4: `ATTACK_PARTS.oswap` (Swap Pod padlocked on the islet; no switch).
- Orbit Pods hook break (MDA-663): TrooSlotServer 1.7 `TrooSlotOrbitHoldBreakEnabled` (script, default true, read every frame), diagnostic `TrooSlotOrbitHoldBreaks`; Troodon stamps `HoldBreakBy`, `HoldBreakReason` ("orbitpods"), `HoldBreakAt`. HookServer 1.18 `HookHoldBreakEnabled` (read at each contact), `HookHoldBreaks`, Pachy `HookBrokenAt`. TheriMovesServer 1.17 `TheriMovesHoldBreakEnabled`, `TheriMovesReelBreaks`, Theri `TheriReelBrokenAt`, TheriReelResult "released". HookPull 1.2 `HookPullBreakEnabled` (character, read every frame), diagnostic `HookPullCut`.
- Micro Missiles aim (2026-12-15): MicroMissileServer 1.2 `MicroAimLockEnabled` (script, default true, read per volley), character diagnostic `MicroAimLock`; AimLockHUD 1.6 `AimLockHUDMicroEnabled` (script, default true, read at start).

## Island pickups (PickupServer 1.0 / PickupToast 1.0 / SprintTest 1.28)
| Attribute | On | Meaning |
|---|---|---|
| PickupsEnabled | PickupServer script | false = every pickup hidden, nothing taken |
| PickupServerVersion / PickupServerState / PickupSpots / PickupTakes | PickupServer script | Diagnostics |
| PickupKind / PickupBuff / PickupIndex | DinoIsland.Pickups.PickupOrb | Spot kind (peak / mesa / swamp / lookout), buff (heal / speed / shield) |
| PickupSpeedUntil / PickupSpeedMul | character | Speed pickup (server time, x1.3) |
| PickupShieldUntil | character | Pickup shield end (also written to EnergyShieldUntil) |
| PickupLastKind / PickupLastAmount / PickupLastSpot / PickupLastAt | character | Last take (PickupLastAt last) |
| PickupToastEnabled / PickupToastShown | PickupToast LocalScript | Toast switch / count |
| SprintTestPickupEnabled | SprintTest | false = 1.27 |
| SprintTestMudEnabled / SprintTestMudMul / MoveInMud | SprintTest / character | Swamp pool slow (1.27) |
