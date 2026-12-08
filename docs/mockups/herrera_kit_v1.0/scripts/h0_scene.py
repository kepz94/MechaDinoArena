# Herrera kit v1.0 - h0: shared scene (models + arena + helpers). The Herrera is the hero at the origin facing +Y,
# the Raptor (no mecha) stands in as the target dummy. 1 Blender unit = 1 stud (both models are the 2x in-game builds).
import bpy, math
D = r"C:\Users\Kepu_\Videos\MDA_HerreraKit" + "\\"
_G = globals()
for s in ("hk1_models.py", "s3_env.py", "h_common.py"):
    exec(open(D + s).read(), _G)
RZ = 6.62
h_root.location = (0.0, 0.0, HZ); h_root.rotation_euler.z = 0.0
r_root.location = (0.0, 30.0, RZ); r_root.rotation_euler.z = math.radians(180)
bpy.context.view_layer.update()
def herrera():
    return {n: O[f"HERRERA_{n}"] for n in RSEG}, O["HERRERA_Root"]
H0 = {"herrera_parts": hn, "raptor_parts": rn, "HZ": HZ}
