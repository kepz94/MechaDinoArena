# Mecha Dino Arena Island 4.0 — Biome Wheel, Stage 1

**Goal:** replace the flat, mostly-grass Island 3.4 with the Biome Wheel layout so each part of the map looks and plays differently.
**Chosen direction:** 1 · Biome Wheel (Kepu 2026-12-15 15:21 "Let's go with the biome wheel"). Mockups: docs/mockups/island_map_v0.1.html (5 options), docs/mockups/island_map_v0.2.html (the pick, with the Islet Point beach).
**Picks (2026-12-15):**
- Creeks and swamp: "Shallow wading water". You walk through it and never swim.
- Titan Peak: "Medium lookout". It is 80–100 studs tall and is not a point.
- Build: "Stages". Stage 1 is this plan. Stage 2 adds the new biome props.

**Architecture:** use the same pipeline that built Islands 2.0–3.2:
1. A Python generator writes Luau payloads.
2. A staged installer builds Workspace.DinoIsland4_Build in Studio Edit.
3. The finish stage moves the live island to ServerStorage.DinoArcade_TestAreaBackup and renames the build to DinoIsland.

The new island keeps the DinoIsland folder and part-name contract, so the ~116 scripts that read DinoIsland keep working without edits. Only these change:
- Hardpoint gets a new point layout.
- The loading-screen briefing and practice lobby text change. They name the Summit today.

## Global constraints
- Island version "4.0". Tools: island_v4_generator 1.0 and island_v4_install 1.0. Every touched script gets a version bump plus a row in VERSIONS.md and ATTRIBUTES.md.
- Additive:
  - New files go in tools/island_v4/ and tools/island_v4_install.luau.
  - island_v3 tools are untouched.
  - The old island is kept in ServerStorage.DinoArcade_TestAreaBackup (the v3 install already does this). Moving it back reverts the map.
- Fixed positions the code depends on (kept exactly):

  | What | Value | Source |
  |---|---|---|
  | Edge walls | ±1085 | — |
  | IslandHalfSize | 940 | — |
  | IslandWanderLimit | 920 | BotServer:570 |
  | Player spawn | (88, −0.4, 904) on Sand | Territory.SPAWN; ModeServer |
  | Portal islet | (930, 930), r 95 | — |
  | Islet bridge landing | beach at (782, 782), Sand/Grass top ≥ −1 | ISLAND_HUB build notes |
  | Territory halves | T-Rex x ≤ −40; Raptor x ≥ 40 and z ≤ 560; no bots within 300 of the spawn | — |

- Ground part names that scripts read keep their meaning:

  | Name | Meaning | Read by |
  |---|---|---|
  | Shallows / Seabed | water | ShakeOffServer:97, BotServer:702, IslandWater |
  | Water / LakeWater | the sea surface | WaterSwim, IslandLakeFill |
  | Sand | beach | PreyServer |
  | Trail | the trail | PracticeClimb |

- New biome ground names are names that no script reads, so every script treats them as ordinary ground: Snow, Mesa, Mud, Creek.
- Wading water is made of two parts:
  - The creek or pool bed: a collidable "Creek" or "Mud" part with its top at −0.4. Every water test reads it as dry ground (it is above WATER_Y −0.8). HardpointServer's spawn test needs dry y ≥ 0, so no Hardpoint spawn spot lands in a creek.
  - The surface: "WadeWater" parts with CanCollide, CanQuery and CanTouch all false, a top at +1.0, transparency 0.35. Because these parts aren't named Water or LakeWater, WaterSwim, IslandLakeFill and every raycast ignore them.
- Climbing rule (measured 2026-10-30, mountain_steps_v1 header): a raptor clears a 12-stud ledge and never a 14-stud one. Every Titan Peak ledge is ≤ 12.
- Every Hardpoint point sits at a ground top ≤ 40. Above that, PracticeClimb.MIN_Y 40 sends practice bots looking for a Trail route, and there is none.

## Do-not-touch
- BotServer, BotGround, Territory, WaterSwim, IslandLakeFill, IslandWater, ShakeOffServer, StepAssistCore and PracticeClimb.
- The PracticeBrain and Brain2 logic, FillerServer, and HubServer with the PortalIslet.
- Every dino move server that reads Trees / TallGrass / Rocks / EdgeWalls.
- The island_v3 tools.
- The sea (Water / Seabed parts around the island are built the v3 way).

## File structure

| File | New / extend | Responsibility |
|---|---|---|
| tools/island_v4/island_v4_generator.py | New | Wheel layout: coast + Islet Point, wedge biomes, creeks, swamp pools, Titan Peak, heights, greedy ground blocks, placements, payloads, manifest, preview.png |
| tools/island_v4/test_island_v4.py | New | The layout checks below (Logic) |
| tools/island_v4_install.luau | New, copied from island_v3_install 1.3 | Adds ground kinds Snow / Mesa / Mud / Creek and the WadeWater surface; IslandVersion "4.0" |
| src/shared/HardpointRules.luau | Extend → 1.4 | LAYOUT_C + layoutFor(island) |
| src/server/HardpointServer.server.luau | Extend | :274 iterates H.layoutFor(island) |
| src/first/EggLoader.client.luau | Extend | Briefing map and text for layout C |
| src/client/PracticeLobby.client.luau | Extend | Subtitle names the layout |

## Task 1 — island_v4 generator + checks · Mode: Logic
**Files:**
- Create tools/island_v4/island_v4_generator.py
- Create tools/island_v4/test_island_v4.py
- Outputs: tools/island_v4/payloads/*.luau, manifest.json, preview.png

**Layout (studs, x east, z south):**
- **Coast and cells:**
  - The coast is a superellipse of R ≈ 900 with noise ±4%.
  - Islet Point: a Sand spit from the coast toward (782, 782), ending in a Sand flat of top −0.4 that covers (782, 782).
  - Grid: 16-stud cells, the v3 CELL.
- **Wedges:** five sectors from (0, 0). Angles are SVG-style: 0° = east, 90° = south.

  | Wedge | Angles | Ground |
  |---|---|---|
  | Frost Horns | −126..−54 | Snow |
  | Redwood Giants | −54..18 | Grass, dark |
  | Red Mesa | 18..90 | Mesa |
  | Fern Jungle | 90..162 | Grass |
  | Mangrove Swamp | 162..234 | Mud |

  Sand runs 2 cells deep at the coast, as v3 does.
- **Heights:** v3 hills (walkable 2-stud steps), capped at 20 outside the peak and the mesas.
  - Mesa tables in Red Mesa: tops 16 / 24 / 32 (≤ 40), each with one ramp of 2-stud steps.
  - Frost Horns: Snow, mostly flat, top 0–6.
- **Creeks:** five creeks along the wedge borders, from r 190 to the coast.
  - 3 cells wide, Creek bed with top −0.4, plus a WadeWater surface.
  - Land beside a creek steps down to 0 in 2-stud steps.
- **Swamp:** Mud ground at top 0, with WadeWater pools (Mud bed top −0.4) on 35% of Mud cells (blob noise). No pool within 3 cells of a creek.
- **Titan Peak:**
  - Centre (0, 0). RockGround radius 170, summit plateau radius 40 at top 90.
  - Rings are ≤ 12 tall, so a raptor can climb from any side (see the climbing rule).
  - The ring faces are RockGround ground blocks. No MountainSteps are needed, but an empty MountainSteps folder is created so FindFirstChild callers see the contract.
- **Placements:**

  | Wedge | Trees and grass |
  |---|---|
  | Redwood | pines, spacing 70, as the stage-1 stand-in for redwoods |
  | Fern Jungle | jungle trees, spacing 50, plus 6 TallGrass fields (54 patches total, like 3.0) |
  | Swamp | jungle trees, spacing 90, plus 3 TallGrass fields |
  | Mesa | none (boulders only) |
  | Frost | none (stage 2 adds ice spires) |
  | Beaches | coconut palms, as v3 |

  Boulders as v3 (RockGround edges + forest floor).
- **Bot spawns:** 3 Raptor markers in the Raptor zone (x ≥ 40, z ≤ 560) and 1 T-Rex marker in the T-Rex zone. Each is next to a TallGrass field and more than 300 from (88, 904).
- **Hardpoint points (LAYOUT_C):**

  | Point | x, z |
  |---|---|
  | Frost Horns | (0, −380) |
  | Redwood Giants | (330, −210) |
  | Red Mesa | (240, 320) |
  | Fern Jungle | (−250, 300) |
  | Mangrove Swamp | (−360, −120) |

  The generator flattens a radius-45 pad at each point. The pad has no creek, pool or tree, and its top is ≤ 40.

**Interfaces:**
- Produces payload DATA in the v3 shape (rects, trees, boulders, grass, spawns, seabed), plus:
  - DATA.wade: {i0, j0, w, d} rectangles for the WadeWater surfaces.
  - Ground kinds: 8 = Snow, 9 = Mesa, 10 = Mud, 11 = Creek.
- manifest.json "expect" counts get new keys wade and peak.

**Steps:**
- [ ] Write test_island_v4.py with these checks, then run it and watch it fail (no generator yet):
  - (a) the cell at (88, 904) is Sand with top −0.4;
  - (b) the cell at (782, 782) is Sand/Grass with top ≥ −1;
  - (c) every LAYOUT_C point is land, top ≤ 40, and has no WadeWater within 45;
  - (d) each point has ≥ 8 of the 96 band spots on land, top ≥ 0, not water (the HardpointRules band rule);
  - (e) no adjacent cell pair on Titan Peak differs by more than 12;
  - (f) every bot spawn is inside its Territory zone and more than 300 from the spawn;
  - (g) no land cell has |x| or |z| > 940;
  - (h) no ground is a hole: every cell inside ±1085 has a block (the v3 "every column hits ground" check).
- [ ] Write the generator by copying the v3 pipeline, then adding wheel(), creeks(), swamp(), titan_peak(), point_pads() and islet_point().
- [ ] Run the test until it passes. Run the generator. Look at preview.png.
- [ ] Commit.

**Acceptance:**
- The test passes.
- preview.png shows five wedges, five creeks, the peak, Islet Point and the spawn beach.
- The manifest counts are written down.
- Total parts are ≤ 22,000, props included (Kepu picked props in Stage 1).

**Out of scope:** new prop models (Stage 2), BotServer, Territory.

## Task 2 — island_v4 installer + install in Studio · Mode: Wired
**Files:** create tools/island_v4_install.luau.

**Steps:**
- [ ] Copy island_v3_install 1.3 and keep the stages: begin / ground ×N / water / rocks / trees ×N / grass / finish.
- [ ] Add ground kinds 8–11 with colours. All four are collidable with studded tops.

  | Kind | Name | Colour |
  |---|---|---|
  | 8 | Snow | F2F6F8 |
  | 9 | Mesa | C8794A, dark bands B5683D |
  | 10 | Mud | 5E5034 |
  | 11 | Creek | 8C8A80 pebble |

- [ ] Add WadeWater parts: colour 3E8FBF, transparency 0.35, CanCollide, CanQuery and CanTouch false, top +1.0.
- [ ] Add an empty MountainSteps folder.
- [ ] Set the island attributes:
  - IslandVersion "4.0"
  - IslandHalfSize 940
  - IslandWanderLimit 920
  - IslandSpawnPos (88, −0.4, 904)
  - the counts
- [ ] Finish: check counts and data hashes against the manifest, back up the old island, rename the build.
- [ ] Run the stages in Studio Edit (chunked, with task.wait per chunk).
- [ ] Run grass_ambush_install MODE "plan", then "place", on the new island.
- [ ] Commit.

**Acceptance (Studio Edit):**
- The build hashes match the manifest.
- DinoIsland has the folders Ground / Rocks / Trees / TallGrass / BotSpawns (4) / Bots / EdgeWalls (4) / MountainSteps.
- The old island is in the backup folder.
- The islet bridge end stands on Sand.
- No ZZ_ objects.

## Task 3 — Hardpoint layout C · Mode: Logic + Wired (split)
**3a Logic:** HardpointRules 1.4.
- Add M.LAYOUT_C with the five points above.
- Add M.layoutFor(island):
  - LAYOUT_C when island:GetAttribute("IslandVersion") is "4.0" or later and the island switch HardpointLayoutAuto ≠ false;
  - otherwise LAYOUT_B.
- Spec rows: 3.4 → B, 4.0 → C, nil → B, switch false → B.

**3b Wired:** HardpointServer.
- :274 `for i, p in ipairs(H.layoutFor and H.layoutFor(island) or H.LAYOUT_B)`.
- New diagnostic HardpointLayout ("B" / "C").

**Acceptance (Play):**
- Practice match: all 5 points get heights.
- Bots reach each point within the 60 s POINT_TIME.
- The spawn band finds ≥ 8 spots per point (HardpointServer diagnostics).

## Task 4 — briefing + lobby text · Mode: Wired
- EggLoader: POINTS and the map blobs for layout C:
  - five wedge blobs plus the peak;
  - tips "5 POINTS, ONE IN EACH BIOME", "CLIMB TITAN PEAK TO SEE EVERY WEDGE", "WADE THROUGH THE CREEKS".
- The layout is chosen by the ReplicatedStorage attribute IslandMapVersion (set to "4.0" by the installer at edit time). It falls back to B after a 2 s wait.
- PracticeLobby: "HARDPOINT · SUMMIT" becomes "HARDPOINT · BIOME WHEEL" when IslandMapVersion is 4.x.

**Acceptance:** phone and PC screenshots of the briefing for both modes.

## Task 5 — full Play check, then publish on Kepu's word · Mode: Wired
Check in Play:
- island spawn → walk the bridge to the islet → portals;
- 4 bots spawn and wander (each in its half);
- a raptor climbs Titan Peak by jumping;
- a T-Rex walks through a creek and a swamp pool without swimming (no SwimAssist);
- ShakeOff reads Creek as dry;
- filler bots spread;
- practice Hardpoint vs bots runs all 5 points;
- the console has no errors;
- Studio = repo by hash;
- ZZ = 0.

## Deterministic map (new states)

| Condition | Result |
|---|---|
| IslandVersion 4.x + HardpointLayoutAuto ≠ false | Layout C |
| IslandVersion 4.x + HardpointLayoutAuto = false | Layout B points on the new ground: Summit (285, −240) falls in Redwood Giants at ground height (escape hatch only) |
| IslandVersion missing or < 4 | Layout B, as today |
| IslandMapVersion not replicated within 2 s on the client | The briefing shows B (cosmetic only) |
| Dino in WadeWater | Stands on Creek / Mud at top −0.4. Water tests read dry, no swim, ShakeOff is not "in water". |
| Revert | In Studio, move the backup island back to Workspace and rename it. IslandVersion 3.4 → layout B automatically. |

## Red-team result (Kepu 2026-12-15 15:27)
- Kepu picked "Add props now". Stage 1 includes simple stand-in props, placed by the generator and built by the installer:
  - **Ice spires (Frost):** models in Rocks, 3–5 wedge parts, 20–45 tall, colour E8F4FA.
  - **Redwood giants (Redwood):** models in Trees with "Trunk" parts so tree tests see them; trunk 9–12 wide, 70–90 tall, crown D-shaped. They replace the stand-in pines.
  - **Mangrove root arches (Swamp):** models in Trees, made of 4–6 angled "Trunk" root parts and a canopy.
- Part cap raised to 22,000 (test_island_v4 check).
- The other red-team points stand as written: the full Play check before "publish", and undo by moving the backup back.

## Stage 2 (later, separate plan)
- Detailed versions of the Stage 1 stand-in props.
- Mesa table rock faces.
- Biome sounds.
- Possibly slow movement in mud. That is not in Stage 1, because the do-not-touch default applies.

## Red-team (Phase 4.5)
See the chat of 2026-12-15. Decisions are recorded here after Kepu answers.

## Build status (2026-12-15)
- T1 MDA-673 done: generator + test_island_v4 (all PASS); fields are 9 (jungle 3, swamp 2, redwood 2, mesa 2) so the 3 raptor
  bot spawns sit next to fields inside the Raptor zone (the plan text said jungle 6 + swamp 3).
- T2 MDA-674 done in Studio Edit: hashes match per stage, 11 009 parts, 3.4 backed up, ambush grass re-placed.
- T3 MDA-675 done: HardpointRules 1.4 + HardpointServer 1.14; practice match in Studio: layout C, bots on all 5 points.
- T4 MDA-676 code done: EggLoader 1.11 / PracticeLobby 1.10 (briefing screen not looked at on screen yet).
- T5 MDA-677: Studio checks above passed; not checked: a raptor jumping up Titan Peak by hand, real phone, live servers.
  Waiting on Kepu's "publish".
- Island 4.1 (2026-12-15): natural placement rebuild (generator 1.1 / install 1.1), see VERSIONS.
- Island 4.2 (2026-12-15): look pass tools/island_v4_look.luau 1.1 on the 4.1 island (Kepu "Better models", "Keep making it
  better"). Part limit raised from 22 000 to 25 000 (Kepu answer "Raise to 25,000 (Recommended)"); island now 24 769 parts.
  Trunk / Root / Canopy / Leaves boxes unchanged except the 425 mangrove roots (1.1 broom bug mirrored). Not checked by hand:
  a Herrera climbing a dressed tree, phone frame rate with 24 769 parts.
