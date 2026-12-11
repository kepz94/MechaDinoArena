# Dilo Parts Rework v1.0 (MDA-639) - ANTIDOTE BLAST: part builders + shared scene / FX helpers for a_rw_blast_A/B/C.
# exec'd from the scene scripts after d0_scene + d_dilo + a_dcommon (needs B, K, PS, proot, RS, rroot, kmat, emit_mat ...).
# The ability (server numbers): press (works while stunned) -> wind-up 0.62 s (15 frames @24) -> the jolt: heal 20 + clear all
# debuffs for the Dilo and every squadmate within 25 studs; a shockwave throws enemies within 14 studs back 16 studs and
# dazes them 0.5 s (12 frames). Cooldown 18 s.
# Part prefixes: DBA_ (option A, Bloom Vent), DBB_ (option B, Thumper Greaves), DBC_ (option C, Defib Paddles).
# Every part piece is a box / cylinder / cone / sphere / torus / tube curve / pivot empty (what d_export.py exports),
# built at scale 1 in rest pose; the rigs only rotate / slide (runtime tweens in Roblox).
import bpy, bmesh, math, random
from mathutils import Matrix, Vector

# ---------------- palette ----------------
MINT_HEX = "5cffbe"                      # the antidote: ONE signature glow for the part (heal / cleanse colour)
MINT = (0.30, 1.0, 0.66, 1)              # FX mint (linear-ish, for emission)
MINT_W = (0.75, 1.0, 0.9, 1)             # hot mint core
SHOCK = (1.0, 0.97, 0.9, 1)              # the shockwave reads WHITE (enemy side), the heal reads MINT (team side)
DUST = (0.82, 0.77, 0.66)
VENOM = (0.55, 1.0, 0.2, 1)
STAR_Y = (1.0, 0.85, 0.3, 1)
ALLY_BLUE = (0.25, 0.6, 1.0, 1)

def m_glow(tag):
    return kmat(f"K_Blast{tag}Mint", MINT_HEX, 0.0, 0.35, 3.0)
def m_glass(tag):
    return kmat(f"K_Blast{tag}Glass", "c8fff0", 0.0, 0.05, 0.0, alpha=0.3)

# ---------------- geometry helpers (model space, like d_dilo) ----------------
def hose(name, pts, r, m, parent):
    """a tube along model-space points (exports as an 'H' tube row)"""
    cu = bpy.data.curves.new(name, 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = r; cu.bevel_resolution = 3
    cu.resolution_u = 10
    sp = cu.splines.new('NURBS'); sp.points.add(len(pts) - 1); sp.use_endpoint_u = True; sp.order_u = min(4, len(pts))
    for i, p in enumerate(pts):
        w = B.RW @ Vector(p); sp.points[i].co = (w.x, w.y, w.z, 1)
    cu.materials.append(m)
    ob = bpy.data.objects.new(name, cu); DCOL.objects.link(ob)
    bpy.context.view_layer.update()
    ob.parent = parent; ob.matrix_parent_inverse = parent.matrix_world.inverted()
    return ob

def rot_to(d, up=(0, 0, 1)):
    """rotation whose +Y points along d, +Z as close to `up` as possible"""
    y = Vector(d).normalized(); u = Vector(up)
    x = y.cross(u)
    if x.length < 1e-5: x = y.orthogonal()
    x.normalize(); z = x.cross(y).normalized()
    return Matrix((x, y, z)).transposed()

def rest_of_mine():
    bpy.context.view_layer.update()
    for o in bpy.data.collections["DILO"].all_objects:
        PARENT_REST[o.name] = o.matrix_world.copy()

def wpt(ob, p, f=None):
    """world position of model-space rest point p riding on object ob (segment or rig empty) at frame f"""
    if f is not None: scn.frame_set(f)
    rest = PROOT_REST @ Vector(p)
    return ob.matrix_world @ (PARENT_REST[ob.name].inverted() @ rest)

# ---------------- FX meshes ----------------
def plus_mesh():
    me = bpy.data.meshes.get("DBPlusM")
    if me: return me
    me = bpy.data.meshes.new("DBPlusM"); bm = bmesh.new()
    for d in ((1.0, 0.3, 0.3), (0.3, 0.3, 1.0), (0.3, 1.0, 0.3)):
        g = bmesh.ops.create_cube(bm, size=1.0)
        for v in g["verts"]:
            v.co.x *= d[0]; v.co.y *= d[1]; v.co.z *= d[2]
    bm.to_mesh(me); bm.free()
    return me

def star_mesh():
    me = bpy.data.meshes.get("DBStarM")
    if me: return me
    me = bpy.data.meshes.new("DBStarM"); bm = bmesh.new()
    top, bot = [], []
    for i in range(10):
        a = math.pi / 2 + i * math.pi / 5; r = 0.5 if i % 2 == 0 else 0.22
        top.append(bm.verts.new((math.cos(a) * r, math.sin(a) * r, 0.07)))
        bot.append(bm.verts.new((math.cos(a) * r, math.sin(a) * r, -0.07)))
    ct = bm.verts.new((0, 0, 0.1)); cb = bm.verts.new((0, 0, -0.1))
    for i in range(10):
        j = (i + 1) % 10
        bm.faces.new((ct, top[i], top[j])); bm.faces.new((cb, bot[j], bot[i]))
        bm.faces.new((top[i], bot[i], bot[j], top[j]))
    bm.to_mesh(me); bm.free()
    return me

def wall_mesh(name, segs=56):
    """open cylinder r=1, z 0..1 (the shockwave wall)"""
    me = bpy.data.meshes.new(name); bm = bmesh.new()
    lo = [bm.verts.new((math.cos(2 * math.pi * i / segs), math.sin(2 * math.pi * i / segs), 0)) for i in range(segs)]
    hi = [bm.verts.new((math.cos(2 * math.pi * i / segs), math.sin(2 * math.pi * i / segs), 1)) for i in range(segs)]
    for i in range(segs):
        j = (i + 1) % segs; bm.faces.new((lo[i], lo[j], hi[j], hi[i]))
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    return me

def wall_mat(name, rgb, strength, power=1.6):
    """emission fading toward the top of a z 0..1 mesh, rim-brightened; alpha follows object colour alpha"""
    m = bpy.data.materials.get(name)
    if m: return m
    m = bpy.data.materials.new(name); m.use_nodes = True; m.surface_render_method = 'BLENDED'
    m.use_backface_culling = False
    N = m.node_tree.nodes; L = m.node_tree.links
    for n in list(N):
        if n.type != 'OUTPUT_MATERIAL': N.remove(n)
    out = [n for n in N if n.type == 'OUTPUT_MATERIAL'][0]
    tc = N.new("ShaderNodeTexCoord"); sp = N.new("ShaderNodeSeparateXYZ"); L.new(tc.outputs["Object"], sp.inputs[0])
    inv = N.new("ShaderNodeMath"); inv.operation = 'SUBTRACT'; inv.inputs[0].default_value = 1.0; inv.use_clamp = True
    L.new(sp.outputs[2], inv.inputs[1])
    pw = N.new("ShaderNodeMath"); pw.operation = 'POWER'; L.new(inv.outputs[0], pw.inputs[0]); pw.inputs[1].default_value = power
    lw = N.new("ShaderNodeLayerWeight"); lw.inputs["Blend"].default_value = 0.4
    fr = N.new("ShaderNodeMath"); fr.operation = 'MULTIPLY_ADD'; L.new(lw.outputs["Fresnel"], fr.inputs[0])
    fr.inputs[1].default_value = 0.75; fr.inputs[2].default_value = 0.3
    oi = N.new("ShaderNodeObjectInfo")
    a1 = N.new("ShaderNodeMath"); a1.operation = 'MULTIPLY'; L.new(pw.outputs[0], a1.inputs[0]); L.new(fr.outputs[0], a1.inputs[1])
    a2 = N.new("ShaderNodeMath"); a2.operation = 'MULTIPLY'; a2.use_clamp = True; L.new(a1.outputs[0], a2.inputs[0]); L.new(oi.outputs["Alpha"], a2.inputs[1])
    em = N.new("ShaderNodeEmission"); em.inputs["Color"].default_value = rgb; em.inputs["Strength"].default_value = strength
    tr = N.new("ShaderNodeBsdfTransparent")
    mx = N.new("ShaderNodeMixShader"); L.new(a2.outputs[0], mx.inputs[0]); L.new(tr.outputs[0], mx.inputs[1]); L.new(em.outputs[0], mx.inputs[2])
    L.new(mx.outputs[0], out.inputs["Surface"])
    return m

def mist_mat(name, rgb, strength):
    """soft glowing smoke (noise-broken, rim-faded): the antidote mist"""
    m = bpy.data.materials.get(name)
    if m: return m
    m = bpy.data.materials.new(name); m.use_nodes = True; m.surface_render_method = 'BLENDED'
    N = m.node_tree.nodes; L = m.node_tree.links
    for n in list(N):
        if n.type != 'OUTPUT_MATERIAL': N.remove(n)
    out = [n for n in N if n.type == 'OUTPUT_MATERIAL'][0]
    tc = N.new("ShaderNodeTexCoord")
    nz = N.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 1.6; nz.inputs["Detail"].default_value = 3
    L.new(tc.outputs["Object"], nz.inputs["Vector"])
    mr = N.new("ShaderNodeMapRange"); mr.inputs[1].default_value = 0.35; mr.inputs[2].default_value = 0.7
    L.new(nz.outputs["Fac"], mr.inputs[0])
    lw = N.new("ShaderNodeLayerWeight"); lw.inputs["Blend"].default_value = 0.5
    iv = N.new("ShaderNodeMath"); iv.operation = 'SUBTRACT'; iv.inputs[0].default_value = 1.0; L.new(lw.outputs["Facing"], iv.inputs[1])
    oi = N.new("ShaderNodeObjectInfo")
    a1 = N.new("ShaderNodeMath"); a1.operation = 'MULTIPLY'; L.new(mr.outputs[0], a1.inputs[0]); L.new(iv.outputs[0], a1.inputs[1])
    a2 = N.new("ShaderNodeMath"); a2.operation = 'MULTIPLY'; L.new(a1.outputs[0], a2.inputs[0]); L.new(oi.outputs["Alpha"], a2.inputs[1])
    em = N.new("ShaderNodeEmission"); em.inputs["Color"].default_value = rgb; em.inputs["Strength"].default_value = strength
    tr = N.new("ShaderNodeBsdfTransparent")
    mx = N.new("ShaderNodeMixShader"); L.new(a2.outputs[0], mx.inputs[0]); L.new(tr.outputs[0], mx.inputs[1]); L.new(em.outputs[0], mx.inputs[2])
    L.new(mx.outputs[0], out.inputs["Surface"])
    return m

def box_mesh(name, dx, dy, dz):
    me = bpy.data.meshes.get(name)
    if me: return me
    me = bpy.data.meshes.new(name); bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts: v.co.x *= dx; v.co.y *= dy; v.co.z *= dz
    bm.to_mesh(me); bm.free(); return me

def show_between(ob, f0, f1, s=1.0):
    key_scale(ob, 1, 0); key_scale(ob, f0 - 1, 0); key_scale(ob, f0, s); key_scale(ob, f1, s); key_scale(ob, f1 + 1, 0)

# ---------------- FX building blocks ----------------
def shock_wall(name, f0, life, center, r0, r1, h0, h1, rgb=SHOCK, strength=5.0, a0=0.95):
    """the enemy-side shockwave: a low white wall racing out over the ground (Roblox: a glass/neon cylinder MeshPart
    tweened in Size + Transparency, or a ring of Beams)"""
    ob = fxobj(name, wall_mesh(name + "M"), wall_mat(f"FX_Wall_{name}", rgb, strength))
    ob.location = Vector(center)
    key_scale(ob, 1, 0); key_scale(ob, f0 - 1, 0)
    for k in range(life + 1):
        t = k / life; e = 1 - (1 - t) ** 2.4
        r = r0 + (r1 - r0) * e; h = h0 + (h1 - h0) * t
        ob.scale = (r, r, h); ob.keyframe_insert("scale", frame=f0 + k)
        key_color(ob, f0 + k, (1, 1, 1, a0 * (1 - t) ** 1.2))
    key_scale(ob, f0 + life + 1, 0)
    return ob

def dust_ring(prefix, f0, life, center, r0, r1, n=18, s0=1.2, s1=3.6, col=DUST, a0=0.75, plife=22, rise=1.6):
    """dust kicked up by the wave front: puffs placed on the expanding radius at the frame the front passes"""
    for i in range(n):
        a = 2 * math.pi * (i + random.uniform(-0.3, 0.3)) / n
        rr = random.uniform(0.75, 1.0)
        t = rr; f = f0 + int(round(life * (1 - (1 - t) ** 0.6) * 0.6))
        r = r0 + (r1 - r0) * rr
        p = Vector(center) + Vector((math.sin(a) * r, math.cos(a) * r, 0.4))
        out = Vector((math.sin(a), math.cos(a), 0)) * random.uniform(1.5, 3.0)
        puff(f"{prefix}{i}", f, p, col, s0 * random.uniform(0.8, 1.2), s1 * random.uniform(0.8, 1.25), plife, out + Vector((0, 0, rise)), a0)

def debris(prefix, f0, center, n, spd=(6, 12), up=(6, 12), mat=None, size=(0.25, 0.55), life=20, g=34.0, r_out=1.0):
    """chunks thrown up by the slam (Roblox: small unanchored parts with a Debris timer, or a ParticleEmitter burst)"""
    mat = mat or kmat("FX_Debris", "6f9a5a", 0.0, 0.7)
    for i in range(n):
        a = random.uniform(0, 2 * math.pi)
        d = Vector((math.sin(a), math.cos(a), 0))
        v = d * random.uniform(*spd) + Vector((0, 0, random.uniform(*up)))
        s = random.uniform(*size)
        ob = fxobj(f"{prefix}{i}", box_mesh(f"DBDebM{i % 4}", 1.0, 0.8 + 0.1 * (i % 4), 0.7), mat)
        p0 = Vector(center) + d * r_out
        key_scale(ob, 1, 0); key_scale(ob, f0 - 1, 0)
        w = Vector((random.uniform(-0.6, 0.6), random.uniform(-0.6, 0.6), random.uniform(-0.6, 0.6)))
        landed = False
        for k in range(life + 1):
            t = k / 24.0
            p = p0 + v * t + Vector((0, 0, -0.5 * g * t * t))
            if p.z < 0.15 * s:
                p.z = 0.15 * s
            ob.location = p; ob.keyframe_insert("location", frame=f0 + k)
            ob.rotation_euler = (w.x * k, w.y * k, w.z * k); ob.keyframe_insert("rotation_euler", frame=f0 + k)
            key_scale(ob, f0 + k, s * (1.0 if k < life - 4 else (life - k) / 4))
        key_scale(ob, f0 + life + 1, 0)

def heal_motes(prefix, f0, center, n=10, r=2.5, z0=0.5, h=6.0, life=26, size=0.42, spread=6, strength=6.0):
    """mint + crosses rising off a healed dino (Roblox: ParticleEmitter, plus texture, LightEmission 1)"""
    M = emit_mat("FX_HealPlus", MINT, strength)
    for i in range(n):
        a = random.uniform(0, 2 * math.pi); rr = random.uniform(0.3, 1.0) * r
        p = Vector(center) + Vector((math.sin(a) * rr, math.cos(a) * rr, z0 + random.uniform(0, 2.5)))
        f = f0 + random.randint(0, spread)
        ob = fxobj(f"{prefix}{i}", plus_mesh(), M)
        s = size * random.uniform(0.75, 1.25)
        key_scale(ob, 1, 0); key_scale(ob, f - 1, 0); key_scale(ob, f + 3, s); key_scale(ob, f + life - 6, s * 0.9); key_scale(ob, f + life, 0)
        key_loc(ob, f, p); key_loc(ob, f + life, p + Vector((0, 0, h * random.uniform(0.7, 1.2))))
        ob.rotation_euler = (0, 0, random.uniform(0, 3)); ob.keyframe_insert("rotation_euler", frame=f)
        ob.rotation_euler = (0, 0, ob.rotation_euler.z + 2.5); ob.keyframe_insert("rotation_euler", frame=f + life)
        key_color(ob, f, (1, 1, 1, 1)); key_color(ob, f + life, (1, 1, 1, 0.2))

def heal_column(name, f0, center, r, hgt, life=16, a0=0.75):
    """a soft mint cylinder of light washing up a healed dino (Roblox: neon cylinder, Transparency tween)"""
    ob = fxobj(name, wall_mesh(name + "M"), wall_mat("FX_HealCol", MINT, 4.0, 1.2))
    ob.location = Vector(center)
    key_scale(ob, 1, 0); key_scale(ob, f0 - 1, 0)
    for k in range(life + 1):
        t = k / life
        ob.scale = (r * (0.8 + 0.3 * t), r * (0.8 + 0.3 * t), hgt * (0.3 + 0.9 * (1 - (1 - t) ** 2)))
        ob.keyframe_insert("scale", frame=f0 + k); key_color(ob, f0 + k, (1, 1, 1, a0 * (1 - t) ** 1.1))
    key_scale(ob, f0 + life + 1, 0)
    return ob

def pop_tag(name, text, f, f_pop, base, cam, rgb_hex, size=1.1, shard_rgb=(1, 1, 1, 1)):
    """a debuff tag that shows, then POPS at the cleanse: swells, bursts into shards + a mint ring"""
    e = text_tag(name, text, f, base, cam, rgb_hex, f_pop - f + 3, size)
    key_scale(e, f_pop, 1.0); key_scale(e, f_pop + 1, 1.5); key_scale(e, f_pop + 2, 0.0)
    key_loc(e, f_pop, Vector(base) + Vector((0, 0, 0.6 * (f_pop - f) / (f_pop - f + 3))))
    w = 0.62 * size * len(text) + 0.8
    M = emit_mat(f"FX_Shard_{rgb_hex}", shard_rgb, 6.0)
    for k in range(10):
        sh = fxobj(f"{name}_Sh{k}", box_mesh("DBShardM", 0.35, 0.08, 0.22), M)
        p0 = Vector(base) + Vector((random.uniform(-w / 2, w / 2) * 0.7, 0, random.uniform(-0.4, 0.4) * size))
        v = Vector((random.uniform(-6, 6), random.uniform(-6, 6), random.uniform(3, 9)))
        key_scale(sh, 1, 0); key_scale(sh, f_pop, 0)
        for j in range(0, 11):
            t = j / 24.0
            key_loc(sh, f_pop + 1 + j, p0 + v * t + Vector((0, 0, -14 * t * t)))
            sh.rotation_euler = (j * 0.7, j * 0.4 + k, j * 0.5); sh.keyframe_insert("rotation_euler", frame=f_pop + 1 + j)
            key_scale(sh, f_pop + 1 + j, 1.0 - j / 11)
        key_scale(sh, f_pop + 12, 0)
    rg = ring_fx(f"{name}_Ring", f_pop + 1, 8, base, 0.5, 3.2, emit_mat("FX_PopRing", MINT, 6.0), 0.07, axis='Y')
    c = rg.constraints.new('TRACK_TO'); c.target = cam; c.track_axis = 'TRACK_Y'; c.up_axis = 'UP_Z'
    return e

def stun_stars(prefix, f0, f1, head_fn, n=4, r=1.2, cam=None, rgb=STAR_Y, size=0.55, spin=0.3):
    """little stars orbiting a head (stunned / dazed) - Roblox: BillboardGui stars or a spinning Attachment ring"""
    M = emit_mat(f"FX_Star_{prefix}", rgb, 7.0)
    obs = []
    for k in range(n):
        st = fxobj(f"{prefix}{k}", star_mesh(), M)
        if cam is not None:
            c = st.constraints.new('TRACK_TO'); c.target = cam; c.track_axis = 'TRACK_Z'; c.up_axis = 'UP_Y'
        key_scale(st, 1, 0); key_scale(st, f0 - 1, 0)
        for f in range(f0, f1 + 1):
            a = f * spin + k * 2 * math.pi / n
            hp = head_fn(f)
            keyed_world(st, f, hp + Vector((math.cos(a) * r, math.sin(a) * r, 0.25 * math.sin(f * 0.5 + k))))
            key_scale(st, f, size * min(1.0, (f - f0 + 1) / 3))
        key_scale(st, f1 + 1, 0)
        obs.append(st)
    return obs

def bubbles(prefix, f0, f1, center_fn, n=14, col=VENOM, r=2.0):
    """venom bubbles rising off the poisoned ally (Roblox: ParticleEmitter, bubble texture)"""
    M = emit_mat("FX_PoisBub", col, 3.0)
    for i in range(n):
        f = f0 + int((f1 - f0) * i / n); life = 16
        if f + life > f1 + 6: break
        c = center_fn(f)
        a = random.uniform(0, 6.28); rr = random.uniform(0.3, 1.0) * r
        p = c + Vector((math.sin(a) * rr, math.cos(a) * rr, random.uniform(-0.5, 1.5)))
        b = fxobj(f"{prefix}{i}", ico_mesh("DBBubM", 0.25, 2), M)
        key_scale(b, 1, 0); key_scale(b, f - 1, 0); key_scale(b, f + 2, random.uniform(0.7, 1.3)); key_scale(b, f + life - 1, 1.2); key_scale(b, f + life, 0)
        key_loc(b, f, p); key_loc(b, f + life, p + Vector((0, 0, 3.0)))

def arcs(prefix, f0, f1, ends_fn, rgb=MINT_W, radius=0.05, n=8, jit=0.35, every=1, strength=12.0):
    """electric arc flipbook (Roblox: a Beam with a lightning texture re-randomised per frame, or 2-3 Beams)"""
    return bolt_flipbook(prefix, f0, f1, ends_fn, emit_mat(f"FX_Arc_{int(rgb[0]*9)}{int(rgb[1]*9)}{int(rgb[2]*9)}_{int(strength)}", rgb, strength, False), radius, 3, n, jit, None, every)

# ---------------- the squadmate: a Pachy, ally-tinted (team ring + nameplate), its own shader hooks ----------------
def build_ally(pos, yaw_deg):
    root, segs, col, n = build_model("PACHY", 0.0)
    bpy.context.view_layer.update()
    zmin = min((ob.matrix_world @ Vector(c)).z for ob in col.objects if ob.type == 'MESH' for c in ob.bound_box)
    root.location = (pos[0], pos[1], -zmin); root.rotation_euler.z = rad(yaw_deg)
    for k in ("a_flash", "a_pois"): scn[k] = 0.0
    for m in bpy.data.materials:
        if not m.name.startswith("PACHY_") or not m.node_tree: continue
        for nd in m.node_tree.nodes:
            if nd.type == 'ATTRIBUTE' and nd.attribute_name == "p_flash": nd.attribute_name = "a_flash"
            elif nd.type == 'ATTRIBUTE' and nd.attribute_name == "p_stun": nd.attribute_name = "a_pois"
            elif nd.type == 'EMISSION': nd.inputs["Color"].default_value = (0.18, 1.0, 0.04, 1)       # venom veins
        m.node_tree.nodes["Principled BSDF"].inputs["Emission Color"].default_value = MINT              # heal flash
    bpy.context.view_layer.update()
    segs2 = {k: O[f"PACHY_{k}"] for k in RSEG}
    return root, segs2, -zmin

def ally_idle(AS, f0, f1, lean=None, neck=None, head=None, jaw=None, roll=None, headroll=None):
    bake(AS["Torso"], "rotation_euler", 0, lambda f: rad(1.0 * math.sin(2 * math.pi * f / 44) + (lean(f) if lean else 0)), f0, f1)
    if roll: bake(AS["Torso"], "rotation_euler", 1, lambda f: rad(roll(f)), f0, f1)
    bake(AS["Neck"], "rotation_euler", 0, lambda f: rad(neck(f) if neck else 0), f0, f1)
    bake(AS["Head"], "rotation_euler", 0, lambda f: rad(1.2 * math.sin(2 * math.pi * f / 44 - 0.8) + (head(f) if head else 0)), f0, f1)
    if headroll: bake(AS["Head"], "rotation_euler", 1, lambda f: rad(headroll(f)), f0, f1)
    bake(AS["Jaw"], "rotation_euler", 0, lambda f: rad(-2 + (jaw(f) if jaw else 0)), f0, f1)
    idle_tail(AS, f0, f1, amp=0.8)

# ---------------- the Dilo body: full-body baking + feet planting ----------------
SOLE = {"L": Vector((1.43, 0.6, -7.98)), "R": Vector((-1.43, 0.6, -7.98))}
def dilo_body(f0, f1, lean=None, roll=None, twist=None, neck=None, neck_yaw=None, head=None, head_roll=None, jaw=None,
              tail=None, legs=None, arms=None, crouch=None, shudder=None, plant=("L", "R")):
    """lean/neck/head/jaw: pitch degrees (+ = nose down, like p_idle); roll: torso roll about Y; twist: torso yaw;
    tail(f, k) -> (pitch, yaw) extra degrees per tail segment; legs(f, side) -> (leg, shin, foot) degrees (overrides crouch);
    crouch(f) 0..1 as d_walk; arms(f, side) -> (pitch, roll, yaw); shudder(f) -> degrees of an electric body jitter.
    The root is then moved so the planted feet stay on the ground (knees take the load, no floating feet)."""
    z = lambda fn: (lambda f: fn(f) if fn else 0.0)
    sh = z(shudder)
    def jit(f, k): return sh(f) * math.sin(f * 5.3 + k * 1.7)
    bake(PS["Torso"], "rotation_euler", 0, lambda f: rad(0.8 * math.sin(2 * math.pi * f / 48) + z(lean)(f) + jit(f, 0)), f0, f1)
    bake(PS["Torso"], "rotation_euler", 1, lambda f: rad(z(roll)(f) + jit(f, 1) * 0.6), f0, f1)
    bake(PS["Torso"], "rotation_euler", 2, lambda f: rad(z(twist)(f)), f0, f1)
    bake(PS["Neck"], "rotation_euler", 0, lambda f: rad(1.2 * math.sin(2 * math.pi * f / 48 - 0.6) + z(neck)(f) + jit(f, 2)), f0, f1)
    bake(PS["Neck"], "rotation_euler", 2, lambda f: rad(z(neck_yaw)(f)), f0, f1)
    bake(PS["Head"], "rotation_euler", 0, lambda f: rad(1.0 * math.sin(2 * math.pi * f / 48 - 1.2) + z(head)(f) + jit(f, 3)), f0, f1)
    bake(PS["Head"], "rotation_euler", 1, lambda f: rad(z(head_roll)(f)), f0, f1)
    bake(PS["Jaw"], "rotation_euler", 0, lambda f: rad(z(jaw)(f) + abs(jit(f, 4)) * -0.8), f0, f1)
    idle_tail(PS, f0, f1, extra=(lambda f, k: tail(f, k)) if tail else None, amp=0.7)
    cr = z(crouch)
    for s in ("L", "R"):
        if legs:
            bake(PS["Leg" + s], "rotation_euler", 0, lambda f, s=s: rad(legs(f, s)[0]), f0, f1)
            bake(PS["Shin" + s], "rotation_euler", 0, lambda f, s=s: rad(legs(f, s)[1]), f0, f1)
            bake(PS["Foot" + s], "rotation_euler", 0, lambda f, s=s: rad(legs(f, s)[2]), f0, f1)
        else:
            bake(PS["Leg" + s], "rotation_euler", 0, lambda f: rad(22 * cr(f)), f0, f1)
            bake(PS["Shin" + s], "rotation_euler", 0, lambda f: rad(-40 * cr(f)), f0, f1)
            bake(PS["Foot" + s], "rotation_euler", 0, lambda f: rad(18 * cr(f)), f0, f1)
        sg = 1 if s == "L" else -1
        for i, idx in enumerate((0, 1, 2)):
            bake(PS["Arm" + s], "rotation_euler", idx,
                 lambda f, i=i, s=s: rad((arms(f, s)[i] if arms else 0.0) + (1.5 * math.sin(2 * math.pi * f / 48) if i == 0 else 0)
                                        + (jit(f, 5 + i) * 1.5 if i == 0 else 0)), f0, f1)
    plant_root(f0, f1, plant)

def plant_root(f0, f1, plant=("L", "R")):
    """keep the planted soles where they stand: per frame, offset the root so the lowest planted sole sits on the ground
    and does not slide in Y. plant may be a function f -> tuple of sides."""
    base = Vector(proot.location)
    for f in range(f0, f1 + 1):
        proot.location = base; proot.keyframe_insert("location", frame=f)
    rest = {s: PROOT_REST @ SOLE[s] for s in ("L", "R")}
    for f in range(f0, f1 + 1):
        sides = plant(f) if callable(plant) else plant
        scn.frame_set(f)
        pts = {s: wpt(PS["Foot" + s], SOLE[s]) for s in sides}
        dz = max(rest[s].z - pts[s].z for s in sides)
        dy = sum(rest[s].y - pts[s].y for s in sides) / len(sides)
        proot.location = base + Vector((0, dy, dz)); proot.keyframe_insert("location", frame=f)

# ---------------- the enemy: thrown 16 studs, tumbling, then dazed ----------------
def enemy_throw(f_hit, start, away, dist=16.0, air=9, h=3.2, yaw0=180.0, f0=1, f1=140, slide=1.6):
    """raptor root: knocked back along `away` (unit XY) by `dist` studs over `air` frames, tumbling, a skid, recovers"""
    start = Vector(start); away = Vector(away).normalized()
    def pos(f):
        if f <= f_hit: return start.copy(), 0.0
        t = (f - f_hit) / air
        if t <= 1.0:
            d = dist * (1 - (1 - t) ** 1.5)
            return start + away * d + Vector((0, 0, 4 * h * t * (1 - t))), 1.0
        t2 = min(1.0, (f - f_hit - air) / 8.0)
        return start + away * (dist + slide * (1 - (1 - t2) ** 2)), 1.0
    for f in range(f0, f1 + 1):
        p, _ = pos(f)
        rroot.location = p; rroot.keyframe_insert("location", frame=f)
        t = (f - f_hit) / air
        if f <= f_hit: pit = 0.0; rl = 0.0
        elif t <= 1.0: pit = 48 * math.sin(math.pi * min(1.0, t * 0.85)) ; rl = 22 * math.sin(math.pi * t)
        else:
            u = f - f_hit - air
            pit = -10 * math.exp(-u / 4.0) * math.cos(u * 0.6); rl = 6 * math.exp(-u / 5.0) * math.sin(u * 0.7)
        rroot.rotation_euler = (rad(pit), rad(rl), rad(yaw0)); rroot.keyframe_insert("rotation_euler", frame=f)
    return pos

def head_of(segs, local_off, f):
    """world point on a model's Head segment (offset in the head empty's local space)"""
    scn.frame_set(f)
    return segs["Head"].matrix_world @ Vector(local_off)

# ---------------- body tint hooks ----------------
def dilo_heal_tint():
    """the Dilo's p_flash hook flashes MINT here (heal), not red"""
    for m in bpy.data.materials:
        if m.name.startswith("DILO_") and m.node_tree and "Principled BSDF" in m.node_tree.nodes:
            m.node_tree.nodes["Principled BSDF"].inputs["Emission Color"].default_value = MINT

# =====================================================================================================================
# OPTION A - BLOOM VENT: a turbine on the back with four armoured petals; two glass antidote tanks on the flanks.
#   Rest: the petals are folded shut into a pod. Wind-up: tanks drain into the vent, the rotor spins up, the petals bloom
#   open. Jolt: the vent blasts an antidote smoke ring up and out.
# =====================================================================================================================
def build_blast_A():
    torso = DS("Torso"); g = m_glow("A"); gl = m_glass("A")
    out = {"glow": g, "petals": []}
    c = Vector((0.0, -0.35, 1.95))
    B.box("DBA_Saddle", c + Vector((0, 0, 0.12)), (2.5, 2.7, 0.34), K["slate"], torso, 0.06)
    for s in (1, -1):
        sd = "L" if s > 0 else "R"
        B.box(f"DBA_Strap{sd}", (s * 1.5, c.y, 1.3), (0.16, 0.7, 1.5), K["dark"], torso, 0.02)
        B.box(f"DBA_StrapBolt{sd}", (s * 1.6, c.y, 1.7), (0.08, 0.3, 0.3), K["steel"], torso, 0.02)
    B.cyl("DBA_Base", c + Vector((0, 0, 0.4)), 1.2, 0.26, K["grey"], torso, axis='Z')
    B.cyl("DBA_Housing", c + Vector((0, 0, 0.78)), 1.02, 0.62, K["slate"], torso, axis='Z')
    B.torus("DBA_Flange", c + Vector((0, 0, 0.52)), 1.08, 0.08, K["steel"], torso, axis='Z')
    B.torus("DBA_GlowBand", c + Vector((0, 0, 0.78)), 1.04, 0.06, g, torso, axis='Z')
    B.torus("DBA_Rim", c + Vector((0, 0, 1.1)), 0.98, 0.1, K["steel"], torso, axis='Z')
    B.cyl("DBA_Throat", c + Vector((0, 0, 1.06)), 0.86, 0.04, K["hole"], torso, axis='Z')
    # rotor (spins about Z)
    rot = B.empty("DBA_Rotor", c + Vector((0, 0, 1.12)), torso, 0.3)
    B.sphere("DBA_Hub", c + Vector((0, 0, 1.18)), 0.26, K["steel"], rot, sub=2)
    B.torus("DBA_HubGlow", c + Vector((0, 0, 1.13)), 0.32, 0.05, g, rot, axis='Z')
    for k in range(6):
        a = math.radians(k * 60)
        R = (RZ(-k * 60) @ RY(28))
        p = c + Vector((math.sin(a) * 0.55, math.cos(a) * 0.55, 1.13))
        B.box(f"DBA_Blade{k}", p, (0.12, 0.62, 0.05), K["silver"], rot, 0.01, rot=R)
    out["rotor"] = rot
    # four petals, hinged on the rim, folded shut over the vent at rest
    CLOSE = 28.0
    for k in range(4):
        a_deg = 45 + 90 * k; a = math.radians(a_deg)
        d = Vector((math.sin(a), math.cos(a), 0))
        hinge = c + d * 1.0 + Vector((0, 0, 1.12))
        R0 = RZ(-a_deg)
        Rc = R0 @ RX(CLOSE)
        pv = B.empty(f"DBA_Petal{k}", hinge, torso, 0.2, rot=Rc)
        up = Rc @ Vector((0, 0, 1)); outn = Rc @ Vector((0, 1, 0))
        B.box(f"DBA_PetalPlate{k}", hinge + up * 0.74 + outn * 0.02, (1.02, 0.13, 1.48), K["slate"], pv, 0.03, rot=Rc)
        B.box(f"DBA_PetalRib{k}", hinge + up * 0.7 + outn * 0.1, (0.18, 0.1, 1.3), K["grey"], pv, 0.02, rot=Rc)
        B.box(f"DBA_PetalEdge{k}", hinge + up * 1.44 + outn * 0.04, (0.9, 0.16, 0.1), g, pv, 0.0, rot=Rc)
        B.box(f"DBA_PetalInner{k}", hinge + up * 0.74 - outn * 0.07, (0.78, 0.03, 1.15), g, pv, 0.0, rot=Rc)
        B.cyl(f"DBA_Hinge{k}", hinge, 0.09, 0.8, K["steel"], torso, axis='X', rot=R0)
        out["petals"].append(pv)
    # glass antidote tanks on the flanks + hoses into the vent
    out["fluid"] = []
    for s in (1, -1):
        sd = "L" if s > 0 else "R"
        tc = Vector((s * 1.62, c.y - 0.1, 1.45))
        B.cyl(f"DBA_Tank{sd}", tc, 0.36, 1.7, gl, torso, axis='Y')
        fl = B.cyl(f"DBA_Fluid{sd}", tc, 0.27, 1.5, g, torso, axis='Y')
        out["fluid"].append(fl)
        for j, dy in enumerate((-0.9, 0.9)):
            B.cyl(f"DBA_TankCap{sd}{j}", tc + Vector((0, dy, 0)), 0.4, 0.18, K["slate"], torso, axis='Y')
        for j, dy in enumerate((-0.35, 0.35)):
            B.torus(f"DBA_TankHoop{sd}{j}", tc + Vector((0, dy, 0)), 0.38, 0.04, K["steel"], torso, axis='Y')
        hose(f"DBA_Hose{sd}", [tc + Vector((0, 0.95, 0.1)), tc + Vector((0, 1.35, 0.5)), c + Vector((s * 0.95, 0.75, 0.6)),
                               c + Vector((s * 0.75, 0.6, 0.75))], 0.09, K["rubber"], torso)
    # front gauge + rear exhaust louvres
    B.cyl("DBA_Gauge", c + Vector((0, 1.05, 0.78)), 0.2, 0.1, K["silver"], torso, axis='Y')
    B.box("DBA_GaugeNeedle", c + Vector((0, 1.11, 0.82)), (0.03, 0.02, 0.15), g, torso, 0)
    for j in range(3):
        B.box(f"DBA_Louvre{j}", c + Vector((0, -1.05, 0.62 + 0.16 * j)), (0.7, 0.08, 0.06), K["dark"], torso, 0)
    out["c"] = c; out["vent"] = c + Vector((0, 0, 1.3)); out["close"] = CLOSE
    return out

# =====================================================================================================================
# OPTION B - THUMPER GREAVES: armoured greaves on both shins, a pile-driver ram behind each shin, an antidote cartridge
#   on the outside. Wind-up: the Dilo lifts its right foot high, both rams cock and the cartridges inject. Jolt: STOMP,
#   the rams punch steel stakes into the ground: the ground cracks, the shockwave runs out, antidote geysers rise.
# =====================================================================================================================
def build_blast_B():
    g = m_glow("B"); gl = m_glass("B")
    out = {"glow": g, "rams": {}, "vials": {}, "fluid": {}, "tips": {}}
    for s in (1, -1):
        sd = "L" if s > 0 else "R"; shin = DS("Shin" + sd)
        Kn = Vector((s * 1.428, 1.05, -3.384)); An = Vector((s * 1.428, -0.934, -6.418))
        d = (An - Kn).normalized(); L = (An - Kn).length
        Rs = rot_to(d, (0, -1, 1))          # +Y down the shin, +Z = the back of the shin
        back = Rs @ Vector((0, 0, 1)); front = -back; side = Vector((s, 0, 0))
        mid = (Kn + An) / 2
        # greave (front armour) + knee guard
        B.box(f"DBB_Greave{sd}", mid + front * 0.52 - d * 0.15, (1.08, 2.7, 0.3), K["slate"], shin, 0.05, rot=Rs)
        B.box(f"DBB_GreaveRib{sd}", mid + front * 0.7 - d * 0.15, (0.3, 2.3, 0.12), K["grey"], shin, 0.02, rot=Rs)
        B.box(f"DBB_GreaveLamp{sd}", mid + front * 0.77 + d * 0.6, (0.14, 0.7, 0.05), g, shin, 0, rot=Rs)
        for j, t in enumerate((-1.1, 0.9)):
            B.box(f"DBB_Band{sd}{j}", mid + d * t, (1.0, 0.22, 1.0), K["dark"], shin, 0.02, rot=Rs)
        B.sphere(f"DBB_Knee{sd}", Kn + front * 0.35 + Vector((0, 0, 0.05)), 0.62, K["silver"], shin, sub=2)
        B.torus(f"DBB_KneeGlow{sd}", Kn + front * 0.35 + side * 0.5, 0.36, 0.06, g, shin, axis='X')
        # the ram: a cylinder behind the shin; the stake slides out of its bottom along the shin
        rc = mid + back * 0.78 - d * 0.25
        B.cyl(f"DBB_RamBody{sd}", rc, 0.34, 2.1, K["grey"], shin, axis='Y', rot=Rs)
        B.cyl(f"DBB_RamCap{sd}", rc - d * 1.1, 0.38, 0.22, K["slate"], shin, axis='Y', rot=Rs)
        B.torus(f"DBB_RamGlow{sd}", rc + d * 0.35, 0.36, 0.05, g, shin, axis='Y', rot=Rs)
        B.torus(f"DBB_RamHoop{sd}", rc - d * 0.55, 0.36, 0.05, K["steel"], shin, axis='Y', rot=Rs)
        B.box(f"DBB_RamMount{sd}", mid + back * 0.45 - d * 0.6, (0.5, 0.5, 0.4), K["dark"], shin, 0.02, rot=Rs)
        bot = rc + d * 1.05
        ram = B.empty(f"DBB_Ram{sd}", bot, shin, 0.25, rot=Rs)          # slides along its +Y (down the shin)
        B.cyl(f"DBB_Rod{sd}", bot + d * 0.1, 0.17, 0.6, K["steel"], ram, axis='Y', rot=Rs)
        B.cyl(f"DBB_Stake{sd}", bot + d * 0.62, 0.36, 0.55, K["slate"], ram, axis='Y', r2=0.0, rot=Rs, segs=16)
        B.torus(f"DBB_StakeRing{sd}", bot + d * 0.38, 0.33, 0.07, g, ram, axis='Y', rot=Rs)
        out["rams"][sd] = (ram, d, bot + d * 0.95)
        # the antidote cartridge on the outside of the greave (slides in = injects)
        vc = mid + side * 0.62 + front * 0.15 - d * 0.2
        vi = B.empty(f"DBB_Vial{sd}", vc, shin, 0.2, rot=Rs)
        B.box(f"DBB_VialCradle{sd}", mid + side * 0.47 + front * 0.15 - d * 0.2, (0.16, 1.5, 0.55), K["dark"], shin, 0.02, rot=Rs)
        B.cyl(f"DBB_VialGlass{sd}", vc, 0.25, 1.2, gl, vi, axis='Y', rot=Rs)
        fl = B.cyl(f"DBB_VialFluid{sd}", vc, 0.17, 1.05, g, vi, axis='Y', rot=Rs)
        B.cyl(f"DBB_VialCapT{sd}", vc - d * 0.66, 0.27, 0.16, K["steel"], vi, axis='Y', rot=Rs)
        B.cyl(f"DBB_VialCapB{sd}", vc + d * 0.66, 0.27, 0.16, K["steel"], vi, axis='Y', rot=Rs)
        out["vials"][sd] = (vi, d); out["fluid"][sd] = fl
        hose(f"DBB_Hose{sd}", [vc - d * 0.75, vc - d * 1.05 + back * 0.3, rc - d * 0.8 + side * 0.3, rc - d * 0.6 + side * 0.25], 0.07, K["rubber"], shin)
        # ankle collar
        B.torus(f"DBB_Ankle{sd}", An - d * 0.35, 0.56, 0.11, K["steel"], shin, axis='Y', rot=Rs)
    return out

# =====================================================================================================================
# OPTION C - DEFIB PADDLES: a capacitor pack on the back with Jacob's-ladder horns, cables to two paddle gauntlets on
#   the arms. Wind-up: the paddles flip out, the arms spread, the arc climbs the horns. Jolt: CLAP - the paddles slam
#   together in front of the chest: an electric antidote burst, arcs jump to every squadmate in range.
# =====================================================================================================================
def build_blast_C():
    torso = DS("Torso"); g = m_glow("C")
    out = {"glow": g, "paddles": {}, "horns": []}
    c = Vector((0.0, -0.3, 1.95))
    B.box("DBC_Pack", c + Vector((0, 0, 0.32)), (1.9, 2.3, 0.7), K["slate"], torso, 0.06)
    B.box("DBC_PackLid", c + Vector((0, 0.15, 0.72)), (1.6, 1.7, 0.14), K["grey"], torso, 0.03)
    for j, dy in enumerate((-0.6, 0.0, 0.6)):
        cc = c + Vector((0, 0.35 + dy, 0.98))
        B.cyl(f"DBC_Cap{j}", cc, 0.27, 1.75, K["silver"], torso, axis='X')
        B.torus(f"DBC_CapBand{j}", cc + Vector((0.45, 0, 0)), 0.29, 0.05, g, torso, axis='X')
        B.torus(f"DBC_CapBandB{j}", cc + Vector((-0.45, 0, 0)), 0.29, 0.05, g, torso, axis='X')
        for s in (1, -1):
            B.cyl(f"DBC_CapEnd{j}{'L' if s > 0 else 'R'}", cc + Vector((s * 0.92, 0, 0)), 0.22, 0.1, K["dark"], torso, axis='X')
    # Jacob's ladder: two horns in a V at the back of the pack
    base = c + Vector((0, -0.85, 0.9))
    for s in (1, -1):
        sd = "L" if s > 0 else "R"
        a = base + Vector((s * 0.22, 0, 0.05)); b = base + Vector((s * 0.95, -0.35, 2.2))
        for j in range(3):
            B.cyl(f"DBC_Insul{sd}{j}", a + Vector((s * 0.02, 0, 0.1 + 0.16 * j)), 0.2 - 0.02 * j, 0.1, K["grey"], torso, axis='Z')
        rod(f"DBC_Horn{sd}", a + Vector((0, 0, 0.4)), b, 0.11, K["steel"], torso)
        B.sphere(f"DBC_HornTip{sd}", b, 0.24, K["silver"], torso, sub=2)
        out["horns"].append((a + Vector((0, 0, 0.45)), b))
    B.box("DBC_HornBase", base + Vector((0, 0, 0.05)), (0.9, 0.5, 0.25), K["dark"], torso, 0.02)
    # arms: shoulder cuffs, forearm gauntlets, paddles on a swivel at the wrist
    for s in (1, -1):
        sd = "L" if s > 0 else "R"; arm = DS("Arm" + sd)
        sh = Vector((s * 1.47, 3.151, 0.233))
        up_c = Vector((s * 1.5, 3.38, -0.33)); fo_c = Vector((s * 1.5, 4.05, -0.82))
        B.box(f"DBC_Cuff{sd}", up_c, (0.78, 0.8, 0.85), K["slate"], arm, 0.05, rot=RX(-20))
        B.torus(f"DBC_CuffGlow{sd}", up_c + Vector((s * 0.4, 0, 0)), 0.26, 0.05, g, arm, axis='X')
        B.box(f"DBC_Gaunt{sd}", fo_c + Vector((0, 0.05, 0)), (0.74, 1.15, 0.68), K["slate"], arm, 0.05, rot=RX(52))
        B.box(f"DBC_GauntRib{sd}", fo_c + Vector((s * 0.38, 0.05, 0)), (0.08, 0.9, 0.3), K["grey"], arm, 0.01, rot=RX(52))
        wr = Vector((s * 1.5, 4.45, -1.0))
        pv = B.empty(f"DBC_Paddle{sd}", wr, arm, 0.2)                   # swivels about its X (stowed back <-> out front)
        # stowed: lying back up along the outside of the forearm (deploys by turning -150 about X)
        Rst = RX(150)
        def P(v): return wr + Rst @ Vector(v)
        px = s * 0.7
        B.box(f"DBC_PadBody{sd}", P((px, 1.05, 0)), (0.34, 2.0, 1.5), K["dark"], pv, 0.05, rot=Rst)
        B.box(f"DBC_PadRim{sd}", P((px - s * 0.19, 1.05, 0)), (0.07, 1.9, 1.4), g, pv, 0.0, rot=Rst)
        B.box(f"DBC_PadPlate{sd}", P((px - s * 0.24, 1.05, 0)), (0.07, 1.62, 1.14), K["steel"], pv, 0.01, rot=Rst)
        for j, dz in enumerate((-0.35, 0.35)):
            B.box(f"DBC_PadVent{sd}{j}", P((px + s * 0.18, 0.55, dz)), (0.05, 0.6, 0.1), g, pv, 0.0, rot=Rst)
        B.cyl(f"DBC_PadGrip{sd}", P((px + s * 0.28, 1.25, 0)), 0.15, 0.9, K["rubber"], pv, axis='Y', rot=Rst)
        B.box(f"DBC_PadArm{sd}", P((s * 0.36, 0.1, 0)), (0.62, 0.36, 0.32), K["grey"], pv, 0.02, rot=Rst)
        B.cyl(f"DBC_PadHinge{sd}", wr, 0.24, 0.5, K["steel"], arm, axis='X')
        out["paddles"][sd] = (pv, wr, P((px - s * 0.28, 1.05, 0)))
        # cable: pack -> shoulder (rides the torso), shoulder -> gauntlet (rides the arm)
        hose(f"DBC_Cable{sd}", [c + Vector((s * 0.95, 0.7, 0.3)), Vector((s * 1.65, 1.7, 1.35)), Vector((s * 1.75, 2.75, 0.7)),
                                sh + Vector((s * 0.3, -0.05, 0.05))], 0.1, K["rubber"], torso)
        hose(f"DBC_CableA{sd}", [sh + Vector((s * 0.32, 0.0, 0.0)), up_c + Vector((s * 0.45, 0.1, 0.1)), fo_c + Vector((s * 0.4, -0.25, 0.2))],
             0.08, K["rubber"], arm)
    out["c"] = c
    return out

# ---------------- shared stage ----------------
def stage(F1, ally_pos=(-18.0, -16.0), ally_yaw=-50.0, enemy=(7.5, 11.3), enemy_yaw=146.4):
    """build the kit, hide the old parts, place the Dilo, the squadmate (Pachy) and the enemy raptor"""
    fxcol()
    kit_ = build_all()
    show_only()                                     # no old part shows (DBx_ is not an old prefix)
    dilo_heal_tint()
    rroot.location = (enemy[0], enemy[1], RZ0); rroot.rotation_euler.z = rad(enemy_yaw)
    aroot, AS, AZ = build_ally(ally_pos, ally_yaw)
    bpy.context.view_layer.update()
    return kit_, aroot, AS, AZ

def ally_marker(aroot, f0, f1, cam):
    """team marker under the squadmate (Roblox: a Decal/Beam circle + a BillboardGui name) - blue = your team"""
    rg = fxobj("DB_AllyRing", torus_mesh("DBAllyRingM", 1.0, 0.06, 'Z', 48, 6), emit_mat("FX_AllyRing", ALLY_BLUE, 3.0))
    rg.location = Vector((aroot.location.x, aroot.location.y, 0.12)); rg.scale = (5.2, 5.2, 1.0)
    for f in (1, f1):
        rg.keyframe_insert("scale", frame=f); key_color(rg, f, (1, 1, 1, 0.75))

def pois_on(f, f_off):
    return 1.0 - sstep(f_off, f_off + 2, f)

def telegraph(name, f0, f1, r=14.0, rgb=SHOCK, a=0.55):
    """wind-up tell for enemies: the 14-stud shockwave zone fades in on the ground (Roblox: a thin neon ring / Decal)"""
    rg = fxobj(name, torus_mesh(name + "M", 1.0, 0.012, 'Z', 72, 6), emit_mat(f"FX_Tele_{name}", rgb, 3.0))
    rg.location = Vector((0, 0, 0.12)); key_scale(rg, 1, 0); key_scale(rg, f0 - 1, 0)
    for f in range(f0, f1 + 1):
        t = (f - f0) / max(1, f1 - f0)
        rg.scale = (r * (0.92 + 0.08 * t), r * (0.92 + 0.08 * t), 1.0); rg.keyframe_insert("scale", frame=f)
        key_color(rg, f, (1, 1, 1, a * t * (0.7 + 0.3 * math.sin(f * 1.3))))
    key_scale(rg, f1 + 1, 0)

def heal_ring(name, f0, life=14, R=25.0, a0=0.9):
    """the team side: a mint ring racing out to the 25-stud heal radius on the ground"""
    ring_fx(name, f0, life, Vector((0, 0, 0.18)), 2.0, R, emit_mat("FX_HealRing", MINT, 5.0), 0.05, a0=a0)
    disc_fx(name + "D", f0, life + 4, Vector((0, 0, 0.1)), 2.0, R, emit_mat("FX_HealDisc", MINT, 0.8), 0.22)

def results(JOLT, f_ally, f_hit, camA, camB, AS, aroot, F1, enemy=(7.5, 11.3), cleanse_cam=None, ally_tags_cam=None, tag_d=None):
    """everything that happens TO the dinos: the Dilo stunned -> healed + cleansed; the squadmate poisoned -> healed +
    cleansed; the raptor thrown 16 studs and dazed 0.5 s. Returns the enemy position function."""
    cleanse_cam = cleanse_cam or camB; ally_tags_cam = ally_tags_cam or camB
    F0 = 1
    # --- the Dilo: stunned (stars + electric crawl) until the jolt ---
    for f in range(F0, F1 + 1):
        skey("p_stun", f, 0.55 * (1.0 - sstep(JOLT, JOLT + 2, f)))
        skey("p_flash", f, 0.3 * pulse(f, JOLT + 1, 1, 7))
        skey("t_anim", f, f / 24.0); skey("r_cloak", f, 0.0)
        skey("a_pois", f, 0.6 * (1.0 - sstep(f_ally, f_ally + 2, f)))
        skey("a_flash", f, 0.55 * pulse(f, f_ally, 1, 7))
        skey("r_glow", f, 0.9 * pulse(f, f_hit, 1, 4))
    scn["r_glowcol"] = (1.0, 1.0, 0.95)
    stun_stars("DB_Stun", F0, JOLT, lambda f: head_of(PS, (0, 0.6, 2.9), f), 4, 1.5, camA)
    td = Vector(tag_d) if tag_d else Vector((-3.5, 2.0, ZZ + 9.5))
    pop_tag("DB_TStun", "STUNNED", 3, JOLT + 1, td, camA, "ffd23c", 0.8)
    pop_tag("DB_TSlow", "SLOWED", 6, JOLT + 2, td - Vector((0, 0, 1.15)), camA, "8fd8ff", 0.72)
    heal_column("DB_HealColD", JOLT + 1, Vector((0, 1.0, 0.1)), 4.2, 15.0, 16)
    heal_motes("DB_HealD", JOLT + 1, Vector((0, 1.0, 0.0)), 12, 3.2, 1.0, 7.0, 26, 0.42, 8)
    number("DB_NumD", "+20", JOLT + 4, Vector((1.5, 3.0, ZZ + 10.5)), cleanse_cam, "6fe36b", 2.4, 36, 2.6)
    text_tag("DB_ClrD", "CLEANSED", JOLT + 8, Vector((-1.5, 1.0, ZZ + 13.6)), cleanse_cam, "5cffbe", 40, 1.2)
    # --- the squadmate: poisoned (venom veins + bubbles), slumped, until the antidote reaches it ---
    scn.frame_set(1); bpy.context.view_layer.update()
    ac = Vector((aroot.location.x, aroot.location.y, 0.0))
    ahead_z = AS["Head"].matrix_world.translation.z
    bubbles("DB_Bub", F0, f_ally, lambda f: AS["Torso"].matrix_world.translation + Vector((0, 0, 1.5)), 16, VENOM, 2.2)
    pop_tag("DB_TPois", "POISONED", 2, f_ally + 1, ac + Vector((0, 0, ahead_z + 4.2)), ally_tags_cam, "9cf05a", 0.95)
    heal_column("DB_HealColA", f_ally + 1, ac + Vector((0, 0, 0.1)), 4.0, 12.0, 16)
    heal_motes("DB_HealA", f_ally + 1, ac, 12, 3.0, 1.0, 6.5, 26, 0.42, 8)
    number("DB_NumA", "+20", f_ally + 4, ac + Vector((0.5, 0, ahead_z + 3.2)), cleanse_cam, "6fe36b", 2.4, 36, 2.6)
    text_tag("DB_ClrA", "CLEANSED", f_ally + 9, ac + Vector((0, 0, ahead_z + 6.4)), cleanse_cam, "5cffbe", 40, 1.2)
    sick = lambda f: 1.0 - sstep(f_ally, f_ally + 5, f)
    ally_idle(AS, F0, F1, lean=lambda f: -5 * sick(f) + 7 * pulse(f, f_ally + 1, 2, 7),
              neck=lambda f: -9 * sick(f) + 10 * pulse(f, f_ally + 2, 2, 8),
              head=lambda f: -8 * sick(f) + 3 * sick(f) * math.sin(f * 0.35) + 9 * pulse(f, f_ally + 3, 2, 8),
              jaw=lambda f: -6 * sick(f) - 18 * env(f, f_ally + 4, f_ally + 20, 4),
              headroll=lambda f: 7 * sick(f) * math.sin(f * 0.21) + 14 * math.exp(-max(0, f - f_ally - 8) / 6.0) * math.sin((f - f_ally) * 1.1) * (f > f_ally + 6))
    # --- the enemy raptor: stalks in snapping at the stunned Dilo, then thrown 16 studs and dazed 0.5 s ---
    away = Vector((enemy[0], enemy[1], 0)).normalized()
    AIR = 9
    pos = enemy_throw(f_hit, (enemy[0], enemy[1], RZ0), away, 16.0, AIR, 3.4, 146.4, F0, F1)
    fly = lambda f: env(f, f_hit, f_hit + AIR + 2, 2)
    dz = lambda f: env(f, f_hit + AIR, f_hit + 12 + 6, 3)
    r_idle(F0, F1, lean=lambda f: -8 * pulse(f, f_hit, 1, 5) + 14 * dz(f) * 0.6,
           neck=lambda f: 10 * fly(f) - 6 * pulse(f, JOLT - 9, 3, 6),
           head=lambda f: 6 * math.sin(f * 0.4) * (f < JOLT) + 22 * pulse(f, f_hit, 1, 6) - 12 * dz(f),
           jaw=lambda f: -22 * max(env(f, 6, 14, 3), env(f, JOLT - 12, JOLT - 3, 3)) - 30 * pulse(f, f_hit, 1, 8),
           run=lambda f: 1.4 * fly(f), per=5.0)
    bake(RS["Head"], "rotation_euler", 1, lambda f: rad(16 * dz(f) * math.sin((f - f_hit) * 0.55)), F0, F1)
    flash_fx("DB_HitFl", f_hit, Vector((enemy[0], enemy[1], RZ0 + 1.0)) - away * 2.0, SHOCK, 3.0, 14, 5)
    for k in range(8):
        spark(f"DB_HitSp{k}", f_hit, Vector((enemy[0], enemy[1], RZ0 + 1.0)) - away * 2.0,
              away * random.uniform(4, 10) + Vector((random.uniform(-5, 5), random.uniform(-5, 5), random.uniform(3, 9))), 10, SHOCK, 10, 0.07)
    land = pos(f_hit + AIR)[0]
    dust_ring("DB_Land", f_hit + AIR, 6, Vector((land.x, land.y, 0)), 0.5, 3.0, 8, 1.0, 3.0, DUST, 0.7, 20, 1.0)
    stun_stars("DB_Daze", f_hit + 1, f_hit + 12, lambda f: head_of(RS, (0, 1.4, 2.4), f), 5, 1.3, camB, STAR_Y, 0.6, 0.45)
    text_tag("DB_TDaze", "DAZED 0.5 S", f_hit + 3, land + Vector((0, 2, 8.5)), camB, "ffd23c", 20, 1.25)
    text_tag("DB_TThrown", "THROWN 16 STUDS", f_hit + 2, Vector((enemy[0], enemy[1], 0)) + away * 8 + Vector((4.5, 0, 12.5)), camB, "ffffff", 30, 1.25)
    return pos


# ---------------- MDA-648: tags fully in frame and in front of the dinos (Kepu 2026-12-11 "fix the things we recorded") -------------
def tags_front(k=0.45, margin=0.025):
    """Every camera-facing tag / number (an empty with a FONT child): per camera, a constant sideways / up shift along that
    camera's right / up axis so the whole backing plate stays inside the frame with a margin; then every frame the tag is
    pulled toward the active camera along its view ray (location c + (p - c) * k, scale * k), so it looks the same size in the
    same place on screen but sits in front of the dino heads, frills and necks that cut it before. Called after cuts()."""
    from bpy_extras.object_utils import world_to_camera_view
    tags = [o for o in scn.objects if o.type == 'EMPTY' and any(c.type == 'FONT' for c in o.children)]
    F0_, F1_ = scn.frame_start, scn.frame_end
    rec = {t.name: [] for t in tags}
    need = {}
    for f in range(F0_, F1_ + 1):
        scn.frame_set(f)
        cam = scn.camera; cm = cam.matrix_world; co = cm.translation.copy(); R3 = cm.to_3x3()
        vf = cam.data.view_frame(scene=scn); z = -vf[0].z
        wx = (max(v.x for v in vf) - min(v.x for v in vf)) / z; wy = (max(v.y for v in vf) - min(v.y for v in vf)) / z
        right = (R3 @ Vector((1, 0, 0))).normalized(); up = (R3 @ Vector((0, 1, 0))).normalized(); fwd = (R3 @ Vector((0, 0, -1))).normalized()
        for t in tags:
            p = t.location.copy(); s = t.scale.x
            rec[t.name].append((f, cam.name, p, s, co, right, up))
            if s < 0.05: continue
            q = [world_to_camera_view(scn, cam, c.matrix_world @ Vector(v)) for c in t.children for v in c.bound_box]
            if any(v.z <= 0 for v in q): continue
            lo, hi = min(v.x for v in q), max(v.x for v in q); bo, tp = min(v.y for v in q), max(v.y for v in q)
            if hi <= 0 or lo >= 1 or tp <= 0 or bo >= 1: continue          # not in this camera's view at all
            dx = max(0.0, margin - lo) - max(0.0, hi - (1 - margin))
            dy = max(0.0, margin - bo) - max(0.0, tp - (1 - margin))
            depth = (p - co).dot(fwd)
            n = need.setdefault((t.name, cam.name), [0.0, 0.0])
            sx, sy = dx * wx * depth, dy * wy * depth
            if abs(sx) > abs(n[0]): n[0] = sx
            if abs(sy) > abs(n[1]): n[1] = sy
    for t in tags:
        t.animation_data_clear()                    # the tag empties only carry location + scale keys (text_tag / pop_tag / number)
        for (f, cn, p, s, co, right, up) in rec[t.name]:
            sx, sy = need.get((t.name, cn), (0.0, 0.0))
            p2 = p + right * sx + up * sy
            t.location = co + (p2 - co) * k; t.keyframe_insert("location", frame=f)
            t.scale = (s * k, s * k, s * k); t.keyframe_insert("scale", frame=f)
    scn.frame_set(F0_)
    scn["tags_front_shift"] = str({f"{a}@{b}": (round(v[0], 2), round(v[1], 2)) for (a, b), v in need.items() if v[0] or v[1]})
