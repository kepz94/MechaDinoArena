-- PachyKitLooksV2 v1.0 (Mecha Dino Arena) — GENERATED from the Blender kit designs (docs/mockups/pachy_kit_v1.0/scripts:
-- p0_scene.py + d_pachy.py, exported by p_export.py to pachy_kit_spec.json, converted to this module). Kepu 2026-12-04 21:54
-- "Next pachy" -> mockup docs/mockups/pachy_kit_v1.0 (Pachy Kit v1.0, the Raptor Kit v1.0 style) -> 22:55 "Looks good, let's
-- build it". Do not edit the PIECES by hand: change the Blender design, re-export. Same row format and builder as
-- RaptorKitLooksV2 1.1 (read its header for the row format); only the space, the species test, the scale and buildAt differ.
-- ServerStorage.DinoArcade.PachyKitLooksV2 (ModuleScript, server only).
-- Space: PachyModelData built by DinoModelBuilder and scaled x2 (the in-game pachy; HumanoidRootPart = origin, the Pachy faces
--   -Z, +X = its right = the "...L" segments, as HookServer 1.4 found). SEG_REST = each segment Root's rest position (all share
--   one rotation, R0).
-- API: M.dress(char, key, model, opts) -> container Model "KitV2_<key>" (under model) or nil, reason
--   key: "hook" | "legs" | "servo" | "visor" | "ink" | "tether" | "blood" | "med"
--   opts.hide / opts.mounts as RaptorKitLooksV2. opts.only = "Prefix": build only pieces whose name starts with it.
--   Only on a Pachy (char attribute Species "Pachy", or no Species and a Head with "Head_dome1", i.e. a Pachy mannequin).
-- M.buildAt(key, prefix, rigName, cframe, k) -> Model of anchored parts: the pieces of key whose name starts with prefix, placed
--   relative to the rig empty rigName (its frame -> cframe), scale k. Used for the Med-Station pad on the ground.
-- Scale: k = Torso.Torso_body.Size.Y / 4.75 (4.75 = its height in this space).
local M = {}
M.Version = "1.0"
M.RING_SEGS = 10
local R0 = {0, 0, 1, 0, 1, 0, -1, 0, 0}
M.SEG_REST = { -- each segment Root's rest position in this space (all share the rotation R0)
	Torso = {0, 0, 0}, Neck = {0, 3.2, -5.2}, Head = {0, 6.4, -7.4}, Jaw = {0, 5.8, -9.2},
	ArmL = {1.58, 0.8, -4.8}, ArmR = {-1.58, 0.8, -4.8}, Tail1 = {0, 0.7, 3},
	LegL = {1.73, 0, 0.4}, ShinL = {1.73, -3.2, -0.7}, FootL = {1.73, -5.8, 0.9},
	LegR = {-1.73, 0, 0.4}, ShinR = {-1.73, -3.2, -0.7}, FootR = {-1.73, -5.8, 0.9},
}
local ROWS = {
{"blood","BR_BarL0","B","Neck",false,{-2.5,5.125,-6.625},0x7b8590,"M",{1.5,.06,.06}},
{"blood","BR_BarL1","B","Neck",false,{-2.5,5.125,-5.975},0x7b8590,"M",{1.5,.06,.06}},
{"blood","BR_BarL2","B","Neck",false,{-2.5,4.475,-5.975},0x7b8590,"M",{1.5,.06,.06}},
{"blood","BR_BarL3","B","Neck",false,{-2.5,4.475,-6.625},0x7b8590,"M",{1.5,.06,.06}},
{"blood","BR_BarR0","B","Neck",false,{2.5,5.125,-6.625},0x7b8590,"M",{1.5,.06,.06}},
{"blood","BR_BarR1","B","Neck",false,{2.5,5.125,-5.975},0x7b8590,"M",{1.5,.06,.06}},
{"blood","BR_BarR2","B","Neck",false,{2.5,4.475,-5.975},0x7b8590,"M",{1.5,.06,.06}},
{"blood","BR_BarR3","B","Neck",false,{2.5,4.475,-6.625},0x7b8590,"M",{1.5,.06,.06}},
{"blood","BR_BloodFluidL","C","Neck","BR_LevelL",{-2.48,4.8,-6.3},0xc8102e,"N",{1.36,.7,.7},0,.35,.35},
{"blood","BR_BloodFluidR","C","Neck","BR_LevelR",{2.48,4.8,-6.3},0xc8102e,"N",{1.36,.7,.7},0,.35,.35},
{"blood","BR_CapInL","C","Neck",false,{-1.68,4.8,-6.3},0x8e9aa8,"M",{.2,1,1},0,.5,.5},
{"blood","BR_CapInR","C","Neck",false,{1.68,4.8,-6.3},0x8e9aa8,"M",{.2,1,1},0,.5,.5},
{"blood","BR_CapOutL","C","Neck",false,{-3.3,4.8,-6.3},0x8e9aa8,"M",{.2,1,1},0,.5,.5},
{"blood","BR_CapOutR","C","Neck",false,{3.3,4.8,-6.3},0x8e9aa8,"M",{.2,1,1},0,.5,.5},
{"blood","BR_Collar","B","Neck",false,{0,4.8,-6.3,-.0001,0,1,.82,.5723,.0001,-.5723,.82,-.0001},0x3a4350,"M",{.75,2.8,2.7}},
{"blood","BR_CollarTrim","B","Neck",false,{0,5.128,-6.529,-.0001,0,1,.82,.5723,.0001,-.5723,.82,-.0001},0x8e9aa8,"M",{.08,2.86,2.76}},
{"blood","BR_GlassL","C","Neck",false,{-2.5,4.8,-6.3},0xdfe6ee,"G",{1.5,.84,.84},0,.42,.42},
{"blood","BR_GlassR","C","Neck",false,{2.5,4.8,-6.3},0xdfe6ee,"G",{1.5,.84,.84},0,.42,.42},
{"blood","BR_LevelL","E","Neck",false,{-1.78,4.8,-6.3}},
{"blood","BR_LevelR","E","Neck",false,{1.78,4.8,-6.3}},
{"blood","BR_Monitor","B","Neck",false,{0,3.987,-7.464,-.0001,0,1,.82,.5723,.0001,-.5723,.82,-.0001},0x0d1118,"S",{.5,.06,1.2}},
{"blood","BR_MonitorLine","B","Neck",false,{0,3.964,-7.497,-.0001,0,1,.82,.5723,.0001,-.5723,.82,-.0001},0xff3048,"N",{.08,.02,1}},
{"blood","BR_MountL","B","Neck",false,{-1.42,4.8,-6.3},0x3a4350,"M",{.36,.9,.9}},
{"blood","BR_MountR","B","Neck",false,{1.42,4.8,-6.3},0x3a4350,"M",{.36,.9,.9}},
{"blood","BR_NozzleGlowL","T","Neck",false,{-3.43,4.8,-6.3},0xff3048,"N",{.076,.58,.58}},
{"blood","BR_NozzleGlowR","T","Neck",false,{3.43,4.8,-6.3},0xff3048,"N",{.076,.58,.58}},
{"blood","BR_NozzleL","C","Neck",false,{-3.55,4.8,-6.3},0x2b2f35,"M",{.32,.44,.44},0,.13,.22},
{"blood","BR_NozzleR","C","Neck",false,{3.55,4.8,-6.3},0x2b2f35,"M",{.32,.44,.44},0,.22,.13},
{"hook","HK_Belly","B","ArmL",false,{1.74,-1.571,-5.311,1,0,0,0,.5101,.8601,0,-.8601,.5101},0x2b2f35,"M",{.7,.12,1.6}},
{"hook","HK_Bore","C","ArmL",false,{1.74,-2.348,-6.353,1,0,0,0,.5101,.8601,0,-.8601,.5101},0x0d1118,"S",{.6,.04,.6},1,.3,.3},
{"hook","HK_Claw0","B","ArmL","HK_ClawHinge0",{1.74,-2.572,-6.8,1,0,0,0,.5101,.8601,0,-.8601,.5101},0xc9d2dc,"M",{.12,.12,.62}},
{"hook","HK_Claw1","B","ArmL","HK_ClawHinge1",{1.506,-2.778,-6.451,-.5,-.866,0,.4417,-.255,.8601,-.7449,.4301,.5101},0xc9d2dc,"M",{.12,.12,.62}},
{"hook","HK_Claw2","B","ArmL","HK_ClawHinge2",{1.974,-2.778,-6.451,-.5,.866,0,-.4417,-.255,.8601,.7449,.4301,.5101},0xc9d2dc,"M",{.12,.12,.62}},
{"hook","HK_ClawHinge0","E","ArmL","HK_Head",{1.74,-2.349,-6.586,1,0,0,0,.5101,.8601,0,-.8601,.5101}},
{"hook","HK_ClawHinge1","E","ArmL","HK_Head",{1.567,-2.503,-6.328,-.5,-.866,0,.4417,-.255,.8601,-.7449,.4301,.5101}},
{"hook","HK_ClawHinge2","E","ArmL","HK_Head",{1.913,-2.503,-6.328,-.5,.866,0,-.4417,-.255,.8601,.7449,.4301,.5101}},
{"hook","HK_ClawTip0","B","ArmL","HK_ClawHinge0",{1.74,-2.883,-6.903,1,0,0,0,.9112,.412,0,-.412,.9112},0xffc45a,"N",{.13,.13,.2}},
{"hook","HK_ClawTip1","B","ArmL","HK_ClawHinge1",{1.567,-3.036,-6.645,-.5,-.7094,.4967,.4417,.2844,.8509,-.7449,.6449,.1712},0xffc45a,"N",{.13,.13,.2}},
{"hook","HK_ClawTip2","B","ArmL","HK_ClawHinge2",{1.913,-3.036,-6.645,-.5,.7094,-.4967,-.4417,.2844,.8509,.7449,.6449,.1712},0xffc45a,"N",{.13,.13,.2}},
{"hook","HK_Cuff","C","ArmL",false,{1.74,-.327,-5.154,1,0,0,0,.5101,.8601,0,-.8601,.5101},0x8e9aa8,"M",{1,.36,1},1,.5,.5},
{"hook","HK_CuffBand","C","ArmL",false,{1.74,-.327,-5.154,1,0,0,0,.5101,.8601,0,-.8601,.5101},0x2b2f35,"M",{1.06,.1,1.06},1,.53,.53},
{"hook","HK_Drum","E","ArmL",false,{2.36,-1.187,-5.665,1,0,0,0,.5101,.8601,0,-.8601,.5101}},
{"hook","HK_DrumCheekA","C","ArmL","HK_Drum",{2.19,-1.187,-5.665,1,0,0,0,.5101,.8601,0,-.8601,.5101},0xc9a34a,"M",{.05,.92,.92},0,.46,.46},
{"hook","HK_DrumCheekB","C","ArmL","HK_Drum",{2.54,-1.187,-5.665,1,0,0,0,.5101,.8601,0,-.8601,.5101},0xc9a34a,"M",{.05,.92,.92},0,.46,.46},
{"hook","HK_DrumCore","C","ArmL","HK_Drum",{2.36,-1.187,-5.665,1,0,0,0,.5101,.8601,0,-.8601,.5101},0x4a4f58,"M",{.34,.72,.72},0,.36,.36},
{"hook","HK_DrumGuard","B","ArmL",false,{2.36,-.932,-6.095,1,0,0,0,.5101,.8601,0,-.8601,.5101},0x3a4350,"M",{.4,.1,1}},
{"hook","HK_Head","E","ArmL",false,{1.74,-2.348,-6.353,1,0,0,0,.5101,.8601,0,-.8601,.5101}},
{"hook","HK_Housing","B","ArmL",false,{1.74,-1.23,-5.69,1,0,0,0,.5101,.8601,0,-.8601,.5101},0x3a4350,"M",{.98,.92,2.1}},
{"hook","HK_Muzzle","C","ArmL",false,{1.74,-2.228,-6.282,1,0,0,0,.5101,.8601,0,-.8601,.5101},0x8e9aa8,"M",{1,.26,1},1,.5,.5},
{"hook","HK_MuzzleLip","T","ArmL",false,{1.74,-2.348,-6.353,1,0,0,0,.5101,.8601,0,-.8601,.5101},0x7b8590,"M",{.98,.095,.98}},
{"hook","HK_Nose","C","ArmL","HK_Head",{1.74,-2.864,-6.659,1,0,0,0,.5101,.8601,0,-.8601,.5101},0x3a4350,"M",{.32,.18,.32},1,.16,.06},
{"hook","HK_Pip0","B","ArmL",false,{1.46,-.406,-5.806,1,0,0,0,.5101,.8601,0,-.8601,.5101},0xffb23c,"N",{.1,.04,.12}},
{"hook","HK_Pip1","B","ArmL",false,{1.46,-.595,-5.918,1,0,0,0,.5101,.8601,0,-.8601,.5101},0xffb23c,"N",{.1,.04,.12}},
{"hook","HK_Pip2","B","ArmL",false,{1.46,-.784,-6.03,1,0,0,0,.5101,.8601,0,-.8601,.5101},0xffb23c,"N",{.1,.04,.12}},
{"hook","HK_Shank","C","ArmL","HK_Head",{1.74,-2.563,-6.481,1,0,0,0,.5101,.8601,0,-.8601,.5101},0xc9d2dc,"M",{.26,.55,.26},1,.13,.13},
{"hook","HK_Spoke0","B","ArmL","HK_Drum",{2.58,-1.376,-5.777,1,0,0,0,.5101,.8601,0,-.8601,.5101},0x8e9aa8,"M",{.04,.06,.32}},
{"hook","HK_Spoke1","B","ArmL","HK_Drum",{2.58,-1.075,-5.854,1,0,0,0,.8601,-.5101,0,.5101,.8601},0x8e9aa8,"M",{.04,.06,.32}},
{"hook","HK_Spoke2","B","ArmL","HK_Drum",{2.58,-.998,-5.552,1,0,0,0,-.5101,-.8601,0,.8601,-.5101},0x8e9aa8,"M",{.04,.06,.32}},
{"hook","HK_Spoke3","B","ArmL","HK_Drum",{2.58,-1.299,-5.475,1,0,0,0,-.8601,.5101,0,-.5101,-.8601},0x8e9aa8,"M",{.04,.06,.32}},
{"hook","HK_Strip","B","ArmL",false,{1.74,-.965,-6.137,1,0,0,0,.5101,.8601,0,-.8601,.5101},0xffb23c,"N",{.08,.04,1.4}},
{"hook","HK_TopPlate","B","ArmL",false,{1.74,-.985,-6.103,1,0,0,0,.5101,.8601,0,-.8601,.5101},0x7b8590,"M",{.8,.08,1.7}},
{"hook","HK_Wrap0","T","ArmL","HK_Drum",{2.26,-1.187,-5.665,1,0,0,0,.5101,.8601,0,-.8601,.5101},0xc9a34a,"M",{.086,.83,.83}},
{"hook","HK_Wrap1","T","ArmL","HK_Drum",{2.36,-1.187,-5.665,1,0,0,0,.5101,.8601,0,-.8601,.5101},0xc9a34a,"M",{.086,.83,.83}},
{"hook","HK_Wrap2","T","ArmL","HK_Drum",{2.46,-1.187,-5.665,1,0,0,0,.5101,.8601,0,-.8601,.5101},0xc9a34a,"M",{.086,.83,.83}},
{"ink","IK_Bar0","B","Torso",false,{-1.176,5.4,-4.324},0x7b8590,"M",{.06,1.36,.06}},
{"ink","IK_Bar1","B","Torso",false,{-2.024,5.4,-4.324},0x7b8590,"M",{.06,1.36,.06}},
{"ink","IK_Bar2","B","Torso",false,{-2.024,5.4,-3.476},0x7b8590,"M",{.06,1.36,.06}},
{"ink","IK_Bar3","B","Torso",false,{-1.176,5.4,-3.476},0x7b8590,"M",{.06,1.36,.06}},
{"ink","IK_Barrel","C","Torso",false,{-1.85,5.7,-6},0x8e9aa8,"M",{.48,2.2,.48},1,.24,.24},
{"ink","IK_BarrelBand","C","Torso",false,{-1.85,5.7,-5.4},0x3a4350,"M",{.58,.12,.58},1,.29,.29},
{"ink","IK_Base","C","Torso",false,{-1.6,4.62,-3.9},0x8e9aa8,"M",{1.32,1.32,.2},2,.66,.66},
{"ink","IK_Bellow0","B","Torso","IK_Pump",{-1.6,5.1,-3.08},0x1d2129,"S",{.62,.62,.12}},
{"ink","IK_Bellow1","B","Torso","IK_Pump",{-1.6,5.1,-2.92},0x1d2129,"S",{.52,.52,.12}},
{"ink","IK_Bellow2","B","Torso","IK_Pump",{-1.6,5.1,-2.76},0x1d2129,"S",{.62,.62,.12}},
{"ink","IK_Bellow3","B","Torso","IK_Pump",{-1.6,5.1,-2.6},0x1d2129,"S",{.52,.52,.12}},
{"ink","IK_Bore","C","Torso",false,{-1.85,5.7,-7.34},0x0d1118,"S",{.4,.03,.4},1,.2,.2},
{"ink","IK_Brake","C","Torso",false,{-1.85,5.7,-7.15},0x3a4350,"M",{.66,.36,.66},1,.33,.33},
{"ink","IK_Breech","B","Torso",false,{-1.85,5.7,-4.75},0x3a4350,"M",{.6,.6,.6}},
{"ink","IK_Cap","C","Torso",false,{-1.6,6.15,-3.9},0x8e9aa8,"M",{1.28,1.28,.16},2,.64,.64},
{"ink","IK_Gauge","C","Torso",false,{-1.9,6.34,-3.8},0x3a4350,"M",{.4,.4,.1},2,.2,.2},
{"ink","IK_GaugeFace","C","Torso",false,{-1.9,6.4,-3.8},0xe8ecf2,"S",{.32,.32,.02},2,.16,.16},
{"ink","IK_Glass","C","Torso",false,{-1.6,5.4,-3.9},0xc8d2ff,"G",{1.12,1.12,1.36},2,.56,.56},
{"ink","IK_GlowRing","T","Torso",false,{-1.85,5.7,-7.36},0x9b5cff,"N",{.64,.095,.64}},
{"ink","IK_Hose","H","Torso",false,{0,0,0},0x1d2129,"S",{{-1.9,4.85,-4.25},{-1.9,4.7,-4.3},{-1.85,5.3,-4.6}},.08},
{"ink","IK_InkFluid","C","Torso","IK_Level",{-1.6,5.32,-3.9},0x0d0a14,"S",{1,1,1.16},2,.5,.5},
{"ink","IK_Level","E","Torso",false,{-1.6,4.74,-3.9}},
{"ink","IK_Needle","E","Torso",false,{-1.9,6.42,-3.8}},
{"ink","IK_NeedleBar","B","Torso","IK_Needle",{-1.9,6.42,-3.87},0xf0463c,"N",{.02,.01,.14}},
{"ink","IK_Pump","E","Torso",false,{-1.6,5.1,-2.95}},
{"ink","IK_PumpPlate","B","Torso","IK_Pump",{-1.6,5.1,-2.4},0x8e9aa8,"M",{.7,.7,.08}},
{"ink","IK_Saddle","B","Torso",false,{-1.45,4.35,-3.95,1,0,0,0,.9659,-.2588,0,.2588,.9659},0x3a4350,"M",{1.5,.34,1.9}},
{"ink","IK_Valve","C","Torso",false,{-1.35,6.38,-4},0x9b5cff,"N",{.36,.36,.05},2,.18,.18},
{"legs","ML_BoltL0","C","ShinL",false,{1.058,-3.776,-.345,1,0,0,0,.5241,-.8517,0,.8517,.5241},0xc9d2dc,"M",{.08,.2,.2},0,.1,.1},
{"legs","ML_BoltL1","C","ShinL",false,{2.402,-3.776,-.345,1,0,0,0,.5241,-.8517,0,.8517,.5241},0xc9d2dc,"M",{.08,.2,.2},0,.1,.1},
{"legs","ML_BoltR0","C","ShinR",false,{-2.402,-3.776,-.345,1,0,0,0,.5241,-.8517,0,.8517,.5241},0xc9d2dc,"M",{.08,.2,.2},0,.1,.1},
{"legs","ML_BoltR1","C","ShinR",false,{-1.058,-3.776,-.345,1,0,0,0,.5241,-.8517,0,.8517,.5241},0xc9d2dc,"M",{.08,.2,.2},0,.1,.1},
{"legs","ML_KneeCapL","B","ShinL",false,{1.73,-3.363,-1.01,1,0,0,0,.5241,-.8517,0,.8517,.5241},0x8e9aa8,"M",{.98,.62,.6}},
{"legs","ML_KneeCapR","B","ShinR",false,{-1.73,-3.363,-1.01,1,0,0,0,.5241,-.8517,0,.8517,.5241},0x8e9aa8,"M",{.98,.62,.6}},
{"legs","ML_KneeMountL","B","ShinL",false,{1.73,-3.015,.032,1,0,0,0,.5241,-.8517,0,.8517,.5241},0x2b2f35,"M",{.5,.36,.4}},
{"legs","ML_KneeMountR","B","ShinR",false,{-1.73,-3.015,.032,1,0,0,0,.5241,-.8517,0,.8517,.5241},0x2b2f35,"M",{.5,.36,.4}},
{"legs","ML_PlateL","B","ShinL",false,{1.73,-4.804,-.394,1,0,0,0,.5241,-.8517,0,.8517,.5241},0x3a4350,"M",{1.18,.22,2.7}},
{"legs","ML_PlateR","B","ShinR",false,{-1.73,-4.804,-.394,1,0,0,0,.5241,-.8517,0,.8517,.5241},0x3a4350,"M",{1.18,.22,2.7}},
{"legs","ML_PlateRidgeL","B","ShinL",false,{1.73,-4.792,-.566,1,0,0,0,.5241,-.8517,0,.8517,.5241},0x8e9aa8,"M",{.34,.1,2.2}},
{"legs","ML_PlateRidgeR","B","ShinR",false,{-1.73,-4.792,-.566,1,0,0,0,.5241,-.8517,0,.8517,.5241},0x8e9aa8,"M",{.34,.1,2.2}},
{"legs","ML_PlateStripL","B","ShinL",false,{1.73,-4.824,-.617,1,0,0,0,.5241,-.8517,0,.8517,.5241},0xff8a2a,"N",{.08,.04,1.6}},
{"legs","ML_PlateStripR","B","ShinR",false,{-1.73,-4.824,-.617,1,0,0,0,.5241,-.8517,0,.8517,.5241},0xff8a2a,"N",{.08,.04,1.6}},
{"legs","ML_RodFootL","C","ShinL","ML_RodL",{1.73,-5.113,1.393,1,0,0,0,.5241,-.8517,0,.8517,.5241},0x7b8590,"M",{.4,.18,.4},1,.2,.2},
{"legs","ML_RodFootR","C","ShinR","ML_RodR",{-1.73,-5.113,1.393,1,0,0,0,.5241,-.8517,0,.8517,.5241},0x7b8590,"M",{.4,.18,.4},1,.2,.2},
{"legs","ML_RodL","E","ShinL",false,{1.73,-4.091,.764,1,0,0,0,.5241,-.8517,0,.8517,.5241}},
{"legs","ML_RodR","E","ShinR",false,{-1.73,-4.091,.764,1,0,0,0,.5241,-.8517,0,.8517,.5241}},
{"legs","ML_RodShaftL","C","ShinL","ML_RodL",{1.73,-4.517,1.026,1,0,0,0,.5241,-.8517,0,.8517,.5241},0xc9d2dc,"M",{.22,1.3,.22},1,.11,.11},
{"legs","ML_RodShaftR","C","ShinR","ML_RodR",{-1.73,-4.517,1.026,1,0,0,0,.5241,-.8517,0,.8517,.5241},0xc9d2dc,"M",{.22,1.3,.22},1,.11,.11},
{"legs","ML_SideL0","B","ShinL",false,{1.13,-4.585,.152,1,0,0,0,.5241,-.8517,0,.8517,.5241},0x7b8590,"M",{.12,.95,2.3}},
{"legs","ML_SideL1","B","ShinL",false,{2.33,-4.585,.152,1,0,0,0,.5241,-.8517,0,.8517,.5241},0x7b8590,"M",{.12,.95,2.3}},
{"legs","ML_SideR0","B","ShinR",false,{-2.33,-4.585,.152,1,0,0,0,.5241,-.8517,0,.8517,.5241},0x7b8590,"M",{.12,.95,2.3}},
{"legs","ML_SideR1","B","ShinR",false,{-1.13,-4.585,.152,1,0,0,0,.5241,-.8517,0,.8517,.5241},0x7b8590,"M",{.12,.95,2.3}},
{"legs","ML_SleeveL","C","ShinL",false,{1.73,-3.623,.476,1,0,0,0,.5241,-.8517,0,.8517,.5241},0x3a4350,"M",{.4,1.4,.4},1,.2,.2},
{"legs","ML_SleeveLipL","T","ShinL",false,{1.73,-4.219,.843,1,0,0,0,.5241,-.8517,0,.8517,.5241},0x8e9aa8,"M",{.48,.076,.48}},
{"legs","ML_SleeveLipR","T","ShinR",false,{-1.73,-4.219,.843,1,0,0,0,.5241,-.8517,0,.8517,.5241},0x8e9aa8,"M",{.48,.076,.48}},
{"legs","ML_SleeveR","C","ShinR",false,{-1.73,-3.623,.476,1,0,0,0,.5241,-.8517,0,.8517,.5241},0x3a4350,"M",{.4,1.4,.4},1,.2,.2},
{"legs","ML_VentBellL","C","FootL",false,{1.73,-7.117,1.227,1,0,0,0,-.5524,.8336,0,-.8336,-.5524},0x2b2f35,"M",{.76,.22,.76},1,.3,.38},
{"legs","ML_VentBellR","C","FootR",false,{-1.73,-7.117,1.227,1,0,0,0,-.5524,.8336,0,-.8336,-.5524},0x2b2f35,"M",{.76,.22,.76},1,.3,.38},
{"legs","ML_VentBoxL","B","FootL",false,{1.73,-6.85,1.05,1,0,0,0,-.5524,.8336,0,-.8336,-.5524},0x3a4350,"M",{.95,.8,.5}},
{"legs","ML_VentBoxR","B","FootR",false,{-1.73,-6.85,1.05,1,0,0,0,-.5524,.8336,0,-.8336,-.5524},0x3a4350,"M",{.95,.8,.5}},
{"legs","ML_VentFinL-1","B","FootL",false,{1.23,-6.85,1.05,1,0,0,0,-.5524,.8336,0,-.8336,-.5524},0x8e9aa8,"M",{.06,.7,.45}},
{"legs","ML_VentFinL1","B","FootL",false,{2.23,-6.85,1.05,1,0,0,0,-.5524,.8336,0,-.8336,-.5524},0x8e9aa8,"M",{.06,.7,.45}},
{"legs","ML_VentFinR-1","B","FootR",false,{-2.23,-6.85,1.05,1,0,0,0,-.5524,.8336,0,-.8336,-.5524},0x8e9aa8,"M",{.06,.7,.45}},
{"legs","ML_VentFinR1","B","FootR",false,{-1.23,-6.85,1.05,1,0,0,0,-.5524,.8336,0,-.8336,-.5524},0x8e9aa8,"M",{.06,.7,.45}},
{"legs","ML_VentGlowL","C","FootL",false,{1.73,-7.183,1.271,1,0,0,0,-.5524,.8336,0,-.8336,-.5524},0xff8a2a,"N",{.52,.04,.52},1,.26,.26},
{"legs","ML_VentGlowR","C","FootR",false,{-1.73,-7.183,1.271,1,0,0,0,-.5524,.8336,0,-.8336,-.5524},0xff8a2a,"N",{.52,.04,.52},1,.26,.26},
{"med","MS_Clamp0","B","Torso","MS_ClampHinge0",{.86,4.257,-1.55,1,0,0,0,.9659,-.2588,0,.2588,.9659},0x8e9aa8,"M",{.18,.5,.3}},
{"med","MS_Clamp1","B","Torso","MS_ClampHinge1",{-.86,4.257,-1.55,1,0,0,0,.9659,-.2588,0,.2588,.9659},0x8e9aa8,"M",{.18,.5,.3}},
{"med","MS_Clamp2","B","Torso","MS_ClampHinge2",{.86,3.743,.35,1,0,0,0,.9659,-.2588,0,.2588,.9659},0x8e9aa8,"M",{.18,.5,.3}},
{"med","MS_Clamp3","B","Torso","MS_ClampHinge3",{-.86,3.743,.35,1,0,0,0,.9659,-.2588,0,.2588,.9659},0x8e9aa8,"M",{.18,.5,.3}},
{"med","MS_ClampHinge0","E","Torso",false,{1,4.007,-1.55,1,0,0,0,.9659,-.2588,0,.2588,.9659}},
{"med","MS_ClampHinge1","E","Torso",false,{-1,4.007,-1.55,1,0,0,0,.9659,-.2588,0,.2588,.9659}},
{"med","MS_ClampHinge2","E","Torso",false,{1,3.493,.35,1,0,0,0,.9659,-.2588,0,.2588,.9659}},
{"med","MS_ClampHinge3","E","Torso",false,{-1,3.493,.35,1,0,0,0,.9659,-.2588,0,.2588,.9659}},
{"med","MS_Light-1","B","Torso",false,{-1.17,3.52,-.6,1,0,0,0,.9659,-.2588,0,.2588,.9659},0x46e08a,"N",{.04,.08,1.8}},
{"med","MS_Light1","B","Torso",false,{1.17,3.52,-.6,1,0,0,0,.9659,-.2588,0,.2588,.9659},0x46e08a,"N",{.04,.08,1.8}},
{"med","MS_Pad","E","Torso",false,{0,4.02,-.6,1,0,0,0,.9659,-.2588,0,.2588,.9659}},
{"med","MS_Pad_Body","C","Torso","MS_Pad",{0,4.02,-.6,1,0,0,0,.9659,-.2588,0,.2588,.9659},0x3a4350,"M",{1.9,1.9,.42},2,.95,.95},
{"med","MS_Pad_Core","C","Torso","MS_Pad_CoreLift",{0,4.339,-.515,1,0,0,0,.9659,-.2588,0,.2588,.9659},0x7b8590,"M",{.64,.64,.14},2,.32,.32},
{"med","MS_Pad_CoreLift","E","Torso","MS_Pad",{0,4.271,-.533,1,0,0,0,.9659,-.2588,0,.2588,.9659}},
{"med","MS_Pad_CrossA","B","Torso","MS_Pad_CoreLift",{0,4.426,-.491,1,0,0,0,.9659,-.2588,0,.2588,.9659},0xb8ffd4,"N",{.46,.05,.13}},
{"med","MS_Pad_CrossB","B","Torso","MS_Pad_CoreLift",{0,4.426,-.491,1,0,0,0,.9659,-.2588,0,.2588,.9659},0xb8ffd4,"N",{.13,.05,.46}},
{"med","MS_Pad_Foot0","B","Torso","MS_Pad_Hinge0",{1.032,4.133,-1.639,.7071,0,.7071,.183,.9659,-.183,-.683,.2588,.683},0x46e08a,"N",{.16,.08,.24}},
{"med","MS_Pad_Foot1","B","Torso","MS_Pad_Hinge1",{-1.032,4.133,-1.639,-.7071,-0,.7071,.183,.9659,.183,-.683,.2588,-.683},0x46e08a,"N",{.16,.08,.24}},
{"med","MS_Pad_Foot2","B","Torso","MS_Pad_Hinge2",{-1.032,3.598,.356,-.7071,0,-.7071,-.183,.9659,.183,.683,.2588,-.683},0x46e08a,"N",{.16,.08,.24}},
{"med","MS_Pad_Foot3","B","Torso","MS_Pad_Hinge3",{1.032,3.598,.356,.7071,0,-.7071,-.183,.9659,-.183,.683,.2588,.683},0x46e08a,"N",{.16,.08,.24}},
{"med","MS_Pad_Hinge0","E","Torso","MS_Pad",{.58,4.073,-1.186,.7071,0,.7071,.183,.9659,-.183,-.683,.2588,.683}},
{"med","MS_Pad_Hinge1","E","Torso","MS_Pad",{-.58,4.073,-1.186,-.7071,-0,.7071,.183,.9659,.183,-.683,.2588,-.683}},
{"med","MS_Pad_Hinge2","E","Torso","MS_Pad",{-.58,3.773,-.066,-.7071,0,-.7071,-.183,.9659,.183,.683,.2588,-.683}},
{"med","MS_Pad_Hinge3","E","Torso","MS_Pad",{.58,3.773,-.066,.7071,0,-.7071,-.183,.9659,-.183,.683,.2588,.683}},
{"med","MS_Pad_Leg0","B","Torso","MS_Pad_Hinge0",{.806,4.132,-1.405,.7071,0,.7071,.183,.9659,-.183,-.683,.2588,.683},0x7b8590,"M",{.7,.1,.16}},
{"med","MS_Pad_Leg1","B","Torso","MS_Pad_Hinge1",{-.806,4.132,-1.405,-.7071,-0,.7071,.183,.9659,.183,-.683,.2588,-.683},0x7b8590,"M",{.7,.1,.16}},
{"med","MS_Pad_Leg2","B","Torso","MS_Pad_Hinge2",{-.806,3.715,.153,-.7071,0,-.7071,-.183,.9659,.183,.683,.2588,-.683},0x7b8590,"M",{.7,.1,.16}},
{"med","MS_Pad_Leg3","B","Torso","MS_Pad_Hinge3",{.806,3.715,.153,.7071,0,-.7071,-.183,.9659,-.183,.683,.2588,.683},0x7b8590,"M",{.7,.1,.16}},
{"med","MS_Pad_Rim","T","Torso","MS_Pad",{0,4.068,-.587,1,0,0,0,.9659,-.2588,0,.2588,.9659},0x8e9aa8,"M",{2.04,2.04,.133}},
{"med","MS_Pad_Ring","C","Torso","MS_Pad",{0,4.242,-.54,1,0,0,0,.9659,-.2588,0,.2588,.9659},0x46e08a,"N",{1.44,1.44,.05},2,.72,.72},
{"med","MS_Pad_Top","C","Torso","MS_Pad",{0,4.271,-.533,1,0,0,0,.9659,-.2588,0,.2588,.9659},0x2b2f35,"M",{1.24,1.24,.06},2,.62,.62},
{"med","MS_Saddle","B","Torso",false,{0,3.52,-.6,1,0,0,0,.9659,-.2588,0,.2588,.9659},0x3a4350,"M",{2.3,.32,2.7}},
{"med","MS_SaddleTrim","B","Torso",false,{0,3.7,-.6,1,0,0,0,.9659,-.2588,0,.2588,.9659},0x8e9aa8,"M",{2,.06,2.4}},
{"med","MS_Strap-1","B","Torso",false,{-1.2,2.7,-.6,1,0,0,0,.9659,-.2588,0,.2588,.9659},0x2b2f35,"M",{.16,1.7,.7}},
{"med","MS_Strap1","B","Torso",false,{1.2,2.7,-.6,1,0,0,0,.9659,-.2588,0,.2588,.9659},0x2b2f35,"M",{.16,1.7,.7}},
{"servo","SD_BandL0","C","Torso","SD_PodL",{-3,1.55,-.15},0x8e9aa8,"M",{1.16,.1,1.16},1,.58,.58},
{"servo","SD_BandL1","C","Torso","SD_PodL",{-3,1.55,.55},0x8e9aa8,"M",{1.16,.1,1.16},1,.58,.58},
{"servo","SD_BandL2","C","Torso","SD_PodL",{-3,1.55,1.25},0x8e9aa8,"M",{1.16,.1,1.16},1,.58,.58},
{"servo","SD_BandR0","C","Torso","SD_PodR",{3,1.55,-.15},0x8e9aa8,"M",{1.16,.1,1.16},1,.58,.58},
{"servo","SD_BandR1","C","Torso","SD_PodR",{3,1.55,.55},0x8e9aa8,"M",{1.16,.1,1.16},1,.58,.58},
{"servo","SD_BandR2","C","Torso","SD_PodR",{3,1.55,1.25},0x8e9aa8,"M",{1.16,.1,1.16},1,.58,.58},
{"servo","SD_BellGlowL","C","Torso","SD_PodL",{-3,1.55,2.62},0xffd27a,"N",{.84,.04,.84},1,.42,.42},
{"servo","SD_BellGlowR","C","Torso","SD_PodR",{3,1.55,2.62},0xffd27a,"N",{.84,.04,.84},1,.42,.42},
{"servo","SD_BellL","C","Torso","SD_PodL",{-3,1.55,2.45},0x2b2f35,"M",{1.32,.6,1.32},1,.66,.44},
{"servo","SD_BellLipL","T","Torso","SD_PodL",{-3,1.55,2.75},0x8e9aa8,"M",{1.42,.095,1.42}},
{"servo","SD_BellLipR","T","Torso","SD_PodR",{3,1.55,2.75},0x8e9aa8,"M",{1.42,.095,1.42}},
{"servo","SD_BellR","C","Torso","SD_PodR",{3,1.55,2.45},0x2b2f35,"M",{1.32,.6,1.32},1,.66,.44},
{"servo","SD_BodyL","C","Torso","SD_PodL",{-3,1.55,1},0x3a4350,"M",{1.12,2.2,1.12},1,.56,.56},
{"servo","SD_BodyR","C","Torso","SD_PodR",{3,1.55,1},0x3a4350,"M",{1.12,2.2,1.12},1,.56,.56},
{"servo","SD_CoilBoxL","B","Torso","SD_PodL",{-3,2.2,1},0x2b2f35,"M",{.62,.36,1.4}},
{"servo","SD_CoilBoxR","B","Torso","SD_PodR",{3,2.2,1},0x2b2f35,"M",{.62,.36,1.4}},
{"servo","SD_CoilL0","T","Torso","SD_PodL",{-3,2.25,1.5},0xffb23c,"N",{.52,.114,.52}},
{"servo","SD_CoilL1","T","Torso","SD_PodL",{-3,2.25,1.17},0xffb23c,"N",{.52,.114,.52}},
{"servo","SD_CoilL2","T","Torso","SD_PodL",{-3,2.25,.84},0xffb23c,"N",{.52,.114,.52}},
{"servo","SD_CoilL3","T","Torso","SD_PodL",{-3,2.25,.51},0xffb23c,"N",{.52,.114,.52}},
{"servo","SD_CoilR0","T","Torso","SD_PodR",{3,2.25,1.5},0xffb23c,"N",{.52,.114,.52}},
{"servo","SD_CoilR1","T","Torso","SD_PodR",{3,2.25,1.17},0xffb23c,"N",{.52,.114,.52}},
{"servo","SD_CoilR2","T","Torso","SD_PodR",{3,2.25,.84},0xffb23c,"N",{.52,.114,.52}},
{"servo","SD_CoilR3","T","Torso","SD_PodR",{3,2.25,.51},0xffb23c,"N",{.52,.114,.52}},
{"servo","SD_FinL0","B","Torso","SD_PodL",{-3.62,1.55,1.6},0x8e9aa8,"M",{.06,.8,.16}},
{"servo","SD_FinL1","B","Torso","SD_PodL",{-3.62,1.55,1.22},0x8e9aa8,"M",{.06,.8,.16}},
{"servo","SD_FinL2","B","Torso","SD_PodL",{-3.62,1.55,.84},0x8e9aa8,"M",{.06,.8,.16}},
{"servo","SD_FinL3","B","Torso","SD_PodL",{-3.62,1.55,.46},0x8e9aa8,"M",{.06,.8,.16}},
{"servo","SD_FinR0","B","Torso","SD_PodR",{3.62,1.55,1.6},0x8e9aa8,"M",{.06,.8,.16}},
{"servo","SD_FinR1","B","Torso","SD_PodR",{3.62,1.55,1.22},0x8e9aa8,"M",{.06,.8,.16}},
{"servo","SD_FinR2","B","Torso","SD_PodR",{3.62,1.55,.84},0x8e9aa8,"M",{.06,.8,.16}},
{"servo","SD_FinR3","B","Torso","SD_PodR",{3.62,1.55,.46},0x8e9aa8,"M",{.06,.8,.16}},
{"servo","SD_GrilleL0","B","Torso","SD_PodL",{-3,1.25,-.13},0x7b8590,"M",{.86,.04,.04}},
{"servo","SD_GrilleL1","B","Torso","SD_PodL",{-3,1.4,-.13},0x7b8590,"M",{.86,.04,.04}},
{"servo","SD_GrilleL2","B","Torso","SD_PodL",{-3,1.55,-.13},0x7b8590,"M",{.86,.04,.04}},
{"servo","SD_GrilleL3","B","Torso","SD_PodL",{-3,1.7,-.13},0x7b8590,"M",{.86,.04,.04}},
{"servo","SD_GrilleL4","B","Torso","SD_PodL",{-3,1.85,-.13},0x7b8590,"M",{.86,.04,.04}},
{"servo","SD_GrilleR0","B","Torso","SD_PodR",{3,1.25,-.13},0x7b8590,"M",{.86,.04,.04}},
{"servo","SD_GrilleR1","B","Torso","SD_PodR",{3,1.4,-.13},0x7b8590,"M",{.86,.04,.04}},
{"servo","SD_GrilleR2","B","Torso","SD_PodR",{3,1.55,-.13},0x7b8590,"M",{.86,.04,.04}},
{"servo","SD_GrilleR3","B","Torso","SD_PodR",{3,1.7,-.13},0x7b8590,"M",{.86,.04,.04}},
{"servo","SD_GrilleR4","B","Torso","SD_PodR",{3,1.85,-.13},0x7b8590,"M",{.86,.04,.04}},
{"servo","SD_IntakeL","C","Torso","SD_PodL",{-3,1.55,-.12},0x0d1118,"S",{.96,.08,.96},1,.48,.48},
{"servo","SD_IntakeLipL","T","Torso","SD_PodL",{-3,1.55,-.15},0x8e9aa8,"M",{1.12,.114,1.12}},
{"servo","SD_IntakeLipR","T","Torso","SD_PodR",{3,1.55,-.15},0x8e9aa8,"M",{1.12,.114,1.12}},
{"servo","SD_IntakeR","C","Torso","SD_PodR",{3,1.55,-.12},0x0d1118,"S",{.96,.08,.96},1,.48,.48},
{"servo","SD_PodL","E","Torso",false,{-3,1.55,1.2}},
{"servo","SD_PodR","E","Torso",false,{3,1.55,1.2}},
{"servo","SD_PylonL","B","Torso",false,{-2.45,1.5,.9},0x3a4350,"M",{1,.5,1.2}},
{"servo","SD_PylonR","B","Torso",false,{2.45,1.5,.9},0x3a4350,"M",{1,.5,1.2}},
{"servo","SD_StripL","B","Torso","SD_PodL",{-3.57,1.95,.5},0xffb23c,"N",{.03,.05,.9}},
{"servo","SD_StripR","B","Torso","SD_PodR",{3.57,1.95,.5},0xffb23c,"N",{.03,.05,.9}},
{"tether","TS_Band0","C","Tail1","TS_Mortar",{0,2.922,3.754,1,0,0,0,.8192,-.5736,0,.5736,.8192},0x3a4350,"M",{.8,.12,.8},1,.4,.4},
{"tether","TS_Band1","C","Tail1","TS_Mortar",{0,3.324,3.181,1,0,0,0,.8192,-.5736,0,.5736,.8192},0x3a4350,"M",{.8,.12,.8},1,.4,.4},
{"tether","TS_Band2","C","Tail1","TS_Mortar",{0,3.725,2.607,1,0,0,0,.8192,-.5736,0,.5736,.8192},0x3a4350,"M",{.8,.12,.8},1,.4,.4},
{"tether","TS_Drum-1","E","Tail1","TS_Mortar",{-.95,2.75,4}},
{"tether","TS_Drum1","E","Tail1","TS_Mortar",{.95,2.75,4}},
{"tether","TS_DrumCheek-1","C","Tail1","TS_Drum-1",{-1.14,2.75,4},0x8e9aa8,"M",{.05,1,1},0,.5,.5},
{"tether","TS_DrumCheek1","C","Tail1","TS_Drum1",{1.14,2.75,4},0x8e9aa8,"M",{.05,1,1},0,.5,.5},
{"tether","TS_DrumCore-1","C","Tail1","TS_Drum-1",{-.95,2.75,4},0xffc832,"S",{.34,.84,.84},0,.42,.42},
{"tether","TS_DrumCore1","C","Tail1","TS_Drum1",{.95,2.75,4},0xffc832,"S",{.34,.84,.84},0,.42,.42},
{"tether","TS_Light0","B","Tail1",false,{.55,2.27,4.95},0xffd84a,"N",{.12,.04,.14}},
{"tether","TS_Light1","B","Tail1",false,{.55,2.27,4.7},0xffd84a,"N",{.12,.04,.14}},
{"tether","TS_Light2","B","Tail1",false,{.55,2.27,4.45},0xffd84a,"N",{.12,.04,.14}},
{"tether","TS_Link-10","B","Tail1","TS_Drum-1",{-.95,2.75,3.57},0x2b2f35,"M",{.3,.06,.1}},
{"tether","TS_Link-11","B","Tail1","TS_Drum-1",{-.95,3.122,3.785,1,0,0,0,.5,-.866,0,.866,.5},0x2b2f35,"M",{.3,.06,.1}},
{"tether","TS_Link-12","B","Tail1","TS_Drum-1",{-.95,3.122,4.215,1,0,0,0,-.5,-.866,0,.866,-.5},0x2b2f35,"M",{.3,.06,.1}},
{"tether","TS_Link-13","B","Tail1","TS_Drum-1",{-.95,2.75,4.43,1,0,0,0,-1,-0,0,0,-1},0x2b2f35,"M",{.3,.06,.1}},
{"tether","TS_Link-14","B","Tail1","TS_Drum-1",{-.95,2.378,4.215,1,0,0,0,-.5,.866,0,-.866,-.5},0x2b2f35,"M",{.3,.06,.1}},
{"tether","TS_Link-15","B","Tail1","TS_Drum-1",{-.95,2.378,3.785,1,0,0,0,.5,.866,0,-.866,.5},0x2b2f35,"M",{.3,.06,.1}},
{"tether","TS_Link10","B","Tail1","TS_Drum1",{.95,2.75,3.57},0x2b2f35,"M",{.3,.06,.1}},
{"tether","TS_Link11","B","Tail1","TS_Drum1",{.95,3.122,3.785,1,0,0,0,.5,-.866,0,.866,.5},0x2b2f35,"M",{.3,.06,.1}},
{"tether","TS_Link12","B","Tail1","TS_Drum1",{.95,3.122,4.215,1,0,0,0,-.5,-.866,0,.866,-.5},0x2b2f35,"M",{.3,.06,.1}},
{"tether","TS_Link13","B","Tail1","TS_Drum1",{.95,2.75,4.43,1,0,0,0,-1,-0,0,0,-1},0x2b2f35,"M",{.3,.06,.1}},
{"tether","TS_Link14","B","Tail1","TS_Drum1",{.95,2.378,4.215,1,0,0,0,-.5,.866,0,-.866,-.5},0x2b2f35,"M",{.3,.06,.1}},
{"tether","TS_Link15","B","Tail1","TS_Drum1",{.95,2.378,3.785,1,0,0,0,.5,.866,0,-.866,.5},0x2b2f35,"M",{.3,.06,.1}},
{"tether","TS_Mortar","E","Tail1",false,{0,2.75,4}},
{"tether","TS_Muzzle","C","Tail1","TS_Mortar",{0,4.098,2.075,1,0,0,0,.8192,-.5736,0,.5736,.8192},0x3a4350,"M",{.88,.26,.88},1,.44,.44},
{"tether","TS_MuzzleGlow","T","Tail1","TS_Mortar",{0,4.178,1.96,1,0,0,0,.8192,-.5736,0,.5736,.8192},0xffd84a,"N",{.82,.095,.82}},
{"tether","TS_Plate","B","Tail1",false,{0,2.12,4.2},0x3a4350,"M",{1.9,.26,2.4}},
{"tether","TS_Ring","C","Tail1",false,{0,2.32,4.1},0x8e9aa8,"M",{1.56,1.56,.14},2,.78,.78},
{"tether","TS_Spike","E","Tail1","TS_Mortar",{0,4.127,2.034,1,0,0,0,.8192,-.5736,0,.5736,.8192}},
{"tether","TS_SpikeBand","C","Tail1","TS_Spike",{0,4.287,1.805,1,0,0,0,.8192,-.5736,0,.5736,.8192},0xffd84a,"N",{.28,.06,.28},1,.14,.14},
{"tether","TS_SpikeBody","C","Tail1","TS_Spike",{0,4.213,1.911,1,0,0,0,.8192,-.5736,0,.5736,.8192},0xc9d2dc,"M",{.24,.7,.24},1,.12,.12},
{"tether","TS_SpikeFin0","B","Tail1","TS_Spike",{.16,4.058,2.132,1,0,0,0,.8192,-.5736,0,.5736,.8192},0x7b8590,"M",{.04,.2,.3}},
{"tether","TS_SpikeFin1","B","Tail1","TS_Spike",{0,4.189,2.224,0,-1,-0,.8192,0,-.5736,.5736,0,.8192},0x7b8590,"M",{.04,.2,.3}},
{"tether","TS_SpikeFin2","B","Tail1","TS_Spike",{-.16,4.058,2.132,-1,0,0,-0,-.8192,-.5736,-0,-.5736,.8192},0x7b8590,"M",{.04,.2,.3}},
{"tether","TS_SpikeFin3","B","Tail1","TS_Spike",{0,3.927,2.041,0,1,0,-.8192,0,-.5736,-.5736,0,.8192},0x7b8590,"M",{.04,.2,.3}},
{"tether","TS_SpikeTip","C","Tail1","TS_Spike",{0,4.499,1.502,1,0,0,0,.8192,-.5736,0,.5736,.8192},0xc9d2dc,"M",{.32,.32,.32},0,.16,.16},
{"tether","TS_Strap-1","B","Tail1",false,{-.98,1.5,4.2},0x2b2f35,"M",{.14,1.2,.5}},
{"tether","TS_Strap1","B","Tail1",false,{.98,1.5,4.2},0x2b2f35,"M",{.14,1.2,.5}},
{"tether","TS_Trunnion","B","Tail1","TS_Mortar",{0,2.75,4},0x3a4350,"M",{1.3,.62,.62}},
{"tether","TS_Tube","C","Tail1","TS_Mortar",{0,3.381,3.099,1,0,0,0,.8192,-.5736,0,.5736,.8192},0x8e9aa8,"M",{.72,2.4,.72},1,.36,.36},
{"visor","DV_Bridge","B","Head",false,{0,7.5,-10.05},0x3a4350,"M",{1.6,.2,.36}},
{"visor","DV_BridgeSlit","B","Head",false,{0,7.5,-10.24},0x5fe3ff,"N",{1.1,.06,.03}},
{"visor","DV_CupL","C","Head",false,{-1.42,7.22,-9.15},0x3a4350,"M",{.4,.92,.92},0,.46,.46},
{"visor","DV_CupR","C","Head",false,{1.42,7.22,-9.15},0x3a4350,"M",{.4,.92,.92},0,.46,.46},
{"visor","DV_LensL","C","Head",false,{-1.63,7.22,-9.15},0x5fe3ff,"N",{.03,.74,.641},0,.37,.37},
{"visor","DV_LensR","C","Head",false,{1.63,7.22,-9.15},0x5fe3ff,"N",{.03,.74,.641},0,.37,.37},
{"visor","DV_ProngL","B","Head",false,{-1.42,7.86,-9.85},0x8e9aa8,"M",{.08,.08,.6}},
{"visor","DV_ProngR","B","Head",false,{1.42,7.86,-9.85},0x8e9aa8,"M",{.08,.08,.6}},
{"visor","DV_ProngTipL","B","Head",false,{-1.42,7.86,-10.17},0xbff6ff,"N",{.12,.12,.12}},
{"visor","DV_ProngTipR","B","Head",false,{1.42,7.86,-10.17},0xbff6ff,"N",{.12,.12,.12}},
{"visor","DV_RimL","T","Head",false,{-1.62,7.22,-9.15},0x8e9aa8,"M",{.114,1,1}},
{"visor","DV_RimR","T","Head",false,{1.62,7.22,-9.15},0x8e9aa8,"M",{.114,1,1}},
{"visor","DV_StrapBack","B","Head",false,{0,7.22,-6.35},0x2b2f35,"M",{2.66,.3,.12}},
{"visor","DV_StrapL","B","Head",false,{-1.33,7.22,-7.7},0x2b2f35,"M",{.1,.3,2.6}},
{"visor","DV_StrapR","B","Head",false,{1.33,7.22,-7.7},0x2b2f35,"M",{.1,.3,2.6}},
{"visor","DV_TempleL","B","Head",false,{-1.42,7.78,-9.45},0x3a4350,"M",{.3,.2,.5}},
{"visor","DV_TempleR","B","Head",false,{1.42,7.78,-9.45},0x3a4350,"M",{.3,.2,.5}},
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

function M.isPachy(char)
	local sp = char:GetAttribute("Species")
	if sp ~= nil then return sp == "Pachy" end
	local h = char:FindFirstChild("Head")
	return h ~= nil and h:FindFirstChild("Head_dome1") ~= nil
end

function M.scaleOf(char)
	local t = char:FindFirstChild("Torso")
	local b = t and t:FindFirstChild("Torso_body")
	if b and b:IsA("BasePart") then return b.Size.Y / 4.75 end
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
	if not M.isPachy(char) then return nil, "notPachy" end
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

-- v1.0: pieces of key starting with prefix, as anchored parts, placed relative to the rig empty rigName: that empty's model
-- frame maps to cf (world), scale k. Hoses are skipped (none in the pad).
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
