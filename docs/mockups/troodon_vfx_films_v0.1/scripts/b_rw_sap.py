# Scene: SAP WALL - B Resin crystal (Kepu 2026-12-11 14:53), body A Heave (14:30). The pod is heaved off the shoulder
# (release 0.34 s), flies 0.5 s and splats; the wall (100 wide, 30 tall at the star) rises as liquid amber in 5 segments from
# the centre out, then a bright sweep runs from the centre to the ends and hardens it into hexagon facets that glint; resin
# shards drop off the ends. Shots that hit it stop.
import bpy, math, random
from mathutils import Vector
random.seed(51)
F0, F1 = 1, FT(3.4) + 6
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); osw = KIT["osapwall"]; show_only("osapwall")
(st, al) = targets(1)
apply_track("sap", F1); no_hooks(F0, F1)
REL, SPLAT = FT(0.34), FT(0.84)
cam2 = mk_cam("Cam2_Wall", 22); CAMT[0] = cam2
r_idle(F0, F1, lean=lambda f: -8 * pulse(f, SPLAT + 2, 1, 6))
A = (1.0, 0.62, 0.12, 1); AW = (1.0, 0.86, 0.55, 1)
WC = Bv(0, 0, -30); W, H, NS = 100.0, 30.0, 5; SW = W / NS
fly = fly_copy(osw["pod"], "OS_Fly", REL)
S0 = world_of(osw["c"], PS["Torso"], REL)
fp = lambda f: arc_pts(min(1.0, max(0.0, (f - REL) / (SPLAT - REL))), S0, WC + Vector((0, 0, 0.8)), 14.0)
for f in range(F0, F1 + 1):
    keyed_world(fly, f, fp(f) if f >= REL else S0)
    key_scale(fly, f, 1.0 if f < SPLAT else 0.0)
pfx("OS_Drip", {"f0": REL, "f1": SPLAT - 1, "rate": 50, "o": lambda f, i, r: fp(f), "dir": Vector((0, 0, -1)), "cone": 0.6, "spd": (0, 2), "g": 20, "life": (0.4, 0.7), "s0": 0.5, "s1": 0.3, "rgb": A, "strength": 6, "seed": 41})
# splat
flash_fx("OS_Splat", SPLAT, WC + Vector((0, 0, 3)), AW, 9.0, 18, 7)
ring_fx("OS_SplatRing", SPLAT, 12, WC + Vector((0, 0, 0.3)), 2.0, 40.0, emit_mat("FX_SapRing", A, 6.0), 0.04)
pfx("OS_Spray", {"fb": SPLAT, "n": 60, "o": WC + Vector((0, 0, 1)), "up": 1, "spd": (12, 30), "g": 40, "drag": 0.6, "life": (0.6, 1.1), "s0": 0.8, "s1": 0.4, "rgb": A, "strength": 5, "seed": 42, "floor": 0.3})
point_light("OS_Lt", WC + Vector((0, -6, 10)), A[:3], [(1, 0), (SPLAT - 1, 0), (SPLAT, 12000), (SPLAT + 10, 3000), (F1, 2500)])
# the wall: liquid amber segments rising from the centre out (stagger 0.05 s, 0.25 s each, overshoot), then hardening
M_RESIN = glass_mat("FX_Resin", (1.0, 0.6, 0.12, 1), 0.82, 0.55, 0.08)
M_HARD = glass_mat("FX_ResinHard", (1.0, 0.8, 0.42, 1), 0.88, 0.3, 0.05)
M_HEX = emit_mat("FX_Hex", AW, 7.0); M_EDGE = emit_mat("FX_ResinEdge", AW, 9.0)
CRY = lambda d: SPLAT + int(round((0.5 + d * 0.12) * 24))   # the sweep reaches segment d (from the centre)
for i in range(NS):
    x = -W / 2 + SW * (i + 0.5); d = abs(i - (NS - 1) / 2); s0 = SPLAT + int(round(d * 0.05 * 24))
    hfn = lambda f, s0=s0: H * back(min(1.0, max(0.0, (f - s0) / 6.0))) if f >= s0 else 0.0
    for nm, m, th, a0 in (("Liq", M_RESIN, 2.0, 1.0), ("Hard", M_HARD, 2.15, 0.0)):
        seg = fxobj(f"OS_Wall{nm}{i}", plane_mesh("RW_Unit", 1, 1), m)
        seg.rotation_euler = (math.radians(90), 0, 0)
        for f in range(F0, F1 + 1):
            h = hfn(f)
            seg.location = Vector((x, WC.y - (0.0 if nm == "Liq" else 1.1), h / 2)); seg.keyframe_insert("location", frame=f)
            seg.scale = (SW - 0.3, max(0.0, h), 1); seg.keyframe_insert("scale", frame=f)
            c = CRY(d)
            a = (1.0 if f < c + 3 else 0.25) if nm == "Liq" else (min(1.0, max(0.0, (f - c) / 4.0)))
            key_color(seg, f, (1, 1, 1, a if h > 0 else 0))
    # top edge glow
    beam(f"OS_Edge{i}", s0, F1, lambda f, x=x, hfn=hfn: ((x - SW / 2, WC.y - 1.2, hfn(f)), (x + SW / 2, WC.y - 1.2, hfn(f))) if hfn(f) > 0.2 else None, 0.28, M_EDGE)
    # hex facets on the front face, appearing as the sweep passes
    c = CRY(d)
    for a_ in range(3):
        for b_ in range(4):
            hx = fxobj(f"OS_Hex{i}_{a_}_{b_}", hex_ring_mesh(), M_HEX)
            hx.rotation_euler = (math.radians(90), 0, 0)
            hx.location = (x - SW / 2 + 3.6 + a_ * 6.4 + (b_ % 2) * 3.2, WC.y - 1.25, 3.8 + b_ * 7.2)
            k0 = c + int(abs(a_ - 1) * 1.5)
            key_scale(hx, 1, 0); key_scale(hx, k0, 0); key_scale(hx, k0 + 3, 7.6); key_scale(hx, k0 + 5, 6.4)
            key_color(hx, k0, (1, 1, 1, 1)); key_color(hx, k0 + 6, (1, 1, 1, 0.55))
    # glints after hardening
    pfx(f"OS_Glint{i}", {"f0": c + 4, "f1": F1, "rate": 3, "o": lambda f, n, r, x=x: Vector((x - SW / 2 + r[10] * SW, WC.y - 1.6, 2 + r[11] * 26)), "spd": (0, 0), "life": (0.25, 0.4), "s0": 2.6, "s1": 0.2, "mesh": "star", "sprite": True, "rgb": (1, 0.97, 0.85, 1), "strength": 14, "seed": 60 + i, "fadepow": 0.7})
# the sweep: two bright bars running from the centre to the ends
for side in (-1, 1):
    beam(f"OS_Sweep{side}", CRY(0), CRY(2) + 3, lambda f, side=side: ((side * (min(1.0, (f - CRY(0)) / max(1, CRY(2) - CRY(0))) * W / 2), WC.y - 1.3, 0.2),
                                                                      (side * (min(1.0, (f - CRY(0)) / max(1, CRY(2) - CRY(0))) * W / 2), WC.y - 1.3, H)), 0.6, emit_mat("FX_SweepW", (1, 1, 1, 1), 20.0),
         lambda f: 1.0 if f <= CRY(2) else max(0.0, 1 - (f - CRY(2)) / 3))
    pfx(f"OS_Shard{side}", {"fb": CRY(2) + 1, "n": 26, "o": lambda f, n, r, side=side: Vector((side * (W / 2 - 0.5), WC.y, 3 + r[10] * 25)), "dir": Vector((side, -0.3, 0.4)), "cone": 1.2,
                            "spd": (3, 8), "g": 30, "life": (0.6, 1.1), "s0": 1.3, "s1": 0.5, "mesh": "star", "rgb": AW, "strength": 8, "seed": 70 + side, "floor": 0.2})
pfx("OS_FootSplash", {"fb": SPLAT + 1, "n": 46, "o": lambda f, n, r: Vector((-W / 2 + r[10] * W, WC.y - 1.5, 0.4)), "up": 1, "spd": (3, 9), "g": 30, "life": (0.4, 0.8), "s0": 0.6, "s1": 0.25, "rgb": A, "strength": 5, "seed": 81, "floor": 0.2})
text_tag("OS_Tag", "100 STUDS WIDE, 30 TALL", CRY(2) + 6, Vector((0, WC.y - 3, H + 5)), cam2, "ffc46a", 40, 1.6)
cam1 = mk_cam("Cam1_Heave", 30)
cam_path(cam1, [(1, (24, -18, 14), (0, 2, ZZ + 1)), (REL + 3, (22, -15, 15), (0, 5, ZZ + 2))], (1, REL + 3))
cam_path(cam2, [(REL + 4, (48, -40, 26), (0, 24, 10)), (F1, (54, -36, 28), (0, 28, 12))], (REL + 4, F1), shake_fn=lambda f: 0.4 * pulse(f, SPLAT, 1, 4))
cuts([(1, cam1), (REL + 4, cam2)])
SCENE = {"name": "rw_sap"}
