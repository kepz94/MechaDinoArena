# Pachy kit v1.0 - the parts as they are in the game now (Studio export pachy_now.csv, 1x, HumanoidRootPart space)
# built on the Blender Pachy (2x) on the matching segments. Sets NOW = {group: [objects]}.
import bpy, bmesh, math, csv
from mathutils import Matrix, Vector, Quaternion
SEGMAP = {"Mecha_HookArm": "ArmL", "Mecha_ServoDash": "Torso", "Mecha_DomeVisor": "Head", "Mecha_InkTank": "Torso",
          "Mecha_TetherLauncher": "Tail1", "Mecha_BloodVials": "Neck"}
def legseg(name):
    s = name[-1]
    return ("Foot" if name.startswith("Vent") else "Shin") + s
NOWCOL = bpy.data.collections.new("NOW"); scn.collection.children.link(NOWCOL)
_mats = {}
def now_mat(h, mat, tr):
    k = (h, mat, tr)
    if k in _mats: return _mats[k]
    if mat == "Neon": m = kmat(f"NOW_Neon_{h}", h, 0.0, 0.4, 3.0)
    elif mat == "ForceField": m = kmat(f"NOW_FF_{h}", h, 0.0, 0.2, 2.0, alpha=0.3)
    elif mat == "Glass": m = kmat(f"NOW_Glass_{h}", h, 0.0, 0.05, 0.0, alpha=max(0.2, 1 - tr))
    elif mat in ("Metal", "DiamondPlate"): m = kmat(f"NOW_Metal_{h}", h, 0.8, 0.35)
    else: m = kmat(f"NOW_{mat}_{h}", h, 0.0, 0.5)
    _mats[k] = m; return m
NOW = {}
PAD_AT = Vector((11.0, 4.0, 0.0))
with open(D + "pachy_now.csv") as f:
    for r in csv.DictReader(f):
        g = r["group"]
        if g == "BODY": continue
        if float(r["transp"]) >= 0.99: continue
        sx, sy, sz = (2 * float(r[k]) for k in ("sx", "sy", "sz"))
        px, py, pz = (2 * float(r[k]) for k in ("px", "py", "pz"))
        R = cvq(float(r["qx"]), float(r["qy"]), float(r["qz"]), float(r["qw"]))
        me = bpy.data.meshes.new(r["name"]); bm = bmesh.new()
        if r["shape"] == "Cylinder":
            # Roblox cylinder: axis = part X (length sx), diameter sy; part X maps to Blender X
            bmesh.ops.create_cone(bm, cap_ends=True, segments=28, radius1=sy / 2, radius2=sy / 2, depth=sx)
            bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=Matrix.Rotation(math.radians(90), 3, 'Y'))
        else:
            bmesh.ops.create_cube(bm, size=1.0)
            for v in bm.verts: v.co.x *= sx; v.co.y *= sz; v.co.z *= sy
        bm.to_mesh(me); bm.free()
        ob = bpy.data.objects.new("NOW_" + g[6:] + "_" + r["name"], me); NOWCOL.objects.link(ob)
        ob.data.materials.append(now_mat(r["color"], r["material"], float(r["transp"])))
        Mx = R.to_4x4()
        if g == "Mecha_MedPad":
            # pad export is in its own pivot space (disc axis = X); lay it on the ground beside the pachy
            Mx.translation = cvp(px, py, pz)
            ob.matrix_world = Matrix.Translation(PAD_AT + Vector((0, 0, 0.2))) @ Matrix.Rotation(math.radians(90), 4, 'Y') @ Mx
        else:
            Mx.translation = cvp(px, py, pz)
            ob.matrix_world = p_root.matrix_world @ Mx
            seg = SEGMAP.get(g) or legseg(r["name"])
            par = O["PACHY_" + seg]
            bpy.context.view_layer.update()
            ob.parent = par; ob.matrix_parent_inverse = par.matrix_world.inverted()
        NOW.setdefault(g, []).append(ob)
# pad dashed ring (radius 5 x2, 24 dashes) like the Lab card
mring = now_mat("46e08a", "Neon", 0)
for i in range(24):
    a = (i + 0.5) / 24 * 2 * math.pi
    me = bpy.data.meshes.new(f"Edge{i}"); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts: v.co.x *= 1.44; v.co.y *= 1.0; v.co.z *= 0.32
    bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(f"NOW_MedPad_Edge{i}", me); NOWCOL.objects.link(ob); ob.data.materials.append(mring)
    ob.location = PAD_AT + Vector((math.cos(a) * 10, math.sin(a) * 10, 0.16)); ob.rotation_euler.z = a + math.pi / 2
    NOW.setdefault("Mecha_MedPad", []).append(ob)
hide_right_forearm(True)
NOW_COUNTS = {k: len(v) for k, v in NOW.items()}
