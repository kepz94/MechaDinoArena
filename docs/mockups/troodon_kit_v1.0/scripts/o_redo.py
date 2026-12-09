# rebuild + re-render single scenes: blender -b --python o_redo.py -- name:testframes ...
import sys, subprocess, bpy
D = r"C:\Users\Kepu_\Videos\MDA_TrooKit" + "\\"
for a in sys.argv[sys.argv.index("--") + 1:]:
    name = a.partition(":")[0]
    subprocess.run([bpy.app.binary_path, "-b", "--python", D + "o_seq.py", "--", a])
    with open(D + f"orender_log_{name}.txt", "w") as log:
        subprocess.run([bpy.app.binary_path, "-b", D + f"okit_{name}.blend", "--python", D + "o_render1.py", "--", name], stdout=log, stderr=subprocess.STDOUT)
open(D + "oredo_done.txt", "w").write("done")
