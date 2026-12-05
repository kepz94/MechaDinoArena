# Scene: INK SHOOTER - the pump strokes (bellows, gauge needle, ink sloshes), shoulder cannon fires a black ink glob
# with a violet flash + smoke ring, it splats the raptor's face: drips for the blind time + BLINDED tag, raptor shakes it off.
import bpy, math, random
from mathutils import Matrix, Vector
random.seed(85)
F0, F1 = 1, 150
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all()
ik = KIT["ink"]
PUMP0, FIRE, HIT, BLIND = 22, 40, 50, 48
torso = PS["Torso"]
p_idle(F0, F1, lean=lambda f: -2.5 * pulse(f, FIRE, 1, 4), neck=lambda f: 3 * env(f, PUMP0, FIRE + 6, 4), head=lambda f: 2 * env(f, PUMP0, FIRE, 4))
p_legs(F0, F1)
bake(PS["ArmL"], "rotation_euler", 0, lambda f: rad(2 * math.sin(2 * math.pi * f / 48)), F0, F1)
# raptor: hit in the face, shakes its head, staggers, blinded
def blind(f): return env(f, HIT, HIT + BLIND, 4)
scn["r_glowcol"] = (0.55, 0.3, 1.0)
r_idle(F0, F1, lean=lambda f: 9 * pulse(f, HIT, 1, 6), neck=lambda f: 12 * pulse(f, HIT, 1, 6) - 8 * blind(f),
       head=lambda f: 10 * pulse(f, HIT, 1, 5) - 10 * blind(f), jaw=lambda f: -26 * env(f, HIT + 2, HIT + 30, 4))
bake(RS["Head"], "rotation_euler", 2, lambda f: rad(22 * math.sin(2 * math.pi * (f - HIT) / 10) * blind(f)), F0, F1)
bake(RS["Neck"], "rotation_euler", 2, lambda f: rad(10 * math.sin(2 * math.pi * (f - HIT) / 10 - 0.8) * blind(f)), F0, F1)
bake(rroot, "location", 1, lambda f: 30 + 1.2 * sstep(HIT, HIT + 10, f) + 0.6 * math.sin(2 * math.pi * f / 30) * blind(f), F0, F1)
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.6 * pulse(f, HIT, 1, 4)); skey("t_anim", f, f / 24.0)

# pump: two strokes; gauge needle climbs; ink sloshes; level drops after the shot
pl0 = ik["pump"].location.copy()
for f in range(F0, F1 + 1):
    st = 0.0
    for k in range(2):
        t0 = PUMP0 + k * 8
        st += env(f, t0, t0 + 7, 3)
    ik["pump"].location = pl0 + Vector((0, 0.32 * st, 0)); ik["pump"].keyframe_insert("location", frame=f)
needle = ik["needle"]
bake(needle, "rotation_euler", 2, lambda f: rad(-150 * sstep(PUMP0, FIRE - 1, f) * (1 - sstep(FIRE, FIRE + 3, f)) + 6 * math.sin(f * 2.1) * env(f, PUMP0, FIRE, 2)), F0, F1)
lvl = ik["level"]
bake(lvl, "scale", 2, lambda f: (1.0 - 0.28 * sstep(FIRE, FIRE + 4, f)) * (1 + 0.05 * math.sin(f * 1.3) * env(f, PUMP0, FIRE + 20, 4)), F0, F1)
bake(lvl, "rotation_euler", 0, lambda f: rad(5 * math.sin(f * 0.9) * env(f, PUMP0, FIRE + 30, 6)), F0, F1)
for f in range(F0, F1 + 1):
    mkey(ik["violet"], f, 2.5 + 6 * env(f, PUMP0, FIRE, 4) + 14 * pulse(f, FIRE, 1, 4))

# the shot
def muzzle(f): return world_of(ik["muzzle"], torso, f)
M0 = muzzle(FIRE)
def rhead(f):
    scn.frame_set(f); return RS["Head"].matrix_world @ Vector((0, 2.0, 0.4))
T = rhead(HIT)
M_INK = kmat("FX_InkBlob", "0a0810", 0.3, 0.06)
M_RIM = emit_mat("FX_InkRim", (0.6, 0.35, 1.0, 1), 3.0, True, True)
glob = fxobj("IK_Glob", ico_mesh("GlobMesh", 0.55, 3), M_INK)
rim = fxobj("IK_GlobRim", ico_mesh("GlobRimMesh", 0.62, 3), M_RIM, glob)
key_scale(glob, 1, 0); key_scale(glob, FIRE - 1, 0)
for f in range(FIRE, HIT + 1):
    t = (f - FIRE) / (HIT - FIRE)
    p = M0.lerp(T, t) + Vector((0, 0, 1.6 * math.sin(math.pi * t)))
    key_loc(glob, f, p); key_scale(glob, f, (1.0, 1.25 + 0.2 * math.sin(f * 2.4), 1.0))
    key_color(rim, f, (1, 1, 1, 0.55))
    glob.rotation_euler = (0, 0, math.atan2(-(T - M0).x, (T - M0).y)); glob.keyframe_insert("rotation_euler", frame=f)
    for k in range(2):   # droplet trail
        d = fxobj(f"IK_Trail{f}_{k}", ico_mesh("DropMesh", 0.16, 2), M_INK)
        key_scale(d, 1, 0); key_scale(d, f - 1, 0); key_scale(d, f, random.uniform(0.6, 1.1)); key_scale(d, f + 7, 0)
        key_loc(d, f, p + Vector((random.uniform(-.3, .3), -0.4, random.uniform(-.3, .3)))); key_loc(d, f + 7, p + Vector((random.uniform(-.5, .5), -1.5, -1.8)))
key_scale(glob, HIT + 1, 0)
flash_fx("IK_Flash", FIRE, M0, (0.85, 0.65, 1.0, 1), 1.8, 16, 5)
M_SMOKE_RING = kmat("FX_InkSmokeRing", "141118", 0.0, 0.9)
sr = fxobj("IK_SmokeRing", torus_mesh("IK_SmokeRingM", 1.0, 0.22, 'Y', 32, 10), smoke_mat())
sr.location = M0
key_scale(sr, 1, 0); key_scale(sr, FIRE - 1, 0)
for k in range(0, 18):
    f = FIRE + k; t = k / 17
    key_scale(sr, f, 0.35 + 1.5 * t); key_loc(sr, f, M0 + Vector((0, 1.8 * t, 0.4 * t)))
    key_color(sr, f, (0.08, 0.06, 0.1, 0.8 * (1 - t)))
key_scale(sr, FIRE + 18, 0)
for k in range(5):
    puff(f"IK_Puff{k}", FIRE + k, M0 + Vector((0, 0.3, 0)), (0.12, 0.1, 0.14), 0.3, 1.1, 18,
         Vector((random.uniform(-.5, .5), random.uniform(0.5, 1.4), random.uniform(0.2, 1.0))), 0.6)
# splat: blobs burst off the face, drips run down for the blind time
scn.frame_set(HIT)
for k in range(22):
    v = Vector((random.uniform(-6, 6), random.uniform(-4, 5), random.uniform(1, 7)))
    b = fxobj(f"IK_Splat{k}", ico_mesh("SplatMesh", 0.22, 2), M_INK)
    key_scale(b, 1, 0); key_scale(b, HIT - 1, 0)
    for j in range(0, 12):
        tt = j / 24.0
        key_loc(b, HIT + j, T + v * tt + Vector((0, 0, -15 * tt * tt))); key_scale(b, HIT + j, random.uniform(0.7, 1.3) * (1 - j / 14))
    key_scale(b, HIT + 12, 0)
head_r = RS["Head"]
drips = []
for k in range(12):
    loc = Vector((random.uniform(-0.6, 0.6), random.uniform(1.0, 2.6), random.uniform(-0.2, 0.7)))
    d = fxobj(f"IK_Drip{k}", ico_mesh("DripMesh", 0.17, 2), M_INK)
    d.parent = head_r; d.matrix_parent_inverse = Matrix.Identity(4)
    t0 = HIT + random.randint(0, 14)
    for j in range(0, BLIND + 6, 2):
        f = t0 + j
        cyc = (j % 22) / 22.0
        key_loc(d, f, loc + Vector((0, 0, -1.6 * cyc * cyc)))
        key_scale(d, f, (1.0, 1.0, 1.0 + 1.8 * cyc) if f < HIT + BLIND else (0.0, 0.0, 0.0))
    key_scale(d, 1, 0); key_scale(d, t0 - 1, 0)
    drips.append(d)
# an ink coat over the face while blinded (black shell on the snout)
coat = fxobj("IK_Coat", ico_mesh("CoatMesh", 1.0, 2), M_INK)
coat.parent = head_r; coat.matrix_parent_inverse = Matrix.Identity(4); coat.location = (0, 1.6, 0.35)
key_scale(coat, 1, 0); key_scale(coat, HIT - 1, 0); key_scale(coat, HIT, (1.25, 1.7, 0.8)); key_scale(coat, HIT + BLIND, (1.15, 1.6, 0.75)); key_scale(coat, HIT + BLIND + 8, 0)
flash_fx("IK_HitFlash", HIT, T, (0.75, 0.55, 1.0, 1), 2.4, 10, 5)

cam1 = mk_cam("Cam1_Tank", 40, "IK_Glass", 4.0)
cam_path(cam1, [(1, (-8.0, 1.5, 16.5), (-1.6, 4.4, 13.3)), (FIRE - 1, (-7.2, 1.8, 15.8), (-1.6, 4.8, 13.4))], (1, FIRE - 1))
cam2 = mk_cam("Cam2_Shot", 30)
cam_path(cam2, [(FIRE, (-7, -4, 18), (0, 22, 10)), (HIT + 1, (-6.5, -2.5, 17), (0, 22, 10))], (FIRE, HIT + 1),
         shake_fn=lambda f: 0.12 * pulse(f, FIRE, 1, 3))
cam3 = mk_cam("Cam3_Face", 32, "RAPTOR_Head", 4.0)
cam_path(cam3, [(HIT + 2, (7, 14.5, 11.5), (0, 23.5, 11.2)), (F1, (6, 15.5, 12), (0, 24, 11.4))], (HIT + 2, F1))
text_tag("IK_Tag", "BLINDED", HIT + 3, rhead(HIT) + Vector((0, 0.8, 2.6)), cam3, "ffffff", BLIND + 8, 1.0)
cuts([(1, cam1), (FIRE, cam2), (HIT + 2, cam3)])
SCENE = {"name": "ink"}
