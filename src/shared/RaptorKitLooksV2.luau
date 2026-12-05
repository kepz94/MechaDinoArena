-- RaptorKitLooksV2 v1.1 (Mecha Dino Arena) — GENERATED from the Blender kit designs (docs/mockups/raptor_kit_v1.0/scripts:
-- k1_models.py + h_common.py + d_parts.py, exported by k_export.py to kit_spec.json, converted to this module). Kepu 2026-12-04
-- 18:00 "do this exact quality pass over all the raptor parts for design, and vfx" -> mockup docs/mockups/raptor_kit_v1.0
-- (Raptor Kit v1.0) -> 19:11 "Okay let's build these". Do not edit the PIECES by hand: change the Blender design, re-export.
-- ServerStorage.DinoArcade.RaptorKitLooksV2 (ModuleScript, server only).
-- Space: RaptorModelData built by DinoModelBuilder and scaled x2 (model pivot = origin, the Raptor faces -Z, +X = its right =
--   the "...L" segments). A row: {key, name, type, seg, rig (false = none), c, rgb (hex), mat, geometry...}; c = x, y, z, or
--   x, y, z + a 3x3 rotation (rows). type "B" box / "S" ball: geometry = size in its own Roblox axes; "C" cylinder: the
--   Blender size (x, y, z), ax (Blender local axis 0/1/2 of its length), r0, r1 (end radii; a cone when they differ, built as
--   a cylinder of the mean radius); "T" ring (torus): the Blender size (its thinnest extent is the axis), built from RING_SEGS
--   boxes; "H" hose: points, radius (cylinders between the points); "E" a pivot (rig) other pieces hang from (no rgb / mat).
-- seg = the body segment the piece rides on (its Model's "Root" part); rig = the pivot it hangs from (built as a group root
--   part "KitGroup_<rig>" joined by a Weld "KitJoint_<rig>" with attribute KitRestC0, so FX scripts can swing / slide it;
--   a Weld, not a Motor6D: IdleAnimation adopts every Motor6D).
-- m: "M" metal, "S" smooth plastic, "N" neon, "G" glass (see-through). rgb = the colour.
-- API: M.dress(char, key, model, opts) -> container Model "KitV2_<key>" (under model) or nil, reason
--   key: "blade" | "thrusters" | "cannon" | "adrenaline" | "shield" | "cloak" | "mine" | "missiles"
--   opts.mounts: {[rigName] = BasePart} - weld that pivot to this part instead of its segment Root (e.g. the Thrusters'
--     swivelling Booster parts, so the new engines swivel with the existing BoostPose).
--   opts.hide: {"Prefix", ...} - BaseParts of model whose name starts with one of these (outside the container) are made
--     invisible (Transparency 1; the old value in attribute KitV2HidT): the old look stays as an invisible anchor so
--     every existing effect / script that finds it by name keeps working.
--   Only on a Raptor (char attribute Species "Raptor", or no Species and a Torso with "Torso_band6", i.e. a Raptor mannequin).
-- Scale: k = Torso.Torso_body.Size.Y / 2.6 (2.6 = its height in this space).
-- v1.1 (Raptor Kit pass 3, Micro Missiles): + the 74 "missiles" rows (Pod_* / Missile*: the left-shoulder launcher pod of
--   docs/mockups/raptor_micro_missiles_v0.3, same export): pivots Pod_Pivot (the pod tilts on its hinge), Pod_ShutterPivot (the
--   front cover flips up), Missile0..3 (each missile in its tube). Everything else as 1.0.
local M = {}
M.Version = "1.1"
M.RING_SEGS = 10
local R0 = {0, 0, 1, 0, 1, 0, -1, 0, 0}
M.SEG_REST = { -- each segment Root's rest frame in this space (all share one rotation)
	Torso = {0, 0, 0}, ArmL = {1.04, -0.5, -3.7}, ArmR = {-1.04, -0.5, -3.7},
	FootL = {1.1, -4.5, 0.9}, FootR = {-1.1, -4.5, 0.9}, Tail2 = {0, 1.303, 5.137},
}
local ROWS = {
{"adrenaline","AD_Bar-10","B","Torso",false,{-.107,2.55,-3.113},0x7b8590,"M",{.04,.95,.04}},
{"adrenaline","AD_Bar-11","B","Torso",false,{-.433,2.55,-3.113},0x7b8590,"M",{.04,.95,.04}},
{"adrenaline","AD_Bar-12","B","Torso",false,{-.433,2.55,-2.787},0x7b8590,"M",{.04,.95,.04}},
{"adrenaline","AD_Bar-13","B","Torso",false,{-.107,2.55,-2.787},0x7b8590,"M",{.04,.95,.04}},
{"adrenaline","AD_Bar10","B","Torso",false,{.433,2.55,-3.113},0x7b8590,"M",{.04,.95,.04}},
{"adrenaline","AD_Bar11","B","Torso",false,{.107,2.55,-3.113},0x7b8590,"M",{.04,.95,.04}},
{"adrenaline","AD_Bar12","B","Torso",false,{.107,2.55,-2.787},0x7b8590,"M",{.04,.95,.04}},
{"adrenaline","AD_Bar13","B","Torso",false,{.433,2.55,-2.787},0x7b8590,"M",{.04,.95,.04}},
{"adrenaline","AD_Base-1","C","Torso",false,{-.27,2,-2.95},0x8e9aa8,"M",{.48,.48,.16},2,.24,.24},
{"adrenaline","AD_Base1","C","Torso",false,{.27,2,-2.95},0x8e9aa8,"M",{.48,.48,.16},2,.24,.24},
{"adrenaline","AD_Cap-1","C","Torso",false,{-.27,3.06,-2.95},0x8e9aa8,"M",{.48,.48,.12},2,.24,.24},
{"adrenaline","AD_Cap1","C","Torso",false,{.27,3.06,-2.95},0x8e9aa8,"M",{.48,.48,.12},2,.24,.24},
{"adrenaline","AD_Cradle","B","Torso",false,{0,1.78,-2.95},0x3a4350,"M",{1.05,.26,1.25}},
{"adrenaline","AD_CradleTrim","B","Torso",false,{0,1.93,-2.95},0x8e9aa8,"M",{.85,.06,1.05}},
{"adrenaline","AD_Fluid-1","C","Torso","AD_FluidRoot-1",{-.27,2.5,-2.95},0x5fd16a,"N",{.34,.34,.8},2,.17,.17},
{"adrenaline","AD_Fluid1","C","Torso","AD_FluidRoot1",{.27,2.5,-2.95},0x5fd16a,"N",{.34,.34,.8},2,.17,.17},
{"adrenaline","AD_FluidRoot-1","E","Torso",false,{-.27,2.1,-2.95}},
{"adrenaline","AD_FluidRoot1","E","Torso",false,{.27,2.1,-2.95}},
{"adrenaline","AD_Glass-1","C","Torso",false,{-.27,2.55,-2.95},0xbff5c8,"G",{.42,.42,.95},2,.21,.21},
{"adrenaline","AD_Glass1","C","Torso",false,{.27,2.55,-2.95},0xbff5c8,"G",{.42,.42,.95},2,.21,.21},
{"adrenaline","AD_Hose-1","H","Torso",false,{0,0,0},0x1d2129,"S",{{-.27,1.95,-3.45},{-.3,2.05,-3.9},{-.28,1.75,-4.3},{-.22,1.35,-4.55}},.07},
{"adrenaline","AD_Hose1","H","Torso",false,{0,0,0},0x1d2129,"S",{{.27,1.95,-3.45},{.3,2.05,-3.9},{.28,1.75,-4.3},{.22,1.35,-4.55}},.07},
{"adrenaline","AD_Knob-1","C","Torso","AD_Plunger-1",{-.27,3.55,-2.95},0xf0463c,"N",{.26,.26,.1},2,.13,.13},
{"adrenaline","AD_Knob1","C","Torso","AD_Plunger1",{.27,3.55,-2.95},0xf0463c,"N",{.26,.26,.1},2,.13,.13},
{"adrenaline","AD_Plunger-1","E","Torso",false,{-.27,3.12,-2.95}},
{"adrenaline","AD_Plunger1","E","Torso",false,{.27,3.12,-2.95}},
{"adrenaline","AD_Port","B","Torso",false,{0,1.3,-4.5},0x3a4350,"M",{.7,.3,.3}},
{"adrenaline","AD_Rod-1","C","Torso","AD_Plunger-1",{-.27,3.3,-2.95},0xc9d2dc,"M",{.1,.1,.42},2,.05,.05},
{"adrenaline","AD_Rod1","C","Torso","AD_Plunger1",{.27,3.3,-2.95},0xc9d2dc,"M",{.1,.1,.42},2,.05,.05},
{"blade","BC_BladeL0_0","B","ArmL",false,{1.04,-3.246,-5.345,1,0,0,0,.951,.309,0,-.309,.951},0xc9d2dc,"M",{.075,.2,.62}},
{"blade","BC_BladeL0_0e","B","ArmL",false,{1.04,-3.326,-5.319,1,0,0,0,.951,.309,0,-.309,.951},0xff5a3c,"N",{.081,.056,.601}},
{"blade","BC_BladeL0_1","B","ArmL",false,{1.04,-3.514,-5.86,1,0,0,0,.788,.616,0,-.616,.788},0xc9d2dc,"M",{.075,.16,.56}},
{"blade","BC_BladeL0_1e","B","ArmL",false,{1.04,-3.567,-5.819,1,0,0,0,.788,.616,0,-.616,.788},0xff5a3c,"N",{.081,.045,.543}},
{"blade","BC_BladeL0_2","B","ArmL",false,{1.04,-3.893,-6.182,1,0,0,0,.438,.899,0,-.899,.438},0xc9d2dc,"M",{.075,.12,.46}},
{"blade","BC_BladeL0_2e","B","ArmL",false,{1.04,-3.915,-6.136,1,0,0,0,.438,.899,0,-.899,.438},0xff5a3c,"N",{.081,.035,.446}},
{"blade","BC_BladeL0_tip","B","ArmL",false,{1.04,-4.162,-6.265,1,0,0,0,.104,.995,0,-.995,.104},0xff5a3c,"N",{.068,.072,.18}},
{"blade","BC_BladeL1_0","B","ArmL",false,{1.24,-3.246,-5.345,1,0,0,0,.951,.309,0,-.309,.951},0xc9d2dc,"M",{.075,.2,.62}},
{"blade","BC_BladeL1_0e","B","ArmL",false,{1.24,-3.326,-5.319,1,0,0,0,.951,.309,0,-.309,.951},0xff5a3c,"N",{.081,.056,.601}},
{"blade","BC_BladeL1_1","B","ArmL",false,{1.24,-3.514,-5.86,1,0,0,0,.788,.616,0,-.616,.788},0xc9d2dc,"M",{.075,.16,.56}},
{"blade","BC_BladeL1_1e","B","ArmL",false,{1.24,-3.567,-5.819,1,0,0,0,.788,.616,0,-.616,.788},0xff5a3c,"N",{.081,.045,.543}},
{"blade","BC_BladeL1_2","B","ArmL",false,{1.24,-3.893,-6.182,1,0,0,0,.438,.899,0,-.899,.438},0xc9d2dc,"M",{.075,.12,.46}},
{"blade","BC_BladeL1_2e","B","ArmL",false,{1.24,-3.915,-6.136,1,0,0,0,.438,.899,0,-.899,.438},0xff5a3c,"N",{.081,.035,.446}},
{"blade","BC_BladeL1_tip","B","ArmL",false,{1.24,-4.162,-6.265,1,0,0,0,.104,.995,0,-.995,.104},0xff5a3c,"N",{.068,.072,.18}},
{"blade","BC_BladeL2_0","B","ArmL",false,{1.44,-3.246,-5.345,1,0,0,0,.951,.309,0,-.309,.951},0xc9d2dc,"M",{.075,.2,.62}},
{"blade","BC_BladeL2_0e","B","ArmL",false,{1.44,-3.326,-5.319,1,0,0,0,.951,.309,0,-.309,.951},0xff5a3c,"N",{.081,.056,.601}},
{"blade","BC_BladeL2_1","B","ArmL",false,{1.44,-3.514,-5.86,1,0,0,0,.788,.616,0,-.616,.788},0xc9d2dc,"M",{.075,.16,.56}},
{"blade","BC_BladeL2_1e","B","ArmL",false,{1.44,-3.567,-5.819,1,0,0,0,.788,.616,0,-.616,.788},0xff5a3c,"N",{.081,.045,.543}},
{"blade","BC_BladeL2_2","B","ArmL",false,{1.44,-3.893,-6.182,1,0,0,0,.438,.899,0,-.899,.438},0xc9d2dc,"M",{.075,.12,.46}},
{"blade","BC_BladeL2_2e","B","ArmL",false,{1.44,-3.915,-6.136,1,0,0,0,.438,.899,0,-.899,.438},0xff5a3c,"N",{.081,.035,.446}},
{"blade","BC_BladeL2_tip","B","ArmL",false,{1.44,-4.162,-6.265,1,0,0,0,.104,.995,0,-.995,.104},0xff5a3c,"N",{.068,.072,.18}},
{"blade","BC_BladeR0_0","B","ArmR",false,{-1.44,-3.246,-5.345,1,0,0,0,.951,.309,0,-.309,.951},0xc9d2dc,"M",{.075,.2,.62}},
{"blade","BC_BladeR0_0e","B","ArmR",false,{-1.44,-3.326,-5.319,1,0,0,0,.951,.309,0,-.309,.951},0xff5a3c,"N",{.081,.056,.601}},
{"blade","BC_BladeR0_1","B","ArmR",false,{-1.44,-3.514,-5.86,1,0,0,0,.788,.616,0,-.616,.788},0xc9d2dc,"M",{.075,.16,.56}},
{"blade","BC_BladeR0_1e","B","ArmR",false,{-1.44,-3.567,-5.819,1,0,0,0,.788,.616,0,-.616,.788},0xff5a3c,"N",{.081,.045,.543}},
{"blade","BC_BladeR0_2","B","ArmR",false,{-1.44,-3.893,-6.182,1,0,0,0,.438,.899,0,-.899,.438},0xc9d2dc,"M",{.075,.12,.46}},
{"blade","BC_BladeR0_2e","B","ArmR",false,{-1.44,-3.915,-6.136,1,0,0,0,.438,.899,0,-.899,.438},0xff5a3c,"N",{.081,.035,.446}},
{"blade","BC_BladeR0_tip","B","ArmR",false,{-1.44,-4.162,-6.265,1,0,0,0,.104,.995,0,-.995,.104},0xff5a3c,"N",{.068,.072,.18}},
{"blade","BC_BladeR1_0","B","ArmR",false,{-1.24,-3.246,-5.345,1,0,0,0,.951,.309,0,-.309,.951},0xc9d2dc,"M",{.075,.2,.62}},
{"blade","BC_BladeR1_0e","B","ArmR",false,{-1.24,-3.326,-5.319,1,0,0,0,.951,.309,0,-.309,.951},0xff5a3c,"N",{.081,.056,.601}},
{"blade","BC_BladeR1_1","B","ArmR",false,{-1.24,-3.514,-5.86,1,0,0,0,.788,.616,0,-.616,.788},0xc9d2dc,"M",{.075,.16,.56}},
{"blade","BC_BladeR1_1e","B","ArmR",false,{-1.24,-3.567,-5.819,1,0,0,0,.788,.616,0,-.616,.788},0xff5a3c,"N",{.081,.045,.543}},
{"blade","BC_BladeR1_2","B","ArmR",false,{-1.24,-3.893,-6.182,1,0,0,0,.438,.899,0,-.899,.438},0xc9d2dc,"M",{.075,.12,.46}},
{"blade","BC_BladeR1_2e","B","ArmR",false,{-1.24,-3.915,-6.136,1,0,0,0,.438,.899,0,-.899,.438},0xff5a3c,"N",{.081,.035,.446}},
{"blade","BC_BladeR1_tip","B","ArmR",false,{-1.24,-4.162,-6.265,1,0,0,0,.104,.995,0,-.995,.104},0xff5a3c,"N",{.068,.072,.18}},
{"blade","BC_BladeR2_0","B","ArmR",false,{-1.04,-3.246,-5.345,1,0,0,0,.951,.309,0,-.309,.951},0xc9d2dc,"M",{.075,.2,.62}},
{"blade","BC_BladeR2_0e","B","ArmR",false,{-1.04,-3.326,-5.319,1,0,0,0,.951,.309,0,-.309,.951},0xff5a3c,"N",{.081,.056,.601}},
{"blade","BC_BladeR2_1","B","ArmR",false,{-1.04,-3.514,-5.86,1,0,0,0,.788,.616,0,-.616,.788},0xc9d2dc,"M",{.075,.16,.56}},
{"blade","BC_BladeR2_1e","B","ArmR",false,{-1.04,-3.567,-5.819,1,0,0,0,.788,.616,0,-.616,.788},0xff5a3c,"N",{.081,.045,.543}},
{"blade","BC_BladeR2_2","B","ArmR",false,{-1.04,-3.893,-6.182,1,0,0,0,.438,.899,0,-.899,.438},0xc9d2dc,"M",{.075,.12,.46}},
{"blade","BC_BladeR2_2e","B","ArmR",false,{-1.04,-3.915,-6.136,1,0,0,0,.438,.899,0,-.899,.438},0xff5a3c,"N",{.081,.035,.446}},
{"blade","BC_BladeR2_tip","B","ArmR",false,{-1.04,-4.162,-6.265,1,0,0,0,.104,.995,0,-.995,.104},0xff5a3c,"N",{.068,.072,.18}},
{"blade","BC_GauntletL","B","ArmL",false,{1.24,-2.25,-4.42,1,0,0,0,.906,-.423,0,.423,.906},0x3a4350,"M",{.66,1.05,.62}},
{"blade","BC_GauntletLightL","B","ArmL",false,{1.62,-2.15,-4.38,1,0,0,0,.906,-.423,0,.423,.906},0xff5a3c,"N",{.03,.55,.08}},
{"blade","BC_GauntletLightR","B","ArmR",false,{-1.62,-2.15,-4.38,1,0,0,0,.906,-.423,0,.423,.906},0xff5a3c,"N",{.03,.55,.08}},
{"blade","BC_GauntletPlateL","B","ArmL",false,{1.58,-2.25,-4.42,1,0,0,0,.906,-.423,0,.423,.906},0x8e9aa8,"M",{.06,.85,.5}},
{"blade","BC_GauntletPlateR","B","ArmR",false,{-1.58,-2.25,-4.42,1,0,0,0,.906,-.423,0,.423,.906},0x8e9aa8,"M",{.06,.85,.5}},
{"blade","BC_GauntletR","B","ArmR",false,{-1.24,-2.25,-4.42,1,0,0,0,.906,-.423,0,.423,.906},0x3a4350,"M",{.66,1.05,.62}},
{"blade","BC_KnuckleL","B","ArmL",false,{1.24,-3.05,-4.95},0x7b8590,"M",{.7,.42,.36}},
{"blade","BC_KnuckleR","B","ArmR",false,{-1.24,-3.05,-4.95},0x7b8590,"M",{.7,.42,.36}},
{"blade","BC_SickleL_0","B","FootL",false,{.8,-5.565,-.349,1,0,0,0,.469,-.883,0,.883,.469},0xc9d2dc,"M",{.09,.24,.42}},
{"blade","BC_SickleL_0e","B","FootL",false,{.8,-5.612,-.438,1,0,0,0,.469,-.883,0,.883,.469},0xff5a3c,"N",{.097,.067,.407}},
{"blade","BC_SickleL_1","B","FootL",false,{.8,-5.294,-.639,1,0,0,0,.913,-.407,0,.407,.913},0xc9d2dc,"M",{.09,.2,.42}},
{"blade","BC_SickleL_1e","B","FootL",false,{.8,-5.37,-.673,1,0,0,0,.913,-.407,0,.407,.913},0xff5a3c,"N",{.097,.056,.407}},
{"blade","BC_SickleL_2","B","FootL",false,{.8,-5.264,-1.002,1,0,0,0,.951,.309,0,-.309,.951},0xc9d2dc,"M",{.09,.15,.36}},
{"blade","BC_SickleL_2e","B","FootL",false,{.8,-5.324,-.983,1,0,0,0,.951,.309,0,-.309,.951},0xff5a3c,"N",{.097,.042,.349}},
{"blade","BC_SickleL_tip","B","FootL",false,{.8,-5.38,-1.202,1,0,0,0,.788,.616,0,-.616,.788},0xff5a3c,"N",{.081,.09,.18}},
{"blade","BC_SickleR_0","B","FootR",false,{-.8,-5.565,-.349,1,0,0,0,.469,-.883,0,.883,.469},0xc9d2dc,"M",{.09,.24,.42}},
{"blade","BC_SickleR_0e","B","FootR",false,{-.8,-5.612,-.438,1,0,0,0,.469,-.883,0,.883,.469},0xff5a3c,"N",{.097,.067,.407}},
{"blade","BC_SickleR_1","B","FootR",false,{-.8,-5.294,-.639,1,0,0,0,.913,-.407,0,.407,.913},0xc9d2dc,"M",{.09,.2,.42}},
{"blade","BC_SickleR_1e","B","FootR",false,{-.8,-5.37,-.673,1,0,0,0,.913,-.407,0,.407,.913},0xff5a3c,"N",{.097,.056,.407}},
{"blade","BC_SickleR_2","B","FootR",false,{-.8,-5.264,-1.002,1,0,0,0,.951,.309,0,-.309,.951},0xc9d2dc,"M",{.09,.15,.36}},
{"blade","BC_SickleR_2e","B","FootR",false,{-.8,-5.324,-.983,1,0,0,0,.951,.309,0,-.309,.951},0xff5a3c,"N",{.097,.042,.349}},
{"blade","BC_SickleR_tip","B","FootR",false,{-.8,-5.38,-1.202,1,0,0,0,.788,.616,0,-.616,.788},0xff5a3c,"N",{.081,.09,.18}},
{"blade","BC_ToeL0","B","FootL",false,{.84,-6.5,-1.18,1,0,0,0,.951,.309,0,-.309,.951},0xc9d2dc,"M",{.15,.16,.42}},
{"blade","BC_ToeL1","B","FootL",false,{1.1,-6.5,-1.18,1,0,0,0,.951,.309,0,-.309,.951},0xc9d2dc,"M",{.15,.16,.42}},
{"blade","BC_ToeL2","B","FootL",false,{1.36,-6.5,-1.18,1,0,0,0,.951,.309,0,-.309,.951},0xc9d2dc,"M",{.15,.16,.42}},
{"blade","BC_ToeR0","B","FootR",false,{-1.36,-6.5,-1.18,1,0,0,0,.951,.309,0,-.309,.951},0xc9d2dc,"M",{.15,.16,.42}},
{"blade","BC_ToeR1","B","FootR",false,{-1.1,-6.5,-1.18,1,0,0,0,.951,.309,0,-.309,.951},0xc9d2dc,"M",{.15,.16,.42}},
{"blade","BC_ToeR2","B","FootR",false,{-.84,-6.5,-1.18,1,0,0,0,.951,.309,0,-.309,.951},0xc9d2dc,"M",{.15,.16,.42}},
{"blade","BC_ToeTipL0","B","FootL",false,{.84,-6.6,-1.42,1,0,0,0,.866,.5,0,-.5,.866},0xff5a3c,"N",{.16,.1,.16}},
{"blade","BC_ToeTipL1","B","FootL",false,{1.1,-6.6,-1.42,1,0,0,0,.866,.5,0,-.5,.866},0xff5a3c,"N",{.16,.1,.16}},
{"blade","BC_ToeTipL2","B","FootL",false,{1.36,-6.6,-1.42,1,0,0,0,.866,.5,0,-.5,.866},0xff5a3c,"N",{.16,.1,.16}},
{"blade","BC_ToeTipR0","B","FootR",false,{-1.36,-6.6,-1.42,1,0,0,0,.866,.5,0,-.5,.866},0xff5a3c,"N",{.16,.1,.16}},
{"blade","BC_ToeTipR1","B","FootR",false,{-1.1,-6.6,-1.42,1,0,0,0,.866,.5,0,-.5,.866},0xff5a3c,"N",{.16,.1,.16}},
{"blade","BC_ToeTipR2","B","FootR",false,{-.84,-6.6,-1.42,1,0,0,0,.866,.5,0,-.5,.866},0xff5a3c,"N",{.16,.1,.16}},
{"cloak","CL_LensL0","C","Torso",false,{-1.28,.73,.6},0x5ff3ff,"N",{.06,.3,.26},0,.15,.15},
{"cloak","CL_LensL1","C","Torso",false,{-1.28,.73,-.05},0x5ff3ff,"N",{.06,.3,.26},0,.15,.15},
{"cloak","CL_LensL2","C","Torso",false,{-1.28,.73,-.7},0x5ff3ff,"N",{.06,.3,.26},0,.15,.15},
{"cloak","CL_LensL3","C","Torso",false,{-1.28,.73,-1.35},0x5ff3ff,"N",{.06,.3,.26},0,.15,.15},
{"cloak","CL_LensL4","C","Torso",false,{-1.28,.73,-2},0x5ff3ff,"N",{.06,.3,.26},0,.15,.15},
{"cloak","CL_LensR0","C","Torso",false,{1.28,.73,.6},0x5ff3ff,"N",{.06,.3,.26},0,.15,.15},
{"cloak","CL_LensR1","C","Torso",false,{1.28,.73,-.05},0x5ff3ff,"N",{.06,.3,.26},0,.15,.15},
{"cloak","CL_LensR2","C","Torso",false,{1.28,.73,-.7},0x5ff3ff,"N",{.06,.3,.26},0,.15,.15},
{"cloak","CL_LensR3","C","Torso",false,{1.28,.73,-1.35},0x5ff3ff,"N",{.06,.3,.26},0,.15,.15},
{"cloak","CL_LensR4","C","Torso",false,{1.28,.73,-2},0x5ff3ff,"N",{.06,.3,.26},0,.15,.15},
{"cloak","CL_Mast","C","Torso",false,{0,2.05,1.75},0x8e9aa8,"M",{.08,.08,.8},2,.04,.04},
{"cloak","CL_MastBase","B","Torso",false,{0,1.62,1.75},0x3a4350,"M",{.34,.16,.4}},
{"cloak","CL_MastTip","S","Torso",false,{0,2.48,1.75},0x5ff3ff,"N",{.152,.16,.16}},
{"cloak","CL_RailL","B","Torso",false,{-1.21,.75,-.7},0x3a4350,"M",{.12,.36,3.2}},
{"cloak","CL_RailR","B","Torso",false,{1.21,.75,-.7},0x3a4350,"M",{.12,.36,3.2}},
{"cloak","CL_RailTrimL","B","Torso",false,{-1.27,.93,-.7},0x8e9aa8,"M",{.04,.04,3}},
{"cloak","CL_RailTrimR","B","Torso",false,{1.27,.93,-.7},0x8e9aa8,"M",{.04,.04,3}},
{"missiles","Missile0","E","Torso","Pod_Pivot",{-2.34,2.59,-1.89}},
{"missiles","Missile0_Band","C","Torso","Missile0",{-2.34,2.59,-2.14},0x7fe9ff,"N",{.27,.06,.27},1,.135,.135},
{"missiles","Missile0_Body","C","Torso","Missile0",{-2.34,2.59,-1.89},0xc9d2dc,"M",{.26,.78,.26},1,.13,.13},
{"missiles","Missile0_Fin0","B","Torso","Missile0",{-2.22,2.71,-1.59,.7071,.7071,0,-.7071,.7071,0,0,0,1},0x3a4350,"M",{.05,.14,.22}},
{"missiles","Missile0_Fin1","B","Torso","Missile0",{-2.46,2.71,-1.59,.7071,-.7071,0,.7071,.7071,0,0,0,1},0x3a4350,"M",{.05,.14,.22}},
{"missiles","Missile0_Fin2","B","Torso","Missile0",{-2.46,2.47,-1.59,-.7071,-.7071,0,.7071,-.7071,0,0,0,1},0x3a4350,"M",{.05,.14,.22}},
{"missiles","Missile0_Fin3","B","Torso","Missile0",{-2.22,2.47,-1.59,-.7071,.7071,0,-.7071,-.7071,0,0,0,1},0x3a4350,"M",{.05,.14,.22}},
{"missiles","Missile0_Nose","C","Torso","Missile0",{-2.34,2.59,-2.39},0xf0463c,"N",{.26,.24,.26},1,.13,.02},
{"missiles","Missile0_Nozzle","C","Torso","Missile0",{-2.34,2.59,-1.46},0x2b2f35,"M",{.22,.1,.22},1,.09,.11},
{"missiles","Missile1","E","Torso","Pod_Pivot",{-1.76,2.59,-1.89}},
{"missiles","Missile1_Band","C","Torso","Missile1",{-1.76,2.59,-2.14},0x7fe9ff,"N",{.27,.06,.27},1,.135,.135},
{"missiles","Missile1_Body","C","Torso","Missile1",{-1.76,2.59,-1.89},0xc9d2dc,"M",{.26,.78,.26},1,.13,.13},
{"missiles","Missile1_Fin0","B","Torso","Missile1",{-1.64,2.71,-1.59,.7071,.7071,0,-.7071,.7071,0,0,0,1},0x3a4350,"M",{.05,.14,.22}},
{"missiles","Missile1_Fin1","B","Torso","Missile1",{-1.88,2.71,-1.59,.7071,-.7071,0,.7071,.7071,0,0,0,1},0x3a4350,"M",{.05,.14,.22}},
{"missiles","Missile1_Fin2","B","Torso","Missile1",{-1.88,2.47,-1.59,-.7071,-.7071,0,.7071,-.7071,0,0,0,1},0x3a4350,"M",{.05,.14,.22}},
{"missiles","Missile1_Fin3","B","Torso","Missile1",{-1.64,2.47,-1.59,-.7071,.7071,0,-.7071,-.7071,0,0,0,1},0x3a4350,"M",{.05,.14,.22}},
{"missiles","Missile1_Nose","C","Torso","Missile1",{-1.76,2.59,-2.39},0xf0463c,"N",{.26,.24,.26},1,.13,.02},
{"missiles","Missile1_Nozzle","C","Torso","Missile1",{-1.76,2.59,-1.46},0x2b2f35,"M",{.22,.1,.22},1,.09,.11},
{"missiles","Missile2","E","Torso","Pod_Pivot",{-2.34,2.05,-1.89}},
{"missiles","Missile2_Band","C","Torso","Missile2",{-2.34,2.05,-2.14},0x7fe9ff,"N",{.27,.06,.27},1,.135,.135},
{"missiles","Missile2_Body","C","Torso","Missile2",{-2.34,2.05,-1.89},0xc9d2dc,"M",{.26,.78,.26},1,.13,.13},
{"missiles","Missile2_Fin0","B","Torso","Missile2",{-2.22,2.17,-1.59,.7071,.7071,0,-.7071,.7071,0,0,0,1},0x3a4350,"M",{.05,.14,.22}},
{"missiles","Missile2_Fin1","B","Torso","Missile2",{-2.46,2.17,-1.59,.7071,-.7071,0,.7071,.7071,0,0,0,1},0x3a4350,"M",{.05,.14,.22}},
{"missiles","Missile2_Fin2","B","Torso","Missile2",{-2.46,1.93,-1.59,-.7071,-.7071,0,.7071,-.7071,0,0,0,1},0x3a4350,"M",{.05,.14,.22}},
{"missiles","Missile2_Fin3","B","Torso","Missile2",{-2.22,1.93,-1.59,-.7071,.7071,0,-.7071,-.7071,0,0,0,1},0x3a4350,"M",{.05,.14,.22}},
{"missiles","Missile2_Nose","C","Torso","Missile2",{-2.34,2.05,-2.39},0xf0463c,"N",{.26,.24,.26},1,.13,.02},
{"missiles","Missile2_Nozzle","C","Torso","Missile2",{-2.34,2.05,-1.46},0x2b2f35,"M",{.22,.1,.22},1,.09,.11},
{"missiles","Missile3","E","Torso","Pod_Pivot",{-1.76,2.05,-1.89}},
{"missiles","Missile3_Band","C","Torso","Missile3",{-1.76,2.05,-2.14},0x7fe9ff,"N",{.27,.06,.27},1,.135,.135},
{"missiles","Missile3_Body","C","Torso","Missile3",{-1.76,2.05,-1.89},0xc9d2dc,"M",{.26,.78,.26},1,.13,.13},
{"missiles","Missile3_Fin0","B","Torso","Missile3",{-1.64,2.17,-1.59,.7071,.7071,0,-.7071,.7071,0,0,0,1},0x3a4350,"M",{.05,.14,.22}},
{"missiles","Missile3_Fin1","B","Torso","Missile3",{-1.88,2.17,-1.59,.7071,-.7071,0,.7071,.7071,0,0,0,1},0x3a4350,"M",{.05,.14,.22}},
{"missiles","Missile3_Fin2","B","Torso","Missile3",{-1.88,1.93,-1.59,-.7071,-.7071,0,.7071,-.7071,0,0,0,1},0x3a4350,"M",{.05,.14,.22}},
{"missiles","Missile3_Fin3","B","Torso","Missile3",{-1.64,1.93,-1.59,-.7071,.7071,0,-.7071,-.7071,0,0,0,1},0x3a4350,"M",{.05,.14,.22}},
{"missiles","Missile3_Nose","C","Torso","Missile3",{-1.76,2.05,-2.39},0xf0463c,"N",{.26,.24,.26},1,.13,.02},
{"missiles","Missile3_Nozzle","C","Torso","Missile3",{-1.76,2.05,-1.46},0x2b2f35,"M",{.22,.1,.22},1,.09,.11},
{"missiles","Pod_AmmoLight0","B","Torso","Pod_Pivot",{-2.785,2.1,-.2},0xf0463c,"N",{.04,.16,.16}},
{"missiles","Pod_AmmoLight1","B","Torso","Pod_Pivot",{-2.785,2.1,-.48},0xf0463c,"N",{.04,.16,.16}},
{"missiles","Pod_AmmoLight2","B","Torso","Pod_Pivot",{-2.785,2.1,-.76},0xf0463c,"N",{.04,.16,.16}},
{"missiles","Pod_AmmoLight3","B","Torso","Pod_Pivot",{-2.785,2.1,-1.04},0xf0463c,"N",{.04,.16,.16}},
{"missiles","Pod_Bracket","B","Torso",false,{-1.5,1.34,-.75},0x3a4350,"M",{.62,.42,1.5}},
{"missiles","Pod_BracketCap","B","Torso",false,{-1.5,1.58,-.75},0x7b8590,"M",{.66,.08,1.2}},
{"missiles","Pod_FaceFrame","B","Torso","Pod_Pivot",{-2.05,2.32,-2.16},0x2b2f35,"M",{1.29,1.19,.12}},
{"missiles","Pod_HingeBarrel","C","Torso",false,{-2.05,1.695,.15},0x8e9aa8,"M",{1.42,.4,.4},0,.2,.2},
{"missiles","Pod_HingeCapO","C","Torso",false,{-2.78,1.695,.15},0x7fe9ff,"N",{.06,.28,.28},0,.14,.14},
{"missiles","Pod_Pivot","E","Torso",false,{-2.05,1.695,.15}},
{"missiles","Pod_Rear","B","Torso","Pod_Pivot",{-2.05,2.37,.35},0x2b2f35,"M",{1.05,.8,.12}},
{"missiles","Pod_Shell","B","Torso","Pod_Pivot",{-2.05,2.32,-.95},0x3a4350,"M",{1.25,1.15,2.5}},
{"missiles","Pod_Shutter","B","Torso","Pod_ShutterPivot",{-2.05,2.32,-2.42},0x3a4350,"M",{1.31,1.17,.09}},
{"missiles","Pod_ShutterChev1","B","Torso","Pod_ShutterPivot",{-2.23,2.32,-2.51,.866,.5,0,-.5,.866,0,0,0,1},0xf0463c,"N",{.09,.55,.03}},
{"missiles","Pod_ShutterChev2","B","Torso","Pod_ShutterPivot",{-1.87,2.32,-2.51,.866,-.5,0,.5,.866,0,0,0,1},0xf0463c,"N",{.09,.55,.03}},
{"missiles","Pod_ShutterPivot","E","Torso","Pod_Pivot",{-2.05,2.915,-2.4}},
{"missiles","Pod_ShutterPlate","B","Torso","Pod_ShutterPivot",{-2.05,2.32,-2.48},0x7b8590,"M",{1,.85,.04}},
{"missiles","Pod_SideChevron","B","Torso","Pod_Pivot",{-2.785,2.1,-1.5},0xf0463c,"N",{.04,.1,.5}},
{"missiles","Pod_SidePlate","B","Torso","Pod_Pivot",{-2.725,2.32,-.9},0x8e9aa8,"M",{.1,.95,2.1}},
{"missiles","Pod_SideStrip","B","Torso","Pod_Pivot",{-2.785,2.5,-.9},0x7fe9ff,"N",{.04,.07,1.8}},
{"missiles","Pod_Strut","B","Torso",false,{-1.78,1.55,-.2},0x2b2f35,"M",{.26,.6,.3}},
{"missiles","Pod_TopArmor","B","Torso","Pod_Pivot",{-2.05,2.955,-.85},0x7b8590,"M",{1.37,.12,2.2}},
{"missiles","Pod_TopRidge","B","Torso","Pod_Pivot",{-2.05,3.055,-.85},0x8e9aa8,"M",{.3,.1,1.9}},
{"missiles","Pod_Tube0","C","Torso","Pod_Pivot",{-2.34,2.59,-2.24},0x8e9aa8,"M",{.44,.22,.44},1,.22,.22},
{"missiles","Pod_Tube1","C","Torso","Pod_Pivot",{-1.76,2.59,-2.24},0x8e9aa8,"M",{.44,.22,.44},1,.22,.22},
{"missiles","Pod_Tube2","C","Torso","Pod_Pivot",{-2.34,2.05,-2.24},0x8e9aa8,"M",{.44,.22,.44},1,.22,.22},
{"missiles","Pod_Tube3","C","Torso","Pod_Pivot",{-1.76,2.05,-2.24},0x8e9aa8,"M",{.44,.22,.44},1,.22,.22},
{"missiles","Pod_TubeHole0","C","Torso","Pod_Pivot",{-2.34,2.59,-2.26},0x0d1118,"S",{.34,.22,.34},1,.17,.17},
{"missiles","Pod_TubeHole1","C","Torso","Pod_Pivot",{-1.76,2.59,-2.26},0x0d1118,"S",{.34,.22,.34},1,.17,.17},
{"missiles","Pod_TubeHole2","C","Torso","Pod_Pivot",{-2.34,2.05,-2.26},0x0d1118,"S",{.34,.22,.34},1,.17,.17},
{"missiles","Pod_TubeHole3","C","Torso","Pod_Pivot",{-1.76,2.05,-2.26},0x0d1118,"S",{.34,.22,.34},1,.17,.17},
{"missiles","Pod_TubeRing0","T","Torso","Pod_Pivot",{-2.34,2.59,-2.36},0x7fe9ff,"N",{.47,.067,.47}},
{"missiles","Pod_TubeRing1","T","Torso","Pod_Pivot",{-1.76,2.59,-2.36},0x7fe9ff,"N",{.47,.067,.47}},
{"missiles","Pod_TubeRing2","T","Torso","Pod_Pivot",{-2.34,2.05,-2.36},0x7fe9ff,"N",{.47,.067,.47}},
{"missiles","Pod_TubeRing3","T","Torso","Pod_Pivot",{-1.76,2.05,-2.36},0x7fe9ff,"N",{.47,.067,.47}},
{"missiles","Pod_Vent0","B","Torso","Pod_Pivot",{-2.05,2.14,.42},0xff8a2a,"S",{.9,.08,.04}},
{"missiles","Pod_Vent1","B","Torso","Pod_Pivot",{-2.05,2.34,.42},0xff8a2a,"S",{.9,.08,.04}},
{"missiles","Pod_Vent2","B","Torso","Pod_Pivot",{-2.05,2.54,.42},0xff8a2a,"S",{.9,.08,.04}},
{"cannon","SC_Barrel","C","Torso","SC_Pivot",{1.95,1.3,-4.5},0x8e9aa8,"M",{.56,4.2,.56},1,.28,.28},
{"cannon","SC_Cell0","B","Torso","SC_Pivot",{2.48,1.2,-1.1},0x7fe9ff,"N",{.04,.46,.32}},
{"cannon","SC_Cell1","B","Torso","SC_Pivot",{2.48,1.2,-1.52},0x7fe9ff,"N",{.04,.46,.32}},
{"cannon","SC_Cell2","B","Torso","SC_Pivot",{2.48,1.2,-1.94},0x7fe9ff,"N",{.04,.46,.32}},
{"cannon","SC_CellFrame","B","Torso","SC_Pivot",{2.44,1.2,-1.55},0x2b2f35,"M",{.06,.6,1.25}},
{"cannon","SC_Coil0","T","Torso","SC_Pivot",{1.95,1.3,-3.16},0x7fe9ff,"N",{.84,.114,.84}},
{"cannon","SC_Coil1","T","Torso","SC_Pivot",{1.95,1.3,-3.96},0x7fe9ff,"N",{.84,.114,.84}},
{"cannon","SC_Coil2","T","Torso","SC_Pivot",{1.95,1.3,-4.76},0x7fe9ff,"N",{.84,.114,.84}},
{"cannon","SC_Coil3","T","Torso","SC_Pivot",{1.95,1.3,-5.56},0x7fe9ff,"N",{.84,.114,.84}},
{"cannon","SC_Collar0","C","Torso","SC_Pivot",{1.95,1.3,-3},0x3a4350,"M",{.72,.16,.72},1,.36,.36},
{"cannon","SC_Collar1","C","Torso","SC_Pivot",{1.95,1.3,-3.8},0x3a4350,"M",{.72,.16,.72},1,.36,.36},
{"cannon","SC_Collar2","C","Torso","SC_Pivot",{1.95,1.3,-4.6},0x3a4350,"M",{.72,.16,.72},1,.36,.36},
{"cannon","SC_Collar3","C","Torso","SC_Pivot",{1.95,1.3,-5.4},0x3a4350,"M",{.72,.16,.72},1,.36,.36},
{"cannon","SC_Housing","B","Torso","SC_Pivot",{1.95,1.2,-1.6},0x3a4350,"M",{.95,1,1.6}},
{"cannon","SC_Muzzle","C","Torso","SC_Pivot",{1.95,1.3,-6.62},0x3a4350,"M",{.84,.3,.84},1,.42,.42},
{"cannon","SC_Pivot","E","Torso",false,{1.95,1.2,-1.4}},
{"cannon","SC_Prong0","B","Torso","SC_Pivot",{1.95,1.62,-7.05},0x7b8590,"M",{.1,.1,.7}},
{"cannon","SC_Prong1","B","Torso","SC_Pivot",{1.673,1.14,-7.05},0x7b8590,"M",{.1,.1,.7}},
{"cannon","SC_Prong2","B","Torso","SC_Pivot",{2.227,1.14,-7.05},0x7b8590,"M",{.1,.1,.7}},
{"cannon","SC_ProngTip0","B","Torso","SC_Pivot",{1.95,1.62,-7.42},0xbff6ff,"N",{.12,.12,.12}},
{"cannon","SC_ProngTip1","B","Torso","SC_Pivot",{1.673,1.14,-7.42},0xbff6ff,"N",{.12,.12,.12}},
{"cannon","SC_ProngTip2","B","Torso","SC_Pivot",{2.227,1.14,-7.42},0xbff6ff,"N",{.12,.12,.12}},
{"cannon","SC_Saddle","B","Torso",false,{1.32,.95,-1.7},0x3a4350,"M",{.42,.7,1}},
{"cannon","SC_TopPlate","B","Torso","SC_Pivot",{1.95,1.74,-1.5},0x7b8590,"M",{1,.1,1.2}},
{"shield","SH_FinHingeL0","E","Torso",false,{-1.3,1.06,-2.65}},
{"shield","SH_FinHingeL1","E","Torso",false,{-1.3,1.06,-3.15}},
{"shield","SH_FinHingeR0","E","Torso",false,{1.3,1.06,-2.65}},
{"shield","SH_FinHingeR1","E","Torso",false,{1.3,1.06,-3.15}},
{"shield","SH_FinL0","B","Torso","SH_FinHingeL0",{-1.3,1.28,-2.65},0x8e9aa8,"M",{.05,.44,.16}},
{"shield","SH_FinL1","B","Torso","SH_FinHingeL1",{-1.3,1.28,-3.15},0x8e9aa8,"M",{.05,.44,.16}},
{"shield","SH_FinR0","B","Torso","SH_FinHingeR0",{1.3,1.28,-2.65},0x8e9aa8,"M",{.05,.44,.16}},
{"shield","SH_FinR1","B","Torso","SH_FinHingeR1",{1.3,1.28,-3.15},0x8e9aa8,"M",{.05,.44,.16}},
{"shield","SH_FinTipL0","B","Torso","SH_FinHingeL0",{-1.3,1.52,-2.65},0x5aa0ff,"N",{.06,.06,.1}},
{"shield","SH_FinTipL1","B","Torso","SH_FinHingeL1",{-1.3,1.52,-3.15},0x5aa0ff,"N",{.06,.06,.1}},
{"shield","SH_FinTipR0","B","Torso","SH_FinHingeR0",{1.3,1.52,-2.65},0x5aa0ff,"N",{.06,.06,.1}},
{"shield","SH_FinTipR1","B","Torso","SH_FinHingeR1",{1.3,1.52,-3.15},0x5aa0ff,"N",{.06,.06,.1}},
{"shield","SH_LensL","C","Torso",false,{-1.53,.75,-2.95},0x5aa0ff,"N",{.06,.32,.32},0,.16,.16},
{"shield","SH_LensR","C","Torso",false,{1.53,.75,-2.95},0x5aa0ff,"N",{.06,.32,.32},0,.16,.16},
{"shield","SH_LensRingL","C","Torso",false,{-1.5,.75,-2.95},0x7b8590,"M",{.08,.44,.44},0,.22,.22},
{"shield","SH_LensRingR","C","Torso",false,{1.5,.75,-2.95},0x7b8590,"M",{.08,.44,.44},0,.22,.22},
{"shield","SH_PylonL","B","Torso",false,{-1.3,.75,-2.9},0x3a4350,"M",{.32,.62,.85}},
{"shield","SH_PylonR","B","Torso",false,{1.3,.75,-2.9},0x3a4350,"M",{.32,.62,.85}},
{"shield","SH_TrimL","B","Torso",false,{-1.47,.75,-2.9},0x8e9aa8,"M",{.04,.48,.7}},
{"shield","SH_TrimR","B","Torso",false,{1.47,.75,-2.9},0x8e9aa8,"M",{.04,.48,.7}},
{"mine","SM_Cradle","B","Tail2",false,{0,2.28,6.45,1,0,0,0,.978,.208,0,-.208,.978},0x3a4350,"M",{.82,.18,1.9}},
{"mine","SM_CradleRail","B","Tail2",false,{0,2.4,6.45,1,0,0,0,.978,.208,0,-.208,.978},0x8e9aa8,"M",{.9,.05,1.7}},
{"mine","SM_Mine0","E","Tail2",false,{0,2.352,5.85}},
{"mine","SM_Mine0_Body","C","Tail2","SM_Mine0",{0,2.352,5.85},0x3a4350,"M",{.578,.578,.17},2,.289,.289},
{"mine","SM_Mine0_Core","C","Tail2","SM_Mine0",{0,2.497,5.85},0x7fe9ff,"N",{.187,.187,.034},2,.094,.094},
{"mine","SM_Mine0_Dome","C","Tail2","SM_Mine0",{0,2.454,5.85},0x2b2f35,"M",{.34,.34,.068},2,.17,.119},
{"mine","SM_Mine0_Hinge0","E","Tail2","SM_Mine0",{.225,2.31,5.72,.866,0,.5,0,1,0,-.5,0,.866}},
{"mine","SM_Mine0_Hinge1","E","Tail2","SM_Mine0",{-.225,2.31,5.72,-.866,0,.5,0,1,0,-.5,0,-.866}},
{"mine","SM_Mine0_Hinge2","E","Tail2","SM_Mine0",{0,2.31,6.11,0,0,-1,0,1,0,1,0,0}},
{"mine","SM_Mine0_LED","B","Tail2","SM_Mine0",{.202,2.437,5.85},0xf0463c,"N",{.06,.04,.06}},
{"mine","SM_Mine0_Leg0","B","Tail2","SM_Mine0_Hinge0",{.328,2.31,5.66,.866,0,.5,0,1,0,-.5,0,.866},0x7b8590,"M",{.255,.043,.051}},
{"mine","SM_Mine0_Leg1","B","Tail2","SM_Mine0_Hinge1",{-.328,2.31,5.66,-.866,0,.5,0,1,0,-.5,0,-.866},0x7b8590,"M",{.255,.043,.051}},
{"mine","SM_Mine0_Leg2","B","Tail2","SM_Mine0_Hinge2",{0,2.31,6.229,0,0,-1,0,1,0,1,0,0},0x7b8590,"M",{.255,.043,.051}},
{"mine","SM_Mine0_Rim","T","Tail2","SM_Mine0",{0,2.352,5.85},0x8e9aa8,"M",{.646,.646,.065}},
{"mine","SM_Mine1","E","Tail2",false,{0,2.48,6.45}},
{"mine","SM_Mine1_Body","C","Tail2","SM_Mine1",{0,2.48,6.45},0x3a4350,"M",{.578,.578,.17},2,.289,.289},
{"mine","SM_Mine1_Core","C","Tail2","SM_Mine1",{0,2.625,6.45},0x7fe9ff,"N",{.187,.187,.034},2,.094,.094},
{"mine","SM_Mine1_Dome","C","Tail2","SM_Mine1",{0,2.582,6.45},0x2b2f35,"M",{.34,.34,.068},2,.17,.119},
{"mine","SM_Mine1_Hinge0","E","Tail2","SM_Mine1",{.225,2.438,6.32,.866,0,.5,0,1,0,-.5,0,.866}},
{"mine","SM_Mine1_Hinge1","E","Tail2","SM_Mine1",{-.225,2.438,6.32,-.866,0,.5,0,1,0,-.5,0,-.866}},
{"mine","SM_Mine1_Hinge2","E","Tail2","SM_Mine1",{0,2.438,6.71,0,0,-1,0,1,0,1,0,0}},
{"mine","SM_Mine1_LED","B","Tail2","SM_Mine1",{.202,2.565,6.45},0xf0463c,"N",{.06,.04,.06}},
{"mine","SM_Mine1_Leg0","B","Tail2","SM_Mine1_Hinge0",{.328,2.438,6.26,.866,0,.5,0,1,0,-.5,0,.866},0x7b8590,"M",{.255,.043,.051}},
{"mine","SM_Mine1_Leg1","B","Tail2","SM_Mine1_Hinge1",{-.328,2.438,6.26,-.866,0,.5,0,1,0,-.5,0,-.866},0x7b8590,"M",{.255,.043,.051}},
{"mine","SM_Mine1_Leg2","B","Tail2","SM_Mine1_Hinge2",{0,2.438,6.829,0,0,-1,0,1,0,1,0,0},0x7b8590,"M",{.255,.043,.051}},
{"mine","SM_Mine1_Rim","T","Tail2","SM_Mine1",{0,2.48,6.45},0x8e9aa8,"M",{.646,.646,.065}},
{"mine","SM_Mine2","E","Tail2",false,{0,2.608,7.05}},
{"mine","SM_Mine2_Body","C","Tail2","SM_Mine2",{0,2.608,7.05},0x3a4350,"M",{.578,.578,.17},2,.289,.289},
{"mine","SM_Mine2_Core","C","Tail2","SM_Mine2",{0,2.752,7.05},0x7fe9ff,"N",{.187,.187,.034},2,.094,.094},
{"mine","SM_Mine2_Dome","C","Tail2","SM_Mine2",{0,2.71,7.05},0x2b2f35,"M",{.34,.34,.068},2,.17,.119},
{"mine","SM_Mine2_Hinge0","E","Tail2","SM_Mine2",{.225,2.565,6.92,.866,0,.5,0,1,0,-.5,0,.866}},
{"mine","SM_Mine2_Hinge1","E","Tail2","SM_Mine2",{-.225,2.565,6.92,-.866,0,.5,0,1,0,-.5,0,-.866}},
{"mine","SM_Mine2_Hinge2","E","Tail2","SM_Mine2",{0,2.565,7.31,0,0,-1,0,1,0,1,0,0}},
{"mine","SM_Mine2_LED","B","Tail2","SM_Mine2",{.202,2.693,7.05},0xf0463c,"N",{.06,.04,.06}},
{"mine","SM_Mine2_Leg0","B","Tail2","SM_Mine2_Hinge0",{.328,2.565,6.86,.866,0,.5,0,1,0,-.5,0,.866},0x7b8590,"M",{.255,.043,.051}},
{"mine","SM_Mine2_Leg1","B","Tail2","SM_Mine2_Hinge1",{-.328,2.565,6.86,-.866,0,.5,0,1,0,-.5,0,-.866},0x7b8590,"M",{.255,.043,.051}},
{"mine","SM_Mine2_Leg2","B","Tail2","SM_Mine2_Hinge2",{0,2.565,7.429,0,0,-1,0,1,0,1,0,0},0x7b8590,"M",{.255,.043,.051}},
{"mine","SM_Mine2_Rim","T","Tail2","SM_Mine2",{0,2.608,7.05},0x8e9aa8,"M",{.646,.646,.065}},
{"thrusters","TH_BandL0","C","Torso","TH_PivotL",{-.72,2.05,-.45},0x8e9aa8,"M",{.88,.1,.88},1,.44,.44},
{"thrusters","TH_BandL1","C","Torso","TH_PivotL",{-.72,2.05,.25},0x8e9aa8,"M",{.88,.1,.88},1,.44,.44},
{"thrusters","TH_BandL2","C","Torso","TH_PivotL",{-.72,2.05,.85},0x8e9aa8,"M",{.88,.1,.88},1,.44,.44},
{"thrusters","TH_BandR0","C","Torso","TH_PivotR",{.72,2.05,-.45},0x8e9aa8,"M",{.88,.1,.88},1,.44,.44},
{"thrusters","TH_BandR1","C","Torso","TH_PivotR",{.72,2.05,.25},0x8e9aa8,"M",{.88,.1,.88},1,.44,.44},
{"thrusters","TH_BandR2","C","Torso","TH_PivotR",{.72,2.05,.85},0x8e9aa8,"M",{.88,.1,.88},1,.44,.44},
{"thrusters","TH_BellGlowL","C","Torso","TH_PivotL",{-.72,2.05,1.62},0xff8a2a,"N",{.6,.05,.6},1,.3,.3},
{"thrusters","TH_BellGlowR","C","Torso","TH_PivotR",{.72,2.05,1.62},0xff8a2a,"N",{.6,.05,.6},1,.3,.3},
{"thrusters","TH_BellL","C","Torso","TH_PivotL",{-.72,2.05,1.45},0x2b2f35,"M",{1,.55,1},1,.36,.5},
{"thrusters","TH_BellLipL","T","Torso","TH_PivotL",{-.72,2.05,1.73},0x8e9aa8,"M",{1.09,.086,1.09}},
{"thrusters","TH_BellLipR","T","Torso","TH_PivotR",{.72,2.05,1.73},0x8e9aa8,"M",{1.09,.086,1.09}},
{"thrusters","TH_BellR","C","Torso","TH_PivotR",{.72,2.05,1.45},0x2b2f35,"M",{1,.55,1},1,.36,.5},
{"thrusters","TH_BladeL0","B","Torso","TH_FanL",{-.56,2.05,-.76,0,1,0,-.906,0,-.423,-.423,0,.906},0x7b8590,"M",{.07,.3,.03}},
{"thrusters","TH_BladeL1","B","Torso","TH_FanL",{-.64,2.189,-.76,.785,.5,.366,-.453,.866,-.211,-.423,0,.906},0x7b8590,"M",{.07,.3,.03}},
{"thrusters","TH_BladeL2","B","Torso","TH_FanL",{-.8,2.189,-.76,.785,-.5,.366,.453,.866,.211,-.423,0,.906},0x7b8590,"M",{.07,.3,.03}},
{"thrusters","TH_BladeL3","B","Torso","TH_FanL",{-.88,2.05,-.76,0,-1,0,.906,0,.423,-.423,0,.906},0x7b8590,"M",{.07,.3,.03}},
{"thrusters","TH_BladeL4","B","Torso","TH_FanL",{-.8,1.911,-.76,-.785,-.5,-.366,.453,-.866,.211,-.423,0,.906},0x7b8590,"M",{.07,.3,.03}},
{"thrusters","TH_BladeL5","B","Torso","TH_FanL",{-.64,1.911,-.76,-.785,.5,-.366,-.453,-.866,-.211,-.423,0,.906},0x7b8590,"M",{.07,.3,.03}},
{"thrusters","TH_BladeR0","B","Torso","TH_FanR",{.88,2.05,-.76,0,1,0,-.906,0,-.423,-.423,0,.906},0x7b8590,"M",{.07,.3,.03}},
{"thrusters","TH_BladeR1","B","Torso","TH_FanR",{.8,2.189,-.76,.785,.5,.366,-.453,.866,-.211,-.423,0,.906},0x7b8590,"M",{.07,.3,.03}},
{"thrusters","TH_BladeR2","B","Torso","TH_FanR",{.64,2.189,-.76,.785,-.5,.366,.453,.866,.211,-.423,0,.906},0x7b8590,"M",{.07,.3,.03}},
{"thrusters","TH_BladeR3","B","Torso","TH_FanR",{.56,2.05,-.76,0,-1,0,.906,0,.423,-.423,0,.906},0x7b8590,"M",{.07,.3,.03}},
{"thrusters","TH_BladeR4","B","Torso","TH_FanR",{.64,1.911,-.76,-.785,-.5,-.366,.453,-.866,.211,-.423,0,.906},0x7b8590,"M",{.07,.3,.03}},
{"thrusters","TH_BladeR5","B","Torso","TH_FanR",{.8,1.911,-.76,-.785,.5,-.366,-.453,-.866,-.211,-.423,0,.906},0x7b8590,"M",{.07,.3,.03}},
{"thrusters","TH_EngineL","C","Torso","TH_PivotL",{-.72,2.05,.2},0x3a4350,"M",{.84,2,.84},1,.42,.42},
{"thrusters","TH_EngineR","C","Torso","TH_PivotR",{.72,2.05,.2},0x3a4350,"M",{.84,2,.84},1,.42,.42},
{"thrusters","TH_FanL","E","Torso","TH_PivotL",{-.72,2.05,-.76}},
{"thrusters","TH_FanR","E","Torso","TH_PivotR",{.72,2.05,-.76}},
{"thrusters","TH_FinL","B","Torso","TH_PivotL",{-.72,2.6,.75,1,0,0,0,.97,.242,0,-.242,.97},0x8e9aa8,"M",{.06,.42,.9}},
{"thrusters","TH_FinR","B","Torso","TH_PivotR",{.72,2.6,.75,1,0,0,0,.97,.242,0,-.242,.97},0x8e9aa8,"M",{.06,.42,.9}},
{"thrusters","TH_HubL","C","Torso","TH_FanL",{-.72,2.05,-.8},0x8e9aa8,"M",{.16,.08,.16},1,.08,.08},
{"thrusters","TH_HubR","C","Torso","TH_FanR",{.72,2.05,-.8},0x8e9aa8,"M",{.16,.08,.16},1,.08,.08},
{"thrusters","TH_IntakeHoleL","C","Torso","TH_PivotL",{-.72,2.05,-.78},0x0d1118,"S",{.68,.06,.68},1,.34,.34},
{"thrusters","TH_IntakeHoleR","C","Torso","TH_PivotR",{.72,2.05,-.78},0x0d1118,"S",{.68,.06,.68},1,.34,.34},
{"thrusters","TH_IntakeL","T","Torso","TH_PivotL",{-.72,2.05,-.82},0x8e9aa8,"M",{.9,.133,.9}},
{"thrusters","TH_IntakeR","T","Torso","TH_PivotR",{.72,2.05,-.82},0x8e9aa8,"M",{.9,.133,.9}},
{"thrusters","TH_PivotL","E","Torso",false,{-.72,2.05,-.75}},
{"thrusters","TH_PivotR","E","Torso",false,{.72,2.05,-.75}},
{"thrusters","TH_PylonL","B","Torso",false,{-.612,1.68,.15},0x3a4350,"M",{.36,.34,1.3}},
{"thrusters","TH_PylonR","B","Torso",false,{.612,1.68,.15},0x3a4350,"M",{.36,.34,1.3}},
{"thrusters","TH_StripL","B","Torso","TH_PivotL",{-1.15,2.1,.2},0xffb23c,"N",{.03,.06,1.2}},
{"thrusters","TH_StripR","B","Torso","TH_PivotR",{1.15,2.1,.2},0xffb23c,"N",{.03,.06,1.2}},
}
M.PIECES = {}
for _, r in ipairs(ROWS) do
	local pc = {k = r[1], n = r[2], t = r[3], seg = r[4], rig = r[5] or nil, c = r[6]}
	if pc.t ~= "E" then
		pc.rgb = {bit32.rshift(r[7], 16), bit32.band(bit32.rshift(r[7], 8), 255), bit32.band(r[7], 255)}
		pc.m = r[8]
		if pc.t == "C" then pc.b, pc.ax, pc.r0, pc.r1 = r[9], r[10], r[11], r[12]
		elseif pc.t == "T" then pc.b = r[9]
		elseif pc.t == "H" then pc.pts, pc.r = r[9], r[10]
		else pc.s = r[9] end
	end
	M.PIECES[#M.PIECES + 1] = pc
end
ROWS = nil

local MAT = {M = Enum.Material.Metal, S = Enum.Material.SmoothPlastic, N = Enum.Material.Neon, G = Enum.Material.Glass}

local function cfOf(c, k)
	if #c == 3 then return CFrame.new(c[1] * k, c[2] * k, c[3] * k) end
	return CFrame.new(c[1] * k, c[2] * k, c[3] * k, c[4], c[5], c[6], c[7], c[8], c[9], c[10], c[11], c[12])
end
local function restOf(seg, k)
	local p = M.SEG_REST[seg]
	if not p then return nil end
	return CFrame.new(p[1] * k, p[2] * k, p[3] * k, R0[1], R0[2], R0[3], R0[4], R0[5], R0[6], R0[7], R0[8], R0[9])
end

function M.isRaptor(char)
	local sp = char:GetAttribute("Species")
	if sp ~= nil then return sp == "Raptor" end
	local t = char:FindFirstChild("Torso")
	return t ~= nil and t:FindFirstChild("Torso_band6") ~= nil
end

function M.scaleOf(char)
	local t = char:FindFirstChild("Torso")
	local b = t and t:FindFirstChild("Torso_body")
	if b and b:IsA("BasePart") then return b.Size.Y / 2.6 end
	return nil
end

local function newPart(name, size, cf, rgb, m)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Vector3.new(math.max(0.02, size.X), math.max(0.02, size.Y), math.max(0.02, size.Z))
	p.CFrame = cf
	p.Color = Color3.fromRGB(rgb[1], rgb[2], rgb[3])
	p.Material = MAT[m] or Enum.Material.SmoothPlastic
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Anchored, p.Massless = false, true
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.CastShadow = m ~= "N" and m ~= "G"
	if m == "G" then p.Transparency = 0.55 end
	p:SetAttribute("KitBaseColor", p.Color)
	return p
end
local function weld(p, part0)
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1 = part0, p
	w.Parent = p
end

-- world frame of a model-space frame on a segment: segRoot now * (segRoot rest)^-1 * frame
local function placeOn(char, seg, frame, k)
	local s = char:FindFirstChild(seg)
	local root = s and s:FindFirstChild("Root")
	local rest = restOf(seg, k)
	if not (root and rest) then return nil, nil end
	return root.CFrame * rest:Inverse() * frame, root
end

local function makePieces(pc, cf, k)
	local made = {}
	local t = pc.t
	if t == "B" then
		made[1] = newPart(pc.n, Vector3.new(pc.s[1], pc.s[2], pc.s[3]) * k, cf, pc.rgb, pc.m)
	elseif t == "S" then
		local d = math.max(pc.s[1], pc.s[2], pc.s[3]) * k
		local p = newPart(pc.n, Vector3.one * d, cf, pc.rgb, pc.m)
		p.Shape = Enum.PartType.Ball
		made[1] = p
	elseif t == "C" then
		local d = (pc.r0 + pc.r1) * k -- mean diameter (cones are approximated)
		local len = pc.b[pc.ax + 1] * k
		local align = pc.ax == 0 and CFrame.identity or (pc.ax == 1 and CFrame.Angles(0, math.rad(90), 0) or CFrame.Angles(0, 0, math.rad(90)))
		local p = newPart(pc.n, Vector3.new(len, d, d), cf * align, pc.rgb, pc.m)
		p.Shape = Enum.PartType.Cylinder
		made[1] = p
	elseif t == "T" then
		-- the ring's axis is its thinnest Blender extent; Blender local x/y/z = Roblox local X / -Z / Y
		local b = pc.b
		local ai = (b[1] <= b[2] and b[1] <= b[3]) and 1 or ((b[2] <= b[3]) and 2 or 3)
		local tube = b[ai] / 2 * k
		local outer = math.max(b[1], b[2], b[3]) / 2 * k
		local rad = outer - tube
		local align = ai == 1 and CFrame.Angles(0, math.rad(90), 0) or (ai == 3 and CFrame.Angles(math.rad(90), 0, 0) or CFrame.identity)
		local base = cf * align -- ring about local Z
		local n = M.RING_SEGS
		local seglen = 2 * math.pi * rad / n
		for i = 0, n - 1 do
			local a = i / n * 2 * math.pi
			made[#made + 1] = newPart(pc.n .. "_" .. i, Vector3.new(tube * 2, seglen * 1.08, tube * 2),
				base * CFrame.Angles(0, 0, a) * CFrame.new(rad, 0, 0), pc.rgb, pc.m)
		end
	end
	return made
end

function M.dress(char, key, model, opts)
	opts = opts or {}
	if not M.isRaptor(char) then return nil, "notRaptor" end
	local k = M.scaleOf(char)
	if not k then return nil, "noTorsoBody" end
	local box = Instance.new("Model")
	box.Name = "KitV2_" .. key
	local byName, groups = {}, {}
	for _, pc in ipairs(M.PIECES) do
		if pc.k == key then byName[pc.n] = pc end
	end
	local function groupOf(rig)
		if groups[rig] ~= nil then return groups[rig] end
		local e = byName[rig]
		if not e then groups[rig] = false return false end
		local frame = cfOf(e.c, k)
		local world, root = placeOn(char, e.seg, frame, k)
		if not world then groups[rig] = false return false end
		local part0 = opts.mounts and opts.mounts[rig]
		if not part0 and e.rig then part0 = groupOf(e.rig) or nil end
		part0 = part0 or root
		local g = Instance.new("Part")
		g.Name = "KitGroup_" .. rig
		g.Size = Vector3.one * 0.1 * k
		g.Transparency = 1
		g.CanCollide, g.CanQuery, g.CanTouch, g.Massless = false, false, false, true
		g.CFrame = world
		local w = Instance.new("Weld")
		w.Name = "KitJoint_" .. rig
		w.Part0, w.Part1 = part0, g
		w.C0 = part0.CFrame:ToObjectSpace(world)
		w.C1 = CFrame.identity
		w:SetAttribute("KitRestC0", w.C0)
		w:SetAttribute("KitScale", k)
		g.Parent = box
		w.Parent = g
		groups[rig] = g
		return g
	end
	local count = 0
	for _, pc in ipairs(M.PIECES) do
		if pc.k == key and pc.t ~= "E" then
			local made = {}
			local root
			if pc.t == "H" then
				local s = char:FindFirstChild(pc.seg)
				root = s and s:FindFirstChild("Root")
				local rest = restOf(pc.seg, k)
				if root and rest then
					local toW = root.CFrame * rest:Inverse()
					for i = 1, #pc.pts - 1 do
						local a = toW * (Vector3.new(pc.pts[i][1], pc.pts[i][2], pc.pts[i][3]) * k)
						local b = toW * (Vector3.new(pc.pts[i + 1][1], pc.pts[i + 1][2], pc.pts[i + 1][3]) * k)
						local len = (b - a).Magnitude
						if len > 0.01 then
							local p = newPart(pc.n .. "_" .. i, Vector3.new(len + pc.r * k, pc.r * 2 * k, pc.r * 2 * k),
								CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.rad(90), 0), pc.rgb, pc.m)
							p.Shape = Enum.PartType.Cylinder
							made[#made + 1] = p
						end
					end
				end
			else
				local world
				world, root = placeOn(char, pc.seg, cfOf(pc.c, k), k)
				if world then made = makePieces(pc, world, k) end
			end
			local mount = (pc.rig and groupOf(pc.rig)) or root
			for _, p in ipairs(made) do
				p.Parent = box
				weld(p, mount)
				count += 1
			end
		end
	end
	if opts.hide and model then
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") and not d:IsDescendantOf(box) then
				for _, pre in ipairs(opts.hide) do
					if d.Name:sub(1, #pre) == pre then
						if d.Transparency < 1 then
							d:SetAttribute("KitV2HidT", d.Transparency)
							d.Transparency = 1
						end
						break
					end
				end
			end
		end
	end
	box:SetAttribute("KitV2Pieces", count)
	box:SetAttribute("KitV2Scale", k)
	box.Parent = model or char
	return box
end

-- world position of a piece by name (FX / attachment placement), or nil
function M.find(box, name)
	return box and box:FindFirstChild(name)
end

return M
