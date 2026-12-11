# MDA-648 tag check: blender -b dkit_<name>.blend --python d_rw_tagcheck.py -- <name>
# per frame, for every visible text tag / number (objects with a FONT child), project the text + backing plate corners
# through the scene camera: out-of-frame margin and occlusion (ray from the camera hits a non-tag mesh first).
import bpy, sys, json
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
name = sys.argv[sys.argv.index("--") + 1]
D = r"C:\Users\Kepu_\Videos\MDA_DiloKit" + "\\"
scn = bpy.context.scene
tags = [o for o in scn.objects if o.type == 'EMPTY' and any(c.type == 'FONT' for c in o.children)]
def fam(o):
    s = {o}
    for c in o.children_recursive: s.add(c)
    return s
FAM = {t.name: fam(t) for t in tags}
res = {}
for f in range(scn.frame_start, scn.frame_end + 1):
    scn.frame_set(f)
    dg = bpy.context.evaluated_depsgraph_get()
    cam = scn.camera
    co = cam.matrix_world.translation
    for t in tags:
        if t.matrix_world.to_scale().length < 0.3: continue
        pts = []
        for c in t.children:
            for v in c.bound_box:
                pts.append(c.matrix_world @ Vector(v))
        xs = []; ys = []; occ = 0; tot = 0
        names = {o.name for o in FAM[t.name]}
        for p in pts:
            q = world_to_camera_view(scn, cam, p); xs.append(q.x); ys.append(q.y)
        # occlusion: sample the text object's bbox face (8 corners + centre)
        txt = [c for c in t.children if c.type == 'FONT'][0]
        bb = [txt.matrix_world @ Vector(v) for v in txt.bound_box]
        cen = sum(bb, Vector()) / 8
        samples = bb + [cen] + [cen.lerp(b, 0.5) for b in bb]
        hitby = set()
        for p in samples:
            dv = p - co; dist = dv.length
            ok, loc, nrm, idx, ob, mx = scn.ray_cast(dg, co, dv.normalized(), distance=dist - 0.05)
            tot += 1
            if ok and ob.name not in names and not ob.name.startswith(("DBA_", "DBB_", "DBC_", "DB_", "FX")):
                occ += 1; hitby.add(ob.name)
        bad = min(xs) < 0.0 or max(xs) > 1.0 or min(ys) < 0.0 or max(ys) > 1.0 or occ > 0
        r = res.setdefault(t.name, {"frames": 0, "bad": []})
        r["frames"] += 1
        if bad:
            r["bad"].append([f, round(min(xs), 3), round(max(xs), 3), round(min(ys), 3), round(max(ys), 3), occ, tot, sorted(hitby)[:4]])
open(D + f"tagcheck_{name}.json", "w").write(json.dumps({"camera_at_end": scn.camera.name, "tags": res}, indent=0))
