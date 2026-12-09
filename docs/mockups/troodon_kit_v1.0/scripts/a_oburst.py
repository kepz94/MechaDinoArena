# Scene: BLOOM BURST (Chest Bud) - the bud is thrown (up to 40 studs) and bursts into bloom: the troodon and squadmates
# within 27 studs heal 20 and every heal they get is 50% stronger for 5.4 s; enemies inside get 50% less from heals.
# Recharges in 13.3 s.
import bpy, math, random
from mathutils import Vector
random.seed(91)
F0, F1 = 1, 140
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); ou = KIT["oburst"]
show_only("oburst")
RY0 = 24.0
rroot.location = (4.0, RY0, RZ0); rroot.rotation_euler.z = rad(190)
WIND, THROW, FLY = 6, 15, 11
LAND = THROW + FLY
p_idle(F0, F1, lean=lambda f: -6 * env(f, WIND, THROW + 3, 3) + 5 * pulse(f, THROW, 1, 6), neck=lambda f: -6 * env(f, WIND, THROW + 2, 3))
d_walk(F0, F1, crouch=lambda f: 0.3 * env(f, WIND, THROW + 3, 3))
r_idle(F0, F1, lean=lambda f: -10 * pulse(f, LAND + 2, 1, 6), head=lambda f: 8 * pulse(f, LAND + 2, 1, 6))
no_hooks(F0, F1)
for f in range(F0, F1 + 1):
    mkey(ou["glow"], f, 2.5 + 6 * env(f, WIND, THROW, 3))
fly = fly_copy(ou["bud"], "OU_Fly", THROW)
BUD = world_of(ou["c"], PS["Torso"], THROW)
LP = Vector((2.0, 12.0, 0.6))
for f in range(F0, F1 + 1):
    t = min(1.0, max(0.0, (f - THROW) / FLY))
    keyed_world(fly, f, arc_pts(t, BUD, LP, 5.0) if f >= THROW else BUD)
# the petals open at the landing (each about its own pivot), then the bud fades
for c in fly.children_recursive:
    if c.name.startswith("OU_Petal"):
        local_rot(c, 'Y', lambda f: 100 * sstep(LAND, LAND + 6, f), F0, F1)
key_scale(fly, LAND + 30, 1.0); key_scale(fly, LAND + 40, 0)
M_R = (1.0, 0.44, 0.68, 1)
glob("OU_Trail", THROW + 1, LAND, lambda f: arc_pts(min(1.0, (f - THROW) / FLY), BUD, LP, 5.0), M_R, 0.2, 7, 4)
flash_fx("OU_Bloom", LAND, LP + Vector((0, 0, 1.2)), M_R, 7.0, 16, 8)
ring_fx("OU_Ring", LAND, 16, LP + Vector((0, 0, 0.3)), 1.0, 27.0, emit_mat("FX_BurstRing", M_R, 5.0), 0.25)
ring_fx("OU_Ring2", LAND + 3, 14, LP + Vector((0, 0, 0.3)), 1.0, 20.0, emit_mat("FX_BurstRing2", (1, 0.8, 0.9, 1), 4.0), 0.12)
for k in range(30):
    a = random.uniform(0, 2 * math.pi)
    spark(f"OU_Petal{k}", LAND, LP + Vector((0, 0, 1.0)), Vector((math.cos(a) * 12, math.sin(a) * 12, random.uniform(5, 12))), 20, M_R, 8, 0.12, g=10.0)
# heal + boost on the troodon: rose rings rising round it while the boost lasts
M_G = (0.43, 1.0, 0.55, 1)
for k in range(3):
    ring_fx(f"OU_Heal{k}", LAND + 3 + k * 3, 14, Vector((0, 0.5, ZZ - 4 + k * 3)), 1.2, 4.5, emit_mat("FX_BurstHeal", M_G, 5.0), 0.1)
aura = fxobj("OU_Aura", torus_mesh("OUAuraM", 2.4, 0.06, 'Z', 48, 6), emit_mat("FX_BurstAura", M_R, 4.0))
key_scale(aura, 1, 0); key_scale(aura, LAND + 6, 0)
for f in range(LAND + 6, F1 + 1):
    keyed_world(aura, f, Vector((0, 0.5, ZZ - 5 + ((f - LAND) * 0.25) % 7))); key_scale(aura, f, 1.0)
# the enemy inside: a dark rose "cut" ring at its feet
cut = fxobj("OU_Cut", torus_mesh("OUCutM", 2.6, 0.08, 'Z', 48, 6), emit_mat("FX_BurstCut", (0.55, 0.12, 0.3, 1), 3.0))
cut.location = Vector((4.0, RY0, 0.3)); key_scale(cut, 1, 0); key_scale(cut, LAND + 6, 0); key_scale(cut, LAND + 9, 1.0)
cam1 = mk_cam("Cam1_Bud", 30)
cam_path(cam1, [(1, (8, 9, ZZ - 2), (0, 3.4, ZZ - 1.5)), (THROW + 2, (9, 11, ZZ - 1), (0, 5, ZZ - 1))], (1, THROW + 2))
cam2 = mk_cam("Cam2_Bloom", 22)
cam_path(cam2, [(THROW + 3, (38, -20, 30), (1, 10, 1)), (F1, (42, -14, 32), (1, 11, 1))], (THROW + 3, F1),
         shake_fn=lambda f: 0.25 * pulse(f, LAND, 1, 5))
number("OU_Num", "+20", LAND + 4, Vector((0, 0, ZZ + 6)), cam2, "6fe36b", 2.0, 34, 3.6)
text_tag("OU_Boost", "HEALS +50%, 5.4 S", LAND + 40, Vector((0, 0, ZZ + 10)), cam2, "ff6fae", 60, 2.3)
text_tag("OU_Cut", "HEAL CUT 50%", LAND + 46, Vector((4.0, RY0, RZ0 + 9)), cam2, "ffffff", F1 - LAND - 46, 2.1)
text_tag("OU_Wide", "27 STUDS", LAND + 6, LP + Vector((0, 0, 4)), cam2, "ff6fae", 26, 2.2)
cuts([(1, cam1), (THROW + 3, cam2)])
SCENE = {"name": "oburst"}
