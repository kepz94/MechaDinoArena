# Scene FAULT: Fault Line (Kepu 2026-12-10 00:05 pick #11). The Teno rears up (0.30 s), drives both claws into the ground
# (hit at 0.45 s); a glowing crack races 40 studs straight ahead at 100 studs/s; every dino on it takes 15 and is SLOWED 40%
# for 2 s. Game camera behind: one Fault Line on a raptor 22 studs ahead of the claws. Then the same move from the side at
# 1/2 speed so the crack's run is readable.
import bpy, bmesh, math, random
from mathutils import Vector
random.seed(111)
F0, F1 = 1, 170
scn.frame_start, scn.frame_end = F0, F1
W, HIT, L = 0.30, 0.45, 0.95
LEN, SPEED = 40.0, 100.0
def fault(t):
    up = {"Torso.0": 26, "Neck.0": -10, "Head.0": -8, "ArmR.0": 125, "ArmL.0": 125, "ArmR.2": 14, "ArmL.2": -14,
          "LegL.0": -14, "LegR.0": -14, "ShinL.0": 8, "ShinR.0": 8, "Tail1.0": -6, "Tail2.0": -4}
    dn = {"Torso.0": -24, "Neck.0": -14, "Head.0": 10, "ArmR.0": -70, "ArmL.0": -70, "ArmR.2": -4, "ArmL.2": 4,
          "LegL.0": 18, "LegR.0": 4, "ShinL.0": -14, "ShinR.0": -20, "FootL.0": 6, "FootR.0": 12, "Tail1.0": 10, "Tail2.0": 6}
    out = {k: kf(t, [(0, 0), (W, up.get(k, 0)), (HIT, dn.get(k, 0)), (HIT + 0.25, dn.get(k, 0) * 0.95), (L, 0)])
           for k in set(up) | set(dn)}
    out["root_y"] = kf(t, [(0, 0), (W, -0.6), (HIT, 1.0), (L, 1.0)])
    return out
TK = [(14, 1.0, fault, L), (84, 0.5, fault, L)]
bake_takes(TK, F0, F1)
Y0 = CHEST + 5.0                     # where the claws bite in (studs ahead of the Teno root)
RYH = Y0 + 22.0                      # the raptor stands on the line, 22 studs past the claws
hits = [hit_frame(tk, HIT) for tk in TK]
def reach_frame(i, d):
    """frame the crack front reaches d studs past the claws in take i"""
    return hits[i] + round(d / SPEED / TK[i][1] * FPS)
rh = [reach_frame(i, RYH - Y0) for i in range(2)]
raptor_track(F0, F1, [(1, (0, RYH)), (rh[0], (0, RYH)), (rh[0] + 5, (0, RYH + 1.5)), (83, (0, RYH + 1.5)), (84, (0, RYH)),
                      (rh[1], (0, RYH)), (rh[1] + 8, (0, RYH + 1.5))], lean_keys=[(rh[0], -16), (rh[1], -16)])
camA, la, ta = pov_cam("CamA_Game", follow_y=lambda f: 0.0, back=40.0, up=27.0, ahead=30.0)
keyed_cam(camA, 1, 83, la, ta, shake=lambda f: 0.4 * pulse(f, hits[0], 1, 5))
camB = mk_cam("CamB_Side", 26)
keyed_cam(camB, 84, F1, lambda f: Vector((44, Y0 + 16, 13)), lambda f: Vector((0, Y0 + 18, 2)),
          shake=lambda f: 0.25 * pulse(f, hits[1], 1, 5))
# --- the crack: 20 zig-zag pieces, each a dark gouge + a hot glow strip; the front carries a bright flash
M_CRACK = kmat("FX_Crack", "2a1d12", 0.0, 0.95)
M_HOT = emit_mat("FX_CrackHot", (1.0, 0.48, 0.12, 1), 5.0)
M_FRONT = emit_mat("FX_CrackFront", (1.0, 0.8, 0.45, 1), 9.0)
NSEG = 20
xs = [0.0] + [random.uniform(0.45, 0.95) * (1 if k % 2 else -1) for k in range(1, NSEG)] + [0.0]
def strip(name, a, b, wid, thick, m, z):
    me = bpy.data.meshes.new(name + "M"); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    d = b - a
    for v in bm.verts: v.co.x *= wid; v.co.y *= d.length + wid * 0.6; v.co.z *= thick
    bm.to_mesh(me); bm.free()
    ob = fxobj(name, me, m); ob.location = (a + b) / 2 + Vector((0, 0, z))
    ob.rotation_euler.z = math.atan2(-d.x, d.y)
    return ob
for i in range(2):
    sp = TK[i][1]
    for k in range(NSEG):
        y_a, y_b = Y0 + LEN * k / NSEG, Y0 + LEN * (k + 1) / NSEG
        a, b = Vector((xs[k], y_a, 0)), Vector((xs[k + 1], y_b, 0))
        fk = reach_frame(i, y_b - Y0)
        end = 83 if i == 0 else F1
        g = strip(f"FC{i}_{k}", a, b, 0.75 - 0.25 * k / NSEG, 0.05, M_CRACK, 0.03)
        key_scale(g, 1, 0); key_scale(g, fk - 1, 0); key_scale(g, fk, (1, 0.3, 1)); key_scale(g, fk + 2, 1.0)
        key_scale(g, min(end, fk + round(40 / sp)), 1.0); key_scale(g, min(end, fk + round(40 / sp)) + 1, 0)
        h = strip(f"FH{i}_{k}", a, b, 0.26, 0.06, M_HOT, 0.06)
        life = round(16 / sp)
        key_scale(h, 1, 0); key_scale(h, fk - 1, 0); key_scale(h, fk, 1.0); key_scale(h, fk + life, 1.0); key_scale(h, fk + life + 1, 0)
        key_color(h, fk, (1, 1, 1, 1)); key_color(h, fk + life, (1, 1, 1, 0))
        if k % 3 == 0:
            for j in range(3):
                c = b + Vector((random.uniform(-0.6, 0.6), random.uniform(-0.6, 0.6), 0.3))
                spark(f"FS{i}_{k}_{j}", fk, c, Vector((random.uniform(-4, 4), random.uniform(-1, 3), random.uniform(5, 10))),
                      round(10 / sp), (1.0, 0.62, 0.28, 1), 10, 0.08)
            puff(f"FD{i}_{k}", fk, b + Vector((0, 0, 0.4)), (0.72, 0.62, 0.48), 0.6, 2.6, round(20 / sp), Vector((0, 0, 1.4)), 0.65)
    # the crack front: a flash riding the tip
    fr = fxobj(f"FF{i}", ico_mesh("FrontMesh", 0.5, 2), M_FRONT)
    f_end = reach_frame(i, LEN)
    key_scale(fr, 1, 0); key_scale(fr, hits[i] - 1, 0)
    for f in range(hits[i], f_end + 1):
        d = min(LEN, (f - hits[i]) / FPS * TK[i][1] * SPEED)
        k = min(NSEG - 1, int(d / LEN * NSEG))
        key_loc(fr, f, Vector((xs[k], Y0 + d, 0.4))); key_scale(fr, f, 1.6)
    key_scale(fr, f_end + 1, 0)
    # where the claws bite in: ring + dust
    c0 = Vector((0, Y0, 0.1))
    ring_fx(f"FR{i}", hits[i], round(12 / sp), c0, 0.5, 6.0, emit_mat("FX_FaultRing", (1.0, 0.7, 0.4, 1), 2.0), 0.06, a0=0.6)
    for k in range(8):
        a = 2 * math.pi * k / 8
        puff(f"FB{i}_{k}", hits[i] + 1, c0 + Vector((math.sin(a) * 2, math.cos(a) * 2, 0.4)), (0.75, 0.66, 0.5), 0.7, 2.8,
             round(22 / sp), Vector((math.sin(a) * 2.5, math.cos(a) * 2.5, 1.2)), 0.7)
cams = [camA, camB]
for i in range(2):
    hitfx(f"FHit{i}", rh[i], Vector((0, RYH - 1.5, 6)), cams[i], 15, extra="SLOWED 40%")
text_tag("F_Name", "FAULT LINE  40 STUDS", 16, Vector((0, Y0 + 26, 15)), camA, "ffd23c", 34, 1.1)
text_tag("F_Slow", "1/2 SPEED", 86, Vector((0, Y0 + 18, 17)), camB, "ffffff", 60, 1.0)
cuts([(1, camA), (84, camB)])
SCENE = {"name": "fault"}
