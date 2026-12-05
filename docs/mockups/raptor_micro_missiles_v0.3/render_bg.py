import bpy, sys
scn = bpy.context.scene
D = r"C:\Users\Kepu_\Videos\MDA_MicroMissiles\\"
scn.render.resolution_x, scn.render.resolution_y, scn.render.resolution_percentage = 1920, 1080, 100
scn.eevee.taa_render_samples = 32
ims = scn.render.image_settings
try:
    ims.media_type = 'VIDEO'
except Exception:
    pass
ims.file_format = 'FFMPEG'
ff = scn.render.ffmpeg
ff.format = 'MPEG4'
ff.codec = 'H264'
ff.constant_rate_factor = 'HIGH'
ff.ffmpeg_preset = 'GOOD'
ff.audio_codec = 'NONE'
scn.render.filepath = D + "MicroMissiles_v0.3_"
scn.frame_start, scn.frame_end = 1, 180
bpy.ops.render.render(animation=True)
open(D + "render_done.txt", "w").write("done")
