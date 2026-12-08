# Scene: SPINE BURST (Barb Crown) - the hood flares, then all 12 barbs fire out flat in every direction (full power),
# 44 studs each: 4 damage per barb that hits plus dart venom. The crown reloads; recharges in 12 s.
import bpy, math, random
from mathutils import Vector
random.seed(42)
F0, F1 = 1, 120
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); ds = KIT["dspine"]
show_only("dspine")
RY0 = 24.0
rroot.location = (0.0, RY0, RZ0)
WIND, BURST, FLY = 6, 16, 6
HIT = BURST + 4
RELOAD = BURST + 46
p_idle(F0, F1, lean=lambda f: -4 * env(f, WIND, BURST, 3) + 6 * pulse(f, BURST, 1, 6), neck=lambda f: -6 * env(f, WIND, BURST + 3, 3),
       head=lambda f: 6 * env(f, WIND, BURST + 4, 3), jaw=lambda f: -18 * env(f, WIND + 2, BURST + 8, 3))
d_walk(F0, F1, crouch=lambda f: 0.3 * env(f, WIND, BURST + 3, 3))
r_idle(F0, F1, lean=lambda f: -12 * pulse(f, HIT, 1, 6), head=lambda f: 12 * pulse(f, HIT, 1, 6))
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.9 * pulse(f, HIT, 1, 4) + 0.35 * env(f, HIT + 2, F1, 4) * (0.5 + 0.5 * math.sin(f * 0.8)))
    skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0); skey("p_flash", f, 0.0); skey("p_stun", f, 0.0)
    mkey(ds["glow"], f, 2.5 + 7 * env(f, WIND, BURST, 3) + 12 * pulse(f, BURST, 1, 4) + 8 * pulse(f, RELOAD, 1, 5))
scn["r_glowcol"] = (0.55, 1.0, 0.3)
scn.frame_set(1); bpy.context.view_layer.update()
M_C = (0.4, 0.95, 1.0, 1)
GROUND_Z = ZZ + 1.5
for i, (b, tip, d) in enumerate(ds["barbs"]):
    fly = dup_tree(b, f"DS_Fly{i}")
    hide_tree(b, BURST, RELOAD)
    show_tree(fly, BURST, BURST + FLY + 1)
    a = math.radians(i * 30.0)                                     # 12 directions, the first straight ahead
    dirv = Vector((math.sin(a), math.cos(a), 0.0))
    p0 = world_of(tip, PS["Neck"], BURST)
    p1 = Vector((dirv.x * 44, dirv.y * 44, GROUND_Z))
    if i == 0: p1 = Vector((0, RY0 - 1.2, RZ0 + 1.4))
    look = (p1 - p0).normalized()
    q = look.to_track_quat('Y', 'Z')
    fly.rotation_mode = 'QUATERNION'
    for f in range(BURST, BURST + FLY + 1):
        t = (f - BURST) / FLY
        keyed_world(fly, f, p0.lerp(p1, t ** 0.85))
        fly.rotation_quaternion = q; fly.keyframe_insert("rotation_quaternion", frame=f)
    glob(f"DS_Streak{i}", BURST, BURST + FLY, lambda f, p0=p0, p1=p1: p0.lerp(p1, ((f - BURST) / FLY) ** 0.85), M_C, 0.3, 10, 3)
    flash_fx(f"DS_Fire{i}", BURST, p0, M_C, 0.9, 14, 3)
    if i == 0:
        flash_fx("DS_Hit", BURST + FLY, p1, M_C, 2.6, 14, 6)
        for k in range(6):
            spark(f"DS_HitSp{k}", BURST + FLY, p1, Vector((random.uniform(-6, 6), random.uniform(-2, 6), random.uniform(2, 8))), 9, M_C, 10, 0.06)
    else:
        puff(f"DS_Dust{i}", BURST + FLY + 1, Vector((p1.x, p1.y, 0.4)), (0.8, 0.76, 0.66), 0.5, 2.0, 16, Vector((0, 0, 1.0)), 0.5)
ring_fx("DS_Wave", BURST, 12, Vector((0, 0, 0.3)), 2.0, 44.0, emit_mat("FX_SpineRing", M_C, 4.0), 0.2)
cam1 = mk_cam("Cam1_Crown", 30)
cam_path(cam1, [(1, (9, 17, 17), (0, 4.8, ZZ + 4.8)), (BURST - 1, (8.5, 16, 17.5), (0, 4.8, ZZ + 5.0))], (1, BURST - 1))
cam2 = mk_cam("Cam2_Top", 24)
cam_path(cam2, [(BURST, (22, -26, 32), (0, 5, 4)), (F1, (27, -22, 34), (0, 5, 4))], (BURST, F1), shake_fn=lambda f: 0.25 * pulse(f, BURST, 1, 4))
number("DS_Num", "4", HIT + 1, Vector((0, RY0, RZ0 + 7)), cam2, "5fe8ff", 2.0, 32, 3.6)
text_tag("DS_Cnt", "12 SPINES, 44 STUDS", BURST + 8, Vector((-6, -8, 16)), cam2, "5fe8ff", 46, 1.6)
text_tag("DS_Ven", "+ VENOM", HIT + 14, Vector((0, RY0 + 2, RZ0 + 11)), cam2, "9cf05a", 46, 1.6)
text_tag("DS_Rel", "RELOADED", RELOAD + 1, Vector((0, 4, ZZ + 11)), cam2, "ffffff", 40, 1.6)
cuts([(1, cam1), (BURST, cam2)])
SCENE = {"name": "dspine"}
