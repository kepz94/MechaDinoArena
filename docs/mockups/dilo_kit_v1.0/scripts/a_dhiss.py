# Scene: SONIC HISS (Speaker Hood) - the hood flares and the six speakers charge, then a sonic blast fills a 140-degree cone
# 60 studs deep (full power): the raptor is knocked back 18 studs and its mecha parts are SILENCED 3 S. Recharges in 12 s.
import bpy, math, random
from mathutils import Vector
random.seed(32)
F0, F1 = 1, 130
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); dh = KIT["dhiss"]
show_only("dhiss")
RY0 = 26.0
WIND, BLAST, KB = 6, 18, 7
p_idle(F0, F1, lean=lambda f: -5 * env(f, WIND, BLAST, 4) + 7 * pulse(f, BLAST, 1, 8), neck=lambda f: -8 * env(f, WIND, BLAST + 4, 4),
       head=lambda f: 10 * env(f, WIND, BLAST + 6, 4), jaw=lambda f: -26 * env(f, WIND + 4, BLAST + 14, 4))
d_walk(F0, F1, crouch=lambda f: 0.25 * env(f, WIND, BLAST + 6, 4))
def ry(f): return RY0 + 18.0 * (1 - (1 - sstep(BLAST + 2, BLAST + 2 + KB, f)) ** 2)
bake(rroot, "location", 1, ry, F0, F1)
rroot.location.z = RZ0
r_idle(F0, F1, lean=lambda f: -18 * pulse(f, BLAST + 2, 1, 8), head=lambda f: 20 * pulse(f, BLAST + 2, 1, 8) - 6 * env(f, BLAST + 14, F1, 8))
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.4 * env(f, BLAST + 6, F1, 4) * (0.5 + 0.5 * math.sin(f * 0.5)))
    skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0); skey("p_flash", f, 0.0); skey("p_stun", f, 0.0)
    mkey(dh["glow"], f, 2.5 + 7 * env(f, WIND, BLAST, 3) * (0.6 + 0.4 * math.sin(f * 2.2)) + 12 * pulse(f, BLAST, 1, 5))
scn["r_glowcol"] = (0.95, 0.4, 0.95)
# the speaker cones pump in the wind-up
for cone, tip, n in dh["cones"]:
    for f in range(F0, F1 + 1):
        s = 1.0 + 0.25 * env(f, WIND, BLAST, 2) * (0.5 + 0.5 * math.sin(f * 2.6)) + 0.4 * pulse(f, BLAST, 1, 3)
        cone.scale = (s, 1.0, s); cone.keyframe_insert("scale", frame=f)
M_P = (1.0, 0.35, 0.85, 1)
HEAD = world_of(Vector((0, 7.0, 5.0)), PS["Head"], BLAST)
ORG = Vector((HEAD.x, 3.0, HEAD.z - 2.5))
# the blast: a translucent fan + travelling arcs, 140 degrees, out to 60 studs
fan = fxobj("DH_Fan", fan_mesh("DHFanM", 60.0, -70, 70, 40), emit_mat("FX_HissFan", M_P, 1.6))
fan.location = Vector((0, 3.0, 0.25))
key_scale(fan, 1, 0); key_scale(fan, BLAST - 1, 0)
for f in range(BLAST, BLAST + 22):
    key_scale(fan, f, 0.1 + 0.9 * sstep(BLAST, BLAST + 8, f)); key_color(fan, f, (1, 1, 1, 0.35 * (1 - sstep(BLAST + 8, BLAST + 21, f))))
key_scale(fan, BLAST + 22, 0)
M_ARC = emit_mat("FX_HissArc", M_P, 6.0)
for i in range(6):
    f0 = BLAST + i * 2
    arc = arc_curve(f"DH_Arc{i}", 1.0, -70, 70, M_ARC, 0.03)
    arc.location = ORG
    key_scale(arc, 1, 0); key_scale(arc, f0 - 1, 0)
    for k in range(14):
        r = 2 + 58 * (k / 13) ** 0.8
        arc.scale = (r, r, r); arc.keyframe_insert("scale", frame=f0 + k)
        key_color(arc, f0 + k, (1, 1, 1, 1.0 - k / 14))
    key_scale(arc, f0 + 14, 0)
for cone, tip, n in dh["cones"]:
    p = world_of(tip, PS["Neck"], BLAST)
    flash_fx(f"DH_Fl{cone.name}", BLAST, p, M_P, 1.6, 16, 5)
    for k in range(3):
        spark(f"DH_Sp{cone.name}{k}", BLAST, p, Vector((random.uniform(-3, 3), random.uniform(6, 12), random.uniform(-1, 3))), 8, M_P, 10, 0.05)
for k in range(8):
    puff(f"DH_Dust{k}", BLAST + 4 + k, Vector((random.uniform(-3, 3), ry(BLAST + 4 + k) - 1, 0.5)), (0.8, 0.75, 0.65), 0.8, 3.0, 20,
         Vector((random.uniform(-1, 1), -1.5, 1.0)), 0.6)
cam1 = mk_cam("Cam1_Hood", 30)
cam_path(cam1, [(1, (7, 18, 16), (0, 5.0, ZZ + 5.2)), (BLAST - 1, (6.5, 17, 15.5), (0, 5.0, ZZ + 5.4))], (1, BLAST - 1))
cam2 = mk_cam("Cam2_Blast", 22)
cam_path(cam2, [(BLAST, (40, 2, 26), (0, 20, 6)), (F1, (44, 12, 28), (0, 28, 6))], (BLAST, F1), shake_fn=lambda f: 0.3 * pulse(f, BLAST, 1, 5))
text_tag("DH_Kb", "KNOCKED BACK", BLAST + 16, Vector((0, RY0 + 18, RZ0 + 9)), cam2, "ffffff", 28, 1.4)
text_tag("DH_Sil", "SILENCED 3 S", BLAST + 46, Vector((0, RY0 + 18, RZ0 + 9)), cam2, "ff7be3", 66, 1.5)
text_tag("DH_Cone", "60 STUDS, 140 DEGREES", BLAST + 4, Vector((-14, 36, 4)), cam2, "ff9ff0", 28, 1.6)
cuts([(1, cam1), (BLAST, cam2)])
SCENE = {"name": "dhiss"}
