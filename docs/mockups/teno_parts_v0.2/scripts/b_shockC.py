# Scene SHOCK C "Thunder Clap": charge (0.5 s): the Teno rears and claps both claws together over its head - a big flash
# and a crackling arc that stays strung between its claws while charges are left. Each charged Claw Slam calls a lightning
# strike out of the sky onto the target: +6 damage (20), STUNNED 0.4 s, a scorch mark. Game camera: charge + two strikes;
# then the third from the side at 1/2 speed.
import bpy, bmesh, math, random
from mathutils import Vector
random.seed(341)
F0, F1 = 1, 178
scn.frame_start, scn.frame_end = F0, F1
CW, CL = 0.30, 0.62
W, S, R = 0.22, 0.14, 0.30
L = W + S + R
HIT = W + S
def clap(t):
    p = {"Torso.0": 30, "Neck.0": -14, "Head.0": -12, "ArmR.0": 165, "ArmL.0": 165, "ArmR.2": 30, "ArmL.2": -30,
         "LegL.0": -18, "LegR.0": -18, "ShinL.0": 10, "ShinR.0": 10, "Tail1.0": -6}
    return {k: kf(t, [(0, 0), (CW * 0.75, v * 0.9), (CW, v), (CW + 0.08, v), (CL, 0)]) for k, v in p.items()}
def slam(t):
    up = {"Torso.0": 40, "Neck.0": -12, "Head.0": -10, "ArmR.0": 150, "ArmL.0": 150, "ArmR.2": 18, "ArmL.2": -18,
          "LegL.0": -22, "LegR.0": -22, "ShinL.0": 12, "ShinR.0": 12, "FootL.0": 10, "FootR.0": 10, "Tail1.0": -8, "Tail2.0": -6, "Tail3.0": -4}
    dn = {"Torso.0": -16, "Neck.0": -6, "Head.0": 6, "ArmR.0": -45, "ArmL.0": -45, "ArmR.2": -6, "ArmL.2": 6,
          "LegL.0": 20, "LegR.0": -4, "ShinL.0": -18, "ShinR.0": -26, "FootL.0": 6, "FootR.0": 14, "Tail1.0": 8, "Tail2.0": 6, "Tail3.0": 4}
    out = {k: kf(t, [(0, 0), (W, up.get(k, 0)), (W + S, dn.get(k, 0)), (W + S + 0.06, dn.get(k, 0) * 0.9), (L, 0)]) for k in set(up) | set(dn)}
    out["root_y"] = kf(t, [(0, 0), (W, -1.0), (W + S, 8.0), (L, 8.0)])
    return out
TK = [(14, 1.0, clap, CL), (44, 1.0, slam, L), (72, 1.0, slam, L), (114, 0.5, slam, L)]
def rootb(f):
    if f < 72: return (0, 0, 0)
    if f < 114: return (0, 8.0, 0)
    return (0, 0, 0)
scn.frame_set(1); bpy.context.view_layer.update()
TIPS = {s: tip_local(PS["Arm" + s]) for s in ("L", "R")}
bake_takes(TK, F0, F1, root_base=rootb)
RY0 = CHEST + 14 + 3
hits = [hit_frame(tk, HIT) for tk in TK[1:]]
raptor_track(F0, F1, [(1, (0, RY0)), (hits[0], (0, RY0)), (hits[0] + 6, (0, RY0 + 5)), (hits[1], (0, RY0 + 5)),
                      (hits[1] + 6, (0, RY0 + 10)), (113, (0, RY0 + 10)), (114, (0, RY0)), (hits[2], (0, RY0)), (hits[2] + 10, (0, RY0 + 5))],
             lean_keys=[(h, -22) for h in hits] + [(h + 4, 10) for h in hits] + [(h + 7, -8) for h in hits])
def ty(f):
    if f < 114: return smooth_follow(f, [(44, 0), (54, 8), (72, 8), (82, 16)])
    return smooth_follow(f, [(114, 0), (134, 8)])
camA, la, ta = pov_cam("CamA_Game", follow_y=lambda f: ty(f), up=33.0)
keyed_cam(camA, 1, 113, la, ta, shake=lambda f: sum(0.6 * pulse(f, h, 1, 5) for h in hits[:2]) + 0.3 * pulse(f, hit_frame(TK[0], CW), 1, 4))
camB = mk_cam("CamB_Side", 24)
keyed_cam(camB, 114, F1, lambda f: Vector((52, 10, 14)), lambda f: Vector((0, 13, 9)), shake=lambda f: 0.45 * pulse(f, hits[2], 1, 6))
_tc = {}
def tip_world(side, f):
    if (side, f) not in _tc:
        scn.frame_set(f); bpy.context.view_layer.update()
        for q in ("L", "R"): _tc[(q, f)] = PS["Arm" + q].matrix_world @ TIPS[q]
    return _tc[(side, f)]
M_BOLT = emit_mat("FX_ThunderBolt", (0.6, 0.88, 1.0, 1), 16.0)
M_BOLT2 = emit_mat("FX_ThunderCore", (0.95, 0.98, 1.0, 1), 22.0)
M_SCORCH = kmat("FX_Scorch", "1a1714", 0.0, 0.95)
FC = hit_frame(TK[0], CW)
flash_fx("TCF", FC, (tip_world("L", FC) + tip_world("R", FC)) / 2, (0.6, 0.9, 1.0, 1), 5.0, 18, 8)
ring_fx("TCR", FC, 10, (tip_world("L", FC) + tip_world("R", FC)) / 2, 0.5, 7.0, emit_mat("FX_ClapRing", (0.5, 0.85, 1.0, 1), 5.0), 0.1, axis='Y', a0=0.9)
for k in range(12):
    spark(f"TCS{k}", FC, (tip_world("L", FC) + tip_world("R", FC)) / 2, Vector((random.uniform(-9, 9), random.uniform(-6, 6), random.uniform(-2, 9))), 10, (0.6, 0.9, 1.0, 1), 14, 0.07)
# the arc strung between the claws while charges are left (until the 2nd hit in the game shot; the 3rd charge in the side shot)
for a, b in ((FC, hits[1]), (114, hits[2])):
    for j in range(2):
        arc = keyed_curve(f"TA{a}_{j}", lambda f, j=j: bolt_pts(tip_world("L", f) + Vector((0, 0, 0.3)), tip_world("R", f) + Vector((0, 0, 0.3)), 6, 0.9, f * 5 + j * 17),
                          a, b, 0.07 if j else 0.12, M_BOLT if j else M_BOLT2, n=6)
        key_hide(arc, 1, True); key_hide(arc, a, False); key_hide(arc, b + 1, True)
cams = [camA, camA, camB]
raptor_y = [RY0, RY0 + 5, RY0]
for i, fh in enumerate(hits):
    sp = TK[i + 1][1]
    gnd = Vector((0, raptor_y[i], 0.2)); top = gnd + Vector((random.uniform(-4, 4), random.uniform(-3, 3), 48))
    life = round(6 / sp)
    for j, (rad_, mat, jag) in enumerate(((0.45, M_BOLT, 3.0), (0.18, M_BOLT2, 2.4))):
        bo = keyed_curve(f"TB{i}_{j}", lambda f, jag=jag: bolt_pts(top, gnd + Vector((0, 0, 6)), 9, jag, (f // 2) * 31 + i), fh - 1, fh + life, rad_, mat, n=9)
        key_hide(bo, 1, True); key_hide(bo, fh - 1, False); key_hide(bo, fh + life + 1, True)
    for j in range(2):
        mid = top.lerp(gnd, 0.45 + 0.15 * j)
        br = keyed_curve(f"TBb{i}_{j}", lambda f, mid=mid, j=j: bolt_pts(mid, mid + Vector((random.choice((-1, 1)) * 7, 2, -9)), 5, 1.4, f * 3 + j), fh, fh + round(4 / sp), 0.12, M_BOLT, n=5)
        key_hide(br, 1, True); key_hide(br, fh, False); key_hide(br, fh + round(4 / sp) + 1, True)
    flash_fx(f"TF{i}", fh, gnd + Vector((0, 0, 4)), (0.7, 0.92, 1.0, 1), 6.0, 20, round(8 / sp))
    ring_fx(f"TR{i}", fh, round(12 / sp), gnd, 0.6, 10.0, emit_mat("FX_StrikeRing", (0.55, 0.88, 1.0, 1), 4.0), 0.1, a0=0.9)
    sc = fxobj(f"TSc{i}", bpy.data.meshes.new(f"TScM{i}"), M_SCORCH)
    bm = bmesh.new(); bmesh.ops.create_circle(bm, cap_ends=True, segments=24, radius=3.2); bm.to_mesh(sc.data); bm.free()
    sc.location = gnd + Vector((0, 0, -0.17))
    end = 113 if i < 2 else F1
    key_scale(sc, 1, 0); key_scale(sc, fh - 1, 0); key_scale(sc, fh, 1.0); key_scale(sc, end, 1.0); key_scale(sc, end + 1, 0)
    for k in range(10):
        spark(f"TK{i}_{k}", fh, gnd + Vector((0, 0, 1)), Vector((random.uniform(-10, 10), random.uniform(-10, 10), random.uniform(4, 12))), round(10 / sp), (0.65, 0.92, 1.0, 1), 14, 0.08)
    number(f"TN{i}", "20", fh + 1, Vector((0, raptor_y[i], 11.0)), cams[i], "7fe9ff", 2.5, round(26 / sp), 2.3)
    text_tag(f"TS{i}", "STUNNED 0.4 S", fh + 3, Vector((0, raptor_y[i], 15.0)), cams[i], "7fe9ff", round(30 / sp), 1.5)
text_tag("TC_Name", "SHOCK CLAWS C  THUNDER CLAP", 16, Vector((0, 4, 17)), camA, "7fe9ff", 24, 1.4)
text_tag("TC_Slow", "1/2 SPEED  3RD CHARGE", 116, Vector((0, 12, 26)), camB, "ffffff", 56, 1.4)
cuts([(1, camA), (114, camB)])
SCENE = {"name": "shockC"}
