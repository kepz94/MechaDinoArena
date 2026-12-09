# Scene: SENTRY POD (Back Turret) - the folded turret is thrown (up to 30 studs), lands and unfolds; for up to 10.8 s it
# turns to the nearest enemy within 60 studs and fires 2 pods every 0.5 s, 1.25 each, 20 damage in all, then folds away.
# Recharges in 16.3 s.
import bpy, math, random
from mathutils import Vector
random.seed(121)
F0, F1 = 1, 150
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); ot = KIT["osentry"]
show_only("osentry")
RY0 = 40.0
rroot.location = (-4.0, RY0, RZ0); rroot.rotation_euler.z = rad(175)
WIND, THROW, FLY = 6, 15, 12
LAND = THROW + FLY
OPEN = LAND + 8
SC = 4.8
SHOTS = [OPEN + 12 + 12 * i for i in range(7)]
FOLD = SHOTS[-1] + 18
TP = Vector((3.0, 14.0, 0.0))
p_idle(F0, F1, lean=lambda f: -6 * env(f, WIND, THROW + 3, 3) + 5 * pulse(f, THROW, 1, 6))
d_walk(F0, F1, crouch=lambda f: 0.3 * env(f, WIND, THROW + 3, 3))
r_idle(F0, F1, lean=lambda f: sum(-6 * pulse(f, s + 4, 1, 4) for s in SHOTS), head=lambda f: sum(5 * pulse(f, s + 4, 1, 4) for s in SHOTS))
no_hooks(F0, F1)
for f in range(F0, F1 + 1):
    mkey(ot["glow"], f, 2.5 + 6 * env(f, WIND, THROW, 3) + 5 * env(f, OPEN, FOLD, 4) + sum(8 * pulse(f, s, 1, 3) for s in SHOTS))
fly = fly_copy(ot["turret"], "OT_Fly", THROW)
TS = world_of(ot["c"], PS["Torso"], THROW)
for f in range(F0, F1 + 1):
    t = min(1.0, max(0.0, (f - THROW) / FLY))
    keyed_world(fly, f, arc_pts(t, TS, TP + Vector((0, 0, 0.3)), 6.0) if f >= THROW else TS)
    s = 1.0 + (SC - 1.0) * sstep(LAND, OPEN, f) * (1 - sstep(FOLD, FOLD + 8, f))
    key_scale(fly, f, s if f < FOLD + 8 else 0.0)
    fly.rotation_euler.x = rad(360 * sstep(THROW, LAND, f)); fly.keyframe_insert("rotation_euler", index=0, frame=f)
ang = math.degrees(math.atan2(-(-4.0 - TP.x), RY0 - TP.y))
for c in fly.children_recursive:
    if c.name.startswith("OT_LegPiv"):
        local_rot(c, 'X', lambda f: -115 * sstep(LAND + 1, OPEN, f) * (1 - sstep(FOLD, FOLD + 6, f)), F0, F1)
    if c.name.startswith("OT_Head"):
        local_rot(c, 'Z', lambda f: ang * sstep(OPEN, OPEN + 8, f) * (1 - sstep(FOLD - 4, FOLD, f)), F0, F1)
M_O = (1.0, 0.54, 0.16, 1)
glob("OT_Trail", THROW + 1, LAND, lambda f: arc_pts(min(1.0, (f - THROW) / FLY), TS, TP + Vector((0, 0, 0.3)), 6.0), M_O, 0.16, 6, 4)
flash_fx("OT_Land", LAND, TP + Vector((0, 0, 0.6)), M_O, 3.0, 12, 5)
ring_fx("OT_LandRing", LAND, 10, TP + Vector((0, 0, 0.2)), 0.5, 5.0, emit_mat("FX_SentryRing", M_O, 4.0), 0.08)
MUZ = TP + Vector((0, 0, 0.5 * SC + 0.3)) + Vector((-math.sin(math.radians(ang)), math.cos(math.radians(ang)), 0)) * (1.15 * SC)
HITP = Vector((-4.0, RY0 - 1.5, RZ0 + 1.8))
for i, s0 in enumerate(SHOTS):
    for j in range(2):
        f0 = s0 + 2 * j
        glob(f"OT_Pod{i}_{j}", f0, f0 + 5, lambda f, f0=f0, j=j: MUZ.lerp(HITP + Vector((0.5 * j, 0, 0.3 * j)), (f - f0) / 5.0), M_O, 0.18, 12, 3)
        flash_fx(f"OT_Muz{i}_{j}", f0, MUZ, M_O, 1.2, 14, 3)
    flash_fx(f"OT_Hit{i}", s0 + 6, HITP, M_O, 2.2, 14, 4)
cam1 = mk_cam("Cam1_Back", 30)
cam_path(cam1, [(1, (7, -8, ZZ + 4.5), (0, -0.8, ZZ + 1.6)), (THROW + 2, (8, -6, ZZ + 5), (0, 2, ZZ + 2))], (1, THROW + 2))
cam2 = mk_cam("Cam2_Turret", 24)
cam_path(cam2, [(THROW + 3, (22, -6, 12), (2, 20, 3)), (F1, (26, -2, 14), (0, 24, 3))], (THROW + 3, F1))
for i, s0 in enumerate(SHOTS[:4]):
    number(f"OT_Num{i}", "2.5", s0 + 7, HITP + Vector((1.5, 0, 6)), cam2, "ff8a2a", 1.8, 22, 1.8)
text_tag("OT_Rate", "2 PODS EVERY 0.5 S, 1.25 EACH", OPEN + 6, Vector((3, 20, 11)), cam2, "ff8a2a", 46, 1.3)
text_tag("OT_Cap", "20 DAMAGE IN ALL, UP TO 10.8 S", SHOTS[4], Vector((3, 20, 11)), cam2, "ffffff", F1 - SHOTS[4], 1.3)
cuts([(1, cam1), (THROW + 3, cam2)])
SCENE = {"name": "osentry"}
