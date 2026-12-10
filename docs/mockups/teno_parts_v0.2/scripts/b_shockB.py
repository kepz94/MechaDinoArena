# Scene SHOCK B "Coil Gauntlets": three coil rings ride on each forearm. Charge (0.45 s): the Teno crosses its forearms in
# front of its chest and the coils spin up and light one by one (3 lit rings = 3 charges). Each Claw Slam hit discharges
# the top ring: a cyan shock ring bursts out around the target with arcs crawling over it, +6 damage (20), STUNNED 0.4 s.
# Game camera: charge + two shocked slams; then the third from the side at 1/2 speed.
import bpy, bmesh, math, random
from mathutils import Vector, Matrix
random.seed(241)
F0, F1 = 1, 176
scn.frame_start, scn.frame_end = F0, F1
CW, CL = 0.45, 0.66
W, S, R = 0.22, 0.14, 0.30
L = W + S + R
HIT = W + S
def charge(t):
    p = {"ArmR.0": 62, "ArmL.0": 62, "ArmR.2": 34, "ArmL.2": -34, "Torso.0": 6, "Neck.0": -8, "Head.0": -6, "LegL.0": -4, "LegR.0": -4}
    return {k: kf(t, [(0, 0), (CW * 0.5, v), (CW, v), (CL, 0)]) for k, v in p.items()}
def slam(t):
    up = {"Torso.0": 40, "Neck.0": -12, "Head.0": -10, "ArmR.0": 150, "ArmL.0": 150, "ArmR.2": 18, "ArmL.2": -18,
          "LegL.0": -22, "LegR.0": -22, "ShinL.0": 12, "ShinR.0": 12, "FootL.0": 10, "FootR.0": 10, "Tail1.0": -8, "Tail2.0": -6, "Tail3.0": -4}
    dn = {"Torso.0": -16, "Neck.0": -6, "Head.0": 6, "ArmR.0": -45, "ArmL.0": -45, "ArmR.2": -6, "ArmL.2": 6,
          "LegL.0": 20, "LegR.0": -4, "ShinL.0": -18, "ShinR.0": -26, "FootL.0": 6, "FootR.0": 14, "Tail1.0": 8, "Tail2.0": 6, "Tail3.0": 4}
    out = {k: kf(t, [(0, 0), (W, up.get(k, 0)), (W + S, dn.get(k, 0)), (W + S + 0.06, dn.get(k, 0) * 0.9), (L, 0)]) for k in set(up) | set(dn)}
    out["root_y"] = kf(t, [(0, 0), (W, -1.0), (W + S, 8.0), (L, 8.0)])
    return out
TK = [(14, 1.0, charge, CL), (42, 1.0, slam, L), (70, 1.0, slam, L), (112, 0.5, slam, L)]
def rootb(f):
    if f < 70: return (0, 0, 0)
    if f < 112: return (0, 8.0, 0)
    return (0, 0, 0)
scn.frame_set(1); bpy.context.view_layer.update()
TIPS = {s: tip_local(PS["Arm" + s]) for s in ("L", "R")}
ARM_W = {s: PS["Arm" + s].matrix_world.translation.copy() for s in ("L", "R")}
TIP_W = {s: PS["Arm" + s].matrix_world @ TIPS[s] for s in ("L", "R")}
bake_takes(TK, F0, F1, root_base=rootb)
RY0 = CHEST + 14 + 3
hits = [hit_frame(tk, HIT) for tk in TK[1:]]
raptor_track(F0, F1, [(1, (0, RY0)), (hits[0], (0, RY0)), (hits[0] + 6, (0, RY0 + 5)), (hits[1], (0, RY0 + 5)),
                      (hits[1] + 6, (0, RY0 + 10)), (111, (0, RY0 + 10)), (112, (0, RY0)), (hits[2], (0, RY0)), (hits[2] + 10, (0, RY0 + 5))],
             lean_keys=[(h, -18) for h in hits] + [(h + 3, 12) for h in hits] + [(h + 6, -10) for h in hits] + [(h + 9, 6) for h in hits])
def ty(f):
    if f < 112: return smooth_follow(f, [(42, 0), (52, 8), (70, 8), (80, 16)])
    return smooth_follow(f, [(112, 0), (132, 8)])
camA, la, ta = pov_cam("CamA_Game", follow_y=lambda f: ty(f))
keyed_cam(camA, 1, 111, la, ta, shake=lambda f: sum(0.4 * pulse(f, h, 1, 4) for h in hits[:2]))
camB = mk_cam("CamB_Side", 26)
keyed_cam(camB, 112, F1, lambda f: Vector((50, 10, 12)), lambda f: Vector((0, 12, 7)), shake=lambda f: 0.35 * pulse(f, hits[2], 1, 5))
# --- the coils: 3 rings per forearm (dark steel band + a cyan core that lights / goes out), riding on the arm
def frame_from(z_axis, x_hint):
    z = z_axis.normalized(); x = (x_hint - z * x_hint.dot(z)).normalized(); y = z.cross(x)
    return Matrix((x, y, z)).transposed()
M_BAND = kmat("K_CoilBand", "3a4048", 0.8, 0.35)
M_COIL = emit_mat("FX_CoilLit", (0.35, 0.8, 1.0, 1), 10.0)
M_DIM = kmat("K_CoilDim", "1e3340", 0.3, 0.5)
CH0 = hit_frame(TK[0], CW * 0.35)
LIGHT = [CH0, CH0 + 4, CH0 + 8]                    # ring k lights at LIGHT[k]
OUT = [hits[2] + 1, hits[1] + 1, hits[0] + 1]      # ring k (bottom = 0) goes out: the top ring (2) goes first
rings = []
for s, sx in (("L", 1), ("R", -1)):
    ax = TIP_W[s] - ARM_W[s]
    R3 = frame_from(ax, Vector((sx, 0, 0))).to_4x4()
    for k in range(3):
        c = ARM_W[s] + ax * (0.42 + 0.14 * k)
        wr = Matrix.Translation(c) @ R3
        band = fxobj(f"CB{s}{k}", torus_mesh(f"CBM{s}{k}", 1.0 - 0.08 * k, 0.2, 'Z', 32, 8), M_BAND)
        core = fxobj(f"CC{s}{k}", torus_mesh(f"CCM{s}{k}", 1.0 - 0.08 * k, 0.13, 'Z', 32, 8), M_COIL)
        dim = fxobj(f"CD{s}{k}", torus_mesh(f"CDM{s}{k}", 1.0 - 0.08 * k, 0.135, 'Z', 32, 8), M_DIM)
        for ob in (band, core, dim):
            ob.rotation_mode = 'QUATERNION'; ob.visible_shadow = ob is band
        rings.append((s, k, wr, band, core, dim))
for f in range(F0, F1 + 1):
    for s, k, wr, band, core, dim in rings:
        m = follow_mat("Arm" + s, f, wr)
        lit = LIGHT[k] <= f < OUT[k] or (f >= 112 and k == 0 and f < OUT[0])
        spin = Matrix.Rotation(f * 0.9 * (1 if lit else 0.1), 4, 'Z')
        loc, q, _ = (m @ spin).decompose()
        for ob in (band, core, dim):
            ob.location = loc; ob.rotation_quaternion = q
            ob.keyframe_insert("location", frame=f); ob.keyframe_insert("rotation_quaternion", frame=f)
        key_scale(core, f, 1.0 if lit else 0.0); key_scale(dim, f, 0.0 if lit else 1.0)
for k in range(3):
    for s in ("L", "R"):
        flash_fx(f"CF{s}{k}", LIGHT[k], follow_mat("Arm" + s, LIGHT[k], [r for r in rings if r[0] == s and r[1] == k][0][2]).translation,
                 (0.45, 0.85, 1.0, 1), 1.4, 12, 5)
# --- each discharge: a shock ring around the raptor, arcs crawling out, a bolt from the claws
M_BOLT = emit_mat("FX_CoilBolt", (0.45, 0.85, 1.0, 1), 14.0)
M_RING = emit_mat("FX_CoilRing", (0.4, 0.85, 1.0, 1), 10.0)
_tc = {}
def tip_world(side, f):
    if (side, f) not in _tc:
        scn.frame_set(f); bpy.context.view_layer.update()
        for q in ("L", "R"): _tc[(q, f)] = PS["Arm" + q].matrix_world @ TIPS[q]
    return _tc[(side, f)]
cams = [camA, camA, camB]
raptor_y = [RY0, RY0 + 5, RY0]
for i, fh in enumerate(hits):
    sp = TK[i + 1][1]
    tgt = Vector((0, raptor_y[i] - 1.0, 6.0))
    ring_fx(f"SR{i}", fh, round(12 / sp), Vector((0, raptor_y[i], 0.4)), 0.6, 11.0, M_RING, 0.3, a0=1.0)
    ring_fx(f"SR2{i}", fh + 1, round(10 / sp), tgt, 0.4, 7.0, M_RING, 0.2, axis='Y', a0=1.0)
    life = round(8 / sp)
    for j in range(5):
        a = 2 * math.pi * j / 5 + 0.4
        end = tgt + Vector((math.sin(a) * 4.5, math.cos(a) * 2.5, random.uniform(-3, 3)))
        bo = keyed_curve(f"SA{i}_{j}", lambda f, j=j, end=end, tgt=tgt: bolt_pts(tgt, end, 5, 0.7, f * 11 + j), fh, fh + life, 0.16, M_BOLT, n=5)
        key_hide(bo, 1, True); key_hide(bo, fh, False); key_hide(bo, fh + life + 1, True)
    side = "R" if i % 2 else "L"
    bo = keyed_curve(f"SC{i}", lambda f, side=side, tgt=tgt: bolt_pts(tip_world(side, f), tgt, 6, 0.9, f * 7), fh, fh + round(4 / sp), 0.16, M_BOLT, n=6)
    key_hide(bo, 1, True); key_hide(bo, fh, False); key_hide(bo, fh + round(4 / sp) + 1, True)
    flash_fx(f"SF{i}", fh, tgt, (0.5, 0.9, 1.0, 1), 3.4, 16, round(7 / sp))
    for k in range(8):
        spark(f"SK{i}_{k}", fh, tgt, Vector((random.uniform(-8, 8), random.uniform(-3, 5), random.uniform(2, 9))), round(9 / sp), (0.55, 0.9, 1.0, 1), 14, 0.07)
    number(f"SN{i}", "20", fh + 1, Vector((0, raptor_y[i], 11.0)), cams[i], "7fe9ff", 2.5, round(26 / sp), 2.3)
    text_tag(f"SS{i}", "STUNNED 0.4 S", fh + 3, Vector((0, raptor_y[i], 15.0)), cams[i], "7fe9ff", round(30 / sp), 1.5)
text_tag("CB_Name", "SHOCK CLAWS B  COIL GAUNTLETS", 16, Vector((0, 4, 15)), camA, "7fe9ff", 24, 1.4)
text_tag("CB_Slow", "1/2 SPEED  3RD CHARGE", 114, Vector((0, 12, 24)), camB, "ffffff", 56, 1.4)
cuts([(1, camA), (112, camB)])
SCENE = {"name": "shockB"}
