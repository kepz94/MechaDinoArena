# Scene: BLOOM TANK - B Bubbling pool (Kepu 2026-12-11 14:53), body C Bowl (the Glow Pod Toss the tank changes, 14:30). The
# pod is bowled low (release 0.34 s, 0.37 s flight), splats and the zone opens as a bubbling lime pool, radius 27 (the
# tank's; 20 without it): bubbles rise and pop, ripples run out, vapour hangs over it, the edge glows. At the end (3 s, star)
# the whole pool splashes up in a wave: +5 for squadmates, 1.5 s more slow for enemies.
import bpy, math, random
from mathutils import Vector
random.seed(171)
F0, F1 = 1, FT(4.6) + 6
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); ob_ = KIT["obloom"]; show_only("obloom")
(st, al) = targets(1)
apply_track("bloom", F1); no_hooks(F0, F1)
REL, LAND, END = FT(0.34), FT(0.71), FT(3.71)
cam2 = mk_cam("Cam2_Pool", 26); CAMT[0] = cam2
G = (0.66, 1.0, 0.24, 1); GW = (0.9, 1.0, 0.7, 1); AMB = (1.0, 0.76, 0.35, 1)
TO = Bv(0, 0, -38); R = 27.0
r_idle(F0, F1, lean=lambda f: -6 * pulse(f, LAND, 1, 6) + 3 * env(f, LAND, END, 6) * math.sin(f * 0.3), jaw=lambda f: -10 * env(f, LAND + 4, END, 6))
for f in range(F0, F1 + 1):
    mkey(ob_["glow"], f, 3 + 3 * math.sin(f * 0.25) + 14 * pulse(f, END, 1, 6))
# the pod: from the hands, low bowl arc
H0 = hands(REL)
pp = lambda f: arc_pts(min(1.0, max(0.0, (f - REL) / (LAND - REL))), H0, TO + Vector((0, 0, 0.8)), 4.0)
glob("OB_Pod", REL, LAND - 1, pp, AMB, 0.9, 18, 4)
pfx("OB_PodMist", {"f0": REL, "f1": LAND - 1, "rate": 70, "o": lambda f, i, r: pp(f), "spd": (0, 1), "life": (0.3, 0.6), "s0": 0.6, "s1": 0.1, "rgb": G, "strength": 10, "seed": 400})
# splat + the pool
flash_fx("OB_Splat", LAND, TO + Vector((0, 0, 2)), GW, 5.0, 16, 6)
ring_fx("OB_SplatRing", LAND, 8, TO + Vector((0, 0, 0.4)), 1.0, R, emit_mat("FX_PoolRing", G, 8.0), 0.04)
pfx("OB_Splash", {"fb": LAND, "n": 60, "o": TO + Vector((0, 0, 1)), "up": 1, "spd": (8, 22), "g": 30, "life": (0.5, 1.0), "s0": 0.7, "s1": 0.3, "rgb": G, "strength": 6, "seed": 401, "floor": 0.3})
gR = lambda f: R * ease_out((f - LAND) / 7.0) if LAND <= f <= END + 10 else 0.0
alive = lambda f: 1.0 if f <= END else max(0.0, 1 - (f - END) / 10.0)
M_POOL = glass_mat("FX_Pool", (0.22, 0.55, 0.06, 1), 0.88, 0.06, 0.05)
M_POOL2 = glass_mat("FX_Pool2", (0.4, 0.8, 0.12, 1), 0.65, 0.14, 0.03)
keyed_obj("OB_PoolDisc", disc_mesh("RWDiscM"), M_POOL, range(F0, F1 + 1), lambda f: (TO + Vector((0, 0, 0.12)), (gR(f),) * 3, alive(f), None) if gR(f) > 0 else None)
keyed_obj("OB_PoolDisc2", disc_mesh("RWDiscM"), M_POOL2, range(F0, F1 + 1), lambda f: (TO + Vector((0, 0, 0.15)), (gR(f) * 0.8,) * 3, alive(f), None) if gR(f) > 0 else None)
edge = fxobj("OB_Edge", torus_mesh("RWEdgeM", 1.0, 0.012, 'Z', 96, 6), emit_mat("FX_PoolEdge", GW, 9.0))
edge.location = TO + Vector((0, 0, 0.25))
for f in range(F0, F1 + 1):
    s = gR(f); edge.scale = (s, s, max(0.001, s)); edge.keyframe_insert("scale", frame=f); key_color(edge, f, (1, 1, 1, alive(f)))
point_light("OB_Lt", TO + Vector((0, 0, 6)), G[:3], [(1, 0), (LAND - 1, 0), (LAND, 4000), (LAND + 8, 1500), (END, 1500), (END + 1, 2500), (END + 12, 0)])
for k in range(0, (END - LAND) // 14):
    ring_fx(f"OB_Ripple{k}", LAND + 4 + k * 14, 22, TO + Vector((0, 0, 0.3)), 1.0, R * 0.8, emit_mat("FX_Ripple", GW, 3.0), 0.05, a0=0.5)
inpool = lambda f, i, r: TO + Vector((math.cos(r[10] * 6.28) * math.sqrt(r[11]) * R * 0.92, math.sin(r[10] * 6.28) * math.sqrt(r[11]) * R * 0.92, 0.3))
M_BUB = glass_mat("FX_Bubble", (0.75, 1.0, 0.45, 1), 0.6, 0.35, 0.02)
pfx("OB_Bub", {"f0": LAND + 3, "f1": END - 4, "rate": 40, "o": inpool, "dir": Vector((0, 0, 1)), "spd": (0.6, 1.6), "life": (0.5, 1.0), "s0": 0.4, "s1": 1.8, "m": M_BUB, "seed": 420, "fadepow": 6})
pfx("OB_Pop", {"f0": LAND + 10, "f1": END - 2, "rate": 30, "o": lambda f, i, r: inpool(f, i, r) + Vector((0, 0, 0.8 + r[9])), "spd": (2, 5), "up": 1, "g": 12, "life": (0.2, 0.4), "s0": 0.35, "s1": 0.1, "rgb": GW, "strength": 10, "seed": 421})
pfx("OB_Vapour", {"f0": LAND + 2, "f1": END, "rate": 9, "o": inpool, "dir": Vector((0, 0, 1)), "spd": (0.5, 1.2), "life": (1.5, 2.2), "s0": 4.0, "s1": 8.0, "mesh": "puff", "rgb": (0.7, 0.95, 0.45, 1), "a0": 0.35, "fadein": 0.25, "seed": 422})
# the end pulse (star): the pool heaves up in a wave
ring_fx("OB_Wave", END, 14, TO + Vector((0, 0, 0.6)), R * 0.3, R * 1.15, emit_mat("FX_Wave", G, 6.0), 0.05)
flash_fx("OB_EndFlash", END, TO + Vector((0, 0, 3)), GW, 2.5, 6, 6)
pfx("OB_Wall", {"fb": END, "n": 110, "o": lambda f, i, r: TO + Vector((math.cos(i / 110 * 6.28) * R * (0.6 + 0.4 * r[11]), math.sin(i / 110 * 6.28) * R * (0.6 + 0.4 * r[11]), 0.5)),
                "dir": lambda f, i, r: Vector((math.cos(i / 110 * 6.28) * 0.3, math.sin(i / 110 * 6.28) * 0.3, 1)), "cone": 0.3, "spd": (10, 20), "g": 30, "life": (0.6, 1.0), "s0": 0.8, "s1": 0.4, "rgb": G, "strength": 7, "seed": 440, "floor": 0.3})
text_tag("OB_Tag", "+5 SQUAD, SLOWED 1.5 S MORE", END + 4, TO + Vector((0, -4, 14)), cam2, "a8ff3c", 30, 1.5)
text_tag("OB_TagR", "RADIUS 27 (20 WITHOUT THE TANK)", LAND + 12, TO + Vector((0, -4, 14)), cam2, "ffffff", END - LAND - 16, 1.4)
cam1 = mk_cam("Cam1_Bowl", 28)
cam_path(cam1, [(1, (18, -14, 9), (0, 2, ZZ - 1)), (REL + 3, (17, -10, 9), (0, 6, ZZ - 1))], (1, REL + 3))
cam_path(cam2, [(REL + 4, (40, -4, 26), (0, 36, 2)), (F1, (44, 0, 28), (0, 40, 2))], (REL + 4, F1), shake_fn=lambda f: 0.3 * pulse(f, LAND, 1, 4) + 0.3 * pulse(f, END, 1, 4))
cuts([(1, cam1), (REL + 4, cam2)])
SCENE = {"name": "rw_bloom"}
