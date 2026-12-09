# Scene: ARC LANTERN (Hip Lantern) - the lantern comes off the hip hook, is lobbed onto the target (it homes on the locked
# enemy, up to 80 studs at full power), lands and zaps it, then the arc chains to the next enemy within 32 studs, 3 in all,
# 12 damage each. Recharges in 10.3 s.
import bpy, math, random
from mathutils import Vector
random.seed(41)
F0, F1 = 1, 130
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); ol = KIT["olantern"]
show_only("olantern")
RY0 = 30.0
rroot.location = (0.0, RY0, RZ0); rroot.rotation_euler.z = rad(180)
T2 = stand_in("OL_Raptor2", (-14.0, RY0 + 12.0, RZ0), 150)
T3 = stand_in("OL_Raptor3", (10.0, RY0 + 24.0, RZ0), 200)
WIND, THROW, FLY = 6, 16, 14
LAND = THROW + FLY
Z1, Z2, Z3 = LAND + 3, LAND + 7, LAND + 11
p_idle(F0, F1, lean=lambda f: -5 * env(f, WIND, THROW + 3, 3) + 4 * pulse(f, THROW, 1, 6), head=lambda f: 4 * env(f, WIND, LAND, 4))
d_walk(F0, F1, crouch=lambda f: 0.25 * env(f, WIND, THROW + 3, 3))
r_idle(F0, F1, lean=lambda f: -16 * pulse(f, Z1, 1, 6), head=lambda f: 14 * pulse(f, Z1, 1, 6))
no_hooks(F0, F1)
for f in range(F0, F1 + 1):
    mkey(ol["glow"], f, 3 + 8 * env(f, WIND, THROW, 3) * (0.6 + 0.4 * math.sin(f * 2.5)))
fly = fly_copy(ol["lantern"], "OL_Fly", THROW)
HOOK = world_of(ol["c"] + Vector((0, 0, 0.5)), PS["LegL"], THROW)
LANDP = Vector((0.0, RY0 - 3.5, 0.6))
for f in range(F0, F1 + 1):
    t = min(1.0, max(0.0, (f - THROW) / FLY))
    keyed_world(fly, f, arc_pts(t, HOOK, LANDP + Vector((0, 0, 1.0)), 9.0) if f >= THROW else HOOK)
    fly.rotation_euler.x = rad(-30 * math.sin(math.pi * t)); fly.keyframe_insert("rotation_euler", index=0, frame=f)
M_V = (0.56, 0.85, 1.0, 1)
glob("OL_Trail", THROW + 1, LAND, lambda f: arc_pts(min(1.0, (f - THROW) / FLY), HOOK, LANDP + Vector((0, 0, 1.0)), 9.0), M_V, 0.16, 8, 4)
flash_fx("OL_Land", LAND, LANDP + Vector((0, 0, 1.2)), M_V, 4.0, 16, 6)
ring_fx("OL_LandRing", LAND, 10, LANDP + Vector((0, 0, 0.2)), 0.5, 6.0, emit_mat("FX_ArcRing", M_V, 5.0), 0.1)
M_BOLT = emit_mat("FX_ArcBolt", (0.75, 0.93, 1.0, 1), 18.0)
C1 = Vector((0.0, RY0, RZ0 + 1.5)); C2 = Vector((-14.0, RY0 + 12.0, RZ0 + 1.5)); C3 = Vector((10.0, RY0 + 24.0, RZ0 + 1.5))
SRC = LANDP + Vector((0, 0, 1.6))
for i, (a, b, f0) in enumerate(((SRC, C1, Z1), (C1, C2, Z2), (C2, C3, Z3))):
    bolt_flipbook(f"OL_Bolt{i}", f0, f0 + 12, lambda f, a=a, b=b: (a, b), M_BOLT, radius=0.16, variants=3, n=10, jit=1.0)
    flash_fx(f"OL_Hit{i}", f0, b, M_V, 3.2, 18, 6)
    for k in range(6):
        spark(f"OL_Sp{i}_{k}", f0, b, Vector((random.uniform(-6, 6), random.uniform(-6, 6), random.uniform(3, 9))), 10, M_V, 14, 0.06)
cam1 = mk_cam("Cam1_Hip", 30)
cam_path(cam1, [(1, (9, -7, ZZ - 1), (1.6, -0.4, ZZ - 1.2)), (THROW + 2, (10, -6, ZZ + 1), (1.2, 2, ZZ + 0.5))], (1, THROW + 2))
cam2 = mk_cam("Cam2_Arc", 24)
cam_path(cam2, [(THROW + 3, (-8, -12, 26), (-1, RY0 + 4, 3)), (F1, (-12, -6, 28), (-1, RY0 + 8, 3))], (THROW + 3, F1),
         shake_fn=lambda f: 0.2 * pulse(f, Z1, 1, 4))
for i, (c, f0) in enumerate(((C1, Z1), (C2, Z2), (C3, Z3))):
    number(f"OL_Num{i}", "12", f0 + 1, c + Vector((1.5, 0, 7)), cam2, "8fd8ff", 2.0, 30, 2.4)
text_tag("OL_Chain", "CHAINS 32 STUDS, 3 TARGETS", Z3 + 12, Vector((-2, RY0 + 12, RZ0 + 12)), cam2, "8fd8ff", 60, 2.0)
text_tag("OL_Range", "LOBBED UP TO 80 STUDS", 4, Vector((4, 6, ZZ + 6)), cam1, "ffffff", THROW - 4, 0.7)
cuts([(1, cam1), (THROW + 3, cam2)])
SCENE = {"name": "olantern"}
