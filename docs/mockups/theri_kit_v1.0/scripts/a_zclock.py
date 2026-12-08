# Scene: OVERCLOCK JOINTS (Piston Legs, passive) - the Therizino runs: the thigh rams pump, the knee gears spin, steam puffs
# from the haunch canisters every stride and sparks fly off the gears. Run 40% faster, cut taps 30% faster, one extra jump
# charge, and slows don't work on it (full power).
import bpy, math, random
from mathutils import Vector
random.seed(61)
F0, F1 = 1, 140
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); zc = KIT["zclock"]
show_only("zclock")
PER = 10.0
Y0, SPD = -46.0, 0.78
JUMP0, JUMP1 = 104, 124
def root_y(f): return Y0 + SPD * (f - 1)
def root_z(f): return ZZ + 9.0 * math.sin(math.pi * min(1.0, max(0.0, (f - JUMP0) / (JUMP1 - JUMP0))))
bake(proot, "location", 1, root_y, F0, F1)
bake(proot, "location", 2, root_z, F0, F1)
SLOW_HIT = 80
rroot.location = (-28.0, 44.0, RZ0); rroot.rotation_euler.z = rad(-110)
r_idle(F0, F1, head=lambda f: 14 * pulse(f, SLOW_HIT - 12, 2, 4))
tuck = lambda f: env(f, JUMP0, JUMP1, 4)
p_idle(F0, F1, lean=lambda f: 12 - 6 * tuck(f), neck=lambda f: -10, head=lambda f: 6)
z_walk(F0, F1, run=lambda f: 1.0 - 0.9 * tuck(f), per=PER, crouch=lambda f: 0.6 * tuck(f), arms=lambda f: 10, arm_swing=1.6)
for g, s in zc["gears"]:
    bake(g, "rotation_euler", 0, lambda f: rad(-28 * f), F0, F1)
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.0); skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0); skey("p_flash", f, 0.0); skey("p_stun", f, 0.0)
    mkey(zc["glow"], f, 3.0 + 1.5 * math.sin(f * 2 * math.pi / (PER / 2)) + 10 * pulse(f, SLOW_HIT, 1, 4) + 8 * pulse(f, JUMP0, 1, 4))
# steam: alternating haunch vents every half stride; sparks off the knee gears
vents = zc["vents"]
for k, f in enumerate(range(4, F1 - 4, int(PER / 2))):
    if JUMP0 - 2 < f < JUMP1: continue
    vp, leg = vents[k % 2]
    p = world_of(vp, leg, f)
    puff(f"ZC_Steam{k}", f, p, (0.95, 0.95, 0.97), 0.5, 2.6, 14, Vector((random.uniform(-0.5, 0.5) + (2 if k % 2 == 0 else -2), -3.5, 2.2)), 0.7)
    g, s = zc["gears"][k % 2]
    gp = world_of(Vector((s * 2.55, 1.69, -5.23)), PS["Shin" + ("L" if s > 0 else "R")], f)
    for j in range(3):
        spark(f"ZC_Sp{k}_{j}", f, gp, Vector((s * random.uniform(1, 5), random.uniform(-9, -3), random.uniform(1, 6))), 8, (1.0, 0.82, 0.3, 1), 12, 0.07)
speed_lines("ZC_Speed", 6, JUMP0, lambda f: Vector((0, root_y(f), 12)), 2, (4, 7), (4, 18))
# a slow shot from the raptor: ignored, a toothed yellow ring bursts from the chest
M_ICE = emit_mat("FX_IceDart", (0.55, 0.85, 1.0, 1), 5.0, False)
src = Vector((-28.0, 39.0, RZ0 + 3.0))
ice = fxobj("ZC_Ice", ico_mesh("ZCIceM", 0.5, 1), M_ICE)
key_scale(ice, 1, 0); key_scale(ice, SLOW_HIT - 12, 0)
for f in range(SLOW_HIT - 11, SLOW_HIT + 1):
    tgt = Vector((0, root_y(f) + 5, ZZ + 4)); u = (f - SLOW_HIT + 11) / 11
    ice.location = src.lerp(tgt, u); ice.keyframe_insert("location", frame=f); key_scale(ice, f, 1.0)
key_scale(ice, SLOW_HIT + 1, 0)
M_Y = emit_mat("FX_ClockRing", (1.0, 0.82, 0.3, 1), 5.0)
for k in range(2):
    rr = fxobj(f"ZC_Burst{k}", torus_mesh(f"ZCBurstM{k}", 1.0, 0.08, 'Y', 32, 6), M_Y)
    key_scale(rr, 1, 0); key_scale(rr, SLOW_HIT + 2 * k - 1, 0)
    for j in range(13):
        f = SLOW_HIT + 2 * k + j
        rr.location = Vector((0, root_y(f) + 6, ZZ + 4)); rr.keyframe_insert("location", frame=f)
        key_scale(rr, f, 1.0 + 0.6 * j); key_color(rr, f, (1, 1, 1, 1 - j / 13))
    key_scale(rr, SLOW_HIT + 2 * k + 13, 0)
flash_fx("ZC_IceHit", SLOW_HIT, Vector((0, root_y(SLOW_HIT) + 5, ZZ + 4)), (1.0, 0.85, 0.4, 1), 2.5, 14, 5)
# the extra jump: a steam ring on the ground + puffs
gp = Vector((0, root_y(JUMP0), 0.15))
ring_fx("ZC_JumpRing", JUMP0, 14, gp, 1.0, 9.0, emit_mat("FX_SteamRing", (0.95, 0.95, 1.0, 1), 2.0), 0.3)
for k in range(6):
    a = 2 * math.pi * k / 6
    puff(f"ZC_JPuff{k}", JUMP0 + 1, gp + Vector((math.cos(a) * 2, math.sin(a) * 2, 0.4)), (0.95, 0.95, 0.97), 0.8, 3.4, 22, Vector((math.cos(a) * 3, math.sin(a) * 3, 1.4)), 0.7)
cam1 = mk_cam("Cam1_Run", 26)
cam_path(cam1, [(1, (34, -8, 14), (0, 6, 9)), (F1, (36, -2, 15), (0, 8, 9))], (1, F1), follow=lambda f: Vector((0, root_y(f), 0.75 * (root_z(f) - ZZ))))
text_tag("ZC_Run", "+40% RUN", 34, Vector((0, root_y(34) + 26, 19)), cam1, "ffd34d", 44, 1.6)
text_tag("ZC_Cut", "CUTS 30% FASTER", 58, Vector((0, root_y(58) + 26, 19)), cam1, "ffffff", 26, 1.3)
text_tag("ZC_Slow", "SLOW IGNORED", SLOW_HIT + 2, Vector((0, root_y(SLOW_HIT) + 16, 20)), cam1, "ffd34d", 26, 1.4)
text_tag("ZC_Jump", "EXTRA JUMP", JUMP0 + 2, Vector((0, root_y(JUMP0) + 18, 24)), cam1, "ffffff", 32, 1.4)
cuts([(1, cam1)])
SCENE = {"name": "zclock"}
