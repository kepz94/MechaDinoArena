# Scene: ANTIVENOM PUMP (Back Pump) - the Dilo is stunned, slowed and poisoned; the plunger primes and slams: every debuff
# clears (it works while stunned), +30 health, then 4 s immune to slows, stuns and blinds (full power): the raptor's roar
# bounces off. Recharges in 20 s.
import bpy, math, random
from mathutils import Vector
random.seed(52)
F0, F1 = 1, 140
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); dp = KIT["dpump"]
show_only("dpump")
RY0 = 26.0
rroot.location = (0.0, RY0, RZ0)
PRESS, JOLT, ROAR = 22, 37, 78
IMM1 = JOLT + 96
stunned = lambda f: 1.0 - sstep(JOLT, JOLT + 2, f)
p_idle(F0, F1, lean=lambda f: 6 * stunned(f) * (0.6 + 0.4 * math.sin(f * 0.9)) - 6 * pulse(f, JOLT, 1, 6),
       neck=lambda f: 10 * stunned(f), head=lambda f: 8 * stunned(f) * math.sin(f * 0.5) - 8 * pulse(f, JOLT, 1, 6),
       jaw=lambda f: -10 * pulse(f, JOLT, 1, 8))
d_walk(F0, F1, crouch=lambda f: 0.35 * stunned(f) + 0.2 * pulse(f, JOLT, 1, 5))
r_idle(F0, F1, head=lambda f: 14 * env(f, ROAR - 6, ROAR + 12, 4), jaw=lambda f: -28 * env(f, ROAR - 4, ROAR + 12, 4))
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.0); skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0)
    skey("p_flash", f, 0.9 * pulse(f, JOLT, 1, 6)); skey("p_stun", f, stunned(f))
    mkey(dp["glow"], f, 2.5 + 6 * env(f, PRESS, JOLT, 3) + 14 * pulse(f, JOLT, 1, 6) + 3 * env(f, JOLT, IMM1, 4) * (0.6 + 0.4 * math.sin(f * 0.6)))
scn["r_glowcol"] = (1.0, 0.6, 0.2)
# the plunger: rises while it primes, slams at the jolt
pl = dp["plunger"]; z0 = pl.location.z
for f in range(F0, F1 + 1):
    up = 0.55 * sstep(PRESS, JOLT - 2, f) * (1 - sstep(JOLT - 1, JOLT, f))
    pl.location.z = z0 + up - 0.12 * pulse(f, JOLT, 1, 4); pl.keyframe_insert("location", index=2, frame=f)
M_B = (0.35, 0.7, 1.0, 1)
PUMP = world_of(dp["c"] + Vector((0, 0, 1.2)), PS["Torso"], JOLT)
BODY = Vector((0, 1.5, ZZ + 1.5))
# the stun: little stars over the head until the jolt
M_STAR = emit_mat("FX_Star", (1.0, 0.85, 0.3, 1), 6.0)
for k in range(4):
    st = fxobj(f"DP_Star{k}", ico_mesh("DPStarM", 0.22, 1), M_STAR)
    key_scale(st, 1, 1.0)
    for f in range(F0, JOLT + 1, 2):
        a = f * 0.25 + k * math.pi / 2
        hp = world_of(Vector((0, 6.4, 7.6)), PS["Head"], f)
        keyed_world(st, f, hp + Vector((math.cos(a) * 1.1, math.sin(a) * 1.1, 0.3 * math.sin(f * 0.4))))
    key_scale(st, JOLT, 1.0); key_scale(st, JOLT + 1, 0)
# the jolt: blue flash, a ring rising round the body, the debuff tags pop off
flash_fx("DP_Jolt", JOLT, PUMP, M_B, 4.0, 18, 7)
for k in range(3):
    ring_fx(f"DP_Ring{k}", JOLT + k * 3, 14, Vector((0, 1.0, ZZ - 4 + k * 3)), 1.5, 5.5, emit_mat("FX_PumpRing", M_B, 5.0), 0.12)
for k in range(10):
    spark(f"DP_Sp{k}", JOLT, PUMP, Vector((random.uniform(-6, 6), random.uniform(-6, 6), random.uniform(4, 10))), 10, M_B, 12, 0.06)
# immunity: a faint blue shell round the body while it lasts
shell = fxobj("DP_Shell", ico_mesh("DPShellM", 1.0, 3), emit_mat("FX_PumpShell", M_B, 1.2, fresnel=True))
shell.location = Vector((0, 1.2, ZZ + 1.8)); shell.scale = (4.0, 7.5, 6.5)
key_scale(shell, 1, 0); key_scale(shell, JOLT, 0)
for f in range(JOLT + 1, IMM1 + 1):
    shell.scale = Vector((4.0, 7.5, 6.5)) * (1.0 + 0.03 * math.sin(f * 0.5)); shell.keyframe_insert("scale", frame=f)
    key_color(shell, f, (1, 1, 1, 0.35 + 0.25 * pulse(f, ROAR + 6, 1, 6)))
key_scale(shell, IMM1 + 1, 0)
# the raptor's roar hits the shell and bounces off
M_ROAR = emit_mat("FX_Roar", (1.0, 0.55, 0.2, 1), 4.0)
for k in range(3):
    ring_fx(f"DP_Roar{k}", ROAR + k * 3, 10, Vector((0, RY0 - 2 - k * 6, RZ0 + 3)), 1.5, 4.5, M_ROAR, 0.12, axis='Y')
flash_fx("DP_Block", ROAR + 7, Vector((0, 8.5, ZZ + 3)), M_B, 3.0, 14, 6)
cam1 = mk_cam("Cam1_Pump", 30)
cam_path(cam1, [(1, (12, -12, 18), (0, 0.5, ZZ + 4.0)), (JOLT + 4, (11, -11, 17.5), (0, 0.5, ZZ + 4.0))], (1, JOLT + 4),
         shake_fn=lambda f: 0.12 * pulse(f, JOLT, 1, 4))
cam2 = mk_cam("Cam2_Immune", 26)
cam_path(cam2, [(JOLT + 5, (26, 10, 15), (0, 9, 10)), (F1, (28, 16, 16), (0, 12, 10))], (JOLT + 5, F1))
text_tag("DP_Stun", "STUNNED", 4, Vector((-3.5, -1, ZZ + 6.2)), cam1, "ffd23c", JOLT - 3, 0.9)
text_tag("DP_Slow", "SLOWED", 8, Vector((-3.5, -1, ZZ + 5.0)), cam1, "8fd8ff", JOLT - 7, 0.8)
text_tag("DP_Pois", "POISONED", 12, Vector((-3.5, -1, ZZ + 3.8)), cam1, "9cf05a", JOLT - 11, 0.8)
text_tag("DP_Clear", "ALL CLEARED", JOLT + 6, Vector((0, 2, ZZ + 10)), cam2, "ffffff", 22, 1.3)
number("DP_Heal", "+30", JOLT + 8, Vector((0, 4, ZZ + 7)), cam2, "6fe36b", 2.0, 34, 2.4)
text_tag("DP_Imm", "IMMUNE 4 S", JOLT + 26, Vector((0, 2, ZZ + 8.5)), cam2, "4da3ff", 64, 1.3)
text_tag("DP_Blk", "BLOCKED", ROAR + 8, Vector((0, 13, ZZ + 3.5)), cam2, "ffffff", 36, 1.2)
cuts([(1, cam1), (JOLT + 5, cam2)])
SCENE = {"name": "dpump"}
