# Scene: PORTAL RIFT - B Space tear (Kepu 2026-12-11 14:53), body A Tail plant (14:30). Press 1: the tail slaps down and end
# A tears open under the troodon (a jagged rip with a dark core and a crackling teal edge); it runs (placing the rift, up to
# 1.55x faster) laying a dashed energy line; press 2 (1.6 s): a skid, the tail slaps again and end B tears open. Distortion
# rings pulse round both ends; the line lights fully once both are open (30 s).
# v0.1.1 (Kepu 2026-12-11 15:33): the troodon is hidden from the tail plant at end A to end B ("Placing run + travel",
# "Nothing at all", "Hide both"): no body, no run trail, no dashed line while it runs; the whole line appears when end B opens.
import bpy, math, random
from mathutils import Vector
random.seed(161)
F0, F1 = 1, FT(3.4) + 6
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); op = KIT["oportal"]; show_only("oportal")
apply_track("portal", F1); no_hooks(F0, F1)
rroot.location = (30, 80, RZ0); rroot.hide_render = True
for c in rroot.children_recursive: c.hide_render = True
OA, OB = FT(0.15), FT(1.7)
cam2 = mk_cam("Cam2_Rift", 24); CAMT[0] = cam2
T = (0.25, 0.94, 0.85, 1); TW = (0.84, 1.0, 0.98, 1)
A, Bp = Bv(0, 0, 16), Bv(0, 0, 16 - 52)
for f in range(F0, F1 + 1):
    mkey(op["glow"], f, 3 + 8 * env(f, 1, OA + 6, 3) + 10 * pulse(f, OB, 1, 6))
hide_tree(op["rings"][0][0], OA); hide_tree(op["rings"][1][0], OB)
M_CORE = glass_mat("FX_TearCore", (0.02, 0.05, 0.12, 1), 0.92, 0.15, 0.3)
M_EDGE = emit_mat("FX_TearEdge", T, 22.0); M_CRK = emit_mat("FX_TearCrk", TW, 26.0); M_DASH = emit_mat("FX_RiftDash", T, 12.0)
CY = 6.5
def tear(nm, C, f0, seed):
    rng = random.Random(seed)
    g = lambda f: ease_out((f - f0) / 8.0) if f >= f0 else 0.0
    core = keyed_obj(f"OP_Core{nm}", disc_mesh("RWDiscM"), M_CORE, range(F0, F1 + 1),
                     lambda f: (C + Vector((0, 0, CY)), (3.4 * g(f), 1, 5.4 * g(f)), 1.0, (math.radians(90), 0, 0)) if g(f) > 0 else None)
    # the jagged rim: a new rip outline every 2 frames
    def rim(f):
        if g(f) <= 0: return None
        pts = []
        for k in range(15):
            a = k / 14 * 2 * math.pi; r = (1.0 + 0.32 * rng.random()) * g(f)
            pts.append(C + Vector((math.cos(a) * 3.6 * r, 0, CY + math.sin(a) * 5.6 * r)))
        return pts
    for f in range(f0, F1 + 1, 2):
        pts = rim(f)
        if not pts: continue
        ob = bolt_curve(f"OP_Rim{nm}_{f}", pts, 0.22, M_EDGE)
        key_hide(ob, 1, True); key_hide(ob, f - 1, True); key_hide(ob, f, False); key_hide(ob, f + 2, True)
    fork_bolts(f"OP_Crk{nm}", f0 + 4, F1, lambda f: (C + Vector(((rng.random() - .5) * 7, 0, CY + (rng.random() - .5) * 11)) * 1.0,
               C + Vector(((rng.random() - .5) * 10, (rng.random() - .5) * 2, CY + (rng.random() - .5) * 14))), M_CRK, 0.07, 6, 1.4, 1, every=3, seed=seed + 1)
    for k in range(0, (F1 - f0) // 18 + 1):
        ring_fx(f"OP_Dist{nm}{k}", f0 + 6 + k * 18, 18, C + Vector((0, 0, CY)), 5.0, 13.0, emit_mat(f"FX_Dist{nm}", T, 4.0), 0.06, axis='Y', a0=0.6)
    flash_fx(f"OP_Open{nm}", f0, C + Vector((0, 0, CY)), TW, 7.0, 26, 7)
    ring_fx(f"OP_Ground{nm}", f0, 14, C + Vector((0, 0, 0.3)), 1.0, 16.0, emit_mat("FX_TearGround", T, 8.0), 0.16)
    pfx(f"OP_Burst{nm}", {"fb": f0, "n": 36, "o": C + Vector((0, 0, CY)), "spd": (8, 18), "drag": 1.5, "life": (0.4, 0.9), "s0": 0.9, "s1": 0.2, "mesh": "spark", "rgb": TW, "strength": 18, "seed": seed + 2})
    pfx(f"OP_Motes{nm}", {"f0": f0 + 4, "f1": F1, "rate": 14, "o": lambda f, i, r: C + Vector(((r[10] - .5) * 8, (r[11] - .5) * 2, CY + (r[9] - .5) * 12)), "dir": Vector((0, 0, 1)), "cone": 1.0,
                          "spd": (1, 3), "life": (0.6, 1.0), "s0": 0.35, "s1": 0.1, "rgb": T, "strength": 12, "seed": seed + 3})
    point_light(f"OP_Lt{nm}", C + Vector((0, -2, CY)), T[:3], [(1, 0), (f0 - 1, 0), (f0, 9000), (f0 + 8, 3500), (F1, 3500)])
tear("A", A, OA, 200); tear("B", Bp, OB, 300)
# hidden run: every troodon / kit object not already keyed is hidden from OA to OB - 1 (v0.1.1)
KEYED = set()
for rr in (op["rings"][0][0], op["rings"][1][0]): KEYED |= {rr.name} | {c.name for c in rr.children_recursive}   # already hidden at OA / OB above
for o in list(bpy.data.collections["TROO"].all_objects):
    if o.type in ('MESH', 'CURVE') and not o.hide_render and o.name not in KEYED:
        key_hide(o, 1, False); key_hide(o, OA - 1, False); key_hide(o, OA, True); key_hide(o, OB - 1, True); key_hide(o, OB, False)
rr1 = op["rings"][1][0]   # the second ring rides on the hidden troodon until end B: hidden from OA, stays hidden after OB
for o in [rr1] + list(rr1.children_recursive):
    if o.type in ('MESH', 'CURVE'):
        key_hide(o, OA - 1, False); key_hide(o, OA, True); key_hide(o, OB - 1, True); key_hide(o, OB, True)
# the dashed line: all of it appears when end B opens (v0.1.1: nothing is laid while the troodon is hidden)
YS = {}
for f in range(F0, F1 + 1):
    scn.frame_set(f); YS[f] = proot.matrix_world.translation.y
for k in range(int((Bp.y - A.y) / 3) + 1):
    y0 = A.y + k * 3; y1 = min(Bp.y, y0 + 1.8)
    pass_f = OB
    beam(f"OP_Dash{k}", pass_f, F1, lambda f, y0=y0, y1=y1: ((0, y0, 0.45), (0, y1, 0.45)), lambda f: 0.32 if f < OB else 0.5, M_DASH, lambda f: 0.55 if f < OB else 1.0)
pfx("OP_LineSp", {"f0": OB, "f1": F1, "rate": 30, "o": lambda f, i, r: Vector(((r[10] - .5) * 1.5, A.y + r[11] * max(0.0, (min(YS[f], Bp.y) - A.y)), 0.5)), "dir": Vector((0, 0, 1)), "cone": 0.8,
                  "spd": (1.5, 3.5), "life": (0.5, 0.9), "s0": 0.3, "s1": 0.08, "rgb": TW, "strength": 14, "seed": 310})
text_tag("OP_TagHid", "HIDDEN: NO DAMAGE, STUNS OR LOCK-ON", OA + 8, Vector((0, A.y + 14, 12)), cam2, "40f0d8", OB - OA - 10, 1.4)
def tag_hid_follow():   # v0.1.1: the HIDDEN tag rides 32 studs in front of cam2, a little above centre, every frame it shows
    th = bpy.data.objects["OP_TagHid"]
    for f in range(OA + 8, OB):
        scn.frame_set(f)
        th.location = cam2.matrix_world @ Vector((0, 5.0, -32)); th.keyframe_insert("location", frame=f)
text_tag("OP_Tag", "ANYONE CAN TRAVEL IT, 30 S", OB + 10, Vector((0, (A.y + Bp.y) / 2, 16)), cam2, "40f0d8", 40, 1.6)
cam1 = mk_cam("Cam1_Plant", 28)
cam_path(cam1, [(1, (28, -36, 13), (0, -16, ZZ - 1)), (OA + 10, (26, -30, 13), (0, -10, ZZ))], (1, OA + 10))
cam_path(cam2, [(OA + 11, (34, -26, 18), (0, -2, 5)), (OB, (36, 4, 20), (0, 20, 5)), (F1, (40, 6, 24), (0, 10, 5))], (OA + 11, F1), shake_fn=lambda f: 0.3 * pulse(f, OB, 1, 4))
cuts([(1, cam1), (OA + 11, cam2)])
tag_hid_follow()
SCENE = {"name": "rw_portal"}
