# Scene: GRAPPLING HOOK - brace (arm lifts level), fire, claw opens in flight, clamps the raptor, winch reels it in,
# head-down smash (10), knockback, claw flies home, arm lowers.
import bpy, math, random
from mathutils import Matrix, Vector
random.seed(41)
F0, F1 = 1, 150
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all()
hk = KIT["hook"]; arm = hk["arm"]
LIFT, FIRE, CONTACT, REEL0, REEL1, SMASH, HOME0, HOME1 = 22, 34, 44, 47, 78, 88, 96, 106
RY0, RYR, RYK = 30.0, 21.5, 29.0
def RY(f):
    if f < REEL0: return RY0
    if f < REEL1: return RY0 + (RYR - RY0) * sstep(REEL0, REEL1, f)
    if f < SMASH: return RYR
    return RYR + (RYK - RYR) * (1 - (1 - min(1.0, (f - SMASH) / 16)) ** 2.5)
def lift(f): return back_ease(LIFT - 8, LIFT + 2, f, 1.1) * (1 - sstep(HOME1, HOME1 + 12, f))
def lunge(f): return env(f, SMASH - 9, SMASH + 6, 5)

# pachy: lift the right arm level (ArmL +59 about X), brace back, smash forward
bake(PS["ArmL"], "rotation_euler", 0, lambda f: rad(59 * lift(f) + 7 * pulse(f, FIRE, 1, 3) - 5 * pulse(f, CONTACT, 1, 3)), F0, F1)
bake(PS["ArmR"], "rotation_euler", 0, lambda f: rad(2 * math.sin(2 * math.pi * f / 48)), F0, F1)
p_idle(F0, F1, lean=lambda f: -4 * env(f, LIFT - 6, REEL1, 6) + 9 * lunge(f) - 3 * pulse(f, FIRE, 1, 4),
       neck=lambda f: -26 * lunge(f) + 4 * env(f, LIFT, REEL1, 6),
       head=lambda f: -20 * lunge(f) + 6 * env(f, HOME0, HOME1 + 20, 6))
p_legs(F0, F1, crouch=lambda f: 0.25 * env(f, LIFT, REEL1, 6) + 0.35 * lunge(f))
bake(proot, "location", 1, lambda f: 2.5 * lunge(f), F0, F1)
bake(proot, "location", 2, lambda f: PZ0 - 0.4 * env(f, LIFT, REEL1, 6) - 0.6 * lunge(f), F0, F1)

# raptor: stands, gets clamped, dragged (feet scrabbling, leaning), smashed back
scn["r_glowcol"] = (1.0, 0.25, 0.15)
bake(rroot, "location", 1, RY, F0, F1)
bake(rroot, "location", 2, lambda f: RZ0 - 0.3 * env(f, REEL0, REEL1, 4) - 0.5 * env(f, SMASH, SMASH + 14, 3), F0, F1)
r_idle(F0, F1, lean=lambda f: -12 * env(f, CONTACT, REEL1, 4) + 18 * env(f, SMASH, SMASH + 22, 3),
       neck=lambda f: 10 * env(f, SMASH, SMASH + 18, 3), head=lambda f: -8 * env(f, CONTACT, REEL1, 4),
       jaw=lambda f: -24 * env(f, CONTACT, CONTACT + 20, 3) - 30 * env(f, SMASH, SMASH + 16, 3),
       run=lambda f: 0.7 * env(f, REEL0, REEL1, 4), per=7.0)
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.4 * pulse(f, SMASH, 1, 3))
    skey("t_anim", f, f / 24.0)

# drum: spins out on the shot, winds hard while reeling
ang = 0.0; drum_ang = {}
for f in range(F0, F1 + 1):
    if FIRE <= f < CONTACT: ang -= rad(40)
    elif REEL0 <= f < REEL1: ang += rad(55)
    elif HOME0 <= f < HOME1: ang += rad(30)
    drum_ang[f] = ang
bake(hk["drum"], "rotation_euler", 0, lambda f: drum_ang[f], F0, F1)
for f in range(F0, F1 + 1):
    mkey(K["amber"], f, 3 + 5 * env(f, LIFT, HOME1, 4) + 6 * pulse(f, FIRE, 1, 4))
    mkey(hk["tip"], f, 3.5 + 8 * pulse(f, CONTACT, 1, 4) + 2 * env(f, CONTACT, SMASH, 3))

# the grapple head leaves the arm: seated copy hidden while the flying copy is out
scn.frame_set(1)
fly = dup_tree(hk["head"], "HK_Fly")
hide_tree(hk["head"], FIRE, HOME1)
show_tree(fly, FIRE, HOME1)
fly.rotation_mode = 'QUATERNION'
fly_claws = [c for c in fly.children_recursive if c.name.startswith("HK_ClawHinge")]
def muzzle(f): return world_of(hk["muzzle_local"], arm, f)
def target(f): return Vector((0.0, RY(f) - 3.5, 7.3))
fly_pos = {}
for f in range(F0, F1 + 1):
    if f < FIRE: continue
    m = muzzle(f)
    if f <= CONTACT:
        t = (f - FIRE) / (CONTACT - FIRE); p = m.lerp(target(f), 1 - (1 - t) ** 1.5) + Vector((0, 0, 1.2 * math.sin(math.pi * t)))
        d = (target(f) - m).normalized()
    elif f < HOME0:
        p = target(f); d = (target(f) - m).normalized()
    else:
        t = min(1.0, (f - HOME0) / (HOME1 - HOME0)); src = target(HOME0); p = src.lerp(m, t * t); d = (src - m).normalized()
    fly_pos[f] = p
    fly.location = p; fly.rotation_quaternion = d.to_track_quat('Y', 'Z')
    fly.keyframe_insert("location", frame=f); fly.keyframe_insert("rotation_quaternion", frame=f)
# claws: open in flight, snap shut on the raptor, open to let go, fold home
for hv in fly_claws:
    hv.rotation_mode = 'XYZ'
    base = hv.rotation_euler.x
    bake(hv, "rotation_euler", 0, lambda f, base=base: base + rad(48 * env(f, FIRE + 2, CONTACT, 3) - 14 * env(f, CONTACT, HOME0, 2)
                                                             + 40 * env(f, HOME0, HOME1 - 2, 3)), F0, F1)
# cable: muzzle -> sagging middle -> claw (points keyed per frame)
def cable_pts(f):
    if f not in fly_pos:
        m = muzzle(f); return [m, m, m]
    m = muzzle(f); p = fly_pos[f]
    sag = 1.4 if f < CONTACT else (0.12 if f < SMASH else 0.9)
    return [m, (m + p) / 2 + Vector((0, 0, -sag)), p]
m_cab = kmat("FX_Cable", "3d434d", 0.8, 0.35)
cable = keyed_curve("HK_CableLine", cable_pts, FIRE, HOME1, 0.07, m_cab)
key_hide(cable, 1, True); key_hide(cable, FIRE - 1, True); key_hide(cable, FIRE, False); key_hide(cable, HOME1, True)
# amber streak behind the claw while it flies out
M_TRAIL = emit_mat("FX_HookTrail", (1.0, 0.72, 0.28, 1), 5.0)
for f in range(FIRE + 1, CONTACT + 1):
    a, b = fly_pos[f - 1], fly_pos[f]
    tr = fxobj(f"HK_Trail{f}", streak_mesh(), M_TRAIL)
    tr.location = b; tr.rotation_mode = 'QUATERNION'; tr.rotation_quaternion = (b - a).normalized().to_track_quat('Y', 'Z')
    L = (b - a).length
    key_scale(tr, 1, 0); key_scale(tr, f - 1, 0); key_scale(tr, f, (2.2, L, 2.2)); key_scale(tr, f + 4, (0.3, L * 0.6, 0.3)); key_scale(tr, f + 5, 0)
    key_color(tr, f, (1, 1, 1, 0.9)); key_color(tr, f + 4, (1, 1, 1, 0))

# FX: muzzle flash + ring on the shot, clamp flash, reel sparks, smash
M_AMB = emit_mat("FX_HookRing", (1.0, 0.75, 0.3, 1), 6.0)
flash_fx("HK_MuzzleFlash", FIRE, muzzle(FIRE), (1.0, 0.85, 0.5, 1), 1.6, 18, 5)
ring_fx("HK_MuzzleRing", FIRE, 7, muzzle(FIRE), 0.3, 1.6, M_AMB, 0.06, 'Y', 0.9)
for k in range(6):
    puff(f"HK_Smoke{k}", FIRE + k, muzzle(FIRE) + Vector((random.uniform(-.2, .2), 0.3, random.uniform(-.2, .2))), (0.75, 0.75, 0.78), 0.3, 1.2, 20,
         Vector((random.uniform(-.6, .6), random.uniform(0.2, 1.0), random.uniform(0.4, 1.2))), 0.5)
flash_fx("HK_Clamp", CONTACT, target(CONTACT), (1.0, 0.9, 0.6, 1), 2.0, 14, 5)
for k in range(10):
    spark(f"HK_ClampSpark{k}", CONTACT, target(CONTACT), Vector((random.uniform(-6, 6), random.uniform(-2, 6), random.uniform(1, 7))), 8)
for f in range(REEL0, REEL1, 2):
    m = muzzle(f)
    for k in range(2):
        spark(f"HK_Reel{f}_{k}", f, m, Vector((random.uniform(1, 5), random.uniform(-2, 2), random.uniform(1, 5))), 7, (1.0, 0.75, 0.35, 1), 12, 0.045)
for f in range(REEL0, REEL1, 2):
    for s in (-1, 1):
        puff(f"HK_Drag{f}_{s}", f, Vector((s * 1.0, RY(f) + 1.0, 0.4)), (0.8, 0.74, 0.62), 0.5, random.uniform(1.4, 2.0), 22,
             Vector((s * random.uniform(0.5, 1.5), random.uniform(0.5, 2), random.uniform(0.3, 1.0))), 0.65)
IMP = Vector((0.0, 14.4, 11.0))
flash_fx("HK_Smash", SMASH, IMP, (1.0, 0.95, 0.85, 1), 3.4, 20, 6)
M_SHOCK = emit_mat("FX_Shock", (1.0, 0.9, 0.75, 1), 2.2)
ring_fx("HK_SmashRing", SMASH, 9, IMP, 0.5, 4.2, M_SHOCK, 0.07, 'Y', 0.8)
ring_fx("HK_GroundRing", SMASH + 1, 14, Vector((0, 17.5, 0.12)), 1.0, 9.0, M_SHOCK, 0.1, 'Z', 0.6)
for k in range(16):
    spark(f"HK_SmashSpark{k}", SMASH, IMP, Vector((random.uniform(-9, 9), random.uniform(2, 10), random.uniform(0, 10))), 10, (1.0, 0.85, 0.5, 1), 14)
for k in range(14):
    a = 2 * math.pi * k / 14
    puff(f"HK_Dust{k}", SMASH + random.randint(0, 3), Vector((math.cos(a) * 2, 20 + math.sin(a) * 2, 0.6)), (0.8, 0.74, 0.62), 0.8,
         random.uniform(2.4, 3.2), 28, Vector((math.cos(a) * 5, math.sin(a) * 5 + 2, random.uniform(0.5, 1.5))), 0.75)
point_light("HK_SmashLight", IMP, (1.0, 0.85, 0.6), [(SMASH - 1, 0), (SMASH, 9000), (SMASH + 6, 0)])

# cameras
cam1 = mk_cam("Cam1_Arm", 40, "HK_Housing", 4.0)
cam_path(cam1, [(1, (10.5, 13.5, 9.5), (1.6, 5.6, 7.6)), (33, (9.5, 12.0, 10.0), (1.6, 6.5, 8.4))], (1, 33))
cam2 = mk_cam("Cam2_Shot", 30)
cam_path(cam2, [(34, (26, 9, 12), (0, 15, 8)), (79, (25, 13, 11), (0, 16, 8.5))], (34, 79),
         shake_fn=lambda f: 0.12 * pulse(f, FIRE, 1, 3) + 0.08 * pulse(f, CONTACT, 1, 3))
cam3 = mk_cam("Cam3_Smash", 32)
cam_path(cam3, [(80, (15, 23, 7.5), (0, 16, 10.5)), (F1, (13, 26, 8), (0, 19, 9.5))], (80, F1),
         shake_fn=lambda f: 0.35 * pulse(f, SMASH, 1, 4))
number("HK_Num", "10", SMASH + 1, (0, 22, 12.5), cam3)
cuts([(1, cam1), (34, cam2), (80, cam3)])
SCENE = {"name": "hook"}
