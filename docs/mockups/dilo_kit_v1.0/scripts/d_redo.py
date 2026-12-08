# rebuild + re-render single scenes: blender -b --python d_redo.py -- name:testframes ...
import sys, subprocess, bpy
D = r"C:\Users\Kepu_\Videos\MDA_DiloKit" + "\\"
for a in sys.argv[sys.argv.index("--") + 1:]:
    name = a.partition(":")[0]
    subprocess.run([bpy.app.binary_path, "-b", "--python", D + "d_seq.py", "--", a])
    with open(D + f"drender_log_{name}.txt", "w") as log:
        subprocess.run([bpy.app.binary_path, "-b", D + f"dkit_{name}.blend", "--python", D + "d_render1.py", "--", name], stdout=log, stderr=subprocess.STDOUT)
open(D + "dredo_done.txt", "w").write("done")
