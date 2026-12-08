# Scene: SMOKE PODS - the louvres snap open, the twin canisters dump a big violet-grey cloud (28 studs) for 4 s:
# inside it the Herrera's name and health bar are hidden and bots lose it. The raptor looks around, lost.
import bpy, math, random
from mathutils import Vector
random.seed(31)
F0, F1 = 1, 144
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); sp = KIT["smoke"]
show_only("smoke")
OPEN, CLOUD, END = 18, 24, 120
rroot.location = (5.0, 30.0, RZ0); rroot.rotation_euler.z = rad(190)
p_idle(F0, F1, lean=lambda f: 3 * env(f, OPEN, CLOUD + 10, 4))
h_run(F0, F1, crouch=lambda f: 0.2 * env(f, OPEN, CLOUD + 12, 4))
r_idle(F0, F1, head=lambda f: 6 * env(f, 50, 110, 8))
bake(RS["Neck"], "rotation_euler", 2, lambda f: rad(28 * math.sin((f - 50) / 9.0)) * env(f, 50, 112, 10), F0, F1)
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.0); skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0)
    mkey(sp["glow"], f, 2.8 + 7 * env(f, OPEN, CLOUD + 30, 3) + 2 * math.sin(f * 0.8) * env(f, OPEN, CLOUD + 30, 3))
for hv, lv in sp["louvres"]:
    x0 = hv.rotation_euler.x
    bake(hv, "rotation_euler", 0, lambda f, x0=x0: x0 - rad(70) * (back_ease(OPEN, OPEN + 4, f) - sstep(END - 6, END, f)), F0, F1)
# the cloud: jets from both vents first, then the big ball of smoke grows to 28 studs and holds, then thins out
VIOLET = (0.62, 0.56, 0.78); GREY = (0.58, 0.58, 0.62)
VP = {(i, k): world_of(v, PS["Torso"], OPEN + 1 + k) for i, v in enumerate(sp["vents"]) for k in range(10)}
for i, v in enumerate(sp["vents"]):
    for k in range(10):
        f = OPEN + 1 + k
        p = VP[(i, k)]
        puff(f"SP_Jet{i}_{k}", f, p, VIOLET, 0.4, 3.2, 22, Vector((random.uniform(-1.5, 1.5), random.uniform(-5, -2), random.uniform(0.5, 2.5))), 0.8)
for k in range(46):
    f = CLOUD + int(k * 1.2)
    a = random.uniform(0, 2 * math.pi); r = random.uniform(1, 11)
    p = Vector((math.cos(a) * r, math.sin(a) * r, random.uniform(0.5, 9)))
    s1 = random.uniform(7, 11)
    ob = puff(f"SP_Cloud{k}", f, p, VIOLET if k % 3 == 0 else GREY, s1 * 0.45, s1 * 1.25, END - f + 18, Vector((random.uniform(-1, 1), random.uniform(-1, 1), 1.5)), 0.82)
point_light("SP_Glow", (0, -1.4, 8.6), (0.7, 0.55, 1.0), [(OPEN - 1, 0), (OPEN + 2, 800), (CLOUD + 30, 400), (END, 0)])
cam1 = mk_cam("Cam1_Vents", 38)
cam_path(cam1, [(1, (6.5, -9.5, 11), (0, -1.6, 7.8)), (CLOUD + 4, (6, -8, 10.5), (0, -1.6, 7.8))], (1, CLOUD + 4))
cam2 = mk_cam("Cam2_Cloud", 26)
cam_path(cam2, [(CLOUD + 5, (36, 40, 18), (0, 10, 6)), (F1, (40, 30, 17), (0, 10, 6))], (CLOUD + 5, F1))
text_tag("SP_Lost", "?", 56, Vector((5.0, 28.5, 15.5)), cam2, "ffffff", 56, 2.2)
text_tag("SP_Hidden", "HIDDEN", 40, Vector((0, 1, 16)), cam2, "c9b8ff", 70, 1.4)
cuts([(1, cam1), (CLOUD + 5, cam2)])
SCENE = {"name": "smoke"}
