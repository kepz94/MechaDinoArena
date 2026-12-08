# Scene: SHIELD ARMOR (Shield Mane) - the mane fins light and throw up a purple energy shield for 12 s: it blocks the
# next 4 hits completely and each blocked hit slows every enemy within 15 studs 40% for 4 s; when it ends it bursts
# 12 studs around (star).
import bpy, math, random
from mathutils import Vector
random.seed(81)
F0, F1 = 1, 140
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); ta = KIT["tmud"]
show_only("tmud")
RY0 = 27.0
rroot.location = (0.8, RY0, RZ0)
ON, UP = 10, 22
HITS = [36, 54, 72, 90]
END = 108
def lunge(f):
    return sum(3.0 * (sstep(h - 6, h, f) - sstep(h + 1, h + 8, f)) for h in HITS)
bake(rroot, "location", 1, lambda f: RY0 - lunge(f) + 1.5 * pulse(f, END, 1, 6), F0, F1)
r_idle(F0, F1, lean=lambda f: sum(-12 * env(f, h - 6, h + 4, 3) for h in HITS), head=lambda f: sum(-10 * env(f, h - 6, h, 2) + 16 * pulse(f, h, 1, 5) for h in HITS),
       jaw=lambda f: sum(-30 * env(f, h - 5, h + 1, 2) for h in HITS))
p_idle(F0, F1, lean=lambda f: 2 * env(f, ON, UP, 4), neck=lambda f: -6 * env(f, ON, UP + 6, 6))
t_walk(F0, F1, crouch=lambda f: 0.2 * env(f, ON, END, 6))
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.75 * max([pulse(f, h, 1, 4) for h in HITS] + [pulse(f, END, 1, 5)]) + 0.3 * env(f, HITS[0], F1, 4))
    skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0); skey("p_flash", f, 0.0); skey("p_stun", f, 0.0)
    mkey(ta["glow"], f, 2.0 + 6 * env(f, ON, END, 4) + 8 * max(pulse(f, h, 1, 3) for h in HITS) + 12 * pulse(f, END, 1, 4))
scn["r_glowcol"] = (0.65, 0.35, 1.0)
C = Vector((0, 1.2, TZ - 0.6))
DR = 14.0
M_DOME = emit_mat("FX_ShieldDome", (0.6, 0.35, 1.0, 1), 2.6, True, True, "voronoi_edges")
dome = fxobj("TA_Dome", ico_mesh("TADomeM", 1.0, 3), M_DOME)
dome.location = C
key_scale(dome, 1, 0); key_scale(dome, ON + 1, 0)
for f in range(ON + 2, END + 1):
    s = DR * back_ease(ON + 2, UP, f) * (1 + 0.015 * math.sin(f * 0.8)) + 0.4 * max(pulse(f, h, 1, 3) for h in HITS)
    dome.scale = (s, s * 1.25, s * 0.78); dome.keyframe_insert("scale", frame=f)
    key_color(dome, f, (1, 1, 1, 0.32 + 0.35 * max(pulse(f, h, 1, 3) for h in HITS)))
key_scale(dome, END + 1, 0)
M_RING = emit_mat("FX_ShieldSlow", (0.6, 0.35, 1.0, 1), 3.2)
for i, h in enumerate(HITS):
    contact = C + Vector((0.6, DR * 1.25 * 0.97, 2.0))
    flash_fx(f"TA_Block{i}", h, contact, (0.75, 0.5, 1.0, 1), 2.6, 18, 6)
    for k in range(8):
        spark(f"TA_Spark{i}_{k}", h, contact, Vector((random.uniform(-5, 5), random.uniform(0, 6), random.uniform(-1, 6))), 8, (0.8, 0.55, 1.0, 1), 12)
    ring_fx(f"TA_Slow{i}", h + 1, 16, Vector((0, 1.2, 0.12)), 1.0, 15.0, M_RING, 0.14)
ring_fx("TA_Burst", END, 18, Vector((0, 1.2, 0.15)), 1.0, 12.0, emit_mat("FX_ShieldBurst", (0.75, 0.45, 1.0, 1), 4.5), 0.3)
flash_fx("TA_BurstFlash", END, C + Vector((0, 0, 1.5)), (0.75, 0.5, 1.0, 1), 7.0, 14, 8)
for k in range(16):
    spark(f"TA_Shard{k}", END, C + Vector((random.uniform(-6, 6), random.uniform(-6, 8), random.uniform(0, 8))),
          Vector((random.uniform(-9, 9), random.uniform(-9, 9), random.uniform(2, 9))), 12, (0.8, 0.55, 1.0, 1), 12, 0.1)
cam1 = mk_cam("Cam1_Shield", 26)
cam_path(cam1, [(1, (34, 30, 18), (0, 6, 7)), (END - 6, (36, 22, 20), (0, 6, 7))], (1, END - 6),
         shake_fn=lambda f: 0.08 * max(pulse(f, h, 1, 3) for h in HITS))
cam2 = mk_cam("Cam2_Burst", 24)
cam_path(cam2, [(END - 5, (-34, 32, 28), (0, 6, 4)), (F1, (-36, 28, 26), (0, 6, 4))], (END - 5, F1), shake_fn=lambda f: 0.2 * pulse(f, END, 1, 4))
for i, h in enumerate(HITS):
    text_tag(f"TA_Tag{i}", f"BLOCKED {i + 1}/4", h + 1, Vector((3, 12, 15.5)), cam1, "c9a6ff", 15, 1.0)
text_tag("TA_SlowTag", "SLOWED 40%", HITS[0] + 6, Vector((-2, RY0 - 2, 13)), cam1, "ffd23c", 70, 0.9)
text_tag("TA_BurstTag", "BURST 12 STUDS", END + 3, Vector((0, 4, 22)), cam2, "c9a6ff", 40, 1.0)
cuts([(1, cam1), (END - 5, cam2)])
SCENE = {"name": "tmud"}
