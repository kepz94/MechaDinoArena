# Scene: RAZOR CALTROPS - the chute flap drops and 6 razor spikes scatter into a 10-stud patch behind the Herrera;
# the chasing raptor runs into them: bleeds 3/s for 3 s and is slowed 30% for 1 s.
import bpy, math, random
from mathutils import Vector
random.seed(71)
F0, F1 = 1, 130
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); rc = KIT["caltrops"]
show_only("caltrops")
OPEN, DROP, STEP = 14, 18, 62
rroot.rotation_euler.z = 0.0
def RYf(f):
    if f < STEP: return -34.0 + 22.0 * f / STEP
    return -12.0 + 3.0 * (1 - math.exp(-(f - STEP) / 10))
bake(rroot, "location", 1, RYf, F0, F1)
r_idle(F0, F1, run=lambda f: 1.0 * (1 - sstep(STEP, STEP + 10, f)) + 0.3 * sstep(STEP + 10, STEP + 16, f), per=7.0,
       lean=lambda f: -14 * pulse(f, STEP, 1, 5), head=lambda f: 12 * pulse(f, STEP, 1, 6), jaw=lambda f: -25 * pulse(f, STEP, 1, 8))
scn["r_glowcol"] = (1.0, 0.15, 0.15)
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.35 * env(f, STEP, STEP + 72, 2) * (0.6 + 0.4 * math.sin(f * 0.9))); skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0)
    mkey(rc["red"], f, 3.0 + 6 * (math.sin(f * 0.9) > 0) * env(f, OPEN - 6, DROP + 20, 1))
p_idle(F0, F1)
h_run(F0, F1)
fl = rc["flap"]; x0 = fl.rotation_euler.x
bake(fl, "rotation_euler", 0, lambda f: x0 + rad(70) * (back_ease(OPEN, OPEN + 4, f) - sstep(DROP + 22, DROP + 28, f)), F0, F1)
for k, sp in enumerate(rc["spikes"]):
    key_hide(sp, 1, False); key_hide(sp, DROP + k * 2, True); key_hide(sp, F1 - 6, False)
# caltrop mesh: four steel spikes meeting at a centre (one always points up), red-hot tips
def caltrop(name):
    obs = []
    root = bpy.data.objects.new(name, None); fxcol().objects.link(root)
    dirs = [Vector((0, 0, 1)), Vector((0.94, 0, -0.33)), Vector((-0.47, 0.82, -0.33)), Vector((-0.47, -0.82, -0.33))]
    for i, d in enumerate(dirs):
        sp = fxobj(f"{name}_s{i}", cone_mesh(f"CalM{i}", 0.12, 0.7), kmat("K_Steel", "c9d2dc", 0.95, 0.2), root)
        sp.rotation_mode = 'QUATERNION'; sp.rotation_quaternion = (-d).to_track_quat('Y', 'Z'); sp.location = d * 0.0
        sp.visible_shadow = True
        tip = fxobj(f"{name}_t{i}", ico_mesh("CalTip", 0.07, 1), kmat("K_CaltropTip", "ff3048", 0.0, 0.4, 3.0), root); tip.location = d * 0.68
    root.scale = (1.4, 1.4, 1.4)
    return root
mouth = world_of(rc["mouth"], PS["Tail1"], DROP)
for k in range(6):
    c = caltrop(f"RC_Cal{k}")
    f0 = DROP + k * 2
    land = Vector((random.uniform(-4.5, 4.5), -8.0 - random.uniform(0, 8), 0.45))
    key_scale(c, 1, 0); key_scale(c, f0 - 1, 0)
    for j in range(0, 13):
        t = j / 12.0
        p = mouth.lerp(land, t); p.z = mouth.z + (land.z - mouth.z) * t + 2.5 * math.sin(math.pi * t) * (1 - t)
        if j > 9: p.z = land.z + 0.4 * math.sin(math.pi * (j - 9) / 3)
        c.location = p; c.keyframe_insert("location", frame=f0 + j)
        c.rotation_euler = (j * 0.7, j * 0.4, k); c.keyframe_insert("rotation_euler", frame=f0 + j)
        key_scale(c, f0 + j, 1.4)
    c.rotation_euler = (0, 0, k); c.keyframe_insert("rotation_euler", frame=f0 + 13)
M_BLOOD = emit_mat("FX_Bleed", (0.85, 0.05, 0.1, 1), 2.0)
for k in range(24):
    f = STEP + k * 3
    p = Vector((random.uniform(-0.8, 0.8), RYf(f) + random.uniform(-0.5, 0.5), random.uniform(1.0, 3.0)))
    d = fxobj(f"RC_Drip{k}", ico_mesh("DripM", 0.12, 1), M_BLOOD)
    key_scale(d, 1, 0); key_scale(d, f - 1, 0); key_scale(d, f, 1.0); key_loc(d, f, p); key_loc(d, f + 8, Vector((p.x, p.y, 0.1))); key_scale(d, f + 9, 0)
for k in range(8):
    spark(f"RC_Spark{k}", STEP, Vector((0, RYf(STEP) + 1.5, 0.6)), Vector((random.uniform(-5, 5), random.uniform(-2, 4), random.uniform(1, 6))), 8, (1.0, 0.3, 0.25, 1), 12)
cam1 = mk_cam("Cam1_Chute", 38)
cam_path(cam1, [(1, (6.5, -11, 11), (0, -3.2, 7.4)), (DROP + 16, (6, -10, 10), (0, -4, 6.5))], (1, DROP + 16))
cam2 = mk_cam("Cam2_Patch", 28)
cam_path(cam2, [(DROP + 17, (20, -2, 12), (0, -14, 2)), (F1, (21, 0, 12), (0, -13, 3))], (DROP + 17, F1))
text_tag("RC_Slow", "SLOWED", STEP + 2, Vector((0, -10.5, RZ0 + 9.5)), cam2, "ff8a7a", 40, 1.2)
number("RC_Bleed", "3/s", STEP + 6, Vector((1.5, -10, RZ0 + 7)), cam2, "ff3048", 2.0, 40, 1.4)
cuts([(1, cam1), (DROP + 17, cam2)])
SCENE = {"name": "caltrops"}
