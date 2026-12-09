# Scene: PORTAL FEATHERS (Tail Rings) at full power - the RIFT: the first press drops ring A where the troodon stands and it
# sprints (up to 250 studs, faster the further it runs), the second press drops ring B. The rift stays open 30 s and anyone
# can step through (A <-> B). Recharge 45 s.
import bpy, bmesh, math, random
from mathutils import Vector, Matrix
random.seed(71)
F0, F1 = 1, 150
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); op = KIT["oportal"]
show_only("oportal")
P1, RUN0, RUN1, P2 = 10, 16, 58, 62
RUNY = 62.0
ENTER, POP = 96, 100
rroot.location = (5.0, -9.0, RZ0); rroot.rotation_euler.z = rad(0)
bake(proot, "location", 1, lambda f: RUNY * sstep(RUN0, RUN1, f) ** 1.15, F0, F1)
runw = lambda f: env(f, RUN0 - 2, RUN1 + 2, 4)
p_idle(F0, F1, lean=lambda f: 14 * runw(f), neck=lambda f: -8 * runw(f))
d_walk(F0, F1, run=runw, per=8.0)
bake(rroot, "location", 1, lambda f: -9.0 + 8.5 * sstep(70, ENTER, f) if f < POP else RUNY - 3.5, F0, F1)
bake(rroot, "location", 0, lambda f: 5.0 - 5.0 * sstep(70, ENTER, f) if f < POP else 9.0 * sstep(POP, POP + 24, f), F0, F1)
bake(rroot, "rotation_euler", 2, lambda f: 0.0 if f < POP else rad(-80) * sstep(POP, POP + 8, f), F0, F1)
r_idle(F0, F1, run=lambda f: env(f, 70, ENTER, 4) + env(f, POP, POP + 20, 4))
no_hooks(F0, F1)
for f in range(F0, F1 + 1):
    mkey(op["glow"], f, 3 + 6 * pulse(f, P1, 1, 8) + 6 * pulse(f, P2, 1, 8))
M_T = (0.25, 0.94, 0.85, 1)
M_SW = emit_mat("FX_PortalSwirl", M_T, 2.2)
ENDS = {}
for (rg, c, R), nm, fdrop, at in ((op["rings"][0], "A", P1, Vector((0, -1.5, 0))), (op["rings"][1], "B", P2, Vector((0, RUNY - 3.5, 0)))):
    fly = fly_copy(rg, f"OP_Fly{nm}", fdrop)
    S0 = world_of(c, PS["Tail2"], fdrop)
    GOAL = at + Vector((0, 0, 3.4))
    for f in range(F0, F1 + 1):
        t = sstep(fdrop, fdrop + 8, f)
        keyed_world(fly, f, S0.lerp(GOAL, t) if f >= fdrop else S0)
        key_scale(fly, f, 1.0 + 3.0 * sstep(fdrop + 4, fdrop + 12, f) if f >= fdrop else 1.0)
    me = bpy.data.meshes.new(f"OPSwirlM{nm}"); bm = bmesh.new()
    bmesh.ops.create_circle(bm, cap_ends=True, segments=48, radius=2.9)
    bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=Matrix.Rotation(math.radians(90), 3, 'X'))
    bm.to_mesh(me); bm.free()
    sw = fxobj(f"OP_Swirl{nm}", me, M_SW); sw.location = GOAL
    key_scale(sw, 1, 0); key_scale(sw, fdrop + 6, 0); key_scale(sw, fdrop + 14, 1.0)
    for f in range(fdrop + 6, F1 + 1, 2):
        key_color(sw, f, (1, 1, 1, 0.35 + 0.15 * math.sin(f * 0.5)))
    flash_fx(f"OP_Open{nm}", fdrop + 10, GOAL, M_T, 4.0, 14, 7)
    ring_fx(f"OP_Ground{nm}", fdrop + 9, 14, at + Vector((0, 0, 0.2)), 1.0, 7.0, emit_mat(f"FX_PortalRing{nm}", M_T, 5.0), 0.1)
    ENDS[nm] = GOAL
speed_lines("OP_Spd", RUN0 + 4, RUN1, lambda f: Vector((0, RUNY * sstep(RUN0, RUN1, f) ** 1.15, ZZ)), n=3, spread=(2.0, 5.0), zr=(-3, 6))
# the rift line on the ground between the ends while it is open
M_LINE = emit_mat("FX_RiftLine", M_T, 3.0)
for k in range(16):
    d = fxobj(f"OP_Dash{k}", ico_mesh("OPDashM", 0.22, 1), M_LINE)
    d.location = Vector((0, -1.5 + (RUNY + 3.0) * k / 15.0, 0.25))
    key_scale(d, 1, 0); key_scale(d, P2 + 10 + k, 0); key_scale(d, P2 + 12 + k, 1.0)
# the squadmate steps into A and comes out of B
flash_fx("OP_In", ENTER, ENDS["A"], (1, 1, 1, 1), 3.5, 16, 6)
flash_fx("OP_Out", POP, ENDS["B"], (1, 1, 1, 1), 4.0, 16, 7)
cam1 = mk_cam("Cam1_Drop", 26)
cam_path(cam1, [(1, (10, -14, ZZ + 4), (0, -3, ZZ - 1)), (RUN0 + 6, (12, -12, ZZ + 6), (0, 4, ZZ - 1))], (1, RUN0 + 6))
cam2 = mk_cam("Cam2_Run", 22)
cam_path(cam2, [(RUN0 + 7, (34, 10, 18), (0, 22, 4)), (P2 + 14, (40, 46, 22), (0, 56, 4))], (RUN0 + 7, P2 + 14))
cam3 = mk_cam("Cam3_Rift", 22)
cam_path(cam3, [(P2 + 15, (52, -24, 36), (0, 30, 2)), (F1, (56, -18, 38), (0, 32, 2))], (P2 + 15, F1))
text_tag("OP_A", "RING A", P1 + 12, ENDS["A"] + Vector((0, 0, 4.5)), cam1, "40f0d8", RUN0 - P1, 1.0)
text_tag("OP_Run", "RUN UP TO 250 STUDS", RUN0 + 10, Vector((0, 30, 16)), cam2, "ffffff", 40, 2.0)
text_tag("OP_B", "RING B", P2 + 16, ENDS["B"] + Vector((0, 0, 6.0)), cam3, "40f0d8", 30, 3.2)
text_tag("OP_Open", "OPEN 30 S, ANYONE CAN USE IT", ENTER - 14, Vector((0, 30, 18)), cam3, "ffffff", F1 - ENTER + 14, 3.2)
cuts([(1, cam1), (RUN0 + 7, cam2), (P2 + 15, cam3)])
SCENE = {"name": "oportal"}
