# Scene: HARVEST FIELD (Reaper Sleeves, Reaper Vortex) - the Therizino stabs its sheathed claws into the ground: cracks race
# out, an orange sickle ring 38 studs wide spins up (full power) and six bone sickles orbit it for 5 s. Enemies inside are
# dragged toward the Therizino, bleed 4/s and are slowed 30%.
import bpy, bmesh, math, random
from mathutils import Vector, Matrix
random.seed(31)
F0, F1 = 1, 150
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); zv = KIT["zharvest"]
show_only("zharvest")
RAD = 19.0
STAB, CRACK, RING, END = 12, 14, 18, 134
RY0 = 18.0
rroot.location = (-3.0, RY0, RZ0); rroot.rotation_euler.z = rad(-95)
p_idle(F0, F1, lean=lambda f: 8 * env(f, STAB - 2, END, 4) - 6 * env(f, 3, STAB - 1, 4),
       neck=lambda f: -10 * env(f, STAB, END, 6), head=lambda f: 8 * env(f, STAB, END, 6))
z_walk(F0, F1, crouch=lambda f: 0.45 * env(f, STAB - 1, END, 3),
       arms=lambda f: 45 * env(f, 3, STAB - 1, 3) - 12 * env(f, STAB, END, 2))
def ry(f): return RY0 - 5.0 * sstep(RING + 4, END, f) ** 0.9
bake(rroot, "location", 1, ry, F0, F1)
r_idle(F0, F1, lean=lambda f: 8 * env(f, RING, END, 8), head=lambda f: 10 * math.sin(f * 0.5) * env(f, RING, END, 8),
       run=lambda f: 0.7 * env(f, RING + 2, END, 8), per=8.0)
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.55 * env(f, RING, END, 4) * (0.5 + 0.5 * math.sin(f * 0.9)))
    skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0); skey("p_flash", f, 0.0); skey("p_stun", f, 0.0)
    mkey(zv["glow"], f, 2.5 + 6 * env(f, 4, STAB, 3) + 12 * pulse(f, STAB, 1, 4) + 3 * env(f, RING, END, 6))
scn["r_glowcol"] = (1.0, 0.1, 0.12)
C0 = Vector((0, 2.0, 0.06))
M_OR = emit_mat("FX_HarvestOr", (1.0, 0.42, 0.16, 1), 4.0)
M_ORS = emit_mat("FX_HarvestSoft", (1.0, 0.4, 0.15, 1), 1.6)
fall = lambda f: 1 - sstep(END, END + 8, f)
# cracks
for k in range(6):
    a = 2 * math.pi * k / 6 + 0.3
    cr = fxobj(f"ZV_Crack{k}", bpy.data.meshes.new(f"ZVCrackM{k}"), M_OR)
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts: v.co.x *= 0.35; v.co.z *= 0.06; v.co.y = (v.co.y + 0.5)
    bm.to_mesh(cr.data); bm.free()
    cr.location = C0 + Vector((0, 0, 0.02)); cr.rotation_euler.z = a
    key_scale(cr, 1, 0); key_scale(cr, CRACK - 1, 0)
    for f in range(CRACK, END + 9):
        key_scale(cr, f, (1.0, RAD * sstep(CRACK, CRACK + 6, f), 1.0)); key_color(cr, f, (1, 1, 1, 0.9 * fall(f)))
    key_scale(cr, END + 9, 0)
    for j in range(3):
        puff(f"ZV_Dust{k}_{j}", CRACK + 2 * j, C0 + Vector((math.sin(-a) * -1, math.cos(a), 0)) * 0 + Vector((-math.sin(a) * (4 + 6 * j), math.cos(a) * (4 + 6 * j), 0.4)),
             (0.7, 0.6, 0.48), 0.8, 3.0, 20, Vector((0, 0, 1.6)), 0.6)
# disc + edge ring
disc = fxobj("ZV_Disc", bpy.data.meshes.new("ZVDiscM"), M_ORS)
bm = bmesh.new(); bmesh.ops.create_circle(bm, cap_ends=True, segments=64, radius=1.0); bm.to_mesh(disc.data); bm.free()
disc.location = C0
key_scale(disc, 1, 0); key_scale(disc, RING - 1, 0)
for f in range(RING, END + 9):
    key_scale(disc, f, RAD * sstep(RING, RING + 6, f)); key_color(disc, f, (1, 1, 1, 0.16 * fall(f)))
key_scale(disc, END + 9, 0)
edge = fxobj("ZV_Edge", torus_mesh("ZVEdgeM", 1.0, 0.012, 'Z', 96, 6), M_OR)
edge.location = C0 + Vector((0, 0, 0.05))
key_scale(edge, 1, 0); key_scale(edge, RING - 1, 0)
for f in range(RING, END + 9):
    s_ = RAD * sstep(RING, RING + 6, f); key_scale(edge, f, (s_, s_, 18.0)); key_color(edge, f, (1, 1, 1, 0.95 * fall(f)))
key_scale(edge, END + 9, 0)
# 3-arm spiral, turning
sp = bpy.data.objects.new("ZV_Spiral", None); fxcol().objects.link(sp); sp.location = C0 + Vector((0, 0, 0.04))
for arm in range(3):
    for j in range(10):
        t = (j + 0.5) / 10; r = RAD * t; a = 2 * math.pi * arm / 3 + 2.4 * t
        b = fxobj(f"ZV_Sp{arm}_{j}", bpy.data.meshes.new(f"ZVSpM{arm}_{j}"), M_OR, sp)
        bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
        for v in bm.verts: v.co.x *= 0.3 + 0.25 * t; v.co.y *= RAD / 10 * 1.15; v.co.z *= 0.05
        bm.to_mesh(b.data); bm.free()
        b.location = (math.cos(a) * r, math.sin(a) * r, 0); b.rotation_euler.z = a + 0.55
        key_scale(b, 1, 0); key_scale(b, RING + 2, 0); key_scale(b, RING + 6, 1.0); key_scale(b, END, 1.0); key_scale(b, END + 8, 0)
        key_color(b, RING + 6, (1, 1, 1, 0.75)); key_color(b, END, (1, 1, 1, 0.75)); key_color(b, END + 8, (1, 1, 1, 0))
bake(sp, "rotation_euler", 2, lambda f: -2.2 * f / 24.0, F0, F1)
# six bone sickles: out from the wrist cuffs to the ring, orbit 3.2 rad/s, back to the cuffs
M_BONE = kmat("K_SickleBone", "e2dccb", 0.0, 0.45); M_BR = kmat("K_SickleBrass", "c9a24a", 0.9, 0.3)
def sickle(n):
    e = bpy.data.objects.new(f"ZV_Sickle{n}", None); fxcol().objects.link(e)
    for j, (L, ang) in enumerate(((1.6, 0), (1.4, 35), (1.1, 70))):
        bl = fxobj(f"ZV_SkB{n}_{j}", bpy.data.meshes.new(f"ZVSkBM{n}_{j}"), M_BONE, e)
        bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
        for v in bm.verts: v.co.x *= 0.5 - 0.1 * j; v.co.y *= L; v.co.z *= 0.12
        bm.to_mesh(bl.data); bm.free()
        a = rad(ang); r0 = 1.0 + 0.9 * j
        bl.location = (math.cos(a) * r0 - 1.0, math.sin(a) * r0, 0); bl.rotation_euler.z = a
        ed = fxobj(f"ZV_SkE{n}_{j}", bpy.data.meshes.new(f"ZVSkEM{n}_{j}"), M_OR, bl)
        bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
        for v in bm.verts: v.co.x *= 0.1; v.co.y *= L * 0.9; v.co.z *= 0.16
        bm.to_mesh(ed.data); bm.free(); ed.location = (0.25 - 0.05 * j, 0, 0)
    hub = fxobj(f"ZV_SkH{n}", ico_mesh("ZVHubM", 0.32, 1), M_BR, e)
    return e
scn.frame_set(STAB + 2); bpy.context.view_layer.update()
CUFF = [world_of(Vector((s * 8.5, 6.2, -0.1)), PS["Fore" + ("L" if s > 0 else "R")], STAB + 2) for s in (1, -1)]
OUT0, OUT1, BACK0, BACK1 = STAB + 3, RING + 6, END - 2, END + 8
for n in range(6):
    e = sickle(n)
    src = CUFF[n % 2]
    key_scale(e, 1, 0); key_scale(e, OUT0 - 1, 0)
    for f in range(OUT0, BACK1 + 1):
        a = 2 * math.pi * n / 6 + 3.2 * (f - OUT1) / 24.0
        ringp = C0 + Vector((math.cos(a) * (RAD - 2), math.sin(a) * (RAD - 2), 2.2 + 0.4 * math.sin(f * 0.3 + n)))
        if f < OUT1: p = src.lerp(ringp, sstep(OUT0, OUT1, f))
        elif f > BACK0: p = ringp.lerp(src, sstep(BACK0, BACK1, f))
        else: p = ringp
        e.location = p; e.keyframe_insert("location", frame=f)
        e.rotation_euler = (rad(70), 0, -18.0 * f / 24.0 * 3); e.keyframe_insert("rotation_euler", frame=f)
        key_scale(e, f, 2.8)
    key_scale(e, BACK1 + 1, 0)
# blood drips off the raptor while it is inside
for k, f in enumerate(range(RING + 6, END, 7)):
    p = Vector((-3.0, ry(f), 4.5)) + Vector((random.uniform(-1.5, 1.5), random.uniform(-2, 2), random.uniform(-0.5, 1.5)))
    spark(f"ZV_Blood{k}", f, p, Vector((random.uniform(-2, 2), random.uniform(-2, 2), 2)), 14, (0.8, 0.05, 0.08, 1), 3, 0.11)
flash_fx("ZV_Stab", STAB, C0 + Vector((0, 6, 0.5)), (1.0, 0.45, 0.15, 1), 3.0, 14, 6)
cam1 = mk_cam("Cam1_Stab", 28)
cam_path(cam1, [(1, (26, 30, 14), (0, 6, 8)), (RING - 1, (24, 28, 12), (0, 6, 6))], (1, RING - 1))
cam2 = mk_cam("Cam2_Ring", 22)
cam_path(cam2, [(RING, (36, 36, 26), (0, 3, 1)), (F1, (44, 20, 26), (0, 3, 1))], (RING, F1))
text_tag("ZV_Wide", "38 STUDS WIDE", RING + 8, Vector((6, RAD - 1, 4)), cam2, "ff8a4a", 50, 2.0)
text_tag("ZV_Bleed", "BLEED 4/S", RING + 30, Vector((-3, RY0 - 2, RZ0 + 9)), cam2, "ff4a5a", 60, 1.6)
text_tag("ZV_Slow", "SLOWED 30%", RING + 50, Vector((-3, RY0 - 4, RZ0 + 13)), cam2, "ffd23c", 60, 1.5)
text_tag("ZV_Time", "5 S", RING + 76, Vector((RAD - 2, 4, 5)), cam2, "ffffff", 40, 2.0)
cuts([(1, cam1), (RING, cam2)])
SCENE = {"name": "zharvest"}
