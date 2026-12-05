# Scene: MECHA LEGS - crouch (pistons compress), piston leap (heel vents fire, dust ring, speed lines),
# mid-air double jump (bigger burst + shock ring), landing (pistons squash, knee steam).
import bpy, math, random
from mathutils import Matrix, Vector
random.seed(52)
F0, F1 = 1, 150
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all()
lg = KIT["legs"]
PUSH, DJ, LAND = 28, 48, 70
rroot.location = (14.0, 62.0, RZ0); rroot.rotation_euler.z = rad(200)
def Z(f):
    if f < PUSH: return PZ0 - 1.3 * env(f, 16, PUSH + 1, 8)
    if f < DJ:
        t = (f - PUSH) / (DJ - PUSH); return PZ0 + 23.17 * t - 19.17 * t * t
    if f < LAND:
        t = (f - DJ) / (LAND - DJ); return PZ0 + 4 + 27.5 * t - 31.5 * t * t
    return PZ0 - 1.5 * pulse(f, LAND, 2, 7)
def Y(f):
    if f < PUSH: return 0.0
    if f < DJ: return 12.0 * (f - PUSH) / (DJ - PUSH)
    if f < LAND: return 12.0 + 14.0 * (f - DJ) / (LAND - DJ)
    return 26.0 + 1.2 * sstep(LAND, LAND + 6, f)
bake(proot, "location", 1, Y, F0, F1)
bake(proot, "location", 2, Z, F0, F1)
def crouch(f):
    c = env(f, 16, PUSH + 1, 8)
    c += 0.45 * env(f, PUSH + 4, DJ - 2, 4) + 0.6 * env(f, DJ + 3, LAND - 4, 4)
    c += 0.9 * pulse(f, LAND, 2, 9)
    return min(1.0, c)
p_legs(F0, F1, crouch=crouch)
p_idle(F0, F1, lean=lambda f: -10 * env(f, PUSH, DJ, 3) - 14 * env(f, DJ, LAND - 6, 3) + 6 * pulse(f, LAND, 2, 8) + 5 * env(f, 16, PUSH, 6),
       neck=lambda f: 8 * env(f, PUSH, LAND - 4, 4) - 8 * pulse(f, LAND, 2, 8), head=lambda f: -6 * env(f, 16, PUSH, 6))
bake(PS["ArmL"], "rotation_euler", 0, lambda f: rad(-25 * env(f, PUSH, LAND, 4)), F0, F1)
bake(PS["ArmR"], "rotation_euler", 0, lambda f: rad(-25 * env(f, PUSH, LAND, 4)), F0, F1)
r_idle(F0, F1)

# pistons: compress in the crouch, punch out at the push / double jump, squash on landing
def stroke(f):
    return (-0.42 * env(f, 16, PUSH + 1, 8) + 0.38 * pulse(f, PUSH, 1, 5) + 0.38 * pulse(f, DJ, 1, 5)
            - 0.45 * pulse(f, LAND, 1, 8) - 0.2 * env(f, DJ + 6, LAND - 3, 4))
for rod, up in lg["rods"]:
    l0 = rod.location.copy()
    for f in range(F0, F1 + 1):
        rod.location = l0 + up * stroke(f); rod.keyframe_insert("location", frame=f)
for f in range(F0, F1 + 1):
    mkey(lg["vent_mat"], f, 1.0 + 3 * env(f, 16, PUSH, 6) + 14 * pulse(f, PUSH, 1, 5) + 18 * pulse(f, DJ, 1, 5) + 2 * pulse(f, LAND, 1, 8))

# heel fire bursts (core + outer flame) that ride the feet
M_CORE = flame_mat("FX_LegCore", 1.8, 16.0, (1, 1, 0.92, 1), (1.0, 0.55, 0.12, 1), (1.0, 0.9, 0.55, 1))
M_OUT = flame_mat("FX_LegOuter", 3.6, 7.0, (1, 0.8, 0.45, 1), (1.0, 0.15, 0.02, 1), (1.0, 0.45, 0.1, 1))
def burst(tag, f0, size):
    for i, (foot, loc, d) in enumerate(lg["nozzles"]):
        core = fxobj(f"{tag}Core{i}", cone_mesh(f"{tag}CoreM{i}", 0.32 * size, 1.8 * size), M_CORE)
        outer = fxobj(f"{tag}Out{i}", cone_mesh(f"{tag}OutM{i}", 0.6 * size, 3.6 * size), M_OUT)
        for ob in (core, outer):
            ob.rotation_mode = 'QUATERNION'
            key_scale(ob, 1, 0); key_scale(ob, f0 - 1, 0)
        for k in range(0, 10):
            f = f0 + k
            p = world_of(loc, foot, f)
            dw = (foot.matrix_world.to_3x3() @ PARENT_REST[foot.name].to_3x3().inverted() @ d).normalized()
            q = (-dw).to_track_quat('Y', 'Z')
            a = (1 - k / 10) ** 1.4
            for ob, fl in ((core, 0.9 + 0.2 * random.random()), (outer, 0.8 + 0.4 * random.random())):
                ob.location = p; ob.keyframe_insert("location", frame=f)
                ob.rotation_quaternion = q; ob.keyframe_insert("rotation_quaternion", frame=f)
                s = (1.25 if k < 2 else 1.0) * a
                ob.scale = (s, s * fl, s); ob.keyframe_insert("scale", frame=f)
                key_color(ob, f, (1, 1, 1, 0.95 * a))
        key_scale(core, f0 + 10, 0); key_scale(outer, f0 + 10, 0)
        lt = point_light(f"{tag}Light{i}", world_of(loc, foot, f0), (1.0, 0.55, 0.2), [(f0 - 1, 0), (f0, 3500 * size), (f0 + 8, 0)])
burst("LegB1_", PUSH, 1.0)
burst("LegB2_", DJ, 1.6)
# push: dust ring on the ground + flash; double jump: white shock ring under the feet
M_WHITE = emit_mat("FX_LegRing", (1.0, 1.0, 1.0, 1), 3.0)
for k in range(18):
    a = 2 * math.pi * k / 18
    puff(f"LegDust{k}", PUSH + random.randint(0, 2), Vector((math.cos(a) * 2.0, -0.5 + math.sin(a) * 2.0, 0.5)), (0.8, 0.74, 0.62), 0.8,
         random.uniform(2.6, 3.4), 30, Vector((math.cos(a) * random.uniform(5, 8), math.sin(a) * random.uniform(5, 8) - 2, random.uniform(0.5, 1.6))), 0.8)
ring_fx("LegGround", PUSH, 12, Vector((0, -0.5, 0.12)), 1.0, 8.0, M_WHITE, 0.1, 'Z', 0.7)
scn.frame_set(DJ)
feet_z = Z(DJ) - 7.9
ring_fx("LegDJRing", DJ, 10, Vector((0, Y(DJ) - 0.6, feet_z)), 1.0, 7.5, M_WHITE, 0.14, 'Z', 0.9)
ring_fx("LegDJRing2", DJ + 2, 10, Vector((0, Y(DJ) - 0.6, feet_z - 0.5)), 0.8, 5.0, M_WHITE, 0.08, 'Z', 0.6)
for k in range(12):
    a = 2 * math.pi * k / 12
    puff(f"LegDJPuff{k}", DJ + random.randint(0, 2), Vector((math.cos(a) * 1.4, Y(DJ) - 0.6 + math.sin(a) * 1.4, feet_z)), (0.95, 0.95, 0.97), 0.5,
         random.uniform(1.6, 2.2), 22, Vector((math.cos(a) * 3, math.sin(a) * 3, -random.uniform(2, 4))), 0.6)
# speed lines streaming down past the body on both launches
speed_lines("LegLine", PUSH + 1, PUSH + 9, lambda f: Vector((0, Y(f), Z(f) - 8)), n=3, spread=(2.2, 5), zr=(2, 16), dir_axis='Z')
speed_lines("LegLineDJ", DJ + 1, DJ + 9, lambda f: Vector((0, Y(f), Z(f) - 8)), n=4, spread=(2.2, 5), zr=(2, 16), dir_axis='Z')
# landing: knee steam + small dust
for k in range(10):
    f = LAND + k
    for s in (-1, 1):
        puff(f"LegSteam{k}_{s}", f, Vector((s * 1.9, Y(f) - 0.3, 4.6)), (0.95, 0.95, 0.97), 0.3, random.uniform(0.9, 1.3), 22,
             Vector((s * random.uniform(0.3, 1.0), random.uniform(-0.8, 0.2), random.uniform(1.4, 2.4))), 0.5)
for k in range(10):
    a = 2 * math.pi * k / 10
    puff(f"LegLandDust{k}", LAND + random.randint(0, 2), Vector((math.cos(a) * 2.2, 26 + math.sin(a) * 1.6, 0.4)), (0.8, 0.74, 0.62), 0.6,
         random.uniform(1.8, 2.4), 24, Vector((math.cos(a) * 3, math.sin(a) * 2, random.uniform(0.3, 1.0))), 0.6)

cam1 = mk_cam("Cam1_Legs", 35, "ML_PlateL", 4.0)
cam_path(cam1, [(1, (9.5, 7.0, 3.2), (1.6, -0.4, 3.2)), (PUSH - 1, (8.5, 6.0, 2.6), (1.6, -0.4, 2.6))], (1, PUSH - 1))
cam2 = mk_cam("Cam2_Leap", 28)
cam_path(cam2, [(PUSH, (30, -6, 8), (0, 4, 10)), (LAND - 1, (30, 16, 14), (0, 20, 12))], (PUSH, LAND - 1),
         shake_fn=lambda f: 0.12 * pulse(f, PUSH, 1, 3) + 0.15 * pulse(f, DJ, 1, 3))
cam3 = mk_cam("Cam3_Land", 32, "ML_PlateR", 5.6)
cam_path(cam3, [(LAND, (-12, 38, 5), (0, 26, 5)), (F1, (-10, 36, 6), (0, 26.5, 6))], (LAND, F1), shake_fn=lambda f: 0.25 * pulse(f, LAND, 1, 4))
cuts([(1, cam1), (PUSH, cam2), (LAND, cam3)])
SCENE = {"name": "legs"}
