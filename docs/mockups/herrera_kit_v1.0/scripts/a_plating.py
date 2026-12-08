# Scene: BACK PLATING - lamellar plates down the spine (passive): a raptor pounces on the Herrera's back, the claws
# skid off the plates in sparks; hits from behind do 10% less damage.
import bpy, math, random
from mathutils import Vector
random.seed(51)
F0, F1 = 1, 120
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); bp = KIT["plating"]
show_only("plating")
LEAP, HIT, OFF = 26, 40, 54
rroot.rotation_euler.z = rad(0)
def RP(f):
    a = Vector((0.0, -24.0, RZ0)); b = Vector((0.0, -6.0, RZ0 + 4.2)); c = Vector((12.0, -18.0, RZ0))   # slides off to the right, away from Cam2 (it fell into the lens before)
    if f < LEAP: return a
    if f < HIT:
        t = (f - LEAP) / (HIT - LEAP); p = a.lerp(b, t); p.z += 5.5 * math.sin(math.pi * t); return p
    if f < OFF: return b + Vector((0, 0, 0.3 * math.sin((f - HIT) * 0.9)))
    t = min(1.0, (f - OFF) / 16); p = b.lerp(c, 1 - (1 - t) ** 2); p.z = b.z + (c.z - b.z) * t + 3 * math.sin(math.pi * t); return p
bake(rroot, "location", None, RP, F0, F1)
bake(rroot, "rotation_euler", 2, lambda f: rad(50) * sstep(OFF, OFF + 12, f), F0, F1)
r_idle(F0, F1, lean=lambda f: 25 * env(f, LEAP, HIT, 3) - 10 * env(f, HIT, OFF, 3), jaw=lambda f: -35 * env(f, HIT - 4, OFF, 3),
       run=lambda f: 0.8 * (1 - sstep(LEAP - 2, LEAP, f)) + 0.8 * sstep(OFF + 6, OFF + 10, f), per=7.0)
p_idle(F0, F1, lean=lambda f: -5 * env(f, HIT, OFF, 3), head=lambda f: 8 * env(f, HIT, OFF + 4, 4))
h_run(F0, F1, crouch=lambda f: 0.3 * env(f, HIT, OFF + 2, 3))
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.0); skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0)
    skey("p_flash", f, 0.25 * pulse(f, HIT, 1, 4))
# claw rakes skid off the plates: sparks in bursts + white glints running down the plate ridges
M_GLINT = emit_mat("FX_PlateGlint", (0.9, 0.95, 1.0, 1), 8.0)
HP = [world_of(Vector((random.uniform(-0.4, 0.4), 0.8 - j * 0.9, 2.9)), PS["Torso"], fj) for j, fj in enumerate((HIT, HIT + 5, HIT + 10))]
GP = [world_of(Vector((0, c.y, c.z + 0.2)), PS["Torso" if k < 5 else ("Tail1" if k < 8 else "Tail2")], HIT + 2 + k) for k, c in enumerate(bp["plates"])]
for j, fj in enumerate((HIT, HIT + 5, HIT + 10)):
    p = HP[j]
    flash_fx(f"BP_Hit{j}", fj, p, (1.0, 0.85, 0.6, 1), 1.4, 14, 4)
    for k in range(10):
        spark(f"BP_Spark{j}_{k}", fj, p, Vector((random.uniform(-8, 8), random.uniform(-6, 3), random.uniform(1, 8))), 9, (1.0, 0.8, 0.45, 1), 13)
for k, c in enumerate(bp["plates"]):
    seg = "Torso" if k < 5 else ("Tail1" if k < 8 else "Tail2")
    g = fxobj(f"BP_Glint{k}", ico_mesh("GlintM", 0.25, 1), M_GLINT)
    f0 = HIT + 2 + k
    key_scale(g, 1, 0); key_scale(g, f0 - 1, 0); key_scale(g, f0, 1.0); key_scale(g, f0 + 4, 0)
    key_loc(g, f0, GP[k])
cam1 = mk_cam("Cam1_Pounce", 30)
cam_path(cam1, [(1, (16, -14, 12), (0, -4, 9)), (OFF + 2, (15, -10, 12), (0, -3, 9))], (1, OFF + 2), shake_fn=lambda f: 0.12 * pulse(f, HIT, 1, 3))
number("BP_Num", "9", HIT + 1, Vector((2.5, -2.0, 11.0)), cam1, "c9d2dc", 1.0, 15, 2.2)
text_tag("BP_Tag", "-10% FROM BEHIND", HIT + 3, Vector((0, -2.0, 12.8)), cam1, "c9d2dc", OFF + 2 - (HIT + 3), 0.9)   # gone before the cut (it showed as a slab in Cam2)
cam2 = mk_cam("Cam2_Plates", 36)
cam_path(cam2, [(OFF + 3, (-10, -14, 15), (0, -2, 8)), (F1, (-12, -10, 14), (0, -1, 8))], (OFF + 3, F1))
cuts([(1, cam1), (OFF + 3, cam2)])
SCENE = {"name": "plating"}
