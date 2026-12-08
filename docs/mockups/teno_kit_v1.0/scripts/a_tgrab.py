# Scene: TAIL GRAB & FLING (Pincer Tail) - the jaws open, the tail swings round and clamps the raptor, whips it up over
# the back and flings it 45 studs ahead: 8 damage, STUNNED 1 s, and the crash hits everything within 8 studs (star).
import bpy, math, random
from mathutils import Vector, Euler
random.seed(21)
F0, F1 = 1, 140
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); tg = KIT["tgrab"]
show_only("tgrab")
OPEN, SWING, CLAMP, WHIP, REL, LAND = 8, 20, 34, 38, 56, 82
def yaw(f, k):
    return 7.0 * sstep(SWING, CLAMP - 2, f) * (1 - sstep(WHIP, REL - 4, f))
def pitch(f, k):
    up = -3.0 * sstep(SWING, CLAMP - 2, f) * (1 - sstep(WHIP, WHIP + 6, f))
    whip = -15.0 * sstep(WHIP, REL, f) * (1 - sstep(REL + 6, REL + 34, f))
    return up + whip
bake(PS["Torso"], "rotation_euler", 0, lambda f: rad(0.8 * math.sin(2 * math.pi * f / 48) - 4 * env(f, WHIP, REL + 8, 6)), F0, F1)
bake(PS["Neck"], "rotation_euler", 0, lambda f: rad(1.2 * math.sin(2 * math.pi * f / 48 - 0.6) + 6 * env(f, WHIP, REL + 8, 6)), F0, F1)
bake(PS["Head"], "rotation_euler", 0, lambda f: rad(1.0 * math.sin(2 * math.pi * f / 48 - 1.2)), F0, F1)
bake(PS["Torso"], "rotation_euler", 2, lambda f: rad(-6 * env(f, SWING, REL, 8)), F0, F1)
idle_tail(PS, F0, F1, extra=lambda f, k: (pitch(f, k), yaw(f, k)), amp=0.4)
t_walk(F0, F1, crouch=lambda f: 0.25 * env(f, WHIP - 4, REL + 6, 6))
def jaw(f):
    return 30 * sstep(OPEN, OPEN + 8, f) * (1 - sstep(CLAMP, CLAMP + 2, f)) - 14 * env(f, CLAMP, REL, 2) + 30 * env(f, REL, REL + 30, 3)
for hv, s in tg["jaws"]:
    z0 = hv.rotation_euler.z
    bake(hv, "rotation_euler", 2, lambda f, s=s, z0=z0: z0 + s * rad(jaw(f)), F0, F1)
for f in range(F0, F1 + 1):
    mkey(tg["glow"], f, 2.5 + 6 * env(f, OPEN, CLAMP, 4) + 10 * pulse(f, CLAMP, 1, 4) + 6 * env(f, CLAMP, REL, 2))
# where the tip is, every frame
TIP = {f: world_of(tg["tip"], PS["Tail5"], f) for f in range(F0, F1 + 1)}
t34 = TIP[CLAMP]
R_AT = Vector((t34.x, t34.y, RZ0))
yaw_r = math.atan2(-(0 - R_AT.x), (0 - R_AT.y))
rroot.rotation_mode = 'XYZ'
LANDP = Vector((0.0, 50.0, RZ0))
RP = {}
for f in range(F0, F1 + 1):
    if f <= CLAMP:
        p = R_AT; rot = (0, 0, yaw_r)
    elif f <= REL:
        p = TIP[f] + Vector((0, 0, -0.2)); rot = (rad(-120 * sstep(CLAMP, REL, f)), 0, yaw_r + rad(80 * sstep(CLAMP, REL, f)))
    elif f <= LAND:
        t = (f - REL) / (LAND - REL); a = TIP[REL] + Vector((0, 0, -0.2))
        p = a.lerp(LANDP, t) + Vector((0, 0, 22 * math.sin(math.pi * t)))
        rot = (rad(-120 - 300 * t), 0, yaw_r + rad(80 + 100 * t))
    else:
        t = sstep(LAND, LAND + 10, f)
        p = LANDP; rot = (rad(-60 * (1 - t)), 0, rad(180) * t + (yaw_r + rad(180)) * (1 - t))
    rroot.location = p; rroot.rotation_euler = rot; RP[f] = Vector(p)
    rroot.keyframe_insert("location", frame=f); rroot.keyframe_insert("rotation_euler", frame=f)
r_idle(F0, F1, run=lambda f: env(f, CLAMP, LAND, 2), per=5.0, head=lambda f: 10 * env(f, CLAMP, LAND, 3))
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.9 * pulse(f, CLAMP, 1, 3) + 0.9 * pulse(f, LAND, 1, 4)); skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0)
    skey("p_flash", f, 0.0); skey("p_stun", f, 0.0)
scn["r_glowcol"] = (1.0, 0.7, 0.2)
# FX: clamp flash, a streak while it flies, the crash
flash_fx("TG_ClampFlash", CLAMP, t34, (1.0, 0.75, 0.25, 1), 2.0, 16, 5)
for k in range(8):
    spark(f"TG_ClampSpark{k}", CLAMP, t34, Vector((random.uniform(-5, 5), random.uniform(-5, 5), random.uniform(1, 7))), 8, (1.0, 0.75, 0.3, 1), 12)
M_DUST = kmat("FX_Dust", "b59a6e", 0.0, 0.9)
ring_fx("TG_Crash", LAND, 18, LANDP - Vector((0, 0, RZ0 - 0.15)), 0.5, 8.0, emit_mat("FX_CrashRing", (1.0, 0.7, 0.25, 1), 4.0), 0.12)
flash_fx("TG_LandFlash", LAND, LANDP + Vector((0, 0, -3.5)), (1.0, 0.8, 0.4, 1), 3.0, 14, 6)
for k in range(10):
    a = 2 * math.pi * k / 10
    puff(f"TG_Dust{k}", LAND, LANDP + Vector((math.cos(a) * 2, math.sin(a) * 2, -RZ0 + 0.5)), (0.72, 0.62, 0.45), 0.6, 2.6, 24, Vector((math.cos(a) * 2.5, math.sin(a) * 2.5, 1.2)), 0.7)
cam1 = mk_cam("Cam1_Grab", 30)
cam_path(cam1, [(1, (44, -20, 22), (6, -24, 8)), (REL - 4, (40, -12, 24), (4, -18, 11))], (1, REL - 4))
cam2 = mk_cam("Cam2_Fling", 28)
cam_path(cam2, [(REL - 3, (34, -10, 6), (0, 0, 0)), (LAND, (30, -22, 8), (0, 0, 0)), (F1, (28, -26, 6), (0, 0, -1))], (REL - 3, F1), follow=lambda f: RP[f],
         shake_fn=lambda f: 0.15 * pulse(f, LAND, 1, 4))
number("TG_Num", "8", LAND + 1, LANDP + Vector((0, 0, 3.2)), cam2, "ff5a3c", 2.5, 30, 2.4)
text_tag("TG_Stun", "STUNNED", LAND + 4, LANDP + Vector((0, 0, 6.2)), cam2, "ffd23c", 44, 1.2)
text_tag("TG_Fling", "45 STUDS", REL + 6, Vector((0, 20, 26)), cam2, "ffffff", 26, 1.1)
cuts([(1, cam1), (REL - 3, cam2)])
SCENE = {"name": "tgrab"}
