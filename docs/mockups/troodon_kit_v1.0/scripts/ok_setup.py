# Troodon kit v1.0 - one-time setup: combined CSV (Raptor + Pachy from mda_kit.csv + the Troodon Studio export) and
# ok1_models.py (k1_models.py adapted: builds RAPTOR + TROO). Exec once in Blender.
import os, shutil
D = r"C:\Users\Kepu_\Videos\MDA_TrooKit" + "\\"
S = r"C:\Users\Kepu_\Videos\MDA_DiloKit" + "\\"
for f in ("h_common.py", "k1_models.py", "s3_env.py", "s5_opt.py", "mda_kit.csv"):
    shutil.copyfile(S + f, D + f)
src = open(D + "mda_kit.csv").read().rstrip("\n") + "\n"
tro = ["#TROO" if l.startswith("#TROODON") else l for l in open(D + "troodon_export.csv").read().splitlines()
       if l.startswith(("#TROODON", "J,", "P,"))]
open(D + "mda_kit_o.csv", "w").write(src + "\n".join(tro) + "\n")
k1 = open(D + "k1_models.py").read()
k1 = k1.replace('ROOT = r"C:\\Users\\Kepu_\\Videos\\MDA_MicroMissiles"', 'ROOT = r"C:\\Users\\Kepu_\\Videos\\MDA_TrooKit"')
k1 = k1.replace('CSV = os.path.join(ROOT, "mda_kit.csv")', 'CSV = os.path.join(ROOT, "mda_kit_o.csv")')
k1 = k1.replace('elif kind == "PACHY": add_pachy_hooks(m)', 'elif kind in ("PACHY", "TROO"): add_pachy_hooks(m)')
tail_old = k1[k1.index('p_root, p_segs, p_col, pn = build_model("PACHY", 8.0)'):]
tail_new = '''o_root, o_segs, o_col, on_ = build_model("TROO", 0.0)
bpy.context.view_layer.update()
_omin = min((ob.matrix_world @ Vector(c)).z for ob in o_col.objects if ob.type == 'MESH' for c in ob.bound_box)
o_root.location.z = -_omin
ZZ = -_omin
K1 = {"raptor_parts": rn, "troo_parts": on_, "troo_z": ZZ}
'''
k1 = k1.replace(tail_old, tail_new)
assert "MDA_TrooKit" in k1 and "mda_kit_o.csv" in k1 and '"TROO"' in k1
open(D + "ok1_models.py", "w").write(k1)
SETUP = {"lines_o": len(tro)}
