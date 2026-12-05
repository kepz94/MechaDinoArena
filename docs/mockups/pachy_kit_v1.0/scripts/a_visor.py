# Scene: DOME VISOR - goggles flare, temple emitters project a curved hex field in front of the face (1.5 s),
# a raptor pounce bites the wall (ripple + sparks, knocked back), a Shock Cannon ball splashes on it, field folds away.
import bpy, math, random
from mathutils import Matrix, Vector
random.seed(74)
F0, F1 = 1, 150
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all()
dv = KIT["visor"]
ON, BITE, BALL0, BALL, OFF = 30, 44, 52, 60, 66
RYa, RYb = 24.0, 31.0
def RY(f):
    if f < 34: return RYa
    if f < BITE: return RYa + (16.8 - RYa) * sstep(34, BITE, f)
    return 16.8 + (RYb - 16.8) * (1 - (1 - min(1.0, (f - BITE) / 18)) ** 2.4)
def RZ(f):
    if 34 <= f < BITE + 18:
        if f < BITE: return RZ0 + 5.6 * math.sin(math.pi * 0.5 * (f - 34) / (BITE - 34))
        t = (f - BITE) / 18; return RZ0 + 5.6 * (1 - t) ** 2 + 2.0 * math.sin(math.pi * t) * 0.6
    return RZ0
bake(rroot, "location", 1, RY, F0, F1)
bake(rroot, "location", 2, RZ, F0, F1)
scn["r_glowcol"] = (0.45, 0.9, 1.0)
r_idle(F0, F1, lean=lambda f: -28 * env(f, 34, BITE + 2, 3) + 24 * env(f, BITE, BITE + 20, 3),
       neck=lambda f: 18 * env(f, 34, BITE + 2, 3), head=lambda f: 10 * env(f, 34, BITE, 3) - 12 * env(f, BITE, BITE + 16, 3),
       jaw=lambda f: -40 * env(f, 36, BITE + 1, 3), run=lambda f: 0.6 * env(f, 26, 36, 3), per=7.0)
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.45 * pulse(f, BITE, 1, 3)); skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0)
p_idle(F0, F1, lean=lambda f: 3 * env(f, ON - 4, OFF, 4) - 3 * pulse(f, BITE, 1, 4), neck=lambda f: -6 * env(f, ON - 4, OFF, 4),
       head=lambda f: -5 * env(f, ON - 4, OFF, 4) + 3 * pulse(f, BITE, 1, 4))
p_legs(F0, F1, crouch=lambda f: 0.25 * env(f, ON - 4, OFF, 4))
bake(proot, "location", 2, lambda f: PZ0 - 0.35 * env(f, ON - 4, OFF, 4), F0, F1)
for f in range(F0, F1 + 1):
    mkey(dv["lens"], f, 1.2 + 8 * pulse(f, ON - 1, 1, 4) + 3.5 * env(f, ON, OFF + 4, 2) + 4 * pulse(f, BITE, 1, 3) + 4 * pulse(f, BALL, 1, 3))
    mkey(dv["tip"], f, 2.0 + 10 * env(f, ON - 1, OFF + 2, 1))

# the field: a curved hex wall on the head (fresnel cyan + hex edges), snaps up, ripples on hits, folds away
head = PS["Head"]
M_FIELD = emit_mat("FX_VisorField", (0.4, 0.92, 1.0, 1), 3.0, True, True, "voronoi_edges")
fld = fxobj("DV_Field", visor_field_mesh("DV_FieldMesh"), M_FIELD)
scn.frame_set(1)
fld.matrix_world = Matrix.Translation(world_of(Vector((0, 8.6, 7.3)), head, 1))
bpy.context.view_layer.update(); fld.parent = head; fld.matrix_parent_inverse = head.matrix_world.inverted()
M_EDGE = emit_mat("FX_VisorEdge", (0.6, 0.97, 1.0, 1), 6.0)
def fieldA(f):
    a = 0.0
    if ON <= f <= OFF + 5:
        a = sstep(ON, ON + 3, f) * (1 - sstep(OFF, OFF + 5, f))
    return a
for f in range(F0, F1 + 1):
    a = fieldA(f)
    s = 0.55 + 0.45 * back_ease(ON, ON + 4, f, 1.3)
    fld.scale = (s, s, (0.15 + 0.85 * sstep(ON, ON + 3, f)) * (1 - 0.8 * sstep(OFF, OFF + 5, f))); fld.keyframe_insert("scale", frame=f)
    key_color(fld, f, (1, 1, 1, a * (0.75 + 0.6 * pulse(f, BITE, 1, 5) + 0.6 * pulse(f, BALL, 1, 5) + 0.08 * math.sin(f * 1.7))))
# a scanline that sweeps up the wall when it appears
scan = fxobj("DV_Scan", visor_field_mesh("DV_ScanMesh", 5.85, 0.12, -60, 60, 24, 1), M_EDGE)
scan.matrix_world = fld.matrix_world.copy()
bpy.context.view_layer.update(); scan.parent = head; scan.matrix_parent_inverse = head.matrix_world.inverted()
z0 = scan.location.z
for f in range(F0, F1 + 1):
    t = sstep(ON, ON + 5, f)
    scan.location.z = z0 - 2.6 + 5.2 * t; scan.keyframe_insert("location", index=2, frame=f)
    key_color(scan, f, (1, 1, 1, env(f, ON, ON + 6, 1)))
    key_scale(scan, f, 1.0 if ON <= f <= ON + 6 else 0.0)
# projection beams from the temple prongs to the wall's ends
def beam_pts(i, side_deg):
    def fn(f):
        e = world_of(dv["emitters"][i], head, f)
        c = world_of(Vector((0, 8.6, 7.3)), head, f)
        a = math.radians(side_deg)
        tip = c + Vector((math.sin(a) * 5.8, math.cos(a) * 5.8, 0))
        return [e, e.lerp(tip, 0.5), tip]
    return fn
for i, sd in ((0, 58), (1, -58)):
    bm_ = keyed_curve(f"DV_Beam{i}", beam_pts(i, sd), ON - 1, ON + 8, 0.035, M_EDGE)
    key_hide(bm_, 1, True); key_hide(bm_, ON - 1, True); key_hide(bm_, ON, False); key_hide(bm_, ON + 7, True)
# hit 1: raptor pounce bite on the wall
P_BITE = Vector((0.0, 14.1, 13.4))
M_RIP = emit_mat("FX_VisorRipple", (0.55, 0.95, 1.0, 1), 6.0)
ring_fx("DV_Rip1", BITE, 10, P_BITE, 0.3, 3.4, M_RIP, 0.06, 'Y', 1.0)
ring_fx("DV_Rip1b", BITE + 2, 10, P_BITE, 0.2, 2.2, M_RIP, 0.04, 'Y', 0.8)
flash_fx("DV_Hit1", BITE, P_BITE, (0.7, 0.97, 1.0, 1), 2.4, 16, 5)
for k in range(14):
    spark(f"DV_Spark1_{k}", BITE, P_BITE, Vector((random.uniform(-7, 7), random.uniform(1, 7), random.uniform(-2, 7))), 9, (0.6, 0.95, 1.0, 1), 14)
point_light("DV_HitLight1", P_BITE, (0.5, 0.9, 1.0), [(BITE - 1, 0), (BITE, 6000), (BITE + 6, 0)])
# hit 2: a Shock Cannon ball from the right front splashes on the wall
M_BALL = emit_mat("FX_ShockBall", (0.5, 0.92, 1.0, 1), 10.0)
ball = fxobj("DV_Ball", ico_mesh("BallMesh", 0.55, 2), M_BALL)
P_BALL = Vector((2.9, 13.4, 15.2)); SRC = Vector((14.0, 36.0, 11.0))
key_scale(ball, 1, 0); key_scale(ball, BALL0 - 1, 0)
for f in range(BALL0, BALL + 1):
    t = (f - BALL0) / (BALL - BALL0)
    key_loc(ball, f, SRC.lerp(P_BALL, t)); key_scale(ball, f, 1.0 + 0.15 * math.sin(f * 3))
    key_color(ball, f, (1, 1, 1, 1))
key_scale(ball, BALL + 1, 0)
bpy.context.view_layer.update()
blt = point_light("DV_BallLight", (0, 0, 0), (0.5, 0.9, 1.0), [(BALL0 - 1, 0), (BALL0, 1500), (BALL, 1500), (BALL + 1, 7000), (BALL + 6, 0)], parent=ball)
bolts_m = emit_mat("FX_BallBolt", (0.75, 0.97, 1.0, 1), 8.0)
bolt_flipbook("DV_BallArc", BALL0, BALL - 1, lambda f: (SRC.lerp(P_BALL, (f - BALL0) / (BALL - BALL0)) + Vector((random.uniform(-.6, .6), 0, random.uniform(-.6, .6))),
                                                      SRC.lerp(P_BALL, (f - BALL0) / (BALL - BALL0)) + Vector((random.uniform(-.8, .8), random.uniform(.5, 1.5), random.uniform(-.8, .8)))),
              bolts_m, 0.03, n=5, jit=0.25)
ring_fx("DV_Rip2", BALL, 10, P_BALL, 0.3, 3.8, M_RIP, 0.06, 'Y', 1.0, rot=(0, 0, rad(-28)))
flash_fx("DV_Hit2", BALL, P_BALL, (0.7, 0.97, 1.0, 1), 3.0, 18, 6)
bolt_flipbook("DV_Splash", BALL, BALL + 8, lambda f: (P_BALL, P_BALL + Vector((random.uniform(-3, 3), random.uniform(-0.5, 1.0), random.uniform(-3, 3)))),
              bolts_m, 0.035, n=6, jit=0.35)
for k in range(12):
    spark(f"DV_Spark2_{k}", BALL, P_BALL, Vector((random.uniform(-2, 8), random.uniform(1, 8), random.uniform(-3, 7))), 9, (0.6, 0.95, 1.0, 1), 14)

cam1 = mk_cam("Cam1_Goggles", 45, "DV_LensR", 4.0)
cam_path(cam1, [(1, (6.5, 15.5, 16.5), (0.4, 9.2, 15.0)), (ON - 1, (5.5, 14.5, 16.0), (0.4, 9.4, 15.0))], (1, ON - 1))
cam2 = mk_cam("Cam2_Wall", 30)
cam_path(cam2, [(ON, (21, 12, 14), (0, 15, 12)), (78, (20, 15, 13), (0, 16, 12))], (ON, 78),
         shake_fn=lambda f: 0.15 * pulse(f, BITE, 1, 3) + 0.15 * pulse(f, BALL, 1, 3))
cam3 = mk_cam("Cam3_Front", 32, "DV_LensL", 5.6)
cam_path(cam3, [(79, (-8, 22, 13), (0, 10, 14.5)), (F1, (-6, 21, 14), (0, 10, 15))], (79, F1))
cuts([(1, cam1), (ON, cam2), (79, cam3)])
SCENE = {"name": "visor"}
