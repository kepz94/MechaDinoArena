# Scene: SHOCK MINE - tail lob from the cradle, mine lands + deploys legs, arms (6-stud ring), Pachy walks in, blast, 25 dmg, knockback, daze
import bpy, bmesh, math, random
from mathutils import Matrix, Vector
random.seed(81)
F0, F1 = 1, 156
scn.frame_start, scn.frame_end = F0, F1
build_blades()
mr = build_mine_rack()
R, rroot = raptor(); P, proot = pachy()
z0 = rroot.location.z
WIND, REL, LAND, ARMED, BLAST = 22, 32, 56, 64, 96
DAZE_END = BLAST + 12 + 24
LANDP = Vector((0.5, 27.0, 0.12))
# tail flick
def wind(f): return sstep(WIND, REL - 2, f) * (1 - sstep(REL - 2, REL + 1, f))
def flick(f): return sstep(REL - 2, REL + 1, f) * (1 - sstep(REL + 6, REL + 18, f))
for k in range(1, 6):
    t = R[f"Tail{k}"]
    bake(t, "rotation_euler", 0, lambda f, k=k: rad(1.5 * math.sin(2 * math.pi * f / 40 - k * 0.5) + 8 * wind(f) - (12 + 4 * k) * flick(f)), F0, F1)
    bake(t, "rotation_euler", 2, lambda f, k=k: rad((2.5 + k) * math.sin(2 * math.pi * f / 56 - k * 0.6)), F0, F1)
bake(rroot, "location", 2, lambda f: z0 + 0.05 * math.sin(2 * math.pi * f / 40) - 0.2 * wind(f), F0, F1)
bake(R["Torso"], "rotation_euler", 0, lambda f: rad(math.sin(2 * math.pi * f / 40) - 4 * wind(f) + 6 * flick(f)), F0, F1)
bake(R["Neck"], "rotation_euler", 0, lambda f: rad(-6 * wind(f) + 4 * flick(f) + 8 * env(f, 120, 150, 8)), F0, F1)
bake(R["Head"], "rotation_euler", 0, lambda f: rad(1.2 * math.sin(2 * math.pi * f / 40) + 4 * env(f, REL, LAND, 6) + 10 * env(f, 120, 150, 8)), F0, F1)
bake(R["Jaw"], "rotation_euler", 0, lambda f: rad(-3 - 14 * flick(f) - 28 * env(f, 120, 150, 6)), F0, F1)
for s in ("L", "R"):
    bake(R["Arm" + s], "rotation_euler", 0, lambda f: rad(4 * math.sin(2 * math.pi * f / 40) - 10 * wind(f) + 18 * env(f, 120, 150, 7)), F0, F1)

# rack mine 0 leaves; the flying mine takes over
rack0 = mr["mines"][0][0]
key_scale(rack0, 1, 1.0); key_scale(rack0, REL - 1, 1.0); key_scale(rack0, REL, 0.0)
Bw = Builder(fxcol(), Matrix.Identity(4))
scn.frame_set(REL)
start = rack0.matrix_world.translation.copy()
scn.frame_set(1)
fm, legs, mcore = None, None, None
# flying mine built in world space with the same model
globals_B = B
B = Bw
fm, legs, mcore = mine_model("FlyMine", (0, 0, 0), None)
B = globals_B
fm.rotation_mode = 'XYZ'
key_scale(fm, 1, 0); key_scale(fm, REL - 1, 0); key_scale(fm, REL, 0.85)
for f in range(REL, LAND + 1):
    t = (f - REL) / (LAND - REL)
    p = start.lerp(LANDP, t) + Vector((0, 0, 17.0 * 4 * t * (1 - t)))
    fm.location = p; fm.keyframe_insert("location", frame=f)
    fm.rotation_euler = (rad(-720 * t), rad(90 * t), 0); fm.keyframe_insert("rotation_euler", frame=f)
for f, z, sx in ((LAND + 2, 0.5, 1.0), (LAND + 4, 0.12, 1.0), (ARMED, 0.4, 1.0)):
    fm.location = (LANDP.x, LANDP.y, z); fm.keyframe_insert("location", frame=f)
    fm.rotation_euler = (0, 0, rad(30)); fm.keyframe_insert("rotation_euler", frame=f)
key_scale(fm, LAND, 0.85); key_scale(fm, LAND + 2, 1.0)
# legs: folded up in flight, snap down to stand the mine up
for hv in legs:
    bake(hv, "rotation_euler", 1, lambda f: rad(-95 + 120 * back_ease(LAND + 4, ARMED, f, 1.4)), F0, F1)
key_scale(fm, BLAST - 1, 1.0); key_scale(fm, BLAST, 0.0)
# LED blink speeding up as the Pachy closes in; core pulse
M_LED = bpy.data.materials["K_MineLED"]
for f in range(F0, F1 + 1):
    if ARMED <= f < BLAST:
        rate = 10 if f < 80 else (5 if f < 90 else 2)
        on = 1 if ((f - ARMED) // rate) % 2 == 0 else 0
    else:
        on = 0
    mkey(M_LED, f, 0.3 + 9 * on)
    mkey(mcore, f, 2.0 + 6 * sstep(ARMED - 2, ARMED + 2, f) * (1 - sstep(BLAST, BLAST + 1, f)) * (0.7 + 0.3 * math.sin(f * 0.6)))
# arming ring: 6-stud trigger radius on the ground
M_ARM = emit_mat("FX_ArmRing", (0.4, 0.95, 1.0, 1), 2.2)
ar = fxobj("ArmRing", torus_mesh("RingZ2", 1.0, 0.03, 'Z'), M_ARM); ar.location = (LANDP.x, LANDP.y, 0.1)
for f in range(F0, F1 + 1):
    on = sstep(ARMED - 2, ARMED + 4, f) * (1 - sstep(BLAST, BLAST + 1, f))
    s = 6.0 * on * (1 + 0.03 * math.sin(f * 0.8))
    ar.scale = (s, s, s); ar.keyframe_insert("scale", frame=f)
    key_color(ar, f, (1, 1, 1, 0.55 + 0.35 * math.sin(f * 0.5) ** 2))
ar2 = fxobj("ArmPulse", torus_mesh("RingZ2", 1.0, 0.05, 'Z'), M_ARM); ar2.location = (LANDP.x, LANDP.y, 0.1)
key_scale(ar2, 1, 0)
for t in range(ARMED, BLAST - 4, 10):
    key_scale(ar2, t - 1, 0); key_scale(ar2, t, 0.5); key_scale(ar2, t + 9, 6.0); key_scale(ar2, t + 10, 0)
    key_color(ar2, t, (1, 1, 1, 0.9)); key_color(ar2, t + 9, (1, 1, 1, 0))

# Pachy walks in; blasted 25 studs back; dazed 1 s
PY0 = 48.0
pys = {}
for f in range(F0, F1 + 1):
    if f < 40: y = PY0
    elif f <= BLAST: y = PY0 - (PY0 - 33.5) * ((f - 40) / (BLAST - 40))
    else: y = 33.5 + 25.0 * (1 - (1 - sstep(BLAST, BLAST + 14, f)) ** 2)
    pys[f] = y
def PYf(f): return pys[max(F0, min(F1, f))]
def pwalk(f): return sstep(38, 44, f) * (1 - sstep(BLAST - 1, BLAST + 1, f))
def air(f): return math.sin(math.pi * sstep(BLAST, BLAST + 14, f))
def daze(f): return 1.0 if BLAST + 12 <= f < DAZE_END else 0.0
PPER = 18.0
def pph(f): return 2 * math.pi * f / PPER
bake(proot, "location", 1, lambda f: PYf(f), F0, F1)
bake(proot, "location", 2, lambda f: 8.0 + 0.2 * abs(math.sin(pph(f))) * pwalk(f) + 4.0 * air(f) - 0.4 * pulse(f, BLAST + 14, 1, 4), F0, F1)
bake(P["Torso"], "rotation_euler", 0, lambda f: rad(math.sin(2 * math.pi * f / 46) + 25 * air(f) + 3 * math.sin(f * 0.3) * daze(f)), F0, F1)
bake(P["Torso"], "rotation_euler", 1, lambda f: rad(6 * math.sin(f * 0.25) * daze(f)), F0, F1)
bake(P["Neck"], "rotation_euler", 0, lambda f: rad(-4 * pwalk(f) + 18 * air(f) - 10 * daze(f)), F0, F1)
bake(P["Head"], "rotation_euler", 0, lambda f: rad(-3 * pwalk(f) + 16 * air(f) - 8 * daze(f)), F0, F1)
bake(P["Head"], "rotation_euler", 2, lambda f: rad(18 * math.sin(f * 0.35) * daze(f)), F0, F1)
bake(P["Jaw"], "rotation_euler", 0, lambda f: rad(-2 - 20 * air(f) - 10 * daze(f)), F0, F1)
for s, sg in (("L", 0.0), ("R", math.pi)):
    bake(P["Leg" + s], "rotation_euler", 0, lambda f, sg=sg: rad(-22 * math.sin(pph(f) + sg) * pwalk(f) + 25 * air(f)), F0, F1)
    bake(P["Shin" + s], "rotation_euler", 0, lambda f, sg=sg: rad((22 * max(0.0, -math.cos(pph(f) + sg)) + 4) * pwalk(f) - 20 * air(f)), F0, F1)
    bake(P["Arm" + s], "rotation_euler", 0, lambda f: rad(30 * air(f)), F0, F1)
idle_tail(P, F0, F1, lambda f, k: (-10 * air(f), 3 * math.sin(pph(f) - k * 0.5) * pwalk(f)))
skey("p_stun", 1, 0.0); skey("p_stun", BLAST - 1, 0.0); skey("p_stun", BLAST + 1, 0.9); skey("p_stun", BLAST + 14, 0.5); skey("p_stun", DAZE_END, 0.0)
skey("p_flash", 1, 0.0); skey("p_flash", BLAST - 1, 0.0); skey("p_flash", BLAST + 1, 0.4); skey("p_flash", BLAST + 6, 0.0)
for f in range(F0, F1 + 1): skey("t_anim", f, f * 0.35)

# blast: electric dome, radial bolts, ground shock ring, sparks, light, number
bc = LANDP + Vector((0, 0, 0.6))
M_DOME = emit_mat("FX_Dome", (0.4, 0.9, 1.0, 1), 6.0, fresnel=True, tex="voronoi_edges")
dome = fxobj("Dome", ico_mesh("BubbleMesh", 1.0, 4), M_DOME); dome.location = bc
key_scale(dome, 1, 0); key_scale(dome, BLAST - 1, 0); key_scale(dome, BLAST, 1.0); key_scale(dome, BLAST + 4, 6.0); key_scale(dome, BLAST + 10, 7.0)
key_color(dome, BLAST, (1, 1, 1, 1)); key_color(dome, BLAST + 4, (1, 1, 1, 0.9)); key_color(dome, BLAST + 10, (1, 1, 1, 0))
core = fxobj("BlastCore", ico_mesh("FlashMesh", 0.35, 2), emit_mat("FX_FlashCyan", (0.7, 0.95, 1.0, 1), 18.0)); core.location = bc
key_scale(core, 1, 0); key_scale(core, BLAST - 1, 0); key_scale(core, BLAST, 6.0); key_scale(core, BLAST + 4, 2.0); key_scale(core, BLAST + 7, 0)
key_color(core, BLAST, (1, 1, 1, 1)); key_color(core, BLAST + 7, (1, 1, 1, 0))
M_BOLT = emit_mat("FX_Bolt", (0.6, 0.95, 1.0, 1), 14.0, blended=False)
for k in range(9):
    bolt_flipbook(f"MBolt{k}", BLAST, BLAST + 8, lambda f: (bc, bc + Vector((random.uniform(-1, 1), random.uniform(-1, 1), random.uniform(0.0, 1))).normalized() * random.uniform(4, 7)),
                  M_BOLT, 0.06, n=8, jit=0.7)
M_SHOCK = emit_mat("FX_GroundShock", (0.5, 0.95, 1.0, 1), 7.0)
gr = fxobj("GroundShock", torus_mesh("RingZ3", 1.0, 0.12, 'Z'), M_SHOCK); gr.location = (LANDP.x, LANDP.y, 0.2)
key_scale(gr, 1, 0); key_scale(gr, BLAST - 1, 0); key_scale(gr, BLAST, 1.0); key_scale(gr, BLAST + 12, 14.0)
key_color(gr, BLAST, (1, 1, 1, 1)); key_color(gr, BLAST + 12, (1, 1, 1, 0))
for k in range(24):
    spark(f"MSpark{k}", BLAST, bc, Vector((random.uniform(-12, 12), random.uniform(-12, 12), random.uniform(3, 16))), random.randint(8, 14), (0.6, 0.95, 1.0, 1), 14, 0.07)
for k in range(10):
    a = 2 * math.pi * k / 10
    puff(f"MDust{k}", BLAST + 1, Vector((LANDP.x + math.cos(a), LANDP.y + math.sin(a), 0.5)), (0.75, 0.72, 0.62), 0.8, random.uniform(2.4, 3.2), 30,
         Vector((math.cos(a) * 6, math.sin(a) * 6, random.uniform(0.5, 2))), 0.75)
bl_ = bpy.data.lights.new("BlastLight", 'POINT'); bl_.color = (0.4, 0.85, 1.0); bl_.shadow_soft_size = 1.0
blo = bpy.data.objects.new("BlastLight", bl_); fxcol().objects.link(blo); blo.location = bc + Vector((0, 0, 1.5))
for f, e in ((1, 0), (BLAST - 1, 0), (BLAST + 1, 12000), (BLAST + 5, 2500), (BLAST + 12, 0)):
    bl_.energy = e; bl_.keyframe_insert("energy", frame=f)
# daze stars orbit the Pachy's head (head position follows the Pachy after it lands)
M_STAR = emit_mat("FX_Star", (1.0, 0.95, 0.5, 1), 10.0)
for k in range(3):
    st = fxobj(f"DazeStar{k}", ico_mesh("StarMesh", 0.22, 1), M_STAR)
    key_scale(st, 1, 0); key_scale(st, BLAST + 13, 0)
    for f in range(BLAST + 14, DAZE_END + 1):
        scn.frame_set(f)
        head = O["PACHY_Head_skull"].matrix_world.translation
        a = 2 * math.pi * k / 3 + f * 0.32
        st.location = head + Vector((math.cos(a) * 1.8, math.sin(a) * 1.8, 2.6)); st.keyframe_insert("location", frame=f)
        s = 1.0 if f < DAZE_END - 3 else (DAZE_END - f) / 3
        st.scale = (s, s, s); st.keyframe_insert("scale", frame=f)
    key_color(st, 1, (1, 1, 1, 1))
scn.frame_set(1)

# cameras
rz = z0
cam1 = mk_cam("Cam1_Rack", 35, "SM_Cradle", 5.6)
cam_path(cam1, [(1, (-8.5, -15.5, rz + 4.4), (0, -6.0, rz + 0.6)), (31, (-7.0, -13.5, rz + 3.8), (0, -6.2, rz + 0.8))], (1, 31))
cam2 = mk_cam("Cam2_Lob", 28)
cam_path(cam2, [(32, (-28, 4, rz + 6.0), (0, 13, rz + 4.0)), (58, (-27, 12, rz + 4.0), (0, 24, rz + 0.0))], (32, 58))
cam3 = mk_cam("Cam3_Armed", 30, "FlyMine_Body", 2.8)
cam_path(cam3, [(59, (-7.5, 18.5, 2.6), (0.5, 28, 1.6)), (95, (-7.0, 19.5, 2.4), (0.5, 29, 2.4))], (59, 95))
cam4 = mk_cam("Cam4_Blast", 28)
cam_path(cam4, [(96, (-34, 26, rz + 6.0), (0, 40, rz + 2.4)), (F1, (-33, 30, rz + 5.0), (0, 46, rz + 1.8))], (96, F1),
         shake_fn=lambda f: 0.4 * pulse(f, BLAST, 1, 5))
number("Dmg", "25", BLAST + 1, bc + Vector((0, 4.5, 9.0)), cam4, "ffd23c", rise=3.0, life=34, size=3.0)
cuts([(1, cam1), (32, cam2), (59, cam3), (96, cam4)])
SCENE = {"name": "mine"}
