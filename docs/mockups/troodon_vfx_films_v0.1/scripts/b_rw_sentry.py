# Scene: SENTRY POD - C Laser sentry (Kepu 2026-12-11 14:53), body B Shot put (14:30). The turret is shoved off the
# shoulder (release 0.34 s, 0.5 s flight), lands with dust, the legs stamp out (0.15 s) and it sweeps a fan of red laser light
# while it looks; from 0.5 s after opening it fires every 0.5 s: each shot is a laser beam lit 0.12 s with a hot dot and
# sparks on the raptor (20 damage in all).
import bpy, math, random
from mathutils import Vector
random.seed(121)
F0, F1 = 1, FT(3.4) + 6
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); ot = KIT["osentry"]; show_only("osentry")
(st, al) = targets(1)
apply_track("sentry", F1); no_hooks(F0, F1)
REL, LAND, OPEN = FT(0.34), FT(0.84), FT(0.99)
SHOTS = [FT(1.49 + 0.5 * i) for i in range(4)]
cam2 = mk_cam("Cam2_Laser", 26); CAMT[0] = cam2
RD = (1.0, 0.19, 0.25, 1); RW = (1.0, 0.85, 0.85, 1); OR = (1.0, 0.54, 0.16, 1)
TP = Bv(-8, 0, -18); SC = 3.5
r_idle(F0, F1, lean=lambda f: sum(-7 * pulse(f, s, 1, 4) for s in SHOTS), head=lambda f: sum(6 * pulse(f, s, 1, 4) for s in SHOTS))
for f in range(F0, F1 + 1):
    mkey(ot["glow"], f, 2.5 + 6 * env(f, PRE, REL, 3) + 5 * env(f, OPEN, F1, 4) + sum(10 * pulse(f, s, 1, 3) for s in SHOTS))
fly = fly_copy(ot["turret"], "OT_Fly", REL)
S0 = world_of(ot["c"], PS["Torso"], REL)
for f in range(F0, F1 + 1):
    t = min(1.0, max(0.0, (f - REL) / (LAND - REL)))
    keyed_world(fly, f, arc_pts(t, S0, TP + Vector((0, 0, 0.3)), 7.0) if f >= REL else S0)
    key_scale(fly, f, 1.0 + (SC - 1.0) * sstep(LAND, OPEN, f))
    fly.rotation_euler.x = rad(360 * sstep(REL, LAND, f)); fly.keyframe_insert("rotation_euler", index=0, frame=f)
EN0 = chest(0)
ang = math.degrees(math.atan2(-(EN0.x - TP.x), EN0.y - TP.y))
for c in fly.children_recursive:
    if c.name.startswith("OT_LegPiv"):
        local_rot(c, 'X', lambda f: -115 * sstep(LAND + 1, OPEN, f), F0, F1)
    if c.name.startswith("OT_Head"):
        local_rot(c, 'Z', lambda f: (ang + 35 * math.sin((f - OPEN) * 0.35)) * sstep(OPEN, OPEN + 4, f) * (1 - sstep(SHOTS[0] - 4, SHOTS[0], f)) + ang * sstep(SHOTS[0] - 4, SHOTS[0], f), F0, F1)
glob("OT_Trail", REL + 1, LAND, lambda f: arc_pts(min(1.0, (f - REL) / (LAND - REL)), S0, TP + Vector((0, 0, 0.3)), 7.0), OR, 0.16, 6, 4)
# landing: flash, dust ring, smoke, leg sparks
flash_fx("OT_Land", LAND, TP + Vector((0, 0, 0.8)), (1, 0.9, 0.8, 1), 4.0, 14, 5)
ring_fx("OT_LandRing", LAND, 10, TP + Vector((0, 0, 0.2)), 1.0, 14.0, emit_mat("FX_SentryDust", (1.0, 0.88, 0.7, 1), 3.0), 0.18)
for k in range(10):
    a = k / 10 * 6.28
    puff(f"OT_Dust{k}", LAND + k % 3, TP + Vector((math.cos(a) * 2, math.sin(a) * 2, 0.6)), (0.72, 0.66, 0.55), 1.6, 5.0, 26, Vector((math.cos(a) * 6, math.sin(a) * 6, 1.5)), 0.55)
pfx("OT_LegSp", {"fb": OPEN, "n": 24, "o": TP + Vector((0, 0, 0.4)), "flat": True, "up": 1, "spd": (6, 12), "g": 30, "life": (0.3, 0.6), "s0": 0.6, "s1": 0.2, "mesh": "spark", "rgb": OR, "strength": 14, "seed": 702, "floor": 0.2})
MUZ = lambda f: TP + Vector((0, 0, 0.5 * SC + 0.4)) + Vector((-math.sin(math.radians(ang)), math.cos(math.radians(ang)), 0)) * (1.15 * SC)
HEADP = TP + Vector((0, 0, 0.5 * SC + 0.6))
# the scanning fan (open -> first shot): 7 thin red beams sweeping
M_FAN = emit_mat("FX_LaserFan", RD, 12.0); M_LZ = emit_mat("FX_LaserBeam", RD, 30.0); M_LZW = emit_mat("FX_LaserCore", RW, 40.0)
for k in range(7):
    def fan(f, k=k):
        if not (OPEN + 3 <= f < SHOTS[0]): return None
        a = math.radians(ang + 35 * math.sin((f - OPEN) * 0.35) + (k - 3) * 5)
        return (HEADP, HEADP + Vector((-math.sin(a) * 42, math.cos(a) * 42, -1.5)))
    beam(f"OT_Fan{k}", OPEN + 3, SHOTS[0], fan, 0.05, M_FAN, lambda f: 0.6)
point_light("OT_FanLt", HEADP + Vector((0, 0, 1.5)), RD[:3], [(1, 0), (OPEN + 2, 0), (OPEN + 3, 900), (F1, 900)])
# the shots: beam + white core for 0.12 s (3 frames), hot dot, sparks, smoke, muzzle flash, a red light kick
for i, s in enumerate(SHOTS):
    beam(f"OT_Shot{i}", s, s + 3, lambda f: (MUZ(f), EN0), 0.38, M_LZ, lambda f, s=s: 1.0 - (f - s) / 4)
    beam(f"OT_ShotC{i}", s, s + 3, lambda f: (MUZ(f), EN0), 0.12, M_LZW, lambda f, s=s: 1.0 - (f - s) / 4)
    flash_fx(f"OT_Muz{i}", s, MUZ(s), RW, 2.2, 24, 3)
    flash_fx(f"OT_Dot{i}", s, EN0, RW, 2.8, 30, 5)
    point_light(f"OT_ShotLt{i}", EN0 + Vector((0, -2, 1)), RD[:3], [(1, 0), (s - 1, 0), (s, 4000), (s + 4, 0)])
    pfx(f"OT_HitSp{i}", {"fb": s, "n": 22, "o": EN0, "spd": (5, 12), "g": 25, "drag": 1, "life": (0.3, 0.6), "s0": 0.7, "s1": 0.2, "mesh": "spark", "rgb": (1.0, 0.7, 0.4, 1), "strength": 16, "seed": 710 + i, "floor": 0.2})
    puff(f"OT_HitSmk{i}", s + 1, EN0 + Vector((0, -0.6, 0.2)), (0.5, 0.48, 0.48), 0.8, 2.6, 18, Vector((0, 0, 2)), 0.5)
    number(f"OT_Num{i}", "2.5", s + 1, EN0 + Vector((1.5, 0, 6)), cam2, "ff6070", 2.0, 20, 2.0)   # 2 pods x 1.25 (star), one beam here
text_tag("OT_Tag", "EVERY 0.5 S, 20 DAMAGE IN ALL", SHOTS[1], Vector((-4, 30, 14)), cam2, "ff6070", 40, 1.4)
cam1 = mk_cam("Cam1_Shove", 30)
cam_path(cam1, [(1, (26, -18, 14), (0, 2, ZZ + 1)), (REL + 3, (24, -15, 14), (0, 5, ZZ + 2))], (1, REL + 3))
cam_path(cam2, [(REL + 4, (16, -6, 16), (-6, 26, 4)), (F1, (20, -4, 17), (-6, 30, 5))], (REL + 4, F1), shake_fn=lambda f: 0.3 * pulse(f, LAND, 1, 4) + sum(0.12 * pulse(f, s, 1, 3) for s in SHOTS))
cuts([(1, cam1), (REL + 4, cam2)])
SCENE = {"name": "rw_sentry"}
