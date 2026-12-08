# background build chain: blender -b --factory-startup --python h_bgbuild.py -- name1:f,f name2:f ...
# builds each scene (h_build.py with TEST_FRAMES), writes hbuild_log.txt lines "name ok" / "name ERR ..."
import sys, traceback, faulthandler
D = r"C:\Users\Kepu_\Videos\MDA_HerreraKit" + "\\"
args = sys.argv[sys.argv.index("--") + 1:]
log = open(D + "hbuild_log.txt", "a")
_fh = open(D + "hfault_" + args[0].partition(":")[0] + ".txt", "w"); faulthandler.enable(_fh, all_threads=False)
for a in args:
    name, _, fr = a.partition(":")
    tf = [int(x) for x in fr.split(",") if x]
    G = {"__name__": "hk", "SCENE_NAME": name, "TEST_FRAMES": tf}
    try:
        exec(open(D + "h_build.py").read(), G); log.write(f"{name} ok\n")
    except Exception:
        log.write(f"{name} ERR {traceback.format_exc()[-1500:]}\n")
    log.flush()
log.write("CHAIN DONE\n"); log.close()
