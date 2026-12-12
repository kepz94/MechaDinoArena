-- TrooKitLooksV2 v1.0 (Mecha Dino Arena) — GENERATED from the Blender kit designs (docs/mockups/troodon_kit_v1.0/scripts:
-- o0_scene.py + o_troo.py, exported by tools/troo_kit/o_export.py to troo_kit_spec.json, converted by tools/troo_kit/conv.py
-- to this module). Kepu 2026-12-08 16:29 "Publish then next" -> mockup docs/mockups/troodon_kit_v1.0 (Troodon Kit v1.0,
-- artifact 4zKsYfDgfdpXEjcbJKK4Qe) -> 17:21 "All good". Do not edit the PIECES by hand: change the Blender design, re-export.
-- Same row format and builder as DiloKitLooksV2 1.0 (read RaptorKitLooksV2's header for the row format); differences: the
-- space, the species test and the scale.
-- ServerStorage.DinoArcade.TrooKitLooksV2 (ModuleScript, server only).
-- Space: TroodonModelData built by DinoModelBuilder and scaled x2 (the in-game Troodon, scale 2; HumanoidRootPart = origin,
--   the Troodon faces -Z, +X = the "...L" segments). SEG_REST = each segment Root's rest position, measured in Studio
--   2026-12-08 on a x2 mannequin (all share one rotation, R0).
-- API: M.dress(char, key, model, opts) -> container Model "KitV2_<key>" (under model) or nil, reason
--   key: "omender" | "olantern" | "osapwall" | "oshed" | "oportal" | "obloom" | "oburst" | "odome" | "osleep" | "osentry"
--   opts.hide / opts.mounts / opts.only as RaptorKitLooksV2 / PachyKitLooksV2.
--   Only on a Troodon (char attribute Species "Troodon", or no Species and a Neck with Neck_mane1L + a Tail4 with Tail4_fan1L).
-- M.buildAt(key, prefix, rigName, cframe, k) -> Model of anchored parts (as PachyKitLooksV2).
-- Pivots (rigs, KitJoint_<rig> welds for the FX): OM_Drone (the heal drone, leaves the dock) > OM_Rotor (spins about Y),
--   OL_Lantern (the hip lantern), OS_Pod (the sap pod), OF_StackL / OF_StackR (the flank plate stacks), OP_RingA / OP_RingB
--   (the tail rings), OU_Bud (the chest bud) > OU_Petal0-3 (open about their local Z), OD_Puck (the dome puck), OZ_Dart (the
--   loaded dart), OT_Turret (the back turret) > OT_LegPiv0-2 (fold about their local X) + OT_Head (turns about Y).
-- Scale: k = Torso.Torso_chest.Size.Y / 1.66 (1.66 = its height in this space).
local M = {}
M.Version = "1.1" -- v1.1 appends TrooNewPartLooks rows (see the v1.1 note above M.PIECES)
M.RING_SEGS = 10
local R0 = {0, 0, 1, 0, 1, 0, -1, 0, 0}
M.SEG_REST = { -- each segment Root's rest position in this space (all share the rotation R0)
	Torso = {0, 0, 0}, Neck = {0, 1.087, -3.261}, Head = {0, 3.107, -5.122}, Jaw = {0, 2.724, -5.356},
	ArmL = {0.711, 0.158, -2.866}, ArmR = {-0.711, 0.158, -2.866},
	Tail1 = {0, 0.474, 1.68}, Tail2 = {0, 0.743, 4.235}, Tail3 = {0, 0.915, 6.699}, Tail4 = {0, 0.994, 8.971}, Tail5 = {0, 0.994, 11.046},
	LegL = {0.751, 0, 0.494}, ShinL = {0.751, -2.866, -0.791}, FootL = {0.751, -5.534, 0.791},
	LegR = {-0.751, 0, 0.494}, ShinR = {-0.751, -2.866, -0.791}, FootR = {-0.751, -5.534, 0.791},
}
local ROWS = {
{"obloom","OB_Boss0","C","Tail1",false,{0,2.05,3.63},0x7b8590,"M",{.48,.12,.48},1,.24,.24},
{"obloom","OB_Boss1","C","Tail1",false,{0,2.05,1.93},0x7b8590,"M",{.48,.12,.48},1,.24,.24},
{"obloom","OB_Bridge0","B","Tail1",false,{0,1.66,2.2},0x3a4350,"M",{.8,.1,.3}},
{"obloom","OB_Bridge1","B","Tail1",false,{0,1.66,3.36},0x3a4350,"M",{.8,.1,.3}},
{"obloom","OB_Bubble0","S","Tail1",false,{.18,1.8,3.23},0xc9d2dc,"M",{.089,.1,.085}},
{"obloom","OB_Bubble1","S","Tail1",false,{-.12,1.8,3.01},0xc9d2dc,"M",{.116,.13,.111}},
{"obloom","OB_Bubble2","S","Tail1",false,{-.02,1.8,2.79},0xc9d2dc,"M",{.143,.16,.136}},
{"obloom","OB_Bubble3","S","Tail1",false,{.147,1.8,2.57},0xc9d2dc,"M",{.089,.1,.085}},
{"obloom","OB_Bubble4","S","Tail1",false,{-.175,1.8,2.35},0xc9d2dc,"M",{.116,.13,.111}},
{"obloom","OB_End0","C","Tail1",false,{0,2.05,3.5},0x3a4350,"M",{1.08,.16,1.08},1,.54,.54},
{"obloom","OB_End1","C","Tail1",false,{0,2.05,2.06},0x3a4350,"M",{1.08,.16,1.08},1,.54,.54},
{"obloom","OB_Fluid","C","Tail1",false,{0,2.01,2.78},0xa8ff3c,"N",{.8,1.22,.8},1,.4,.4},
{"obloom","OB_Glass","C","Tail1",false,{0,2.05,2.78},0xe8ffd0,"G",{1,1.3,1},1,.5,.5},
{"obloom","OB_Hoop0","T","Tail1",false,{0,2.05,3.13},0xc9d2dc,"M",{1.12,.076,1.12}},
{"obloom","OB_Hoop1","T","Tail1",false,{0,2.05,2.43},0xc9d2dc,"M",{1.12,.076,1.12}},
{"obloom","OB_Leg0L","B","Tail1",false,{.3,1.35,2.2},0x2b2f35,"M",{.12,.62,.22}},
{"obloom","OB_Leg0R","B","Tail1",false,{-.3,1.35,2.2},0x2b2f35,"M",{.12,.62,.22}},
{"obloom","OB_Leg1L","B","Tail1",false,{.3,1.35,3.36},0x2b2f35,"M",{.12,.62,.22}},
{"obloom","OB_Leg1R","B","Tail1",false,{-.3,1.35,3.36},0x2b2f35,"M",{.12,.62,.22}},
{"obloom","OB_Nozzle","C","Tail1",false,{0,2.05,3.83},0xc9d2dc,"M",{.28,.3,.28},1,.1,.14},
{"obloom","OB_Valve","C","Tail1",false,{0,2.63,2.78},0x7b8590,"M",{.2,.2,.2},0,.1,.1},
{"obloom","OB_Wheel","C","Tail1",false,{0,2.77,2.78},0xa8ff3c,"N",{.32,.32,.04},2,.16,.16},
{"oburst","OU_Bud","E","Torso",false,{0,-.95,-3.45}},
{"oburst","OU_ClawL","C","Torso",false,{.32,-.535,-3.375,.8824,.4376,-.173,0,.3677,.93,.4706,-.8206,.3244},0x2b2f35,"M",{.12,.462,.12},1,.06,.06},
{"oburst","OU_ClawR","C","Torso",false,{-.32,-.535,-3.375,.8824,-.4376,.173,0,.3677,.93,-.4706,-.8206,.3244},0x2b2f35,"M",{.12,.462,.12},1,.06,.06},
{"oburst","OU_Core","S","Torso","OU_Bud",{0,-.95,-3.45},0xff6fae,"N",{.6,.6,.6}},
{"oburst","OU_Leaf0","B","Torso","OU_Petal0",{.198,-.92,-3.648,.6917,-.147,.7071,.2079,.9781,0,-.6917,.147,.7071},0x8e9aa8,"M",{.08,.68,.38}},
{"oburst","OU_Leaf1","B","Torso","OU_Petal1",{-.198,-.92,-3.648,-.6917,.147,.7071,.2079,.9781,0,-.6917,.147,-.7071},0x8e9aa8,"M",{.08,.68,.38}},
{"oburst","OU_Leaf2","B","Torso","OU_Petal2",{-.198,-.92,-3.252,-.6917,.147,-.7071,.2079,.9781,0,.6917,-.147,-.7071},0x8e9aa8,"M",{.08,.68,.38}},
{"oburst","OU_Leaf3","B","Torso","OU_Petal3",{.198,-.92,-3.252,.6917,-.147,-.7071,.2079,.9781,0,.6917,-.147,.7071},0x8e9aa8,"M",{.08,.68,.38}},
{"oburst","OU_Mount","B","Torso",false,{0,-.3,-3.3},0x3a4350,"M",{.6,.12,.7}},
{"oburst","OU_Petal0","E","Torso","OU_Bud",{.113,-1.23,-3.563,.7071,0,.7071,0,1,0,-.7071,0,.7071}},
{"oburst","OU_Petal1","E","Torso","OU_Bud",{-.113,-1.23,-3.563,-.7071,0,.7071,0,1,0,-.7071,0,-.7071}},
{"oburst","OU_Petal2","E","Torso","OU_Bud",{-.113,-1.23,-3.337,-.7071,0,-.7071,0,1,0,.7071,0,-.7071}},
{"oburst","OU_Petal3","E","Torso","OU_Bud",{.113,-1.23,-3.337,.7071,0,-.7071,0,1,0,.7071,0,.7071}},
{"oburst","OU_Stem","C","Torso","OU_Bud",{0,-1.37,-3.45},0x7b8590,"M",{.18,.18,.22},2,.09,.09},
{"oburst","OU_Vein0","B","Torso","OU_Petal0",{.233,-.92,-3.683,.6917,-.147,.7071,.2079,.9781,0,-.6917,.147,.7071},0xff6fae,"N",{.02,.55,.08}},
{"oburst","OU_Vein1","B","Torso","OU_Petal1",{-.233,-.92,-3.683,-.6917,.147,.7071,.2079,.9781,0,-.6917,.147,-.7071},0xff6fae,"N",{.02,.55,.08}},
{"oburst","OU_Vein2","B","Torso","OU_Petal2",{-.233,-.92,-3.217,-.6917,.147,-.7071,.2079,.9781,0,.6917,-.147,-.7071},0xff6fae,"N",{.02,.55,.08}},
{"oburst","OU_Vein3","B","Torso","OU_Petal3",{.233,-.92,-3.217,.6917,-.147,-.7071,.2079,.9781,0,.6917,-.147,.7071},0xff6fae,"N",{.02,.55,.08}},
{"odome","OD_Body","C","Tail1","OD_Puck",{-.75,.68,2.76},0x3a4350,"M",{.22,.92,.92},0,.46,.46},
{"odome","OD_Clip","B","Tail1",false,{-.55,.68,2.76},0x2b2f35,"M",{.1,.62,.62}},
{"odome","OD_Hub","C","Tail1","OD_Puck",{-.91,.68,2.76},0x8e9aa8,"M",{.04,.2,.2},0,.1,.1},
{"odome","OD_Lens","C","Tail1","OD_Puck",{-.88,.68,2.76},0x5aa8ff,"N",{.03,.6,.6},0,.3,.3},
{"odome","OD_Prong0","B","Tail1","OD_Puck",{-.87,1.18,2.76},0x7b8590,"M",{.12,.2,.12}},
{"odome","OD_Prong1","B","Tail1","OD_Puck",{-.87,.43,3.193,1,0,0,0,-.5,.866,0,-.866,-.5},0x7b8590,"M",{.12,.2,.12}},
{"odome","OD_Prong2","B","Tail1","OD_Puck",{-.87,.43,2.327,1,0,0,0,-.5,-.866,0,.866,-.5},0x7b8590,"M",{.12,.2,.12}},
{"odome","OD_Puck","E","Tail1",false,{-.75,.68,2.76}},
{"odome","OD_Rim","T","Tail1","OD_Puck",{-.85,.68,2.76},0xc9d2dc,"M",{.076,.92,.92}},
{"olantern","OL_ArmBar","C","LegL",false,{1.6,-.325,.72,0,.2095,-.9778,0,.9778,.2095,1,0,0},0x2b2f35,"M",{.12,.716,.12},1,.06,.06},
{"olantern","OL_Bail","T","LegL","OL_Lantern",{1.95,-.67,.72},0xc9d2dc,"M",{.3,.057,.3}},
{"olantern","OL_Bar0","B","LegL","OL_Lantern",{2.141,-1.25,.529},0xc9d2dc,"M",{.05,.72,.05}},
{"olantern","OL_Bar1","B","LegL","OL_Lantern",{1.759,-1.25,.529},0xc9d2dc,"M",{.05,.72,.05}},
{"olantern","OL_Bar2","B","LegL","OL_Lantern",{1.759,-1.25,.911},0xc9d2dc,"M",{.05,.72,.05}},
{"olantern","OL_Bar3","B","LegL","OL_Lantern",{2.141,-1.25,.911},0xc9d2dc,"M",{.05,.72,.05}},
{"olantern","OL_Bottom","C","LegL","OL_Lantern",{1.95,-1.67,.72},0x3a4350,"M",{.68,.68,.12},2,.3,.34},
{"olantern","OL_Coil0","T","LegL","OL_Lantern",{1.95,-1.45,.72},0x7b8590,"M",{.41,.41,.048}},
{"olantern","OL_Coil1","T","LegL","OL_Lantern",{1.95,-1.25,.72},0x8fd8ff,"N",{.41,.41,.048}},
{"olantern","OL_Coil2","T","LegL","OL_Lantern",{1.95,-1.05,.72},0x7b8590,"M",{.41,.41,.048}},
{"olantern","OL_Core","S","LegL","OL_Lantern",{1.95,-1.25,.72},0x8fd8ff,"N",{.26,.26,.26}},
{"olantern","OL_Glass","C","LegL","OL_Lantern",{1.95,-1.25,.72},0xd8f4ff,"G",{.5,.5,.72},2,.25,.25},
{"olantern","OL_Hook","T","LegL",false,{1.95,-.55,.72},0xc9d2dc,"M",{.33,.067,.33}},
{"olantern","OL_Lantern","E","LegL",false,{1.95,-.75,.72}},
{"olantern","OL_Mount","B","LegL",false,{1.22,-.36,.72},0x3a4350,"M",{.12,.5,.55}},
{"olantern","OL_Spike","C","LegL","OL_Lantern",{1.95,-1.81,.72},0xc9d2dc,"M",{.12,.12,.2},2,.06,0},
{"olantern","OL_Top","C","LegL","OL_Lantern",{1.95,-.83,.72},0x3a4350,"M",{.6,.6,.12},2,.3,.2},
{"omender","OM_Arm0","B","Torso","OM_Rotor",{.389,2.02,-1.139,.7071,0,.7071,0,1,0,-.7071,0,.7071},0x7b8590,"M",{.6,.07,.12}},
{"omender","OM_Arm1","B","Torso","OM_Rotor",{-.389,2.02,-1.139,-.7071,0,.7071,0,1,0,-.7071,0,-.7071},0x7b8590,"M",{.6,.07,.12}},
{"omender","OM_Arm2","B","Torso","OM_Rotor",{-.389,2.02,-.361,-.7071,0,-.7071,0,1,0,.7071,0,-.7071},0x7b8590,"M",{.6,.07,.12}},
{"omender","OM_Arm3","B","Torso","OM_Rotor",{.389,2.02,-.361,.7071,0,-.7071,0,1,0,.7071,0,.7071},0x7b8590,"M",{.6,.07,.12}},
{"omender","OM_Band","T","Torso","OM_Drone",{0,2.04,-.75},0xc9d2dc,"M",{.99,.99,.067}},
{"omender","OM_Core","S","Torso","OM_Drone",{0,2.22,-.75},0x6dffa8,"N",{.44,.44,.44}},
{"omender","OM_Cradle","T","Torso",false,{0,1.72,-.75},0x7b8590,"M",{1.1,1.1,.095}},
{"omender","OM_Drone","E","Torso",false,{0,2.02,-.75}},
{"omender","OM_Guard0","T","Torso","OM_Rotor",{.608,2.07,-1.358},0x6dffa8,"N",{.54,.54,.057}},
{"omender","OM_Guard1","T","Torso","OM_Rotor",{-.608,2.07,-1.358},0x6dffa8,"N",{.54,.54,.057}},
{"omender","OM_Guard2","T","Torso","OM_Rotor",{-.608,2.07,-.142},0x6dffa8,"N",{.54,.54,.057}},
{"omender","OM_Guard3","T","Torso","OM_Rotor",{.608,2.07,-.142},0x6dffa8,"N",{.54,.54,.057}},
{"omender","OM_LampL","B","Torso",false,{.59,1.56,-.75},0x6dffa8,"N",{.02,.08,.36}},
{"omender","OM_LampR","B","Torso",false,{-.59,1.56,-.75},0x6dffa8,"N",{.02,.08,.36}},
{"omender","OM_Lens","C","Torso","OM_Drone",{0,1.84,-.75},0x6dffa8,"N",{.36,.36,.06},2,.18,.18},
{"omender","OM_PostL","B","Torso",false,{.5,1.56,-.75},0x2b2f35,"M",{.16,.4,.5}},
{"omender","OM_PostR","B","Torso",false,{-.5,1.56,-.75},0x2b2f35,"M",{.16,.4,.5}},
{"omender","OM_Prop0","C","Torso","OM_Rotor",{.608,2.07,-1.358},0xc9d2dc,"M",{.44,.44,.02},2,.22,.22},
{"omender","OM_Prop1","C","Torso","OM_Rotor",{-.608,2.07,-1.358},0xc9d2dc,"M",{.44,.44,.02},2,.22,.22},
{"omender","OM_Prop2","C","Torso","OM_Rotor",{-.608,2.07,-.142},0xc9d2dc,"M",{.44,.44,.02},2,.22,.22},
{"omender","OM_Prop3","C","Torso","OM_Rotor",{.608,2.07,-.142},0xc9d2dc,"M",{.44,.44,.02},2,.22,.22},
{"omender","OM_Rotor","E","Torso","OM_Drone",{0,2.02,-.75}},
{"omender","OM_Saddle","B","Torso",false,{0,1.3,-.75},0x3a4350,"M",{1.2,.2,1.15}},
{"omender","OM_Shell","C","Torso","OM_Drone",{0,2.02,-.75},0x3a4350,"M",{.92,.92,.3},2,.46,.38},
{"oportal","OP_ClampAL","B","Tail2","OP_RingA",{.64,.71,4.48},0x2b2f35,"M",{.24,.2,.22}},
{"oportal","OP_ClampAR","B","Tail2","OP_RingA",{-.64,.71,4.48},0x2b2f35,"M",{.24,.2,.22}},
{"oportal","OP_ClampBL","B","Tail2","OP_RingB",{.56,.83,6.24},0x2b2f35,"M",{.24,.2,.22}},
{"oportal","OP_ClampBR","B","Tail2","OP_RingB",{-.56,.83,6.24},0x2b2f35,"M",{.24,.2,.22}},
{"oportal","OP_GlowA","T","Tail2","OP_RingA",{0,.76,4.54},0x40f0d8,"N",{1.52,.076,1.52}},
{"oportal","OP_GlowB","T","Tail2","OP_RingB",{0,.88,6.3},0x40f0d8,"N",{1.36,.076,1.36}},
{"oportal","OP_HoopA","T","Tail2","OP_RingA",{0,.76,4.48},0x3a4350,"M",{1.8,.152,1.8}},
{"oportal","OP_HoopB","T","Tail2","OP_RingB",{0,.88,6.24},0x3a4350,"M",{1.64,.152,1.64}},
{"oportal","OP_RingA","E","Tail2",false,{0,.76,4.48}},
{"oportal","OP_RingB","E","Tail2",false,{0,.88,6.24}},
{"oportal","OP_VaneA0","B","Tail2","OP_RingA",{.797,1.22,4.48,.866,-.5,0,.5,.866,0,0,0,1},0x7b8590,"M",{.08,.26,.3}},
{"oportal","OP_VaneA1","B","Tail2","OP_RingA",{0,1.68,4.48,0,-1,0,1,0,0,0,0,1},0xc9d2dc,"M",{.08,.26,.3}},
{"oportal","OP_VaneA2","B","Tail2","OP_RingA",{-.797,1.22,4.48,-.866,-.5,0,.5,-.866,0,0,0,1},0x7b8590,"M",{.08,.26,.3}},
{"oportal","OP_VaneA3","B","Tail2","OP_RingA",{-.797,.3,4.48,-.866,.5,0,-.5,-.866,0,0,0,1},0xc9d2dc,"M",{.08,.26,.3}},
{"oportal","OP_VaneA4","B","Tail2","OP_RingA",{0,-.16,4.48,0,1,0,-1,0,0,0,0,1},0x7b8590,"M",{.08,.26,.3}},
{"oportal","OP_VaneA5","B","Tail2","OP_RingA",{.797,.3,4.48,.866,.5,0,-.5,.866,0,0,0,1},0xc9d2dc,"M",{.08,.26,.3}},
{"oportal","OP_VaneB0","B","Tail2","OP_RingB",{.727,1.3,6.24,.866,-.5,0,.5,.866,0,0,0,1},0x7b8590,"M",{.08,.26,.3}},
{"oportal","OP_VaneB1","B","Tail2","OP_RingB",{0,1.72,6.24,0,-1,0,1,0,0,0,0,1},0xc9d2dc,"M",{.08,.26,.3}},
{"oportal","OP_VaneB2","B","Tail2","OP_RingB",{-.727,1.3,6.24,-.866,-.5,0,.5,-.866,0,0,0,1},0x7b8590,"M",{.08,.26,.3}},
{"oportal","OP_VaneB3","B","Tail2","OP_RingB",{-.727,.46,6.24,-.866,.5,0,-.5,-.866,0,0,0,1},0xc9d2dc,"M",{.08,.26,.3}},
{"oportal","OP_VaneB4","B","Tail2","OP_RingB",{0,.04,6.24,0,1,0,-1,0,0,0,0,1},0x7b8590,"M",{.08,.26,.3}},
{"oportal","OP_VaneB5","B","Tail2","OP_RingB",{.727,.46,6.24,.866,.5,0,-.5,.866,0,0,0,1},0xc9d2dc,"M",{.08,.26,.3}},
{"osapwall","OS_Band","T","Torso","OS_Pod",{1.62,1.85,-1.9},0xc9d2dc,"M",{1.15,1.15,.086}},
{"osapwall","OS_Band2","T","Torso","OS_Pod",{1.62,1.85,-1.9},0xc9d2dc,"M",{.086,1.15,1.15}},
{"osapwall","OS_Cap","C","Torso","OS_Pod",{1.62,2.37,-1.9},0x3a4350,"M",{.34,.34,.12},2,.17,.17},
{"osapwall","OS_Clip0","B","Torso",false,{1.54,1.85,-2.48},0x2b2f35,"M",{.12,.12,.12}},
{"osapwall","OS_Clip1","B","Torso",false,{1.54,2.352,-2.19},0x2b2f35,"M",{.12,.12,.12}},
{"osapwall","OS_Clip2","B","Torso",false,{1.54,2.352,-1.61},0x2b2f35,"M",{.12,.12,.12}},
{"osapwall","OS_Clip3","B","Torso",false,{1.54,1.85,-1.32},0x2b2f35,"M",{.12,.12,.12}},
{"osapwall","OS_Clip4","B","Torso",false,{1.54,1.348,-1.61},0x2b2f35,"M",{.12,.12,.12}},
{"osapwall","OS_Clip5","B","Torso",false,{1.54,1.348,-2.19},0x2b2f35,"M",{.12,.12,.12}},
{"osapwall","OS_Cradle","T","Torso",false,{1.54,1.85,-1.9},0x7b8590,"M",{.133,1.3,1.3}},
{"osapwall","OS_Glass","S","Torso","OS_Pod",{1.62,1.85,-1.9},0xffd9a0,"G",{1.04,1.04,1.04}},
{"osapwall","OS_Mount","B","Torso",false,{.95,1.1,-1.9},0x3a4350,"M",{.3,.3,.7}},
{"osapwall","OS_Pod","E","Torso",false,{1.62,1.85,-1.9}},
{"osapwall","OS_Sap","S","Torso","OS_Pod",{1.62,1.85,-1.9},0xffb43a,"N",{.8,.8,.8}},
{"osapwall","OS_Strut","C","Torso",false,{1.2,1.41,-1.9,0,-.6432,-.7657,0,.7657,-.6432,1,0,0},0x2b2f35,"M",{.16,.653,.16},1,.08,.08},
{"osentry","OT_BarrelL","C","Torso","OT_Head",{.12,1.75,.06},0xc9d2dc,"M",{.14,.7,.14},1,.07,.07},
{"osentry","OT_BarrelR","C","Torso","OT_Head",{-.12,1.75,.06},0xc9d2dc,"M",{.14,.7,.14},1,.07,.07},
{"osentry","OT_Base","C","Torso","OT_Turret",{0,1.31,.84},0x7b8590,"M",{.96,.96,.14},2,.48,.48},
{"osentry","OT_BaseGlow","T","Torso","OT_Turret",{0,1.38,.84},0xff8a2a,"N",{.9,.9,.057}},
{"osentry","OT_Body","B","Torso","OT_Head",{0,1.8,.79},0x3a4350,"M",{.62,.4,.7}},
{"osentry","OT_BoreL","C","Torso","OT_Head",{.12,1.75,-.3},0x0d1118,"S",{.09,.02,.09},1,.045,.045},
{"osentry","OT_BoreR","C","Torso","OT_Head",{-.12,1.75,-.3},0x0d1118,"S",{.09,.02,.09},1,.045,.045},
{"osentry","OT_Drum","C","Torso","OT_Head",{.36,1.8,.84},0x7b8590,"M",{.14,.34,.34},0,.17,.17},
{"osentry","OT_DrumGlow","T","Torso","OT_Head",{.44,1.8,.84},0xff8a2a,"N",{.057,.3,.3}},
{"osentry","OT_Head","E","Torso","OT_Turret",{0,1.6,.84}},
{"osentry","OT_Leg0","B","Torso","OT_LegPiv0",{0,1.55,.54},0x2b2f35,"M",{.08,.5,.08}},
{"osentry","OT_Leg1","B","Torso","OT_LegPiv1",{-.26,1.55,.99,-.5,0,.866,0,1,0,-.866,0,-.5},0x2b2f35,"M",{.08,.5,.08}},
{"osentry","OT_Leg2","B","Torso","OT_LegPiv2",{.26,1.55,.99,-.5,0,-.866,0,1,0,.866,0,-.5},0x2b2f35,"M",{.08,.5,.08}},
{"osentry","OT_LegPiv0","E","Torso","OT_Turret",{0,1.3,.54}},
{"osentry","OT_LegPiv1","E","Torso","OT_Turret",{-.26,1.3,.99,-.5,0,.866,0,1,0,-.866,0,-.5}},
{"osentry","OT_LegPiv2","E","Torso","OT_Turret",{.26,1.3,.99,-.5,0,-.866,0,1,0,.866,0,-.5}},
{"osentry","OT_Neck","C","Torso","OT_Head",{0,1.5,.84},0x2b2f35,"M",{.32,.32,.22},2,.16,.16},
{"osentry","OT_Saddle","B","Torso",false,{0,1.08,.84},0x3a4350,"M",{1.1,.16,.8}},
{"osentry","OT_Turret","E","Torso",false,{0,1.25,.84}},
{"osentry","OT_Visor","B","Torso","OT_Head",{0,1.85,.43},0xff8a2a,"N",{.44,.1,.04}},
{"oshed","OF_EdgeL0","B","Torso","OF_StackL",{1.33,.24,-1.15,.9903,.1371,.0242,-.1392,.9752,.172,0,-.1736,.9848},0xffd25a,"N",{.06,.05,.8}},
{"oshed","OF_EdgeL1","B","Torso","OF_StackL",{1.33,.24,-.43,.9781,.2048,.0361,-.2079,.9633,.1699,0,-.1736,.9848},0xffd25a,"N",{.06,.05,.8}},
{"oshed","OF_EdgeL2","B","Torso","OF_StackL",{1.33,.24,.29,.9613,.2714,.0479,-.2756,.9467,.1669,0,-.1736,.9848},0xffd25a,"N",{.06,.05,.8}},
{"oshed","OF_EdgeR0","B","Torso","OF_StackR",{-1.33,.24,-1.15,.9903,-.1371,-.0242,.1392,.9752,.172,0,-.1736,.9848},0xffd25a,"N",{.06,.05,.8}},
{"oshed","OF_EdgeR1","B","Torso","OF_StackR",{-1.33,.24,-.43,.9781,-.2048,-.0361,.2079,.9633,.1699,0,-.1736,.9848},0xffd25a,"N",{.06,.05,.8}},
{"oshed","OF_EdgeR2","B","Torso","OF_StackR",{-1.33,.24,.29,.9613,-.2714,-.0479,.2756,.9467,.1669,0,-.1736,.9848},0xffd25a,"N",{.06,.05,.8}},
{"oshed","OF_PlateL0","B","Torso","OF_StackL",{1.28,.72,-1.15,.9903,.1371,.0242,-.1392,.9752,.172,0,-.1736,.9848},0x3a4350,"M",{.08,.95,.86}},
{"oshed","OF_PlateL1","B","Torso","OF_StackL",{1.28,.72,-.43,.9781,.2048,.0361,-.2079,.9633,.1699,0,-.1736,.9848},0x8e9aa8,"M",{.08,.95,.86}},
{"oshed","OF_PlateL2","B","Torso","OF_StackL",{1.28,.72,.29,.9613,.2714,.0479,-.2756,.9467,.1669,0,-.1736,.9848},0x3a4350,"M",{.08,.95,.86}},
{"oshed","OF_PlateR0","B","Torso","OF_StackR",{-1.28,.72,-1.15,.9903,-.1371,-.0242,.1392,.9752,.172,0,-.1736,.9848},0x3a4350,"M",{.08,.95,.86}},
{"oshed","OF_PlateR1","B","Torso","OF_StackR",{-1.28,.72,-.43,.9781,-.2048,-.0361,.2079,.9633,.1699,0,-.1736,.9848},0x8e9aa8,"M",{.08,.95,.86}},
{"oshed","OF_PlateR2","B","Torso","OF_StackR",{-1.28,.72,.29,.9613,-.2714,-.0479,.2756,.9467,.1669,0,-.1736,.9848},0x3a4350,"M",{.08,.95,.86}},
{"oshed","OF_QuillL0","B","Torso","OF_StackL",{1.33,.82,-1.15,.9903,.1371,.0242,-.1392,.9752,.172,0,-.1736,.9848},0xc9d2dc,"M",{.04,.7,.06}},
{"oshed","OF_QuillL1","B","Torso","OF_StackL",{1.33,.82,-.43,.9781,.2048,.0361,-.2079,.9633,.1699,0,-.1736,.9848},0xc9d2dc,"M",{.04,.7,.06}},
{"oshed","OF_QuillL2","B","Torso","OF_StackL",{1.33,.82,.29,.9613,.2714,.0479,-.2756,.9467,.1669,0,-.1736,.9848},0xc9d2dc,"M",{.04,.7,.06}},
{"oshed","OF_QuillR0","B","Torso","OF_StackR",{-1.33,.82,-1.15,.9903,-.1371,-.0242,.1392,.9752,.172,0,-.1736,.9848},0xc9d2dc,"M",{.04,.7,.06}},
{"oshed","OF_QuillR1","B","Torso","OF_StackR",{-1.33,.82,-.43,.9781,-.2048,-.0361,.2079,.9633,.1699,0,-.1736,.9848},0xc9d2dc,"M",{.04,.7,.06}},
{"oshed","OF_QuillR2","B","Torso","OF_StackR",{-1.33,.82,.29,.9613,-.2714,-.0479,.2756,.9467,.1669,0,-.1736,.9848},0xc9d2dc,"M",{.04,.7,.06}},
{"oshed","OF_RailL","B","Torso",false,{1.18,1.12,-.4},0x2b2f35,"M",{.12,.14,2.3}},
{"oshed","OF_RailR","B","Torso",false,{-1.18,1.12,-.4},0x2b2f35,"M",{.12,.14,2.3}},
{"oshed","OF_StackL","E","Torso",false,{1.25,.9,-.4}},
{"oshed","OF_StackR","E","Torso",false,{-1.25,.9,-.4}},
{"osleep","OZ_Band","T","Head",false,{.78,4.22,-6.5},0xb88cff,"N",{.38,.057,.38}},
{"osleep","OZ_Barrel","C","Head",false,{.78,4.22,-6.4},0x3a4350,"M",{.28,1.3,.28},1,.14,.14},
{"osleep","OZ_Bore","C","Head",false,{.78,4.22,-7.17},0x0d1118,"S",{.18,.02,.18},1,.09,.09},
{"osleep","OZ_Breech","C","Head",false,{.78,4.22,-5.72},0x7b8590,"M",{.36,.22,.36},1,.18,.18},
{"osleep","OZ_Dart","E","Head",false,{.78,4.22,-5.8}},
{"osleep","OZ_DartBody","C","Head","OZ_Dart",{.78,4.32,-5.98},0xc9d2dc,"M",{.07,.3,.07},1,.035,.035},
{"osleep","OZ_DartTip","C","Head","OZ_Dart",{.78,4.32,-6.16},0xb88cff,"N",{.07,.08,.07},1,.035,0},
{"osleep","OZ_Mount","B","Head",false,{.42,3.95,-6.05},0x3a4350,"M",{.3,.12,.5}},
{"osleep","OZ_Muzzle","C","Head",false,{.78,4.22,-7.1},0xc9d2dc,"M",{.34,.12,.34},1,.17,.17},
{"osleep","OZ_Riser","B","Head",false,{.62,4.08,-6.05},0x2b2f35,"M",{.2,.2,.36}},
{"osleep","OZ_Sight","C","Head",false,{.78,4.43,-6},0xb88cff,"N",{.14,.3,.14},1,.07,.07},
}
-- v1.1 (Troodon new parts v1.0 Task 5, MDA-668, plan docs/plans/TROODON_NEW_PARTS_v1.0.md): the rows of the generated sibling
--   module TrooNewPartLooks (keys "oorbit" = the Back drum on the right thigh, "oswap" = the Crest beacon on the head; made by
--   tools/troodon_orbit_swap_mockup/mounts.py --export, same row format and space) are appended to the rows above (which stay as
--   generated) before the pieces are built, so dress() / buildAt() / find() serve them like the 10 others. Switch: this module's
--   attribute TrooKitV2NewRowsEnabled (default true, read at require; false = 1.0, no new rows). Diagnostic: M.NewRowsVersion
--   (TrooNewPartLooks' Version, "off" or "missing").
M.NewRowsVersion = "off"
if script:GetAttribute("TrooKitV2NewRowsEnabled") ~= false then
	local ok, extra = pcall(function()
		local m = script.Parent and script.Parent:FindFirstChild("TrooNewPartLooks")
		return m and require(m)
	end)
	if ok and type(extra) == "table" and type(extra.ROWS) == "table" then
		for _, r in ipairs(extra.ROWS) do ROWS[#ROWS + 1] = r end
		M.NewRowsVersion = tostring(extra.Version)
	else
		M.NewRowsVersion = "missing"
	end
end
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

local MAT = {M = Enum.Material.Metal, S = Enum.Material.SmoothPlastic, N = Enum.Material.Neon, G = Enum.Material.Glass, F = Enum.Material.SmoothPlastic}

local function cfOf(c, k)
	if #c == 3 then return CFrame.new(c[1] * k, c[2] * k, c[3] * k) end
	return CFrame.new(c[1] * k, c[2] * k, c[3] * k, c[4], c[5], c[6], c[7], c[8], c[9], c[10], c[11], c[12])
end
local function restOf(seg, k)
	local p = M.SEG_REST[seg]
	if not p then return nil end
	return CFrame.new(p[1] * k, p[2] * k, p[3] * k, R0[1], R0[2], R0[3], R0[4], R0[5], R0[6], R0[7], R0[8], R0[9])
end

function M.isTroo(char)
	local sp = char:GetAttribute("Species")
	if sp ~= nil then return sp == "Troodon" end
	local n = char:FindFirstChild("Neck")
	local t = char:FindFirstChild("Tail4")
	return n ~= nil and n:FindFirstChild("Neck_mane1L") ~= nil and t ~= nil and t:FindFirstChild("Tail4_fan1L") ~= nil
end

function M.scaleOf(char)
	local t = char:FindFirstChild("Torso")
	local b = t and t:FindFirstChild("Torso_chest")
	if b and b:IsA("BasePart") then return b.Size.Y / 1.66 end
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
	p.CastShadow = m ~= "N" and m ~= "G" and m ~= "F"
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
	if not M.isTroo(char) then return nil, "notTroo" end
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
		if pc.k == key and pc.t ~= "E" and (not opts.only or pc.n:sub(1, #opts.only) == opts.only) then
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

-- pieces of key starting with prefix, as anchored parts, placed relative to the rig empty rigName: that empty's model frame
-- maps to cf (world), scale k. Hoses are skipped.
function M.buildAt(key, prefix, rigName, cf, k)
	local rigPc
	for _, pc in ipairs(M.PIECES) do
		if pc.k == key and pc.n == rigName then rigPc = pc end
	end
	if not rigPc then return nil, "noRig" end
	local toW = cf * cfOf(rigPc.c, k):Inverse()
	local box = Instance.new("Model")
	box.Name = "KitV2_" .. key
	local count = 0
	for _, pc in ipairs(M.PIECES) do
		if pc.k == key and pc.t ~= "E" and pc.t ~= "H" and pc.n:sub(1, #prefix) == prefix then
			for _, p in ipairs(makePieces(pc, toW * cfOf(pc.c, k), k)) do
				p.Anchored = true
				p.Parent = box
				count += 1
			end
		end
	end
	box:SetAttribute("KitV2Pieces", count)
	return box
end

-- world position of a piece by name (FX / attachment placement), or nil
function M.find(box, name)
	return box and box:FindFirstChild(name)
end

return M
