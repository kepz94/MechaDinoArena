# Scene: ANTIDOTE BLAST - option C: DEFIB PADDLES (Dilo Parts Rework v1.0, MDA-639).
# The Dilo is stunned, its squadmate (a Pachy) is poisoned, a raptor closes in. Press (works while stunned): the paddles
# flip out of the gauntlets, the arms haul wide, an arc climbs the Jacob's-ladder horns on the back and crackles between
# the paddles (wind-up 0.62 s = 15 frames). The jolt: CLAP - the paddles slam together in front of the chest. An antidote
# discharge: the field races out to 25 studs and an arc jumps to every squadmate in it (heal 20 + all debuffs cleared),
# while the white shock ring throws the raptor 16 studs and dazes it 0.5 s.
import bpy, math, random
from mathutils import Vector, Matrix
random.seed(933)
exec(open(D + "rw_blast_parts.py").read(), globals())
F0, F1 = 1, 132
scn.frame_start, scn.frame_end = F0, F1
KIT, AROOT, AS, AZ = stage(F1)
P = build_blast_C(); rest_of_mine()
PRESS = 20; JOLT = PRESS + 15                 # wind-up 0.62 s; the paddles meet ON the jolt
F_ALLY = JOLT + 2                             # the arc reaches the squadmate
F_HIT = JOLT + 2                              # the shock ring reaches the raptor
torso = PS["Torso"]
DEPLOY = -150.0

# ---------------- solve the clap: arm yaw so the two contact plates meet at the centre line ----------------
CLAP_P, CLAP_R = 48.0, 6.0
def plate_x(yaw):
    pv, wr, plate = P["paddles"]["L"]
    PS["ArmL"].rotation_euler = (rad(CLAP_P), rad(CLAP_R), rad(yaw))
    pv.rotation_euler = (rad(DEPLOY), 0, 0)
    bpy.context.view_layer.update()
    return (pv.matrix_world @ (PARENT_REST[pv.name].inverted() @ (PROOT_REST @ plate))).x
lo, hi = 0.0, 80.0
for _ in range(24):
    mid = (lo + hi) / 2
    if plate_x(mid) > 0.16: lo = mid
    else: hi = mid
CLAP_Y = (lo + hi) / 2
PS["ArmL"].rotation_euler = (0, 0, 0)
for sd in ("L", "R"): P["paddles"][sd][0].rotation_euler = (0, 0, 0)
bpy.context.view_layer.update()

# ---------------- body ----------------
stun = lambda f: 1.0 - sstep(PRESS, PRESS + 4, f)
spread = lambda f: sstep(PRESS + 2, JOLT - 3, f) * (1 - sstep(JOLT - 3, JOLT - 1, f))
clap = lambda f: sstep(JOLT - 3, JOLT, f) * (1 - sstep(JOLT + 6, JOLT + 22, f))
hit = lambda f: pulse(f, JOLT, 1, 6)
shud = lambda f: 2.6 * env(f, JOLT, JOLT + 9, 1) + 0.5 * env(f, PRESS + 4, JOLT - 1, 4)
def arms(f, s):
    sg = 1 if s == "L" else -1
    ps = 30 * spread(f) + CLAP_P * clap(f) + 5 * stun(f) * math.sin(f * 0.4)
    rl = -sg * 28 * spread(f) + sg * CLAP_R * clap(f)
    yw = -sg * 32 * spread(f) + sg * CLAP_Y * clap(f) - sg * 3 * pulse(f, JOLT, 1, 3)
    return (ps, rl, yw)
def tail(f, k):
    lag = k * 1.1
    return (6 * spread(f - lag) - 10 * pulse(f, JOLT + lag, 1, 5) + 7 * pulse(f, JOLT + 6 + lag, 2, 7),
            4 * math.sin(f * 0.5 - k * 0.6) * stun(f))
dilo_body(F0, F1,
          lean=lambda f: 4 * stun(f) * math.sin(f * 0.3) + 10 * spread(f) - 14 * clap(f) * (1 - sstep(JOLT + 4, JOLT + 20, f)) + 6 * pulse(f, JOLT + 8, 3, 7),
          roll=lambda f: 4 * stun(f) * math.sin(f * 0.23),
          neck=lambda f: -6 * stun(f) + 12 * spread(f) - 10 * clap(f) + 5 * stun(f) * math.sin(f * 0.37),
          head=lambda f: 7 * stun(f) * math.sin(f * 0.5) + 14 * spread(f - 1) - 18 * pulse(f, JOLT + 1, 1, 5) + 14 * pulse(f, JOLT + 4, 2, 9),
          head_roll=lambda f: 9 * stun(f) * math.sin(f * 0.29),
          jaw=lambda f: -8 * stun(f) - 32 * env(f, JOLT, JOLT + 18, 2) + 4 * spread(f),
          tail=tail, arms=arms, shudder=shud,
          crouch=lambda f: 0.22 * stun(f) + 0.35 * spread(f) + 0.55 * hit(f) + 0.1 * pulse(f, JOLT + 10, 3, 6))

# ---------------- the part's rig ----------------
for sd in ("L", "R"):
    pv = P["paddles"][sd][0]
    local_rot(pv, 'X', lambda f: DEPLOY * (back_ease(PRESS, PRESS + 4, f, 1.4) * (1 - sstep(JOLT + 44, JOLT + 52, f))), F0, F1)
for f in range(F0, F1 + 1):
    mkey(P["glow"], f, 2.5 + 10 * sstep(PRESS, JOLT, f) * (0.7 + 0.3 * math.sin(f * 2.3)) + 26 * pulse(f, JOLT, 1, 6)
         - 8 * sstep(JOLT + 4, JOLT + 24, f) * sstep(PRESS, JOLT, f))

# ---------------- VFX ----------------
def plate_w(sd, f):
    pv, wr, plate = P["paddles"][sd]
    return wpt(pv, plate, f)
CON = (plate_w("L", JOLT) + plate_w("R", JOLT)) / 2
HORN = P["horns"]                             # [(a, b) L, (a, b) R] model space on the torso
# wind-up: the arc climbs the horns (Jacob's ladder); arcs crackle on the paddles, then between them
def ladder(f):
    u = sstep(PRESS + 1, JOLT - 1, f)
    if f < PRESS + 1 or f > JOLT: return (None, None)
    (aL, bL), (aR, bR) = HORN
    return (wpt(torso, aL.lerp(bL, u), f), wpt(torso, aR.lerp(bR, u), f))
arcs("DBC_Lad", PRESS + 1, JOLT, ladder, MINT_W, 0.06, 7, 0.28)
arcs("DBC_Lad2", PRESS + 6, JOLT, ladder, MINT, 0.035, 7, 0.45)
def span(f):
    if f < PRESS + 5 or f > JOLT - 1: return (None, None)
    return (plate_w("L", f), plate_w("R", f))
arcs("DBC_Span", PRESS + 5, JOLT - 1, span, MINT_W, 0.05, 9, 0.5)
arcs("DBC_Span2", PRESS + 8, JOLT - 1, span, MINT, 0.03, 9, 0.8)
for sd in ("L", "R"):
    for k in range(5):
        f = PRESS + 1 + k
        spark(f"DBC_Dep{sd}{k}", f, plate_w(sd, f), Vector((random.uniform(-3, 3), random.uniform(0, 4), random.uniform(1, 5))), 7, MINT, 10, 0.05)
for k in range(3):
    pos = lambda f: wpt(torso, HORN[0][1].lerp(HORN[1][1], 0.5), f)
    ring_fx(f"DBC_Chg{k}", PRESS + 4 + 4 * k, 5, pos(PRESS + 4 + 4 * k), 2.4, 0.6, emit_mat("FX_ChgC", MINT, 5.0), 0.04, axis='Y', a0=0.7)
telegraph("DBC_Tele", PRESS + 2, JOLT)
point_light("DBC_Lt", CON, MINT[:3], [(1, 0), (PRESS + 4, 0), (JOLT - 1, 500), (JOLT, 5000), (JOLT + 5, 600), (JOLT + 26, 0)])
# the jolt: the discharge
flash_fx("DBC_Flash", JOLT, CON, MINT_W, 3.6, 16, 5)
flash_fx("DBC_Flash2", JOLT, CON, SHOCK, 1.6, 30, 3)
rnd = random.Random(77)
def burst(f):
    a = rnd.uniform(0, 6.28); el = rnd.uniform(-0.6, 0.9); r = rnd.uniform(4, 8)
    return (CON, CON + Vector((math.cos(a) * math.cos(el) * r, math.sin(a) * math.cos(el) * r, math.sin(el) * r)))
for k in range(7):
    arcs(f"DBC_Bur{k}", JOLT, JOLT + 3, burst, MINT_W if k % 2 else SHOCK, 0.06, 8, 0.6)
def ground(f):
    a = rnd.uniform(0, 6.28); r = rnd.uniform(4, 9)
    return (CON, Vector((math.sin(a) * r, math.cos(a) * r + 1, 0.1)))
for k in range(5):
    arcs(f"DBC_Gnd{k}", JOLT, JOLT + 4, ground, MINT, 0.05, 10, 0.7)
# the arc that heals: jumps from the paddles to the squadmate's chest
scn.frame_set(F_ALLY); bpy.context.view_layer.update()
ACH = AS["Torso"].matrix_world.translation + Vector((0, 0, 1.0))
arcs("DBC_Chain", F_ALLY - 1, F_ALLY + 7, lambda f: (CON, ACH), MINT_W, 0.17, 16, 1.3)
arcs("DBC_Chain2", F_ALLY, F_ALLY + 6, lambda f: (CON, ACH), MINT, 0.09, 16, 1.9)
flash_fx("DBC_AllyFl", F_ALLY, ACH, MINT_W, 2.4, 12, 5)
for k in range(8):
    spark(f"DBC_AlSp{k}", F_ALLY, ACH, Vector((random.uniform(-6, 6), random.uniform(-6, 6), random.uniform(2, 9))), 10, MINT, 10, 0.06)
# the enemy gets a white arc + the shock ring
RCH = Vector((7.5, 11.3, RZ0 + 1.0))
arcs("DBC_Zap", F_HIT - 1, F_HIT + 2, lambda f: (CON, RCH), SHOCK, 0.07, 12, 1.0)
dome = fxobj("DBC_Dome", ico_mesh("DBCDomeM", 1.0, 3), emit_mat("FX_DomeC", MINT, 2.5, fresnel=True))
dome.location = Vector((0, 1.0, 0.0)); key_scale(dome, 1, 0); key_scale(dome, JOLT - 1, 0)
for j in range(0, 15):
    t = j / 14.0; r = 3 + 22 * (1 - (1 - t) ** 2.4)
    dome.scale = (r, r, r * 0.55); dome.keyframe_insert("scale", frame=JOLT + j); key_color(dome, JOLT + j, (1, 1, 1, 0.55 * (1 - t) ** 1.3))
key_scale(dome, JOLT + 15, 0)
heal_ring("DBC_HealRing", JOLT, 14)
shock_wall("DBC_Wall", JOLT, 6, Vector((0, 1.0, 0)), 2.0, 14.0, 2.8, 1.4, SHOCK, 6.0, 0.9)
ring_fx("DBC_ShockRing", JOLT, 6, Vector((0, 1.0, 0.25)), 2.0, 14.5, emit_mat("FX_ShockRingC", SHOCK, 6.0), 0.12)
dust_ring("DBC_Dust", JOLT, 6, Vector((0, 1.0, 0)), 3.0, 14.0, 18, 1.0, 3.2, DUST, 0.65, 20, 1.4)
for k in range(14):
    spark(f"DBC_Sp{k}", JOLT, CON, Vector((random.uniform(-9, 9), random.uniform(-6, 10), random.uniform(2, 12))), 12, MINT_W if k % 2 else MINT, 12, 0.06)
# after: residual crackle on the horns, smoke off the paddles
def resid(f):
    if (f // 3) % 4 != 0: return (None, None)
    (aL, bL), (aR, bR) = HORN
    return (wpt(torso, bL, f), wpt(torso, bR, f))
arcs("DBC_Res", JOLT + 4, JOLT + 40, resid, MINT, 0.035, 7, 0.4)
for sd in ("L", "R"):
    for k in range(4):
        f = JOLT + 3 + k * 5
        puff(f"DBC_Smk{sd}{k}", f, plate_w(sd, f), (0.8, 0.85, 0.85), 0.25, 1.3, 16, Vector((0, 0, 2.2)), 0.45)

# ---------------- cameras + the result on the dinos ----------------
cam1 = mk_cam("Cam1_Paddles", 27)
cam_path(cam1, [(1, (-21.0, 5.0, 12.5), (0, 3.2, ZZ + 3.6)), (JOLT + 2, (-19.0, 4.6, 12.0), (0, 3.2, ZZ + 3.4))], (1, JOLT + 2),
         shake_fn=lambda f: 0.2 * pulse(f, JOLT, 1, 3))
cam2 = mk_cam("Cam2_Wide", 18)
cam_path(cam2, [(JOLT + 3, (-35.0, 19.0, 23.0), (-3.0, 1.0, 6.0)), (F1, (-36.5, 23.0, 24.0), (-2.0, 2.0, 6.0))], (JOLT + 3, F1),
         shake_fn=lambda f: 0.3 * pulse(f, JOLT + 3, 1, 4))
ally_marker(AROOT, F0, F1, cam2)
results(JOLT, F_ALLY, F_HIT, cam1, cam2, AS, AROOT, F1, tag_d=(-1.5, -2.5, ZZ + 7.6))
text_tag("DBC_THeal", "TEAM HEAL + CLEANSE  25 STUDS", JOLT + 16, Vector((-8, -6, 15)), cam2, "5cffbe", 46, 1.3)
cuts([(1, cam1), (JOLT + 3, cam2)])
tags_front()                                 # MDA-648
SCENE = {"name": "rw_blast_C"}
