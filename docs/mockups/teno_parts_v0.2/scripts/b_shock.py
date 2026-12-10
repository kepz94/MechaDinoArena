# Scene SHOCK: Shock Claws (Kepu 2026-12-10 00:05 pick #14). The Teno charges its claws (0.4 s flex: blue sparks crawl over
# both hands, a SHOCK 3 counter). The next 3 Claw Slams within 8 s each add a shock: lightning from the claws into the
# target, +6 damage (14 + 6 = 20) and STUNNED 0.4 s. Game camera: charge, then two shocked Claw Slams on a raptor; then the
# third shocked slam from the side at 1/2 speed.
import bpy, bmesh, math, random
from mathutils import Vector
random.seed(141)
F0, F1 = 1, 176
scn.frame_start, scn.frame_end = F0, F1
CW, CL = 0.40, 0.62
W, S, R = 0.22, 0.14, 0.30
L = W + S + R
HIT = W + S
def charge(t):
    p = {"ArmR.0": 70, "ArmL.0": 70, "ArmR.2": 22, "ArmL.2": -22, "Torso.0": 8, "Neck.0": -6, "Head.0": -4, "LegL.0": -6,
         "LegR.0": -6}
    return {k: kf(t, [(0, 0), (CW * 0.6, v), (CW, v * 1.1), (CL, 0)]) for k, v in p.items()}
def slam(t):
    up = {"Torso.0": 40, "Neck.0": -12, "Head.0": -10, "ArmR.0": 150, "ArmL.0": 150, "ArmR.2": 18, "ArmL.2": -18,
          "LegL.0": -22, "LegR.0": -22, "ShinL.0": 12, "ShinR.0": 12, "FootL.0": 10, "FootR.0": 10,
          "Tail1.0": -8, "Tail2.0": -6, "Tail3.0": -4}
    dn = {"Torso.0": -16, "Neck.0": -6, "Head.0": 6, "ArmR.0": -45, "ArmL.0": -45, "ArmR.2": -6, "ArmL.2": 6,
          "LegL.0": 20, "LegR.0": -4, "ShinL.0": -18, "ShinR.0": -26, "FootL.0": 6, "FootR.0": 14,
          "Tail1.0": 8, "Tail2.0": 6, "Tail3.0": 4}
    out = {k: kf(t, [(0, 0), (W, up.get(k, 0)), (W + S, dn.get(k, 0)), (W + S + 0.06, dn.get(k, 0) * 0.9), (L, 0)])
           for k in set(up) | set(dn)}
    out["root_y"] = kf(t, [(0, 0), (W, -1.0), (W + S, 8.0), (L, 8.0)])
    return out
TK = [(14, 1.0, charge, CL), (40, 1.0, slam, L), (68, 1.0, slam, L), (112, 0.5, slam, L)]
def rootb(f):
    if f < 68: return (0, 0, 0)
    if f < 112: return (0, 8.0, 0)
    return (0, 0, 0)
scn.frame_set(1); bpy.context.view_layer.update()
TIPS = {s: tip_local(PS["Arm" + s]) for s in ("L", "R")}
bake_takes(TK, F0, F1, root_base=rootb)
RY0 = CHEST + 14 + 3
hits = [hit_frame(tk, HIT) for tk in TK[1:]]
raptor_track(F0, F1, [(1, (0, RY0)), (hits[0], (0, RY0)), (hits[0] + 6, (0, RY0 + 5)), (hits[1], (0, RY0 + 5)),
                      (hits[1] + 6, (0, RY0 + 10)), (111, (0, RY0 + 10)), (112, (0, RY0)), (hits[2], (0, RY0)),
                      (hits[2] + 10, (0, RY0 + 5))],
             lean_keys=[(h, -18) for h in hits] + [(h + 4, 10) for h in hits] + [(h + 7, -8) for h in hits])
def ty(f):
    if f < 112: return smooth_follow(f, [(40, 0), (50, 8), (68, 8), (78, 16)])
    return smooth_follow(f, [(112, 0), (132, 8)])
camA, la, ta = pov_cam("CamA_Game", follow_y=lambda f: ty(f))
keyed_cam(camA, 1, 111, la, ta, shake=lambda f: sum(0.35 * pulse(f, h, 1, 4) for h in hits[:2]))
camB = mk_cam("CamB_Side", 30)
keyed_cam(camB, 112, F1, lambda f: Vector((34, 12, 9)), lambda f: Vector((0, 13, 7)), shake=lambda f: 0.3 * pulse(f, hits[2], 1, 5))
_tc = {}
def tip_world(side, f):
    if (side, f) not in _tc:
        scn.frame_set(f); bpy.context.view_layer.update()
        for s in ("L", "R"): _tc[(s, f)] = PS["Arm" + s].matrix_world @ TIPS[s]
    return _tc[(side, f)]
M_GLOW = emit_mat("FX_ShockGlow", (0.45, 0.85, 1.0, 1), 7.0)
M_BOLT = emit_mat("FX_ShockBolt", (0.75, 0.95, 1.0, 1), 9.0)
CH0 = hit_frame(TK[0], CW * 0.5)                 # the claws light up
CHARGED = [(CH0, hits[1] + 2), (112, hits[2] + 2)]   # the glow rides the claws while a charge is left
# --- the charged claws: a glowing ball on each hand + small arcs crawling over it, flickering
for side in ("L", "R"):
    gb = fxobj(f"SG{side}", ico_mesh("ShockBall", 0.5, 2), M_GLOW)
    key_scale(gb, 1, 0)
    for a, b in CHARGED:
        key_scale(gb, a - 1, 0)
        for f in range(a, b + 1):
            key_loc(gb, f, tip_world(side, f) + Vector((0, 0, 0.3)))
            key_scale(gb, f, 1.05 + 0.25 * math.sin(f * 2.3) + 0.15 * random.random())
        key_scale(gb, b + 1, 0)
    for j in range(2):
        for a, b in CHARGED:
            arc = keyed_curve(f"SA{side}{j}_{a}", lambda f, side=side, j=j: bolt_pts(
                tip_world(side, f) + Vector((0.3 * (j - 0.5), 0, 0.2)),
                tip_world(side, f) + Vector((random.uniform(-1.2, 1.2), random.uniform(-0.6, 1.2), random.uniform(0.6, 1.8))),
                4, 0.35, f * 7 + j), a, b, 0.05, M_BOLT, n=4)
            key_hide(arc, 1, True); key_hide(arc, a, False); key_hide(arc, b + 1, True)
flash_fx("SChg", CH0, tip_world("R", CH0) * 0.5 + tip_world("L", CH0) * 0.5 + Vector((0, 0, 1)), (0.5, 0.9, 1.0, 1), 3.0, 14, 8)
# --- each shocked hit: 3 bolts from the claws into the raptor's chest, a blue flash, 20 and STUNNED
cams = [camA, camA, camB]
raptor_y = [RY0, RY0 + 5, RY0]
for i, fh in enumerate(hits):
    sp = TK[i + 1][1]
    tgt = Vector((0, raptor_y[i] - 1.5, 6.5))
    for j in range(3):
        side = "L" if j == 0 else ("R" if j == 1 else "L")
        life = round(6 / sp)
        bo = keyed_curve(f"SB{i}_{j}", lambda f, side=side, j=j, tgt=tgt: bolt_pts(
            tip_world(side, f) + Vector((0, 0, 0.3)), tgt + Vector((random.uniform(-1, 1), 0, random.uniform(-1, 1.5))), 6, 1.1, f * 13 + j),
            fh, fh + life, 0.09, M_BOLT, n=6)
        key_hide(bo, 1, True); key_hide(bo, fh, False); key_hide(bo, fh + life + 1, True)
    flash_fx(f"SF{i}", fh, tgt, (0.5, 0.9, 1.0, 1), 3.2, 16, round(7 / sp))
    for k in range(8):
        spark(f"SK{i}_{k}", fh, tgt, Vector((random.uniform(-7, 7), random.uniform(-3, 5), random.uniform(2, 9))), round(9 / sp),
              (0.55, 0.9, 1.0, 1), 14, 0.07)
    number(f"SN{i}", "20", fh + 1, Vector((0, raptor_y[i], 11.0)), cams[i], "7fe9ff", 2.5, round(26 / sp), 2.3)
    text_tag(f"SS{i}", "STUNNED 0.4 S", fh + 3, Vector((0, raptor_y[i], 15.0)), cams[i], "7fe9ff", round(30 / sp), 1.0)
# the counter over the Teno (charges left)
text_tag("SC3", "SHOCK x3", CH0 + 2, Vector((0, 2, 15)), camA, "7fe9ff", hits[0] - CH0 - 2, 1.1)
text_tag("SC2", "SHOCK x2", hits[0] + 2, Vector((0, 10, 15)), camA, "7fe9ff", hits[1] - hits[0] - 2, 1.1)
text_tag("SC1", "SHOCK x1", hits[1] + 2, Vector((0, 18, 15)), camA, "7fe9ff", 111 - hits[1] - 2, 1.1)
text_tag("S_Slow", "1/2 SPEED  3RD CHARGE", 114, Vector((0, 13, 21)), camB, "ffffff", 56, 1.0)
cuts([(1, camA), (112, camB)])
SCENE = {"name": "shock"}
