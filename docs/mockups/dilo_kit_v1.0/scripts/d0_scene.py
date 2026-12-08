# Dilo kit v1.0 - d0: shared scene (models + arena + helpers). The Dilo is the hero at the origin facing +Y,
# the Raptor (no mecha) stands in as the target dummy. 1 Blender unit = 1 stud (both are the in-game builds, Dilo x2).
import bpy, math
D = r"C:\Users\Kepu_\Videos\MDA_DiloKit" + "\\"
_G = globals()
for s in ("dk1_models.py", "s3_env.py", "h_common.py"):
    exec(open(D + s).read(), _G)
RZ = 6.62
d_root.location = (0.0, 0.0, ZZ); d_root.rotation_euler.z = 0.0
r_root.location = (0.0, 30.0, RZ); r_root.rotation_euler.z = math.radians(180)
bpy.context.view_layer.update()
DSEG = list(RSEG)
def dilo():
    return {n: O[f"DILO_{n}"] for n in DSEG}, O["DILO_Root"]
# in game the hood is folded at rest (DiloPose pops the frill); the kit scenes show it open, so the folds hide
for _o in list(d_col.objects):
    if _o.name.startswith("DILO_Neck_fold"):
        _o.hide_render = True; _o.hide_viewport = True
D0 = {"dilo_parts": dn, "raptor_parts": rn, "ZZ": ZZ}
