# Therizino kit v1.0 - quick look: the kit (new) and the in-game looks (now) from a few cameras, 40% res.
# blender -b --python zlook.py [-- part ...]   writes zlook_<new|now>_<view>.png + zlook_done.txt
import bpy, sys, faulthandler, traceback
from mathutils import Vector
D = r"C:\Users\Kepu_\Videos\MDA_TheriKit" + "\\"
_fh = open(D + "zfault_look.txt", "w"); faulthandler.enable(_fh)
_G = globals()
try:
    for s in ("z0_scene.py", "z_now.py", "d_theri.py", "a_zcommon.py"):
        exec(open(D + s).read(), _G)
    KIT = build_all()
    scn = bpy.context.scene
    V = {"full": ((38, 34, 14), (0, 2, -1), 28), "rear": ((-30, -40, 12), (0, -4, 0), 28),
         "zhook": ((13, 22, 6), (0, 8.5, 4), 34), "zfeather": ((22, 14, 6), (7.5, 5.5, 0.5), 34),
         "zharvest": ((25, 20, -2), (11, 7.5, -5), 32), "zgrapple": ((17, 13, -2), (0, 3, 1), 30),
         "zdeflect": ((18, 20, 8), (4, 6, 4), 32), "zclock": ((17, 9, -4), (2, 0.5, -5), 32),
         "zsnare": ((13, -20, 7), (0, -8.5, 0.5), 32)}
    want = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else list(V)
    cam = mk_cam("CamLook", 30); scn.camera = cam
    scn.render.resolution_x, scn.render.resolution_y = 1920, 1080
    scn.render.resolution_percentage = 50; scn.eevee.taa_render_samples = 12
    KITOBS = [o for o in ZCOL.all_objects if o.name[:3] in KIT_PREFIX.values()]
    def kit_vis(on):
        for o in KITOBS: o.hide_render = not on
    DV = {"zhook": (0.8, 1.0, 0.35), "zfeather": (1.0, 0.5, 0.45), "zharvest": (1.0, 0.7, 0.2), "zgrapple": (1.0, 0.6, -0.15),
          "zdeflect": (1.0, 0.6, 0.6), "zclock": (1.0, 0.45, 0.1), "zsnare": (0.7, -0.8, 0.7)}
    import math
    for nm in want:
        g = None if nm in ("full", "rear") else "ZPart_" + nm
        if g:
            obs = [o for o in KITOBS if o.name.startswith(KIT_PREFIX[nm]) and o.type == 'MESH' and (o.matrix_world.translation.x > -0.2)]
            pts = [o.matrix_world @ Vector(c) for o in obs for c in o.bound_box]
            lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
            hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
            tgt = (lo + hi) / 2; r = max((hi - lo).length / 2, 1.5); lens = 40
            loc = tgt + Vector(DV[nm]).normalized() * (r / math.tan(math.atan(18 / lens)) * 1.15 + 2)
        else:
            loc, tgt, lens = V[nm]
            loc = Vector(loc) + Vector((0, 0, ZZ)); tgt = Vector(tgt) + Vector((0, 0, ZZ))
        cam.data.lens = lens; cam.location = loc
        cam.rotation_euler = (tgt - loc).to_track_quat('-Z', 'Y').to_euler()
        kit_vis(False); now_show(g)
        scn.render.filepath = D + f"zlook_now_{nm}.png"; bpy.ops.render.render(write_still=True)
        now_show("__none__"); kit_vis(True)
        if g: show_only(nm)
        scn.render.filepath = D + f"zlook_new_{nm}.png"; bpy.ops.render.render(write_still=True)
        for o in KITOBS: o.hide_viewport = False
    open(D + "zlook_done.txt", "w").write("ok ZZ=%.3f" % ZZ)
except Exception:
    open(D + "zlook_done.txt", "w").write("ERR " + traceback.format_exc())
