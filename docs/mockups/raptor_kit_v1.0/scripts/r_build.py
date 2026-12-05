# builds one kit scene: set ns["SCENE_NAME"] before exec. Saves kit_<name>.blend
import bpy
D = r"C:\Users\Kepu_\Videos\MDA_MicroMissiles" + "\\"
name = SCENE_NAME
_GG = globals()
for s in ("k1_models.py", "s3_env.py", "h_common.py", "d_parts.py", f"a_{name}.py", "s5_opt.py"):
    exec(open(D + s).read(), _GG)
bpy.context.scene.frame_set(1)
bpy.ops.wm.save_as_mainfile(filepath=D + f"kit_{name}.blend")
BUILD = {"scene": name, "frames": (bpy.context.scene.frame_start, bpy.context.scene.frame_end)}
