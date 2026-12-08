# Scene: STOMP SHOCKWAVE (Quake Hooves) - the Teno rears up, the iron boots heat, it slams down: a 20-stud shockwave,
# 6 damage and STUNNED 1 s. (star: a raptor latched on it loses 50 stamina.)
import bpy, math, random
from mathutils import Vector
random.seed(41)
F0, F1 = 1, 130
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); ts = KIT["tstomp"]
show_only("tstomp")
RY0 = 23.0
rroot.location = (4.0, RY0, RZ0)
REAR, TOP, SLAM = 10, 30, 36
HIT = SLAM + 4
def rear(f):
    return 22 * sstep(REAR, TOP, f) * (1 - sstep(TOP + 2, SLAM, f)) - 5 * env(f, SLAM, SLAM + 14, 3)
p_idle(F0, F1, lean=rear, neck=lambda f: -0.5 * rear(f), head=lambda f: -0.3 * rear(f))
t_walk(F0, F1, crouch=lambda f: 0.35 * sstep(REAR, TOP, f) * (1 - sstep(SLAM, SLAM + 16, f)) + 0.3 * pulse(f, SLAM, 1, 5),
       rear=lambda f: 1.6 * rear(f))
r_idle(F0, F1, lean=lambda f: -18 * pulse(f, HIT, 1, 8), head=lambda f: 20 * pulse(f, HIT, 1, 8))
bake(rroot, "location", 1, lambda f: RY0 + 2.5 * sstep(HIT, HIT + 6, f), F0, F1)
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.9 * pulse(f, HIT, 1, 5) + 0.35 * env(f, HIT, HIT + 24, 2) * (0.5 + 0.5 * math.sin(f * 1.7)))
    skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0); skey("p_flash", f, 0.0); skey("p_stun", f, 0.0)
    mkey(ts["magma"], f, 1.5 + 7 * sstep(REAR + 4, SLAM, f) * (1 - sstep(SLAM + 6, SLAM + 40, f)) + 14 * pulse(f, SLAM, 1, 4))
scn["r_glowcol"] = (1.0, 0.85, 0.3)
C = Vector((0, 4.9, 0.08))
M_RING = emit_mat("FX_QuakeRing", (1.0, 0.45, 0.1, 1), 4.0)
ring_fx("TS_Wave", SLAM, 20, C, 0.6, 20.0, M_RING, 0.22)
ring_fx("TS_Wave2", SLAM + 3, 18, C, 0.4, 14.0, emit_mat("FX_QuakeRing2", (1.0, 0.75, 0.35, 1), 3.0), 0.12)
for side in (1, -1):
    flash_fx(f"TS_Slam{side}", SLAM, Vector((side * 1.31, 4.9, 0.4)), (1.0, 0.55, 0.2, 1), 2.6, 18, 6)
# glowing cracks: thin radial slabs in the ground
M_CRACK = kmat("FX_Crack", "ff6212", 0.0, 0.4, 5.0)
for k in range(10):
    a = 2 * math.pi * k / 10 + random.uniform(-0.15, 0.15); ln = random.uniform(5, 10)
    cr = fxobj(f"TS_Crack{k}", bpy.data.meshes.new(f"TSCrackM{k}"), M_CRACK)
    import bmesh as _bm
    bm = _bm.new(); _bm.ops.create_cube(bm, size=1.0)
    for v in bm.verts: v.co.x *= 0.12; v.co.y *= ln; v.co.z *= 0.04
    bm.to_mesh(cr.data); bm.free()
    cr.location = C + Vector((math.sin(a) * (ln / 2 + 2.4), math.cos(a) * (ln / 2 + 2.4), 0.0)); cr.rotation_euler.z = -a
    key_scale(cr, 1, 0); key_scale(cr, SLAM, 0); key_scale(cr, SLAM + 3, 1); key_scale(cr, SLAM + 40, 1); key_scale(cr, SLAM + 60, 0)
for k in range(14):
    a = 2 * math.pi * k / 14
    puff(f"TS_Dust{k}", SLAM + 1, C + Vector((math.sin(a) * 4, math.cos(a) * 4, 0.4)), (0.75, 0.66, 0.5), 0.7, 3.0, 26, Vector((math.sin(a) * 4, math.cos(a) * 4, 1.0)), 0.75)
for k in range(10):
    spark(f"TS_Spark{k}", SLAM, C + Vector((random.uniform(-1, 1), random.uniform(-1, 1), 0.3)), Vector((random.uniform(-7, 7), random.uniform(-7, 7), random.uniform(3, 9))), 10, (1.0, 0.55, 0.2, 1), 14)
cam1 = mk_cam("Cam1_Rear", 28)
cam_path(cam1, [(1, (28, 10, 10), (0, 6, 7)), (SLAM - 1, (26, 12, 11), (0, 6, 8))], (1, SLAM - 1))
cam2 = mk_cam("Cam2_Wave", 26)
cam_path(cam2, [(SLAM, (26, -22, 34), (0, 8, 0)), (F1, (28, -18, 32), (0, 9, 0))], (SLAM, F1), shake_fn=lambda f: 0.3 * pulse(f, SLAM, 1, 5))
number("TS_Num", "6", HIT + 1, Vector((4.0, RY0 + 2.5, 10.0)), cam2, "ff8a3c", 2.5, 30, 2.2)
text_tag("TS_Stun", "STUNNED 1 S", HIT + 4, Vector((4.0, RY0 + 2.5, 13.5)), cam2, "ffd23c", 46, 1.1)
text_tag("TS_Range", "20 STUDS", SLAM + 8, Vector((19, 6, 1.5)), cam2, "ffffff", 40, 1.0)
cuts([(1, cam1), (SLAM, cam2)])
SCENE = {"name": "tstomp"}
