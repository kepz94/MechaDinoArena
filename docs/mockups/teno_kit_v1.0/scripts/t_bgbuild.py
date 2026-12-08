# background build chain: blender -b --factory-startup --python t_bgbuild.py -- name1:f,f name2:f ...
# builds each scene (t_build.py with TEST_FRAMES), writes tbuild_log.txt lines "name ok" / "name ERR ..."
import sys, traceback, faulthandler
D = r"C:\Users\Kepu_\Videos\MDA_TenoKit" + "\\"
args = sys.argv[sys.argv.index("--") + 1:]
log = open(D + "tbuild_log.txt", "a")
_fh = open(D + "tfault_" + args[0].partition(":")[0] + ".txt", "w"); faulthandler.enable(_fh, all_threads=False)
for a in args:
    name, _, fr = a.partition(":")
    tf = [int(x) for x in fr.split(",") if x]
    G = {"__name__": "tk", "SCENE_NAME": name, "TEST_FRAMES": tf}
    try:
        exec(open(D + "t_build.py").read(), G); log.write(f"{name} ok\n")
    except Exception:
        log.write(f"{name} ERR {traceback.format_exc()[-1500:]}\n")
    log.flush()
log.write("CHAIN DONE\n"); log.close()
