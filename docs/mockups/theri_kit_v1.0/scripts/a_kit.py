# Scene: KIT - the whole Therizino Kit v1.0 on the Therizino, one slow orbit (fit check of all 7 parts together; in game up
# to 4 ride at once). The rotors and knee gears turn, the feather racks breathe, every glow pulses.
import bpy, math, random
from mathutils import Vector
random.seed(401)
F0, F1 = 1, 144
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all()
rroot.location = (-34.0, 52.0, RZ0); rroot.rotation_euler.z = rad(210)
p_idle(F0, F1); z_walk(F0, F1); r_idle(F0, F1)
for rot, s, R in KIT["zdeflect"]["rotors"]:
    bake(rot, "rotation_euler", 0, lambda f, s=s: rad(s * 6 * f), F0, F1)
for g, s in KIT["zclock"]["gears"]:
    bake(g, "rotation_euler", 0, lambda f: rad(4 * f), F0, F1)
for hv, s, k in KIT["zfeather"]["blades"]:
    local_rot(hv, 'Y', lambda f, k=k: 3 * math.sin(2 * math.pi * f / 48 - 0.4 * k), F0, F1)
for f in range(F0, F1 + 1):
    w = 0.5 + 0.5 * math.sin(2 * math.pi * f / 48)
    for i, k in enumerate(("zhook", "zfeather", "zharvest", "zgrapple", "zdeflect", "zclock", "zsnare")):
        mkey(KIT[k]["glow"], f, 2 + 2 * (0.5 + 0.5 * math.sin(2 * math.pi * f / 48 + i)))
    skey("t_anim", f, f / 24.0)
cam = mk_cam("Cam_Orbit", 30)
keys = []
for f in range(F0, F1 + 1):
    a = rad(40 + 360 * (f - F0) / (F1 - F0))
    keys.append((f, (math.sin(a) * 58, -math.cos(a) * 58 + 2, 22 + 4 * math.sin(a * 2)), (0, 1, 11.5)))
cam_path(cam, keys, (F0, F1))
cuts([(1, cam)])
fxcol()
SCENE = {"name": "kit"}
