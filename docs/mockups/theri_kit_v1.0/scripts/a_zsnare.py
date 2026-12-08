# Scene: SNARE WIRES (Tail Spool Rig, Bola) - the tail curls up and whirls the bola on its wire, then slings it 50 studs at
# the raptor (reach 160 at full power): it wraps the legs, HELD 2 s and 12 damage. Three bolas ready at once (full power).
import bpy, math, random
from mathutils import Vector
random.seed(71)
F0, F1 = 1, 140
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); zs = KIT["zsnare"]
show_only("zsnare")
RX0, RY0 = 9.0, 50.0
rroot.location = (RX0, RY0, RZ0); rroot.rotation_euler.z = rad(-70)
WH0, THROW, FLY = 4, 22, 14
HIT = THROW + FLY
HELD1 = HIT + 48
def pitch(f, k): return -10.0 * env(f, WH0, THROW + 2, 4) + 14.0 * pulse(f, THROW, 2, 5)
def yaw(f, k): return 10.0 * math.sin(f * 0.9) * env(f, WH0, THROW, 4) * (k / 5)
p_idle(F0, F1, lean=lambda f: 4 * pulse(f, THROW, 2, 6))
idle_tail(PS, F0, F1, extra=lambda f, k: (pitch(f, k), yaw(f, k)), amp=0.4)
z_walk(F0, F1, crouch=lambda f: 0.15 * env(f, WH0, THROW + 4, 4))
r_idle(F0, F1, lean=lambda f: -10 * pulse(f, HIT, 1, 5) + 6 * env(f, HIT, HELD1, 6) * math.sin(f * 0.8),
       head=lambda f: 12 * pulse(f, HIT, 1, 5), run=lambda f: 0.45 * (1 - sstep(HIT - 4, HIT, f)) + 0.6 * sstep(HELD1, HELD1 + 6, f), per=9.0)
def rx(f): return RX0 - 7.0 * (1 - f / HIT) if f < HIT else (RX0 if f < HELD1 else RX0 + 0.55 * (f - HELD1))
bake(rroot, "location", 0, rx, F0, F1)
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.5 * pulse(f, HIT, 1, 4) + 0.15 * env(f, HIT, HELD1, 3) * (0.5 + 0.5 * math.sin(f * 0.7)))
    skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0); skey("p_flash", f, 0.0); skey("p_stun", f, 0.0)
    mkey(zs["glow"], f, 2.5 + 6 * env(f, WH0, THROW, 3) + 10 * pulse(f, THROW, 1, 4))
scn["r_glowcol"] = (0.6, 1.0, 0.25)
scn.frame_set(1); bpy.context.view_layer.update()
fly = dup_tree(zs["bola"], "ZS_Fly")
hide_tree(zs["bola"], WH0, 118)
show_tree(fly, WH0, HIT + 1)
TIP = {f: world_of(Vector((0, -14.8, -1.0)), PS["Tail5"], f) for f in range(F0, F1 + 1)}
def rpos(f):
    scn.frame_set(f); return rroot.matrix_world.translation.copy()
END = rpos(HIT) + Vector((0, 0, -RZ0 + 2.0))
BP = {}
for f in range(WH0, HIT + 1):
    if f < THROW:
        a = 2 * math.pi * 2.2 * (f - WH0) / 24.0
        p = TIP[f] + Vector((math.cos(a) * 3.0, 0, math.sin(a) * 3.0 + 1.0))
    else:
        u = (f - THROW) / FLY
        p0 = TIP[THROW] + Vector((3.0, 0, 1.0))
        p = p0.lerp(END, u) + Vector((0, 0, 10 * math.sin(math.pi * u)))
    BP[f] = p
    fly.location = p; fly.keyframe_insert("location", frame=f)
    fly.rotation_euler = (0, 0, rad(40 * f)); fly.keyframe_insert("rotation_euler", frame=f)
M_WIRE = emit_mat("FX_SnareWire", (0.6, 1.0, 0.25, 1), 4.0, False)
wire = keyed_curve("ZS_WhirlWire", lambda f: [TIP.get(f, TIP[F0]), TIP.get(f, TIP[F0]).lerp(BP.get(f, BP[WH0]), 0.5), BP.get(f, BP[WH0])], WH0, THROW, 0.05, M_WIRE, 3)
key_hide(wire, 1, True); key_hide(wire, WH0 - 1, True); key_hide(wire, WH0, False); key_hide(wire, THROW, True)
for k in range(FLY // 2):
    f = THROW + 2 * k
    tr = fxobj(f"ZS_Tr{k}", ico_mesh("ZSTrM", 0.35, 1), emit_mat("FX_SnareTrail", (0.6, 1.0, 0.25, 1), 4.0)); tr.location = BP[f]
    key_scale(tr, 1, 0); key_scale(tr, f - 1, 0); key_scale(tr, f, 1.0); key_scale(tr, f + 8, 0.2); key_scale(tr, f + 9, 0)
    key_color(tr, f, (1, 1, 1, 0.8)); key_color(tr, f + 8, (1, 1, 1, 0))
# the wrap: four wire loops round the raptor's legs, tightening, for 2 s; then they drop
for k in range(4):
    lp = fxobj(f"ZS_Loop{k}", torus_mesh(f"ZSLoopM{k}", 1.0, 0.07, 'Z', 40, 6), M_WIRE)
    key_scale(lp, 1, 0); key_scale(lp, HIT - 1 + k, 0)
    for f in range(HIT + k, HELD1 + 14):
        c = rpos(f) + Vector((0, 0, -RZ0 + 0.8 + 1.1 * k))
        drop = sstep(HELD1, HELD1 + 12, f)
        lp.location = c + Vector((0, 0, -(0.8 + 1.1 * k) * drop)); lp.keyframe_insert("location", frame=f)
        r = 4.0 - 1.8 * sstep(HIT + k, HIT + k + 4, f) + 0.6 * drop
        key_scale(lp, f, (r, r * 0.8, 1.0)); key_color(lp, f, (1, 1, 1, 1 - drop))
        lp.rotation_euler = (rad(8 * math.sin(k + f * 0.3)), 0, rad(15 * k)); lp.keyframe_insert("rotation_euler", frame=f)
    key_scale(lp, HELD1 + 14, 0)
flash_fx("ZS_Hit", HIT, END + Vector((0, 0, 1)), (0.6, 1.0, 0.3, 1), 3.0, 14, 6)
for k in range(8):
    spark(f"ZS_Sp{k}", HIT, END + Vector((0, 0, 1)), Vector((random.uniform(-7, 7), random.uniform(-7, 7), random.uniform(2, 8))), 10, (0.7, 1.0, 0.4, 1), 10, 0.07)
cam1 = mk_cam("Cam1_Tail", 28)
cam_path(cam1, [(1, (24, -30, 26), (0, -12, 12)), (THROW - 1, (22, -28, 25), (0, -10, 13))], (1, THROW - 1))
cam2 = mk_cam("Cam2_Fly", 24)
cam_path(cam2, [(THROW, (18, -14, 6), (0, 0, 0)), (HIT - 1, (16, -16, 4), (0, 0, 0))], (THROW, HIT - 1), follow=lambda f: BP.get(f, BP[HIT]))
cam3 = mk_cam("Cam3_Held", 28)
cam_path(cam3, [(HIT, (26, RY0 - 18, 13), (RX0 - 6, RY0, 5)), (F1, (28, RY0 - 12, 14), (RX0 - 3, RY0, 5))], (HIT, F1),
         shake_fn=lambda f: 0.12 * pulse(f, HIT, 1, 3))
number("ZS_Num", "12", HIT + 1, END + Vector((0, 0, 8)), cam3, "b6ff6a", 2.0, 32, 2.4)
text_tag("ZS_Held", "HELD 2 S", HIT + 6, END + Vector((-3, 0, 11)), cam3, "b6ff6a", 50, 1.3)
text_tag("ZS_Three", "3 BOLAS READY", HELD1 + 4, END + Vector((-3, -2, 9)), cam3, "ffffff", 46, 1.1)
cuts([(1, cam1), (THROW, cam2), (HIT, cam3)])
SCENE = {"name": "zsnare"}
