# Herrera kit v1.0 - the 10 parts as they are in the game now (Studio export herrera_export.csv, rows "N": BuildPreview_<id>
# on a 2x Herrera mannequin, HumanoidRootPart space) built on the Blender Herrera on their anchor segments.
# Rows "H" = body parts a look hides (the 7 back quills for Back Plating). Sets NOW = {group: [objects]}.
import bpy, bmesh, math, csv
from mathutils import Matrix, Vector, Quaternion
NOWCOL = bpy.data.collections.new("NOW"); scn.collection.children.link(NOWCOL)
_mats = {}
def now_mat(h, mat, tr):
    k = (h, mat, tr)
    if k in _mats: return _mats[k]
    if mat == "Neon": m = kmat(f"NOW_Neon_{h}", h, 0.0, 0.4, 3.0)
    elif mat == "ForceField": m = kmat(f"NOW_FF_{h}", h, 0.0, 0.2, 2.0, alpha=0.3)
    elif mat == "Glass": m = kmat(f"NOW_Glass_{h}_{tr}", h, 0.0, 0.05, 0.0, alpha=max(0.2, 1 - tr))
    elif mat in ("Metal", "DiamondPlate"): m = kmat(f"NOW_Metal_{h}", h, 0.8, 0.35)
    elif tr > 0.01: m = kmat(f"NOW_{mat}_{h}_{tr}", h, 0.0, 0.5, 0.0, alpha=max(0.15, 1 - tr))
    else: m = kmat(f"NOW_{mat}_{h}", h, 0.0, 0.5)
    _mats[k] = m; return m
NOW, NOW_HIDES = {}, {}
for line in open(D + "herrera_export.csv").read().splitlines():
    c = line.split(",")
    if c[0] == "H":
        NOW_HIDES.setdefault(c[1], []).append(c[3]); continue
    if c[0] != "N": continue
    g, seg, name, sh = c[1], c[2], c[3], c[4]
    sx, sy, sz, px, py, pz, qx, qy, qz, qw = map(float, c[5:15])
    col, matn, tr = c[15], c[16], float(c[17])
    if tr >= 0.99: continue
    me = bpy.data.meshes.new(name); bm = bmesh.new()
    if sh == "C":
        bmesh.ops.create_cone(bm, cap_ends=True, segments=24, radius1=sy / 2, radius2=sy / 2, depth=sx)
        bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=Matrix.Rotation(math.radians(90), 3, 'Y'))
    elif sh == "S":
        bmesh.ops.create_icosphere(bm, subdivisions=2, radius=0.5)
        for v in bm.verts: v.co.x *= sx; v.co.y *= sz; v.co.z *= sy
    elif sh == "W":
        # Roblox wedge: slope from top-back (+Y,+Z? ) - the ramp rises toward -Z (front low, back high): verts in part space
        hx, hy, hz = sx / 2, sy / 2, sz / 2
        pts = [(-hx, -hy, -hz), (hx, -hy, -hz), (hx, -hy, hz), (-hx, -hy, hz), (-hx, hy, hz), (hx, hy, hz)]
        vs = [bm.verts.new((x, -z, y)) for (x, y, z) in pts]
        for f in ((0, 1, 2, 3), (3, 2, 5, 4), (0, 3, 4), (1, 5, 2), (0, 4, 5, 1)):
            bm.faces.new([vs[i] for i in f])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    else:
        bmesh.ops.create_cube(bm, size=1.0)
        for v in bm.verts: v.co.x *= sx; v.co.y *= sz; v.co.z *= sy
    bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new("NOW_" + g[6:] + "_" + name, me); NOWCOL.objects.link(ob)
    ob.data.materials.append(now_mat(col, matn, tr))
    Mx = cvq(qx, qy, qz, qw).to_4x4(); Mx.translation = cvp(px, py, pz)
    ob.matrix_world = h_root.matrix_world @ Mx
    par = O.get("HERRERA_" + seg) or O["HERRERA_Torso"]
    bpy.context.view_layer.update()
    ob.parent = par; ob.matrix_parent_inverse = par.matrix_world.inverted()
    NOW.setdefault(g, []).append(ob)
def now_show(group=None):
    """show only one part's now-look (None = all) and hide what it hides"""
    hid = set(NOW_HIDES.get(group, [])) if group else set().union(*NOW_HIDES.values()) if NOW_HIDES else set()
    for g, obs in NOW.items():
        for ob in obs:
            on = group is None or g == group
            ob.hide_render = not on; ob.hide_viewport = not on
    for n in ("quill1", "quill2", "quill3", "quill4", "quill5", "quill6", "quill7"):
        ob = O.get("HERRERA_Torso_" + n)
        if ob: ob.hide_render = ("Torso_" + n) in hid; ob.hide_viewport = ob.hide_render
NOW_COUNTS = {k: len(v) for k, v in NOW.items()}
