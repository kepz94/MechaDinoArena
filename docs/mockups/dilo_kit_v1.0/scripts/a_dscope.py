# Scene: SNIPER SCOPE (Head Scope) - press: the scope swings down over the left eye and the red lens charges for 1 s,
# release: a hitscan venom shot 200 studs (full power), 15 damage up to 40 at a full charge, and the target is MARKED 3 S.
import bpy, math, random
from mathutils import Vector
random.seed(82)
F0, F1 = 1, 140
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); dc = KIT["dscope"]
show_only("dscope")
RY0 = 70.0
rroot.location = (4.0, RY0, RZ0)
PRESS, DOWN, FIRE = 8, 16, 42
p_idle(F0, F1, lean=lambda f: -4 * env(f, PRESS, FIRE + 6, 4) + 6 * pulse(f, FIRE, 1, 6),
       neck=lambda f: -6 * env(f, PRESS, FIRE + 6, 4), head=lambda f: -4 * env(f, PRESS, FIRE + 6, 4) + 6 * pulse(f, FIRE, 1, 5))
d_walk(F0, F1, crouch=lambda f: 0.3 * env(f, PRESS, FIRE + 4, 4))
r_idle(F0, F1, lean=lambda f: -16 * pulse(f, FIRE + 1, 1, 6), head=lambda f: 16 * pulse(f, FIRE + 1, 1, 6))
for f in range(F0, F1 + 1):
    skey("r_glow", f, 1.0 * pulse(f, FIRE + 1, 1, 4) + 0.55 * env(f, FIRE + 2, FIRE + 74, 3) * (0.6 + 0.4 * math.sin(f * 0.8)))
    skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0); skey("p_flash", f, 0.0); skey("p_stun", f, 0.0)
    mkey(dc["glow"], f, 3.0 + 14 * sstep(DOWN, FIRE, f) * (1 - sstep(FIRE, FIRE + 8, f)) + 16 * pulse(f, FIRE, 1, 4))
scn["r_glowcol"] = (1.0, 0.15, 0.2)
arm = dc["arm"]
local_rot(arm, 'Y', lambda f: 50 * back_ease(PRESS, DOWN, f) * (1 - sstep(FIRE + 30, FIRE + 40, f)), F0, F1)
M_R = (1.0, 0.18, 0.25, 1)
TGT = Vector((4.0, RY0 - 1.2, RZ0 + 1.6))
LENS = {f: world_of(dc["lens"], arm, f) for f in range(F0, F1 + 1)}
# the charge: a red glint growing on the lens + a thin aiming laser
gl = fxobj("DC_Glint", ico_mesh("DCGlintM", 0.3, 2), emit_mat("FX_ScopeGlint", M_R, 18.0))
key_scale(gl, 1, 0); key_scale(gl, DOWN, 0)
for f in range(DOWN, FIRE + 1):
    keyed_world(gl, f, LENS[f]); key_scale(gl, f, 0.4 + 1.4 * sstep(DOWN, FIRE, f) * (0.85 + 0.15 * math.sin(f * 2)))
key_scale(gl, FIRE + 1, 0)
M_LAS = emit_mat("FX_ScopeLaser", M_R, 6.0)
def beam(name, f0, f1, width, m, alpha_fn):
    import bmesh as _bm
    me = bpy.data.meshes.new(name + "M"); bm = _bm.new(); _bm.ops.create_cube(bm, size=1.0)
    for v in bm.verts: v.co.x *= width; v.co.z *= width; v.co.y += 0.5
    bm.to_mesh(me); bm.free()
    ob = fxobj(name, me, m)
    key_scale(ob, 1, 0); key_scale(ob, f0 - 1, 0)
    for f in range(f0, f1 + 1):
        a = LENS[min(f, FIRE)]; d = TGT - a
        ob.location = a; ob.keyframe_insert("location", frame=f)
        ob.rotation_euler = d.to_track_quat('Y', 'Z').to_euler(); ob.keyframe_insert("rotation_euler", frame=f)
        key_scale(ob, f, (1, d.length, 1)); key_color(ob, f, (1, 1, 1, alpha_fn(f)))
    key_scale(ob, f1 + 1, 0)
    return ob
beam("DC_Laser", DOWN + 4, FIRE - 1, 0.03, M_LAS, lambda f: 0.5 * sstep(DOWN + 4, DOWN + 10, f))
beam("DC_Shot", FIRE, FIRE + 6, 0.35, emit_mat("FX_ScopeShot", (1.0, 0.45, 0.5, 1), 14.0), lambda f: 1.0 - (f - FIRE) / 7)
beam("DC_ShotG", FIRE, FIRE + 6, 0.12, emit_mat("FX_ScopeShotG", (0.62, 1.0, 0.3, 1), 16.0), lambda f: 1.0 - (f - FIRE) / 7)
flash_fx("DC_Muz", FIRE, LENS[FIRE], M_R, 2.2, 18, 4)
flash_fx("DC_Hit", FIRE + 1, TGT, M_R, 4.0, 18, 7)
for k in range(8):
    spark(f"DC_Sp{k}", FIRE + 1, TGT, Vector((random.uniform(-6, 6), random.uniform(0, 8), random.uniform(2, 8))), 10, M_R, 12, 0.07)
cam1 = mk_cam("Cam1_Scope", 30)
cam_path(cam1, [(1, (7, 13, 17), (1.4, 6.5, ZZ + 6.6)), (DOWN + 6, (6, 12.5, 16.6), (1.4, 6.8, ZZ + 6.3))], (1, DOWN + 6))
cam2 = mk_cam("Cam2_Aim", 30)
cam_path(cam2, [(DOWN + 7, (3.2, 2.0, ZZ + 8.2), (3.0, 40, ZZ + 3)), (FIRE + 2, (3.0, 3.0, ZZ + 8.0), (3.4, 50, ZZ + 2))], (DOWN + 7, FIRE + 2),
         shake_fn=lambda f: 0.12 * pulse(f, FIRE, 1, 3))
cam3 = mk_cam("Cam3_Hit", 26)
cam_path(cam3, [(FIRE + 3, (24, RY0 - 18, 12), (4, RY0 - 2, 8)), (F1, (26, RY0 - 12, 13), (4, RY0 - 2, 8))], (FIRE + 3, F1))
text_tag("DC_Ch", "CHARGING 15 > 40", DOWN + 8, Vector((3, 26, ZZ + 6)), cam2, "ff7080", FIRE - DOWN - 8, 1.0)
number("DC_Num", "40", FIRE + 4, TGT + Vector((-3, 0, 4.5)), cam3, "ff4050", 1.5, 30, 2.8)
text_tag("DC_Mark", "MARKED 3 S", FIRE + 30, Vector((4, RY0 + 1, RZ0 + 7.5)), cam3, "ff4050", 64, 1.3)
text_tag("DC_Rng", "200 STUDS, HITSCAN", FIRE + 50, Vector((4, RY0 + 1, RZ0 + 5.6)), cam3, "ffffff", 46, 1.0)
cuts([(1, cam1), (DOWN + 7, cam2), (FIRE + 3, cam3)])
SCENE = {"name": "dscope"}
