# Pachy kit quality pass v1.0 - p0: shared scene (models + arena + helpers). Pachy is the hero at the origin facing +Y,
# the Raptor (no mecha) stands in as the target dummy. Exec with globals; sets P0.
import bpy, math
D = r"C:\Users\Kepu_\Videos\MDA_PachyKit" + "\\"
_G = globals()
for s in ("k1_models.py", "s3_env.py", "h_common.py"):
    exec(open(D + s).read(), _G)
PZ, RZ = 8.0, 6.62
p_root.location = (0.0, 0.0, PZ); p_root.rotation_euler.z = 0.0
r_root.location = (0.0, 30.0, RZ); r_root.rotation_euler.z = math.radians(180)
bpy.context.view_layer.update()
# the hook arm replaces the right forearm (ArmL segment = the dino's right, +X) while the hook is worn
def hide_right_forearm(hidden=True):
    for n in ("ArmL_fore", "ArmL_hand", "ArmL_claw1", "ArmL_claw2", "ArmL_claw3"):
        o = O.get("PACHY_" + n)
        if o: o.hide_render = hidden; o.hide_viewport = hidden
P0 = {"pachy_parts": pn, "raptor_parts": rn}
