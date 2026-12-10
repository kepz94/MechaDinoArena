# Scene STAMPEDE (option A part, replaces Herd Bellow): a 0.25 s crouch, then a 1 s charge 45 studs ahead; a raptor in the
# way takes 10 and is knocked aside. Game camera follows.
import bpy, math, random
from mathutils import Vector
random.seed(61)
F0, F1 = 1, 110
scn.frame_start, scn.frame_end = F0, F1
PC, PD, PE = 0.25, 1.0, 0.35
L = PC + PD + PE
def stamp(t):
    run = kf(t, [(0, 0), (PC, 0.2), (PC + 0.15, 1.0), (PC + PD, 1.0), (L, 0)])
    cr = kf(t, [(0, 0), (PC, 1.0), (PC + 0.15, 0.2), (PC + PD, 0.1), (L, 0)])
    ph = 2 * math.pi * t / 0.42
    out = {"root_y": kf(t, [(0, 0), (PC, -0.8), (PC + PD, 45.0), (L, 47.0)]), "Torso.0": -14 * run + 6 * cr, "Neck.0": -8 * run,
           "Head.0": 6 * run}
    for s, sg in (("L", 0.0), ("R", math.pi)):
        out["Leg" + s + ".0"] = 34 * math.sin(ph + sg) * run + 24 * cr
        out["Shin" + s + ".0"] = -40 * max(0.0, -math.cos(ph + sg)) * run - 40 * cr
        out["Foot" + s + ".0"] = 22 * math.sin(ph + sg + 1.0) * run + 18 * cr
        out["Arm" + s + ".0"] = 28 * math.sin(ph + sg + math.pi) * run
    for k in range(1, 6): out[f"Tail{k}.0"] = 3 * run
    return out
TK = [(14, 1.0, stamp, L)]
bake_takes(TK, F0, F1)
RY = 32.0
fh = 14 + round((PC + PD * (RY - 2 - CHEST) / 45.0) * FPS)
raptor_track(F0, F1, [(1, (0, RY)), (fh, (0, RY)), (fh + 8, (13, RY + 6))], lean_keys=[(fh, -24)])
bake(rroot, "rotation_euler", 1, lambda f: rad(-70 * sstep(fh, fh + 8, f)), F0, F1)
ry = lambda f: 0 if f < 14 else kf((f - 14) / FPS, [(0, 0), (PC, -0.8), (PC + PD, 45.0), (L, 47.0)])
camA, la, ta = pov_cam("CamA_Game", follow_y=ry)
keyed_cam(camA, 1, F1, la, ta, shake=lambda f: 0.35 * pulse(f, fh, 1, 5))
speed_lines("SL_", 14 + round(PC * FPS), 14 + round((PC + PD) * FPS), lambda f: Vector((0, ry(f), 0)), n=2, spread=(4, 9), zr=(2, 12))
for k in range(6):
    puff(f"ST_Dust{k}", 14 + round(PC * FPS) + 3 * k, Vector((random.uniform(-2, 2), 6 * k, 0.4)), (0.75, 0.66, 0.5), 1.0, 3.5, 22, Vector((0, -2, 1)), 0.7)
hitfx("ST_H", fh, Vector((2, RY, 7)), camA, 10, extra="KNOCKED ASIDE")
text_tag("ST_Name", "STAMPEDE  45 STUDS", 16, Vector((0, 20, 16)), camA, "ffd23c", 30, 1.1)
cuts([(1, camA)])
SCENE = {"name": "stampede"}
