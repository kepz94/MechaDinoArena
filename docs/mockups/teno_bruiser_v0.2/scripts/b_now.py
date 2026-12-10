# Scene NOW: today's scratch (TenoPose 1.x, TenoAttackServer: 0.12 up / 0.10 down / 0.25 back = 0.47 s, hit at 0.17 s,
# reach 5.5 x 2 = 11 studs from the claw). Game camera: a scratch at a raptor 14 studs ahead misses, the Teno steps in and
# scratches again (hit, 12). Then the same scratch from the side at 1/4 speed.
import bpy, math, random
from mathutils import Vector
random.seed(11)
F0, F1 = 1, 150
scn.frame_start, scn.frame_end = F0, F1
def scratch(t):
    up = {"ArmR.0": 95, "ArmR.2": 30, "Neck.2": -10, "Neck.0": 4, "Head.0": 6, "Torso.0": 8, "LegL.0": -8}
    dn = {"ArmR.0": -20, "ArmR.2": -10, "Neck.2": 6, "Neck.0": -6, "Head.0": -6, "Torso.0": -4, "LegL.0": 4}
    out = {}
    for k in set(up) | set(dn):
        out[k] = kf(t, [(0, 0), (0.12, up.get(k, 0)), (0.22, dn.get(k, 0)), (0.47, 0)])
    return out
L = 0.47
TK = [(14, 1.0, scratch, L), (52, 1.0, scratch, L), (84, 0.25, scratch, L)]
WALK0, WALK1 = 28, 46
def walk_base(f):
    run = env(f, WALK0, WALK1, 4) * 0.55
    ph = 2 * math.pi * f / 12
    d = {}
    for s, sg in (("L", 0.0), ("R", math.pi)):
        d["Leg" + s + ".0"] = 30 * math.sin(ph + sg) * run
        d["Shin" + s + ".0"] = -36 * max(0.0, -math.cos(ph + sg)) * run
        d["Foot" + s + ".0"] = 20 * math.sin(ph + sg + 1.0) * run
    return d
def rootb(f):
    y = smooth_follow(f, [(WALK0, 0.0), (WALK1, 6.0), (74, 6.0), (76, 0.0)])
    return (0.0, y, 0.0)
bake_takes(TK, F0, F1, base=walk_base, root_base=rootb)
RY = CHEST + 14 + 3
raptor_track(F0, F1, [(1, (0.0, RY)), (75, (0.0, RY)), (76, (0.0, 17.5))],
             lean_keys=[(hit_frame(TK[1], 0.17), -14), (hit_frame(TK[2], 0.17), -14)])
camA, la, ta = pov_cam("CamA_Game", follow_y=lambda f: rootb(f)[1])
keyed_cam(camA, 1, 75, la, ta)
camB = mk_cam("CamB_Side", 30)
keyed_cam(camB, 76, F1, lambda f: Vector((30, 9, 8)), lambda f: Vector((0, 10, 5.5)))
fh1 = hit_frame(TK[0], 0.17)
text_tag("NW_Miss", "MISS", fh1 + 1, Vector((0, RY, 13)), camA, "ff6b6b", 22, 1.4)
fh2 = hit_frame(TK[1], 0.17)
hitfx("NW_H2", fh2, Vector((0, RY - 2.5, 6)), camA, 12)
fh3 = hit_frame(TK[2], 0.17)
hitfx("NW_H3", fh3, Vector((0, 15.0, 6)), camB, 12)
text_tag("NW_Slow", "1/4 SPEED", 78, Vector((0, 10, 16)), camB, "ffffff", 66, 1.0)
cuts([(1, camA), (76, camB)])
SCENE = {"name": "now"}
