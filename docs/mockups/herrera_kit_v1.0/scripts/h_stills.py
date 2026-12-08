# Herrera kit v1.0 - now/new stills for the mockup page. Background: blender -b --python h_stills.py
# For each part: the in-game look now (h_now, BuildPreview export) and the kit look (d_herrera) from the SAME camera,
# framed on the union of both looks. Wings ride folded except in the glider shot. Plus full views of all 10.
import bpy, math, sys, faulthandler
from mathutils import Vector
D = r"C:\Users\Kepu_\Videos\MDA_HerreraKit" + "\\"
_fh = open(D + "hfault_stills.txt", "w"); faulthandler.enable(_fh)
_G = globals()
for s in ("h0_scene.py", "h_now.py", "d_herrera.py", "a_hcommon.py"):
    exec(open(D + s).read(), _G)
scn = bpy.context.scene
KIT = build_all()
scn.frame_start = scn.frame_end = 1
KITOBS = [o for o in list(bpy.data.collections["HERRERA"].all_objects) if o.name[:3] in KIT_PREFIX.values()]
BASE_HIDE = {o.name: o.hide_render for o in KITOBS}
QUILLS = [O.get(f"HERRERA_Torso_quill{n}") for n in range(1, 8)]

def kit_show(keys):
    for o in KITOBS:
        o.hide_render = o.hide_viewport = BASE_HIDE[o.name]
    if keys is None:                       # nothing from the kit
        for o in KITOBS: o.hide_render = o.hide_viewport = True
        return
    show_only(*keys)

WING_BASE = {piv.name: (piv.rotation_euler.copy(), piv.scale.copy()) for piv, s in KIT["glider"]["wings"]}
def fold_wings(open_):
    for piv, s in KIT["glider"]["wings"]:   # wing_pose reads the current rotation as its base: reset first or the folds stack
        piv.animation_data_clear(); piv.rotation_euler, piv.scale = WING_BASE[piv.name][0].copy(), WING_BASE[piv.name][1].copy()
    wing_pose(KIT["glider"], 1, 1, (lambda f: 0.0) if open_ else (lambda f: 1.0))
    scn.frame_set(1)

def bbox(obs):
    pts = [o.matrix_world @ Vector(c) for o in obs if o.type == 'MESH' and not o.hide_render for c in o.bound_box]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    return lo, hi

VIEW = {  # direction from the part toward the camera (x+ = the Herrera's left side, y+ = forward), lens
    "quills": ((1.0, 0.7, 0.75), 40), "glider": ((0.75, -0.55, 0.9), 35), "smoke": ((1.0, -0.65, 0.45), 40),
    "strobe": ((0.75, 1.0, 0.3), 40), "plating": ((1.0, -0.25, 0.85), 35), "breaker": ((1.0, 0.55, 0.6), 40),
    "caltrops": ((1.0, -0.75, 0.6), 40), "goo": ((1.0, -0.3, 0.15), 40), "hadren": ((1.0, 0.35, 0.25), 40),
    "cmissile": ((1.0, 0.25, 0.6), 40),
}
cam = mk_cam("CamStill", 40); scn.camera = cam
scn.render.resolution_x, scn.render.resolution_y = 1920, 1080
scn.render.resolution_percentage = 67; scn.eevee.taa_render_samples = 32
def aim(loc, tgt, lens):
    cam.data.lens = lens; cam.location = loc
    cam.rotation_euler = (tgt - loc).to_track_quat('-Z', 'Y').to_euler()
def shoot(tag):
    scn.render.filepath = D + f"hs_{tag}.png"; bpy.ops.render.render(write_still=True)

done = []
for part, (dv, lens) in VIEW.items():
    g = "HPart_" + part
    fold_wings(part == "glider")
    # frame on both looks
    kit_show((part,)); now_show(g)
    obs = [o for o in KITOBS if o.name.startswith(KIT_PREFIX[part])] + NOW.get(g, [])
    lo, hi = bbox(obs); c = (lo + hi) / 2; r = max((hi - lo).length / 2, 1.2)
    dist = r / math.tan(math.atan(18 / lens)) * 1.25 + 1.5
    loc = c + Vector(dv).normalized() * dist
    aim(loc, c, lens)
    # now: in-game look only
    kit_show(None); now_show(g); shoot(f"now_{part}")
    # new: kit look only
    for obs_ in NOW.values():
        for o in obs_: o.hide_render = o.hide_viewport = True
    kit_show((part,)); shoot(f"new_{part}")
    done.append(part)
# full views: every part at once (in a match up to 4 ride together)
fold_wings(False)
for tag, (loc, tgt, lens) in {"full": ((15, 13, 10), (0, 0.5, 6.2), 35), "rear": ((-13, -15, 12), (0, 0, 6.5), 35)}.items():
    aim(Vector(loc), Vector(tgt), lens)
    kit_show(None); now_show(None); shoot(f"now_{tag}")
    for obs_ in NOW.values():
        for o in obs_: o.hide_render = o.hide_viewport = True
    kit_show(tuple(KIT_PREFIX)); shoot(f"new_{tag}")
open(D + "hstills_done.txt", "w").write("ok " + " ".join(done))
