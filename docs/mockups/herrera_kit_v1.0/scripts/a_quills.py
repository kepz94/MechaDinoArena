# Scene: QUILL LAUNCHER - both shoulder pods tilt up, the 5-quill volley (3 left + 2 right) streaks into the raptor
# 80-stud range in game; here the raptor stands 26 studs ahead. 4 damage per quill.
import bpy, math, random
from mathutils import Vector
random.seed(11)
F0, F1 = 1, 132
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); ql = KIT["quills"]
show_only("quills")
UP, FIRE = 22, 34
SHOTS = [FIRE + 3 * i for i in range(5)]           # tube order L0, R0, L1, R1, L2
ORDER = [0, 3, 1, 4, 2]                             # index into ql["tips"] (L tubes 0..2, R tubes 3..4)
RY0 = 26.0
rroot.location = (0.0, RY0, RZ0)
HIT = [s + 7 for s in SHOTS]
r_idle(F0, F1, lean=lambda f: sum(-6 * pulse(f, h, 1, 4) for h in HIT), head=lambda f: sum(8 * pulse(f, h, 1, 4) for h in HIT))
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.4 * max(pulse(f, h, 1, 3) for h in HIT)); skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0)
scn["r_glowcol"] = (1.0, 0.45, 0.1)
p_idle(F0, F1, lean=lambda f: 2 * env(f, UP, HIT[-1] + 10, 6), neck=lambda f: -4 * env(f, UP, HIT[-1] + 10, 6))
h_run(F0, F1, crouch=lambda f: 0.15 * env(f, UP, HIT[-1] + 10, 6))
# pods: tilt up 16 deg, kick back on each of their shots
for pod, s in ql["pods"]:
    x0 = pod.rotation_euler.x
    mine = [SHOTS[i] for i in range(5) if (ORDER[i] < 3) == (s > 0)]
    bake(pod, "rotation_euler", 0, lambda f, x0=x0, mine=mine: x0 + rad(16) * env(f, UP, HIT[-1] + 14, 8) - sum(rad(5) * pulse(f, m, 1, 3) for m in mine), F0, F1)
for f in range(F0, F1 + 1):
    mkey(ql["hot"], f, 3.0 + 5 * env(f, UP, FIRE, 6) * (1 - sstep(HIT[-1], HIT[-1] + 20, f)) + 6 * max(pulse(f, s_, 1, 3) for s_ in SHOTS))
# quills: the loaded tip leaves its tube, a steel dart with an orange streak flies to the raptor; reload after
M_TR = emit_mat("FX_QuillTrail", (1.0, 0.42, 0.08, 1), 7.0)
tgt0 = Vector((0, RY0 - 1.5, RZ0 + 1.4))
MOUTH = [world_of(ql["mouths"][ti], PS["Torso"], fs) for fs, ti in zip(SHOTS, ORDER)]
for i, (fs, ti) in enumerate(zip(SHOTS, ORDER)):
    tip = ql["tips"][ti]
    key_hide(tip, 1, False); key_hide(tip, fs - 1, False); key_hide(tip, fs, True); key_hide(tip, HIT[-1] + 30 + i * 3, False)
    mouth = MOUTH[i]
    tgt = tgt0 + Vector((random.uniform(-1.2, 1.2), 0, random.uniform(-0.6, 1.2)))
    dart = fxobj(f"QL_Dart{i}", cone_mesh(f"QDartM{i}", 0.12, 0.9), kmat("K_Steel", "c9d2dc", 0.95, 0.2))
    trail = fxobj(f"QL_DartTrail{i}", streak_mesh(), M_TR)
    key_scale(dart, 1, 0); key_scale(trail, 1, 0); key_scale(dart, fs - 1, 0); key_scale(trail, fs - 1, 0)
    dart.rotation_mode = trail.rotation_mode = 'QUATERNION'
    q = (tgt - mouth).normalized().to_track_quat('-Y', 'Z')
    q2 = (tgt - mouth).normalized().to_track_quat('Y', 'Z')
    for k in range(0, 8):
        t = k / 7.0; p = mouth.lerp(tgt, t) + Vector((0, 0, 1.2 * math.sin(math.pi * t)))
        dart.location = p; dart.rotation_quaternion = q; dart.scale = (1, 1, 1)
        dart.keyframe_insert("location", frame=fs + k); dart.keyframe_insert("rotation_quaternion", frame=fs + k); dart.keyframe_insert("scale", frame=fs + k)
        trail.location = p; trail.rotation_quaternion = q2; trail.scale = (2.2, 3.5 * min(1, t * 3 + 0.3), 2.2)
        trail.keyframe_insert("location", frame=fs + k); trail.keyframe_insert("rotation_quaternion", frame=fs + k); trail.keyframe_insert("scale", frame=fs + k)
        key_color(trail, fs + k, (1, 1, 1, 0.9))
    key_scale(dart, fs + 8, 0); key_scale(trail, fs + 8, 0)
    flash_fx(f"QL_Muzzle{i}", fs, mouth, (1.0, 0.55, 0.15, 1), 1.2, 14, 4)
    puff(f"QL_Smoke{i}", fs, mouth, (0.7, 0.68, 0.66), 0.3, 1.6, 14, Vector((0, -0.6, 0.8)), 0.55)
    flash_fx(f"QL_Hit{i}", HIT[i], tgt, (1.0, 0.6, 0.2, 1), 1.6, 16, 5)
    for k in range(6):
        spark(f"QL_Spark{i}_{k}", HIT[i], tgt, Vector((random.uniform(-6, 6), random.uniform(-2, 6), random.uniform(0, 7))), 8, (1.0, 0.6, 0.25, 1), 12)
cam = None
cam1 = mk_cam("Cam1_Pods", 35)
cam_path(cam1, [(1, (10.5, -3.5, 12.0), (0.6, 2.0, 8.2)), (FIRE - 2, (9.5, -2.0, 11.2), (0.6, 2.4, 8.2))], (1, FIRE - 2))
cam2 = mk_cam("Cam2_Volley", 30)
cam_path(cam2, [(FIRE - 1, (15, 4, 12), (0, 14, 8)), (90, (16, 7, 11), (0, 16, 8))], (FIRE - 1, 90),
         shake_fn=lambda f: 0.06 * max(pulse(f, s_, 1, 2) for s_ in SHOTS))
for i, h in enumerate(HIT):
    number(f"QL_Num{i}", "4", h, tgt0 + Vector((random.uniform(-1.5, 1.5), 0, 3 + i * 0.4)), cam2, "ffd23c", 2.5, 26, 1.8)
cam3 = mk_cam("Cam3_Reload", 40)
cam_path(cam3, [(91, (-8.5, 7.5, 11.5), (-0.6, 2.0, 8.3)), (F1, (-8, 5.5, 11.5), (-0.6, 2.0, 8.3))], (91, F1))
cuts([(1, cam1), (FIRE - 1, cam2), (91, cam3)])
SCENE = {"name": "quills"}
