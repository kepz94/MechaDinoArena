# Therizino kit v1.0 - now/new stills for the mockup page. Background: blender -b --python t_stills.py
# For each part: the in-game look now (z_now, BuildPreview export) and the kit look (d_theri) from the SAME camera,
# framed on the union of both looks. Plus full views of all 7.
import bpy, math, sys, faulthandler
from mathutils import Vector
D = r"C:\Users\Kepu_\Videos\MDA_TheriKit" + "\\"
_fh = open(D + "zfault_stills.txt", "w"); faulthandler.enable(_fh)
_G = globals()
for s in ("z0_scene.py", "z_now.py", "d_theri.py", "a_zcommon.py"):
    exec(open(D + s).read(), _G)
scn = bpy.context.scene
KIT = build_all()
scn.frame_start = scn.frame_end = 1
KITOBS = [o for o in list(bpy.data.collections["THERI"].all_objects) if o.name[:3] in KIT_PREFIX.values()]
BASE_HIDE = {o.name: o.hide_render for o in KITOBS}
def kit_show(keys):
    for o in KITOBS:
        o.hide_render = o.hide_viewport = BASE_HIDE[o.name]
    if keys is None:
        for o in KITOBS: o.hide_render = o.hide_viewport = True
        return
    show_only(*keys)
def bbox(obs):
    pts = [o.matrix_world @ Vector(c) for o in obs if o.type == 'MESH' and not o.hide_render for c in o.bound_box]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    return lo, hi
VIEW = {  # direction from the part toward the camera (x+ = the Therizino's "L" side, y+ = forward), lens
    "zhook": ((0.8, 1.0, 0.35), 40), "zfeather": ((1.0, 0.5, 0.45), 40), "zharvest": ((1.0, 0.7, 0.2), 38),
    "zgrapple": ((1.0, 0.6, -0.15), 36), "zdeflect": ((1.0, 0.7, 0.55), 38), "zclock": ((1.0, 0.45, 0.1), 38),
    "zsnare": ((0.7, -0.8, 0.7), 40),
}
cam = mk_cam("CamStill", 40); scn.camera = cam
scn.render.resolution_x, scn.render.resolution_y = 1920, 1080
scn.render.resolution_percentage = 67; scn.eevee.taa_render_samples = 32
def aim(loc, tgt, lens):
    cam.data.lens = lens; cam.location = loc
    cam.rotation_euler = (tgt - loc).to_track_quat('-Z', 'Y').to_euler()
def shoot(tag):
    scn.render.filepath = D + f"zs_{tag}.png"; bpy.ops.render.render(write_still=True)
def hide_now():
    for obs_ in NOW.values():
        for o in obs_: o.hide_render = o.hide_viewport = True
done = []
for part, (dv, lens) in VIEW.items():
    g = "ZPart_" + part
    kit_show((part,)); now_show(g)
    obs = [o for o in KITOBS if o.name.startswith(KIT_PREFIX[part]) and o.matrix_world.translation.x > -0.3] + [o for o in NOW.get(g, []) if o.matrix_world.translation.x > -0.3]
    lo, hi = bbox(obs); c = (lo + hi) / 2; r = max((hi - lo).length / 2, 1.2)
    dist = r / math.tan(math.atan(18 / lens)) * 1.25 + 1.5
    aim(c + Vector(dv).normalized() * dist, c, lens)
    kit_show(None); now_show(g); shoot(f"now_{part}")
    hide_now(); kit_show((part,)); shoot(f"new_{part}")
    done.append(part)
for tag, (loc, tgt, lens) in {"full": ((40, 34, 26), (0, 2, 11.5), 28), "rear": ((-34, -44, 24), (0, -3, 11.5), 28)}.items():
    aim(Vector(loc), Vector(tgt), lens)
    kit_show(None); now_show(None); shoot(f"now_{tag}")
    hide_now(); kit_show(tuple(KIT_PREFIX)); shoot(f"new_{tag}")
open(D + "zstills_done.txt", "w").write("ok " + " ".join(done))
