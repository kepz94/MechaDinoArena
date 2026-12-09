# Scene: FEATHER SHED (Flank Plates) - stunned and held, the troodon blasts its flank plates off: the stun / pin / snare /
# daze breaks, it is immune to them for 1.4 s, and (star) every enemy within 20 studs is pushed 20 studs away and slowed
# 25% for 2 s. The plates grow back. Recharges in 17.7 s.
import bpy, math, random
from mathutils import Vector
random.seed(61)
F0, F1 = 1, 130
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); of = KIT["oshed"]
show_only("oshed")
RY0 = 11.0
PRESS = 34
BURST = PRESS + 4
BACK = 12
REGROW = BURST + 52
rroot.rotation_euler.z = rad(180)
bake(rroot, "location", 1, lambda f: RY0 + 20.0 * (1 - (1 - sstep(BURST, BURST + BACK, f)) ** 2), F0, F1)
rroot.location.x = 0.0; rroot.location.z = RZ0
stunned = lambda f: 1.0 - sstep(BURST - 1, BURST + 1, f)
p_idle(F0, F1, lean=lambda f: 6 * stunned(f) * (0.6 + 0.4 * math.sin(f * 0.9)) - 8 * pulse(f, BURST, 1, 6),
       neck=lambda f: 8 * stunned(f), head=lambda f: 8 * stunned(f) * math.sin(f * 0.5) - 6 * pulse(f, BURST, 1, 6))
d_walk(F0, F1, crouch=lambda f: 0.35 * stunned(f) + 0.3 * pulse(f, BURST, 1, 5))
r_idle(F0, F1, lean=lambda f: 10 * stunned(f) - 18 * pulse(f, BURST + 1, 1, 8), head=lambda f: -10 * stunned(f) + 16 * pulse(f, BURST + 1, 1, 8),
       jaw=lambda f: -20 * stunned(f))
no_hooks(F0, F1)
for f in range(F0, F1 + 1):
    mkey(of["glow"], f, 2.5 + 6 * env(f, PRESS - 2, BURST, 2) + 14 * pulse(f, BURST, 1, 6) + 6 * pulse(f, REGROW, 3, 8))
# stun stars over the head until the burst
M_STAR = emit_mat("FX_ShedStar", (1.0, 0.85, 0.3, 1), 6.0)
for k in range(4):
    st = fxobj(f"OF_Star{k}", ico_mesh("OFStarM", 0.2, 1), M_STAR)
    key_scale(st, 1, 1.0)
    for f in range(F0, BURST + 1, 2):
        a = f * 0.25 + k * math.pi / 2
        hp = world_of(Vector((0, 5.8, 4.3)), PS["Head"], f)
        keyed_world(st, f, hp + Vector((math.cos(a) * 1.0, math.sin(a) * 1.0, 0.25 * math.sin(f * 0.4))))
    key_scale(st, BURST, 1.0); key_scale(st, BURST + 1, 0)
# the plates blast off: each flank stack flies out, tumbling, and fades; the rails grow new ones
M_Y = (1.0, 0.82, 0.35, 1)
for st, s in of["stacks"]:
    side = "L" if s > 0 else "R"
    fly = fly_copy(st, f"OF_Fly{side}", BURST, REGROW)
    P0 = world_of(Vector((s * 1.25, 0.4, 0.9)), PS["Torso"], BURST)
    for f in range(F0, F1 + 1):
        t = max(0, f - BURST) / 24.0
        keyed_world(fly, f, P0 + Vector((s * 14 * t, 4 * t, 6 * t - 9 * t * t)) if f >= BURST else P0)
        fly.rotation_euler.y = rad(s * 260 * min(t, 1.2)); fly.keyframe_insert("rotation_euler", index=1, frame=f)
        key_scale(fly, f, max(0.0, 1.0 - sstep(BURST + 14, BURST + 24, f)) if f >= BURST else 1.0)
    for c in [st] + list(st.children_recursive):
        if c.type == 'MESH':
            for f in (1, BURST):
                c.scale = (1, 1, 1); c.keyframe_insert("scale", frame=f)
            for f in range(REGROW, REGROW + 10):
                c.scale = (sstep(REGROW, REGROW + 9, f),) * 3; c.keyframe_insert("scale", frame=f)
CORE = Vector((0, 0.6, ZZ + 0.9))
flash_fx("OF_Burst", BURST, CORE, M_Y, 5.0, 18, 7)
ring_fx("OF_Shock", BURST, 14, Vector((0, 0.6, 0.35)), 1.0, 20.0, emit_mat("FX_ShedRing", M_Y, 5.0), 0.22)
ring_fx("OF_Shock2", BURST + 2, 12, CORE, 1.0, 9.0, emit_mat("FX_ShedRing2", (1, 1, 1, 1), 4.0), 0.08, axis='Y')
for k in range(24):
    a = random.uniform(0, 2 * math.pi)
    spark(f"OF_Q{k}", BURST, CORE, Vector((math.cos(a) * 14, math.sin(a) * 14, random.uniform(2, 8))), 14, M_Y, 10, 0.07)
# immunity glint round the body for 1.4 s (34 frames)
shell = fxobj("OF_Shell", ico_mesh("OFShellM", 1.0, 3), emit_mat("FX_ShedShell", M_Y, 1.0, fresnel=True))
shell.location = Vector((0, 1.0, ZZ + 0.6)); shell.scale = (3.0, 6.0, 5.0)
key_scale(shell, 1, 0); key_scale(shell, BURST, 0)
for f in range(BURST + 1, BURST + 35):
    shell.scale = Vector((3.0, 6.0, 5.0)) * (1.0 + 0.04 * math.sin(f * 0.6)); shell.keyframe_insert("scale", frame=f)
key_scale(shell, BURST + 35, 0)
cam1 = mk_cam("Cam1_Held", 28)
cam_path(cam1, [(1, (18, -4, ZZ + 4), (0, 4.5, ZZ + 1)), (BURST + 6, (19, -3, ZZ + 5), (0, 4.5, ZZ + 1))], (1, BURST + 6),
         shake_fn=lambda f: 0.3 * pulse(f, BURST, 1, 5))
cam2 = mk_cam("Cam2_Push", 24)
cam_path(cam2, [(BURST + 7, (30, -18, 22), (0, 10, 3)), (F1, (32, -12, 22), (0, 12, 3))], (BURST + 7, F1))
text_tag("OF_Stun", "STUNNED + HELD", 6, Vector((-3, 4, ZZ + 5.0)), cam1, "ffd23c", PRESS - 8, 0.8)
text_tag("OF_Brk", "STUN BROKEN", BURST + 2, Vector((0, 1, ZZ + 7.5)), cam1, "ffffff", 26, 1.1)
text_tag("OF_Imm", "IMMUNE 1.4 S", BURST + 10, Vector((0, 1, ZZ + 8.5)), cam2, "ffd25a", 50, 1.4)
text_tag("OF_Push", "PUSHED 20, SLOWED 25% 2 S", BURST + 20, Vector((0, RY0 + 20, RZ0 + 9)), cam2, "ffffff", 60, 1.3)
cuts([(1, cam1), (BURST + 7, cam2)])
SCENE = {"name": "oshed"}
