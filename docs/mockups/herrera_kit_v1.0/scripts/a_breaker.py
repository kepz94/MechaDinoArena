# Scene: STUN BREAKER - pinned and stunned under a raptor, the Herrera hits the button: the tesla coils charge,
# arcs jump between the orbs, then a discharge blasts the raptor off and breaks the stun.
import bpy, math, random
from mathutils import Vector
random.seed(61)
F0, F1 = 1, 120
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); sb = KIT["breaker"]
show_only("breaker")
CH, BOOM = 30, 44
RON = Vector((0.0, -5.8, RZ0 + 4.2))   # pins the hips; the raptor head stays clear of the coils
def RP(f):
    if f < BOOM: return RON + Vector((0, 0, 0.25 * math.sin(f * 0.8)))
    t = min(1.0, (f - BOOM) / 18); p = RON.lerp(Vector((-4.0, -20.0, RZ0)), 1 - (1 - t) ** 2); p.z += 6 * math.sin(math.pi * t) * (1 - t * 0.3); return p
rroot.rotation_euler.z = 0.0
bake(rroot, "location", None, RP, F0, F1)
bake(rroot, "rotation_euler", 0, lambda f: rad(-30) * env(f, F0, BOOM, 2) + rad(-50) * env(f, BOOM, BOOM + 16, 3), F0, F1)
r_idle(F0, F1, jaw=lambda f: -40 * env(f, F0, BOOM, 3) + 10 * math.sin(f * 0.9) * env(f, F0, BOOM, 3), lean=lambda f: 20 * env(f, F0, BOOM, 3))
scn["r_glowcol"] = (0.5, 0.95, 1.0)
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.9 * pulse(f, BOOM, 1, 6)); skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0)
    skey("p_stun", f, 0.0 + 0.0 * f); skey("p_flash", f, 0.0)
    mkey(sb["volt"], f, 4.0 + 10 * sstep(CH, BOOM, f) * (1 - sstep(BOOM + 2, BOOM + 6, f)) + 30 * pulse(f, BOOM, 1, 3))
p_idle(F0, F1, lean=lambda f: -8 * env(f, F0, BOOM, 3) + 6 * pulse(f, BOOM, 1, 5), neck=lambda f: -14 * env(f, F0, BOOM, 3), head=lambda f: -10 * env(f, F0, BOOM, 3))
h_run(F0, F1, crouch=lambda f: 0.7 * env(f, F0, BOOM + 2, 3))
bake(proot, "location", 2, lambda f: PZ0 - 1.2 * env(f, F0, BOOM + 2, 3), F0, F1)
# stun stars over the Herrera's head until the break
M_STAR = emit_mat("FX_StunStar", (1.0, 0.85, 0.3, 1), 8.0)
for k in range(4):
    st = fxobj(f"SB_Star{k}", ico_mesh("StarM", 0.2, 1), M_STAR)
    key_scale(st, 1, 1.0)
    for f in range(F0, BOOM + 1):
        a = 2 * math.pi * k / 4 + f * 0.3
        st.location = Vector((math.cos(a) * 1.3, 6.2 + math.sin(a) * 1.3, PZ0 + 1.5)); st.keyframe_insert("location", frame=f)
    key_scale(st, BOOM, 1.0); key_scale(st, BOOM + 1, 0)
# arcs between the two orbs while charging, then bolts into the raptor at the discharge
M_ARC = emit_mat("FX_TeslaArc", (0.75, 0.97, 1.0, 1), 10.0)
ORB = {}
for f in range(CH, BOOM + 8):          # all frame_set work first, before any FX object exists (Blender 5.3 crashed otherwise)
    scn.frame_set(f); ORB[f] = [o.matrix_world.translation.copy() for o in sb["tops"]]
def orbs(f): return ORB[f]
bolt_flipbook("SB_Arc", CH, BOOM - 1, lambda f: tuple(orbs(f)), M_ARC, 0.03, n=7, jit=0.3)
def to_raptor(i):
    def fn(f):
        o = orbs(f)[i]; r = RP(f) + Vector((random.uniform(-1, 1), random.uniform(-1, 1), random.uniform(0, 2)))
        return (o, r)
    return fn
bolt_flipbook("SB_BoltL", BOOM, BOOM + 6, to_raptor(0), M_ARC, 0.05, n=9, jit=0.6)
bolt_flipbook("SB_BoltR", BOOM, BOOM + 6, to_raptor(1), M_ARC, 0.05, n=9, jit=0.6)
P = (orbs(BOOM)[0] + orbs(BOOM)[1]) / 2
flash_fx("SB_Boom", BOOM, P, (0.7, 0.97, 1.0, 1), 4.0, 24, 6)
ring_fx("SB_Ring", BOOM, 12, P, 0.5, 9.0, M_ARC, 0.08, 'Z', 1.0)
point_light("SB_Light", P + Vector((0, 0, 1)), (0.5, 0.9, 1.0), [(CH - 1, 0), (BOOM - 1, 3000), (BOOM, 30000), (BOOM + 6, 0)])
for k in range(16):
    spark(f"SB_Spark{k}", BOOM, P, Vector((random.uniform(-9, 9), random.uniform(-9, 9), random.uniform(2, 10))), 9, (0.6, 0.95, 1.0, 1), 14)
cam1 = mk_cam("Cam1_Pinned", 30)
cam_path(cam1, [(1, (19, 13, 11), (0, -1, 7.4)), (CH - 1, (16, 11, 10.5), (0, -1, 7.4))], (1, CH - 1))
cam2 = mk_cam("Cam2_Coils", 38)
PM = (ORB[CH][0] + ORB[CH][1]) / 2      # framed on the orbs themselves, low from the side, under the raptor's head
cam_path(cam2, [(CH, PM + Vector((5.6, 2.2, -0.7)), PM + Vector((0, 0, 0.35))), (BOOM - 1, PM + Vector((5.0, 2.0, -0.6)), PM + Vector((0, 0, 0.35)))], (CH, BOOM - 1))
cam3 = mk_cam("Cam3_Boom", 26)
cam_path(cam3, [(BOOM, (18, 8, 13), (0, -6, 8)), (F1, (19, 10, 12), (0, -6, 8))], (BOOM, F1), shake_fn=lambda f: 0.25 * pulse(f, BOOM, 1, 4))
text_tag("SB_Stunned", "STUNNED", 4, Vector((0, 6.0, PZ0 + 5.2)), cam1, "ffd23c", BOOM - 6, 1.0)
text_tag("SB_Free", "BREAK FREE", BOOM + 2, Vector((0, 2.0, PZ0 + 8.5)), cam3, "7fe9ff", 50, 1.3)
cuts([(1, cam1), (CH, cam2), (BOOM, cam3)])
SCENE = {"name": "breaker"}
