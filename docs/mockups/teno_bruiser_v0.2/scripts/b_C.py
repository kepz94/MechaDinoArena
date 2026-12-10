# Scene C: Scratch (tuned) (option C). Today's scratch slower (0.16 up / 0.12 down / 0.30 back = 0.58 s, hit at 0.22 s),
# a 4-stud step and a white rake trail, 15 studs, 100 degrees. Game camera on a raptor 14 studs ahead, then 1/2 speed.
import bpy, math, random
from mathutils import Vector
random.seed(51)
F0, F1 = 1, 130
scn.frame_start, scn.frame_end = F0, F1
W, S, R = 0.16, 0.12, 0.30
L = W + S + R
def scr(t):
    up = {"ArmR.0": 110, "ArmR.2": 35, "Neck.2": -12, "Neck.0": 5, "Head.0": 8, "Torso.0": 10, "LegL.0": -8}
    dn = {"ArmR.0": -30, "ArmR.2": -15, "Neck.2": 8, "Neck.0": -8, "Head.0": -8, "Torso.0": -8, "LegL.0": 10}
    out = {k: kf(t, [(0, 0), (W, up.get(k, 0)), (W + S, dn.get(k, 0)), (L, 0)]) for k in set(up) | set(dn)}
    out["root_y"] = kf(t, [(0, 0), (W + S, 4.0), (L, 4.0)])
    return out
TK = [(16, 1.0, scr, L), (72, 0.5, scr, L)]
bake_takes(TK, F0, F1)
RY0 = CHEST + 14 + 3
h1, h2 = hit_frame(TK[0], W + S * 0.5), hit_frame(TK[1], W + S * 0.5)
raptor_track(F0, F1, [(1, (0, RY0)), (h1, (0, RY0)), (h1 + 6, (0, RY0 + 3)), (70, (0, RY0 + 3)), (71, (0, RY0)),
                      (h2, (0, RY0)), (h2 + 10, (0, RY0 + 3))], lean_keys=[(h1, -14), (h2, -14)])
camA, la, ta = pov_cam("CamA_Game", follow_y=lambda f: smooth_follow(f, [(16, 0), (24, 4)]) if f < 71 else 0)
keyed_cam(camA, 1, 70, la, ta)
camB = mk_cam("CamB_Side", 30)
keyed_cam(camB, 71, F1, lambda f: Vector((30, 11, 8)), lambda f: Vector((0, 12, 5.5)))
for i, tk in enumerate(TK):
    fs = hit_frame(tk, W); fr = max(2, hit_frame(tk, W + S) - fs)
    slash(f"SC{i}", fs, fr + 1, Vector((-1.0, CHEST + 3, 11.5)), 50, -50, 5.0, 15.0, (1.0, 1.0, 1.0, 1), 4.5, 8, 10, tilt=30)
hitfx("SC_H1", h1, Vector((0, RY0 - 2.5, 6)), camA, 12)
hitfx("SC_H2", h2, Vector((0, RY0 - 2.5, 6)), camB, 12)
text_tag("SC_Slow", "1/2 SPEED", 73, Vector((0, 12, 16)), camB, "ffffff", 52, 1.0)
cuts([(1, camA), (71, camB)])
SCENE = {"name": "C"}
