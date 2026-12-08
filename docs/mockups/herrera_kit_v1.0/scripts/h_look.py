# Herrera kit v1.0 - quick look renders (low res) of the scene from a few cameras. Set LOOK = [(name, loc, tgt, lens)], OUT prefix.
import bpy
from mathutils import Vector
scn = bpy.context.scene
cam = O.get("CamLook") or mk_cam("CamLook", 40); scn.camera = cam
scn.render.resolution_x, scn.render.resolution_y = 1920, 1080
scn.render.resolution_percentage = RES_PCT if "RES_PCT" in globals() else 50
scn.eevee.taa_render_samples = 16
for nm, loc, tgt, lens in LOOK:
    cam.data.lens = lens; cam.location = Vector(loc)
    cam.rotation_euler = (Vector(tgt) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
    if "NOWGROUP" in globals() and NOWGROUP is not None: now_show(NOWGROUP.get(nm))
    scn.render.filepath = D + f"{OUT}_{nm}.png"
    bpy.ops.render.render(write_still=True)
