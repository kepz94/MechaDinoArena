# Herrera kit v1.0 - one-time setup: combined CSV (Raptor + Pachy from mda_kit.csv + the Herrera Studio export) and
# hk1_models.py (k1_models.py adapted: builds RAPTOR + HERRERA). Exec once in Blender.
import os
D = r"C:\Users\Kepu_\Videos\MDA_HerreraKit" + "\\"
src = open(D + "mda_kit.csv").read().rstrip("\n") + "\n"
her = [l for l in open(D + "herrera_export.csv").read().splitlines() if l.startswith(("#HERRERA", "J,", "P,"))]
open(D + "mda_kit_h.csv", "w").write(src + "\n".join(her) + "\n")
k1 = open(D + "k1_models.py").read()
k1 = k1.replace('ROOT = r"C:\\Users\\Kepu_\\Videos\\MDA_MicroMissiles"', 'ROOT = r"C:\\Users\\Kepu_\\Videos\\MDA_HerreraKit"')
k1 = k1.replace('CSV = os.path.join(ROOT, "mda_kit.csv")', 'CSV = os.path.join(ROOT, "mda_kit_h.csv")')
k1 = k1.replace('elif kind == "PACHY": add_pachy_hooks(m)', 'elif kind in ("PACHY", "HERRERA"): add_pachy_hooks(m)')
tail_old = k1[k1.index('p_root, p_segs, p_col, pn = build_model("PACHY", 8.0)'):]
tail_new = '''h_root, h_segs, h_col, hn = build_model("HERRERA", 0.0)
bpy.context.view_layer.update()
_zmin = min((ob.matrix_world @ Vector(c)).z for ob in h_col.objects if ob.type == 'MESH' for c in ob.bound_box)
h_root.location.z = -_zmin
HZ = -_zmin
K1 = {"raptor_parts": rn, "herrera_parts": hn, "herrera_z": HZ}
'''
k1 = k1.replace(tail_old, tail_new)
assert "MDA_HerreraKit" in k1 and "mda_kit_h.csv" in k1 and "HERRERA" in k1
open(D + "hk1_models.py", "w").write(k1)
SETUP = {"lines_h": len(her)}
