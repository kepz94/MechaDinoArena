# Scene: THRUSTERS - spool up, swivel, ignition (dust ring), 1.37 s boost at 2x run speed, skid, vent
import bpy, math, random
from mathutils import Matrix, Vector
random.seed(31)
F0, F1 = 1, 150
scn.frame_start, scn.frame_end = F0, F1
build_blades()
th = build_thrusters()
R, rroot = raptor(); P, proot = pachy()
z0 = rroot.location.z
proot.location = (26, 40, 8.0); proot.rotation_euler.z = rad(150)

IGN, CUT, STOP = 34, 67, 78
Y0 = -38.0
vel = {}
y = Y0; ys = {}
for f in range(F0, F1 + 1):
    if f < IGN: v = 0
    elif f < IGN + 3: v = 2.7 * (f - IGN + 1) / 3
    elif f < CUT: v = 2.7
    elif f < STOP: v = 2.7 * (1 - (f - CUT) / (STOP - CUT)) ** 1.6
    else: v = 0
    y += v; ys[f] = y; vel[f] = v
def RY(f): return ys[max(F0, min(F1, f))]
def boost(f): return sstep(IGN - 1, IGN + 2, f) * (1 - sstep(CUT, CUT + 3, f))
def running(f): return sstep(IGN - 2, IGN + 3, f) * (1 - sstep(CUT + 2, STOP + 2, f))
def spool(f): return sstep(20, IGN, f) * (1 - sstep(CUT + 6, CUT + 30, f))
PER = 9.0
def ph(f): return 2 * math.pi * f / PER

bake(rroot, "location", 1, lambda f: RY(f), F0, F1)
bake(rroot, "location", 2, lambda f: z0 + 0.05 * math.sin(2 * math.pi * f / 40) * (1 - running(f)) + 0.38 * abs(math.sin(ph(f))) * running(f)
     - 0.3 * env(f, 24, IGN + 1, 4) - 0.4 * env(f, CUT, STOP + 6, 3), F0, F1)
bake(R["Torso"], "rotation_euler", 0, lambda f: rad(math.sin(2 * math.pi * f / 40) - 13 * boost(f) - 5 * env(f, 24, IGN, 4) + 9 * env(f, CUT, STOP + 8, 4)), F0, F1)
bake(R["Neck"], "rotation_euler", 0, lambda f: rad(-6 * boost(f) + 4 * env(f, CUT, STOP + 8, 4) + 8 * env(f, 95, 135, 8)), F0, F1)
bake(R["Head"], "rotation_euler", 0, lambda f: rad(1.2 * math.sin(2 * math.pi * f / 40) + 3 * math.sin(ph(f) * 2) * running(f) + 10 * env(f, 95, 135, 8)), F0, F1)
bake(R["Jaw"], "rotation_euler", 0, lambda f: rad(-3 - 10 * boost(f) - 26 * env(f, 98, 132, 6)), F0, F1)
for s, sg in (("L", 0.0), ("R", math.pi)):
    bake(R["Leg" + s], "rotation_euler", 0, lambda f, sg=sg: rad(42 * math.sin(ph(f) + sg) * running(f) + 10 * env(f, CUT, STOP + 6, 3)), F0, F1)
    bake(R["Shin" + s], "rotation_euler", 0, lambda f, sg=sg: rad((-45 * max(0.0, -math.cos(ph(f) + sg)) - 8) * running(f)), F0, F1)
    bake(R["Foot" + s], "rotation_euler", 0, lambda f, sg=sg: rad(28 * math.sin(ph(f) + sg + 1.0) * running(f)), F0, F1)
    bake(R["Arm" + s], "rotation_euler", 0, lambda f, sg=sg: rad(4 * math.sin(2 * math.pi * f / 40) - 45 * running(f) + 8 * math.sin(ph(f) + sg) * running(f)), F0, F1)
idle_tail(R, F0, F1, lambda f, k: (2.5 * boost(f), 4 * math.sin(ph(f) - k * 0.5) * running(f)), amp=1.0)
idle_tail(P, F0, F1)

# engines: swivel (nozzles tip down for the launch), fans spin, glow
for pv in th["pivots"]:
    bake(pv, "rotation_euler", 0, lambda f: rad(22 * env(f, 24, CUT + 6, 6) + 2 * boost(f) * math.sin(f * 0.9)), F0, F1)
spin = 0.0
fan_ang = {}
for f in range(F0, F1 + 1):
    spin += rad(6 + 70 * spool(f)); fan_ang[f] = spin
for fan in th["fans"]:
    fan.rotation_mode = 'XYZ'
    bake(fan, "rotation_euler", 1, lambda f: fan_ang[f], F0, F1)
for f in range(F0, F1 + 1):
    mkey(th["glow"], f, 0.5 + 9 * spool(f) + 10 * boost(f) * (0.85 + 0.15 * math.sin(f * 3.1)))
    mkey(kmat("K_Amber", "ffb23c"), f, 3 + 5 * spool(f))

# flames: white core, amber body, orange outer + shock diamonds, light, per nozzle (ride the engine)
M_CORE = flame_mat("FX_ThCore", 2.4, 16.0, (1, 1, 0.95, 1), (1.0, 0.6, 0.15, 1), (1.0, 0.92, 0.6, 1))
M_OUT = flame_mat("FX_ThOuter", 5.2, 7.0, (1, 0.85, 0.5, 1), (1.0, 0.18, 0.02, 1), (1.0, 0.5, 0.1, 1))
M_DIA = emit_mat("FX_ThDiamond", (1.0, 0.85, 0.6, 1), 10.0)
scn.frame_set(1)
for i, (pv, noz) in enumerate(th["nozzles"]):
    wp = rroot.matrix_world @ noz
    root = bpy.data.objects.new(f"Flame{i}", None); fxcol().objects.link(root)
    root.location = wp; bpy.context.view_layer.update()
    root.parent = pv; root.matrix_parent_inverse = pv.matrix_world.inverted()
    core = fxobj(f"Flame{i}_Core", cone_mesh(f"ThCore{i}", 0.3, 2.4), M_CORE, root)
    outer = fxobj(f"Flame{i}_Outer", cone_mesh(f"ThOuter{i}", 0.55, 5.2), M_OUT, root)
    dias = [fxobj(f"Flame{i}_Dia{k}", torus_mesh(f"ThDia{i}{k}", 0.16 - 0.03 * k, 0.04, 'Y', 20, 6), M_DIA, root) for k in range(3)]
    for k, d in enumerate(dias): d.location = (0, -0.55 - 0.5 * k, 0)
    for f in range(F0, F1 + 1):
        b = boost(f); fl = 0.8 + 0.4 * random.random()
        pre = 0.25 * env(f, IGN - 4, IGN, 2)
        core.scale = (max(b, pre) * (0.9 + 0.2 * random.random()), max(b * fl, pre), max(b, pre) * (0.9 + 0.2 * random.random()))
        core.keyframe_insert("scale", frame=f)
        outer.scale = (b, b * (0.75 + 0.5 * random.random()) * (1.25 if f < IGN + 4 else 1.0), b); outer.keyframe_insert("scale", frame=f)
        for d in dias:
            d.scale = (b, b, b); d.keyframe_insert("scale", frame=f)
        key_color(core, f, (1, 1, 1, 1)); key_color(outer, f, (1, 1, 1, 0.9))
        for d in dias: key_color(d, f, (1, 1, 1, 0.75 * b))
    lt = bpy.data.lights.new(f"ThLight{i}", 'POINT'); lt.color = (1.0, 0.6, 0.25); lt.shadow_soft_size = 0.6
    lo = bpy.data.objects.new(f"ThLight{i}", lt); fxcol().objects.link(lo); lo.parent = root; lo.location = (0, -1.2, 0)
    for f in range(F0, F1 + 1):
        lt.energy = 650 * boost(f) * (0.8 + 0.4 * random.random()) + 4000 * pulse(f, IGN, 0.8, 2.5); lt.keyframe_insert("energy", frame=f)

# ignition: flash + dust ring on the ground
fl = fxobj("IgnFlash", ico_mesh("FlashMesh", 0.35, 2), emit_mat("FX_Flash", (1.0, 0.85, 0.55, 1), 16.0))
fl.location = (0, Y0 - 1.6, z0 + 2.0)
key_scale(fl, 1, 0); key_scale(fl, IGN - 1, 0); key_scale(fl, IGN, 3.0); key_scale(fl, IGN + 3, 1.2); key_scale(fl, IGN + 6, 0)
key_color(fl, IGN, (1, 1, 1, 1)); key_color(fl, IGN + 6, (1, 1, 1, 0))
for k in range(18):
    a = 2 * math.pi * k / 18
    p = Vector((math.cos(a) * 1.6, Y0 - 1.0 + math.sin(a) * 1.6, 0.6))
    drift = Vector((math.cos(a) * random.uniform(5, 8), math.sin(a) * random.uniform(5, 8) - 3, random.uniform(0.5, 1.8)))
    puff(f"Dust{k}", IGN + random.randint(0, 2), p, (0.78, 0.72, 0.6), 0.8, random.uniform(2.6, 3.4), 30, drift, 0.8)
# exhaust smoke left behind + speed lines
M_LINE = emit_mat("FX_SpeedLine", (1.0, 1.0, 1.0, 1), 2.5)
line_mesh = bpy.data.meshes.new("SpeedLineMesh")
import bmesh
bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
for v in bm.verts: v.co.x *= 0.05; v.co.z *= 0.05; v.co.y *= 5.0
bm.to_mesh(line_mesh); bm.free()
nl = 0
for f in range(IGN + 1, CUT):
    scn.frame_set(f)
    for i, (pv, noz) in enumerate(th["nozzles"]):
        wp = pv.matrix_world @ (pv.matrix_world.inverted() @ (rroot.matrix_world @ noz))
        g = random.uniform(0.55, 0.7)
        puff(f"Exh{i}_{f}", f, wp + Vector((0, -2.6, 0)), (g, g, g), 0.5, random.uniform(1.8, 2.6), 26,
             Vector((random.uniform(-.6, .6), random.uniform(-1.5, 0), random.uniform(0.6, 1.6))), 0.55)
    for k in range(3):
        ln = fxobj(f"Line{f}_{k}", line_mesh, M_LINE)
        side = random.choice((-1, 1))
        ln.location = (side * random.uniform(2.2, 5.5), RY(f) + random.uniform(-2, 6), random.uniform(3.5, 11.5))
        key_scale(ln, 1, 0); key_scale(ln, f - 1, 0); key_scale(ln, f, 1.0); key_scale(ln, f + 5, (0.6, 1.4, 0.6)); key_scale(ln, f + 6, 0)
        key_color(ln, f, (1, 1, 1, 0.55)); key_color(ln, f + 5, (1, 1, 1, 0))
        nl += 1
# cut-off: sputter sparks + skid dust + vent steam
scn.frame_set(CUT)
for i, (pv, noz) in enumerate(th["nozzles"]):
    wp = rroot.matrix_world @ noz
    for k in range(8):
        spark(f"Sput{i}_{k}", CUT + random.randint(0, 4), wp + Vector((0, -0.3, 0)),
              Vector((random.uniform(-3, 3), random.uniform(-9, -4), random.uniform(0, 5))), 8, (1.0, 0.6, 0.25, 1), 10, 0.05)
for f in range(CUT, STOP + 4):
    for s in (-1, 1):
        puff(f"Skid{f}_{s}", f, Vector((s * 1.2, RY(f) + 1.0, 0.4)), (0.8, 0.74, 0.62), 0.5, random.uniform(1.6, 2.2), 26,
             Vector((s * random.uniform(0.5, 2.0), random.uniform(1, 3), random.uniform(0.4, 1.2))), 0.7)
for k in range(14):
    f = STOP + 2 + k * 2
    scn.frame_set(f)
    for i, (pv, noz) in enumerate(th["nozzles"]):
        wp = rroot.matrix_world.copy(); wp = pv.matrix_world @ (pv.matrix_world.inverted() @ (rroot.matrix_world @ noz))
        puff(f"Vent{i}_{k}", f, wp, (0.95, 0.95, 0.97), 0.3, random.uniform(1.0, 1.4), 24,
             Vector((random.uniform(-.4, .4), random.uniform(-1.0, -0.2), random.uniform(1.4, 2.4))), 0.5)
scn.frame_set(1)

# cameras
rz = z0
cam1 = mk_cam("Cam1_Engines", 35, "TH_EngineL", 5.6)
cam_path(cam1, [(1, (-8.5, Y0 - 9.5, rz + 4.6), (0, Y0 - 0.5, rz + 1.6)), (33, (-7.0, Y0 - 8.0, rz + 3.8), (0, Y0 - 0.2, rz + 1.8))], (1, 33))
cam2 = mk_cam("Cam2_Track", 28)
cam_path(cam2, [(34, (-16, -7.0, rz + 6.0), (0, 2.0, rz + 1.0)), (74, (-14, -5.0, rz + 5.0), (0, 2.5, rz + 1.0))], (34, 74),
         follow=lambda f: Vector((0, RY(f - 2), 0)), shake_fn=lambda f: 0.06 * boost(f) + 0.25 * pulse(f, IGN, 1, 3))
YE = RY(F1)
cam3 = mk_cam("Cam3_Stop", 35, "RAPTOR_Head", 5.6)
cam_path(cam3, [(75, (-14, YE + 13, rz + 2.6), (0, YE + 2.5, rz + 1.6)), (F1, (-11, YE + 11.0, rz + 2.2), (0, YE + 2.5, rz + 1.8))], (75, F1))
cuts([(1, cam1), (34, cam2), (75, cam3)])
SCENE = {"name": "thrusters", "lines": nl, "end_y": round(YE, 1)}
