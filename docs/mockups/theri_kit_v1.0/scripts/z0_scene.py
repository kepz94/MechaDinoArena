# Therizino kit v1.0 - z0: shared scene (models + arena + helpers). The Therizino is the hero at the origin facing +Y,
# the Raptor (no mecha) stands in as the target dummy. 1 Blender unit = 1 stud (both are the in-game builds, Therizino x2).
import bpy, math
D = r"C:\Users\Kepu_\Videos\MDA_TheriKit" + "\\"
_G = globals()
for s in ("zk1_models.py", "s3_env.py", "h_common.py"):
    exec(open(D + s).read(), _G)
RZ = 6.62
z_root.location = (0.0, 0.0, ZZ); z_root.rotation_euler.z = 0.0
r_root.location = (0.0, 34.0, RZ); r_root.rotation_euler.z = math.radians(180)
bpy.context.view_layer.update()
ZSEG = RSEG + ["ForeL", "ForeR", "HandL", "HandR"]
def theri():
    return {n: O[f"THERI_{n}"] for n in ZSEG}, O["THERI_Root"]
Z0 = {"theri_parts": zn, "raptor_parts": rn, "ZZ": ZZ}
