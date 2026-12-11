# background build: blender -b --factory-startup --python t_bgbuild.py -- name:f,f   (one scene per process)
import sys, traceback, faulthandler
D = r"C:\Users\Kepu_\Videos\MDA_TrooKit" + "\\"
a = sys.argv[sys.argv.index("--") + 1]
name, _, fr = a.partition(":")
log = open(D + "tbuild_log.txt", "a")
_fh = open(D + "tfault_" + name + ".txt", "w"); faulthandler.enable(_fh, all_threads=False)
G = {"__name__": "tk", "SCENE_NAME": name, "TEST_FRAMES": [int(x) for x in fr.split(",") if x]}
try:
    exec(open(D + "t_build.py").read(), G); log.write(f"{name} ok\n")
except Exception:
    log.write(f"{name} ERR {traceback.format_exc()[-2500:]}\n")
log.write(f"{name} DONE\n"); log.close()
