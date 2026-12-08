# Scene: HERD BELLOW (Shriek Sacs) - the Teno throws its head up and bellows through the two throat horns: sound rings
# pour out, a 40-stud call. It and the squadmate (here the raptor, a teammate) take 50% less damage and run 50% faster
# for 6 s, and the call clears the squadmate's stun (star).
import bpy, math, random
from mathutils import Vector
random.seed(51)
F0, F1 = 1, 130
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); tb = KIT["tbellow"]
show_only("tbellow")
rroot.location = (-14.0, 10.0, RZ0); rroot.rotation_euler.z = rad(-15)
RAISE, CALL, END = 8, 24, 62
CLEAR = CALL + 8
p_idle(F0, F1, lean=lambda f: 3 * env(f, RAISE, END, 8), neck=lambda f: 16 * env(f, RAISE, END, 10),
       head=lambda f: 10 * env(f, RAISE, END, 10), jaw=lambda f: -28 * env(f, CALL - 4, END, 4))
t_walk(F0, F1, crouch=lambda f: 0.15 * env(f, RAISE, END, 8))
r_idle(F0, F1, lean=lambda f: 6 * (1 - sstep(CLEAR, CLEAR + 8, f)), head=lambda f: -14 * (1 - sstep(CLEAR, CLEAR + 8, f)),
       run=lambda f: sstep(CLEAR + 10, CLEAR + 20, f), per=6.0)
bake(rroot, "location", 1, lambda f: 10.0 + 30 * sstep(CLEAR + 12, F1, f) ** 1.2, F0, F1)
for f in range(F0, F1 + 1):
    stun = 1 - sstep(CLEAR, CLEAR + 4, f)
    skey("r_glow", f, 0.55 * stun * (0.5 + 0.5 * math.sin(f * 1.9)) + 0.9 * env(f, CLEAR, F1, 6) * (0.75 + 0.25 * math.sin(f * 0.5)))
    skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0); skey("p_flash", f, 0.0); skey("p_stun", f, 0.7 * 0.0)
    mkey(tb["glow"], f, 2.0 + 8 * env(f, CALL - 2, END, 4) * (0.7 + 0.3 * math.sin(f * 1.3)))
scn["r_glowcol"] = (0.35, 1.0, 0.55)
M_SND = emit_mat("FX_BellowRing", (0.3, 1.0, 0.55, 1), 1.6)
for k, f in enumerate(range(CALL, END - 6, 3)):
    for i, (mouth0, dirv) in enumerate(tb["horns"]):
        mouth = world_of(mouth0, PS["Neck"], f)
        dw = (PS["Neck"].matrix_world.to_3x3() @ (PARENT_REST[PS["Neck"].name].to_3x3().inverted() @ dirv)).normalized()
        for j in range(3):
            ring_fx(f"TB_Snd{k}_{i}_{j}", f + j * 2, 10, mouth + dw * (0.8 + j * 1.6), 0.5 + 0.3 * j, 1.4 + 0.9 * j, M_SND, 0.05,
                    axis='Z', a0=0.6, rot=dw.to_track_quat('Z', 'Y').to_euler())
# the call: a 40-stud ground ring and a dome pulse
ring_fx("TB_Range", CALL + 2, 30, Vector((0, 4, 0.1)), 1.0, 40.0, emit_mat("FX_BellowRange", (0.35, 1.0, 0.6, 1), 2.5), 0.25)
ring_fx("TB_Range2", CALL + 8, 30, Vector((0, 4, 0.1)), 1.0, 40.0, emit_mat("FX_BellowRange2", (0.6, 1.0, 0.75, 1), 1.8), 0.15)
# buff auras: a green ring at the feet of both, chevrons rising
M_AUR = emit_mat("FX_BuffAura", (0.35, 1.0, 0.55, 1), 3.0)
def aura(name, f0, f1, pos_fn, r):
    ob = fxobj(name, torus_mesh(name + "M", r, 0.06, 'Z', 40, 6), M_AUR)
    key_scale(ob, 1, 0); key_scale(ob, f0 - 1, 0)
    for f in range(f0, f1 + 1):
        ob.location = pos_fn(f); ob.keyframe_insert("location", frame=f)
        key_scale(ob, f, (1 + 0.08 * math.sin(f * 0.6)) * sstep(f0, f0 + 4, f))
    key_scale(ob, f1 + 1, 0)
aura("TB_AuraT", CALL + 6, F1, lambda f: Vector((0, 0, 0.15)), 6.0)
aura("TB_AuraR", CLEAR, F1, lambda f: Vector((-14.0, 10.0 + 30 * sstep(CLEAR + 12, F1, f) ** 1.2, 0.15)), 3.0)
for k in range(10):
    f = CALL + 8 + k * 7
    for who, base in (("T", lambda f: Vector((random.uniform(-3, 3), random.uniform(-4, 6), 6))),
                      ("R", lambda f: Vector((-14 + random.uniform(-1, 1), 10.0 + 30 * sstep(CLEAR + 12, F1, f) ** 1.2 + random.uniform(-1, 1), 5)))):
        p = base(f)
        ch = fxobj(f"TB_Chev{who}{k}", cone_mesh(f"TBChevM{who}{k}", 0.25, 0.4, 3), M_AUR)
        key_scale(ch, 1, 0); key_scale(ch, f - 1, 0); key_scale(ch, f, 1); key_scale(ch, f + 16, 1); key_scale(ch, f + 17, 0)
        key_loc(ch, f, p); key_loc(ch, f + 16, p + Vector((0, 0, 3.5)))
cam1 = mk_cam("Cam1_Call", 30)
cam_path(cam1, [(1, (17, 20, 11), (0, 7.4, 7.5)), (CALL + 14, (15, 18, 13), (0, 7.4, 8.8))], (1, CALL + 14))
cam2 = mk_cam("Cam2_Herd", 26)
cam_path(cam2, [(CALL + 15, (38, -16, 28), (-6, 8, 4)), (F1, (44, 6, 26), (-8, 28, 4))], (CALL + 15, F1))
text_tag("TB_Stunned", "STUNNED", 3, Vector((-14, 10, 12.5)), cam1, "ffd23c", CLEAR - 3, 1.0)
text_tag("TB_Clear", "STUN CLEARED", CLEAR + 2, Vector((-14, 10, 12.5)), cam2, "ffffff", 40, 1.0)
text_tag("TB_Dmg", "-50% DAMAGE", CALL + 20, Vector((0, 0, 17)), cam2, "7dffa8", 60, 1.0)
text_tag("TB_Spd", "+50% SPEED", CLEAR + 24, Vector((-14, 30, 12)), cam2, "7dffa8", 56, 1.0)
text_tag("TB_RangeTag", "40 STUDS  6 S", CALL + 40, Vector((18, 18, 2)), cam2, "ffffff", 60, 0.9)
cuts([(1, cam1), (CALL + 15, cam2)])
SCENE = {"name": "tbellow"}
