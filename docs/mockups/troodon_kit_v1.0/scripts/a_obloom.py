# Scene: BLOOM TANK (Tail-Base Cell, passive) - the tank feeds the troodon's glow zones: every zone its glow pods splat blooms 27
# studs wide and lasts 4 s (full power); when a zone ends (star) squadmates and the troodon inside heal 5 and enemies inside
# stay slowed 1.5 s more. No button: it is always on.
import bpy, bmesh, math, random
from mathutils import Vector
random.seed(81)
F0, F1 = 1, 150
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); ob_ = KIT["obloom"]
show_only("obloom")
RY0 = 13.0
rroot.location = (1.0, RY0, RZ0); rroot.rotation_euler.z = rad(180)
ATT, DROP = 16, 22
END = DROP + 97
ZC = Vector((1.0, RY0 - 2.0, 0.15))
p_idle(F0, F1, lean=lambda f: -10 * env(f, ATT - 6, ATT + 2, 3) + 8 * pulse(f, ATT, 1, 6),
       neck=lambda f: -10 * env(f, ATT - 6, ATT + 2, 3), head=lambda f: 12 * pulse(f, ATT, 1, 5), jaw=lambda f: -26 * env(f, ATT - 4, ATT + 4, 2))
d_walk(F0, F1, crouch=lambda f: 0.3 * env(f, ATT - 6, ATT + 4, 3))
r_idle(F0, F1, lean=lambda f: -12 * pulse(f, ATT + 1, 1, 6) + 4 * env(f, DROP, END, 8) * math.sin(f * 0.3),
       head=lambda f: 12 * pulse(f, ATT + 1, 1, 6))
no_hooks(F0, F1)
for f in range(F0, F1 + 1):
    mkey(ob_["glow"], f, 3 + 6 * env(f, DROP - 4, DROP + 10, 4) * (0.6 + 0.4 * math.sin(f * 1.1)) + 10 * pulse(f, END, 1, 8))
# bubbles rise in the tank while it feeds the zone
for k, b in enumerate(ob_["bubbles"]):
    z0 = b.location.z
    bake(b, "location", 2, lambda f, z0=z0, k=k: z0 + 0.5 * (((f * (0.06 + 0.01 * k)) + k * 0.2) % 1.0), F0, F1)
M_L = (0.66, 1.0, 0.24, 1)
MOUTH = world_of(Vector((0, 8.3, 2.6)), PS["Head"], ATT)
glob("OB_Pod", ATT, DROP, lambda f: arc_pts((f - ATT) / (DROP - ATT), MOUTH, ZC + Vector((0, 0, 1.0)), 3.0), M_L, 0.25, 10, 4)
flash_fx("OB_Hit", DROP, ZC + Vector((0, 0, 1.2)), M_L, 4.0, 14, 6)
M_ZONE = emit_mat("FX_BloomZone", M_L, 1.3)
disc = fxobj("OB_Zone", fan_mesh("OBZoneM", 27.0, -180, 180, 64), M_ZONE); disc.location = ZC
key_scale(disc, 1, 0); key_scale(disc, DROP - 1, 0)
for f in range(DROP, END + 1):
    key_scale(disc, f, 0.05 + 0.95 * sstep(DROP, DROP + 14, f)); key_color(disc, f, (1, 1, 1, 0.28 + 0.06 * math.sin(f * 0.4)))
key_scale(disc, END + 1, 0)
edge = fxobj("OB_Edge", torus_mesh("OBEdgeM", 27.0, 0.2, 'Z', 72, 6), emit_mat("FX_BloomEdge", M_L, 4.0)); edge.location = ZC + Vector((0, 0, 0.1))
key_scale(edge, 1, 0); key_scale(edge, DROP - 1, 0)
for f in range(DROP, END + 1):
    s = 0.05 + 0.95 * sstep(DROP, DROP + 14, f); edge.scale = (s, s, 1); edge.keyframe_insert("scale", frame=f)
key_scale(edge, END + 1, 0)
for k in range(30):
    a = random.uniform(0, 2 * math.pi); r = random.uniform(1.5, 25)
    p = ZC + Vector((math.cos(a) * r, math.sin(a) * r, 0.3))
    puff(f"OB_Spore{k}", DROP + 4 + (k % 15) * 6, p, (0.7, 1.0, 0.35), 0.5, 1.6, 30, Vector((0, 0, 1.4)), 0.7)
# the end pulse: heal inside, enemies slowed longer
ring_fx("OB_Pulse", END, 14, ZC + Vector((0, 0, 0.3)), 27.0, 6.0, emit_mat("FX_BloomPulse", M_L, 6.0), 0.3)
flash_fx("OB_PulseFlash", END, ZC + Vector((0, 0, 1.5)), M_L, 8.0, 10, 8)
for k in range(3):
    ring_fx(f"OB_Heal{k}", END + 2 + k * 3, 14, Vector((0, 0.5, ZZ - 4 + k * 3)), 1.2, 4.5, emit_mat("FX_BloomHeal", M_L, 5.0), 0.1)
cam1 = mk_cam("Cam1_Tank", 30)
cam_path(cam1, [(1, (7, -9, ZZ + 4), (0, -2.8, ZZ + 2)), (ATT - 1, (8, -8, ZZ + 4.5), (0, -2.0, ZZ + 2))], (1, ATT - 1))
cam2 = mk_cam("Cam2_Zone", 22)
cam_path(cam2, [(ATT, (40, -26, 34), (1, RY0 - 4, 0)), (F1, (44, -20, 36), (1, RY0 - 3, 0))], (ATT, F1))
text_tag("OB_Wide", "ZONES 27 STUDS, 4 S", DROP + 16, ZC + Vector((0, 0, 14)), cam2, "a8ff3c", 60, 2.2)
text_tag("OB_Slow", "SLOWED", DROP + 20, Vector((1.0, RY0, RZ0 + 7.5)), cam2, "8fd8ff", END - DROP - 22, 1.3)
number("OB_Heal5", "+5", END + 3, Vector((0, 0, ZZ + 6)), cam2, "6fe36b", 2.0, 30, 2.6)
text_tag("OB_More", "SLOWED 1.5 S MORE", END + 6, Vector((1.0, RY0, RZ0 + 10)), cam2, "ffffff", F1 - END - 6, 1.6)
text_tag("OB_Pass", "PASSIVE: ALWAYS ON", 3, Vector((0, -2.8, ZZ + 4.2)), cam1, "ffffff", ATT - 4, 0.6)
cuts([(1, cam1), (ATT, cam2)])
SCENE = {"name": "obloom"}
