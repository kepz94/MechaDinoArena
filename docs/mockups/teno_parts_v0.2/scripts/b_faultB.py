# Scene FAULT B "Rock Wave": the Teno rears high (0.32 s) and stamps both forefeet down (hit 0.45 s, body bounce). The ground
# splits and an earth wave runs 40 studs ahead at 100 studs/s: pairs of rock slabs burst up out of the fissure one after the
# other, lean outward, then sink back. A dino on the line is popped up a little: 15 damage, SLOWED 40%. Game camera, then the
# side at 1/2 speed.
import bpy, bmesh, math, random
from mathutils import Vector
random.seed(211)
F0, F1 = 1, 168
scn.frame_start, scn.frame_end = F0, F1
W, HIT, L = 0.32, 0.45, 1.0
LEN, SPEED = 40.0, 100.0
def stamp(t):
    up = {"Torso.0": 38, "Neck.0": -14, "Head.0": -10, "ArmR.0": 140, "ArmL.0": 140, "ArmR.2": 10, "ArmL.2": -10,
          "LegL.0": -20, "LegR.0": -20, "ShinL.0": 10, "ShinR.0": 10, "FootL.0": 8, "FootR.0": 8, "Tail1.0": -8, "Tail2.0": -6}
    dn = {"Torso.0": -20, "Neck.0": -10, "Head.0": 8, "ArmR.0": -60, "ArmL.0": -60, "ArmR.2": -4, "ArmL.2": 4,
          "LegL.0": 16, "LegR.0": 6, "ShinL.0": -18, "ShinR.0": -22, "FootL.0": 8, "FootR.0": 12, "Tail1.0": 10, "Tail2.0": 8}
    bounce = {"Torso.0": -12, "Neck.0": -4, "ArmR.0": -40, "ArmL.0": -40, "ShinL.0": -26, "ShinR.0": -30}
    out = {}
    for k in set(up) | set(dn):
        out[k] = kf(t, [(0, 0), (W, up.get(k, 0)), (HIT, dn.get(k, 0)), (HIT + 0.08, bounce.get(k, dn.get(k, 0))),
                        (HIT + 0.2, dn.get(k, 0) * 0.8), (L, 0)])
    out["root_y"] = kf(t, [(0, 0), (W, -0.8), (HIT, 1.2), (L, 1.2)])
    return out
TK = [(14, 1.0, stamp, L), (86, 0.5, stamp, L)]
bake_takes(TK, F0, F1)
Y0 = CHEST + 4.5
RYH = Y0 + 22.0
hits = [hit_frame(tk, HIT) for tk in TK]
def reach_frame(i, d): return hits[i] + round(d / SPEED / TK[i][1] * FPS)
rh = [reach_frame(i, RYH - Y0) for i in range(2)]
raptor_track(F0, F1, [(1, (0, RYH)), (rh[0], (0, RYH)), (rh[0] + 6, (0, RYH + 1.5)), (85, (0, RYH + 1.5)), (86, (0, RYH)),
                      (rh[1], (0, RYH)), (rh[1] + 10, (0, RYH + 1.5))], lean_keys=[(rh[0], -18), (rh[1], -18)])
def pop(f):
    for i in range(2):
        a = rh[i]; d = round(14 / TK[i][1])
        if a <= f <= a + d: return 2.4 * math.sin(math.pi * (f - a) / d)
    return 0.0
bake(rroot, "location", 2, lambda f: RZ0 + pop(f), F0, F1)
camA, la, ta = pov_cam("CamA_Game", follow_y=lambda f: 0.0, back=40.0, up=27.0, ahead=30.0)
keyed_cam(camA, 1, 85, la, ta, shake=lambda f: 0.55 * pulse(f, hits[0], 1, 6) + 0.25 * pulse(f, rh[0], 1, 4))
camB = mk_cam("CamB_Side", 22)
keyed_cam(camB, 86, F1, lambda f: Vector((50, Y0 + 8, 13)), lambda f: Vector((0, Y0 + 9, 3)),
          shake=lambda f: 0.35 * pulse(f, hits[1], 1, 6))
M_ROCK = [kmat("FX_RockA", "7d7466", 0.0, 0.9), kmat("FX_RockB", "8f8574", 0.0, 0.85), kmat("FX_RockC", "6a6256", 0.0, 0.95)]
M_SPLIT = kmat("FX_Split", "241a12", 0.0, 0.95)
def cube_mesh(name, sx, sy, sz, bevel_top=0.0):
    me = bpy.data.meshes.new(name); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co.x *= sx; v.co.y *= sy; v.co.z *= sz
        if v.co.z > 0: v.co.x *= (1 - bevel_top); v.co.y *= (1 - bevel_top)
    bm.to_mesh(me); bm.free(); return me
def slab(name, base, w, d, h, lean, f_up, sp, stay):
    """a rock slab bursting up out of the ground at f_up, leaning outward, sinking back after `stay` frames"""
    ob = fxobj(name, cube_mesh(name + "M", w, d, h, 0.35), random.choice(M_ROCK))
    ob.visible_shadow = True
    ob.rotation_euler = (rad(random.uniform(-10, 10)), rad(lean), rad(random.uniform(-25, 25)))
    up = round(4 / sp)
    z_hi, z_lo = h * 0.42, -h * 0.6
    key_scale(ob, 1, 0); key_scale(ob, f_up - 1, 0); key_scale(ob, f_up, 1.0)
    key_loc(ob, f_up, base + Vector((0, 0, z_lo))); key_loc(ob, f_up + up, base + Vector((0, 0, z_hi * 1.15)))
    key_loc(ob, f_up + up + 2, base + Vector((0, 0, z_hi))); key_loc(ob, f_up + stay, base + Vector((0, 0, z_hi)))
    key_loc(ob, f_up + stay + round(10 / sp), base + Vector((0, 0, z_lo))); key_scale(ob, f_up + stay + round(10 / sp) + 1, 0)
    return ob
NSL = 14
for i in range(2):
    sp = TK[i][1]; end = 85 if i == 0 else F1
    for k in range(NSL):
        d = LEN * (k + 0.5) / NSL
        fk = reach_frame(i, d)
        stay = min(round(22 / sp), end - fk - round(10 / sp) - 2)
        if stay < 2: stay = 2
        for side in (1, -1):
            h = random.uniform(4.6, 6.4) * (1.0 - 0.3 * k / NSL)
            slab(f"RW{i}_{k}_{side}", Vector((side * random.uniform(1.4, 2.1), Y0 + d, 0)), random.uniform(2.0, 2.8),
                 random.uniform(2.2, 3.0), h, side * random.uniform(14, 26), fk, sp, stay)
        puff(f"RD{i}_{k}", fk + 1, Vector((random.uniform(-1, 1), Y0 + d, 0.6)), (0.74, 0.65, 0.5), 1.0, 3.6, round(22 / sp),
             Vector((random.uniform(-1, 1), 1.0, 2.2)), 0.7)
        for j in range(2):
            spark(f"RK{i}_{k}_{j}", fk, Vector((0, Y0 + d, 0.8)), Vector((random.uniform(-7, 7), random.uniform(-1, 4), random.uniform(6, 12))),
                  round(12 / sp), (0.55, 0.48, 0.38, 1), 1.2, 0.18)
        sp_ob = fxobj(f"RS{i}_{k}", cube_mesh(f"RSM{i}_{k}", 1.4, LEN / NSL + 0.3, 0.06), M_SPLIT)
        sp_ob.location = Vector((0, Y0 + d, 0.03))
        key_scale(sp_ob, 1, 0); key_scale(sp_ob, fk - 1, 0); key_scale(sp_ob, fk, 1.0); key_scale(sp_ob, min(end, fk + round(40 / sp)), 1.0)
        key_scale(sp_ob, min(end, fk + round(40 / sp)) + 1, 0)
    c0 = Vector((0, Y0 - 1.5, 0.1))
    ring_fx(f"RR{i}", hits[i], round(14 / sp), c0, 1.0, 11.0, emit_mat("FX_RockRing", (0.95, 0.85, 0.65, 1), 1.6), 0.09, a0=0.55)
    for k in range(12):
        a = 2 * math.pi * k / 12
        puff(f"RB{i}_{k}", hits[i] + 1, c0 + Vector((math.sin(a) * 2.5, math.cos(a) * 2.5, 0.4)), (0.76, 0.67, 0.52), 1.0, 3.8,
             round(26 / sp), Vector((math.sin(a) * 4, math.cos(a) * 4, 1.5)), 0.75)
cams = [camA, camB]
for i in range(2):
    hitfx(f"RHit{i}", rh[i], Vector((0, RYH - 1.5, 7)), cams[i], 15, extra="SLOWED 40%")
text_tag("RW_Name", "FAULT LINE B  ROCK WAVE", 16, Vector((0, Y0 + 26, 15)), camA, "ffd23c", 34, 1.4)
text_tag("RW_Slow", "1/2 SPEED", 88, Vector((0, Y0 + 9, 19)), camB, "ffffff", 60, 1.4)
cuts([(1, camA), (86, camB)])
SCENE = {"name": "faultB"}
