# Scene: BOULDER MORTAR (Back Cannon) - the turret lifts, two boulders leave the rack one after the other (Lobs 2 boulders
# side by side), arc 46 studs onto the raptor: 12 damage each in a 14-stud splash, SLOWED 30% for 2 s, and a rubble patch
# stays 4 s (star). In game: 15-180 studs where the crosshair points, snaps onto a dino within 8 studs.
import bpy, math, random
from mathutils import Vector
random.seed(31)
F0, F1 = 1, 150
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); tm = KIT["tmortar"]
show_only("tmortar")
RY0 = 60.0
rroot.location = (0.0, RY0, RZ0)
AIM, SHOTS, FLIGHT = 6, [24, 31], 30
HIT = [s + FLIGHT for s in SHOTS]
TGT = [Vector((-1.7, RY0 - 1.0, 0.4)), Vector((1.7, RY0 + 0.5, 0.4))]
piv = tm["pivot"]; x0 = piv.rotation_euler.x
bake(piv, "rotation_euler", 0, lambda f: x0 + rad(8) * sstep(AIM, AIM + 12, f) * (1 - sstep(HIT[-1], HIT[-1] + 20, f)) - sum(rad(9) * pulse(f, s, 1, 3) for s in SHOTS), F0, F1)
p_idle(F0, F1, lean=lambda f: -sum(1.5 * pulse(f, s, 1, 4) for s in SHOTS))
t_walk(F0, F1, crouch=lambda f: 0.2 * env(f, AIM, HIT[-1], 8) + sum(0.15 * pulse(f, s, 1, 4) for s in SHOTS))
r_idle(F0, F1, lean=lambda f: sum(-10 * pulse(f, h, 1, 5) for h in HIT), head=lambda f: sum(12 * pulse(f, h, 1, 5) for h in HIT))
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.8 * max(pulse(f, h, 1, 4) for h in HIT)); skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0)
    skey("p_flash", f, 0.0); skey("p_stun", f, 0.0)
    mkey(tm["hot"], f, 2.0 + 6 * env(f, AIM + 4, SHOTS[-1] + 2, 6) + 10 * max(pulse(f, s, 1, 3) for s in SHOTS))
scn["r_glowcol"] = (1.0, 0.5, 0.15)
M_ROCK = kmat("K_Rock", "8a8478", 0.0, 0.85)
BP = {}
for i, (fs, rk) in enumerate(zip(SHOTS, tm["rocks"])):
    key_hide(rk, 1, False); key_hide(rk, fs - 1, False); key_hide(rk, fs, True); key_hide(rk, 118 + 4 * i, False)
    mz = world_of(tm["muzzle"], PS["Torso"], fs)
    b = fxobj(f"TM_Boulder{i}", ico_mesh(f"TMBoulderM{i}", 0.55, 1), M_ROCK)
    key_scale(b, 1, 0); key_scale(b, fs - 1, 0)
    for k in range(FLIGHT + 1):
        t = k / FLIGHT
        p = mz.lerp(TGT[i], t) + Vector((0, 0, 28 * math.sin(math.pi * t) * (1 - 0.15 * t)))
        b.location = p; b.rotation_euler = (rad(23 * k), rad(11 * k), 0); b.scale = (1, 1, 1)
        if i == 0: BP[fs + k] = Vector(p)
        b.keyframe_insert("location", frame=fs + k); b.keyframe_insert("rotation_euler", frame=fs + k); b.keyframe_insert("scale", frame=fs + k)
        if k % 2 == 0 and 0 < k < FLIGHT:
            puff(f"TM_Trail{i}_{k}", fs + k, p, (0.62, 0.6, 0.58), 0.25, 1.0, 12, Vector((0, 0, 0.3)), 0.45)
    key_scale(b, fs + FLIGHT + 1, 0)
    flash_fx(f"TM_Muzzle{i}", fs, mz, (1.0, 0.55, 0.15, 1), 2.2, 16, 5)
    for k in range(4):
        puff(f"TM_Smoke{i}_{k}", fs + k, mz, (0.55, 0.53, 0.5), 0.4, 2.2, 22, Vector((random.uniform(-1, 1), -1.5, 1.6)), 0.65)
    h = HIT[i]; g = TGT[i]
    flash_fx(f"TM_Hit{i}", h, g + Vector((0, 0, 0.8)), (1.0, 0.65, 0.25, 1), 3.4, 16, 6)
    ring_fx(f"TM_Splash{i}", h, 20, g + Vector((0, 0, 0.12)), 0.5, 14.0, emit_mat("FX_MortarRing", (1.0, 0.55, 0.2, 1), 3.5), 0.14)
    for k in range(12):
        spark(f"TM_Chip{i}_{k}", h, g + Vector((0, 0, 0.5)), Vector((random.uniform(-7, 7), random.uniform(-7, 7), random.uniform(3, 11))), 12, (0.75, 0.7, 0.62, 1), 2, 0.14)
    for k in range(8):
        a = 2 * math.pi * k / 8
        puff(f"TM_Dust{i}_{k}", h + 1, g + Vector((math.cos(a) * 1.5, math.sin(a) * 1.5, 0.4)), (0.7, 0.62, 0.5), 0.8, 3.2, 26, Vector((math.cos(a) * 3, math.sin(a) * 3, 1.5)), 0.7)
# rubble patch (star): a dark scorched disc with rocks, 4 s
RUB = Vector((0, RY0 - 0.2, 0.06))
disc_fx("TM_Rubble", HIT[-1] + 2, 90, RUB, 4.5, 6.0, kmat("FX_RubbleDisc", "4a4038", 0.0, 0.9), 0.85)
for k in range(14):
    a = random.uniform(0, 2 * math.pi); r = random.uniform(0.8, 5.2)
    rk = fxobj(f"TM_RubbleRock{k}", ico_mesh(f"TMRubM{k}", random.uniform(0.2, 0.45), 1), M_ROCK)
    rk.location = RUB + Vector((math.cos(a) * r, math.sin(a) * r, 0.15)); rk.rotation_euler = (random.random() * 3, random.random() * 3, 0)
    key_scale(rk, 1, 0); key_scale(rk, HIT[-1] + 1, 0); key_scale(rk, HIT[-1] + 4, 1); key_scale(rk, HIT[-1] + 92, 1); key_scale(rk, HIT[-1] + 100, 0)
cam1 = mk_cam("Cam1_Turret", 32)
cam_path(cam1, [(1, (15, -7, 17), (0, 2.5, 10.5)), (SHOTS[0] - 1, (13, -5, 16.5), (0, 3, 11))], (1, SHOTS[0] - 1))
cam2 = mk_cam("Cam2_Arc", 26)
cam_path(cam2, [(SHOTS[0], (30, -10, 4), (0, 0, 0)), (HIT[0] - 4, (26, -22, 6), (0, 0, 0))], (SHOTS[0], HIT[0] - 4), follow=lambda f: BP.get(f, BP[max(BP)]),
         shake_fn=lambda f: 0.08 * max(pulse(f, s, 1, 2) for s in SHOTS))
cam3 = mk_cam("Cam3_Impact", 30)
cam_path(cam3, [(HIT[0] - 3, (16, RY0 - 14, 11), (0, RY0, 2.5)), (F1, (15, RY0 - 10, 9), (0, RY0, 2.5))], (HIT[0] - 3, F1),
         shake_fn=lambda f: 0.18 * max(pulse(f, h, 1, 4) for h in HIT))
for i, h in enumerate(HIT):
    number(f"TM_Num{i}", "12", h + 1, TGT[i] + Vector((0, 0, 9.5 + i * 1.2)), cam3, "ff8a3c", 2.5, 30, 2.2)
text_tag("TM_Slow", "SLOWED 30%", HIT[-1] + 6, Vector((0, RY0, 14.5)), cam3, "ffd23c", 46, 1.1)
text_tag("TM_Rub", "RUBBLE 4 S", HIT[-1] + 40, Vector((0, RY0 - 4, 2.5)), cam3, "e8dcc8", 60, 0.9)
cuts([(1, cam1), (SHOTS[0], cam2), (HIT[0] - 3, cam3)])
SCENE = {"name": "tmortar"}
