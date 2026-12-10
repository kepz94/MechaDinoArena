# one fresh background Blender per scene: blender -b --python b_seq.py -- name:f,f name2:f ...  (then renders if RENDER=1 arg)
import sys, subprocess, bpy
D = r"C:\Users\Kepu_\Videos\MDA_TenoKit" + "\\"
args = sys.argv[sys.argv.index("--") + 1:]
render = "RENDER" in args
for a in [x for x in args if x != "RENDER"]:
    name, _, fr = a.partition(":")
    with open(D + f"bbg_{name}.txt", "w") as out:
        subprocess.run([bpy.app.binary_path, "-b", "--factory-startup", "--python", D + "b_build.py", "--", name, fr], stdout=out, stderr=subprocess.STDOUT)
    if render:
        with open(D + f"brender_{name}.txt", "w") as out:
            subprocess.run([bpy.app.binary_path, "-b", D + f"bkit_{name}.blend", "--python", D + "b_render1.py", "--", name], stdout=out, stderr=subprocess.STDOUT)
with open(D + "bbuild_log.txt", "a") as log: log.write("SEQ DONE\n")
