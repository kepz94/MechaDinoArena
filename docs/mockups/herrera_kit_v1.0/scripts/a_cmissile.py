# Scene: CRUISE MISSILE - the back cradle swings up, the missile launches; you fly it yourself (the Herrera stands still)
# down onto the map: 40 damage to every enemy in a 45-stud blast, 0 to your team.
import bpy, math, random
from mathutils import Vector, Matrix
random.seed(101)
F0, F1 = 1, 150
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); cm = KIT["cmissile"]
show_only("cmissile")
TILT0, TILT1, LAUNCH, APEX, DIVE, BOOM = 8, 22, 28, 50, 64, 96
TGT = Vector((6.0, 64.0, 0.0))
rroot.location = (TGT.x + 2.0, TGT.y + 1.0, RZ0); rroot.rotation_euler.z = rad(160)
cr = cm["cradle"]; x0 = cr.rotation_euler.x
bake(cr, "rotation_euler", 0, lambda f: x0 + rad(58) * (back_ease(TILT0, TILT1, f, 1.1) - sstep(BOOM + 10, BOOM + 26, f)), F0, F1)
for f in range(F0, F1 + 1):
    mkey(cm["nav"], f, 3.0 + 8 * (math.sin(f * 0.9) > 0.3) * env(f, TILT0, LAUNCH + 4, 1))
    mkey(cm["thrust"], f, 4.0 + 12 * env(f, LAUNCH - 6, LAUNCH + 1, 2))
    skey("r_glow", f, 0.8 * pulse(f, BOOM, 1, 6)); skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0)
scn["r_glowcol"] = (1.0, 0.5, 0.15)
p_idle(F0, F1, lean=lambda f: 3 * env(f, TILT0, LAUNCH + 6, 4) - 4 * pulse(f, LAUNCH, 1, 4), head=lambda f: 12 * env(f, LAUNCH, BOOM, 8))
h_run(F0, F1, crouch=lambda f: 0.25 * env(f, TILT0, BOOM + 10, 6))
r_idle(F0, F1)
def RP(f):
    if f < BOOM: return Vector((TGT.x + 2.0, TGT.y + 1.0, RZ0))
    t = min(1.0, (f - BOOM) / 18); p = Vector((TGT.x + 2.0, TGT.y + 1.0, RZ0)).lerp(Vector((TGT.x + 10, TGT.y + 12, RZ0)), 1 - (1 - t) ** 2); p.z += 7 * math.sin(math.pi * t); return p
bake(rroot, "location", None, RP, F0, F1)
# the flying missile: a free copy leaves the cradle at LAUNCH (the cradle one hides, reloads after the blast)
scn.frame_set(LAUNCH)
bpy.context.view_layer.update()
fly = dup_tree(cm["missile"], "CM_Fly")
start = fly.matrix_world.translation.copy()
hide_tree(cm["missile"], LAUNCH, BOOM + 30)
APX = start + Vector((0, 14, 34))
def path(f):
    if f <= APEX:
        t = (f - LAUNCH) / (APEX - LAUNCH); return start.lerp(APX, t) + Vector((0, 0, -8 * t * (1 - t)))
    if f <= DIVE:
        t = (f - APEX) / (DIVE - APEX); return APX.lerp(Vector((TGT.x * 0.5, TGT.y - 18, 30)), t) + Vector((0, 0, 4 * math.sin(math.pi * t)))
    t = (f - DIVE) / (BOOM - DIVE); return Vector((TGT.x * 0.5, TGT.y - 18, 30)).lerp(TGT + Vector((0, 0, 0.5)), t ** 1.4)
fly.rotation_mode = 'QUATERNION'
key_scale(fly, 1, 0); key_scale(fly, LAUNCH - 1, 0)
q_rest = fly.matrix_world.to_quaternion()
for f in range(LAUNCH, BOOM + 1):
    p = path(f); p2 = path(min(f + 1, BOOM)) if f < BOOM else p + (p - path(f - 1))
    d = (p2 - p).normalized() if (p2 - p).length > 1e-4 else Vector((0, 0, -1))
    fly.location = p; fly.rotation_quaternion = d.to_track_quat('Y', 'Z'); fly.scale = (1, 1, 1)
    fly.keyframe_insert("location", frame=f); fly.keyframe_insert("rotation_quaternion", frame=f); fly.keyframe_insert("scale", frame=f)
key_scale(fly, BOOM + 1, 0)
# exhaust: flame cone behind + smoke trail puffs
M_FL = flame_mat("FX_MissileFlame", 2.2, 9.0)
fl = fxobj("CM_Flame", cone_mesh("CM_FlameM", 0.28, 2.2), M_FL, fly)
fl.location = (0, -1.25, 0); fl.rotation_euler = (0, 0, 0)
key_scale(fl, 1, 0); key_scale(fl, LAUNCH - 1, 0); key_scale(fl, LAUNCH, 1.0); key_scale(fl, BOOM, 1.2); key_scale(fl, BOOM + 1, 0)
for f in range(LAUNCH, BOOM, 2):
    p = path(f) - (path(f + 1) - path(f)).normalized() * 1.4
    puff(f"CM_Trail{f}", f, p, (0.82, 0.8, 0.78), 0.5, 2.6, 30, Vector((random.uniform(-0.5, 0.5), random.uniform(-0.5, 0.5), 0.8)), 0.6)
flash_fx("CM_Launch", LAUNCH, start, (1.0, 0.6, 0.2, 1), 2.0, 16, 5)
for k in range(8):
    puff(f"CM_LaunchSmoke{k}", LAUNCH, start + Vector((random.uniform(-1, 1), random.uniform(-2, 0), 0)), (0.75, 0.73, 0.7), 0.8, 3.5, 26,
         Vector((random.uniform(-2, 2), random.uniform(-3, 0), random.uniform(0, 2))), 0.6)
# target: the 45-stud blast circle on the ground while you fly it in
M_TG = emit_mat("FX_TargetRing", (1.0, 0.25, 0.15, 1), 5.0)
tg = fxobj("CM_Target", torus_mesh("CM_TargetM", 22.5, 0.25, 'Z', 64, 6), M_TG)
tg.location = TGT + Vector((0, 0, 0.2))
key_scale(tg, 1, 0); key_scale(tg, APEX - 1, 0)
for f in range(APEX, BOOM + 1):
    key_scale(tg, f, (1, 1, 1)); key_color(tg, f, (1, 1, 1, 0.55 + 0.35 * math.sin(f * 0.8)))
key_scale(tg, BOOM + 1, 0)
dot = fxobj("CM_TargetDot", torus_mesh("CM_TargetDotM", 2.0, 0.2, 'Z', 32, 6), M_TG); dot.location = TGT + Vector((0, 0, 0.2))
key_scale(dot, 1, 0); key_scale(dot, APEX - 1, 0); key_scale(dot, APEX, 1); key_scale(dot, BOOM, 1); key_scale(dot, BOOM + 1, 0)
# the blast: fireball, shock ring the size of the circle, dust, debris, damage
M_FIRE = fire_mat()
for k in range(9):
    b = fxobj(f"CM_Fire{k}", ico_mesh("FireM", 1.0, 2), M_FIRE)
    p = TGT + Vector((random.uniform(-4, 4), random.uniform(-4, 4), random.uniform(1, 5)))
    key_scale(b, 1, 0); key_scale(b, BOOM - 1 + k // 3, 0); key_scale(b, BOOM + k // 3, 2.0); key_scale(b, BOOM + 6 + k // 3, random.uniform(5, 8)); key_scale(b, BOOM + 22, 0)
    key_loc(b, BOOM, p); key_loc(b, BOOM + 22, p + Vector((0, 0, 6)))
    key_color(b, BOOM, (1.0, 0.0, 1, 1)); key_color(b, BOOM + 8, (0.7, 0.35, 1, 1)); key_color(b, BOOM + 22, (0.2, 0.7, 1, 0))
M_SH = emit_mat("FX_BlastRing", (1.0, 0.65, 0.3, 1), 6.0)
ring_fx("CM_Shock", BOOM, 14, TGT + Vector((0, 0, 0.5)), 1.0, 22.5, M_SH, 0.35, 'Z', 1.0)
for k in range(22):
    a = random.uniform(0, 2 * math.pi); r = random.uniform(4, 18)
    puff(f"CM_Dust{k}", BOOM + random.randint(0, 6), TGT + Vector((math.cos(a) * r, math.sin(a) * r, 0.5)), (0.62, 0.55, 0.45), 1.5, 6.0, 40,
         Vector((math.cos(a) * 4, math.sin(a) * 4, 3)), 0.7)
for k in range(20):
    spark(f"CM_Debris{k}", BOOM, TGT + Vector((0, 0, 1)), Vector((random.uniform(-14, 14), random.uniform(-14, 14), random.uniform(8, 20))), 18, (1.0, 0.6, 0.25, 1), 10, 0.1)
point_light("CM_BoomLight", TGT + Vector((0, 0, 6)), (1.0, 0.55, 0.2), [(BOOM - 1, 0), (BOOM, 200000), (BOOM + 14, 0)], radius=3.0)
cam1 = mk_cam("Cam1_Cradle", 36)
cam_path(cam1, [(1, (8.5, -5, 13), (0, 1.6, 9.2)), (LAUNCH + 4, (8, -3, 13.5), (0, 2.5, 11))], (1, LAUNCH + 4))
cam2 = mk_cam("Cam2_Chase", 30)
def chase(f):
    return path(min(max(f, LAUNCH), BOOM))
cam_path(cam2, [(LAUNCH + 5, (0, 0, 0), (0, 0, 0)), (BOOM - 1, (0, 0, 0), (0, 0, 0))], (LAUNCH + 5, BOOM - 1))
for f in range(LAUNCH + 5, BOOM):
    p = chase(f); d = (chase(f + 1) - p).normalized() if f < BOOM - 1 else (p - chase(f - 1)).normalized()
    loc = p - d * 9 + Vector((0, 0, 3.5)); cam2.location = loc
    cam2.rotation_euler = (p + d * 6 - loc).to_track_quat('-Z', 'Y').to_euler()
    cam2.keyframe_insert("location", frame=f); cam2.keyframe_insert("rotation_euler", frame=f)
cam3 = mk_cam("Cam3_Blast", 24)
cam_path(cam3, [(BOOM, (TGT.x + 38, TGT.y - 30, 26), (TGT.x, TGT.y, 2)), (124, (TGT.x + 40, TGT.y - 24, 24), (TGT.x, TGT.y, 3))], (BOOM, 124),
         shake_fn=lambda f: 0.5 * pulse(f, BOOM, 1, 5))
number("CM_Num", "40", BOOM + 2, TGT + Vector((3, 2, 12)), cam3, "ffd23c", 3.0, 32, 3.0)
cam4 = mk_cam("Cam4_Home", 34)
cam_path(cam4, [(125, (-9, -6, 12), (0, 1.8, 9)), (F1, (-8.5, -4, 12), (0, 1.8, 9))], (125, F1))
cuts([(1, cam1), (LAUNCH + 5, cam2), (BOOM, cam3), (125, cam4)])
SCENE = {"name": "cmissile"}
