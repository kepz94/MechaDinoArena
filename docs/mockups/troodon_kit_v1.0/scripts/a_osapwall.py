# Scene: SAP WALL (Shoulder Pod) - the sap pod is lobbed (up to 80 studs at full power), splats, and a sap wall rises
# across the throw: 100 studs wide, 30 tall, for 8 s. Shots and lobs that hit it stop. Two charges, 18 s recharge each.
import bpy, bmesh, math, random
from mathutils import Vector
random.seed(51)
F0, F1 = 1, 140
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); osw = KIT["osapwall"]
show_only("osapwall")
RY0 = 44.0
rroot.location = (3.0, RY0, RZ0); rroot.rotation_euler.z = rad(180)
WIND, THROW, FLY = 6, 15, 12
SPLAT = THROW + FLY
RISE = 10
SHOT, HIT = SPLAT + 34, SPLAT + 44
WY = 24.0
p_idle(F0, F1, lean=lambda f: -5 * env(f, WIND, THROW + 3, 3) + 4 * pulse(f, THROW, 1, 6), head=lambda f: 4 * env(f, WIND, SPLAT, 4))
d_walk(F0, F1, crouch=lambda f: 0.25 * env(f, WIND, THROW + 3, 3))
r_idle(F0, F1, lean=lambda f: -10 * pulse(f, SHOT, 1, 5), jaw=lambda f: -24 * env(f, SHOT - 6, SHOT + 4, 3))
no_hooks(F0, F1)
for f in range(F0, F1 + 1):
    mkey(osw["glow"], f, 2.5 + 6 * env(f, WIND, THROW, 3))
fly = fly_copy(osw["pod"], "OS_Fly", THROW)
POD = world_of(osw["c"], PS["Torso"], THROW)
SP = Vector((0.0, WY, 0.4))
for f in range(F0, F1 + 1):
    t = min(1.0, max(0.0, (f - THROW) / FLY))
    keyed_world(fly, f, arc_pts(t, POD, SP, 8.0) if f >= THROW else POD)
key_scale(fly, SPLAT, 1.0); key_scale(fly, SPLAT + 1, 0)
M_A = (1.0, 0.7, 0.2, 1)
glob("OS_Trail", THROW + 1, SPLAT, lambda f: arc_pts(min(1.0, (f - THROW) / FLY), POD, SP, 8.0), M_A, 0.22, 7, 4)
flash_fx("OS_Splat", SPLAT, SP + Vector((0, 0, 1.0)), M_A, 6.0, 14, 7)
for k in range(14):
    spark(f"OS_Drop{k}", SPLAT, SP + Vector((0, 0, 0.6)), Vector((random.uniform(-12, 12), random.uniform(-3, 3), random.uniform(4, 12))), 14, M_A, 8, 0.12)
# the wall: five stepped segments (the game's profile 0.82 / 0.94 / 1 / 0.9 / 0.78 x 30), 100 wide, 2 thick
M_SAP = kmat("FX_SapWall", "d9821c", 0.0, 0.25, 1.2, alpha=0.82)
M_RIM = emit_mat("FX_SapRim", (1.0, 0.8, 0.35, 1), 5.0)
for i, h in enumerate((0.82, 0.94, 1.0, 0.9, 0.78)):
    H = 30.0 * h
    me = bpy.data.meshes.new(f"OSWallM{i}"); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts: v.co.x *= 19.6; v.co.y *= 2.0; v.co.z = (v.co.z + 0.5) * H
    bm.to_mesh(me); bm.free()
    seg = fxobj(f"OS_Wall{i}", me, M_SAP); seg.location = Vector((-40.0 + 20.0 * i, WY, 0.0))
    rim = fxobj(f"OS_Rim{i}", bpy.data.meshes.new(f"OSRimM{i}"), M_RIM, seg)
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts: v.co.x *= 19.6; v.co.y *= 2.2; v.co.z = H + v.co.z * 0.3
    bm.to_mesh(rim.data); bm.free()
    for f in range(F0, F1 + 1):
        s = 0.0 if f < SPLAT + i else sstep(SPLAT + i, SPLAT + i + RISE, f)
        seg.scale = (1, 1, max(0.001, s * (1 + 0.06 * pulse(f, SPLAT + i + RISE, 1, 6)))); seg.keyframe_insert("scale", frame=f)
    key_hide(seg, 1, True); key_hide(seg, SPLAT + i - 1, True); key_hide(seg, SPLAT + i, False)
# the raptor's spit hits the wall and splats on it
M_SPIT = (0.75, 1.0, 0.35, 1)
A = Vector((3.0, RY0 - 3, RZ0 + 2.5)); HP = Vector((2.4, WY + 1.1, RZ0 + 1.6))
glob("OS_Spit", SHOT, HIT, lambda f: A.lerp(HP, (f - SHOT) / (HIT - SHOT)), M_SPIT, 0.35, 10, 4)
flash_fx("OS_Block", HIT, HP, (1.0, 0.85, 0.4, 1), 4.0, 16, 6)
ring_fx("OS_BlockRing", HIT, 10, HP, 0.5, 4.5, emit_mat("FX_SapBlock", M_A, 5.0), 0.08, axis='Y')
cam1 = mk_cam("Cam1_Pod", 30)
cam_path(cam1, [(1, (8, -6, ZZ + 4), (1.4, 1.9, ZZ + 1.6)), (THROW + 2, (9, -5, ZZ + 5), (1.4, 4, ZZ + 2))], (1, THROW + 2))
cam2 = mk_cam("Cam2_Wall", 20)
cam_path(cam2, [(THROW + 3, (70, -40, 34), (0, WY, 10)), (SHOT - 2, (80, -30, 36), (0, WY, 12))], (THROW + 3, SHOT - 2),
         shake_fn=lambda f: 0.4 * pulse(f, SPLAT + 2, 1, 6))
cam3 = mk_cam("Cam3_Block", 28)
cam_path(cam3, [(SHOT - 1, (24, WY + 30, 14), (2, WY + 4, 6)), (F1, (26, WY + 34, 15), (2, WY + 4, 6))], (SHOT - 1, F1))
text_tag("OS_Size", "100 WIDE, 30 TALL, 8 S", SPLAT + 12, Vector((0, WY, 36)), cam2, "ffb43a", SHOT - SPLAT - 14, 6.0)
text_tag("OS_Blk", "BLOCKED", HIT + 2, HP + Vector((0, 2, 5)), cam3, "ffffff", 40, 1.8)
text_tag("OS_Chg", "2 CHARGES", HIT + 30, Vector((0, WY + 3, 14)), cam3, "ffb43a", F1 - HIT - 30, 1.8)
cuts([(1, cam1), (THROW + 3, cam2), (SHOT - 1, cam3)])
SCENE = {"name": "osapwall"}
