# Scene: VENOM GATLING (Twin Venom Repeaters) - the two neck rotaries spin up, then 8 auto-aimed venom darts in 1 s
# (full power), alternating barrels, all into the raptor 30 studs ahead: 3 damage each plus dart venom. Recharges in 10 s.
import bpy, math, random
from mathutils import Vector
random.seed(12)
F0, F1 = 1, 120
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); dg = KIT["dgatling"]
show_only("dgatling")
RY0 = 30.0
rroot.location = (0.0, RY0, RZ0)
WIND, FIRE0, FIRE1 = 6, 16, 40
SHOTS = [FIRE0 + 3 * i for i in range(8)]
FLY = 7
HITS = [s + FLY for s in SHOTS]
p_idle(F0, F1, lean=lambda f: -3 * env(f, WIND, FIRE1 + 4, 4), neck=lambda f: -4 * env(f, WIND, FIRE1 + 6, 4),
       head=lambda f: 3 * env(f, WIND, FIRE1, 4) + sum(0.8 * pulse(f, s, 1, 2) for s in SHOTS))
d_walk(F0, F1, crouch=lambda f: 0.15 * env(f, WIND, FIRE1 + 4, 4))
r_idle(F0, F1, lean=lambda f: sum(-5 * pulse(f, h, 1, 4) for h in HITS), head=lambda f: sum(5 * pulse(f, h, 1, 4) for h in HITS))
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.8 * max(pulse(f, h, 1, 3) for h in HITS) + 0.35 * env(f, HITS[-1], F1, 3) * (0.5 + 0.5 * math.sin(f * 0.9)))
    skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0); skey("p_flash", f, 0.0); skey("p_stun", f, 0.0)
    mkey(dg["glow"], f, 2.5 + 5 * env(f, WIND, FIRE1, 3) + sum(6 * pulse(f, s, 1, 2) for s in SHOTS))
scn["r_glowcol"] = (0.55, 1.0, 0.3)
# barrel spin: spins up through the wind-up, full speed while firing, winds down
ang = 0.0
for f in range(F0, F1 + 1):
    rate = 4 + 56 * sstep(WIND, FIRE0, f) * (1 - sstep(FIRE1, FIRE1 + 20, f))
    ang += rate
    for sp, s in dg["spins"]:
        sp.rotation_euler.y = rad(s * ang); sp.keyframe_insert("rotation_euler", index=1, frame=f)
TGT = Vector((0.0, RY0 - 1.4, RZ0 + 1.4))
M_G = (0.62, 1.0, 0.3, 1)
for i, s in enumerate(SHOTS):
    mz_l = dg["muzzles"][i % 2]
    mz = {f: world_of(mz_l, PS["Neck"], f) for f in range(s, s + FLY + 1)}
    aim = TGT + Vector((random.uniform(-0.6, 0.6), 0, random.uniform(-0.5, 0.6)))
    glob(f"DG_Dart{i}", s, s + FLY, lambda f, mz=mz, s=s, aim=aim: arc_pts((f - s) / FLY, mz[s], aim, 0.6), M_G, 0.45, 12, 3)
    flash_fx(f"DG_Muz{i}", s, mz[s], M_G, 1.1, 14, 3)
    flash_fx(f"DG_Hit{i}", s + FLY, aim, M_G, 2.0, 12, 5)
    for k in range(4):
        spark(f"DG_Sp{i}_{k}", s + FLY, aim, Vector((random.uniform(-5, 5), random.uniform(-6, 0), random.uniform(1, 7))), 8, M_G, 10, 0.06)
    puff(f"DG_Smoke{i}", s + 1, mz[s], (0.7, 0.75, 0.68), 0.25, 1.0, 12, Vector((0, 1.5, 0.8)), 0.5)
cam1 = mk_cam("Cam1_Guns", 28)
cam_path(cam1, [(1, (12, 15, 12), (1.0, 5.2, ZZ + 2.8)), (FIRE0 + 6, (11, 16, 11.5), (1.0, 6.2, ZZ + 2.6))], (1, FIRE0 + 6))
cam2 = mk_cam("Cam2_Stream", 26)
cam_path(cam2, [(FIRE0 + 7, (19, 5, 13), (0, 15, 9)), (F1, (22, 11, 14), (0, 19, 9))], (FIRE0 + 7, F1),
         shake_fn=lambda f: 0.05 * env(f, FIRE0, FIRE1 + 6, 2))
number("DG_Num", "8 x 3", HITS[-1] + 1, TGT + Vector((0, 1, 6)), cam2, "9cf05a", 2.0, 34, 2.2)
text_tag("DG_Venom", "VENOM", HITS[-1] + 10, Vector((0, RY0 + 1, RZ0 + 7.5)), cam2, "9cf05a", 52, 1.2)
text_tag("DG_Re", "RECHARGES IN 10 S", HITS[-1] + 28, Vector((0, RY0 + 1, RZ0 + 5.2)), cam2, "ffffff", 44, 0.9)
cuts([(1, cam1), (FIRE0 + 7, cam2)])
SCENE = {"name": "dgatling"}
