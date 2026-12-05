# Scene: CLOAK FIELD - rails light, dissolve to near-invisible (cyan edge), bot loses you (?), sneak, decloak strike
import bpy, bmesh, math, random
from mathutils import Matrix, Vector
random.seed(71)
F0, F1 = 1, 150
scn.frame_start, scn.frame_end = F0, F1
bl = build_blades()
cl = build_cloak()
R, rroot = raptor(); P, proot = pachy()
z0 = rroot.location.z
proot.location = (0.0, 30.0, 8.0); proot.rotation_euler.z = rad(180)
ACT, CL1, LOST, STRIKE = 24, 44, 50, 112
# Raptor path: circle round to the Pachy's flank (walking, cloaked), then lunge
path = [Vector((0, 0)), Vector((-4, 6)), Vector((-9, 12)), Vector((-13, 19)), Vector((-15.5, 25)), Vector((-15.0, 28.6))]
def walking(f): return sstep(46, 52, f) * (1 - sstep(STRIKE - 8, STRIKE - 2, f))
dist = {}; d = 0.0
for f in range(F0, F1 + 1):
    d += 0.42 * walking(f); dist[f] = d
L_total = sum((path[i + 1] - path[i]).length for i in range(len(path) - 1))
def pos_at(s):
    s = min(s, L_total - 0.001)
    for i in range(len(path) - 1):
        seg = (path[i + 1] - path[i]).length
        if s <= seg: return path[i].lerp(path[i + 1], s / seg), (path[i + 1] - path[i]).normalized()
        s -= seg
    return path[-1], (path[-1] - path[-2]).normalized()
lunge_dir = Vector((1.0, 0.04)).normalized()
def root_xy(f):
    p, dv = pos_at(dist[max(F0, min(F1, f))])
    l = sstep(STRIKE - 2, STRIKE + 3, f)
    return p + Vector((lunge_dir.x, lunge_dir.y)) * 2.0 * l - Vector((lunge_dir.x, lunge_dir.y)) * 2.5 * sstep(STRIKE + 8, STRIKE + 18, f), dv
def heading(f):
    p, dv = root_xy(f)
    a = math.atan2(-dv.x, dv.y)
    if f >= STRIKE - 6:
        a2 = math.atan2(-lunge_dir.x, lunge_dir.y)
        a = a + (a2 - a) * sstep(STRIKE - 6, STRIKE, f)
    return a
PER = 16.0
def ph(f): return 2 * math.pi * f / PER
bake(rroot, "location", 0, lambda f: root_xy(f)[0].x, F0, F1)
bake(rroot, "location", 1, lambda f: root_xy(f)[0].y, F0, F1)
bake(rroot, "location", 2, lambda f: z0 + 0.05 * math.sin(2 * math.pi * f / 40) - 0.35 * walking(f) + 0.12 * abs(math.sin(ph(f))) * walking(f) + 1.2 * math.sin(math.pi * sstep(STRIKE - 2, STRIKE + 6, f)), F0, F1)
bake(rroot, "rotation_euler", 2, lambda f: heading(f), F0, F1)
bake(R["Torso"], "rotation_euler", 0, lambda f: rad(math.sin(2 * math.pi * f / 40) - 7 * walking(f) + 8 * env(f, STRIKE - 3, STRIKE + 4, 2) - 6 * env(f, STRIKE + 3, STRIKE + 12, 3)), F0, F1)
bake(R["Neck"], "rotation_euler", 0, lambda f: rad(-8 * walking(f) + 8 * env(f, 122, 148, 6)), F0, F1)
bake(R["Head"], "rotation_euler", 0, lambda f: rad(1.2 * math.sin(2 * math.pi * f / 40) - 4 * walking(f) + 10 * env(f, 122, 148, 6)), F0, F1)
bake(R["Jaw"], "rotation_euler", 0, lambda f: rad(-3 - 22 * env(f, STRIKE - 4, STRIKE + 8, 3) - 26 * env(f, 122, 148, 6)), F0, F1)
for s, sg in (("L", 0.0), ("R", math.pi)):
    bake(R["Leg" + s], "rotation_euler", 0, lambda f, sg=sg: rad(24 * math.sin(ph(f) + sg) * walking(f) + 8 * walking(f)), F0, F1)
    bake(R["Shin" + s], "rotation_euler", 0, lambda f, sg=sg: rad((-26 * max(0.0, -math.cos(ph(f) + sg)) - 12) * walking(f)), F0, F1)
    bake(R["Foot" + s], "rotation_euler", 0, lambda f, sg=sg: rad(16 * math.sin(ph(f) + sg + 1.0) * walking(f) + 4 * walking(f)), F0, F1)
SL = STRIKE + 1
bake(R["ArmR"], "rotation_euler", 0, lambda f: rad(4 * math.sin(2 * math.pi * f / 40) - 20 * walking(f) - 55 * sstep(STRIKE - 6, STRIKE - 1, f) * (1 - sstep(SL - 1, SL + 2, f)) + 40 * sstep(SL - 1, SL + 2, f) * (1 - sstep(SL + 6, SL + 14, f))), F0, F1)
bake(R["ArmL"], "rotation_euler", 0, lambda f: rad(4 * math.sin(2 * math.pi * f / 40 + 1) - 20 * walking(f) - 30 * env(f, STRIKE - 6, SL + 8, 3)), F0, F1)
idle_tail(R, F0, F1, lambda f, k: (-2 * walking(f), 3 * math.sin(ph(f) - k * 0.5) * walking(f)))

# cloak value: dissolve on, flicker while moving, snap off on the strike
skey("r_cloak", 1, 0.0); skey("r_cloak", ACT + 2, 0.0)
for f in range(ACT + 3, F1 + 1):
    v = sstep(ACT + 2, CL1, f) * (1 - sstep(STRIKE - 1, STRIKE + 5, f))
    skey("r_cloak", f, v)
for f in range(F0, F1 + 1):
    mkey(cl["lens_mat"], f, 2.0 + 9 * env(f, ACT - 2, CL1 + 4, 4) + 2 * sstep(CL1, CL1 + 4, f) * (1 - sstep(STRIKE - 1, STRIKE + 2, f)) + 12 * pulse(f, STRIKE, 1, 4))
# activation: cyan scan ring sweeps head to tail; decloak burst of motes
M_SCAN = emit_mat("FX_Scan", (0.4, 1.0, 1.0, 1), 8.0)
scan = fxobj("ScanRing", torus_mesh("RingY", 1.0, 0.07, 'Y'), M_SCAN)
scan.parent = rroot; scan.matrix_parent_inverse = rroot.matrix_world.inverted()
scn.frame_set(1)
for f in range(F0, F1 + 1):
    t = sstep(ACT + 2, CL1, f)
    y = 10.5 - 25.0 * t
    rr = 2.4 if y > -2 else max(0.6, 2.4 - (-2 - y) * 0.15)
    scan.location = rroot.matrix_world @ Vector((0, y, -0.8 + (1.5 if y > 3 else 0))) - rroot.matrix_world.translation + rroot.matrix_world.translation
    scan.location = Vector((0, y, z0 - 0.4 + (2.0 if y > 3 else 0)))
    s = rr * (1 if ACT + 2 <= f <= CL1 else 0)
    scan.scale = (s, s * 1.0, s * 1.6); scan.keyframe_insert("scale", frame=f); scan.keyframe_insert("location", frame=f)
key_color(scan, 1, (1, 1, 1, 0.9))
scn.frame_set(STRIKE)
rc = rroot.matrix_world.translation.copy()
M_MOTE = emit_mat("FX_Mote", (0.45, 1.0, 1.0, 1), 10.0)
for k in range(40):
    p = rc + Vector((random.uniform(-2, 2), random.uniform(-6, 9), random.uniform(-4, 3)))
    ob = fxobj(f"Mote{k}", ico_mesh("MoteMesh", 0.09, 1), M_MOTE)
    v = Vector((random.uniform(-3, 3), random.uniform(-3, 3), random.uniform(0.5, 4)))
    key_scale(ob, 1, 0); key_scale(ob, STRIKE - 1, 0); key_scale(ob, STRIKE, random.uniform(1, 2.2))
    key_loc(ob, STRIKE, p); key_loc(ob, STRIKE + 16, p + v)
    key_color(ob, STRIKE, (1, 1, 1, 1)); key_color(ob, STRIKE + 16, (1, 1, 1, 0)); key_scale(ob, STRIKE + 17, 0)
# strike lands: sparks + flash on the Pachy's flank
scn.frame_set(SL + 1)
fl_p = O["PACHY_Torso_body"].matrix_world.translation + Vector((-2.3, 0.5, -0.5))
hf = fxobj("HitFlash", ico_mesh("FlashMesh", 0.35, 2), emit_mat("FX_Flash", (1.0, 0.85, 0.55, 1), 16.0)); hf.location = fl_p
key_scale(hf, 1, 0); key_scale(hf, SL, 0); key_scale(hf, SL + 1, 2.4); key_scale(hf, SL + 4, 0)
key_color(hf, SL + 1, (1, 1, 1, 1)); key_color(hf, SL + 4, (1, 1, 1, 0))
for k in range(14):
    spark(f"CSpark{k}", SL + 1, fl_p, Vector((random.uniform(-12, -2), random.uniform(-6, 6), random.uniform(-1, 8))), random.randint(6, 10), (1.0, 0.65, 0.3, 1), 14, 0.06)
skey("p_flash", 1, 0.0); skey("p_flash", SL, 0.0); skey("p_flash", SL + 2, 0.32); skey("p_flash", SL + 6, 0.0)
scn.frame_set(1)

# Pachy: loses track ("?"), looks around, gets hit
def hitp(f): return pulse(f, SL + 1, 1.5, 7)
bake(P["Head"], "rotation_euler", 2, lambda f: rad(3 * math.sin(2 * math.pi * f / 70) + 28 * math.sin((f - LOST) * 0.09) * env(f, LOST, STRIKE, 8) - 18 * hitp(f)), F0, F1)
bake(P["Neck"], "rotation_euler", 2, lambda f: rad(12 * math.sin((f - LOST) * 0.09 - 0.4) * env(f, LOST, STRIKE, 8)), F0, F1)
bake(P["Head"], "rotation_euler", 0, lambda f: rad(1.5 * math.sin(2 * math.pi * f / 46) - 6 * env(f, LOST, STRIKE, 8) + 12 * hitp(f)), F0, F1)
bake(P["Torso"], "rotation_euler", 1, lambda f: rad(6 * hitp(f)), F0, F1)
bake(P["Jaw"], "rotation_euler", 0, lambda f: rad(-2 - 18 * min(1.0, hitp(f) * 1.4)), F0, F1)
bake(proot, "location", 0, lambda f: 0.0 + 0.8 * sstep(SL, SL + 8, f), F0, F1)
idle_tail(P, F0, F1)

# cameras
rz = z0
cam1 = mk_cam("Cam1_Cloak", 32, "CL_RailL", 5.6)
cam_path(cam1, [(1, (-14.0, 11.5, rz + 3.2), (0, 1.5, rz + 0.6)), (45, (-12.5, 10.0, rz + 2.8), (0, 1.5, rz + 0.6))], (1, 45))
cam2 = mk_cam("Cam2_Lost", 28)
cam_path(cam2, [(46, (-26, 2, rz + 8.0), (-4, 20, rz + 1.6)), (108, (-25, 6, rz + 7.0), (-5, 22, rz + 1.6))], (46, 108))
number("Lost", "?", LOST + 4, Vector((-2.5, 27.5, 16.4)), cam2, "ffffff", rise=0.5, life=56, size=4.2)
cam3 = mk_cam("Cam3_Strike", 30)
cam_path(cam3, [(109, (-30, 12, rz + 5.0), (-7, 28, rz + 2.0)), (F1, (-28, 14, rz + 4.6), (-7, 28, rz + 2.0))], (109, F1),
         shake_fn=lambda f: 0.2 * hitp(f))
cuts([(1, cam1), (46, cam2), (109, cam3)])
SCENE = {"name": "cloak"}
