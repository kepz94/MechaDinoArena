# Scene: SLEEP DART - A Dream mist (Kepu 2026-12-11 14:53), body A Blowgun (14:30). The troodon rears, fills its chest and
# thrusts the head forward: the dart leaves the head tube at 0.3 s (a violet puff ring), flies at 150 studs/s with a
# spiralling violet trail, and on the hit a violet mist cloud puffs out round the raptor's head and drifts; Zs swirl up out of
# it and small stars orbit while it sleeps (2.5 s, or until hit).
import bpy, math, random
from mathutils import Vector
random.seed(111)
F0, F1 = 1, FT(2.6) + 6
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); oz = KIT["osleep"]; show_only("osleep")
(st, al) = targets(1)
apply_track("sleep", F1); no_hooks(F0, F1)
REL = FT(0.3)
cam2 = mk_cam("Cam2_Sleep", 30); CAMT[0] = cam2
V = (0.72, 0.55, 1.0, 1); VW = (0.92, 0.86, 1.0, 1)
MZ = world_of(oz["muzzle"], PS["Head"], REL)
HIT = chest(0) + Vector((0, -1.0, 2.0))
HITF = REL + max(2, int(round((HIT - MZ).length / 150.0 * 24)))
SLEEP_END = HITF + int(2.5 * 24)
for f in range(F0, F1 + 1):
    mkey(oz["glow"], f, 3 + 8 * env(f, PRE, REL, 3) + 14 * pulse(f, REL, 1, 4))
asleep = lambda f: sstep(HITF, HITF + 10, f) * (1 - sstep(SLEEP_END, SLEEP_END + 8, f))
r_idle(F0, F1, lean=lambda f: 10 * asleep(f) - 8 * pulse(f, HITF, 1, 4), neck=lambda f: -20 * asleep(f), head=lambda f: -26 * asleep(f) + 3 * asleep(f) * math.sin(f * 0.15), jaw=lambda f: 3 * asleep(f))
# muzzle puff + the dart and its spiral trail
ring_fx("OZ_Puff", REL, 6, MZ, 0.3, 2.6, emit_mat("FX_SleepPuff", VW, 8.0), 0.08, axis='Y')
flash_fx("OZ_Muz", REL, MZ, VW, 2.0, 18, 4)
dp = lambda f: MZ.lerp(HIT, min(1.0, max(0.0, (f - REL) / max(1, HITF - REL))))
dart = keyed_obj("OZ_DartFly", cone_mesh("RWDartM", 0.18, 1.2, 10), emit_mat("FX_DartV", V, 14.0), range(F0, F1 + 1), lambda f: (dp(f), (1, 1, 1), 1.0, None) if REL <= f < HITF else None)
dart.rotation_mode = 'QUATERNION'; dart.rotation_quaternion = (HIT - MZ).normalized().to_track_quat('Y', 'Z')
for k in range(18):
    tr = fxobj(f"OZ_Spiral{k}", ico_mesh("RW_PIco", 0.5, 1), emit_mat("FX_SpiralV", V, 12.0))
    for f in range(F0, F1 + 1):
        u = (f - REL - k * 0.15) / max(1, HITF - REL)
        if REL <= f <= HITF + 3 and 0 <= u <= 1:
            a = u * 30; side = (HIT - MZ).normalized().cross(Vector((0, 0, 1))).normalized()
            p = MZ.lerp(HIT, u) + side * math.cos(a) * 0.7 + Vector((0, 0, math.sin(a) * 0.7))
            tr.location = p; tr.keyframe_insert("location", frame=f); key_scale(tr, f, 0.5 * (1 - k / 18)); key_color(tr, f, (1, 1, 1, 1 - k / 18))
        else: key_scale(tr, f, 0)
# the hit: flash, the mist cloud round the head, Zs, stars
H = headtop(0)
flash_fx("OZ_Hit", HITF, HIT, VW, 5.0, 24, 6)
point_light("OZ_Lt", H + Vector((0, -3, 2)), V[:3], [(1, 0), (HITF - 1, 0), (HITF, 6000), (HITF + 8, 1800), (SLEEP_END, 1800), (SLEEP_END + 8, 0)])
pfx("OZ_Mist", {"fb": HITF, "n": 26, "o": H, "spd": (3, 6), "drag": 2.5, "acc": Vector((0.6, 0, 0.4)), "life": (1.8, 2.6), "s0": 2.2, "s1": 5.5, "mesh": "puff", "rgb": (0.62, 0.45, 0.95, 1), "a0": 0.55, "fadein": 0.1, "seed": 600})
pfx("OZ_Mist2", {"f0": HITF + 8, "f1": SLEEP_END - 10, "rate": 5, "o": H, "spd": (0.8, 1.6), "acc": Vector((0.4, 0, 0.3)), "life": (1.4, 2.0), "s0": 2.0, "s1": 4.5, "mesh": "puff", "rgb": (0.7, 0.55, 1.0, 1), "a0": 0.4, "fadein": 0.2, "seed": 601})
pfx("OZ_Sparkle", {"fb": HITF, "n": 24, "o": HIT, "spd": (5, 10), "drag": 2, "life": (0.4, 0.8), "s0": 0.9, "s1": 0.2, "mesh": "star", "sprite": True, "rgb": VW, "strength": 12, "seed": 602})
k = 0
for f in range(HITF + 6, SLEEP_END - 12, 9):
    zletter(f"OZ_Z{k}", f, H + Vector(((k % 3 - 1) * 1.2, 0, 1.0)), cam2, 1.2 + 0.4 * (k % 3), 30, 6.0); k += 1
for k in range(3):
    so = fxobj(f"OZ_Star{k}", star_mesh(), emit_mat("FX_StarSleep", (1.0, 0.9, 0.6, 1), 10.0)); face_cam(so)
    for f in range(F0, F1 + 1):
        a = f * 0.12 + k * 2.09; so.location = H + Vector((math.cos(a) * 3.4, math.sin(a) * 3.4, 1.2 + 0.3 * math.sin(a * 2))); so.keyframe_insert("location", frame=f)
        key_scale(so, f, 1.3 * asleep(f))
text_tag("OZ_Tag", "ASLEEP 2.5 S (A HIT WAKES IT)", HITF + 10, H + Vector((0, 0, 7)), cam2, "d9c4ff", 40, 1.3)
cam1 = mk_cam("Cam1_Blow", 34)
cam_path(cam1, [(1, (22, -10, 15), (0, 6, ZZ + 2)), (REL + 2, (21, -8, 15), (0, 9, ZZ + 2.5))], (1, REL + 2))
cam_path(cam2, [(REL + 3, (16, 26, 16), (0, 42, 10)), (F1, (18, 30, 17), (0, 44, 10))], (REL + 3, F1), shake_fn=lambda f: 0.15 * pulse(f, HITF, 1, 4))
cuts([(1, cam1), (REL + 3, cam2)])
SCENE = {"name": "rw_sleep"}
