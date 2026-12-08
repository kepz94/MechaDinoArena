# rebuild + re-render single scenes: blender -b --python h_redo.py -- name:testframes ...
import sys, subprocess, bpy
D = r"C:\Users\Kepu_\Videos\MDA_HerreraKit" + "\\"
for a in sys.argv[sys.argv.index("--") + 1:]:
    name = a.partition(":")[0]
    subprocess.run([bpy.app.binary_path, "-b", "--python", D + "h_seq.py", "--", a])
    with open(D + f"hrender_log_{name}.txt", "w") as log:
        subprocess.run([bpy.app.binary_path, "-b", D + f"hkit_{name}.blend", "--python", D + "h_render1.py", "--", name], stdout=log, stderr=subprocess.STDOUT)
open(D + "hredo_done.txt", "w").write("done")
