# Troodon kit v1.0 - shared animation helpers for the part scenes (after o0_scene + o_troo). Adapted from the Dilo kit
# a_dcommon.py: PS / proot are the Troodon (troo()), p_idle / d_walk drive it.
import bpy, bmesh, math, random
from mathutils import Matrix, Vector

PS, proot = troo()
RS, rroot = raptor()
PZ0, RZ0 = proot.location.z, rroot.location.z

def p_idle(f0, f1, lean=None, neck=None, head=None, jaw=None):
    """breathing + tail sway; extra(f) callables add degrees"""
    bake(PS["Torso"], "rotation_euler", 0, lambda f: rad(0.8 * math.sin(2 * math.pi * f / 48) + (lean(f) if lean else 0)), f0, f1)
    bake(PS["Neck"], "rotation_euler", 0, lambda f: rad(1.2 * math.sin(2 * math.pi * f / 48 - 0.6) + (neck(f) if neck else 0)), f0, f1)
    bake(PS["Head"], "rotation_euler", 0, lambda f: rad(1.0 * math.sin(2 * math.pi * f / 48 - 1.2) + (head(f) if head else 0)), f0, f1)
    if jaw: bake(PS["Jaw"], "rotation_euler", 0, lambda f: rad(jaw(f)), f0, f1)
    idle_tail(PS, f0, f1, amp=0.7)

def p_legs(f0, f1, run=lambda f: 0.0, per=11.0, crouch=lambda f: 0.0):
    """run(f) 0..1 blends a gallop; crouch(f) 0..1 bends the legs"""
    def ph(f): return 2 * math.pi * f / per
    for s, sg in (("L", 0.0), ("R", math.pi)):
        bake(PS["Leg" + s], "rotation_euler", 0, lambda f, sg=sg: rad(34 * math.sin(ph(f) + sg) * run(f) + 26 * crouch(f)), f0, f1)
        bake(PS["Shin" + s], "rotation_euler", 0, lambda f, sg=sg: rad((-40 * max(0.0, -math.cos(ph(f) + sg))) * run(f) - 44 * crouch(f)), f0, f1)
        bake(PS["Foot" + s], "rotation_euler", 0, lambda f, sg=sg: rad(22 * math.sin(ph(f) + sg + 1.0) * run(f) + 20 * crouch(f)), f0, f1)

def r_idle(f0, f1, lean=None, neck=None, head=None, jaw=None, run=None, per=9.0):
    bake(RS["Torso"], "rotation_euler", 0, lambda f: rad(1.0 * math.sin(2 * math.pi * f / 40) + (lean(f) if lean else 0)), f0, f1)
    bake(RS["Neck"], "rotation_euler", 0, lambda f: rad(neck(f) if neck else 0), f0, f1)
    bake(RS["Head"], "rotation_euler", 0, lambda f: rad(1.2 * math.sin(2 * math.pi * f / 40) + (head(f) if head else 0)), f0, f1)
    bake(RS["Jaw"], "rotation_euler", 0, lambda f: rad(-3 + (jaw(f) if jaw else 0)), f0, f1)
    if run:
        def ph(f): return 2 * math.pi * f / per
        for s, sg in (("L", 0.0), ("R", math.pi)):
            bake(RS["Leg" + s], "rotation_euler", 0, lambda f, sg=sg: rad(40 * math.sin(ph(f) + sg) * run(f)), f0, f1)
            bake(RS["Shin" + s], "rotation_euler", 0, lambda f, sg=sg: rad((-45 * max(0.0, -math.cos(ph(f) + sg)) - 8) * run(f)), f0, f1)
            bake(RS["Foot" + s], "rotation_euler", 0, lambda f, sg=sg: rad(28 * math.sin(ph(f) + sg + 1.0) * run(f)), f0, f1)
    idle_tail(RS, f0, f1)

def world_of(local, parent, f=None):
    """world position of a point given in TROO model space (rest), riding on a segment at frame f"""
    if f is not None: scn.frame_set(f)
    rest = PROOT_REST @ Vector(local)
    return parent.matrix_world @ (PARENT_REST[parent.name].inverted() @ rest)
PROOT_REST = proot.matrix_world.copy()
PARENT_REST = {o.name: o.matrix_world.copy() for o in list(PS.values()) + [proot]}

def ring_fx(name, f0, life, center, r0, r1, m, tube=0.08, axis='Z', a0=0.95, rot=None):
    me = torus_mesh(name + "M", 1.0, tube, axis, 48, 8)
    ob = fxobj(name, me, m)
    ob.location = Vector(center)
    if rot is not None: ob.rotation_euler = rot
    key_scale(ob, 1, 0); key_scale(ob, f0 - 1, 0)
    for k in range(life + 1):
        t = k / life; s = r0 + (r1 - r0) * (1 - (1 - t) ** 2.2)
        ob.scale = (s, s, s if axis != 'Z' else 1.0) if axis == 'Z' else (s, s, s)
        ob.keyframe_insert("scale", frame=f0 + k)
        key_color(ob, f0 + k, (1, 1, 1, a0 * (1 - t) ** 1.3))
    key_scale(ob, f0 + life + 1, 0)
    return ob

def disc_fx(name, f0, life, center, r0, r1, m, a0=0.8):
    me = bpy.data.meshes.new(name + "M"); bm = bmesh.new()
    bmesh.ops.create_circle(bm, cap_ends=True, segments=48, radius=1.0)
    bm.to_mesh(me); bm.free()
    ob = fxobj(name, me, m); ob.location = Vector(center)
    key_scale(ob, 1, 0); key_scale(ob, f0 - 1, 0)
    for k in range(life + 1):
        t = k / life; s = r0 + (r1 - r0) * (1 - (1 - t) ** 2)
        key_scale(ob, f0 + k, s); key_color(ob, f0 + k, (1, 1, 1, a0 * (1 - t)))
    key_scale(ob, f0 + life + 1, 0)
    return ob

def flash_fx(name, f, p, rgb, size=2.5, strength=16, life=6):
    fl = fxobj(name, ico_mesh("FlashMesh", 0.35, 2), emit_mat(f"FX_Flash_{name}", rgb, strength))
    fl.location = Vector(p)
    key_scale(fl, 1, 0); key_scale(fl, f - 1, 0); key_scale(fl, f, size); key_scale(fl, f + 2, size * 0.5); key_scale(fl, f + life, 0)
    key_color(fl, f, (1, 1, 1, 1)); key_color(fl, f + life, (1, 1, 1, 0))
    return fl

def point_light(name, p, rgb, keys, parent=None, radius=0.6):
    lt = bpy.data.lights.new(name, 'POINT'); lt.color = rgb; lt.shadow_soft_size = radius
    lo = bpy.data.objects.new(name, lt); fxcol().objects.link(lo)
    if parent: lo.parent = parent
    lo.location = Vector(p)
    for f, e in keys:
        lt.energy = e; lt.keyframe_insert("energy", frame=f)
    return lo

def dup_tree(root, name):
    """copy an empty + its whole subtree as a free-flying world object (for parts that leave the dino)"""
    bpy.context.view_layer.update()
    mw = root.matrix_world.copy()
    new_root = bpy.data.objects.new(name, None); new_root.empty_display_size = 0.2
    fxcol().objects.link(new_root); new_root.matrix_world = mw
    def rec(src, dst):
        for c in src.children:
            cc = c.copy()
            if c.data is not None: cc.data = c.data
            fxcol().objects.link(cc)
            m = c.matrix_world.copy()
            cc.parent = dst; cc.matrix_parent_inverse = Matrix.Identity(4)
            cc.matrix_basis = dst.matrix_world.inverted() @ m
            cc.matrix_world = m
            rec(c, cc)
    rec(root, new_root)
    return new_root

def hide_tree(root, f_hide, f_show=None):
    obs = [root] + list(root.children_recursive)
    for o in obs:
        if o.type in ('MESH', 'CURVE'):
            key_hide(o, 1, False); key_hide(o, f_hide - 1, False); key_hide(o, f_hide, True)
            if f_show: key_hide(o, f_show - 1, True); key_hide(o, f_show, False)

def show_tree(root, f_show, f_hide=None):
    obs = [root] + list(root.children_recursive)
    for o in obs:
        if o.type in ('MESH', 'CURVE'):
            key_hide(o, 1, True); key_hide(o, f_show - 1, True); key_hide(o, f_show, False)
            if f_hide: key_hide(o, f_hide - 1, False); key_hide(o, f_hide, True)

def hooked_curve(name, empties, radius, m, poly=False):
    """a curve whose points follow empties (hook modifiers)"""
    cu = bpy.data.curves.new(name, 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = radius; cu.bevel_resolution = 2
    sp = cu.splines.new('POLY' if poly else 'NURBS'); sp.points.add(len(empties) - 1)
    if not poly: sp.use_endpoint_u = True; sp.order_u = min(3, len(empties))
    for i, e in enumerate(empties):
        sp.points[i].co = (0.0, 0.0, 0.0, 1)     # each point sits on its hook object (hook inverse = identity)
    cu.materials.append(m)
    ob = bpy.data.objects.new(name, cu); fxcol().objects.link(ob); ob.visible_shadow = False
    bpy.context.view_layer.objects.active = ob
    for i, e in enumerate(empties):
        md = ob.modifiers.new(f"Hook{i}", 'HOOK'); md.object = e
        md.vertex_indices_set([i])
    return ob

def text_tag(name, text, f, base, cam, rgb_hex="ffffff", life=48, size=1.4, back_hex="0b0b12"):
    """a camera-facing word on a dark backing plate (BLINDED / SLOWED style)"""
    e = bpy.data.objects.new(name, None); fxcol().objects.link(e)
    c = e.constraints.new('TRACK_TO'); c.target = cam; c.track_axis = 'TRACK_Z'; c.up_axis = 'UP_Y'
    mt = kmat(f"FX_Tag_{rgb_hex}", rgb_hex, 0.0, 0.4, 1.4); mb = kmat(f"FX_TagBack_{back_hex}", back_hex, 0.0, 0.7)
    cu = bpy.data.curves.new(name + "T", 'FONT'); cu.body = text; cu.align_x = 'CENTER'; cu.align_y = 'CENTER'
    cu.size = size; cu.extrude = 0.05
    t = bpy.data.objects.new(name + "T", cu); t.data.materials.append(mt); fxcol().objects.link(t); t.parent = e; t.visible_shadow = False
    w = 0.62 * size * len(text) + 0.8
    bk = fxobj(name + "B", bpy.data.meshes.new(name + "BM"), mb, e)
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts: v.co.x *= w; v.co.y *= size * 1.25; v.co.z *= 0.06
    bm.to_mesh(bk.data); bm.free(); bk.location = (0, 0, -0.08)
    key_scale(e, 1, 0); key_scale(e, f, 0); key_scale(e, f + 3, 1.25); key_scale(e, f + 6, 1.0)
    key_scale(e, f + life - 5, 1.0); key_scale(e, f + life, 0)
    key_loc(e, f, Vector(base)); key_loc(e, f + life, Vector(base) + Vector((0, 0, 0.6)))
    return e

def speed_lines(prefix, f0, f1, center_fn, n=3, spread=(2.5, 6), zr=(2, 14), dir_axis='Y'):
    M = emit_mat("FX_SpeedLine", (1.0, 1.0, 1.0, 1), 2.5)
    me = bpy.data.meshes.get("SpeedLineMesh")
    if not me:
        me = bpy.data.meshes.new("SpeedLineMesh"); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
        for v in bm.verts: v.co.x *= 0.05; v.co.z *= 0.05; v.co.y *= 5.0
        bm.to_mesh(me); bm.free()
    for f in range(f0, f1):
        c = center_fn(f)
        for k in range(n):
            ln = fxobj(f"{prefix}{f}_{k}", me, M)
            side = random.choice((-1, 1))
            ln.location = c + Vector((side * random.uniform(*spread), random.uniform(-3, 5), random.uniform(*zr)))
            if dir_axis == 'Z': ln.rotation_euler.x = math.pi / 2
            key_scale(ln, 1, 0); key_scale(ln, f - 1, 0); key_scale(ln, f, 1.0); key_scale(ln, f + 5, (0.6, 1.4, 0.6)); key_scale(ln, f + 6, 0)
            key_color(ln, f, (1, 1, 1, 0.55)); key_color(ln, f + 5, (1, 1, 1, 0))

def keyed_curve(name, pts_fn, f0, f1, radius, m, n=3, step=1):
    """a curve whose n points are keyframed each frame from pts_fn(f) -> [Vector] (world space)"""
    cu = bpy.data.curves.new(name, 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = radius; cu.bevel_resolution = 2
    cu.resolution_u = 8
    sp = cu.splines.new('NURBS'); sp.points.add(n - 1); sp.use_endpoint_u = True; sp.order_u = min(3, n)
    cu.materials.append(m)
    ob = bpy.data.objects.new(name, cu); fxcol().objects.link(ob); ob.visible_shadow = False
    for f in range(f0, f1 + 1, step):
        pts = pts_fn(f)
        for i in range(n):
            p = pts[i]; sp.points[i].co = (p.x, p.y, p.z, 1)
            sp.points[i].keyframe_insert("co", frame=f)
    return ob

# remember the rest matrix of every kit object too (world_of works on any of them)
_orig_build_all = build_all
def build_all():
    k = _orig_build_all()
    bpy.context.view_layer.update()
    for o in bpy.data.collections["TROO"].all_objects:
        PARENT_REST[o.name] = o.matrix_world.copy()
    return k

def d_walk(f0, f1, run=lambda f: 0.0, per=14.0, crouch=lambda f: 0.0, arms=lambda f: 0.0, arm_swing=1.0):
    """biped gait for the Troodon: run(f) 0..1, crouch(f) 0..1 bends the legs, arms(f) degrees raises both arms forward"""
    def ph(f): return 2 * math.pi * f / per
    for s, sg in (("L", 0.0), ("R", math.pi)):
        bake(PS["Leg" + s], "rotation_euler", 0, lambda f, sg=sg: rad(30 * math.sin(ph(f) + sg) * run(f) + 22 * crouch(f)), f0, f1)
        bake(PS["Shin" + s], "rotation_euler", 0, lambda f, sg=sg: rad((-38 * max(0.0, -math.cos(ph(f) + sg))) * run(f) - 40 * crouch(f)), f0, f1)
        bake(PS["Foot" + s], "rotation_euler", 0, lambda f, sg=sg: rad(20 * math.sin(ph(f) + sg + 1.0) * run(f) + 18 * crouch(f)), f0, f1)
        bake(PS["Arm" + s], "rotation_euler", 0, lambda f, sg=sg: rad(10 * arm_swing * math.sin(ph(f) + sg + math.pi) * run(f) + arms(f)
                                                                    + 1.5 * math.sin(2 * math.pi * f / 48)), f0, f1)

KIT_PREFIX = {"omender": "OM_", "olantern": "OL_", "osapwall": "OS_", "oshed": "OF_", "oportal": "OP_", "obloom": "OB_",
              "oburst": "OU_", "odome": "OD_", "osleep": "OZ_", "osentry": "OT_"}
def show_only(*keys):
    """a part scene shows only its own part (in game up to 4 button parts + the Bloom Tank ride at once)"""
    keep = tuple(KIT_PREFIX[k] for k in keys)
    for o in list(bpy.data.collections["TROO"].all_objects):   # snapshot: hide_viewport rebuilds the all_objects cache
        p = o.name[:3]
        if p in KIT_PREFIX.values() and not o.name.startswith(keep):
            o.hide_render = True; o.hide_viewport = True

# camera Euler unwrap: to_track_quat().to_euler() can jump +-360 deg between frames (orbit past 180 deg), which motion
# blur smears into a whole-frame ghost (kit orbit f60). Wrap cam_path and unwrap each rotation key against the previous.
_orig_cam_path = cam_path
def cam_path(ob, keys, frames, shake_fn=None, follow=None):
    _orig_cam_path(ob, keys, frames, shake_fn, follow)
    ad = ob.animation_data
    if not (ad and ad.action): return
    fcs = [fc for fc in getattr(ad.action, "fcurves", []) if fc.data_path == "rotation_euler"]
    if not fcs:
        try:
            for layer in ad.action.layers:
                for strip in layer.strips:
                    for bag in strip.channelbags:
                        fcs += [fc for fc in bag.fcurves if fc.data_path == "rotation_euler"]
        except Exception: pass
    for fc in fcs:
        kp = sorted(fc.keyframe_points, key=lambda k: k.co.x)
        for a, b in zip(kp, kp[1:]):
            while b.co.y - a.co.y > math.pi: b.co.y -= 2 * math.pi
            while b.co.y - a.co.y < -math.pi: b.co.y += 2 * math.pi
        fc.update()

def ghost_mesh(name, f, m):
    """one mesh: every visible TROO body / kit mesh as it stands at frame f (world space), for afterimages"""
    import bmesh as _bm
    scn.frame_set(f); bpy.context.view_layer.update()
    bm = _bm.new()
    for o in [o for o in bpy.data.collections["TROO"].all_objects if o.type == 'MESH' and not o.hide_render]:
        tmp = _bm.new(); tmp.from_mesh(o.data)
        _bm.ops.transform(tmp, matrix=o.matrix_world, verts=tmp.verts)
        me_t = bpy.data.meshes.new("_gtmp"); tmp.to_mesh(me_t); tmp.free()
        bm.from_mesh(me_t); bpy.data.meshes.remove(me_t)
    me = bpy.data.meshes.new(name + "M"); bm.to_mesh(me); bm.free()
    return fxobj(name, me, m)

def keyed_world(ob, f, p):
    ob.location = Vector(p); ob.keyframe_insert("location", frame=f)

def local_rot(ob, axis, fn, f0, f1):
    """rotate an object about its OWN rest axis ('X' / 'Y' / 'Z') by fn(f) degrees (keys all three Euler channels)"""
    base = ob.matrix_basis.to_3x3().copy(); prev = ob.rotation_euler.copy()
    for f in range(f0, f1 + 1):
        e = (base @ Matrix.Rotation(rad(fn(f)), 3, axis)).to_euler('XYZ', prev)
        ob.rotation_euler = e; ob.keyframe_insert("rotation_euler", frame=f); prev = e

# ---------- Troodon kit extras ----------
def glob(name, f0, f1, pos_fn, rgb, size=0.35, strength=10, trail=3):
    """a glowing venom glob flying along pos_fn(f) from f0 to f1 (visible only then), with a short fading trail"""
    M = emit_mat(f"FX_Glob_{name}", rgb, strength)
    obs = []
    for k in range(trail + 1):
        g = fxobj(f"{name}_t{k}", ico_mesh(f"GlobMesh{k}", size * (1 - 0.22 * k), 2), M)
        key_scale(g, 1, 0); key_scale(g, f0 - 1, 0)
        for f in range(f0, f1 + 1):
            keyed_world(g, f, pos_fn(max(f0, f - k)) if k else pos_fn(f))
            key_scale(g, f, 1.0); key_color(g, f, (1, 1, 1, 1.0 - 0.25 * k))
        key_scale(g, f1 + 1, 0)
        obs.append(g)
    return obs

def arc_pts(t, a, b, h):
    """a point on a lob from a to b, t 0..1, h = height above the straight line at the middle"""
    p = Vector(a).lerp(Vector(b), t)
    return p + Vector((0, 0, 4 * h * t * (1 - t)))

def arc_curve(name, R, a0, a1, m, bevel=0.05, n=28):
    """an open arc of radius R in the XY plane from angle a0 to a1 (degrees, 0 = +Y, positive toward +X), as a curve object"""
    cu = bpy.data.curves.new(name, 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = bevel; cu.bevel_resolution = 2
    sp = cu.splines.new('POLY'); sp.points.add(n - 1)
    for i in range(n):
        a = math.radians(a0 + (a1 - a0) * i / (n - 1))
        sp.points[i].co = (math.sin(a) * R, math.cos(a) * R, 0.0, 1)
    cu.materials.append(m)
    ob = bpy.data.objects.new(name, cu); fxcol().objects.link(ob); ob.visible_shadow = False
    return ob

def fan_mesh(name, R, a0, a1, n=24):
    """a flat pie slice in the XY plane (0 = +Y), radius R"""
    me = bpy.data.meshes.new(name); bm = bmesh.new()
    c = bm.verts.new((0, 0, 0))
    vs = [bm.verts.new((math.sin(math.radians(a0 + (a1 - a0) * i / n)) * R, math.cos(math.radians(a0 + (a1 - a0) * i / n)) * R, 0)) for i in range(n + 1)]
    for i in range(n): bm.faces.new((c, vs[i], vs[i + 1]))
    bm.to_mesh(me); bm.free()
    return me

def glow_pulse(m, f0, f1, base=2.5, amp=8.0, keys=()):
    """emission keys: base everywhere, +amp pulses at the given (frame, rise, decay) keys"""
    for f in range(f0, f1 + 1):
        mkey(m, f, base + sum(amp * pulse(f, t, r, d) for t, r, d in keys))

def no_hooks(f0, f1):
    for f in range(f0, f1 + 1):
        skey("r_glow", f, 0.0); skey("r_cloak", f, 0.0); skey("t_anim", f, f / 24.0); skey("p_flash", f, 0.0); skey("p_stun", f, 0.0)

# ---------- Troodon kit extras (v1.0 scenes) ----------
def fly_copy(rig, name, f_off, f_on=None):
    """a free-flying copy of a kit rig (hidden until f_off), the rig itself hidden from f_off (until f_on)"""
    fly = dup_tree(rig, name)
    hide_tree(rig, f_off, f_on)
    show_tree(fly, f_off, f_on)
    return fly

def stand_in(name, loc, rz_deg):
    """a still copy of the Raptor as an extra target"""
    bpy.context.view_layer.update()
    st = dup_tree(rroot, name)
    st.location = Vector(loc); st.rotation_euler = (0, 0, rad(rz_deg))
    return st

def spin_child(fly, prefix, axis_idx, deg_per_f, f0, f1):
    """spin the copied child whose name starts with prefix (a rotor inside a fly_copy)"""
    for c in fly.children_recursive:
        if c.name.startswith(prefix):
            bake(c, "rotation_euler", axis_idx, lambda f: rad(deg_per_f * f), f0, f1)
            return c
    return None

def zzz(prefix, f0, f1, base_fn, cam, rgb_hex="b88cff"):
    """sleep letters rising one after another over a sleeper"""
    k = 0
    for f in range(f0, f1 - 20, 12):
        text_tag(f"{prefix}{k}", "Z" if k % 2 else "z", f, base_fn(f) + Vector((0.6 * (k % 3) - 0.6, 0, 0)), cam, rgb_hex, 22, 0.8 + 0.25 * (k % 3))
        k += 1
