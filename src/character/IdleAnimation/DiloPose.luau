-- DiloPose v1.5 (Mecha Dino Arena) — the Dilophosaurus' animation layers for IdleAnimation 1.43: Bite + Spit Dart (attack C)
-- and the Cobra Leap (J1), plus the frill (folded at rest, snapping open on the attack and the leap) and the throat sac.
-- MDA-226, plan docs/plans/DILO_KIT_v1.0.md Task 6; mockup docs/mockups/dilo_kit_options_v0.1.html (Kepu 2026-11-03 "C and
-- J1"; source tools/dilo_kit_mockup/app.js). Key poses, timings, springs, frill pop and sac = the mockup's.
-- Angles: degrees {p, y, r} on the rig's joint frames (rig 1.3, DiloModelData 1.1). Joint pose = restC0 * pose; rotation =
--   CFrame.fromEulerAngles(rad(r), rad(y), rad(p), ZYX) (= the mockup's three.js Euler(r, y, p, "ZYX"); TheriPose uses the
--   same mapping). p: RootJoint / Neck / Head + = rear back / nose up, - = lunge / nod forward; Arm / Leg + = swing forward;
--   Knee - = bend; Ankle + = toes up; Tail + = droop, - = lift; Jaw - = open. Right joints mirror the left ([p, -y, -r]).
-- Who: models with Species "Dilo" and DiloPoseEnabled ~= false (DiloPose.on). Every other model: nothing.
-- Attack layer (multiplied on top of the current pose, after the teno / therizino layers; sprung like the mockup):
--   Events. The owner's client reads DiloAttackTest 1.0's DiloLocalBiteAt (bite), DiloLocalState / DiloLocalAt ("coil" =
--   coil, "armed" = armed, "idle" after coil / armed = release) and DiloLocalDartAt (spit). Other clients read
--   DiloAttackServer 1.0's DiloBiteAt (bite) and DiloDartAt (spit); they never see a coil. Each new event starts its track
--   at its stamp (t = server time - stamp) from the pose the layer had at that moment ("$from"). Stamps already set when the
--   model is first seen start nothing.
--   BITE:    0 $from, 0.1 C_BWIND (io), 0.17 C_BITE (in2), 0.32 C_BITE2 (out), 0.7 READY (io), then done.
--   COIL:    0 $from, 0.3 C_COIL (io), 0.85 C_COIL2 (io), held while DiloLocalState is "coil" / "armed"; while "armed"
--            the neck and head tremble (pitch + 1.6 sin(80 clock)). Owner only.
--   RELEASE: 0 $from, 0.4 READY (io), then done (the hold ended without a spit: too short, dart cooling, stun / menu).
--   SPIT:    0 $from, 0.05 C_DART (in2), 0.25 C_DART2 (out), 0.8 READY (io), then done.
--   (= the mockup's attack C keys: bite 0 / 0.1 / 0.17 / 0.32 / 0.7; coil H0 + 0.3, REL - 0.02; spit REL + 0.05 / 0.25 / 0.8.)
--   Root push (the mockup's root fwd, studs at scale 2, x scale / 2): C_BWIND -0.6, C_BITE / C_BITE2 3.4, C_COIL / C_COIL2
--   -1, C_DART / C_DART2 2, through its own spring (w 20, z 0.9).
-- Leap layer (replaces the pose by its weight, like TheriPose's; sprung), from IdleAnimation's leap tracker (JumpStartedAt /
--   JumpPredictedAt, airborne, landing); IdleAnimation 1.43 turns the biped JumpPose off for these models:
--   crouch (t < JumpWindup): READY -> J_CROUCH (io), weight io(t / (JumpWindup / 2)); push / air (x = t - JumpWindup):
--   J_CROUCH -> J_PUSH over 0.1 s (out), J_PUSH -> J_AIR over the next 0.2 s (io); as the ground nears J_AIR -> J_DOWN by
--   io((0.14 - time to ground) / 0.12) (the mockup's J_AIR held to 0.14 s before the touchdown, J_DOWN 0.02 s before);
--   land (s since the touchdown): 0 J_DOWN, 0.12 J_LAND (out), 0.7 READY (io), then the weight fades to 0 by DiloLeapLandTime
--   (1.0 s). Plain landing (no FX here or anywhere).
-- Ground lock (attack layer and leap crouch / push / land): the body moves up / down so the lowest foot point is where the
--   rest pose puts it (the mockup kept the feet on the ground the same way); clamped +-3 x scale / 2 studs. The attack
--   layer's lock is x (1 - IdleAnimation's walk blend), so a bite on the run leaves the stride's feet to WalkPose.
-- Frill (local, this client only): parts named "*_frill*" (the open hood) and "*_fold*" (the folded hood) on the Neck
--   segment. Open while: the COIL track plays, a SPIT track is under 0.75 s, or a leap runs from 0.16 s after its start to
--   0.32 s after its landing. Opening: the open parts show and grow out of the frill hub (the mean of the "_frill<L|R><n>a"
--   parts, Z = 0 in the Neck Root's space) by 0.2 + 0.8 back(t / 0.13) (back overshoot 1.9) plus a rattle 0.035 sin(95 t)
--   (1 - t / 0.3) for t < 0.3; closing: they shrink 1 -> 0.25 over 0.1 s, then hide and the folded parts show. Hidden =
--   LocalTransparencyModifier 1 (so a server Transparency, e.g. a cloak, still applies to what shows). The grow moves each
--   open part with a local Weld (its WeldConstraint is disabled on this client) and scales its Size locally; offsets are
--   measured once and follow Model:GetScale().
-- Throat sac (local): part Jaw_sac's Size eases (rate 25/s) to x DiloSacSwell (1.55) while the COIL track plays and for the
--   first 0.05 s of a SPIT (other clients: 0.12 s), else x 1 (the mockup: 1 + 0.55 in the sac windows).
-- Switches (model attributes, read each frame): DiloPoseEnabled (default true; false = no layers, the biped jump pose plays,
--   the frill parts keep their last local state), DiloLeapPoseEnabled (true; false = the biped jump pose),
--   DiloGroundLockEnabled (true), DiloFrillEnabled (true; false = frill parts untouched), DiloFrillPopEnabled (true; false =
--   the frill only shows / hides, no grow), DiloSacEnabled (true).
-- Test hooks: model attribute DiloPoseTestKey = a key name ("READY" ... "J_LAND"): every joint shows that key exactly
--   (replaced, no springs / push / lock); DiloFrillTest = "open" / "fold" forces the frill. Unset in play.
-- Diagnostics (model attributes, this client): DiloPoseVersion, DiloPoseState ("none" / "bite" / "coil" / "armed" /
--   "release" / "spit" / "test:<key>"), DiloPoseSource ("local" / "server"), DiloLeapPhase ("none" / "crouch" / "push" /
--   "air" / "land"), DiloFrillState ("open" / "folded" / "off"), DiloFrillScale (0.01 steps), DiloFrillParts (open / fold
--   counts, "a/b"), DiloSacScale (0.01 steps), DiloGroundShift (studs, 0.1 steps).
-- v1.1 (plan docs/plans/DILO_MOVES_ANIM_v1.0.md Task 3, MDA-301; Kepu 2026-11-05 22:32 "A for all of them"; mockup
--   docs/mockups/dilo_moves_anim.html v0.1, keys from tools/mockup/dilo_moves_anim.js):
--   * Cobra Strike (model DiloCobraStrikeEnabled, default true): the bite track is {0 $from, 0.1 DRAW (io), 0.17 STRIKE (in2),
--     0.24 CLAMP (out), 0.42 CLAMP (io), 0.6 C_BITE2 (io), 1.0 READY (io)} with a head shake between 0.2 and 0.42 s (Neck yaw
--     + 12 sin(55 (t - 0.2)) x (1 - (t - 0.2) / 0.22), Head 0.6 of it); the frill opens from 0.01 to 0.5 s. The server's hit
--     time (0.18 s) is unchanged.
--   * Hood Flare (model DiloHoodFlareEnabled, default true): the coil track is {0 $from, 0.27 FLARE_COIL (io), 0.75
--     FLARE_COIL2 (io)}, the spit track {0 $from, 0.05 THRUST (in2), 0.18 RECOIL (out), 0.9 READY (io)}; the frill is x1.25
--     while the coil / spit shows it; the sac pumps (DiloSacSwell) while (coil time mod 0.24) is in [0.03, 0.15).
--     Other clients play the coil from DiloCoilAt (DiloAttackServer 1.4) while it is newer than DiloCoilEndAt / DiloDartAt
--     (armed tremble from 0.25 s; it ends after 3 s without an end stamp); the end stamp starts the release.
--   * Spring Coil (model DiloSpringCoilEnabled, default true): the leap crouch is J_DEEP, the push J_DEEP -> J_STRETCH over
--     0.08 s (out5) then J_STRETCH -> J_AIR over 0.24 s (io), the landing {0 J_DOWN, 0.14 J_SOFTLAND (out), 0.8 READY (io)};
--     the frill opens 0.1 s after the start (was 0.16). Leap timing unchanged.
--   Diagnostics: DiloPoseSet ("1.1"); DiloPoseState "coil:server" / "armed:server" on other clients' coils.
-- v1.2 (dilo parts build 1, MDA-319, plan docs/plans/DILO_PARTS_v1.0.md Task 6; keys from the looks mockup
--   tools/mockup/dilo_parts_looks.js v0.1, picked looks): the mecha part moves play as attack tracks, started on every client
--   (the owner too) by DiloMovesServer 1.0's server stamps, each wind-up -> action -> result -> recovery, ground lock as the
--   other attack tracks:
--   * p_gatling (DiloGatlingAt): {0 $from, 0.35 GAT_BRACE (io), 1.35 GAT_BRACE, 1.8 READY (io)}; hood open 0.1 - 1.6 s (the
--     Twin Hood Repeaters sit under it); a recoil buzz on the neck (+-1.5 deg, 70 rad/s) while the darts fly (0.4 - 1.4 s).
--   * p_mortar (DiloMortarAt): {0 $from, 0.45 A_WIND (io), 0.57 MORTAR_KICK (out5), 1.05 A_WIND (io), 1.55 READY (io)}.
--   * p_spine (DiloSpineAt): {0 $from, 0.35 CURL (io), 0.46 BURST (out5), 0.82 BURST, 1.52 READY (io)}; hood open 0.08 -
--     1.22 s; a tremble (the armed one) 0.05 - 0.42 s.
--   * p_over (DiloOverdriveAt): {0 $from, 0.55 HISS_WIND (io), 0.75 ROAR (out5), 1.2 ROAR, 1.55 SPIT_SET (io), 2.0 READY
--     (io)}; the hood stays open from 0.6 s after the press until DiloOverdriveUntil.
--   A part track and a bite / spit replace each other (the newer start wins). Switch: model attribute DiloPartPosesEnabled
--   (default true, read each frame; false = 1.1). Diagnostics: DiloPoseState "p_gatling" / ..., DiloPoseSet "1.2".
-- v1.3 (dilo parts build 2, MDA-321, plan docs/plans/DILO_PARTS_v1.0.md Task 8; DiloMovesServer 1.1; keys from
--   tools/mockup/dilo_parts_looks.js v0.1): three more part tracks, same rules as 1.2:
--   * p_hiss (DiloHissAt): {0 $from, 0.45 HISS_WIND (io), 0.55 HISS_BLAST (out5), 0.9 HISS_BLAST, 1.5 READY (io)}; hood open
--     0.15 - 1.4 s (the Hood Speakers sit on it).
--   * p_pump (DiloPumpAt): {0 $from, 0.5 PRIME (io), 0.62 JOLT (out5), 1.07 PROUD (io), 2.02 READY (io)}.
--   * p_jets (DiloJetsAt, only when DiloJetsResult is "dash"): {0 $from, 0.3 DASH_LOW (io), 0.38 DASH_GO (out5), 0.62 DASH_GO,
--     0.84 DASH_SKID (out), 1.52 READY (io)} (DiloJetsLaunch 1.0 moves the body; no root push on these keys).
--   Same switch DiloPartPosesEnabled. Diagnostics: DiloPoseState "p_hiss" / "p_pump" / "p_jets", DiloPoseSet "1.3".
-- v1.4 (MDA-329, plan docs/plans/DILO_PARTS_FIT_v1.0.md Task 2; Kepu 2026-11-06 "Instant burst + Thrusters FX"): the Spring
--   Jets pose has no wind-up when the dash is instant (DiloJetsDelay under 0.05 s, or none yet): p_jets_i = {0 $from, 0.06
--   DASH_GO (out5), 0.32 DASH_GO, 0.54 DASH_SKID (out), 1.2 READY (io)} (same keys, the DASH_LOW crouch dropped). On the
--   owner's client it starts on the press (DiloJetsPredictedAt, set by DiloJetsLaunch 1.1 when its burst starts); the server
--   stamp for that press (DiloJetsAt within 1 s after it) does not restart it. Switch: model attribute DiloJetsInstantPoseEnabled (default true, read at
--   each start; false = 1.3's p_jets). Diagnostic: DiloPoseSet "1.4".
-- v1.5 (MDA-360; Kepu 2026-11-09 dilo spit only, tap to spit): on a model with DiloSpitOnly true (DiloModelData 1.7) the spit
--   track is spit_tap = {0 $from, 0.05 FLARE_COIL (io) wind-up: the neck draws back and the hood flares, 0.1 THRUST (in2) the
--   spit, 0.22 RECOIL (out) the snap back, 0.6 READY (io) recovery} (the tap has no coil before it; a new spit restarts it
--   from wherever the pose is). No bite track plays because spit-only sends no bite. Frill / sac rules unchanged (open while
--   a spit is under 0.75 s). Switch: model attribute DiloSpitTapPoseEnabled (default true, read at each frame; false = 1.4's
--   spit_hf). Diagnostic: DiloPoseSet "1.5".
-- v1.6 (MDA-644, plan docs/plans/DILO_PARTS_REWORK_v1.0.md Task 5 and its "Stamp contract"; Kepu 2026-12-10 22:44 "A A A.
--   Build it" from docs/mockups/dilo_rework_films_v0.1): the reworked parts' body moves (Barb Nova, Antidote Blast, Venom Wake),
--   keyed from the Blender films (dilo kit scene scripts a_rw_nova_A.py / a_rw_blast_A.py / a_rw_wake_A.py, 24 fps; their
--   body lambdas nv_dilo_body / dilo_body / bake_dilo). Attack tracks like 1.2's, started on every client by DiloMovesServer
--   1.21's stamps; the key times are film frames, mapped onto the stamps' times when the track starts.
--   Mapping: a Blender segment's rotation_euler (X pitch, Y roll, Z yaw, XYZ order) is the same physical rotation as DiloPose's
--     {p, y, r} on the same joint (rig 1.3 = the kit's mda_kit_d.csv rig; Torso = RootJoint, Shin = Knee, Foot = Ankle), with
--     the order converted (Blender Rz*Ry*Rx -> DiloPose Rz(p)*Ry(y)*Rx(r)); checked by forward kinematics of both rigs (joints
--     agree to 0.001 stud). The legs carry the lean compensation of the films (Leg p -= Root p).
--   Key values: the film's pose at the named frame, fitted (bounded least squares) so that the pose after DiloPose's springs
--     follows the film's curves (the springs lag a 1 - 2 frame snap). Breathing / idle sway / the stun sway are left to the
--     idle and stun layers.
--   * p_nova (DiloNovaAt): frames 16 (press) .. 26 (ring 1) over DiloNovaWindup, 26 .. 36 (ring 2) over DiloNovaGap, then
--     24 fps: brace (crouch, nose down, neck down / head up, arms tuck, tail lifts) with a shiver (0.8 sin(2.9 f) on the lean,
--     f20 - f26, added after the springs), ring 1 rear back + roar + tail whip, ring 2 a smaller recoil, damped settle,
--     READY at f78. DiloNovaRings 1: the ring-2 recoil keys (f37, f39) are left out. Hood open 0.08 s .. ring 2 + 0.5 s.
--   * p_blast (DiloBlastAt, also while stunned): frames 20 (press) .. 35 (jolt) over DiloBlastWindup, then 24 fps: gather
--     (knees load, nose and neck down, arms tuck, tail lifts), the jolt (rear, head thrown back, roar, arms fling out, tail
--     whip), the knees re-load, settle, READY at f74. Hood open from the jolt - 0.05 s for 0.95 s.
--   * p_wake (DiloJetsAt with DiloJetsResult "dash" and DiloWakeOn true; replaces p_jets, which does not play): frame 22 =
--     the load at max(0.03, DiloJetsDelay) s, frames 22 .. 29 = the dash over DiloJetsTime, then 24 fps: burst (hard forward
--     lean, legs driving back, neck and arms lagging), the brake at the dash's end (pitch back, legs forward, heel skid, knees
--     load, then neck / head / tail / arms whip), settle, READY at f55 (the film's hop-turn and hiss are not used). The
--     legs are the track's (the walk cycle under them is faded out) until f41, then handed back by f53; the hover (film
--     "hop", 0 .. 1.3 studs x scale / 2, f22 - f29) lifts the root while the ground lock is off (film "ground": off f22 -
--     f27, back by f30). The owner's instant press works as 1.4's p_jets: it starts on DiloJetsPredictedAt (dash at once)
--     when DiloWakeOn is already true; the server's stamp for that press does not restart it, it only turns a p_jets
--     started there into p_wake (the first dash) and takes the server's DiloJetsTime.
--   Old moves: a DiloSpineAt / DiloPumpAt within 1.5 s after DiloNovaAt / DiloBlastAt starts nothing. Cut short (the part's
--   ServerResult "cancelled" after the press): the release track. Planted feet (p_nova / p_blast and their settle): besides
--   the ground lock, the root push takes back the ankles' forward drift (FK, like the ground lock), x (1 - walk blend).
--   Switch: model attribute DiloReworkPoseEnabled (default true, read every frame; false = 1.5 exactly). Diagnostics:
--   DiloPoseState "nova" / "blast" / "wake", DiloPoseSet "1.6" (switch off: "1.5"), DiloPoseFilmFrame (the film frame the
--   rework track is at, 0.1 steps; -1 when none; switch off: not written).
local DiloPose = {}
DiloPose.Version = "1.0"
DiloPose.Version = "1.1" -- v1.1 Cobra Strike, Hood Flare, Spring Coil
DiloPose.Version = "1.2" -- v1.2 mecha part move poses
DiloPose.Version = "1.3" -- v1.3 build-2 part move poses
DiloPose.Version = "1.4" -- v1.4 Spring Jets without the wind-up
DiloPose.Version = "1.5" -- v1.5 spit-only tap spit track
DiloPose.Version = "1.6" -- v1.6 the reworked parts' film moves (nova / blast / wake)
DiloPose.Defaults = {
	DiloPoseEnabled = true, DiloLeapPoseEnabled = true, DiloGroundLockEnabled = true, DiloFrillEnabled = true,
	DiloFrillPopEnabled = true, DiloSacEnabled = true, DiloLeapLandTime = 1.0, DiloSacSwell = 1.55,
}

local JOINTS = {"RootJoint", "Neck", "Head", "Jaw", "ArmL", "ArmR", "Tail1", "Tail2", "Tail3", "Tail4", "Tail5", "LegL",
	"LegR", "KneeL", "KneeR", "AnkleL", "AnkleR"}
DiloPose.JOINTS = JOINTS

-- the mockup's BOTH(): left joints mirrored onto the right ones ([p, -y, -r])
local function BOTH(o, extra)
	local r = {}
	for k, v in pairs(o) do r[k] = v end
	for k, v in pairs(o) do
		if k:sub(-1) == "L" then r[k:sub(1, -2) .. "R"] = {v[1], -v[2], -v[3]} end
	end
	for k, v in pairs(extra or {}) do r[k] = v end
	return r
end
local function plus(a, b)
	local r = {}
	for k, v in pairs(a) do r[k] = v end
	for k, v in pairs(b) do
		local o = r[k] or {0, 0, 0}
		r[k] = {o[1] + v[1], o[2] + v[2], o[3] + v[3]}
	end
	return r
end

local KEYS = {}
KEYS.READY = {}
KEYS.ZERO = {}
KEYS.C_BWIND = BOTH({RootJoint = {4, 0, 0}, Neck = {14, 0, 0}, Head = {-4, 0, 0}, Jaw = {-34, 0, 0}, ArmL = {-8, 0, 0}})
KEYS.C_BITE = BOTH({RootJoint = {-14, 0, 0}, Neck = {-36, 0, 0}, Head = {-2, 0, 0}, Jaw = {3, 0, 0}, ArmL = {22, 0, 0},
	KneeL = {-8, 0, 0}, Tail1 = {-12, 0, 0}, Tail2 = {-6, 0, 0}}, {LegL = {-8, 0, 0}, LegR = {16, 0, 0}, KneeR = {-20, 0, 0}})
KEYS.C_BITE2 = plus(KEYS.C_BITE, {Neck = {6, 0, 0}})
KEYS.C_COIL = BOTH({RootJoint = {6, 0, 0}, Neck = {30, 0, 0}, Head = {-26, 0, 0}, Jaw = {-12, 0, 0}, ArmL = {-16, 0, 0},
	KneeL = {-10, 0, 0}, LegL = {6, 0, 0}, Tail1 = {6, 0, 0}, Tail2 = {4, 0, 0}})
KEYS.C_COIL2 = plus(KEYS.C_COIL, {Neck = {3, 0, 0}, Head = {-2, 0, 0}})
KEYS.C_DART = BOTH({RootJoint = {-8, 0, 0}, Neck = {-20, 0, 0}, Head = {4, 0, 0}, Jaw = {-34, 0, 0}, ArmL = {14, 0, 0},
	Tail1 = {-8, 0, 0}}, {LegL = {-6, 0, 0}, LegR = {10, 0, 0}, KneeR = {-12, 0, 0}})
KEYS.C_DART2 = plus(KEYS.C_DART, {Neck = {-4, 0, 0}})
KEYS.J_CROUCH = BOTH({RootJoint = {-8, 0, 0}, Neck = {24, 0, 0}, Head = {-20, 0, 0}, Jaw = {-6, 0, 0}, ArmL = {-24, 0, 0},
	LegL = {34, 0, 0}, KneeL = {-58, 0, 0}, AnkleL = {26, 0, 0}, Tail1 = {6, 0, 0}})
KEYS.J_PUSH = BOTH({RootJoint = {-4, 0, 0}, Neck = {18, 0, 0}, Head = {-14, 0, 0}, ArmL = {-20, 0, 0}, LegL = {-22, 0, 0},
	KneeL = {-4, 0, 0}, AnkleL = {-24, 0, 0}, Tail1 = {-6, 0, 0}})
KEYS.J_AIR = BOTH({RootJoint = {-2, 0, 0}, Neck = {28, 0, 0}, Head = {-26, 0, 0}, Jaw = {-12, 0, 0}, ArmL = {-30, 0, 0},
	LegL = {40, 0, 0}, KneeL = {-72, 0, 0}, AnkleL = {34, 0, 0}, Tail1 = {-8, 0, 0}, Tail2 = {-4, 0, 0}, Tail3 = {-3, 0, 0}})
KEYS.J_DOWN = BOTH({RootJoint = {-6, 0, 0}, Neck = {16, 0, 0}, Head = {-12, 0, 0}, ArmL = {-10, 0, 0}, LegL = {22, 0, 0},
	KneeL = {-30, 0, 0}, AnkleL = {12, 0, 0}, Tail1 = {-4, 0, 0}})
KEYS.J_LAND = BOTH({RootJoint = {-6, 0, 0}, Neck = {8, 0, 0}, Head = {-6, 0, 0}, ArmL = {6, 0, 0}, LegL = {24, 0, 0},
	KneeL = {-42, 0, 0}, AnkleL = {18, 0, 0}, Tail1 = {6, 0, 0}})
-- v1.1 keys (the mockup's dilo_moves_anim.js)
KEYS.DRAW = BOTH({RootJoint = {6, 0, 0}, Neck = {26, 0, 0}, Head = {-18, 0, 0}, Jaw = {-6, 0, 0}, ArmL = {-12, 0, 0}})
KEYS.STRIKE = KEYS.C_BITE
KEYS.CLAMP = plus(KEYS.C_BITE, {Jaw = {2, 0, 0}})
KEYS.FLARE_COIL = plus(KEYS.C_COIL, {Neck = {6, 0, 0}, Head = {-4, 0, 0}, Jaw = {-10, 0, 0}})
KEYS.FLARE_COIL2 = plus(KEYS.FLARE_COIL, {Neck = {3, 0, 0}})
KEYS.THRUST = plus(KEYS.C_DART, {Neck = {-8, 0, 0}})
KEYS.RECOIL = plus(KEYS.C_DART, {RootJoint = {10, 0, 0}, Neck = {10, 0, 0}})
KEYS.J_DEEP = plus(KEYS.J_CROUCH, {Neck = {10, 0, 0}, Head = {-6, 0, 0}, KneeL = {-10, 0, 0}, KneeR = {-10, 0, 0}, Tail1 = {6, 0, 0},
	Tail2 = {6, 0, 0}, Tail3 = {4, 0, 0}})
KEYS.J_STRETCH = BOTH({RootJoint = {-14, 0, 0}, Neck = {-18, 0, 0}, Head = {6, 0, 0}, Jaw = {-14, 0, 0}, ArmL = {30, 0, 0},
	LegL = {-40, 0, 0}, KneeL = {-2, 0, 0}, AnkleL = {-30, 0, 0}, Tail1 = {-6, 0, 0}})
KEYS.J_SOFTLAND = plus(KEYS.J_LAND, {KneeL = {-12, 0, 0}, KneeR = {-12, 0, 0}, Neck = {6, 0, 0}})
-- v1.2 keys (the looks mockup's dilo_parts_looks.js + dilo_kit_mockup A_WIND)
KEYS.GAT_BRACE = BOTH({RootJoint = {-4, 0, 0}, Neck = {-6, 0, 0}, Head = {2, 0, 0}, ArmL = {-12, 0, 0}, KneeL = {-16, 0, 0},
	AnkleL = {6, 0, 0}, Tail1 = {-4, 0, 0}}, {LegL = {14, 0, 0}, LegR = {-6, 0, 0}})
KEYS.A_WIND = BOTH({RootJoint = {10, 0, 0}, Neck = {32, 0, 0}, Head = {-22, 0, 0}, Jaw = {-8, 0, 0}, ArmL = {-14, 0, 0},
	LegL = {5, 0, 0}, KneeL = {-8, 0, 0}, Tail1 = {7, 0, 0}, Tail2 = {4, 0, 0}})
KEYS.MORTAR_KICK = plus(KEYS.A_WIND, {RootJoint = {6, 0, 0}})
KEYS.CURL = BOTH({RootJoint = {-4, 0, 0}, Neck = {18, 0, 0}, Head = {-18, 0, 0}, Jaw = {-8, 0, 0}, ArmL = {-26, 0, 0},
	LegL = {16, 0, 0}, KneeL = {-30, 0, 0}, AnkleL = {12, 0, 0}, Tail1 = {8, 0, 0}, Tail2 = {6, 0, 0}})
KEYS.BURST = BOTH({RootJoint = {12, 0, 0}, Neck = {28, 0, 0}, Head = {-14, 0, 0}, Jaw = {-36, 0, 0}, ArmL = {-34, 0, -26},
	LegL = {-4, 0, 0}, KneeL = {-6, 0, 0}, Tail1 = {-14, 0, 0}, Tail2 = {-8, 0, 0}})
KEYS.HISS_WIND = plus(KEYS.A_WIND, {Jaw = {-22, 0, 0}, Head = {-4, 0, 0}})
KEYS.ROAR = BOTH({RootJoint = {8, 0, 0}, Neck = {22, 0, 0}, Head = {8, 0, 0}, Jaw = {-44, 0, 0}, ArmL = {-24, 0, -14},
	Tail1 = {-10, 0, 0}, Tail2 = {-6, 0, 0}})
KEYS.SPIT_SET = BOTH({RootJoint = {2, 0, 0}, Neck = {12, 0, 0}, Head = {-10, 0, 0}, Jaw = {-10, 0, 0}, ArmL = {-12, 0, 0},
	KneeL = {-8, 0, 0}})
-- v1.3 keys (dilo_parts_looks.js)
KEYS.HISS_BLAST = BOTH({RootJoint = {-6, 0, 0}, Neck = {-14, 0, 0}, Head = {10, 0, 0}, Jaw = {-46, 0, 0}, ArmL = {-14, 0, 0},
	KneeL = {-8, 0, 0}, Tail1 = {-8, 0, 0}, Tail2 = {-4, 0, 0}})
KEYS.PRIME = BOTH({RootJoint = {2, 0, 0}, Neck = {6, 0, 0}, Head = {-6, 0, 0}, Jaw = {-4, 0, 0}, ArmL = {-14, 0, 0},
	KneeL = {-12, 0, 0}, LegL = {6, 0, 0}, Tail1 = {4, 0, 0}})
KEYS.JOLT = BOTH({RootJoint = {14, 0, 0}, Neck = {34, 0, 0}, Head = {-24, 0, 0}, Jaw = {-24, 0, 0}, ArmL = {-24, 0, -20},
	Tail1 = {-12, 0, 0}, Tail2 = {-8, 0, 0}})
KEYS.PROUD = BOTH({RootJoint = {4, 0, 0}, Neck = {10, 0, 0}, Head = {-6, 0, 0}, ArmL = {-6, 0, 0}, Tail1 = {-4, 0, 0}})
KEYS.DASH_LOW = BOTH({RootJoint = {-10, 0, 0}, Neck = {-6, 0, 0}, Head = {8, 0, 0}, Jaw = {-6, 0, 0}, ArmL = {-10, 0, 0},
	LegL = {24, 0, 0}, KneeL = {-44, 0, 0}, AnkleL = {18, 0, 0}, Tail1 = {-10, 0, 0}, Tail2 = {-6, 0, 0}})
KEYS.DASH_GO = BOTH({RootJoint = {-16, 0, 0}, Neck = {-20, 0, 0}, Head = {6, 0, 0}, ArmL = {30, 0, 0}, KneeL = {-8, 0, 0},
	Tail1 = {-14, 0, 0}, Tail2 = {-8, 0, 0}, Tail3 = {-4, 0, 0}}, {LegL = {-26, 0, 0}, LegR = {22, 0, 0}, KneeR = {-26, 0, 0},
	AnkleL = {-12, 0, 0}})
KEYS.DASH_SKID = BOTH({RootJoint = {10, 0, 0}, Neck = {18, 0, 0}, Head = {-8, 0, 0}, ArmL = {-16, 0, 0}, Tail1 = {10, 0, 0},
	Tail2 = {6, 0, 0}}, {LegL = {28, 0, 0}, KneeL = {-30, 0, 0}, AnkleL = {10, 0, 0}, LegR = {8, 0, 0}, KneeR = {-40, 0, 0},
	AnkleR = {16, 0, 0}})
DiloPose.KEYS = KEYS
local FWD = {C_BWIND = -0.6, C_BITE = 3.4, C_BITE2 = 3.4, C_COIL = -1, C_COIL2 = -1, C_DART = 2, C_DART2 = 2}
FWD.DRAW, FWD.STRIKE, FWD.CLAMP = -1.2, 4.0, 4.0 -- v1.1
FWD.FLARE_COIL, FWD.FLARE_COIL2, FWD.THRUST, FWD.RECOIL = -1, -1, 2.8, 0.4
FWD.A_WIND, FWD.MORTAR_KICK, FWD.BURST, FWD.HISS_WIND, FWD.ROAR = -1.2, -2.4, -0.6, -1.2, -0.4 -- v1.2
FWD.HISS_BLAST, FWD.JOLT = 0.6, -0.8 -- v1.3

local TRACKS = {
	bite = {{0, "$from"}, {0.1, "C_BWIND", "io"}, {0.17, "C_BITE", "in2"}, {0.32, "C_BITE2", "out"}, {0.7, "READY", "io"}},
	coil = {{0, "$from"}, {0.3, "C_COIL", "io"}, {0.85, "C_COIL2", "io"}},
	release = {{0, "$from"}, {0.4, "READY", "io"}},
	spit = {{0, "$from"}, {0.05, "C_DART", "in2"}, {0.25, "C_DART2", "out"}, {0.8, "READY", "io"}},
}
local LAND = {{0, "J_DOWN"}, {0.12, "J_LAND", "out"}, {0.7, "READY", "io"}}
-- v1.1 tracks
TRACKS.bite_cs = {{0, "$from"}, {0.1, "DRAW", "io"}, {0.17, "STRIKE", "in2"}, {0.24, "CLAMP", "out"}, {0.42, "CLAMP", "io"},
	{0.6, "C_BITE2", "io"}, {1.0, "READY", "io"}}
TRACKS.coil_hf = {{0, "$from"}, {0.27, "FLARE_COIL", "io"}, {0.75, "FLARE_COIL2", "io"}}
TRACKS.spit_hf = {{0, "$from"}, {0.05, "THRUST", "in2"}, {0.18, "RECOIL", "out"}, {0.9, "READY", "io"}}
local LAND_SC = {{0, "J_DOWN"}, {0.14, "J_SOFTLAND", "out"}, {0.8, "READY", "io"}}
-- v1.2 part tracks (see the header)
TRACKS.p_gatling = {{0, "$from"}, {0.35, "GAT_BRACE", "io"}, {1.35, "GAT_BRACE"}, {1.8, "READY", "io"}}
TRACKS.p_mortar = {{0, "$from"}, {0.45, "A_WIND", "io"}, {0.57, "MORTAR_KICK", "out5"}, {1.05, "A_WIND", "io"}, {1.55, "READY", "io"}}
TRACKS.p_spine = {{0, "$from"}, {0.35, "CURL", "io"}, {0.46, "BURST", "out5"}, {0.82, "BURST"}, {1.52, "READY", "io"}}
TRACKS.p_over = {{0, "$from"}, {0.55, "HISS_WIND", "io"}, {0.75, "ROAR", "out5"}, {1.2, "ROAR"}, {1.55, "SPIT_SET", "io"}, {2.0, "READY", "io"}}
local PART_STAMPS = {{"p_gatling", "DiloGatlingAt"}, {"p_mortar", "DiloMortarAt"}, {"p_spine", "DiloSpineAt"}, {"p_over", "DiloOverdriveAt"}}
-- v1.3 part tracks (see the header)
TRACKS.p_hiss = {{0, "$from"}, {0.45, "HISS_WIND", "io"}, {0.55, "HISS_BLAST", "out5"}, {0.9, "HISS_BLAST"}, {1.5, "READY", "io"}}
TRACKS.p_pump = {{0, "$from"}, {0.5, "PRIME", "io"}, {0.62, "JOLT", "out5"}, {1.07, "PROUD", "io"}, {2.02, "READY", "io"}}
TRACKS.p_jets = {{0, "$from"}, {0.3, "DASH_LOW", "io"}, {0.38, "DASH_GO", "out5"}, {0.62, "DASH_GO"}, {0.84, "DASH_SKID", "out"},
	{1.52, "READY", "io"}}
table.insert(PART_STAMPS, {"p_hiss", "DiloHissAt"})
table.insert(PART_STAMPS, {"p_pump", "DiloPumpAt"})
table.insert(PART_STAMPS, {"p_jets", "DiloJetsAt"})
-- v1.4: the instant jets track + the owner's press
TRACKS.p_jets_i = {{0, "$from"}, {0.06, "DASH_GO", "out5"}, {0.32, "DASH_GO"}, {0.54, "DASH_SKID", "out"}, {1.2, "READY", "io"}}
table.insert(PART_STAMPS, {"p_jets", "DiloJetsPredictedAt"})
local function jetsInstant(model)
	if model:GetAttribute("DiloJetsInstantPoseEnabled") == false then return false end
	local d = model:GetAttribute("DiloJetsDelay")
	return typeof(d) ~= "number" or d < 0.05
end
local function partPosesOn(model) return model:GetAttribute("DiloPartPosesEnabled") ~= false end
local partSeen = nil -- v1.2: [stamp attribute] = last seen value
local function cobraOn(model) return model:GetAttribute("DiloCobraStrikeEnabled") ~= false end
local function flareOn(model) return model:GetAttribute("DiloHoodFlareEnabled") ~= false end
local function springOn(model) return model:GetAttribute("DiloSpringCoilEnabled") ~= false end
TRACKS.spit_tap = {{0, "$from"}, {0.05, "FLARE_COIL", "io"}, {0.1, "THRUST", "in2"}, {0.22, "RECOIL", "out"}, {0.6, "READY", "io"}} -- v1.5
-- v1.6 rework tracks (see the header). RW.<track> = {film frame, key, ease}; the frames become seconds when the track starts
-- (novaTrack / blastTrack / wakeTrack below). Every pose is symmetric (BOTH).
local RW = {}
-- p_nova (a_rw_nova_A.py: press f16, ring 1 f26, ring 2 f36). NVnn = the film's pose at frame nn (fitted through the springs).
KEYS.NV20 = BOTH({RootJoint = {-5.9, 0, 0}, Neck = {-7, 0, 0}, Head = {7.3, 0, 0}, Jaw = {-1.2, 0, 0},
	ArmL = {17.5, 0, 0}, Tail1 = {-3.4, 0, 0}, Tail2 = {-1.9, 0, 0}, Tail3 = {-0.2, 0, 0},
	Tail4 = {1.1, 0, 0}, Tail5 = {1.9, 0, 0}, LegL = {14.5, 0, 0}, KneeL = {-16.1, 0, 0},
	AnkleL = {7.2, 0, 0}})
KEYS.NV23 = BOTH({RootJoint = {-7.1, 0, 0}, Neck = {-9.1, 0, 0}, Head = {8.9, 0, 0}, Jaw = {-5.2, 0, 0},
	ArmL = {24.2, 0, 0}, Tail1 = {-6.4, 0, 0}, Tail2 = {-7.8, 0, 0}, Tail3 = {-7.6, 0, 0},
	Tail4 = {-5.6, 0, 0}, Tail5 = {-3.8, 0, 0}, LegL = {18.6, 0, 0}, KneeL = {-20.8, 0, 0},
	AnkleL = {9.3, 0, 0}})
KEYS.NV25 = BOTH({RootJoint = {-7.2, 0, 0}, Neck = {-8.6, 0, 0}, Head = {8.8, 0, 0}, Jaw = {-7.2, 0, 0},
	ArmL = {22.7, 0, 0}, Tail1 = {-5.5, -0.1, 0}, Tail2 = {-6.7, -0.1, 0}, Tail3 = {-8.8, 0, 0},
	Tail4 = {-11.8, -0.1, 0}, Tail5 = {-12.3, -0.1, 0}, LegL = {17.8, 0, 0}, KneeL = {-19.3, 0, 0},
	AnkleL = {8.7, 0, 0}})
KEYS.NV26 = BOTH({RootJoint = {-3.8, 0, 0}, Neck = {-10.8, 0, 0}, Head = {10.2, 0, 0}, Jaw = {-35.4, 0, 0},
	ArmL = {30.8, 0, 0}, Tail1 = {-7, -0.2, 0}, Tail2 = {-8.7, -0.3, 0}, Tail3 = {-9, -0.2, 0},
	Tail4 = {-9.7, -0.2, 0}, Tail5 = {-10.5, -0.2, 0}, LegL = {17.5, 0, 0}, KneeL = {-22.8, 0, 0},
	AnkleL = {10.3, 0, 0}})
KEYS.NV27 = BOTH({RootJoint = {4.2, 0, 0}, Neck = {-0.7, 0, 0}, Head = {7.2, 0, 0}, Jaw = {-28.5, 0, 0},
	ArmL = {37.3, 0, 0}, Tail1 = {0.1, 1.3, 0}, Tail2 = {-6.6, -0.1, 0}, Tail3 = {-9.8, -0.6, 0},
	Tail4 = {-12.7, -0.6, -0.1}, Tail5 = {-19.2, -1, -0.1}, LegL = {13.6, 0, 0}, KneeL = {-32.2, 0, 0},
	AnkleL = {14.5, 0, 0}})
KEYS.NV29 = BOTH({RootJoint = {-3.8, 0, 0}, Neck = {-0.2, 0, 0}, Head = {-0.6, 0, 0}, Jaw = {-32.4, 0, 0},
	ArmL = {30.6, 0, 0}, Tail1 = {1.3, 3.3, 0.1}, Tail2 = {3.1, 2.8, 0.1}, Tail3 = {-2.2, 1, 0.1},
	Tail4 = {-4.9, 0, 0}, Tail5 = {-13.5, -1.4, -0.1}, LegL = {16.6, 0, 0}, KneeL = {-24.2, 0, 0},
	AnkleL = {10.9, 0, 0}})
KEYS.NV31 = BOTH({RootJoint = {-3.4, 0, 0}, Neck = {-3.3, 0, 0}, Head = {5, 0, 0}, Jaw = {-31.9, 0, 0},
	ArmL = {30.2, 0, 0}, Tail1 = {-4.1, 3.1, -0.1}, Tail2 = {-1.9, 4.5, 0}, Tail3 = {4.9, 5.1, 0.2},
	Tail4 = {11.3, 3.8, 0.4}, Tail5 = {5.8, 1, 0}, LegL = {16.6, 0, 0}, KneeL = {-24, 0, 0},
	AnkleL = {10.8, 0, 0}})
KEYS.NV33 = BOTH({RootJoint = {-4.9, 0, 0}, Neck = {-4.3, 0, 0}, Head = {4, 0, 0}, Jaw = {-32, 0, 0},
	ArmL = {27.6, 0, 0}, Tail1 = {-1, 2.8, -0.1}, Tail2 = {-5.4, 3.4, -0.3}, Tail3 = {-6.8, 5.3, -0.2},
	Tail4 = {2.9, 7.7, 0.1}, Tail5 = {13.5, 8.6, 0.5}, LegL = {17.2, 0, 0}, KneeL = {-22.4, 0, 0},
	AnkleL = {10.1, 0, 0}})
KEYS.NV35 = BOTH({RootJoint = {-5.8, 0, 0}, Neck = {-5.8, 0, 0}, Head = {6.2, 0, 0}, Jaw = {-32, 0, 0},
	ArmL = {26.1, 0, 0}, Tail1 = {-3.9, 1.8, -0.1}, Tail2 = {-1.5, 2.9, -0.1}, Tail3 = {-7, 3.1, -0.5},
	Tail4 = {-18.4, 5.6, -0.6}, Tail5 = {13.5, 11.2, 0.4}, LegL = {17.5, 0, 0}, KneeL = {-21.4, 0, 0},
	AnkleL = {9.6, 0, 0}})
KEYS.NV36 = BOTH({RootJoint = {-3.3, 0, 0}, Neck = {-7.1, 0, 0}, Head = {7, 0, 0}, Jaw = {-32.1, 0, 0},
	ArmL = {30.7, 0, 0}, Tail1 = {-4.2, 1.6, -0.1}, Tail2 = {-4.4, 3.2, -0.2}, Tail3 = {-2.7, 4.3, -0.2},
	Tail4 = {-5.2, 4.7, -0.4}, Tail5 = {-10.5, 6.2, -0.2}, LegL = {16.9, 0, 0}, KneeL = {-23, 0, 0},
	AnkleL = {10.4, 0, 0}})
KEYS.NV37 = BOTH({RootJoint = {1.2, 0, 0}, Neck = {-1.5, 0, 0}, Head = {5.2, 0, 0}, Jaw = {-31.9, 0, 0},
	ArmL = {35, 0, 0}, Tail1 = {0.9, -0.5, 0}, Tail2 = {-4.7, 1.8, 0}, Tail3 = {-5.2, 3, -0.1},
	Tail4 = {-6.7, 3.1, -0.5}, Tail5 = {-20.8, 5.1, -1.3}, LegL = {14.6, 0, 0}, KneeL = {-28.8, 0, 0},
	AnkleL = {13, 0, 0}})
KEYS.NV39 = BOTH({RootJoint = {-3.8, 0, 0}, Neck = {-1.7, 0, 0}, Head = {1.9, 0, 0}, Jaw = {-32.2, 0, 0},
	ArmL = {30.2, 0, 0}, Tail1 = {-0.5, -3.2, 0}, Tail2 = {2.7, -2.3, -0.1}, Tail3 = {-0.8, 0.1, 0},
	Tail4 = {-3.1, 1.4, 0}, Tail5 = {-15.9, 0.4, -0.7}, LegL = {16.6, 0, 0}, KneeL = {-23.6, 0, 0},
	AnkleL = {10.6, 0, 0}})
KEYS.NV42 = BOTH({RootJoint = {-2.5, 0, 0}, Neck = {-5.5, 0, 0}, Head = {5.1, 0, 0}, Jaw = {-31.5, 0, 0},
	ArmL = {28.2, 0, 0}, Tail1 = {-3.2, -3.9, 0.2}, Tail2 = {-4.4, -4.8, 0.2}, Tail3 = {1.8, -5.5, 0},
	Tail4 = {3.7, -4.5, 0.1}, Tail5 = {7.2, -5.7, 0.5}, LegL = {14.8, 0, 0}, KneeL = {-22.1, 0, 0},
	AnkleL = {9.9, 0, 0}})
KEYS.NV44 = BOTH({RootJoint = {-3.9, 0, 0}, Neck = {-8.4, 0, 0}, Head = {6.6, 0, 0}, Jaw = {-34, 0, 0},
	ArmL = {25.8, 0, 0}, Tail1 = {-0.5, -3.2, 0}, Tail2 = {-2.5, -4.2, 0.3}, Tail3 = {-8.1, -4.9, 0.4},
	Tail4 = {-2.2, -6.7, 0.1}, Tail5 = {3.7, -7.4, 0.5}, LegL = {14.8, 0, 0}, KneeL = {-20.1, 0, 0},
	AnkleL = {9, 0, 0}})
KEYS.NV46 = BOTH({RootJoint = {-4.8, 0, 0}, Neck = {-8.5, 0, 0}, Head = {9, 0, 0}, Jaw = {-25.3, 0, 0},
	ArmL = {23.8, 0, 0}, Tail1 = {-1.8, -1.7, 0.1}, Tail2 = {-0.7, -3.4, 0}, Tail3 = {-1.9, -4.5, 0.2},
	Tail4 = {-9.5, -5.3, 0.6}, Tail5 = {-4, -7.9, 0.5}, LegL = {14.9, 0, 0}, KneeL = {-18.4, 0, 0},
	AnkleL = {8.3, 0, 0}})
KEYS.NV48 = BOTH({RootJoint = {-5.7, 0, 0}, Neck = {-7.4, 0, 0}, Head = {8.1, 0, 0}, Jaw = {-3, 0, 0},
	ArmL = {21.2, 0, 0}, Tail1 = {-2.1, 0.1, 0}, Tail2 = {-2.4, -1.2, 0.1}, Tail3 = {-0.5, -2.5, 0},
	Tail4 = {-0.8, -2.9, 0}, Tail5 = {-9.6, -3.1, 0.5}, LegL = {14.7, 0, 0}, KneeL = {-16.4, 0, 0},
	AnkleL = {7.4, 0, 0}})
KEYS.NV51 = BOTH({RootJoint = {-5.4, 0, 0}, Neck = {-4.5, 0, 0}, Head = {4.9, 0, 0}, Jaw = {-6.7, 0, 0},
	ArmL = {17.2, 0, 0}, Tail1 = {-3.1, 1.8, -0.1}, Tail2 = {-3.3, 1.3, -0.1}, Tail3 = {-4, 0.4, 0},
	Tail4 = {-2.3, -0.2, 0}, Tail5 = {0.2, 1.8, -0.3}, LegL = {12.8, 0, 0}, KneeL = {-13.4, 0, 0},
	AnkleL = {6, 0, 0}})
KEYS.NV55 = BOTH({RootJoint = {-2.7, 0, 0}, Neck = {-2.2, 0, 0}, Head = {1.9, 0, 0}, Jaw = {-5.6, 0, 0},
	ArmL = {11.3, 0, 0}, Tail1 = {-4.1, 1.7, -0.1}, Tail2 = {-5, 2.5, -0.2}, Tail3 = {-5.4, 2.9, -0.3},
	Tail4 = {-6.6, 2.8, -0.4}, Tail5 = {-7.9, 3.7, -0.6}, LegL = {7.9, 0, 0}, KneeL = {-9.2, 0, 0},
	AnkleL = {4.1, 0, 0}})
KEYS.NV60 = BOTH({RootJoint = {-0.6, 0, 0}, Neck = {-1.8, 0, 0}, Head = {1.9, 0, 0}, Jaw = {-6.5, 0, 0},
	ArmL = {4.5, 0, 0}, Tail1 = {-2, -0.5, 0}, Tail2 = {-3.5, -0.1, 0}, Tail3 = {-5, 0.6, 0},
	Tail4 = {-6.2, 0.9, -0.1}, Tail5 = {-7.3, -0.7, 0}, LegL = {3, 0, 0}, KneeL = {-4.3, 0, 0},
	AnkleL = {1.9, 0, 0}})
KEYS.NV66 = BOTH({RootJoint = {-0.2, 0, 0}, Neck = {-0.1, 0, 0}, Head = {-0.1, 0, 0}, Jaw = {-4.6, 0, 0},
	ArmL = {0.1, 0, 0}, Tail1 = {0.4, -0.5, 0}, Tail2 = {0.3, -0.9, 0}, Tail3 = {-0.1, -1.2, 0},
	Tail4 = {-0.6, -1.2, 0}, Tail5 = {-0.7, -0.8, -0.1}, LegL = {0.3, 0, 0}, KneeL = {-0.2, 0, 0},
	AnkleL = {0.1, 0, 0}})
RW.p_nova = {{16, "$from"}, {20, "NV20", "io"}, {23, "NV23", "io"}, {25, "NV25", "io"}, {26, "NV26", "io"},
	{27, "NV27", "out"}, {29, "NV29", "io"}, {31, "NV31", "io"}, {33, "NV33", "io"}, {35, "NV35", "io"},
	{36, "NV36", "io"}, {37, "NV37", "out"}, {39, "NV39", "io"}, {42, "NV42", "io"}, {44, "NV44", "io"},
	{46, "NV46", "io"}, {48, "NV48", "io"}, {51, "NV51", "io"}, {55, "NV55", "io"}, {60, "NV60", "io"},
	{66, "NV66", "io"}, {78, "READY", "io"}}
-- p_blast (a_rw_blast_A.py: press f20, jolt f35). BLnn = the film's pose at frame nn (fitted through the springs).
KEYS.BL24 = BOTH({RootJoint = {-2.7, 0, 0}, Neck = {-2.9, 0, 0}, Head = {-2.9, 0, 0}, ArmL = {-5.8, 0, -0.1},
	Tail1 = {-1.8, 0, 0}, Tail2 = {-1.1, 0, 0}, Tail3 = {-0.6, 0, 0}, Tail4 = {-0.2, 0, 0},
	Tail5 = {0.1, 0, 0}, LegL = {6.1, 0, 0}, KneeL = {-6.5, 0, 0}, AnkleL = {2.9, 0, 0}})
KEYS.BL28 = BOTH({RootJoint = {-7.6, 0, 0}, Neck = {-8.8, 0, 0}, Head = {-6.8, 0, 0}, ArmL = {-17.1, 0.1, 0.3},
	Tail1 = {-5.2, 0, 0}, Tail2 = {-4.4, 0, 0}, Tail3 = {-3.8, 0, 0}, Tail4 = {-3.3, 0, 0},
	Tail5 = {-3, 0, 0}, LegL = {16.7, 0, 0}, KneeL = {-17.4, 0, 0}, AnkleL = {7.8, 0, 0}})
KEYS.BL31 = BOTH({RootJoint = {-9.5, 0, 0}, Neck = {-11.2, 0, 0}, Head = {-9.8, 0, 0}, ArmL = {-23.4, -0.1, -0.2},
	Tail1 = {-8.1, 0, 0}, Tail2 = {-7.3, 0, 0}, Tail3 = {-6.7, 0, 0}, Tail4 = {-6.6, 0, 0},
	Tail5 = {-7.7, 0, 0}, LegL = {23.1, 0, 0}, KneeL = {-24.3, 0, 0}, AnkleL = {10.9, 0, 0}})
KEYS.BL34 = BOTH({RootJoint = {-10, 0, 0}, Neck = {-12, 0, 0}, Head = {-10, 0, 0}, ArmL = {-25, 0, 0},
	Tail1 = {-8.8, 0, 0}, Tail2 = {-8.3, 0, 0}, Tail3 = {-7.5, 0, 0}, Tail4 = {-6.6, 0, 0},
	Tail5 = {-5.5, 0, 0}, LegL = {23.6, 0, 0}, KneeL = {-24.8, 0, 0}, AnkleL = {11.2, 0, 0}})
KEYS.BL35 = BOTH({RootJoint = {28.6, 0, 0}, Neck = {32, 0, 0}, Head = {12.9, 0, 0}, ArmL = {89.3, 37.2, -25.8},
	Tail1 = {-4.5, 0, 0}, Tail2 = {-9.6, 0, 0}, Tail3 = {-10.7, 0, 0}, Tail4 = {-10.4, 0, 0},
	Tail5 = {-9.2, 0, 0}, LegL = {-27.5, 0, 0}, KneeL = {1.9, 0, 0}, AnkleL = {-0.9, 0, 0}})
KEYS.BL36 = BOTH({RootJoint = {18.8, 0, 0}, Neck = {14.1, 0, 0}, Head = {46, 0, 0}, Jaw = {-16.8, 0, 0},
	ArmL = {41.5, 30.2, 7.6}, Tail1 = {14.1, 0, 0}, Tail2 = {3.1, 0, 0}, Tail3 = {-4, 0, 0},
	Tail4 = {-6.9, 0, 0}, Tail5 = {-6.4, 0, 0}, LegL = {-23.6, 0, 0}, KneeL = {8.7, 0, 0},
	AnkleL = {-3.9, 0, 0}})
KEYS.BL37 = BOTH({RootJoint = {14.3, 0, 0}, Neck = {15.7, 0, 0}, Head = {21.5, 0, 0}, Jaw = {-31.6, 0, 0},
	ArmL = {56.1, 27, -21}, Tail1 = {14.8, 0, 0}, Tail2 = {11.4, 0, 0}, Tail3 = {3.6, 0, 0},
	Tail4 = {-2, 0, 0}, Tail5 = {-3, 0, 0}, LegL = {-15.9, 0, 0}, KneeL = {1.2, 0, 0}, AnkleL = {-0.5, 0, 0}})
KEYS.BL38 = BOTH({RootJoint = {15.8, 0, 0}, Neck = {18.7, 0, 0}, Head = {25.8, 0, 0}, Jaw = {-31.6, 0, 0},
	ArmL = {55.5, 30.1, -8.8}, Tail1 = {4.4, 0, 0}, Tail2 = {16.1, 0, 0}, Tail3 = {16, 0, 0},
	Tail4 = {11.4, 0, 0}, Tail5 = {7.2, 0, 0}, LegL = {-17.6, 0, 0}, KneeL = {3.3, 0, 0},
	AnkleL = {-1.5, 0, 0}})
KEYS.BL40 = BOTH({RootJoint = {16.1, 0, 0}, Neck = {18, 0, 0}, Head = {33, 0, 0}, Jaw = {-34.3, 0, 0},
	ArmL = {54.2, 29, -11.6}, Tail1 = {6, 0, 0}, Tail2 = {1.4, 0, 0}, Tail3 = {11.3, 0, 0},
	Tail4 = {17.7, 0, 0}, Tail5 = {17.2, 0, 0}, LegL = {-17.8, 0, 0}, KneeL = {3.2, 0, 0},
	AnkleL = {-1.4, 0, 0}})
KEYS.BL42 = BOTH({RootJoint = {16, 0, 0}, Neck = {17.9, 0, 0}, Head = {24.6, 0, 0}, Jaw = {-33.8, 0, 0},
	ArmL = {54.2, 29, -11.1}, Tail1 = {2.8, 0, 0}, Tail2 = {4.2, 0, 0}, Tail3 = {-4, 0, 0},
	Tail4 = {1.2, 0, 0}, Tail5 = {14.4, 0, 0}, LegL = {-17.8, 0, 0}, KneeL = {3.4, 0, 0},
	AnkleL = {-1.5, 0, 0}})
KEYS.BL43 = BOTH({RootJoint = {16.4, 0, 0}, Neck = {18, 0, 0}, Head = {19.6, 0, 0}, Jaw = {-34.1, 0, 0},
	ArmL = {54.3, 29.1, -11.3}, Tail1 = {-2.4, 0, 0}, Tail2 = {2.4, 0, 0}, Tail3 = {2.3, 0, 0},
	Tail4 = {-1.2, 0, 0}, Tail5 = {4.3, 0, 0}, LegL = {-16.7, 0, 0}, KneeL = {0.4, 0, 0},
	AnkleL = {-0.2, 0, 0}})
KEYS.BL44 = BOTH({RootJoint = {13.4, 0, 0}, Neck = {18, 0, 0}, Head = {22.8, 0, 0}, Jaw = {-34, 0, 0},
	ArmL = {54.3, 29.1, -11.2}, Tail1 = {-1.5, 0, 0}, Tail2 = {-2.8, 0, 0}, Tail3 = {-0.9, 0, 0},
	Tail4 = {-5.1, 0, 0}, Tail5 = {-7.9, 0, 0}, LegL = {-8.2, 0, 0}, KneeL = {-10.4, 0, 0},
	AnkleL = {4.7, 0, 0}})
KEYS.BL46 = BOTH({RootJoint = {11.7, 0, 0}, Neck = {17.6, 0, 0}, Head = {24.3, 0, 0}, Jaw = {-34, 0, 0},
	ArmL = {53.3, 28.4, -11.5}, Tail1 = {-1.5, 0, 0}, Tail2 = {-0.1, 0, 0}, Tail3 = {-0.8, 0, 0},
	Tail4 = {-4.2, 0, 0}, Tail5 = {-13.7, 0, 0}, LegL = {-9, 0, 0}, KneeL = {-4.8, 0, 0},
	AnkleL = {2.2, 0, 0}})
KEYS.BL49 = BOTH({RootJoint = {11.7, 0, 0}, Neck = {15.4, 0, 0}, Head = {23.2, 0, 0}, Jaw = {-33.9, 0, 0},
	ArmL = {46.4, 23.7, -13.1}, Tail1 = {-2.5, 0, 0}, Tail2 = {-2.4, 0, 0}, Tail3 = {-0.4, 0, 0},
	Tail4 = {2.9, 0, 0}, Tail5 = {1.8, 0, 0}, LegL = {-11, 0, 0}, KneeL = {-1.5, 0, 0}, AnkleL = {0.7, 0, 0}})
KEYS.BL53 = BOTH({RootJoint = {8.1, 0, 0}, Neck = {10.6, 0, 0}, Head = {17.8, 0, 0}, Jaw = {-34.3, 0, 0},
	ArmL = {32.5, 13.8, -12.9}, Tail1 = {-1.3, 0, 0}, Tail2 = {-1.6, 0, 0}, Tail3 = {-2.4, 0, 0},
	Tail4 = {-2.5, 0, 0}, Tail5 = {2.5, 0, 0}, LegL = {-8.2, 0, 0}})
KEYS.BL57 = BOTH({RootJoint = {3.8, 0, 0}, Neck = {5.2, 0, 0}, Head = {9.7, 0, 0}, Jaw = {-0.1, 0, 0},
	ArmL = {16.6, 4.8, -8.2}, Tail1 = {-0.9, 0, 0}, Tail2 = {-0.9, 0, 0}, Tail3 = {-0.8, 0, 0},
	Tail4 = {-1.2, 0, 0}, Tail5 = {-3.2, 0, 0}, LegL = {-4, 0, 0}})
KEYS.BL61 = BOTH({RootJoint = {0.3, 0, 0}, Neck = {1, 0, 0}, Head = {2.2, 0, 0}, ArmL = {3.4, 0.6, -1.8},
	Tail1 = {-0.5, 0, 0}, Tail2 = {-0.6, 0, 0}, Tail3 = {-0.7, 0, 0}, Tail4 = {-0.7, 0, 0},
	Tail5 = {-0.4, 0, 0}, LegL = {-0.3, 0, 0}, KneeL = {-0.2, 0, 0}, AnkleL = {0.1, 0, 0}})
KEYS.BL66 = BOTH({RootJoint = {-0.2, 0, 0}, Neck = {-0.1, 0, 0}, Head = {-0.3, 0, 0}, ArmL = {-0.3, 0, 0.1},
	Tail1 = {-0.3, 0, 0}, Tail2 = {-0.3, 0, 0}, Tail3 = {-0.3, 0, 0}, Tail4 = {-0.4, 0, 0},
	Tail5 = {-0.6, 0, 0}, LegL = {0.3, 0, 0}, KneeL = {-0.2, 0, 0}, AnkleL = {0.1, 0, 0}})
RW.p_blast = {{20, "$from"}, {24, "BL24", "io"}, {28, "BL28", "lin"}, {31, "BL31", "lin"}, {34, "BL34", "io"},
	{35, "BL35", "out5"}, {36, "BL36", "out"}, {37, "BL37", "io"}, {38, "BL38", "io"}, {40, "BL40", "io"},
	{42, "BL42", "io"}, {43, "BL43", "io"}, {44, "BL44", "io"}, {46, "BL46", "io"}, {49, "BL49", "io"},
	{53, "BL53", "io"}, {57, "BL57", "io"}, {61, "BL61", "io"}, {66, "BL66", "io"}, {74, "READY", "io"}}
-- p_wake (a_rw_wake_A.py: press / burst f22, dash f22 - f29, brake f28 - f31). WKnn = the film's pose at frame nn (fitted).
KEYS.WK22 = BOTH({RootJoint = {-17.5, 0, 0}, Neck = {-9.5, 0, 0}, Head = {6.3, 0, 0}, ArmL = {2, 0, 0},
	Tail1 = {2.3, 0, 0}, Tail2 = {-0.2, 0, 0}, Tail3 = {-0.4, 0, 0}, Tail4 = {-0.3, 0, 0},
	Tail5 = {0.5, 0, 0}, LegL = {39.5, 0, 0}, KneeL = {-51.4, 0, 0}, AnkleL = {15.1, 0, 0}})
KEYS.WK23 = BOTH({RootJoint = {-28, 0, 0}, Neck = {-4.1, 0, 0}, Head = {12.6, 0, 0}, ArmL = {-16.6, 0, 0},
	Tail1 = {2.1, 0, 0}, Tail2 = {1.9, 0, 0}, Tail3 = {1.1, 0, 0}, Tail4 = {1, 0, 0}, Tail5 = {2, 0, 0},
	LegL = {-22.5, 0, 0}, KneeL = {37.7, 0, 0}, AnkleL = {-56.8, 0, 0}})
KEYS.WK24 = BOTH({RootJoint = {-17.6, 0, 0}, Neck = {-5.5, 0, 0}, Head = {18.2, 0, 0}, ArmL = {-30.7, 0, 0},
	Tail1 = {0.6, 0, 0}, Tail2 = {2.5, 0, 0}, Tail3 = {2.8, 0, 0}, Tail4 = {2.5, 0, 0},
	Tail5 = {2.7, 0, 0}, LegL = {-12.6, 0, 0}, KneeL = {26.7, 0, 0}, AnkleL = {-44, 0, 0}})
KEYS.WK25 = BOTH({RootJoint = {-18.9, 0, 0}, Neck = {-13.5, 0, 0}, Head = {21, 0, 0}, Jaw = {-1.4, 0, 0},
	ArmL = {-33.6, 0, 0}, Tail1 = {-2.5, 0, 0}, Tail2 = {1.7, 0, 0}, Tail3 = {2.4, 0, 0},
	Tail4 = {3.1, 0, 0}, Tail5 = {2.7, 0, 0}, LegL = {-17.5, 0, 0}, KneeL = {30.1, 0, 0},
	AnkleL = {-47.6, 0, 0}})
KEYS.WK26 = BOTH({RootJoint = {-15.8, 0, 0}, Neck = {-17.4, 0, 0}, Head = {16.8, 0, 0}, Jaw = {-2.9, 0, 0},
	ArmL = {-35.3, 0, 0}, Tail1 = {-4.8, 0, 0}, Tail2 = {-2.3, 0, 0}, Tail3 = {1.1, 0, 0},
	Tail4 = {1.7, 0, 0}, Tail5 = {1.5, 0, 0}, LegL = {-23.6, 0, 0}, KneeL = {27.2, 0, 0},
	AnkleL = {-44.3, 0, 0}})
KEYS.WK27 = BOTH({RootJoint = {-4.6, 0, 0}, Neck = {-20.5, 0, 0}, Head = {12.9, 0, 0}, Jaw = {-2.5, 0, 0},
	ArmL = {-31.3, 0, 0}, Tail1 = {-7.1, 0, 0}, Tail2 = {-4.7, 0, 0}, Tail3 = {-3.6, 0, 0},
	Tail4 = {-0.6, 0, 0}, Tail5 = {-2.5, 0, 0}, LegL = {19, 0, 0}, KneeL = {0.4, 0, 0},
	AnkleL = {-22.5, 0, 0}})
KEYS.WK28 = BOTH({RootJoint = {15.3, 0, 0}, Neck = {-24.2, 0, 0}, Head = {7.5, 0, 0}, Jaw = {-1.9, 0, 0},
	ArmL = {-19.1, 0, 0}, Tail1 = {-11.2, 0, 0}, Tail2 = {-7.3, 0, 0}, Tail3 = {-7.5, 0, 0},
	Tail4 = {-6.8, 0, 0}, Tail5 = {-5.8, 0, 0}, LegL = {43.4, 0, 0}, KneeL = {-33.9, 0, 0},
	AnkleL = {7.5, 0, 0}})
KEYS.WK29 = BOTH({RootJoint = {21, 0, 0}, Neck = {-30.7, 0, 0}, Head = {-0.7, 0, 0}, Jaw = {-1.3, 0, 0},
	ArmL = {8, 0, 0}, Tail1 = {-15.8, 0, 0}, Tail2 = {-11.4, 0, 0}, Tail3 = {-11.1, 0, 0},
	Tail4 = {-12.1, 0, 0}, Tail5 = {-12.5, 0, 0}, LegL = {16.3, 0, 0}, KneeL = {-43, 0, 0},
	AnkleL = {17.1, 0, 0}})
KEYS.WK30 = BOTH({RootJoint = {15.4, 0, 0}, Neck = {-37.2, 0, 0}, Head = {-10.8, 0, 0}, Jaw = {-2.8, 0, 0},
	ArmL = {40.9, 0, 0}, Tail1 = {-18, 0, 0}, Tail2 = {-15.9, 0, 0}, Tail3 = {-14.7, 0, 0},
	Tail4 = {-15.8, 0, 0}, Tail5 = {-17.4, 0, 0}, LegL = {17.9, 0, 0}, KneeL = {-61.2, 0, 0},
	AnkleL = {27.7, 0, 0}})
KEYS.WK31 = BOTH({RootJoint = {13.6, 0, 0}, Neck = {-36.8, 0, 0}, Head = {-19, 0, 0}, Jaw = {-5.6, 0, 0},
	ArmL = {63.6, 0, 0}, Tail1 = {-16.4, 0, 0}, Tail2 = {-18.2, 0, 0}, Tail3 = {-17.9, 0, 0},
	Tail4 = {-18.2, 0, 0}, Tail5 = {-20.4, 0, 0}, LegL = {16.7, 0, 0}, KneeL = {-60.3, 0, 0},
	AnkleL = {28.4, 0, 0}})
KEYS.WK32 = BOTH({RootJoint = {9.9, 0, 0}, Neck = {-29.5, 0, 0}, Head = {-20.8, 0, 0}, Jaw = {-6.3, 0, 0},
	ArmL = {70.9, 0, 0}, Tail1 = {-12, 0, 0}, Tail2 = {-15.7, 0, 0}, Tail3 = {-17.8, 0, 0},
	Tail4 = {-17.9, 0, 0}, Tail5 = {-19.3, 0, 0}, LegL = {16.6, 0, 0}, KneeL = {-49, 0, 0},
	AnkleL = {22.6, 0, 0}})
KEYS.WK33 = BOTH({RootJoint = {5.9, 0, 0}, Neck = {-19.8, 0, 0}, Head = {-16.9, 0, 0}, Jaw = {-3.9, 0, 0},
	ArmL = {65.5, 0, 0}, Tail1 = {-7.4, 0, 0}, Tail2 = {-9.6, 0, 0}, Tail3 = {-13, 0, 0},
	Tail4 = {-14.8, 0, 0}, Tail5 = {-15.4, 0, 0}, LegL = {16.5, 0, 0}, KneeL = {-40.6, 0, 0},
	AnkleL = {18.3, 0, 0}})
KEYS.WK34 = BOTH({RootJoint = {3.4, 0, 0}, Neck = {-9.2, 0, 0}, Head = {-11.4, 0, 0}, Jaw = {-0.5, 0, 0},
	ArmL = {49.1, 0, 0}, Tail1 = {-3.8, 0, 0}, Tail2 = {-4.4, 0, 0}, Tail3 = {-5.6, 0, 0},
	Tail4 = {-8.8, 0, 0}, Tail5 = {-9.8, 0, 0}, LegL = {16.2, 0, 0}, KneeL = {-33.4, 0, 0},
	AnkleL = {14.6, 0, 0}})
KEYS.WK35 = BOTH({RootJoint = {2.5, 0, 0}, Neck = {-0.4, 0, 0}, Head = {-5.8, 0, 0}, Jaw = {-0.7, 0, 0},
	ArmL = {29.3, 0, 0}, Tail1 = {-0.8, 0, 0}, Tail2 = {-0.7, 0, 0}, Tail3 = {0.3, 0, 0},
	Tail4 = {-0.9, 0, 0}, Tail5 = {-3.2, 0, 0}, LegL = {15.3, 0, 0}, KneeL = {-30.2, 0, 0},
	AnkleL = {13.2, 0, 0}})
KEYS.WK36 = BOTH({RootJoint = {2, 0, 0}, Neck = {7, 0, 0}, Jaw = {-0.1, 0, 0}, ArmL = {7.3, 0, 0}, Tail1 = {1.7, 0, 0},
	Tail2 = {2.3, 0, 0}, Tail3 = {6, 0, 0}, Tail4 = {11.4, 0, 0}, Tail5 = {16.5, 0, 0},
	LegL = {13.7, 0, 0}, KneeL = {-26.8, 0, 0}, AnkleL = {11.7, 0, 0}})
KEYS.WK38 = BOTH({RootJoint = {1.4, 0, 0}, Neck = {9.8, 0, 0}, Head = {3.7, 0, 0}, ArmL = {-17.1, 0, 0},
	Tail1 = {1.5, 0, 0}, Tail2 = {2.6, 0, 0}, Tail3 = {3.2, 0, 0}, Tail4 = {9.5, 0, 0},
	Tail5 = {17.8, 0, 0}, LegL = {10.4, 0, 0}, KneeL = {-20, 0, 0}, AnkleL = {8.6, 0, 0}})
KEYS.WK40 = BOTH({RootJoint = {0.7, 0, 0}, Neck = {4, 0, 0}, Head = {1.9, 0, 0}, ArmL = {-17.3, 0, 0},
	Tail1 = {0.5, 0, 0}, Tail2 = {3, 0, 0}, Tail3 = {0.5, 0, 0}, Tail4 = {-2.3, 0, 0}, Tail5 = {3.6, 0, 0},
	LegL = {9.1, 0, 0}, KneeL = {-17.2, 0, 0}, AnkleL = {7.5, 0, 0}})
KEYS.WK42 = BOTH({RootJoint = {0.6, 0, 0}, Neck = {4, 0, 0}, Head = {2.5, 0, 0}, ArmL = {-16.2, 0, 0},
	Tail1 = {2.1, 0, 0}, Tail2 = {5.7, 0, 0}, Tail3 = {5.9, 0, 0}, Tail4 = {1.7, 0, 0},
	Tail5 = {-8.1, 0, 0}, LegL = {8.8, 0, 0}, KneeL = {-16.6, 0, 0}, AnkleL = {7.3, 0, 0}})
KEYS.WK45 = BOTH({RootJoint = {0.4, 0, 0}, Neck = {2.3, 0, 0}, Head = {1.4, 0, 0}, ArmL = {-11.2, 0, 0},
	Tail1 = {0.4, 0, 0}, Tail2 = {3.2, 0, 0}, Tail3 = {3.6, 0, 0}, Tail4 = {3.8, 0, 0},
	Tail5 = {0.2, 0, 0}, LegL = {5.9, 0, 0}, KneeL = {-11.2, 0, 0}, AnkleL = {4.9, 0, 0}})
KEYS.WK49 = BOTH({RootJoint = {0.1, 0, 0}, Neck = {0.5, 0, 0}, Head = {0.3, 0, 0}, ArmL = {-2.4, 0, 0},
	Tail1 = {0.2, 0, 0}, Tail2 = {0.8, 0, 0}, Tail3 = {0.9, 0, 0}, Tail4 = {1.2, 0, 0},
	Tail5 = {2.6, 0, 0}, LegL = {0.9, 0, 0}, KneeL = {-1.7, 0, 0}, AnkleL = {0.8, 0, 0}})
RW.p_wake = {{0, "$from"}, {22, "WK22", "out"}, {23, "WK23", "out"}, {24, "WK24", "lin"}, {25, "WK25", "lin"},
	{26, "WK26", "lin"}, {27, "WK27", "lin"}, {28, "WK28", "lin"}, {29, "WK29", "lin"}, {30, "WK30", "lin"},
	{31, "WK31", "lin"}, {32, "WK32", "lin"}, {33, "WK33", "lin"}, {34, "WK34", "lin"}, {35, "WK35", "lin"},
	{36, "WK36", "io"}, {38, "WK38", "io"}, {40, "WK40", "io"}, {42, "WK42", "io"}, {45, "WK45", "io"},
	{49, "WK49", "io"}, {55, "READY", "io"}}
-- the wind-up mode (DiloJetsDelay >= 0.05): the film's f22 load as it is, held through the delay
KEYS.WK_LOAD = BOTH({RootJoint = {-5, 0, 0}, Neck = {-3.8, 0, 0}, Head = {1.7, 0, 0}, ArmL = {1.3, 0, 0},
	Tail1 = {0.7, 0, 0}, LegL = {27, 0, 0}, KneeL = {-36, 0, 0}, AnkleL = {16, 0, 0}})
local RW_RING2 = {[37] = true, [39] = true} -- p_nova's ring-2 recoil keys (left out when DiloNovaRings is 1)
local RW_STATE = {p_nova = "nova", p_blast = "blast", p_wake = "wake"} -- DiloPoseState names
local RW_PLANT = {p_nova = true, p_blast = true} -- planted feet (the root push takes back the ankles' drift)
local LEG_JOINTS = {LegL = true, LegR = true, KneeL = true, KneeR = true, AnkleL = true, AnkleR = true}
local function reworkOn(model) return model:GetAttribute("DiloReworkPoseEnabled") ~= false end
table.insert(PART_STAMPS, {"p_nova", "DiloNovaAt"}) -- v1.6 (started only while reworkOn; p_wake rides p_jets' stamps)
table.insert(PART_STAMPS, {"p_blast", "DiloBlastAt"})
local function trackKey(model, kind)
	if kind == "spit" and model:GetAttribute("DiloSpitOnly") == true and model:GetAttribute("DiloSpitTapPoseEnabled") ~= false then
		return "spit_tap" -- v1.5
	end
	if kind == "bite" and cobraOn(model) then return "bite_cs" end
	if kind == "coil" and flareOn(model) then return "coil_hf" end
	if kind == "spit" and flareOn(model) then return "spit_hf" end
	if kind == "p_jets" and jetsInstant(model) then return "p_jets_i" end -- v1.4
	return kind
end
local SPIT_FRILL, LEAP_FRILL_FROM, LEAP_FRILL_AFTER = 0.75, 0.16, 0.32
local SAC_SPIT_OWN, SAC_SPIT_OTHER = 0.05, 0.12

local rad, sin, min, max, clamp = math.rad, math.sin, math.min, math.max, math.clamp
local EASE = {
	lin = function(u) return u end,
	io = function(u) return u * u * (3 - 2 * u) end,
	out = function(u) return 1 - (1 - u) ^ 3 end,
	["in"] = function(u) return u * u * u end,
	in2 = function(u) return u * u end,
	out5 = function(u) return 1 - (1 - u) ^ 5 end, -- v1.1
	back = function(u) local c = 1.9; return 1 + (c + 1) * (u - 1) ^ 3 + c * (u - 1) ^ 2 end,
}
local function rot(v) return CFrame.fromEulerAngles(rad(v[3]), rad(v[2]), rad(v[1]), Enum.RotationOrder.ZYX) end
DiloPose.rot = rot
local function num(v) return typeof(v) == "number" and v or nil end

-- v1.6: film frame <-> track seconds, from the stamps (see the header)
local function novaTime(f, W, G)
	if f <= 16 then return 0 end
	if f <= 26 then return (f - 16) / 10 * W end
	if f <= 36 then return W + (f - 26) / 10 * G end
	return W + G + (f - 36) / 24
end
local function novaFrame(t, W, G)
	if t <= W then return 16 + t / W * 10 end
	if t <= W + G then return 26 + (t - W) / G * 10 end
	return 36 + (t - W - G) * 24
end
local function blastTime(f, W)
	if f <= 20 then return 0 end
	if f <= 35 then return (f - 20) / 15 * W end
	return W + (f - 35) / 24
end
local function blastFrame(t, W)
	if t <= W then return 20 + t / W * 15 end
	return 35 + (t - W) * 24
end
local function wakeTime(f, tl, T) -- tl = the load's time (frame 22), T = DiloJetsTime (frames 22 .. 29)
	if f <= 0 then return 0 end
	if f <= 22 then return tl end
	if f <= 29 then return tl + (f - 22) / 7 * T end
	return tl + T + (f - 29) / 24
end
local function wakeFrame(t, tl, T)
	if t <= tl then return 22 * t / tl end
	if t <= tl + T then return 22 + (t - tl) / T * 7 end
	return 29 + (t - tl - T) * 24
end
-- p_wake's hover: the film's "hop" (studs at the x2 dilo) and "ground" (the ground lock's weight)
local WAKE_HOP = {{22, 0}, {23, 0.5}, {25, 1.3}, {27, 1.1}, {29, 0}}
local function wakeHop(f)
	if f <= WAKE_HOP[1][1] or f >= WAKE_HOP[#WAKE_HOP][1] then return 0 end
	for i = 2, #WAKE_HOP do
		local a, b = WAKE_HOP[i - 1], WAKE_HOP[i]
		if f <= b[1] then return a[2] + (b[2] - a[2]) * EASE.io((f - a[1]) / (b[1] - a[1])) end
	end
	return 0
end
local function wakeGround(f) return f < 22 and 1 or clamp((f - 27) / 3, 0, 1) end
local function wakeLegs(f) return 1 - EASE.io(clamp((f - 41) / 12, 0, 1)) end -- the track owns the legs until f41, then hands back
local function rwKeys(list, tf, skip)
	local k = {}
	for _, e in ipairs(list) do
		if not (skip and skip[e[1]]) then table.insert(k, {tf(e[1]), e[2], e[3]}) end
	end
	return k
end
local function novaTrack(model)
	local W = clamp(num(model:GetAttribute("DiloNovaWindup")) or 0.42, 0.1, 2)
	local G = clamp(num(model:GetAttribute("DiloNovaGap")) or 0.4, 0.05, 2)
	local one = (num(model:GetAttribute("DiloNovaRings")) or 2) < 2
	return rwKeys(RW.p_nova, function(f) return novaTime(f, W, G) end, one and RW_RING2 or nil), {W = W, G = G}
end
local function blastTrack(model)
	local W = clamp(num(model:GetAttribute("DiloBlastWindup")) or 0.62, 0.1, 2)
	return rwKeys(RW.p_blast, function(f) return blastTime(f, W) end), {W = W}
end
local function wakeTrack(model, isPress) -- isPress: the owner's press (the burst starts at once)
	local d0 = isPress and 0 or clamp(num(model:GetAttribute("DiloJetsDelay")) or 0, 0, 0.6)
	local T = clamp(num(model:GetAttribute("DiloJetsTime")) or 0.3, 0.1, 0.5)
	local tl = max(0.03, d0)
	local keys = rwKeys(RW.p_wake, function(f) return wakeTime(f, tl, T) end)
	if d0 >= 0.05 then keys[2] = {tl, "WK_LOAD", "io"} end -- the wind-up mode: the film's load, held through the delay
	return keys, {tl = tl, T = T}
end

-- a pose = {a = {joint = {p, y, r}}, fwd = studs}
local function keyPose(name) return {a = KEYS[name], fwd = FWD[name] or 0} end
local function mixP(A, B, u)
	local o = {}
	for k, va in pairs(A.a) do
		local vb = B.a[k] or {0, 0, 0}
		o[k] = {va[1] + (vb[1] - va[1]) * u, va[2] + (vb[2] - va[2]) * u, va[3] + (vb[3] - va[3]) * u}
	end
	for k, vb in pairs(B.a) do
		if not o[k] then o[k] = {vb[1] * u, vb[2] * u, vb[3] * u} end
	end
	return {a = o, fwd = A.fwd + (B.fwd - A.fwd) * u}
end
local function sample(keys, t, from)
	local function at(i)
		local n = keys[i][2]
		return n == "$from" and (from or keyPose("ZERO")) or keyPose(n)
	end
	if t <= keys[1][1] then return at(1) end
	for i = 2, #keys do
		if t <= keys[i][1] then
			local a, b = keys[i - 1], keys[i]
			return mixP(at(i - 1), at(i), EASE[b[3] or "io"]((t - a[1]) / (b[1] - a[1])))
		end
	end
	return at(#keys)
end
DiloPose.sample = sample

-- springs (the mockup's SPR; sub-stepped at <= 1/300 s)
local function sprK(n)
	if n:match("^Arm") then return 30, 0.55 end
	if n == "RootJoint" then return 30, 0.85 end
	if n:match("^Leg") or n:match("^Knee") or n:match("^Ankle") then return 36, 0.9 end
	if n == "Neck" then return 26, 0.58 end
	if n == "Head" then return 22, 0.55 end
	if n == "Jaw" then return 34, 0.5 end
	local tn = tonumber(n:match("^Tail(%d)"))
	if tn then return 18 - 2.2 * tn, 0.42 end
	return 24, 0.8
end
local function newSprings()
	local S = {j = {}, fwd = {x = 0, v = 0}, settled = true}
	for _, n in ipairs(JOINTS) do
		local w, z = sprK(n)
		S.j[n] = {x = {0, 0, 0}, v = {0, 0, 0}, w = w, z = z}
	end
	return S
end
local function springStep(S, target, dt, init)
	local steps = clamp(math.ceil(dt * 300), 1, 40)
	local h = dt / steps
	local busy = false
	for n, s in pairs(S.j) do
		local tv = target.a[n] or {0, 0, 0}
		if init then
			s.x = {tv[1], tv[2], tv[3]}
			s.v = {0, 0, 0}
		else
			local w, z = s.w, s.z
			for _ = 1, steps do
				for i = 1, 3 do
					local acc = w * w * (tv[i] - s.x[i]) - 2 * z * w * s.v[i]
					s.v[i] += acc * h
					s.x[i] += s.v[i] * h
				end
			end
		end
		for i = 1, 3 do
			if math.abs(s.x[i]) > 0.01 or math.abs(s.v[i]) > 0.01 or tv[i] ~= 0 then busy = true end
		end
	end
	local f = S.fwd
	if init then
		f.x, f.v = target.fwd, 0
	else
		for _ = 1, steps do
			f.v += (400 * (target.fwd - f.x) - 2 * 0.9 * 20 * f.v) * h
			f.x += f.v * h
		end
	end
	if math.abs(f.x) > 0.001 or math.abs(f.v) > 0.001 or target.fwd ~= 0 then busy = true end
	S.settled = not busy
	local o = {}
	for n, s in pairs(S.j) do o[n] = {s.x[1], s.x[2], s.x[3]} end
	return {a = o, fwd = f.x}
end

function DiloPose.settings(model)
	local s = {}
	for k, v in pairs(DiloPose.Defaults) do
		local a = model:GetAttribute(k)
		if typeof(a) ~= typeof(v) then a = v end
		s[k] = a
	end
	return s
end
function DiloPose.on(model)
	return model:GetAttribute("Species") == "Dilo" and model:GetAttribute("DiloPoseEnabled") ~= false
end
function DiloPose.leapOn(model)
	return DiloPose.on(model) and model:GetAttribute("DiloLeapPoseEnabled") ~= false
end

-- the state below belongs to one model (each character's IdleAnimation requires its own copy of this module)
local atk = {kind = nil, at = nil, from = nil, target = nil, springs = newSprings(), seen = nil, lastState = nil,
	keys = nil, rw = nil, last = nil} -- v1.6: keys / rw / last (see start)
local leapS = {springs = newSprings(), w = 0, lockW = 0, phase = "none", lastAt = -math.huge, frill = false}
local lockSmooth = 0
local wakeLegW, wakeGroundW, plantSmooth = 0, 1, 0 -- v1.6: p_wake's leg ownership / ground-lock weight, planted-feet push
local frill = {open = false, t = 9, parts = nil, lastS = nil, sac = 1}
local fk -- {FootL = chain, FootR = chain, scale = s, ok = bool}

-- forward kinematics (feet only; TheriPose's) ----------------------------------------------------------------------------
local function buildChain(model, motors, hrpPart, segName)
	local seg = model:FindFirstChild(segName)
	local root = seg and seg:FindFirstChild("Root")
	if not root then return nil end
	local joints, part, guard = {}, root, 0
	while part ~= hrpPart do
		guard += 1
		if guard > 12 then return nil end
		local found
		for name, e in pairs(motors) do
			if e.motor.Part1 == part then found = name break end
		end
		if not found then return nil end
		table.insert(joints, 1, found)
		part = motors[found].motor.Part0
		if not part then return nil end
	end
	local parts = {}
	for _, p in ipairs(seg:GetDescendants()) do
		if p:IsA("BasePart") and p.Transparency < 1 and p ~= root then
			table.insert(parts, {off = root.CFrame:Inverse() * p.CFrame, half = p.Size / 2})
		end
	end
	return {joints = joints, parts = parts}
end
local function chainCF(motors, hrpCF, chain, pose)
	local cf = hrpCF
	for _, name in ipairs(chain.joints) do
		local e = motors[name]
		cf = cf * e.restC0 * (pose[name] or CFrame.identity) * e.motor.C1:Inverse()
	end
	return cf
end
local function footLow(motors, hrpCF, pose)
	local low = math.huge
	for _, sn in ipairs({"FootL", "FootR"}) do
		local ch = fk[sn]
		local cf = chainCF(motors, hrpCF, ch, pose)
		for _, pt in ipairs(ch.parts) do
			local w = cf * pt.off
			local hh = pt.half
			local ext = math.abs(w.RightVector.Y) * hh.X + math.abs(w.UpVector.Y) * hh.Y + math.abs(w.LookVector.Y) * hh.Z
			low = min(low, w.Position.Y - ext)
		end
	end
	return low
end
local function footFwd(motors, hrpCF, pose) -- v1.6: the ankles' mean offset along the HRP's look axis
	local sum = 0
	for _, sn in ipairs({"FootL", "FootR"}) do
		sum += (chainCF(motors, hrpCF, fk[sn], pose).Position - hrpCF.Position):Dot(hrpCF.LookVector)
	end
	return sum / 2
end
local function ensureFK(model, motors, hrp)
	local sc = model:IsA("Model") and model:GetScale() or 1
	if fk and math.abs(fk.scale - sc) < 1e-4 then return fk.ok end
	fk = {scale = sc, ok = false}
	for _, sn in ipairs({"FootL", "FootR"}) do
		fk[sn] = buildChain(model, motors, hrp, sn)
		if not fk[sn] then return false end
	end
	fk.ok = #fk.FootL.parts > 0 and #fk.FootR.parts > 0
	return fk.ok
end

-- leap layer -----------------------------------------------------------------------------------------------------------
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
-- jump = IdleAnimation's leap tracker {start, air, landAt (os.clock), done}; returns {joint = CFrame}, weight
function DiloPose.leap(model, jump, serverNow, now, hrp, dt)
	local s = DiloPose.settings(model)
	local W = num(model:GetAttribute("JumpWindup")) or 0.27
	local phase, x, tg, w, lock = "none", 0, nil, 0, 0
	local t = jump and serverNow - jump.start or 0
	if jump and jump.landAt and now - jump.landAt < s.DiloLeapLandTime then
		phase, x = "land", now - jump.landAt
	elseif jump and not jump.done and not jump.landAt then
		if jump.air then phase, x = "air", max(0, t - W)
		elseif t >= 0 and t < W then phase, x = "crouch", t
		elseif t >= W then phase, x = "push", t - W end
	end
	local SC = springOn(model) -- v1.1: Spring Coil
	local CROUCH = SC and "J_DEEP" or "J_CROUCH"
	if phase == "crouch" then
		tg = mixP(keyPose("READY"), keyPose(CROUCH), EASE.io(clamp(x / W, 0, 1)))
		w, lock = EASE.io(clamp(x / max(0.01, W / 2), 0, 1)), 1
	elseif phase == "push" or phase == "air" then
		if SC then -- v1.1
			if x < 0.08 then
				tg = mixP(keyPose("J_DEEP"), keyPose("J_STRETCH"), EASE.out5(clamp(x / 0.08, 0, 1)))
			else
				tg = mixP(keyPose("J_STRETCH"), keyPose("J_AIR"), EASE.io(clamp((x - 0.08) / 0.24, 0, 1)))
			end
		elseif x < 0.1 then
			tg = mixP(keyPose("J_CROUCH"), keyPose("J_PUSH"), EASE.out(clamp(x / 0.1, 0, 1)))
		else
			tg = mixP(keyPose("J_PUSH"), keyPose("J_AIR"), EASE.io(clamp((x - 0.1) / 0.2, 0, 1)))
		end
		w, lock = 1, phase == "push" and 1 or 0
		if phase == "air" then
			local vy = hrp.AssemblyLinearVelocity.Y
			local hum = model:FindFirstChildOfClass("Humanoid")
			local base = hrp.Size.Y / 2 + (hum and hum.HipHeight or 0)
			rayParams.FilterDescendantsInstances = {model}
			local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -(base + 40), 0), rayParams)
			if hit and vy < -1 then
				local tl = max(0, hrp.Position.Y - hit.Position.Y - base) / -vy
				local k = EASE.io(clamp((0.14 - tl) / 0.12, 0, 1))
				if k > 0 then tg = mixP(tg, keyPose("J_DOWN"), k) end
			end
		end
	elseif phase == "land" then
		tg = sample(SC and LAND_SC or LAND, x, nil)
		w = x < 0.7 and 1 or 1 - EASE.io(clamp((x - 0.7) / max(0.01, s.DiloLeapLandTime - 0.7), 0, 1))
		lock = w
	end
	leapS.phase = phase
	-- frill window: 0.16 s after the start (crouch on) to 0.32 s after the landing
	leapS.frill = (phase == "crouch" and x >= (SC and 0.1 or LEAP_FRILL_FROM)) or phase == "push" or phase == "air"
		or (phase == "land" and x < LEAP_FRILL_AFTER)
	if not tg then
		leapS.w, leapS.lockW = 0, 0
		return nil, 0
	end
	local init = now - leapS.lastAt > 0.25
	leapS.lastAt = now
	local out = springStep(leapS.springs, tg, dt, init)
	leapS.w, leapS.lockW = w, lock * w
	local cfs = {}
	for n, v in pairs(out.a) do cfs[n] = rot(v) end
	return cfs, w
end

-- frill + sac (local) --------------------------------------------------------------------------------------------------
local function frillScale()
	if frill.open then
		local u = min(1, frill.t / 0.13)
		local sc = 0.2 + 0.8 * EASE.back(u)
		if frill.t < 0.3 then sc += sin(frill.t * 95) * 0.035 * (1 - frill.t / 0.3) end
		return sc
	end
	return frill.t < 0.1 and 1 - 0.75 * (frill.t / 0.1) or 0
end
local function frillParts(model)
	local P = frill.parts
	if P and P.root and P.root.Parent and P.neck.Parent == model then return P end
	local neck = model:FindFirstChild("Neck")
	local root = neck and neck:FindFirstChild("Root")
	if not (root and root:IsA("BasePart")) then return nil end
	P = {neck = neck, root = root, open = {}, fold = {}, sc0 = model:IsA("Model") and model:GetScale() or 1, sc = nil}
	local sum, n = Vector3.zero, 0
	for _, p in ipairs(neck:GetChildren()) do
		if p:IsA("BasePart") and p.Name:find("_frill", 1, true) then
			local wc = p:FindFirstChildOfClass("WeldConstraint")
			local o = root.CFrame:ToObjectSpace(p.CFrame)
			table.insert(P.open, {part = p, wc = wc, off = o, size = p.Size, weld = nil})
			if p.Name:match("_frill[LR]%da$") then sum += o.Position; n += 1 end
		elseif p:IsA("BasePart") and p.Name:find("_fold", 1, true) then
			table.insert(P.fold, p)
		end
	end
	local hub = n > 0 and sum / n or Vector3.zero
	P.hub = Vector3.new(hub.X, hub.Y, 0)
	local jaw = model:FindFirstChild("Jaw")
	local sac = jaw and jaw:FindFirstChild("Jaw_sac")
	if sac and sac:IsA("BasePart") then P.sac, P.sacSize, P.sacSc0 = sac, sac.Size, P.sc0 end
	frill.parts, frill.lastS = P, nil
	return P
end
local function setLTM(p, v)
	if p.LocalTransparencyModifier ~= v then p.LocalTransparencyModifier = v end
end
-- apply the frill at scale S (0 = folded) and the sac at its current swell
local function applyFrill(model, P, S, pop)
	local sc = model:IsA("Model") and model:GetScale() or 1
	local k = sc / P.sc0
	local scaleChanged = P.sc ~= sc
	P.sc = sc
	for _, e in ipairs(P.open) do setLTM(e.part, S > 0 and 0 or 1) end
	for _, p in ipairs(P.fold) do setLTM(p, S > 0 and 1 or 0) end
	if pop and S > 0 and (scaleChanged or frill.lastS == nil or math.abs(S - frill.lastS) > 1e-4) then
		local hub = P.hub * k
		for _, e in ipairs(P.open) do
			if not e.weld then
				local wld = Instance.new("Weld")
				wld.Name = "DiloFrillWeld"
				wld.Part0, wld.Part1 = P.root, e.part
				if e.wc then e.wc.Enabled = false end
				wld.Parent = e.part
				e.weld = wld
			end
			local op = e.off.Position * k
			e.weld.C0 = CFrame.new(hub + (op - hub) * S) * e.off.Rotation
			e.weld.C1 = CFrame.identity
			e.part.Size = e.size * (k * S)
		end
		frill.lastS = S
	end
	if P.sac and P.sac.Parent then
		local want = P.sacSize * (sc / P.sacSc0) * frill.sac
		if (P.sac.Size - want).Magnitude > 1e-3 then P.sac.Size = want end
	end
end

-- top layer: attack + root push + ground lock + frill / sac. ctx = {isOwner, serverNow, now, dt, moveW, show}
function DiloPose.top(model, pose, motors, hrp, ctx)
	local s = DiloPose.settings(model)
	local show = ctx.show
	show("DiloPoseVersion", DiloPose.Version)
	-- test hook: one key, exactly
	local testKey = model:GetAttribute("DiloPoseTestKey")
	local tested = false
	if typeof(testKey) == "string" and KEYS[testKey] then
		for _, n in ipairs(JOINTS) do
			if motors[n] then pose[n] = KEYS[testKey][n] and rot(KEYS[testKey][n]) or CFrame.identity end
		end
		show("DiloPoseState", "test:" .. testKey)
		tested = true
	end
	-- events
	local biteAt, dartAt, st, stAt, src
	if ctx.isOwner then
		biteAt, dartAt = num(model:GetAttribute("DiloLocalBiteAt")), num(model:GetAttribute("DiloLocalDartAt"))
		st, stAt, src = model:GetAttribute("DiloLocalState"), num(model:GetAttribute("DiloLocalAt")), "local"
	else
		biteAt, dartAt, src = num(model:GetAttribute("DiloBiteAt")), num(model:GetAttribute("DiloDartAt")), "server"
	end
	local function start(kind, at, keys, rw)
		atk.from = atk.target or keyPose("ZERO")
		atk.kind, atk.at = kind, at
		atk.keys, atk.rw, atk.last = keys, rw, kind -- v1.6: a rework track's keys (seconds) + timing; nil for the others
	end
	if atk.seen == nil then
		atk.seen = {bite = biteAt, dart = dartAt, coil = num(model:GetAttribute("DiloCoilAt"))}
		atk.lastState = st
	else
		if biteAt and biteAt ~= atk.seen.bite then start("bite", biteAt) end
		if dartAt and dartAt ~= atk.seen.dart then start("spit", dartAt) end
		atk.seen.bite, atk.seen.dart = biteAt, dartAt
		if ctx.isOwner then
			local holding = st == "coil" or st == "armed"
			if st == "coil" and atk.lastState ~= "coil" and atk.lastState ~= "armed" then start("coil", stAt or ctx.serverNow) end
			if atk.kind == "coil" and not holding then start("release", ctx.serverNow) end
			atk.lastState = st
		elseif flareOn(model) then -- v1.1: other clients see the coil (DiloAttackServer 1.4 stamps)
			local cAt, cEnd = num(model:GetAttribute("DiloCoilAt")), num(model:GetAttribute("DiloCoilEndAt")) or 0
			if cAt and cAt ~= atk.seen.coil and cAt > cEnd and cAt > (dartAt or 0) then start("coil", cAt) end
			atk.seen.coil = cAt
			if atk.kind == "coil" then
				if cEnd >= atk.at - 1e-3 and not (dartAt and dartAt >= atk.at) then start("release", ctx.serverNow)
				elseif ctx.serverNow - atk.at > 3 then start("release", ctx.serverNow) end
			end
			st = atk.kind == "coil" and (ctx.serverNow - atk.at >= 0.25 and "armed" or "coil") or nil
			src = atk.kind == "coil" and "server" or src
		end
	end
	-- v1.2: the mecha part moves (server stamps, every client)
	local rwOn = reworkOn(model) -- v1.6
	if not tested then
		if partSeen == nil then
			partSeen = {}
			for _, ps in ipairs(PART_STAMPS) do partSeen[ps[2]] = num(model:GetAttribute(ps[2])) end
		end
		for _, ps in ipairs(PART_STAMPS) do
			local at = num(model:GetAttribute(ps[2]))
			local pressAt = num(model:GetAttribute("DiloJetsPredictedAt")) -- v1.4
			local isPress = ps[2] == "DiloJetsPredictedAt"
			local ownPress = ps[2] == "DiloJetsAt" and at and pressAt and at - pressAt > -0.05 and at - pressAt < 1 and jetsInstant(model)
			local skip = RW_PLANT[ps[1]] == true and not rwOn -- v1.6: p_nova / p_blast only with the switch on
			if rwOn and at and (ps[1] == "p_spine" or ps[1] == "p_pump") then -- v1.6: a rework press never also plays the old move
				local ra = num(model:GetAttribute(ps[1] == "p_spine" and "DiloNovaAt" or "DiloBlastAt"))
				if ra and at - ra > -0.05 and at - ra < 1.5 then skip = true end
			end
			if at and at ~= partSeen[ps[2]] and partPosesOn(model) and ctx.serverNow - at < 1.5 and not ownPress
				and (isPress and jetsInstant(model) or not isPress)
				and not (ps[1] == "p_jets" and not isPress and model:GetAttribute("DiloJetsResult") ~= "dash") and not skip then -- v1.3: jets only on a dash
				if rwOn and ps[1] == "p_jets" and model:GetAttribute("DiloWakeOn") == true then -- v1.6: Venom Wake, not p_jets
					start("p_wake", at, wakeTrack(model, isPress))
				elseif ps[1] == "p_nova" then
					start("p_nova", at, novaTrack(model))
				elseif ps[1] == "p_blast" then
					start("p_blast", at, blastTrack(model))
				else
					start(ps[1], at)
				end
			elseif rwOn and ownPress and at ~= partSeen[ps[2]] and model:GetAttribute("DiloWakeOn") == true
				and model:GetAttribute("DiloJetsResult") == "dash" and (atk.kind == "p_jets" or atk.kind == "p_wake") and atk.at == pressAt then
				-- v1.6: the server's stamp for the owner's press: a Venom Wake dash (DiloWakeOn may only arrive now, on the first
				-- dash), timed by the server's DiloJetsTime; the track keeps its start and pose
				atk.kind = "p_wake"
				atk.keys, atk.rw = wakeTrack(model, true)
			end
			partSeen[ps[2]] = at
		end
		if (atk.kind == "p_nova" or atk.kind == "p_blast") and atk.at then -- v1.6: cut short on the server: the release
			local pre = atk.kind == "p_nova" and "DiloPartSpine" or "DiloPartPump"
			local ra = num(model:GetAttribute(pre .. "ServerResultAt"))
			if model:GetAttribute(pre .. "ServerResult") == "cancelled" and ra and ra > atk.at + 0.01 then start("release", ctx.serverNow) end
		end
	end
	local tg
	local t = atk.at and max(0, ctx.serverNow - atk.at) or 0
	local rwF, legT, groundW, hop = nil, 0, 1, 0 -- v1.6: film frame, p_wake's leg ownership / ground lock / hover
	if atk.kind then
		local keys = atk.keys or TRACKS[trackKey(model, atk.kind)] -- v1.1: the picked versions; v1.6: a rework track's own
		if keys == nil or (atk.kind ~= "coil" and t > keys[#keys][1]) then
			atk.kind, atk.at, atk.keys, atk.rw = nil, nil, nil, nil
		else
			tg = sample(keys, t, atk.from)
			if atk.rw and atk.kind == "p_wake" then -- v1.6
				rwF = wakeFrame(t, atk.rw.tl, atk.rw.T)
				legT, groundW, hop = wakeLegs(rwF), wakeGround(rwF), wakeHop(rwF)
			elseif atk.rw and atk.kind == "p_nova" then
				rwF = novaFrame(t, atk.rw.W, atk.rw.G)
			elseif atk.rw and atk.kind == "p_blast" then
				rwF = blastFrame(t, atk.rw.W)
			end
			if atk.kind == "coil" and st == "armed" then
				for _, n in ipairs({"Neck", "Head"}) do
					local v = tg.a[n] or {0, 0, 0}
					tg.a[n] = {v[1] + sin(ctx.now * 80 + #n) * 1.6, v[2], v[3]}
				end
			end
			if atk.kind == "p_gatling" and t > 0.4 and t < 1.4 then -- v1.2: the recoil buzz
				local v = tg.a.Neck or {0, 0, 0}
				tg.a.Neck = {v[1] + sin(ctx.now * 70) * 1.5, v[2], v[3]}
			elseif atk.kind == "p_spine" and t > 0.05 and t < 0.42 then -- v1.2: the tremble before the burst
				for _, n in ipairs({"Neck", "Head"}) do
					local v = tg.a[n] or {0, 0, 0}
					tg.a[n] = {v[1] + sin(ctx.now * 80 + #n) * 1.6, v[2], v[3]}
				end
			end
			if atk.kind == "bite" and cobraOn(model) and t > 0.2 and t < 0.42 then -- v1.1: the clamp's head shake
				local w = 12 * sin(55 * (t - 0.2)) * (1 - (t - 0.2) / 0.22)
				local v = tg.a.Neck or {0, 0, 0}
				tg.a.Neck = {v[1], v[2] + w, v[3]}
				local h = tg.a.Head or {0, 0, 0}
				tg.a.Head = {h[1], h[2] + w * 0.6, h[3]}
			end
		end
	end
	atk.target = tg
	local aOut
	if not tested and (tg or not atk.springs.settled) then
		aOut = springStep(atk.springs, tg or keyPose("ZERO"), ctx.dt, false)
	end
	if aOut and rwF and atk.kind == "p_nova" then -- v1.6: the brace shiver (film 0.8 sin(2.9 f), f20 - f26), after the springs
		local e = EASE.io(clamp((rwF - 20) / 2, 0, 1)) * (1 - EASE.io(clamp((rwF - 24) / 2, 0, 1)))
		if e > 0 then
			local sh = 0.8 * sin(2.9 * rwF) * e
			aOut.a.RootJoint[1] += sh
			aOut.a.LegL[1] -= sh -- the feet stay planted (Leg p -= Root p)
			aOut.a.LegR[1] -= sh
		end
	end
	if not tested then -- v1.6: p_wake owns the legs (no walk cycle under the burst / brake), then hands them back
		if legT > wakeLegW then wakeLegW = legT else wakeLegW += (legT - wakeLegW) * min(1, ctx.dt * 8) end
		if wakeLegW < 0.001 then wakeLegW = 0 end
		wakeGroundW = atk.kind == "p_wake" and groundW or 1
	end
	if not tested then
		local nm = atk.kind == "coil" and (st == "armed" and "armed" or "coil") or atk.kind or "none"
		if atk.kind == "coil" and not ctx.isOwner then nm ..= ":server" end -- v1.1
		nm = RW_STATE[nm] or nm -- v1.6: "nova" / "blast" / "wake"
		show("DiloPoseState", nm)
		show("DiloPoseSet", rwOn and DiloPose.Version or "1.5") -- v1.5 (was "1.4"); v1.6: "1.5" with the rework switch off
		if rwOn then show("DiloPoseFilmFrame", rwF and math.floor(rwF * 10 + 0.5) / 10 or -1) end -- v1.6
	end
	show("DiloPoseSource", src)
	show("DiloLeapPhase", leapS.phase)
	if aOut then
		for n, v in pairs(aOut.a) do
			if motors[n] then
				local base = pose[n] or CFrame.identity
				if wakeLegW > 0 and LEG_JOINTS[n] then base = base:Lerp(CFrame.identity, wakeLegW) end -- v1.6: p_wake's legs
				pose[n] = base * rot(v)
			end
		end
	end
	-- frill + sac
	if s.DiloFrillEnabled then
		local P = frillParts(model)
		if P then
			local want = atk.kind == "coil" or (atk.kind == "spit" and t < SPIT_FRILL) or (s.DiloLeapPoseEnabled and leapS.frill)
				or (atk.kind == "bite" and cobraOn(model) and t >= 0.01 and t < 0.5) -- v1.1: Cobra Strike's hood
			if partPosesOn(model) then -- v1.2: the part moves' hood windows
				if (atk.kind == "p_gatling" and t >= 0.1 and t < 1.6) or (atk.kind == "p_spine" and t >= 0.08 and t < 1.22) then want = true end
				if atk.kind == "p_hiss" and t >= 0.15 and t < 1.4 then want = true end -- v1.3
				if atk.rw and atk.kind == "p_nova" and t >= 0.08 and t < atk.rw.W + atk.rw.G + 0.5 then want = true end -- v1.6
				if atk.rw and atk.kind == "p_blast" and t >= atk.rw.W - 0.05 and t < atk.rw.W + 0.9 then want = true end -- v1.6
				local oa, ou = num(model:GetAttribute("DiloOverdriveAt")), num(model:GetAttribute("DiloOverdriveUntil"))
				if oa and ou and ctx.serverNow >= oa + 0.6 and ctx.serverNow < ou then want = true end
			end
			local ft = model:GetAttribute("DiloFrillTest")
			if ft == "open" then want = true elseif ft == "fold" then want = false end
			frill.t += ctx.dt
			if want ~= frill.open then frill.open, frill.t = want, 0 end
			local S = frillScale()
			local flare = flareOn(model) and (atk.kind == "coil" or atk.kind == "spit") -- v1.1: Hood Flare
			if flare then S *= 1.25 end
			local coilSwell = atk.kind == "coil" and (not flareOn(model) or (t % 0.24) >= 0.03 and (t % 0.24) < 0.15)
			local swell = s.DiloSacEnabled and (coilSwell
				or (atk.kind == "spit" and t < (ctx.isOwner and SAC_SPIT_OWN or SAC_SPIT_OTHER))) and s.DiloSacSwell or 1
			frill.sac += (swell - frill.sac) * min(1, ctx.dt * 25)
			if math.abs(frill.sac - swell) < 0.002 then frill.sac = swell end
			applyFrill(model, P, S, s.DiloFrillPopEnabled)
			show("DiloFrillState", S > 0 and "open" or "folded")
			show("DiloFrillScale", math.floor(S * 100 + 0.5) / 100)
			show("DiloFrillParts", #P.open .. "/" .. #P.fold)
			show("DiloSacScale", math.floor(frill.sac * 100 + 0.5) / 100)
		end
	else
		show("DiloFrillState", "off")
	end
	if tested then return end
	-- root push + ground lock (RootJoint translation, HRP space)
	local rj = motors.RootJoint
	if not (rj and hrp) then return end
	local sc = model:IsA("Model") and model:GetScale() or 2
	local fwd = (aOut and aOut.fwd or 0) * sc / 2
	local aw = (atk.kind ~= nil or not atk.springs.settled) and 1 - clamp(ctx.moveW or 0, 0, 1) or 0 -- moving: WalkPose's feet
	-- v1.6: while p_wake owns the legs its film "ground" weight replaces the walk-blend one (off in the burst: the hover)
	local lockT = s.DiloGroundLockEnabled and max(aw * (1 - wakeLegW), wakeLegW * wakeGroundW, leapS.lockW) or 0
	lockSmooth += (lockT - lockSmooth) * min(1, ctx.dt * 20)
	if lockSmooth < 0.001 then lockSmooth = 0 end
	local up = 0
	if lockSmooth > 0 and ensureFK(model, motors, hrp) then
		local hrpCF = hrp.CFrame
		local d = footLow(motors, hrpCF, {}) - footLow(motors, hrpCF, pose)
		up = clamp(d, -3 * sc / 2, 3 * sc / 2) * lockSmooth
	end
	up += hop * sc / 2 -- v1.6: p_wake's hover (0 otherwise)
	-- v1.6: planted feet for p_nova / p_blast (and their settle): the root push takes back the ankles' forward drift
	local plantT = (RW_PLANT[atk.kind or ""] or (atk.kind == nil and RW_PLANT[atk.last or ""])) and s.DiloGroundLockEnabled and aw or 0
	plantSmooth += (plantT - plantSmooth) * min(1, ctx.dt * 20)
	if plantSmooth < 0.001 then plantSmooth = 0 end
	if plantSmooth > 0 and ensureFK(model, motors, hrp) then
		local hrpCF = hrp.CFrame
		fwd += clamp(footFwd(motors, hrpCF, {}) - footFwd(motors, hrpCF, pose), -2 * sc / 2, 2 * sc / 2) * plantSmooth
	end
	show("DiloGroundShift", math.floor(up * 10 + 0.5) / 10)
	if fwd ~= 0 or up ~= 0 then
		local v = hrp.CFrame:VectorToObjectSpace(Vector3.new(0, up, 0)) + Vector3.new(0, 0, -fwd)
		pose.RootJoint = CFrame.new(rj.restC0.Rotation:Inverse() * v) * (pose.RootJoint or CFrame.identity)
	end
end

return DiloPose
