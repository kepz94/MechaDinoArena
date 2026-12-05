# Micro Missiles mockup v0.3 - step 1: scene reset, materials, Raptor + Pachy from Studio data (mda_kit.csv)
import bpy, bmesh, math, os
from mathutils import Matrix, Vector, Quaternion

ROOT = r"C:\Users\Kepu_\Videos\MDA_MicroMissiles"
CSV = os.path.join(ROOT, "mda_kit.csv")

bpy.ops.wm.read_homefile(use_empty=True, use_factory_startup=True)
scn = bpy.context.scene
scn.render.fps = 24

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

MATS = {}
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

def get_mat(h, code, studs, flashable=False, emit=3.2):
    key = (h, code, studs, flashable, emit)
    if key in MATS: return MATS[key]
    m = bpy.data.materials.new(f"M_{h}_{code}{'_s' if studs else ''}{'_f' if flashable else ''}")
    m.use_nodes = True
    nt = m.node_tree; N = nt.nodes; L = nt.links
    bsdf = N["Principled BSDF"]
    col = hexcol(h)
    bsdf.inputs["Base Color"].default_value = col
    if code == 'M':
        bsdf.inputs["Metallic"].default_value = 0.85; bsdf.inputs["Roughness"].default_value = 0.32
    elif code == 'S':
        bsdf.inputs["Roughness"].default_value = 0.22
    elif code == 'N':
        bsdf.inputs["Emission Color"].default_value = col
        bsdf.inputs["Emission Strength"].default_value = emit
        bsdf.inputs["Roughness"].default_value = 0.4
    else:
        bsdf.inputs["Roughness"].default_value = 0.42
    if studs:
        gn = N.new("ShaderNodeGroup"); gn.node_tree = stud_group()
        mix = N.new("ShaderNodeMix"); mix.data_type = 'RGBA'; mix.blend_type = 'MULTIPLY'
        mix.inputs[0].default_value = 1.0
        mix.inputs[6].default_value = col
        mr = N.new("ShaderNodeMapRange"); mr.inputs[3].default_value = 0.84; mr.inputs[4].default_value = 1.0
        L.new(gn.outputs[0], mr.inputs[0])
        cr = N.new("ShaderNodeCombineColor")
        for i in range(3): L.new(mr.outputs[0], cr.inputs[i])
        L.new(cr.outputs[0], mix.inputs[7])
        L.new(mix.outputs[2], bsdf.inputs["Base Color"])
        bump = N.new("ShaderNodeBump"); bump.inputs["Strength"].default_value = 0.45; bump.inputs["Distance"].default_value = 0.06
        L.new(gn.outputs[0], bump.inputs["Height"])
        L.new(bump.outputs[0], bsdf.inputs["Normal"])
    if flashable:
        at = N.new("ShaderNodeAttribute"); at.attribute_type = 'OBJECT'; at.attribute_name = "flash"
        bsdf.inputs["Emission Color"].default_value = (1.0, 0.12, 0.06, 1)
        mm = N.new("ShaderNodeMath"); mm.operation = 'MULTIPLY'; mm.inputs[1].default_value = 0.9
        L.new(at.outputs["Fac"], mm.inputs[0])
        L.new(mm.outputs[0], bsdf.inputs["Emission Strength"])
    MATS[key] = m
    return m

def make_box_mesh(name, dx, dy, dz):
    me = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co.x *= dx; v.co.y *= dy; v.co.z *= dz
    bm.to_mesh(me); bm.free()
    return me
def make_cyl_mesh(name, length, radius, axis='X', segs=32):
    me = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=segs, radius1=radius, radius2=radius, depth=length)
    if axis == 'X':
        bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=Matrix.Rotation(math.radians(90), 3, 'Y'))
    elif axis == 'Y':
        bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=Matrix.Rotation(math.radians(90), 3, 'X'))
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    return me
def make_sphere_mesh(name, radius):
    me = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=24, v_segments=16, radius=radius)
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    return me

def add_bevel(ob, w=0.03):
    md = ob.modifiers.new("Bevel", 'BEVEL'); md.width = w; md.segments = 2; md.limit_method = 'ANGLE'

models = {}
cur = None
with open(CSV) as f:
    for line in f:
        line = line.strip()
        if not line: continue
        if line.startswith("#"):
            cur = line[1:]; models[cur] = {"J": [], "P": []}; continue
        c = line.split(",")
        if c[0] == "J":
            models[cur]["J"].append((c[1], c[2], float(c[3]), float(c[4]), float(c[5])))
        else:
            models[cur]["P"].append(c[1:])

def build_model(tag, ground_offset, flashable=False):
    col = bpy.data.collections.new(tag); scn.collection.children.link(col)
    root = bpy.data.objects.new(tag + "_Root", None); root.empty_display_size = 2; col.objects.link(root)
    segs = {"HumanoidRootPart": root}
    for p0, p1, x, y, z in models[tag]["J"]:
        e = bpy.data.objects.new(f"{tag}_{p1}", None); e.empty_display_size = 0.6; e.empty_display_type = 'SPHERE'
        e.location = cvp(x, y, z); col.objects.link(e)
        segs[p1] = e
    bpy.context.view_layer.update()
    worlds = {k: v.matrix_world.copy() for k, v in segs.items()}
    for p0, p1, x, y, z in models[tag]["J"]:
        segs[p1].parent = segs[p0]
        segs[p1].matrix_parent_inverse = worlds[p0].inverted()
    bpy.context.view_layer.update()
    n = 0
    for c in models[tag]["P"]:
        seg, name, sh = c[0], c[1], c[2]
        sx, sy, sz, px, py, pz, qx, qy, qz, qw = map(float, c[3:13])
        h, code, studs = c[13], c[14], c[15] == "1"
        dx, dy, dz = sx, sz, sy
        if sh == 'C':
            me = make_cyl_mesh(name, sx, min(sy, sz) / 2)
        elif sh == 'S':
            me = make_sphere_mesh(name, min(sx, sy, sz) / 2)
        else:
            me = make_box_mesh(name, dx, dy, dz)
        ob = bpy.data.objects.new(f"{tag}_{name}", me); col.objects.link(ob)
        ob["dims"] = (dx, dy, dz)
        M = cvq(qx, qy, qz, qw).to_4x4(); M.translation = cvp(px, py, pz)
        par = segs.get(seg, segs["Torso"])
        ob.parent = par
        ob.matrix_parent_inverse = par.matrix_world.inverted()
        ob.matrix_world = M
        ob.data.materials.append(get_mat(h, code, studs, flashable))
        if sh == 'B' and code != 'N' and min(dx, dy, dz) > 0.12:
            add_bevel(ob, min(0.04, min(dx, dy, dz) * 0.15))
        if flashable: ob["flash"] = 0.0
        n += 1
    root.location.z = ground_offset
    return root, segs, col, n

r_root, r_segs, r_col, rn = build_model("RAPTOR", 6.62)
p_root, p_segs, p_col, pn = build_model("PACHY", 8.0, flashable=True)
for ob in r_col.objects:
    if "Shield_" in ob.name:
        ob.hide_render = True; ob.hide_viewport = True
p_root.location.y = 46.0
p_root.rotation_euler.z = math.radians(180)
S1 = {"raptor_parts": rn, "pachy_parts": pn, "mats": len(MATS)}
