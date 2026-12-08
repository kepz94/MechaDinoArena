# sequential driver: blender -b --python h_seq.py -- name:f,f name2:f ...
# runs ONE fresh background Blender per scene (h_bgbuild.py with a single arg), so a crash in one scene
# cannot take down the rest and no scene inherits the previous scene's freed data.
import sys, subprocess, bpy
D = r"C:\Users\Kepu_\Videos\MDA_HerreraKit" + "\\"
args = sys.argv[sys.argv.index("--") + 1:]
for a in args:
    name = a.partition(":")[0]
    with open(D + f"hbg_stdout_{name}.txt", "w") as out:
        rc = subprocess.run([bpy.app.binary_path, "-b", "--python", D + "h_bgbuild.py", "--", a],
                            stdout=out, stderr=subprocess.STDOUT).returncode
    if rc != 0:
        with open(D + "hbuild_log.txt", "a") as log: log.write(f"{name} CRASH rc={rc}\n")
with open(D + "hbuild_log.txt", "a") as log: log.write("SEQ DONE\n")
