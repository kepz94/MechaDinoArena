# Therizino Kit v1.0 - export every new part piece (rest pose, as built by d_theri.py, already the in-game x2 Therizino) to JSON for the Roblox build: type, size,
# HumanoidRootPart-space CFrame (Roblox axes), segment, rig parent (pivot empties), material look. Same format as p_export.py.
# Background: blender -b --python z_export.py   (writes theri_kit_spec.json + zexport_done.txt)
import bpy, json, math, faulthandler
from mathutils import Matrix, Vector
D = r"C:\Users\Kepu_\Videos\MDA_TheriKit" + "\\"
_fh = open(D + "zfault_export.txt", "w"); faulthandler.enable(_fh)
G = globals()
for s in ("z0_scene.py", "d_theri.py"):
    exec(open(D + s).read(), G)
G["KIT"] = build_all()
bpy.context.view_layer.update()
root = O["THERI_Root"]
RWI = root.matrix_world.inverted()
P = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))
PT = P.transposed()
PREFIX = ("ZH_", "ZF_", "ZV_", "ZG_", "ZD_", "ZC_", "ZS_")
def seg_of(ob):
    p = ob.parent
    while p and not (p.name.startswith("THERI_") and p.type == 'EMPTY'):
        p = p.parent
    return p.name[6:] if p and p.name != "THERI_Root" else "Torso"
def rig_parent(ob):
    p = ob.parent
    if p and p.type == 'EMPTY' and not p.name.startswith("THERI_"):
        return p.name
    return None
def mat_info(ob):
    if not ob.data or not hasattr(ob.data, "materials") or not ob.data.materials: return None
    m = ob.data.materials[0]
    try:
        b = m.node_tree.nodes["Principled BSDF"]
        c = b.inputs["Base Color"].default_value
        def lin2s(x): return 12.92 * x if x <= 0.0031308 else 1.055 * (x ** (1 / 2.4)) - 0.055
        return {"m": m.name, "rgb": [round(lin2s(c[0]) * 255), round(lin2s(c[1]) * 255), round(lin2s(c[2]) * 255)],
                "metal": round(b.inputs["Metallic"].default_value, 2), "emit": round(b.inputs["Emission Strength"].default_value, 2),
                "alpha": round(b.inputs["Alpha"].default_value, 2)}
    except Exception:
        return {"m": m.name}
def mtx_rbx(Mw):
    Mm = RWI @ Mw
    t = Mm.translation
    R = Mm.to_3x3().normalized()
    Rr = PT @ R @ P
    return [round(t.x, 3), round(t.z, 3), round(-t.y, 3)] + [round(v, 4) for row in Rr for v in row]
out, scaled = [], []
for ob in list(bpy.data.objects):
    if not ob.name.startswith(PREFIX): continue
    sc = ob.matrix_world.to_scale()
    if max(abs(sc.x - 1), abs(sc.y - 1), abs(sc.z - 1)) > 1e-3 and ob.type != 'EMPTY': scaled.append(ob.name)
    rec = {"n": ob.name, "seg": seg_of(ob), "rig": rig_parent(ob), "cf": mtx_rbx(ob.matrix_world)}
    if ob.type == 'EMPTY':
        rec["t"] = "E"
    elif ob.type == 'MESH':
        vs = [Vector((v.co.x * sc.x, v.co.y * sc.y, v.co.z * sc.z)) for v in ob.data.vertices]
        mn = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
        mx = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
        d = mx - mn
        nv = len(vs)
        if nv == 8: t = "B"
        elif nv in (12, 42, 162, 642): t = "S"   # icospheres (subdivisions 1..4)
        elif nv >= 200: t = "T"
        else: t = "C"
        rec.update({"t": t, "sz": [round(d.x, 3), round(d.z, 3), round(d.y, 3)], "bl": [round(d.x, 3), round(d.y, 3), round(d.z, 3)], "nv": nv})
        if t == "C":
            ex = [d.x, d.y, d.z]
            pairs = [(abs(ex[1] - ex[2]), 0), (abs(ex[0] - ex[2]), 1), (abs(ex[0] - ex[1]), 2)]
            rec["ax"] = min(pairs)[1]
            a = rec["ax"]
            lo = [v for v in vs if abs(v[a] - mn[a]) < 1e-4]; hi = [v for v in vs if abs(v[a] - mx[a]) < 1e-4]
            def rad_of(pts):
                o = [i for i in range(3) if i != a]
                return max(math.hypot(p[o[0]], p[o[1]]) for p in pts) if pts else 0
            rec["r0"] = round(rad_of(lo), 3); rec["r1"] = round(rad_of(hi), 3)
        if t == "T":
            rec["R"] = round(max(d.x, d.y, d.z) / 2, 3)
        mi = mat_info(ob)
        if mi: rec["mat"] = mi
    elif ob.type == 'CURVE':
        sp = ob.data.splines[0]
        W = RWI @ ob.matrix_world
        pts = []
        src = [p.co for p in sp.points] if len(sp.points) else [b.co for b in sp.bezier_points]
        for co in src:
            w = W @ Vector((co[0], co[1], co[2]))
            pts.append([round(w.x, 3), round(w.z, 3), round(-w.y, 3)])
        rec.update({"t": "H", "pts": pts, "r": ob.data.bevel_depth})
        mi = mat_info(ob)
        rec["mat"] = mi or {"m": "K_Rubber", "rgb": [29, 33, 41], "metal": 0, "emit": 0, "alpha": 1}
    else:
        continue
    out.append(rec)
json.dump(out, open(D + "theri_kit_spec.json", "w"))
open(D + "zexport_done.txt", "w").write("n %d scaled %s" % (len(out), ",".join(scaled)))
