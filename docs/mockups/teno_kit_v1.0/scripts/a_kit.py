# Scene: KIT - the whole Teno Kit v1.0 on the Teno, one slow orbit (fit check of all 7 parts together; in game up to 4
# ride at once). The pincer idles a little open, the beacon turns, every glow breathes.
import bpy, math, random
from mathutils import Vector
random.seed(301)
F0, F1 = 1, 144
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all()
rroot.location = (-26.0, 46.0, RZ0); rroot.rotation_euler.z = rad(210)
p_idle(F0, F1); t_walk(F0, F1); r_idle(F0, F1)
spin = KIT["tchallenge"]["spin"]
bake(spin, "rotation_euler", 2, lambda f: rad(9 * f), F0, F1)
for f in range(F0, F1 + 1):
    w = 0.5 + 0.5 * math.sin(2 * math.pi * f / 48)
    mkey(KIT["tmortar"]["hot"], f, 2 + 2 * w)
    mkey(KIT["tstomp"]["magma"], f, 2 + 2 * w)
    mkey(KIT["tbellow"]["glow"], f, 2 + 1.5 * w)
    mkey(KIT["tchallenge"]["red"], f, 2 + 2.5 * (0.5 + 0.5 * math.sin(2 * math.pi * f / 16)))
    mkey(KIT["tleap"]["coil"], f, 2 + 2 * w)
    mkey(KIT["tmud"]["glow"], f, 2.5 + 2 * w)
    mkey(KIT["tgrab"]["glow"], f, 2 + 2 * w)
cam = mk_cam("Cam_Orbit", 30)
keys = []
for f in range(F0, F1 + 1):
    a = rad(40 + 360 * (f - F0) / (F1 - F0))
    keys.append((f, (math.sin(a) * 42, -math.cos(a) * 42 - 8, 16 + 3 * math.sin(a * 2)), (0, -7, 7.0)))
cam_path(cam, keys, (F0, F1))
cuts([(1, cam)])
fxcol()
SCENE = {"name": "kit"}
