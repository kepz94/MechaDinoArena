# Scene A: Rake & Lunge (option A). Each tap: the Teno rears a little (0.18 s), lunges 8 studs and rakes both claws down
# (0.15 s, hit at 0.26 s) with a big white two-claw slash in front of the head, 16 studs, 120 degrees; 0.30 s back.
# Game camera: two taps on a raptor 14 studs ahead (hit, hit), then the rake from the side at 1/2 speed.
import bpy, math, random
from mathutils import Vector
random.seed(21)
F0, F1 = 1, 150
scn.frame_start, scn.frame_end = F0, F1
W, S, R = 0.18, 0.15, 0.30
L = W + S + R
def rake(t):
    up = {"ArmR.0": 120, "ArmL.0": 120, "ArmR.2": 25, "ArmL.2": -25, "Torso.0": 16, "Neck.0": 6, "Head.0": 8,
          "LegL.0": -10, "LegR.0": -10, "ShinL.0": -14, "ShinR.0": -14}
    dn = {"ArmR.0": -35, "ArmL.0": -35, "ArmR.2": -15, "ArmL.2": 15, "Torso.0": -12, "Neck.0": -10, "Head.0": -10,
          "LegL.0": 18, "LegR.0": -6, "ShinL.0": -8, "ShinR.0": -20}
    out = {k: kf(t, [(0, 0), (W, up.get(k, 0)), (W + S, dn.get(k, 0)), (L, 0)]) for k in set(up) | set(dn)}
    out["root_y"] = kf(t, [(0, 0), (W * 0.5, -0.6), (W + S, 8.0), (L, 8.0)])
    return out
TK = [(14, 1.0, rake, L), (40, 1.0, rake, L), (86, 0.5, rake, L)]
def rootb(f):
    if f < 40: return (0, 0, 0)
    if f < 86: return (0, 8.0, 0)
    return (0, 0, 0)
bake_takes(TK, F0, F1, root_base=rootb)
RY0 = CHEST + 14 + 3
h1, h2, h3 = hit_frame(TK[0], W + S * 0.5), hit_frame(TK[1], W + S * 0.5), hit_frame(TK[2], W + S * 0.5)
raptor_track(F0, F1, [(1, (0, RY0)), (h1, (0, RY0)), (h1 + 6, (0, RY0 + 5)), (h2, (0, RY0 + 5)), (h2 + 6, (0, RY0 + 10)),
                      (85, (0, RY0 + 10)), (86, (0, RY0)), (h3, (0, RY0)), (h3 + 10, (0, RY0 + 5))],
             lean_keys=[(h1, -18), (h2, -18), (h3, -18)])
def ty(f):
    if f < 86: return smooth_follow(f, [(14, 0), (14 + 8, 8), (40, 8), (48, 16)])
    return smooth_follow(f, [(86, 0), (102, 8)])
camA, la, ta = pov_cam("CamA_Game", follow_y=lambda f: ty(f))
keyed_cam(camA, 1, 85, la, ta, shake=lambda f: 0.25 * (pulse(f, h1, 1, 4) + pulse(f, h2, 1, 4)))
camB = mk_cam("CamB_Side", 30)
keyed_cam(camB, 86, F1, lambda f: Vector((34, 14, 9)), lambda f: Vector((0, 14, 6)))
for i, (tk, cam) in enumerate(((TK[0], camA), (TK[1], camA), (TK[2], camB))):
    fs = hit_frame(tk, W); fr = max(2, hit_frame(tk, W + S) - fs)
    cy = (0 if i == 0 else 8) if i < 2 else 0
    base = Vector((0, CHEST + 6 + cy, 12.5))
    slash(f"RA{i}a", fs, fr + 1, base, -60, 60, 6.0, 17.0, (1.0, 1.0, 1.0, 1), 4.5, 9, 11, tilt=32)
    slash(f"RA{i}b", fs + 1, fr + 1, base + Vector((0, 0.6, -1.6)), -55, 55, 5.0, 15.0, (1.0, 0.85, 0.35, 1), 4.0, 9, 11, tilt=32)
hitfx("RA_H1", h1, Vector((0, RY0 - 2.5, 6)), camA, 14)
hitfx("RA_H2", h2, Vector((0, RY0 + 2.5, 6)), camA, 14)
hitfx("RA_H3", h3, Vector((0, RY0 - 2.5, 6)), camB, 14)
text_tag("RA_Lunge", "LUNGE 8", 15, Vector((7, 10, 3)), camA, "ffffff", 30, 0.9)
text_tag("RA_Slow", "1/2 SPEED", 88, Vector((0, 14, 18)), camB, "ffffff", 60, 1.0)
cuts([(1, camA), (86, camB)])
SCENE = {"name": "A"}
