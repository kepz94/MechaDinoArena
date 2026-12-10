# Scene A2: Claw Slam (option A, Kepu 2026-12-09 20:58 "Rear-up claw slam"; slash effect replaced). Each tap: the Teno rears
# up on its hind legs (claws high over its head, 0.22 s), slams down and forward with an 8-stud lunge (0.14 s, hit when the
# claws land at 0.36 s), 0.30 s back. Each claw leaves 3 bright streaks along its real path; claw gouges, dust and a small
# ring where it lands. Game camera: two taps on a raptor 14 studs ahead, then the slam from the side at 1/2 speed.
import bpy, bmesh, math, random
from mathutils import Vector
random.seed(22)
F0, F1 = 1, 156
scn.frame_start, scn.frame_end = F0, F1
W, S, R = 0.22, 0.14, 0.30
L = W + S + R
HIT = W + S
def slam(t):
    up = {"Torso.0": 40, "Neck.0": -12, "Head.0": -10, "ArmR.0": 150, "ArmL.0": 150, "ArmR.2": 18, "ArmL.2": -18,
          "LegL.0": -22, "LegR.0": -22, "ShinL.0": 12, "ShinR.0": 12, "FootL.0": 10, "FootR.0": 10,
          "Tail1.0": -8, "Tail2.0": -6, "Tail3.0": -4}
    dn = {"Torso.0": -16, "Neck.0": -6, "Head.0": 6, "ArmR.0": -45, "ArmL.0": -45, "ArmR.2": -6, "ArmL.2": 6,
          "LegL.0": 20, "LegR.0": -4, "ShinL.0": -18, "ShinR.0": -26, "FootL.0": 6, "FootR.0": 14,
          "Tail1.0": 8, "Tail2.0": 6, "Tail3.0": 4}
    out = {k: kf(t, [(0, 0), (W, up.get(k, 0)), (W + S, dn.get(k, 0)), (W + S + 0.06, dn.get(k, 0) * 0.9), (L, 0)])
           for k in set(up) | set(dn)}
    out["root_y"] = kf(t, [(0, 0), (W, -1.0), (W + S, 8.0), (L, 8.0)])
    return out
TK = [(14, 1.0, slam, L), (44, 1.0, slam, L), (92, 0.5, slam, L)]
def rootb(f):
    if f < 44: return (0, 0, 0)
    if f < 92: return (0, 8.0, 0)
    return (0, 0, 0)
# claw tips (arm space) taken at rest, before any key
scn.frame_set(1); bpy.context.view_layer.update()
def tip_local(arm):
    inv = arm.matrix_world.inverted(); best = None
    for o in [arm] + list(arm.children_recursive):
        if o.type == 'MESH':
            for c in o.bound_box:
                w = o.matrix_world @ Vector(c)
                if best is None or w.z < best[0].z or (abs(w.z - best[0].z) < 0.05 and w.y > best[0].y): best = (w, inv @ w)
    return best[1]
TIPS = {s: tip_local(PS["Arm" + s]) for s in ("L", "R")}
bake_takes(TK, F0, F1, root_base=rootb)
RY0 = CHEST + 14 + 3
hits = [hit_frame(tk, HIT) for tk in TK]
raptor_track(F0, F1, [(1, (0, RY0)), (hits[0], (0, RY0)), (hits[0] + 6, (0, RY0 + 5)), (hits[1], (0, RY0 + 5)),
                      (hits[1] + 6, (0, RY0 + 10)), (91, (0, RY0 + 10)), (92, (0, RY0)), (hits[2], (0, RY0)),
                      (hits[2] + 10, (0, RY0 + 5))], lean_keys=[(h, -20) for h in hits])
def ty(f):
    if f < 92: return smooth_follow(f, [(14, 0), (24, 8), (44, 8), (54, 16)])
    return smooth_follow(f, [(92, 0), (112, 8)])
camA, la, ta = pov_cam("CamA_Game", follow_y=lambda f: ty(f))
keyed_cam(camA, 1, 91, la, ta, shake=lambda f: sum(0.35 * pulse(f, h, 1, 4) for h in hits[:2]))
camB = mk_cam("CamB_Side", 30)
keyed_cam(camB, 92, F1, lambda f: Vector((36, 12, 9)), lambda f: Vector((0, 13, 7)), shake=lambda f: 0.25 * pulse(f, hits[2], 1, 5))
# --- claw streaks: 3 per hand along the real tip path (the last 5 frames), bright while the claw moves fast
_cache = {}
def tip_world(side, f, dx):
    key = (side, f)
    if key not in _cache:
        scn.frame_set(f); bpy.context.view_layer.update()
        _cache[key] = PS["Arm" + side].matrix_world @ TIPS[side]
    return _cache[key] + Vector((dx, 0, 0))
M_STREAK = emit_mat("FX_ClawStreak", (1.0, 0.97, 0.88, 1), 4.5)
M_STREAK2 = emit_mat("FX_ClawStreakHot", (1.0, 0.72, 0.28, 1), 3.5)
for i, tk in enumerate(TK):
    fs = hit_frame(tk, W * 0.55); fe = hit_frame(tk, HIT + 0.04)
    for side, sg in (("L", 1), ("R", -1)):
        for j, dx in enumerate((-0.55, 0.0, 0.55)):
            nm = f"CS{i}{side}{j}"
            tail = 3 if tk[1] >= 1 else 6
            ob = keyed_curve(nm, lambda f, side=side, dx=dx, tail=tail: [tip_world(side, max(fs, f - tail), dx), tip_world(side, max(fs, f - tail // 2), dx), tip_world(side, f, dx)],
                             fs, fe + 4, 0.24 if j == 1 else 0.16, M_STREAK if j != 1 else M_STREAK2, n=3)
            key_hide(ob, 1, True); key_hide(ob, fs - 1, True); key_hide(ob, fs, False); key_hide(ob, fe + 5, True)
            key_color(ob, fs, (1, 1, 1, 0.95)); key_color(ob, fe, (1, 1, 1, 0.95)); key_color(ob, fe + 4, (1, 1, 1, 0.0))
scn.frame_set(1)
# --- impact: claw gouges in the ground, dust, a small ring, sparks
M_GOUGE = kmat("FX_Gouge", "3a2a1c", 0.0, 0.9)
M_GLOW = emit_mat("FX_GougeGlow", (1.0, 0.8, 0.45, 1), 2.5)
for i, tk in enumerate(TK):
    fh = hits[i]
    land_y = (8.0 if i == 0 else 16.0) if i < 2 else 8.0
    for side, x0 in (("L", 1.7), ("R", -1.7)):
        for j, dx in enumerate((-0.6, 0.0, 0.6)):
            for nm, m, zz, wid, life in ((f"GG{i}{side}{j}", M_GOUGE, 0.03, 0.26, min(70, 89 - fh) if i < 2 else 40), (f"GL{i}{side}{j}", M_GLOW, 0.05, 0.12, 14)):
                g = fxobj(nm, bpy.data.meshes.new(nm + "M"), m)
                bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
                for v in bm.verts: v.co.x *= wid; v.co.y *= 4.2; v.co.z *= 0.06
                bm.to_mesh(g.data); bm.free()
                g.location = Vector((x0 + dx, CHEST + 5.5 + land_y, zz)); g.rotation_euler.z = rad(6 * (1 if side == "L" else -1))
                key_scale(g, 1, 0); key_scale(g, fh - 1, 0); key_scale(g, fh, (1, 0.2, 1)); key_scale(g, fh + 3, 1.0)
                key_scale(g, fh + life, 1.0); key_scale(g, fh + life + 1, 0)
                if m is M_GLOW: key_color(g, fh, (1, 1, 1, 1)); key_color(g, fh + life, (1, 1, 1, 0))
    c = Vector((0, CHEST + 5.5 + land_y, 0.1))
    ring_fx(f"CR{i}", fh, 12, c, 0.5, 7.0, emit_mat("FX_SlamRing", (1.0, 0.85, 0.5, 1), 2.0), 0.06, a0=0.6)
    for k in range(10):
        a = 2 * math.pi * k / 10
        puff(f"CD{i}_{k}", fh + 1, c + Vector((math.sin(a) * 2.5, math.cos(a) * 2.5, 0.4)), (0.78, 0.7, 0.55), 0.6, 2.6, 22,
             Vector((math.sin(a) * 3, math.cos(a) * 3 + 1, 1.2)), 0.7)
    for k in range(8):
        spark(f"CK{i}_{k}", fh, c + Vector((random.uniform(-2, 2), random.uniform(-1, 1), 0.4)),
              Vector((random.uniform(-6, 6), random.uniform(2, 9), random.uniform(4, 10))), 10, (1.0, 0.8, 0.45, 1), 12)
cams = [camA, camA, camB]
for i, fh in enumerate(hits):
    number(f"CN{i}", "14", fh + 1, Vector((0, (RY0 if i == 0 else RY0 + 5) if i < 2 else RY0, 11.0)), cams[i], "ffd23c", 2.5, 26, 2.3)
text_tag("CA_Slow", "1/2 SPEED", 94, Vector((0, 13, 20)), camB, "ffffff", 60, 1.0)
cuts([(1, camA), (92, camB)])
SCENE = {"name": "A2"}
