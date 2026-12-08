# Therizino kit v1.0 - one-time setup: combined CSV (Raptor + Pachy from mda_kit.csv + the Therizino Studio export) and
# zk1_models.py (k1_models.py adapted: builds RAPTOR + THERI). Exec once in Blender.
import os, shutil
D = r"C:\Users\Kepu_\Videos\MDA_TheriKit" + "\\"
T = r"C:\Users\Kepu_\Videos\MDA_TenoKit" + "\\"
for f in ("h_common.py", "k1_models.py", "s3_env.py", "s5_opt.py", "mda_kit.csv"):
    shutil.copyfile(T + f, D + f)
src = open(D + "mda_kit.csv").read().rstrip("\n") + "\n"
thr = [l for l in open(D + "theri_export.csv").read().splitlines() if l.startswith(("#THERI", "J,", "P,"))]
open(D + "mda_kit_z.csv", "w").write(src + "\n".join(thr) + "\n")
k1 = open(D + "k1_models.py").read()
k1 = k1.replace('ROOT = r"C:\\Users\\Kepu_\\Videos\\MDA_MicroMissiles"', 'ROOT = r"C:\\Users\\Kepu_\\Videos\\MDA_TheriKit"')
k1 = k1.replace('CSV = os.path.join(ROOT, "mda_kit.csv")', 'CSV = os.path.join(ROOT, "mda_kit_z.csv")')
k1 = k1.replace('elif kind == "PACHY": add_pachy_hooks(m)', 'elif kind in ("PACHY", "THERI"): add_pachy_hooks(m)')
tail_old = k1[k1.index('p_root, p_segs, p_col, pn = build_model("PACHY", 8.0)'):]
tail_new = '''z_root, z_segs, z_col, zn = build_model("THERI", 0.0)
bpy.context.view_layer.update()
_zmin = min((ob.matrix_world @ Vector(c)).z for ob in z_col.objects if ob.type == 'MESH' for c in ob.bound_box)
z_root.location.z = -_zmin
ZZ = -_zmin
K1 = {"raptor_parts": rn, "theri_parts": zn, "theri_z": ZZ}
'''
k1 = k1.replace(tail_old, tail_new)
assert "MDA_TheriKit" in k1 and "mda_kit_z.csv" in k1 and "THERI" in k1
open(D + "zk1_models.py", "w").write(k1)
SETUP = {"lines_z": len(thr)}
