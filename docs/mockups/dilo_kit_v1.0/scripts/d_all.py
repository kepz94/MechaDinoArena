# rebuild the given scenes, then render every scene in order (z_render.py chain from "kit"):
# blender -b --python d_all.py -- name name ...
import sys, subprocess, bpy
D = r"C:\Users\Kepu_\Videos\MDA_DiloKit" + "\\"
names = sys.argv[sys.argv.index("--") + 1:]
if names:
    subprocess.run([bpy.app.binary_path, "-b", "--python", D + "d_seq.py", "--"] + [n + ":" for n in names])
with open(D + "drender_log_kit.txt", "w") as log:
    subprocess.run([bpy.app.binary_path, "-b", D + "dkit_kit.blend", "--python", D + "d_render.py", "--", "kit"], stdout=log, stderr=subprocess.STDOUT)
