# Scene: KIT - the whole Herrera Kit v1.0 on the Herrera, one slow orbit (fit check of all 10 parts together; in game
# 4 ride at once). Glider wings folded along the flanks as they ride on a player.
import bpy, math, random
from mathutils import Vector
random.seed(201)
F0, F1 = 1, 144
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all()
wing_pose(KIT["glider"], F0, F1)
rroot.location = (-26.0, 46.0, RZ0); rroot.rotation_euler.z = rad(210)
p_idle(F0, F1); h_run(F0, F1); r_idle(F0, F1)
for f in range(F0, F1 + 1):
    w = 0.5 + 0.5 * math.sin(2 * math.pi * f / 48)
    mkey(KIT["breaker"]["volt"], f, 3 + 3 * w)
    mkey(KIT["strobe"]["led"], f, 2 + 2 * w)
    mkey(KIT["quills"]["hot"], f, 2.5 + 2 * w)
    mkey(KIT["goo"]["goo"], f, 1.4 + 1 * w)
cam = mk_cam("Cam_Orbit", 32)
keys = []
for f in range(F0, F1 + 1):
    a = rad(30 + 360 * (f - F0) / (F1 - F0))
    keys.append((f, (math.sin(a) * 26, -math.cos(a) * 26 + 0, 13 + 2 * math.sin(a * 2)), (0, 0, 7.5)))
cam_path(cam, keys, (F0, F1))
cuts([(1, cam)])
fxcol()
SCENE = {"name": "kit"}
