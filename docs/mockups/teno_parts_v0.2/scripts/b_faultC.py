# Scene FAULT C "Claw Rip": the Teno rears (0.28 s), stabs both claws in (0.40 s) and rips them back toward its chest
# (0.40-0.62 s, hit at 0.45 s): three molten claw furrows tear forward 40 studs at 100 studs/s, each a dark trench with a
# bright magma core, throwing glowing chips and smoke. A dino on the furrows: 15 damage, SLOWED 40%. Game camera, then the
# side at 1/2 speed.
import bpy, bmesh, math, random
from mathutils import Vector
random.seed(311)
F0, F1 = 1, 168
scn.frame_start, scn.frame_end = F0, F1
W, STAB, HIT, L = 0.28, 0.40, 0.45, 1.0
LEN, SPEED = 40.0, 100.0
def rip(t):
    up = {"Torso.0": 22, "Neck.0": -8, "Head.0": -6, "ArmR.0": 118, "ArmL.0": 118, "ArmR.2": 12, "ArmL.2": -12,
          "LegL.0": -12, "LegR.0": -12, "Tail1.0": -5}
    dn = {"Torso.0": -26, "Neck.0": -16, "Head.0": 12, "ArmR.0": -78, "ArmL.0": -78, "ArmR.2": -2, "ArmL.2": 2,
          "LegL.0": 18, "LegR.0": 6, "ShinL.0": -16, "ShinR.0": -20, "Tail1.0": 10, "Tail2.0": 6}
    pull = {"Torso.0": -14, "Neck.0": -10, "Head.0": 6, "ArmR.0": -18, "ArmL.0": -18, "LegL.0": 22, "LegR.0": 10,
            "ShinL.0": -22, "ShinR.0": -26, "Tail1.0": 6}
    out = {}
    for k in set(up) | set(dn) | set(pull):
        out[k] = kf(t, [(0, 0), (W, up.get(k, 0)), (STAB, dn.get(k, 0)), (0.62, pull.get(k, 0)), (L, 0)])
    out["root_y"] = kf(t, [(0, 0), (W, -0.4), (STAB, 1.4), (0.62, -0.6), (L, -0.6)])
    return out
TK = [(14, 1.0, rip, L), (86, 0.5, rip, L)]
bake_takes(TK, F0, F1)
Y0 = CHEST + 5.0
RYH = Y0 + 22.0
hits = [hit_frame(tk, HIT) for tk in TK]
def reach_frame(i, d): return hits[i] + round(d / SPEED / TK[i][1] * FPS)
rh = [reach_frame(i, RYH - Y0) for i in range(2)]
raptor_track(F0, F1, [(1, (0, RYH)), (rh[0], (0, RYH)), (rh[0] + 5, (0, RYH + 1.5)), (85, (0, RYH + 1.5)), (86, (0, RYH)),
                      (rh[1], (0, RYH)), (rh[1] + 8, (0, RYH + 1.5))], lean_keys=[(rh[0], -16), (rh[1], -16)])
camA, la, ta = pov_cam("CamA_Game", follow_y=lambda f: 0.0, back=40.0, up=27.0, ahead=30.0)
keyed_cam(camA, 1, 85, la, ta, shake=lambda f: 0.45 * pulse(f, hits[0], 1, 5))
camB = mk_cam("CamB_Side", 22)
keyed_cam(camB, 86, F1, lambda f: Vector((50, Y0 + 8, 15)), lambda f: Vector((0, Y0 + 9, 3)),
          shake=lambda f: 0.3 * pulse(f, hits[1], 1, 5))
M_TRENCH = kmat("FX_Trench", "1e140d", 0.0, 0.95)
M_MAGMA = emit_mat("FX_Magma", (1.0, 0.36, 0.08, 1), 9.0)
M_MAGMA2 = emit_mat("FX_MagmaHot", (1.0, 0.75, 0.35, 1), 12.0)
def strip(name, a, b, wid, thick, m, z):
    me = bpy.data.meshes.new(name + "M"); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    d = b - a
    for v in bm.verts: v.co.x *= wid; v.co.y *= d.length + 0.05; v.co.z *= thick
    bm.to_mesh(me); bm.free()
    ob = fxobj(name, me, m); ob.location = (a + b) / 2 + Vector((0, 0, z)); ob.rotation_euler.z = math.atan2(-d.x, d.y)
    return ob
NSEG = 16
LANES = (-1.7, 0.0, 1.7)
for i in range(2):
    sp = TK[i][1]; end = 85 if i == 0 else F1
    for li, x0 in enumerate(LANES):
        wob = [x0 + random.uniform(-0.18, 0.18) for _ in range(NSEG + 1)]
        for k in range(NSEG):
            ya, yb = Y0 + LEN * k / NSEG, Y0 + LEN * (k + 1) / NSEG
            a, b = Vector((wob[k], ya, 0)), Vector((wob[k + 1], yb, 0))
            fk = reach_frame(i, yb - Y0)
            taper = 1.0 - 0.45 * k / NSEG
            tr = strip(f"CT{i}_{li}_{k}", a, b, 1.15 * taper, 0.05, M_TRENCH, 0.03)
            key_scale(tr, 1, 0); key_scale(tr, fk - 1, 0); key_scale(tr, fk, (1, 0.2, 1)); key_scale(tr, fk + 2, 1.0)
            key_scale(tr, min(end, fk + round(44 / sp)), 1.0); key_scale(tr, min(end, fk + round(44 / sp)) + 1, 0)
            mg = strip(f"CM{i}_{li}_{k}", a, b, 0.62 * taper, 0.07, M_MAGMA, 0.06)
            life = round(26 / sp)
            key_scale(mg, 1, 0); key_scale(mg, fk - 1, 0); key_scale(mg, fk, 1.0); key_scale(mg, fk + life, (0.4, 1, 1))
            key_scale(mg, fk + life + 1, 0); key_color(mg, fk, (1, 1, 1, 1)); key_color(mg, fk + life, (1, 1, 1, 0))
            hot = strip(f"CH{i}_{li}_{k}", a, b, 0.26 * taper, 0.08, M_MAGMA2, 0.08)
            hl = round(8 / sp)
            key_scale(hot, 1, 0); key_scale(hot, fk - 1, 0); key_scale(hot, fk, 1.0); key_scale(hot, fk + hl, 1.0); key_scale(hot, fk + hl + 1, 0)
            if k % 2 == 0:
                spark(f"CK{i}_{li}_{k}", fk, b + Vector((0, 0, 0.3)), Vector((random.uniform(-3, 3), random.uniform(0, 5), random.uniform(5, 11))),
                      round(12 / sp), (1.0, 0.55, 0.2, 1), 12, 0.09)
            if k % 4 == 1:
                puff(f"CS{i}_{li}_{k}", fk + 2, b + Vector((0, 0, 0.5)), (0.35, 0.3, 0.28), 0.7, 3.0, round(30 / sp), Vector((0, 0.5, 3.0)), 0.55)
        tip = Vector((wob[-1], Y0 + LEN, 0.4))
        flash_fx(f"CE{i}_{li}", reach_frame(i, LEN), tip, (1.0, 0.6, 0.3, 1), 1.8, 10, round(6 / sp))
    c0 = Vector((0, Y0, 0.1))
    ring_fx(f"CR{i}", hits[i], round(10 / sp), c0, 0.5, 5.0, emit_mat("FX_RipRing", (1.0, 0.55, 0.25, 1), 2.2), 0.06, a0=0.6)
cams = [camA, camB]
for i in range(2):
    hitfx(f"CHit{i}", rh[i], Vector((0, RYH - 1.5, 6)), cams[i], 15, extra="SLOWED 40%")
text_tag("CR_Name", "FAULT LINE C  CLAW RIP", 16, Vector((0, Y0 + 26, 15)), camA, "ffd23c", 34, 1.4)
text_tag("CR_Slow", "1/2 SPEED", 88, Vector((0, Y0 + 9, 19)), camB, "ffffff", 60, 1.4)
cuts([(1, camA), (86, camB)])
SCENE = {"name": "faultC"}
