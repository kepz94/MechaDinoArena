# Scene: KIT - the whole Pachy Kit v1.0 on the pachy, one slow orbit (fit check of all 8 parts together)
import bpy, math, random
from mathutils import Vector
random.seed(129)
F0, F1 = 1, 144
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all()
rroot.location = (-26.0, 46.0, RZ0); rroot.rotation_euler.z = rad(210)
p_idle(F0, F1); p_legs(F0, F1); r_idle(F0, F1)
for f in range(F0, F1 + 1):
    w = 0.5 + 0.5 * math.sin(2 * math.pi * f / 48)
    mkey(KIT["visor"]["lens"], f, 1.2 + 1.2 * w)
    mkey(KIT["blood"]["blood"], f, 1.4 + 0.8 * w)
    mkey(KIT["servo"]["coil"], f, 1.0 + 0.8 * w)
cam = mk_cam("Cam_Orbit", 32)
keys = []
for f in range(F0, F1 + 1):
    a = rad(30 + 360 * (f - F0) / (F1 - F0))
    keys.append((f, (math.sin(a) * 30, -math.cos(a) * 30 + 2, 14 + 2 * math.sin(a * 2)), (0, 2, 8.5)))
cam_path(cam, keys, (F0, F1))
cuts([(1, cam)])
fxcol()
SCENE = {"name": "kit"}
