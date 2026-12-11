# Troodon Rework films v0.1 (MDA-651) - shared helpers for the 7 effects films. exec'd after o0_scene + o_troo + a_ocommon
# (Troodon Kit v1.0 pipeline, C:/Users/Kepu_/Videos/MDA_TrooKit). Kepu 2026-12-11 14:53 picks on
# docs/mockups/troodon_vfx_v0.1.html: Lantern A Tesla tower, Sap B Resin crystal, Portal B Space tear, Bloom Tank B Bubbling
# pool, Burst A Giant flower, Sleep A Dream mist, Sentry C Laser sentry; each on the animation he picked (14:30).
# The body: troo_rw_tracks.json = the mockup's own pose, frame by frame (24 fps, exported from the page with Playwright):
# per frame the 17 joint angles [p, y, r] (TrooPose's joint frames) and the root position. Mapping (checked on the rig):
# mockup / Roblox model space (front -Z, up +Y, the "L" segments at +X) -> Blender (front +Y, up +Z): Bv(x, y, z) = (x, -z, y);
# a joint pose Rz(p) Ry(y) Rx(r) in the joint frame (joint Z = model +X, joint X = model front) -> Rx(p) Rz(y) Ry(r) here,
# applied on each TROO_<segment>'s rest basis. Joints -> segments: RootJoint Torso, Knee* Shin*, Ankle* Foot*, others same name.
# Timing: film frame = PRE + 1 + t x 24 (t = the mockup / server seconds from the press); PRE frames of idle first.
import bpy, bmesh, json, math, random
from mathutils import Vector, Matrix, Quaternion
TRK = json.load(open(D + "troo_rw_tracks.json"))
PRE = 12
def FT(t): return int(round(PRE + 1 + t * 24))
def Bv(x, y, z): return Vector((x, -z, y))
JSEG = {"RootJoint": "Torso", "Neck": "Neck", "Head": "Head", "Jaw": "Jaw", "ArmL": "ArmL", "ArmR": "ArmR", "Tail1": "Tail1",
        "Tail2": "Tail2", "Tail3": "Tail3", "Tail4": "Tail4", "Tail5": "Tail5", "LegL": "LegL", "LegR": "LegR", "KneeL": "ShinL",
        "KneeR": "ShinR", "AnkleL": "FootL", "AnkleR": "FootR"}
def apply_track(tid, f1):
    tr = TRK["tracks"][tid]; J = TRK["joints"]; frames = tr["frames"]
    rest = {s: PS[s].matrix_basis.copy() for s in set(JSEG.values())}
    prev = {s: PS[s].rotation_euler.copy() for s in rest}
    for f in range(1, f1 + 1):
        i = f - PRE - 1; idle = i < 0 or i >= len(frames); fr = frames[max(0, min(len(frames) - 1, i))]
        for j, (p, y, r) in zip(J, fr["A"]):
            s = JSEG[j]; ob = PS[s]
            if idle and s == "Torso": p += 0.8 * math.sin(2 * math.pi * f / 48)
            if idle and s.startswith("Tail"): y += 2.0 * math.sin(2 * math.pi * f / 60 - int(s[-1]) * 0.6)
            R = Matrix.Rotation(rad(p), 4, 'X') @ Matrix.Rotation(rad(y), 4, 'Z') @ Matrix.Rotation(rad(r), 4, 'Y')
            e = (rest[s] @ R).to_euler('XYZ', prev[s]); ob.rotation_euler = e; ob.keyframe_insert("rotation_euler", frame=f); prev[s] = e
        x, yy, z = fr["pos"]; proot.location = Bv(x, yy, z); proot.keyframe_insert("location", frame=f)
    return len(frames)
def wpos(name, f):
    scn.frame_set(f); bpy.context.view_layer.update(); return O[name].matrix_world.translation.copy()
def hands(f): return wpos("TROO_ArmL_hand", f).lerp(wpos("TROO_ArmR_hand", f), 0.5)

# ---------- targets (mockup layout): enemies at Bv(0,_,-44) / (-14,_,-60) / (13,_,-66), the squadmate at (-22,_,-22) ----------
EN = [Bv(0, 0, -44), Bv(-14, 0, -60), Bv(13, 0, -66)]
ALLYP = Bv(-22, 0, -22)
def targets(n=1, ally=False):
    rroot.location = (EN[0].x, EN[0].y, RZ0); rroot.rotation_euler.z = rad(180)
    st = [rroot]
    for i in range(1, n):
        st.append(stand_in(f"RW_Raptor{i}", (EN[i].x, EN[i].y, RZ0), 180 + (20 if i == 1 else -15)))
    al = None
    if ally:
        al = stand_in("RW_Ally", (ALLYP.x, ALLYP.y, RZ0), 150)
        rg = fxobj("RW_AllyRing", torus_mesh("RWAllyRingM", 1.0, 0.06, 'Z', 48, 6), emit_mat("FX_AllyBlue", (0.25, 0.6, 1.0, 1), 3.0))
        rg.location = ALLYP + Vector((0, 0, 0.15)); rg.scale = (5.2, 5.2, 1.0)
    return st, al
def chest(i): return EN[i] + Vector((0, 0, RZ0 + 1.8))
def headtop(i): return EN[i] + Vector((0, -1.5, RZ0 + 6.2))
def jolt(ob, frames_amp):
    """a hit flinch on a stand-in raptor (it has no rig of its own): a quick pitch back, damped"""
    base = ob.rotation_euler.x
    for f in range(1, scn.frame_end + 1):
        a = 0.0
        for f0, amp in frames_amp:
            u = f - f0
            if u >= 0: a += amp * math.exp(-u / 5.0) * math.sin(u * 0.9)
        ob.rotation_euler.x = base + rad(a); ob.keyframe_insert("rotation_euler", index=0, frame=f)

# ---------- meshes for camera-facing sprites (XY plane: TRACK_TO with +Z to the camera) ----------
def _poly_mesh(name, pts):
    me = bpy.data.meshes.get(name)
    if me: return me
    me = bpy.data.meshes.new(name); bm = bmesh.new(); vs = [bm.verts.new((x, y, 0)) for x, y in pts]; bm.faces.new(vs); bm.to_mesh(me); bm.free(); return me
def star_mesh(): return _poly_mesh("RW_StarM", [((0.5 if i % 2 == 0 else 0.12) * math.cos(i * math.pi / 4 + math.pi / 2), (0.5 if i % 2 == 0 else 0.12) * math.sin(i * math.pi / 4 + math.pi / 2)) for i in range(8)])
def plus_mesh():
    me = bpy.data.meshes.get("RW_PlusM")
    if me: return me
    me = bpy.data.meshes.new("RW_PlusM"); bm = bmesh.new()
    for w, h in ((0.16, 0.5), (0.5, 0.16)):
        vs = [bm.verts.new(p) for p in ((-w, -h, 0), (w, -h, 0), (w, h, 0), (-w, h, 0))]; bm.faces.new(vs)
    bm.to_mesh(me); bm.free(); return me
def hex_ring_mesh():
    me = bpy.data.meshes.get("RW_HexRingM")
    if me: return me
    me = bpy.data.meshes.new("RW_HexRingM"); bm = bmesh.new(); o = []; i = []
    for k in range(6):
        a = k * math.pi / 3; o.append(bm.verts.new((math.cos(a) * 0.5, math.sin(a) * 0.5, 0))); i.append(bm.verts.new((math.cos(a) * 0.42, math.sin(a) * 0.42, 0)))
    for k in range(6): bm.faces.new((o[k], o[(k + 1) % 6], i[(k + 1) % 6], i[k]))
    bm.to_mesh(me); bm.free(); return me
def plane_mesh(name, w, h):
    return _poly_mesh(name, [(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)])
CAMT = [None]
def face_cam(ob):
    if CAMT[0] is None: return ob
    c = ob.constraints.new('TRACK_TO'); c.target = CAMT[0]; c.track_axis = 'TRACK_Z'; c.up_axis = 'UP_Y'; return ob
def unit_cyl():
    me = bpy.data.meshes.get("RW_CylM")
    if me: return me
    me = bpy.data.meshes.new("RW_CylM"); bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=False, segments=10, radius1=1.0, radius2=1.0, depth=1.0)
    bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=Matrix.Rotation(math.radians(90), 3, 'X'))  # along Y
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    return me

# ---------- particles: a ParticleEmitter baked into keyed objects (closed form, as the page) ----------
_pn = [0]
def pfx(name, spec):
    """spec: fb (burst frame) + n, or f0 / f1 / rate (per s); life (s pair); o (Vector or fn(frame, i, r)); dir (Vector or fn) +
    cone, or a random sphere (up: >0 only upper half; flat: near-horizontal); spd; g; drag; acc; swirl {c, w, r0, r1};
    s0 / s1 (size); a0 (alpha); mesh ('ico' / 'star' / 'plus' / 'hexr' / 'spark' / 'puff'); m (material) or rgb + strength;
    sprite (face the camera); floor; spin; step (key every n frames)"""
    rng = random.Random(spec.get("seed", 1))
    life = spec.get("life", (0.6, 1.0)); spd = spec.get("spd", (4, 8)); step = spec.get("step", 1)
    if spec.get("m") is not None: M = spec["m"]
    elif spec.get("mesh") == "puff": M = smoke_mat()
    else: M = emit_mat(f"FX_P_{name}", spec.get("rgb", (1, 1, 1, 1)), spec.get("strength", 8))
    kind = spec.get("mesh", "ico")
    me = {"ico": lambda: ico_mesh("RW_PIco", 0.5, 1), "puff": lambda: ico_mesh("PuffMesh", 0.5, 2), "star": star_mesh, "plus": plus_mesh,
          "hexr": hex_ring_mesh, "spark": streak_mesh}[kind]()
    spawns = []
    if "fb" in spec:
        for i in range(spec["n"]): spawns.append(spec["fb"] + (int(rng.random() * spec.get("stagger", 0) * 24) if spec.get("stagger") else 0))
    else:
        k = 0; f = float(spec["f0"])
        while f <= spec["f1"]: spawns.append(int(round(f))); k += 1; f = spec["f0"] + k * 24.0 / spec["rate"]
    obs = []
    for i, fs in enumerate(spawns):
        r = [rng.random() for _ in range(12)]
        L = max(2, int(round((life[0] + (life[1] - life[0]) * r[0]) * 24)))
        o0 = spec["o"](fs, i, r) if callable(spec["o"]) else Vector(spec["o"])
        if o0 is None: continue
        if spec.get("dir") is not None:
            d = (spec["dir"](fs, i, r) if callable(spec["dir"]) else Vector(spec["dir"])).copy(); c = spec.get("cone", 0)
            d += Vector(((r[1] - 0.5) * c, (r[2] - 0.5) * c, (r[3] - 0.5) * c))
        else:
            a = r[1] * 2 * math.pi
            if spec.get("flat"): d = Vector((math.cos(a), math.sin(a), (r[2] - 0.5) * 0.3))
            else:
                z = r[2] * 2 - 1
                if spec.get("up"): z = abs(z) * spec["up"]
                s = math.sqrt(max(0.0, 1 - z * z)); d = Vector((s * math.cos(a), s * math.sin(a), z))
        d = d.normalized() if d.length > 1e-6 else Vector((0, 0, 1))
        sp = spd[0] + (spd[1] - spd[0]) * r[4]; dr = spec.get("drag", 0.0)
        _pn[0] += 1
        ob = fxobj(f"{name}_{i}", me, M)
        if spec.get("sprite"): face_cam(ob)
        else: ob.rotation_euler = (r[5] * 6, r[6] * 6, r[7] * 6)
        key_scale(ob, 1, 0); key_scale(ob, max(1, fs - 1), 0)
        sz0 = spec.get("s0", 1.0) * (0.75 + 0.5 * r[8]); sz1 = spec.get("s1", spec.get("s0", 1.0)) * (0.75 + 0.5 * r[8])
        for k in list(range(0, L + 1, step)) + ([L] if L % step else []):
            u = k / 24.0; q = k / L
            trav = (1 - math.exp(-dr * u)) / dr if dr > 0 else u
            p = o0 + d * sp * trav
            if spec.get("g"): p.z -= 0.5 * spec["g"] * u * u
            if spec.get("acc") is not None: p += Vector(spec["acc"]) * (0.5 * u * u)
            if spec.get("swirl"):
                sw = spec["swirl"]; ang = sw["w"] * u + r[9] * 6.28; rr = sw["r0"] + (sw["r1"] - sw["r0"]) * q
                p = Vector((sw["c"].x + math.cos(ang) * rr, sw["c"].y + math.sin(ang) * rr, p.z))
            if spec.get("floor") is not None and p.z < spec["floor"]: p.z = spec["floor"]
            ob.location = p; ob.keyframe_insert("location", frame=fs + k)
            if kind == "spark":
                v = d * sp * math.exp(-dr * u) - Vector((0, 0, spec.get("g", 0) * u))
                if v.length > 1e-4:
                    ob.rotation_mode = 'QUATERNION'; ob.rotation_quaternion = v.normalized().to_track_quat('Y', 'Z'); ob.keyframe_insert("rotation_quaternion", frame=fs + k)
            s = sz0 + (sz1 - sz0) * q
            key_scale(ob, fs + k, (s, s * (1.0 + min(3.0, sp * 0.06)) if kind == "spark" else s, s) if kind == "spark" else s)
            a = spec.get("a0", 1.0) * (min(1.0, q / spec["fadein"]) if spec.get("fadein") else 1.0) * (1 - q ** spec.get("fadepow", 1.5))
            key_color(ob, fs + k, (1, 1, 1, max(0.0, a)) if kind != "puff" else (spec["rgb"][0], spec["rgb"][1], spec["rgb"][2], max(0.0, a)))
        key_scale(ob, fs + L + 1, 0)
        obs.append(ob)
    return obs
# a beam (Beam / Neon cylinder) between two moving points: ends(f) -> (a, b) or None
def beam(name, f0, f1, ends, w, m, alpha=lambda f: 1.0):
    ob = fxobj(name, unit_cyl(), m); ob.rotation_mode = 'QUATERNION'
    key_scale(ob, 1, 0); key_scale(ob, max(1, f0 - 1), 0)
    for f in range(f0, f1 + 1):
        e = ends(f)
        if e is None: key_scale(ob, f, 0); continue
        a, b = Vector(e[0]), Vector(e[1]); d = b - a
        if d.length < 1e-4: key_scale(ob, f, 0); continue
        ob.location = (a + b) / 2; ob.keyframe_insert("location", frame=f)
        ob.rotation_quaternion = d.normalized().to_track_quat('Y', 'Z'); ob.keyframe_insert("rotation_quaternion", frame=f)
        ww = w(f) if callable(w) else w
        ob.scale = (ww, d.length, ww); ob.keyframe_insert("scale", frame=f); key_color(ob, f, (1, 1, 1, max(0.0, alpha(f))))
    key_scale(ob, f1 + 1, 0)
    return ob
def jag_pts(a, b, n, jit, rng, branch_bias=1.0):
    pts = [Vector(a)]
    for i in range(1, n):
        p = Vector(a).lerp(Vector(b), i / n); k = math.sin(math.pi * i / n) * jit
        pts.append(p + Vector(((rng.random() - 0.5) * k, (rng.random() - 0.5) * k, (rng.random() - 0.5) * k)))
    pts.append(Vector(b)); return pts
def fork_bolts(name, f0, f1, ends, m, radius=0.16, n=10, jit=2.2, branches=3, every=1, seed=1):
    """bolt_flipbook with side branches: a new jagged bolt every frame plus branches off it"""
    rng = random.Random(seed); out = []
    for f in range(f0, f1 + 1, every):
        e = ends(f)
        if e is None: continue
        pts = jag_pts(e[0], e[1], n, jit, rng)
        obs = [bolt_curve(f"{name}_{f}", pts, radius, m)]
        for k in range(branches):
            i = 1 + int(rng.random() * (n - 2)); d = Vector(((rng.random() - 0.5), (rng.random() - 0.5), (rng.random() - 0.2))) * jit * 1.8
            obs.append(bolt_curve(f"{name}_{f}b{k}", jag_pts(pts[i], pts[i] + d, 4, jit * 0.5, rng), radius * 0.5, m))
        for ob in obs:
            key_hide(ob, 1, True); key_hide(ob, max(1, f - 1), True); key_hide(ob, f, False); key_hide(ob, f + every, True)
        out += obs
    return out
def keyed_obj(name, me, m, frames, fn):
    """an object keyed per frame: fn(f) -> (loc, scale(3), alpha, rot_euler or None) or None (hidden)"""
    ob = fxobj(name, me, m)
    for f in frames:
        v = fn(f)
        if v is None: key_scale(ob, f, 0); continue
        loc, sc, a, rot = v
        ob.location = loc; ob.keyframe_insert("location", frame=f)
        ob.scale = sc; ob.keyframe_insert("scale", frame=f); key_color(ob, f, (1, 1, 1, max(0.0, a)))
        if rot is not None: ob.rotation_euler = rot; ob.keyframe_insert("rotation_euler", frame=f)
    return ob
def disc_mesh(name, r=1.0, segs=64):
    me = bpy.data.meshes.get(name)
    if me: return me
    me = bpy.data.meshes.new(name); bm = bmesh.new(); bmesh.ops.create_circle(bm, cap_ends=True, segments=segs, radius=r); bm.to_mesh(me); bm.free(); return me
def glass_mat(name, rgb, alpha, emit, rough=0.12):
    """a see-through material whose colour and alpha follow the object's colour (key_color), with a soft glow"""
    m = bpy.data.materials.get(name)
    if m: return m
    m = bpy.data.materials.new(name); m.use_nodes = True; m.surface_render_method = 'BLENDED'
    N = m.node_tree.nodes; L = m.node_tree.links; b = N["Principled BSDF"]
    b.inputs["Roughness"].default_value = rough; b.inputs["Base Color"].default_value = rgb
    b.inputs["Emission Color"].default_value = rgb; b.inputs["Emission Strength"].default_value = emit
    oi = N.new("ShaderNodeObjectInfo"); mu = N.new("ShaderNodeMath"); mu.operation = 'MULTIPLY'; mu.inputs[1].default_value = alpha
    L.new(oi.outputs["Alpha"], mu.inputs[0]); L.new(mu.outputs[0], b.inputs["Alpha"])
    return m
def ease_out(u): u = max(0.0, min(1.0, u)); return 1 - (1 - u) ** 3
def back(u, c=1.9): u = max(0.0, min(1.0, u)); return 1 + (c + 1) * (u - 1) ** 3 + c * (u - 1) ** 2
def zletter(name, f, p, cam, size=1.4, life=30, rise=5.0, rgb_hex="e8dcff"):
    e = bpy.data.objects.new(name, None); fxcol().objects.link(e)
    c = e.constraints.new('TRACK_TO'); c.target = cam; c.track_axis = 'TRACK_Z'; c.up_axis = 'UP_Y'
    cu = bpy.data.curves.new(name + "T", 'FONT'); cu.body = "Z"; cu.align_x = 'CENTER'; cu.align_y = 'CENTER'; cu.size = size; cu.extrude = 0.06; cu.bevel_depth = 0.02
    t = bpy.data.objects.new(name + "T", cu); t.data.materials.append(kmat(f"FX_Z_{rgb_hex}", rgb_hex, 0.0, 0.4, 2.0)); fxcol().objects.link(t); t.parent = e; t.visible_shadow = False
    key_scale(e, 1, 0); key_scale(e, f, 0); key_scale(e, f + 4, 1.0); key_scale(e, f + life - 5, 1.0); key_scale(e, f + life, 0)
    key_loc(e, f, Vector(p)); key_loc(e, f + life, Vector(p) + Vector((1.5, 0, rise)))
    return e
