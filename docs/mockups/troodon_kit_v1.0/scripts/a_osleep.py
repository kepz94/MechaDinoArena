# Scene: SLEEP DART (Head Dart) - a straight dart from the head rifle (up to 120 studs, it snaps to an enemy within 45
# degrees): the target falls asleep for 3.4 s (full power), the first hit wakes it; (star) the nearest other enemy within
# 15 studs sleeps too. Recharges in 8.9 s.
import bpy, math, random
from mathutils import Vector
random.seed(111)
F0, F1 = 1, 140
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); oz = KIT["osleep"]
show_only("osleep")
RY0 = 40.0
rroot.location = (2.0, RY0, RZ0); rroot.rotation_euler.z = rad(180)
T2 = stand_in("OZ_Raptor2", (14.0, RY0 + 6.0, RZ0), 200)
WIND, FIRE = 6, 16
HIT = FIRE + 7
SPLIT = HIT + 5
SLEEP1 = HIT + 82
p_idle(F0, F1, lean=lambda f: -3 * env(f, WIND, FIRE + 2, 3) + 3 * pulse(f, FIRE, 1, 5), head=lambda f: -4 * env(f, WIND, FIRE + 2, 3) + 6 * pulse(f, FIRE, 1, 4))
d_walk(F0, F1, crouch=lambda f: 0.15 * env(f, WIND, FIRE + 2, 3))
asleep = lambda f: sstep(HIT, HIT + 10, f) * (1 - sstep(SLEEP1, SLEEP1 + 8, f))
r_idle(F0, F1, lean=lambda f: 10 * asleep(f), neck=lambda f: -20 * asleep(f), head=lambda f: -26 * asleep(f) + 3 * asleep(f) * math.sin(f * 0.15),
       jaw=lambda f: 3 * asleep(f))
no_hooks(F0, F1)
for f in range(F0, F1 + 1):
    mkey(oz["glow"], f, 3 + 8 * env(f, WIND, FIRE, 3) + 12 * pulse(f, FIRE, 1, 4))
M_P = (0.72, 0.55, 1.0, 1)
MZ = world_of(oz["muzzle"], PS["Head"], FIRE)
TGT = Vector((2.0, RY0 - 1.5, RZ0 + 2.0))
flash_fx("OZ_Muz", FIRE, MZ, M_P, 0.7, 10, 3)
glob("OZ_Dart", FIRE, HIT, lambda f: MZ.lerp(TGT, (f - FIRE) / (HIT - FIRE)), M_P, 0.16, 14, 5)
flash_fx("OZ_Hit", HIT, TGT, M_P, 3.0, 16, 6)
T2P = Vector((14.0, RY0 + 6.0 - 1.5, RZ0 + 2.0))
bolt_flipbook("OZ_Split", SPLIT, SPLIT + 6, lambda f: (TGT, T2P), emit_mat("FX_SleepSplit", M_P, 14.0), radius=0.07, variants=3, n=8, jit=0.6)
flash_fx("OZ_Hit2", SPLIT + 1, T2P, M_P, 2.6, 16, 6)
M_RING = emit_mat("FX_SleepRing", M_P, 4.0)
for k in range(5):
    ring_fx(f"OZ_Ring{k}", HIT + 4 + k * 14, 18, Vector((2.0, RY0, RZ0 + 7.0)), 0.6, 2.4, M_RING, 0.06)
cam1 = mk_cam("Cam1_Rifle", 30)
cam_path(cam1, [(1, (7, 2.5, ZZ + 6), (0.6, 6.5, ZZ + 3.8)), (FIRE + 1, (7.5, 3, ZZ + 6.2), (0.8, 8, ZZ + 3.8))], (1, FIRE + 1),
         shake_fn=lambda f: 0.08 * pulse(f, FIRE, 1, 3))
cam2 = mk_cam("Cam2_Sleep", 26)
cam_path(cam2, [(FIRE + 2, (30, RY0 - 24, 16), (6, RY0, 6)), (F1, (32, RY0 - 18, 17), (6, RY0 + 1, 6))], (FIRE + 2, F1))
zzz("OZ_Z", HIT + 8, SLEEP1, lambda f: Vector((2.5, RY0 - 1, RZ0 + 4.5 + 0.02 * (f - HIT))), cam2)
zzz("OZ_ZB", SPLIT + 10, SLEEP1, lambda f: Vector((14.5, RY0 + 5, RZ0 + 4.5 + 0.02 * (f - HIT))), cam2)
text_tag("OZ_Asleep", "ASLEEP 3.4 S", HIT + 10, Vector((2.0, RY0 - 2, RZ0 + 8.0)), cam2, "b88cff", 56, 1.4)
text_tag("OZ_Split", "SPLITS TO ONE MORE IN 15", SPLIT + 30, Vector((8.0, RY0 + 2, RZ0 + 10)), cam2, "ffffff", 46, 1.3)
text_tag("OZ_Wake", "A HIT WAKES IT", SLEEP1 + 2, Vector((2.0, RY0 - 2, RZ0 + 8.0)), cam2, "ffffff", F1 - SLEEP1 - 2, 1.3)
cuts([(1, cam1), (FIRE + 2, cam2)])
SCENE = {"name": "osleep"}
