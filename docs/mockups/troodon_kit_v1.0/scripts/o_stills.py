# Troodon kit v1.0 - now/new stills for the mockup page. Background: blender -b --python o_stills.py
# For each part: the in-game look now (o_now, BuildPreview export) and the kit look (o_troo) from the SAME camera,
# framed on the union of both looks. Plus full views of all 10.
import bpy, math, sys, faulthandler
from mathutils import Vector
D = r"C:\Users\Kepu_\Videos\MDA_TrooKit" + "\\"
_fh = open(D + "ofault_stills.txt", "w"); faulthandler.enable(_fh)
_G = globals()
for s in ("o0_scene.py", "o_now.py", "o_troo.py", "a_ocommon.py"):
    exec(open(D + s).read(), _G)
scn = bpy.context.scene
KIT = build_all()
scn.frame_start = scn.frame_end = 1
KITOBS = [o for o in list(bpy.data.collections["TROO"].all_objects) if o.name[:3] in KIT_PREFIX.values()]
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
VIEW = {  # direction from the part toward the camera (x+ = the Troodon's "L" side, y+ = forward), lens
    "omender": ((0.8, 0.6, 0.8), 40), "olantern": ((1.0, -0.4, 0.2), 40), "osapwall": ((1.0, 0.6, 0.5), 40),
    "oshed": ((1.0, 0.3, 0.4), 40), "oportal": ((0.8, -0.6, 0.5), 40), "obloom": ((0.8, -0.6, 0.6), 40),
    "oburst": ((0.7, 1.0, -0.3), 40), "odome": ((-1.0, -0.4, 0.3), 40), "osleep": ((1.0, 0.8, 0.5), 40),
    "osentry": ((0.6, -0.9, 0.7), 40),
}
BOTH = ("omender", "oshed", "oportal", "obloom", "oburst", "osentry")
cam = mk_cam("CamStill", 40); scn.camera = cam
scn.render.resolution_x, scn.render.resolution_y = 1920, 1080
scn.render.resolution_percentage = 67; scn.eevee.taa_render_samples = 32
def aim(loc, tgt, lens):
    cam.data.lens = lens; cam.location = loc
    cam.rotation_euler = (tgt - loc).to_track_quat('-Z', 'Y').to_euler()
def shoot(tag):
    scn.render.filepath = D + f"os_{tag}.png"; bpy.ops.render.render(write_still=True)
def hide_now():
    for obs_ in NOW.values():
        for o in obs_: o.hide_render = o.hide_viewport = True
done = []
for part, (dv, lens) in VIEW.items():
    g = "OPart_" + part
    kit_show((part,)); now_show(g)
    xmin = -99 if part in BOTH else (0.3 if part != "odome" else -99)
    obs = [o for o in KITOBS if o.name.startswith(KIT_PREFIX[part]) and o.matrix_world.translation.x > xmin] + [o for o in NOW.get(g, []) if o.matrix_world.translation.x > xmin]
    lo, hi = bbox(obs); c = (lo + hi) / 2; r = max((hi - lo).length / 2, 1.2)
    dist = r / math.tan(math.atan(18 / lens)) * 1.25 + 1.5
    aim(c + Vector(dv).normalized() * dist, c, lens)
    kit_show(None); now_show(g); shoot(f"now_{part}")
    hide_now(); kit_show((part,)); shoot(f"new_{part}")
    done.append(part)
for tag, (loc, tgt, lens) in {"full": ((18, 20, 11.5), (0, 0.5, 7.6), 30), "rear": ((-16, -22, 13), (0, -2.5, 7.6), 30)}.items():
    aim(Vector(loc), Vector(tgt), lens)
    kit_show(None); now_show(None); shoot(f"now_{tag}")
    hide_now(); kit_show(tuple(KIT_PREFIX)); shoot(f"new_{tag}")
open(D + "ostills_done.txt", "w").write("ok " + " ".join(done))
