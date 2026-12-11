# Dilo Parts Rework v1.0 (MDA-642) - export the picked new parts (Nova Carousel NA_, Bloom Vent DBA_, Venom Ramjets WA_) at their
# fitted places to JSON for DiloKitLooksV2 1.1 rows (same format as tools/dilo_kit/d_export.py). Fit (Kepu 2026-12-10 "Fit all
# three", plan docs/plans/DILO_PARTS_REWORK_v1.0.md): the Carousel moves 1.8 studs back on the Torso; the Bloom Vent rides Tail1
# (the old Tail Booster slot), moved (0, -3.45, -0.12) and scaled 0.85 about its centre; the Ramjets stay on the hips, trimmed to
# 5 fan blades / 6 iris petals (red-team 4).
# Usage (cloud bpy or Blender -b): python3 rw_export.py <kit folder with d0_scene.py ... rw_*_parts.py> <out.json>
import bpy, json, math, sys
from mathutils import Matrix, Vector
D = sys.argv[1].rstrip("/\\") + "/"
OUT = sys.argv[2]
bpy.ops.wm.read_factory_settings(use_empty=False)
G = globals()
for s in ("d0_scene.py", "d_dilo.py", "a_dcommon.py"):
    exec(open(D + s).read(), G)
G["KIT"] = build_all()
show_only()
G["WA_BLADES"], G["WA_PETALS"] = 5, 6
exec(open(D + "rw_nova_parts.py").read(), G); build_nova_A()
exec(open(D + "rw_blast_parts.py").read(), G); build_blast_A()
exec(open(D + "rw_wake_parts.py").read(), G); build_wa()
bpy.context.view_layer.update()
NOVA_SHIFT = Vector((0, -1.8, 0))
VENT_C = Vector((0.0, -0.35, 1.95)) + O["DILO_Root"].matrix_world.translation
VENT_M = Matrix.Translation(VENT_C + Vector((0, -3.45, -0.12))) @ Matrix.Scale(0.85, 4) @ Matrix.Translation(-VENT_C)
tail1 = O["DILO_Tail1"]
for ob in list(bpy.data.objects):
    if ob.name.startswith("NA_") and ob.parent and not ob.parent.name.startswith("NA_"):
        ob.matrix_world.translation += NOVA_SHIFT
for ob in list(bpy.data.objects):
    if ob.name.startswith("DBA_") and ob.parent and not ob.parent.name.startswith("DBA_"):
        mw = VENT_M @ ob.matrix_world.copy()
        ob.parent = tail1
        ob.matrix_parent_inverse = tail1.matrix_world.inverted()
        ob.matrix_world = mw
bpy.context.view_layer.update()
root = O["DILO_Root"]
RWI = root.matrix_world.inverted()
P = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))
PT = P.transposed()
PREFIX = ("NA_", "DBA_", "WA_")
def seg_of(ob):
    p = ob.parent
    while p and not (p.name.startswith("DILO_") and p.type == 'EMPTY'):
        p = p.parent
    return p.name[5:] if p and p.name != "DILO_Root" else "Torso"
def rig_parent(ob):
    p = ob.parent
    if p and p.type == 'EMPTY' and not p.name.startswith("DILO_"):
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
out, skipped = [], []
for ob in list(bpy.data.objects):
    if not ob.name.startswith(PREFIX): continue
    sc = ob.matrix_world.to_scale()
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
        elif nv in (12, 42, 162, 642): t = "S"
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
        rec.update({"t": "H", "pts": pts, "r": ob.data.bevel_depth * sc.x})
        mi = mat_info(ob)
        rec["mat"] = mi or {"m": "K_Rubber", "rgb": [29, 33, 41], "metal": 0, "emit": 0, "alpha": 1}
    else:
        skipped.append(ob.name + ":" + ob.type)
        continue
    out.append(rec)
json.dump(out, open(OUT, "w"))
from collections import Counter
print("EXPORT", len(out), dict(Counter(r["n"].split("_")[0] for r in out)), dict(Counter(r["t"] for r in out)), "skipped", skipped)
