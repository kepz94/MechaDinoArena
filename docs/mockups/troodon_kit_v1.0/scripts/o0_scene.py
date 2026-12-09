# Troodon kit v1.0 - o0: shared scene (models + arena + helpers). The Troodon is the hero at the origin facing +Y,
# the Raptor (no mecha) stands in as the target dummy. 1 Blender unit = 1 stud (both are the in-game builds, Troodon x2).
import bpy, math
D = r"C:\Users\Kepu_\Videos\MDA_TrooKit" + "\\"
_G = globals()
for s in ("ok1_models.py", "s3_env.py", "h_common.py"):
    exec(open(D + s).read(), _G)
RZ = 6.62
o_root.location = (0.0, 0.0, ZZ); o_root.rotation_euler.z = 0.0
r_root.location = (0.0, 30.0, RZ); r_root.rotation_euler.z = math.radians(180)
bpy.context.view_layer.update()
OSEG = list(RSEG)
def troo():
    return {n: O[f"TROO_{n}"] for n in OSEG}, O["TROO_Root"]
O0 = {"troo_parts": on_, "raptor_parts": rn, "ZZ": ZZ}
