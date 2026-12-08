# Scene: FEATHER BARRAGE (Blade Wings, Wing Volley) - a cyan fan lights on the ground ahead, the forearm blades flip up,
# 12 feather blades leave the wings in an arc over the head and rain down the fan (100 studs at full power): 3 damage per
# blade, SLOWED 25% for 2 s (star).
import bpy, bmesh, math, random
from mathutils import Vector, Matrix
random.seed(21)
F0, F1 = 1, 130
scn.frame_start, scn.frame_end = F0, F1
KIT = build_all(); zf = KIT["zfeather"]
show_only("zfeather")
RX0, RY0 = 5.0, 50.0
rroot.location = (RX0, RY0, RZ0); rroot.rotation_euler.z = rad(180 + 6)
WIND, REL, FLY = 4, 14, 14
HITF = REL + FLY
FAN = 34.0; RANGE = 100.0
p_idle(F0, F1, lean=lambda f: -5 * env(f, WIND, REL + 4, 4) + 6 * pulse(f, REL, 1, 6), neck=lambda f: -6 * env(f, WIND, REL + 6, 4))
z_walk(F0, F1, crouch=lambda f: 0.2 * env(f, WIND, REL + 6, 4), arms=lambda f: 26 * env(f, WIND, REL + 2, 4) - 20 * pulse(f, REL, 1, 6))
for hv, s, k in zf["blades"]:
    local_rot(hv, 'Y', lambda f, s=s, k=k: -s * (75 + 4 * k) * env(f, WIND + k * 0.5, REL + 10, 4), F0, F1)
r_idle(F0, F1, lean=lambda f: -10 * pulse(f, HITF, 1, 5), head=lambda f: 12 * pulse(f, HITF, 1, 5),
       run=lambda f: 0.25 * env(f, HITF + 4, F1, 8), per=14.0)
bake(rroot, "location", 1, lambda f: RY0 - 4 * sstep(HITF + 4, F1, f), F0, F1)
for f in range(F0, F1 + 1):
    skey("r_glow", f, 0.5 * pulse(f, HITF, 1, 4) + 0.18 * env(f, HITF + 2, HITF + 50, 3) * (0.6 + 0.4 * math.sin(f * 0.8)))
    skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0); skey("p_flash", f, 0.0); skey("p_stun", f, 0.0)
    mkey(zf["glow"], f, 2.5 + 7 * env(f, WIND, REL + 2, 3) + 10 * pulse(f, REL, 1, 4))
scn["r_glowcol"] = (0.45, 0.95, 1.0)
# ground fan: 12 thin slices + an arc, lit until the release, then fades
M_FAN = emit_mat("FX_FeatherFan", (0.43, 0.9, 1.0, 1), 2.0)
M_FANE = emit_mat("FX_FeatherFanEdge", (0.6, 0.95, 1.0, 1), 4.0)
O0 = Vector((0, 4, 0.08))
def fan_k(f): return env(f, WIND, REL + 12, 4)
for i in range(12):
    a0 = rad(-FAN + 2 * FAN * i / 12); a1 = rad(-FAN + 2 * FAN * (i + 1) / 12)
    me = bpy.data.meshes.new(f"ZFFanM{i}"); bm = bmesh.new()
    vs = [bm.verts.new((0, 0, 0)), bm.verts.new((math.sin(a0) * RANGE, math.cos(a0) * RANGE, 0)), bm.verts.new((math.sin(a1) * RANGE, math.cos(a1) * RANGE, 0))]
    bm.faces.new(vs); bm.to_mesh(me); bm.free()
    sl = fxobj(f"ZF_Fan{i}", me, M_FAN); sl.location = O0
    key_scale(sl, 1, 0); key_scale(sl, WIND, 0)
    for f in range(WIND, REL + 14):
        key_scale(sl, f, 1.0); key_color(sl, f, (1, 1, 1, (0.08 + 0.1 * (i % 2)) * fan_k(f) * (0.8 + 0.2 * math.sin(f * 2))))
    key_scale(sl, REL + 14, 0)
for side in (-1, 1):
    a = rad(side * FAN)
    ed = fxobj(f"ZF_FanSide{side}", bpy.data.meshes.new(f"ZFSideM{side}"), M_FANE)
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts: v.co.x *= 0.25; v.co.z *= 0.05; v.co.y = (v.co.y + 0.5) * RANGE
    bm.to_mesh(ed.data); bm.free()
    ed.location = O0 + Vector((0, 0, 0.02)); ed.rotation_euler.z = -a
    key_scale(ed, 1, 0); key_scale(ed, WIND, 0)
    for f in range(WIND, REL + 14): key_scale(ed, f, 1.0); key_color(ed, f, (1, 1, 1, 0.8 * fan_k(f)))
    key_scale(ed, REL + 14, 0)
for i in range(16):
    a = rad(-FAN + 2 * FAN * (i + 0.5) / 16)
    sg = fxobj(f"ZF_Arc{i}", bpy.data.meshes.new(f"ZFArcM{i}"), M_FANE)
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts: v.co.x *= 2 * RANGE * math.sin(rad(FAN / 16)) + 0.2; v.co.y *= 0.3; v.co.z *= 0.05
    bm.to_mesh(sg.data); bm.free()
    sg.location = O0 + Vector((math.sin(a) * RANGE, math.cos(a) * RANGE, 0.03)); sg.rotation_euler.z = -a
    key_scale(sg, 1, 0); key_scale(sg, WIND, 0)
    for f in range(WIND, REL + 14): key_scale(sg, f, 1.0); key_color(sg, f, (1, 1, 1, 0.8 * fan_k(f)))
    key_scale(sg, REL + 14, 0)
# darts: from each blade (6 per wing), over the head, down onto the fan; 3 of them find the raptor
M_BONE = kmat("K_DartBone", "e2dccb", 0.0, 0.45)
M_DE = emit_mat("FX_DartEdge", (0.45, 0.95, 1.0, 1), 6.0, False)
def dart_mesh():
    me = bpy.data.meshes.get("ZFDartM")
    if me: return me
    me = bpy.data.meshes.new("ZFDartM"); bm = bmesh.new()
    pts = [(0, 2.4, 0), (0.45, 0.6, 0), (0.35, -2.0, 0), (-0.35, -2.0, 0), (-0.45, 0.6, 0)]
    top = [bm.verts.new((x, y, 0.1)) for x, y, z in pts]; bot = [bm.verts.new((x, y, -0.1)) for x, y, z in pts]
    bm.faces.new(top); bm.faces.new(list(reversed(bot)))
    for i in range(5): bm.faces.new((top[i], top[(i + 1) % 5], bot[(i + 1) % 5], bot[i]))
    bm.to_mesh(me); bm.free(); return me
HITS = []
scn.frame_set(REL); bpy.context.view_layer.update()
SRC = [(hv.matrix_world.translation.copy(), s, k) for hv, s, k in zf["blades"]]
RP = Vector((RX0, RY0, RZ0 + 1.5))
order = sorted(range(12), key=lambda i: (SRC[i][1], SRC[i][2]))
for n, i in enumerate(order):
    p0, s, k = SRC[i]
    ang = rad(-FAN + 2 * FAN * (n + 0.5) / 12)
    hit = abs(math.degrees(ang) - math.degrees(math.atan2(RX0, RY0))) < 7.5
    to = RP + Vector((random.uniform(-1.2, 1.2), random.uniform(-1, 1), random.uniform(-0.8, 1.2))) if hit else \
        Vector((math.sin(ang) * random.uniform(58, 76), 4 + math.cos(ang) * random.uniform(58, 76), 0.0))
    if hit: HITS.append(to)
    d = fxobj(f"ZF_Dart{n}", dart_mesh(), M_BONE)
    e = fxobj(f"ZF_DartE{n}", bpy.data.meshes.new(f"ZFDEM{n}"), M_DE, d)
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts: v.co.x *= 0.12; v.co.y *= 3.6; v.co.z *= 0.24
    bm.to_mesh(e.data); bm.free(); e.location = (0.42 * (1 if n % 2 else -1), -0.3, 0)
    d.rotation_mode = 'QUATERNION'
    key_scale(d, 1, 0); key_scale(d, REL - 1, 0)
    h = 14.0
    prev = p0
    for kk in range(FLY + 1):
        u = kk / FLY; v = 0.7 * u + 0.3 * u * u
        p = p0.lerp(to, v) + Vector((0, 0, math.sin(math.pi * v) * h))
        d.location = p; d.keyframe_insert("location", frame=REL + kk)
        vel = (p - prev) if kk else (to - p0)
        q = vel.normalized().to_track_quat('Y', 'Z') @ Matrix.Rotation(20 * kk / 24.0, 4, 'Y').to_quaternion()
        d.rotation_quaternion = q; d.keyframe_insert("rotation_quaternion", frame=REL + kk)
        key_scale(d, REL + kk, 1.6); prev = p
        if kk % 2 == 1:
            tr = fxobj(f"ZF_Trail{n}_{kk}", ico_mesh("ZFTrailM", 0.35, 1), emit_mat("FX_DartTrail", (0.45, 0.95, 1.0, 1), 5.0))
            tr.location = p
            key_scale(tr, 1, 0); key_scale(tr, REL + kk - 1, 0); key_scale(tr, REL + kk, 1.0); key_scale(tr, REL + kk + 6, 0.2)
            key_color(tr, REL + kk, (1, 1, 1, 0.8)); key_color(tr, REL + kk + 6, (1, 1, 1, 0))
            key_scale(tr, REL + kk + 7, 0)
    if hit:
        key_scale(d, HITF + 40, 1.6); key_scale(d, HITF + 41, 0)
        for f in range(HITF + 1, HITF + 41):
            d.location = to + Vector((0, -4 * sstep(HITF + 4, F1, f), 0)); d.keyframe_insert("location", frame=f)
    else:
        key_scale(d, HITF + 18, 1.6); key_scale(d, HITF + 22, 0)
        for kk in range(4):
            puff(f"ZF_Dust{n}_{kk}", HITF + kk, to + Vector((0, 0, 0.3)), (0.72, 0.66, 0.55), 0.6, 2.4, 20, Vector((random.uniform(-1, 1), random.uniform(-1, 1), 1.2)), 0.6)
for j, hp in enumerate(HITS):
    flash_fx(f"ZF_Hit{j}", HITF + j, hp, (0.5, 0.95, 1.0, 1), 2.2, 14, 6)
    for k in range(6):
        spark(f"ZF_HitSp{j}_{k}", HITF + j, hp, Vector((random.uniform(-6, 6), random.uniform(-6, 6), random.uniform(2, 8))), 10, (1.0, 0.6, 0.25, 1), 10, 0.07)
cam1 = mk_cam("Cam1_Wing", 28)
cam_path(cam1, [(1, (22, -10, 26), (4, 8, 14)), (REL - 1, (20, -12, 28), (4, 12, 13))], (1, REL - 1))
cam2 = mk_cam("Cam2_Volley", 26)
cam_path(cam2, [(REL, (16, -30, 36), (2, 30, 6)), (HITF - 2, (18, -24, 34), (3, 38, 5))], (REL, HITF - 2))
cam3 = mk_cam("Cam3_Hit", 28)
cam_path(cam3, [(HITF - 1, (30, RY0 - 22, 15), (RX0 - 2, RY0, 7)), (F1, (28, RY0 - 16, 14), (RX0 - 2, RY0 - 3, 7))], (HITF - 1, F1),
         shake_fn=lambda f: 0.12 * pulse(f, HITF, 1, 3))
for j, hp in enumerate(HITS):
    number(f"ZF_Num{j}", "3", HITF + 1 + 2 * j, hp + Vector(((j - 1) * 2.6, 0, 4.5 + j * 1.0)), cam3, "7fe9ff", 2.0, 30, 2.0)
text_tag("ZF_Slow", "SLOWED 25%", HITF + 10, Vector((RX0 - 2, RY0, RZ0 + 8.5)), cam3, "ffd23c", 60, 1.2)
text_tag("ZF_Slow2", "FOR 2 S", HITF + 22, Vector((RX0 - 2, RY0 - 2, RZ0 + 6)), cam3, "ffffff", 52, 1.0)
cuts([(1, cam1), (REL, cam2), (HITF - 1, cam3)])
SCENE = {"name": "zfeather"}
