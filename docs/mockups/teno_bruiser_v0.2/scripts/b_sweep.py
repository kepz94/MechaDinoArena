# Scene SWEEP: Tail Sweep (option A part, replaces Challenge Call): a full tail spin, 14 damage in 16 studs, 12-stud
# knockback. Game camera, then a high view at 1/2 speed.
import bpy, math, random
from mathutils import Vector
random.seed(71)
F0, F1 = 1, 130
scn.frame_start, scn.frame_end = F0, F1
W, S, R = 0.12, 0.50, 0.20
L = W + S + R
def sweep(t):
    out = {"root_yaw": kf(t, [(0, 0), (W, 15), (W + S, -360), (L, -360)])}
    for k in range(1, 6):
        out[f"Tail{k}.2"] = kf(t, [(0, 0), (W, -6), (W + S * 0.5, 10), (W + S, 4), (L, 0)]) * (0.5 + 0.3 * k)
        out[f"Tail{k}.0"] = kf(t, [(0, 0), (W, 5), (W + S, 5), (L, 0)])
    out["ShinL.0"] = out["ShinR.0"] = kf(t, [(0, 0), (W, -22), (W + S, -18), (L, 0)])
    out["LegL.0"] = out["LegR.0"] = kf(t, [(0, 0), (W, 14), (W + S, 10), (L, 0)])
    return out
TK = [(16, 1.0, sweep, L), (70, 0.5, sweep, L)]
bake_takes(TK, F0, F1)
RY0 = CHEST + 14
def hitt(tk):  # the tail passes the front when the tail heading (180 - yaw) crosses 360
    yaw_at = lambda t: sweep(t)["root_yaw"]
    t = W
    while t < W + S and 180 - yaw_at(t) < 360: t += 0.01
    return hit_frame(tk, t)
h1, h2 = hitt(TK[0]), hitt(TK[1])
raptor_track(F0, F1, [(1, (0, RY0)), (h1, (0, RY0)), (h1 + 7, (0, RY0 + 12)), (68, (0, RY0 + 12)), (69, (0, RY0)),
                      (h2, (0, RY0)), (h2 + 12, (0, RY0 + 12))], lean_keys=[(h1, -24), (h2, -24)])
camA, la, ta = pov_cam("CamA_Game")
keyed_cam(camA, 1, 68, la, ta, shake=lambda f: 0.3 * pulse(f, h1, 1, 4))
camB = mk_cam("CamB_High", 28)
keyed_cam(camB, 69, F1, lambda f: Vector((46, -30, 46)), lambda f: Vector((0, 2, 2)))
for i, tk in enumerate(TK):
    fs = hit_frame(tk, W); fr = max(2, hit_frame(tk, W + S) - fs)
    slash(f"SW{i}", fs, fr + 1, Vector((0, 0, 8.0)), 180, 540, 12.0, 34.0, (1.0, 1.0, 1.0, 1), 1.6, 16, 6, a_peak=0.5)
hitfx("SW_H1", h1, Vector((0, RY0, 7)), camA, 14, extra="KNOCKBACK 12")
hitfx("SW_H2", h2, Vector((0, RY0, 7)), camB, 14)
text_tag("SW_Name", "TAIL SWEEP", 17, Vector((0, 14, 18)), camA, "ffd23c", 28, 1.1)
text_tag("SW_Slow", "1/2 SPEED", 71, Vector((0, 4, 22)), camB, "ffffff", 52, 1.2)
cuts([(1, camA), (69, camB)])
SCENE = {"name": "sweep"}
