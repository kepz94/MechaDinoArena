# Scene: BLOOD RUSH - out of headbutt charges: heartbeat thump, the left vial drains and blood jets out of its nozzle
# (the 25% health price), red surge over the pachy, then the sacrifice headbutt charges in and smashes the raptor.
import bpy, math, random
from mathutils import Matrix, Vector
random.seed(107)
F0, F1 = 1, 150
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all()
br = KIT["blood"]
neck = PS["Neck"]
BEAT, DRAIN0, DRAIN1, CH0, HIT = 14, 22, 30, 40, 54
def Y(f):
    if f < CH0: return 0.0
    if f < HIT: return 14.0 * ((f - CH0) / (HIT - CH0)) ** 1.3
    return 14.0 - 2.0 * sstep(HIT, HIT + 10, f)
def charge(f): return env(f, CH0 - 4, HIT + 2, 4)
bake(proot, "location", 1, Y, F0, F1)
bake(proot, "location", 2, lambda f: PZ0 - 0.7 * env(f, DRAIN0, CH0, 4) + 0.35 * abs(math.sin(2 * math.pi * f / 7)) * charge(f), F0, F1)
p_legs(F0, F1, run=charge, per=7.0, crouch=lambda f: 0.45 * env(f, DRAIN0, CH0, 4) + 0.5 * pulse(f, HIT, 1, 8))
p_idle(F0, F1, lean=lambda f: 4 * env(f, BEAT, CH0, 4) + 10 * charge(f) - 6 * pulse(f, HIT, 1, 6),
       neck=lambda f: -26 * charge(f) + 6 * pulse(f, BEAT, 1, 4) + 8 * pulse(f, HIT, 1, 8),
       head=lambda f: -22 * charge(f) + 4 * pulse(f, DRAIN0, 1, 5))
bake(PS["ArmL"], "rotation_euler", 0, lambda f: rad(-28 * charge(f)), F0, F1)
bake(PS["ArmR"], "rotation_euler", 0, lambda f: rad(-28 * charge(f)), F0, F1)
for f in range(F0, F1 + 1):
    skey("p_flash", f, 0.18 * pulse(f, BEAT, 1, 4) + 0.32 * env(f, DRAIN0, DRAIN1 + 6, 2) * (0.6 + 0.4 * math.sin(f * 1.4)) + 0.12 * charge(f))
    skey("t_anim", f, f / 24.0)
# raptor: smashed back and slowed
RY0 = 30.0
bake(rroot, "location", 1, lambda f: RY0 + 9.0 * (1 - (1 - min(1.0, max(0.0, (f - HIT) / 18))) ** 2.4), F0, F1)
bake(rroot, "location", 2, lambda f: RZ0 - 0.6 * env(f, HIT, HIT + 14, 3), F0, F1)
scn["r_glowcol"] = (1.0, 0.2, 0.2)
r_idle(F0, F1, lean=lambda f: 22 * env(f, HIT, HIT + 24, 3), neck=lambda f: 14 * env(f, HIT, HIT + 20, 3),
       jaw=lambda f: -30 * env(f, HIT, HIT + 18, 3) - 14 * env(f, CH0, HIT, 3))
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.35 * pulse(f, HIT, 1, 3))

# vials: both glow with the heartbeat; the left one (vial 1) drains toward the neck
lvL = [lv for lv, s in br["levels"] if s < 0][0]
bake(lvL, "scale", 0, lambda f: 1.0 - 0.94 * sstep(DRAIN0, DRAIN1, f), F0, F1)
for f in range(F0, F1 + 1):
    beat = pulse(f, BEAT, 1, 3) + pulse(f, BEAT + 5, 1, 3) * 0.7 + pulse(f, DRAIN0, 1, 3)
    mkey(br["blood"], f, 1.6 + 2.5 * beat + 0.4 * math.sin(f * 0.5))
    mkey(br["red"], f, 3.0 + 8 * beat + 6 * env(f, DRAIN0, DRAIN1, 2))
# the jet: red streaks thrown straight out of the left nozzle + red mist
nzL = [n for n in br["nozzles"] if n.x < 0][0]
for f in range(DRAIN0, DRAIN1 + 3):
    p = world_of(nzL, neck, f)
    for k in range(4):
        spark(f"BR_Jet{f}_{k}", f, p, Vector((-random.uniform(14, 24), random.uniform(-3, 3), random.uniform(-1, 4))), 10,
              (1.0, 0.12, 0.15, 1), 9, random.uniform(0.07, 0.11), 22)
    puff(f"BR_Mist{f}", f, p + Vector((-0.6, 0, 0)), (0.75, 0.05, 0.08), 0.4, random.uniform(1.4, 2.0), 20,
         Vector((-random.uniform(3, 5), random.uniform(-0.6, 0.6), random.uniform(-0.4, 0.6))), 0.55)
flash_fx("BR_NozzleFlash", DRAIN0, world_of(nzL, neck, DRAIN0), (1.0, 0.25, 0.25, 1), 1.6, 12, 5)
point_light("BR_Light", world_of(nzL, neck, DRAIN0), (1.0, 0.15, 0.15), [(DRAIN0 - 1, 0), (DRAIN0, 2500), (DRAIN1, 1500), (DRAIN1 + 6, 0)])
M_RED = emit_mat("FX_BloodRing", (1.0, 0.18, 0.2, 1), 4.0)
ring_fx("BR_Surge", DRAIN0 + 2, 12, Vector((0, 1.0, 0.15)), 2.0, 10.0, M_RED, 0.12, 'Z', 0.8)
for f in range(DRAIN0, CH0 + 14, 2):
    for k in range(2):
        pc = Vector((random.uniform(-2.5, 2.5), Y(f) + random.uniform(-3, 6), random.uniform(6, 16)))
        spark(f"BR_Aura{f}_{k}", f, pc, Vector((random.uniform(-1, 1), -2.0 if f >= CH0 else 0.0, random.uniform(2, 5))), 9, (1.0, 0.2, 0.2, 1), 10, 0.05, 2)
# charge: red speed streaks; impact
M_LINE = emit_mat("FX_BloodLine", (1.0, 0.25, 0.25, 1), 3.0)
for f in range(CH0, HIT):
    for k in range(3):
        ln = fxobj(f"BR_Line{f}_{k}", bpy.data.meshes.get("SpeedLineMesh") or streak_mesh(), M_LINE)
        side = random.choice((-1, 1))
        ln.location = (side * random.uniform(2.5, 6), Y(f) + random.uniform(-4, 6), random.uniform(3, 15))
        key_scale(ln, 1, 0); key_scale(ln, f - 1, 0); key_scale(ln, f, (1, 5, 1)); key_scale(ln, f + 5, (0.6, 7, 0.6)); key_scale(ln, f + 6, 0)
        key_color(ln, f, (1, 1, 1, 0.6)); key_color(ln, f + 5, (1, 1, 1, 0))
IMP = Vector((0.0, 24.2, 10.8))
flash_fx("BR_Impact", HIT, IMP, (1.0, 0.75, 0.7, 1), 3.4, 18, 6)
ring_fx("BR_ImpRing", HIT, 9, IMP, 0.5, 4.5, M_RED, 0.08, 'Y', 0.9)
for k in range(16):
    spark(f"BR_ImpSpark{k}", HIT, IMP, Vector((random.uniform(-9, 9), random.uniform(1, 9), random.uniform(0, 9))), 10, (1.0, 0.45, 0.35, 1), 14)
for k in range(14):
    a = 2 * math.pi * k / 14
    puff(f"BR_Dust{k}", HIT + random.randint(0, 3), Vector((math.cos(a) * 2, 28 + math.sin(a) * 2, 0.6)), (0.8, 0.74, 0.62), 0.8,
         random.uniform(2.4, 3.2), 28, Vector((math.cos(a) * 5, math.sin(a) * 5 + 2, random.uniform(0.5, 1.5))), 0.75)
point_light("BR_ImpLight", IMP, (1.0, 0.5, 0.45), [(HIT - 1, 0), (HIT, 9000), (HIT + 6, 0)])

cam1 = mk_cam("Cam1_Vials", 40, "BR_GlassL", 4.0)
cam_path(cam1, [(1, (-9.5, 10.5, 15.0), (-2.4, 6.3, 12.8)), (CH0 - 1, (-8.5, 9.5, 14.5), (-2.4, 6.3, 12.8))], (1, CH0 - 1),
         shake_fn=lambda f: 0.06 * pulse(f, BEAT, 1, 3) + 0.08 * pulse(f, DRAIN0, 1, 3))
cam2 = mk_cam("Cam2_Charge", 28)
cam_path(cam2, [(CH0, (-26, 8, 11), (0, 12, 9)), (HIT + 16, (-26, 16, 11), (0, 20, 9))], (CH0, HIT + 16),
         shake_fn=lambda f: 0.05 * charge(f) + 0.35 * pulse(f, HIT, 1, 4))
cam3 = mk_cam("Cam3_After", 36, "BR_Collar", 5.6)
cam_path(cam3, [(HIT + 17, (-6, 31, 15.5), (0, 18.3, 12.8)), (F1, (-4.5, 30, 16), (0, 18.3, 12.9))], (HIT + 17, F1))
cuts([(1, cam1), (CH0, cam2), (HIT + 17, cam3)])
SCENE = {"name": "blood"}
