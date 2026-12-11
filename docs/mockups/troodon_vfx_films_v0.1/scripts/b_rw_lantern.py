# Scene: ARC LANTERN - A Tesla tower (Kepu 2026-12-11 14:53), body B Sidearm whip (14:30). The lantern is flung off the hip
# (release 0.42 s), flies 0.55 s crackling, lands at the locked raptor and a coil spike rises out of it; forked bolts jump
# from the tower to the raptor, then chain 0.12 s apart to two more (12 each, 1 s stun). Scorch with glowing cracks.
import bpy, math, random
from mathutils import Vector
random.seed(731)
F0, F1 = 1, FT(2.6) + 6
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); ol = KIT["olantern"]; show_only("olantern")
(st, al) = targets(3)
apply_track("lantern", F1); no_hooks(F0, F1)
REL, LAND = FT(0.42), FT(0.42 + 0.55); STEP = 0.12 * 24
ZAP = [int(round(LAND + i * STEP)) for i in range(3)]
cam2 = mk_cam("Cam2_Tower", 26); CAMT[0] = cam2
for f in range(F0, F1 + 1):
    mkey(ol["glow"], f, 3 + 10 * env(f, PRE, REL, 3) * (0.6 + 0.4 * math.sin(f * 2.5)))
r_idle(F0, F1, lean=lambda f: -14 * pulse(f, ZAP[0], 1, 6) + 6 * env(f, ZAP[0], ZAP[0] + 24, 3) * math.sin(f * 2.2), head=lambda f: 12 * pulse(f, ZAP[0], 1, 6))
jolt(st[1], [(ZAP[1], 9)]); jolt(st[2], [(ZAP[2], 9)])
LP = Bv(0, 0, -39) + Vector((0, 0, 0.6))   # lands at the locked raptor (5 studs short here so the tower reads)
fly = fly_copy(ol["lantern"], "OL_Fly", REL)
HOOK = world_of(ol["c"] + Vector((0, 0, 0.5)), PS["LegL"], REL)
for f in range(F0, F1 + 1):
    t = min(1.0, max(0.0, (f - REL) / (LAND - REL)))
    keyed_world(fly, f, arc_pts(t, HOOK, LP + Vector((0, 0, 0.6)), 10.0) if f >= REL else HOOK)
    fly.rotation_euler.x = rad(-540 * t); fly.keyframe_insert("rotation_euler", index=0, frame=f)
V = (0.56, 0.85, 1.0, 1); VW = (0.85, 0.95, 1.0, 1)
M_B = emit_mat("FX_TBolt", VW, 26.0); M_B2 = emit_mat("FX_TBolt2", V, 16.0)
fpos = lambda f: arc_pts(min(1.0, max(0.0, (f - REL) / (LAND - REL))), HOOK, LP + Vector((0, 0, 0.6)), 10.0)
# in flight: crackling arcs round the lantern + a spark trail
rngc = random.Random(5)
fork_bolts("OL_Crk", REL, LAND - 1, lambda f: (fpos(f), fpos(f) + Vector(((rngc.random() - .5) * 5, (rngc.random() - .5) * 5, (rngc.random() - .5) * 4))), M_B2, 0.05, 5, 0.8, 1, seed=6)
pfx("OL_Trail", {"f0": REL, "f1": LAND - 1, "rate": 90, "o": lambda f, i, r: fpos(f), "life": (0.2, 0.4), "spd": (0.5, 2), "s0": 0.5, "s1": 0.1, "rgb": V, "strength": 14, "seed": 11})
point_light("OL_FlyLt", HOOK, V[:3], [(1, 0), (REL - 1, 0), (REL, 600), (LAND, 600), (LAND + 1, 0)], parent=fly)
# the tower: a coil spike rises out of the landed lantern, a ball of lightning on top
TOPZ = 11.0
spike = fxobj("OL_Spike", cone_mesh("RWSpikeM", 0.7, 1.0, 12), kmat("K_SpikeSteel", "8e9aa8", 0.7, 0.35))
spike.location = LP
for f in range(F0, F1 + 1):
    h = TOPZ * back(min(1.0, max(0.0, (f - LAND) / 6.0))) if f >= LAND else 0.0
    spike.scale = (1, 1, max(0.0, h)) if f >= LAND else (0, 0, 0); spike.keyframe_insert("scale", frame=f)
for k in range(4):
    cl = fxobj(f"OL_Coil{k}", torus_mesh(f"RWCoilM{k}", 0.55 - k * 0.08, 0.06, 'Z', 32, 6), emit_mat("FX_CoilBlue", V, 10.0))
    for f in range(F0, F1 + 1):
        h = TOPZ * back(min(1.0, max(0.0, (f - LAND) / 6.0))) if f >= LAND else 0.0
        cl.location = LP + Vector((0, 0, h * (0.25 + 0.2 * k))); cl.keyframe_insert("location", frame=f); key_scale(cl, f, 1.0 if f >= LAND + 2 else 0.0)
top = lambda f: LP + Vector((0, 0, TOPZ * back(min(1.0, max(0.0, (f - LAND) / 6.0))) + 0.6))
ball = keyed_obj("OL_Ball", ico_mesh("RWBallM", 1.0, 2), emit_mat("FX_TBall", VW, 30.0), range(F0, F1 + 1),
                 lambda f: (top(f), (1.2 + 0.25 * math.sin(f * 2.1),) * 3, 1.0, None) if LAND + 3 <= f <= ZAP[2] + 30 else None)
fork_bolts("OL_BallArc", LAND + 3, ZAP[2] + 30, lambda f: (top(f), top(f) + Vector(((rngc.random() - .5) * 6, (rngc.random() - .5) * 6, (rngc.random() - .3) * 5))), M_B2, 0.06, 6, 1.2, 1, every=2, seed=7)
point_light("OL_TowerLt", LP + Vector((0, 0, 8)), V[:3], [(1, 0), (LAND - 1, 0), (LAND, 5000), (LAND + 6, 2500), (ZAP[2] + 30, 1800), (ZAP[2] + 36, 0)])
# landing: flash, shock ring, sparks, smoke, scorch + cracks
flash_fx("OL_Land", LAND, LP + Vector((0, 0, 2)), VW, 4.0, 24, 5)
ring_fx("OL_LandRing", LAND, 12, LP + Vector((0, 0, 0.3)), 1.0, 16.0, emit_mat("FX_TRing", V, 8.0), 0.14)
pfx("OL_LandSp", {"fb": LAND, "n": 48, "o": LP + Vector((0, 0, 1)), "up": 1, "spd": (10, 26), "g": 30, "drag": 1.5, "life": (0.4, 0.9), "s0": 1.0, "s1": 0.3, "mesh": "spark", "rgb": VW, "strength": 20, "seed": 21, "floor": 0.2})
for k in range(12):
    a = k / 12 * 6.28
    puff(f"OL_Smk{k}", LAND + 1 + k % 3, LP + Vector((math.cos(a) * 2, math.sin(a) * 2, 0.8)), (0.45, 0.5, 0.56), 1.6, 5.5, 30, Vector((math.cos(a) * 3, math.sin(a) * 3, 3.5)), 0.6)
sc = fxobj("OL_Scorch", disc_mesh("RWDiscM"), kmat("K_Scorch", "16191f", 0.0, 0.95)); sc.location = LP + Vector((0, 0, -0.5)); sc.location.z = 0.06
key_scale(sc, 1, 0); key_scale(sc, LAND - 1, 0); key_scale(sc, LAND + 3, 6.0)
for k in range(8):
    a = k / 8 * 6.28 + 0.3; l = 6 + 3 * random.random(); e = LP + Vector((math.cos(a) * l, math.sin(a) * l, 0)); s0 = Vector((LP.x, LP.y, 0.1))
    beam(f"OL_Crack{k}", LAND, F1, lambda f, e=e, s0=s0: (s0, s0.lerp(Vector((e.x, e.y, 0.1)), min(1.0, (f - LAND + 1) / 4))), 0.12, emit_mat("FX_Crack", V, 10.0), lambda f: max(0.0, 1 - (f - LAND) / 50))
# the chain: tower -> raptor 1 -> 2 -> 3, forked, each lit 0.28 s; hits: flash, sparks, light, stars, crawling arcs, 12
PTS = [None, chest(0), chest(1), chest(2)]
for i in range(3):
    z0 = ZAP[i]; a = (lambda f: top(f)) if i == 0 else (lambda f, i=i: PTS[i])
    fork_bolts(f"OL_Chain{i}", z0, z0 + 7, lambda f, a=a, i=i: (a(f), PTS[i + 1]), M_B, 0.22, 12, 3.2, 3, seed=40 + i)
    fork_bolts(f"OL_ChainB{i}", z0, z0 + 7, lambda f, a=a, i=i: (a(f), PTS[i + 1]), M_B2, 0.12, 12, 4.5, 0, seed=60 + i)
    flash_fx(f"OL_Hit{i}", z0, PTS[i + 1], VW, 3.0 if i == 0 else 4.5, 24, 5)
    point_light(f"OL_HitLt{i}", PTS[i + 1] + Vector((0, -2, 2)), V[:3], [(1, 0), (z0 - 1, 0), (z0, 5000), (z0 + 6, 0)])
    pfx(f"OL_HitSp{i}", {"fb": z0, "n": 30, "o": PTS[i + 1], "spd": (8, 18), "g": 26, "drag": 1.2, "life": (0.3, 0.7), "s0": 0.8, "s1": 0.2, "mesh": "spark", "rgb": VW, "strength": 18, "seed": 30 + i, "floor": 0.2})
    H = headtop(i)
    for k in range(4):
        stt = fxobj(f"OL_Star{i}_{k}", star_mesh(), emit_mat("FX_StarY", (1.0, 0.86, 0.4, 1), 10.0)); face_cam(stt)
        for f in range(F0, F1 + 1):
            on = z0 + 2 <= f <= z0 + 24
            ang = f * 0.21 + k * 1.57
            stt.location = H + Vector((math.cos(ang) * 2.8, math.sin(ang) * 2.8, 0.4 * math.sin(ang * 2))); stt.keyframe_insert("location", frame=f)
            key_scale(stt, f, 1.4 if on else 0.0)
    rngs = random.Random(80 + i); C = PTS[i + 1]
    fork_bolts(f"OL_Crawl{i}", z0 + 2, z0 + 24, lambda f, C=C, rngs=rngs: (C + Vector(((rngs.random() - .5) * 3, (rngs.random() - .5) * 2, (rngs.random() - .5) * 4)), C + Vector(((rngs.random() - .5) * 3, (rngs.random() - .5) * 2, (rngs.random() - .5) * 4))), M_B2, 0.05, 5, 1.0, 0, every=2, seed=90 + i)
    number(f"OL_Num{i}", "12", z0 + 1, H + Vector((0, 0, 2.5)), cam2, "ffe27a", 3.0, 24, 2.4)
# cameras: close on the whip, then the tower and the chain
cam1 = mk_cam("Cam1_Whip", 30)
cam_path(cam1, [(1, (-26, -14, 14), (0, 2, ZZ + 1)), (REL + 3, (-24, -10, 14), (0, 6, ZZ + 1.5))], (1, REL + 3))
cam_path(cam2, [(REL + 4, (-30, 18, 20), (0, 46, 7)), (F1, (-34, 14, 22), (0, 50, 7))], (REL + 4, F1), shake_fn=lambda f: 0.35 * pulse(f, LAND, 1, 4) + sum(0.25 * pulse(f, z, 1, 3) for z in ZAP))
cuts([(1, cam1), (REL + 4, cam2)])
SCENE = {"name": "rw_lantern"}
