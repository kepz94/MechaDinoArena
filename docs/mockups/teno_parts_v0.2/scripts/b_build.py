# builds one bruiser scene: blender -b --factory-startup --python b_build.py -- <name> [testframes]
import bpy, sys, faulthandler, traceback
D = r"C:\Users\Kepu_\Videos\MDA_TenoKit" + "\\"
args = sys.argv[sys.argv.index("--") + 1:]
name = args[0]; TF = [int(x) for x in (args[1].split(",") if len(args) > 1 and args[1] else [])]
_fh = open(D + f"bfault_{name}.txt", "w"); faulthandler.enable(_fh)
log = open(D + "bbuild_log.txt", "a")
try:
    _G = globals()
    for s in ("t0_scene.py", "d_teno.py", "a_tcommon.py", "b_common.py", f"b_{name}.py", "s5_opt.py"):
        exec(open(D + s).read(), _G)
    scn = bpy.context.scene
    bpy.context.scene.frame_set(1)
    bpy.ops.wm.save_as_mainfile(filepath=D + f"bkit_{name}.blend")
    if TF:
        scn.render.resolution_percentage = 40; scn.eevee.taa_render_samples = 10
        for f in TF:
            scn.frame_set(f); scn.render.filepath = D + f"bt_{name}_f{f:03d}.png"
            bpy.ops.render.render(write_still=True)
    log.write(f"{name} ok\n")
except Exception:
    log.write(f"{name} ERR {traceback.format_exc()[-1800:]}\n")
log.close()
