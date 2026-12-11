-- TenoKitLooksV2 v1.1 (Mecha Dino Arena) — GENERATED from the Blender kit designs (docs/mockups/teno_kit_v1.0/scripts:
-- t0_scene.py + d_teno.py, exported by tools/teno_kit/t_export.py to teno_kit_spec.json, converted by tools/teno_kit/conv.py
-- to this module). Kepu 2026-12-07 19:12 "Next" -> mockup docs/mockups/teno_kit_v1.0 (Teno Kit v1.0, artifact
-- FKo7FxS8teST5hdLwx2WsS) -> 21:05 "Build". Do not edit the PIECES by hand: change the Blender design, re-export. Same row
-- format and builder as HerreraKitLooksV2 1.0 (read RaptorKitLooksV2's header for the row format); differences: the space,
-- the species test and the scale.
-- ServerStorage.DinoArcade.TenoKitLooksV2 (ModuleScript, server only).
-- Space: TenoModelData built by DinoModelBuilder and scaled x2 (the in-game Teno, RaptorScale TenoScale 2; HumanoidRootPart
--   = origin, the Teno faces -Z, +X = the "...L" segments). SEG_REST = each segment Root's rest position, measured in Studio
--   2026-12-07 on a x2 mannequin (all share one rotation, R0).
-- API: M.dress(char, key, model, opts) -> container Model "KitV2_<key>" (under model) or nil, reason
--   key: "tgrab" | "tmortar" | "tstomp" | "tbellow" | "tchallenge" | "tleap" | "tmud"
--   opts.hide / opts.mounts / opts.only as RaptorKitLooksV2 / PachyKitLooksV2.
--   Only on a Teno (char attribute Species "Teno", or no Species and a Torso with Torso_barrel + Torso_dorsalShoulder).
-- M.buildAt(key, prefix, rigName, cframe, k) -> Model of anchored parts (as PachyKitLooksV2).
-- Pivots (rigs, KitJoint_<rig> welds for the FX): TG_JawL / TG_JawR (the pincer jaws, rest a little open; they swing about
--   their local up axis), TM_Elev (the mortar tube + breech, pitches), TC_Spin (the beacon reflector, turns about its Y).
-- Scale: k = Torso.Torso_chest.Size.Y / 3.78 (3.78 = its height in this space).
local M = {}
M.Version = "1.0"
M.RING_SEGS = 10
local R0 = {0, 0, 1, 0, 1, 0, -1, 0, 0}
M.SEG_REST = { -- each segment Root's rest position in this space (all share the rotation R0)
	Torso = {0, 0, 0}, Neck = {0, -0.42, -5.628}, Head = {0, 0.535, -9.543}, Jaw = {0, -0.3, -9.767},
	ArmL = {1.31, -1.764, -4.704}, ArmR = {-1.31, -1.764, -4.704}, Tail1 = {0, 0.504, 1.848}, Tail2 = {0, 3.469, 7.927},
	Tail3 = {0, 5.305, 14.33}, Tail4 = {0, 5.534, 20.885}, Tail5 = {0, 3.972, 27.149},
	LegL = {1.445, -0.336, 0.42}, ShinL = {1.445, -3.696, -0.756}, FootL = {1.445, -5.779, 0.084},
	LegR = {-1.445, -0.336, 0.42}, ShinR = {-1.445, -3.696, -0.756}, FootR = {-1.445, -5.779, 0.084},
}
local ROWS = {
{"tbellow","TB_Collar","B","Neck",false,{0,.04,-7.44,1,0,0,0,.9703,.2419,0,-.2419,.9703},0x3a4350,"M",{2.32,2.6,.8}},
{"tbellow","TB_ConeL","C","Neck",false,{2.469,.392,-7.021,.9063,0,-.4226,.1022,.9703,.2193,.4101,-.2419,.8794},0x0d1118,"S",{.06,1.24,1.24},0,.62,.62},
{"tbellow","TB_ConeR","C","Neck",false,{-2.469,.392,-7.021,.9063,0,.4226,-.1022,.9703,.2193,-.4101,-.2419,.8794},0x0d1118,"S",{.06,1.24,1.24},0,.62,.62},
{"tbellow","TB_HornL","C","Neck",false,{1.889,.326,-7.283,.9063,0,-.4226,.1022,.9703,.2193,.4101,-.2419,.8794},0x8e9aa8,"M",{1.24,1.44,1.44},0,.26,.72},
{"tbellow","TB_HornR","C","Neck",false,{-1.889,.326,-7.283,.9063,0,.4226,-.1022,.9703,.2193,-.4101,-.2419,.8794},0x8e9aa8,"M",{1.24,1.44,1.44},0,.72,.26},
{"tbellow","TB_MountL","B","Neck",false,{1.2,.249,-7.595,1,0,0,0,.9703,.2419,0,-.2419,.9703},0x2b2f35,"M",{.28,.68,.68}},
{"tbellow","TB_MountR","B","Neck",false,{-1.2,.249,-7.595,1,0,0,0,.9703,.2419,0,-.2419,.9703},0x2b2f35,"M",{.28,.68,.68}},
{"tbellow","TB_ResGlow","B","Neck",false,{0,-1.828,-7.077,1,0,0,0,.9703,.2419,0,-.2419,.9703},0x62ff9a,"N",{.16,.06,1}},
{"tbellow","TB_Resonator","C","Neck",false,{0,-1.381,-7.189,1,0,0,0,.9703,.2419,0,-.2419,.9703},0x7b8590,"M",{.88,1.5,.88},1,.44,.44},
{"tbellow","TB_RibB","B","Neck",false,{0,.146,-7.013,1,0,0,0,.9703,.2419,0,-.2419,.9703},0x8e9aa8,"M",{2.4,2.68,.1}},
{"tbellow","TB_RibF","B","Neck",false,{0,-.066,-7.867,1,0,0,0,.9703,.2419,0,-.2419,.9703},0x8e9aa8,"M",{2.4,2.68,.1}},
{"tbellow","TB_RingL","T","Neck",false,{2.469,.392,-7.021,.9063,0,-.4226,.1022,.9703,.2193,.4101,-.2419,.8794},0x62ff9a,"N",{.152,1.6,1.6}},
{"tbellow","TB_RingR","T","Neck",false,{-2.469,.392,-7.021,.9063,0,.4226,-.1022,.9703,.2193,-.4101,-.2419,.8794},0x62ff9a,"N",{.152,1.6,1.6}},
{"tchallenge","TC_Antenna","C","Head",false,{0,2.73,-9.49,-1,0,0,0,.3808,-.9247,0,-.9247,-.3808},0xc9d2dc,"M",{.1,1.838,.1},1,.05,.05},
{"tchallenge","TC_AntennaTip","S","Head",false,{0,3.62,-9.14},0xff3048,"N",{.215,.24,.204}},
{"tchallenge","TC_Base","B","Head",false,{0,1.68,-10.24},0x3a4350,"M",{1.12,.28,1.12}},
{"tchallenge","TC_BrowHoodL","B","Head",false,{.92,1.54,-10.64},0x2b2f35,"M",{.72,.1,.36}},
{"tchallenge","TC_BrowHoodR","B","Head",false,{-.92,1.54,-10.64},0x2b2f35,"M",{.72,.1,.36}},
{"tchallenge","TC_BrowL","B","Head",false,{.92,1.44,-10.66},0xff3048,"N",{.6,.12,.24}},
{"tchallenge","TC_BrowR","B","Head",false,{-.92,1.44,-10.66},0xff3048,"N",{.6,.12,.24}},
{"tchallenge","TC_CageRing","T","Head",false,{0,2.78,-10.24},0x7b8590,"M",{1.02,1.02,.095}},
{"tchallenge","TC_Core","C","Head",false,{0,2.32,-10.24},0xff3048,"N",{.48,.48,.6},2,.24,.24},
{"tchallenge","TC_Dome","S","Head",false,{0,2.4,-10.24},0xff5a6e,"G",{.837,.88,.88}},
{"tchallenge","TC_Plinth","C","Head",false,{0,1.92,-10.24},0x8e9aa8,"M",{.88,.88,.2},2,.44,.44},
{"tchallenge","TC_Post0","C","Head",false,{.311,2.32,-10.551},0x7b8590,"M",{.088,.088,.84},2,.044,.044},
{"tchallenge","TC_Post1","C","Head",false,{-.311,2.32,-10.551},0x7b8590,"M",{.088,.088,.84},2,.044,.044},
{"tchallenge","TC_Post2","C","Head",false,{-.311,2.32,-9.929},0x7b8590,"M",{.088,.088,.84},2,.044,.044},
{"tchallenge","TC_Post3","C","Head",false,{.311,2.32,-9.929},0x7b8590,"M",{.088,.088,.84},2,.044,.044},
{"tchallenge","TC_Reflector","B","Head","TC_Spin",{.14,2.32,-10.24},0xc9d2dc,"M",{.06,.56,.4}},
{"tchallenge","TC_Spin","E","Head",false,{0,2.32,-10.24}},
{"tgrab","TG_Clip0","B","Tail5",false,{0,3.502,29.131,1,0,0,0,.866,-.5,0,.5,.866},0x2b2f35,"M",{.6,.12,.2}},
{"tgrab","TG_Clip1","B","Tail5",false,{0,3.002,29.997,1,0,0,0,.866,-.5,0,.5,.866},0x2b2f35,"M",{.6,.12,.2}},
{"tgrab","TG_Clip2","B","Tail5",false,{0,2.502,30.863,1,0,0,0,.866,-.5,0,.5,.866},0x2b2f35,"M",{.6,.12,.2}},
{"tgrab","TG_Collar","T","Tail5",false,{0,2.62,29.499,1,0,0,0,.866,-.5,0,.5,.866},0x8e9aa8,"M",{1.52,.19,1.52}},
{"tgrab","TG_Head","B","Tail5",false,{0,.815,32.545,1,0,0,0,.866,-.5,0,.5,.866},0x3a4350,"M",{1.8,1.32,1.24}},
{"tgrab","TG_HeadTop","B","Tail5",false,{0,1.437,32.788,1,0,0,0,.866,-.5,0,.5,.866},0x7b8590,"M",{1.2,.12,.9}},
{"tgrab","TG_HingeL","C","Tail5","TG_JawL",{.68,.535,33.03,1,0,0,0,.866,-.5,0,.5,.866},0x2b2f35,"M",{.52,.52,1},2,.26,.26},
{"tgrab","TG_HingeR","C","Tail5","TG_JawR",{-.68,.535,33.03,1,0,0,0,.866,-.5,0,.5,.866},0x2b2f35,"M",{.52,.52,1},2,.26,.26},
{"tgrab","TG_JawGlowL","B","Tail5","TG_JawL",{.157,.168,33.666,.9613,0,-.2756,-.1378,.866,-.4806,.2387,.5,.8325},0xffb23c,"N",{.06,.16,1.36}},
{"tgrab","TG_JawGlowR","B","Tail5","TG_JawR",{-.157,.168,33.666,.9613,0,.2756,.1378,.866,-.4806,-.2387,.5,.8325},0xffb23c,"N",{.06,.16,1.36}},
{"tgrab","TG_JawL","E","Tail5",false,{.68,.535,33.03,1,0,0,0,.866,-.5,0,.5,.866}},
{"tgrab","TG_JawL0","B","Tail5","TG_JawL",{.446,.127,33.737,.9613,0,-.2756,-.1378,.866,-.4806,.2387,.5,.8325},0x8e9aa8,"M",{.6,.72,1.7}},
{"tgrab","TG_JawL1","B","Tail5","TG_JawL",{.333,-.626,35.042,.9848,0,.1736,.0868,.866,-.4924,-.1504,.5,.8529},0x8e9aa8,"M",{.52,.6,1.4}},
{"tgrab","TG_JawL2","B","Tail5","TG_JawL",{.802,-1.151,35.95,.7193,0,.6947,.3473,.866,-.3597,-.6016,.5,.623},0xc9d2dc,"M",{.44,.48,1}},
{"tgrab","TG_JawR","E","Tail5",false,{-.68,.535,33.03,1,0,0,0,.866,-.5,0,.5,.866}},
{"tgrab","TG_JawR0","B","Tail5","TG_JawR",{-.446,.127,33.737,.9613,0,.2756,.1378,.866,-.4806,-.2387,.5,.8325},0x8e9aa8,"M",{.6,.72,1.7}},
{"tgrab","TG_JawR1","B","Tail5","TG_JawR",{-.333,-.626,35.042,.9848,0,-.1736,-.0868,.866,-.4924,.1504,.5,.8529},0x8e9aa8,"M",{.52,.6,1.4}},
{"tgrab","TG_JawR2","B","Tail5","TG_JawR",{-.802,-1.151,35.95,.7193,0,-.6947,-.3473,.866,-.3597,.6016,.5,.623},0xc9d2dc,"M",{.44,.48,1}},
{"tgrab","TG_LampL","B","Tail5",false,{.8,.869,32.853,1,0,0,0,.866,-.5,0,.5,.866},0xffb23c,"N",{.06,.24,.44}},
{"tgrab","TG_LampR","B","Tail5",false,{-.8,.869,32.853,1,0,0,0,.866,-.5,0,.5,.866},0xffb23c,"N",{.06,.24,.44}},
{"tgrab","TG_Piston","C","Tail5",false,{0,2.658,30.953,-1,0,0,0,.866,.5,0,.5,-.866},0x2b2f35,"M",{.36,2,.36},1,.18,.18},
{"tgrab","TG_PistonRod","C","Tail5",false,{0,1.983,32.122,-1,0,0,0,.866,.5,0,.5,-.866},0xc9d2dc,"M",{.18,.9,.18},1,.09,.09},
{"tgrab","TG_Sleeve","B","Tail5",false,{0,1.85,30.833,1,0,0,0,.866,-.5,0,.5,.866},0x3a4350,"M",{1.2,1.08,3}},
{"tgrab","TG_Spine","B","Tail5",false,{0,2.42,31.046,1,0,0,0,.866,-.5,0,.5,.866},0x7b8590,"M",{.32,.16,2.8}},
{"tgrab","TG_Throat","C","Tail5",false,{0,.505,33.082,1,0,0,0,.866,-.5,0,.5,.866},0x0d1118,"S",{.72,.08,.72},1,.36,.36},
{"tleap","TL_BarrelL","C","LegL",false,{2.24,-2.81,-.26,1,0,0,0,.1274,.9919,0,-.9919,.1274},0x2b2f35,"M",{.48,2.198,.48},1,.24,.24},
{"tleap","TL_BarrelR","C","LegR",false,{-2.24,-2.81,-.26,1,0,0,0,.1274,.9919,0,-.9919,.1274},0x2b2f35,"M",{.48,2.198,.48},1,.24,.24},
{"tleap","TL_CoilL0","T","LegL",false,{2.24,-2.04,-.16},0xffd34d,"N",{.72,.72,.114}},
{"tleap","TL_CoilL1","T","LegL",false,{2.24,-2.28,-.22},0xffd34d,"N",{.72,.72,.114}},
{"tleap","TL_CoilL2","T","LegL",false,{2.24,-2.52,-.28},0xffd34d,"N",{.72,.72,.114}},
{"tleap","TL_CoilR0","T","LegR",false,{-2.24,-2.04,-.16},0xffd34d,"N",{.72,.72,.114}},
{"tleap","TL_CoilR1","T","LegR",false,{-2.24,-2.28,-.22},0xffd34d,"N",{.72,.72,.114}},
{"tleap","TL_CoilR2","T","LegR",false,{-2.24,-2.52,-.28},0xffd34d,"N",{.72,.72,.114}},
{"tleap","TL_HeelGlowL","B","FootL",false,{1.44,-6.4,.56},0xffd34d,"N",{.56,.14,.06}},
{"tleap","TL_HeelGlowR","B","FootR",false,{-1.44,-6.4,.56},0xffd34d,"N",{.56,.14,.06}},
{"tleap","TL_HeelL","B","FootL",false,{1.44,-6.4,.24},0x7b8590,"M",{.72,.28,.6}},
{"tleap","TL_HeelR","B","FootR",false,{-1.44,-6.4,.24},0x7b8590,"M",{.72,.28,.6}},
{"tleap","TL_KnuckleL","C","ShinL",false,{2.24,-5.24,-.52},0x8e9aa8,"M",{.2,.4,.4},0,.2,.2},
{"tleap","TL_KnuckleR","C","ShinR",false,{-2.24,-5.24,-.52},0x8e9aa8,"M",{.2,.4,.4},0,.2,.2},
{"tleap","TL_PivotL","C","LegL",false,{2.24,-1.72,-.12},0xc9d2dc,"M",{.24,.48,.48},0,.24,.24},
{"tleap","TL_PivotR","C","LegR",false,{-2.24,-1.72,-.12},0xc9d2dc,"M",{.24,.48,.48},0,.24,.24},
{"tleap","TL_RodL","C","ShinL",false,{2.24,-4.32,-.44,1,0,0,0,.0866,.9962,0,-.9962,.0866},0xc9d2dc,"M",{.22,1.847,.22},1,.11,.11},
{"tleap","TL_RodR","C","ShinR",false,{-2.24,-4.32,-.44,1,0,0,0,.0866,.9962,0,-.9962,.0866},0xc9d2dc,"M",{.22,1.847,.22},1,.11,.11},
{"tleap","TL_ShinClampL","B","ShinL",false,{1.96,-5.2,-.5},0x3a4350,"M",{.24,.84,1}},
{"tleap","TL_ShinClampR","B","ShinR",false,{-1.96,-5.2,-.5},0x3a4350,"M",{.24,.84,1}},
{"tleap","TL_ThighClampL","B","LegL",false,{2.12,-1.44,-.12},0x3a4350,"M",{.28,1.24,1.4}},
{"tleap","TL_ThighClampR","B","LegR",false,{-2.12,-1.44,-.12},0x3a4350,"M",{.28,1.24,1.4}},
{"tmortar","TM_Band0","T","Torso","TM_Elev",{0,3.074,-2.167,1,0,0,0,.6691,-.7431,0,.7431,.6691},0x7b8590,"M",{1.62,.133,1.62}},
{"tmortar","TM_Band1","T","Torso","TM_Elev",{0,3.743,-2.769,1,0,0,0,.6691,-.7431,0,.7431,.6691},0x7b8590,"M",{1.62,.133,1.62}},
{"tmortar","TM_Band2","T","Torso","TM_Elev",{0,4.412,-3.371,1,0,0,0,.6691,-.7431,0,.7431,.6691},0x7b8590,"M",{1.62,.133,1.62}},
{"tmortar","TM_Bore","C","Torso","TM_Elev",{0,5.111,-4,1,0,0,0,.6691,-.7431,0,.7431,.6691},0x0d1118,"S",{1.08,.1,1.08},1,.54,.54},
{"tmortar","TM_Breech","B","Torso","TM_Elev",{0,2.331,-1.498,1,0,0,0,.6691,-.7431,0,.7431,.6691},0x3a4350,"M",{1.32,1.32,1}},
{"tmortar","TM_CheekL","B","Torso",false,{.92,2.84,-2.1},0x7b8590,"M",{.28,1.4,1.6}},
{"tmortar","TM_CheekR","B","Torso",false,{-.92,2.84,-2.1},0x7b8590,"M",{.28,1.4,1.6}},
{"tmortar","TM_Elev","E","Torso",false,{0,3,-2.1}},
{"tmortar","TM_Glow","T","Torso","TM_Elev",{0,5.051,-3.947,1,0,0,0,.6691,-.7431,0,.7431,.6691},0xff7a1a,"N",{1.26,.133,1.26}},
{"tmortar","TM_Muzzle","T","Torso","TM_Elev",{0,5.111,-4,1,0,0,0,.6691,-.7431,0,.7431,.6691},0xc9d2dc,"M",{1.84,.266,1.84}},
{"tmortar","TM_PinL","C","Torso",false,{1.1,3,-2.1},0xc9d2dc,"M",{.2,.56,.56},0,.28,.28},
{"tmortar","TM_PinR","C","Torso",false,{-1.1,3,-2.1},0xc9d2dc,"M",{.2,.56,.56},0,.28,.28},
{"tmortar","TM_Rack","B","Torso",false,{0,2.4,.7},0x3a4350,"M",{2.2,.24,1.5}},
{"tmortar","TM_RackBar","B","Torso",false,{0,3.24,.7},0x8e9aa8,"M",{2.2,.12,.12}},
{"tmortar","TM_RackPostL","B","Torso",false,{1.06,2.84,.7},0x7b8590,"M",{.12,.72,1.4}},
{"tmortar","TM_RackPostR","B","Torso",false,{-1.06,2.84,.7},0x7b8590,"M",{.12,.72,1.4}},
{"tmortar","TM_Ring","C","Torso",false,{0,1.96,-2.1},0x3a4350,"M",{2.64,2.64,.32},2,1.32,1.32},
{"tmortar","TM_RingTrim","T","Torso",false,{0,2.12,-2.1},0x8e9aa8,"M",{2.8,2.8,.152}},
{"tmortar","TM_RockL","S","Torso",false,{.5,3.04,.7},0x8a8478,"S",{.966,1.08,.919}},
{"tmortar","TM_RockR","S","Torso",false,{-.5,3.04,.7},0x8a8478,"S",{.966,1.08,.919}},
{"tmortar","TM_Tube","C","Torso","TM_Elev",{0,3.817,-2.836,1,0,0,0,.6691,-.7431,0,.7431,.6691},0x2b2f35,"M",{1.44,3.4,1.44},1,.72,.72},
{"tmortar","TM_Vent","B","Torso","TM_Elev",{0,2.786,-.992,1,0,0,0,.6691,-.7431,0,.7431,.6691},0xff7a1a,"N",{.84,.06,.6}},
{"tmud","TA_Fin0","B","Torso",false,{0,1.64,-3.8,1,0,0,0,.866,.5,0,-.5,.866},0x7b8590,"M",{.16,1,.6}},
{"tmud","TA_Fin1","B","Torso",false,{0,1.456,-4.44,1,0,0,0,.866,.5,0,-.5,.866},0x7b8590,"M",{.16,.9,.6}},
{"tmud","TA_Fin2","B","Torso",false,{0,1.271,-5.08,1,0,0,0,.866,.5,0,-.5,.866},0x7b8590,"M",{.16,.8,.6}},
{"tmud","TA_Fin3","B","Torso",false,{0,1.087,-5.72,1,0,0,0,.866,.5,0,-.5,.866},0x7b8590,"M",{.16,.7,.6}},
{"tmud","TA_FinTip0","B","Torso",false,{0,2.18,-3.92,1,0,0,0,.866,.5,0,-.5,.866},0x9646ff,"N",{.2,.12,.36}},
{"tmud","TA_FinTip1","B","Torso",false,{0,1.946,-4.56,1,0,0,0,.866,.5,0,-.5,.866},0x9646ff,"N",{.2,.12,.36}},
{"tmud","TA_FinTip2","B","Torso",false,{0,1.711,-5.2,1,0,0,0,.866,.5,0,-.5,.866},0x9646ff,"N",{.2,.12,.36}},
{"tmud","TA_FinTip3","B","Torso",false,{0,1.477,-5.84,1,0,0,0,.866,.5,0,-.5,.866},0x9646ff,"N",{.2,.12,.36}},
{"tmud","TA_NeckFin","B","Neck",false,{0,.84,-5.9,1,0,0,0,.866,.5,0,-.5,.866},0x7b8590,"M",{.16,.64,.52}},
{"tmud","TA_NeckFinTip","B","Neck",false,{0,1.2,-6,1,0,0,0,.866,.5,0,-.5,.866},0x9646ff,"N",{.2,.1,.32}},
{"tmud","TA_NodeCoreL","S","Torso",false,{1.72,.16,-4.6},0x9646ff,"N",{.322,.36,.306}},
{"tmud","TA_NodeCoreR","S","Torso",false,{-1.72,.16,-4.6},0x9646ff,"N",{.322,.36,.306}},
{"tmud","TA_NodeL","C","Torso",false,{1.6,.16,-4.6},0x8e9aa8,"M",{.32,.68,.68},0,.34,.34},
{"tmud","TA_NodeMountL","B","Torso",false,{1.36,.16,-4.6},0x3a4350,"M",{.24,.84,.84}},
{"tmud","TA_NodeMountR","B","Torso",false,{-1.36,.16,-4.6},0x3a4350,"M",{.24,.84,.84}},
{"tmud","TA_NodeR","C","Torso",false,{-1.6,.16,-4.6},0x8e9aa8,"M",{.32,.68,.68},0,.34,.34},
{"tmud","TA_NodeRingL","T","Torso",false,{1.78,.16,-4.6},0x9646ff,"N",{.114,.72,.72}},
{"tmud","TA_NodeRingR","T","Torso",false,{-1.78,.16,-4.6},0x9646ff,"N",{.114,.72,.72}},
{"tmud","TA_Spine","B","Torso",false,{0,1,-4.8,1,0,0,0,.9781,.2079,0,-.2079,.9781},0x3a4350,"M",{1.4,.28,2.5}},
{"tstomp","TS_CuffL","B","ArmL",false,{1.31,-4.9,-4.48},0x7b8590,"M",{1,.64,.96}},
{"tstomp","TS_CuffR","B","ArmR",false,{-1.31,-4.9,-4.48},0x7b8590,"M",{1,.64,.96}},
{"tstomp","TS_RamL","C","ArmL",false,{1.31,-5.03,-4.12,1,0,0,0,.2208,.9753,0,-.9753,.2208},0x2b2f35,"M",{.32,1.087,.32},1,.16,.16},
{"tstomp","TS_RamR","C","ArmR",false,{-1.31,-5.03,-4.12,1,0,0,0,.2208,.9753,0,-.9753,.2208},0x2b2f35,"M",{.32,1.087,.32},1,.16,.16},
{"tstomp","TS_RamRodL","C","ArmL",false,{1.31,-5.68,-4.32,1,0,0,0,.3162,.9487,0,-.9487,.3162},0xc9d2dc,"M",{.16,.506,.16},1,.08,.08},
{"tstomp","TS_RamRodR","C","ArmR",false,{-1.31,-5.68,-4.32,1,0,0,0,.3162,.9487,0,-.9487,.3162},0xc9d2dc,"M",{.16,.506,.16},1,.08,.08},
{"tstomp","TS_ShellL","B","ArmL",false,{1.31,-6.16,-4.9},0x3a4350,"M",{1.4,.92,1.32}},
{"tstomp","TS_ShellR","B","ArmR",false,{-1.31,-6.16,-4.9},0x3a4350,"M",{1.4,.92,1.32}},
{"tstomp","TS_SoleL","B","ArmL",false,{1.31,-6.66,-4.96},0xc9d2dc,"M",{1.6,.16,1.6}},
{"tstomp","TS_SoleR","B","ArmR",false,{-1.31,-6.66,-4.96},0xc9d2dc,"M",{1.6,.16,1.6}},
{"tstomp","TS_ToeL","B","ArmL",false,{1.31,-6.4,-5.64},0x7b8590,"M",{1.32,.6,.28}},
{"tstomp","TS_ToeR","B","ArmR",false,{-1.31,-6.4,-5.64},0x7b8590,"M",{1.32,.6,.28}},
{"tstomp","TS_VentInL","B","ArmL",false,{.6,-6.2,-4.9},0xff6212,"N",{.04,.24,.84}},
{"tstomp","TS_VentInR","B","ArmR",false,{-.6,-6.2,-4.9},0xff6212,"N",{.04,.24,.84}},
{"tstomp","TS_VentL0","B","ArmL",false,{2.02,-6.2,-4.56},0xff6212,"N",{.04,.44,.2}},
{"tstomp","TS_VentL1","B","ArmL",false,{2.02,-6.2,-4.9},0xff6212,"N",{.04,.44,.2}},
{"tstomp","TS_VentL2","B","ArmL",false,{2.02,-6.2,-5.24},0xff6212,"N",{.04,.44,.2}},
{"tstomp","TS_VentR0","B","ArmR",false,{-2.02,-6.2,-4.56},0xff6212,"N",{.04,.44,.2}},
{"tstomp","TS_VentR1","B","ArmR",false,{-2.02,-6.2,-4.9},0xff6212,"N",{.04,.44,.2}},
{"tstomp","TS_VentR2","B","ArmR",false,{-2.02,-6.2,-5.24},0xff6212,"N",{.04,.44,.2}},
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

-- v1.1 Teno Parts v2.0 (MDA-635, plan docs/plans/TENO_PARTS_v2.0.md Task 6, ADR-018; Kepu 2026-12-10 17:01 "Yes run the pass over them"):
--   two hand-written looks in the kit's own row format and palette (steel 0xc9d2dc / 0x8e9aa8 / 0x7b8590, dark 0x3a4350 /
--   0x2b2f35, magma Neon 0xff6212), appended to M.PIECES while M.TENO_V2 (true; false = 1.0):
--   * "tfault" Fault Breakers (both forefeet): a dark sole, an armoured shell, a forward-tipped top plate with two steel studs, a
--     cuff and a back ram (the Quake Hooves' frame), three steel claws on each toe tipped 25 degrees down, and dim magma vents
--     (0x7a2a08 Neon: TF_VentTop / TF_VentO* / TF_VentIn*) that TenoMovesFX 1.10 heats to 0xff6212 for the stamp.
--   * "tsaw" Saw Gauntlet (right forearm, outside = -X): a mount plate + rib along the forearm (16.7 degrees, the forearm's
--     tilt), an axle, and on rig "TW_Spin" a 2.4-stud steel saw disc (axis X) with a magma rim ring, an inner ring, a centre bolt,
--     12 dark teeth and 4 slots; a guard over the top with a magma lip. TenoMovesFX 1.10 hides the TW_Saw* pieces while the saw
--     is thrown and spins TW_Spin while it winds up.
M.TENO_V2 = true
if M.TENO_V2 then
	local ROWS_V2 = {
{"tfault","TF_SoleL","B","ArmL",false,{1.31,-6.62,-4.95},0x2b2f35,"M",{1.5,.14,1.56}},
{"tfault","TF_ShellL","B","ArmL",false,{1.31,-6.12,-4.86},0x3a4350,"M",{1.36,.84,1.3}},
{"tfault","TF_PlateL","B","ArmL",false,{1.31,-5.62,-4.7,1,0,0,0,.9397,.342,0,-.342,.9397},0x7b8590,"M",{1.12,.22,.92}},
{"tfault","TF_CuffL","B","ArmL",false,{1.31,-5.05,-4.48},0x2b2f35,"M",{.98,.5,.9}},
{"tfault","TF_RamL","C","ArmL",false,{1.31,-5.03,-4.06,1,0,0,0,.2208,.9753,0,-.9753,.2208},0x8e9aa8,"M",{.3,1.08,.3},1,.15,.15},
{"tfault","TF_ClawL0","B","ArmL",false,{.89,-6.42,-5.78,1,0,0,0,.9063,.4226,0,-.4226,.9063},0xc9d2dc,"M",{.18,.22,.74}},
{"tfault","TF_ClawBaseL0","B","ArmL",false,{.89,-6.3,-5.42},0x2b2f35,"M",{.24,.3,.22}},
{"tfault","TF_ClawL1","B","ArmL",false,{1.31,-6.42,-5.78,1,0,0,0,.9063,.4226,0,-.4226,.9063},0xc9d2dc,"M",{.18,.22,.74}},
{"tfault","TF_ClawBaseL1","B","ArmL",false,{1.31,-6.3,-5.42},0x2b2f35,"M",{.24,.3,.22}},
{"tfault","TF_ClawL2","B","ArmL",false,{1.73,-6.42,-5.78,1,0,0,0,.9063,.4226,0,-.4226,.9063},0xc9d2dc,"M",{.18,.22,.74}},
{"tfault","TF_ClawBaseL2","B","ArmL",false,{1.73,-6.3,-5.42},0x2b2f35,"M",{.24,.3,.22}},
{"tfault","TF_VentTopL","B","ArmL",false,{1.31,-5.5,-4.66,1,0,0,0,.9397,.342,0,-.342,.9397},0x7a2a08,"N",{.14,.06,.74}},
{"tfault","TF_VentOL0","B","ArmL",false,{2,-6.14,-4.5},0x7a2a08,"N",{.04,.4,.2}},
{"tfault","TF_VentOL1","B","ArmL",false,{2,-6.14,-4.86},0x7a2a08,"N",{.04,.4,.2}},
{"tfault","TF_VentOL2","B","ArmL",false,{2,-6.14,-5.22},0x7a2a08,"N",{.04,.4,.2}},
{"tfault","TF_VentInL","B","ArmL",false,{.62,-6.14,-4.86},0x7a2a08,"N",{.04,.24,.82}},
{"tfault","TF_StudL0","S","ArmL",false,{1.01,-5.44,-4.42},0xc9d2dc,"M",{.2,.2,.2}},
{"tfault","TF_StudL1","S","ArmL",false,{1.61,-5.44,-4.42},0xc9d2dc,"M",{.2,.2,.2}},
{"tfault","TF_SoleR","B","ArmR",false,{-1.31,-6.62,-4.95},0x2b2f35,"M",{1.5,.14,1.56}},
{"tfault","TF_ShellR","B","ArmR",false,{-1.31,-6.12,-4.86},0x3a4350,"M",{1.36,.84,1.3}},
{"tfault","TF_PlateR","B","ArmR",false,{-1.31,-5.62,-4.7,1,0,0,0,.9397,.342,0,-.342,.9397},0x7b8590,"M",{1.12,.22,.92}},
{"tfault","TF_CuffR","B","ArmR",false,{-1.31,-5.05,-4.48},0x2b2f35,"M",{.98,.5,.9}},
{"tfault","TF_RamR","C","ArmR",false,{-1.31,-5.03,-4.06,1,0,0,0,.2208,.9753,0,-.9753,.2208},0x8e9aa8,"M",{.3,1.08,.3},1,.15,.15},
{"tfault","TF_ClawR0","B","ArmR",false,{-1.73,-6.42,-5.78,1,0,0,0,.9063,.4226,0,-.4226,.9063},0xc9d2dc,"M",{.18,.22,.74}},
{"tfault","TF_ClawBaseR0","B","ArmR",false,{-1.73,-6.3,-5.42},0x2b2f35,"M",{.24,.3,.22}},
{"tfault","TF_ClawR1","B","ArmR",false,{-1.31,-6.42,-5.78,1,0,0,0,.9063,.4226,0,-.4226,.9063},0xc9d2dc,"M",{.18,.22,.74}},
{"tfault","TF_ClawBaseR1","B","ArmR",false,{-1.31,-6.3,-5.42},0x2b2f35,"M",{.24,.3,.22}},
{"tfault","TF_ClawR2","B","ArmR",false,{-.89,-6.42,-5.78,1,0,0,0,.9063,.4226,0,-.4226,.9063},0xc9d2dc,"M",{.18,.22,.74}},
{"tfault","TF_ClawBaseR2","B","ArmR",false,{-.89,-6.3,-5.42},0x2b2f35,"M",{.24,.3,.22}},
{"tfault","TF_VentTopR","B","ArmR",false,{-1.31,-5.5,-4.66,1,0,0,0,.9397,.342,0,-.342,.9397},0x7a2a08,"N",{.14,.06,.74}},
{"tfault","TF_VentOR0","B","ArmR",false,{-2,-6.14,-4.5},0x7a2a08,"N",{.04,.4,.2}},
{"tfault","TF_VentOR1","B","ArmR",false,{-2,-6.14,-4.86},0x7a2a08,"N",{.04,.4,.2}},
{"tfault","TF_VentOR2","B","ArmR",false,{-2,-6.14,-5.22},0x7a2a08,"N",{.04,.4,.2}},
{"tfault","TF_VentInR","B","ArmR",false,{-.62,-6.14,-4.86},0x7a2a08,"N",{.04,.24,.82}},
{"tfault","TF_StudR0","S","ArmR",false,{-1.61,-5.44,-4.42},0xc9d2dc,"M",{.2,.2,.2}},
{"tfault","TF_StudR1","S","ArmR",false,{-1.01,-5.44,-4.42},0xc9d2dc,"M",{.2,.2,.2}},
{"tsaw","TW_MountPlate","B","ArmR",false,{-1.86,-5,-4.45,1,0,0,0,.9578,-.2874,0,.2874,.9578},0x2b2f35,"M",{.26,1.5,.72}},
{"tsaw","TW_MountRib","B","ArmR",false,{-1.86,-5,-4.45,1,0,0,0,.9578,-.2874,0,.2874,.9578},0x7b8590,"M",{.32,.18,.8}},
{"tsaw","TW_Axle","C","ArmR",false,{-2.03,-5.02,-4.45},0x7b8590,"M",{.42,.52,.52},0,.26,.26},
{"tsaw","TW_Spin","E","ArmR",false,{-2.27,-5.02,-4.45}},
{"tsaw","TW_SawDisc","C","ArmR","TW_Spin",{-2.27,-5.02,-4.45},0xc9d2dc,"M",{.12,2.4,2.4},0,1.2,1.2},
{"tsaw","TW_SawRim","T","ArmR","TW_Spin",{-2.28,-5.02,-4.45},0xff6212,"N",{.1,2.62,2.62}},
{"tsaw","TW_SawInner","T","ArmR","TW_Spin",{-2.35,-5.02,-4.45},0xff6212,"N",{.06,1,1}},
{"tsaw","TW_SawBolt","S","ArmR","TW_Spin",{-2.37,-5.02,-4.45},0xc9d2dc,"M",{.3,.3,.3}},
{"tsaw","TW_SawTooth0","B","ArmR","TW_Spin",{-2.27,-5.02,-3.18,1,0,0,0,.7071,-.7071,0,.7071,.7071},0x2b2f35,"M",{.12,.24,.24}},
{"tsaw","TW_SawTooth1","B","ArmR","TW_Spin",{-2.27,-4.385,-3.3501,1,0,0,0,.2588,-.9659,0,.9659,.2588},0x2b2f35,"M",{.12,.24,.24}},
{"tsaw","TW_SawTooth2","B","ArmR","TW_Spin",{-2.27,-3.9201,-3.815,1,0,0,0,-.2588,-.9659,0,.9659,-.2588},0x2b2f35,"M",{.12,.24,.24}},
{"tsaw","TW_SawTooth3","B","ArmR","TW_Spin",{-2.27,-3.75,-4.45,1,0,0,0,-.7071,-.7071,0,.7071,-.7071},0x2b2f35,"M",{.12,.24,.24}},
{"tsaw","TW_SawTooth4","B","ArmR","TW_Spin",{-2.27,-3.9201,-5.085,1,0,0,0,-.9659,-.2588,0,.2588,-.9659},0x2b2f35,"M",{.12,.24,.24}},
{"tsaw","TW_SawTooth5","B","ArmR","TW_Spin",{-2.27,-4.385,-5.5499,1,0,0,0,-.9659,.2588,0,-.2588,-.9659},0x2b2f35,"M",{.12,.24,.24}},
{"tsaw","TW_SawTooth6","B","ArmR","TW_Spin",{-2.27,-5.02,-5.72,1,0,0,0,-.7071,.7071,0,-.7071,-.7071},0x2b2f35,"M",{.12,.24,.24}},
{"tsaw","TW_SawTooth7","B","ArmR","TW_Spin",{-2.27,-5.655,-5.5499,1,0,0,0,-.2588,.9659,0,-.9659,-.2588},0x2b2f35,"M",{.12,.24,.24}},
{"tsaw","TW_SawTooth8","B","ArmR","TW_Spin",{-2.27,-6.1199,-5.085,1,0,0,0,.2588,.9659,0,-.9659,.2588},0x2b2f35,"M",{.12,.24,.24}},
{"tsaw","TW_SawTooth9","B","ArmR","TW_Spin",{-2.27,-6.29,-4.45,1,0,0,0,.7071,.7071,0,-.7071,.7071},0x2b2f35,"M",{.12,.24,.24}},
{"tsaw","TW_SawTooth10","B","ArmR","TW_Spin",{-2.27,-6.1199,-3.815,1,0,0,0,.9659,.2588,0,-.2588,.9659},0x2b2f35,"M",{.12,.24,.24}},
{"tsaw","TW_SawTooth11","B","ArmR","TW_Spin",{-2.27,-5.655,-3.3501,1,0,0,0,.9659,-.2588,0,.2588,.9659},0x2b2f35,"M",{.12,.24,.24}},
{"tsaw","TW_SawSlot0","B","ArmR","TW_Spin",{-2.34,-4.5816,-4.0116,1,0,0,0,.7071,-.7071,0,.7071,.7071},0x3a4350,"M",{.04,.16,.42}},
{"tsaw","TW_SawSlot1","B","ArmR","TW_Spin",{-2.34,-4.5816,-4.8884,1,0,0,0,-.7071,-.7071,0,.7071,-.7071},0x3a4350,"M",{.04,.16,.42}},
{"tsaw","TW_SawSlot2","B","ArmR","TW_Spin",{-2.34,-5.4584,-4.8884,1,0,0,0,-.7071,.7071,0,-.7071,-.7071},0x3a4350,"M",{.04,.16,.42}},
{"tsaw","TW_SawSlot3","B","ArmR","TW_Spin",{-2.34,-5.4584,-4.0116,1,0,0,0,.7071,.7071,0,-.7071,.7071},0x3a4350,"M",{.04,.16,.42}},
{"tsaw","TW_Guard","B","ArmR",false,{-2.2,-3.66,-4.1,1,0,0,0,.9578,-.2874,0,.2874,.9578},0x3a4350,"M",{.5,.14,1.5}},
{"tsaw","TW_GuardLip","B","ArmR",false,{-2.42,-3.72,-4.12,1,0,0,0,.9578,-.2874,0,.2874,.9578},0xff6212,"N",{.06,.08,1.3}},
	}
	for _, r in ipairs(ROWS_V2) do
		local pc = {k = r[1], n = r[2], t = r[3], seg = r[4], rig = r[5] or nil, c = r[6]}
		if pc.t ~= "E" then
			pc.rgb = {bit32.rshift(r[7], 16), bit32.band(bit32.rshift(r[7], 8), 255), bit32.band(r[7], 255)}
			pc.m = r[8]
			if pc.t == "C" then pc.b, pc.ax, pc.r0, pc.r1 = r[9], r[10], r[11], r[12]
			elseif pc.t == "T" then pc.b = r[9]
			else pc.s = r[9] end
		end
		M.PIECES[#M.PIECES + 1] = pc
	end
	M.Version = "1.1"
end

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

function M.isTeno(char)
	local sp = char:GetAttribute("Species")
	if sp ~= nil then return sp == "Teno" end
	local t = char:FindFirstChild("Torso")
	return t ~= nil and t:FindFirstChild("Torso_barrel") ~= nil and t:FindFirstChild("Torso_dorsalShoulder") ~= nil
end

function M.scaleOf(char)
	local t = char:FindFirstChild("Torso")
	local b = t and t:FindFirstChild("Torso_chest")
	if b and b:IsA("BasePart") then return b.Size.Y / 3.78 end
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
	if not M.isTeno(char) then return nil, "notTeno" end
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
