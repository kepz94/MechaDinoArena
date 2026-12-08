# Dilo kit v1.0 - first look: the Dilo with every in-game part (now) from a few cameras, 50% res.
import bpy, sys, faulthandler, traceback
from mathutils import Vector
D = r"C:\Users\Kepu_\Videos\MDA_DiloKit" + "\\"
_fh = open(D + "dfault_look0.txt", "w"); faulthandler.enable(_fh)
_G = globals()
try:
    for s in ("d0_scene.py", "d_now.py"):
        exec(open(D + s).read(), _G)
    scn = bpy.context.scene
    cam = mk_cam("CamLook", 30); scn.camera = cam
    scn.render.resolution_x, scn.render.resolution_y = 1920, 1080
    scn.render.resolution_percentage = 50; scn.eevee.taa_render_samples = 12
    V = {"front": ((22, 26, 14), (0, 1, 8.5), 30), "side": ((34, -2, 10), (0, -3, 8), 30), "rear": ((-20, -30, 16), (0, -4, 8), 30),
         "head": ((9, 14, 16), (0, 5, 12.5), 30)}
    for nm, (loc, tgt, lens) in V.items():
        for grp in (None, "__none__"):
            now_show(grp)
            cam.data.lens = lens; cam.location = Vector(loc); t = Vector(tgt)
            cam.rotation_euler = (t - cam.location).to_track_quat('-Z', 'Y').to_euler()
            scn.render.filepath = D + f"dlook0_{'now' if grp is None else 'bare'}_{nm}.png"
            bpy.ops.render.render(write_still=True)
    ext = {}
    for o in d_col.objects:
        if o.type == 'MESH':
            for c in o.bound_box:
                p = o.matrix_world @ Vector(c)
                for i, a in enumerate("xyz"):
                    ext[a + "0"] = min(ext.get(a + "0", 1e9), p[i]); ext[a + "1"] = max(ext.get(a + "1", -1e9), p[i])
    open(D + "dlook0_done.txt", "w").write("ok ZZ=%.3f %s %s" % (ZZ, NOW_COUNTS, {k: round(v, 2) for k, v in ext.items()}))
except Exception:
    open(D + "dlook0_done.txt", "w").write("ERR " + traceback.format_exc())
