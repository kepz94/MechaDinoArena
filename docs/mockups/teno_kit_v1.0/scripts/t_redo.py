# rebuild + re-render single scenes: blender -b --python h_redo.py -- name:testframes ...
import sys, subprocess, bpy
D = r"C:\Users\Kepu_\Videos\MDA_TenoKit" + "\\"
for a in sys.argv[sys.argv.index("--") + 1:]:
    name = a.partition(":")[0]
    subprocess.run([bpy.app.binary_path, "-b", "--python", D + "t_seq.py", "--", a])
    with open(D + f"trender_log_{name}.txt", "w") as log:
        subprocess.run([bpy.app.binary_path, "-b", D + f"tkit_{name}.blend", "--python", D + "t_render1.py", "--", name], stdout=log, stderr=subprocess.STDOUT)
open(D + "tredo_done.txt", "w").write("done")
