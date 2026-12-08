# Scene: ADRENALINE INJECTOR - the stim shot plunges: the vial drains, green pulses run down the hose into the neck,
# the Herrera heals 25% over 3 s (+ crosses) and runs 1.4x faster while it lasts.
import bpy, math, random
from mathutils import Vector
random.seed(91)
F0, F1 = 1, 140
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); ai = KIT["hadren"]
show_only("hadren")
PUSH, INJ, RUN0, RUN1 = 16, 30, 46, 118
rroot.location = (-30.0, 70.0, RZ0)
pl = ai["plunger"]; z0 = pl.location.z
bake(pl, "location", 2, lambda f: z0 - 0.9 * sstep(PUSH, INJ, f) + 0.9 * sstep(RUN1, RUN1 + 16, f), F0, F1)
lv = ai["level"]
bake(lv, "scale", 2, lambda f: 1.0 - 0.94 * sstep(PUSH, INJ, f) + 0.94 * sstep(RUN1, RUN1 + 16, f), F0, F1)
def HY(f):
    if f < RUN0: return 0.0
    return 1.05 * (min(f, RUN1) - RUN0) + (0.5 * (f - RUN1) if f > RUN1 else 0)
bake(proot, "location", 1, HY, F0, F1)
for f in range(F0, F1 + 1):
    mkey(ai["stim"], f, 2.2 + 6 * env(f, PUSH, INJ + 6, 2) + 2 * env(f, RUN0, RUN1, 6) * (0.5 + 0.5 * math.sin(f * 0.6)))
    skey("r_glow", f, 0.0); skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0)
p_idle(F0, F1, lean=lambda f: 8 * env(f, RUN0, RUN1, 6), neck=lambda f: -6 * pulse(f, INJ, 1, 6) - 6 * env(f, RUN0, RUN1, 6), head=lambda f: 10 * pulse(f, INJ, 1, 6))
h_run(F0, F1, run=lambda f: env(f, RUN0, RUN1 + 6, 6), per=6.5)
r_idle(F0, F1)
# pulses along the hose
M_P = emit_mat("FX_StimPulse", (0.45, 1.0, 0.5, 1), 9.0)
hp = ai["hose_pts"]
def along(t):
    n = len(hp) - 1; x = t * n; i = min(int(x), n - 1); return hp[i].lerp(hp[i + 1], x - i)
for k in range(5):
    b = fxobj(f"AI_Pulse{k}", ico_mesh("PulseM", 0.12, 1), M_P, PS["Torso"])
    f0 = PUSH + 2 + k * 3
    key_scale(b, 1, 0); key_scale(b, f0 - 1, 0)
    for j in range(9):
        p = along(j / 8)
        b.location = PS["Torso"].matrix_world.inverted() @ (proot.matrix_world @ p) if False else p
        b.keyframe_insert("location", frame=f0 + j); key_scale(b, f0 + j, 1.0)
    key_scale(b, f0 + 9, 0)
# heal: green crosses rise round the body for 3 s, a ring at the feet, +25%
M_X = emit_mat("FX_HealCross", (0.4, 1.0, 0.5, 1), 6.0)
for k in range(18):
    f0 = INJ + 2 + k * 4
    base = Vector((random.uniform(-2.5, 2.5), HY(f0) + random.uniform(-4, 4), random.uniform(3, 9)))
    for nm, d in (("a", (0.6, 0.18, 0.18)), ("b", (0.18, 0.18, 0.6))):
        me = bpy.data.meshes.get(f"XM{nm}") or None
        if me is None:
            import bmesh
            me = bpy.data.meshes.new(f"XM{nm}"); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
            for v in bm.verts: v.co.x *= d[0]; v.co.y *= d[1]; v.co.z *= d[2]
            bm.to_mesh(me); bm.free()
        x = fxobj(f"AI_X{k}{nm}", me, M_X)
        key_scale(x, 1, 0); key_scale(x, f0 - 1, 0); key_scale(x, f0, 1.0); key_scale(x, f0 + 14, 0)
        key_loc(x, f0, base); key_loc(x, f0 + 14, base + Vector((0, 0, 3)))
        key_color(x, f0, (1, 1, 1, 1)); key_color(x, f0 + 14, (1, 1, 1, 0))
ring_fx("AI_Ring", INJ, 14, Vector((0, 0, 0.2)), 1.0, 7.0, M_X, 0.1, 'Z', 0.9)
point_light("AI_Light", (1.4, 3.0, 7.0), (0.4, 1.0, 0.5), [(PUSH - 1, 0), (INJ, 2500), (INJ + 20, 400), (RUN1, 0)], parent=PS["Torso"])
speed_lines("AI_SL", RUN0 + 4, RUN1, lambda f: Vector((0, HY(f), 0)), n=2, spread=(2.5, 6), zr=(3, 11))
cam1 = mk_cam("Cam1_Shot", 38)
cam_path(cam1, [(1, (8.5, 6.0, 9.5), (1.3, 3.2, 7.0)), (INJ + 8, (7.5, 5.0, 9.2), (1.3, 3.4, 7.0))], (1, INJ + 8))
cam2 = mk_cam("Cam2_Heal", 30)
cam_path(cam2, [(INJ + 9, (16, -6, 11), (0, 2, 7.5)), (RUN0 + 4, (16, 0, 11), (0, 6, 7.5))], (INJ + 9, RUN0 + 4))
number("AI_Num", "+25%", INJ + 4, Vector((0, 0, 14)), cam2, "5fd16a", 2.0, 36, 1.8)
cam3 = mk_cam("Cam3_Run", 28)
cam_path(cam3, [(RUN0 + 5, (18, 0, 10), (0, 2, 7)), (F1, (18, 2, 10), (0, 4, 7))], (RUN0 + 5, F1), follow=lambda f: Vector((0, HY(f), 0)))
text_tag("AI_Fast", "1.4x SPEED", RUN0 + 6, Vector((0, 14, 14)), cam3, "5fd16a", 60, 1.1)
cuts([(1, cam1), (INJ + 9, cam2), (RUN0 + 5, cam3)])
SCENE = {"name": "hadren"}
