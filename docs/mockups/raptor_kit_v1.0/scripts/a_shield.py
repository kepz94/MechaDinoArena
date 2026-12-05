# Scene: ENERGY SHIELD - pylons deploy, hex bubble forms, Pachy charge absorbed (ripple, BLOCKED), shatter after 1.5 s
import bpy, bmesh, math, random
from mathutils import Matrix, Vector
random.seed(61)
F0, F1 = 1, 144
scn.frame_start, scn.frame_end = F0, F1
build_blades()
sh = build_shield()
R, rroot = raptor(); P, proot = pachy()
z0 = rroot.location.z
ON, HIT, OFF = 32, 56, 70          # 1.5 s up (32 -> 68), breaks at 70
PY0 = 48.0
# Pachy charge: run in, bounce off, stagger
pys = {}
for f in range(F0, F1 + 1):
    if f < 24: y = PY0
    elif f <= HIT: y = PY0 - (PY0 - 24.6) * ((f - 24) / (HIT - 24)) ** 1.25
    else: y = 24.6 + 4.5 * sstep(HIT, HIT + 10, f) + 1.0 * sstep(HIT + 10, HIT + 30, f)
    pys[f] = y
def PYf(f): return pys[max(F0, min(F1, f))]
def prun(f): return sstep(22, 27, f) * (1 - sstep(HIT - 1, HIT + 1, f))
PPER = 10.0
def pph(f): return 2 * math.pi * f / PPER
def phit(f): return pulse(f, HIT, 1.0, 7.0)
proot.location.y = PY0
bake(proot, "location", 1, lambda f: PYf(f), F0, F1)
bake(proot, "location", 2, lambda f: 8.0 + 0.45 * abs(math.sin(pph(f))) * prun(f) + 0.8 * phit(f) * 0.5, F0, F1)
bake(P["Torso"], "rotation_euler", 0, lambda f: rad(math.sin(2 * math.pi * f / 46) * (1 - prun(f)) - 10 * prun(f) + 16 * phit(f)), F0, F1)
bake(P["Neck"], "rotation_euler", 0, lambda f: rad(-14 * prun(f) + 12 * phit(f)), F0, F1)
bake(P["Head"], "rotation_euler", 0, lambda f: rad(-18 * prun(f) + 20 * phit(f)), F0, F1)
bake(P["Head"], "rotation_euler", 2, lambda f: rad(16 * math.sin(f * 0.9) * env(f, HIT + 8, HIT + 34, 4)), F0, F1)
bake(P["Jaw"], "rotation_euler", 0, lambda f: rad(-2 - 14 * min(1.0, phit(f) * 1.5)), F0, F1)
for s, sg in (("L", 0.0), ("R", math.pi)):
    bake(P["Leg" + s], "rotation_euler", 0, lambda f, sg=sg: rad(-34 * math.sin(pph(f) + sg) * prun(f) + 10 * phit(f)), F0, F1)
    bake(P["Shin" + s], "rotation_euler", 0, lambda f, sg=sg: rad((36 * max(0.0, -math.cos(pph(f) + sg)) + 6) * prun(f)), F0, F1)
    bake(P["Foot" + s], "rotation_euler", 0, lambda f, sg=sg: rad(-20 * math.sin(pph(f) + sg + 1.0) * prun(f)), F0, F1)
idle_tail(P, F0, F1, lambda f, k: (-4 * prun(f), 5 * math.sin(pph(f) - k * 0.5) * prun(f)))

# Raptor braces behind the shield (half speed while it is up)
def up(f): return sstep(ON, ON + 6, f) * (1 - sstep(OFF, OFF + 2, f))
bake(rroot, "location", 2, lambda f: z0 + 0.05 * math.sin(2 * math.pi * f / 40) - 0.3 * up(f) - 0.15 * phit(f), F0, F1)
bake(rroot, "location", 1, lambda f: -0.6 * sstep(HIT, HIT + 8, f), F0, F1)
bake(R["Torso"], "rotation_euler", 0, lambda f: rad(math.sin(2 * math.pi * f / 40) - 5 * up(f) + 4 * phit(f)), F0, F1)
bake(R["Neck"], "rotation_euler", 0, lambda f: rad(-5 * up(f) + 8 * env(f, 96, 136, 8)), F0, F1)
bake(R["Head"], "rotation_euler", 0, lambda f: rad(1.2 * math.sin(2 * math.pi * f / 40) - 4 * up(f) + 6 * phit(f) + 12 * env(f, 96, 136, 8)), F0, F1)
bake(R["Head"], "rotation_euler", 2, lambda f: rad(3 * math.sin(2 * math.pi * f / 80) + 6 * math.sin(f * 0.8) * env(f, 100, 132, 4)), F0, F1)
bake(R["Jaw"], "rotation_euler", 0, lambda f: rad(-3 - 10 * up(f) - 28 * env(f, 96, 136, 6)), F0, F1)
for s in ("L", "R"):
    bake(R["Arm" + s], "rotation_euler", 0, lambda f: rad(4 * math.sin(2 * math.pi * f / 40) - 25 * up(f) + 16 * env(f, 96, 136, 7)), F0, F1)
    bake(R["Leg" + s], "rotation_euler", 0, lambda f: rad(8 * up(f)), F0, F1)
    bake(R["Shin" + s], "rotation_euler", 0, lambda f: rad(-14 * up(f)), F0, F1)
    bake(R["Foot" + s], "rotation_euler", 0, lambda f: rad(6 * up(f)), F0, F1)
idle_tail(R, F0, F1, lambda f, k: (3 * up(f), 4 * math.sin(f * 0.7 - k) * phit(f)))

# pylons: fins flare out, lenses flare
for hv, s in sh["fins"]:
    bake(hv, "rotation_euler", 1, lambda f, s=s: rad(s * 55 * back_ease(ON - 4, ON + 2, f, 1.5) * (1 - sstep(OFF + 2, OFF + 10, f))), F0, F1)
for f in range(F0, F1 + 1):
    mkey(sh["lens_mat"], f, 2.5 + 9 * up(f) + 10 * pulse(f, HIT, 1, 4) + 6 * pulse(f, ON, 1, 3))

# bubble: ellipsoid of hex cells around the Raptor
M_BUB = emit_mat("FX_Bubble", (0.35, 0.65, 1.0, 1), 4.5, fresnel=True, tex="voronoi_edges")
M_BUB2 = emit_mat("FX_BubbleFill", (0.3, 0.55, 1.0, 1), 1.2, fresnel=True)
bub = fxobj("Bubble", ico_mesh("BubbleMesh", 1.0, 4), M_BUB)
fill = fxobj("BubbleFill", ico_mesh("BubbleMesh", 1.0, 4), M_BUB2)
C = Vector((0, 1.0, z0 + 0.4)); RAD = Vector((6.5, 12.0, 9.0))
for ob in (bub, fill):
    ob.parent = rroot; ob.matrix_parent_inverse = rroot.matrix_world.inverted()
    ob.location = C
for f in range(F0, F1 + 1):
    g = back_ease(ON, ON + 7, f, 1.3) * (1 if f < OFF else 0)
    wob = 1 + 0.06 * phit(f) * math.sin(f * 2.2)
    s = Vector((RAD.x * g * wob, RAD.y * g * (1 - 0.05 * phit(f)), RAD.z * g * wob))
    for ob in (bub, fill):
        ob.scale = s; ob.keyframe_insert("scale", frame=f)
    flick = (0.55 + 0.45 * (1 if (f // 2) % 2 else 0)) if OFF - 8 <= f < OFF else 1.0
    a = (0.85 + 0.15 * math.sin(f * 0.7)) * flick + 0.9 * phit(f)
    key_color(bub, f, (1, 1, 1, min(1.0, a)))
    key_color(fill, f, (1, 1, 1, min(1.0, 0.35 * a + 0.4 * phit(f))))
# impact: ripple rings on the front of the bubble, sparks, BLOCKED
scn.frame_set(HIT)
cp = Vector((0, rroot.matrix_world.translation.y + 12.3, z0 + 3.6))
M_RIP = emit_mat("FX_Ripple", (0.55, 0.8, 1.0, 1), 9.0)
for k in range(3):
    rg = fxobj(f"Ripple{k}", torus_mesh("RingY", 1.0, 0.06, 'Y'), M_RIP); rg.location = cp
    t = HIT + k * 3
    key_scale(rg, 1, 0); key_scale(rg, t - 1, 0); key_scale(rg, t, 0.3); key_scale(rg, t + 10, 5.5)
    key_color(rg, t, (1, 1, 1, 1)); key_color(rg, t + 10, (1, 1, 1, 0))
hf = fxobj("HitFlash", ico_mesh("FlashMesh", 0.35, 2), emit_mat("FX_FlashBlue", (0.7, 0.85, 1.0, 1), 16.0)); hf.location = cp
key_scale(hf, 1, 0); key_scale(hf, HIT - 1, 0); key_scale(hf, HIT, 4.0); key_scale(hf, HIT + 4, 1.0); key_scale(hf, HIT + 6, 0)
key_color(hf, HIT, (1, 1, 1, 1)); key_color(hf, HIT + 6, (1, 1, 1, 0))
for k in range(20):
    spark(f"BSpark{k}", HIT, cp, Vector((random.uniform(-10, 10), random.uniform(-2, 9), random.uniform(-2, 10))), random.randint(6, 11),
          (0.6, 0.85, 1.0, 1), 14, 0.06)
hl = bpy.data.lights.new("ShieldLight", 'POINT'); hl.color = (0.45, 0.65, 1.0); hl.shadow_soft_size = 1.0
hlo = bpy.data.objects.new("ShieldLight", hl); fxcol().objects.link(hlo); hlo.location = cp + Vector((0, -1, 0))
for f, e in ((1, 0), (HIT - 1, 0), (HIT + 1, 6000), (HIT + 5, 1200), (HIT + 10, 0), (OFF - 1, 0), (OFF + 1, 4000), (OFF + 6, 0)):
    hl.energy = e; hl.keyframe_insert("energy", frame=f)
# shatter: hex shards fly off the bubble surface
M_SHARD = emit_mat("FX_Shard", (0.45, 0.7, 1.0, 1), 6.0)
shm = bpy.data.meshes.new("ShardMesh"); bm = bmesh.new()
vs = [bm.verts.new((math.cos(a) * 0.45, 0, math.sin(a) * 0.45)) for a in [i * math.pi / 3 for i in range(6)]]
bm.faces.new(vs); bm.to_mesh(shm); bm.free()
scn.frame_set(OFF)
rc = rroot.matrix_world.translation + C
for k in range(46):
    d = Vector((random.uniform(-1, 1), random.uniform(-1, 1), random.uniform(-0.3, 1))).normalized()
    p = rc + Vector((d.x * RAD.x, d.y * RAD.y, d.z * RAD.z))
    ob = fxobj(f"Shard{k}", shm, M_SHARD)
    ob.rotation_euler = (random.uniform(0, 6), random.uniform(0, 6), random.uniform(0, 6))
    v = d * random.uniform(6, 12) + Vector((0, 0, random.uniform(1, 4)))
    key_scale(ob, 1, 0); key_scale(ob, OFF - 1, 0); key_scale(ob, OFF, random.uniform(0.8, 1.4))
    for kk in range(0, 22, 2):
        t = kk / 24
        key_loc(ob, OFF + kk, p + v * t + Vector((0, 0, -9 * t * t)))
        ob.rotation_euler = (ob.rotation_euler.x + 0.4, ob.rotation_euler.y + 0.3, ob.rotation_euler.z); ob.keyframe_insert("rotation_euler", frame=OFF + kk)
    key_color(ob, OFF, (1, 1, 1, 1)); key_color(ob, OFF + 20, (1, 1, 1, 0)); key_scale(ob, OFF + 21, 0)
scn.frame_set(1)

# cameras
rz = z0
cam1 = mk_cam("Cam1_Pylons", 35, "SH_PylonR", 5.6)
cam_path(cam1, [(1, (10.5, 12.5, rz + 2.6), (0.8, 3.5, rz + 0.8)), (31, (9.0, 11.0, rz + 2.2), (0.8, 3.5, rz + 0.8))], (1, 31))
cam2 = mk_cam("Cam2_Block", 28)
cam_path(cam2, [(32, (-30, 2.0, rz + 6.0), (0, 14.0, rz + 2.4)), (95, (-28, 6.0, rz + 5.0), (0, 15.0, rz + 2.4))], (32, 95),
         shake_fn=lambda f: 0.3 * phit(f) + 0.15 * pulse(f, OFF, 1, 3))
number("Blocked", "BLOCKED", HIT + 1, cp + Vector((0, -1.5, 4.5)), cam2, "8fc2ff", rise=2.5, life=30, size=2.0)
cam3 = mk_cam("Cam3_Raptor", 35, "RAPTOR_Head", 5.6)
cam_path(cam3, [(96, (12.5, 15.5, rz + 2.8), (0.6, 3.6, rz + 1.8)), (F1, (11.0, 13.5, rz + 2.6), (0.6, 3.6, rz + 1.8))], (96, F1))
cuts([(1, cam1), (32, cam2), (96, cam3)])
SCENE = {"name": "shield"}
