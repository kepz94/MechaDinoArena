# Scene B: Tail Lash (option B). The Teno cocks left (0.22 s), then whips round clockwise so the tail sweeps through the
# front (0.18 s, hit at 0.31 s), and finishes the turn (0.30 s). Trail on a 20-stud front arc. Game camera, then 1/2 speed.
import bpy, math, random
from mathutils import Vector
random.seed(31)
F0, F1 = 1, 140
scn.frame_start, scn.frame_end = F0, F1
W, S, R = 0.22, 0.18, 0.30
L = W + S + R
def lash(t):
    out = {"root_yaw": kf(t, [(0, 0), (W, 25), (W + S, -200), (L, -360)])}
    bend = kf(t, [(0, 0), (W, -10), (W + S * 0.5, 14), (W + S, 10), (L, 0)])
    for k in range(1, 6):
        out[f"Tail{k}.2"] = bend * (0.6 + 0.25 * k)
        out[f"Tail{k}.0"] = kf(t, [(0, 0), (W, 4), (W + S, 2), (L, 0)])
    out["Torso.0"] = kf(t, [(0, 0), (W, -6), (W + S, -10), (L, 0)])
    out["ShinL.0"] = out["ShinR.0"] = kf(t, [(0, 0), (W, -20), (W + S, -14), (L, 0)])
    out["LegL.0"] = out["LegR.0"] = kf(t, [(0, 0), (W, 12), (W + S, 8), (L, 0)])
    return out
TK = [(16, 1.0, lash, L), (76, 0.5, lash, L)]
bake_takes(TK, F0, F1)
RY0 = CHEST + 14 + 3
h1, h2 = hit_frame(TK[0], W + S * 0.5), hit_frame(TK[1], W + S * 0.5)
raptor_track(F0, F1, [(1, (0, RY0)), (h1, (0, RY0)), (h1 + 7, (-9, RY0 + 4)), (74, (-9, RY0 + 4)), (75, (0, RY0)),
                      (h2, (0, RY0)), (h2 + 12, (-9, RY0 + 4))], lean_keys=[(h1, -18), (h2, -18)])
camA, la, ta = pov_cam("CamA_Game")
keyed_cam(camA, 1, 74, la, ta, shake=lambda f: 0.25 * pulse(f, h1, 1, 4))
camB = mk_cam("CamB_High", 28)
keyed_cam(camB, 75, F1, lambda f: Vector((44, -24, 40)), lambda f: Vector((0, 6, 2)))
for i, tk in enumerate(TK):
    fs = hit_frame(tk, W + S * 0.35); fr = max(2, hit_frame(tk, W + S) - fs)
    slash(f"TL{i}", fs, fr + 1, Vector((0, 0, 8.5)), -110, 70, 14.0, 34.0, (1.0, 1.0, 1.0, 1), 1.6, 10, 7, a_peak=0.5)
hitfx("TL_H1", h1, Vector((0, RY0 - 2.5, 7)), camA, 11)
hitfx("TL_H2", h2, Vector((0, RY0 - 2.5, 7)), camB, 11)
text_tag("TL_Slow", "1/2 SPEED", 77, Vector((0, 8, 20)), camB, "ffffff", 58, 1.2)
cuts([(1, camA), (75, camB)])
SCENE = {"name": "B"}
