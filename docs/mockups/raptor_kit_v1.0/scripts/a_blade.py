# Scene: BLADE CLAWS - stalk, pounce, double slash (edge-lit arcs, sparks), bleed ticks
import bpy, bmesh, math, random
from mathutils import Matrix, Vector
random.seed(21)
F0, F1 = 1, 144
scn.frame_start, scn.frame_end = F0, F1
bl = build_blades()
R, rroot = raptor(); P, proot = pachy()
z0 = rroot.location.z
proot.location.y = 18.0; proot.location.x = 2.5; proot.rotation_euler.z = rad(90)

POUNCE = (44, 56); SL1 = 57; SL2 = 65; PUSH = (70, 86)
def jump(f):
    return sstep(POUNCE[0], POUNCE[1], f) * (1 - sstep(PUSH[0], PUSH[1], f) * 0.55)
def air(f):
    a = 0.0
    if POUNCE[0] <= f <= POUNCE[1]: a = math.sin(math.pi * (f - POUNCE[0]) / (POUNCE[1] - POUNCE[0]))
    if PUSH[0] <= f <= PUSH[1]: a = 0.55 * math.sin(math.pi * (f - PUSH[0]) / (PUSH[1] - PUSH[0]))
    return a
def crouch(f): return sstep(28, 42, f) * (1 - sstep(44, 47, f)) + 0.6 * sstep(84, 90, f) * (1 - sstep(110, 124, f))
def tuck(f): return air(f)
bake(rroot, "location", 1, lambda f: 10.2 * sstep(POUNCE[0], POUNCE[1], f) - 6.0 * sstep(PUSH[0], PUSH[1], f), F0, F1)
bake(rroot, "location", 2, lambda f: z0 + 0.05 * math.sin(2 * math.pi * f / 40) - 0.45 * crouch(f) + 5.4 * sstep(POUNCE[0], POUNCE[1], f) * (1 - sstep(PUSH[0], PUSH[1], f)) + 2.2 * air(f) + 0.15 * math.sin(f * 1.3) * env(f, 56, 70, 2), F0, F1)
bake(R["Torso"], "rotation_euler", 0, lambda f: rad(1.0 * math.sin(2 * math.pi * f / 40) - 8 * crouch(f) + 12 * env(f, 44, 52, 3) - 12 * env(f, 54, 72, 3)), F0, F1)
bake(R["Neck"], "rotation_euler", 0, lambda f: rad(-6 * crouch(f) + 4 * env(f, 44, 56, 4) + 6 * env(f, 100, 130, 8)), F0, F1)
bake(R["Head"], "rotation_euler", 0, lambda f: rad(1.2 * math.sin(2 * math.pi * f / 40) - 4 * crouch(f) + 10 * env(f, 100, 130, 8)), F0, F1)
bake(R["Head"], "rotation_euler", 2, lambda f: rad(3 * math.sin(2 * math.pi * f / 80) + 5 * math.sin(f * 0.9) * env(f, 104, 126, 4)), F0, F1)
bake(R["Jaw"], "rotation_euler", 0, lambda f: rad(-3 - 14 * env(f, 30, 44, 4) - 20 * env(f, 52, 70, 3) - 28 * env(f, 100, 130, 6)), F0, F1)
def arm_swing(f, t0):
    # wind back, then a fast downward rake through the target
    wind = sstep(t0 - 8, t0 - 2, f) * (1 - sstep(t0 - 1, t0 + 2, f))
    rake = sstep(t0 - 1, t0 + 2, f) * (1 - sstep(t0 + 6, t0 + 14, f))
    return -55 * wind + 40 * rake
bake(R["ArmR"], "rotation_euler", 0, lambda f: rad(4 * math.sin(2 * math.pi * f / 40) - 30 * crouch(f) * 0.6 - 30 * env(f, 44, 52, 3) + arm_swing(f, SL1)), F0, F1)
bake(R["ArmL"], "rotation_euler", 0, lambda f: rad(4 * math.sin(2 * math.pi * f / 40 + 1) - 30 * crouch(f) * 0.6 - 30 * env(f, 44, 52, 3) + arm_swing(f, SL2)), F0, F1)
for s in ("L", "R"):
    bake(R["Leg" + s], "rotation_euler", 0, lambda f: rad(14 * crouch(f) - 38 * tuck(f) + 40 * env(f, 53, 72, 3)), F0, F1)
    bake(R["Shin" + s], "rotation_euler", 0, lambda f: rad(-24 * crouch(f) + 50 * tuck(f) - 25 * env(f, 53, 72, 3)), F0, F1)
    bake(R["Foot" + s], "rotation_euler", 0, lambda f: rad(10 * crouch(f) - 20 * tuck(f)), F0, F1)
idle_tail(R, F0, F1, lambda f, k: (4 * crouch(f) - 6 * air(f) * k * 0.4, 6 * math.sin(f * 0.5 - k) * env(f, 56, 72, 3)))

# blade edges glint on the stalk, flare on each rake
for f in range(F0, F1 + 1):
    v = 4.0 + 2.0 * env(f, 26, 44, 6) + 9.0 * (pulse(f, SL1 - 1, 1, 4) + pulse(f, SL2 - 1, 1, 4))
    mkey(bl["edges"], f, v)

# ---- slash arcs: three crescents per rake, in the arm's swing plane, riding on the raptor ----
M_ARC = emit_mat("FX_SlashArc", (1.0, 0.55, 0.3, 1), 14.0)
def arc_mesh(name, R0, a0, a1, w):
    me = bpy.data.meshes.new(name); bm = bmesh.new(); n = 22; vs = []
    for i in range(n + 1):
        t = i / n; a = rad(a0 + (a1 - a0) * t)
        th = w * math.sin(math.pi * t) ** 0.8
        for r in (R0 - th, R0 + th * 0.3):
            vs.append(bm.verts.new((0, r * math.cos(a), r * math.sin(a))))
    for i in range(n):
        bm.faces.new((vs[2 * i], vs[2 * i + 1], vs[2 * i + 3], vs[2 * i + 2]))
    bm.to_mesh(me); bm.free(); return me
arcs = 0
for t0, side, s in ((SL1, "R", -1), (SL2, "L", 1)):
    sh = R["Arm" + side]
    for k, dx in enumerate((-0.22, 0.0, 0.22)):
        ob = fxobj(f"Arc{side}{k}", arc_mesh(f"ArcMesh{side}{k}", 3.3 + k * 0.18, 50, -80, 0.36), M_ARC)
        ob.parent = R["Torso"]
        ob.matrix_parent_inverse = Matrix.Identity(4)
        ob.location = Vector((s * 1.24 + dx, 3.7, -0.5)) - Vector((0, 0, 0))
        key_scale(ob, 1, 0); key_scale(ob, t0 - 1, 0); key_scale(ob, t0, 0.85); key_scale(ob, t0 + 2, 1.0); key_scale(ob, t0 + 7, 1.12)
        key_color(ob, t0, (1, 1, 1, 1)); key_color(ob, t0 + 3, (1, 1, 1, 0.8)); key_color(ob, t0 + 7, (1, 1, 1, 0))
        key_scale(ob, t0 + 8, 0)
        arcs += 1

# ---- impacts on the Pachy: sparks, flash, bleed ----
scn.frame_set(SL1)
hit_pts = []
for t0, dx in ((SL1, -0.6), (SL2, 0.6)):
    scn.frame_set(t0 + 1)
    chest = O["PACHY_Torso_body"].matrix_world.translation
    hp = Vector((dx * 0.8, chest.y - 2.25, chest.z - 0.4))
    hit_pts.append((t0 + 1, hp))
    fl = fxobj(f"HitFlash{t0}", ico_mesh("FlashMesh", 0.35, 2), emit_mat("FX_Flash", (1.0, 0.85, 0.55, 1), 16.0))
    fl.location = hp
    key_scale(fl, 1, 0); key_scale(fl, t0, 0); key_scale(fl, t0 + 1, 2.2); key_scale(fl, t0 + 3, 0.8); key_scale(fl, t0 + 5, 0)
    key_color(fl, t0 + 1, (1, 1, 1, 1)); key_color(fl, t0 + 5, (1, 1, 1, 0))
    for k in range(14):
        v = Vector((random.uniform(-7, 7), random.uniform(-12, -3), random.uniform(-2, 9)))
        spark(f"Spark{t0}_{k}", t0 + 1, hp, v, random.randint(6, 11), (1.0, 0.65, 0.3, 1), 14, 0.06)
scn.frame_set(1)
BLEED_TICKS = [SL1 + 12 + 12 * i for i in range(6)]
for i, ft in enumerate([SL1 + 2] + BLEED_TICKS):
    hp = hit_pts[0][1] if i % 2 == 0 else hit_pts[1][1]
    hp = hp + Vector((0, 0.35 * min(i, 3), 0))
    for k in range(5):
        v = Vector((random.uniform(-1.5, 1.5), random.uniform(-2.5, -0.5), random.uniform(0, 2.5)))
        spark(f"Bleed{i}_{k}", ft, hp + Vector((random.uniform(-.3, .3), 0, random.uniform(-.4, .4))), v, 12,
              (0.75, 0.05, 0.05, 1), 1.5, 0.09, 26)
skey("p_flash", 1, 0.0)
for ft, amp in [(SL1 + 1, 0.32), (SL2 + 1, 0.32)] + [(t, 0.16) for t in BLEED_TICKS]:
    skey("p_flash", ft - 1, 0.0); skey("p_flash", ft + 1, amp); skey("p_flash", ft + 4, 0.0)

def hit(f): return sum(pulse(f, t + 1, 1.5, 7) for t in (SL1, SL2)) + 0.25 * sum(pulse(f, t, 1, 4) for t in BLEED_TICKS)
py0, pz0 = proot.location.y, proot.location.z
bake(proot, "location", 1, lambda f: py0 + 0.35 * sstep(SL1, SL1 + 8, f) + 0.35 * sstep(SL2, SL2 + 8, f) + 0.5 * sstep(PUSH[0], PUSH[0] + 8, f), F0, F1)
bake(proot, "location", 2, lambda f: pz0 + 0.06 * math.sin(2 * math.pi * f / 46) + 0.15 * hit(f), F0, F1)
bake(P["Torso"], "rotation_euler", 0, lambda f: rad(math.sin(2 * math.pi * f / 46) + 3 * hit(f)), F0, F1)
bake(P["Torso"], "rotation_euler", 1, lambda f: rad(7 * hit(f) + 6 * env(f, 54, 72, 3)), F0, F1)
bake(P["Neck"], "rotation_euler", 0, lambda f: rad(1.5 * math.sin(2 * math.pi * f / 46 + 1) + 9 * hit(f)), F0, F1)
bake(P["Head"], "rotation_euler", 0, lambda f: rad(1.5 * math.sin(2 * math.pi * f / 46 + 2) + 12 * hit(f)), F0, F1)
bake(P["Head"], "rotation_euler", 2, lambda f: rad(3 * math.sin(2 * math.pi * f / 70) - 25 * env(f, 50, 100, 8) - 10 * pulse(f, SL1 + 1, 1.5, 7) + 10 * pulse(f, SL2 + 1, 1.5, 7)), F0, F1)
bake(P["Jaw"], "rotation_euler", 0, lambda f: rad(-2 - 20 * min(1.0, hit(f))), F0, F1)
idle_tail(P, F0, F1)

# ---- cameras ----
rz = z0
cam1 = mk_cam("Cam1_Blades", 35, "BC_KnuckleR", 5.6)
cam_path(cam1, [(1, (-12.5, 14.5, rz + 3.0), (-0.3, 4.6, rz + 0.3)), (43, (-10.5, 12.5, rz + 2.4), (-0.3, 4.6, rz - 0.2))], (1, 43))
cam2 = mk_cam("Cam2_Pounce", 30)
cam_path(cam2, [(44, (-22, 1.0, rz + 4.5), (0, 11.0, rz + 2.4)), (96, (-21, 4.0, rz + 4.0), (0, 12.0, rz + 2.0))], (44, 96),
         shake_fn=lambda f: 0.12 * (pulse(f, SL1 + 1, 1, 4) + pulse(f, SL2 + 1, 1, 4)))
cam3 = mk_cam("Cam3_Drip", 32, "BC_KnuckleL", 5.6)
cam_path(cam3, [(97, (-14.0, 13.5, rz + 2.5), (0.3, 5.5, rz + 0.3)), (144, (-12.5, 12.0, rz + 2.6), (0.3, 5.8, rz + 0.4))], (97, 144))
cuts([(1, cam1), (44, cam2), (97, cam3)])
SCENE = {"name": "blade", "arcs": arcs}
