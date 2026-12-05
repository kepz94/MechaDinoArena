# Raptor kit quality pass v1.0 - k1: scene reset + Raptor body (no mecha) + Pachy, with shader hooks
# Scene-level animatable values (scene custom props, read by every material through VIEW_LAYER attributes):
#   r_glow (0..n) + r_glowcol (rgb): Raptor body emission tint     r_cloak (0..1): Raptor dissolve-to-cloak
#   p_flash (0..1): Pachy red hit flash    p_stun (0..1): Pachy electric crawl    t_anim: running time for noise
import bpy, bmesh, math, os
from mathutils import Matrix, Vector, Quaternion

ROOT = r"C:\Users\Kepu_\Videos\MDA_MicroMissiles"
CSV = os.path.join(ROOT, "mda_kit.csv")

bpy.ops.wm.read_homefile(use_empty=True, use_factory_startup=True)
scn = bpy.context.scene
scn.render.fps = 24
for k, v in (("r_glow", 0.0), ("r_cloak", 0.0), ("p_flash", 0.0), ("p_stun", 0.0), ("t_anim", 0.0)):
    scn[k] = v
scn["r_glowcol"] = (0.3, 1.0, 0.4)

def srgb2lin(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
def hexcol(h):
    return (srgb2lin(int(h[0:2], 16) / 255), srgb2lin(int(h[2:4], 16) / 255), srgb2lin(int(h[4:6], 16) / 255), 1.0)

P = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))
PT = P.transposed()
def cvp(x, y, z):
    return Vector((x, -z, y))
def cvq(qx, qy, qz, qw):
    R = Quaternion((qw, qx, qy, qz)).to_matrix()
    return (P @ R @ PT)

def stud_group():
    if "StudPattern" in bpy.data.node_groups:
        return bpy.data.node_groups["StudPattern"]
    g = bpy.data.node_groups.new("StudPattern", "ShaderNodeTree")
    g.interface.new_socket("Pattern", in_out='OUTPUT', socket_type='NodeSocketFloat')
    N = g.nodes; L = g.links
    out = N.new("NodeGroupOutput")
    tc = N.new("ShaderNodeTexCoord")
    at = N.new("ShaderNodeAttribute"); at.attribute_type = 'OBJECT'; at.attribute_name = "dims"
    half = N.new("ShaderNodeVectorMath"); half.operation = 'SCALE'; half.inputs[3].default_value = 0.5
    L.new(at.outputs["Vector"], half.inputs[0])
    add = N.new("ShaderNodeVectorMath"); add.operation = 'ADD'
    L.new(tc.outputs["Object"], add.inputs[0]); L.new(half.outputs[0], add.inputs[1])
    sep = N.new("ShaderNodeSeparateXYZ"); L.new(add.outputs[0], sep.inputs[0])
    nab = N.new("ShaderNodeVectorMath"); nab.operation = 'ABSOLUTE'; L.new(tc.outputs["Normal"], nab.inputs[0])
    nsep = N.new("ShaderNodeSeparateXYZ"); L.new(nab.outputs[0], nsep.inputs[0])
    def pulse(sock):
        fr = N.new("ShaderNodeMath"); fr.operation = 'FRACT'; L.new(sock, fr.inputs[0])
        sub = N.new("ShaderNodeMath"); sub.operation = 'SUBTRACT'; L.new(fr.outputs[0], sub.inputs[0]); sub.inputs[1].default_value = 0.5
        ab = N.new("ShaderNodeMath"); ab.operation = 'ABSOLUTE'; L.new(sub.outputs[0], ab.inputs[0])
        s2 = N.new("ShaderNodeMath"); s2.operation = 'SUBTRACT'; s2.inputs[0].default_value = 0.34; L.new(ab.outputs[0], s2.inputs[1])
        m = N.new("ShaderNodeMath"); m.operation = 'MULTIPLY'; m.use_clamp = True; L.new(s2.outputs[0], m.inputs[0]); m.inputs[1].default_value = 14.0
        return m.outputs[0]
    px, py, pz = pulse(sep.outputs[0]), pulse(sep.outputs[1]), pulse(sep.outputs[2])
    def mul(a, b):
        m = N.new("ShaderNodeMath"); m.operation = 'MULTIPLY'; L.new(a, m.inputs[0]); L.new(b, m.inputs[1]); return m.outputs[0]
    def addf(a, b):
        m = N.new("ShaderNodeMath"); m.operation = 'ADD'; L.new(a, m.inputs[0]); L.new(b, m.inputs[1]); return m.outputs[0]
    t = addf(addf(mul(nsep.outputs[2], mul(px, py)), mul(nsep.outputs[0], mul(py, pz))), mul(nsep.outputs[1], mul(px, pz)))
    L.new(t, out.inputs[0])
    return g

def VL(N, name):
    a = N.new("ShaderNodeAttribute"); a.attribute_type = 'VIEW_LAYER'; a.attribute_name = name
    return a
def M(N, L, op, a, b=None, clamp=False, bval=None):
    m = N.new("ShaderNodeMath"); m.operation = op; m.use_clamp = clamp
    if isinstance(a, (int, float)): m.inputs[0].default_value = a
    else: L.new(a, m.inputs[0])
    if b is not None:
        if isinstance(b, (int, float)): m.inputs[1].default_value = b
        else: L.new(b, m.inputs[1])
    return m.outputs[0]

def add_raptor_hooks(m):
    nt = m.node_tree; N = nt.nodes; L = nt.links
    b = N["Principled BSDF"]; out = N["Material Output"]
    g = VL(N, "r_glow"); gc = VL(N, "r_glowcol")
    L.new(gc.outputs["Color"], b.inputs["Emission Color"])
    L.new(M(N, L, 'MULTIPLY', g.outputs["Fac"], 0.55), b.inputs["Emission Strength"])
    # cloak dissolve
    geo = N.new("ShaderNodeNewGeometry")
    nz = N.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 2.0; nz.inputs["Detail"].default_value = 2.0
    L.new(geo.outputs["Position"], nz.inputs["Vector"])
    mr = N.new("ShaderNodeMapRange"); mr.inputs[1].default_value = 0.32; mr.inputs[2].default_value = 0.68
    L.new(nz.outputs["Fac"], mr.inputs[0])
    cl = VL(N, "r_cloak")
    thr = M(N, L, 'MULTIPLY', cl.outputs["Fac"], 1.15)
    d = M(N, L, 'SUBTRACT', thr, mr.outputs[0])
    mask = M(N, L, 'MULTIPLY', d, 12.0, clamp=True)
    ad = M(N, L, 'ABSOLUTE', d)
    e1 = M(N, L, 'MULTIPLY', ad, 18.0, clamp=True)
    edge = M(N, L, 'SUBTRACT', 1.0, e1, clamp=True)
    gate1 = M(N, L, 'MULTIPLY', cl.outputs["Fac"], 25.0, clamp=True)
    inv = M(N, L, 'SUBTRACT', 1.0, cl.outputs["Fac"])
    gate2 = M(N, L, 'MULTIPLY', inv, 25.0, clamp=True)
    edge = M(N, L, 'MULTIPLY', M(N, L, 'MULTIPLY', edge, gate1), gate2)
    tr = N.new("ShaderNodeBsdfTransparent")
    rim = N.new("ShaderNodeEmission"); rim.inputs["Color"].default_value = (0.35, 0.95, 1.0, 1); rim.inputs["Strength"].default_value = 1.4
    lw = N.new("ShaderNodeLayerWeight"); lw.inputs["Blend"].default_value = 0.25
    rf = M(N, L, 'MULTIPLY', lw.outputs["Fresnel"], 0.22)
    cmix = N.new("ShaderNodeMixShader"); L.new(rf, cmix.inputs[0]); L.new(tr.outputs[0], cmix.inputs[1]); L.new(rim.outputs[0], cmix.inputs[2])
    fmix = N.new("ShaderNodeMixShader"); L.new(mask, fmix.inputs[0]); L.new(b.outputs[0], fmix.inputs[1]); L.new(cmix.outputs[0], fmix.inputs[2])
    eem = N.new("ShaderNodeEmission"); eem.inputs["Color"].default_value = (0.4, 1.0, 1.0, 1)
    L.new(M(N, L, 'MULTIPLY', edge, 4.0), eem.inputs["Strength"])
    addsh = N.new("ShaderNodeAddShader"); L.new(fmix.outputs[0], addsh.inputs[0]); L.new(eem.outputs[0], addsh.inputs[1])
    L.new(addsh.outputs[0], out.inputs["Surface"])

def add_pachy_hooks(m):
    nt = m.node_tree; N = nt.nodes; L = nt.links
    b = N["Principled BSDF"]; out = N["Material Output"]
    fl = VL(N, "p_flash")
    b.inputs["Emission Color"].default_value = (1.0, 0.12, 0.06, 1)
    L.new(M(N, L, 'MULTIPLY', fl.outputs["Fac"], 0.9), b.inputs["Emission Strength"])
    st = VL(N, "p_stun"); ta = VL(N, "t_anim")
    geo = N.new("ShaderNodeNewGeometry")
    off = N.new("ShaderNodeCombineXYZ"); L.new(ta.outputs["Fac"], off.inputs[2])
    va = N.new("ShaderNodeVectorMath"); va.operation = 'ADD'; L.new(geo.outputs["Position"], va.inputs[0]); L.new(off.outputs[0], va.inputs[1])
    nz = N.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 0.45; nz.inputs["Detail"].default_value = 1.0
    L.new(va.outputs[0], nz.inputs["Vector"])
    # thin bright veins where the noise crosses 0.5
    c = M(N, L, 'SUBTRACT', nz.outputs["Fac"], 0.5)
    c = M(N, L, 'ABSOLUTE', c)
    c = M(N, L, 'MULTIPLY', c, 95.0, clamp=True)
    vein = M(N, L, 'SUBTRACT', 1.0, c, clamp=True)
    em = N.new("ShaderNodeEmission"); em.inputs["Color"].default_value = (0.45, 0.9, 1.0, 1)
    L.new(M(N, L, 'MULTIPLY', M(N, L, 'MULTIPLY', vein, st.outputs["Fac"]), 6.0), em.inputs["Strength"])
    addsh = N.new("ShaderNodeAddShader"); L.new(b.outputs[0], addsh.inputs[0]); L.new(em.outputs[0], addsh.inputs[1])
    L.new(addsh.outputs[0], out.inputs["Surface"])

MATS = {}
def get_mat(h, code, studs, kind):
    key = (h, code, studs, kind)
    if key in MATS: return MATS[key]
    m = bpy.data.materials.new(f"{kind}_{h}_{code}{'_s' if studs else ''}")
    m.use_nodes = True
    N = m.node_tree.nodes; L = m.node_tree.links
    b = N["Principled BSDF"]; col = hexcol(h)
    b.inputs["Base Color"].default_value = col
    if code == 'M':
        b.inputs["Metallic"].default_value = 0.85; b.inputs["Roughness"].default_value = 0.32
    elif code == 'S':
        b.inputs["Roughness"].default_value = 0.22
    else:
        b.inputs["Roughness"].default_value = 0.42
    if studs:
        gn = N.new("ShaderNodeGroup"); gn.node_tree = stud_group()
        mix = N.new("ShaderNodeMix"); mix.data_type = 'RGBA'; mix.blend_type = 'MULTIPLY'
        mix.inputs[0].default_value = 1.0; mix.inputs[6].default_value = col
        mr = N.new("ShaderNodeMapRange"); mr.inputs[3].default_value = 0.84; mr.inputs[4].default_value = 1.0
        L.new(gn.outputs[0], mr.inputs[0])
        cr = N.new("ShaderNodeCombineColor")
        for i in range(3): L.new(mr.outputs[0], cr.inputs[i])
        L.new(cr.outputs[0], mix.inputs[7]); L.new(mix.outputs[2], b.inputs["Base Color"])
        bump = N.new("ShaderNodeBump"); bump.inputs["Strength"].default_value = 0.45; bump.inputs["Distance"].default_value = 0.06
        L.new(gn.outputs[0], bump.inputs["Height"]); L.new(bump.outputs[0], b.inputs["Normal"])
    if kind == "RAPTOR": add_raptor_hooks(m)
    elif kind == "PACHY": add_pachy_hooks(m)
    MATS[key] = m
    return m

def make_box_mesh(name, dx, dy, dz):
    me = bpy.data.meshes.new(name); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co.x *= dx; v.co.y *= dy; v.co.z *= dz
    bm.to_mesh(me); bm.free(); return me

models = {}
cur = None
with open(CSV) as f:
    for line in f:
        line = line.strip()
        if not line: continue
        if line.startswith("#"):
            cur = line[1:]; models[cur] = {"J": [], "P": []}; continue
        c = line.split(",")
        if c[0] == "J": models[cur]["J"].append((c[1], c[2], float(c[3]), float(c[4]), float(c[5])))
        else: models[cur]["P"].append(c[1:])

MECHA = ("Booster", "Nozzle", "Cannon", "Adren", "Shield", "Claw", "ClawTip")
def build_model(tag, ground_offset):
    col = bpy.data.collections.new(tag); scn.collection.children.link(col)
    root = bpy.data.objects.new(tag + "_Root", None); root.empty_display_size = 2; col.objects.link(root)
    segs = {"HumanoidRootPart": root}
    for p0, p1, x, y, z in models[tag]["J"]:
        e = bpy.data.objects.new(f"{tag}_{p1}", None); e.empty_display_size = 0.6; e.empty_display_type = 'SPHERE'
        e.location = cvp(x, y, z); col.objects.link(e); segs[p1] = e
    bpy.context.view_layer.update()
    worlds = {k: v.matrix_world.copy() for k, v in segs.items()}
    for p0, p1, x, y, z in models[tag]["J"]:
        segs[p1].parent = segs[p0]; segs[p1].matrix_parent_inverse = worlds[p0].inverted()
    bpy.context.view_layer.update()
    n = 0
    for c in models[tag]["P"]:
        seg, name, sh = c[0], c[1], c[2]
        if tag == "RAPTOR" and (name.startswith(MECHA) or c[14] in ('M', 'N')):
            continue
        sx, sy, sz, px, py, pz, qx, qy, qz, qw = map(float, c[3:13])
        h, code, studs = c[13], c[14], c[15] == "1"
        dx, dy, dz = sx, sz, sy
        me = make_box_mesh(name, dx, dy, dz)
        ob = bpy.data.objects.new(f"{tag}_{name}", me); col.objects.link(ob)
        ob["dims"] = (dx, dy, dz)
        Mx = cvq(qx, qy, qz, qw).to_4x4(); Mx.translation = cvp(px, py, pz)
        par = segs.get(seg, segs["Torso"])
        ob.parent = par; ob.matrix_parent_inverse = par.matrix_world.inverted(); ob.matrix_world = Mx
        ob.data.materials.append(get_mat(h, code, studs, tag))
        if min(dx, dy, dz) > 0.12:
            md = ob.modifiers.new("Bevel", 'BEVEL'); md.width = min(0.04, min(dx, dy, dz) * 0.15); md.segments = 2; md.limit_method = 'ANGLE'
        n += 1
    root.location.z = ground_offset
    return root, segs, col, n

r_root, r_segs, r_col, rn = build_model("RAPTOR", 6.62)
p_root, p_segs, p_col, pn = build_model("PACHY", 8.0)
p_root.location.y = 46.0
p_root.rotation_euler.z = math.radians(180)
K1 = {"raptor_parts": rn, "pachy_parts": pn}
