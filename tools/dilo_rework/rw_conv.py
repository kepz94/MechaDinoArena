# Dilo Parts Rework v1.0 (MDA-642): rework_spec.json -> DiloKitLooksV2 1.1 rows (keys dnova / dblast / dwake) through
# tools/dilo_kit/conv.py. Small rings (torus outer radius < SMALL_RING studs) become flat discs ("C" along the ring's axis) to
# save parts: a ring is 10 parts in game (RING_SEGS), a disc 1. Usage: python3 -I rw_conv.py > rows.luau
import json, os, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__))
SMALL_RING = 0.4
spec = json.load(open(os.path.join(HERE, "rework_spec.json")))
n = 0
for r in spec:
    if r["t"] == "T" and r.get("R", 9) < SMALL_RING:
        bl = r["bl"]
        r["t"] = "C"
        r["ax"] = min(range(3), key=lambda i: bl[i])
        r["r0"] = r["r1"] = r["R"]
        n += 1
tmp = os.path.join(HERE, "rework_spec_conv.json")
json.dump(spec, open(tmp, "w"))
pm = json.dumps({"NA_": "dnova", "DBA_": "dblast", "WA_": "dwake"})
sys.stdout.write(subprocess.check_output([sys.executable, "-I", os.path.join(HERE, "..", "dilo_kit", "conv.py"), tmp, pm]).decode())
sys.stderr.write("small rings -> discs: %d\n" % n)
