# Scene: KIT - the whole Dilo Kit v1.0 on the Dilo, one slow orbit (fit check of all 8 parts together; in game up to 4
# ride at once). The gatling barrels turn, the reactor fins breathe, every glow pulses.
import bpy, math, random
from mathutils import Vector
random.seed(401)
F0, F1 = 1, 144
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all()
rroot.location = (-34.0, 52.0, RZ0); rroot.rotation_euler.z = rad(210)
p_idle(F0, F1); d_walk(F0, F1); r_idle(F0, F1)
no_hooks(F0, F1)
for sp, s in KIT["dgatling"]["spins"]:
    bake(sp, "rotation_euler", 1, lambda f, s=s: rad(s * 6 * f), F0, F1)
for k, fin in enumerate(KIT["dover"]["fins"]):
    local_rot(fin, 'X', lambda f, k=k: -6 - 6 * math.sin(2 * math.pi * f / 48 - 0.5 * k), F0, F1)
for f in range(F0, F1 + 1):
    for i, k in enumerate(KIT_PREFIX):
        mkey(KIT[k]["glow"], f, 2 + 2 * (0.5 + 0.5 * math.sin(2 * math.pi * f / 48 + i)))
cam = mk_cam("Cam_Orbit", 30)
keys = []
for f in range(F0, F1 + 1):
    a = rad(40 + 360 * (f - F0) / (F1 - F0))
    keys.append((f, (math.sin(a) * 30, -math.cos(a) * 30 + 2, 15 + 3 * math.sin(a * 2)), (0, 1.5, 9.5)))
cam_path(cam, keys, (F0, F1))
cuts([(1, cam)])
fxcol()
SCENE = {"name": "kit"}
