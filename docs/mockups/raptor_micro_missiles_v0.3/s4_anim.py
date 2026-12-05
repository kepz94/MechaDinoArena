# Micro Missiles mockup v0.3 - step 4: animation, FX, cameras
import bpy, bmesh, math, random
from mathutils import Matrix, Vector, Quaternion, Euler

scn = bpy.context.scene
random.seed(11)
F0, F1 = 1, 180
scn.frame_start, scn.frame_end = F0, F1
O = bpy.data.objects

def srgb2lin(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
def hexcol(h):
    return (srgb2lin(int(h[0:2], 16) / 255), srgb2lin(int(h[2:4], 16) / 255), srgb2lin(int(h[4:6], 16) / 255), 1.0)

fx = bpy.data.collections.new("FX"); scn.collection.children.link(fx)

# ---------------- timing ----------------
LAUNCH = [56, 61, 66, 71]
FLIGHT = 40
IMPACT = [l + FLIGHT for l in LAUNCH]
POD_UP = (38, 50)
SHUT_OPEN = (36, 44)
POD_DOWN = (130, 146)
SHUT_CLOSE = (146, 154)
ROAR = (128, 156)

def sstep(a, b, f):
    if f <= a: return 0.0
    if f >= b: return 1.0
    t = (f - a) / (b - a)
    return t * t * (3 - 2 * t)
def back_ease(a, b, f, over=1.12):
    if f <= a: return 0.0
    if f >= b: return 1.0
    t = (f - a) / (b - a)
    s = 1.70158 * over
    t -= 1
    return t * t * ((s + 1) * t + s) + 1
def pulse(f, t0, rise=1.5, decay=6.0):
    t = f - t0
    if t < 0: return 0.0
    if t < rise: return t / rise
    return math.exp(-(t - rise) / decay)
def env(f, a, b, ramp=6):
    return sstep(a, a + ramp, f) * (1 - sstep(b - ramp, b, f))
def recoil(f):
    return sum(pulse(f, l, 1.0, 4.0) for l in LAUNCH)
def hits(f):
    return sum(pulse(f, i, 1.5, 6.0) for i in IMPACT)
def look_up(f):   # raptor watches the volley go up, then down onto the target
    return env(f, 58, 100, 10)

def bake(ob, path, idx, fn, frames=range(F0, F1 + 1), step=1):
    for f in frames[::step] if isinstance(frames, list) else range(frames.start, frames.stop, step):
        v = fn(f)
        if idx is None:
            setattr(ob, path, v); ob.keyframe_insert(path, frame=f)
        else:
            getattr(ob, path)[idx] = v; ob.keyframe_insert(path, index=idx, frame=f)

def rad(d): return math.radians(d)

# ---------------- raptor ----------------
R = {n: O[f"RAPTOR_{n}"] for n in ["Torso", "Neck", "Head", "Jaw", "ArmL", "ArmR", "Tail1", "Tail2", "Tail3", "Tail4",
                                   "Tail5", "LegL", "LegR", "ShinL", "ShinR", "FootL", "FootR"]}
rroot = O["RAPTOR_Root"]
z0 = rroot.location.z
def crouch(f): return sstep(34, 46, f) * (1 - sstep(80, 96, f))
def roar(f): return env(f, ROAR[0], ROAR[1], 7)
bake(rroot, "location", 2, lambda f: z0 + 0.05 * math.sin(2 * math.pi * f / 40) - 0.22 * crouch(f) + 0.12 * roar(f))
bake(rroot, "location", 1, lambda f: -0.06 * recoil(f))
bake(R["Torso"], "rotation_euler", 0, lambda f: rad(1.0 * math.sin(2 * math.pi * f / 40 + 1) - 4 * crouch(f) + 1.6 * recoil(f) + 7 * roar(f)))
bake(R["Torso"], "rotation_euler", 2, lambda f: rad(1.5 * math.sin(2 * math.pi * f / 70)))
bake(R["Neck"], "rotation_euler", 0, lambda f: rad(1.5 * math.sin(2 * math.pi * f / 40 + 1.6) - 4 * crouch(f) + 5 * look_up(f) + 12 * roar(f)))
bake(R["Head"], "rotation_euler", 0, lambda f: rad(1.2 * math.sin(2 * math.pi * f / 40 + 2.2) - 5 * crouch(f) + 9 * look_up(f) - 7 * env(f, 92, 122, 6) + 12 * roar(f)))
bake(R["Head"], "rotation_euler", 2, lambda f: rad(3 * math.sin(2 * math.pi * f / 90) * (1 - crouch(f)) + 6 * math.sin(2 * math.pi * f / 9) * roar(f)))
bake(R["Jaw"], "rotation_euler", 0, lambda f: rad(-3 - 2 * math.sin(2 * math.pi * f / 40) - 13 * env(f, 38, 54, 4) - 30 * roar(f) - 4 * recoil(f)))
for s, sg in (("ArmL", 1), ("ArmR", -1)):
    bake(R[s], "rotation_euler", 0, lambda f, sg=sg: rad(4 * math.sin(2 * math.pi * f / 40 + sg) - 8 * crouch(f) + 22 * roar(f)))
    bake(R[s], "rotation_euler", 1, lambda f, sg=sg: rad(sg * 14 * roar(f)))
for s in ("L", "R"):
    bake(R["Leg" + s], "rotation_euler", 0, lambda f: rad(7 * crouch(f) - 3 * roar(f)))
    bake(R["Shin" + s], "rotation_euler", 0, lambda f: rad(-13 * crouch(f) + 5 * roar(f)))
    bake(R["Foot" + s], "rotation_euler", 0, lambda f: rad(6 * crouch(f) - 2 * roar(f)))
for k in range(1, 6):
    t = R[f"Tail{k}"]
    bake(t, "rotation_euler", 2, lambda f, k=k: rad((2.5 + k) * math.sin(2 * math.pi * f / 56 - k * 0.6) + k * 1.6 * math.sin(2 * math.pi * f / 14 - k) * recoil(f) * 0.6))
    bake(t, "rotation_euler", 0, lambda f, k=k: rad(1.5 * math.sin(2 * math.pi * f / 40 - k * 0.5) + 2.5 * crouch(f) - 5 * roar(f) + 2.0 * recoil(f)))

# ---------------- pod ----------------
pivot = O["Pod_Pivot"]; shp = O["Pod_ShutterPivot"]
pbase = pivot.location.copy()
def pod_pitch(f):
    up = back_ease(POD_UP[0], POD_UP[1], f, 1.3) * (1 - sstep(POD_DOWN[0], POD_DOWN[1], f))
    return rad(32 * up - 4.5 * recoil(f))
bake(pivot, "rotation_euler", 0, pod_pitch)
bake(pivot, "location", 1, lambda f: pbase.y - 0.16 * recoil(f))
bake(pivot, "location", 2, lambda f: pbase.z + 0.04 * recoil(f))
def shutter(f):
    o = back_ease(SHUT_OPEN[0], SHUT_OPEN[1], f, 1.4) * (1 - sstep(SHUT_CLOSE[0], SHUT_CLOSE[1], f))
    return rad(118 * o)
bake(shp, "rotation_euler", 0, shutter)

def mkey(matname, f, v, sock="Emission Strength"):
    s = bpy.data.materials[matname].node_tree.nodes["Principled BSDF"].inputs[sock]
    s.default_value = v; s.keyframe_insert("default_value", frame=f)
for f in range(F0, F1 + 1, 1):
    charge = sstep(40, 52, f) * (1 - sstep(132, 146, f))
    flick = 0.65 + 0.35 * math.sin(f * 2.7) if 54 <= f <= 76 else 1.0
    mkey("Pod_Ring", f, (2.5 + 9 * charge) * flick)
    mkey("Pod_Strip", f, 2.5 + 3 * charge)
    heat = min(1.0, sum(pulse(f, l, 1, 30) for l in LAUNCH) * 0.5)
    mkey("Pod_Heat", f, 8 * heat)
for i, l in enumerate(LAUNCH):
    mkey(f"Pod_Ammo{i}", F0, 3); mkey(f"Pod_Ammo{i}", l - 1, 3); mkey(f"Pod_Ammo{i}", l + 1, 0.0)
    for m in (f"Pod_Ammo{i}",):
        nd = bpy.data.materials[m].node_tree.nodes["Principled BSDF"].inputs["Base Color"]
        nd.default_value = hexcol("f0463c"); nd.keyframe_insert("default_value", frame=l - 1)
        nd.default_value = hexcol("3a2a2a"); nd.keyframe_insert("default_value", frame=l + 1)

# ---------------- shared FX materials ----------------
def smoke_mat():
    m = bpy.data.materials.new("FX_Smoke"); m.use_nodes = True
    m.surface_render_method = 'BLENDED'
    N = m.node_tree.nodes; L = m.node_tree.links
    b = N["Principled BSDF"]; b.inputs["Roughness"].default_value = 1.0
    oi = N.new("ShaderNodeObjectInfo")
    L.new(oi.outputs["Color"], b.inputs["Base Color"])
    tc = N.new("ShaderNodeTexCoord")
    nz = N.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 2.2; nz.inputs["Detail"].default_value = 4
    L.new(tc.outputs["Object"], nz.inputs["Vector"])
    mr = N.new("ShaderNodeMapRange"); mr.inputs[1].default_value = 0.38; mr.inputs[2].default_value = 0.62
    L.new(nz.outputs["Fac"], mr.inputs[0])
    lw = N.new("ShaderNodeLayerWeight"); lw.inputs["Blend"].default_value = 0.55
    inv = N.new("ShaderNodeMath"); inv.operation = 'SUBTRACT'; inv.inputs[0].default_value = 1.0
    L.new(lw.outputs["Facing"], inv.inputs[1])
    m1 = N.new("ShaderNodeMath"); m1.operation = 'MULTIPLY'; L.new(mr.outputs[0], m1.inputs[0]); L.new(inv.outputs[0], m1.inputs[1])
    m2 = N.new("ShaderNodeMath"); m2.operation = 'MULTIPLY'; L.new(m1.outputs[0], m2.inputs[0]); L.new(oi.outputs["Alpha"], m2.inputs[1])
    L.new(m2.outputs[0], b.inputs["Alpha"])
    return m
def fire_mat():
    m = bpy.data.materials.new("FX_Fire"); m.use_nodes = True
    m.surface_render_method = 'BLENDED'
    N = m.node_tree.nodes; L = m.node_tree.links
    for n in list(N):
        if n.type != 'OUTPUT_MATERIAL': N.remove(n)
    out = [n for n in N if n.type == 'OUTPUT_MATERIAL'][0]
    oi = N.new("ShaderNodeObjectInfo")
    sep = N.new("ShaderNodeSeparateColor"); L.new(oi.outputs["Color"], sep.inputs[0])
    tc = N.new("ShaderNodeTexCoord")
    nz = N.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 3.0; nz.inputs["Detail"].default_value = 5
    L.new(tc.outputs["Object"], nz.inputs["Vector"])
    ad = N.new("ShaderNodeMath"); ad.operation = 'ADD'; L.new(nz.outputs["Fac"], ad.inputs[0]); L.new(sep.outputs[1], ad.inputs[1])
    sb = N.new("ShaderNodeMath"); sb.operation = 'SUBTRACT'; L.new(ad.outputs[0], sb.inputs[0]); sb.inputs[1].default_value = 0.5
    ramp = N.new("ShaderNodeValToRGB")
    els = ramp.color_ramp.elements
    els[0].position = 0.15; els[0].color = (0.25, 0.04, 0.02, 1)
    els[1].position = 0.85; els[1].color = (1.0, 0.95, 0.75, 1)
    e = els.new(0.45); e.color = (1.0, 0.32, 0.05, 1)
    e = els.new(0.68); e.color = (1.0, 0.68, 0.2, 1)
    L.new(sb.outputs[0], ramp.inputs[0])
    em = N.new("ShaderNodeEmission"); L.new(ramp.outputs[0], em.inputs["Color"])
    st = N.new("ShaderNodeMath"); st.operation = 'MULTIPLY'; L.new(sep.outputs[0], st.inputs[0]); st.inputs[1].default_value = 11.0
    L.new(st.outputs[0], em.inputs["Strength"])
    tr = N.new("ShaderNodeBsdfTransparent")
    mx = N.new("ShaderNodeMixShader"); L.new(oi.outputs["Alpha"], mx.inputs[0]); L.new(tr.outputs[0], mx.inputs[1]); L.new(em.outputs[0], mx.inputs[2])
    L.new(mx.outputs[0], out.inputs["Surface"])
    return m
def flame_mat(name, length, strength):
    m = bpy.data.materials.new(name); m.use_nodes = True
    m.surface_render_method = 'BLENDED'
    N = m.node_tree.nodes; L = m.node_tree.links
    for n in list(N):
        if n.type != 'OUTPUT_MATERIAL': N.remove(n)
    out = [n for n in N if n.type == 'OUTPUT_MATERIAL'][0]
    tc = N.new("ShaderNodeTexCoord"); sp = N.new("ShaderNodeSeparateXYZ"); L.new(tc.outputs["Object"], sp.inputs[0])
    mr = N.new("ShaderNodeMapRange"); mr.inputs[1].default_value = 0.0; mr.inputs[2].default_value = -length
    L.new(sp.outputs[1], mr.inputs[0])
    ramp = N.new("ShaderNodeValToRGB"); els = ramp.color_ramp.elements
    els[0].position = 0.0; els[0].color = (1, 0.97, 0.85, 1)
    els[1].position = 1.0; els[1].color = (1.0, 0.25, 0.03, 1)
    e = els.new(0.35); e.color = (1.0, 0.75, 0.25, 1)
    L.new(mr.outputs[0], ramp.inputs[0])
    em = N.new("ShaderNodeEmission"); em.inputs["Strength"].default_value = strength; L.new(ramp.outputs[0], em.inputs["Color"])
    inv = N.new("ShaderNodeMath"); inv.operation = 'SUBTRACT'; inv.inputs[0].default_value = 1.0; L.new(mr.outputs[0], inv.inputs[1])
    tr = N.new("ShaderNodeBsdfTransparent")
    mx = N.new("ShaderNodeMixShader"); L.new(inv.outputs[0], mx.inputs[0]); L.new(tr.outputs[0], mx.inputs[1]); L.new(em.outputs[0], mx.inputs[2])
    L.new(mx.outputs[0], out.inputs["Surface"])
    return m
def emit_mat(name, rgb, strength, blended=True):
    m = bpy.data.materials.new(name); m.use_nodes = True
    if blended: m.surface_render_method = 'BLENDED'
    N = m.node_tree.nodes; L = m.node_tree.links
    for n in list(N):
        if n.type != 'OUTPUT_MATERIAL': N.remove(n)
    out = [n for n in N if n.type == 'OUTPUT_MATERIAL'][0]
    oi = N.new("ShaderNodeObjectInfo")
    em = N.new("ShaderNodeEmission"); em.inputs["Color"].default_value = rgb; em.inputs["Strength"].default_value = strength
    tr = N.new("ShaderNodeBsdfTransparent")
    mx = N.new("ShaderNodeMixShader"); L.new(oi.outputs["Alpha"], mx.inputs[0]); L.new(tr.outputs[0], mx.inputs[1]); L.new(em.outputs[0], mx.inputs[2])
    L.new(mx.outputs[0], out.inputs["Surface"])
    return m

M_SMOKE = smoke_mat(); M_FIRE = fire_mat()
M_FCORE = flame_mat("FX_FlameCore", 0.9, 14.0); M_FOUT = flame_mat("FX_FlameOuter", 1.7, 6.0)
M_FLASH = emit_mat("FX_Flash", (1.0, 0.85, 0.55, 1), 16.0)
M_RINGFX = emit_mat("FX_Shock", (1.0, 0.8, 0.5, 1), 6.0)

def ico_mesh(name, r, sub=2):
    me = bpy.data.meshes.new(name); bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r)
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    return me
PUFF = ico_mesh("PuffMesh", 0.5, 2)
FIREBALL = ico_mesh("FireballMesh", 1.0, 3)
FLASHM = ico_mesh("FlashMesh", 0.35, 2)

def cone_mesh(name, r, length):
    me = bpy.data.meshes.new(name); bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=16, radius1=r, radius2=0.0, depth=length)
    bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=Matrix.Rotation(math.radians(90), 3, 'X'))
    bmesh.ops.translate(bm, verts=bm.verts, vec=(0, -length / 2, 0))
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    return me

def obj(name, me, m, parent=None):
    ob = bpy.data.objects.new(name, me)
    if m and len(me.materials) == 0: me.materials.append(m)
    elif m: ob.material_slots[0].link = 'OBJECT'; ob.material_slots[0].material = m
    fx.objects.link(ob)
    if parent: ob.parent = parent
    return ob

def key_scale(ob, f, s):
    ob.scale = (s, s, s); ob.keyframe_insert("scale", frame=f)
def key_color(ob, f, c):
    ob.color = c; ob.keyframe_insert("color", frame=f)
def key_loc(ob, f, p):
    ob.location = p; ob.keyframe_insert("location", frame=f)

# ---------------- missiles: bake to world, then fly ----------------
P_TARGETS = ["PACHY_Torso_chest", "PACHY_Neck_body", "PACHY_Head_skull", "PACHY_Torso_body"]
SPREAD = [-1.0, 0.7, -0.4, 1.2]
mis = [O[f"Missile{i}"] for i in range(4)]
rest_local = []
scn.frame_set(1)
for m in mis:
    rest_local.append(pivot.matrix_world.inverted() @ m.matrix_world)
track = {i: {} for i in range(4)}
starts = {}
for f in range(F0, max(LAUNCH) + 1):
    scn.frame_set(f)
    pw = pivot.matrix_world.copy()
    for i in range(4):
        if f <= LAUNCH[i]:
            track[i][f] = pw @ rest_local[i]
            if f == LAUNCH[i]:
                starts[i] = (track[i][f].translation.copy(), (pw.to_3x3() @ Vector((0, 1, 0))).normalized())
scn.frame_set(1)
targets = []
for i in range(4):
    tw = O[P_TARGETS[i]].matrix_world.translation.copy()
    targets.append(tw + Vector((SPREAD[i] * 0.8, -1.7, 0.2)))

def bez(p0, p1, p2, p3, s):
    u = 1 - s
    return (u ** 3) * p0 + 3 * u * u * s * p1 + 3 * u * s * s * p2 + (s ** 3) * p3
def bezd(p0, p1, p2, p3, s):
    u = 1 - s
    return 3 * u * u * (p1 - p0) + 6 * u * s * (p2 - p1) + 3 * s * s * (p3 - p2)

paths = []
for i in range(4):
    S, Fw = starts[i]
    T = targets[i]
    p0 = S + Fw * 0.7
    p1 = p0 + Fw * 11 + Vector((SPREAD[i] * 2.5, 0, 2))
    p2 = T + Vector((SPREAD[i] * 5, -12, 15))
    p3 = T
    paths.append((S, Fw, p0, p1, p2, p3))

def mis_state(i, f):
    S, Fw, p0, p1, p2, p3 = paths[i]
    l = LAUNCH[i]
    if f <= l + 3:     # ejected out of the tube on a cold launch
        e = sstep(l, l + 3, f)
        return S + Fw * 0.7 * e, Fw
    t = (f - (l + 3)) / (FLIGHT - 3)
    s = min(1.0, t ** 1.35)
    return bez(p0, p1, p2, p3, s), bezd(p0, p1, p2, p3, max(s, 0.02)).normalized()

for i, m in enumerate(mis):
    m.parent = None
    m.rotation_mode = 'QUATERNION'
    for f in range(F0, IMPACT[i] + 2):
        if f <= LAUNCH[i]:
            M = track[i][f]
            m.location = M.translation; m.rotation_quaternion = M.to_quaternion()
        else:
            p, d = mis_state(i, f)
            q = d.to_track_quat('Y', 'Z')
            roll = Quaternion(Vector((0, 1, 0)), rad(28 * (f - LAUNCH[i])))
            m.location = p; m.rotation_quaternion = q @ roll
        m.keyframe_insert("location", frame=f); m.keyframe_insert("rotation_quaternion", frame=f)
    key_scale(m, IMPACT[i] - 1, 1.0); key_scale(m, IMPACT[i], 0.0)
    # flames + light
    core = obj(f"Missile{i}_FlameCore", cone_mesh(f"FlameCore{i}", 0.09, 0.9), M_FCORE, m)
    outer = obj(f"Missile{i}_FlameOuter", cone_mesh(f"FlameOuter{i}", 0.15, 1.7), M_FOUT, m)
    for fl in (core, outer):
        fl.location = (0, -0.48, 0)
        for f in range(F0, IMPACT[i] + 1):
            on = 0.0 if f < LAUNCH[i] + 3 else (0.6 + 0.4 * random.random()) * min(1.0, (f - LAUNCH[i] - 2) / 2)
            fl.scale = (1.0 * (on > 0) + 0.15 * random.random() * (on > 0), on * (1.3 if fl is outer else 1.0), 1.0 * (on > 0)); fl.keyframe_insert("scale", frame=f)
    lt = bpy.data.lights.new(f"MisLight{i}", 'POINT'); lt.color = (1.0, 0.55, 0.2); lt.shadow_soft_size = 0.3
    lo = bpy.data.objects.new(f"Missile{i}_Light", lt); fx.objects.link(lo); lo.parent = m; lo.location = (0, -0.8, 0)
    for f in range(F0, IMPACT[i] + 1):
        lt.energy = 0.0 if f < LAUNCH[i] + 3 else 90 + 70 * random.random()
        lt.keyframe_insert("energy", frame=f)
    lt.energy = 0; lt.keyframe_insert("energy", frame=IMPACT[i] + 1)

# muzzle flashes + pod light
for i, l in enumerate(LAUNCH):
    scn.frame_set(l)
    S, Fw = starts[i]
    fl = obj(f"MuzzleFlash{i}", FLASHM, M_FLASH)
    fl.location = S + Fw * 0.7
    key_scale(fl, l - 1, 0); key_scale(fl, l + 1, 1.6); key_scale(fl, l + 3, 0.6); key_scale(fl, l + 5, 0)
    key_color(fl, l, (1, 1, 1, 1)); key_color(fl, l + 5, (1, 1, 1, 0))
scn.frame_set(1)
plt = bpy.data.lights.new("PodFlash", 'POINT'); plt.color = (1.0, 0.75, 0.45); plt.shadow_soft_size = 0.5
plo = bpy.data.objects.new("PodFlashLight", plt); fx.objects.link(plo)
plo.parent = pivot; plo.matrix_parent_inverse = pivot.matrix_world.inverted()
plo.location = pivot.matrix_world @ Vector((0, 2.9, 0.6))
for f in range(F0, F1 + 1):
    plt.energy = 1200 * sum(pulse(f, l, 0.8, 2.2) for l in LAUNCH); plt.keyframe_insert("energy", frame=f)

# ---------------- smoke ----------------
def puff(name, f, p, col, s0, s1, life, drift, a0=0.85):
    ob = obj(name, PUFF, M_SMOKE)
    ob.rotation_euler = (random.uniform(0, 6), random.uniform(0, 6), random.uniform(0, 6))
    key_scale(ob, F0, 0); key_scale(ob, f - 1, 0); key_scale(ob, f, s0)
    key_scale(ob, f + int(life * 0.3), s0 + (s1 - s0) * 0.6); key_scale(ob, f + life, s1)
    key_color(ob, f, (col[0], col[1], col[2], a0)); key_color(ob, f + int(life * 0.3), (col[0], col[1], col[2], a0 * 0.7))
    key_color(ob, f + life, (col[0], col[1], col[2], 0.0))
    key_loc(ob, f, p); key_loc(ob, f + life, p + drift)
    return ob
n = 0
for i in range(4):
    for f in range(LAUNCH[i] + 3, IMPACT[i]):
        p, d = mis_state(i, f)
        tail = p - d * 0.75
        for sub in (0.0, 0.5):
            if sub and f + 1 >= IMPACT[i]: continue
            pp = tail if not sub else (tail + (mis_state(i, f + 1)[0] - mis_state(i, f + 1)[1] * 0.75)) * 0.5
            jitter = Vector((random.uniform(-.25, .25), random.uniform(-.25, .25), random.uniform(0.3, 0.9)))
            g = random.uniform(0.78, 0.9)
            puff(f"Trail{i}_{f}_{int(sub*10)}", f, pp, (g, g, g * 1.02), 0.35, random.uniform(1.6, 2.2), 38, jitter)
            n += 1
    # backblast from the rear vents
    scn.frame_set(LAUNCH[i])
    pw = pivot.matrix_world
    rear = pw @ Vector((0, -0.25, 0.6))
    back = (pw.to_3x3() @ Vector((0, -1, 0))).normalized()
    for k in range(5):
        dv = back * random.uniform(2.0, 4.0) + Vector((random.uniform(-1, 1), random.uniform(-1, 1), random.uniform(0.2, 1.5)))
        puff(f"Back{i}_{k}", LAUNCH[i] + 1, rear, (0.62, 0.62, 0.64), 0.4, random.uniform(1.4, 2.0), 30, dv, 0.75)
        n += 1
# vent steam while the pod closes
for k in range(16):
    f = 132 + k * 2
    scn.frame_set(f)
    pw = pivot.matrix_world
    rear = pw @ Vector((random.uniform(-.3, .3), -0.25, 0.6 + random.uniform(-.2, .2)))
    puff(f"Steam{k}", f, rear, (0.95, 0.95, 0.97), 0.25, random.uniform(1.0, 1.5), 26,
         Vector((random.uniform(-.4, .4), random.uniform(-1.2, -0.4), random.uniform(1.2, 2.2))), 0.55)
    n += 1
scn.frame_set(1)

# ---------------- explosions ----------------
BRICK_COLS = ["7a6a4e", "e6dcc4", "3e5a55", "8c7a5a"]
bmats = {}
for h in BRICK_COLS:
    m = bpy.data.materials.new(f"Debris_{h}"); m.use_nodes = True
    m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = hexcol(h)
    m.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.45
    bmats[h] = m
def torus_mesh(name, R, r):
    me = bpy.data.meshes.new(name); bm = bmesh.new()
    segs, rs = 40, 8; rings = []
    for a_ in range(segs):
        a = 2 * math.pi * a_ / segs; ring = []
        for b_ in range(rs):
            b = 2 * math.pi * b_ / rs
            ring.append(bm.verts.new(((R + r * math.cos(b)) * math.cos(a), r * math.sin(b), (R + r * math.cos(b)) * math.sin(a))))
        rings.append(ring)
    for a_ in range(segs):
        for b_ in range(rs):
            bm.faces.new((rings[a_][b_], rings[(a_ + 1) % segs][b_], rings[(a_ + 1) % segs][(b_ + 1) % rs], rings[a_][(b_ + 1) % rs]))
    bm.to_mesh(me); bm.free()
    return me
RINGM = torus_mesh("ShockRing", 1.0, 0.06)
for i, I in enumerate(IMPACT):
    T = targets[i]
    fb = obj(f"Fireball{i}", FIREBALL, M_FIRE); fb.location = T
    fb.rotation_euler = (random.uniform(0, 6), random.uniform(0, 6), random.uniform(0, 6))
    key_scale(fb, F0, 0); key_scale(fb, I - 1, 0); key_scale(fb, I, 0.5); key_scale(fb, I + 3, 1.7); key_scale(fb, I + 8, 2.1); key_scale(fb, I + 14, 2.3)
    key_color(fb, I, (1.0, 0.95, 0, 1)); key_color(fb, I + 3, (0.9, 0.7, 0, 1)); key_color(fb, I + 8, (0.45, 0.35, 0, 0.9)); key_color(fb, I + 14, (0.0, 0.1, 0, 0.0))
    fb2 = obj(f"Fireball{i}b", FIREBALL, M_FIRE); fb2.location = T + Vector((0.6, -0.5, 0.8))
    key_scale(fb2, F0, 0); key_scale(fb2, I, 0); key_scale(fb2, I + 2, 0.9); key_scale(fb2, I + 7, 1.4); key_scale(fb2, I + 12, 1.5)
    key_color(fb2, I + 1, (1.0, 0.9, 0, 1)); key_color(fb2, I + 7, (0.4, 0.3, 0, 0.8)); key_color(fb2, I + 12, (0.0, 0.1, 0, 0.0))
    for k in range(5):   # dark smoke left behind
        dv = Vector((random.uniform(-1.5, 1.5), random.uniform(-2.5, -0.5), random.uniform(1.5, 3.5)))
        g = random.uniform(0.18, 0.3)
        puff(f"ExSmoke{i}_{k}", I + 4 + k, T + Vector((random.uniform(-.6, .6), -0.4, random.uniform(-.3, .5))), (g, g, g), 1.2, random.uniform(2.6, 3.4), 34, dv, 0.8)
    rg = obj(f"Shock{i}", RINGM, M_RINGFX); rg.location = T + Vector((0, -0.4, 0))
    key_scale(rg, F0, 0); key_scale(rg, I - 1, 0); key_scale(rg, I, 0.3); key_scale(rg, I + 8, 3.6)
    key_color(rg, I, (1, 1, 1, 1)); key_color(rg, I + 8, (1, 1, 1, 0))
    lt = bpy.data.lights.new(f"ExLight{i}", 'POINT'); lt.color = (1.0, 0.55, 0.2); lt.shadow_soft_size = 1.0
    lo = bpy.data.objects.new(f"ExLight{i}", lt); fx.objects.link(lo); lo.location = T + Vector((0, -2.0, 0.5))
    for f, e in ((F0, 0), (I - 1, 0), (I + 1, 4500), (I + 4, 1800), (I + 9, 0)):
        lt.energy = e; lt.keyframe_insert("energy", frame=f)
    for k in range(7):   # studded brick debris
        h = random.choice(BRICK_COLS)
        d = (random.uniform(0.3, 0.6), random.uniform(0.3, 0.7), random.uniform(0.25, 0.45))
        me = bpy.data.meshes.new(f"Deb{i}_{k}"); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
        for v in bm.verts: v.co.x *= d[0]; v.co.y *= d[1]; v.co.z *= d[2]
        bm.to_mesh(me); bm.free()
        ob = obj(f"Debris{i}_{k}", me, bmats[h])
        v0 = Vector((random.uniform(-9, 9), random.uniform(-14, -4), random.uniform(6, 16)))
        spin = Vector((random.uniform(-20, 20), random.uniform(-20, 20), random.uniform(-20, 20)))
        key_scale(ob, F0, 0); key_scale(ob, I - 1, 0); key_scale(ob, I, 1)
        for f in range(I, I + 26, 2):
            t = (f - I) / 24.0
            p = T + v0 * t + Vector((0, 0, -0.5 * 40 * t * t))
            p.z = max(p.z, 0.2)
            key_loc(ob, f, p)
            ob.rotation_euler = (spin.x * t, spin.y * t, spin.z * t); ob.keyframe_insert("rotation_euler", frame=f)
        key_scale(ob, I + 22, 1); key_scale(ob, I + 27, 0)

# ---------------- pachy reaction + hit flash ----------------
PA = {n: O[f"PACHY_{n}"] for n in ["Torso", "Neck", "Head", "Jaw", "Tail1", "Tail2", "Tail3", "ArmL", "ArmR"]}
proot = O["PACHY_Root"]
py0, pz0 = proot.location.y, proot.location.z
def slide(f): return sum(0.35 * sstep(i, i + 6, f) for i in IMPACT)
bake(proot, "location", 1, lambda f: py0 + slide(f))
bake(proot, "location", 2, lambda f: pz0 + 0.06 * math.sin(2 * math.pi * f / 46) + 0.12 * hits(f))
bake(PA["Torso"], "rotation_euler", 0, lambda f: rad(1.0 * math.sin(2 * math.pi * f / 46) + 5 * hits(f)))
bake(PA["Torso"], "rotation_euler", 2, lambda f: rad(sum((3 if k % 2 else -3) * pulse(f, I, 1.5, 6) for k, I in enumerate(IMPACT))))
bake(PA["Neck"], "rotation_euler", 0, lambda f: rad(1.5 * math.sin(2 * math.pi * f / 46 + 1) + 7 * hits(f)))
bake(PA["Head"], "rotation_euler", 0, lambda f: rad(1.5 * math.sin(2 * math.pi * f / 46 + 2) + 10 * hits(f) - 6 * env(f, 120, 175, 10)))
bake(PA["Head"], "rotation_euler", 2, lambda f: rad(4 * math.sin(2 * math.pi * f / 80) + sum((8 if k % 2 else -8) * pulse(f, I, 1.5, 7) for k, I in enumerate(IMPACT))))
bake(PA["Jaw"], "rotation_euler", 0, lambda f: rad(-2 - 18 * min(1.0, hits(f))))
for k in (1, 2, 3):
    bake(PA[f"Tail{k}"], "rotation_euler", 2, lambda f, k=k: rad((2 + k) * math.sin(2 * math.pi * f / 60 - k * 0.6) + k * 3 * hits(f) * math.sin(f)))
for s, sg in (("ArmL", 1), ("ArmR", -1)):
    bake(PA[s], "rotation_euler", 0, lambda f, sg=sg: rad(3 * math.sin(2 * math.pi * f / 46 + sg) + 16 * hits(f)))
pach_parts = [o for o in bpy.data.collections["PACHY"].objects if o.type == 'MESH']
for o in pach_parts:
    o["flash"] = 0.0; o.keyframe_insert('["flash"]', frame=F0)
    for I in IMPACT:
        o["flash"] = 0.0; o.keyframe_insert('["flash"]', frame=I - 1)
        o["flash"] = 1.0; o.keyframe_insert('["flash"]', frame=I + 1)
        o["flash"] = 0.0; o.keyframe_insert('["flash"]', frame=I + 4)

# ---------------- cameras ----------------
def mk_cam(name, lens, dof_target=None, fstop=4.0):
    c = bpy.data.cameras.new(name); c.lens = lens; c.clip_end = 600
    if dof_target:
        c.dof.use_dof = True; c.dof.focus_object = O[dof_target]; c.dof.aperture_fstop = fstop
    ob = bpy.data.objects.new(name, c); scn.collection.objects.link(ob)
    return ob
def cam_path(ob, keys, shake_fn=None, frames=None):
    # keys: list of (frame, loc, target)
    for f in range(frames[0], frames[1] + 1):
        for a in range(len(keys) - 1):
            if keys[a][0] <= f <= keys[a + 1][0]:
                k0, k1 = keys[a], keys[a + 1]; break
        else:
            k0 = k1 = keys[-1] if f > keys[-1][0] else keys[0]
        t = 0 if k1[0] == k0[0] else sstep(k0[0], k1[0], f)
        loc = Vector(k0[1]).lerp(Vector(k1[1]), t); tgt = Vector(k0[2]).lerp(Vector(k1[2]), t)
        if shake_fn:
            a = shake_fn(f)
            loc = loc + Vector((math.sin(f * 7.1) * a, math.sin(f * 5.3 + 1) * a, math.sin(f * 9.7 + 2) * a))
        ob.location = loc
        ob.rotation_euler = (tgt - loc).to_track_quat('-Z', 'Y').to_euler()
        ob.keyframe_insert("location", frame=f); ob.keyframe_insert("rotation_euler", frame=f)

rz = z0
cam1 = mk_cam("Cam1_Pod", 35, "Pod_Shell", 5.6)
cam_path(cam1, [(1, (-13.5, 13.5, rz + 3.8), (-1.0, 4.2, rz + 2.8)),
                (50, (-11.4, 10.8, rz + 3.5), (-1.3, 3.0, rz + 2.9)),
                (58, (-11.6, 10.4, rz + 3.6), (-1.3, 3.2, rz + 3.3)),
                (75, (-12.5, 6.0, rz + 3.4), (-0.5, 7.0, rz + 6.0))],
         lambda f: 0.05 * recoil(f), (1, 75))
cam2 = mk_cam("Cam2_Shoulder", 30)
cam_path(cam2, [(76, (-11.0, -19.0, rz + 8.0), (0.5, 22, rz + 2.5)), (96, (-10.0, -16.0, rz + 9.0), (0.5, 30, rz + 2.0))], None, (76, 96))
cam3 = mk_cam("Cam3_Target", 35)
cam_path(cam3, [(97, (-24, 23, 11), (0, 42, 11)), (127, (-22, 25, 10.5), (0, 43, 11))],
         lambda f: 0.28 * hits(f), (97, 127))
cam4 = mk_cam("Cam4_Raptor", 35, "RAPTOR_Head", 5.6)
cam_path(cam4, [(128, (-17.0, 17.0, rz + 2.8), (-0.8, 3.6, rz + 3.4)), (180, (-14.5, 14.5, rz + 3.0), (-0.8, 3.4, rz + 3.3))],
         lambda f: 0.025 * roar(f), (128, 180))
scn.timeline_markers.clear()
for f, c in ((1, cam1), (76, cam2), (97, cam3), (128, cam4)):
    mk = scn.timeline_markers.new(c.name, frame=f); mk.camera = c
scn.camera = cam1

# damage numbers face the target camera
dmg_mat = bpy.data.materials.new("FX_DmgYellow"); dmg_mat.use_nodes = True
b = dmg_mat.node_tree.nodes["Principled BSDF"]; b.inputs["Base Color"].default_value = hexcol("ffd23c")
b.inputs["Emission Color"].default_value = hexcol("ffd23c"); b.inputs["Emission Strength"].default_value = 1.6
dmg_out = bpy.data.materials.new("FX_DmgOutline"); dmg_out.use_nodes = True
dmg_out.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = hexcol("1b1f2a")
for i, I in enumerate(IMPACT):
    e = bpy.data.objects.new(f"Dmg{i}", None); fx.objects.link(e)
    base = targets[i] + Vector((SPREAD[i] * 1.5 - 1.5, -4.0, 3.5 + 0.5 * i))
    c = e.constraints.new('TRACK_TO'); c.target = cam3; c.track_axis = 'TRACK_Z'; c.up_axis = 'UP_Y'
    for nm, m, off, z in (("Txt", dmg_mat, 0.0, 0.0), ("Out", dmg_out, 0.11, -0.06)):
        cu = bpy.data.curves.new(f"Dmg{i}{nm}", 'FONT'); cu.body = "6"; cu.align_x = 'CENTER'; cu.align_y = 'CENTER'
        cu.size = 2.4; cu.extrude = 0.08; cu.offset = 0.03 + off; cu.bevel_depth = 0.02
        t = bpy.data.objects.new(f"Dmg{i}{nm}", cu); t.data.materials.append(m); fx.objects.link(t)
        t.parent = e; t.location = (0, 0, z)
    key_scale(e, F0, 0); key_scale(e, I, 0); key_scale(e, I + 2, 1.45); key_scale(e, I + 5, 1.0); key_scale(e, I + 24, 1.0); key_scale(e, I + 30, 0)
    key_loc(e, I, base); key_loc(e, I + 30, base + Vector((0, 0, 3.0)))

S4 = {"puffs": n, "impacts": IMPACT, "targets": [tuple(round(x, 2) for x in t) for t in targets]}
