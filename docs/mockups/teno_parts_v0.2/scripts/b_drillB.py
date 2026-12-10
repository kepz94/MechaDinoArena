# Scene DRILL B "Corkscrew": same 3-piece drill on the snout and forearms. Tap: the pieces lock into one drill (0.35 s),
# the Teno hops and corkscrews into the ground, its whole body spinning twice like a drill bit. Underground a small mound
# races ahead with dirt clods whirling around it in a spiral. Tap again: it spins up out of the ground (one turn) and a
# ring of rock slabs bursts up around the hole: 10 damage + knock-up within 10 studs. Game camera, then the side at 1/2 speed.
import bpy, bmesh, math, random
from mathutils import Vector, Matrix, Quaternion
random.seed(171)
F0, F1 = 1, 172
scn.frame_start, scn.frame_end = F0, F1
A, TD, UNDER = 0.35, 0.85, 0.9
TS = TD + UNDER
L = TS + 0.8
SPEED = 74.0
def ry_t(t):
    if t < TD: return kf(t, [(0, 0), (A, -0.6), (TD, 10.0)])
    if t < TS: return 10.0 + SPEED * (t - TD)
    return 10.0 + SPEED * UNDER + kf(t, [(TS, 0), (TS + 0.3, 2.0)])
def rz_t(t):
    if t < TD + 0.1: return kf(t, [(0, 0), (A, 0), (0.6, 6.0), (TD, -3.0), (TD + 0.1, -8.0)])
    if t < TS: return -8.0
    return kf(t, [(TS, -8.0), (TS + 0.2, 4.0), (TS + 0.45, 0.0)])
def drill(t):
    out = {"root_y": ry_t(t)}
    def k(pts): return kf(t, pts)
    out["Torso.0"] = k([(0, 0), (A, -8), (0.6, -26), (TD, -45), (TS - 0.06, -45), (TS - 0.01, 55), (TS + 0.3, 30), (L, 0)])
    out["Neck.0"] = k([(0, 0), (0.3, -12), (TD, -20), (TS, -20), (TS + 0.12, 10), (L, 0)])
    out["Head.0"] = k([(0, 0), (0.3, -6), (TS, -6), (L, 0)])
    for s, sg in (("L", -1), ("R", 1)):
        out["Arm" + s + ".0"] = k([(0, 0), (0.3, 85), (TD, 95), (TS, 95), (TS + 0.3, 40), (L, 0)])
        out["Arm" + s + ".2"] = k([(0, 0), (0.3, 22 * sg), (TS, 22 * sg), (TS + 0.4, 0)])
        out["Leg" + s + ".0"] = k([(0, 0), (A, 22), (0.6, -30), (TD, -40), (TS, -40), (TS + 0.2, 10), (L, 0)])
        out["Shin" + s + ".0"] = k([(0, 0), (A, -30), (0.6, 10), (TD, 14), (TS, 14), (TS + 0.2, -20), (L, 0)])
        out["Foot" + s + ".0"] = k([(0, 0), (A, 18), (0.6, -10), (TS, -10), (L, 0)])
    for n in range(1, 4): out[f"Tail{n}.0"] = k([(0, 0), (0.6, 4), (TD, 8), (TS, 8), (TS + 0.2, 8), (L, 0)])
    return out
TK = [(14, 1.0, drill, L), (104, 0.5, drill, L)]
scn.frame_set(1); bpy.context.view_layer.update()
TIPS = {s: tip_local(PS["Arm" + s]) for s in ("L", "R")}
SNOUT_W = PS["Head"].matrix_world @ snout_local(PS["Head"])        # the beak tip, world, at rest
ARM_W = {s: PS["Arm" + s].matrix_world.translation.copy() for s in ("L", "R")}
TIP_W = {s: PS["Arm" + s].matrix_world @ TIPS[s] for s in ("L", "R")}
bake_takes(TK, F0, F1)
def take_t(f):
    ta = take_at(f, TK)
    if not ta: return None
    i, t = ta
    return i, min(t, L)
bake(proot, "location", 2, lambda f: PZ0 + (rz_t(take_t(f)[1]) if take_t(f) else 0.0), F0, F1)
def roll_t(t):
    if t < TS: return kf(t, [(0.42, 0.0), (TD + 0.05, 720.0)])
    return 720.0 + kf(t, [(TS, 0.0), (TS + 0.45, 360.0)])
bake(proot, "rotation_euler", 1, lambda f: rad(roll_t(take_t(f)[1])) if take_t(f) else 0.0, F0, F1)
def hf(i, t): return hit_frame(TK[i], t)
# --- the 3 drill pieces: 120-degree wedges of one cone (length LC, base radius RC; local +Z = the drill's axis)
LC, RC = 3.4, 1.15
M_STEEL = kmat("K_DrillSteel", "a9b2bc", 0.9, 0.28)
M_DARK = kmat("K_DrillDark", "2b2f36", 0.6, 0.45)
M_HOT = kmat("K_DrillGlow", "ff8a2b", 0.0, 0.35, 3.2)
def wedge(name, c_deg):
    me = bpy.data.meshes.new(name + "M"); bm = bmesh.new()
    segs, band = 8, 0.22
    a0, a1 = rad(c_deg - 60), rad(c_deg + 60)
    def ring(z, r): return [bm.verts.new((math.cos(a0 + (a1 - a0) * i / segs) * r, math.sin(a0 + (a1 - a0) * i / segs) * r, z)) for i in range(segs + 1)]
    r0 = ring(0.0, RC); r1 = ring(LC * band, RC * (1 - band)); apex = bm.verts.new((0, 0, LC))
    ax0 = bm.verts.new((0, 0, 0)); ax1 = bm.verts.new((0, 0, LC * band))
    fs = []
    for i in range(segs):
        fs.append((bm.faces.new((r0[i], r0[i + 1], r1[i + 1], r1[i])), 1))
        fs.append((bm.faces.new((r1[i], r1[i + 1], apex)), 0))
        fs.append((bm.faces.new((ax0, r0[i + 1], r0[i])), 2))
    for rr, axv in ((r0[0], ax0), (r0[-1], ax0)):
        pass
    fs.append((bm.faces.new((ax0, r0[0], r1[0], ax1)), 2)); fs.append((bm.faces.new((ax1, r1[0], apex)), 2))
    fs.append((bm.faces.new((ax0, ax1, r1[-1], r0[-1])), 2)); fs.append((bm.faces.new((ax1, apex, r1[-1])), 2))
    for fc, mi in fs: fc.material_index = mi
    # three spiral ridges on the cone (raised steps), dark
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me); bm.free()
    for m in (M_STEEL, M_HOT, M_DARK): me.materials.append(m)
    ob = bpy.data.objects.new(name, me); fxcol().objects.link(ob); ob.rotation_mode = 'QUATERNION'
    return ob
def frame_from(z_axis, x_hint):
    z = z_axis.normalized(); x = (x_hint - z * x_hint.dot(z)).normalized(); y = z.cross(x)
    return Matrix((x, y, z)).transposed()
FWD = Vector((0, 1, 0))
R_ASM = frame_from(FWD, Vector((1, 0, 0)))
W_ASM = Matrix.Translation(SNOUT_W + Vector((0, -0.9, -0.15))) @ R_ASM.to_4x4()
W_REST = {
    "H": ("Head", Matrix.Translation(SNOUT_W + Vector((0, -3.4, 1.05))) @ R_ASM.to_4x4()),
}
for s, sx in (("L", 1), ("R", -1)):
    ax = (TIP_W[s] - ARM_W[s]); ln = ax.length
    R = frame_from(ax, Vector((sx, 0, 0)))
    W_REST[s] = ("Arm" + s, Matrix.Translation(ARM_W[s] + ax * 0.5 + Vector((sx * 0.75, 0, 0))) @ R.to_4x4())
CDEG = {"H": 270, "L": 30, "R": 150}
PIECES = {k: wedge(f"DR_Piece{k}", CDEG[k]) for k in ("H", "L", "R")}
def u_asm(f):
    tt = take_t(f)
    if not tt: return 0.0
    i, t = tt
    return kf(t, [(0.05, 0.0), (A, 1.0), (TS + 0.3, 1.0), (TS + 0.6, 0.0)])
def spin(f):
    tt = take_t(f)
    if not tt: return 0.0
    i, t = tt
    return t * 2 * math.pi * 6 if A * 0.7 < t < TS + 0.3 else 0.0
for k, ob in PIECES.items():
    seg, wr = W_REST[k]
    for f in range(F0, F1 + 1):
        mr = follow_mat(seg, f, wr); ma = follow_mat("Head", f, W_ASM) @ Matrix.Rotation(spin(f), 4, 'Z')
        u = u_asm(f)
        lr, qr, _ = mr.decompose(); la_, qa, _ = ma.decompose()
        ob.location = lr.lerp(la_, u); ob.rotation_quaternion = qr.slerp(qa, u)
        ob.keyframe_insert("location", frame=f); ob.keyframe_insert("rotation_quaternion", frame=f)
# --- hide the Teno + its drill while underground
UNDERS = [(hf(0, TD + 0.08), hf(0, TS)), (hf(1, TD + 0.08), F1 + 2)]
for o in [proot] + list(proot.children_recursive) + list(PIECES.values()):
    if o.type in ('MESH', 'CURVE'):
        key_hide(o, 1, False)
        for a, b in UNDERS:
            key_hide(o, a - 1, False); key_hide(o, a, True); key_hide(o, b - 1, True); key_hide(o, b, False)
# --- underground: a dirt mound with the drill tip, a furrow behind, clods
M_DIRT = kmat("FX_Dirt", "6b5236", 0.0, 0.95)
M_FURROW = kmat("FX_Furrow", "3b2c1c", 0.0, 0.95)
mound = fxobj("DR_Mound", ico_mesh("MoundMesh", 1.0, 3), M_DIRT)
tipc = fxobj("DR_Tip", bpy.data.meshes.new("DR_TipM"), M_STEEL)
bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=True, segments=12, radius1=0.9, radius2=0.0, depth=2.6)
bm.to_mesh(tipc.data); bm.free(); tipc.rotation_mode = 'XYZ'
for ob in (mound, tipc):
    key_scale(ob, 1, 0)
for idx, (a, b) in enumerate(UNDERS):
    b = min(b, F1)
    for ob in (mound, tipc): key_scale(ob, a - 1, 0)
    for f in range(a, b + 1):
        tt = take_t(f); y = CHEST * 0.6 + ry_t(tt[1])
        bob = 0.15 * math.sin(f * 1.7)
        mound.location = (0, y, -0.2 + bob); mound.scale = (2.2, 3.2, 0.8); mound.keyframe_insert("location", frame=f); mound.keyframe_insert("scale", frame=f)
        tipc.location = (0, y + 4.0, 0.9 + bob); tipc.rotation_euler = (rad(-75), tt[1] * 40.0, 0)
        tipc.keyframe_insert("location", frame=f); tipc.keyframe_insert("rotation_euler", frame=f); key_scale(tipc, f, 1.0)
        if f % 2 == 0:
            fu = fxobj(f"DR_Fur{idx}_{f}", bpy.data.meshes.new(f"DR_FurM{idx}_{f}"), M_FURROW)
            b2 = bmesh.new(); bmesh.ops.create_cube(b2, size=1.0)
            for v in b2.verts: v.co.x *= 2.2; v.co.y *= SPEED / FPS * 2.4 / TK[idx][1]; v.co.z *= 0.05
            b2.to_mesh(fu.data); b2.free(); fu.location = (0, y - 2.5, 0.03)
            key_scale(fu, 1, 0); key_scale(fu, f - 1, 0); key_scale(fu, f, 1.0); key_scale(fu, f + 30, (0.6, 1, 1)); key_scale(fu, f + 31, 0)
            spark(f"DR_Clod{idx}_{f}", f, Vector((random.uniform(-1.5, 1.5), y + 3.0, 1.0)),
                  Vector((random.uniform(-6, 6), random.uniform(-4, 2), random.uniform(5, 10))), 12, (0.42, 0.3, 0.18, 1), 1.2, 0.14)
        if f % 4 == 0:
            puff(f"DR_Dust{idx}_{f}", f, Vector((0, y - 1.0, 0.5)), (0.72, 0.62, 0.48), 0.8, 2.8, 20, Vector((0, -2, 1.2)), 0.6)
    for ob in (mound, tipc): key_scale(ob, b + 1, 0)

M_ROCK = [kmat("FX_RockA", "7d7466", 0.0, 0.9), kmat("FX_RockB", "8f8574", 0.0, 0.85), kmat("FX_RockC", "6a6256", 0.0, 0.95)]
def rock_mesh(name, sx, sy, sz, taper=0.35):
    me = bpy.data.meshes.new(name); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co.x *= sx; v.co.y *= sy; v.co.z *= sz
        if v.co.z > 0: v.co.x *= (1 - taper); v.co.y *= (1 - taper)
    bm.to_mesh(me); bm.free(); return me
def slab(name, base, w, d, h, rot, f_up, stay, up=4, down=10):
    ob = fxobj(name, rock_mesh(name + "M", w, d, h), random.choice(M_ROCK)); ob.visible_shadow = True
    ob.rotation_euler = rot
    z_hi, z_lo = h * 0.42, -h * 0.6
    key_scale(ob, 1, 0); key_scale(ob, f_up - 1, 0); key_scale(ob, f_up, 1.0)
    key_loc(ob, f_up, base + Vector((0, 0, z_lo))); key_loc(ob, f_up + up, base + Vector((0, 0, z_hi * 1.15)))
    key_loc(ob, f_up + up + 2, base + Vector((0, 0, z_hi))); key_loc(ob, f_up + stay, base + Vector((0, 0, z_hi)))
    key_loc(ob, f_up + stay + down, base + Vector((0, 0, z_lo))); key_scale(ob, f_up + stay + down + 1, 0)
    return ob

# whirling clods: 8 chunks orbit the travel line (half above ground), turning with the drill
M_CLOD = kmat("FX_Clod", "5a4430", 0.0, 0.95)
for idx, (a, bb) in enumerate(UNDERS):
    bb = min(bb, F1)
    for j in range(8):
        cl = fxobj(f"DH{idx}_{j}", rock_mesh(f"DHM{idx}_{j}", 0.7, 0.7, 0.6, 0.2), M_CLOD); cl.visible_shadow = True
        key_scale(cl, 1, 0); key_scale(cl, a - 1, 0)
        for f in range(a, bb + 1):
            tt = take_t(f); y = CHEST * 0.6 + ry_t(tt[1])
            ang = f * 0.75 / TK[idx][1] + j * 2 * math.pi / 8
            key_loc(cl, f, Vector((math.cos(ang) * 2.6, y + 1.2 - 0.8 * j, math.sin(ang) * 2.0 + 0.4)))
            key_scale(cl, f, 1.0)
        key_scale(cl, bb + 1, 0)
# --- dive + surface bursts
M_RING = emit_mat("FX_DrillRing", (1.0, 0.7, 0.4, 1), 2.0)
def burst(name, f, c, sp, big):
    ring_fx(name + "R", f, round(12 / sp), c + Vector((0, 0, 0.1)), 0.5, 10.0 if big else 6.0, M_RING, 0.07, a0=0.65)
    for k in range(10):
        a = 2 * math.pi * k / 10
        puff(f"{name}P{k}", f + 1, c + Vector((math.sin(a) * 2.2, math.cos(a) * 2.2, 0.5)), (0.7, 0.58, 0.42), 0.8, 3.2,
             round(24 / sp), Vector((math.sin(a) * 3, math.cos(a) * 3, 2.0)), 0.75)
    for k in range(12 if big else 8):
        spark(f"{name}K{k}", f, c + Vector((0, 0, 0.6)), Vector((random.uniform(-8, 8), random.uniform(-8, 8), random.uniform(6, 14))),
              round(14 / sp), (0.45, 0.32, 0.2, 1), 1.2, 0.16)
for i in range(2):
    sp = TK[i][1]
    burst(f"DD{i}", hf(i, TD + 0.08), Vector((0, CHEST * 0.6 + 10.0, 0)), sp, False)
fS = hf(0, TS)
yS = CHEST * 0.6 + ry_t(TS)
burst("DS0", fS, Vector((0, yS, 0)), 1.0, True)
flash_fx("DSF", fS, Vector((0, yS, 2.0)), (1.0, 0.8, 0.5, 1), 3.4, 12, 6)

for k in range(9):
    a = 2 * math.pi * k / 9 + 0.2
    r = random.uniform(3.2, 4.2)
    slab(f"DE{k}", Vector((math.sin(a) * r * 1.3, yS + math.cos(a) * r * 1.3, 0)), random.uniform(2.0, 2.7), random.uniform(2.0, 2.7),
         random.uniform(4.6, 6.2), (rad(-math.cos(a) * 24), rad(math.sin(a) * 24), a), fS, 24)
# --- the raptor waits where the Teno comes up (8 studs ahead of it) and is knocked up
RYS = ry_t(TS) + 8.0
raptor_track(F0, F1, [(1, (0, RYS)), (fS, (0, RYS)), (fS + 10, (0, RYS + 4)), (103, (0, RYS + 4)), (104, (0, 400.0))],
             lean_keys=[(fS, -26)])
bake(rroot, "location", 2, lambda f: RZ0 + (9.0 * math.sin(math.pi * min(1.0, (f - fS) / 16.0)) if fS <= f <= fS + 16 else 0.0), F0, F1)
def ty(f):
    tt = take_t(f)
    return ry_t(tt[1]) if tt else 0.0
camA, la, ta = pov_cam("CamA_Game", follow_y=ty)
keyed_cam(camA, 1, 103, la, ta, shake=lambda f: 0.5 * pulse(f, fS, 1, 6) + 0.3 * pulse(f, hf(0, TD + 0.08), 1, 5))
camB = mk_cam("CamB_Side", 26)
keyed_cam(camB, 104, F1, lambda f: Vector((42, 8 + 0.5 * ty(f), 11)), lambda f: Vector((0, 9 + 0.5 * ty(f), 6)),
          shake=lambda f: 0.25 * pulse(f, hf(1, TD + 0.08), 1, 5))
number("DN", "10", fS + 2, Vector((0, RYS, 16.0)), camA, "ffd23c", 2.5, 26, 2.3)
text_tag("DKU", "KNOCKED UP", fS + 4, Vector((0, RYS, 20.0)), camA, "ffd23c", 30, 1.5)
text_tag("DName", "DRILL BURROW B  CORKSCREW", 16, Vector((0, 14, 15)), camA, "ffd23c", 20, 1.5)
text_tag("DImm", "UNDERGROUND  IMMUNE", hf(0, TD + 0.12), Vector((0, CHEST * 0.6 + ry_t(TD + 0.45), 7)), camA, "7fe9ff", 18, 1.5)
text_tag("DTap", "TAP AGAIN: SURFACE", fS - 6, Vector((0, yS - 4, 12)), camA, "ffffff", 22, 1.4)
text_tag("DSlow", "1/2 SPEED", 106, Vector((0, 10, 22)), camB, "ffffff", 60, 1.4)
cuts([(1, camA), (104, camB)])
SCENE = {"name": "drillB"}
