# Scene: TOXIN MORTAR (Shoulder Mortar) - the shoulder tube tips up, kicks and lobs a canister 40 studs (reach 120 at full
# power): a 20-damage blast where it lands, then a poison cloud 54 studs wide for 5 s. Recharges in 16 s.
import bpy, math, random
from mathutils import Vector
random.seed(22)
F0, F1 = 1, 140
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); dm = KIT["dmortar"]
show_only("dmortar")
RY0 = 40.0
rroot.location = (2.0, RY0, RZ0)
WIND, FIRE, FLY = 6, 19, 15
LAND = FIRE + FLY
CLOUD1 = F1
p_idle(F0, F1, lean=lambda f: -4 * env(f, WIND, FIRE + 3, 4) + 6 * pulse(f, FIRE, 1, 6))
d_walk(F0, F1, crouch=lambda f: 0.3 * env(f, WIND, FIRE + 2, 4))
r_idle(F0, F1, lean=lambda f: -14 * pulse(f, LAND, 1, 6) + 5 * env(f, LAND + 8, F1, 8) * math.sin(f * 0.6),
       head=lambda f: 16 * pulse(f, LAND, 1, 6) - 10 * env(f, LAND + 10, F1, 8))
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.9 * pulse(f, LAND, 1, 4) + 0.45 * env(f, LAND + 2, F1, 4) * (0.55 + 0.45 * math.sin(f * 0.7)))
    skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0); skey("p_flash", f, 0.0); skey("p_stun", f, 0.0)
    mkey(dm["glow"], f, 2.5 + 6 * env(f, WIND, FIRE + 1, 3) + 10 * pulse(f, FIRE, 1, 4))
scn["r_glowcol"] = (0.8, 0.95, 0.2)
# the tube: tips up a little more in the wind-up, kicks back along its own axis at the fire
tub = dm["tube"]
base_loc = tub.location.copy(); ax = dm["axis"]
for f in range(F0, F1 + 1):
    kick = -0.55 * pulse(f, FIRE, 1, 4)
    tub.location = base_loc + ax * kick; tub.keyframe_insert("location", frame=f)
local_rot(tub, 'X', lambda f: 10 * env(f, WIND, FIRE + 8, 5), F0, F1)
# the canister: a copy of the front rack canister flies; the rack one hides until the reload
scn.frame_set(1); bpy.context.view_layer.update()
can = dm["cans"][1]
fly = dup_tree(can, "DM_FlyCan")
hide_tree(can, FIRE, F1 - 20)
show_tree(fly, FIRE, LAND)
MZ = world_of(dm["muzzle"], PS["Torso"], FIRE)
LANDP = Vector((2.0, RY0 - 1.0, 0.3))
for f in range(F0, F1 + 1):
    t = min(1.0, max(0.0, (f - FIRE) / FLY))
    keyed_world(fly, f, arc_pts(t, MZ, LANDP, 14.0) if f >= FIRE else MZ)
    fly.rotation_euler.x = rad(25 * max(0, f - FIRE)); fly.keyframe_insert("rotation_euler", index=0, frame=f)
M_A = (1.0, 0.85, 0.15, 1); M_T = (0.7, 1.0, 0.25, 1)
flash_fx("DM_Muzzle", FIRE, MZ, M_A, 2.4, 16, 5)
for k in range(5):
    puff(f"DM_Smoke{k}", FIRE + k, MZ, (0.65, 0.65, 0.6), 0.4, 2.2, 20, Vector((random.uniform(-1, 1), 0.5, 2.0)), 0.6)
glob("DM_Trail", FIRE + 1, LAND, lambda f: arc_pts(min(1.0, (f - FIRE) / FLY), MZ, LANDP, 14.0), M_T, 0.22, 6, 4)
# landing: blast + cloud
flash_fx("DM_Blast", LAND, LANDP + Vector((0, 0, 1.5)), (1.0, 0.95, 0.4, 1), 9.0, 18, 8)
ring_fx("DM_Shock", LAND, 14, LANDP + Vector((0, 0, 0.3)), 1.0, 27.0, emit_mat("FX_MortarRing", M_A, 5.0), 0.22)
M_CLOUD = emit_mat("FX_ToxCloud", (0.55, 0.85, 0.2, 1), 1.2)
disc = fxobj("DM_CloudDisc", fan_mesh("DMCloudM", 27.0, -180, 180, 48), M_CLOUD)
disc.location = LANDP + Vector((0, 0, 0.12))
key_scale(disc, 1, 0); key_scale(disc, LAND - 1, 0)
for f in range(LAND, CLOUD1 + 1):
    key_scale(disc, f, 0.2 + 0.8 * sstep(LAND, LAND + 10, f)); key_color(disc, f, (1, 1, 1, 0.3 + 0.05 * math.sin(f * 0.4)))
edge = fxobj("DM_CloudEdge", torus_mesh("DMEdgeM", 27.0, 0.18, 'Z', 64, 6), emit_mat("FX_ToxEdge", M_T, 4.0))
edge.location = LANDP + Vector((0, 0, 0.2))
key_scale(edge, 1, 0); key_scale(edge, LAND - 1, 0)
for f in range(LAND, CLOUD1 + 1):
    s = 0.2 + 0.8 * sstep(LAND, LAND + 10, f); edge.scale = (s, s, 1); edge.keyframe_insert("scale", frame=f)
for k in range(26):
    a = random.uniform(0, 2 * math.pi); r = random.uniform(2, 24)
    p = LANDP + Vector((math.cos(a) * r, math.sin(a) * r, random.uniform(0.5, 3)))
    f0 = LAND + 2 + (k % 13) * 7
    puff(f"DM_Cloud{k}", f0, p, (0.62, 0.86, 0.3), 2.0, 6.0, 46, Vector((random.uniform(-0.6, 0.6), random.uniform(-0.6, 0.6), 0.8)), 0.55)
for k in range(10):
    spark(f"DM_Sp{k}", LAND, LANDP + Vector((0, 0, 1)), Vector((random.uniform(-10, 10), random.uniform(-10, 10), random.uniform(4, 12))), 12, M_A, 12, 0.08)
cam1 = mk_cam("Cam1_Shoulder", 30)
cam_path(cam1, [(1, (9, -5, 15), (1.2, 3.0, ZZ + 3.2)), (FIRE + 2, (9.5, -4, 15.5), (1.2, 4.0, ZZ + 4.5))], (1, FIRE + 2))
cam2 = mk_cam("Cam2_Lob", 24)
cam_path(cam2, [(FIRE + 3, (42, 6, 20), (0, 20, 10)), (LAND - 1, (44, 14, 18), (0, 30, 6))], (FIRE + 3, LAND - 1))
cam3 = mk_cam("Cam3_Cloud", 26)
cam_path(cam3, [(LAND, (40, RY0 + 30, 30), (2, RY0 - 2, 2)), (F1, (46, RY0 + 22, 32), (2, RY0 - 2, 2))], (LAND, F1),
         shake_fn=lambda f: 0.35 * pulse(f, LAND, 1, 4))
number("DM_Num", "20", LAND + 2, LANDP + Vector((2, 2, 9)), cam3, "ffd21a", 2.0, 34, 2.6)
text_tag("DM_Wide", "CLOUD 54 STUDS WIDE", LAND + 14, LANDP + Vector((0, 0, 14)), cam3, "b9ff4a", 40, 1.3)
text_tag("DM_Pois", "POISONED 5 S", LAND + 58, Vector((2, RY0 + 1, RZ0 + 7.5)), cam3, "9cf05a", 48, 1.3)
cuts([(1, cam1), (FIRE + 3, cam2), (LAND, cam3)])
SCENE = {"name": "dmortar"}
