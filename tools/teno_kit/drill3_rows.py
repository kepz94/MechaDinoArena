# Teno Parts v2.0 build 2, drill look B "Three drills" (Kepu 2026-12-10 18:30 "Drill look: B Three drills"): rows for TenoKitLooksV2 1.4.
# Prints Luau rows {key, name, shape, seg, rig|false, cframe(12, x2 rig space), color, mat, size, [C: ax, r0, r1]}.
# Each drill: a gunmetal sheath (C along the frame's X) with a magma ring at its mouth, and an empty rig "TB_<mount>" at the mouth;
# the bit (stepped steel cylinders with magma bands, 3 dark fins, a magma tip) hangs on the rig in its EXTENDED place, so the client
# slides it out (C0 x (-L (1 - u), 0, 0)) and spins it about X.
import math
def norm(v):
    l = math.sqrt(sum(c * c for c in v)); return tuple(c / l for c in v)
def add(a, b, s=1.0): return tuple(a[i] + b[i] * s for i in range(3))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def frame(X, Yhint):
    X = norm(X); Z = norm(cross(X, Yhint)); Y = cross(Z, X)
    return X, Y, Z
def rowmajor(X, Y, Z):  # columns X, Y, Z -> R00 R01 R02 R10 ...
    return [X[0], Y[0], Z[0], X[1], Y[1], Z[1], X[2], Y[2], Z[2]]
def rotX(X, Y, Z, a):  # frame turned about its X by a
    c, s = math.cos(a), math.sin(a)
    Y2 = tuple(Y[i] * c + Z[i] * s for i in range(3)); Z2 = tuple(-Y[i] * s + Z[i] * c for i in range(3))
    return X, Y2, Z2
def f(x): return float('%.4f' % x)
def cf(p, F): return [f(c) for c in p] + [f(c) for c in rowmajor(*F)]
def lua(v):
    if isinstance(v, str): return '"%s"' % v
    if isinstance(v, bool): return 'true' if v else 'false'
    if isinstance(v, (list, tuple)): return '{' + ','.join(lua(x) for x in v) + '}'
    if isinstance(v, int): return '0x%06x' % v if v > 255 else str(v)
    return ('%.4f' % v).rstrip('0').rstrip('.') if '.' in '%.4f' % v else str(v)
STEEL, STEEL2, MID, GUN, DARK, MAGMA = 0xc9d2dc, 0x8e9aa8, 0x7b8590, 0x3a4350, 0x2b2f35, 0xff6212
rows = []
def C(name, seg, rig, p, F, color, mat, length, d0, d1=None):
    d1 = d0 if d1 is None else d1
    rows.append(["tdrill3", name, "C", seg, rig or False, cf(p, F), color, mat, [f(length), f(d0), f(d0)], 0, f(d0 / 2), f(d1 / 2)])
def B(name, seg, rig, p, F, color, mat, size): rows.append(["tdrill3", name, "B", seg, rig or False, cf(p, F), color, mat, [f(x) for x in size]])
def S(name, seg, rig, p, color, mat, d): rows.append(["tdrill3", name, "S", seg, rig or False, [f(c) for c in p], color, mat, [f(d)] * 3])
def E(name, seg, p, F): rows.append(["tdrill3", name, "E", seg, False, cf(p, F)])
def drill(tag, seg, mouth, F, sheathLen, sheathD, steps, finR, finLen, tipD):
    X = F[0]
    C(tag + "_Sheath", seg, None, add(mouth, X, -sheathLen / 2), F, GUN, "M", sheathLen, sheathD)
    C(tag + "_SheathCap", seg, None, add(mouth, X, -sheathLen + 0.04), F, DARK, "M", 0.08, sheathD * 1.08)
    C(tag + "_Mouth", seg, None, add(mouth, X, -0.04), F, MAGMA, "N", 0.07, sheathD * 1.06)
    rig = "TB_" + tag
    E(rig, seg, mouth, F)
    s = 0.0
    for i, (ln, d) in enumerate(steps):
        C("%s_Core%d" % (tag, i), seg, rig, add(mouth, X, s + ln / 2), F, STEEL if i % 2 == 0 else MID, "M", ln, d)
        s += ln
        if i < len(steps) - 1: C("%s_Band%d" % (tag, i), seg, rig, add(mouth, X, s), F, MAGMA, "N", 0.05, d * 0.92)
    S(tag + "_Tip", seg, rig, add(mouth, X, s + tipD * 0.3), MAGMA, "N", tipD)
    for j in range(3):
        Fj = rotX(*F, j * 2 * math.pi / 3)
        B("%s_Fin%d" % (tag, j), seg, rig, add(add(mouth, X, 0.12 + finLen / 2), Fj[1], finR), Fj, DARK, "M", [finLen, 0.16, 0.07])
    return s
# the snout drill: the frame of the chuck rows (X = the snout direction), mouth just past the beak tip
FN = frame((0, -0.375, -0.927), (0, 0.927, -0.375))
nose_len = drill("Nose", "Head", (0, -1.228, -14.717), FN, 0.6, 1.15,
                 [(0.6, 1.0), (0.55, 0.78), (0.5, 0.58), (0.45, 0.36), (0.3, 0.18)], 0.36, 1.25, 0.22)
# the forearm drills: on the front of each forearm, along the forearm tilted 32 deg forward of straight down, so the extended bit
# clears the hoof (measured from the kit rows: forearm front ~ z -4.97, toe front z -5.78 at y -6.4)
FA = frame((0, -0.85, -0.527), (0, 0.527, -0.85))
arm_len = {}
for sd, x in (("L", 1.31), ("R", -1.31)):
    S0 = (x, -4.85, -5.3)
    mouth = add(S0, FA[0], 0.75)
    arm_len[sd] = drill("Arm" + sd, "Arm" + sd, mouth, FA, 1.5, 0.62,
                        [(0.45, 0.5), (0.4, 0.4), (0.38, 0.3), (0.32, 0.19), (0.22, 0.1)], 0.19, 0.9, 0.15)
    B("Arm%s_Clamp0" % sd, "Arm" + sd, None, add(S0, FA[0], -0.35), FA, GUN, "M", [0.16, 0.86, 0.5])
    B("Arm%s_Clamp1" % sd, "Arm" + sd, None, add(S0, FA[0], 0.3), FA, GUN, "M", [0.16, 0.86, 0.5])
print("-- bit lengths (studs at x2): nose %.2f, arms %.2f" % (nose_len, arm_len["L"]))
for r in rows: print(lua(r) + ",")
