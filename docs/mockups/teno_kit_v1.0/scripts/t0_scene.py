# Teno kit v1.0 - t0: shared scene (models + arena + helpers). The Teno is the hero at the origin facing +Y,
# the Raptor (no mecha) stands in as the target dummy. 1 Blender unit = 1 stud (both are the in-game builds).
import bpy, math
D = r"C:\Users\Kepu_\Videos\MDA_TenoKit" + "\\"
_G = globals()
for s in ("tk1_models.py", "s3_env.py", "h_common.py"):
    exec(open(D + s).read(), _G)
RZ = 6.62
t_root.location = (0.0, 0.0, TZ); t_root.rotation_euler.z = 0.0
r_root.location = (0.0, 30.0, RZ); r_root.rotation_euler.z = math.radians(180)
bpy.context.view_layer.update()
def teno():
    return {n: O[f"TENO_{n}"] for n in RSEG}, O["TENO_Root"]
T0 = {"teno_parts": tn, "raptor_parts": rn, "TZ": TZ}
