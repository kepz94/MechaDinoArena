# Scene: DASH (Storm Core) - violet lightning crackles between the shoulder coils and the belly capacitor, then the
# Therizino jolts 50 studs (full power) leaving afterimages and a lightning trail; three charges, back in 3 s each.
import bpy, math, random
from mathutils import Vector
random.seed(41)
F0, F1 = 1, 140
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); zg = KIT["zgrapple"]
show_only("zgrapple")
rroot.location = (-30.0, 56.0, RZ0); rroot.rotation_euler.z = rad(230)
P = [Vector((0, -22, 0)), Vector((0, 28, 0)), Vector((45, 28, 0)), Vector((12, -8, 0))]
J = [22, 64, 102]
DUR = 4
def root_xy(f):
    p = P[0]
    for i, j in enumerate(J):
        if f >= j: p = P[i].lerp(P[i + 1], min(1.0, (f - j) / DUR))
    return p
bake(proot, "location", 0, lambda f: root_xy(f).x, F0, F1)
bake(proot, "location", 1, lambda f: root_xy(f).y, F0, F1)
def charge(f): return max(env(f, j - 12, j + 1, 4) for j in J)
p_idle(F0, F1, lean=lambda f: 8 * charge(f) - sum(10 * pulse(f, j + DUR, 1, 6) for j in J))
z_walk(F0, F1, crouch=lambda f: 0.35 * charge(f) + sum(0.3 * pulse(f, j + DUR, 1, 5) for j in J), arms=lambda f: 15 * charge(f))
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.0); skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0); skey("p_flash", f, 0.0); skey("p_stun", f, 0.0)
    mkey(zg["glow"], f, 2.5 + 8 * charge(f) * (0.6 + 0.4 * math.sin(f * 2.3)) + sum(12 * pulse(f, j, 1, 4) for j in J))
M_BOLT = emit_mat("FX_StormBolt", (0.75, 0.55, 1.0, 1), 14.0, False)
M_GHOST = emit_mat("FX_StormGhost", (0.7, 0.55, 1.0, 1), 3.0, True, fresnel=True)
arms_ = zg["coils"]
for i, j in enumerate(J):
    # charge: bolts coil -> coil, coil -> core
    for c, (top, arm) in enumerate(arms_):
        bolt_flipbook(f"ZG_Arc{i}_{c}", j - 12, j - 1, lambda f, top=top, arm=arm: (world_of(top, arm, f), world_of(zg["core"], PS["Torso"], f)),
                      M_BOLT, 0.05, n=7, jit=0.6, every=1)
    bolt_flipbook(f"ZG_ArcX{i}", j - 10, j - 1, lambda f: (world_of(arms_[0][0], arms_[0][1], f), world_of(arms_[1][0], arms_[1][1], f)),
                  M_BOLT, 0.04, n=7, jit=0.7, every=2)
    # jolt: lightning along the path + three afterimages
    a, b = P[i] + Vector((0, 0, ZZ + 2)), P[i + 1] + Vector((0, 0, ZZ + 2))
    bolt_flipbook(f"ZG_Path{i}", j, j + DUR + 3, lambda f, a=a, b=b: (a, b), M_BOLT, 0.09, n=12, jit=1.6, every=1)
    bolt_flipbook(f"ZG_Path{i}b", j + 1, j + DUR + 2, lambda f, a=a, b=b: (a + Vector((0, 0, 3)), b + Vector((0, 0, -2))), M_BOLT, 0.06, n=10, jit=1.2, every=1)
    for k in range(1, 4):
        g = ghost_mesh(f"ZG_Ghost{i}_{k}", j + k, M_GHOST)
        key_scale(g, 1, 0); key_scale(g, j + k - 1, 0); key_scale(g, j + k, 1.0); key_scale(g, j + k + 12, 1.0); key_scale(g, j + k + 13, 0)
        key_color(g, j + k, (1, 1, 1, 0.75)); key_color(g, j + k + 12, (1, 1, 1, 0))
    flash_fx(f"ZG_Go{i}", j, P[i] + Vector((0, 0, ZZ)), (0.8, 0.6, 1.0, 1), 5, 14, 5)
    land = P[i + 1] + Vector((0, 0, 0.1))
    ring_fx(f"ZG_Shock{i}", j + DUR, 16, land, 1.0, 16.0, emit_mat("FX_StormRing", (0.75, 0.55, 1.0, 1), 4.0), 0.18)
    for k in range(8):
        spark(f"ZG_Spark{i}_{k}", j + DUR, land + Vector((0, 0, 1)), Vector((random.uniform(-9, 9), random.uniform(-9, 9), random.uniform(3, 9))), 10, (0.85, 0.7, 1.0, 1), 12, 0.08)
scn.frame_set(1)
cam1 = mk_cam("Cam1_Coils", 30)
cam_path(cam1, [(1, (16, -6, 26), (0, -18, 13)), (J[0] - 1, (13, -4, 24), (0, -18, 12))], (1, J[0] - 1))
cam2 = mk_cam("Cam2_Wide", 22)
cam_path(cam2, [(J[0], (62, -40, 44), (14, 16, 6)), (F1, (66, -24, 46), (14, 16, 6))], (J[0], F1),
         shake_fn=lambda f: 0.12 * max(pulse(f, j + DUR, 1, 3) for j in J))
text_tag("ZG_Dist", "50 STUDS", J[0] + 8, (P[0] + P[1]) / 2 + Vector((-6, 0, 10)), cam2, "c8a8ff", 40, 1.6)
text_tag("ZG_Ch", "3 CHARGES", J[1] + 6, (P[1] + P[2]) / 2 + Vector((0, 0, 12)), cam2, "ffffff", 40, 1.6)
text_tag("ZG_Back", "BACK IN 3 S", J[2] + 10, (P[2] + P[3]) / 2 + Vector((0, 0, 12)), cam2, "ffd23c", 34, 1.5)
cuts([(1, cam1), (J[0], cam2)])
SCENE = {"name": "zgrapple"}
