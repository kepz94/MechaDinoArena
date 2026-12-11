# Scene: BLOOM BURST - A Giant flower (Kepu 2026-12-11 14:53), body B Fastball (14:30). The bud is snapped overhand
# (release 0.34 s, 0.45 s flight), lands and a big pink flower opens out of it (8 neon petals over 0.3 s); a pollen shockwave
# rings out to 20 studs and heal pluses spiral up to every squadmate inside: +20, heals +50% for 4 s (a pink boost ring at
# their feet).
import bpy, math, random
from mathutils import Vector
random.seed(91)
F0, F1 = 1, FT(2.8) + 8
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); ou = KIT["oburst"]; show_only("oburst")
(st, al) = targets(1, ally=True)
apply_track("burst", F1); no_hooks(F0, F1)
REL, LAND = FT(0.34), FT(0.79)
cam2 = mk_cam("Cam2_Flower", 26); CAMT[0] = cam2
P = (1.0, 0.44, 0.68, 1); PW = (1.0, 0.82, 0.9, 1); Y = (1.0, 0.9, 0.45, 1); HG = (0.49, 1.0, 0.69, 1)
TO = Bv(-10, 0, -12); R = 20.0
for f in range(F0, F1 + 1):
    mkey(ou["glow"], f, 2.5 + 8 * env(f, PRE, REL, 3))
fly = fly_copy(ou["bud"], "OU_Fly", REL)
S0 = world_of(ou["c"], PS["Torso"], REL)
bp = lambda f: arc_pts(min(1.0, max(0.0, (f - REL) / (LAND - REL))), S0, TO + Vector((0, 0, 0.8)), 7.0)
for f in range(F0, F1 + 1):
    keyed_world(fly, f, bp(f) if f >= REL else S0); key_scale(fly, f, 1.0 if f < LAND + 2 else 0.0)
pfx("OU_Trail", {"f0": REL, "f1": LAND - 1, "rate": 70, "o": lambda f, i, r: bp(f), "spd": (0, 1), "life": (0.25, 0.5), "s0": 0.6, "s1": 0.1, "rgb": P, "strength": 12, "seed": 500})
# the flower: 8 petals growing out of the bud, opening, swaying, then folding away
M_PET = kmat("K_PetalPink", "ff4f9e", 0.0, 0.45, 0.35); M_PET2 = kmat("K_PetalPink2", "ff86bd", 0.0, 0.45, 0.35)
pet_me = bpy.data.meshes.get("RWPetalM")
if not pet_me:
    import bmesh as _bm
    pet_me = bpy.data.meshes.new("RWPetalM"); bm = _bm.new(); _bm.ops.create_uvsphere(bm, u_segments=16, v_segments=8, radius=1.0)
    for v in bm.verts: v.co.x *= 0.45; v.co.z *= 0.08; v.co.y = v.co.y + 1.0
    bm.to_mesh(pet_me); bm.free()
g = lambda f: back((f - LAND) / 7.0) * (1 - ease_out((f - LAND - 34) / 8.0)) if f >= LAND else 0.0
for k in range(8):
    pv = fxobj(f"OU_Petal{k}", pet_me, M_PET if k % 2 else M_PET2)
    for f in range(F0, F1 + 1):
        s = 3.2 * g(f); pv.location = TO + Vector((0, 0, 0.8)); pv.keyframe_insert("location", frame=f)
        pv.scale = (s, s, s); pv.keyframe_insert("scale", frame=f)
        tilt = math.radians(80 - 38 * ease_out((f - LAND) / 7.0) + 4 * math.sin(f * 0.3 + k))   # + = up: closed bud -> open bloom
        pv.rotation_euler = (tilt, 0, k / 8 * 6.28 + (f - LAND) * 0.01); pv.keyframe_insert("rotation_euler", frame=f)
core = keyed_obj("OU_Core", ico_mesh("RWBallM", 1.0, 2), emit_mat("FX_FlowerCore", Y, 18.0), range(F0, F1 + 1), lambda f: (TO + Vector((0, 0, 1.4)), (1.4 * g(f),) * 3, 1.0, None) if g(f) > 0.01 else None)
flash_fx("OU_Burst", LAND, TO + Vector((0, 0, 2)), PW, 4.0, 18, 6)
ring_fx("OU_Pollen", LAND, 12, TO + Vector((0, 0, 0.6)), 1.0, R, emit_mat("FX_PollenRing", PW, 8.0), 0.05)
ring_fx("OU_Pollen2", LAND + 3, 12, TO + Vector((0, 0, 0.4)), 1.0, R * 0.85, emit_mat("FX_PollenRing2", Y, 6.0), 0.035)
pfx("OU_PollenSp", {"fb": LAND, "n": 40, "o": TO + Vector((0, 0, 1.5)), "flat": True, "spd": (14, 22), "drag": 2, "life": (0.6, 1.0), "s0": 0.5, "s1": 0.2, "rgb": Y, "strength": 12, "seed": 510})
point_light("OU_Lt", TO + Vector((0, 0, 6)), P[:3], [(1, 0), (LAND - 1, 0), (LAND, 4000), (LAND + 10, 1500), (LAND + 40, 0)])
# heals: pluses spiral up to every squadmate inside (the troodon and the ally), pink column, boost ring, +20
def selfpos(f):
    scn.frame_set(f); t = proot.matrix_world.translation; return Vector((t.x, t.y, 0))
for j, (nm, C) in enumerate((("Self", selfpos), ("Ally", lambda f: ALLYP))):
    c0 = C(LAND + 6)
    pfx(f"OU_Plus{nm}", {"fb": LAND + 2, "n": 12, "stagger": 0.45, "o": TO + Vector((0, 0, 2)), "spd": (0, 0), "life": (0.8, 1.1),
                        "swirl": {"c": c0, "w": 6.0, "r0": (TO - c0).length * 0.9, "r1": 1.2}, "dir": Vector((0, 0, 1)), "s0": 1.6, "s1": 1.0, "mesh": "plus", "sprite": True, "rgb": HG, "strength": 10, "seed": 520 + j})
    pfx(f"OU_PlusUp{nm}", {"fb": LAND + 14, "n": 10, "stagger": 0.6, "o": c0 + Vector((0, 0, 2)), "dir": Vector((0, 0, 1)), "cone": 0.6, "spd": (5, 9), "life": (0.8, 1.1), "s0": 1.4, "s1": 0.6, "mesh": "plus", "sprite": True, "rgb": HG, "strength": 10, "seed": 530 + j})
    col = keyed_obj(f"OU_Col{nm}", unit_cyl(), glass_mat("FX_HealCol", P, 0.2, 0.8), range(F0, F1 + 1),
                    lambda f, c0=c0: (c0 + Vector((0, 0, 8)), (4.0, 16.0, 4.0), 0.35 * (1 - (f - LAND - 6) / 26.0), (math.radians(90), 0, 0)) if LAND + 6 <= f <= LAND + 32 else None)
    rg = fxobj(f"OU_Boost{nm}", torus_mesh(f"RWBoostM{nm}", 1.0, 0.07, 'Z', 48, 6), emit_mat("FX_Boost", P, 8.0))
    rg.location = c0 + Vector((0, 0, 0.3))
    for f in range(F0, F1 + 1):
        s = (4.2 + 0.3 * math.sin(f * 0.5)) if f >= LAND + 6 else 0.0; rg.scale = (s, s, max(0.001, s)); rg.keyframe_insert("scale", frame=f)
    number(f"OU_Num{nm}", "+20", LAND + 7, c0 + Vector((0, 0, 10)), cam2, "7dffb0", 3.0, 26, 2.6)
text_tag("OU_Tag", "HEALS +50% FOR 4 S", LAND + 20, TO + Vector((0, -4, 14)), cam2, "ff9ac8", 34, 1.5)
cam1 = mk_cam("Cam1_Pitch", 30)
cam_path(cam1, [(1, (26, -18, 14), (0, 2, ZZ + 1)), (REL + 3, (24, -15, 14), (0, 5, ZZ + 2))], (1, REL + 3))
cam_path(cam2, [(REL + 4, (22, 6, 15), (-10, 11, 3)), (F1, (24, 9, 17), (-11, 12, 3))], (REL + 4, F1), shake_fn=lambda f: 0.25 * pulse(f, LAND, 1, 4))   # from the front-left: the flower in front of the troodon
cuts([(1, cam1), (REL + 4, cam2)])
SCENE = {"name": "rw_burst"}
