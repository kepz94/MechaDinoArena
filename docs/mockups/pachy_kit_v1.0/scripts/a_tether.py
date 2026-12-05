# Scene: TETHER SPIKE - aim circle (15 studs) on the ground, tail mortar lobs the spike high (chain trail), it lands in the circle
# (dust + yellow ring), the chain snaps to the raptor, it bolts and is jerked back at the chain's reach twice.
import bpy, math, random
from mathutils import Matrix, Vector
random.seed(96)
F0, F1 = 1, 160
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all()
ts = KIT["tether"]
t1 = PS["Tail1"]
AIM0, FIRE, LAND = 6, 32, 51
LP = Vector((1.2, 27.0, 0.0))     # landing point (the circle's centre)
REACH = 10.0
# raptor: waits, flinches at the catch, turns and bolts away, jerked back at the reach (twice)
yaw = {}; ry = {}
y = 30.0
for f in range(F0, F1 + 1):
    tr = sstep(56, 63, f)
    yaw[f] = rad(180 - 180 * tr)
    run = env(f, 60, 74, 2) + env(f, 92, 104, 2)
    y += 0.55 * run
    lim = LP.y + REACH - 0.6
    if y > lim: y = lim
    jerk = 1.6 * pulse(f, 75, 1, 4) + 1.6 * pulse(f, 105, 1, 4)
    ry[f] = y - jerk
bake(rroot, "location", 1, lambda f: ry[f], F0, F1)
bake(rroot, "location", 0, lambda f: LP.x + 0.4 * math.sin(f * 0.3) * env(f, 60, 110, 4), F0, F1)
bake(rroot, "rotation_euler", 2, lambda f: yaw[f], F0, F1)
bake(rroot, "location", 2, lambda f: RZ0 - 0.6 * pulse(f, 75, 1, 6) - 0.6 * pulse(f, 105, 1, 6), F0, F1)
r_idle(F0, F1, lean=lambda f: -10 * (env(f, 60, 74, 2) + env(f, 92, 104, 2)) + 22 * pulse(f, 75, 1, 6) + 22 * pulse(f, 105, 1, 6),
       neck=lambda f: 14 * pulse(f, 75, 1, 6) + 14 * pulse(f, 105, 1, 6), jaw=lambda f: -20 * pulse(f, LAND + 1, 1, 8) - 30 * pulse(f, 75, 1, 8) - 30 * pulse(f, 105, 1, 8),
       run=lambda f: env(f, 58, 76, 2) + env(f, 90, 106, 2), per=6.5)
p_idle(F0, F1, lean=lambda f: 3 * pulse(f, FIRE, 1, 4), neck=lambda f: 4 * env(f, AIM0, FIRE, 6), head=lambda f: -4 * env(f, AIM0, FIRE, 6))
p_legs(F0, F1, crouch=lambda f: 0.25 * env(f, 18, FIRE + 4, 4))
bake(proot, "location", 2, lambda f: PZ0 - 0.4 * env(f, 18, FIRE + 4, 4) - 0.35 * pulse(f, FIRE, 1, 5), F0, F1)
idle_tail(PS, F0, F1, lambda f, k: (-6 * pulse(f, FIRE, 1, 5) if k <= 2 else 0, 0), amp=0.5)
# mortar recoil + drums
pv = ts["mortar"]; l0 = pv.location.copy()
for f in range(F0, F1 + 1):
    pv.location = l0 - ts["axis"] * (0.35 * pulse(f, FIRE, 1, 5)); pv.keyframe_insert("location", frame=f)
ang = 0.0; dang = {}
for f in range(F0, F1 + 1):
    if FIRE <= f < LAND: ang += rad(45)
    dang[f] = ang
for d in ts["drums"]: bake(d, "rotation_euler", 0, lambda f: dang[f], F0, F1)
for f in range(F0, F1 + 1):
    mkey(ts["glow"], f, 3 + 5 * env(f, 18, FIRE, 3) + 10 * pulse(f, FIRE, 1, 4))

# aim circle: 24 yellow dashes on the ground, pulsing, then the impact ring
M_AIM = emit_mat("FX_TetherAim", (1.0, 0.82, 0.25, 1), 4.0)
dash_me = bpy.data.meshes.new("AimDash"); import bmesh
bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
for v in bm.verts: v.co.x *= 1.3; v.co.y *= 0.35; v.co.z *= 0.06
bm.to_mesh(dash_me); bm.free()
aim = bpy.data.objects.new("TS_Aim", None); fxcol().objects.link(aim); aim.location = LP + Vector((0, 0, 0.1))
for i in range(36):
    a = 2 * math.pi * (i + 0.5) / 36
    d = fxobj(f"TS_AimDash{i}", dash_me, M_AIM, aim)
    d.location = (math.cos(a) * 15.0, math.sin(a) * 15.0, 0); d.rotation_euler.z = a + math.pi / 2
cross = fxobj("TS_AimCross", dash_me, M_AIM, aim); cross.scale = (1.0, 1.0, 1.0)
for f in range(F0, F1 + 1):
    on = sstep(AIM0, AIM0 + 4, f) * (1 - sstep(LAND, LAND + 6, f))
    s = on * (1.0 + 0.04 * math.sin(f * 0.8))
    aim.scale = (s, s, 1.0 if on > 0.01 else 0.0); aim.keyframe_insert("scale", frame=f)
    aim.rotation_euler.z = f * 0.02; aim.keyframe_insert("rotation_euler", index=2, frame=f)

# the spike: seated one hidden while out, a flying copy lobs high and stands in the ground
scn.frame_set(1)
fly = dup_tree(ts["spike"], "TS_Fly")
hide_tree(ts["spike"], FIRE)
show_tree(fly, FIRE)
fly.rotation_mode = 'QUATERNION'
M0 = world_of(ts["muzzle"], t1, FIRE)
LANDP = LP + Vector((0, 0, 0.9))
peak = max(M0.z, LANDP.z) + 22.0
def arc(t):
    # quadratic through M0 -> peak -> LANDP (vertical), linear in plan
    p = M0.lerp(LANDP, t)
    a = M0.z; c = LANDP.z
    # z(t) with z(0)=a, z(1)=c and max = peak
    b_ = 2 * (peak - a) + 2 * math.sqrt(max(0.0, (peak - a) * (peak - c)))
    z = a + b_ * t + (c - a - b_) * t * t
    return Vector((p.x, p.y, z))
fpos = {}
for f in range(FIRE, F1 + 1):
    if f <= LAND:
        t = (f - FIRE) / (LAND - FIRE); p = arc(t); v = arc(min(1.0, t + 0.02)) - arc(max(0.0, t - 0.02))
    else:
        p = LANDP + Vector((0, 0, -0.4 * sstep(LAND, LAND + 2, f))); v = arc(1.0) - arc(0.97)
    fpos[f] = p
    fly.location = p; fly.rotation_quaternion = v.normalized().to_track_quat('Y', 'Z')
    fly.keyframe_insert("location", frame=f); fly.keyframe_insert("rotation_quaternion", frame=f)
# yellow chain trail behind the spike in flight
M_TR = emit_mat("FX_TetherTrail", (1.0, 0.8, 0.25, 1), 4.0)
for f in range(FIRE + 1, LAND + 1):
    a, b = fpos[f - 1], fpos[f]
    tr = fxobj(f"TS_Trail{f}", streak_mesh(), M_TR)
    tr.location = b; tr.rotation_mode = 'QUATERNION'; tr.rotation_quaternion = (b - a).normalized().to_track_quat('Y', 'Z')
    L = (b - a).length
    key_scale(tr, 1, 0); key_scale(tr, f - 1, 0); key_scale(tr, f, (2.6, L, 2.6)); key_scale(tr, f + 8, (0.4, L * 0.7, 0.4)); key_scale(tr, f + 9, 0)
    key_color(tr, f, (1, 1, 1, 0.9)); key_color(tr, f + 8, (1, 1, 1, 0))
puff("TS_LaunchPuff", FIRE, M0, (0.8, 0.8, 0.82), 0.5, 2.0, 22, Vector((0, -0.5, 1.5)), 0.6)
for k in range(4):
    puff(f"TS_LaunchPuff{k}", FIRE + k, M0 + Vector((random.uniform(-.3, .3), random.uniform(-.3, .3), 0)), (0.75, 0.75, 0.78), 0.3, 1.3, 20,
         Vector((random.uniform(-.8, .8), random.uniform(-.8, .5), random.uniform(0.6, 1.4))), 0.5)
flash_fx("TS_MuzzleFlash", FIRE, M0, (1.0, 0.85, 0.45, 1), 1.4, 14, 4)
# landing: flash, dust, yellow ring to the circle size
flash_fx("TS_LandFlash", LAND, LP + Vector((0, 0, 0.6)), (1.0, 0.85, 0.45, 1), 2.6, 12, 5)
ring_fx("TS_LandRing", LAND, 14, LP + Vector((0, 0, 0.15)), 0.8, 15.0, M_AIM, 0.14, 'Z', 0.9)
for k in range(16):
    a = 2 * math.pi * k / 16
    puff(f"TS_Dust{k}", LAND + random.randint(0, 2), LP + Vector((math.cos(a) * 1.2, math.sin(a) * 1.2, 0.4)), (0.8, 0.74, 0.62), 0.7,
         random.uniform(2.2, 3.0), 28, Vector((math.cos(a) * random.uniform(4, 6), math.sin(a) * random.uniform(4, 6), random.uniform(0.5, 1.5))), 0.75)
for k in range(10):
    spark(f"TS_LandSpark{k}", LAND, LP + Vector((0, 0, 0.5)), Vector((random.uniform(-5, 5), random.uniform(-5, 5), random.uniform(2, 7))), 8, (1.0, 0.8, 0.3, 1), 12)
# the chain: spike top -> raptor (sags when slack, glows and goes straight when taut)
M_CHAIN = kmat("FX_Chain", "ffc832", 0.6, 0.3, 1.2)
def rwaist(f):
    scn.frame_set(f); return rroot.matrix_world @ Vector((0, 0, 0.3))
def chain_pts(f):
    a = fpos.get(f, LANDP) + Vector((0, 0, 0.6))
    b = rwaist(f)
    d = (b - a); flat = Vector((d.x, d.y, 0)).length
    slack = max(0.0, (REACH - flat)) / REACH
    return [a, (a + b) / 2 + Vector((0, 0, -2.6 * slack - 0.2)), b]
chain = keyed_curve("TS_Chain", chain_pts, LAND + 1, F1, 0.16, M_CHAIN)
key_hide(chain, 1, True); key_hide(chain, LAND, True); key_hide(chain, LAND + 1, False)
for f in range(F0, F1 + 1):
    mkey(M_CHAIN, f, 1.2 + 6 * pulse(f, LAND + 1, 1, 5) + 7 * pulse(f, 75, 1, 4) + 7 * pulse(f, 105, 1, 4))
for jf in (75, 105):
    for k in range(10):
        spark(f"TS_Jerk{jf}_{k}", jf, LANDP + Vector((0, 0, 0.6)), Vector((random.uniform(-5, 5), random.uniform(-2, 5), random.uniform(2, 6))), 8, (1.0, 0.8, 0.3, 1), 12)
    for k in range(8):
        puff(f"TS_JerkDust{jf}_{k}", jf + k // 3, Vector((LP.x + random.uniform(-1.5, 1.5), ry[jf] + 1.5, 0.4)), (0.8, 0.74, 0.62), 0.6, 2.0, 22,
             Vector((random.uniform(-1.5, 1.5), random.uniform(0.5, 2.5), random.uniform(0.3, 1.0))), 0.7)

cam1 = mk_cam("Cam1_Mortar", 38, "TS_Tube", 4.0)
cam_path(cam1, [(1, (-7.5, -12, 13.5), (0, -3.6, 10.6)), (FIRE - 1, (-6.5, -11, 13.0), (0, -3.2, 11.0))], (1, FIRE - 1))
cam2 = mk_cam("Cam2_Lob", 24)
cam_path(cam2, [(FIRE, (40, 4, 15), (0, 15, 11)), (LAND + 6, (40, 8, 13), (0, 19, 8))], (FIRE, LAND + 6),
         shake_fn=lambda f: 0.1 * pulse(f, FIRE, 1, 3) + 0.15 * pulse(f, LAND, 1, 3))
cam3 = mk_cam("Cam3_Chained", 28)
cam_path(cam3, [(LAND + 7, (17, 22, 7), (0, 31, 4)), (F1, (15, 24, 8), (0, 32, 4.5))], (LAND + 7, F1),
         shake_fn=lambda f: 0.12 * pulse(f, 75, 1, 3) + 0.12 * pulse(f, 105, 1, 3))
cuts([(1, cam1), (FIRE, cam2), (LAND + 7, cam3)])
SCENE = {"name": "tether"}
