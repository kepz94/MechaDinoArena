-- DiloKitLooksV2 v1.0 (Mecha Dino Arena) — GENERATED from the Blender kit designs (docs/mockups/dilo_kit_v1.0/scripts:
-- d0_scene.py + d_dilo.py, exported by tools/dilo_kit/d_export.py to dilo_kit_spec.json, converted by tools/dilo_kit/conv.py
-- to this module). Kepu 2026-12-08 15:21 "Publish then next" -> mockup docs/mockups/dilo_kit_v1.0 (Dilo Kit v1.0, artifact
-- RW9rreCaxk8ecfDzW5pBdG) -> 16:07 "All good". Do not edit the PIECES by hand: change the Blender design, re-export. Same row
-- format and builder as TheriKitLooksV2 1.0 (read RaptorKitLooksV2's header for the row format); differences: the space, the
-- species test and the scale.
-- ServerStorage.DinoArcade.DiloKitLooksV2 (ModuleScript, server only).
-- Space: DiloModelData built by DinoModelBuilder and scaled x2 (the in-game Dilo, DiloScale 2; HumanoidRootPart = origin, the
--   Dilo faces -Z, +X = the "...L" segments). SEG_REST = each segment Root's rest position, measured in Studio 2026-12-08 on a
--   x2 mannequin (all share one rotation, R0).
-- API: M.dress(char, key, model, opts) -> container Model "KitV2_<key>" (under model) or nil, reason
--   key: "dgatling" | "dmortar" | "dhiss" | "dspine" | "dpump" | "djets" | "dover" | "dscope"
--   opts.hide / opts.mounts / opts.only as RaptorKitLooksV2 / PachyKitLooksV2 (DiloKitV2Server mounts the hood rigs on the
--   hood plates: DH_Spk<side><n> on Neck_frill<side><n>b, DS_Barb<side><n> on Neck_frill<side>rim<n>).
--   Only on a Dilo (char attribute Species "Dilo", or no Species and a Neck with Neck_frillL1a + a Jaw with Jaw_sac).
-- M.buildAt(key, prefix, rigName, cframe, k) -> Model of anchored parts (as PachyKitLooksV2).
-- Pivots (rigs, KitJoint_<rig> welds for the FX): DG_SpinL / DG_SpinR (the gatling barrels, spin about Z), DM_Tube (the mortar
--   tube, points along its -Z, recoils toward +Z), DM_Can0 / DM_Can1 (the rack canisters), DH_Spk<L|R><1|3|5> (the hood speakers), DS_Barb<L|R><1-6>
--   (the hood barbs), DP_Plunger (the pump plunger, slides along Y), DO_Fin0-2 (the reactor fins, turn about X), DC_Arm (the
--   scope arm, turns about Z).
-- Scale: k = Torso.Torso_chest.Size.Y / 3.2534 (3.2534 = its height in this space).
-- v1.1 (Dilo Parts Rework v1.0, MDA-642, plan docs/plans/DILO_PARTS_REWORK_v1.0.md Task 3; Kepu 2026-12-10 22:44 "A A A. Build it",
--   "Fit all three", red-team "Trim"): three more keys, GENERATED from the rework Blender designs (rw_nova_parts.py / rw_blast_parts.py /
--   rw_wake_parts.py, docs/mockups/dilo_rework_films_v0.1) by tools/dilo_rework/rw_export.py (the fit: Carousel 1.8 studs back,
--   Bloom Vent on Tail1 at 0.85, Ramjets 5 blades / 6 petals) and rw_conv.py (rings under 0.4 studs become discs). The 1.0 rows
--   are unchanged. DiloKitV2Server 1.1 dresses DPart_dspine / dpump / djets with them while its rework switches are on.
--   dnova (Nova Carousel, Torso): rigs NA_Lift (the ram, rises on its local Y), NA_Deck1 / NA_Deck2 (on NA_Lift, spin about Y),
--     NA_D1Barb0-11 (on NA_Deck1) / NA_D2Barb0-11 (on NA_Deck2).
--   dblast (Bloom Vent, Tail1): rigs DBA_Rotor (spins), DBA_Petal0-3 (hinge), pieces DBA_Fluid* (the tank fluid).
--   dwake (Venom Ramjets, Torso): rigs WA_GimbalL / R (pitch), WA_FanL / R (on the gimbal, spin), WA_PetalL0-5 / R0-5 (on the
--     gimbal, flare).
local M = {}
M.Version = "1.0"
M.Version = "1.1" -- v1.1 Dilo Parts Rework looks: dnova / dblast / dwake (MDA-642)
M.RING_SEGS = 10
local R0 = {0, 0, 1, 0, 1, 0, -1, 0, 0}
M.SEG_REST = { -- each segment Root's rest position in this space (all share the rotation R0)
	Torso = {0, 0, 0}, Neck = {0, 1.4, -3.734}, Head = {0, 5.485, -5.718}, Jaw = {0, 4.539, -5.951},
	ArmL = {1.47, 0.233, -3.151}, ArmR = {-1.47, 0.233, -3.151},
	Tail1 = {0, 0.513, 1.984}, Tail2 = {0, 0.733, 5.127}, Tail3 = {0, 0.839, 8.159}, Tail4 = {0, 0.839, 11.076}, Tail5 = {0, 0.745, 13.759},
	LegL = {1.428, 0, 0}, ShinL = {1.428, -3.384, -1.05}, FootL = {1.428, -6.418, 0.934},
	LegR = {-1.428, 0, 0}, ShinR = {-1.428, -3.384, -1.05}, FootR = {-1.428, -6.418, 0.934},
}
local ROWS = {
{"dgatling","DG_BarrelL0","C","Neck","DG_SpinL",{1.5,2.34,-6.25},0xc9d2dc,"M",{.2,1.5,.2},1,.1,.1},
{"dgatling","DG_BarrelL1","C","Neck","DG_SpinL",{1.335,2.055,-6.25},0xc9d2dc,"M",{.2,1.5,.2},1,.1,.1},
{"dgatling","DG_BarrelL2","C","Neck","DG_SpinL",{1.665,2.055,-6.25},0xc9d2dc,"M",{.2,1.5,.2},1,.1,.1},
{"dgatling","DG_BarrelR0","C","Neck","DG_SpinR",{-1.5,2.34,-6.25},0xc9d2dc,"M",{.2,1.5,.2},1,.1,.1},
{"dgatling","DG_BarrelR1","C","Neck","DG_SpinR",{-1.665,2.055,-6.25},0xc9d2dc,"M",{.2,1.5,.2},1,.1,.1},
{"dgatling","DG_BarrelR2","C","Neck","DG_SpinR",{-1.335,2.055,-6.25},0xc9d2dc,"M",{.2,1.5,.2},1,.1,.1},
{"dgatling","DG_BodyL","B","Neck",false,{1.5,2.15,-4.35},0x3a4350,"M",{.74,.8,1.7}},
{"dgatling","DG_BodyR","B","Neck",false,{-1.5,2.15,-4.35},0x3a4350,"M",{.74,.8,1.7}},
{"dgatling","DG_BoreL0","C","Neck","DG_SpinL",{1.5,2.34,-7.01},0x0d1118,"S",{.12,.04,.12},1,.06,.06},
{"dgatling","DG_BoreL1","C","Neck","DG_SpinL",{1.335,2.055,-7.01},0x0d1118,"S",{.12,.04,.12},1,.06,.06},
{"dgatling","DG_BoreL2","C","Neck","DG_SpinL",{1.665,2.055,-7.01},0x0d1118,"S",{.12,.04,.12},1,.06,.06},
{"dgatling","DG_BoreR0","C","Neck","DG_SpinR",{-1.5,2.34,-7.01},0x0d1118,"S",{.12,.04,.12},1,.06,.06},
{"dgatling","DG_BoreR1","C","Neck","DG_SpinR",{-1.665,2.055,-7.01},0x0d1118,"S",{.12,.04,.12},1,.06,.06},
{"dgatling","DG_BoreR2","C","Neck","DG_SpinR",{-1.335,2.055,-7.01},0x0d1118,"S",{.12,.04,.12},1,.06,.06},
{"dgatling","DG_ClampL","B","Neck",false,{.98,2.2,-4.05},0x2b2f35,"M",{.34,.8,1.1}},
{"dgatling","DG_ClampR","B","Neck",false,{-.98,2.2,-4.05},0x2b2f35,"M",{.34,.8,1.1}},
{"dgatling","DG_CollarL","T","Neck","DG_SpinL",{1.5,2.15,-6.75},0x9cf05a,"N",{.76,.095,.76}},
{"dgatling","DG_CollarR","T","Neck","DG_SpinR",{-1.5,2.15,-6.75},0x9cf05a,"N",{.76,.095,.76}},
{"dgatling","DG_DrumGlowL","T","Neck",false,{1.87,1.75,-3.65},0x9cf05a,"N",{.086,.65,.65}},
{"dgatling","DG_DrumGlowR","T","Neck",false,{-1.87,1.75,-3.65},0x9cf05a,"N",{.086,.65,.65}},
{"dgatling","DG_DrumL","C","Neck",false,{1.55,1.75,-3.65},0x2b2f35,"M",{.62,.84,.84},0,.42,.42},
{"dgatling","DG_DrumR","C","Neck",false,{-1.55,1.75,-3.65},0x2b2f35,"M",{.62,.84,.84},0,.42,.42},
{"dgatling","DG_HubL","C","Neck","DG_SpinL",{1.5,2.15,-5.85},0x8e9aa8,"M",{.6,.12,.6},1,.3,.3},
{"dgatling","DG_HubR","C","Neck","DG_SpinR",{-1.5,2.15,-5.85},0x8e9aa8,"M",{.6,.12,.6},1,.3,.3},
{"dgatling","DG_LampL","B","Neck",false,{1.88,2.2,-4.4},0x9cf05a,"N",{.03,.12,.9}},
{"dgatling","DG_LampR","B","Neck",false,{-1.88,2.2,-4.4},0x9cf05a,"N",{.03,.12,.9}},
{"dgatling","DG_ShroudL","C","Neck",false,{1.5,2.15,-5.35},0x7b8590,"M",{.72,.5,.72},1,.36,.36},
{"dgatling","DG_ShroudR","C","Neck",false,{-1.5,2.15,-5.35},0x7b8590,"M",{.72,.5,.72},1,.36,.36},
{"dgatling","DG_SpinL","E","Neck",false,{1.5,2.15,-5.6}},
{"dgatling","DG_SpinR","E","Neck",false,{-1.5,2.15,-5.6}},
{"dgatling","DG_TopL","B","Neck",false,{1.5,2.61,-4.4},0x7b8590,"M",{.5,.14,1.2}},
{"dgatling","DG_TopR","B","Neck",false,{-1.5,2.61,-4.4},0x7b8590,"M",{.5,.14,1.2}},
{"dhiss","DH_Amp","B","Neck",false,{0,3.55,-3.55},0x3a4350,"M",{1.1,1.25,.55}},
{"dhiss","DH_CableL","C","Neck",false,{.9,4.75,-4.275,.7809,-.3938,-.4849,0,.7763,-.6304,.6247,.4923,.6062},0x1d2129,"S",{.12,2.062,.12},1,.06,.06},
{"dhiss","DH_CableR","C","Neck",false,{-.9,4.75,-4.275,.7809,.3938,.4849,0,.7763,-.6304,-.6247,.4923,.6062},0x1d2129,"S",{.12,2.062,.12},1,.06,.06},
{"dhiss","DH_CapL1","S","Neck","DH_SpkL1",{.575,6.937,-4.708},0x8e9aa8,"M",{.209,.22,.22}},
{"dhiss","DH_CapL3","S","Neck","DH_SpkL3",{1.72,6.206,-5.094},0x8e9aa8,"M",{.209,.22,.22}},
{"dhiss","DH_CapL5","S","Neck","DH_SpkL5",{2.077,4.998,-5.735},0x8e9aa8,"M",{.209,.22,.22}},
{"dhiss","DH_CapR1","S","Neck","DH_SpkR1",{-1.89,4.386,-6.059},0x8e9aa8,"M",{.209,.22,.22}},
{"dhiss","DH_CapR3","S","Neck","DH_SpkR3",{-2.018,5.629,-5.4},0x8e9aa8,"M",{.209,.22,.22}},
{"dhiss","DH_CapR5","S","Neck","DH_SpkR5",{-1.22,6.659,-4.854},0x8e9aa8,"M",{.209,.22,.22}},
{"dhiss","DH_ConeL1","C","Neck","DH_SpkL1",{.577,6.912,-4.643,.9994,.0129,.033,0,.9317,-.3633,-.0354,.3631,.9311},0x2b2f35,"M",{.68,.12,.68},1,.34,.12},
{"dhiss","DH_ConeL3","C","Neck","DH_SpkL3",{1.727,6.178,-5.031,.9942,.0435,.0983,0,.9143,-.405,-.1075,.4027,.909},0x2b2f35,"M",{.68,.12,.68},1,.34,.12},
{"dhiss","DH_ConeL5","C","Neck","DH_SpkL5",{2.085,4.965,-5.673,.9909,.0639,.1187,0,.8805,-.4741,-.1348,.4698,.8724},0x2b2f35,"M",{.68,.12,.68},1,.34,.12},
{"dhiss","DH_ConeR1","C","Neck","DH_SpkR1",{-1.897,4.351,-5.999,.9921,-.0639,-.108,0,.8607,-.5091,.1254,.5051,.8539},0x2b2f35,"M",{.68,.12,.68},1,.34,.12},
{"dhiss","DH_ConeR3","C","Neck","DH_SpkR3",{-2.026,5.599,-5.337,.9917,-.0562,-.1153,0,.8989,-.4381,.1283,.4345,.8915},0x2b2f35,"M",{.68,.12,.68},1,.34,.12},
{"dhiss","DH_ConeR5","C","Neck","DH_SpkR5",{-1.225,6.633,-4.79,.9972,-.0286,-.0698,0,.9253,-.3792,.0754,.3781,.9227},0x2b2f35,"M",{.68,.12,.68},1,.34,.12},
{"dhiss","DH_GlowL1","T","Neck","DH_SpkL1",{.579,6.897,-4.606,.9994,.0129,.033,0,.9317,-.3633,-.0354,.3631,.9311},0xff4fd8,"N",{.89,.086,.89}},
{"dhiss","DH_GlowL3","T","Neck","DH_SpkL3",{1.731,6.162,-4.994,.9942,.0435,.0983,0,.9143,-.405,-.1075,.4027,.909},0xff4fd8,"N",{.89,.086,.89}},
{"dhiss","DH_GlowL5","T","Neck","DH_SpkL5",{2.09,4.946,-5.639,.9909,.0639,.1187,0,.8805,-.4741,-.1348,.4698,.8724},0xff4fd8,"N",{.89,.086,.89}},
{"dhiss","DH_GlowR1","T","Neck","DH_SpkR1",{-1.902,4.33,-5.965,.9921,-.0639,-.108,0,.8607,-.5091,.1254,.5051,.8539},0xff4fd8,"N",{.89,.086,.89}},
{"dhiss","DH_GlowR3","T","Neck","DH_SpkR3",{-2.031,5.581,-5.302,.9917,-.0562,-.1153,0,.8989,-.4381,.1283,.4345,.8915},0xff4fd8,"N",{.89,.086,.89}},
{"dhiss","DH_GlowR5","T","Neck","DH_SpkR5",{-1.228,6.618,-4.753,.9972,-.0286,-.0698,0,.9253,-.3792,.0754,.3781,.9227},0xff4fd8,"N",{.89,.086,.89}},
{"dhiss","DH_RingL1","C","Neck","DH_SpkL1",{.581,6.875,-4.55,.9994,.0129,.033,0,.9317,-.3633,-.0354,.3631,.9311},0x3a4350,"M",{.84,.1,.84},1,.42,.42},
{"dhiss","DH_RingL3","C","Neck","DH_SpkL3",{1.737,6.138,-4.94,.9942,.0435,.0983,0,.9143,-.405,-.1075,.4027,.909},0x3a4350,"M",{.84,.1,.84},1,.42,.42},
{"dhiss","DH_RingL5","C","Neck","DH_SpkL5",{2.097,4.917,-5.586,.9909,.0639,.1187,0,.8805,-.4741,-.1348,.4698,.8724},0x3a4350,"M",{.84,.1,.84},1,.42,.42},
{"dhiss","DH_RingR1","C","Neck","DH_SpkR1",{-1.908,4.3,-5.913,.9921,-.0639,-.108,0,.8607,-.5091,.1254,.5051,.8539},0x3a4350,"M",{.84,.1,.84},1,.42,.42},
{"dhiss","DH_RingR3","C","Neck","DH_SpkR3",{-2.037,5.555,-5.248,.9917,-.0562,-.1153,0,.8989,-.4381,.1283,.4345,.8915},0x3a4350,"M",{.84,.1,.84},1,.42,.42},
{"dhiss","DH_RingR5","C","Neck","DH_SpkR5",{-1.232,6.595,-4.697,.9972,-.0286,-.0698,0,.9253,-.3792,.0754,.3781,.9227},0x3a4350,"M",{.84,.1,.84},1,.42,.42},
{"dhiss","DH_SpkL1","E","Neck",false,{.584,6.839,-4.457,.9994,.0129,.033,0,.9317,-.3633,-.0354,.3631,.9311}},
{"dhiss","DH_SpkL3","E","Neck",false,{1.747,6.097,-4.849,.9942,.0435,.0983,0,.9143,-.405,-.1075,.4027,.909}},
{"dhiss","DH_SpkL5","E","Neck",false,{2.109,4.87,-5.499,.9909,.0639,.1187,0,.8805,-.4741,-.1348,.4698,.8724}},
{"dhiss","DH_SpkR1","E","Neck",false,{-1.919,4.249,-5.828,.9921,-.0639,-.108,0,.8607,-.5091,.1254,.5051,.8539}},
{"dhiss","DH_SpkR3","E","Neck",false,{-2.049,5.511,-5.159,.9917,-.0562,-.1153,0,.8989,-.4381,.1283,.4345,.8915}},
{"dhiss","DH_SpkR5","E","Neck",false,{-1.239,6.557,-4.605,.9972,-.0286,-.0698,0,.9253,-.3792,.0754,.3781,.9227}},
{"dhiss","DH_Vent0","B","Neck",false,{0,3.15,-3.26},0xff4fd8,"N",{.75,.08,.03}},
{"dhiss","DH_Vent1","B","Neck",false,{0,3.42,-3.26},0x2b2f35,"M",{.75,.08,.03}},
{"dhiss","DH_Vent2","B","Neck",false,{0,3.69,-3.26},0xff4fd8,"N",{.75,.08,.03}},
{"dhiss","DH_Vent3","B","Neck",false,{0,3.96,-3.26},0x2b2f35,"M",{.75,.08,.03}},
{"djets","DJ_BellL","C","Tail1",false,{.5,2.45,4.55},0x3a4350,"M",{.84,.7,.84},1,.26,.42},
{"djets","DJ_BellR","C","Tail1",false,{-.5,2.45,4.55},0x3a4350,"M",{.84,.7,.84},1,.26,.42},
{"djets","DJ_BodyL","C","Tail1",false,{.5,2.45,3.7},0x8e9aa8,"M",{.6,1.1,.6},1,.3,.3},
{"djets","DJ_BodyR","C","Tail1",false,{-.5,2.45,3.7},0x8e9aa8,"M",{.6,1.1,.6},1,.3,.3},
{"djets","DJ_FinL","B","Tail1",false,{.82,2.45,3.9},0x7b8590,"M",{.06,.4,.7}},
{"djets","DJ_FinR","B","Tail1",false,{-.82,2.45,3.9},0x7b8590,"M",{.06,.4,.7}},
{"djets","DJ_GlowL","T","Tail1",false,{.5,2.45,4.88},0xff7a1a,"N",{.9,.095,.9}},
{"djets","DJ_GlowR","T","Tail1",false,{-.5,2.45,4.88},0xff7a1a,"N",{.9,.095,.9}},
{"djets","DJ_HoleL","C","Tail1",false,{.5,2.45,4.91},0x0d1118,"S",{.72,.03,.72},1,.36,.36},
{"djets","DJ_HoleR","C","Tail1",false,{-.5,2.45,4.91},0x0d1118,"S",{.72,.03,.72},1,.36,.36},
{"djets","DJ_MountL","B","Tail1",false,{.5,2.08,3.6},0x2b2f35,"M",{.5,.3,.9}},
{"djets","DJ_MountR","B","Tail1",false,{-.5,2.08,3.6},0x2b2f35,"M",{.5,.3,.9}},
{"djets","DJ_Saddle","B","Tail1",false,{0,1.8,3.3},0x3a4350,"M",{1.5,.28,2}},
{"djets","DJ_Spring0","T","Tail1",false,{0,2.06,2.7},0xff7a1a,"N",{.74,.095,.74}},
{"djets","DJ_Spring1","T","Tail1",false,{0,2.06,3.12},0xc9d2dc,"M",{.74,.095,.74}},
{"djets","DJ_Spring2","T","Tail1",false,{0,2.06,3.54},0xff7a1a,"N",{.74,.095,.74}},
{"dmortar","DM_Band0","T","Torso","DM_Tube",{1.15,3.568,-2.959,0,-1,0,.7431,0,-.6691,.6691,0,.7431},0xffd21a,"N",{1.02,.114,1.02}},
{"dmortar","DM_Band1","T","Torso","DM_Tube",{1.15,4.103,-3.553,0,-1,0,.7431,0,-.6691,.6691,0,.7431},0x7b8590,"M",{1.02,.114,1.02}},
{"dmortar","DM_Barrel","C","Torso","DM_Tube",{1.15,3.903,-3.33,0,-1,0,.7431,0,-.6691,.6691,0,.7431},0x3a4350,"M",{.84,2,.84},1,.42,.42},
{"dmortar","DM_Bore","C","Torso","DM_Tube",{1.15,4.585,-4.088,0,-1,0,.7431,0,-.6691,.6691,0,.7431},0x0d1118,"S",{.68,.03,.68},1,.34,.34},
{"dmortar","DM_Can0","E","Torso",false,{2.13,3.1,-2}},
{"dmortar","DM_Can1","E","Torso",false,{2.13,3.1,-2.6}},
{"dmortar","DM_CanBand0","T","Torso","DM_Can0",{2.13,3.1,-2},0xffd21a,"N",{.54,.54,.076}},
{"dmortar","DM_CanBand1","T","Torso","DM_Can1",{2.13,3.1,-2.6},0xffd21a,"N",{.54,.54,.076}},
{"dmortar","DM_CanBody0","C","Torso","DM_Can0",{2.13,3.1,-2},0x8e9aa8,"M",{.44,.44,.62},2,.22,.22},
{"dmortar","DM_CanBody1","C","Torso","DM_Can1",{2.13,3.1,-2.6},0x8e9aa8,"M",{.44,.44,.62},2,.22,.22},
{"dmortar","DM_CanCap0","S","Torso","DM_Can0",{2.13,3.42,-2},0xffd21a,"N",{.304,.32,.32}},
{"dmortar","DM_CanCap1","S","Torso","DM_Can1",{2.13,3.42,-2.6},0xffd21a,"N",{.304,.32,.32}},
{"dmortar","DM_Muzzle","T","Torso","DM_Tube",{1.15,4.572,-4.073,0,-1,0,.7431,0,-.6691,.6691,0,.7431},0xc9d2dc,"M",{1.1,.171,1.1}},
{"dmortar","DM_Rack","B","Torso",false,{1.87,2.95,-2.4},0x2b2f35,"M",{.16,.7,1.2}},
{"dmortar","DM_Ring","C","Torso",false,{1.15,2.97,-2.55},0x7b8590,"M",{1.24,1.24,.16},2,.62,.62},
{"dmortar","DM_Saddle","B","Torso",false,{1.15,2.75,-2.55},0x3a4350,"M",{1.2,.3,1.5}},
{"dmortar","DM_Tube","E","Torso",false,{1.15,3.2,-2.55,0,-1,0,.7431,0,-.6691,.6691,0,.7431}},
{"dmortar","DM_Yoke","B","Torso","DM_Tube",{1.15,3.25,-2.55},0x2b2f35,"M",{1,.5,.5}},
{"dover","DO_Clip0","B","Torso",false,{.509,.709,-4.6},0x2b2f35,"M",{.18,.18,.35}},
{"dover","DO_Clip1","B","Torso",false,{-.509,.709,-4.6},0x2b2f35,"M",{.18,.18,.35}},
{"dover","DO_Clip2","B","Torso",false,{-.509,-.309,-4.6},0x2b2f35,"M",{.18,.18,.35}},
{"dover","DO_Clip3","B","Torso",false,{.509,-.309,-4.6},0x2b2f35,"M",{.18,.18,.35}},
{"dover","DO_Core","S","Torso",false,{0,.2,-4.7},0xa66bff,"N",{.68,.68,.68}},
{"dover","DO_Cradle","C","Torso",false,{0,.2,-4.25},0x3a4350,"M",{1.56,.3,1.56},1,.78,.78},
{"dover","DO_Fin0","E","Torso",false,{0,2.2,-.7}},
{"dover","DO_Fin1","E","Torso",false,{0,2.28,-1.55}},
{"dover","DO_Fin2","E","Torso",false,{0,2.36,-2.4}},
{"dover","DO_FinBase","B","Torso",false,{0,2.25,-1.55},0x2b2f35,"M",{.5,.18,2.3}},
{"dover","DO_FinEdge0","B","Torso","DO_Fin0",{0,3.22,-.55},0xa66bff,"N",{.14,.06,.65}},
{"dover","DO_FinEdge1","B","Torso","DO_Fin1",{0,3.3,-1.4},0xa66bff,"N",{.14,.06,.65}},
{"dover","DO_FinEdge2","B","Torso","DO_Fin2",{0,3.38,-2.25},0xa66bff,"N",{.14,.06,.65}},
{"dover","DO_FinPlate0","B","Torso","DO_Fin0",{0,2.7,-.55},0x3a4350,"M",{.12,1,.75}},
{"dover","DO_FinPlate1","B","Torso","DO_Fin1",{0,2.78,-1.4},0x3a4350,"M",{.12,1,.75}},
{"dover","DO_FinPlate2","B","Torso","DO_Fin2",{0,2.86,-2.25},0x3a4350,"M",{.12,1,.75}},
{"dover","DO_Glass","S","Torso",false,{0,.2,-4.7},0xe3d4ff,"G",{1.12,1.12,1.12}},
{"dover","DO_LineL","C","Torso",false,{.725,1.4,-3.05,-.9903,-.0774,-.115,0,.8295,-.5586,.1386,-.5532,-.8214},0xa66bff,"N",{.12,3.043,.12},1,.06,.06},
{"dover","DO_LineR","C","Torso",false,{-.725,1.4,-3.05,-.9903,.0774,.115,0,.8295,-.5586,-.1386,-.5532,-.8214},0xa66bff,"N",{.12,3.043,.12},1,.06,.06},
{"dover","DO_Ring","T","Torso",false,{0,.2,-4.55},0xc9d2dc,"M",{1.6,.152,1.6}},
{"dpump","DP_Base","C","Torso",false,{0,2.38,.55},0x7b8590,"M",{1.16,1.16,.22},2,.58,.58},
{"dpump","DP_Cap","C","Torso",false,{0,3.95,.55},0x3a4350,"M",{1.04,1.04,.22},2,.52,.52},
{"dpump","DP_Fluid","C","Torso",false,{0,3.15,.55},0x4da3ff,"N",{.72,.72,1.3},2,.36,.36},
{"dpump","DP_GaugeL","C","Torso",false,{.62,2.75,.55},0x8e9aa8,"M",{.08,.32,.32},0,.16,.16},
{"dpump","DP_GaugeNeedleL","B","Torso",false,{.67,2.78,.55},0x4da3ff,"N",{.02,.12,.04}},
{"dpump","DP_GaugeNeedleR","B","Torso",false,{-.67,2.78,.55},0x4da3ff,"N",{.02,.12,.04}},
{"dpump","DP_GaugeR","C","Torso",false,{-.62,2.75,.55},0x8e9aa8,"M",{.08,.32,.32},0,.16,.16},
{"dpump","DP_Glass","C","Torso",false,{0,3.15,.55},0xbfe2ff,"G",{.92,.92,1.4},2,.46,.46},
{"dpump","DP_Handle","B","Torso","DP_Plunger",{0,4.88,.55},0x2b2f35,"M",{1,.18,.22}},
{"dpump","DP_HandleGlow","B","Torso","DP_Plunger",{0,4.88,.43},0x4da3ff,"N",{.7,.06,.03}},
{"dpump","DP_Hoop0","T","Torso",false,{0,2.55,.55},0xc9d2dc,"M",{1.05,1.05,.086}},
{"dpump","DP_Hoop1","T","Torso",false,{0,3.15,.55},0xc9d2dc,"M",{1.05,1.05,.086}},
{"dpump","DP_Hoop2","T","Torso",false,{0,3.75,.55},0xc9d2dc,"M",{1.05,1.05,.086}},
{"dpump","DP_HoseL","C","Torso",false,{.625,2.45,-1.55,.9976,0,-.0693,0,1,0,.0693,0,.9976},0x1d2129,"S",{.16,3.609,.16},1,.08,.08},
{"dpump","DP_HoseR","C","Torso",false,{-.625,2.45,-1.55,.9976,0,.0693,0,1,0,-.0693,0,.9976},0x1d2129,"S",{.16,3.609,.16},1,.08,.08},
{"dpump","DP_Plunger","E","Torso",false,{0,4.05,.55}},
{"dpump","DP_Rod","C","Torso","DP_Plunger",{0,4.45,.55},0xc9d2dc,"M",{.18,.18,.8},2,.09,.09},
{"dpump","DP_Saddle","B","Torso",false,{0,2.12,.55},0x3a4350,"M",{1.7,.3,1.7}},
{"dscope","DC_Arm","E","Head",false,{1.3,6.4,-5.9}},
{"dscope","DC_Band0","T","Head","DC_Arm",{1.55,6.95,-6.2},0xc9d2dc,"M",{.49,.067,.49}},
{"dscope","DC_Band1","T","Head","DC_Arm",{1.55,6.95,-7.1},0xc9d2dc,"M",{.49,.067,.49}},
{"dscope","DC_Dot","B","Head","DC_Arm",{1.55,6.66,-7.36},0xff3040,"N",{.06,.06,.02}},
{"dscope","DC_Eyepiece","C","Head","DC_Arm",{1.55,6.95,-5.85},0x1d2129,"S",{.34,.22,.34},1,.17,.17},
{"dscope","DC_Hinge","B","Head","DC_Arm",{1.32,6.42,-5.9},0x7b8590,"M",{.22,.35,.35}},
{"dscope","DC_Knob","C","Head","DC_Arm",{1.55,7.18,-6.65},0x7b8590,"M",{.16,.16,.14},2,.08,.08},
{"dscope","DC_Laser","B","Head","DC_Arm",{1.55,6.66,-7.05},0x2b2f35,"M",{.14,.12,.6}},
{"dscope","DC_Lens","C","Head","DC_Arm",{1.55,6.95,-7.81},0xff3040,"N",{.4,.03,.4},1,.2,.2},
{"dscope","DC_Objective","C","Head","DC_Arm",{1.55,6.95,-7.65},0x2b2f35,"M",{.52,.3,.52},1,.26,.22},
{"dscope","DC_Rail","B","Head",false,{1.2,6.25,-6.35},0x2b2f35,"M",{.12,.32,1.2}},
{"dscope","DC_Strut","B","Head","DC_Arm",{1.42,6.7,-6.3},0x3a4350,"M",{.12,.14,.7}},
{"dscope","DC_Tube","C","Head","DC_Arm",{1.55,6.95,-6.75},0x3a4350,"M",{.38,1.7,.38},1,.19,.19},
{"dspine","DS_BarbL1","E","Neck",false,{.848,7.641,-4.002,-.7621,-.5947,-.2561,0,.3955,-.9185,.6475,-.6999,-.3014}},
{"dspine","DS_BarbL2","E","Neck",false,{1.799,7.232,-4.219,-.3982,-.7355,-.5481,0,.5975,-.8019,.9173,-.3193,-.2379}},
{"dspine","DS_BarbL3","E","Neck",false,{2.538,6.563,-4.573,-.1659,-.5981,-.7841,0,.7951,-.6065,.9861,-.1006,-.1319}},
{"dspine","DS_BarbL4","E","Neck",false,{2.977,5.713,-5.023,.0077,-.3502,-.9367,0,.9367,-.3502,1,.0027,.0072}},
{"dspine","DS_BarbL5","E","Neck",false,{3.063,4.781,-5.516,.1661,-.0574,-.9844,0,.9983,-.0582,.9861,.0097,.1658}},
{"dspine","DS_BarbL6","E","Neck",false,{2.788,3.878,-5.994,.3358,.2232,-.9151,0,.9715,.237,.9419,-.0796,.3263}},
{"dspine","DS_BarbR1","E","Neck",false,{-2.788,3.878,-5.994,.3358,-.2232,.9151,0,.9715,.237,-.9419,-.0796,.3263}},
{"dspine","DS_BarbR2","E","Neck",false,{-3.063,4.781,-5.516,.1661,.0574,.9844,0,.9983,-.0582,-.9861,.0097,.1658}},
{"dspine","DS_BarbR3","E","Neck",false,{-2.977,5.713,-5.023,.0077,.3502,.9367,0,.9367,-.3502,-1,.0027,.0072}},
{"dspine","DS_BarbR4","E","Neck",false,{-2.538,6.563,-4.573,-.1659,.5981,.7841,0,.7951,-.6065,-.9861,-.1006,-.1319}},
{"dspine","DS_BarbR5","E","Neck",false,{-1.799,7.232,-4.219,-.3982,.7355,.5481,0,.5975,-.8019,-.9173,-.3193,-.2379}},
{"dspine","DS_BarbR6","E","Neck",false,{-.848,7.641,-4.002,-.7621,.5947,.2561,0,.3955,-.9185,-.6475,-.6999,-.3014}},
{"dspine","DS_MagCapL","C","Neck",false,{.92,2.4,-3.55},0x2b2f35,"M",{.48,.48,.12},2,.24,.24},
{"dspine","DS_MagCapR","C","Neck",false,{-.92,2.4,-3.55},0x2b2f35,"M",{.48,.48,.12},2,.24,.24},
{"dspine","DS_MagL","C","Neck",false,{.92,1.85,-3.55},0x7b8590,"M",{.6,.6,1},2,.3,.3},
{"dspine","DS_MagR","C","Neck",false,{-.92,1.85,-3.55},0x7b8590,"M",{.6,.6,1},2,.3,.3},
{"dspine","DS_MagWinL","B","Neck",false,{1.2,1.85,-3.55},0x5fe8ff,"N",{.04,.7,.2}},
{"dspine","DS_MagWinR","B","Neck",false,{-1.2,1.85,-3.55},0x5fe8ff,"N",{.04,.7,.2}},
{"dspine","DS_SleeveL1","C","Neck","DS_BarbL1",{.894,7.806,-3.948,-.7621,-.5947,-.2561,0,.3955,-.9185,.6475,-.6999,-.3014},0x2b2f35,"M",{.32,.5,.32},1,.16,.16},
{"dspine","DS_SleeveL2","C","Neck","DS_BarbL2",{1.898,7.376,-4.176,-.3982,-.7355,-.5481,0,.5975,-.8019,.9173,-.3193,-.2379},0x2b2f35,"M",{.32,.5,.32},1,.16,.16},
{"dspine","DS_SleeveL3","C","Neck","DS_BarbL3",{2.679,6.672,-4.549,-.1659,-.5981,-.7841,0,.7951,-.6065,.9861,-.1006,-.1319},0x2b2f35,"M",{.32,.5,.32},1,.16,.16},
{"dspine","DS_SleeveL4","C","Neck","DS_BarbL4",{3.146,5.776,-5.024,.0077,-.3502,-.9367,0,.9367,-.3502,1,.0027,.0072},0x2b2f35,"M",{.32,.5,.32},1,.16,.16},
{"dspine","DS_SleeveL5","C","Neck","DS_BarbL5",{3.24,4.791,-5.546,.1661,-.0574,-.9844,0,.9983,-.0582,.9861,.0097,.1658},0x2b2f35,"M",{.32,.5,.32},1,.16,.16},
{"dspine","DS_SleeveL6","C","Neck","DS_BarbL6",{2.953,3.835,-6.053,.3358,.2232,-.9151,0,.9715,.237,.9419,-.0796,.3263},0x2b2f35,"M",{.32,.5,.32},1,.16,.16},
{"dspine","DS_SleeveR1","C","Neck","DS_BarbR1",{-2.953,3.835,-6.053,.3358,-.2232,.9151,0,.9715,.237,-.9419,-.0796,.3263},0x2b2f35,"M",{.32,.5,.32},1,.16,.16},
{"dspine","DS_SleeveR2","C","Neck","DS_BarbR2",{-3.24,4.791,-5.546,.1661,.0574,.9844,0,.9983,-.0582,-.9861,.0097,.1658},0x2b2f35,"M",{.32,.5,.32},1,.16,.16},
{"dspine","DS_SleeveR3","C","Neck","DS_BarbR3",{-3.146,5.776,-5.024,.0077,.3502,.9367,0,.9367,-.3502,-1,.0027,.0072},0x2b2f35,"M",{.32,.5,.32},1,.16,.16},
{"dspine","DS_SleeveR4","C","Neck","DS_BarbR4",{-2.679,6.672,-4.549,-.1659,.5981,.7841,0,.7951,-.6065,-.9861,-.1006,-.1319},0x2b2f35,"M",{.32,.5,.32},1,.16,.16},
{"dspine","DS_SleeveR5","C","Neck","DS_BarbR5",{-1.898,7.376,-4.176,-.3982,.7355,.5481,0,.5975,-.8019,-.9173,-.3193,-.2379},0x2b2f35,"M",{.32,.5,.32},1,.16,.16},
{"dspine","DS_SleeveR6","C","Neck","DS_BarbR6",{-.894,7.806,-3.948,-.7621,.5947,.2561,0,.3955,-.9185,-.6475,-.6999,-.3014},0x2b2f35,"M",{.32,.5,.32},1,.16,.16},
{"dspine","DS_SpikeL1","C","Neck","DS_BarbL1",{1.091,8.514,-3.716,-.7621,-.5947,-.2561,0,.3955,-.9185,.6475,-.6999,-.3014},0xc9d2dc,"M",{.26,1.1,.26},1,.13,0},
{"dspine","DS_SpikeL2","C","Neck","DS_BarbL2",{2.32,7.994,-3.993,-.3982,-.7355,-.5481,0,.5975,-.8019,.9173,-.3193,-.2379},0xc9d2dc,"M",{.26,1.1,.26},1,.13,0},
{"dspine","DS_SpikeL3","C","Neck","DS_BarbL3",{3.283,7.139,-4.448,-.1659,-.5981,-.7841,0,.7951,-.6065,.9861,-.1006,-.1319},0xc9d2dc,"M",{.26,1.1,.26},1,.13,0},
{"dspine","DS_SpikeL4","C","Neck","DS_BarbL4",{3.867,6.046,-5.03,.0077,-.3502,-.9367,0,.9367,-.3502,1,.0027,.0072},0xc9d2dc,"M",{.26,1.1,.26},1,.13,0},
{"dspine","DS_SpikeL5","C","Neck","DS_BarbL5",{3.998,4.836,-5.674,.1661,-.0574,-.9844,0,.9983,-.0582,.9861,.0097,.1658},0xc9d2dc,"M",{.26,1.1,.26},1,.13,0},
{"dspine","DS_SpikeL6","C","Neck","DS_BarbL6",{3.657,3.653,-6.304,.3358,.2232,-.9151,0,.9715,.237,.9419,-.0796,.3263},0xc9d2dc,"M",{.26,1.1,.26},1,.13,0},
{"dspine","DS_SpikeR1","C","Neck","DS_BarbR1",{-3.657,3.653,-6.304,.3358,-.2232,.9151,0,.9715,.237,-.9419,-.0796,.3263},0xc9d2dc,"M",{.26,1.1,.26},1,.13,0},
{"dspine","DS_SpikeR2","C","Neck","DS_BarbR2",{-3.998,4.836,-5.674,.1661,.0574,.9844,0,.9983,-.0582,-.9861,.0097,.1658},0xc9d2dc,"M",{.26,1.1,.26},1,.13,0},
{"dspine","DS_SpikeR3","C","Neck","DS_BarbR3",{-3.867,6.046,-5.03,.0077,.3502,.9367,0,.9367,-.3502,-1,.0027,.0072},0xc9d2dc,"M",{.26,1.1,.26},1,.13,0},
{"dspine","DS_SpikeR4","C","Neck","DS_BarbR4",{-3.283,7.139,-4.448,-.1659,.5981,.7841,0,.7951,-.6065,-.9861,-.1006,-.1319},0xc9d2dc,"M",{.26,1.1,.26},1,.13,0},
{"dspine","DS_SpikeR5","C","Neck","DS_BarbR5",{-2.32,7.994,-3.993,-.3982,.7355,.5481,0,.5975,-.8019,-.9173,-.3193,-.2379},0xc9d2dc,"M",{.26,1.1,.26},1,.13,0},
{"dspine","DS_SpikeR6","C","Neck","DS_BarbR6",{-1.091,8.514,-3.716,-.7621,.5947,.2561,0,.3955,-.9185,-.6475,-.6999,-.3014},0xc9d2dc,"M",{.26,1.1,.26},1,.13,0},
{"dspine","DS_TipL1","T","Neck","DS_BarbL1",{.961,8.045,-3.869,-.7621,-.5947,-.2561,0,.3955,-.9185,.6475,-.6999,-.3014},0x5fe8ff,"N",{.39,.086,.39}},
{"dspine","DS_TipL2","T","Neck","DS_BarbL2",{2.04,7.585,-4.114,-.3982,-.7355,-.5481,0,.5975,-.8019,.9173,-.3193,-.2379},0x5fe8ff,"N",{.39,.086,.39}},
{"dspine","DS_TipL3","T","Neck","DS_BarbL3",{2.883,6.83,-4.515,-.1659,-.5981,-.7841,0,.7951,-.6065,.9861,-.1006,-.1319},0x5fe8ff,"N",{.39,.086,.39}},
{"dspine","DS_TipL4","T","Neck","DS_BarbL4",{3.389,5.867,-5.026,.0077,-.3502,-.9367,0,.9367,-.3502,1,.0027,.0072},0x5fe8ff,"N",{.39,.086,.39}},
{"dspine","DS_TipL5","T","Neck","DS_BarbL5",{3.496,4.807,-5.589,.1661,-.0574,-.9844,0,.9983,-.0582,.9861,.0097,.1658},0x5fe8ff,"N",{.39,.086,.39}},
{"dspine","DS_TipL6","T","Neck","DS_BarbL6",{3.191,3.774,-6.138,.3358,.2232,-.9151,0,.9715,.237,.9419,-.0796,.3263},0x5fe8ff,"N",{.39,.086,.39}},
{"dspine","DS_TipR1","T","Neck","DS_BarbR1",{-3.191,3.774,-6.138,.3358,-.2232,.9151,0,.9715,.237,-.9419,-.0796,.3263},0x5fe8ff,"N",{.39,.086,.39}},
{"dspine","DS_TipR2","T","Neck","DS_BarbR2",{-3.496,4.807,-5.589,.1661,.0574,.9844,0,.9983,-.0582,-.9861,.0097,.1658},0x5fe8ff,"N",{.39,.086,.39}},
{"dspine","DS_TipR3","T","Neck","DS_BarbR3",{-3.389,5.867,-5.026,.0077,.3502,.9367,0,.9367,-.3502,-1,.0027,.0072},0x5fe8ff,"N",{.39,.086,.39}},
{"dspine","DS_TipR4","T","Neck","DS_BarbR4",{-2.883,6.83,-4.515,-.1659,.5981,.7841,0,.7951,-.6065,-.9861,-.1006,-.1319},0x5fe8ff,"N",{.39,.086,.39}},
{"dspine","DS_TipR5","T","Neck","DS_BarbR5",{-2.04,7.585,-4.114,-.3982,.7355,.5481,0,.5975,-.8019,-.9173,-.3193,-.2379},0x5fe8ff,"N",{.39,.086,.39}},
{"dspine","DS_TipR6","T","Neck","DS_BarbR6",{-.961,8.045,-3.869,-.7621,.5947,.2561,0,.3955,-.9185,-.6475,-.6999,-.3014},0x5fe8ff,"N",{.39,.086,.39}},
-- v1.1 rows (Dilo Parts Rework, generated by tools/dilo_rework/rw_export.py + rw_conv.py; see the 1.1 note):
{"dblast","DBA_Base","C","Tail1",false,{0,2.17,3.8},0x7b8590,"M",{2.04,2.04,.221},2,1.02,1.02},
{"dblast","DBA_Blade0","B","Tail1","DBA_Rotor",{0,2.79,3.332,.8829,.4695,0,-.4695,.8829,0,0,0,1},0x8e9aa8,"M",{.102,.043,.527}},
{"dblast","DBA_Blade1","B","Tail1","DBA_Rotor",{.405,2.79,3.566,.4415,.2347,-.866,-.4695,.8829,0,.7647,.4066,.5},0x8e9aa8,"M",{.102,.043,.527}},
{"dblast","DBA_Blade2","B","Tail1","DBA_Rotor",{.405,2.79,4.034,-.4415,-.2347,-.866,-.4695,.8829,0,.7647,.4066,-.5},0x8e9aa8,"M",{.102,.043,.527}},
{"dblast","DBA_Blade3","B","Tail1","DBA_Rotor",{0,2.79,4.267,-.8829,-.4695,0,-.4695,.8829,0,0,0,-1},0x8e9aa8,"M",{.102,.043,.527}},
{"dblast","DBA_Blade4","B","Tail1","DBA_Rotor",{-.405,2.79,4.034,-.4415,-.2347,.866,-.4695,.8829,0,-.7647,-.4066,-.5},0x8e9aa8,"M",{.102,.043,.527}},
{"dblast","DBA_Blade5","B","Tail1","DBA_Rotor",{-.405,2.79,3.566,.4415,.2347,.866,-.4695,.8829,0,-.7647,-.4066,.5},0x8e9aa8,"M",{.102,.043,.527}},
{"dblast","DBA_Flange","T","Tail1",false,{0,2.272,3.8},0xc9d2dc,"M",{1.972,1.972,.129}},
{"dblast","DBA_FluidL","C","Tail1",false,{1.377,1.405,3.885},0x5cffbe,"N",{.459,1.275,.459},1,.23,.23},
{"dblast","DBA_FluidR","C","Tail1",false,{-1.377,1.405,3.885},0x5cffbe,"N",{.459,1.275,.459},1,.23,.23},
{"dblast","DBA_Gauge","C","Tail1",false,{0,2.493,2.908},0x8e9aa8,"M",{.34,.085,.34},1,.17,.17},
{"dblast","DBA_GaugeNeedle","B","Tail1",false,{0,2.527,2.857},0x5cffbe,"N",{.025,.128,.017}},
{"dblast","DBA_GlowBand","T","Tail1",false,{0,2.493,3.8},0x5cffbe,"N",{1.87,1.87,.097}},
{"dblast","DBA_Hinge0","C","Tail1",false,{.601,2.782,3.199,.7071,0,-.7071,0,1,0,.7071,0,.7071},0xc9d2dc,"M",{.68,.153,.153},0,.077,.077},
{"dblast","DBA_Hinge1","C","Tail1",false,{.601,2.782,4.401,-.7071,0,-.7071,0,1,0,.7071,0,-.7071},0xc9d2dc,"M",{.68,.153,.153},0,.077,.077},
{"dblast","DBA_Hinge2","C","Tail1",false,{-.601,2.782,4.401,-.7071,0,.7071,0,1,0,-.7071,0,-.7071},0xc9d2dc,"M",{.68,.153,.153},0,.077,.077},
{"dblast","DBA_Hinge3","C","Tail1",false,{-.601,2.782,3.199,.7071,0,.7071,0,1,0,-.7071,0,.7071},0xc9d2dc,"M",{.68,.153,.153},0,.077,.077},
{"dblast","DBA_HoseL","H","Tail1",false,{0,-6.622,3.503},0x1d2129,"S",{{1.377,1.49,3.078},{1.377,1.83,2.737},{.808,2.34,3.163},{.638,2.468,3.29}},.0765},
{"dblast","DBA_HoseR","H","Tail1",false,{0,-6.622,3.503},0x1d2129,"S",{{-1.377,1.49,3.078},{-1.377,1.83,2.737},{-.808,2.34,3.163},{-.638,2.468,3.29}},.0765},
{"dblast","DBA_Housing","C","Tail1",false,{0,2.493,3.8},0x3a4350,"M",{1.734,1.734,.527},2,.867,.867},
{"dblast","DBA_Hub","S","Tail1","DBA_Rotor",{0,2.833,3.8},0xc9d2dc,"M",{.42,.442,.442}},
{"dblast","DBA_HubGlow","C","Tail1","DBA_Rotor",{0,2.79,3.8},0x5cffbe,"N",{.629,.629,.081},2,.315,.315},
{"dblast","DBA_Louvre0","B","Tail1",false,{0,2.357,4.693},0x2b2f35,"M",{.595,.051,.068}},
{"dblast","DBA_Louvre1","B","Tail1",false,{0,2.493,4.693},0x2b2f35,"M",{.595,.051,.068}},
{"dblast","DBA_Louvre2","B","Tail1",false,{0,2.629,4.693},0x2b2f35,"M",{.595,.051,.068}},
{"dblast","DBA_Petal0","E","Tail1",false,{.601,2.782,3.199,.7071,-.332,-.6243,0,.8829,-.4695,.7071,.332,.6243}},
{"dblast","DBA_Petal1","E","Tail1",false,{.601,2.782,4.401,-.7071,-.332,-.6243,0,.8829,-.4695,.7071,-.332,-.6243}},
{"dblast","DBA_Petal2","E","Tail1",false,{-.601,2.782,4.401,-.7071,.332,.6243,0,.8829,-.4695,-.7071,-.332,-.6243}},
{"dblast","DBA_Petal3","E","Tail1",false,{-.601,2.782,3.199,.7071,.332,.6243,0,.8829,-.4695,-.7071,.332,.6243}},
{"dblast","DBA_PetalEdge0","B","Tail1","DBA_Petal0",{.216,3.879,3.584,.7071,-.332,-.6243,0,.8829,-.4695,.7071,.332,.6243},0x5cffbe,"N",{.765,.085,.136}},
{"dblast","DBA_PetalEdge1","B","Tail1","DBA_Petal1",{.216,3.879,4.016,-.7071,-.332,-.6243,0,.8829,-.4695,.7071,-.332,-.6243},0x5cffbe,"N",{.765,.085,.136}},
{"dblast","DBA_PetalEdge2","B","Tail1","DBA_Petal2",{-.216,3.879,4.016,-.7071,.332,.6243,0,.8829,-.4695,-.7071,-.332,-.6243},0x5cffbe,"N",{.765,.085,.136}},
{"dblast","DBA_PetalEdge3","B","Tail1","DBA_Petal3",{-.216,3.879,3.584,.7071,.332,.6243,0,.8829,-.4695,-.7071,.332,.6243},0x5cffbe,"N",{.765,.085,.136}},
{"dblast","DBA_PetalInner0","B","Tail1","DBA_Petal0",{.355,3.309,3.445,.7071,-.332,-.6243,0,.8829,-.4695,.7071,.332,.6243},0x5cffbe,"N",{.663,.978,.025}},
{"dblast","DBA_PetalInner1","B","Tail1","DBA_Petal1",{.355,3.309,4.155,-.7071,-.332,-.6243,0,.8829,-.4695,.7071,-.332,-.6243},0x5cffbe,"N",{.663,.977,.025}},
{"dblast","DBA_PetalInner2","B","Tail1","DBA_Petal2",{-.355,3.309,4.155,-.7071,.332,.6243,0,.8829,-.4695,-.7071,-.332,-.6243},0x5cffbe,"N",{.663,.978,.025}},
{"dblast","DBA_PetalInner3","B","Tail1","DBA_Petal3",{-.355,3.309,3.445,.7071,.332,.6243,0,.8829,-.4695,-.7071,.332,.6243},0x5cffbe,"N",{.663,.977,.025}},
{"dblast","DBA_PetalPlate0","B","Tail1","DBA_Petal0",{.403,3.345,3.397,.7071,-.332,-.6243,0,.8829,-.4695,.7071,.332,.6243},0x3a4350,"M",{.867,1.258,.111}},
{"dblast","DBA_PetalPlate1","B","Tail1","DBA_Petal1",{.403,3.345,4.203,-.7071,-.332,-.6243,0,.8829,-.4695,.7071,-.332,-.6243},0x3a4350,"M",{.867,1.258,.111}},
{"dblast","DBA_PetalPlate2","B","Tail1","DBA_Petal2",{-.403,3.345,4.203,-.7071,.332,.6243,0,.8829,-.4695,-.7071,-.332,-.6243},0x3a4350,"M",{.867,1.258,.11}},
{"dblast","DBA_PetalPlate3","B","Tail1","DBA_Petal3",{-.403,3.345,3.397,.7071,.332,.6243,0,.8829,-.4695,-.7071,.332,.6243},0x3a4350,"M",{.867,1.258,.11}},
{"dblast","DBA_PetalRib0","B","Tail1","DBA_Petal0",{.457,3.347,3.343,.7071,-.332,-.6243,0,.8829,-.4695,.7071,.332,.6243},0x7b8590,"M",{.153,1.105,.085}},
{"dblast","DBA_PetalRib1","B","Tail1","DBA_Petal1",{.457,3.347,4.257,-.7071,-.332,-.6243,0,.8829,-.4695,.7071,-.332,-.6243},0x7b8590,"M",{.153,1.105,.085}},
{"dblast","DBA_PetalRib2","B","Tail1","DBA_Petal2",{-.457,3.347,4.257,-.7071,.332,.6243,0,.8829,-.4695,-.7071,-.332,-.6243},0x7b8590,"M",{.153,1.105,.085}},
{"dblast","DBA_PetalRib3","B","Tail1","DBA_Petal3",{-.457,3.347,3.343,.7071,.332,.6243,0,.8829,-.4695,-.7071,.332,.6243},0x7b8590,"M",{.153,1.105,.085}},
{"dblast","DBA_Rim","T","Tail1",false,{0,2.765,3.8},0xc9d2dc,"M",{1.836,1.836,.162}},
{"dblast","DBA_Rotor","E","Tail1",false,{0,2.782,3.8}},
{"dblast","DBA_Saddle","B","Tail1",false,{0,1.932,3.8},0x3a4350,"M",{2.125,.289,2.295}},
{"dblast","DBA_StrapBoltL","B","Tail1",false,{1.36,1.617,3.8},0xc9d2dc,"M",{.068,.255,.255}},
{"dblast","DBA_StrapBoltR","B","Tail1",false,{-1.36,1.617,3.8},0xc9d2dc,"M",{.068,.255,.255}},
{"dblast","DBA_StrapL","B","Tail1",false,{1.275,1.277,3.8},0x2b2f35,"M",{.136,1.275,.595}},
{"dblast","DBA_StrapR","B","Tail1",false,{-1.275,1.277,3.8},0x2b2f35,"M",{.136,1.275,.595}},
{"dblast","DBA_TankCapL0","C","Tail1",false,{1.377,1.405,4.65},0x3a4350,"M",{.68,.153,.68},1,.34,.34},
{"dblast","DBA_TankCapL1","C","Tail1",false,{1.377,1.405,3.12},0x3a4350,"M",{.68,.153,.68},1,.34,.34},
{"dblast","DBA_TankCapR0","C","Tail1",false,{-1.377,1.405,4.65},0x3a4350,"M",{.68,.153,.68},1,.34,.34},
{"dblast","DBA_TankCapR1","C","Tail1",false,{-1.377,1.405,3.12},0x3a4350,"M",{.68,.153,.68},1,.34,.34},
{"dblast","DBA_TankHoopL0","C","Tail1",false,{1.377,1.405,4.182},0xc9d2dc,"M",{.714,.065,.714},1,.357,.357},
{"dblast","DBA_TankHoopL1","C","Tail1",false,{1.377,1.405,3.588},0xc9d2dc,"M",{.714,.065,.714},1,.357,.357},
{"dblast","DBA_TankHoopR0","C","Tail1",false,{-1.377,1.405,4.182},0xc9d2dc,"M",{.714,.065,.714},1,.357,.357},
{"dblast","DBA_TankHoopR1","C","Tail1",false,{-1.377,1.405,3.588},0xc9d2dc,"M",{.714,.065,.714},1,.357,.357},
{"dblast","DBA_TankL","C","Tail1",false,{1.377,1.405,3.885},0xc8fff0,"G",{.612,1.445,.612},1,.306,.306},
{"dblast","DBA_TankR","C","Tail1",false,{-1.377,1.405,3.885},0xc8fff0,"G",{.612,1.445,.612},1,.306,.306},
{"dblast","DBA_Throat","C","Tail1",false,{0,2.731,3.8},0x0d1118,"S",{1.462,1.462,.034},2,.731,.731},
{"dnova","NA_Base","C","Torso",false,{0,2.47,1.25},0x7b8590,"M",{2.36,2.36,.32},2,1.18,1.18},
{"dnova","NA_BaseBolt0","S","Torso",false,{.375,2.65,.345,0,-1,0,0,0,-1,1,0,0},0x8e9aa8,"M",{.104,.12,.07}},
{"dnova","NA_BaseBolt1","S","Torso",false,{.905,2.65,.875,0,-1,0,0,0,-1,1,0,0},0x8e9aa8,"M",{.104,.12,.07}},
{"dnova","NA_BaseBolt2","S","Torso",false,{.905,2.65,1.625,0,-1,0,0,0,-1,1,0,0},0x8e9aa8,"M",{.104,.12,.07}},
{"dnova","NA_BaseBolt3","S","Torso",false,{.375,2.65,2.155,0,-1,0,0,0,-1,1,0,0},0x8e9aa8,"M",{.104,.12,.07}},
{"dnova","NA_BaseBolt4","S","Torso",false,{-.375,2.65,2.155,0,-1,0,0,0,-1,1,0,0},0x8e9aa8,"M",{.104,.12,.07}},
{"dnova","NA_BaseBolt5","S","Torso",false,{-.905,2.65,1.625,0,-1,0,0,0,-1,1,0,0},0x8e9aa8,"M",{.104,.12,.07}},
{"dnova","NA_BaseBolt6","S","Torso",false,{-.905,2.65,.875,0,-1,0,0,0,-1,1,0,0},0x8e9aa8,"M",{.104,.12,.07}},
{"dnova","NA_BaseBolt7","S","Torso",false,{-.375,2.65,.345,0,-1,0,0,0,-1,1,0,0},0x8e9aa8,"M",{.104,.12,.07}},
{"dnova","NA_BaseGlow","T","Torso",false,{0,2.65,1.25},0x5fe8ff,"N",{2.22,2.22,.095}},
{"dnova","NA_Cap","C","Torso","NA_Lift",{0,4.52,1.25},0x7b8590,"M",{1.72,1.72,.44},2,.86,.5},
{"dnova","NA_CapBand","T","Torso","NA_Lift",{0,4.36,1.25},0x2b2f35,"M",{1.82,1.82,.095}},
{"dnova","NA_Collar","T","Torso","NA_Lift",{0,3.765,1.25},0x5fe8ff,"N",{1.98,1.98,.171}},
{"dnova","NA_Core","C","Torso","NA_Lift",{0,3.765,1.25},0x2b2f35,"M",{1.76,1.76,.26},2,.88,.88},
{"dnova","NA_D1Barb0","E","Torso","NA_Deck1",{0,3.43,-.25}},
{"dnova","NA_D1Barb1","E","Torso","NA_Deck1",{.75,3.43,-.049,.866,0,-.5,0,1,0,.5,0,.866}},
{"dnova","NA_D1Barb10","E","Torso","NA_Deck1",{-1.299,3.43,.5,.5,0,.866,0,1,0,-.866,0,.5}},
{"dnova","NA_D1Barb11","E","Torso","NA_Deck1",{-.75,3.43,-.049,.866,0,.5,0,1,0,-.5,0,.866}},
{"dnova","NA_D1Barb2","E","Torso","NA_Deck1",{1.299,3.43,.5,.5,0,-.866,0,1,0,.866,0,.5}},
{"dnova","NA_D1Barb3","E","Torso","NA_Deck1",{1.5,3.43,1.25,0,0,-1,0,1,0,1,0,0}},
{"dnova","NA_D1Barb4","E","Torso","NA_Deck1",{1.299,3.43,2,-.5,0,-.866,0,1,0,.866,0,-.5}},
{"dnova","NA_D1Barb5","E","Torso","NA_Deck1",{.75,3.43,2.549,-.866,0,-.5,0,1,0,.5,0,-.866}},
{"dnova","NA_D1Barb6","E","Torso","NA_Deck1",{0,3.43,2.75,-1,0,0,0,1,0,0,0,-1}},
{"dnova","NA_D1Barb7","E","Torso","NA_Deck1",{-.75,3.43,2.549,-.866,0,.5,0,1,0,-.5,0,-.866}},
{"dnova","NA_D1Barb8","E","Torso","NA_Deck1",{-1.299,3.43,2,-.5,0,.866,0,1,0,-.866,0,-.5}},
{"dnova","NA_D1Barb9","E","Torso","NA_Deck1",{-1.5,3.43,1.25,0,0,1,0,1,0,-1,0,0}},
{"dnova","NA_D1Body","C","Torso","NA_Deck1",{0,3.43,1.25},0x3a4350,"M",{2.44,2.44,.44},2,1.22,1.22},
{"dnova","NA_D1Rim","T","Torso","NA_Deck1",{0,3.65,1.25},0xc9d2dc,"M",{2.52,2.52,.114}},
{"dnova","NA_D1RimLo","T","Torso","NA_Deck1",{0,3.21,1.25},0xc9d2dc,"M",{2.52,2.52,.114}},
{"dnova","NA_D1Slv0","C","Torso","NA_Deck1",{0,3.43,-.07},0x2b2f35,"M",{.34,.42,.34},1,.17,.17},
{"dnova","NA_D1Slv1","C","Torso","NA_Deck1",{.66,3.43,.107,.866,0,-.5,0,1,0,.5,0,.866},0x2b2f35,"M",{.34,.42,.34},1,.17,.17},
{"dnova","NA_D1Slv10","C","Torso","NA_Deck1",{-1.143,3.43,.59,.5,0,.866,0,1,0,-.866,0,.5},0x2b2f35,"M",{.34,.42,.34},1,.17,.17},
{"dnova","NA_D1Slv11","C","Torso","NA_Deck1",{-.66,3.43,.107,.866,0,.5,0,1,0,-.5,0,.866},0x2b2f35,"M",{.34,.42,.34},1,.17,.17},
{"dnova","NA_D1Slv2","C","Torso","NA_Deck1",{1.143,3.43,.59,.5,0,-.866,0,1,0,.866,0,.5},0x2b2f35,"M",{.34,.42,.34},1,.17,.17},
{"dnova","NA_D1Slv3","C","Torso","NA_Deck1",{1.32,3.43,1.25,0,0,-1,0,1,0,1,0,0},0x2b2f35,"M",{.34,.42,.34},1,.17,.17},
{"dnova","NA_D1Slv4","C","Torso","NA_Deck1",{1.143,3.43,1.91,-.5,0,-.866,0,1,0,.866,0,-.5},0x2b2f35,"M",{.34,.42,.34},1,.17,.17},
{"dnova","NA_D1Slv5","C","Torso","NA_Deck1",{.66,3.43,2.393,-.866,0,-.5,0,1,0,.5,0,-.866},0x2b2f35,"M",{.34,.42,.34},1,.17,.17},
{"dnova","NA_D1Slv6","C","Torso","NA_Deck1",{0,3.43,2.57,-1,0,0,0,1,0,0,0,-1},0x2b2f35,"M",{.34,.42,.34},1,.17,.17},
{"dnova","NA_D1Slv7","C","Torso","NA_Deck1",{-.66,3.43,2.393,-.866,0,.5,0,1,0,-.5,0,-.866},0x2b2f35,"M",{.34,.42,.34},1,.17,.17},
{"dnova","NA_D1Slv8","C","Torso","NA_Deck1",{-1.143,3.43,1.91,-.5,0,.866,0,1,0,-.866,0,-.5},0x2b2f35,"M",{.34,.42,.34},1,.17,.17},
{"dnova","NA_D1Slv9","C","Torso","NA_Deck1",{-1.32,3.43,1.25,0,0,1,0,1,0,-1,0,0},0x2b2f35,"M",{.34,.42,.34},1,.17,.17},
{"dnova","NA_D1Spk0","C","Torso","NA_D1Barb0",{0,3.43,-.73},0xc9d2dc,"M",{.26,1,.26},1,.13,0},
{"dnova","NA_D1Spk1","C","Torso","NA_D1Barb1",{.99,3.43,-.465,.866,0,-.5,0,1,0,.5,0,.866},0xc9d2dc,"M",{.26,1,.26},1,.13,0},
{"dnova","NA_D1Spk10","C","Torso","NA_D1Barb10",{-1.715,3.43,.26,.5,0,.866,0,1,0,-.866,0,.5},0xc9d2dc,"M",{.26,1,.26},1,.13,0},
{"dnova","NA_D1Spk11","C","Torso","NA_D1Barb11",{-.99,3.43,-.465,.866,0,.5,0,1,0,-.5,0,.866},0xc9d2dc,"M",{.26,1,.26},1,.13,0},
{"dnova","NA_D1Spk2","C","Torso","NA_D1Barb2",{1.715,3.43,.26,.5,0,-.866,0,1,0,.866,0,.5},0xc9d2dc,"M",{.26,1,.26},1,.13,0},
{"dnova","NA_D1Spk3","C","Torso","NA_D1Barb3",{1.98,3.43,1.25,0,0,-1,0,1,0,1,0,0},0xc9d2dc,"M",{.26,1,.26},1,.13,0},
{"dnova","NA_D1Spk4","C","Torso","NA_D1Barb4",{1.715,3.43,2.24,-.5,0,-.866,0,1,0,.866,0,-.5},0xc9d2dc,"M",{.26,1,.26},1,.13,0},
{"dnova","NA_D1Spk5","C","Torso","NA_D1Barb5",{.99,3.43,2.965,-.866,0,-.5,0,1,0,.5,0,-.866},0xc9d2dc,"M",{.26,1,.26},1,.13,0},
{"dnova","NA_D1Spk6","C","Torso","NA_D1Barb6",{0,3.43,3.23,-1,0,0,0,1,0,0,0,-1},0xc9d2dc,"M",{.26,1,.26},1,.13,0},
{"dnova","NA_D1Spk7","C","Torso","NA_D1Barb7",{-.99,3.43,2.965,-.866,0,.5,0,1,0,-.5,0,-.866},0xc9d2dc,"M",{.26,1,.26},1,.13,0},
{"dnova","NA_D1Spk8","C","Torso","NA_D1Barb8",{-1.715,3.43,2.24,-.5,0,.866,0,1,0,-.866,0,-.5},0xc9d2dc,"M",{.26,1,.26},1,.13,0},
{"dnova","NA_D1Spk9","C","Torso","NA_D1Barb9",{-1.98,3.43,1.25,0,0,1,0,1,0,-1,0,0},0xc9d2dc,"M",{.26,1,.26},1,.13,0},
{"dnova","NA_D1Tip0","C","Torso","NA_D1Barb0",{0,3.43,-.27},0x5fe8ff,"N",{.4,.057,.4},1,.2,.2},
{"dnova","NA_D1Tip1","C","Torso","NA_D1Barb1",{.76,3.43,-.066,.866,0,-.5,0,1,0,.5,0,.866},0x5fe8ff,"N",{.4,.057,.4},1,.2,.2},
{"dnova","NA_D1Tip10","C","Torso","NA_D1Barb10",{-1.316,3.43,.49,.5,0,.866,0,1,0,-.866,0,.5},0x5fe8ff,"N",{.4,.057,.4},1,.2,.2},
{"dnova","NA_D1Tip11","C","Torso","NA_D1Barb11",{-.76,3.43,-.066,.866,0,.5,0,1,0,-.5,0,.866},0x5fe8ff,"N",{.4,.057,.4},1,.2,.2},
{"dnova","NA_D1Tip2","C","Torso","NA_D1Barb2",{1.316,3.43,.49,.5,0,-.866,0,1,0,.866,0,.5},0x5fe8ff,"N",{.4,.057,.4},1,.2,.2},
{"dnova","NA_D1Tip3","C","Torso","NA_D1Barb3",{1.52,3.43,1.25,0,0,-1,0,1,0,1,0,0},0x5fe8ff,"N",{.4,.057,.4},1,.2,.2},
{"dnova","NA_D1Tip4","C","Torso","NA_D1Barb4",{1.316,3.43,2.01,-.5,0,-.866,0,1,0,.866,0,-.5},0x5fe8ff,"N",{.4,.057,.4},1,.2,.2},
{"dnova","NA_D1Tip5","C","Torso","NA_D1Barb5",{.76,3.43,2.566,-.866,0,-.5,0,1,0,.5,0,-.866},0x5fe8ff,"N",{.4,.057,.4},1,.2,.2},
{"dnova","NA_D1Tip6","C","Torso","NA_D1Barb6",{0,3.43,2.77,-1,0,0,0,1,0,0,0,-1},0x5fe8ff,"N",{.4,.057,.4},1,.2,.2},
{"dnova","NA_D1Tip7","C","Torso","NA_D1Barb7",{-.76,3.43,2.566,-.866,0,.5,0,1,0,-.5,0,-.866},0x5fe8ff,"N",{.4,.057,.4},1,.2,.2},
{"dnova","NA_D1Tip8","C","Torso","NA_D1Barb8",{-1.316,3.43,2.01,-.5,0,.866,0,1,0,-.866,0,-.5},0x5fe8ff,"N",{.4,.057,.4},1,.2,.2},
{"dnova","NA_D1Tip9","C","Torso","NA_D1Barb9",{-1.52,3.43,1.25,0,0,1,0,1,0,-1,0,0},0x5fe8ff,"N",{.4,.057,.4},1,.2,.2},
{"dnova","NA_D2Barb0","E","Torso","NA_Deck2",{.336,4.1,-.006,.9659,0,-.2588,0,1,0,.2588,0,.9659}},
{"dnova","NA_D2Barb1","E","Torso","NA_Deck2",{.919,4.1,.331,.7071,0,-.7071,0,1,0,.7071,0,.7071}},
{"dnova","NA_D2Barb10","E","Torso","NA_Deck2",{-.919,4.1,.331,.7071,0,.7071,0,1,0,-.7071,0,.7071}},
{"dnova","NA_D2Barb11","E","Torso","NA_Deck2",{-.336,4.1,-.006,.9659,0,.2588,0,1,0,-.2588,0,.9659}},
{"dnova","NA_D2Barb2","E","Torso","NA_Deck2",{1.256,4.1,.914,.2588,0,-.9659,0,1,0,.9659,0,.2588}},
{"dnova","NA_D2Barb3","E","Torso","NA_Deck2",{1.256,4.1,1.586,-.2588,0,-.9659,0,1,0,.9659,0,-.2588}},
{"dnova","NA_D2Barb4","E","Torso","NA_Deck2",{.919,4.1,2.169,-.7071,0,-.7071,0,1,0,.7071,0,-.7071}},
{"dnova","NA_D2Barb5","E","Torso","NA_Deck2",{.336,4.1,2.506,-.9659,0,-.2588,0,1,0,.2588,0,-.9659}},
{"dnova","NA_D2Barb6","E","Torso","NA_Deck2",{-.336,4.1,2.506,-.9659,0,.2588,0,1,0,-.2588,0,-.9659}},
{"dnova","NA_D2Barb7","E","Torso","NA_Deck2",{-.919,4.1,2.169,-.7071,0,.7071,0,1,0,-.7071,0,-.7071}},
{"dnova","NA_D2Barb8","E","Torso","NA_Deck2",{-1.256,4.1,1.586,-.2588,0,.9659,0,1,0,-.9659,0,-.2588}},
{"dnova","NA_D2Barb9","E","Torso","NA_Deck2",{-1.256,4.1,.914,.2588,0,.9659,0,1,0,-.9659,0,.2588}},
{"dnova","NA_D2Body","C","Torso","NA_Deck2",{0,4.1,1.25},0x3a4350,"M",{2.08,2.08,.4},2,1.04,1.04},
{"dnova","NA_D2Rim","T","Torso","NA_Deck2",{0,4.3,1.25},0xc9d2dc,"M",{2.15,2.15,.105}},
{"dnova","NA_D2Slv0","C","Torso","NA_Deck2",{.295,4.1,.149,.9659,0,-.2588,0,1,0,.2588,0,.9659},0x2b2f35,"M",{.3,.38,.3},1,.15,.15},
{"dnova","NA_D2Slv1","C","Torso","NA_Deck2",{.806,4.1,.444,.7071,0,-.7071,0,1,0,.7071,0,.7071},0x2b2f35,"M",{.3,.38,.3},1,.15,.15},
{"dnova","NA_D2Slv10","C","Torso","NA_Deck2",{-.806,4.1,.444,.7071,0,.7071,0,1,0,-.7071,0,.7071},0x2b2f35,"M",{.3,.38,.3},1,.15,.15},
{"dnova","NA_D2Slv11","C","Torso","NA_Deck2",{-.295,4.1,.149,.9659,0,.2588,0,1,0,-.2588,0,.9659},0x2b2f35,"M",{.3,.38,.3},1,.15,.15},
{"dnova","NA_D2Slv2","C","Torso","NA_Deck2",{1.101,4.1,.955,.2588,0,-.9659,0,1,0,.9659,0,.2588},0x2b2f35,"M",{.3,.38,.3},1,.15,.15},
{"dnova","NA_D2Slv3","C","Torso","NA_Deck2",{1.101,4.1,1.545,-.2588,0,-.9659,0,1,0,.9659,0,-.2588},0x2b2f35,"M",{.3,.38,.3},1,.15,.15},
{"dnova","NA_D2Slv4","C","Torso","NA_Deck2",{.806,4.1,2.056,-.7071,0,-.7071,0,1,0,.7071,0,-.7071},0x2b2f35,"M",{.3,.38,.3},1,.15,.15},
{"dnova","NA_D2Slv5","C","Torso","NA_Deck2",{.295,4.1,2.351,-.9659,0,-.2588,0,1,0,.2588,0,-.9659},0x2b2f35,"M",{.3,.38,.3},1,.15,.15},
{"dnova","NA_D2Slv6","C","Torso","NA_Deck2",{-.295,4.1,2.351,-.9659,0,.2588,0,1,0,-.2588,0,-.9659},0x2b2f35,"M",{.3,.38,.3},1,.15,.15},
{"dnova","NA_D2Slv7","C","Torso","NA_Deck2",{-.806,4.1,2.056,-.7071,0,.7071,0,1,0,-.7071,0,-.7071},0x2b2f35,"M",{.3,.38,.3},1,.15,.15},
{"dnova","NA_D2Slv8","C","Torso","NA_Deck2",{-1.101,4.1,1.545,-.2588,0,.9659,0,1,0,-.9659,0,-.2588},0x2b2f35,"M",{.3,.38,.3},1,.15,.15},
{"dnova","NA_D2Slv9","C","Torso","NA_Deck2",{-1.101,4.1,.955,.2588,0,.9659,0,1,0,-.9659,0,.2588},0x2b2f35,"M",{.3,.38,.3},1,.15,.15},
{"dnova","NA_D2Spk0","C","Torso","NA_D2Barb0",{.445,4.1,-.411,.9659,0,-.2588,0,1,0,.2588,0,.9659},0xc9d2dc,"M",{.23,.86,.23},1,.115,0},
{"dnova","NA_D2Spk1","C","Torso","NA_D2Barb1",{1.216,4.1,.034,.7071,0,-.7071,0,1,0,.7071,0,.7071},0xc9d2dc,"M",{.23,.86,.23},1,.115,0},
{"dnova","NA_D2Spk10","C","Torso","NA_D2Barb10",{-1.216,4.1,.034,.7071,0,.7071,0,1,0,-.7071,0,.7071},0xc9d2dc,"M",{.23,.86,.23},1,.115,0},
{"dnova","NA_D2Spk11","C","Torso","NA_D2Barb11",{-.445,4.1,-.411,.9659,0,.2588,0,1,0,-.2588,0,.9659},0xc9d2dc,"M",{.23,.86,.23},1,.115,0},
{"dnova","NA_D2Spk2","C","Torso","NA_D2Barb2",{1.661,4.1,.805,.2588,0,-.9659,0,1,0,.9659,0,.2588},0xc9d2dc,"M",{.23,.86,.23},1,.115,0},
{"dnova","NA_D2Spk3","C","Torso","NA_D2Barb3",{1.661,4.1,1.695,-.2588,0,-.9659,0,1,0,.9659,0,-.2588},0xc9d2dc,"M",{.23,.86,.23},1,.115,0},
{"dnova","NA_D2Spk4","C","Torso","NA_D2Barb4",{1.216,4.1,2.466,-.7071,0,-.7071,0,1,0,.7071,0,-.7071},0xc9d2dc,"M",{.23,.86,.23},1,.115,0},
{"dnova","NA_D2Spk5","C","Torso","NA_D2Barb5",{.445,4.1,2.911,-.9659,0,-.2588,0,1,0,.2588,0,-.9659},0xc9d2dc,"M",{.23,.86,.23},1,.115,0},
{"dnova","NA_D2Spk6","C","Torso","NA_D2Barb6",{-.445,4.1,2.911,-.9659,0,.2588,0,1,0,-.2588,0,-.9659},0xc9d2dc,"M",{.23,.86,.23},1,.115,0},
{"dnova","NA_D2Spk7","C","Torso","NA_D2Barb7",{-1.216,4.1,2.466,-.7071,0,.7071,0,1,0,-.7071,0,-.7071},0xc9d2dc,"M",{.23,.86,.23},1,.115,0},
{"dnova","NA_D2Spk8","C","Torso","NA_D2Barb8",{-1.661,4.1,1.695,-.2588,0,.9659,0,1,0,-.9659,0,-.2588},0xc9d2dc,"M",{.23,.86,.23},1,.115,0},
{"dnova","NA_D2Spk9","C","Torso","NA_D2Barb9",{-1.661,4.1,.805,.2588,0,.9659,0,1,0,-.9659,0,.2588},0xc9d2dc,"M",{.23,.86,.23},1,.115,0},
{"dnova","NA_D2Tip0","C","Torso","NA_D2Barb0",{.342,4.1,-.025,.9659,0,-.2588,0,1,0,.2588,0,.9659},0x5fe8ff,"N",{.356,.053,.356},1,.178,.178},
{"dnova","NA_D2Tip1","C","Torso","NA_D2Barb1",{.933,4.1,.317,.7071,0,-.7071,0,1,0,.7071,0,.7071},0x5fe8ff,"N",{.356,.053,.356},1,.178,.178},
{"dnova","NA_D2Tip10","C","Torso","NA_D2Barb10",{-.933,4.1,.317,.7071,0,.7071,0,1,0,-.7071,0,.7071},0x5fe8ff,"N",{.356,.053,.356},1,.178,.178},
{"dnova","NA_D2Tip11","C","Torso","NA_D2Barb11",{-.342,4.1,-.025,.9659,0,.2588,0,1,0,-.2588,0,.9659},0x5fe8ff,"N",{.356,.053,.356},1,.178,.178},
{"dnova","NA_D2Tip2","C","Torso","NA_D2Barb2",{1.275,4.1,.908,.2588,0,-.9659,0,1,0,.9659,0,.2588},0x5fe8ff,"N",{.356,.053,.356},1,.178,.178},
{"dnova","NA_D2Tip3","C","Torso","NA_D2Barb3",{1.275,4.1,1.592,-.2588,0,-.9659,0,1,0,.9659,0,-.2588},0x5fe8ff,"N",{.356,.053,.356},1,.178,.178},
{"dnova","NA_D2Tip4","C","Torso","NA_D2Barb4",{.933,4.1,2.183,-.7071,0,-.7071,0,1,0,.7071,0,-.7071},0x5fe8ff,"N",{.356,.053,.356},1,.178,.178},
{"dnova","NA_D2Tip5","C","Torso","NA_D2Barb5",{.342,4.1,2.525,-.9659,0,-.2588,0,1,0,.2588,0,-.9659},0x5fe8ff,"N",{.356,.053,.356},1,.178,.178},
{"dnova","NA_D2Tip6","C","Torso","NA_D2Barb6",{-.342,4.1,2.525,-.9659,0,.2588,0,1,0,-.2588,0,-.9659},0x5fe8ff,"N",{.356,.053,.356},1,.178,.178},
{"dnova","NA_D2Tip7","C","Torso","NA_D2Barb7",{-.933,4.1,2.183,-.7071,0,.7071,0,1,0,-.7071,0,-.7071},0x5fe8ff,"N",{.356,.053,.356},1,.178,.178},
{"dnova","NA_D2Tip8","C","Torso","NA_D2Barb8",{-1.275,4.1,1.592,-.2588,0,.9659,0,1,0,-.9659,0,-.2588},0x5fe8ff,"N",{.356,.053,.356},1,.178,.178},
{"dnova","NA_D2Tip9","C","Torso","NA_D2Barb9",{-1.275,4.1,.908,.2588,0,.9659,0,1,0,-.9659,0,.2588},0x5fe8ff,"N",{.356,.053,.356},1,.178,.178},
{"dnova","NA_Deck1","E","Torso","NA_Lift",{0,3.43,1.25}},
{"dnova","NA_Deck2","E","Torso","NA_Lift",{0,4.1,1.25}},
{"dnova","NA_FeedL","H","Torso",false,{0,-7.994,1.8},0x1d2129,"S",{{1.62,2.42,1.75},{1.25,2.8,2.15},{.82,2.6,1.87}},.085},
{"dnova","NA_FeedR","H","Torso",false,{0,-7.994,1.8},0x1d2129,"S",{{-1.62,2.42,1.75},{-1.25,2.8,2.15},{-.82,2.6,1.87}},.085},
{"dnova","NA_Fin0","B","Torso","NA_Lift",{.476,4.72,.975,.5,0,-.866,0,1,0,.866,0,.5},0x3a4350,"M",{.09,.34,.5}},
{"dnova","NA_Fin1","B","Torso","NA_Lift",{0,4.72,1.8,-1,0,0,0,1,0,0,0,-1},0x3a4350,"M",{.09,.34,.5}},
{"dnova","NA_Fin2","B","Torso","NA_Lift",{-.476,4.72,.975,.5,0,.866,0,1,0,-.866,0,.5},0x3a4350,"M",{.09,.34,.5}},
{"dnova","NA_HopCapL","B","Torso",false,{1.62,2.4,1.45},0x2b2f35,"M",{.46,.1,1.06}},
{"dnova","NA_HopCapR","B","Torso",false,{-1.62,2.4,1.45},0x2b2f35,"M",{.46,.1,1.06}},
{"dnova","NA_HopWinL","B","Torso",false,{1.84,2.05,1.45},0x5fe8ff,"N",{.03,.16,.66}},
{"dnova","NA_HopWinR","B","Torso",false,{-1.84,2.05,1.45},0x5fe8ff,"N",{.03,.16,.66}},
{"dnova","NA_HopperL","B","Torso",false,{1.62,2,1.45},0x7b8590,"M",{.42,.7,1}},
{"dnova","NA_HopperR","B","Torso",false,{-1.62,2,1.45},0x7b8590,"M",{.42,.7,1}},
{"dnova","NA_Lamp","S","Torso","NA_Lift",{0,4.92,1.25},0x5fe8ff,"N",{.457,.48,.48}},
{"dnova","NA_LampBase","C","Torso","NA_Lift",{0,4.8,1.25},0x2b2f35,"M",{.64,.64,.14},2,.32,.32},
{"dnova","NA_Lift","E","Torso",false,{0,2.65,1.25}},
{"dnova","NA_Ram","C","Torso","NA_Lift",{0,2.8,1.25},0xc9d2dc,"M",{.68,.68,1},2,.34,.34},
{"dnova","NA_RamSeal","T","Torso","NA_Lift",{0,3.12,1.25},0x2b2f35,"M",{.9,.9,.095}},
{"dnova","NA_SadBoltL0","S","Torso",false,{1.08,2.35,2.3,0,-1,0,0,0,-1,1,0,0},0x8e9aa8,"M",{.104,.12,.07}},
{"dnova","NA_SadBoltL1","S","Torso",false,{1.08,2.35,1.6,0,-1,0,0,0,-1,1,0,0},0x8e9aa8,"M",{.104,.12,.07}},
{"dnova","NA_SadBoltL2","S","Torso",false,{1.08,2.35,.9,0,-1,0,0,0,-1,1,0,0},0x8e9aa8,"M",{.104,.12,.07}},
{"dnova","NA_SadBoltL3","S","Torso",false,{1.08,2.35,.2,0,-1,0,0,0,-1,1,0,0},0x8e9aa8,"M",{.104,.12,.07}},
{"dnova","NA_SadBoltR0","S","Torso",false,{-1.08,2.35,2.3,0,-1,0,0,0,-1,1,0,0},0x8e9aa8,"M",{.104,.12,.07}},
{"dnova","NA_SadBoltR1","S","Torso",false,{-1.08,2.35,1.6,0,-1,0,0,0,-1,1,0,0},0x8e9aa8,"M",{.104,.12,.07}},
{"dnova","NA_SadBoltR2","S","Torso",false,{-1.08,2.35,.9,0,-1,0,0,0,-1,1,0,0},0x8e9aa8,"M",{.104,.12,.07}},
{"dnova","NA_SadBoltR3","S","Torso",false,{-1.08,2.35,.2,0,-1,0,0,0,-1,1,0,0},0x8e9aa8,"M",{.104,.12,.07}},
{"dnova","NA_Saddle","B","Torso",false,{0,2.17,1.25},0x3a4350,"M",{2.5,.3,3}},
{"dnova","NA_SaddleB","B","Torso",false,{0,2.21,2.7},0x2b2f35,"M",{2.62,.36,.22}},
{"dnova","NA_SaddleF","B","Torso",false,{0,2.21,-.2},0x2b2f35,"M",{2.62,.36,.22}},
{"dnova","NA_Sleeve","C","Torso",false,{0,2.85,1.25},0x2b2f35,"M",{1.12,1.12,.5},2,.56,.56},
{"dnova","NA_StrapBoltL0","S","Torso",false,{1.59,1.8,2.1,0,0,-1,0,1,0,1,0,0},0x8e9aa8,"M",{.13,.15,.07}},
{"dnova","NA_StrapBoltL0b","S","Torso",false,{1.59,1.1,2.1,0,0,-1,0,1,0,1,0,0},0x8e9aa8,"M",{.13,.15,.07}},
{"dnova","NA_StrapBoltL1","S","Torso",false,{1.59,1.8,.4,0,0,-1,0,1,0,1,0,0},0x8e9aa8,"M",{.13,.15,.07}},
{"dnova","NA_StrapBoltL1b","S","Torso",false,{1.59,1.1,.4,0,0,-1,0,1,0,1,0,0},0x8e9aa8,"M",{.13,.15,.07}},
{"dnova","NA_StrapBoltR0","S","Torso",false,{-1.59,1.8,2.1,0,0,1,0,1,0,-1,0,0},0x8e9aa8,"M",{.13,.15,.07}},
{"dnova","NA_StrapBoltR0b","S","Torso",false,{-1.59,1.1,2.1,0,0,1,0,1,0,-1,0,0},0x8e9aa8,"M",{.13,.15,.07}},
{"dnova","NA_StrapBoltR1","S","Torso",false,{-1.59,1.8,.4,0,0,1,0,1,0,-1,0,0},0x8e9aa8,"M",{.13,.15,.07}},
{"dnova","NA_StrapBoltR1b","S","Torso",false,{-1.59,1.1,.4,0,0,1,0,1,0,-1,0,0},0x8e9aa8,"M",{.13,.15,.07}},
{"dnova","NA_StrapL0","B","Torso",false,{1.5,1.5,2.1},0x2b2f35,"M",{.14,1.45,.42}},
{"dnova","NA_StrapL1","B","Torso",false,{1.5,1.5,.4},0x2b2f35,"M",{.14,1.45,.42}},
{"dnova","NA_StrapR0","B","Torso",false,{-1.5,1.5,2.1},0x2b2f35,"M",{.14,1.45,.42}},
{"dnova","NA_StrapR1","B","Torso",false,{-1.5,1.5,.4},0x2b2f35,"M",{.14,1.45,.42}},
{"dwake","WA_BandL0","T","Torso","WA_GimbalL",{2.78,2.05,-.37},0xc9d2dc,"M",{1.862,.173,1.862}},
{"dwake","WA_BandL1","T","Torso","WA_GimbalL",{2.78,2.05,.75},0x8cff1a,"N",{1.904,.213,1.904}},
{"dwake","WA_BandL2","T","Torso","WA_GimbalL",{2.78,2.05,1.87},0xc9d2dc,"M",{1.862,.173,1.862}},
{"dwake","WA_BandR0","T","Torso","WA_GimbalR",{-2.78,2.05,-.37},0xc9d2dc,"M",{1.862,.173,1.862}},
{"dwake","WA_BandR1","T","Torso","WA_GimbalR",{-2.78,2.05,.75},0x8cff1a,"N",{1.904,.213,1.904}},
{"dwake","WA_BandR2","T","Torso","WA_GimbalR",{-2.78,2.05,1.87},0xc9d2dc,"M",{1.862,.173,1.862}},
{"dwake","WA_BellL","C","Torso","WA_GimbalL",{2.78,2.05,2.64},0x3a4350,"M",{1.848,1.26,1.848},1,.924,.728},
{"dwake","WA_BellR","C","Torso","WA_GimbalR",{-2.78,2.05,2.64},0x3a4350,"M",{1.848,1.26,1.848},1,.924,.728},
{"dwake","WA_BladeL0","B","Torso","WA_FanL",{2.78,2.498,-1.49,.8829,0,.4695,0,1,0,-.4695,0,.8829},0x7b8590,"M",{.224,.588,.03}},
{"dwake","WA_BladeL1","B","Torso","WA_FanL",{3.206,2.188,-1.49,.2728,.9511,.1451,-.8397,.309,-.4465,-.4695,0,.8829},0x7b8590,"M",{.224,.588,.03}},
{"dwake","WA_BladeL2","B","Torso","WA_FanL",{3.043,1.688,-1.49,-.7143,.5878,-.3798,-.519,-.809,-.2759,-.4695,0,.8829},0x7b8590,"M",{.224,.588,.03}},
{"dwake","WA_BladeL3","B","Torso","WA_FanL",{2.517,1.688,-1.49,-.7143,-.5878,-.3798,.519,-.809,.2759,-.4695,0,.8829},0x7b8590,"M",{.224,.588,.03}},
{"dwake","WA_BladeL4","B","Torso","WA_FanL",{2.354,2.188,-1.49,.2728,-.9511,.1451,.8397,.309,.4465,-.4695,0,.8829},0x7b8590,"M",{.224,.588,.03}},
{"dwake","WA_BladeR0","B","Torso","WA_FanR",{-2.78,2.498,-1.49,.8829,0,.4695,0,1,0,-.4695,0,.8829},0x7b8590,"M",{.224,.588,.03}},
{"dwake","WA_BladeR1","B","Torso","WA_FanR",{-2.354,2.188,-1.49,.2728,.9511,.1451,-.8397,.309,-.4465,-.4695,0,.8829},0x7b8590,"M",{.224,.588,.03}},
{"dwake","WA_BladeR2","B","Torso","WA_FanR",{-2.517,1.688,-1.49,-.7143,.5878,-.3798,-.519,-.809,-.2759,-.4695,0,.8829},0x7b8590,"M",{.224,.588,.03}},
{"dwake","WA_BladeR3","B","Torso","WA_FanR",{-3.043,1.688,-1.49,-.7143,-.5878,-.3798,.519,-.809,.2759,-.4695,0,.8829},0x7b8590,"M",{.224,.588,.03}},
{"dwake","WA_BladeR4","B","Torso","WA_FanR",{-3.206,2.188,-1.49,.2728,-.9511,.1451,.8397,.309,.4465,-.4695,0,.8829},0x7b8590,"M",{.224,.588,.03}},
{"dwake","WA_BodyL","C","Torso","WA_GimbalL",{2.78,2.05,.75},0x7b8590,"M",{1.596,2.66,1.596},1,.798,.798},
{"dwake","WA_BodyR","C","Torso","WA_GimbalR",{-2.78,2.05,.75},0x7b8590,"M",{1.596,2.66,1.596},1,.798,.798},
{"dwake","WA_BoltL0","C","Torso",false,{1.81,.5,1.7},0xc9d2dc,"M",{.08,.22,.22},0,.11,.11},
{"dwake","WA_BoltL1","C","Torso",false,{1.81,1.95,1.7},0xc9d2dc,"M",{.08,.22,.22},0,.11,.11},
{"dwake","WA_BoltL2","C","Torso",false,{1.81,.5,-.5},0xc9d2dc,"M",{.08,.22,.22},0,.11,.11},
{"dwake","WA_BoltL3","C","Torso",false,{1.81,1.95,-.5},0xc9d2dc,"M",{.08,.22,.22},0,.11,.11},
{"dwake","WA_BoltR0","C","Torso",false,{-1.81,.5,1.7},0xc9d2dc,"M",{.08,.22,.22},0,.11,.11},
{"dwake","WA_BoltR1","C","Torso",false,{-1.81,1.95,1.7},0xc9d2dc,"M",{.08,.22,.22},0,.11,.11},
{"dwake","WA_BoltR2","C","Torso",false,{-1.81,.5,-.5},0xc9d2dc,"M",{.08,.22,.22},0,.11,.11},
{"dwake","WA_BoltR3","C","Torso",false,{-1.81,1.95,-.5},0xc9d2dc,"M",{.08,.22,.22},0,.11,.11},
{"dwake","WA_CapsClipL","B","Torso","WA_GimbalL",{2.668,2.75,-.3},0x2b2f35,"M",{.28,.28,.7}},
{"dwake","WA_CapsClipR","B","Torso","WA_GimbalR",{-2.668,2.75,-.3},0x2b2f35,"M",{.28,.28,.7}},
{"dwake","WA_CapsEndL12","C","Torso","WA_GimbalL",{2.668,3.002,-.93},0x2b2f35,"M",{.7,.14,.7},1,.35,.35},
{"dwake","WA_CapsEndL3","C","Torso","WA_GimbalL",{2.668,3.002,.33},0x2b2f35,"M",{.7,.14,.7},1,.35,.35},
{"dwake","WA_CapsEndR12","C","Torso","WA_GimbalR",{-2.668,3.002,-.93},0x2b2f35,"M",{.7,.14,.7},1,.35,.35},
{"dwake","WA_CapsEndR3","C","Torso","WA_GimbalR",{-2.668,3.002,.33},0x2b2f35,"M",{.7,.14,.7},1,.35,.35},
{"dwake","WA_CapsFluidL","C","Torso","WA_GimbalL",{2.668,3.002,-.3},0x8cff1a,"N",{.42,1.05,.42},1,.21,.21},
{"dwake","WA_CapsFluidR","C","Torso","WA_GimbalR",{-2.668,3.002,-.3},0x8cff1a,"N",{.42,1.05,.42},1,.21,.21},
{"dwake","WA_CapsL","C","Torso","WA_GimbalL",{2.668,3.002,-.3},0xe4ffc0,"G",{.616,1.19,.616},1,.308,.308},
{"dwake","WA_CapsR","C","Torso","WA_GimbalR",{-2.668,3.002,-.3},0xe4ffc0,"G",{.616,1.19,.616},1,.308,.308},
{"dwake","WA_CowlL","C","Torso","WA_GimbalL",{2.78,2.05,-.958},0x3a4350,"M",{1.848,.868,1.848},1,.924,.924},
{"dwake","WA_CowlR","C","Torso","WA_GimbalR",{-2.78,2.05,-.958},0x3a4350,"M",{1.848,.868,1.848},1,.924,.924},
{"dwake","WA_FanL","E","Torso","WA_GimbalL",{2.78,2.05,-1.49}},
{"dwake","WA_FanR","E","Torso","WA_GimbalR",{-2.78,2.05,-1.49}},
{"dwake","WA_FeedL","C","Torso",false,{1.88,1,1.75},0x1d2129,"S",{.5,.36,.36},0,.18,.18},
{"dwake","WA_FeedR","C","Torso",false,{-1.88,1,1.75},0x1d2129,"S",{.5,.36,.36},0,.18,.18},
{"dwake","WA_FinL","B","Torso","WA_GimbalL",{2.78,3.058,1.17},0x3a4350,"M",{.14,.588,2.1}},
{"dwake","WA_FinR","B","Torso","WA_GimbalR",{-2.78,3.058,1.17},0x3a4350,"M",{.14,.588,2.1}},
{"dwake","WA_FinTipL","B","Torso","WA_GimbalL",{2.78,3.254,2.08},0x8cff1a,"N",{.16,.196,.42}},
{"dwake","WA_FinTipR","B","Torso","WA_GimbalR",{-2.78,3.254,2.08},0x8cff1a,"N",{.16,.196,.42}},
{"dwake","WA_GimbalL","E","Torso",false,{2.78,2.05,-.3}},
{"dwake","WA_GimbalR","E","Torso",false,{-2.78,2.05,-.3}},
{"dwake","WA_HoseL","H","Torso",false,{0,-7.994,0},0x1d2129,"S",{{1.85,1,1.8},{2.2,1,2.4},{2.78,1.3,2}},.1},
{"dwake","WA_HoseR","H","Torso",false,{0,-7.994,0},0x1d2129,"S",{{-1.85,1,1.8},{-2.2,1,2.4},{-2.78,1.3,2}},.1},
{"dwake","WA_HubGlowL","S","Torso","WA_FanL",{2.78,2.05,-1.714},0x8cff1a,"N",{.213,.224,.224}},
{"dwake","WA_HubGlowR","S","Torso","WA_FanR",{-2.78,2.05,-1.714},0x8cff1a,"N",{.213,.224,.224}},
{"dwake","WA_HubL","S","Torso","WA_FanL",{2.78,2.05,-1.518},0x8e9aa8,"M",{.453,.476,.476}},
{"dwake","WA_HubR","S","Torso","WA_FanR",{-2.78,2.05,-1.518},0x8e9aa8,"M",{.453,.476,.476}},
{"dwake","WA_IntakeL","C","Torso","WA_GimbalL",{2.78,2.05,-1.406},0x0d1118,"S",{1.54,.03,1.54},1,.77,.77},
{"dwake","WA_IntakeR","C","Torso","WA_GimbalR",{-2.78,2.05,-1.406},0x0d1118,"S",{1.54,.03,1.54},1,.77,.77},
{"dwake","WA_LipL","T","Torso","WA_GimbalL",{2.78,2.05,-1.462},0xc9d2dc,"M",{2.016,.266,2.016}},
{"dwake","WA_LipR","T","Torso","WA_GimbalR",{-2.78,2.05,-1.462},0xc9d2dc,"M",{2.016,.266,2.016}},
{"dwake","WA_PetalL0","E","Torso","WA_GimbalL",{3.532,2.484,3.2,-.5,.866,0,.866,.5,0,0,0,-1}},
{"dwake","WA_PetalL1","E","Torso","WA_GimbalL",{2.78,2.918,3.2,-1,0,0,0,1,0,0,0,-1}},
{"dwake","WA_PetalL2","E","Torso","WA_GimbalL",{2.028,2.484,3.2,-.5,-.866,0,-.866,.5,0,0,0,-1}},
{"dwake","WA_PetalL3","E","Torso","WA_GimbalL",{2.028,1.616,3.2,.5,-.866,0,-.866,-.5,0,0,0,-1}},
{"dwake","WA_PetalL4","E","Torso","WA_GimbalL",{2.78,1.182,3.2,1,0,0,0,-1,0,0,0,-1}},
{"dwake","WA_PetalL5","E","Torso","WA_GimbalL",{3.532,1.616,3.2,.5,.866,0,.866,-.5,0,0,0,-1}},
{"dwake","WA_PetalPlateL0","B","Torso","WA_PetalL0",{3.456,2.44,3.611,-.5,.8471,.1801,.866,.4891,.104,0,.2079,-.9781},0x8e9aa8,"M",{.747,.08,.868}},
{"dwake","WA_PetalPlateL1","B","Torso","WA_PetalL1",{2.78,2.831,3.611,-1,0,0,0,.9781,.2079,0,.2079,-.9781},0x8e9aa8,"M",{.747,.08,.868}},
{"dwake","WA_PetalPlateL2","B","Torso","WA_PetalL2",{2.104,2.44,3.611,-.5,-.8471,-.1801,-.866,.4891,.104,0,.2079,-.9781},0x8e9aa8,"M",{.747,.08,.868}},
{"dwake","WA_PetalPlateL3","B","Torso","WA_PetalL3",{2.104,1.66,3.611,.5,-.8471,-.1801,-.866,-.4891,-.104,0,.2079,-.9781},0x8e9aa8,"M",{.747,.08,.868}},
{"dwake","WA_PetalPlateL4","B","Torso","WA_PetalL4",{2.78,1.269,3.611,1,0,0,0,-.9781,-.2079,0,.2079,-.9781},0x8e9aa8,"M",{.747,.08,.868}},
{"dwake","WA_PetalPlateL5","B","Torso","WA_PetalL5",{3.456,1.66,3.611,.5,.8471,.1801,.866,-.4891,-.104,0,.2079,-.9781},0x8e9aa8,"M",{.747,.08,.868}},
{"dwake","WA_PetalPlateR0","B","Torso","WA_PetalR0",{-2.104,2.44,3.611,-.5,.8471,.1801,.866,.4891,.104,0,.2079,-.9781},0x8e9aa8,"M",{.747,.08,.868}},
{"dwake","WA_PetalPlateR1","B","Torso","WA_PetalR1",{-2.78,2.831,3.611,-1,0,0,0,.9781,.2079,0,.2079,-.9781},0x8e9aa8,"M",{.747,.08,.868}},
{"dwake","WA_PetalPlateR2","B","Torso","WA_PetalR2",{-3.456,2.44,3.611,-.5,-.8471,-.1801,-.866,.4891,.104,0,.2079,-.9781},0x8e9aa8,"M",{.747,.08,.868}},
{"dwake","WA_PetalPlateR3","B","Torso","WA_PetalR3",{-3.456,1.66,3.611,.5,-.8471,-.1801,-.866,-.4891,-.104,0,.2079,-.9781},0x8e9aa8,"M",{.747,.08,.868}},
{"dwake","WA_PetalPlateR4","B","Torso","WA_PetalR4",{-2.78,1.269,3.611,1,0,0,0,-.9781,-.2079,0,.2079,-.9781},0x8e9aa8,"M",{.747,.08,.868}},
{"dwake","WA_PetalPlateR5","B","Torso","WA_PetalR5",{-2.104,1.66,3.611,.5,.8471,.1801,.866,-.4891,-.104,0,.2079,-.9781},0x8e9aa8,"M",{.747,.08,.868}},
{"dwake","WA_PetalR0","E","Torso","WA_GimbalR",{-2.028,2.484,3.2,-.5,.866,0,.866,.5,0,0,0,-1}},
{"dwake","WA_PetalR1","E","Torso","WA_GimbalR",{-2.78,2.918,3.2,-1,0,0,0,1,0,0,0,-1}},
{"dwake","WA_PetalR2","E","Torso","WA_GimbalR",{-3.532,2.484,3.2,-.5,-.866,0,-.866,.5,0,0,0,-1}},
{"dwake","WA_PetalR3","E","Torso","WA_GimbalR",{-3.532,1.616,3.2,.5,-.866,0,-.866,-.5,0,0,0,-1}},
{"dwake","WA_PetalR4","E","Torso","WA_GimbalR",{-2.78,1.182,3.2,1,0,0,0,-1,0,0,0,-1}},
{"dwake","WA_PetalR5","E","Torso","WA_GimbalR",{-2.028,1.616,3.2,.5,.866,0,.866,-.5,0,0,0,-1}},
{"dwake","WA_PlateL","B","Torso",false,{1.66,1.25,.6},0x2b2f35,"M",{.28,1.9,2.7}},
{"dwake","WA_PlateR","B","Torso",false,{-1.66,1.25,.6},0x2b2f35,"M",{.28,1.9,2.7}},
{"dwake","WA_PlateRimL","B","Torso",false,{1.72,2.25,.6},0x7b8590,"M",{.32,.14,2.8}},
{"dwake","WA_PlateRimR","B","Torso",false,{-1.72,2.25,.6},0x7b8590,"M",{.32,.14,2.8}},
{"dwake","WA_RingL","T","Torso","WA_GimbalL",{2.78,2.05,3.172},0x8cff1a,"N",{1.624,.213,1.624}},
{"dwake","WA_RingR","T","Torso","WA_GimbalR",{-2.78,2.05,3.172},0x8cff1a,"N",{1.624,.213,1.624}},
{"dwake","WA_StrutL","B","Torso",false,{2,1.55,.6},0x3a4350,"M",{.7,.42,1.1}},
{"dwake","WA_StrutR","B","Torso",false,{-2,1.55,.6},0x3a4350,"M",{.7,.42,1.1}},
{"dwake","WA_ThroatL","C","Torso","WA_GimbalL",{2.78,2.05,3.214},0x0d1118,"S",{1.456,.03,1.456},1,.728,.728},
{"dwake","WA_ThroatR","C","Torso","WA_GimbalR",{-2.78,2.05,3.214},0x0d1118,"S",{1.456,.03,1.456},1,.728,.728},
{"dwake","WA_TrunnionL","C","Torso","WA_GimbalL",{2.08,2.05,-.3},0x8e9aa8,"M",{.448,.728,.728},0,.364,.364},
{"dwake","WA_TrunnionR","C","Torso","WA_GimbalR",{-2.08,2.05,-.3},0x8e9aa8,"M",{.448,.728,.728},0,.364,.364},
{"dwake","WA_WinFrameL","B","Torso","WA_GimbalL",{3.564,2.05,.75},0x2b2f35,"M",{.14,.504,1.75}},
{"dwake","WA_WinFrameR","B","Torso","WA_GimbalR",{-3.564,2.05,.75},0x2b2f35,"M",{.14,.504,1.75}},
{"dwake","WA_WinL","B","Torso","WA_GimbalL",{3.634,2.05,.75},0x8cff1a,"N",{.05,.28,1.47}},
{"dwake","WA_WinR","B","Torso","WA_GimbalR",{-3.634,2.05,.75},0x8cff1a,"N",{.05,.28,1.47}},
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

function M.isDilo(char)
	local sp = char:GetAttribute("Species")
	if sp ~= nil then return sp == "Dilo" end
	local n = char:FindFirstChild("Neck")
	local j = char:FindFirstChild("Jaw")
	return n ~= nil and n:FindFirstChild("Neck_frillL1a") ~= nil and j ~= nil and j:FindFirstChild("Jaw_sac") ~= nil
end

function M.scaleOf(char)
	local t = char:FindFirstChild("Torso")
	local b = t and t:FindFirstChild("Torso_chest")
	if b and b:IsA("BasePart") then return b.Size.Y / 3.2534 end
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
	if not M.isDilo(char) then return nil, "notDilo" end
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
