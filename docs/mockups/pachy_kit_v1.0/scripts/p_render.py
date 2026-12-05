# background render chain for the Pachy kit scenes: blender -b pkit_<name>.blend --python p_render.py -- <name>
import bpy, sys, subprocess
name = sys.argv[sys.argv.index("--") + 1]
scn = bpy.context.scene
D = r"C:\Users\Kepu_\Videos\MDA_PachyKit" + "\\"
scn.render.resolution_x, scn.render.resolution_y, scn.render.resolution_percentage = 1920, 1080, 100
scn.eevee.taa_render_samples = 32
ims = scn.render.image_settings
try: ims.media_type = 'VIDEO'
except Exception: pass
ims.file_format = 'FFMPEG'
ff = scn.render.ffmpeg
ff.format = 'MPEG4'; ff.codec = 'H264'; ff.constant_rate_factor = 'HIGH'; ff.ffmpeg_preset = 'GOOD'; ff.audio_codec = 'NONE'
scn.render.filepath = D + f"Pachy_{name}_v1.0_"
bpy.ops.render.render(animation=True)
open(D + f"pdone_{name}.txt", "w").write("done")
ORDER = ["kit", "hook", "legs", "servo", "visor", "ink", "tether", "blood", "med"]
if name in ORDER and ORDER.index(name) + 1 < len(ORDER):
    nxt = ORDER[ORDER.index(name) + 1]
    log = open(D + f"prender_log_{nxt}.txt", "w")
    subprocess.Popen([bpy.app.binary_path, "-b", D + f"pkit_{nxt}.blend", "--python", D + "p_render.py", "--", nxt],
                     stdout=log, stderr=subprocess.STDOUT, creationflags=0x00000008)
else:
    open(D + "pdone_all.txt", "w").write("all")
