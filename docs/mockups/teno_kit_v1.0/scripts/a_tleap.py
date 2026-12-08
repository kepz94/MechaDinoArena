# Scene: HYDRAULIC LEAP (Chicken-Leg Rams) - fires through JUMP: the Teno sinks on the leg rams (the coils light up) and
# leaps 55 studs forward; the landing slams the tail: 10 damage within 12 studs, STUNNED 0.5 s (III). 2 charges (star).
import bpy, math, random
from mathutils import Vector
random.seed(71)
F0, F1 = 1, 140
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); tl = KIT["tleap"]
show_only("tleap")
DIST = 55.0
CROUCH, LAUNCH, LAND = 8, 26, 52
RLAND = Vector((16.0, DIST + 6.0, RZ0))
rroot.location = RLAND
def tpos(f):
    t = sstep(LAUNCH, LAND, f) if f < LAND else 1.0
    tt = 0 if f < LAUNCH else min(1.0, (f - LAUNCH) / (LAND - LAUNCH))
    return Vector((0, DIST * t, TZ + 18 * math.sin(math.pi * tt)))
for f in range(F0, F1 + 1):
    proot.location = tpos(f); proot.keyframe_insert("location", frame=f)
def lean(f):
    return 12 * env(f, LAUNCH - 2, LAUNCH + 10, 3) - 10 * env(f, LAND - 10, LAND, 3) - 3 * env(f, LAND, LAND + 12, 2)
bake(PS["Torso"], "rotation_euler", 0, lambda f: rad(0.8 * math.sin(2 * math.pi * f / 48) + lean(f)), F0, F1)
bake(PS["Neck"], "rotation_euler", 0, lambda f: rad(-6 * env(f, CROUCH, LAUNCH, 4) + 8 * env(f, LAUNCH, LAND, 4)), F0, F1)
bake(PS["Head"], "rotation_euler", 0, lambda f: rad(1.0 * math.sin(2 * math.pi * f / 48 - 1.2)), F0, F1)
idle_tail(PS, F0, F1, extra=lambda f, k: (-4 * env(f, LAUNCH, LAND - 4, 4) + 9 * env(f, LAND - 3, LAND + 8, 2), 0), amp=0.6)
t_walk(F0, F1, crouch=lambda f: 0.9 * sstep(CROUCH, LAUNCH - 2, f) * (1 - sstep(LAUNCH - 1, LAUNCH + 3, f)) - 0.25 * env(f, LAUNCH + 2, LAND - 6, 4)
       + 0.6 * pulse(f, LAND, 1, 6), rear=lambda f: -10 * env(f, LAUNCH + 2, LAND - 4, 4))
HIT = LAND + 1
r_idle(F0, F1, lean=lambda f: -16 * pulse(f, HIT, 1, 6), head=lambda f: 18 * pulse(f, HIT, 1, 6))
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.9 * pulse(f, HIT, 1, 5) + 0.3 * env(f, HIT, HIT + 14, 2) * (0.5 + 0.5 * math.sin(f * 1.7)))
    skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0); skey("p_flash", f, 0.0); skey("p_stun", f, 0.0)
    mkey(tl["coil"], f, 1.5 + 8 * sstep(CROUCH, LAUNCH, f) * (1 - sstep(LAUNCH + 2, LAUNCH + 16, f)) + 14 * pulse(f, LAUNCH, 1, 4) + 6 * pulse(f, LAND, 1, 4))
scn["r_glowcol"] = (1.0, 0.85, 0.3)
M_Y = emit_mat("FX_LeapBurst", (1.0, 0.82, 0.3, 1), 4.0)
for side in (1, -1):
    flash_fx(f"TL_Launch{side}", LAUNCH, Vector((side * 2.2, 0.4, 1.2)), (1.0, 0.85, 0.35, 1), 2.4, 16, 6)
for k in range(10):
    a = 2 * math.pi * k / 10
    puff(f"TL_LDust{k}", LAUNCH, Vector((math.cos(a) * 3.6, math.sin(a) * 3.6 - 1.0, 0.4)), (0.75, 0.66, 0.5), 0.6, 2.6, 22, Vector((math.cos(a) * 3, math.sin(a) * 3, 0.8)), 0.7)
speed_lines("TL_SL", LAUNCH + 2, LAND - 2, lambda f: tpos(f) + Vector((0, -2, -2)), n=2, spread=(2.5, 5), zr=(0, 6))
# landing tail slam
SL = Vector((0, DIST - 14.0, 0.1))
ring_fx("TL_Slam", LAND, 18, Vector((0, DIST + 2, 0.1)), 0.5, 12.0, emit_mat("FX_LeapRing", (1.0, 0.75, 0.25, 1), 4.0), 0.18)
flash_fx("TL_SlamFlash", LAND, SL + Vector((0, 0, 0.5)), (1.0, 0.8, 0.35, 1), 3.0, 16, 6)
for k in range(14):
    a = 2 * math.pi * k / 14
    puff(f"TL_Dust{k}", LAND + 1, Vector((math.sin(a) * 5, DIST + 2 + math.cos(a) * 5, 0.4)), (0.75, 0.66, 0.5), 0.8, 3.2, 26, Vector((math.sin(a) * 4, math.cos(a) * 4, 1.2)), 0.75)
cam1 = mk_cam("Cam1_Crouch", 30)
cam_path(cam1, [(1, (32, -8, 10), (0, 1, 6)), (LAUNCH, (30, -6, 10), (0, 1, 6))], (1, LAUNCH))
cam2 = mk_cam("Cam2_Leap", 22)
cam_path(cam2, [(LAUNCH + 1, (52, 16, 18), (0, 18, 12)), (LAND - 4, (54, 42, 18), (0, 46, 9)), (F1, (46, 56, 16), (0, DIST + 4, 6))], (LAUNCH + 1, F1),
         shake_fn=lambda f: 0.2 * pulse(f, LAND, 1, 4))
number("TL_Num", "10", HIT + 1, RLAND + Vector((0, 0, 3.4)), cam2, "ff8a3c", 2.5, 30, 2.2)
text_tag("TL_Stun", "STUNNED 0.5 S", HIT + 4, RLAND + Vector((0, 0, 6.6)), cam2, "ffd23c", 44, 1.0)
text_tag("TL_Dist", "55 STUDS", LAUNCH + 8, Vector((0, 26, 26)), cam2, "ffffff", 30, 1.1)
text_tag("TL_Charges", "2 CHARGES", LAND + 34, Vector((0, DIST - 8, 18)), cam2, "ffe27a", 50, 1.0)
cuts([(1, cam1), (LAUNCH + 1, cam2)])
SCENE = {"name": "tleap"}
