# Scene: OVERCLOCKED SERVO DASH - coils overclock (white-hot), squat, launch blast + ground shockwave,
# 1 s steerable dash at 2x run speed with flame + speed lines, skid, fins vent steam, coils cool.
import bpy, math, random
from mathutils import Matrix, Vector
random.seed(63)
F0, F1 = 1, 150
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all()
sd = KIT["servo"]
IGN, CUT, STOP = 32, 56, 68
Y0 = -32.0
rroot.location = (-16.0, 58.0, RZ0); rroot.rotation_euler.z = rad(160)
xs, ys, yaws = {}, {}, {}
x = 0.0; y = Y0
for f in range(F0, F1 + 1):
    if f < IGN: v = 0
    elif f < IGN + 3: v = 2.0 * (f - IGN + 1) / 3 + 1.2
    elif f < CUT: v = 2.4
    elif f < STOP: v = 2.4 * (1 - (f - CUT) / (STOP - CUT)) ** 1.5
    else: v = 0
    yaw = rad(-24) * sstep(40, 52, f) * (1 - sstep(54, 64, f) * 0.6)
    x += v * -math.sin(yaw); y += v * math.cos(yaw)
    xs[f], ys[f], yaws[f] = x, y, yaw
bake(proot, "location", 0, lambda f: xs[f], F0, F1)
bake(proot, "location", 1, lambda f: ys[f], F0, F1)
bake(proot, "rotation_euler", 2, lambda f: yaws[f], F0, F1)
def boost(f): return sstep(IGN - 1, IGN + 2, f) * (1 - sstep(CUT, CUT + 3, f))
def running(f): return sstep(IGN - 1, IGN + 3, f) * (1 - sstep(CUT + 2, STOP + 2, f))
def heat(f): return sstep(16, IGN, f) * (1 - sstep(CUT + 4, CUT + 50, f))
PER = 8.0
bake(proot, "location", 2, lambda f: PZ0 - 0.9 * env(f, 20, IGN + 1, 5) + 0.45 * abs(math.sin(2 * math.pi * f / PER)) * running(f)
     - 0.6 * env(f, CUT, STOP + 6, 3), F0, F1)
p_legs(F0, F1, run=running, per=PER, crouch=lambda f: 0.55 * env(f, 20, IGN + 1, 5) + 0.4 * env(f, CUT, STOP + 6, 3))
p_idle(F0, F1, lean=lambda f: 7 * env(f, 20, IGN, 5) - 9 * boost(f) + 10 * env(f, CUT, STOP + 8, 4),
       neck=lambda f: -10 * boost(f) + 6 * env(f, CUT, STOP + 8, 4), head=lambda f: -8 * boost(f) + 4 * env(f, 95, 130, 8))
bake(PS["ArmL"], "rotation_euler", 0, lambda f: rad(-30 * running(f)), F0, F1)
bake(PS["ArmR"], "rotation_euler", 0, lambda f: rad(-30 * running(f)), F0, F1)
r_idle(F0, F1)
for f in range(F0, F1 + 1):
    h = heat(f)
    col = (1.0, 0.7 + 0.3 * h, 0.24 + 0.7 * h, 1)
    mkey(sd["coil"], f, 1.0 + 14 * h * (0.9 + 0.1 * math.sin(f * 2.3)))
    mkey(sd["coil"], f, col, "Emission Color")
    mkey(sd["bell"], f, 0.6 + 6 * sstep(20, IGN, f) * (1 - sstep(CUT, CUT + 10, f)) + 10 * boost(f))

# flames from both bells (white core, amber body, orange outer), ride the pods
M_CORE = flame_mat("FX_SdCore", 2.6, 16.0, (1, 1, 0.95, 1), (1.0, 0.65, 0.2, 1), (1.0, 0.92, 0.6, 1))
M_OUT = flame_mat("FX_SdOuter", 6.0, 7.0, (1, 0.88, 0.55, 1), (1.0, 0.2, 0.02, 1), (1.0, 0.55, 0.12, 1))
scn.frame_set(1)
for i, (pod, noz) in enumerate(sd["nozzles"]):
    root = bpy.data.objects.new(f"SdFlame{i}", None); fxcol().objects.link(root)
    root.location = world_of(noz, pod, 1); root.rotation_euler = (0, 0, 0)
    bpy.context.view_layer.update(); root.parent = pod; root.matrix_parent_inverse = pod.matrix_world.inverted()
    core = fxobj(f"SdFlame{i}_Core", cone_mesh(f"SdCoreM{i}", 0.34, 2.6), M_CORE, root)
    outer = fxobj(f"SdFlame{i}_Outer", cone_mesh(f"SdOutM{i}", 0.62, 6.0), M_OUT, root)
    blast = fxobj(f"SdFlame{i}_Blast", cone_mesh(f"SdBlastM{i}", 1.3, 7.5), M_OUT, root)
    for f in range(F0, F1 + 1):
        b = boost(f)
        core.scale = (b * (0.9 + 0.2 * random.random()), b * (0.85 + 0.3 * random.random()), b * (0.9 + 0.2 * random.random()))
        core.keyframe_insert("scale", frame=f)
        outer.scale = (b, b * (0.75 + 0.5 * random.random()), b); outer.keyframe_insert("scale", frame=f)
        bl = pulse(f, IGN, 1, 3)
        blast.scale = (bl, bl * (0.9 + 0.2 * random.random()), bl); blast.keyframe_insert("scale", frame=f)
        key_color(core, f, (1, 1, 1, 1)); key_color(outer, f, (1, 1, 1, 0.9)); key_color(blast, f, (1, 1, 1, 0.85 * bl))
    lt = bpy.data.lights.new(f"SdLight{i}", 'POINT'); lt.color = (1.0, 0.62, 0.25); lt.shadow_soft_size = 0.6
    lo = bpy.data.objects.new(f"SdLight{i}", lt); fxcol().objects.link(lo); lo.parent = root; lo.location = (0, -1.4, 0)
    for f in range(F0, F1 + 1):
        lt.energy = 700 * boost(f) * (0.8 + 0.4 * random.random()) + 6000 * pulse(f, IGN, 0.8, 2.5); lt.keyframe_insert("energy", frame=f)
# launch: flash + ground shockwave ring + dust
fl = flash_fx("SdFlash", IGN, Vector((0, Y0 - 3.5, 9.5)), (1.0, 0.85, 0.55, 1), 4.0, 16, 6)
M_RING = emit_mat("FX_SdRing", (1.0, 0.8, 0.5, 1), 4.0)
ring_fx("SdShock", IGN, 9, Vector((0, Y0 - 1.0, 0.15)), 2.0, 19.0, M_RING, 0.18, 'Z', 0.9)
for k in range(22):
    a = 2 * math.pi * k / 22
    puff(f"SdDust{k}", IGN + random.randint(0, 2), Vector((math.cos(a) * 2.2, Y0 - 1.0 + math.sin(a) * 2.2, 0.6)), (0.8, 0.74, 0.62), 0.9,
         random.uniform(2.8, 3.8), 32, Vector((math.cos(a) * random.uniform(6, 9), math.sin(a) * random.uniform(6, 9) - 3, random.uniform(0.5, 1.8))), 0.8)
# exhaust smoke + speed lines during the dash
for f in range(IGN + 1, CUT, 2):
    scn.frame_set(f)
    for i, (pod, noz) in enumerate(sd["nozzles"]):
        wp = world_of(noz, pod, f)
        g = random.uniform(0.55, 0.7)
        puff(f"SdExh{i}_{f}", f, wp + Vector((0, -3.0, 0)), (g, g, g), 0.6, random.uniform(2.0, 2.8), 26,
             Vector((random.uniform(-.6, .6), random.uniform(-1.5, 0), random.uniform(0.6, 1.6))), 0.5)
speed_lines("SdLine", IGN + 1, CUT, lambda f: Vector((xs[f], ys[f], 0)), n=3, spread=(3.0, 7), zr=(3, 15))
# skid dust + fin steam + coil cool-down sparks
for f in range(CUT, STOP + 4):
    for s in (-1, 1):
        puff(f"SdSkid{f}_{s}", f, Vector((xs[f] + s * 1.7, ys[f] + 1.0, 0.4)), (0.8, 0.74, 0.62), 0.6, random.uniform(1.8, 2.4), 26,
             Vector((s * random.uniform(0.5, 2.0), random.uniform(1, 3), random.uniform(0.4, 1.2))), 0.7)
for k in range(16):
    f = STOP + k * 2
    for i, (pod, noz) in enumerate(sd["nozzles"]):
        s = 1 if i == 0 else -1
        wp = world_of(Vector((s * 3.6, -1.0, 1.55)), pod, f)
        puff(f"SdSteam{i}_{k}", f, wp, (0.95, 0.95, 0.97), 0.3, random.uniform(1.0, 1.5), 24,
             Vector((s * random.uniform(0.6, 1.4), random.uniform(-0.4, 0.4), random.uniform(1.4, 2.4))), 0.55)
scn.frame_set(1)

cam1 = mk_cam("Cam1_Pods", 35, "SD_BodyR", 4.0)
cam_path(cam1, [(1, (9.0, Y0 - 10, 12.0), (2.6, Y0 - 1.5, 9.4)), (IGN - 1, (8.0, Y0 - 8.5, 11.0), (2.6, Y0 - 1.2, 9.0))], (1, IGN - 1))
cam2 = mk_cam("Cam2_Dash", 26)
cam_path(cam2, [(IGN, (24, -9, 10), (0, 2.5, 8)), (CUT + 2, (22, -6, 9), (0, 3, 8))], (IGN, CUT + 2),
         follow=lambda f: Vector((xs[max(F0, f - 2)], ys[max(F0, f - 2)], 0)),
         shake_fn=lambda f: 0.06 * boost(f) + 0.3 * pulse(f, IGN, 1, 3))
XE, YE = xs[F1], ys[F1]
cam3 = mk_cam("Cam3_Stop", 32, "SD_BodyL", 5.6)
cam_path(cam3, [(CUT + 3, (XE - 12, YE - 9, 12), (XE, YE - 1.5, 9)), (F1, (XE - 10, YE - 8, 11), (XE, YE - 1.2, 9))], (CUT + 3, F1))
cuts([(1, cam1), (IGN, cam2), (CUT + 3, cam3)])
SCENE = {"name": "servo", "end": (round(XE, 1), round(YE, 1))}
