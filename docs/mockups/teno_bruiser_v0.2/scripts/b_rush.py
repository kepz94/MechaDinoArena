# Scene RUSH: Bull Rush (option B part, replaces Challenge Call): a 0.15 s crouch, a 25-stud dash in 0.4 s; the first dino
# hit takes 8 and is STUNNED 0.75 s. Game camera follows.
import bpy, math, random
from mathutils import Vector
random.seed(81)
F0, F1 = 1, 96
scn.frame_start, scn.frame_end = F0, F1
PC, PD, PE = 0.15, 0.40, 0.35
L = PC + PD + PE
def rush(t):
    run = kf(t, [(0, 0), (PC, 0.2), (PC + 0.08, 1.0), (PC + PD, 1.0), (L, 0)])
    cr = kf(t, [(0, 0), (PC, 1.0), (PC + 0.08, 0.2), (L, 0)])
    ph = 2 * math.pi * t / 0.3
    out = {"root_y": kf(t, [(0, 0), (PC, -0.6), (PC + PD, 25.0), (L, 25.5)]), "Torso.0": -18 * run + 6 * cr, "Neck.0": -10 * run,
           "Head.0": -6 * run}
    for s, sg in (("L", 0.0), ("R", math.pi)):
        out["Leg" + s + ".0"] = 34 * math.sin(ph + sg) * run + 24 * cr
        out["Shin" + s + ".0"] = -40 * max(0.0, -math.cos(ph + sg)) * run - 40 * cr
        out["Foot" + s + ".0"] = 22 * math.sin(ph + sg + 1.0) * run + 18 * cr
        out["Arm" + s + ".0"] = 30 * run
    return out
TK = [(14, 1.0, rush, L)]
bake_takes(TK, F0, F1)
RY = 25.0 + CHEST + 8.5
fh = 14 + round((PC + PD) * FPS)
raptor_track(F0, F1, [(1, (0, RY)), (fh, (0, RY)), (fh + 6, (0, RY + 6))], lean_keys=[(fh, -30)])
ry = lambda f: 0 if f < 14 else kf((f - 14) / FPS, [(0, 0), (PC, -0.6), (PC + PD, 25.0), (L, 25.5)])
camA, la, ta = pov_cam("CamA_Game", follow_y=ry)
keyed_cam(camA, 1, F1, la, ta, shake=lambda f: 0.4 * pulse(f, fh, 1, 5))
speed_lines("RL_", 14 + round(PC * FPS), fh, lambda f: Vector((0, ry(f), 0)), n=2, spread=(3, 7), zr=(2, 10))
hitfx("RU_H", fh, Vector((0, RY - 2, 7)), camA, 8, extra="STUNNED 0.75 S")
text_tag("RU_Name", "BULL RUSH  25 STUDS", 15, Vector((0, 18, 15)), camA, "ffd23c", 24, 1.1)
cuts([(1, camA)])
SCENE = {"name": "rush"}
