# Troodon kit v1.0 - quick look: the kit (new) and the in-game looks (now) from a few cameras, 50% res.
# blender -b --python olook.py [-- part ...]   writes olook_<new|now>_<view>.png + olook_done.txt
import bpy, sys, math, faulthandler, traceback
from mathutils import Vector
D = r"C:\Users\Kepu_\Videos\MDA_TrooKit" + "\\"
_fh = open(D + "ofault_look.txt", "w"); faulthandler.enable(_fh)
_G = globals()
try:
    for s in ("o0_scene.py", "o_now.py", "o_troo.py", "a_ocommon.py"):
        exec(open(D + s).read(), _G)
    KIT = build_all()
    scn = bpy.context.scene
    V = {"full": ((22, 24, 13), (0, 0, 7.5), 30), "rear": ((-18, -28, 15), (0, -3, 7.5), 30)}
    DV = {"omender": (0.8, 0.6, 0.8), "olantern": (1.0, -0.4, 0.2), "osapwall": (1.0, 0.6, 0.5), "oshed": (1.0, 0.3, 0.4),
          "oportal": (0.8, -0.6, 0.5), "obloom": (0.8, -0.6, 0.6), "oburst": (0.7, 1.0, -0.3), "odome": (-1.0, -0.4, 0.3),
          "osleep": (1.0, 0.8, 0.5), "osentry": (0.6, -0.9, 0.7)}
    want = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else list(V) + list(DV)
    cam = mk_cam("CamLook", 30); scn.camera = cam
    scn.render.resolution_x, scn.render.resolution_y = 1920, 1080
    scn.render.resolution_percentage = 50; scn.eevee.taa_render_samples = 12
    KITOBS = [o for o in OCOL.all_objects if o.name[:3] in KIT_PREFIX.values()]
    def kit_vis(on):
        for o in KITOBS: o.hide_render = not on
    for nm in want:
        g = None if nm in V else "OPart_" + nm
        if g:
            obs = [o for o in KITOBS if o.name.startswith(KIT_PREFIX[nm]) and o.type == 'MESH']
            pts = [o.matrix_world @ Vector(c) for o in obs for c in o.bound_box]
            lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
            hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
            tgt = (lo + hi) / 2; r = max((hi - lo).length / 2, 1.5); lens = 40
            loc = tgt + Vector(DV[nm]).normalized() * (r / math.tan(math.atan(18 / lens)) * 1.25 + 3)
        else:
            loc, tgt, lens = V[nm]; loc = Vector(loc); tgt = Vector(tgt)
        cam.data.lens = lens; cam.location = loc
        cam.rotation_euler = (tgt - loc).to_track_quat('-Z', 'Y').to_euler()
        kit_vis(False); now_show(g)
        scn.render.filepath = D + f"olook_now_{nm}.png"; bpy.ops.render.render(write_still=True)
        now_show("__none__"); kit_vis(True)
        if g: show_only(nm)
        scn.render.filepath = D + f"olook_new_{nm}.png"; bpy.ops.render.render(write_still=True)
        for o in KITOBS: o.hide_viewport = False
    open(D + "olook_done.txt", "w").write("ok ZZ=%.3f kit=%d" % (ZZ, len(KITOBS)))
except Exception:
    open(D + "olook_done.txt", "w").write("ERR " + traceback.format_exc())
