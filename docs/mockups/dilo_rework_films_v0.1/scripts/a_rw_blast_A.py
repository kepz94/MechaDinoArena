# Scene: ANTIDOTE BLAST - option A: BLOOM VENT (Dilo Parts Rework v1.0, MDA-639).
# The Dilo is stunned, its squadmate (a Pachy) is poisoned, a raptor closes in. Press (works while stunned): the tanks
# drain into the back vent, the rotor spins up and the four petals bloom open (wind-up 0.62 s = 15 frames). The jolt: the
# Dilo rears and roars, the vent blasts a ring of antidote mist up and out to 25 studs - heal 20 + every debuff cleared on
# the Dilo and the squadmate - while a white pressure wave along the ground throws the raptor 16 studs and dazes it 0.5 s.
import bpy, math, random
from mathutils import Vector
random.seed(731)
exec(open(D + "rw_blast_parts.py").read(), globals())
F0, F1 = 1, 132
scn.frame_start, scn.frame_end = F0, F1
KIT, AROOT, AS, AZ = stage(F1)
P = build_blast_A(); rest_of_mine()
PRESS = 20; JOLT = PRESS + 15                 # wind-up 0.62 s
F_ALLY = JOLT + 9                             # the mist ring reaches the squadmate (24 studs out)
F_HIT = JOLT + 2                              # the pressure wave reaches the raptor (13 studs)
torso = PS["Torso"]

# ---------------- body: stunned sway -> gather (crouch, nose down, tanks drain) -> rear + roar -> settle ----------------
stun = lambda f: 1.0 - sstep(PRESS, PRESS + 4, f)
gath = lambda f: sstep(PRESS, JOLT - 1, f) * (1 - sstep(JOLT - 1, JOLT + 1, f))
rear = lambda f: back_ease(JOLT - 1, JOLT + 3, f, 1.3) * (1 - sstep(JOLT + 10, JOLT + 30, f))
def tail(f, k):
    lag = k * 1.2
    return (-9 * gath(f - lag) + 16 * pulse(f, JOLT + lag, 1.5, 5) - 8 * pulse(f, JOLT + 6 + lag, 2, 7),
            4 * math.sin(f * 0.5 - k * 0.6) * stun(f))
def arms(f, s):
    sg = 1 if s == "L" else -1
    return (-25 * gath(f) + 55 * rear(f) + 6 * stun(f) * math.sin(f * 0.4), -sg * 30 * rear(f), sg * 8 * rear(f))
dilo_body(F0, F1,
          lean=lambda f: 4 * stun(f) * math.sin(f * 0.3) - 10 * gath(f) + 16 * rear(f) - 4 * pulse(f, JOLT + 9, 2, 6),
          roll=lambda f: 5 * stun(f) * math.sin(f * 0.23),
          neck=lambda f: -6 * stun(f) - 12 * gath(f) + 18 * rear(f) + 6 * stun(f) * math.sin(f * 0.37),
          head=lambda f: 7 * stun(f) * math.sin(f * 0.5) - 10 * gath(f) + 30 * rear(f + -1) - 10 * pulse(f, JOLT + 7, 2, 6),
          head_roll=lambda f: 9 * stun(f) * math.sin(f * 0.29),
          jaw=lambda f: -8 * stun(f) - 34 * env(f, JOLT, JOLT + 22, 3) + 6 * gath(f),
          tail=tail, arms=arms,
          crouch=lambda f: 0.28 * stun(f) + 0.62 * gath(f) - 0.08 * rear(f) + 0.3 * pulse(f, JOLT + 8, 2, 5))

# ---------------- the part's rig ----------------
spd = []
acc = 0.0
for f in range(F0, F1 + 1):
    w = 4 + 70 * sstep(PRESS, JOLT, f) ** 1.6 + 30 * pulse(f, JOLT, 1, 10) - 60 * sstep(JOLT + 12, JOLT + 60, f) * sstep(PRESS, JOLT, f)
    acc += max(4, w); spd.append(acc)
local_rot(P["rotor"], 'Z', lambda f: spd[f - F0], F0, F1)
def bloom(f):
    crack = 0.18 * back_ease(PRESS + 1, PRESS + 4, f, 2.0)                 # unlatch: a quick mechanical pop
    grow = 0.55 * sstep(PRESS + 4, JOLT - 1, f)                              # then they open as the rotor spins up
    slam = 0.27 * back_ease(JOLT - 1, JOLT + 2, f, 2.2)                      # fully open with the blast (overshoot)
    shut = sstep(JOLT + 48, JOLT + 62, f)
    return (crack + grow + slam) * (1 - shut) + 0.04 * pulse(f, JOLT + 62, 1, 3) * 0
for k, pv in enumerate(P["petals"]):
    local_rot(pv, 'X', lambda f, k=k: -118 * bloom(f - (k % 2) * 0.6), F0, F1)
for fl in P["fluid"]:
    for f in range(F0, F1 + 1):
        lvl = 1.0 - 0.85 * sstep(PRESS + 2, JOLT, f) + 0.85 * sstep(JOLT + 40, JOLT + 90, f)
        fl.scale = (1.0, max(0.05, lvl), 1.0); fl.keyframe_insert("scale", frame=f)
for f in range(F0, F1 + 1):
    mkey(P["glow"], f, 2.5 + 9 * sstep(PRESS, JOLT, f) * (0.8 + 0.2 * math.sin(f * 1.7)) + 22 * pulse(f, JOLT, 1, 6)
         - 6 * sstep(JOLT + 4, JOLT + 20, f) * sstep(PRESS, JOLT, f))

# ---------------- VFX ----------------
VENT = lambda f: wpt(torso, P["vent"], f)
v_j = VENT(JOLT)
# wind-up: air + antidote sucked into the vent (Roblox: ParticleEmitter on an Attachment ring, negative Speed / Attractor)
M_IN = emit_mat("FX_Intake", MINT, 3.0)
for f in range(PRESS + 1, JOLT - 1):
    for k in range(2):
        a = random.uniform(0, 2 * math.pi); el = random.uniform(-0.2, 0.9)
        dirv = Vector((math.cos(a) * math.cos(el), math.sin(a) * math.cos(el), math.sin(el)))
        p0 = VENT(f) + dirv * random.uniform(5.0, 7.5)
        ln = fxobj(f"DBA_In{f}_{k}", streak_mesh(), M_IN)
        ln.rotation_mode = 'QUATERNION'; ln.rotation_quaternion = (-dirv).to_track_quat('Y', 'Z')
        key_scale(ln, 1, 0); key_scale(ln, f - 1, 0)
        for j in range(5):
            t = (j + 1) / 5.0
            key_loc(ln, f + j, p0.lerp(VENT(f), t ** 1.4))
            key_scale(ln, f + j, (0.6, 0.8 + 2.4 * t, 0.6)); key_color(ln, f + j, (1, 1, 1, 0.15 + 0.4 * t))
        key_scale(ln, f + 5, 0)
for k in range(3):                                                       # charge rings shrinking into the vent
    ring_fx(f"DBA_Chg{k}", PRESS + 3 + 4 * k, 6, VENT(PRESS + 3 + 4 * k), 3.2, 0.9, emit_mat("FX_Chg", MINT, 5.0), 0.05, a0=0.8)
telegraph("DBA_Tele", PRESS + 2, JOLT)
point_light("DBA_VentLt", v_j, MINT[:3], [(1, 0), (PRESS, 0), (JOLT - 1, 600), (JOLT, 4000), (JOLT + 8, 400), (JOLT + 30, 0)])
# the jolt: flash, geyser, the antidote ring, the pressure wave
flash_fx("DBA_Flash", JOLT, v_j + Vector((0, 0, 0.8)), MINT_W, 3.2, 12, 5)
gy = fxobj("DBA_Geyser", wall_mesh("DBAGeyM"), wall_mat("FX_Geyser", MINT, 6.0, 1.0))
gy.location = v_j - Vector((0, 0, 0.3)); key_scale(gy, 1, 0); key_scale(gy, JOLT - 1, 0)
for j in range(0, 13):
    t = j / 12.0
    gy.scale = (0.6 + 0.9 * t, 0.6 + 0.9 * t, 3 + 16 * (1 - (1 - t) ** 3)); gy.keyframe_insert("scale", frame=JOLT + j)
    key_color(gy, JOLT + j, (1, 1, 1, 0.6 * (1 - t) ** 1.2))
key_scale(gy, JOLT + 13, 0)
M_MIST = mist_mat("FX_AntiMist", MINT, 2.6)
# the smoke ring: launched up out of the vent, rolls outward and settles over the team out to 25 studs
for i, (tube, a0, lag) in enumerate(((0.14, 0.85, 0), (0.1, 0.6, 2))):
    tor = fxobj(f"DBA_Torus{i}", torus_mesh(f"DBATorM{i}", 1.0, tube, 'Z', 64, 12), M_MIST)
    key_scale(tor, 1, 0); key_scale(tor, JOLT + lag - 1, 0)
    for j in range(0, 22):
        t = j / 21.0; e = 1 - (1 - t) ** 3.2
        R = 2.0 + 23.0 * e
        zc = v_j.z + 3.5 * math.sin(math.pi * min(1, t * 1.6)) * (1 - t) - (v_j.z - 2.0) * e
        tor.location = Vector((0, 1.0, zc)); tor.keyframe_insert("location", frame=JOLT + lag + j)
        tor.scale = (R, R, R * 0.7); tor.keyframe_insert("scale", frame=JOLT + lag + j)
        tor.rotation_euler = (0, 0, t * 1.2 + i); tor.keyframe_insert("rotation_euler", frame=JOLT + lag + j)
        key_color(tor, JOLT + lag + j, (1, 1, 1, a0 * (1 - t ** 1.6)))
    key_scale(tor, JOLT + lag + 22, 0)
ring_fx("DBA_RimRing", JOLT, 18, Vector((0, 1.0, v_j.z + 0.5)), 1.5, 25.0, emit_mat("FX_RimRing", MINT_W, 5.0), 0.025, a0=0.8)
heal_ring("DBA_HealRing", JOLT + 1, 12)
for k in range(14):                                                      # mist billows rolling out with the ring
    a = 2 * math.pi * k / 14 + random.uniform(-0.15, 0.15); rr = random.uniform(5, 13)
    p = Vector((math.sin(a) * rr, 1.0 + math.cos(a) * rr, random.uniform(2.5, 6)))
    out = Vector((math.sin(a), math.cos(a), 0))
    puff(f"DBA_Mist{k}", JOLT + 2 + int(rr / 4), p, (0.55, 1.0, 0.8), 1.6, 5.0, 30, out * 5 + Vector((0, 0, -1.5)), 0.55)
# the enemy side: a low WHITE pressure wave and dust, 14 studs
shock_wall("DBA_Wall", JOLT, 6, Vector((0, 1.0, 0.0)), 2.5, 14.0, 3.2, 1.6, SHOCK, 6.0, 0.95)
ring_fx("DBA_ShockRing", JOLT, 6, Vector((0, 1.0, 0.25)), 2.5, 14.5, emit_mat("FX_ShockRing", SHOCK, 6.0), 0.12)
dust_ring("DBA_Dust", JOLT, 6, Vector((0, 1.0, 0)), 3.0, 14.0, 20)
for k in range(12):
    spark(f"DBA_Sp{k}", JOLT, v_j, Vector((random.uniform(-7, 7), random.uniform(-7, 7), random.uniform(8, 16))), 14, MINT, 12, 0.07)
for k in range(5):                                                       # the vent steams as it spins down
    puff(f"DBA_Steam{k}", JOLT + 14 + k * 6, VENT(JOLT + 14 + k * 6) + Vector((0, 0, 0.6)), (0.85, 0.95, 0.92), 0.5, 2.0, 22, Vector((0, -0.8, 3.0)), 0.5)

# ---------------- cameras + the result on the dinos ----------------
cam1 = mk_cam("Cam1_Vent", 40)
cam_path(cam1, [(1, (13.5, -8.0, 17.5), (0, 1.2, ZZ + 3.6)), (JOLT + 2, (11.8, -7.0, 16.8), (0, 1.2, ZZ + 3.8))], (1, JOLT + 2),
         shake_fn=lambda f: 0.18 * pulse(f, JOLT, 1, 3))
cam2 = mk_cam("Cam2_Wide", 20)
cam_path(cam2, [(JOLT + 3, (26.0, -25.0, 25.0), (-1.5, 1.0, 4.0)), (F1, (29.0, -20.0, 26.0), (-1.5, 2.0, 4.0))], (JOLT + 3, F1),
         shake_fn=lambda f: 0.35 * pulse(f, JOLT + 3, 1, 4))
ally_marker(AROOT, F0, F1, cam2)
results(JOLT, F_ALLY, F_HIT, cam1, cam2, AS, AROOT, F1, tag_d=(-2.5, 3.5, ZZ + 6.0))
text_tag("DBA_THeal", "TEAM HEAL + CLEANSE  25 STUDS", JOLT + 16, Vector((-10, 2, 16)), cam2, "5cffbe", 46, 1.3)
cuts([(1, cam1), (JOLT + 3, cam2)])
tags_front()                                 # MDA-648
SCENE = {"name": "rw_blast_A"}
