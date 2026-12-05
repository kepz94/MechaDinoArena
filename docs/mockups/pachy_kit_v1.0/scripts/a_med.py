# Scene: MED-STATION - the clamps on the dorsal cradle open, the pad pops off and drops under the pachy, unfolds its legs,
# projects the heal circle (12 studs) + a faint dome, heal waves every second, green crosses and +9 rise for 5 s, shuts down.
import bpy, math, random
from mathutils import Matrix, Vector
random.seed(118)
F0, F1 = 1, 176
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all()
ms = KIT["med"]; pad = ms["pad"]
torso = PS["Torso"]
PRESS, LIFT, LAND, OPEN, RING, END = 24, 28, 40, 46, 52, 166
R_HEAL = 12.0
rroot.location = (-22.0, 40.0, RZ0); rroot.rotation_euler.z = rad(220)
p_idle(F0, F1, lean=lambda f: -2 * pulse(f, LIFT, 1, 5), neck=lambda f: -4 * pulse(f, LIFT, 1, 6) + 3 * env(f, RING, END, 8),
       head=lambda f: 4 * env(f, RING, END, 10))
p_legs(F0, F1, crouch=lambda f: 0.2 * pulse(f, LIFT, 1, 6))
r_idle(F0, F1)
# clamps swing out
for hv, s in ms["clamps"]:
    base = hv.rotation_euler.copy()
    bake(hv, "rotation_euler", 1, lambda f, s=s, b=base.y: b + rad(s * 65 * back_ease(PRESS, PRESS + 4, f, 1.2)), F0, F1)
# legs folded on the cradle (seated pad) before the copy is made
bpy.context.view_layer.update()
for hv in pad["legs"]:
    hv.matrix_world = hv.matrix_world @ Matrix.Rotation(rad(80), 4, 'Y')
scn.frame_set(1)
fly = dup_tree(pad["root"], "MS_Fly")
hide_tree(pad["root"], LIFT)
show_tree(fly, LIFT)
fly.rotation_mode = 'XYZ'
P0 = fly.matrix_world.translation.copy(); E0 = fly.rotation_euler.copy()
PG = Vector((0.0, 0.5, 0.25))
for f in range(LIFT, F1 + 1):
    if f < LAND:
        t = (f - LIFT) / (LAND - LIFT)
        side = Vector((3.8, -0.4, 0)) * math.sin(math.pi * min(1.0, t * 1.15))
        z = P0.z + 2.2 * math.sin(math.pi * min(1.0, t * 1.6)) * (1 - t) + (PG.z - P0.z) * t ** 2
        p = Vector((P0.x + (PG.x - P0.x) * t, P0.y + (PG.y - P0.y) * t, z)) + side
        rx = E0.x * (1 - t); rz = rad(220) * t
    else:
        p = PG + Vector((0, 0, 0.12 * pulse(f, LAND, 1, 3))); rx = 0.0; rz = rad(220)
    fly.location = p; fly.rotation_euler = (rx, 0.0, rz)
    fly.keyframe_insert("location", frame=f); fly.keyframe_insert("rotation_euler", frame=f)
fly_legs = [c for c in fly.children_recursive if c.name.startswith("MS_Pad_Hinge")]
for hv in fly_legs:
    b = hv.rotation_euler.y
    bake(hv, "rotation_euler", 1, lambda f, b=b: b - rad(80 * back_ease(LAND, OPEN, f, 1.1)), F0, F1)
fly_core = [c for c in fly.children_recursive if c.name.startswith("MS_Pad_CoreLift")][0]
cz0 = fly_core.location.z
for f in range(F0, F1 + 1):
    fly_core.location.z = cz0 + 0.3 * sstep(OPEN - 2, OPEN + 3, f) * (1 - sstep(END, END + 6, f)); fly_core.keyframe_insert("location", index=2, frame=f)
for f in range(F0, F1 + 1):
    on = sstep(OPEN, RING, f) * (1 - sstep(END, END + 6, f))
    mkey(pad["green"], f, 2.5 + 5 * on + 4 * on * max(0.0, math.sin(2 * math.pi * (f - RING) / 24)))
    mkey(pad["cross"], f, 4.0 + 8 * on)
# drop dust + flash
flash_fx("MS_LandFlash", LAND, PG + Vector((0, 0, 0.5)), (0.6, 1.0, 0.75, 1), 1.8, 12, 5)
for k in range(12):
    a = 2 * math.pi * k / 12
    puff(f"MS_Dust{k}", LAND + random.randint(0, 2), PG + Vector((math.cos(a) * 1.0, math.sin(a) * 1.0, 0.3)), (0.8, 0.74, 0.62), 0.5,
         random.uniform(1.6, 2.2), 24, Vector((math.cos(a) * 3, math.sin(a) * 3, random.uniform(0.3, 1.0))), 0.7)
# the heal circle: 32 green dashes at 12 studs, grows out from the pad
M_G = emit_mat("FX_MedGreen", (0.3, 1.0, 0.55, 1), 4.0)
import bmesh
dme = bpy.data.meshes.new("MedDash"); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
for v in bm.verts: v.co.x *= 1.5; v.co.y *= 0.4; v.co.z *= 0.08
bm.to_mesh(dme); bm.free()
ring = bpy.data.objects.new("MS_Circle", None); fxcol().objects.link(ring); ring.location = PG + Vector((0, 0, -0.15))
for i in range(32):
    a = 2 * math.pi * (i + 0.5) / 32
    d = fxobj(f"MS_Dash{i}", dme, M_G, ring); d.location = (math.cos(a) * R_HEAL, math.sin(a) * R_HEAL, 0); d.rotation_euler.z = a + math.pi / 2
for f in range(F0, F1 + 1):
    s = back_ease(RING - 6, RING, f, 1.1) * (1 - sstep(END, END + 6, f))
    ring.scale = (s, s, 1.0 if s > 0.01 else 0.0); ring.keyframe_insert("scale", frame=f)
    ring.rotation_euler.z = f * 0.012; ring.keyframe_insert("rotation_euler", index=2, frame=f)
# faint dome
M_DOME = emit_mat("FX_MedDome", (0.35, 1.0, 0.6, 1), 1.6, True, True, "voronoi_edges")
dm = bpy.data.meshes.new("MedDome"); bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=48, v_segments=24, radius=1.0)
bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z < -0.01], context='VERTS')
bm.to_mesh(dm); bm.free()
for p in dm.polygons: p.use_smooth = True
dome = fxobj("MS_Dome", dm, M_DOME); dome.location = PG + Vector((0, 0, -0.2))
for f in range(F0, F1 + 1):
    s = R_HEAL * back_ease(RING - 4, RING + 2, f, 1.05) * (1 - sstep(END, END + 6, f))
    dome.scale = (s, s, s * 0.6); dome.keyframe_insert("scale", frame=f)
    key_color(dome, f, (1, 1, 1, 0.22 * sstep(RING - 4, RING + 4, f) * (1 - sstep(END, END + 6, f)) * (0.85 + 0.15 * math.sin(f * 0.4))))
# heal waves every second, crosses rising, +9 over the head each second
for k, f in enumerate(range(RING, END, 24)):
    disc_fx(f"MS_Wave{k}", f, 22, PG + Vector((0, 0, -0.1)), 0.8, R_HEAL, M_G, 0.45)
    ring_fx(f"MS_WaveRing{k}", f, 22, PG + Vector((0, 0, -0.05)), 0.8, R_HEAL, M_G, 0.1, 'Z', 0.9)
M_X = emit_mat("FX_MedCross", (0.6, 1.0, 0.75, 1), 5.0)
cme = bpy.data.meshes.new("MedCrossMesh"); bm = bmesh.new()
for sx, sy in ((0.5, 0.14), (0.14, 0.5)):
    r = bmesh.ops.create_cube(bm, size=1.0)
    for v in r["verts"]: v.co.x *= sx; v.co.z *= sy; v.co.y *= 0.08
bm.to_mesh(cme); bm.free()
for f in range(RING + 2, END, 5):
    for k in range(2):
        a = random.uniform(0, 2 * math.pi); r = random.uniform(1.5, 4.0)
        c = fxobj(f"MS_X{f}_{k}", cme, M_X)
        p = Vector((math.cos(a) * r, 1.0 + math.sin(a) * r, random.uniform(2, 9)))
        c.rotation_euler.z = random.uniform(-0.4, 0.4)
        key_scale(c, 1, 0); key_scale(c, f - 1, 0); key_scale(c, f, 1.0); key_scale(c, f + 20, 0.6); key_scale(c, f + 22, 0)
        key_loc(c, f, p); key_loc(c, f + 22, p + Vector((0, 0, 5)))
        key_color(c, f, (1, 1, 1, 0.9)); key_color(c, f + 22, (1, 1, 1, 0))
point_light("MS_Glow", PG + Vector((0, 0, 1.2)), (0.4, 1.0, 0.6), [(OPEN - 1, 0), (RING, 1800), (END, 1800), (END + 6, 0)], radius=1.0)

cam1 = mk_cam("Cam1_Cradle", 38, "MS_Saddle", 4.0)
cam_path(cam1, [(1, (-8.5, -6.5, 17.5), (0, 0.6, 12.0)), (LIFT + 2, (-7.5, -5.5, 17.0), (0, 0.6, 12.2))], (1, LIFT + 2))
cam2 = mk_cam("Cam2_Drop", 30)
cam_path(cam2, [(LIFT + 3, (20, -12, 9), (0, 0.5, 4.5)), (RING + 6, (19, -9, 8), (0, 0.5, 3.5))], (LIFT + 3, RING + 6))
cam3 = mk_cam("Cam3_Heal", 26)
keys = []
for k, f in enumerate(range(RING + 7, F1 + 1)):
    a = rad(-40 + (f - RING - 7) * 0.9)
    keys.append((f, (math.sin(a) * 32, -math.cos(a) * 32 + 1, 15), (0, 1, 5)))
cam_path(cam3, keys, (RING + 7, F1))
number_frames = list(range(RING + 12, END, 24))
for k, f in enumerate(number_frames):
    number(f"MS_Num{k}", "+9", f, (2.5, 3.0, 19.5), cam3, "46e08a", 22, 1.8)
cuts([(1, cam1), (LIFT + 3, cam2), (RING + 7, cam3)])
SCENE = {"name": "med"}
