# Scene: GLIDER WINGS - hold JUMP in the air: the sword wings unfold off the flanks, the Herrera glides forward,
# falling slowly (8 studs/s in game) at full run speed, then lands and the wings fold back along the body.
import bpy, math, random
from mathutils import Vector
random.seed(21)
F0, F1 = 1, 130
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); gw = KIT["glider"]
show_only("glider")
OPEN0, OPEN1, LAND, FOLD1 = 12, 22, 104, 114
fold = lambda f: 1.0 - back_ease(OPEN0, OPEN1, f, 1.1) + sstep(LAND, FOLD1, f)
wing_pose(gw, F0, F1, fold)
rroot.location = (-30.0, 60.0, RZ0)
def HY(f): return -24.0 + 52.0 * min(f, LAND) / LAND + 6.0 * sstep(LAND, F1, f) * 0.4
def HZp(f):
    if f < LAND: return PZ0 + 12.0 * (1 - f / LAND) ** 1.15 + 0.6 * math.sin(f / 9.0) * (1 - f / LAND)
    return PZ0 - 0.6 * pulse(f, LAND, 1, 4)
bake(proot, "location", 1, HY, F0, F1)
bake(proot, "location", 2, HZp, F0, F1)
bake(proot, "rotation_euler", 1, lambda f: rad(6 * math.sin(f / 13.0)) * (1 - sstep(LAND - 8, LAND, f)), F0, F1)
p_idle(F0, F1, lean=lambda f: -6 * env(f, OPEN0, LAND, 8) + 8 * pulse(f, LAND, 1, 5), neck=lambda f: 6 * env(f, OPEN0, LAND, 8))
h_run(F0, F1, run=lambda f: 1.0 * sstep(LAND, LAND + 4, f), per=8.0, crouch=lambda f: 0.15 * env(f, F0, LAND, 3) + 0.5 * pulse(f, LAND, 1, 5))
for s_ in ("L", "R"):
    bake(PS["Leg" + s_], "rotation_euler", 0, lambda f: rad(-28) * env(f, OPEN0, LAND - 2, 6), F0, LAND - 2)
r_idle(F0, F1)
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.0); skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0)
    mkey(gw["tip"], f, 4.0 + 4 * env(f, OPEN1, LAND, 6))
# wingtip contrails (amber) while open
M_CT = emit_mat("FX_WingTrail", (1.0, 0.7, 0.3, 1), 3.0)
tips = [O.get("GW_TipL"), O.get("GW_TipR")]
hist = {0: [], 1: []}
for f in range(F0, F1 + 1):
    scn.frame_set(f)
    for i, t in enumerate(tips):
        hist[i].append(t.matrix_world.translation.copy())
for i in range(2):
    def pts(f, i=i):
        k = f - F0
        a = hist[i][max(0, k - 10)]; b = hist[i][max(0, k - 5)]; c = hist[i][k]
        return [a, b, c]
    tr = keyed_curve(f"GW_Contrail{i}", pts, OPEN1, LAND, 0.05, M_CT)
    key_hide(tr, 1, True); key_hide(tr, OPEN1 - 1, True); key_hide(tr, OPEN1, False); key_hide(tr, LAND, True)
for k in range(8):
    puff(f"GW_Land{k}", LAND, Vector((random.uniform(-2, 2), HY(LAND) + random.uniform(-1, 2), 0.3)), (0.75, 0.7, 0.62), 0.6, 2.4, 18,
         Vector((random.uniform(-2, 2), random.uniform(-1, 1), 0.8)), 0.55)
cam1 = mk_cam("Cam1_Unfold", 35)
cam_path(cam1, [(1, (15, -15, 9), (0, 0.5, 0)), (40, (17, -9, 8), (0, 0.5, 0))], (1, 40),
         follow=lambda f: Vector((0, HY(f), HZp(f))))   # rides with the Herrera (was a fixed path, the dino flew out of frame)
cam2 = mk_cam("Cam2_Glide", 30)
cam_path(cam2, [(41, (17, -12, 24), (0, 0, 10)), (LAND - 6, (18, -8, 18), (0, 0, 7))], (41, LAND - 6),
         follow=lambda f: Vector((0, HY(f), 0)))
cam3 = mk_cam("Cam3_Land", 35)
cam_path(cam3, [(LAND - 5, (-12, 40, 10), (0, 27, 6.5)), (F1, (-11, 38, 10), (0, 28, 6.5))], (LAND - 5, F1))
cuts([(1, cam1), (41, cam2), (LAND - 5, cam3)])
SCENE = {"name": "glider"}
