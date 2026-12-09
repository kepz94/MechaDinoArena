# kit_spec.json -> Luau ROWS (RaptorKitLooksV2 row format). usage: conv.py spec.json PREFIXMAP(json) > rows.luau
import json, sys
spec = json.load(open(sys.argv[1]))
PM = json.loads(sys.argv[2])
def num(v):
    if abs(v) < 5e-5: v = 0.0
    s = ("%.4f" % v).rstrip("0").rstrip(".")
    if s in ("-0", ""): s = "0"
    if s.startswith("0."): s = s[1:]
    elif s.startswith("-0."): s = "-" + s[2:]
    return s
def nl(a): return "{" + ",".join(num(x) for x in a) + "}"
def cfs(cf):
    rot = cf[3:]
    if all(abs(a - b) < 1e-4 for a, b in zip(rot, [1,0,0,0,1,0,0,0,1])): return nl(cf[:3])
    return nl(cf)
def matl(m):
    if not m: return "S"
    if m.get("alpha", 1) < 1: return "F" if m.get("alpha", 1) >= 0.6 else "G"
    if m.get("emit", 0) > 0: return "N"
    if m.get("metal", 0) >= 0.5: return "M"
    return "S"
def rgbh(m):
    c = (m or {}).get("rgb", [128,128,128])
    return "0x%02x%02x%02x" % tuple(max(0, min(255, int(x))) for x in c)
out = []
for r in spec:
    key = None
    for p, k in PM.items():
        if r["n"].startswith(p): key = k
    if not key: continue
    rig = '"%s"' % r["rig"] if r.get("rig") else "false"
    head = '{"%s","%s","%s","%s",%s,%s' % (key, r["n"], r["t"], r["seg"], rig, cfs(r["cf"]))
    t = r["t"]
    if t == "E": row = head + "}"
    elif t in ("B", "S"): row = head + ",%s,\"%s\",%s}" % (rgbh(r.get("mat")), matl(r.get("mat")), nl(r["sz"]))
    elif t == "C":
        r0, r1 = r["r0"], r["r1"]
        if r0 + r1 < 1e-6:  # a dome / rivet: no flat end ring, use the cross extents
            o = [r["bl"][i] for i in range(3) if i != r["ax"]]
            r0 = r1 = round(max(o) / 2, 3)
        r = dict(r, r0=r0, r1=r1)
        row = head + ",%s,\"%s\",%s,%d,%s,%s}" % (rgbh(r.get("mat")), matl(r.get("mat")), nl(r["bl"]), r["ax"], num(r["r0"]), num(r["r1"]))
    elif t == "T": row = head + ",%s,\"%s\",%s}" % (rgbh(r.get("mat")), matl(r.get("mat")), nl(r["bl"]))
    elif t == "H": row = head + ",%s,\"%s\",{%s},%s}" % (rgbh(r.get("mat")), matl(r.get("mat")), ",".join(nl(p) for p in r["pts"]), num(r["r"]))
    out.append((key, r["n"], row))
out.sort(key=lambda x: (x[0], x[1]))
print("\n".join(o[2] + "," for o in out))
