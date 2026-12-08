-- HerreraKitLooksV2 v1.0 (Mecha Dino Arena) — GENERATED from the Blender kit designs (docs/mockups/herrera_kit_v1.0/scripts:
-- h0_scene.py + d_herrera.py, exported by h_export.py to herrera_kit_spec.json, converted to this module). Kepu 2026-12-07 15:44
-- "Okay next" -> mockup docs/mockups/herrera_kit_v1.0 (Herrera Kit v1.0, the Raptor / Pachy Kit v1.0 style) -> 18:07 "Publish
-- then build Herrera kit". Do not edit the PIECES by hand: change the Blender design, re-export. Same row format and builder as
-- RaptorKitLooksV2 1.1 / PachyKitLooksV2 1.0 (read RaptorKitLooksV2's header for the row format); differences: the space, the
-- species test, the scale and one more material code "F" (film: SmoothPlastic at Transparency 0.18, the glider canvas).
-- ServerStorage.DinoArcade.HerreraKitLooksV2 (ModuleScript, server only).
-- Space: HerreraModelData built by DinoModelBuilder and scaled x2 (the in-game Herrera; HumanoidRootPart = origin, the Herrera
--   faces -Z, +X = the "...L" segments). SEG_REST = each segment Root's rest position, measured in Studio Play 2026-12-07 (all
--   share one rotation, R0).
-- API: M.dress(char, key, model, opts) -> container Model "KitV2_<key>" (under model) or nil, reason
--   key: "quills" | "glider" | "smoke" | "strobe" | "plating" | "breaker" | "caltrops" | "goo" | "hadren" | "cmissile"
--   opts.hide / opts.mounts / opts.only as RaptorKitLooksV2 / PachyKitLooksV2.
--   Only on a Herrera (char attribute Species "Herrera", or no Species and a Torso with Torso_hump + Torso_chest).
-- M.buildAt(key, prefix, rigName, cframe, k) -> Model of anchored parts (as PachyKitLooksV2).
-- Pivots (rigs, KitJoint_<rig> welds for the FX): QL_PodL / QL_PodR (the shoulder pods tilt), GW_WingL / GW_WingR (the wings;
--   the rest pose is OPEN, HerreraKitV2FX folds them along the flanks while not gliding), SP_LouvreHinge<L|R><0-2> (the smoke
--   louvres), AI_Level (the stim fluid level) / AI_Plunger, CM_Cradle (tilts up) > CM_Missile (the missile), RC_FlapHinge.
-- Scale: k = Torso.Torso_chest.Size.Y / 2.6148 (2.6148 = its height in this space).
local M = {}
M.Version = "1.0"
M.RING_SEGS = 10
local R0 = {0, 0, 1, 0, 1, 0, -1, 0, 0}
M.SEG_REST = { -- each segment Root's rest position in this space (all share the rotation R0)
	Torso = {0, 0, 0}, Neck = {0, 2.074, -3.156}, Head = {0, 0.811, -5.41}, Jaw = {0, 0.18, -5.771},
	ArmL = {1.01, 1.172, -2.885}, ArmR = {-1.01, 1.172, -2.885}, Tail1 = {0, 0.685, 1.623}, Tail2 = {0, 1.037, 4.123},
	Tail3 = {0, 1.459, 6.521}, Tail4 = {0, 2.081, 8.687}, Tail5 = {0, 3.012, 10.439},
	LegL = {0.757, 0.09, 0.812}, ShinL = {0.757, -2.344, -0.27}, FootL = {0.757, -4.599, 0.992},
	LegR = {-0.757, 0.09, 0.812}, ShinR = {-0.757, -2.344, -0.27}, FootR = {-0.757, -4.599, 0.992},
}
local ROWS = {
{"breaker","SB_Base","B","Torso",false,{0,2.12,-.35,1,0,0,0,.9397,-.342,0,.342,.9397},0x3a4350,"M",{1.6,.22,.9}},
{"breaker","SB_BaseLit","B","Torso",false,{0,2.25,-.72,1,0,0,0,.9397,-.342,0,.342,.9397},0x7fe9ff,"N",{.9,.06,.04}},
{"breaker","SB_CoilL0","T","Torso",false,{.5,2.55,-.35},0xc46a32,"M",{.49,.49,.086}},
{"breaker","SB_CoilL1","T","Torso",false,{.5,2.67,-.35},0xc46a32,"M",{.49,.49,.086}},
{"breaker","SB_CoilL2","T","Torso",false,{.5,2.79,-.35},0xc46a32,"M",{.49,.49,.086}},
{"breaker","SB_CoilL3","T","Torso",false,{.5,2.91,-.35},0xc46a32,"M",{.49,.49,.086}},
{"breaker","SB_CoilL4","T","Torso",false,{.5,3.03,-.35},0xc46a32,"M",{.49,.49,.086}},
{"breaker","SB_CoilL5","T","Torso",false,{.5,3.15,-.35},0xc46a32,"M",{.49,.49,.086}},
{"breaker","SB_CoilR0","T","Torso",false,{-.5,2.55,-.35},0xc46a32,"M",{.49,.49,.086}},
{"breaker","SB_CoilR1","T","Torso",false,{-.5,2.67,-.35},0xc46a32,"M",{.49,.49,.086}},
{"breaker","SB_CoilR2","T","Torso",false,{-.5,2.79,-.35},0xc46a32,"M",{.49,.49,.086}},
{"breaker","SB_CoilR3","T","Torso",false,{-.5,2.91,-.35},0xc46a32,"M",{.49,.49,.086}},
{"breaker","SB_CoilR4","T","Torso",false,{-.5,3.03,-.35},0xc46a32,"M",{.49,.49,.086}},
{"breaker","SB_CoilR5","T","Torso",false,{-.5,3.15,-.35},0xc46a32,"M",{.49,.49,.086}},
{"breaker","SB_ColumnL","C","Torso",false,{.5,2.85,-.35},0x7b8590,"M",{.26,.26,.95},2,.13,.13},
{"breaker","SB_ColumnR","C","Torso",false,{-.5,2.85,-.35},0x7b8590,"M",{.26,.26,.95},2,.13,.13},
{"breaker","SB_FootL","C","Torso",false,{.5,2.3,-.35},0x2b2f35,"M",{.56,.56,.16},2,.28,.28},
{"breaker","SB_FootR","C","Torso",false,{-.5,2.3,-.35},0x2b2f35,"M",{.56,.56,.16},2,.28,.28},
{"breaker","SB_NeckL","C","Torso",false,{.5,3.38,-.35},0x8e9aa8,"M",{.14,.14,.2},2,.07,.07},
{"breaker","SB_NeckR","C","Torso",false,{-.5,3.38,-.35},0x8e9aa8,"M",{.14,.14,.2},2,.07,.07},
{"breaker","SB_OrbL","S","Torso",false,{.5,3.55,-.35},0x7fe9ff,"N",{.247,.26,.26}},
{"breaker","SB_OrbR","S","Torso",false,{-.5,3.55,-.35},0x7fe9ff,"N",{.247,.26,.26}},
{"breaker","SB_ToroidL","T","Torso",false,{.5,3.52,-.35},0x8e9aa8,"M",{.74,.74,.19}},
{"breaker","SB_ToroidR","T","Torso",false,{-.5,3.52,-.35},0x8e9aa8,"M",{.74,.74,.19}},
{"caltrops","RC_Chute","B","Tail1",false,{0,1.202,3.761,1,0,0,0,.9455,.3256,0,-.3256,.9455},0x2b2f35,"M",{.6,.18,.4}},
{"caltrops","RC_Flap","B","Tail1","RC_FlapHinge",{0,1.536,3.646,1,0,0,0,.9945,-.1045,0,.1045,.9945},0x8e9aa8,"M",{.86,.66,.06}},
{"caltrops","RC_FlapHinge","E","Tail1",false,{0,1.887,3.662,1,0,0,0,.9945,-.1045,0,.1045,.9945}},
{"caltrops","RC_Hopper","B","Tail1",false,{0,1.62,2.85,1,0,0,0,.9945,-.1045,0,.1045,.9945},0x3a4350,"M",{1.05,.78,1.5}},
{"caltrops","RC_Lid","B","Tail1",false,{0,2.043,2.844,1,0,0,0,.9945,-.1045,0,.1045,.9945},0x7b8590,"M",{.9,.08,1.25}},
{"caltrops","RC_Light","B","Tail1",false,{0,1.95,2.1,1,0,0,0,.9945,-.1045,0,.1045,.9945},0xff3048,"N",{.2,.1,.04}},
{"caltrops","RC_Spike0","C","Tail1",false,{-.17,2.136,2.723,1,0,0,0,.9945,-.1045,0,.1045,.9945},0xc9d2dc,"M",{.14,.14,.16},2,.07,0},
{"caltrops","RC_Spike1","C","Tail1",false,{0,2.136,2.723,1,0,0,0,.9945,-.1045,0,.1045,.9945},0xc9d2dc,"M",{.14,.14,.16},2,.07,0},
{"caltrops","RC_Spike2","C","Tail1",false,{.17,2.136,2.723,1,0,0,0,.9945,-.1045,0,.1045,.9945},0xc9d2dc,"M",{.14,.14,.16},2,.07,0},
{"caltrops","RC_Spike3","C","Tail1",false,{-.17,2.161,2.485,1,0,0,0,.9945,-.1045,0,.1045,.9945},0xc9d2dc,"M",{.14,.14,.16},2,.07,0},
{"caltrops","RC_Spike4","C","Tail1",false,{0,2.161,2.485,1,0,0,0,.9945,-.1045,0,.1045,.9945},0xc9d2dc,"M",{.14,.14,.16},2,.07,0},
{"caltrops","RC_Spike5","C","Tail1",false,{.17,2.161,2.485,1,0,0,0,.9945,-.1045,0,.1045,.9945},0xc9d2dc,"M",{.14,.14,.16},2,.07,0},
{"caltrops","RC_Stripe0","B","Tail1",false,{.54,1.573,3.298,1,0,0,0,.9945,-.1045,0,.1045,.9945},0xffb23c,"N",{.03,.62,.14}},
{"caltrops","RC_Stripe1","B","Tail1",false,{.54,1.604,2.999,1,0,0,0,.9945,-.1045,0,.1045,.9945},0x2b2f35,"M",{.03,.62,.14}},
{"caltrops","RC_Stripe2","B","Tail1",false,{.54,1.636,2.701,1,0,0,0,.9945,-.1045,0,.1045,.9945},0xffb23c,"N",{.03,.62,.14}},
{"caltrops","RC_Stripe3","B","Tail1",false,{.54,1.667,2.402,1,0,0,0,.9945,-.1045,0,.1045,.9945},0x2b2f35,"M",{.03,.62,.14}},
{"caltrops","RC_StripeR0","B","Tail1",false,{-.54,1.573,3.298,1,0,0,0,.9945,-.1045,0,.1045,.9945},0xffb23c,"N",{.03,.62,.14}},
{"caltrops","RC_StripeR1","B","Tail1",false,{-.54,1.604,2.999,1,0,0,0,.9945,-.1045,0,.1045,.9945},0x2b2f35,"M",{.03,.62,.14}},
{"caltrops","RC_StripeR2","B","Tail1",false,{-.54,1.636,2.701,1,0,0,0,.9945,-.1045,0,.1045,.9945},0xffb23c,"N",{.03,.62,.14}},
{"caltrops","RC_StripeR3","B","Tail1",false,{-.54,1.667,2.402,1,0,0,0,.9945,-.1045,0,.1045,.9945},0x2b2f35,"M",{.03,.62,.14}},
{"caltrops","RC_Window","B","Tail1",false,{0,2.114,2.6,1,0,0,0,.9945,-.1045,0,.1045,.9945},0x0d1118,"S",{.6,.02,.6}},
{"cmissile","CM_Arm","B","Torso","CM_Cradle",{0,3.36,-1.85,1,0,0,0,.9945,.1045,0,-.1045,.9945},0x7b8590,"M",{.58,.12,2}},
{"cmissile","CM_Band","T","Torso","CM_Missile",{0,3.657,-2.497,1,0,0,0,.9945,.1045,0,-.1045,.9945},0x2b2f35,"M",{.6,.057,.6}},
{"cmissile","CM_Base","B","Torso",false,{0,3.15,-1.85,1,0,0,0,.9945,.1045,0,-.1045,.9945},0x3a4350,"M",{1,.18,2.2}},
{"cmissile","CM_Body","C","Torso","CM_Missile",{0,3.72,-1.9,1,0,0,0,.9945,.1045,0,-.1045,.9945},0xc9d2dc,"M",{.52,2,.52},1,.26,.26},
{"cmissile","CM_Cradle","E","Torso",false,{0,3.32,-.85}},
{"cmissile","CM_Fin0","B","Torso","CM_Missile",{.255,4.062,-1.081,.7071,.7071,0,-.7032,.7032,.1045,.0739,-.0739,.9945},0x3a4350,"M",{.06,.26,.36}},
{"cmissile","CM_Fin1","B","Torso","CM_Missile",{-.255,4.062,-1.081,.7071,-.7071,0,.7032,.7032,.1045,-.0739,-.0739,.9945},0x3a4350,"M",{.06,.26,.36}},
{"cmissile","CM_Fin2","B","Torso","CM_Missile",{-.255,3.556,-1.028,-.7071,-.7071,0,.7032,-.7032,.1045,-.0739,.0739,.9945},0x3a4350,"M",{.06,.26,.36}},
{"cmissile","CM_Fin3","B","Torso","CM_Missile",{.255,3.556,-1.028,-.7071,.7071,0,-.7032,-.7032,.1045,.0739,.0739,.9945},0x3a4350,"M",{.06,.26,.36}},
{"cmissile","CM_Glow","C","Torso","CM_Missile",{0,3.843,-.726,1,0,0,0,.9945,.1045,0,-.1045,.9945},0xff7a1a,"N",{.3,.03,.3},1,.15,.15},
{"cmissile","CM_Missile","E","Torso","CM_Cradle",{0,3.72,-1.9,1,0,0,0,.9945,.1045,0,-.1045,.9945}},
{"cmissile","CM_Nav","B","Torso",false,{0,3.3,-2.95},0xff3048,"N",{.16,.08,.06}},
{"cmissile","CM_Nose","C","Torso","CM_Missile",{0,3.589,-3.143,1,0,0,0,.9945,.1045,0,-.1045,.9945},0xd8392e,"S",{.52,.5,.52},1,.26,.04},
{"cmissile","CM_Nozzle","C","Torso","CM_Missile",{0,3.833,-.826,1,0,0,0,.9945,.1045,0,-.1045,.9945},0x2b2f35,"M",{.48,.18,.48},1,.2,.24},
{"cmissile","CM_RailL","B","Torso",false,{.36,3.32,-1.85,1,0,0,0,.9945,.1045,0,-.1045,.9945},0x8e9aa8,"M",{.1,.14,2.3}},
{"cmissile","CM_RailR","B","Torso",false,{-.36,3.32,-1.85,1,0,0,0,.9945,.1045,0,-.1045,.9945},0x8e9aa8,"M",{.1,.14,2.3}},
{"glider","GW_CanvasL0","B","Torso","GW_WingL",{4.099,1.77,-.616,.9816,0,-.1908,0,1,0,.1908,0,.9816},0xe0742a,"F",{5.32,.03,1.892}},
{"glider","GW_CanvasL1","B","Torso","GW_WingL",{3.381,1.77,.22,.829,0,-.5592,0,1,0,.5592,0,.829},0xe0742a,"F",{4.655,.03,1.806}},
{"glider","GW_CanvasL2","B","Torso","GW_WingL",{2.354,1.77,.521,.515,0,-.8572,0,1,0,.8572,0,.515},0xe0742a,"F",{3.705,.03,1.557}},
{"glider","GW_CanvasR0","B","Torso","GW_WingR",{-4.099,1.77,-.616,.9816,0,.1908,0,1,0,-.1908,0,.9816},0xe0742a,"F",{5.32,.03,1.892}},
{"glider","GW_CanvasR1","B","Torso","GW_WingR",{-3.381,1.77,.22,.829,0,.5592,0,1,0,-.5592,0,.829},0xe0742a,"F",{4.655,.03,1.806}},
{"glider","GW_CanvasR2","B","Torso","GW_WingR",{-2.354,1.77,.521,.515,0,.8572,0,1,0,-.8572,0,.515},0xe0742a,"F",{3.705,.03,1.557}},
{"glider","GW_EdgeL","B","Torso","GW_WingL",{4.45,1.8,-1.35},0xc9d2dc,"M",{5.952,.1,.06}},
{"glider","GW_EdgeR","B","Torso","GW_WingR",{-4.45,1.8,-1.35},0xc9d2dc,"M",{5.952,.1,.06}},
{"glider","GW_KnuckleL","C","Torso",false,{1.17,1.75,-1.15},0x8e9aa8,"M",{.36,.4,.4},0,.2,.2},
{"glider","GW_KnuckleR","C","Torso",false,{-1.17,1.75,-1.15},0x8e9aa8,"M",{.36,.4,.4},0,.2,.2},
{"glider","GW_MountL","B","Torso",false,{.95,1.65,-1.15},0x3a4350,"M",{.4,.5,.8}},
{"glider","GW_MountR","B","Torso",false,{-.95,1.65,-1.15},0x3a4350,"M",{.4,.5,.8}},
{"glider","GW_RodL0","B","Torso","GW_WingL",{3.853,1.75,-.139,.9272,0,-.3746,0,1,0,.3746,0,.9272},0x8e9aa8,"M",{5.4,.1,.1}},
{"glider","GW_RodL1","B","Torso","GW_WingL",{2.878,1.75,.433,.6947,0,-.7193,0,1,0,.7193,0,.6947},0x8e9aa8,"M",{4.4,.1,.1}},
{"glider","GW_RodL2","B","Torso","GW_WingL",{1.86,1.75,.419,.309,0,-.9511,0,1,0,.9511,0,.309},0x8e9aa8,"M",{3.3,.1,.1}},
{"glider","GW_RodR0","B","Torso","GW_WingR",{-3.853,1.75,-.139,.9272,0,.3746,0,1,0,-.3746,0,.9272},0x8e9aa8,"M",{5.4,.1,.1}},
{"glider","GW_RodR1","B","Torso","GW_WingR",{-2.878,1.75,.433,.6947,0,.7193,0,1,0,-.7193,0,.6947},0x8e9aa8,"M",{4.4,.1,.1}},
{"glider","GW_RodR2","B","Torso","GW_WingR",{-1.86,1.75,.419,.309,0,.9511,0,1,0,-.9511,0,.309},0x8e9aa8,"M",{3.3,.1,.1}},
{"glider","GW_SparL","B","Torso","GW_WingL",{4.45,1.8,-1.2},0x3a4350,"M",{6.2,.18,.26}},
{"glider","GW_SparR","B","Torso","GW_WingR",{-4.45,1.8,-1.2},0x3a4350,"M",{6.2,.18,.26}},
{"glider","GW_TipL","B","Torso","GW_WingL",{7.7,1.8,-1.2},0xffb23c,"N",{.3,.16,.3}},
{"glider","GW_TipR","B","Torso","GW_WingR",{-7.7,1.8,-1.2},0xffb23c,"N",{.3,.16,.3}},
{"glider","GW_WingL","E","Torso",false,{1.35,1.75,-1.15}},
{"glider","GW_WingR","E","Torso",false,{-1.35,1.75,-1.15}},
{"goo","GB_BraceL","B","Neck",false,{.92,1.2,-4.45,1,0,0,0,.9397,.342,0,-.342,.9397},0x7b8590,"M",{.16,1.6,.5}},
{"goo","GB_BraceR","B","Neck",false,{-.92,1.2,-4.45,1,0,0,0,.9397,.342,0,-.342,.9397},0x7b8590,"M",{.16,1.6,.5}},
{"goo","GB_ClampL","T","Neck",false,{1.12,.42,-4.55},0x7b8590,"M",{.96,.095,.96}},
{"goo","GB_ClampR","T","Neck",false,{-1.12,.42,-4.55},0x7b8590,"M",{.96,.095,.96}},
{"goo","GB_Feed","C","Neck",false,{0,-.15,-5.6,1,0,0,0,.9903,-.1392,0,.1392,.9903},0x1d2129,"S",{.24,1.4,.24},1,.12,.12},
{"goo","GB_GooL","S","Neck",false,{1.12,.37,-4.55},0x9cff3a,"N",{.647,.68,.92}},
{"goo","GB_GooR","S","Neck",false,{-1.12,.37,-4.55},0x9cff3a,"N",{.647,.68,.92}},
{"goo","GB_Mouth","C","Head",false,{0,-.43,-7.26,1,0,0,0,.9848,.1736,0,-.1736,.9848},0x0d1118,"S",{.2,.03,.2},1,.1,.1},
{"goo","GB_MouthRing","T","Head",false,{0,-.42,-7.24,1,0,0,0,.9848,.1736,0,-.1736,.9848},0x9cff3a,"N",{.32,.057,.32}},
{"goo","GB_Nozzle","C","Head",false,{0,-.38,-7,1,0,0,0,.9848,.1736,0,-.1736,.9848},0x8e9aa8,"M",{.34,.5,.34},1,.17,.12},
{"goo","GB_NozzleBlock","B","Head",false,{0,-.32,-6.55},0x3a4350,"M",{.55,.4,.6}},
{"goo","GB_SacL","S","Neck",false,{1.12,.42,-4.55},0xdfeee0,"G",{.776,.864,1.104}},
{"goo","GB_SacR","S","Neck",false,{-1.12,.42,-4.55},0xdfeee0,"G",{.776,.864,1.104}},
{"goo","GB_Saddle","B","Neck",false,{0,2.05,-4.3,1,0,0,0,.8829,.4695,0,-.4695,.8829},0x3a4350,"M",{1.1,.18,.7}},
{"goo","GB_StrapL","B","Neck",false,{.82,.52,-4.55},0x2b2f35,"M",{.3,.16,.5}},
{"goo","GB_StrapR","B","Neck",false,{-.82,.52,-4.55},0x2b2f35,"M",{.3,.16,.5}},
{"hadren","AI_CapBot","C","Torso",false,{1.738,.459,-2.95,.9511,-.309,0,.309,.9511,0,0,0,1},0x8e9aa8,"M",{.48,.48,.16},2,.24,.24},
{"hadren","AI_CapTop","C","Torso",false,{1.33,1.715,-2.95,.9511,-.309,0,.309,.9511,0,0,0,1},0x8e9aa8,"M",{.48,.48,.16},2,.24,.24},
{"hadren","AI_Fluid","C","Torso","AI_Level",{1.546,1.049,-2.95,.9511,-.309,0,.309,.9511,0,0,0,1},0x5fd16a,"N",{.32,.32,1.06},2,.16,.16},
{"hadren","AI_Frame","B","Torso",false,{1.306,1.013,-2.95,.9511,-.309,0,.309,.9511,0,0,0,1},0x3a4350,"M",{.18,1.5,.5}},
{"hadren","AI_Glass","C","Torso",false,{1.534,1.087,-2.95,.9511,-.309,0,.309,.9511,0,0,0,1},0xe8f2ea,"G",{.4,.4,1.18},2,.2,.2},
{"hadren","AI_Hose0","C","Torso",false,{1.631,.367,-3.175,.8635,-.0322,.5033,0,.998,.0638,-.5043,-.0551,.8618},0x1d2129,"S",{.14,.602,.14},1,.07,.07},
{"hadren","AI_Hose1","C","Torso",false,{1.325,.6,-3.65,.8192,.3634,.4436,0,.7736,-.6337,-.5735,.5192,.6337},0x1d2129,"S",{.14,.869,.14},1,.07,.07},
{"hadren","AI_Hose2","C","Torso",false,{.925,1.1,-4,.4061,.6511,.6412,0,.7017,-.7125,-.9138,.2894,.285},0x1d2129,"S",{.14,.782,.14},1,.07,.07},
{"hadren","AI_Level","E","Torso",false,{1.713,.535,-2.95,.9511,-.309,0,.309,.9511,0,0,0,1}},
{"hadren","AI_Needle","C","Torso",false,{.62,1.42,-4.15,.4472,.5963,.6667,0,.7454,-.6667,-.8944,.2981,.3333},0xc9d2dc,"M",{.08,.3,.08},1,.04,.04},
{"hadren","AI_Pip","B","Torso",false,{1.582,1.523,-2.95,.9511,-.309,0,.309,.9511,0,0,0,1},0x5fd16a,"N",{.04,.3,.12}},
{"hadren","AI_Plunger","E","Torso",false,{1.299,1.81,-2.95,.9511,-.309,0,.309,.9511,0,0,0,1}},
{"hadren","AI_Rod","C","Torso","AI_Plunger",{1.231,2.019,-2.95,.9511,-.309,0,.309,.9511,0,0,0,1},0xc9d2dc,"M",{.1,.1,.44},2,.05,.05},
{"hadren","AI_Thumb","C","Torso","AI_Plunger",{1.157,2.247,-2.95,.9511,-.309,0,.309,.9511,0,0,0,1},0x7b8590,"M",{.32,.32,.07},2,.16,.16},
{"plating","BP_Edge0L","B","Torso",false,{.835,2.943,-2.881,1,0,0,0,.9511,.309,0,-.309,.9511},0x7b8590,"M",{.1,.22,1.152}},
{"plating","BP_Edge0R","B","Torso",false,{-.835,2.943,-2.881,1,0,0,0,.9511,.309,0,-.309,.9511},0x7b8590,"M",{.1,.22,1.152}},
{"plating","BP_Edge1L","B","Torso",false,{.91,2.99,-1.996,1,0,0,0,.9976,.0698,0,-.0698,.9976},0x7b8590,"M",{.1,.22,1.2}},
{"plating","BP_Edge1R","B","Torso",false,{-.91,2.99,-1.996,1,0,0,0,.9976,.0698,0,-.0698,.9976},0x7b8590,"M",{.1,.22,1.2}},
{"plating","BP_Edge2L","B","Torso",false,{.885,2.542,-1.115,1,0,0,0,.9703,-.2419,0,.2419,.9703},0x7b8590,"M",{.1,.22,1.152}},
{"plating","BP_Edge2R","B","Torso",false,{-.885,2.542,-1.115,1,0,0,0,.9703,-.2419,0,.2419,.9703},0x7b8590,"M",{.1,.22,1.152}},
{"plating","BP_Edge3L","B","Torso",false,{.81,1.994,-.272,1,0,0,0,.9272,-.3746,0,.3746,.9272},0x7b8590,"M",{.1,.22,1.104}},
{"plating","BP_Edge3R","B","Torso",false,{-.81,1.994,-.272,1,0,0,0,.9272,-.3746,0,.3746,.9272},0x7b8590,"M",{.1,.22,1.104}},
{"plating","BP_Edge4L","B","Torso",false,{.735,1.444,.579,1,0,0,0,.9397,-.342,0,.342,.9397},0x7b8590,"M",{.1,.22,1.056}},
{"plating","BP_Edge4R","B","Torso",false,{-.735,1.444,.579,1,0,0,0,.9397,-.342,0,.342,.9397},0x7b8590,"M",{.1,.22,1.056}},
{"plating","BP_Edge5L","B","Tail1",false,{.635,1.141,1.49,1,0,0,0,.9848,-.1736,0,.1736,.9848},0x7b8590,"M",{.1,.22,1.056}},
{"plating","BP_Edge5R","B","Tail1",false,{-.635,1.141,1.49,1,0,0,0,.9848,-.1736,0,.1736,.9848},0x7b8590,"M",{.1,.22,1.056}},
{"plating","BP_Edge6L","B","Tail1",false,{.535,1.32,2.494,1,0,0,0,.9945,-.1045,0,.1045,.9945},0x7b8590,"M",{.1,.22,1.008}},
{"plating","BP_Edge6R","B","Tail1",false,{-.535,1.32,2.494,1,0,0,0,.9945,-.1045,0,.1045,.9945},0x7b8590,"M",{.1,.22,1.008}},
{"plating","BP_Edge7L","B","Tail1",false,{.46,1.44,3.496,1,0,0,0,.9976,-.0698,0,.0698,.9976},0x7b8590,"M",{.1,.22,.96}},
{"plating","BP_Edge7R","B","Tail1",false,{-.46,1.44,3.496,1,0,0,0,.9976,-.0698,0,.0698,.9976},0x7b8590,"M",{.1,.22,.96}},
{"plating","BP_Edge8L","B","Tail2",false,{.385,1.64,4.494,1,0,0,0,.9945,-.1045,0,.1045,.9945},0x7b8590,"M",{.1,.22,.912}},
{"plating","BP_Edge8R","B","Tail2",false,{-.385,1.64,4.494,1,0,0,0,.9945,-.1045,0,.1045,.9945},0x7b8590,"M",{.1,.22,.912}},
{"plating","BP_Edge9L","B","Tail2",false,{.32,1.841,5.442,1,0,0,0,.9903,-.1392,0,.1392,.9903},0x7b8590,"M",{.1,.22,.864}},
{"plating","BP_Edge9R","B","Tail2",false,{-.32,1.841,5.442,1,0,0,0,.9903,-.1392,0,.1392,.9903},0x7b8590,"M",{.1,.22,.864}},
{"plating","BP_Plate0","B","Torso",false,{0,3,-2.9,1,0,0,0,.9511,.309,0,-.309,.9511},0x3a4350,"M",{1.75,.16,1.2}},
{"plating","BP_Plate1","B","Torso",false,{0,3.05,-2,1,0,0,0,.9976,.0698,0,-.0698,.9976},0x3a4350,"M",{1.9,.16,1.25}},
{"plating","BP_Plate2","B","Torso",false,{0,2.6,-1.1,1,0,0,0,.9703,-.2419,0,.2419,.9703},0x3a4350,"M",{1.85,.16,1.2}},
{"plating","BP_Plate3","B","Torso",false,{0,2.05,-.25,1,0,0,0,.9272,-.3746,0,.3746,.9272},0x3a4350,"M",{1.7,.16,1.15}},
{"plating","BP_Plate4","B","Torso",false,{0,1.5,.6,1,0,0,0,.9397,-.342,0,.342,.9397},0x3a4350,"M",{1.55,.16,1.1}},
{"plating","BP_Plate5","B","Tail1",false,{0,1.2,1.5,1,0,0,0,.9848,-.1736,0,.1736,.9848},0x3a4350,"M",{1.35,.16,1.1}},
{"plating","BP_Plate6","B","Tail1",false,{0,1.38,2.5,1,0,0,0,.9945,-.1045,0,.1045,.9945},0x3a4350,"M",{1.15,.16,1.05}},
{"plating","BP_Plate7","B","Tail1",false,{0,1.5,3.5,1,0,0,0,.9976,-.0698,0,.0698,.9976},0x3a4350,"M",{1,.16,1}},
{"plating","BP_Plate8","B","Tail2",false,{0,1.7,4.5,1,0,0,0,.9945,-.1045,0,.1045,.9945},0x3a4350,"M",{.85,.16,.95}},
{"plating","BP_Plate9","B","Tail2",false,{0,1.9,5.45,1,0,0,0,.9903,-.1392,0,.1392,.9903},0x3a4350,"M",{.72,.16,.9}},
{"plating","BP_Ridge0","B","Torso",false,{0,3.095,-2.931,1,0,0,0,.9511,.309,0,-.309,.9511},0x8e9aa8,"M",{.18,.08,1.08}},
{"plating","BP_Ridge1","B","Torso",false,{0,3.15,-2.007,1,0,0,0,.9976,.0698,0,-.0698,.9976},0x8e9aa8,"M",{.18,.08,1.125}},
{"plating","BP_Ridge2","B","Torso",false,{0,2.697,-1.076,1,0,0,0,.9703,-.2419,0,.2419,.9703},0x8e9aa8,"M",{.18,.08,1.08}},
{"plating","BP_Ridge3","B","Torso",false,{0,2.143,-.213,1,0,0,0,.9272,-.3746,0,.3746,.9272},0x8e9aa8,"M",{.18,.08,1.035}},
{"plating","BP_Ridge4","B","Torso",false,{0,1.594,.634,1,0,0,0,.9397,-.342,0,.342,.9397},0x8e9aa8,"M",{.18,.08,.99}},
{"plating","BP_Ridge5","B","Tail1",false,{0,1.298,1.517,1,0,0,0,.9848,-.1736,0,.1736,.9848},0x8e9aa8,"M",{.18,.08,.99}},
{"plating","BP_Ridge6","B","Tail1",false,{0,1.479,2.51,1,0,0,0,.9945,-.1045,0,.1045,.9945},0x8e9aa8,"M",{.18,.08,.945}},
{"plating","BP_Ridge7","B","Tail1",false,{0,1.6,3.507,1,0,0,0,.9976,-.0698,0,.0698,.9976},0x8e9aa8,"M",{.18,.08,.9}},
{"plating","BP_Ridge8","B","Tail2",false,{0,1.799,4.51,1,0,0,0,.9945,-.1045,0,.1045,.9945},0x8e9aa8,"M",{.18,.08,.855}},
{"plating","BP_Ridge9","B","Tail2",false,{0,1.999,5.464,1,0,0,0,.9903,-.1392,0,.1392,.9903},0x8e9aa8,"M",{.18,.08,.81}},
{"plating","BP_Rivet0L","C","Torso",false,{.655,2.974,-3.27},0xc9d2dc,"M",{.089,.085,.1},2,.044,.044},
{"plating","BP_Rivet0R","C","Torso",false,{-.655,2.974,-3.27},0xc9d2dc,"M",{.089,.085,.1},2,.044,.044},
{"plating","BP_Rivet1L","C","Torso",false,{.73,3.114,-2.38},0xc9d2dc,"M",{.089,.085,.1},2,.044,.044},
{"plating","BP_Rivet1R","C","Torso",false,{-.73,3.114,-2.38},0xc9d2dc,"M",{.089,.085,.1},2,.044,.044},
{"plating","BP_Rivet2L","C","Torso",false,{.705,2.774,-1.428},0xc9d2dc,"M",{.089,.085,.1},2,.044,.044},
{"plating","BP_Rivet2R","C","Torso",false,{-.705,2.774,-1.428},0xc9d2dc,"M",{.089,.085,.1},2,.044,.044},
{"plating","BP_Rivet3L","C","Torso",false,{.63,2.263,-.536},0xc9d2dc,"M",{.089,.085,.1},2,.044,.044},
{"plating","BP_Rivet3R","C","Torso",false,{-.63,2.263,-.536},0xc9d2dc,"M",{.089,.085,.1},2,.044,.044},
{"plating","BP_Rivet4L","C","Torso",false,{.555,1.697,.321},0xc9d2dc,"M",{.089,.085,.1},2,.044,.044},
{"plating","BP_Rivet4R","C","Torso",false,{-.555,1.697,.321},0xc9d2dc,"M",{.089,.085,.1},2,.044,.044},
{"plating","BP_Rivet5L","C","Tail1",false,{.455,1.346,1.191},0xc9d2dc,"M",{.089,.085,.1},2,.044,.044},
{"plating","BP_Rivet5R","C","Tail1",false,{-.455,1.346,1.191},0xc9d2dc,"M",{.089,.085,.1},2,.044,.044},
{"plating","BP_Rivet6L","C","Tail1",false,{.355,1.502,2.196},0xc9d2dc,"M",{.089,.085,.1},2,.044,.044},
{"plating","BP_Rivet6R","C","Tail1",false,{-.355,1.502,2.196},0xc9d2dc,"M",{.089,.085,.1},2,.044,.044},
{"plating","BP_Rivet7L","C","Tail1",false,{.28,1.611,3.207},0xc9d2dc,"M",{.089,.085,.1},2,.044,.044},
{"plating","BP_Rivet7R","C","Tail1",false,{-.28,1.611,3.207},0xc9d2dc,"M",{.089,.085,.1},2,.044,.044},
{"plating","BP_Rivet8L","C","Tail2",false,{.205,1.819,4.226},0xc9d2dc,"M",{.089,.085,.1},2,.044,.044},
{"plating","BP_Rivet8R","C","Tail2",false,{-.205,1.819,4.226},0xc9d2dc,"M",{.089,.085,.1},2,.044,.044},
{"plating","BP_Rivet9L","C","Tail2",false,{.14,2.027,5.195},0xc9d2dc,"M",{.089,.085,.1},2,.044,.044},
{"plating","BP_Rivet9R","C","Tail2",false,{-.14,2.027,5.195},0xc9d2dc,"M",{.089,.085,.1},2,.044,.044},
{"quills","QL_BodyL","B","Torso","QL_PodL",{1.32,2.171,-1.948,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x3a4350,"M",{.82,.74,1.55}},
{"quills","QL_BodyR","B","Torso","QL_PodR",{-1.32,2.171,-1.948,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x3a4350,"M",{.82,.74,1.55}},
{"quills","QL_FaceL","B","Torso","QL_PodL",{1.32,2.337,-2.73,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x8e9aa8,"M",{.86,.78,.08}},
{"quills","QL_FaceR","B","Torso","QL_PodR",{-1.32,2.337,-2.73,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x8e9aa8,"M",{.86,.78,.08}},
{"quills","QL_FinL0","B","Torso","QL_PodL",{1.32,1.644,-1.395,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x7b8590,"M",{.6,.1,.06}},
{"quills","QL_FinL1","B","Torso","QL_PodL",{1.32,1.686,-1.591,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x7b8590,"M",{.6,.1,.06}},
{"quills","QL_FinL2","B","Torso","QL_PodL",{1.32,1.728,-1.786,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x7b8590,"M",{.6,.1,.06}},
{"quills","QL_FinR0","B","Torso","QL_PodR",{-1.32,1.644,-1.395,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x7b8590,"M",{.6,.1,.06}},
{"quills","QL_FinR1","B","Torso","QL_PodR",{-1.32,1.686,-1.591,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x7b8590,"M",{.6,.1,.06}},
{"quills","QL_FinR2","B","Torso","QL_PodR",{-1.32,1.728,-1.786,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x7b8590,"M",{.6,.1,.06}},
{"quills","QL_MouthL0","C","Torso","QL_PodL",{1.12,2.518,-2.763,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x0d1118,"S",{.22,.02,.22},1,.11,.11},
{"quills","QL_MouthL1","C","Torso","QL_PodL",{1.52,2.518,-2.763,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x0d1118,"S",{.22,.02,.22},1,.11,.11},
{"quills","QL_MouthL2","C","Torso","QL_PodL",{1.32,2.185,-2.834,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x0d1118,"S",{.22,.02,.22},1,.11,.11},
{"quills","QL_MouthR0","C","Torso","QL_PodR",{-1.5,2.352,-2.799,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x0d1118,"S",{.22,.02,.22},1,.11,.11},
{"quills","QL_MouthR1","C","Torso","QL_PodR",{-1.14,2.352,-2.799,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x0d1118,"S",{.22,.02,.22},1,.11,.11},
{"quills","QL_PodL","E","Torso",false,{1.32,2.15,-1.3,1,0,0,0,.9781,-.2079,0,.2079,.9781}},
{"quills","QL_PodR","E","Torso",false,{-1.32,2.15,-1.3,1,0,0,0,.9781,-.2079,0,.2079,.9781}},
{"quills","QL_RingL0","T","Torso","QL_PodL",{1.12,2.516,-2.754,1,0,0,0,.9781,-.2079,0,.2079,.9781},0xff6212,"N",{.35,.048,.35}},
{"quills","QL_RingL1","T","Torso","QL_PodL",{1.52,2.516,-2.754,1,0,0,0,.9781,-.2079,0,.2079,.9781},0xff6212,"N",{.35,.048,.35}},
{"quills","QL_RingL2","T","Torso","QL_PodL",{1.32,2.183,-2.824,1,0,0,0,.9781,-.2079,0,.2079,.9781},0xff6212,"N",{.35,.048,.35}},
{"quills","QL_RingR0","T","Torso","QL_PodR",{-1.5,2.35,-2.789,1,0,0,0,.9781,-.2079,0,.2079,.9781},0xff6212,"N",{.35,.048,.35}},
{"quills","QL_RingR1","T","Torso","QL_PodR",{-1.14,2.35,-2.789,1,0,0,0,.9781,-.2079,0,.2079,.9781},0xff6212,"N",{.35,.048,.35}},
{"quills","QL_StripL","B","Torso","QL_PodL",{1.74,2.288,-1.923,1,0,0,0,.9781,-.2079,0,.2079,.9781},0xff6212,"N",{.04,.07,1.1}},
{"quills","QL_StripR","B","Torso","QL_PodR",{-1.74,2.288,-1.923,1,0,0,0,.9781,-.2079,0,.2079,.9781},0xff6212,"N",{.04,.07,1.1}},
{"quills","QL_TipL0","C","Torso","QL_PodL",{1.12,2.503,-2.695,1,0,0,0,.9781,-.2079,0,.2079,.9781},0xc9d2dc,"M",{.14,.24,.14},1,.07,0},
{"quills","QL_TipL1","C","Torso","QL_PodL",{1.52,2.503,-2.695,1,0,0,0,.9781,-.2079,0,.2079,.9781},0xc9d2dc,"M",{.14,.24,.14},1,.07,0},
{"quills","QL_TipL2","C","Torso","QL_PodL",{1.32,2.171,-2.766,1,0,0,0,.9781,-.2079,0,.2079,.9781},0xc9d2dc,"M",{.14,.24,.14},1,.07,0},
{"quills","QL_TipR0","C","Torso","QL_PodR",{-1.5,2.337,-2.73,1,0,0,0,.9781,-.2079,0,.2079,.9781},0xc9d2dc,"M",{.14,.24,.14},1,.07,0},
{"quills","QL_TipR1","C","Torso","QL_PodR",{-1.14,2.337,-2.73,1,0,0,0,.9781,-.2079,0,.2079,.9781},0xc9d2dc,"M",{.14,.24,.14},1,.07,0},
{"quills","QL_TopL","B","Torso","QL_PodL",{1.32,2.552,-1.816,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x7b8590,"M",{.68,.07,1.2}},
{"quills","QL_TopR","B","Torso","QL_PodR",{-1.32,2.552,-1.816,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x7b8590,"M",{.68,.07,1.2}},
{"quills","QL_TubeL0","C","Torso","QL_PodL",{1.12,2.495,-2.656,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x2b2f35,"M",{.3,.2,.3},1,.15,.15},
{"quills","QL_TubeL1","C","Torso","QL_PodL",{1.52,2.495,-2.656,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x2b2f35,"M",{.3,.2,.3},1,.15,.15},
{"quills","QL_TubeL2","C","Torso","QL_PodL",{1.32,2.163,-2.727,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x2b2f35,"M",{.3,.2,.3},1,.15,.15},
{"quills","QL_TubeR0","C","Torso","QL_PodR",{-1.5,2.329,-2.691,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x2b2f35,"M",{.3,.2,.3},1,.15,.15},
{"quills","QL_TubeR1","C","Torso","QL_PodR",{-1.14,2.329,-2.691,1,0,0,0,.9781,-.2079,0,.2079,.9781},0x2b2f35,"M",{.3,.2,.3},1,.15,.15},
{"quills","QL_YokeL","B","Torso",false,{1.14,1.77,-1.85},0x2b2f35,"M",{.34,.36,.7}},
{"quills","QL_YokeR","B","Torso",false,{-1.14,1.77,-1.85},0x2b2f35,"M",{.34,.36,.7}},
{"smoke","SP_BandL0","T","Torso",false,{.42,1.38,.7},0x2b2f35,"M",{.68,.057,.68}},
{"smoke","SP_BandL1","T","Torso",false,{.42,1.38,1.12},0x2b2f35,"M",{.68,.057,.68}},
{"smoke","SP_BandL2","T","Torso",false,{.42,1.38,1.54},0x2b2f35,"M",{.68,.057,.68}},
{"smoke","SP_BandR0","T","Torso",false,{-.42,1.38,.7},0x2b2f35,"M",{.68,.057,.68}},
{"smoke","SP_BandR1","T","Torso",false,{-.42,1.38,1.12},0x2b2f35,"M",{.68,.057,.68}},
{"smoke","SP_BandR2","T","Torso",false,{-.42,1.38,1.54},0x2b2f35,"M",{.68,.057,.68}},
{"smoke","SP_CanL","C","Torso",false,{.42,1.38,1.2},0x7b8590,"M",{.6,1.5,.6},1,.3,.3},
{"smoke","SP_CanR","C","Torso",false,{-.42,1.38,1.2},0x7b8590,"M",{.6,1.5,.6},1,.3,.3},
{"smoke","SP_CapL","C","Torso",false,{.42,1.38,.42},0x8e9aa8,"M",{.48,.1,.48},1,.24,.16},
{"smoke","SP_CapR","C","Torso",false,{-.42,1.38,.42},0x8e9aa8,"M",{.48,.1,.48},1,.24,.16},
{"smoke","SP_Gauge","B","Torso",false,{0,1.15,.45},0x2b2f35,"M",{.36,.22,.16}},
{"smoke","SP_GaugeLit","B","Torso",false,{0,1.17,.36},0xb48cff,"N",{.26,.1,.02}},
{"smoke","SP_LouvreHingeL0","E","Torso",false,{.42,1.54,2.08}},
{"smoke","SP_LouvreHingeL1","E","Torso",false,{.42,1.38,2.08}},
{"smoke","SP_LouvreHingeL2","E","Torso",false,{.42,1.22,2.08}},
{"smoke","SP_LouvreHingeR0","E","Torso",false,{-.42,1.54,2.08}},
{"smoke","SP_LouvreHingeR1","E","Torso",false,{-.42,1.38,2.08}},
{"smoke","SP_LouvreHingeR2","E","Torso",false,{-.42,1.22,2.08}},
{"smoke","SP_LouvreL0","B","Torso","SP_LouvreHingeL0",{.42,1.54,2.08},0x8e9aa8,"M",{.5,.11,.03}},
{"smoke","SP_LouvreL1","B","Torso","SP_LouvreHingeL1",{.42,1.38,2.08},0x8e9aa8,"M",{.5,.11,.03}},
{"smoke","SP_LouvreL2","B","Torso","SP_LouvreHingeL2",{.42,1.22,2.08},0x8e9aa8,"M",{.5,.11,.03}},
{"smoke","SP_LouvreR0","B","Torso","SP_LouvreHingeR0",{-.42,1.54,2.08},0x8e9aa8,"M",{.5,.11,.03}},
{"smoke","SP_LouvreR1","B","Torso","SP_LouvreHingeR1",{-.42,1.38,2.08},0x8e9aa8,"M",{.5,.11,.03}},
{"smoke","SP_LouvreR2","B","Torso","SP_LouvreHingeR2",{-.42,1.22,2.08},0x8e9aa8,"M",{.5,.11,.03}},
{"smoke","SP_Saddle","B","Torso",false,{0,1,1.05},0x3a4350,"M",{1.3,.2,1.3}},
{"smoke","SP_VentL","C","Torso",false,{.42,1.38,2},0x0d1118,"S",{.6,.12,.6},1,.3,.3},
{"smoke","SP_VentR","C","Torso",false,{-.42,1.38,2},0x0d1118,"S",{.6,.12,.6},1,.3,.3},
{"smoke","SP_VentRingL","T","Torso",false,{.42,1.38,2.04},0xb48cff,"N",{.67,.067,.67}},
{"smoke","SP_VentRingR","T","Torso",false,{-.42,1.38,2.04},0xb48cff,"N",{.67,.067,.67}},
{"strobe","SF_Band0","B","Head",false,{-2.365,.932,-5.27,.1392,-.9903,0,.9903,.1392,0,0,0,1},0x3a4350,"M",{.62,.2,.3}},
{"strobe","SF_Band1","B","Head",false,{-2.237,1.615,-5.27,.4131,-.9107,0,.9107,.4131,0,0,0,1},0x3a4350,"M",{.62,.2,.3}},
{"strobe","SF_Band10","B","Head",false,{2.365,.932,-5.27,.1392,.9903,0,-.9903,.1392,0,0,0,1},0x3a4350,"M",{.62,.2,.3}},
{"strobe","SF_Band2","B","Head",false,{-1.947,2.281,-5.27,.6534,-.757,0,.757,.6534,0,0,0,1},0x3a4350,"M",{.62,.2,.3}},
{"strobe","SF_Band3","B","Head",false,{-1.462,2.868,-5.27,.8406,-.5417,0,.5417,.8406,0,0,0,1},0x3a4350,"M",{.62,.2,.3}},
{"strobe","SF_Band4","B","Head",false,{-.789,3.28,-5.27,.9593,-.2823,0,.2823,.9593,0,0,0,1},0x3a4350,"M",{.62,.2,.3}},
{"strobe","SF_Band5","B","Head",false,{0,3.43,-5.27},0x3a4350,"M",{.62,.2,.3}},
{"strobe","SF_Band6","B","Head",false,{.789,3.28,-5.27,.9593,.2823,0,-.2823,.9593,0,0,0,1},0x3a4350,"M",{.62,.2,.3}},
{"strobe","SF_Band7","B","Head",false,{1.462,2.868,-5.27,.8406,.5417,0,-.5417,.8406,0,0,0,1},0x3a4350,"M",{.62,.2,.3}},
{"strobe","SF_Band8","B","Head",false,{1.947,2.281,-5.27,.6534,.757,0,-.757,.6534,0,0,0,1},0x3a4350,"M",{.62,.2,.3}},
{"strobe","SF_Band9","B","Head",false,{2.237,1.615,-5.27,.4131,.9107,0,-.9107,.4131,0,0,0,1},0x3a4350,"M",{.62,.2,.3}},
{"strobe","SF_Bezel0","C","Head",false,{-2.583,.963,-5.35},0x8e9aa8,"M",{.42,.12,.42},1,.21,.21},
{"strobe","SF_Bezel1","C","Head",false,{-2.438,1.706,-5.35},0x8e9aa8,"M",{.42,.12,.42},1,.21,.21},
{"strobe","SF_Bezel10","C","Head",false,{2.583,.963,-5.35},0x8e9aa8,"M",{.42,.12,.42},1,.21,.21},
{"strobe","SF_Bezel2","C","Head",false,{-2.114,2.424,-5.35},0x8e9aa8,"M",{.42,.12,.42},1,.21,.21},
{"strobe","SF_Bezel3","C","Head",false,{-1.581,3.053,-5.35},0x8e9aa8,"M",{.42,.12,.42},1,.21,.21},
{"strobe","SF_Bezel4","C","Head",false,{-.851,3.491,-5.35},0x8e9aa8,"M",{.42,.12,.42},1,.21,.21},
{"strobe","SF_Bezel5","C","Head",false,{0,3.65,-5.35},0x8e9aa8,"M",{.42,.12,.42},1,.21,.21},
{"strobe","SF_Bezel6","C","Head",false,{.851,3.491,-5.35},0x8e9aa8,"M",{.42,.12,.42},1,.21,.21},
{"strobe","SF_Bezel7","C","Head",false,{1.581,3.053,-5.35},0x8e9aa8,"M",{.42,.12,.42},1,.21,.21},
{"strobe","SF_Bezel8","C","Head",false,{2.114,2.424,-5.35},0x8e9aa8,"M",{.42,.12,.42},1,.21,.21},
{"strobe","SF_Bezel9","C","Head",false,{2.438,1.706,-5.35},0x8e9aa8,"M",{.42,.12,.42},1,.21,.21},
{"strobe","SF_Dish0","C","Head",false,{-2.583,.963,-5.42},0xdfe6ee,"M",{.34,.03,.34},1,.17,.17},
{"strobe","SF_Dish1","C","Head",false,{-2.438,1.706,-5.42},0xdfe6ee,"M",{.34,.03,.34},1,.17,.17},
{"strobe","SF_Dish10","C","Head",false,{2.583,.963,-5.42},0xdfe6ee,"M",{.34,.03,.34},1,.17,.17},
{"strobe","SF_Dish2","C","Head",false,{-2.114,2.424,-5.42},0xdfe6ee,"M",{.34,.03,.34},1,.17,.17},
{"strobe","SF_Dish3","C","Head",false,{-1.581,3.053,-5.42},0xdfe6ee,"M",{.34,.03,.34},1,.17,.17},
{"strobe","SF_Dish4","C","Head",false,{-.851,3.491,-5.42},0xdfe6ee,"M",{.34,.03,.34},1,.17,.17},
{"strobe","SF_Dish5","C","Head",false,{0,3.65,-5.42},0xdfe6ee,"M",{.34,.03,.34},1,.17,.17},
{"strobe","SF_Dish6","C","Head",false,{.851,3.491,-5.42},0xdfe6ee,"M",{.34,.03,.34},1,.17,.17},
{"strobe","SF_Dish7","C","Head",false,{1.581,3.053,-5.42},0xdfe6ee,"M",{.34,.03,.34},1,.17,.17},
{"strobe","SF_Dish8","C","Head",false,{2.114,2.424,-5.42},0xdfe6ee,"M",{.34,.03,.34},1,.17,.17},
{"strobe","SF_Dish9","C","Head",false,{2.438,1.706,-5.42},0xdfe6ee,"M",{.34,.03,.34},1,.17,.17},
{"strobe","SF_Hub","B","Head",false,{0,1.15,-5.32},0x3a4350,"M",{.7,.4,.24}},
{"strobe","SF_HubLit","B","Head",false,{0,1.15,-5.45},0xffe7b0,"N",{.4,.12,.02}},
{"strobe","SF_Lamp0","C","Head",false,{-2.583,.963,-5.45},0xffe7b0,"N",{.22,.05,.22},1,.11,.11},
{"strobe","SF_Lamp1","C","Head",false,{-2.438,1.706,-5.45},0xffe7b0,"N",{.22,.05,.22},1,.11,.11},
{"strobe","SF_Lamp10","C","Head",false,{2.583,.963,-5.45},0xffe7b0,"N",{.22,.05,.22},1,.11,.11},
{"strobe","SF_Lamp2","C","Head",false,{-2.114,2.424,-5.45},0xffe7b0,"N",{.22,.05,.22},1,.11,.11},
{"strobe","SF_Lamp3","C","Head",false,{-1.581,3.053,-5.45},0xffe7b0,"N",{.22,.05,.22},1,.11,.11},
{"strobe","SF_Lamp4","C","Head",false,{-.851,3.491,-5.45},0xffe7b0,"N",{.22,.05,.22},1,.11,.11},
{"strobe","SF_Lamp5","C","Head",false,{0,3.65,-5.45},0xffe7b0,"N",{.22,.05,.22},1,.11,.11},
{"strobe","SF_Lamp6","C","Head",false,{.851,3.491,-5.45},0xffe7b0,"N",{.22,.05,.22},1,.11,.11},
{"strobe","SF_Lamp7","C","Head",false,{1.581,3.053,-5.45},0xffe7b0,"N",{.22,.05,.22},1,.11,.11},
{"strobe","SF_Lamp8","C","Head",false,{2.114,2.424,-5.45},0xffe7b0,"N",{.22,.05,.22},1,.11,.11},
{"strobe","SF_Lamp9","C","Head",false,{2.438,1.706,-5.45},0xffe7b0,"N",{.22,.05,.22},1,.11,.11},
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

function M.isHerrera(char)
	local sp = char:GetAttribute("Species")
	if sp ~= nil then return sp == "Herrera" end
	local t = char:FindFirstChild("Torso")
	return t ~= nil and t:FindFirstChild("Torso_hump") ~= nil and t:FindFirstChild("Torso_chest") ~= nil
end

function M.scaleOf(char)
	local t = char:FindFirstChild("Torso")
	local b = t and t:FindFirstChild("Torso_chest")
	if b and b:IsA("BasePart") then return b.Size.Y / 2.6148 end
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
	if m == "F" then p.Transparency = 0.18 end -- film (the glider canvas)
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
	if not M.isHerrera(char) then return nil, "notHerrera" end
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
