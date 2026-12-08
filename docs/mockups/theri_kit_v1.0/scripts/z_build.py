# builds one Therizino kit scene: set SCENE_NAME (and optionally TEST_FRAMES) before exec. Saves zkit_<name>.blend
import bpy
D = r"C:\Users\Kepu_\Videos\MDA_TheriKit" + "\\"
name = SCENE_NAME
_GG = globals()
for s in ("z0_scene.py", "d_theri.py", "a_zcommon.py", f"a_{name}.py", "s5_opt.py"):
    exec(open(D + s).read(), _GG)
bpy.context.scene.frame_set(1)
bpy.ops.wm.save_as_mainfile(filepath=D + f"zkit_{name}.blend")
scn = bpy.context.scene
TF = _GG.get("TEST_FRAMES") or []
if TF:
    scn.render.resolution_percentage = 40; scn.eevee.taa_render_samples = 12
    for f in TF:
        scn.frame_set(f); scn.render.filepath = D + f"zt_{name}_f{f:03d}.png"
        bpy.ops.render.render(write_still=True)
    scn.render.resolution_percentage = 100; scn.eevee.taa_render_samples = 32
    scn.frame_set(1)
    bpy.ops.wm.save_mainfile()
BUILD = {"scene": name, "frames": (scn.frame_start, scn.frame_end)}
