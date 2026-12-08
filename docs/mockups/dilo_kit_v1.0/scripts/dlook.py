# Dilo kit v1.0 - quick look: the kit (new) and the in-game looks (now) from a few cameras, 50% res.
# blender -b --python dlook.py [-- part ...]   writes dlook_<new|now>_<view>.png + dlook_done.txt
import bpy, sys, math, faulthandler, traceback
from mathutils import Vector
D = r"C:\Users\Kepu_\Videos\MDA_DiloKit" + "\\"
_fh = open(D + "dfault_look.txt", "w"); faulthandler.enable(_fh)
_G = globals()
try:
    for s in ("d0_scene.py", "d_now.py", "d_dilo.py", "a_dcommon.py"):
        exec(open(D + s).read(), _G)
    KIT = build_all()
    scn = bpy.context.scene
    V = {"full": ((24, 27, 15), (0, 1, 8.5), 30), "rear": ((-20, -30, 17), (0, -3, 8.5), 30)}
    DV = {"dgatling": (1.0, 0.9, 0.3), "dmortar": (1.0, 0.3, 0.7), "dhiss": (0.45, 1.0, 0.35), "dspine": (0.55, 1.0, 0.45),
          "dpump": (0.8, -0.6, 0.8), "djets": (0.8, -1.0, 0.6), "dover": (0.7, 1.0, -0.05), "dscope": (1.0, 0.7, 0.3)}
    want = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else list(V) + list(DV)
    cam = mk_cam("CamLook", 30); scn.camera = cam
    scn.render.resolution_x, scn.render.resolution_y = 1920, 1080
    scn.render.resolution_percentage = 50; scn.eevee.taa_render_samples = 12
    KITOBS = [o for o in DCOL.all_objects if o.name[:3] in KIT_PREFIX.values()]
    def kit_vis(on):
        for o in KITOBS: o.hide_render = not on
    for nm in want:
        g = None if nm in V else "DPart_" + nm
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
        scn.render.filepath = D + f"dlook_now_{nm}.png"; bpy.ops.render.render(write_still=True)
        now_show("__none__"); kit_vis(True)
        if g: show_only(nm)
        scn.render.filepath = D + f"dlook_new_{nm}.png"; bpy.ops.render.render(write_still=True)
        for o in KITOBS: o.hide_viewport = False
    open(D + "dlook_done.txt", "w").write("ok ZZ=%.3f kit=%d" % (ZZ, len(KITOBS)))
except Exception:
    open(D + "dlook_done.txt", "w").write("ERR " + traceback.format_exc())
