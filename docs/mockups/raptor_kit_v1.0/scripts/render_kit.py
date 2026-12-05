import bpy, sys
name = sys.argv[sys.argv.index("--") + 1]
scn = bpy.context.scene
D = r"C:\Users\Kepu_\Videos\MDA_MicroMissiles" + "\\"
scn.render.resolution_x, scn.render.resolution_y, scn.render.resolution_percentage = 1920, 1080, 100
scn.eevee.taa_render_samples = 32
ims = scn.render.image_settings
try:
    ims.media_type = 'VIDEO'
except Exception:
    pass
ims.file_format = 'FFMPEG'
ff = scn.render.ffmpeg
ff.format = 'MPEG4'; ff.codec = 'H264'; ff.constant_rate_factor = 'HIGH'; ff.ffmpeg_preset = 'GOOD'; ff.audio_codec = 'NONE'
scn.render.filepath = D + f"Kit_{name}_v1.0_"
bpy.ops.render.render(animation=True)
open(D + f"done_{name}.txt", "w").write("done")
# chain: start the next scene's render, if any
import subprocess
ORDER = ["blade", "thrusters", "cannon", "adrenaline", "shield", "cloak", "mine"]
if name in ORDER and ORDER.index(name) + 1 < len(ORDER):
    nxt = ORDER[ORDER.index(name) + 1]
    log = open(D + f"render_log_{nxt}.txt", "w")
    subprocess.Popen([bpy.app.binary_path, "-b", D + f"kit_{nxt}.blend", "--python", D + "render_kit.py", "--", nxt],
                     stdout=log, stderr=subprocess.STDOUT, creationflags=0x00000008)
else:
    open(D + "done_all.txt", "w").write("all")
