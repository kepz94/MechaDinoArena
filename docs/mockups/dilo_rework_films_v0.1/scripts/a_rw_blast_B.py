# Scene: ANTIDOTE BLAST - option B: THUMPER GREAVES (Dilo Parts Rework v1.0, MDA-639).
# The Dilo is stunned, its squadmate (a Pachy) is poisoned, a raptor closes in. Press (works while stunned): the antidote
# cartridges clunk into both greaves, the rams cock, the Dilo shifts its weight and hauls its right foot up high
# (wind-up 0.62 s = 15 frames). The jolt: STOMP - both rams punch steel stakes into the ground. The ground cracks in mint,
# a white shockwave and a wall of dust throw the raptor 16 studs (dazed 0.5 s), and antidote bursts out of the cracks
# under the Dilo and every squadmate within 25 studs: heal 20 + all debuffs cleared.
import bpy, math, random
from mathutils import Vector
random.seed(832)
exec(open(D + "rw_blast_parts.py").read(), globals())
F0, F1 = 1, 132
scn.frame_start, scn.frame_end = F0, F1
KIT, AROOT, AS, AZ = stage(F1)
P = build_blast_B(); rest_of_mine()
PRESS = 20; JOLT = PRESS + 15                 # wind-up 0.62 s; the foot lands ON the jolt
F_ALLY = JOLT + 7                             # the heal ring reaches the squadmate (24 studs out)
F_HIT = JOLT + 2                              # the shockwave reaches the raptor
torso = PS["Torso"]

# ---------------- body ----------------
stun = lambda f: 1.0 - sstep(PRESS, PRESS + 4, f)
lift = lambda f: sstep(PRESS + 2, JOLT - 4, f) * (1 - sstep(JOLT - 2, JOLT, f))           # right knee up ... SLAM in 2 frames
shift = lambda f: sstep(PRESS, PRESS + 6, f) * (1 - sstep(JOLT, JOLT + 10, f))           # weight onto the left leg
hit = lambda f: pulse(f, JOLT, 1, 6)                                                       # the landing load
def legs(f, s):
    c = 0.22 * stun(f) + 0.25 * sstep(PRESS, JOLT - 4, f) * (1 - sstep(JOLT, JOLT + 14, f)) + 0.75 * hit(f) \
        + 0.12 * pulse(f, JOLT + 10, 3, 6)
    base = (22 * c, -40 * c, 18 * c)
    if s == "R":
        u = lift(f)
        return (base[0] + 82 * u, base[1] - 105 * u, base[2] + 42 * u)
    return base
def tail(f, k):
    lag = k * 1.1
    return (-8 * lift(f - lag) + 14 * pulse(f, JOLT + lag, 1, 4) - 9 * pulse(f, JOLT + 5 + lag, 2, 7),
            -6 * shift(f - lag) + 4 * math.sin(f * 0.5 - k * 0.6) * stun(f))
def arms(f, s):
    sg = 1 if s == "L" else -1
    return (40 * lift(f) - 30 * hit(f) + 5 * stun(f) * math.sin(f * 0.4), -sg * 18 * lift(f), 0.0)
dilo_body(F0, F1,
          lean=lambda f: 4 * stun(f) * math.sin(f * 0.3) + 9 * lift(f) - 16 * hit(f) + 5 * pulse(f, JOLT + 7, 3, 7),
          roll=lambda f: 4 * stun(f) * math.sin(f * 0.23) + 7 * shift(f) - 3 * pulse(f, JOLT, 1, 5),
          neck=lambda f: -6 * stun(f) + 10 * lift(f) - 14 * hit(f) + 8 * pulse(f, JOLT + 5, 2, 7) + 5 * stun(f) * math.sin(f * 0.37),
          head=lambda f: 7 * stun(f) * math.sin(f * 0.5) + 12 * lift(f - 1) - 24 * pulse(f, JOLT + 1, 1, 5) + 10 * pulse(f, JOLT + 6, 2, 8),
          head_roll=lambda f: 9 * stun(f) * math.sin(f * 0.29) - 6 * shift(f),
          jaw=lambda f: -8 * stun(f) - 30 * env(f, JOLT - 1, JOLT + 16, 2) + 6 * lift(f),
          tail=tail, arms=arms, legs=legs,
          plant=lambda f: ("L",) if lift(f) > 0.02 else ("L", "R"))

# ---------------- the part's rig ----------------
for sd in ("L", "R"):
    ram, d, tip = P["rams"][sd]; r0 = ram.location.copy()
    for f in range(F0, F1 + 1):
        cock = -0.35 * sstep(PRESS + 2, JOLT - 3, f)
        punch = 2.0 * sstep(JOLT - 1, JOLT, f) * (1 - sstep(JOLT + 8, JOLT + 22, f))
        ram.location = r0 + d * ((cock if f < JOLT else 0.0) + punch); ram.keyframe_insert("location", frame=f)
    vi, dv = P["vials"][sd]; v0 = vi.location.copy()
    for f in range(F0, F1 + 1):
        ins = 0.32 * back_ease(PRESS + 3, PRESS + 6, f, 1.6) - 0.32 * sstep(JOLT + 40, JOLT + 50, f)
        vi.location = v0 + dv * ins; vi.keyframe_insert("location", frame=f)
    fl = P["fluid"][sd]
    for f in range(F0, F1 + 1):
        lvl = 1.0 - 0.85 * sstep(PRESS + 6, JOLT, f) + 0.85 * sstep(JOLT + 45, JOLT + 80, f)
        fl.scale = (1.0, max(0.05, lvl), 1.0); fl.keyframe_insert("scale", frame=f)
for f in range(F0, F1 + 1):
    mkey(P["glow"], f, 2.5 + 10 * sstep(PRESS + 3, JOLT, f) * (0.8 + 0.2 * math.sin(f * 1.9)) + 24 * pulse(f, JOLT, 1, 6)
         - 8 * sstep(JOLT + 4, JOLT + 24, f) * sstep(PRESS, JOLT, f))

# ---------------- VFX ----------------
scn.frame_set(JOLT); bpy.context.view_layer.update()
footR = wpt(PS["FootR"], SOLE["R"], JOLT); footL = wpt(PS["FootL"], SOLE["L"], JOLT)
IMP = (footR + footL) / 2; IMP.z = 0.0
stakes = [wpt(P["rams"][sd][0], P["rams"][sd][2], JOLT + 1) for sd in ("L", "R")]
# wind-up: the cartridges clunk in (puff + sparks), the rams vent steam, energy coils round the raised foot
for i, sd in enumerate(("L", "R")):
    vp = wpt(P["vials"][sd][0], P["vials"][sd][0].matrix_world.translation * 0 + (PARENT_REST[P["vials"][sd][0].name].translation - PROOT_REST.translation), PRESS + 6)
    flash_fx(f"DBB_Clunk{sd}", PRESS + 6, vp, MINT_W, 0.9, 12, 3)
    for k in range(4):
        spark(f"DBB_ClSp{sd}{k}", PRESS + 6, vp, Vector((random.uniform(-3, 3), random.uniform(-3, 3), random.uniform(2, 6))), 8, MINT, 10, 0.05)
    for k in range(3):
        f = PRESS + 8 + 2 * k
        cp = wpt(PS["Shin" + sd], P["rams"][sd][2] - P["rams"][sd][1] * 3.0, f)
        puff(f"DBB_Steam{sd}{k}", f, cp, (0.9, 0.95, 0.95), 0.3, 1.4, 14, Vector((0, -1.0, 2.0)), 0.55)
M_COIL = emit_mat("FX_Coil", MINT, 6.0)
for k in range(3):
    cl = fxobj(f"DBB_Coil{k}", torus_mesh(f"DBBCoilM{k}", 1.0, 0.05, 'Z', 40, 6), M_COIL)
    key_scale(cl, 1, 0); key_scale(cl, PRESS + 4 + k * 2 - 1, 0)
    for f in range(PRESS + 4 + k * 2, JOLT + 1):
        fp = wpt(PS["FootR"], SOLE["R"] + Vector((0, -0.2, 0.9 + 0.6 * k)), f)
        keyed_world(cl, f, fp)
        r = 1.6 - 0.35 * k + 0.15 * math.sin(f * 1.3 + k)
        cl.scale = (r, r, r); cl.keyframe_insert("scale", frame=f)
        cl.rotation_euler = (0.25 * math.sin(f * 0.9 + k), 0.25 * math.cos(f * 0.7 + k), f * 0.6); cl.keyframe_insert("rotation_euler", frame=f)
        key_color(cl, f, (1, 1, 1, 0.35 + 0.5 * sstep(PRESS + 4, JOLT, f)))
    key_scale(cl, JOLT + 1, 0)
telegraph("DBB_Tele", PRESS + 2, JOLT)
glyph = fxobj("DBB_Glyph", torus_mesh("DBBGlyphM", 1.0, 0.03, 'Z', 56, 6), emit_mat("FX_Glyph", MINT, 4.0))
glyph.location = Vector((IMP.x, IMP.y, 0.15)); key_scale(glyph, 1, 0); key_scale(glyph, PRESS + 3, 0)
for f in range(PRESS + 4, JOLT + 1):
    s_ = 2.2 + 1.4 * sstep(PRESS + 4, JOLT, f); glyph.scale = (s_, s_, 1.0); glyph.keyframe_insert("scale", frame=f)
    key_color(glyph, f, (1, 1, 1, 0.8 * sstep(PRESS + 4, JOLT - 3, f)))
key_scale(glyph, JOLT + 1, 0)
# the jolt: impact flash, the stakes go in, cracks, white wave + dust wall, debris
flash_fx("DBB_Flash", JOLT, IMP + Vector((0, 0, 1.0)), MINT_W, 4.5, 14, 5)
for i, sp in enumerate(stakes):
    flash_fx(f"DBB_StakeFl{i}", JOLT, sp, SHOCK, 1.6, 16, 4)
point_light("DBB_Lt", IMP + Vector((0, 0, 2.5)), MINT[:3], [(1, 0), (JOLT - 1, 0), (JOLT, 5000), (JOLT + 6, 800), (JOLT + 40, 0)])
M_CRACK = emit_mat("FX_Crack", MINT, 6.0)
crack_obs = []
for k in range(14):
    a = 2 * math.pi * k / 14 + random.uniform(-0.2, 0.2)
    p = Vector(IMP); L = random.uniform(5.5, 11.0) if k % 2 == 0 else random.uniform(3.0, 6.0)
    n = 4; segL = L / n
    for j in range(n):
        a2 = a + random.uniform(-0.45, 0.45)
        dv = Vector((math.sin(a2), math.cos(a2), 0))
        q = p + dv * segL
        c = fxobj(f"DBB_Crack{k}_{j}", box_mesh("DBBCrackM", 1.0, 1.0, 1.0), M_CRACK)
        c.location = (p + q) / 2 + Vector((0, 0, 0.06)); c.rotation_euler = (0, 0, math.atan2(-dv.x, dv.y))
        w = 0.32 * (1 - j / n) + 0.08
        f_on = JOLT + int(j * 1.2 * L / 8)
        key_scale(c, 1, 0); key_scale(c, f_on - 1, 0)
        key_scale(c, f_on, (w, 0.05, 0.08)); key_scale(c, f_on + 1, (w, segL * 1.05, 0.08))
        key_scale(c, JOLT + 46, (w * 0.7, segL * 1.05, 0.08)); key_scale(c, JOLT + 60, 0)
        key_color(c, f_on, (1, 1, 1, 1)); key_color(c, JOLT + 20, (1, 1, 1, 0.75)); key_color(c, JOLT + 60, (1, 1, 1, 0))
        p = q
crater = fxobj("DBB_Crater", torus_mesh("DBBCraterM", 1.0, 0.35, 'Z', 40, 8), kmat("FX_Crater", "3b4a35", 0.0, 0.9))
crater.location = Vector((IMP.x, IMP.y, -0.05)); crater.scale = (2.6, 2.6, 0.35)
key_scale(crater, 1, 0); key_scale(crater, JOLT - 1, 0); key_scale(crater, JOLT, (2.6, 2.6, 0.35)); key_scale(crater, F1, (2.6, 2.6, 0.35))
shock_wall("DBB_Wall", JOLT, 6, IMP, 2.0, 14.0, 4.0, 1.8, SHOCK, 6.0, 1.0)
ring_fx("DBB_ShockRing", JOLT, 6, IMP + Vector((0, 0, 0.25)), 2.0, 14.5, emit_mat("FX_ShockRingB", SHOCK, 6.0), 0.16)
dust_ring("DBB_Dust", JOLT, 6, IMP, 2.5, 14.0, 26, 1.4, 4.4, DUST, 0.8, 26, 2.0)
dust_ring("DBB_DustIn", JOLT, 3, IMP, 1.0, 4.0, 10, 1.6, 4.0, DUST, 0.85, 30, 3.0)
debris("DBB_Deb", JOLT, IMP, 16, (4, 11), (7, 14), kmat("FX_DebrisB", "5c8a48", 0.0, 0.7), (0.3, 0.6), 22, 34.0, 1.6)
debris("DBB_DebD", JOLT, IMP, 8, (3, 8), (8, 13), kmat("FX_DebrisD", "8a7a5a", 0.0, 0.8), (0.2, 0.4), 20, 34.0, 1.0)
# the team side: antidote wells up out of the cracks and races out to 25 studs
heal_ring("DBB_HealRing", JOLT + 1, 10)
for k in range(12):
    a = 2 * math.pi * k / 12 + random.uniform(-0.2, 0.2); rr = random.uniform(2.0, 6.0)
    p = IMP + Vector((math.sin(a) * rr, math.cos(a) * rr, 0.5))
    puff(f"DBB_Well{k}", JOLT + 2 + k % 4, p, (0.55, 1.0, 0.8), 0.8, 3.2, 28, Vector((0, 0, 4.0)), 0.5)
for k in range(10):
    spark(f"DBB_Sp{k}", JOLT, IMP + Vector((0, 0, 0.5)), Vector((random.uniform(-8, 8), random.uniform(-8, 8), random.uniform(8, 15))), 14, MINT, 12, 0.07)
for i, sd in enumerate(("L", "R")):                         # the rams vent as they reset
    for k in range(3):
        f = JOLT + 12 + 5 * k
        puff(f"DBB_Vent{sd}{k}", f, wpt(PS["Shin" + sd], P["rams"][sd][2] - P["rams"][sd][1] * 2.6, f), (0.9, 0.95, 0.95), 0.4, 1.8, 18, Vector((0, -1.2, 2.5)), 0.5)

# ---------------- cameras + the result on the dinos ----------------
cam1 = mk_cam("Cam1_Greaves", 24)
cam_path(cam1, [(1, (-26.0, 4.0, 9.0), (0, 0.8, 7.6)), (JOLT + 2, (-23.5, 3.6, 8.6), (0, 0.8, 7.4))], (1, JOLT + 2),
         shake_fn=lambda f: 0.3 * pulse(f, JOLT, 1, 3))
cam2 = mk_cam("Cam2_Wide", 20)
cam_path(cam2, [(JOLT + 3, (28.0, -24.0, 21.0), (-1.5, 1.0, 4.5)), (F1, (30.5, -20.0, 22.5), (-1.5, 2.0, 4.5))], (JOLT + 3, F1),
         shake_fn=lambda f: 0.4 * pulse(f, JOLT + 3, 1, 4))
ally_marker(AROOT, F0, F1, cam2)
results(JOLT, F_ALLY, F_HIT, cam1, cam2, AS, AROOT, F1, tag_d=(-1.0, -3.0, ZZ + 6.6))
text_tag("DBB_THeal", "TEAM HEAL + CLEANSE  25 STUDS", JOLT + 16, Vector((-10, 2, 15)), cam2, "5cffbe", 46, 1.3)
cuts([(1, cam1), (JOLT + 3, cam2)])
tags_front()                                 # MDA-648
SCENE = {"name": "rw_blast_B"}
