# Teno kit v1.0 - one-time setup: combined CSV (Raptor + Pachy from mda_kit.csv + the Teno Studio export) and
# tk1_models.py (k1_models.py adapted: builds RAPTOR + TENO). Exec once in Blender.
import os
D = r"C:\Users\Kepu_\Videos\MDA_TenoKit" + "\\"
src = open(D + "mda_kit.csv").read().rstrip("\n") + "\n"
ten = [l for l in open(D + "teno_export.csv").read().splitlines() if l.startswith(("#TENO", "J,", "P,"))]
open(D + "mda_kit_t.csv", "w").write(src + "\n".join(ten) + "\n")
k1 = open(D + "k1_models.py").read()
k1 = k1.replace('ROOT = r"C:\\Users\\Kepu_\\Videos\\MDA_MicroMissiles"', 'ROOT = r"C:\\Users\\Kepu_\\Videos\\MDA_TenoKit"')
k1 = k1.replace('CSV = os.path.join(ROOT, "mda_kit.csv")', 'CSV = os.path.join(ROOT, "mda_kit_t.csv")')
k1 = k1.replace('elif kind == "PACHY": add_pachy_hooks(m)', 'elif kind in ("PACHY", "TENO"): add_pachy_hooks(m)')
tail_old = k1[k1.index('p_root, p_segs, p_col, pn = build_model("PACHY", 8.0)'):]
tail_new = '''t_root, t_segs, t_col, tn = build_model("TENO", 0.0)
bpy.context.view_layer.update()
_zmin = min((ob.matrix_world @ Vector(c)).z for ob in t_col.objects if ob.type == 'MESH' for c in ob.bound_box)
t_root.location.z = -_zmin
TZ = -_zmin
K1 = {"raptor_parts": rn, "teno_parts": tn, "teno_z": TZ}
'''
k1 = k1.replace(tail_old, tail_new)
assert "MDA_TenoKit" in k1 and "mda_kit_t.csv" in k1 and "TENO" in k1
open(D + "tk1_models.py", "w").write(k1)
SETUP = {"lines_t": len(ten)}
