# Scene: KIT - the whole Troodon Kit v1.0 on the Troodon, one slow orbit (fit check of all 10 parts together; in game the
# Bloom Tank + up to 4 button parts ride at once). The drone rotor turns, the portal rings and the tank glow, every glow pulses.
import bpy, math, random
from mathutils import Vector
random.seed(501)
F0, F1 = 1, 144
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all()
rroot.location = (-30.0, 46.0, RZ0); rroot.rotation_euler.z = rad(210)
p_idle(F0, F1); d_walk(F0, F1); r_idle(F0, F1)
no_hooks(F0, F1)
bake(KIT["omender"]["rotor"], "rotation_euler", 2, lambda f: rad(9 * f), F0, F1)
bake(KIT["osentry"]["head"], "rotation_euler", 2, lambda f: rad(25 * math.sin(2 * math.pi * f / 72)), F0, F1)
for f in range(F0, F1 + 1):
    for i, k in enumerate(KIT_PREFIX):
        mkey(KIT[k]["glow"], f, 2 + 2 * (0.5 + 0.5 * math.sin(2 * math.pi * f / 48 + i)))
cam = mk_cam("Cam_Orbit", 30)
keys = []
for f in range(F0, F1 + 1):
    a = rad(40 + 360 * (f - F0) / (F1 - F0))
    keys.append((f, (math.sin(a) * 24, -math.cos(a) * 24 + 1, 12 + 3 * math.sin(a * 2)), (0, 0.0, ZZ + 1.2)))
cam_path(cam, keys, (F0, F1))
cuts([(1, cam)])
fxcol()
SCENE = {"name": "kit"}
