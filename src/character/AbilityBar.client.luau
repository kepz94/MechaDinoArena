-- AbilityBar v1.43 (Mecha Dino Arena) — PC ability bar: the 2 mecha loadout slots and this dino's own moves, each with
-- its cooldown. MDA-42, plan docs/plans/ABILITY_BAR_v1.0.md Task 1, mockup docs/mockups/ability_hud_options.html
-- option B "Ability bar" (Kepu 2026-10-29: "i like the ability bar on pc"; "the abilities bar should be different for
-- every dino"; Ram "Only when usable").
-- Who: non-touch devices only (UserInputService.TouchEnabled false). Touch keeps ArenaTouch / MechaButtons; no bar.
-- Display only: Frames and TextLabels, no buttons, so clicks go to the game (a left click still bites). Input stays in
--   MechaButtons (R / C), PounceTest (F), JumpTest (Space), BiteTest (left click), RamTest (E).
-- Layout: ScreenGui "AbilityBar" (DisplayOrder 5) in PlayerGui; holder AnchorPoint (0.5, 1) at (0.5, 0, 1, -24), one
--   centred row. Tile T = clamp(viewport width x 0.045, 56, 84) px, square, gap 8 px. Order: Slot_1 (R), Slot_2 (C),
--   divider (2 px x 0.8 T, white at 0.65, 12 px space each side), then the moves of SPECIES_MOVES[Species] (Raptor:
--   Pounce F, Leap Space; TRex: Bite LMB, Ram E). A species with no row gets every enabled move in the order Bite,
--   Pounce, Leap, Ram. A move whose Enabled attribute is false has no tile; Ram's tile exists only while usable
--   (RamLatchGate ~= "closed", or RamTestState is not "ready" / "off").
-- Tile: rounded square (corner 22%), panel rgb(20, 20, 26) at 0.3; stroke 2.5 px: slots Engineer orange
--   rgb(255, 155, 46) (empty slot white at 0.5), moves white, Bite attack red rgb(240, 90, 79); key hint top left; name
--   centred (FredokaOne); Thrusters charge pips top right; cooldown fill (black at 0.38) rising from the bottom
--   (height = remaining / total); seconds bottom ("2.4s", rgb(255, 217, 168)).
-- Tile states (first match wins; "now" = workspace:GetServerTimeNow(), the clock of the stamps):
--   slot:     "empty"   SkillSlot<n> nil or ""                         "+", white stroke at 0.5
--             "off"     thrusters, DashEnabled ~= true                  dimmed 0.5
--             "active"  thrusters, MechaDashLocal == "dashing"          stroke 4 px white
--             "cooling" thrusters, DashChargesLeft == 0                 fill (DashNextChargeAt - now) / DashRecharge, dim 0.25
--             "ready"   thrusters, charges left >= 1 (fill + seconds to the next charge while not full); other ids: name
--   move:     "stunned" StunnedUntil > now                              sub-label "STUN", dimmed 0.25
--             "active"  Pounce windup / lunge / latched, Leap crouch / air, Ram windup / charge / recoil (TestState)
--             "cooling" now < <Move>PredictedAt + <Move>Cooldown         fill + seconds
--             "ready"   otherwise
-- Bar state (character AbilityBarState): "off" (script attribute AbilityBarEnabled == false), "touch", "on".
-- Diagnostics (character attributes, this client, set on change): AbilityBarVersion, AbilityBarState, AbilityBarTiles
--   ("R:DASH,C:+,F:POUNCE,Space:LEAP"), AbilityBar_<Tile> (state above; Tile = Slot_1 / Slot_2 / Pounce / Leap / Bite /
--   Ram; a Ram without a tile = "hidden").
-- v1.1 (Kepu 2026-10-29: the bar showed faintly through the SKILLS screen's see-through loadout strip -> "yes hide"):
--   the bar is hidden while the character attribute SkillScreenOpen (SkillScreen 1.0+) is true; AbilityBarState
--   "skills" then. Script attribute AbilityBarHideOnSkills (default true; false = 1.0 behaviour).
-- v1.2 (4 slots + Cloak, MDA-53, plans docs/plans/LOADOUT4_v1.0.md Task 3 + docs/plans/CLOAK_v1.0.md Task 5): 4 slot tiles
--   in the order Slot_1 (R), Slot_3 (T), Slot_2 (C), Slot_4 (V) (SLOT_ORDER; keys = MechaButtons 1.4), then the divider
--   and the moves as 1.1. A Cloak Field slot (CloakServer 1.0) has its own states, first match wins:
--     "off"     CloakEnabled ~= true                         dimmed 0.5
--     "active"  CloakedUntil > now                           stroke 4 px white, seconds left of the cloak
--     "cooling" now < CloakReadyAt                           fill (CloakReadyAt - now) / CloakCooldown, seconds, dim 0.25
--     "ready"   otherwise
--   Other tile rules as 1.1. Diagnostics AbilityBar_Slot_3 / _Slot_4; AbilityBarTiles lists all 4 slots
--   ("R:DASH,T:CLOAK FIELD,C:+,V:+,F:POUNCE,Space:LEAP").
-- v1.4 (raptor parts batch 2, MDA-75): TIMED_PARTS += scent ("Scent") and screech ("Screech"; no Until, so it is only
--   ready / cooling). Tile names from the slot part as before.
-- v1.5 (raptor traps, MDA-80): TIMED_PARTS += traps ("Mine"; no Until: ready / cooling).
-- v1.3 (raptor parts batch 1, MDA-65, plan docs/plans/RAPTOR_PARTS_B1_v1.0.md Task 8): Adrenaline Injector and Energy
--   Shield slots (AdrenalineServer 1.0 / EnergyShieldServer 1.0) use the Cloak tile's states with their own attributes
--   (TIMED_PARTS: <Prefix>Enabled, <Prefix>Until, <Prefix>ReadyAt, <Prefix>Cooldown; prefixes "Adrenaline" /
--   "EnergyShield"): off (dimmed 0.5) / active (seconds left) / cooling (fill + seconds, dim 0.25) / ready. Titles come
--   from the path names as before ("ADRENALINE INJECTOR", "ENERGY SHIELD").
-- v1.6 (Kepu 2026-10-30: "can you rename the pounce button to attack and always assign it to left click on pc. it will be called attack for all dinos because my testers were confused what pounce meant last night"): with script attribute AbilityBarAttackEnabled (default true, read at start)
--   the BITE and POUNCE tiles both read "ATTACK" and the Pounce tile's key hint is "LMB" (PounceTest 1.5 binds the left
--   mouse button). false = 1.5 names and keys.
-- v1.7 (pachy headbutt, MDA-120, plan docs/plans/PACHY_PLAYABLE_v1.0.md Task 9, mockup docs/mockups/pachy_charge_options.html
--   option A "Pips", Kepu 2026-10-30 "1.A"): with script attribute AbilityBarHeadbuttEnabled (default true, read at
--   start) the pachy's row is Headbutt (key "LMB", name "ATTACK", yellow stroke rgb(255, 200, 50)) then Leap
--   (SPECIES_MOVES.Pachy). The Headbutt tile has one pip per charge, centred at the bottom (12 px circles at T = 92,
--   scaled with the tile; yellow 2 px ring; filled = ready; the charge refilling next fills from the bottom with its
--   refill progress). Charges come from the server: HeadbuttChargesNow / HeadbuttChargesMax / HeadbuttRefillStart /
--   HeadbuttRefillAt (HeadbuttServer 1.0). Headbutt tile states (first match wins): "stunned" (STUN, dim 0.25) /
--   "active" (HeadbuttLocalState windup / charge: stroke 4 px yellow) / "empty" (0 charges: dim 0.45, white fill at
--   0.89 rising with the refill progress) / "ready". A red "SLOWED" pill sits above the tile while HeadbuttSelfSlowUntil
--   or HeadbuttSlowUntil is in the future. false = 1.6 (the pachy gets the fallback order, no Headbutt tile).
--   Diagnostics: AbilityBar_Headbutt (state), AbilityBarHeadbuttPips ("<ready>/<max>"), AbilityBarHeadbuttSlowed.
-- v1.8 (pachy Grappling Hook, MDA-122): TIMED_PARTS.hookarm = "Hook" -> a Grappling Hook slot tile uses the timed-part
--   states (off / cooling with HookReadyAt and HookCooldown / ready; no HookUntil, so never "active").
-- v1.9 (Kepu 2026-10-30: "mecha legs should take up an ability slot ... it's through the jump button"; SkillTree 1.23):
--   a slotted "mechalegs" tile ("MECHA LEGS") shows "Space" as its key (it fires through the jump, not the slot key)
--   and the leap's states: "off" (MechaLegsEnabled not true) / "active" (JumpTestState crouch / air) / "cooling"
--   (JumpPredictedAt + JumpCooldown, with the sweep and seconds) / "ready". Switch: script attribute
--   AbilityBarLegsEnabled (default true, read at start; false = the plain slot tile).
-- v1.13 (pachy Tether Spike, MDA-129): TIMED_PARTS.tether = "Tether" (no Until: cooling / ready from TetherEnabled /
--   TetherReadyAt / TetherCooldown). Switch: script attribute AbilityBarTetherEnabled (default true, read at start; false =
--   1.12).
-- v1.12 (pachy parts batch 3, MDA-126..128): TIMED_PARTS += servodash "ServoDash" and visor "Visor" (both with Until:
--   active / cooling / ready) and ink "Ink" (no Until: cooling / ready). Switch: script attribute AbilityBarBatch3Enabled
--   (default true, read at start; false = 1.11).
-- v1.11 (pachy Med-Station, MDA-125): TIMED_PARTS.medstation = "Med" -> a Med-Station slot tile shows "off" (MedEnabled not
--   true) / "cooling" (sweep + seconds to MedReadyAt, from MedCooldown) / "ready"; the pad's run time is not shown on the
--   tile (no MedUntil). Switch: script attribute AbilityBarMedEnabled (default true, read at start; false = 1.10).
-- v1.10 (pachy Blood Rush, MDA-124, mockup docs/mockups/pachy_sacrifice_options.html "C · Both"): Blood Rush state =
--   BloodRushEnabled, HeadbuttChargesNow 0, and "left" = how many more sacrifices can be made now: min(BloodRushMax -
--   HeadbuttSacrifices, the presses health allows while it stays above half of MaxHealth, each taking BloodRushCost x
--   max, never below 1). On the Headbutt tile at 0 charges with Blood Rush on: the charge pips hide and BloodRushMax red
--   hearts (♥, rgb(224, 40, 74); grey 0.6 when used up) take their place; with left > 0 the tile is painted "sacrifice"
--   (full colour, red 3 px stroke) and a red "-25% HP" tag (the cost in %) sits above the SLOWED pill. A slotted
--   "bloodrush" tile shows key "LMB" (it fires through ATTACK) and "ready" (left > 0) / "spent" (dim 0.25: Blood Rush on,
--   none left) / "waiting" (charges left: ready once they run out) / "off". Switch: script attribute AbilityBarBloodEnabled
--   (default true, read at start; false = 1.9). Diagnostics: AbilityBarBloodLeft.
-- v1.14 (Herrerasaurus kit, MDA-143, plan docs/plans/HERRERA_KIT_v1.0.md Task 11 — the plan named it 1.8, the bar was
--   already 1.13; mockup docs/mockups/herrera_kit_options.html bar "R, T, LMB SLASH (pips), Space HOP"): with script
--   attribute AbilityBarHerreraEnabled (default true, read at start) the Herrera's row (SPECIES_MOVES.Herrera) is
--   Slash (key "LMB", name "SLASH", yellow stroke) then Hop (key "Space", name "HOP"). The Slash tile has one pip per
--   charge (the Headbutt tile's pips: bottom centre, yellow ring, fill rising with the refill), from SlashChargesNow /
--   SlashChargesMax / SlashRefillStart / SlashRefillAt (SlashServer 1.2). Slash states (first match wins): "stunned"
--   (STUN, dim 0.25) / "active" (SlashLocalState "dash": stroke 4 px yellow) / "empty" (0 charges: dim 0.45, white fill
--   at 0.89 rising with the refill) / "ready". Hop states: "ready" while ClimbLocalState is climbing / clinging / top
--   (ClimbTest), else "ground" (dim 0.5). false = 1.13 (the Herrera gets the fallback order). Diagnostics:
--   AbilityBar_Slash / AbilityBar_Hop (state), AbilityBarSlashPips ("<ready>/<max>").
-- v1.15 (MDA-146, plan docs/plans/PHONE_LAYOUT_v1.0.md; Kepu 2026-10-31 "call it all jump"): the Leap tile and the
--   Herrera's Hop tile are named "JUMP" (key Space unchanged; tile ids / states unchanged). Switch: script attribute
--   AbilityBarJumpNameEnabled (default true, read at start; false = 1.14 names LEAP / HOP).
-- v1.16 (MDA-146, Kepu 2026-10-31 "Yes T. rex gets jump"): the T-Rex row is Bite, Leap (JUMP, Space), Ram, so the
--   JUMP tile sits right after the attack as on the raptor / pachy / Herrera; the tile follows JumpEnabled (TRexJump 1.0).
--   Switch: script attribute AbilityBarTRexJumpEnabled (default true, read at start; false = 1.15 row Bite, Ram).
-- v1.17 (MDA-147, plan docs/plans/HERRERA_JUMP_v1.0.md Task 6: the Herrera jumps on the ground too): the Herrera's JUMP
--   tile is "ready" on a tree (as 1.14) or when JumpEnabled and JumpTestState is "ready", "active" (white ring) while
--   JumpTestState is "crouch" / "air", else dim ("ground"). Switch: script attribute AbilityBarHerreraJumpEnabled (default
--   true, read at start; false = 1.16: lit only on a tree).
-- v1.18 (Herrera parts pass 2, MDA-151 / 152 / 155 / 156): TIMED_PARTS += quills "Quill", smoke "Smoke" (with SmokeUntil:
--   "active" while the cloud lasts), strobe "Strobe", breaker "Breaker". The Stun Breaker tile: "off" while BreakerEnabled
--   is not true, "cooling" during its cooldown, "ready" while stunned (StunnedUntil > now) or pinned (PinHeld), else
--   "waiting" (dim). Switch: script attribute AbilityBarHerreraPartsEnabled (default true, read at start; false = 1.17).
-- v1.20 (Tenontosaurus kit, MDA-172, plan docs/plans/TENO_KIT_v1.0.md Task 6): SPECIES_MOVES.Teno = TenoAttack (key "LMB",
--   name "ATTACK", yellow stroke; tap = scratch, hold = tail slam) then Leap (JUMP, Space). The ATTACK tile has one pip per
--   slam charge (the Slash tile's pips) from TenoSlamLeft / TenoSlamChargesMax / TenoSlamRefillStart / TenoSlamRefillAt
--   (TenoAttackServer 1.0). States (first match wins): "stunned" (STUN, dim 0.25) / "active" (TenoLocalState "hold" or
--   "slam": stroke 4 px yellow) / "ready" (also at 0 charges: a tap still scratches; the refilling pip shows the time).
--   Switch: script attribute AbilityBarTenoEnabled (default true, read at start; false = 1.19: no teno row, the fallback
--   order). Diagnostics: AbilityBar_TenoAttack (state), AbilityBarTenoPips ("<ready>/<max>").
-- v1.21 (tail slam rework, plan docs/plans/TENO_SLAM_REWORK_v1.0.md; Buck Off star = a 4th slam charge): the teno ATTACK
--   tile's pip row gets a 4th pip (a copy of its 3rd, made the first time TenoSlamChargesMax is 4); the pip count clamps to
--   1..4 (was 1..3). Switch: script attribute AbilityBarTeno4thPip (default true, read each frame; false = 1.20).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- v1.22 (Kepu 2026-11-02 16:43: Hydraulic Leap fires through JUMP like Mecha Legs; SkillEffects 1.37): a slotted "tleap"
--   tile shows "Space" as its key (like Mecha Legs; its cooldown comes from TenoLeapReadyAt, mirrored from the jump's
--   charges by TenoMovesServer 1.4). Switch: script attribute AbilityBarTenoJumpEnabled (default true, read at start;
--   false = 1.21).
-- v1.23 (Therizinosaurus kit, MDA-202, plan docs/plans/THERIZINO_KIT_v1.0.md Task 5): SPECIES_MOVES.Therizino =
--   TheriAttack (key "LMB", ATTACK, yellow; 3 pips = the combo step: filled up to TheriLocalStep while the chain is open
--   (TheriLocalAt + TheriChainWindow; after the finisher all 3 while TheriFinisherRecover runs); "active" while a swing runs
--   (0.45 s after TheriLocalAt), "stunned" while stunned) and TheriLeap (key "Space", JUMP; pips = JumpCharges filled from
--   JumpChargesLeft, the refilling one from JumpChargeRefillAt over JumpCooldown; "active" while JumpTestState is crouch /
--   air; "empty" at 0). Switch: script attribute AbilityBarTheriEnabled (default true, read at start; false = 1.22: no
--   therizino row, the fallback order). Diagnostics: AbilityBarTheriStep, AbilityBarTheriLeapPips ("<left>/<max>").
-- v1.24 (Kepu 2026-11-03 16:49: "There's 3 bubbles for attack and they fill up instead of empty" -> mockup
--   docs/mockups/therizino_attack_tile_v0.1.html, picked "A" Hits left): the therizino ATTACK pips show the hits left in the
--   combo, like every other tile's charges: all full when ready, one empties per cut (right to left), refilled when the chain
--   ends or the finisher's pause is over. Pips = 3, or 4 when the Fourth Cut is bought (TheriFourthDamage > 0; a 4th pip is
--   copied from the 3rd the first time, as the teno's 1.21). From TheriLocalStep / TheriLocalAt with TheriAttackTest 1.2's
--   windows (TheriFlowWindow / TheriFlowRecover over TheriChainWindow 0.8 / TheriFinisherRecover 0.9 when > 0): step 1-2
--   within the chain window -> max - step; step 3 -> 1 while the Fourth Cut window is open (to TheriHitDelay3 + 0.8 s), else
--   0 during the finisher's pause; step 4 -> 0 for TheriFourthRecover (0.8 s; none with TheriFourthFast); otherwise max. Tile
--   states as 1.23. Switch: script attribute AbilityBarTheriHitsLeftEnabled (default true, read each frame; false = 1.23's
--   step count). Diagnostic: AbilityBarTheriHitsLeft ("<left>/<max>").
-- v1.25 (Kepu 2026-11-03 17:33 "Yes": the teno's JUMP shows its Hydraulic Leap charges like the therizino's; PC and touch
--   together, ArenaTouch 1.14): on a teno with JumpCharges >= 1 (Hydraulic Leap slotted on JUMP, SkillEffects 1.37) the JUMP
--   tile (MOVES.Leap) gets the therizino JUMP tile's pips (a pip row like the slash one, made the first time): JumpCharges
--   pips filled to JumpChargesLeft, the next filling over JumpCooldown from JumpChargeRefillAt; "active" while JumpTestState is
--   crouch / air, "empty" (dim, the refill as a fill) at 0, "stunned" as before. Without charges the tile is the 1.24 cooldown
--   tile (its pip row hidden). Switch: script attribute AbilityBarTenoJumpPipsEnabled (default true, read each frame; false =
--   1.24). Diagnostic: AbilityBarTenoLeapPips ("<left>/<max>").
-- v1.26 (Dilophosaurus kit, MDA-225, plan docs/plans/DILO_KIT_v1.0.md Task 5; PC and touch together, ArenaTouch 1.15):
--   SPECIES_MOVES.Dilo = DiloAttack (key "LMB", ATTACK, yellow; press = bite, hold then release = spit dart, DiloAttackTest
--   1.0) and the usual JUMP tile (MOVES.Leap: JumpCooldown 0.5, no charges, like the raptor). DiloAttack: 1 pip = the dart
--   (full when ready, filling over DiloDartCooldown after DiloLocalDartAt); while held (DiloLocalState "coil" / "armed") the
--   tile is "active" and its fill rises with the hold (DiloHoldStart over DiloHoldTime; "SPIT" under the name once armed);
--   "active" for a bite / spit, "stunned" while stunned, else "ready". Switch: script attribute AbilityBarDiloEnabled (default
--   true, read at start; false = no dilo row, the fallback order). Diagnostics: AbilityBarDiloHold (0..1), AbilityBarDiloDart.
-- v1.27 (MDA-238, plan docs/plans/DILO_STATS_v1.0.md Task 4; PC and touch together with ArenaTouch 1.16): Cold Blood star. The
--   DiloAttack dart pip is full while the character's DiloDartReadyAt (DiloAttackTest 1.1) is newer than DiloLocalDartAt (the
--   dart was recharged at once). Switch: script attribute AbilityBarDiloResetEnabled (default true, read each frame; false =
--   1.26).
-- v1.28 (therizino parts build 1, MDA-245, plan docs/plans/THERIZINO_PARTS_v1.0.md Task 5; PC and touch together with
--   MechaButtons 1.29): TIMED_PARTS += zhook "TheriHook", zfeather "TheriFeather", zharvest "TheriField", zsnare "TheriSnare"
--   (the slot tiles show cooling / ready from <Prefix>ReadyAt / <Prefix>Cooldown). Switch: script attribute
--   AbilityBarTheriPartsEnabled (default true, read at start; false = 1.27).
-- v1.29 (therizino parts build 2, MDA-248; with MechaButtons 1.30): TIMED_PARTS += zgrapple "TheriGrapple", zdeflect
--   "TheriDeflect", zclock "TheriClock". Same switch AbilityBarTheriPartsEnabled.
-- v1.30 (passive Overclock, Kepu 2026-11-04 Overclock-A "Steady ON", mockup docs/mockups/therizino_grapple_overclock_v0.1.html; plan docs/plans/THERIZINO_GRAPPLE_CLOCK_v1.0.md, MDA-258; TheriMovesServer 1.3): a slotted
--   "zclock" tile whose character has TheriClockPassive true shows ON: border speed yellow (#ffc21a, 3 px), sub "ON" in
--   yellow, no timer, no cooldown fill (diagnostic AbilityBar_Slot_<n> = "passive"). Switch: script attribute
--   AbilityBarTheriClockPassiveEnabled (default true, read each frame; false = 1.29: the timed tile).
local VERSION = "1.21"
VERSION = "1.22" -- v1.22 teno leap on JUMP
VERSION = "1.23" -- v1.23 therizino ATTACK + JUMP tiles
VERSION = "1.24" -- v1.24 therizino ATTACK pips = hits left
VERSION = "1.25" -- v1.25 teno JUMP charge pips
VERSION = "1.26" -- v1.26 dilo ATTACK + JUMP tiles
VERSION = "1.27" -- v1.27 dilo dart pip full after a Cold Blood reset
VERSION = "1.28" -- v1.28 therizino parts build 1 tiles
VERSION = "1.29" -- v1.29 therizino parts build 2 tiles
VERSION = "1.30" -- v1.30 passive Overclock tile (ON)
VERSION = "1.31" -- v1.31 SILENCED part tiles
VERSION = "1.32" -- v1.32 teno + dilo part countdowns
VERSION = "1.33" -- v1.33 troodon ATTACK + JUMP tiles
VERSION = "1.34" -- v1.34 troodon plain JUMP tile without charges
VERSION = "1.35" -- v1.35 troodon button part timers
VERSION = "1.36" -- v1.36 dilo spit only: the dart pip fills over DiloSpitGap
VERSION = "1.37" -- v1.37 TAIL GRAB tile lights up while a dino is in reach
VERSION = "1.38" -- v1.38 Portal Rift: PLACING + the rift recharge (MDA-375)
VERSION = "1.39" -- v1.39 troodon slot parts (MDA-382)
VERSION = "1.40" -- v1.40 dilo spit ammo pips
VERSION = "1.41" -- v1.41 Sap Wall charges (MDA-507)
VERSION = "1.42" -- v1.42 Sniper Scope tile (MDA-517)
VERSION = "1.43" -- v1.43 Cruise Missile tile (MDA-524)
VERSION = "1.44" -- v1.44 pre-match padlocks
VERSION = "1.45" -- v1.45 island spawn padlocks
VERSION = "1.46" -- v1.46 Micro Missiles tile
VERSION = "1.47" -- v1.47 Teno Fault Line + Saw Claw tiles
VERSION = "1.48" -- v1.48 Teno Drill Burrow tile
VERSION = "1.49" -- v1.49 Troodon Orbit Pods + Swap Pod tiles (MDA-669)
-- v1.48 (Teno Parts v2.0 build 2, MDA-634; TenoMovesServer 1.25): TIMED_PARTS.tdrill = "TenoDrill" (recharge fill from TenoDrillReadyAt,
--   set at the surface); UNTIL_ATTR.tdrill = "TenoDrillUnderUntil" (the tile reads active with the seconds left while underground). Switch: script attribute AbilityBarTenoDrillEnabled (default true, read at start; false = 1.47).
-- v1.47 (Teno Parts v2.0, MDA-636; TenoMovesServer 1.24): TIMED_PARTS.tfault = "TenoFault", TIMED_PARTS.tsaw = "TenoSaw" (recharge
--   fill + seconds from <Prefix>ReadyAt / <Prefix>Cooldown). Switch: script attribute AbilityBarTenoV2Enabled (default true, read at
--   start; false = 1.46).
-- v1.46 (Raptor Kit v1.0 pass 3): TIMED_PARTS.mmissile = "Micro" (recharge fill + seconds from MicroReadyAt / MicroCooldown).
--   Switch: script attribute AbilityBarMicroEnabled (default true, read at start; false = 1.45).
-- v1.45 (island spawn lock, plan docs/plans/SPAWN_LOCK_v1.0.md Task 3; Kepu 2026-11-26 "having attack buttons locked on spawn and up until the timer goes down",
--   picks "Island PROTECTED timer", "Attacks only"): while the character attribute HubSafe is true (islet + 3 s guard)
--   the attack move tiles (HubLockRules.ATTACK_MOVES; not LEAP / HOP / JUMP) and the slot tiles holding an ATTACK or
--   CONTROL part (HubLockRules.ATTACK_PARTS) show the padlock. The press itself is dropped by the attack / mecha scripts.
--   Same padlock as the Arena countdown. Switch: script attribute HubSafeAttackLockEnabled (default true, read per frame;
--   false = 1.44). Diagnostic: character attribute AbilityBarHubLocked (true while any tile shows it).
-- v1.44 (pre-match lock, MDA-530 + MDA-529, plan docs/plans/PREMATCH_LOCK_PAN_v1.0.md rules 3-4, mockup
--   docs/mockups/prematch_pan_lock_v0.1.html "A · Locked"; Kepu 2026-11-13 18:23 "all mecha abilities and actions should be
--   unplayable ... during the count down"): while the character's PrematchLockUntil (PracticeServer 1.12) is after the server
--   time every tile (slots and moves) gets a "PrematchLock" overlay: black at 0.45 over the whole button + a padlock (light grey rgb(201, 211, 223)
--   shackle ring + body with a dark keyhole) in the middle, 36% of the button; hidden again the frame the lock ends.
--   Switch: script attribute PrematchLockLookEnabled (default true, read per frame; false = no overlay).
-- v1.43 (MDA-524, plan docs/plans/HERRERA_CRUISE_MISSILE_v1.0.md Task 6; PC and touch together with MechaButtons 1.49):
--   TIMED_PARTS.cmissile = "Cruise" (recharge fill + seconds from CruiseReadyAt / CruiseCooldown). Switch: script attribute
--   AbilityBarCruiseEnabled (default true, read at start; false = 1.42).
-- v1.42 (MDA-517, plan docs/plans/DILO_SNIPER_SCOPE_v1.0.md Task 5; PC and touch together with MechaButtons 1.47): TIMED_PARTS.dscope
--   = "DiloPartScope" (recharge fill + seconds from DiloPartScopeReadyAt / DiloPartScopeCooldown, as the other dilo parts).
--   Switch: script attribute AbilityBarScopeEnabled (default true, read at start; false = 1.41).
-- v1.41 (MDA-507, plan docs/plans/TROODON_SAP_LANTERN_v1.0.md Task 3, mockup docs/mockups/troodon_lantern_sap_v0.1.html; PC and
--   touch together with MechaButtons 1.46; TrooMovesServer 1.12): the osapwall tile is a charge part like Spring Jets:
--   CHARGE_ATTR.osapwall = {TrooPartSapLeft, TrooPartSapCharges}: "left / max" in the sub text while a charge is left, the
--   cooling fill + seconds at 0 left. Switch: script attribute AbilityBarSapChargesEnabled (default true, read at start; false
--   = 1.40).
-- v1.40 (MDA-437, plan docs/plans/DILO_TROO_TUNE_v1.0.md Task 3, mockup docs/mockups/dilo_troodon_tune_v0.1.html; PC and touch
--   together with ArenaTouch 1.20): while script attribute AbilityBarDiloAmmoEnabled ~= false (default true, read each frame) and
--   DiloLocalSpitMag >= 1 (DiloAttackTest 1.4), the DiloAttack tile shows one pip per shot (the row grows to 5 the therizino
--   way): full up to DiloLocalSpitLeft; while DiloLocalSpitReloadAt is in the future all pips fill together over DiloSpitReload,
--   the tile paints "empty" (0.45, the troodon's 0-charge look) with "RELOAD" under the name. AbilityBarDiloDart adds "reloading".
-- v1.39 (troodon slot parts, plan docs/plans/TROODON_SLOTPARTS_v1.0.md T5, MDA-382; PC and touch together with MechaButtons 1.45):
--   TIMED_PARTS += oburst "TrooPartBurst", odome "TrooPartDome", osleep "TrooPartSleep", osentry "TrooPartSentry" (recharge fill
--   + seconds from <prefix>ReadyAt / <prefix>Cooldown); "active" while TrooDomeUntil (odome) / TrooSentryUntil (osentry) are
--   ahead. Switch: script attribute AbilityBarTrooSlotEnabled (default true, read at start; false = 1.38).
-- v1.38 (MDA-375, TrooMovesServer 1.10): the oportal tile reads "PLACING" (active look) while the troodon places a Portal Rift
--   (character TrooRiftPlacing true); a timed part's cooling fill uses <Prefix>RechargeUsed when the server set one (the rift's
--   45 s), else <Prefix>Cooldown. Switch: script attribute AbilityBarRiftEnabled (default true, read every frame; false = 1.37).
if script:GetAttribute("AbilityBarRiftEnabled") == nil then script:SetAttribute("AbilityBarRiftEnabled", true) end
-- v1.37 (Kepu 2026-11-09 after v589 "There's no indicator when a Dino is out of range" (Tail Grab) -> "Button lights up in range"; PC and touch together with MechaButtons
--   1.43): after each frame's update, the slot tile holding "tgrab" while its state is "ready": the character's
--   TenoGrabInRange (TenoMovesServer 1.18) true -> lit: stroke GRAB_GREEN rgb(110, 235, 130), Thickness 3.5; false ->
--   dimmed like "cooling" (panel 0.3 + 0.5 x 0.7, texts 0.5). Other states and TenoGrabInRange nil: 1.36's look. Switch:
--   script attribute AbilityBarGrabHintEnabled (default true, read each frame; false = 1.36). Diagnostic: character
--   AbilityBarGrabHint ("lit" / "dim" / "off").
-- v1.36 (MDA-360; Kepu 2026-11-09 dilo spit only, tap to spit; PC and touch together with ArenaTouch 1.19 / DiloAttackTest 1.3):
--   on a character with DiloSpitOnly true the DiloAttack tile's dart pip fills over DiloSpitGap (0.35; Quick Draw 0.26 / 0.19 /
--   0.14) after DiloLocalDartAt instead of DiloDartCooldown; no hold (no fill / "SPIT" text), "active" while a spit shows.
--   Switch: script attribute AbilityBarDiloSpitEnabled (default true, read each frame; false = 1.35).
-- v1.32 (MDA-322, plan docs/plans/COOLDOWN_DISPLAY_v1.0.md Task 1; Kepu 2026-11-06 "I need all cool downs to be [shown] on
--   screen"): the 6 teno slot parts (tgrab / tmortar / tstomp / tbellow / tchallenge / tmud), the teno Hydraulic Leap slot
--   tile (tleap) and the 7 dilo parts (dgatling / dmortar / dhiss / dspine / dpump / djets / dover) join TIMED_PARTS, so their
--   tiles show the existing cooling fill + seconds (they fell through to "ready" before). Active windows: TenoMudUntil,
--   TenoLeapUntil, DiloOverdriveUntil (Venom Overdrive), DiloImmuneUntil (Antivenom Pump star). Charge parts (djets:
--   DiloPartJetsLeft / DiloPartJetsCharges; tleap: TenoLeapChargesLeft / TenoLeapCharges): "left / max" in the sub text
--   while charges remain (their ReadyAt only moves when the last charge is spent), fill + seconds at 0 left. SILENCED still
--   wins. Switch: script attribute AbilityBarTenoDiloTimersEnabled (default true, read at start; false = 1.31).
-- v1.31 (dilo parts build 2, MDA-321, plan docs/plans/DILO_PARTS_v1.0.md Task 8; red-team 1 "Buttons + dilo server"; PC and
--   touch together with MechaButtons 1.36): while the character's SilencedUntil (Sonic Hiss, DiloMovesServer 1.1) is in the
--   future every slot tile with a part is painted "silenced": dimmed (0.6), no fill, no seconds, sub label "SILENCED"
--   (diagnostic AbilityBar_Slot_<n> = "silenced"). Nothing else changes. Switch: script attribute AbilityBarSilenceEnabled
--   (default true, read each frame; false = 1.30).
-- v1.35 (troodon parts build 1, MDA-350, plan docs/plans/TROODON_PARTS_v1.0.md ticket 6, with MechaButtons 1.39): the 5
--   troodon button parts join TIMED_PARTS (omender "TrooPartMender", olantern "TrooPartLantern", osapwall "TrooPartSap", oshed
--   "TrooPartShed", oportal "TrooPartPortal"): recharge fill + seconds from <prefix>ReadyAt / <prefix>Cooldown; "active" while
--   UNTIL_ATTR is in the future (omender TrooMenderUntil, oshed TrooShedImmuneUntil, oportal TrooPortalUntil). Switch: script
--   attribute AbilityBarTrooPartsEnabled (default true, read at start; false = 1.34).
-- v1.33 (Troodon kit, MDA-334, plan docs/plans/TROODON_KIT_v1.0.md Task 5; PC and touch together with ArenaTouch 1.18):
--   SPECIES_MOVES.Troodon = TrooAttack (key "LMB", ATTACK, yellow; tap = Glow Pod Toss, TrooAttackTest 1.0) and TrooLeap
--   (key "Space", JUMP: the therizino JUMP tile's leap pips = JumpCharges filled to JumpChargesLeft, the next filling over
--   JumpCooldown from JumpChargeRefillAt; the Evade Hop's 2 charges). TrooAttack: the slash tile's charge pips = TrooPodCharges
--   filled to TrooLocalLeft (drains on the press), the next filling over TrooPodRefill up to TrooPodRefillAt; "active" while
--   TrooLocalState is "throw", "empty" at 0 charges (the slash tile's look), "stunned" while stunned, else "ready". Switch:
--   script attribute AbilityBarTrooEnabled (default true, read at start; false = no troodon row, the fallback order).
--   Diagnostic: AbilityBarTrooPips ("<left>/<max>").
-- v1.34 (Troodon Flap & Glide, MDA-342, plan docs/plans/TROODON_FLAP_GLIDE_v1.0.md Task 3: "hide the troodon JUMP pips (no
--   charges)"): a troodon with JumpCharges < 1 (TroodonModelData 1.3: the flaps have no charges) gets the plain JUMP tile
--   (MOVES.Leap: JumpCooldown 0.5, no pips, the raptor / dilo tile) instead of TrooLeap, whose leapPips showed 1 pip at
--   JumpCharges 0. JumpCharges >= 1 (the 1.1 Evade Hop) keeps TrooLeap. Switch: script attribute AbilityBarTrooPlainJumpEnabled
--   (default true, read at each row build; false = 1.33).
if script:GetAttribute("AbilityBarTheriClockPassiveEnabled") == nil then script:SetAttribute("AbilityBarTheriClockPassiveEnabled", true) end -- v1.30
local SPEED_YELLOW = Color3.fromRGB(255, 194, 26) -- v1.30
if script:GetAttribute("AbilityBarDiloResetEnabled") == nil then script:SetAttribute("AbilityBarDiloResetEnabled", true) end -- v1.27
if script:GetAttribute("AbilityBarDiloSpitEnabled") == nil then script:SetAttribute("AbilityBarDiloSpitEnabled", true) end -- v1.36
if script:GetAttribute("AbilityBarTenoJumpPipsEnabled") == nil then script:SetAttribute("AbilityBarTenoJumpPipsEnabled", true) end -- v1.25
if script:GetAttribute("AbilityBarTheriHitsLeftEnabled") == nil then script:SetAttribute("AbilityBarTheriHitsLeftEnabled", true) end -- v1.24
if script:GetAttribute("AbilityBarBloodEnabled") == nil then script:SetAttribute("AbilityBarBloodEnabled", true) end -- v1.10
local BLOOD_TILE = script:GetAttribute("AbilityBarBloodEnabled") ~= false
local BLOOD = Color3.fromRGB(224, 40, 74)
local function bloodLeft(char) -- v1.10: sacrifices possible right now (nil when Blood Rush is off)
	if char:GetAttribute("BloodRushEnabled") ~= true then return nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then return 0 end
	local max = math.max(1, hum.MaxHealth)
	local cap = (tonumber(char:GetAttribute("BloodRushMax")) or 2) - (tonumber(char:GetAttribute("HeadbuttSacrifices")) or 0)
	local cost = (tonumber(char:GetAttribute("BloodRushCost")) or 0.25) * max
	local h, n = hum.Health, 0
	while n < cap and h > max * 0.5 do h = math.max(1, h - cost); n += 1 end
	return n
end
if script:GetAttribute("AbilityBarLegsEnabled") == nil then script:SetAttribute("AbilityBarLegsEnabled", true) end -- v1.9
local LEGS_TILE = script:GetAttribute("AbilityBarLegsEnabled") ~= false
if script:GetAttribute("AbilityBarTenoJumpEnabled") == nil then script:SetAttribute("AbilityBarTenoJumpEnabled", true) end -- v1.22
local TENO_JUMP_TILE = script:GetAttribute("AbilityBarTenoJumpEnabled") ~= false
local char = script.Parent
local TIMED_PARTS = {adrenaline = "Adrenaline", shield = "EnergyShield"} -- v1.3: part id -> attribute prefix
TIMED_PARTS.scent, TIMED_PARTS.screech = "Scent", "Screech" -- v1.4: raptor parts batch 2
TIMED_PARTS.traps = "Mine" -- v1.5: Shock Mine
TIMED_PARTS.hookarm = "Hook" -- v1.8: pachy Grappling Hook (HookEnabled / HookReadyAt / HookCooldown; no HookUntil)
if script:GetAttribute("AbilityBarMedEnabled") == nil then script:SetAttribute("AbilityBarMedEnabled", true) end -- v1.11
if script:GetAttribute("AbilityBarMedEnabled") ~= false then TIMED_PARTS.medstation = "Med" end -- v1.11: pachy Med-Station (no MedUntil: ready / cooling)
if script:GetAttribute("AbilityBarBatch3Enabled") == nil then script:SetAttribute("AbilityBarBatch3Enabled", true) end -- v1.12
if script:GetAttribute("AbilityBarBatch3Enabled") ~= false then -- v1.12: pachy parts batch 3
	TIMED_PARTS.servodash, TIMED_PARTS.visor, TIMED_PARTS.ink = "ServoDash", "Visor", "Ink"
end
if script:GetAttribute("AbilityBarTetherEnabled") == nil then script:SetAttribute("AbilityBarTetherEnabled", true) end -- v1.13
if script:GetAttribute("AbilityBarTetherEnabled") ~= false then TIMED_PARTS.tether = "Tether" end -- v1.13
if script:GetAttribute("AbilityBarHerreraPartsEnabled") == nil then script:SetAttribute("AbilityBarHerreraPartsEnabled", true) end -- v1.18
local HPARTS_TILE = script:GetAttribute("AbilityBarHerreraPartsEnabled") ~= false
if HPARTS_TILE then -- v1.18: Herrera parts pass 2
	TIMED_PARTS.quills, TIMED_PARTS.smoke, TIMED_PARTS.strobe = "Quill", "Smoke", "Strobe"
end
-- v1.19 (Herrera parts pass 3, MDA-165 / 166 / 167): tiles for Razor Caltrops ("Caltrop"), Goo Blob Shooter ("Goo") and the
--   Herrera's Adrenaline Injector ("hadren" -> the shared "Adrenaline" attributes). Switch: script attribute
--   AbilityBarHerreraPass3Enabled (default true, read at start; false = 1.18).
if script:GetAttribute("AbilityBarHerreraPass3Enabled") == nil then script:SetAttribute("AbilityBarHerreraPass3Enabled", true) end
if script:GetAttribute("AbilityBarHerreraPass3Enabled") ~= false then
	TIMED_PARTS.caltrops, TIMED_PARTS.goo, TIMED_PARTS.hadren = "Caltrop", "Goo", "Adrenaline"
end
if script:GetAttribute("AbilityBarTheriPartsEnabled") == nil then script:SetAttribute("AbilityBarTheriPartsEnabled", true) end -- v1.28
if script:GetAttribute("AbilityBarTheriPartsEnabled") ~= false then
	TIMED_PARTS.zhook, TIMED_PARTS.zfeather, TIMED_PARTS.zharvest, TIMED_PARTS.zsnare = "TheriHook", "TheriFeather", "TheriField", "TheriSnare"
	TIMED_PARTS.zgrapple, TIMED_PARTS.zdeflect, TIMED_PARTS.zclock = "TheriGrapple", "TheriDeflect", "TheriClock" -- v1.29
end
if script:GetAttribute("AbilityBarTenoDiloTimersEnabled") == nil then script:SetAttribute("AbilityBarTenoDiloTimersEnabled", true) end -- v1.32
local UNTIL_ATTR, CHARGE_ATTR = {}, {} -- v1.32: part id -> its active-until attribute / {left, max} charge attributes
if script:GetAttribute("AbilityBarTenoDiloTimersEnabled") ~= false then
	TIMED_PARTS.tgrab, TIMED_PARTS.tmortar, TIMED_PARTS.tstomp = "TenoGrab", "TenoMortar", "TenoStomp"
	TIMED_PARTS.tbellow, TIMED_PARTS.tchallenge, TIMED_PARTS.tmud, TIMED_PARTS.tleap = "TenoBellow", "TenoChallenge", "TenoMud", "TenoLeap"
	TIMED_PARTS.dgatling, TIMED_PARTS.dmortar, TIMED_PARTS.dhiss = "DiloPartGatling", "DiloPartMortar", "DiloPartHiss"
	TIMED_PARTS.dspine, TIMED_PARTS.dpump, TIMED_PARTS.djets, TIMED_PARTS.dover = "DiloPartSpine", "DiloPartPump", "DiloPartJets", "DiloPartOver"
	UNTIL_ATTR.dover, UNTIL_ATTR.dpump = "DiloOverdriveUntil", "DiloImmuneUntil"
	CHARGE_ATTR.djets = {"DiloPartJetsLeft", "DiloPartJetsCharges"}
	CHARGE_ATTR.tleap = {"TenoLeapChargesLeft", "TenoLeapCharges"}
end
if script:GetAttribute("AbilityBarTrooPartsEnabled") == nil then script:SetAttribute("AbilityBarTrooPartsEnabled", true) end -- v1.35
if script:GetAttribute("AbilityBarTrooPartsEnabled") ~= false then -- v1.35: the troodon's 5 button parts
	TIMED_PARTS.omender, TIMED_PARTS.olantern, TIMED_PARTS.osapwall = "TrooPartMender", "TrooPartLantern", "TrooPartSap"
	TIMED_PARTS.oshed, TIMED_PARTS.oportal = "TrooPartShed", "TrooPartPortal"
	UNTIL_ATTR.omender, UNTIL_ATTR.oshed, UNTIL_ATTR.oportal = "TrooMenderUntil", "TrooShedImmuneUntil", "TrooPortalUntil"
end
if script:GetAttribute("AbilityBarSapChargesEnabled") == nil then script:SetAttribute("AbilityBarSapChargesEnabled", true) end -- v1.41
if script:GetAttribute("AbilityBarScopeEnabled") == nil then script:SetAttribute("AbilityBarScopeEnabled", true) end -- v1.42
if script:GetAttribute("AbilityBarScopeEnabled") ~= false then TIMED_PARTS.dscope = "DiloPartScope" end -- v1.42
if script:GetAttribute("AbilityBarCruiseEnabled") == nil then script:SetAttribute("AbilityBarCruiseEnabled", true) end -- v1.43
if script:GetAttribute("AbilityBarCruiseEnabled") ~= false then TIMED_PARTS.cmissile = "Cruise" end -- v1.43
if script:GetAttribute("AbilityBarMicroEnabled") ~= false then TIMED_PARTS.mmissile = "Micro" end -- v1.46
if script:GetAttribute("AbilityBarTenoV2Enabled") ~= false then TIMED_PARTS.tfault, TIMED_PARTS.tsaw = "TenoFault", "TenoSaw" end -- v1.47
if script:GetAttribute("AbilityBarTenoDrillEnabled") ~= false then TIMED_PARTS.tdrill, UNTIL_ATTR.tdrill = "TenoDrill", "TenoDrillUnderUntil" end -- v1.48
if script:GetAttribute("AbilityBarSapChargesEnabled") ~= false and script:GetAttribute("AbilityBarTrooPartsEnabled") ~= false then
	CHARGE_ATTR.osapwall = {"TrooPartSapLeft", "TrooPartSapCharges"} -- v1.41
end
if script:GetAttribute("AbilityBarTrooSlotEnabled") == nil then script:SetAttribute("AbilityBarTrooSlotEnabled", true) end -- v1.39
if script:GetAttribute("AbilityBarTrooSlotEnabled") ~= false then -- v1.39: the troodon slot parts
	TIMED_PARTS.oburst, TIMED_PARTS.odome, TIMED_PARTS.osleep, TIMED_PARTS.osentry = "TrooPartBurst", "TrooPartDome", "TrooPartSleep", "TrooPartSentry"
	UNTIL_ATTR.odome, UNTIL_ATTR.osentry = "TrooDomeUntil", "TrooSentryUntil"
end
-- v1.49 (Troodon new parts v1.0 Task 6, MDA-669, plan docs/plans/TROODON_NEW_PARTS_v1.0.md): TIMED_PARTS += oorbit "TrooPartOrbit",
--   oswap "TrooPartSwap" (recharge fill + seconds from <prefix>ReadyAt / <prefix>Cooldown); "active" while TrooOrbitUntil (oorbit) is
--   ahead (the pods circling). Switch: script attribute AbilityBarTrooNewPartsEnabled (default true, read at start; false = 1.48).
if script:GetAttribute("AbilityBarTrooNewPartsEnabled") == nil then script:SetAttribute("AbilityBarTrooNewPartsEnabled", true) end
if script:GetAttribute("AbilityBarTrooNewPartsEnabled") ~= false then
	TIMED_PARTS.oorbit, TIMED_PARTS.oswap = "TrooPartOrbit", "TrooPartSwap"
	UNTIL_ATTR.oorbit = "TrooOrbitUntil"
end
local player = Players:GetPlayerFromCharacter(char) or Players.LocalPlayer

local PANEL = Color3.fromRGB(20, 20, 26)
local ORANGE = Color3.fromRGB(255, 155, 46)
local RED = Color3.fromRGB(240, 90, 79)
local WHITE = Color3.new(1, 1, 1)
local SECS = Color3.fromRGB(255, 217, 168)
local KEY_GREY = Color3.fromRGB(154, 160, 173)
local GAP, DIV_SPACE, BOTTOM = 8, 12, 24

-- moves: enabled attribute, key hint, name, cooldown attribute (+ default), stamp attribute, test-state attribute and
-- the states that count as "active"
local MOVES = {
	Bite = {enabled = "BiteEnabled", enabledDefault = true, key = "LMB", name = "BITE", cd = "BiteCooldown", cdDefault = 0.8,
		stamp = "BitePredictedAt", color = RED},
	Pounce = {enabled = "PounceEnabled", enabledDefault = false, key = "F", name = "POUNCE", cd = "PounceCooldown",
		cdDefault = 3, stamp = "PouncePredictedAt", stateAttr = "PounceTestState",
		active = {windup = true, lunge = true, latched = true}},
	Leap = {enabled = "JumpEnabled", enabledDefault = false, key = "Space", name = "LEAP", cd = "JumpCooldown",
		cdDefault = 0.5, stamp = "JumpPredictedAt", stateAttr = "JumpTestState", active = {crouch = true, air = true}},
	Ram = {enabled = "RamEnabled", enabledDefault = false, key = "E", name = "RAM", cd = "RamCooldown", cdDefault = 6,
		stamp = "RamPredictedAt", stateAttr = "RamTestState", active = {windup = true, charge = true, recoil = true}},
}
if script:GetAttribute("AbilityBarAttackEnabled") == nil then script:SetAttribute("AbilityBarAttackEnabled", true) end -- v1.6
if script:GetAttribute("AbilityBarAttackEnabled") ~= false then -- v1.6: one name for every dino's main attack
	MOVES.Bite.name, MOVES.Pounce.name, MOVES.Pounce.key = "ATTACK", "ATTACK", "LMB"
end
local SPECIES_MOVES = {Raptor = {"Pounce", "Leap"}, TRex = {"Bite", "Ram"}}
local YELLOW = Color3.fromRGB(255, 200, 50) -- v1.7
if script:GetAttribute("AbilityBarHeadbuttEnabled") == nil then script:SetAttribute("AbilityBarHeadbuttEnabled", true) end -- v1.7
local HEADBUTT_ON = script:GetAttribute("AbilityBarHeadbuttEnabled") ~= false
if HEADBUTT_ON then -- v1.7: pachy headbutt tile (not in FALLBACK_ORDER, so other dinos never get it)
	MOVES.Headbutt = {enabled = "HeadbuttEnabled", enabledDefault = false, key = "LMB", name = "ATTACK", color = YELLOW,
		charges = true}
	SPECIES_MOVES.Pachy = {"Headbutt", "Leap"}
end
if script:GetAttribute("AbilityBarHerreraEnabled") == nil then script:SetAttribute("AbilityBarHerreraEnabled", true) end -- v1.14
if script:GetAttribute("AbilityBarHerreraEnabled") ~= false then -- v1.14: Herrera slash + hop (not in FALLBACK_ORDER)
	MOVES.Slash = {enabled = "SlashEnabled", enabledDefault = false, key = "LMB", name = "SLASH", color = YELLOW, slashPips = true}
	MOVES.Hop = {enabled = "ClimbEnabled", enabledDefault = false, key = "Space", name = "HOP", hop = true}
	SPECIES_MOVES.Herrera = {"Slash", "Hop"}
end
if script:GetAttribute("AbilityBarJumpNameEnabled") == nil then script:SetAttribute("AbilityBarJumpNameEnabled", true) end -- v1.15
if script:GetAttribute("AbilityBarJumpNameEnabled") ~= false then -- v1.15: one name for every dino's jump
	MOVES.Leap.name = "JUMP"
	if MOVES.Hop then MOVES.Hop.name = "JUMP" end
end
if script:GetAttribute("AbilityBarTRexJumpEnabled") == nil then script:SetAttribute("AbilityBarTRexJumpEnabled", true) end -- v1.16
if script:GetAttribute("AbilityBarTRexJumpEnabled") ~= false then -- v1.16: T-Rex JUMP tile after the attack
	SPECIES_MOVES.TRex = {"Bite", "Leap", "Ram"}
end
if script:GetAttribute("AbilityBarTenoEnabled") == nil then script:SetAttribute("AbilityBarTenoEnabled", true) end -- v1.20
if script:GetAttribute("AbilityBarTenoEnabled") ~= false then -- v1.20: teno ATTACK (not in FALLBACK_ORDER) + JUMP
	MOVES.TenoAttack = {enabled = "TenoAttackEnabled", enabledDefault = false, key = "LMB", name = "ATTACK", color = YELLOW,
		slashPips = true, tenoPips = true}
	SPECIES_MOVES.Teno = {"TenoAttack", "Leap"}
end
if script:GetAttribute("AbilityBarTheriEnabled") == nil then script:SetAttribute("AbilityBarTheriEnabled", true) end -- v1.23
if script:GetAttribute("AbilityBarTheriEnabled") ~= false then -- v1.23: therizino ATTACK (combo step) + JUMP (leap charges)
	MOVES.TheriAttack = {enabled = "TheriAttackEnabled", enabledDefault = false, key = "LMB", name = "ATTACK", color = YELLOW,
		slashPips = true, theriPips = true}
	MOVES.TheriLeap = {enabled = "JumpEnabled", enabledDefault = false, key = "Space", name = "JUMP", slashPips = true,
		leapPips = true}
	SPECIES_MOVES.Therizino = {"TheriAttack", "TheriLeap"}
end
if script:GetAttribute("AbilityBarDiloEnabled") == nil then script:SetAttribute("AbilityBarDiloEnabled", true) end -- v1.26
if script:GetAttribute("AbilityBarDiloEnabled") ~= false then -- v1.26: dilo ATTACK (bite + dart) + the usual JUMP
	MOVES.DiloAttack = {enabled = "DiloAttackEnabled", enabledDefault = false, key = "LMB", name = "ATTACK", color = YELLOW,
		slashPips = true, diloPips = true}
	SPECIES_MOVES.Dilo = {"DiloAttack", "Leap"}
end
if script:GetAttribute("AbilityBarTrooEnabled") == nil then script:SetAttribute("AbilityBarTrooEnabled", true) end -- v1.33
if script:GetAttribute("AbilityBarTrooEnabled") ~= false then -- v1.33: troodon ATTACK (pod charges) + JUMP (hop charges)
	MOVES.TrooAttack = {enabled = "TrooAttackEnabled", enabledDefault = false, key = "LMB", name = "ATTACK", color = YELLOW,
		slashPips = true, trooPips = true}
	MOVES.TrooLeap = {enabled = "JumpEnabled", enabledDefault = false, key = "Space", name = "JUMP", slashPips = true,
		leapPips = true}
	SPECIES_MOVES.Troodon = {"TrooAttack", "TrooLeap"}
end
local FALLBACK_ORDER = {"Bite", "Pounce", "Leap", "Ram"}
if script:GetAttribute("AbilityBarHerreraJumpEnabled") == nil then script:SetAttribute("AbilityBarHerreraJumpEnabled", true) end -- v1.17
local HERRERA_JUMP_TILE = script:GetAttribute("AbilityBarHerreraJumpEnabled") ~= false
local SLOT_KEYS = {"R", "C", "T", "V"} -- v1.2: + T / V (slots 3 / 4)
local SLOT_ORDER = {1, 3, 2, 4} -- v1.2: tile order R, T, C, V

if script:GetAttribute("AbilityBarEnabled") == nil then script:SetAttribute("AbilityBarEnabled", true) end
if script:GetAttribute("AbilityBarHideOnSkills") == nil then script:SetAttribute("AbilityBarHideOnSkills", true) end -- v1.1

local shown = {}
local function show(attr, value)
	if shown[attr] ~= value then
		shown[attr] = value
		char:SetAttribute(attr, value)
	end
end
show("AbilityBarVersion", VERSION)

if UserInputService.TouchEnabled then
	show("AbilityBarState", "touch")
	return
end

local shared = ReplicatedStorage:FindFirstChild("SkillShared")
local okST, ST = pcall(function() return require(shared:WaitForChild("SkillTree", 10)) end)

local pg = player:WaitForChild("PlayerGui")
local old = pg:FindFirstChild("AbilityBar")
if old then old:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name = "AbilityBar"
gui.ResetOnSpawn = true
gui.DisplayOrder = 5
local holder = Instance.new("Frame")
holder.Name = "Bar"
holder.AnchorPoint = Vector2.new(0.5, 1)
holder.Position = UDim2.new(0.5, 0, 1, -BOTTOM)
holder.BackgroundTransparency = 1
holder.Parent = gui
gui.Parent = pg

local function label(parent, name, text, pos, size, color, maxSize)
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.Position, l.Size = pos, size
	l.Font = Enum.Font.FredokaOne
	l.Text = text
	l.TextScaled = true
	l.TextColor3 = color
	l.ZIndex = 3
	l.Parent = parent
	local c = Instance.new("UITextSizeConstraint")
	c.MaxTextSize = maxSize
	c.Parent = l
	return l
end

-- one tile: {f, stroke, fill, name, key, secs, sub, pips}
local function makeTile(name, keyText, title, strokeColor, withPips)
	local f = Instance.new("Frame")
	f.Name = name
	f.BackgroundColor3 = PANEL
	f.BackgroundTransparency = 0.3
	f.BorderSizePixel = 0
	f.Parent = holder
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.22, 0)
	corner.Parent = f
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2.5
	stroke.Color = strokeColor
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = f
	local fill = Instance.new("Frame")
	fill.Name = "Cooldown"
	fill.AnchorPoint = Vector2.new(0, 1)
	fill.Position = UDim2.fromScale(0, 1)
	fill.Size = UDim2.fromScale(1, 0)
	fill.BackgroundColor3 = Color3.new(0, 0, 0)
	fill.BackgroundTransparency = 0.38
	fill.BorderSizePixel = 0
	fill.ZIndex = 2
	fill.Parent = f
	local fc = Instance.new("UICorner")
	fc.CornerRadius = UDim.new(0.22, 0)
	fc.Parent = fill
	local t = {f = f, stroke = stroke, fill = fill, strokeColor = strokeColor}
	t.key = label(f, "Key", keyText, UDim2.fromScale(0.08, 0.05), UDim2.fromScale(0.5, 0.2), KEY_GREY, 14)
	t.key.TextXAlignment = Enum.TextXAlignment.Left
	t.name = label(f, "Main", title, UDim2.fromScale(0.08, 0.36), UDim2.fromScale(0.84, 0.24), WHITE, 18)
	t.sub = label(f, "Sub", "", UDim2.fromScale(0.1, 0.6), UDim2.fromScale(0.8, 0.14), WHITE, 11)
	t.secs = label(f, "Secs", "", UDim2.fromScale(0.1, 0.76), UDim2.fromScale(0.8, 0.17), SECS, 14)
	if withPips then
		local pips = Instance.new("Frame")
		pips.Name = "Pips"
		pips.BackgroundTransparency = 1
		pips.AnchorPoint = Vector2.new(1, 0)
		pips.Position = UDim2.fromScale(0.92, 0.08)
		pips.Size = UDim2.fromScale(0.4, 0.1)
		pips.ZIndex = 3
		pips.Parent = f
		local list = Instance.new("UIListLayout")
		list.FillDirection = Enum.FillDirection.Horizontal
		list.HorizontalAlignment = Enum.HorizontalAlignment.Right
		list.Padding = UDim.new(0.08, 0)
		list.Parent = pips
		t.pips = {}
		for i = 1, 2 do
			local p = Instance.new("Frame")
			p.Name = "Pip_" .. i
			p.Size = UDim2.fromScale(1, 1)
			p.SizeConstraint = Enum.SizeConstraint.RelativeYY
			p.BorderSizePixel = 0
			p.ZIndex = 3
			p.Parent = pips
			local pc = Instance.new("UICorner")
			pc.CornerRadius = UDim.new(0.5, 0)
			pc.Parent = p
			t.pips[i] = p
		end
	end
	return t
end

local function slotId(n)
	local v = player:GetAttribute("SkillSlot" .. n)
	return (type(v) == "string" and v ~= "") and v or nil
end

local function enabled(m)
	local v = char:GetAttribute(m.enabled)
	if v == nil then v = m.enabledDefault end
	return v == true
end

local function ramUsable()
	local st = char:GetAttribute("RamTestState")
	return char:GetAttribute("RamLatchGate") ~= "closed" or (st ~= nil and st ~= "ready" and st ~= "off")
end

if script:GetAttribute("AbilityBarTrooPlainJumpEnabled") == nil then script:SetAttribute("AbilityBarTrooPlainJumpEnabled", true) end -- v1.34
local function moveList()
	local order = SPECIES_MOVES[char:GetAttribute("Species")] or FALLBACK_ORDER
	if order == SPECIES_MOVES.Troodon and script:GetAttribute("AbilityBarTrooPlainJumpEnabled") ~= false
		and (tonumber(char:GetAttribute("JumpCharges")) or 0) < 1 then -- v1.34: no charges -> the plain JUMP tile
		order = {"TrooAttack", "Leap"}
	end
	local list = {}
	for _, id in ipairs(order) do
		local m = MOVES[id]
		if m and enabled(m) and (id ~= "Ram" or ramUsable()) then table.insert(list, id) end
	end
	return list
end

local tiles = {}   -- ordered {id, kind ("slot" / "move"), t, n / move}
local divider
local signature = ""

local function tileSize()
	local cam = workspace.CurrentCamera
	local w = cam and cam.ViewportSize.X or 1280
	return math.clamp(math.floor(w * 0.045 + 0.5), 56, 84)
end

local function layout()
	local T = tileSize()
	local x = 0
	for i, e in ipairs(tiles) do
		if i == #SLOT_ORDER + 1 and divider then -- v1.2: after the 4 slot tiles (was 3)
			x += DIV_SPACE - GAP
			divider.Size = UDim2.fromOffset(2, math.floor(T * 0.8))
			divider.Position = UDim2.fromOffset(x, math.floor(T * 0.1))
			x += 2 + DIV_SPACE
		end
		e.t.f.Size = UDim2.fromOffset(T, T)
		e.t.f.Position = UDim2.fromOffset(x, 0)
		x += T + GAP
	end
	holder.Size = UDim2.fromOffset(math.max(0, x - GAP), T)
end

local function rebuild()
	local moves = moveList()
	local parts = {}
	for _, n in ipairs(SLOT_ORDER) do table.insert(parts, tostring(slotId(n) or "")) end -- v1.2: 4 slots
	local sig = table.concat(parts, ",") .. "|" .. table.concat(moves, ",")
	if sig == signature and #tiles > 0 then return end
	signature = sig
	for _, e in ipairs(tiles) do e.t.f:Destroy() end
	if divider then divider:Destroy() end
	tiles = {}
	local names = {}
	for _, n in ipairs(SLOT_ORDER) do -- v1.2: R, T, C, V (was 1, 2)
		local id = slotId(n)
		local title = not id and "+" or id == "thrusters" and "DASH"
			or string.upper(okST and ST.PATHS[id] and ST.PATHS[id].name or id)
		local key = (LEGS_TILE and id == "mechalegs") and "Space" or SLOT_KEYS[n] -- v1.9: Mecha Legs fires through the jump
		if BLOOD_TILE and id == "bloodrush" then key = "LMB" end -- v1.10: Blood Rush fires through ATTACK
		if TENO_JUMP_TILE and id == "tleap" then key = "Space" end -- v1.22: Hydraulic Leap fires through the jump
		local t = makeTile("Slot_" .. n, key, title, id and ORANGE or WHITE, id == "thrusters")
		if not id then t.stroke.Transparency = 0.5 end
		table.insert(tiles, {id = "Slot_" .. n, kind = "slot", n = n, part = id, t = t})
		table.insert(names, SLOT_KEYS[n] .. ":" .. title)
	end
	divider = nil
	if #moves > 0 then
		divider = Instance.new("Frame")
		divider.Name = "Divider"
		divider.BackgroundColor3 = WHITE
		divider.BackgroundTransparency = 0.65
		divider.BorderSizePixel = 0
		divider.Parent = holder
	end
	for _, id in ipairs(moves) do
		local m = MOVES[id]
		local t = makeTile(id, m.key, m.name, m.color or WHITE, false)
		if m.charges then -- v1.7: charge pips (bottom centre) + SLOWED pill
			local row = Instance.new("Frame")
			row.Name = "ChargePips"
			row.BackgroundTransparency = 1
			row.AnchorPoint = Vector2.new(0.5, 1)
			row.Position = UDim2.fromScale(0.5, 0.935)
			row.Size = UDim2.fromScale(0.9, 0.13)
			row.ZIndex = 4
			row.Parent = t.f
			local list = Instance.new("UIListLayout")
			list.FillDirection = Enum.FillDirection.Horizontal
			list.HorizontalAlignment = Enum.HorizontalAlignment.Center
			list.VerticalAlignment = Enum.VerticalAlignment.Center
			list.Padding = UDim.new(0.1, 0)
			list.Parent = row
			t.chargePips = {}
			for i = 1, 3 do
				local pip = Instance.new("Frame")
				pip.Name = "Charge_" .. i
				pip.Size = UDim2.fromScale(1, 1)
				pip.SizeConstraint = Enum.SizeConstraint.RelativeYY
				pip.BackgroundTransparency = 1
				pip.ClipsDescendants = true
				pip.ZIndex = 4
				pip.LayoutOrder = i
				pip.Parent = row
				local pc = Instance.new("UICorner")
				pc.CornerRadius = UDim.new(0.5, 0)
				pc.Parent = pip
				local ring = Instance.new("UIStroke")
				ring.Color = YELLOW
				ring.Thickness = 2
				ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				ring.Parent = pip
				local fillP = Instance.new("Frame")
				fillP.Name = "Fill"
				fillP.AnchorPoint = Vector2.new(0, 1)
				fillP.Position = UDim2.fromScale(0, 1)
				fillP.Size = UDim2.fromScale(1, 0)
				fillP.BackgroundColor3 = YELLOW
				fillP.BorderSizePixel = 0
				fillP.ZIndex = 4
				fillP.Parent = pip
				local fc2 = Instance.new("UICorner")
				fc2.CornerRadius = UDim.new(0.5, 0)
				fc2.Parent = fillP
				t.chargePips[i] = {f = pip, fill = fillP, ring = ring}
			end
			local slow = Instance.new("TextLabel")
			slow.Name = "Slowed"
			slow.AnchorPoint = Vector2.new(0.5, 1)
			slow.Position = UDim2.new(0.5, 0, 0, -6)
			slow.Size = UDim2.fromScale(1.05, 0.26)
			slow.BackgroundColor3 = RED
			slow.BorderSizePixel = 0
			slow.Font = Enum.Font.FredokaOne
			slow.Text = "SLOWED"
			slow.TextScaled = true
			slow.TextColor3 = WHITE
			slow.Visible = false
			slow.ZIndex = 5
			slow.Parent = t.f
			local sc = Instance.new("UICorner")
			sc.CornerRadius = UDim.new(0.5, 0)
			sc.Parent = slow
			local sp = Instance.new("UIPadding")
			sp.PaddingTop, sp.PaddingBottom = UDim.new(0.14, 0), UDim.new(0.14, 0)
			sp.Parent = slow
			t.slowed = slow
			if BLOOD_TILE then -- v1.10: Blood Rush hearts + cost tag
				local hearts = Instance.new("Frame")
				hearts.Name = "BloodHearts"
				hearts.BackgroundTransparency = 1
				hearts.AnchorPoint = Vector2.new(0.5, 1)
				hearts.Position = UDim2.fromScale(0.5, 0.96)
				hearts.Size = UDim2.fromScale(0.9, 0.2)
				hearts.ZIndex = 4
				hearts.Visible = false
				hearts.Parent = t.f
				local hl = Instance.new("UIListLayout")
				hl.FillDirection = Enum.FillDirection.Horizontal
				hl.HorizontalAlignment = Enum.HorizontalAlignment.Center
				hl.VerticalAlignment = Enum.VerticalAlignment.Center
				hl.Padding = UDim.new(0.06, 0)
				hl.Parent = hearts
				t.bloodHearts = {}
				for i = 1, 3 do
					local h = Instance.new("TextLabel")
					h.Name = "Heart_" .. i
					h.BackgroundTransparency = 1
					h.Size = UDim2.fromScale(1, 1)
					h.SizeConstraint = Enum.SizeConstraint.RelativeYY
					h.Font = Enum.Font.GothamBlack
					h.Text = "♥"
					h.TextScaled = true
					h.TextColor3 = BLOOD
					h.ZIndex = 4
					h.LayoutOrder = i
					h.Parent = hearts
					t.bloodHearts[i] = h
				end
				t.bloodRow = hearts
				local tagL = Instance.new("TextLabel")
				tagL.Name = "BloodTag"
				tagL.AnchorPoint = Vector2.new(0.5, 1)
				tagL.Position = UDim2.new(0.5, 0, -0.3, -8)
				tagL.Size = UDim2.fromScale(1.05, 0.24)
				tagL.BackgroundColor3 = BLOOD
				tagL.BorderSizePixel = 0
				tagL.Font = Enum.Font.FredokaOne
				tagL.Text = "-25% HP"
				tagL.TextScaled = true
				tagL.TextColor3 = WHITE
				tagL.Visible = false
				tagL.ZIndex = 5
				tagL.Parent = t.f
				local tc = Instance.new("UICorner")
				tc.CornerRadius = UDim.new(0.5, 0)
				tc.Parent = tagL
				local tp = Instance.new("UIPadding")
				tp.PaddingTop, tp.PaddingBottom = UDim.new(0.14, 0), UDim.new(0.14, 0)
				tp.Parent = tagL
				t.bloodTag = tagL
			end
		end
		if m.slashPips then -- v1.14: Herrera slash charge pips (the Headbutt tile's pips, no SLOWED / Blood Rush)
			local row = Instance.new("Frame")
			row.Name = "ChargePips"
			row.BackgroundTransparency = 1
			row.AnchorPoint = Vector2.new(0.5, 1)
			row.Position = UDim2.fromScale(0.5, 0.935)
			row.Size = UDim2.fromScale(0.9, 0.13)
			row.ZIndex = 4
			row.Parent = t.f
			local list = Instance.new("UIListLayout")
			list.FillDirection = Enum.FillDirection.Horizontal
			list.HorizontalAlignment = Enum.HorizontalAlignment.Center
			list.VerticalAlignment = Enum.VerticalAlignment.Center
			list.Padding = UDim.new(0.1, 0)
			list.Parent = row
			t.chargePips = {}
			for i = 1, 3 do
				local pip = Instance.new("Frame")
				pip.Name = "Charge_" .. i
				pip.Size = UDim2.fromScale(1, 1)
				pip.SizeConstraint = Enum.SizeConstraint.RelativeYY
				pip.BackgroundTransparency = 1
				pip.ClipsDescendants = true
				pip.ZIndex = 4
				pip.LayoutOrder = i
				pip.Parent = row
				local pc = Instance.new("UICorner")
				pc.CornerRadius = UDim.new(0.5, 0)
				pc.Parent = pip
				local ring = Instance.new("UIStroke")
				ring.Color = YELLOW
				ring.Thickness = 2
				ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				ring.Parent = pip
				local fillP = Instance.new("Frame")
				fillP.Name = "Fill"
				fillP.AnchorPoint = Vector2.new(0, 1)
				fillP.Position = UDim2.fromScale(0, 1)
				fillP.Size = UDim2.fromScale(1, 0)
				fillP.BackgroundColor3 = YELLOW
				fillP.BorderSizePixel = 0
				fillP.ZIndex = 4
				fillP.Parent = pip
				local fc2 = Instance.new("UICorner")
				fc2.CornerRadius = UDim.new(0.5, 0)
				fc2.Parent = fillP
				t.chargePips[i] = {f = pip, fill = fillP, ring = ring}
			end
		end
		table.insert(tiles, {id = id, kind = "move", move = m, t = t})
		table.insert(names, m.key .. ":" .. m.name)
	end
	if not table.find(moves, "Ram") and enabled(MOVES.Ram) then show("AbilityBar_Ram", "hidden") end
	show("AbilityBarTiles", table.concat(names, ","))
	layout()
end

-- look of one tile for a state: dim = extra tile transparency, frac = cooldown fill 0..1, secs = seconds left
local function paint(e, state, dim, frac, secs, sub)
	local t = e.t
	t.f.BackgroundTransparency = 0.3 + dim * 0.7
	local textT = dim
	t.name.TextTransparency, t.key.TextTransparency, t.sub.TextTransparency = textT, textT, textT
	t.fill.Size = UDim2.fromScale(1, math.clamp(frac, 0, 1))
	t.secs.Text = secs and secs > 0 and ("%.1fs"):format(secs) or ""
	t.sub.Text = sub or ""
	if state == "active" then
		t.stroke.Thickness, t.stroke.Color = 4, WHITE
	else
		t.stroke.Thickness, t.stroke.Color = 2.5, t.strokeColor
	end
	show("AbilityBar_" .. e.id, state)
end

-- v1.25: a pip row for a tile that was made without one (the slash pip row's look)
local function makePipRow(t)
	local row = Instance.new("Frame")
	row.Name = "LeapChargePips"
	row.BackgroundTransparency = 1
	row.AnchorPoint = Vector2.new(0.5, 1)
	row.Position = UDim2.fromScale(0.5, 0.935)
	row.Size = UDim2.fromScale(0.9, 0.13)
	row.ZIndex = 4
	row.Parent = t.f
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Padding = UDim.new(0.1, 0)
	list.Parent = row
	local pips = {}
	for i = 1, 3 do
		local pip = Instance.new("Frame")
		pip.Name = "Charge_" .. i
		pip.Size = UDim2.fromScale(1, 1)
		pip.SizeConstraint = Enum.SizeConstraint.RelativeYY
		pip.BackgroundTransparency = 1
		pip.ClipsDescendants = true
		pip.ZIndex = 4
		pip.LayoutOrder = i
		pip.Parent = row
		local pc = Instance.new("UICorner")
		pc.CornerRadius = UDim.new(0.5, 0)
		pc.Parent = pip
		local ring = Instance.new("UIStroke")
		ring.Color = YELLOW
		ring.Thickness = 2
		ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		ring.Parent = pip
		local fillP = Instance.new("Frame")
		fillP.Name = "Fill"
		fillP.AnchorPoint = Vector2.new(0, 1)
		fillP.Position = UDim2.fromScale(0, 1)
		fillP.Size = UDim2.fromScale(1, 0)
		fillP.BackgroundColor3 = YELLOW
		fillP.BorderSizePixel = 0
		fillP.ZIndex = 4
		fillP.Parent = pip
		local fc2 = Instance.new("UICorner")
		fc2.CornerRadius = UDim.new(0.5, 0)
		fc2.Parent = fillP
		pips[i] = {f = pip, fill = fillP, ring = ring}
	end
	return row, pips
end
local function tenoJumpPips()
	return script:GetAttribute("AbilityBarTenoJumpPipsEnabled") ~= false and char:GetAttribute("Species") == "Teno"
		and (tonumber(char:GetAttribute("JumpCharges")) or 0) >= 1
end
local function update()
	local on = script:GetAttribute("AbilityBarEnabled") ~= false
	local skills = on and script:GetAttribute("AbilityBarHideOnSkills") ~= false and char:GetAttribute("SkillScreenOpen") == true -- v1.1
	gui.Enabled = on and not skills
	show("AbilityBarState", not on and "off" or skills and "skills" or "on")
	if not on or skills then return end
	rebuild()
	local now = workspace:GetServerTimeNow()
	local silenced = script:GetAttribute("AbilityBarSilenceEnabled") ~= false
		and (tonumber(char:GetAttribute("SilencedUntil")) or 0) > now -- v1.31
	for _, e in ipairs(tiles) do
		if e.kind == "slot" then
			if not e.part then
				paint(e, "empty", 0, 0, nil)
			elseif silenced then -- v1.31: Sonic Hiss silence
				paint(e, "silenced", 0.6, 0, nil, "SILENCED")
			elseif e.part == "thrusters" then
				local total = math.max(1, char:GetAttribute("DashCharges") or 1)
				local left = char:GetAttribute("DashChargesLeft") or total
				local nextAt = char:GetAttribute("DashNextChargeAt") or 0
				local rec = math.max(0.01, char:GetAttribute("DashRecharge") or 8)
				local wait = left < total and math.max(0, nextAt - now) or 0
				for i, p in ipairs(e.t.pips) do
					p.Visible = i <= total
					p.BackgroundColor3 = i <= left and ORANGE or WHITE
					p.BackgroundTransparency = i <= left and 0 or 0.75
				end
				if char:GetAttribute("DashEnabled") ~= true then
					paint(e, "off", 0.5, 0, nil)
				elseif char:GetAttribute("MechaDashLocal") == "dashing" then
					paint(e, "active", 0, wait / rec, wait)
				elseif left <= 0 then
					paint(e, "cooling", 0.25, wait / rec, wait)
				else
					paint(e, "ready", 0, wait / rec, wait)
				end
			elseif e.part == "cloak" then -- v1.2: Cloak Field
				local readyAt = tonumber(char:GetAttribute("CloakReadyAt")) or 0
				local untilT = tonumber(char:GetAttribute("CloakedUntil")) or 0
				local cd = math.max(0.01, tonumber(char:GetAttribute("CloakCooldown")) or 12)
				if char:GetAttribute("CloakEnabled") ~= true then
					paint(e, "off", 0.5, 0, nil)
				elseif untilT > now then
					paint(e, "active", 0, 0, untilT - now)
				elseif now < readyAt then
					paint(e, "cooling", 0.25, (readyAt - now) / cd, readyAt - now)
				else
					paint(e, "ready", 0, 0, nil)
				end
			elseif BLOOD_TILE and e.part == "bloodrush" then -- v1.10: Blood Rush
				local left = bloodLeft(char)
				if left == nil then
					paint(e, "off", 0.5, 0, nil)
				elseif (tonumber(char:GetAttribute("HeadbuttChargesNow")) or 1) >= 1 then
					paint(e, "waiting", 0, 0, nil)
				elseif left > 0 then
					paint(e, "ready", 0, 0, nil)
					e.t.stroke.Color = BLOOD
				else
					paint(e, "spent", 0.25, 0, nil)
				end
			elseif LEGS_TILE and e.part == "mechalegs" then -- v1.9: Mecha Legs = the leap's cooldown
				local cd = math.max(0.01, tonumber(char:GetAttribute("JumpCooldown")) or 6)
				local stamp = char:GetAttribute("JumpPredictedAt")
				local left = typeof(stamp) == "number" and math.max(0, stamp + cd - now) or 0
				local js = char:GetAttribute("JumpTestState")
				if char:GetAttribute("MechaLegsEnabled") ~= true then
					paint(e, "off", 0.5, 0, nil)
				elseif js == "crouch" or js == "air" then
					paint(e, "active", 0, left / cd, left)
				elseif left > 0 then
					paint(e, "cooling", 0.25, left / cd, left)
				else
					paint(e, "ready", 0, 0, nil)
				end
			elseif HPARTS_TILE and e.part == "breaker" then -- v1.18: Stun Breaker
				local readyAt = tonumber(char:GetAttribute("BreakerReadyAt")) or 0
				local cd = math.max(0.01, tonumber(char:GetAttribute("BreakerCooldown")) or 20)
				local held = (tonumber(char:GetAttribute("StunnedUntil")) or 0) > now or char:GetAttribute("PinHeld") == true
				if char:GetAttribute("BreakerEnabled") ~= true then
					paint(e, "off", 0.5, 0, nil)
				elseif now < readyAt then
					paint(e, "cooling", 0.25, (readyAt - now) / cd, readyAt - now)
				elseif held then
					paint(e, "ready", 0, 0, nil)
				else
					paint(e, "waiting", 0.25, 0, nil)
				end
			elseif e.part == "zclock" and char:GetAttribute("TheriClockPassive") == true
				and script:GetAttribute("AbilityBarTheriClockPassiveEnabled") ~= false then -- v1.30: passive Overclock = ON
				paint(e, "passive", 0, 0, nil, "ON")
				e.t.stroke.Thickness, e.t.stroke.Color = 3, SPEED_YELLOW
				e.t.sub.TextColor3 = SPEED_YELLOW
			elseif TIMED_PARTS[e.part] then -- v1.3: Adrenaline / Energy Shield
				local px = TIMED_PARTS[e.part]
				local readyAt = tonumber(char:GetAttribute(px .. "ReadyAt")) or 0
				local untilT = tonumber(char:GetAttribute(UNTIL_ATTR[e.part] or (px .. "Until"))) or 0 -- v1.32: + UNTIL_ATTR
				local cd = math.max(0.01, tonumber(char:GetAttribute(px .. "Cooldown")) or 1)
				local riftOn = script:GetAttribute("AbilityBarRiftEnabled") ~= false -- v1.38
				local cdU = riftOn and tonumber(char:GetAttribute(px .. "RechargeUsed"))
				if cdU and cdU > 0 then cd = cdU end
				local chg, chgText = CHARGE_ATTR[e.part], nil -- v1.32: charge parts
				if chg then
					local mx = math.floor(tonumber(char:GetAttribute(chg[2])) or 0)
					local left = math.floor(tonumber(char:GetAttribute(chg[1])) or mx)
					if mx > 1 then chgText = ("%d / %d"):format(math.max(0, left), mx) end
				end
				if char:GetAttribute(px .. "Enabled") ~= true then
					paint(e, "off", 0.5, 0, nil)
				elseif riftOn and e.part == "oportal" and char:GetAttribute("TrooRiftPlacing") == true then -- v1.38
					paint(e, "active", 0, 0, nil, "PLACING")
				elseif untilT > now then
					paint(e, "active", 0, 0, untilT - now, chgText)
				elseif now < readyAt then
					paint(e, "cooling", 0.25, (readyAt - now) / cd, readyAt - now, chgText)
				else
					paint(e, "ready", 0, 0, nil, chgText)
				end
			else
				paint(e, "ready", 0, 0, nil)
			end
		elseif e.move.trooPips then -- v1.33: troodon ATTACK (pod charges)
			local maxC = math.clamp(math.floor(tonumber(char:GetAttribute("TrooPodCharges")) or 2), 1, 3)
			local nowC = math.clamp(math.floor(tonumber(char:GetAttribute("TrooLocalLeft")) or tonumber(char:GetAttribute("TrooPodLeft")) or maxC), 0, maxC)
			local ra = tonumber(char:GetAttribute("TrooPodRefillAt")) or 0
			local cd = math.max(0.01, tonumber(char:GetAttribute("TrooPodRefill")) or 3)
			local part = (ra > now and nowC < maxC) and math.clamp(1 - (ra - now) / cd, 0, 1) or 0
			for i, pip in ipairs(e.t.chargePips) do
				pip.f.Visible = i <= maxC
				pip.fill.Size = UDim2.fromScale(1, i <= nowC and 1 or (i == nowC + 1 and part or 0))
			end
			e.t.fill.BackgroundColor3, e.t.fill.BackgroundTransparency = Color3.new(0, 0, 0), 0.38
			if (tonumber(char:GetAttribute("StunnedUntil")) or 0) > now then
				paint(e, "stunned", 0.25, 0, nil, "STUN")
			elseif char:GetAttribute("TrooLocalState") == "throw" then
				paint(e, "active", 0, 0, nil)
				e.t.stroke.Color = YELLOW
			elseif nowC <= 0 then
				paint(e, "empty", 0.45, 0, nil)
				e.t.fill.BackgroundColor3, e.t.fill.BackgroundTransparency = WHITE, 0.89
				e.t.fill.Size = UDim2.fromScale(1, part)
			else
				paint(e, "ready", 0, 0, nil)
			end
			show("AbilityBarTrooPips", nowC .. "/" .. maxC)
		elseif e.move.diloPips then -- v1.26: dilo ATTACK (hold + dart pip)
			local cd = math.max(0.01, tonumber(char:GetAttribute("DiloDartCooldown")) or 1.5)
			if script:GetAttribute("AbilityBarDiloSpitEnabled") ~= false and char:GetAttribute("DiloSpitOnly") == true then -- v1.36
				cd = math.max(0.01, tonumber(char:GetAttribute("DiloSpitGap")) or 0.35)
			end
			local part = math.clamp((now - (tonumber(char:GetAttribute("DiloLocalDartAt")) or -math.huge)) / cd, 0, 1)
			if script:GetAttribute("AbilityBarDiloResetEnabled") ~= false
				and (tonumber(char:GetAttribute("DiloDartReadyAt")) or -math.huge) > (tonumber(char:GetAttribute("DiloLocalDartAt")) or -math.huge) then
				part = 1 -- v1.27: Cold Blood reset
			end
			for i, pip in ipairs(e.t.chargePips) do
				pip.f.Visible = i == 1
				pip.fill.Size = UDim2.fromScale(1, i == 1 and part or 0)
			end
			local reloading = false -- v1.40: spit ammo
			local mag = math.floor(tonumber(char:GetAttribute("DiloLocalSpitMag")) or 0)
			if script:GetAttribute("AbilityBarDiloAmmoEnabled") ~= false and mag >= 1 then
				mag = math.min(mag, 5)
				while #e.t.chargePips < mag and #e.t.chargePips >= 1 do
					local last = e.t.chargePips[#e.t.chargePips]
					local f = last.f:Clone()
					f.Name = "Charge_" .. (#e.t.chargePips + 1)
					f.LayoutOrder = #e.t.chargePips + 1
					f.Parent = last.f.Parent
					table.insert(e.t.chargePips, {f = f, fill = f:FindFirstChild("Fill")})
				end
				mag = math.min(mag, #e.t.chargePips)
				local left = math.clamp(math.floor(tonumber(char:GetAttribute("DiloLocalSpitLeft")) or mag), 0, mag)
				local rEnd = tonumber(char:GetAttribute("DiloLocalSpitReloadAt")) or 0
				reloading = rEnd > now
				local rk = reloading and math.clamp(1 - (rEnd - now) / math.max(0.01, tonumber(char:GetAttribute("DiloSpitReload")) or 3), 0, 1) or 0
				for i, pip in ipairs(e.t.chargePips) do
					pip.f.Visible = i <= mag
					pip.fill.Size = UDim2.fromScale(1, reloading and rk or (i <= left and 1 or 0))
				end
			end
			local st = char:GetAttribute("DiloLocalState")
			local holdT = math.max(0.05, tonumber(char:GetAttribute("DiloHoldTime")) or 0.4)
			local k = (st == "coil" or st == "armed")
				and math.clamp((now - (tonumber(char:GetAttribute("DiloHoldStart")) or now)) / holdT, 0, 1) or 0
			e.t.fill.BackgroundColor3, e.t.fill.BackgroundTransparency = WHITE, 0.6
			if (tonumber(char:GetAttribute("StunnedUntil")) or 0) > now then
				paint(e, "stunned", 0.25, 0, nil, "STUN")
			elseif reloading then -- v1.40
				paint(e, "empty", 0.45, 0, nil, "RELOAD")
			elseif st == "coil" or st == "armed" then
				paint(e, "active", 0, k, nil, st == "armed" and "SPIT" or nil)
			elseif st == "bite" or st == "spit" then
				paint(e, "active", 0, 0, nil)
			else
				paint(e, "ready", 0, 0, nil)
			end
			show("AbilityBarDiloHold", math.floor(k * 10 + 0.5) / 10)
			show("AbilityBarDiloDart", reloading and "reloading" or (part >= 1 and "ready" or "cooling")) -- v1.40: + reloading
		elseif e.move.theriPips and script:GetAttribute("AbilityBarTheriHitsLeftEnabled") ~= false then -- v1.24: hits left
			local function eff(k, over, d)
				local v = tonumber(char:GetAttribute(over)) or 0
				if v > 0 then return v end
				return tonumber(char:GetAttribute(k)) or d
			end
			local win = eff("TheriChainWindow", "TheriFlowWindow", 0.8)
			local rec = eff("TheriFinisherRecover", "TheriFlowRecover", 0.9)
			local hit3 = math.clamp(tonumber(char:GetAttribute("TheriHitDelay3")) or 0.55, 0, 0.6)
			local four = (tonumber(char:GetAttribute("TheriFourthDamage")) or 0) > 0 and char:GetAttribute("TheriLocalFourthEnabled") ~= false
			local maxC = four and 4 or 3
			if maxC > #e.t.chargePips and #e.t.chargePips >= 1 then -- grow the row to 4 (the teno's 1.21 way)
				local last = e.t.chargePips[#e.t.chargePips]
				local f = last.f:Clone()
				f.Name = "Charge_" .. (#e.t.chargePips + 1)
				f.LayoutOrder = #e.t.chargePips + 1
				f.Parent = last.f.Parent
				table.insert(e.t.chargePips, {f = f, fill = f:FindFirstChild("Fill")})
			end
			maxC = math.min(maxC, #e.t.chargePips)
			local st = math.clamp(math.floor(tonumber(char:GetAttribute("TheriLocalStep")) or 0), 0, 4)
			local age = now - (tonumber(char:GetAttribute("TheriLocalAt")) or -math.huge)
			local left = maxC
			if st == 1 or st == 2 then
				if age <= win then left = maxC - st end
			elseif st == 3 then
				if four and age <= hit3 + 0.8 then left = 1 elseif age < rec then left = 0 end
			elseif st == 4 then
				local fourRec = char:GetAttribute("TheriFourthFast") == true and 0 or (tonumber(char:GetAttribute("TheriFourthRecover")) or 0.8)
				if age < fourRec then left = 0 end
			end
			left = math.clamp(left, 0, maxC)
			for i, pip in ipairs(e.t.chargePips) do
				pip.f.Visible = i <= maxC
				pip.fill.Size = UDim2.fromScale(1, i <= left and 1 or 0)
			end
			e.t.fill.BackgroundColor3, e.t.fill.BackgroundTransparency = Color3.new(0, 0, 0), 0.38
			if (tonumber(char:GetAttribute("StunnedUntil")) or 0) > now then
				paint(e, "stunned", 0.25, 0, nil, "STUN")
			elseif st > 0 and age < 0.45 then
				paint(e, "active", 0, 0, nil)
				e.t.stroke.Color = YELLOW
			else
				paint(e, "ready", 0, 0, nil)
			end
			show("AbilityBarTheriHitsLeft", left .. "/" .. maxC)
		elseif e.move.theriPips then -- v1.23: therizino ATTACK (combo step)
			local st = math.clamp(math.floor(tonumber(char:GetAttribute("TheriLocalStep")) or 0), 0, 3)
			local age = now - (tonumber(char:GetAttribute("TheriLocalAt")) or -math.huge)
			local open = st == 3 and age < (tonumber(char:GetAttribute("TheriFinisherRecover")) or 0.9)
				or (st > 0 and st < 3 and age <= (tonumber(char:GetAttribute("TheriChainWindow")) or 0.8))
			local shown = open and st or 0
			for i, pip in ipairs(e.t.chargePips) do
				pip.f.Visible = i <= 3
				pip.fill.Size = UDim2.fromScale(1, i <= shown and 1 or 0)
			end
			e.t.fill.BackgroundColor3, e.t.fill.BackgroundTransparency = Color3.new(0, 0, 0), 0.38
			if (tonumber(char:GetAttribute("StunnedUntil")) or 0) > now then
				paint(e, "stunned", 0.25, 0, nil, "STUN")
			elseif st > 0 and age < 0.45 then
				paint(e, "active", 0, 0, nil)
				e.t.stroke.Color = YELLOW
			else
				paint(e, "ready", 0, 0, nil)
			end
			show("AbilityBarTheriStep", shown)
		elseif e.move.leapPips then -- v1.23: therizino JUMP (Diving Rake charges, JumpServer 1.3)
			local maxC = math.clamp(math.floor(tonumber(char:GetAttribute("JumpCharges")) or 2), 1, 3)
			local nowC = math.clamp(math.floor(tonumber(char:GetAttribute("JumpChargesLeft")) or maxC), 0, maxC)
			local ra = tonumber(char:GetAttribute("JumpChargeRefillAt")) or 0
			local cd = math.max(0.01, tonumber(char:GetAttribute("JumpCooldown")) or 6)
			local part = (ra > now and nowC < maxC) and math.clamp(1 - (ra - now) / cd, 0, 1) or 0
			for i, pip in ipairs(e.t.chargePips) do
				pip.f.Visible = i <= maxC
				pip.fill.Size = UDim2.fromScale(1, i <= nowC and 1 or (i == nowC + 1 and part or 0))
			end
			e.t.fill.BackgroundColor3, e.t.fill.BackgroundTransparency = Color3.new(0, 0, 0), 0.38
			local js = char:GetAttribute("JumpTestState")
			if (tonumber(char:GetAttribute("StunnedUntil")) or 0) > now then
				paint(e, "stunned", 0.25, 0, nil, "STUN")
			elseif js == "crouch" or js == "air" then
				paint(e, "active", 0, 0, nil)
				e.t.stroke.Color = YELLOW
			elseif nowC <= 0 then
				paint(e, "empty", 0.45, 0, nil)
				e.t.fill.BackgroundColor3, e.t.fill.BackgroundTransparency = WHITE, 0.89
				e.t.fill.Size = UDim2.fromScale(1, part)
			else
				paint(e, "ready", 0, 0, nil)
			end
			show("AbilityBarTheriLeapPips", nowC .. "/" .. maxC)
		elseif e.move.tenoPips then -- v1.20: teno ATTACK (slam charges; the scratch is always there)
			local four = script:GetAttribute("AbilityBarTeno4thPip") ~= false -- v1.21
			local maxC = math.clamp(math.floor(tonumber(char:GetAttribute("TenoSlamChargesMax")) or 3), 1, four and 4 or 3)
			if maxC > #e.t.chargePips and #e.t.chargePips >= 1 then -- v1.21: grow the row to 4
				local last = e.t.chargePips[#e.t.chargePips]
				local f = last.f:Clone()
				f.Name = "Charge_" .. (#e.t.chargePips + 1)
				f.LayoutOrder = #e.t.chargePips + 1
				f.Parent = last.f.Parent
				table.insert(e.t.chargePips, {f = f, fill = f:FindFirstChild("Fill")})
			end
			maxC = math.min(maxC, #e.t.chargePips)
			local nowC = math.clamp(math.floor(tonumber(char:GetAttribute("TenoSlamLeft")) or maxC), 0, maxC)
			local rs, ra = tonumber(char:GetAttribute("TenoSlamRefillStart")) or 0, tonumber(char:GetAttribute("TenoSlamRefillAt")) or 0
			local part = (ra > rs and nowC < maxC) and math.clamp((now - rs) / (ra - rs), 0, 1) or 0
			for i, pip in ipairs(e.t.chargePips) do
				pip.f.Visible = i <= maxC
				pip.fill.Size = UDim2.fromScale(1, i <= nowC and 1 or (i == nowC + 1 and part or 0))
			end
			e.t.fill.BackgroundColor3, e.t.fill.BackgroundTransparency = Color3.new(0, 0, 0), 0.38
			local ls = char:GetAttribute("TenoLocalState")
			if (tonumber(char:GetAttribute("StunnedUntil")) or 0) > now then
				paint(e, "stunned", 0.25, 0, nil, "STUN")
			elseif ls == "hold" or ls == "slam" then
				paint(e, "active", 0, 0, nil)
				e.t.stroke.Color = YELLOW
			else
				paint(e, "ready", 0, 0, nil)
			end
			show("AbilityBarTenoPips", nowC .. "/" .. maxC)
		elseif e.move.slashPips then -- v1.14: Herrera slash (charges, no cooldown)
			local maxC = math.clamp(math.floor(tonumber(char:GetAttribute("SlashChargesMax")) or 2), 1, 3)
			local nowC = math.clamp(math.floor(tonumber(char:GetAttribute("SlashChargesNow")) or maxC), 0, maxC)
			local rs, ra = tonumber(char:GetAttribute("SlashRefillStart")) or 0, tonumber(char:GetAttribute("SlashRefillAt")) or 0
			local part = (ra > rs and nowC < maxC) and math.clamp((now - rs) / (ra - rs), 0, 1) or 0
			for i, pip in ipairs(e.t.chargePips) do
				pip.f.Visible = i <= maxC
				pip.fill.Size = UDim2.fromScale(1, i <= nowC and 1 or (i == nowC + 1 and part or 0))
			end
			e.t.fill.BackgroundColor3, e.t.fill.BackgroundTransparency = Color3.new(0, 0, 0), 0.38
			if (tonumber(char:GetAttribute("StunnedUntil")) or 0) > now then
				paint(e, "stunned", 0.25, 0, nil, "STUN")
			elseif char:GetAttribute("SlashLocalState") == "dash" then
				paint(e, "active", 0, 0, nil)
				e.t.stroke.Color = YELLOW
			elseif nowC <= 0 then
				paint(e, "empty", 0.45, 0, nil)
				e.t.fill.BackgroundColor3, e.t.fill.BackgroundTransparency = WHITE, 0.89
				e.t.fill.Size = UDim2.fromScale(1, part)
			else
				paint(e, "ready", 0, 0, nil)
			end
			show("AbilityBarSlashPips", nowC .. "/" .. maxC)
		elseif e.move.hop then -- v1.14: Herrera hop, lit only on a tree
			local cs = char:GetAttribute("ClimbLocalState")
			local js = HERRERA_JUMP_TILE and char:GetAttribute("JumpEnabled") == true and char:GetAttribute("JumpTestState") or nil -- v1.17
			if cs == "climbing" or cs == "clinging" or cs == "top" then
				paint(e, "ready", 0, 0, nil)
			elseif js == "crouch" or js == "air" then -- v1.17
				paint(e, "active", 0, 0, nil)
			elseif js == "ready" then -- v1.17
				paint(e, "ready", 0, 0, nil)
			else
				paint(e, "ground", 0.5, 0, nil)
			end
		elseif e.move == MOVES.Leap and tenoJumpPips() then -- v1.25: the teno's JUMP with Hydraulic Leap charges
			if not e.t.leapRow then e.t.leapRow, e.t.leapPips = makePipRow(e.t) end
			e.t.leapRow.Visible = true
			local maxC = math.clamp(math.floor(tonumber(char:GetAttribute("JumpCharges")) or 2), 1, 3)
			local nowC = math.clamp(math.floor(tonumber(char:GetAttribute("JumpChargesLeft")) or maxC), 0, maxC)
			local ra = tonumber(char:GetAttribute("JumpChargeRefillAt")) or 0
			local cd = math.max(0.01, tonumber(char:GetAttribute("JumpCooldown")) or 6)
			local part = (ra > now and nowC < maxC) and math.clamp(1 - (ra - now) / cd, 0, 1) or 0
			for i, pip in ipairs(e.t.leapPips) do
				pip.f.Visible = i <= maxC
				pip.fill.Size = UDim2.fromScale(1, i <= nowC and 1 or (i == nowC + 1 and part or 0))
			end
			e.t.fill.BackgroundColor3, e.t.fill.BackgroundTransparency = Color3.new(0, 0, 0), 0.38
			local js = char:GetAttribute("JumpTestState")
			if (tonumber(char:GetAttribute("StunnedUntil")) or 0) > now then
				paint(e, "stunned", 0.25, 0, nil, "STUN")
			elseif js == "crouch" or js == "air" then
				paint(e, "active", 0, 0, nil)
				e.t.stroke.Color = YELLOW
			elseif nowC <= 0 then
				paint(e, "empty", 0.45, 0, nil)
				e.t.fill.BackgroundColor3, e.t.fill.BackgroundTransparency = WHITE, 0.89
				e.t.fill.Size = UDim2.fromScale(1, part)
			else
				paint(e, "ready", 0, 0, nil)
			end
			show("AbilityBarTenoLeapPips", nowC .. "/" .. maxC)
		elseif e.move.charges then -- v1.7: pachy headbutt (charges, no cooldown)
			local maxC = math.clamp(math.floor(tonumber(char:GetAttribute("HeadbuttChargesMax")) or 2), 1, 3)
			local nowC = math.clamp(math.floor(tonumber(char:GetAttribute("HeadbuttChargesNow")) or maxC), 0, maxC)
			local rs, ra = tonumber(char:GetAttribute("HeadbuttRefillStart")) or 0, tonumber(char:GetAttribute("HeadbuttRefillAt")) or 0
			local part = (ra > rs and nowC < maxC) and math.clamp((now - rs) / (ra - rs), 0, 1) or 0
			for i, pip in ipairs(e.t.chargePips) do
				pip.f.Visible = i <= maxC
				pip.fill.Size = UDim2.fromScale(1, i <= nowC and 1 or (i == nowC + 1 and part or 0))
			end
			local bLeft = BLOOD_TILE and nowC <= 0 and bloodLeft(char) or nil -- v1.10
			if e.t.bloodRow then
				local bMax = math.clamp(math.floor(tonumber(char:GetAttribute("BloodRushMax")) or 2), 1, 3)
				e.t.bloodRow.Visible = bLeft ~= nil
				e.t.chargePips[1].f.Parent.Visible = bLeft == nil
				for i, h in ipairs(e.t.bloodHearts) do
					h.Visible = i <= bMax
					h.TextColor3 = (bLeft and i <= bLeft) and BLOOD or WHITE
					h.TextTransparency = (bLeft and i <= bLeft) and 0 or 0.6
				end
				e.t.bloodTag.Visible = bLeft ~= nil and bLeft > 0
				e.t.bloodTag.Text = ("-%d%% HP"):format(math.floor((tonumber(char:GetAttribute("BloodRushCost")) or 0.25) * 100 + 0.5))
				show("AbilityBarBloodLeft", bLeft or -1)
			end
			local slowedUntil = math.max(tonumber(char:GetAttribute("HeadbuttSelfSlowUntil")) or 0,
				tonumber(char:GetAttribute("HeadbuttSlowUntil")) or 0)
			e.t.slowed.Visible = slowedUntil > now
			local hs = char:GetAttribute("HeadbuttLocalState")
			e.t.fill.BackgroundColor3, e.t.fill.BackgroundTransparency = Color3.new(0, 0, 0), 0.38
			if (tonumber(char:GetAttribute("StunnedUntil")) or 0) > now then
				paint(e, "stunned", 0.25, 0, nil, "STUN")
			elseif hs == "windup" or hs == "charge" then
				paint(e, "active", 0, 0, nil)
				e.t.stroke.Color = YELLOW
			elseif nowC <= 0 and bLeft and bLeft > 0 then -- v1.10: a Blood Rush sacrifice is ready
				paint(e, "sacrifice", 0, 0, nil)
				e.t.stroke.Thickness, e.t.stroke.Color = 3, BLOOD
				e.t.fill.Size = UDim2.fromScale(1, part)
				e.t.fill.BackgroundColor3, e.t.fill.BackgroundTransparency = WHITE, 0.89
			elseif nowC <= 0 then
				paint(e, "empty", 0.45, 0, nil)
				e.t.fill.BackgroundColor3, e.t.fill.BackgroundTransparency = WHITE, 0.89
				e.t.fill.Size = UDim2.fromScale(1, part)
			else
				paint(e, "ready", 0, 0, nil)
			end
			show("AbilityBarHeadbuttPips", nowC .. "/" .. maxC)
			show("AbilityBarHeadbuttSlowed", slowedUntil > now)
		else
			if e.t.leapRow then e.t.leapRow.Visible = false end -- v1.25: no charges: the plain cooldown tile
			local m = e.move
			local cd = math.max(0.01, char:GetAttribute(m.cd) or m.cdDefault)
			local stamp = char:GetAttribute(m.stamp)
			local left = typeof(stamp) == "number" and math.max(0, stamp + cd - now) or 0
			local st = m.stateAttr and char:GetAttribute(m.stateAttr)
			if (tonumber(char:GetAttribute("StunnedUntil")) or 0) > now then
				paint(e, "stunned", 0.25, left / cd, left, "STUN")
			elseif m.active and st and m.active[st] then
				paint(e, "active", 0, left / cd, left)
			elseif left > 0 then
				paint(e, "cooling", 0, left / cd, left)
			else
				paint(e, "ready", 0, 0, nil)
			end
		end
	end
end

-- v1.37: TAIL GRAB in-range look (see the v1.37 notes)
if script:GetAttribute("AbilityBarGrabHintEnabled") == nil then script:SetAttribute("AbilityBarGrabHintEnabled", true) end
do
	local GRAB_GREEN = Color3.fromRGB(110, 235, 130)
	local updatePre137 = update
	update = function()
		updatePre137()
		local hint = char:GetAttribute("TenoGrabInRange")
		local look = "off"
		if script:GetAttribute("AbilityBarGrabHintEnabled") ~= false and typeof(hint) == "boolean" and gui.Enabled then
			for _, e in ipairs(tiles) do
				if e.kind == "slot" and e.part == "tgrab" and char:GetAttribute("AbilityBar_" .. e.id) == "ready" then
					local t = e.t
					if hint then
						look = "lit"
						t.stroke.Thickness, t.stroke.Color = 3.5, GRAB_GREEN
					else
						look = "dim"
						t.f.BackgroundTransparency = 0.3 + 0.5 * 0.7
						t.name.TextTransparency, t.key.TextTransparency, t.sub.TextTransparency = 0.5, 0.5, 0.5
					end
				end
			end
		end
		show("AbilityBarGrabHint", look)
	end
end

local conns = {}
table.insert(conns, RunService.RenderStepped:Connect(update))
-- v1.44: the pre-match lock (PracticeServer 1.12 PrematchLockUntil): padlock overlays until GO
local function __prematchLocked()
	return script:GetAttribute("PrematchLockLookEnabled") ~= false
		and (tonumber(char:GetAttribute("PrematchLockUntil")) or 0) > workspace:GetServerTimeNow()
end
local LOCK_LIGHT = Color3.fromRGB(201, 211, 223)
local function lockOverlay(parent, radius) -- dark cover + a padlock (shackle + body + keyhole) in the middle
	local o = parent:FindFirstChild("PrematchLock")
	if o then return o end
	o = Instance.new("Frame")
	o.Name = "PrematchLock"
	o.Size = UDim2.fromScale(1, 1)
	o.BackgroundColor3 = Color3.new(0, 0, 0)
	o.BackgroundTransparency = 0.45
	o.BorderSizePixel = 0
	o.Active = false
	o.ZIndex = 8
	local oc = Instance.new("UICorner")
	oc.CornerRadius = radius
	oc.Parent = o
	local icon = Instance.new("Frame")
	icon.Name = "Padlock"
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	icon.Size = UDim2.fromScale(0.36, 0.36)
	icon.BackgroundTransparency = 1
	icon.ZIndex = 9
	icon.Parent = o
	local ar = Instance.new("UIAspectRatioConstraint")
	ar.AspectRatio = 1
	ar.Parent = icon
	local shackle = Instance.new("Frame")
	shackle.Name = "Shackle"
	shackle.AnchorPoint = Vector2.new(0.5, 0)
	shackle.Position = UDim2.fromScale(0.5, 0)
	shackle.Size = UDim2.fromScale(0.6, 0.7)
	shackle.BackgroundTransparency = 1
	shackle.ZIndex = 9
	shackle.Parent = icon
	local sc = Instance.new("UICorner")
	sc.CornerRadius = UDim.new(0.5, 0)
	sc.Parent = shackle
	local ss = Instance.new("UIStroke")
	ss.Color = LOCK_LIGHT
	ss.Thickness = 3
	ss.Parent = shackle
	local body = Instance.new("Frame")
	body.Name = "Body"
	body.AnchorPoint = Vector2.new(0.5, 1)
	body.Position = UDim2.fromScale(0.5, 1)
	body.Size = UDim2.fromScale(1, 0.58)
	body.BackgroundColor3 = LOCK_LIGHT
	body.BorderSizePixel = 0
	body.ZIndex = 10
	body.Parent = icon
	local bc = Instance.new("UICorner")
	bc.CornerRadius = UDim.new(0.18, 0)
	bc.Parent = body
	local hole = Instance.new("Frame")
	hole.Name = "Keyhole"
	hole.AnchorPoint = Vector2.new(0.5, 0.5)
	hole.Position = UDim2.fromScale(0.5, 0.48)
	hole.Size = UDim2.fromScale(0.16, 0.36)
	hole.BackgroundColor3 = Color3.fromRGB(13, 18, 24)
	hole.BorderSizePixel = 0
	hole.ZIndex = 11
	hole.Parent = body
	local hc = Instance.new("UICorner")
	hc.CornerRadius = UDim.new(0.5, 0)
	hc.Parent = hole
	o.Visible = false
	o.Parent = parent
	return o
end
local function setLock(parent, on, radius) -- the overlay follows the lock; made on first use
	if not parent then return end
	local o = parent:FindFirstChild("PrematchLock")
	if on and not o then o = lockOverlay(parent, radius) end
	if o and o.Visible ~= on then o.Visible = on end
end
local __HL = (function() -- HubLockRules 1.0 (StarterPlayerScripts); missing = no island padlocks
	local ps = Players.LocalPlayer and Players.LocalPlayer:FindFirstChild("PlayerScripts")
	local m = ps and ps:WaitForChild("HubLockRules", 5)
	local ok, r = pcall(function() return m and require(m) end)
	return ok and r or nil
end)()
local function __hubLocked() -- the island spawn lock (HubSafe) is on for this character
	return __HL ~= nil and __HL.locked(char, script:GetAttribute("HubSafeAttackLockEnabled"))
end
table.insert(conns, RunService.RenderStepped:Connect(function() -- v1.44
	local on = __prematchLocked()
	local hub, hubAny = __hubLocked(), false -- v1.45
	for _, e in ipairs(tiles) do
		local hubT = hub and ((e.kind == "move" and __HL.isAttackMove(e.id)) or (e.kind == "slot" and __HL.isAttackPart(e.part)))
		if hubT then hubAny = true end
		setLock(e.t and e.t.f, on or hubT, UDim.new(0.22, 0))
	end
	show("AbilityBarHubLocked", hubAny) -- v1.45
	show("AbilityBarLocked", on)
end))
local cam = workspace.CurrentCamera
if cam then table.insert(conns, cam:GetPropertyChangedSignal("ViewportSize"):Connect(layout)) end
local function cleanup()
	for _, c in ipairs(conns) do c:Disconnect() end
	if gui.Parent then gui:Destroy() end
end
char.AncestryChanged:Connect(function(_, parent) if not parent then cleanup() end end)
local hum = char:FindFirstChildOfClass("Humanoid")
if hum then hum.Died:Connect(cleanup) end
update()
