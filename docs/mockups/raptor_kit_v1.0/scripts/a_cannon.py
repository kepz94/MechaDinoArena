# Scene: SHOCK CANNON - charge (cells + coils + prong arcs), electric ball, impact burst, 1.1 s stun
import bpy, math, random
from mathutils import Matrix, Vector
random.seed(41)
F0, F1 = 1, 150
scn.frame_start, scn.frame_end = F0, F1
build_blades()
sc = build_cannon()
R, rroot = raptor(); P, proot = pachy()
z0 = rroot.location.z
CH0, FIRE, HIT = 24, 50, 61
STUN_END = HIT + 26
pv = sc["pivot"]

def charge(f): return sstep(CH0, FIRE, f) * (1 - sstep(FIRE, FIRE + 2, f))
def recoil(f): return pulse(f, FIRE, 1, 4)
bake(rroot, "location", 2, lambda f: z0 + 0.05 * math.sin(2 * math.pi * f / 40) - 0.3 * env(f, CH0, FIRE + 6, 5), F0, F1)
bake(rroot, "location", 1, lambda f: -0.25 * recoil(f), F0, F1)
bake(R["Torso"], "rotation_euler", 0, lambda f: rad(math.sin(2 * math.pi * f / 40) - 4 * env(f, CH0, FIRE + 6, 5) + 3 * recoil(f)), F0, F1)
bake(R["Torso"], "rotation_euler", 2, lambda f: rad(-3 * env(f, CH0, FIRE + 8, 6) - 2 * recoil(f)), F0, F1)
bake(R["Neck"], "rotation_euler", 0, lambda f: rad(-4 * env(f, CH0, FIRE, 5) + 6 * env(f, 100, 140, 8)), F0, F1)
bake(R["Head"], "rotation_euler", 0, lambda f: rad(1.2 * math.sin(2 * math.pi * f / 40) - 3 * env(f, CH0, FIRE, 5) + 10 * env(f, 100, 140, 8)), F0, F1)
bake(R["Head"], "rotation_euler", 2, lambda f: rad(3 * math.sin(2 * math.pi * f / 80) + 5 * math.sin(f * 0.8) * env(f, 104, 136, 4)), F0, F1)
bake(R["Jaw"], "rotation_euler", 0, lambda f: rad(-3 - 12 * env(f, CH0 + 10, FIRE + 4, 4) - 28 * env(f, 100, 140, 6)), F0, F1)
for s in ("L", "R"):
    bake(R["Arm" + s], "rotation_euler", 0, lambda f: rad(4 * math.sin(2 * math.pi * f / 40) - 12 * env(f, CH0, FIRE + 6, 5) + 18 * env(f, 100, 140, 7)), F0, F1)
    bake(R["Leg" + s], "rotation_euler", 0, lambda f: rad(8 * env(f, CH0, FIRE + 6, 5)), F0, F1)
    bake(R["Shin" + s], "rotation_euler", 0, lambda f: rad(-14 * env(f, CH0, FIRE + 6, 5)), F0, F1)
    bake(R["Foot" + s], "rotation_euler", 0, lambda f: rad(6 * env(f, CH0, FIRE + 6, 5)), F0, F1)
idle_tail(R, F0, F1, lambda f, k: (3 * env(f, CH0, FIRE, 5), 5 * math.sin(f * 0.6 - k) * recoil(f)))

# cannon: aim up a touch while charging, kick on the shot; local loc y recoil
pbase = pv.location.copy()
bake(pv, "rotation_euler", 0, lambda f: rad(3 * env(f, CH0, FIRE + 4, 6) + 7 * recoil(f)), F0, F1)
bake(pv, "location", 1, lambda f: pbase.y - 0.35 * recoil(f), F0, F1)
for i, m in enumerate(sc["cells"]):
    t_on = CH0 + 4 + i * 8
    for f in range(F0, F1 + 1):
        on = sstep(t_on, t_on + 3, f) * (1 - sstep(FIRE, FIRE + 3, f)) + sstep(FIRE + 40 + i * 12, FIRE + 46 + i * 12, f)
        mkey(m, f, 0.4 + 5.5 * min(1.0, on))
for f in range(F0, F1 + 1):
    c = charge(f)
    mkey(sc["coil"], f, 2.0 + 10 * c * (0.75 + 0.25 * math.sin(f * 2.3)) + 14 * pulse(f, FIRE, 0.5, 3))

# arcs between the three prong tips while charging (flipbook, riding on the cannon)
scn.frame_set(1)
inv = pv.matrix_world.inverted()
tips = [inv @ (rroot.matrix_world @ p) for p in sc["prongs"]]
muz = inv @ (rroot.matrix_world @ sc["muzzle"])
M_BOLT = emit_mat("FX_Bolt", (0.6, 0.95, 1.0, 1), 14.0, blended=False)
M_BOLT2 = emit_mat("FX_BoltBlue", (0.35, 0.75, 1.0, 1), 9.0, blended=False)
nb = 0
for k in range(3):
    a, b = tips[k], tips[(k + 1) % 3]
    pool = bolt_flipbook(f"ProngArc{k}", CH0 + 6 + k, FIRE, lambda f, a=a, b=b: (a, b) if random.random() < 0.75 else (None, None),
                         M_BOLT, 0.025, n=6, jit=0.12, parent=pv)
    nb += len(pool)
    pool = bolt_flipbook(f"MuzArc{k}", CH0 + 14, FIRE, lambda f, a=tips[k]: (a, muz + Vector((random.uniform(-.1, .1), 0.15, random.uniform(-.1, .1)))),
                         M_BOLT2, 0.02, n=5, jit=0.1, parent=pv)
    nb += len(pool)

# the charging ball (on the cannon), then the flying ball (world)
M_BALLCORE = emit_mat("FX_BallCore", (0.85, 1.0, 1.0, 1), 30.0)
M_BALLGLOW = emit_mat("FX_BallGlow", (0.3, 0.85, 1.0, 1), 10.0, fresnel=True)
cb = fxobj("ChargeBall", ico_mesh("BallCore", 0.5, 3), M_BALLCORE, pv); cb.location = muz
cg = fxobj("ChargeGlow", ico_mesh("BallGlow", 0.5, 3), M_BALLGLOW, pv); cg.location = muz
for f in range(F0, F1 + 1):
    c = sstep(CH0 + 10, FIRE, f) * (1 if f < FIRE else 0)
    cb.scale = (c * 0.55 * (0.92 + 0.16 * random.random()),) * 3; cb.keyframe_insert("scale", frame=f)
    cg.scale = (c * 1.25 * (0.9 + 0.2 * random.random()),) * 3; cg.keyframe_insert("scale", frame=f)
key_color(cb, 1, (1, 1, 1, 1)); key_color(cg, 1, (1, 1, 1, 0.8))
lt = bpy.data.lights.new("CannonLight", 'POINT'); lt.color = (0.4, 0.85, 1.0); lt.shadow_soft_size = 0.4
lo = bpy.data.objects.new("CannonLight", lt); fxcol().objects.link(lo); lo.parent = pv; lo.location = muz
for f in range(F0, F1 + 1):
    lt.energy = 700 * charge(f) * (0.7 + 0.6 * random.random()) + 5000 * pulse(f, FIRE, 0.6, 2.5); lt.keyframe_insert("energy", frame=f)

scn.frame_set(FIRE)
start = pv.matrix_world @ muz
scn.frame_set(HIT)
target = O["PACHY_Torso_chest"].matrix_world.translation + Vector((0, -2.0, 0.3))
scn.frame_set(1)
fb = fxobj("FlyBall", ico_mesh("BallCore", 0.5, 3), M_BALLCORE)
fg = fxobj("FlyGlow", ico_mesh("BallGlow", 0.5, 3), M_BALLGLOW, fb)
fg.scale = (2.4, 2.4, 2.4)
key_color(fb, 1, (1, 1, 1, 1)); key_color(fg, 1, (1, 1, 1, 0.85))
fb.rotation_mode = 'QUATERNION'
dirv = (target - start).normalized()
fb.rotation_quaternion = dirv.to_track_quat('Y', 'Z')
key_scale(fb, 1, 0); key_scale(fb, FIRE - 1, 0)
for f in range(FIRE, HIT + 1):
    t = (f - FIRE) / (HIT - FIRE)
    fb.location = start.lerp(target, t); fb.keyframe_insert("location", frame=f)
    fb.scale = (0.6, 1.5, 0.6); fb.keyframe_insert("scale", frame=f)
key_scale(fb, HIT + 1, 0)
fl2 = bpy.data.lights.new("BallLight", 'POINT'); fl2.color = (0.4, 0.85, 1.0); fl2.energy = 1500; fl2.shadow_soft_size = 0.5
flo = bpy.data.objects.new("BallLight", fl2); fxcol().objects.link(flo); flo.parent = fb
for f, e in ((1, 0), (FIRE - 1, 0), (FIRE, 1500), (HIT, 1500), (HIT + 1, 0)):
    fl2.energy = e; fl2.keyframe_insert("energy", frame=f)
# tendrils on the flying ball + a fading lightning wake
pool = bolt_flipbook("Tendril", FIRE, HIT, lambda f: (Vector((0, 0, 0)), Vector((random.uniform(-1, 1), random.uniform(-1.2, 0.6), random.uniform(-1, 1))).normalized() * 1.0),
                     M_BOLT, 0.03, n=5, jit=0.18, parent=fb)
pool2 = bolt_flipbook("Tendril2", FIRE, HIT, lambda f: (Vector((0, 0, 0)), Vector((random.uniform(-1, 1), random.uniform(-1.2, 0.6), random.uniform(-1, 1))).normalized() * 0.9),
                      M_BOLT, 0.03, n=5, jit=0.18, parent=fb)
nb += len(pool) + len(pool2)
for f in range(FIRE + 1, HIT):
    t0 = (f - 1 - FIRE) / (HIT - FIRE); t1 = (f - FIRE) / (HIT - FIRE)
    a = start.lerp(target, t0); b = start.lerp(target, t1)
    ob = bolt_curve(f"Wake{f}", jagged(a, b, 6, 0.35), 0.03, M_BOLT2)
    key_hide(ob, 1, True); key_hide(ob, f - 1, True); key_hide(ob, f, False); key_hide(ob, f + 4, True)
    nb += 1
# muzzle flash + ring
mf = fxobj("MuzzleFlash", ico_mesh("FlashMesh", 0.35, 2), emit_mat("FX_FlashCyan", (0.7, 0.95, 1.0, 1), 18.0))
mf.location = start
key_scale(mf, 1, 0); key_scale(mf, FIRE - 1, 0); key_scale(mf, FIRE, 3.2); key_scale(mf, FIRE + 3, 1.0); key_scale(mf, FIRE + 5, 0)
key_color(mf, FIRE, (1, 1, 1, 1)); key_color(mf, FIRE + 5, (1, 1, 1, 0))
M_RING = emit_mat("FX_RingCyan", (0.5, 0.9, 1.0, 1), 8.0)
rg = fxobj("MuzzleRing", torus_mesh("RingY", 1.0, 0.05, 'Y'), M_RING); rg.location = start
key_scale(rg, 1, 0); key_scale(rg, FIRE - 1, 0); key_scale(rg, FIRE, 0.3); key_scale(rg, FIRE + 7, 3.0)
key_color(rg, FIRE, (1, 1, 1, 1)); key_color(rg, FIRE + 7, (1, 1, 1, 0))

# impact: flash, radial bolts, ring, sparks
hf = fxobj("HitFlash", ico_mesh("FlashMesh", 0.35, 2), emit_mat("FX_FlashCyan", (0.7, 0.95, 1.0, 1), 18.0))
hf.location = target
key_scale(hf, 1, 0); key_scale(hf, HIT - 1, 0); key_scale(hf, HIT, 5.0); key_scale(hf, HIT + 3, 2.0); key_scale(hf, HIT + 7, 0)
key_color(hf, HIT, (1, 1, 1, 1)); key_color(hf, HIT + 7, (1, 1, 1, 0))
for k in range(7):
    pool = bolt_flipbook(f"Burst{k}", HIT, HIT + 7, lambda f: (target, target + Vector((random.uniform(-1, 1), random.uniform(-1, 0.3), random.uniform(-1, 1))).normalized() * random.uniform(2.5, 4.5)),
                         M_BOLT, 0.05, n=7, jit=0.5)
    nb += len(pool)
rg2 = fxobj("HitRing", torus_mesh("RingY", 1.0, 0.05, 'Y'), M_RING); rg2.location = target
key_scale(rg2, 1, 0); key_scale(rg2, HIT - 1, 0); key_scale(rg2, HIT, 0.5); key_scale(rg2, HIT + 9, 6.0)
key_color(rg2, HIT, (1, 1, 1, 1)); key_color(rg2, HIT + 9, (1, 1, 1, 0))
for k in range(18):
    spark(f"HSpark{k}", HIT, target, Vector((random.uniform(-9, 9), random.uniform(-12, 2), random.uniform(-3, 10))), random.randint(6, 12),
          (0.6, 0.95, 1.0, 1), 14, 0.06)
hl = bpy.data.lights.new("HitLight", 'POINT'); hl.color = (0.4, 0.85, 1.0); hl.shadow_soft_size = 1.0
hlo = bpy.data.objects.new("HitLight", hl); fxcol().objects.link(hlo); hlo.location = target + Vector((0, -2, 0.5))
for f, e in ((1, 0), (HIT - 1, 0), (HIT + 1, 7000), (HIT + 5, 1500), (HIT + 10, 0)):
    hl.energy = e; hl.keyframe_insert("energy", frame=f)

# stun on the Pachy: frozen twitch, electric veins, crawling arcs, sparks orbiting the head
skey("p_stun", 1, 0.0); skey("p_stun", HIT - 1, 0.0); skey("p_stun", HIT + 1, 1.0); skey("p_stun", STUN_END - 4, 0.8); skey("p_stun", STUN_END, 0.0)
for f in range(F0, F1 + 1, 1):
    skey("t_anim", f, f * 0.35)
skey("p_flash", 1, 0.0); skey("p_flash", HIT - 1, 0.0); skey("p_flash", HIT + 1, 0.35); skey("p_flash", HIT + 5, 0.0)
def stun(f): return 1.0 if HIT <= f < STUN_END else 0.0
def tw(f, s): return math.sin(f * 2.9 + s) * math.sin(f * 1.7 + s * 2) * stun(f)
def hitp(f): return pulse(f, HIT, 1.0, 5.0)
py0 = proot.location.y; pz0 = proot.location.z
bake(proot, "location", 1, lambda f: py0 + 0.8 * sstep(HIT, HIT + 6, f), F0, F1)
bake(proot, "location", 2, lambda f: pz0 + 0.06 * math.sin(2 * math.pi * f / 46) * (1 - stun(f)) + 0.2 * hitp(f), F0, F1)
for n, a in (("Torso", 3), ("Neck", 5), ("Head", 7), ("ArmL", 9), ("ArmR", 9), ("Jaw", 6)):
    base = (lambda f: -2 - 14 * stun(f)) if n == "Jaw" else (lambda f: 0)
    bake(P[n], "rotation_euler", 0, lambda f, n=n, a=a, base=base: rad(base(f) + 1.2 * math.sin(2 * math.pi * f / 46) * (1 - stun(f)) + a * tw(f, len(n)) + 8 * hitp(f)), F0, F1)
bake(P["Head"], "rotation_euler", 2, lambda f: rad(3 * math.sin(2 * math.pi * f / 70) * (1 - stun(f)) + 18 * math.sin(f * 0.9) * env(f, STUN_END, STUN_END + 18, 4)), F0, F1)
idle_tail(P, F0, F1, lambda f, k: (4 * tw(f, k), 3 * tw(f, k + 3)))
scn.frame_set(HIT)
pts = [O[n].matrix_world.translation.copy() for n in ("PACHY_Torso_body", "PACHY_Neck_body", "PACHY_Head_skull", "PACHY_Tail1_main", "PACHY_LegL_thigh", "PACHY_LegR_thigh")]
for k in range(5):
    pool = bolt_flipbook(f"Crawl{k}", HIT + 1, STUN_END - 2,
                         lambda f: (lambda a, b: (a + Vector((random.uniform(-1, 1), random.uniform(-1, 1), random.uniform(-1, 1))), b))(random.choice(pts), random.choice(pts)) if random.random() < 0.6 else (None, None),
                         M_BOLT2, 0.04, n=8, jit=0.6)
    nb += len(pool)
head = O["PACHY_Head_skull"].matrix_world.translation.copy()
scn.frame_set(1)
M_STAR = emit_mat("FX_Star", (1.0, 0.95, 0.5, 1), 10.0)
for k in range(3):
    st = fxobj(f"StunStar{k}", ico_mesh("StarMesh", 0.22, 1), M_STAR)
    key_scale(st, 1, 0); key_scale(st, HIT + 2, 0)
    for f in range(HIT + 3, STUN_END + 1):
        a = 2 * math.pi * k / 3 + (f - HIT) * 0.32
        st.location = head + Vector((math.cos(a) * 1.8, math.sin(a) * 1.8, 2.6 + 0.2 * math.sin(f * 0.5 + k)))
        st.keyframe_insert("location", frame=f)
        s = 1.0 if f < STUN_END - 3 else (STUN_END - f) / 3
        st.scale = (s, s, s); st.keyframe_insert("scale", frame=f)
    key_color(st, 1, (1, 1, 1, 1))

# cameras (cannon is on the Raptor's right, +X)
rz = z0
cam1 = mk_cam("Cam1_Cannon", 35, "SC_Housing", 5.6)
cam_path(cam1, [(1, (10.5, 12.0, rz + 3.4), (1.2, 4.2, rz + 1.2)), (49, (8.6, 10.2, rz + 2.6), (1.4, 4.6, rz + 1.2))], (1, 49),
         shake_fn=lambda f: 0.015 * charge(f))
cam2 = mk_cam("Cam2_Shot", 30)
cam_path(cam2, [(50, (19, 16, rz + 4.0), (0, 24, rz + 2.6)), (62, (18, 20, rz + 4.0), (0, 30, rz + 3.0))], (50, 62),
         shake_fn=lambda f: 0.2 * pulse(f, FIRE, 1, 3))
cam3 = mk_cam("Cam3_Stun", 32)
cam_path(cam3, [(63, (22, 27, rz + 6.5), (0, 42, rz + 5.5)), (100, (20.5, 28.5, rz + 6.0), (0, 42.5, rz + 5.5))], (63, 100),
         shake_fn=lambda f: 0.25 * hitp(f))
cam4 = mk_cam("Cam4_Raptor", 35, "RAPTOR_Head", 5.6)
cam_path(cam4, [(101, (14.5, 16.5, rz + 3.0), (0.8, 3.8, rz + 2.0)), (F1, (12.5, 14.0, rz + 3.0), (0.8, 3.6, rz + 2.0))], (101, F1))
cuts([(1, cam1), (50, cam2), (63, cam3), (101, cam4)])
SCENE = {"name": "cannon", "bolts": nb}
