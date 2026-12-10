# Teno bruiser v0.2 - shared helpers (after t0_scene + d_teno + a_tcommon; no kit parts built: the base kit is the subject).
# A scene lists TAKES = [(frame_start, speed, pose_fn, move_len_s)]; pose_fn(t) -> dict of channel -> value (degrees /
# studs) for move time t (seconds). bake_takes() keys every channel over the whole range (idle between takes).
import bpy, bmesh, math, random
from mathutils import Vector, Matrix
FPS = 24
for k in ("r_glow", "r_cloak", "t_anim", "p_flash", "p_stun"):
    try: scn[k] = 0.0
    except Exception: pass
CH = ["Torso.0", "Neck.0", "Head.0", "Neck.2", "ArmL.0", "ArmR.0", "ArmL.2", "ArmR.2", "LegL.0", "LegR.0", "ShinL.0",
      "ShinR.0", "FootL.0", "FootR.0"] + [f"Tail{k}.2" for k in range(1, 6)] + [f"Tail{k}.0" for k in range(1, 6)]
ROOT = ["x", "y", "yaw"]
def kf(t, pts):
    """piecewise smoothstep through [(t, v), ...]"""
    if t <= pts[0][0]: return pts[0][1]
    for (a, va), (b, vb) in zip(pts, pts[1:]):
        if t <= b:
            u = (t - a) / (b - a) if b > a else 1.0
            u = u * u * (3 - 2 * u)
            return va + (vb - va) * u
    return pts[-1][1]
def take_at(f, takes):
    """(take index, move time) of the latest take that started at or before f"""
    cur = None
    for i, (fs, spd, fn, ln) in enumerate(takes):
        if f >= fs: cur = (i, (f - fs) / FPS * spd)
    return cur
def bake_takes(takes, f0, f1, base=None, idle=True, root_base=None):
    """base(f) -> dict of extra channel values (walking etc.); root_base(f) -> (x, y, yaw) start offset per take"""
    def val(f, ch):
        v = 0.0
        ta = take_at(f, takes)
        if ta:
            i, t = ta; fs, spd, fn, ln = takes[i]
            if t <= ln + 0.05: v += fn(t).get(ch, 0.0)
        if base: v += base(f).get(ch, 0.0)
        return v
    for ch in CH:
        seg, idx = ch.split("."); idx = int(idx)
        breath = (lambda f: 0.8 * math.sin(2 * math.pi * f / 48)) if (seg == "Torso" and idle) else (lambda f: 0.0)
        if seg.startswith("Tail") and idx == 2 and idle:
            k = int(seg[4]); breath = lambda f, k=k: (2.5 + k) * 0.7 * math.sin(2 * math.pi * f / 56 - k * 0.6)
        bake(PS[seg], "rotation_euler", idx, lambda f, ch=ch, br=breath: rad(val(f, ch) + br(f)), f0, f1)
    def rootv(f, key):
        ta = take_at(f, takes)
        v = 0.0
        if ta:
            i, t = ta; fs, spd, fn, ln = takes[i]
            v = fn(min(t, ln)).get("root_" + key, 0.0)
        if root_base: v += root_base(f)[ROOT.index(key)]
        return v
    bake(proot, "location", 0, lambda f: rootv(f, "x"), f0, f1)
    bake(proot, "location", 1, lambda f: rootv(f, "y"), f0, f1)
    bake(proot, "rotation_euler", 2, lambda f: rad(rootv(f, "yaw")), f0, f1)
def hit_frame(take, t_hit):
    fs, spd = take[0], take[1]
    return fs + round(t_hit / spd * FPS)
def sector_mesh(name, a0, a1, r0, r1, segs=10):
    me = bpy.data.meshes.new(name); bm = bmesh.new(); vs = []
    for i in range(segs + 1):
        a = rad(a0 + (a1 - a0) * i / segs)
        vs.append((bm.verts.new((math.sin(a) * r0, math.cos(a) * r0, 0)), bm.verts.new((math.sin(a) * r1, math.cos(a) * r1, 0))))
    for i in range(segs):
        bm.faces.new((vs[i][0], vs[i][1], vs[i + 1][1], vs[i + 1][0]))
    bm.to_mesh(me); bm.free(); return me
def slash(prefix, f0, frames, center, a0, a1, r0, r1, rgb=(1.0, 1.0, 1.0, 1), strength=7.0, n=9, fade=7, tilt=0.0, yaw=0.0, a_peak=0.95):
    strength = min(strength, 4.5) * SLASH_GAIN; a_peak = min(a_peak, 0.9)
    """a crescent swept from a0 to a1 (degrees, 0 = +Y forward, + = toward +X) over `frames`, each slice fading after"""
    M = emit_mat(f"FX_Slash_{prefix}", rgb, strength)
    obs = []
    for i in range(n):
        aa, bb = a0 + (a1 - a0) * i / n, a0 + (a1 - a0) * (i + 1) / n
        ob = fxobj(f"{prefix}{i}", sector_mesh(f"{prefix}M{i}", aa, bb, r0 + (r1 - r0) * 0.15 * (1 - abs(i - n / 2) / (n / 2)), r1, 3), M)
        ob.location = Vector(center); ob.rotation_euler = (rad(tilt), 0, rad(yaw)); ob.visible_shadow = False
        fi = f0 + round(frames * i / n)
        key_scale(ob, 1, 0); key_scale(ob, fi - 1, 0); key_scale(ob, fi, 1.0); key_scale(ob, fi + fade, 1.0); key_scale(ob, fi + fade + 1, 0)
        key_color(ob, fi, (1, 1, 1, a_peak)); key_color(ob, fi + fade, (1, 1, 1, 0))
        obs.append(ob)
    return obs
def hitfx(prefix, f, p, cam, dmg, col_hex="ffd23c", extra=None):
    flash_fx(prefix + "Fl", f, p, (1.0, 0.9, 0.6, 1), 2.2, 14, 5)
    for k in range(6):
        spark(f"{prefix}Sp{k}", f, p, Vector((random.uniform(-6, 6), random.uniform(2, 8), random.uniform(2, 8))), 9, (1.0, 0.85, 0.5, 1), 12)
    number(prefix + "N", str(dmg), f + 1, p + Vector((0, 0, 4.5)), cam, col_hex, 2.5, 26, 2.2)
    if extra: text_tag(prefix + "T", extra, f + 3, p + Vector((0, 0, 8.0)), cam, "ffd23c", 40, 1.0)
def raptor_track(f0, f1, keys, lean_keys=None):
    """raptor root y / x over frames: keys [(frame, (x, y))] smoothstep; lean_keys [(frame, deg)] torso lean"""
    def pos(f):
        if f <= keys[0][0]: return keys[0][1]
        for (a, pa), (b, pb) in zip(keys, keys[1:]):
            if f <= b:
                u = sstep(a, b, f); return (pa[0] + (pb[0] - pa[0]) * u, pa[1] + (pb[1] - pa[1]) * u)
        return keys[-1][1]
    bake(rroot, "location", 0, lambda f: pos(f)[0], f0, f1)
    bake(rroot, "location", 1, lambda f: pos(f)[1], f0, f1)
    lk = lean_keys or [(f0, 0)]
    r_idle(f0, f1, lean=lambda f: sum(d * pulse(f, fr, 1, 7) for fr, d in lk), head=lambda f: sum(-d * 0.8 * pulse(f, fr, 1, 7) for fr, d in lk))
def pov_cam(name, follow_y=lambda f: 0.0, side=7.0, back=44.0, up=31.0, ahead=26.0, lens=32):
    c = mk_cam(name, lens)
    return c, (lambda f: Vector((side, follow_y(f) - back, up))), (lambda f: Vector((0, follow_y(f) + ahead, 4)))
def keyed_cam(cam, f0, f1, loc_fn, tgt_fn, shake=None):
    for f in range(f0, f1 + 1):
        loc = loc_fn(f); tgt = tgt_fn(f)
        if shake:
            a = shake(f); loc = loc + Vector((math.sin(f * 7.1) * a, math.sin(f * 5.3 + 1) * a, math.sin(f * 9.7 + 2) * a))
        cam.location = loc; cam.rotation_euler = (tgt - loc).to_track_quat('-Z', 'Y').to_euler()
        cam.keyframe_insert("location", frame=f); cam.keyframe_insert("rotation_euler", frame=f)
def smooth_follow(f, frames_vals):
    """frames_vals [(f, v)] smoothstep"""
    if f <= frames_vals[0][0]: return frames_vals[0][1]
    for (a, va), (b, vb) in zip(frames_vals, frames_vals[1:]):
        if f <= b: return va + (vb - va) * sstep(a, b, f)
    return frames_vals[-1][1]
CHEST = 6.0
SLASH_GAIN = 1.0  # the Teno's chest (y) at rest; distances in the labels are measured from here
# ---- Teno parts v0.2 additions (append-only): claw tips, segment-follow matrices, jagged bolts
from mathutils import Matrix, Quaternion
def tip_local(arm):
    """the lowest / most forward mesh corner under an arm pivot, in that pivot's space (taken at rest, frame 1)"""
    inv = arm.matrix_world.inverted(); best = None
    for o in [arm] + list(arm.children_recursive):
        if o.type == 'MESH':
            for c in o.bound_box:
                w = o.matrix_world @ Vector(c)
                if best is None or w.z < best[0].z or (abs(w.z - best[0].z) < 0.05 and w.y > best[0].y): best = (w, inv @ w)
    return best[1]
def snout_local(head):
    """the most forward mesh corner under the head pivot, in its space (at rest)"""
    inv = head.matrix_world.inverted(); best = None
    for o in [head] + list(head.children_recursive):
        if o.type == 'MESH':
            for c in o.bound_box:
                w = o.matrix_world @ Vector(c)
                if best is None or w.y > best[0].y: best = (w, inv @ w)
    return best[1]
_segcache = {}
def seg_world(seg, f):
    """world matrix of segment pivot `seg` (a PS key) at frame f (cached)"""
    key = (seg, f)
    if key not in _segcache:
        scn.frame_set(f); bpy.context.view_layer.update()
        for s in PS: _segcache[(s, f)] = PS[s].matrix_world.copy()
        _segcache[("root", f)] = proot.matrix_world.copy()
    return _segcache[key]
def follow_mat(seg, f, rest_world):
    """where a rest-pose world matrix riding on segment `seg` is at frame f"""
    return seg_world(seg, f) @ (PARENT_REST[PS[seg].name].inverted() @ rest_world)
def bolt_pts(a, b, n, jag, seed):
    """n points from a to b with sideways jitter (lightning)"""
    rnd = random.Random(seed); d = b - a; side = d.cross(Vector((0, 0, 1)))
    if side.length < 1e-3: side = Vector((1, 0, 0))
    side.normalize(); up = d.cross(side).normalized()
    pts = []
    for i in range(n):
        u = i / (n - 1); j = jag * math.sin(math.pi * u)
        pts.append(a + d * u + side * rnd.uniform(-j, j) + up * rnd.uniform(-j, j))
    return pts
