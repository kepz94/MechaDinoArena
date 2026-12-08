# rebuild the given scenes, then render every scene in order (z_render.py chain from "kit"):
# blender -b --python t_all.py -- name name ...
import sys, subprocess, bpy
D = r"C:\Users\Kepu_\Videos\MDA_TheriKit" + "\\"
names = sys.argv[sys.argv.index("--") + 1:]
if names:
    subprocess.run([bpy.app.binary_path, "-b", "--python", D + "z_seq.py", "--"] + [n + ":" for n in names])
with open(D + "zrender_log_kit.txt", "w") as log:
    subprocess.run([bpy.app.binary_path, "-b", D + "zkit_kit.blend", "--python", D + "z_render.py", "--", "kit"], stdout=log, stderr=subprocess.STDOUT)
