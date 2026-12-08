# Dilo kit v1.0 - one-time setup: combined CSV (Raptor + Pachy from mda_kit.csv + the Dilo Studio export) and
# dk1_models.py (k1_models.py adapted: builds RAPTOR + DILO). Exec once in Blender.
import os, shutil
D = r"C:\Users\Kepu_\Videos\MDA_DiloKit" + "\\"
T = r"C:\Users\Kepu_\Videos\MDA_TheriKit" + "\\"
for f in ("h_common.py", "k1_models.py", "s3_env.py", "s5_opt.py", "mda_kit.csv"):
    shutil.copyfile(T + f, D + f)
src = open(D + "mda_kit.csv").read().rstrip("\n") + "\n"
dil = [l for l in open(D + "dilo_export.csv").read().splitlines() if l.startswith(("#DILO", "J,", "P,"))]
open(D + "mda_kit_d.csv", "w").write(src + "\n".join(dil) + "\n")
k1 = open(D + "k1_models.py").read()
k1 = k1.replace('ROOT = r"C:\\Users\\Kepu_\\Videos\\MDA_MicroMissiles"', 'ROOT = r"C:\\Users\\Kepu_\\Videos\\MDA_DiloKit"')
k1 = k1.replace('CSV = os.path.join(ROOT, "mda_kit.csv")', 'CSV = os.path.join(ROOT, "mda_kit_d.csv")')
k1 = k1.replace('elif kind == "PACHY": add_pachy_hooks(m)', 'elif kind in ("PACHY", "DILO"): add_pachy_hooks(m)')
tail_old = k1[k1.index('p_root, p_segs, p_col, pn = build_model("PACHY", 8.0)'):]
tail_new = '''d_root, d_segs, d_col, dn = build_model("DILO", 0.0)
bpy.context.view_layer.update()
_dmin = min((ob.matrix_world @ Vector(c)).z for ob in d_col.objects if ob.type == 'MESH' for c in ob.bound_box)
d_root.location.z = -_dmin
ZZ = -_dmin
K1 = {"raptor_parts": rn, "dilo_parts": dn, "dilo_z": ZZ}
'''
k1 = k1.replace(tail_old, tail_new)
assert "MDA_DiloKit" in k1 and "mda_kit_d.csv" in k1 and "DILO" in k1
open(D + "dk1_models.py", "w").write(k1)
SETUP = {"lines_d": len(dil)}
