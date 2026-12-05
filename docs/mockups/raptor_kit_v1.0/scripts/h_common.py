# Raptor kit quality pass v1.0 - shared helpers (geometry, kit materials, FX, keys, cameras)
import bpy, bmesh, math, random
from mathutils import Matrix, Vector, Quaternion, Euler

scn = bpy.context.scene
O = bpy.data.objects

def srgb2lin(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
def hexcol(h):
    return (srgb2lin(int(h[0:2], 16) / 255), srgb2lin(int(h[2:4], 16) / 255), srgb2lin(int(h[4:6], 16) / 255), 1.0)
def rad(d): return math.radians(d)

# ---------- easing ----------
def sstep(a, b, f):
    if f <= a: return 0.0
    if f >= b: return 1.0
    t = (f - a) / (b - a); return t * t * (3 - 2 * t)
def back_ease(a, b, f, over=1.2):
    if f <= a: return 0.0
    if f >= b: return 1.0
    t = (f - a) / (b - a) - 1; s = 1.70158 * over
    return t * t * ((s + 1) * t + s) + 1
def pulse(f, t0, rise=1.5, decay=6.0):
    t = f - t0
    if t < 0: return 0.0
    if t < rise: return t / rise
    return math.exp(-(t - rise) / decay)
def env(f, a, b, ramp=6):
    return sstep(a, a + ramp, f) * (1 - sstep(b - ramp, b, f))
def lerp(a, b, t): return a + (b - a) * t

# ---------- keys ----------
def bake(ob, path, idx, fn, f0, f1, step=1):
    for f in range(f0, f1 + 1, step):
        v = fn(f)
        if idx is None:
            setattr(ob, path, v); ob.keyframe_insert(path, frame=f)
        else:
            getattr(ob, path)[idx] = v; ob.keyframe_insert(path, index=idx, frame=f)
def skey(name, f, v):
    scn[name] = v; scn.keyframe_insert(f'["{name}"]', frame=f)
def key_scale(ob, f, s):
    ob.scale = (s, s, s) if not isinstance(s, tuple) else s; ob.keyframe_insert("scale", frame=f)
def key_color(ob, f, c):
    ob.color = c; ob.keyframe_insert("color", frame=f)
def key_loc(ob, f, p):
    ob.location = p; ob.keyframe_insert("location", frame=f)
def key_hide(ob, f, hidden):
    ob.hide_render = hidden; ob.keyframe_insert("hide_render", frame=f)
def mkey(mat, f, v, sock="Emission Strength", node="Principled BSDF"):
    s = mat.node_tree.nodes[node].inputs[sock]
    s.default_value = v; s.keyframe_insert("default_value", frame=f)

# ---------- kit materials (shared language) ----------
def kmat(name, h, metal=0.0, rough=0.4, emit=0.0, alpha=None):
    m = bpy.data.materials.get(name)
    if m: return m
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]; c = hexcol(h)
    b.inputs["Base Color"].default_value = c
    b.inputs["Metallic"].default_value = metal; b.inputs["Roughness"].default_value = rough
    if emit > 0:
        b.inputs["Emission Color"].default_value = c; b.inputs["Emission Strength"].default_value = emit
    if alpha is not None:
        b.inputs["Alpha"].default_value = alpha; m.surface_render_method = 'BLENDED'
    return m
def kit():
    return {
        "slate": kmat("K_Slate", "3a4350", 0.85, 0.34), "silver": kmat("K_Silver", "8e9aa8", 0.9, 0.26),
        "grey": kmat("K_Grey", "7b8590", 0.85, 0.3), "dark": kmat("K_Dark", "2b2f35", 0.6, 0.45),
        "hole": kmat("K_Hole", "0d1118", 0.0, 0.8), "steel": kmat("K_Steel", "c9d2dc", 0.95, 0.2),
        "orange": kmat("K_OrangeGlow", "f0463c", 0.0, 0.4, 3.0), "amber": kmat("K_Amber", "ffb23c", 0.0, 0.4, 3.0),
        "cyan": kmat("K_Cyan", "7fe9ff", 0.0, 0.4, 2.5), "rubber": kmat("K_Rubber", "1d2129", 0.0, 0.7),
    }

# ---------- geometry (positions in the parent model's space; RW maps it to world) ----------
class Builder:
    def __init__(self, col, RW):
        self.col = col; self.RW = RW
    def link(self, ob, parent):
        self.col.objects.link(ob)
        if parent is not None:
            bpy.context.view_layer.update()
            ob.parent = parent; ob.matrix_parent_inverse = parent.matrix_world.inverted()
        return ob
    def place(self, ob, c, rot):
        Mx = (rot.to_4x4() if rot is not None else Matrix.Identity(4)); Mx.translation = Vector(c)
        ob.matrix_world = self.RW @ Mx
    def box(self, name, c, d, m, parent, bev=0.03, rot=None):
        me = bpy.data.meshes.new(name); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
        for v in bm.verts:
            v.co.x *= d[0]; v.co.y *= d[1]; v.co.z *= d[2]
        bm.to_mesh(me); bm.free()
        ob = bpy.data.objects.new(name, me); ob.data.materials.append(m); self.place(ob, c, rot)
        if bev > 0:
            md = ob.modifiers.new("Bevel", 'BEVEL'); md.width = bev; md.segments = 2; md.limit_method = 'ANGLE'
        return self.link(ob, parent)
    def cyl(self, name, c, r, length, m, parent, axis='Y', r2=None, segs=28, rot=None):
        me = bpy.data.meshes.new(name); bm = bmesh.new()
        bmesh.ops.create_cone(bm, cap_ends=True, segments=segs, radius1=r, radius2=(r if r2 is None else r2), depth=length)
        if axis == 'Y': bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=Matrix.Rotation(rad(-90), 3, 'X'))
        elif axis == 'X': bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=Matrix.Rotation(rad(90), 3, 'Y'))
        bm.to_mesh(me); bm.free()
        for p in me.polygons: p.use_smooth = True
        ob = bpy.data.objects.new(name, me); ob.data.materials.append(m); self.place(ob, c, rot)
        return self.link(ob, parent)
    def sphere(self, name, c, r, m, parent, sub=3):
        me = bpy.data.meshes.new(name); bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r)
        bm.to_mesh(me); bm.free()
        for p in me.polygons: p.use_smooth = True
        ob = bpy.data.objects.new(name, me); ob.data.materials.append(m); self.place(ob, c, None)
        return self.link(ob, parent)
    def torus(self, name, c, R, r, m, parent, axis='Y', rot=None):
        me = torus_mesh(name, R, r, axis)
        ob = bpy.data.objects.new(name, me); ob.data.materials.append(m); self.place(ob, c, rot)
        return self.link(ob, parent)
    def empty(self, name, c, parent, size=0.3, rot=None):
        e = bpy.data.objects.new(name, None); e.empty_display_size = size; e.empty_display_type = 'ARROWS'
        self.place(e, c, rot)
        return self.link(e, parent)
    def curved_blade(self, name, base_c, rot, segs_spec, m_blade, m_edge, parent):
        """chain of boxes: segs_spec = [(length, thick, bend_deg), ...]; local -Y? no: blade grows along local +Y, bends toward -Z"""
        cur = Matrix.Translation(Vector(base_c)) @ rot.to_4x4()
        obs = []
        for i, (L, T, bend) in enumerate(segs_spec):
            cur = cur @ Matrix.Rotation(rad(-bend), 4, 'X')
            mid = cur @ Matrix.Translation((0, L / 2, 0))
            b = self.box(f"{name}_{i}", (0, 0, 0), (0.1 * T / 0.3 + 0.06, L, T), m_blade, None, 0.015)
            b.matrix_world = self.RW @ mid
            e = self.box(f"{name}_{i}e", (0, 0, 0), (0.11 * T / 0.3 + 0.065, L * 0.96, 0.07), m_edge, None, 0)
            e.matrix_world = self.RW @ (mid @ Matrix.Translation((0, 0, -T / 2)))
            bpy.context.view_layer.update()
            for ob in (b, e):
                ob.parent = parent; ob.matrix_parent_inverse = parent.matrix_world.inverted()
            obs += [b, e]
            cur = cur @ Matrix.Translation((0, L, 0))
        return obs

def torus_mesh(name, R, r, axis='Y', segs=40, rs=10):
    me = bpy.data.meshes.new(name); bm = bmesh.new(); rings = []
    for a_ in range(segs):
        a = 2 * math.pi * a_ / segs; ring = []
        for b_ in range(rs):
            b = 2 * math.pi * b_ / rs
            x = (R + r * math.cos(b)) * math.cos(a); y = r * math.sin(b); z = (R + r * math.cos(b)) * math.sin(a)
            if axis == 'Z': x, y, z = x, z, y
            elif axis == 'X': x, y, z = y, x, z
            ring.append(bm.verts.new((x, y, z)))
        rings.append(ring)
    for a_ in range(segs):
        for b_ in range(rs):
            bm.faces.new((rings[a_][b_], rings[(a_ + 1) % segs][b_], rings[(a_ + 1) % segs][(b_ + 1) % rs], rings[a_][(b_ + 1) % rs]))
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    return me

# ---------- FX materials ----------
def smoke_mat():
    m = bpy.data.materials.get("FX_Smoke")
    if m: return m
    m = bpy.data.materials.new("FX_Smoke"); m.use_nodes = True; m.surface_render_method = 'BLENDED'
    N = m.node_tree.nodes; L = m.node_tree.links
    b = N["Principled BSDF"]; b.inputs["Roughness"].default_value = 1.0
    oi = N.new("ShaderNodeObjectInfo"); L.new(oi.outputs["Color"], b.inputs["Base Color"])
    tc = N.new("ShaderNodeTexCoord")
    nz = N.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 2.2; nz.inputs["Detail"].default_value = 4
    L.new(tc.outputs["Object"], nz.inputs["Vector"])
    mr = N.new("ShaderNodeMapRange"); mr.inputs[1].default_value = 0.38; mr.inputs[2].default_value = 0.62
    L.new(nz.outputs["Fac"], mr.inputs[0])
    lw = N.new("ShaderNodeLayerWeight"); lw.inputs["Blend"].default_value = 0.55
    inv = N.new("ShaderNodeMath"); inv.operation = 'SUBTRACT'; inv.inputs[0].default_value = 1.0; L.new(lw.outputs["Facing"], inv.inputs[1])
    m1 = N.new("ShaderNodeMath"); m1.operation = 'MULTIPLY'; L.new(mr.outputs[0], m1.inputs[0]); L.new(inv.outputs[0], m1.inputs[1])
    m2 = N.new("ShaderNodeMath"); m2.operation = 'MULTIPLY'; L.new(m1.outputs[0], m2.inputs[0]); L.new(oi.outputs["Alpha"], m2.inputs[1])
    L.new(m2.outputs[0], b.inputs["Alpha"])
    return m
def emit_mat(name, rgb, strength, blended=True, fresnel=False, tex=None):
    """emission whose alpha follows the object's color alpha (key_color). fresnel: brighter at the rim"""
    m = bpy.data.materials.get(name)
    if m: return m
    m = bpy.data.materials.new(name); m.use_nodes = True
    if blended: m.surface_render_method = 'BLENDED'
    N = m.node_tree.nodes; L = m.node_tree.links
    for n in list(N):
        if n.type != 'OUTPUT_MATERIAL': N.remove(n)
    out = [n for n in N if n.type == 'OUTPUT_MATERIAL'][0]
    oi = N.new("ShaderNodeObjectInfo")
    em = N.new("ShaderNodeEmission"); em.inputs["Color"].default_value = rgb; em.inputs["Strength"].default_value = strength
    fac = oi.outputs["Alpha"]
    if fresnel:
        lw = N.new("ShaderNodeLayerWeight"); lw.inputs["Blend"].default_value = 0.35
        mx = N.new("ShaderNodeMath"); mx.operation = 'MULTIPLY_ADD'
        L.new(lw.outputs["Fresnel"], mx.inputs[0]); mx.inputs[1].default_value = 0.85; mx.inputs[2].default_value = 0.12
        m2 = N.new("ShaderNodeMath"); m2.operation = 'MULTIPLY'; L.new(mx.outputs[0], m2.inputs[0]); L.new(fac, m2.inputs[1])
        fac = m2.outputs[0]
    if tex == "voronoi_edges":
        tc = N.new("ShaderNodeTexCoord")
        vo = N.new("ShaderNodeTexVoronoi"); vo.feature = 'DISTANCE_TO_EDGE'; vo.inputs["Scale"].default_value = 3.2
        L.new(tc.outputs["Object"], vo.inputs["Vector"])
        mr = N.new("ShaderNodeMapRange"); mr.inputs[1].default_value = 0.0; mr.inputs[2].default_value = 0.06
        mr.inputs[3].default_value = 1.0; mr.inputs[4].default_value = 0.18
        L.new(vo.outputs["Distance"], mr.inputs[0])
        m3 = N.new("ShaderNodeMath"); m3.operation = 'MULTIPLY'; L.new(mr.outputs[0], m3.inputs[0]); L.new(fac, m3.inputs[1])
        fac = m3.outputs[0]
    tr = N.new("ShaderNodeBsdfTransparent")
    mix = N.new("ShaderNodeMixShader"); L.new(fac, mix.inputs[0]); L.new(tr.outputs[0], mix.inputs[1]); L.new(em.outputs[0], mix.inputs[2])
    L.new(mix.outputs[0], out.inputs["Surface"])
    return m
def fire_mat():
    m = bpy.data.materials.get("FX_Fire")
    if m: return m
    m = bpy.data.materials.new("FX_Fire"); m.use_nodes = True; m.surface_render_method = 'BLENDED'
    N = m.node_tree.nodes; L = m.node_tree.links
    for n in list(N):
        if n.type != 'OUTPUT_MATERIAL': N.remove(n)
    out = [n for n in N if n.type == 'OUTPUT_MATERIAL'][0]
    oi = N.new("ShaderNodeObjectInfo"); sep = N.new("ShaderNodeSeparateColor"); L.new(oi.outputs["Color"], sep.inputs[0])
    tc = N.new("ShaderNodeTexCoord")
    nz = N.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 3.0; nz.inputs["Detail"].default_value = 5
    L.new(tc.outputs["Object"], nz.inputs["Vector"])
    ad = N.new("ShaderNodeMath"); ad.operation = 'ADD'; L.new(nz.outputs["Fac"], ad.inputs[0]); L.new(sep.outputs[1], ad.inputs[1])
    sb = N.new("ShaderNodeMath"); sb.operation = 'SUBTRACT'; L.new(ad.outputs[0], sb.inputs[0]); sb.inputs[1].default_value = 0.5
    ramp = N.new("ShaderNodeValToRGB"); els = ramp.color_ramp.elements
    els[0].position = 0.15; els[0].color = (0.25, 0.04, 0.02, 1); els[1].position = 0.85; els[1].color = (1.0, 0.95, 0.75, 1)
    e = els.new(0.45); e.color = (1.0, 0.32, 0.05, 1); e = els.new(0.68); e.color = (1.0, 0.68, 0.2, 1)
    L.new(sb.outputs[0], ramp.inputs[0])
    em = N.new("ShaderNodeEmission"); L.new(ramp.outputs[0], em.inputs["Color"])
    st = N.new("ShaderNodeMath"); st.operation = 'MULTIPLY'; L.new(sep.outputs[0], st.inputs[0]); st.inputs[1].default_value = 11.0
    L.new(st.outputs[0], em.inputs["Strength"])
    tr = N.new("ShaderNodeBsdfTransparent")
    mx = N.new("ShaderNodeMixShader"); L.new(oi.outputs["Alpha"], mx.inputs[0]); L.new(tr.outputs[0], mx.inputs[1]); L.new(em.outputs[0], mx.inputs[2])
    L.new(mx.outputs[0], out.inputs["Surface"])
    return m
def flame_mat(name, length, strength, c0=(1, 0.97, 0.85, 1), c1=(1.0, 0.25, 0.03, 1), cmid=(1.0, 0.75, 0.25, 1)):
    m = bpy.data.materials.get(name)
    if m: return m
    m = bpy.data.materials.new(name); m.use_nodes = True; m.surface_render_method = 'BLENDED'
    N = m.node_tree.nodes; L = m.node_tree.links
    for n in list(N):
        if n.type != 'OUTPUT_MATERIAL': N.remove(n)
    out = [n for n in N if n.type == 'OUTPUT_MATERIAL'][0]
    tc = N.new("ShaderNodeTexCoord"); sp = N.new("ShaderNodeSeparateXYZ"); L.new(tc.outputs["Object"], sp.inputs[0])
    mr = N.new("ShaderNodeMapRange"); mr.inputs[1].default_value = 0.0; mr.inputs[2].default_value = -length
    L.new(sp.outputs[1], mr.inputs[0])
    ramp = N.new("ShaderNodeValToRGB"); els = ramp.color_ramp.elements
    els[0].position = 0.0; els[0].color = c0; els[1].position = 1.0; els[1].color = c1
    e = els.new(0.35); e.color = cmid
    L.new(mr.outputs[0], ramp.inputs[0])
    em = N.new("ShaderNodeEmission"); em.inputs["Strength"].default_value = strength; L.new(ramp.outputs[0], em.inputs["Color"])
    oi = N.new("ShaderNodeObjectInfo")
    inv = N.new("ShaderNodeMath"); inv.operation = 'SUBTRACT'; inv.inputs[0].default_value = 1.0; L.new(mr.outputs[0], inv.inputs[1])
    m2 = N.new("ShaderNodeMath"); m2.operation = 'MULTIPLY'; L.new(inv.outputs[0], m2.inputs[0]); L.new(oi.outputs["Alpha"], m2.inputs[1])
    tr = N.new("ShaderNodeBsdfTransparent")
    mx = N.new("ShaderNodeMixShader"); L.new(m2.outputs[0], mx.inputs[0]); L.new(tr.outputs[0], mx.inputs[1]); L.new(em.outputs[0], mx.inputs[2])
    L.new(mx.outputs[0], out.inputs["Surface"])
    return m

def ico_mesh(name, r, sub=2):
    me = bpy.data.meshes.get(name)
    if me: return me
    me = bpy.data.meshes.new(name); bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r)
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    return me
def cone_mesh(name, r, length, segs=16):
    me = bpy.data.meshes.new(name); bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=segs, radius1=r, radius2=0.0, depth=length)
    bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=Matrix.Rotation(rad(90), 3, 'X'))
    bmesh.ops.translate(bm, verts=bm.verts, vec=(0, -length / 2, 0))
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    return me

def fxcol():
    c = bpy.data.collections.get("FX")
    if not c:
        c = bpy.data.collections.new("FX"); scn.collection.children.link(c)
    return c
def fxobj(name, me, m, parent=None):
    ob = bpy.data.objects.new(name, me)
    if m is not None:
        if len(me.materials) == 0: me.materials.append(m)
        elif me.materials[0] != m:
            ob.material_slots[0].link = 'OBJECT'; ob.material_slots[0].material = m
    fxcol().objects.link(ob)
    if parent: ob.parent = parent
    ob.visible_shadow = False
    return ob

def puff(name, f, p, col, s0, s1, life, drift, a0=0.85, f_start=1):
    ob = fxobj(name, ico_mesh("PuffMesh", 0.5, 2), smoke_mat())
    ob.rotation_euler = (random.uniform(0, 6), random.uniform(0, 6), random.uniform(0, 6))
    key_scale(ob, f_start, 0); key_scale(ob, f - 1, 0); key_scale(ob, f, s0)
    key_scale(ob, f + int(life * 0.3), s0 + (s1 - s0) * 0.6); key_scale(ob, f + life, s1)
    key_color(ob, f, (col[0], col[1], col[2], a0)); key_color(ob, f + int(life * 0.3), (col[0], col[1], col[2], a0 * 0.7))
    key_color(ob, f + life, (col[0], col[1], col[2], 0.0))
    key_loc(ob, f, p); key_loc(ob, f + life, p + drift)
    return ob

def spark(name, f, p, v, life, rgb=(1.0, 0.7, 0.3, 1), strength=12, size=0.06, g=30.0):
    """a short glowing streak flying with gravity"""
    m = emit_mat(f"FX_Spark_{int(rgb[0]*9)}{int(rgb[1]*9)}{int(rgb[2]*9)}", rgb, strength)
    ob = fxobj(name, streak_mesh(), m)
    key_scale(ob, 1, 0); key_scale(ob, f - 1, 0)
    for k in range(0, life + 1, 1):
        t = k / 24.0
        pos = p + v * t + Vector((0, 0, -0.5 * g * t * t))
        vel = v + Vector((0, 0, -g * t))
        ob.location = pos; ob.keyframe_insert("location", frame=f + k)
        ob.rotation_mode = 'QUATERNION'
        ob.rotation_quaternion = vel.normalized().to_track_quat('Y', 'Z'); ob.keyframe_insert("rotation_quaternion", frame=f + k)
        s = size * (1 - k / (life + 1))
        ob.scale = (s / 0.06, min(3.0, vel.length * 0.05) * s / 0.06 + 0.2, s / 0.06); ob.keyframe_insert("scale", frame=f + k)
    key_scale(ob, f + life + 1, 0)
    return ob
def streak_mesh():
    me = bpy.data.meshes.get("StreakMesh")
    if me: return me
    me = bpy.data.meshes.new("StreakMesh"); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co.x *= 0.06; v.co.z *= 0.06; v.co.y *= 1.0
        v.co.y -= 0.5
    bm.to_mesh(me); bm.free(); return me

# ---------- lightning (flipbook of random bolts) ----------
def bolt_curve(name, pts, radius, m):
    cu = bpy.data.curves.new(name, 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = radius; cu.bevel_resolution = 1
    sp = cu.splines.new('POLY'); sp.points.add(len(pts) - 1)
    for i, p in enumerate(pts): sp.points[i].co = (p.x, p.y, p.z, 1)
    cu.materials.append(m)
    ob = bpy.data.objects.new(name, cu); ob.visible_shadow = False
    fxcol().objects.link(ob)
    return ob
def jagged(p0, p1, n=8, jit=0.35, rng=random):
    pts = [p0]
    d = p1 - p0
    side = d.orthogonal().normalized(); up = d.cross(side).normalized()
    for i in range(1, n):
        t = i / n
        o = side * rng.uniform(-jit, jit) + up * rng.uniform(-jit, jit)
        pts.append(p0 + d * t + o * math.sin(math.pi * t) * 1.6)
    pts.append(p1)
    return pts
def bolt_flipbook(name, f0, f1, ends_fn, m, radius=0.035, variants=3, n=8, jit=0.35, parent=None, every=1):
    """ends_fn(f) -> (p0, p1) in parent space (or world); one visible bolt per frame from a pool"""
    pool = []
    for f in range(f0, f1 + 1, every):
        p0, p1 = ends_fn(f)
        if p0 is None: continue
        ob = bolt_curve(f"{name}_{f}", jagged(Vector(p0), Vector(p1), n, jit), radius, m)
        if parent: ob.parent = parent
        key_hide(ob, 1, True); key_hide(ob, f - 1 if f > 1 else 1, True); key_hide(ob, f, False); key_hide(ob, f + every, True)
        pool.append(ob)
    return pool

# ---------- run / walk cycle ----------
def leg_cycle(f, period, amp, phase=0.0):
    ph = 2 * math.pi * f / period + phase
    return math.sin(ph), math.cos(ph)

# ---------- text numbers ----------
def number(name, text, f, base, cam, rgb_hex="ffd23c", rise=3.0, life=30, size=2.4):
    e = bpy.data.objects.new(name, None); fxcol().objects.link(e)
    c = e.constraints.new('TRACK_TO'); c.target = cam; c.track_axis = 'TRACK_Z'; c.up_axis = 'UP_Y'
    mt = kmat(f"FX_Num_{rgb_hex}", rgb_hex, 0.0, 0.4, 1.6); mo = kmat("FX_NumOutline", "1b1f2a", 0.0, 0.6)
    for nm, m, off, z in (("Txt", mt, 0.0, 0.0), ("Out", mo, 0.11, -0.06)):
        cu = bpy.data.curves.new(f"{name}{nm}", 'FONT'); cu.body = text; cu.align_x = 'CENTER'; cu.align_y = 'CENTER'
        cu.size = size; cu.extrude = 0.08; cu.offset = 0.03 + off; cu.bevel_depth = 0.02
        t = bpy.data.objects.new(f"{name}{nm}", cu); t.data.materials.append(m); fxcol().objects.link(t)
        t.parent = e; t.location = (0, 0, z); t.visible_shadow = False
    key_scale(e, 1, 0); key_scale(e, f, 0); key_scale(e, f + 2, 1.45); key_scale(e, f + 5, 1.0)
    key_scale(e, f + life - 6, 1.0); key_scale(e, f + life, 0)
    key_loc(e, f, Vector(base)); key_loc(e, f + life, Vector(base) + Vector((0, 0, rise)))
    return e

# ---------- cameras ----------
def mk_cam(name, lens, dof_target=None, fstop=5.6):
    c = bpy.data.cameras.new(name); c.lens = lens; c.clip_end = 600
    if dof_target:
        c.dof.use_dof = True; c.dof.focus_object = O[dof_target]; c.dof.aperture_fstop = fstop
    ob = bpy.data.objects.new(name, c); scn.collection.objects.link(ob)
    return ob
def cam_path(ob, keys, frames, shake_fn=None, follow=None):
    """keys: (frame, loc, target); follow(f) -> Vector offset added to both (tracking a moving dino)"""
    for f in range(frames[0], frames[1] + 1):
        k0 = k1 = keys[0]
        for a in range(len(keys) - 1):
            if keys[a][0] <= f <= keys[a + 1][0]:
                k0, k1 = keys[a], keys[a + 1]; break
        else:
            if f > keys[-1][0]: k0 = k1 = keys[-1]
        t = 0 if k1[0] == k0[0] else sstep(k0[0], k1[0], f)
        loc = Vector(k0[1]).lerp(Vector(k1[1]), t); tgt = Vector(k0[2]).lerp(Vector(k1[2]), t)
        if follow:
            o = follow(f); loc = loc + o; tgt = tgt + o
        if shake_fn:
            a = shake_fn(f)
            loc = loc + Vector((math.sin(f * 7.1) * a, math.sin(f * 5.3 + 1) * a, math.sin(f * 9.7 + 2) * a))
        ob.location = loc; ob.rotation_euler = (tgt - loc).to_track_quat('-Z', 'Y').to_euler()
        ob.keyframe_insert("location", frame=f); ob.keyframe_insert("rotation_euler", frame=f)
def cuts(pairs):
    scn.timeline_markers.clear()
    for f, c in pairs:
        mk = scn.timeline_markers.new(c.name, frame=f); mk.camera = c
    scn.camera = pairs[0][1]

# ---------- raptor / pachy segment access + idle ----------
RSEG = ["Torso", "Neck", "Head", "Jaw", "ArmL", "ArmR", "Tail1", "Tail2", "Tail3", "Tail4", "Tail5",
        "LegL", "LegR", "ShinL", "ShinR", "FootL", "FootR"]
def raptor():
    return {n: O[f"RAPTOR_{n}"] for n in RSEG}, O["RAPTOR_Root"]
def pachy():
    return {n: O[f"PACHY_{n}"] for n in RSEG}, O["PACHY_Root"]
def idle_tail(segs, f0, f1, extra=None, amp=1.0):
    for k in range(1, 6):
        t = segs[f"Tail{k}"]
        bake(t, "rotation_euler", 2, lambda f, k=k: rad(amp * (2.5 + k) * math.sin(2 * math.pi * f / 56 - k * 0.6) + (extra(f, k)[1] if extra else 0)), f0, f1)
        bake(t, "rotation_euler", 0, lambda f, k=k: rad(1.5 * math.sin(2 * math.pi * f / 40 - k * 0.5) + (extra(f, k)[0] if extra else 0)), f0, f1)
