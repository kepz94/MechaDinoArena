# background render chain for the Dilo kit scenes: blender -b dkit_<name>.blend --python d_render.py -- <name>
import bpy, sys, subprocess
name = sys.argv[sys.argv.index("--") + 1]
scn = bpy.context.scene
D = r"C:\Users\Kepu_\Videos\MDA_DiloKit" + "\\"
scn.render.resolution_x, scn.render.resolution_y, scn.render.resolution_percentage = 1920, 1080, 100
scn.eevee.taa_render_samples = 32
ims = scn.render.image_settings
try: ims.media_type = 'VIDEO'
except Exception: pass
ims.file_format = 'FFMPEG'
ff = scn.render.ffmpeg
ff.format = 'MPEG4'; ff.codec = 'H264'; ff.constant_rate_factor = 'HIGH'; ff.ffmpeg_preset = 'GOOD'; ff.audio_codec = 'NONE'
scn.render.filepath = D + f"Dilo_{name}_v1.0_"
bpy.ops.render.render(animation=True)
open(D + f"ddone_{name}.txt", "w").write("done")
ORDER = ["kit", "dgatling", "dmortar", "dhiss", "dspine", "dpump", "djets", "dover", "dscope"]
if name in ORDER and ORDER.index(name) + 1 < len(ORDER):
    nxt = ORDER[ORDER.index(name) + 1]
    log = open(D + f"drender_log_{nxt}.txt", "w")
    subprocess.Popen([bpy.app.binary_path, "-b", D + f"dkit_{nxt}.blend", "--python", D + "d_render.py", "--", nxt],
                     stdout=log, stderr=subprocess.STDOUT, creationflags=0x00000008)
else:
    open(D + "ddone_all.txt", "w").write("all")
