# now / new close-ups per part with the same cameras. Set MODE = "now" or "new" before exec.
import bpy
from mathutils import Vector
D = r"C:\Users\Kepu_\Videos\MDA_PachyKit" + "\\"
G = globals()
exec(open(D + "p0_scene.py").read(), G)
if MODE == "now":
    exec(open(D + "p_now.py").read(), G)
else:
    exec(open(D + "d_pachy.py").read(), G)
    KIT = build_all()
r_root.location = (-24.0, 44.0, 6.62)
CAMS = {
    "hook": ((10.5, 12.5, 9.5), (1.7, 5.6, 7.6), 40),
    "legs": ((9.5, 7.0, 4.5), (1.6, -0.3, 2.6), 35),
    "servo": ((9.5, -10.5, 12.5), (2.7, -1.4, 9.4), 38),
    "visor": ((7.0, 15.5, 16.8), (0.3, 9.2, 15.0), 42),
    "ink": ((-8.0, 2.0, 16.6), (-1.6, 4.8, 13.3), 40),
    "tether": ((-7.0, -12.5, 14.0), (0, -3.6, 10.6), 38),
    "blood": ((-9.0, 10.0, 15.0), (-2.4, 6.3, 12.8), 40),
    "med": ((-9.0, -7.5, 17.5), (0, 0.6, 11.8), 38) if MODE == "new" else ((19, -9, 9), (11, 4, 0.5), 35),
    "full": ((26, 28, 17), (0, 2, 8.5), 35),
}
scn = bpy.context.scene
cam = mk_cam("CamStill", 40); scn.camera = cam
scn.render.resolution_x, scn.render.resolution_y, scn.render.resolution_percentage = 1920, 1080, 100
scn.eevee.taa_render_samples = 32
for k, (loc, tgt, lens) in CAMS.items():
    cam.data.lens = lens; cam.location = Vector(loc)
    cam.rotation_euler = (Vector(tgt) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
    scn.render.filepath = D + f"still_{MODE}_{k}.png"
    bpy.ops.render.render(write_still=True)
STILLS = list(CAMS)
