# Troodon Rework films v0.1 (MDA-651): builds one effects film scene. Set SCENE_NAME (rw_<id>) and optionally TEST_FRAMES
# before exec. Saves tkit_<name>.blend (the Troodon Kit v1.0 pipeline: o0_scene + o_troo + a_ocommon, then t_rw_common + b_<name>).
import bpy
D = r"C:\Users\Kepu_\Videos\MDA_TrooKit" + "\\"
name = SCENE_NAME
_GG = globals()
for s in ("o0_scene.py", "o_troo.py", "a_ocommon.py", "t_rw_common.py", f"b_{name}.py", "s5_opt.py"):
    exec(open(D + s).read(), _GG)
bpy.context.scene.frame_set(1)
bpy.ops.wm.save_as_mainfile(filepath=D + f"tkit_{name}.blend")
scn = bpy.context.scene
TF = _GG.get("TEST_FRAMES") or []
if TF:
    scn.render.resolution_percentage = 40; scn.eevee.taa_render_samples = 12
    for f in TF:
        scn.frame_set(f); scn.render.filepath = D + f"tt_{name}_f{f:03d}.png"
        bpy.ops.render.render(write_still=True)
    scn.render.resolution_percentage = 100; scn.eevee.taa_render_samples = 32
    scn.frame_set(1)
    bpy.ops.wm.save_mainfile()
BUILD = {"scene": name, "frames": (scn.frame_start, scn.frame_end)}
