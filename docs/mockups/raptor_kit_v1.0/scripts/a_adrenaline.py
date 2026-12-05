# Scene: ADRENALINE INJECTOR - plungers slam, vials drain, green pulse through hoses + body, heal 25% over 3 s, 1.4x sprint
import bpy, bmesh, math, random
from mathutils import Matrix, Vector
random.seed(51)
F0, F1 = 1, 150
scn.frame_start, scn.frame_end = F0, F1
build_blades()
ad = build_adrenaline()
R, rroot = raptor(); P, proot = pachy()
z0 = rroot.location.z
proot.location = (34, 70, 8.0); proot.rotation_euler.z = rad(200)
Y0 = -30.0
INJ, HEAL0, HEAL1, RUN0, RUN1 = 22, 28, 100, 54, 120
ys = {}; y = Y0
for f in range(F0, F1 + 1):
    v = 0.0
    if RUN0 <= f < RUN1:
        v = 1.25 * sstep(RUN0, RUN0 + 6, f) * (1 - sstep(RUN1 - 8, RUN1, f))
    y += v; ys[f] = y
def RY(f): return ys[max(F0, min(F1, f))]
def running(f): return sstep(RUN0, RUN0 + 5, f) * (1 - sstep(RUN1 - 6, RUN1 + 2, f))
def hurt(f): return 1 - sstep(INJ + 6, INJ + 26, f)
PER = 11.0
def ph(f): return 2 * math.pi * f / PER
def beat(f):
    if not (HEAL0 <= f <= HEAL1 + 10): return 0.0
    return sum(pulse(f, t, 1.0, 3.5) for t in range(HEAL0 + 2, HEAL1 + 1, 12))

bake(rroot, "location", 1, lambda f: RY(f), F0, F1)
bake(rroot, "location", 2, lambda f: z0 + 0.05 * math.sin(2 * math.pi * f / 40) - 0.25 * hurt(f) + 0.32 * abs(math.sin(ph(f))) * running(f) + 0.08 * beat(f), F0, F1)
bake(R["Torso"], "rotation_euler", 0, lambda f: rad(math.sin(2 * math.pi * f / 40) - 6 * hurt(f) + 3 * pulse(f, INJ + 4, 1, 4) - 9 * running(f) + 6 * env(f, 40, 54, 4)), F0, F1)
bake(R["Torso"], "rotation_euler", 1, lambda f: rad(5 * math.sin(f * 0.15) * hurt(f)), F0, F1)
bake(R["Neck"], "rotation_euler", 0, lambda f: rad(-10 * hurt(f) + 14 * env(f, 40, 54, 4) - 4 * running(f) + 8 * env(f, 122, 146, 6)), F0, F1)
bake(R["Head"], "rotation_euler", 0, lambda f: rad(1.2 * math.sin(2 * math.pi * f / 40) - 8 * hurt(f) + 14 * env(f, 40, 54, 4) + 10 * env(f, 122, 146, 6)), F0, F1)
bake(R["Head"], "rotation_euler", 2, lambda f: rad(4 * math.sin(f * 0.12) * hurt(f) + 6 * math.sin(f * 0.8) * env(f, 42, 54, 3)), F0, F1)
bake(R["Jaw"], "rotation_euler", 0, lambda f: rad(-3 - 6 * hurt(f) - 30 * env(f, 40, 54, 4) - 10 * running(f) - 24 * env(f, 122, 146, 6)), F0, F1)
for s, sg in (("L", 0.0), ("R", math.pi)):
    bake(R["Leg" + s], "rotation_euler", 0, lambda f, sg=sg: rad(40 * math.sin(ph(f) + sg) * running(f) + 6 * hurt(f)), F0, F1)
    bake(R["Shin" + s], "rotation_euler", 0, lambda f, sg=sg: rad((-42 * max(0.0, -math.cos(ph(f) + sg)) - 8) * running(f) - 10 * hurt(f)), F0, F1)
    bake(R["Foot" + s], "rotation_euler", 0, lambda f, sg=sg: rad(26 * math.sin(ph(f) + sg + 1.0) * running(f) + 4 * hurt(f)), F0, F1)
    bake(R["Arm" + s], "rotation_euler", 0, lambda f, sg=sg: rad(4 * math.sin(2 * math.pi * f / 40) + 10 * hurt(f) + 25 * env(f, 40, 54, 4) - 40 * running(f) + 8 * math.sin(ph(f) + sg) * running(f)), F0, F1)
idle_tail(R, F0, F1, lambda f, k: (4 * hurt(f) - 3 * env(f, 40, 54, 4), 4 * math.sin(ph(f) - k * 0.5) * running(f)))
idle_tail(P, F0, F1)

# injector: plungers slam, fluid drains, knobs flash
for pl in ad["plungers"]:
    base = pl.location.z
    bake(pl, "location", 2, lambda f, base=base: base - 0.3 * back_ease(INJ, INJ + 5, f, 1.4), F0, F1)
for fl in ad["fluids"]:
    bake(fl, "scale", 2, lambda f: max(0.06, 1 - 0.94 * sstep(HEAL0, HEAL1, f)), F0, F1)
for f in range(F0, F1 + 1):
    mkey(ad["fluid_mat"], f, 2.0 + 6 * pulse(f, INJ + 3, 1, 5) + 3 * beat(f))
    mkey(kmat("K_OrangeGlow", "f0463c"), f, 3.0 + 12 * pulse(f, INJ + 3, 1, 4))
# body glow: heartbeat green
skey("r_glow", 1, 0.0)
for f in range(INJ, F1 + 1):
    g = 0.3 * sstep(HEAL0, HEAL0 + 6, f) * (1 - sstep(HEAL1, HEAL1 + 20, f)) + 0.9 * beat(f) + 0.7 * pulse(f, INJ + 4, 1, 6)
    g += 0.15 * running(f)
    skey("r_glow", f, g)

# pulses running down the hoses into the neck (in torso space)
M_PULSE = emit_mat("FX_GreenPulse", (0.45, 1.0, 0.5, 1), 14.0)
torso = R["Torso"]
def bez3(pts, t):
    # pass through the control polygon smoothly (Catmull-ish via quadratic blends)
    n = len(pts) - 1; s = t * n; i = min(int(s), n - 1); u = s - i
    return pts[i].lerp(pts[i + 1], u)
npulse = 0
for hi, pts in enumerate(ad["hoses"]):
    for t0 in range(INJ + 3, HEAL1, 6):
        ob = fxobj(f"Pulse{hi}_{t0}", ico_mesh("PulseMesh", 0.1, 2), M_PULSE)
        ob.parent = torso; ob.matrix_parent_inverse = Matrix.Identity(4)
        key_scale(ob, 1, 0); key_scale(ob, t0 - 1, 0)
        for k in range(0, 9):
            p = bez3(pts, k / 8)
            ob.location = p; ob.keyframe_insert("location", frame=t0 + k)
            ob.scale = (1.2, 1.2, 1.2); ob.keyframe_insert("scale", frame=t0 + k)
        key_scale(ob, t0 + 9, 0)
        key_color(ob, 1, (1, 1, 1, 1))
        npulse += 1

# heal pluses floating up + ground aura rings + "+25%"
M_PLUS = emit_mat("FX_Plus", (0.45, 1.0, 0.5, 1), 6.0)
pm = bpy.data.meshes.new("PlusMesh"); bm = bmesh.new()
for d in ((0.36, 0.1, 0.1), (0.1, 0.1, 0.36)):
    r = bmesh.ops.create_cube(bm, size=1.0)
    for v in r["verts"]:
        v.co.x *= d[0]; v.co.y *= d[1]; v.co.z *= d[2]
bm.to_mesh(pm); bm.free()
nplus = 0
for f in range(HEAL0 + 4, HEAL1, 2):
    scn.frame_set(f)
    c = rroot.matrix_world.translation
    ob = fxobj(f"Plus{f}", pm, M_PLUS)
    p = c + Vector((random.uniform(-2.2, 2.2), random.uniform(-4, 6), random.uniform(-3, 3)))
    key_scale(ob, 1, 0); key_scale(ob, f - 1, 0); key_scale(ob, f + 2, 1.3); key_scale(ob, f + 16, 1.0); key_scale(ob, f + 22, 0)
    key_loc(ob, f, p); key_loc(ob, f + 22, p + Vector((0, 0, 3.2)))
    key_color(ob, f, (1, 1, 1, 1)); key_color(ob, f + 22, (1, 1, 1, 0))
    ob.constraints.new('TRACK_TO')
    nplus += 1
M_AURA = emit_mat("FX_Aura", (0.4, 1.0, 0.5, 1), 5.0)
for t in range(HEAL0 + 2, HEAL1 + 1, 12):
    scn.frame_set(t)
    c = rroot.matrix_world.translation
    rg = fxobj(f"Aura{t}", torus_mesh("RingZ", 1.0, 0.06, 'Z'), M_AURA)
    rg.location = (c.x, c.y + 1.0, 0.15)
    key_scale(rg, 1, 0); key_scale(rg, t - 1, 0); key_scale(rg, t, 1.0); key_scale(rg, t + 14, 6.5)
    key_color(rg, t, (1, 1, 1, 1)); key_color(rg, t + 14, (1, 1, 1, 0))
scn.frame_set(1)

# sprint: green speed lines + light green dust
M_LINEG = emit_mat("FX_SpeedLineG", (0.6, 1.0, 0.65, 1), 3.0)
lm = bpy.data.meshes.new("SpeedLineMeshG"); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
for v in bm.verts: v.co.x *= 0.05; v.co.z *= 0.05; v.co.y *= 4.0
bm.to_mesh(lm); bm.free()
for f in range(RUN0 + 4, RUN1 - 4):
    for k in range(2):
        ln = fxobj(f"GLine{f}_{k}", lm, M_LINEG)
        ln.location = (random.choice((-1, 1)) * random.uniform(2.0, 4.5), RY(f) + random.uniform(-3, 4), random.uniform(3.0, 10.0))
        key_scale(ln, 1, 0); key_scale(ln, f - 1, 0); key_scale(ln, f, 1.0); key_scale(ln, f + 5, (0.6, 1.4, 0.6)); key_scale(ln, f + 6, 0)
        key_color(ln, f, (1, 1, 1, 0.6)); key_color(ln, f + 5, (1, 1, 1, 0))
    if f % 2 == 0:
        for s in (-1, 1):
            puff(f"RDust{f}_{s}", f, Vector((s * 1.1, RY(f) + 0.8, 0.3)), (0.8, 0.78, 0.66), 0.4, random.uniform(1.2, 1.7), 20,
                 Vector((s * random.uniform(0.2, 1.0), random.uniform(-2.5, -1.0), random.uniform(0.3, 0.9))), 0.55)

# cameras
rz = z0
cam1 = mk_cam("Cam1_Inject", 35, "AD_Cap1", 5.6)
cam_path(cam1, [(1, (-10.5, Y0 + 12.0, rz + 6.0), (0, Y0 + 3.5, rz + 2.0)), (36, (-9.5, Y0 + 11.0, rz + 5.5), (0, Y0 + 3.5, rz + 2.0)),
                (53, (-12.5, Y0 + 13.0, rz + 3.8), (0, Y0 + 2.5, rz + 0.8))], (1, 53))
for p in [o for o in fxcol().objects if o.name.startswith("Plus")]:
    p.constraints[0].target = cam1; p.constraints[0].track_axis = 'TRACK_Y'; p.constraints[0].up_axis = 'UP_Z'
number("Heal", "+25%", HEAL0 + 10, Vector((0, Y0 + 3.0, rz + 6.5)), cam1, "5fd16a", rise=2.5, life=34, size=1.6)
cam2 = mk_cam("Cam2_Sprint", 28)
cam_path(cam2, [(54, (-16, -6.0, rz + 4.0), (0, 2.5, rz + 0.8)), (118, (-14, -3.0, rz + 3.0), (0, 3.5, rz + 0.8))], (54, 118),
         follow=lambda f: Vector((0, RY(f - 2), 0)))
YE = RY(F1)
cam3 = mk_cam("Cam3_Done", 35, "RAPTOR_Head", 5.6)
cam_path(cam3, [(119, (-13, YE + 13, rz + 2.8), (0, YE + 2.5, rz + 1.6)), (F1, (-11, YE + 11, rz + 2.4), (0, YE + 2.5, rz + 1.8))], (119, F1))
cuts([(1, cam1), (54, cam2), (119, cam3)])
SCENE = {"name": "adrenaline", "pulses": npulse, "pluses": nplus}
