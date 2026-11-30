"""Procedural coral renderer for The Deep's Coral Book (Blender 5.x, Cycles)."""
import bpy, bmesh, math, random, os
from mathutils import Vector, Matrix, noise

OUT = "/Users/fedor/Pictures/TheDeepIcons/coral_renders"
os.makedirs(OUT, exist_ok=True)

def hexc(h, a=1.0):
    h = h.lstrip('#')
    c = [int(h[i:i+2], 16) / 255 for i in (0, 2, 4)]
    c = [x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c]
    return (*c, a)

# ---------------------------------------------------------------- scene
def reset():
    sc = bpy.context.scene
    for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
    for coll in (bpy.data.meshes, bpy.data.curves, bpy.data.materials, bpy.data.lights, bpy.data.cameras, bpy.data.textures, bpy.data.images, bpy.data.worlds):
        for b in list(coll):
            if b.users == 0 or coll is not bpy.data.images:
                try: coll.remove(b)
                except Exception: pass
    for eng in ('BLENDER_EEVEE_NEXT','BLENDER_EEVEE'):
        try:
            sc.render.engine = eng; break
        except Exception: pass
    try:
        sc.eevee.taa_render_samples = 48
        sc.eevee.use_shadows = True
        sc.eevee.volumetric_tile_size = '4'
        sc.eevee.use_raytracing = True
    except Exception: pass
    try:
        prefs = bpy.context.preferences.addons['cycles'].preferences
        prefs.compute_device_type = 'METAL'
        prefs.get_devices()
        for d in prefs.devices: d.use = True
        sc.cycles.device = 'GPU'
    except Exception:
        pass
    sc.cycles.samples = 40
    sc.cycles.use_denoising = True
    sc.cycles.max_bounces = 6
    sc.render.resolution_x = sc.render.resolution_y = 512
    sc.render.film_transparent = False
    sc.view_settings.view_transform = 'AgX'
    sc.view_settings.look = 'AgX - Medium High Contrast'
    sc.render.image_settings.file_format = 'PNG'
    w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True
    nt = w.node_tree; bg = nt.nodes['Background']
    tc = nt.nodes.new('ShaderNodeTexCoord'); sep = nt.nodes.new('ShaderNodeSeparateXYZ')
    ramp = nt.nodes.new('ShaderNodeValToRGB')
    nt.links.new(tc.outputs['Generated'], sep.inputs[0])
    nt.links.new(sep.outputs['Z'], ramp.inputs[0])
    ramp.color_ramp.elements[0].position = 0.45; ramp.color_ramp.elements[0].color = hexc('#041B2D')
    ramp.color_ramp.elements[1].position = 0.75; ramp.color_ramp.elements[1].color = hexc('#155E75')
    nt.links.new(ramp.outputs[0], bg.inputs[0]); bg.inputs[1].default_value = 0.9
    return sc

def mat(name, base, emit=None, emit_str=0.0, sss=0.25, rough=0.55, alpha=1.0, tip_glow=True, bump=0.4):
    m = bpy.data.materials.new(name); m.use_nodes = True
    nt = m.node_tree; p = nt.nodes['Principled BSDF']
    p.inputs['Base Color'].default_value = hexc(base)
    p.inputs['Roughness'].default_value = rough
    try:
        p.inputs['Subsurface Weight'].default_value = sss
        p.inputs['Subsurface Radius'].default_value = (0.6, 0.3, 0.2)
        p.inputs['Subsurface Scale'].default_value = 0.08
    except KeyError: pass
    if alpha < 1:
        p.inputs['Transmission Weight'].default_value = 1 - alpha
    # fine pore texture
    tex = nt.nodes.new('ShaderNodeTexNoise'); tex.inputs['Scale'].default_value = 90; tex.inputs['Detail'].default_value = 8
    bmp = nt.nodes.new('ShaderNodeBump'); bmp.inputs['Strength'].default_value = bump
    nt.links.new(tex.outputs['Fac'], bmp.inputs['Height']); nt.links.new(bmp.outputs['Normal'], p.inputs['Normal'])
    # base darker, tips lighter via generated Z
    tc = nt.nodes.new('ShaderNodeTexCoord'); sep = nt.nodes.new('ShaderNodeSeparateXYZ')
    nt.links.new(tc.outputs['Generated'], sep.inputs[0])
    ramp = nt.nodes.new('ShaderNodeValToRGB')
    nt.links.new(sep.outputs['Z'], ramp.inputs[0])
    b = hexc(base); ramp.color_ramp.elements[0].color = (b[0]*0.35, b[1]*0.35, b[2]*0.35, 1)
    ramp.color_ramp.elements[1].color = b; ramp.color_ramp.elements[1].position = 0.7
    mix = nt.nodes.new('ShaderNodeMix'); mix.data_type = 'RGBA'; mix.blend_type = 'MULTIPLY'
    mix.inputs['Factor'].default_value = 0.35
    nt.links.new(ramp.outputs[0], mix.inputs['A']); nt.links.new(tex.outputs['Color'], mix.inputs['B'])
    nt.links.new(mix.outputs['Result'], p.inputs['Base Color'])
    if emit:
        p.inputs['Emission Color'].default_value = hexc(emit)
        if tip_glow:
            er = nt.nodes.new('ShaderNodeMapRange')
            er.inputs['From Min'].default_value = 0.55; er.inputs['From Max'].default_value = 1.0
            er.inputs['To Min'].default_value = emit_str * 0.08; er.inputs['To Max'].default_value = emit_str
            nt.links.new(sep.outputs['Z'], er.inputs['Value'])
            nt.links.new(er.outputs['Result'], p.inputs['Emission Strength'])
        else:
            p.inputs['Emission Strength'].default_value = emit_str
    return m

def emit_mat(name, col, s):
    m = bpy.data.materials.new(name); m.use_nodes = True
    nt = m.node_tree; nt.nodes.remove(nt.nodes['Principled BSDF'])
    e = nt.nodes.new('ShaderNodeEmission'); e.inputs[0].default_value = hexc(col); e.inputs[1].default_value = s
    nt.links.new(e.outputs[0], nt.nodes['Material Output'].inputs[0]); return m

def link(ob):
    bpy.context.scene.collection.objects.link(ob); return ob

def rock(seed, scale=1.0, col='#2a3438'):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=5, radius=1.0)
    r = bpy.context.object; r.scale = (1.6*scale, 1.3*scale, 0.55*scale); r.location = (0, 0, -0.35*scale)
    d = r.modifiers.new('d', 'DISPLACE'); t = bpy.data.textures.new('rt%d' % seed, 'CLOUDS'); t.noise_scale = 0.5
    d.texture = t; d.strength = 0.35
    r.data.materials.append(mat('rock', col, sss=0.0, rough=0.9, bump=1.0))
    bpy.ops.object.shade_smooth()
    # sand floor
    bpy.ops.mesh.primitive_plane_add(size=40, location=(0, 0, -0.55*scale))
    f = bpy.context.object; f.data.materials.append(mat('sand', '#3b4a46', sss=0, rough=1, bump=0.3))

def scene_lights(key_col='#9EF5FF', rim_col='#4DEAFF', glow=None, glow_str=0):
    sc = bpy.context.scene
    l = bpy.data.lights.new('sun', 'SPOT'); l.energy = 900; l.spot_size = math.radians(55); l.color = hexc(key_col)[:3]
    l.shadow_soft_size = 1.5
    o = bpy.data.objects.new('sun', l); link(o); o.location = (1.5, -1.5, 7); o.rotation_euler = (math.radians(15), math.radians(10), 0)
    l2 = bpy.data.lights.new('rim', 'AREA'); l2.energy = 250; l2.size = 4; l2.color = hexc(rim_col)[:3]
    o2 = bpy.data.objects.new('rim', l2); link(o2); o2.location = (-3, 4, 3); o2.rotation_euler = (math.radians(-60), math.radians(-35), 0)
    if glow:
        l3 = bpy.data.lights.new('glow', 'POINT'); l3.energy = glow_str; l3.color = hexc(glow)[:3]; l3.shadow_soft_size = 1
        o3 = bpy.data.objects.new('glow', l3); link(o3); o3.location = (0, -0.6, 1.2)
    # haze volume
    bpy.ops.mesh.primitive_cube_add(size=30, location=(0, 0, 5))
    v = bpy.context.object; vm = bpy.data.materials.new('haze'); vm.use_nodes = True
    nt = vm.node_tree; nt.nodes.remove(nt.nodes['Principled BSDF'])
    vs = nt.nodes.new('ShaderNodeVolumePrincipled'); vs.inputs['Density'].default_value = 0.035
    vs.inputs['Color'].default_value = hexc('#62DDFD')
    nt.links.new(vs.outputs[0], nt.nodes['Material Output'].inputs['Volume'])
    v.data.materials.append(vm)
    # floating specks
    sm = emit_mat('speck', '#9EF5FF', 6)
    rnd = random.Random(7)
    for i in range(26):
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=rnd.uniform(0.008, 0.02),
            location=(rnd.uniform(-2.5, 2.5), rnd.uniform(-1.5, 2.5), rnd.uniform(0.0, 3.2)))
        bpy.context.object.data.materials.append(sm)

def camera(dist=5.2, h=1.6, look=(0, 0, 0.9), lens=60, fstop=2.8):
    cd = bpy.data.cameras.new('cam'); cd.lens = lens
    cd.dof.use_dof = True; cd.dof.aperture_fstop = fstop
    c = bpy.data.objects.new('cam', cd); link(c)
    c.location = (0, -dist, h)
    d = Vector(look) - c.location; c.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler()
    cd.dof.focus_distance = d.length
    bpy.context.scene.camera = c

# ---------------------------------------------------------------- geometry builders
def tubes_from_segments(segs, name, m, res=8):
    """segs: list of (p0, p1, r0, r1). Build a skinned mesh via curves."""
    cu = bpy.data.curves.new(name, 'CURVE'); cu.dimensions = '3D'
    cu.bevel_depth = 1.0; cu.bevel_resolution = 3; cu.use_fill_caps = True
    for p0, p1, r0, r1 in segs:
        sp = cu.splines.new('POLY'); sp.points.add(1)
        sp.points[0].co = (*p0, 1); sp.points[0].radius = r0
        sp.points[1].co = (*p1, 1); sp.points[1].radius = r1
    ob = bpy.data.objects.new(name, cu); link(ob); ob.data.materials.append(m)
    return ob

def branch_tree(rnd, start, direc, length, radius, depth, spread, segs, taper=0.72, lenf=0.78, kids=(2, 3), up=0.35, wobble=0.25, planar=False):
    p = Vector(start); d = Vector(direc).normalized()
    n = 4
    for i in range(n):
        d = (d + Vector((rnd.uniform(-wobble, wobble), 0 if planar else rnd.uniform(-wobble, wobble), up * 0.4))).normalized()
        q = p + d * (length / n)
        r0 = radius * (1 - 0.25 * i / n); r1 = radius * (1 - 0.25 * (i + 1) / n)
        segs.append((tuple(p), tuple(q), r0, r1)); p = q
    if depth <= 0:
        segs.append((tuple(p), tuple(p + d * radius * 0.6), radius * 0.75, radius * 0.45))
        return
    for k in range(rnd.randint(*kids)):
        ang = rnd.uniform(-spread, spread)
        if planar:
            nd = Matrix.Rotation(ang, 3, 'Y') @ d
        else:
            axis = d.orthogonal().normalized(); axis.rotate(Matrix.Rotation(rnd.uniform(0, 6.28), 3, d))
            nd = Matrix.Rotation(ang, 3, axis) @ d
        nd = (nd + Vector((0, 0, up))).normalized()
        branch_tree(rnd, p, nd, length * lenf, radius * taper, depth - 1, spread, segs, taper, lenf, kids, up, wobble, planar)

def build_branching(seed, m, trunks=5, length=0.55, radius=0.1, depth=3, spread=0.85, kids=(2, 3), taper=0.7, lenf=0.8, up=0.15, wobble=0.3, planar=False, width=0.5):
    rnd = random.Random(seed); segs = []
    for t in range(trunks):
        a = t / trunks * 6.28 + rnd.uniform(-0.4, 0.4)
        start = (math.cos(a) * width * rnd.random() if not planar else rnd.uniform(-width, width), 0 if planar else math.sin(a) * width * rnd.random(), 0)
        d = (rnd.uniform(-0.4, 0.4), 0 if planar else rnd.uniform(-0.4, 0.4), 1)
        branch_tree(rnd, start, d, length, radius, depth, spread, segs, taper, lenf, kids, up, wobble, planar)
    return tubes_from_segments(segs, 'coral', m)

def build_brain(seed, m, r=1.0, ridge=14):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=128, ring_count=64, radius=r)
    o = bpy.context.object; o.scale = (1.0, 0.9, 0.62); o.location = (0, 0, -0.05)
    t = bpy.data.textures.new('wave%d' % seed, 'WOOD'); t.wood_type = 'RINGNOISE'; t.noise_basis_2 = 'SIN'
    t.noise_scale = 0.12; t.turbulence = 9; t.noise_type = 'SOFT_NOISE'
    d = o.modifiers.new('d', 'DISPLACE'); d.texture = t; d.strength = 0.07; d.mid_level = 0.5
    o.data.materials.append(m); bpy.ops.object.shade_smooth(); return o

def build_tubes(seed, m, n=18, h=(0.5, 1.0), r=(0.06, 0.1), spread=0.6, tip=1.25, bend=0.15, tipmat=None, segments=4):
    rnd = random.Random(seed); segs = []; tips = []
    for i in range(n):
        a = rnd.uniform(0, 6.28); rr = spread * math.sqrt(rnd.random())
        p = Vector((math.cos(a) * rr, math.sin(a) * rr, -0.05)); H = rnd.uniform(*h); R = rnd.uniform(*r)
        d = Vector((p.x * 0.4 + rnd.uniform(-bend, bend), p.y * 0.4 + rnd.uniform(-bend, bend), 1)).normalized()
        for s in range(segments):
            d = (d + Vector((rnd.uniform(-bend, bend), rnd.uniform(-bend, bend), 0.1))).normalized()
            q = p + d * H / segments; segs.append((tuple(p), tuple(q), R, R)); p = q
        tips.append((p, R * tip))
    ob = tubes_from_segments(segs, 'coral', m)
    for p, R in tips:
        bpy.ops.mesh.primitive_uv_sphere_add(radius=R, location=p, segments=16, ring_count=10)
        s = bpy.context.object; s.data.materials.append(tipmat or m); bpy.ops.object.shade_smooth()
    return ob

def build_bubbles(seed, m, n=70, spread=0.8):
    rnd = random.Random(seed)
    for i in range(n):
        a = rnd.uniform(0, 6.28); rr = spread * math.sqrt(rnd.random())
        z = 0.55 * (1 - (rr / spread) ** 2) + rnd.uniform(-0.05, 0.1)
        bpy.ops.mesh.primitive_uv_sphere_add(radius=rnd.uniform(0.1, 0.19), location=(math.cos(a) * rr, math.sin(a) * rr, z), segments=24, ring_count=14)
        o = bpy.context.object; o.scale = (1, 1, rnd.uniform(0.85, 1.15)); o.data.materials.append(m); bpy.ops.object.shade_smooth()

def build_crown(seed, m, n=26, h=1.0, r=0.06, ring=0.45, flare=0.9, tipmat=None, dots=0):
    rnd = random.Random(seed); segs = []; tips = []
    bpy.ops.mesh.primitive_cylinder_add(radius=ring * 0.9, depth=0.6, location=(0, 0, 0.15), vertices=48)
    base = bpy.context.object; base.data.materials.append(m); bpy.ops.object.shade_smooth()
    for i in range(n):
        a = i / n * 6.28 + rnd.uniform(-0.1, 0.1)
        p = Vector((math.cos(a) * ring, math.sin(a) * ring, 0.4)); d = Vector((math.cos(a) * flare, math.sin(a) * flare, 1)).normalized()
        L = h * rnd.uniform(0.7, 1.1)
        for s in range(5):
            d = (d + Vector((math.cos(a) * 0.12, math.sin(a) * 0.12, -0.05)) + Vector((rnd.uniform(-.1, .1), rnd.uniform(-.1, .1), 0))).normalized()
            q = p + d * L / 5; segs.append((tuple(p), tuple(q), r * (1 - s * 0.12), r * (1 - (s + 1) * 0.12))); p = q
        tips.append(p)
    tubes_from_segments(segs, 'coral', m)
    if tipmat:
        for p in tips:
            bpy.ops.mesh.primitive_uv_sphere_add(radius=r * 0.9, location=p, segments=12, ring_count=8)
            bpy.context.object.data.materials.append(tipmat)
    if dots:
        dm = tipmat
        for i in range(dots):
            a = rnd.uniform(0, 6.28); z = rnd.uniform(0.3, 1.2)
            rr = ring + (z - 0.4) * flare * 0.8
            bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=0.018, location=(math.cos(a) * rr, math.sin(a) * rr, z))
            bpy.context.object.data.materials.append(dm)

def build_bloom(seed, m, layers=4, petals=9, glowmat=None):
    rnd = random.Random(seed)
    for L in range(layers):
        n = petals + L * 2; length = 1.1 - L * 0.18; tilt = 0.35 + L * 0.28
        for i in range(n):
            a = i / n * 6.28 + L * 0.3
            bpy.ops.mesh.primitive_uv_sphere_add(radius=1, segments=24, ring_count=12)
            o = bpy.context.object; o.scale = (length * 0.5, 0.17, 0.045)
            o.location = (math.cos(a) * length * 0.45, math.sin(a) * length * 0.45, 0.35 + L * 0.12)
            o.rotation_euler = (0, -tilt, a); o.rotation_mode = 'ZYX'; o.rotation_euler = (0, -tilt, a)
            o.data.materials.append(m); bpy.ops.object.shade_smooth()
    bpy.ops.mesh.primitive_cylinder_add(radius=0.18, depth=0.7, location=(0, 0, 0.0)); bpy.context.object.data.materials.append(m)
    if glowmat:
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.2, location=(0, 0, 0.72)); bpy.context.object.data.materials.append(glowmat)

def build_lattice(seed, m, veinmat):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=3, radius=0.95, location=(0, 0, 0.15))
    o = bpy.context.object; o.scale = (1, 1, 0.8)
    bm = bmesh.new(); bm.from_mesh(o.data)
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z < -0.25], context='VERTS'); bm.to_mesh(o.data); bm.free()
    w = o.modifiers.new('w', 'WIREFRAME'); w.thickness = 0.06; w.use_replace = True
    s = o.modifiers.new('s', 'SUBSURF'); s.levels = 1; s.render_levels = 2
    o.data.materials.append(m); o.data.materials.append(veinmat); w.material_offset = 1
    bpy.ops.object.shade_smooth()

def build_spire(seed, m, glowmat):
    rnd = random.Random(seed); segs = []
    p = Vector((0, 0, -0.1)); r = 0.32
    for i in range(22):
        t = i / 22; a = t * 9
        q = Vector((math.sin(a) * 0.22 * (1 - t), math.cos(a) * 0.18 * (1 - t), -0.1 + t * 3.0))
        segs.append((tuple(p), tuple(q), r, r * 0.95)); p = q; r *= 0.93
        if i % 3 == 1:
            ang = rnd.uniform(0, 6.28); d = Vector((math.cos(ang), math.sin(ang), 0.8)).normalized()
            e = q + d * rnd.uniform(0.25, 0.55) * (1 - t * 0.6)
            segs.append((tuple(q), tuple(e), r * 0.55, r * 0.15))
    tubes_from_segments(segs, 'coral', m)
    for i in range(18):
        t = rnd.uniform(0.1, 0.95); a = t * 9
        c = Vector((math.sin(a) * 0.22 * (1 - t), math.cos(a) * 0.18 * (1 - t), -0.1 + t * 3.0))
        ang = rnd.uniform(0, 6.28); rr = 0.32 * (0.93 ** (t * 22)) * 1.02
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=0.025, location=c + Vector((math.cos(ang) * rr, math.sin(ang) * rr, 0)))
        bpy.context.object.data.materials.append(glowmat)

# ---------------------------------------------------------------- species
# rarity glow strengths
G = {'Common': 0.0, 'Uncommon': 1.5, 'Rare': 5, 'Epic': 9, 'Legendary': 14}

def species(sid, seed=1):
    """Builds one species into the current scene. Returns (camera kwargs, light kwargs)."""
    cam = {}; lit = {}
    if sid == 'reef_common':
        build_branching(seed, mat('c', '#b7956a', sss=0.3), trunks=6, depth=3)
    elif sid == 'pebble_brain':
        build_brain(seed, mat('c', '#e3cfa8', sss=0.4, bump=0.6)); cam = dict(h=1.8, look=(0, 0, 0.3), dist=4.6)
    elif sid == 'sand_finger':
        build_branching(seed, mat('c', '#d7c39b', sss=0.35, bump=1.0), trunks=14, length=0.55, radius=0.1, depth=1, spread=0.35, kids=(1, 2), taper=0.9, lenf=0.8, up=0.8, width=0.7)
        cam = dict(look=(0, 0, 0.5), dist=4.6)
    elif sid == 'puffball_tubes':
        build_tubes(seed, mat('c', '#e9e1cf', sss=0.5), n=26, h=(0.35, 0.8), r=(0.05, 0.07), tip=1.7, bend=0.18)
        cam = dict(look=(0, 0, 0.5), dist=4.4)
    elif sid == 'reef_uncommon':
        build_branching(seed, mat('c', '#7fcab8', emit='#9EF5FF', emit_str=G['Uncommon'], sss=0.35), trunks=6, depth=3)
    elif sid == 'pink_lace':
        build_branching(seed, mat('c', '#f0a3c4', emit='#FF93C2', emit_str=1.2, sss=0.5), trunks=7, length=0.7, radius=0.035, depth=4, spread=0.6, kids=(2, 3), taper=0.8, lenf=0.75, planar=True, width=0.6)
    elif sid == 'butter_staghorn':
        build_branching(seed, mat('c', '#f1d98a', emit='#FFF1B4', emit_str=1.2, sss=0.35), trunks=5, length=1.1, radius=0.1, depth=2, spread=0.55, kids=(2, 3), taper=0.8, lenf=0.85, up=0.25)
        lit = dict(key_col='#9EF5FF')
    elif sid == 'mint_bubble':
        build_bubbles(seed, mat('c', '#a6f0cf', emit='#9EF5FF', emit_str=1.0, sss=0.6, rough=0.2, alpha=0.5, tip_glow=False, bump=0.05))
        cam = dict(look=(0, 0, 0.3), dist=4.6)
    elif sid == 'reef_rare':
        build_branching(seed, mat('c', '#FF73B5', emit='#FF93C2', emit_str=G['Rare'], sss=0.4), trunks=6, depth=3)
        lit = dict(glow='#FF73B5', glow_str=120)
    elif sid == 'plum_feather':
        build_branching(seed, mat('c', '#6b2a63', emit='#FF73B5', emit_str=4, sss=0.4), trunks=6, length=1.0, radius=0.035, depth=3, spread=0.5, kids=(3, 5), taper=0.75, lenf=0.55, up=0.5)
        lit = dict(glow='#FF5D8F', glow_str=90, key_col='#62DDFD')
    elif sid == 'ember_fan':
        build_branching(seed, mat('c', '#a8331c', emit='#FF5D3A', emit_str=6, sss=0.4), trunks=5, length=0.8, radius=0.035, depth=4, spread=0.55, kids=(2, 3), taper=0.8, lenf=0.78, planar=True, width=0.4, up=0.5)
        lit = dict(glow='#FF5D3A', glow_str=140, key_col='#4DEAFF')
    elif sid == 'tidepipe_organ':
        build_tubes(seed, mat('c', '#c8486a', emit='#FF93C2', emit_str=4, sss=0.4), n=30, h=(0.7, 1.6), r=(0.06, 0.09), tip=1.0, bend=0.03, spread=0.5)
        lit = dict(glow='#FF5D8F', glow_str=100)
    elif sid == 'reef_epic':
        build_branching(seed, mat('c', '#C389FF', emit='#D7B4FF', emit_str=G['Epic'], sss=0.4), trunks=6, depth=3)
        lit = dict(glow='#A95CFF', glow_str=200)
    elif sid == 'velvet_crown':
        build_crown(seed, mat('c', '#6a2fb0', emit='#C389FF', emit_str=6, sss=0.5, bump=1.2), tipmat=emit_mat('t', '#D7B4FF', 12))
        lit = dict(glow='#A95CFF', glow_str=160)
    elif sid == 'glowvein_lattice':
        build_lattice(seed, mat('c', '#4b2a78', sss=0.3), emit_mat('v', '#4DEAFF', 9)); cam = dict(look=(0, 0, 0.4), dist=4.6)
        lit = dict(glow='#4DEAFF', glow_str=150)
    elif sid == 'wisp_tubes':
        build_tubes(seed, mat('c', '#d9c6ff', emit='#C389FF', emit_str=7, sss=0.7, alpha=0.6), n=22, h=(1.1, 2.0), r=(0.025, 0.04), tip=1.6, bend=0.22, segments=7, tipmat=emit_mat('t', '#D7B4FF', 14))
        lit = dict(glow='#A95CFF', glow_str=160)
    elif sid == 'reef_legendary':
        build_branching(seed, mat('c', '#FFB649', emit='#FFD680', emit_str=G['Legendary'], sss=0.4), trunks=6, depth=3)
        lit = dict(glow='#FFB649', glow_str=280)
    elif sid == 'abyss_bloom':
        build_bloom(seed, mat('c', '#e8a33a', emit='#FFD680', emit_str=8, sss=0.6), glowmat=emit_mat('g', '#FFF1B4', 30))
        lit = dict(glow='#FFB649', glow_str=260)
    elif sid == 'starlit_crown':
        build_crown(seed, mat('c', '#2a3a6b', emit='#FFD680', emit_str=2, sss=0.4), n=30, h=1.2, r=0.05, flare=0.6, tipmat=emit_mat('t', '#FFF1B4', 25), dots=60)
        lit = dict(glow='#FFB649', glow_str=200)
    elif sid == 'kraken_spire':
        build_spire(seed, mat('c', '#5a3a2a', emit='#FFB649', emit_str=10, sss=0.3, bump=1.4), emit_mat('g', '#FFD680', 20))
        cam = dict(look=(0, 0, 1.3), dist=6.2, h=1.8); lit = dict(glow='#FFB649', glow_str=240)
    elif sid.startswith('future_'):
        k = int(sid.split('_')[1]); rnd = random.Random(k * 31)
        kind = k % 6; m = mat('c', '#8899aa', sss=0.3)
        if kind == 0: build_branching(k, m, trunks=rnd.randint(4, 8), depth=3, spread=rnd.uniform(0.4, 0.9))
        elif kind == 1: build_tubes(k, m, n=rnd.randint(14, 30), h=(0.4, 1.4), r=(0.04, 0.09))
        elif kind == 2: build_crown(k, m, n=rnd.randint(16, 30), flare=rnd.uniform(0.5, 1.0))
        elif kind == 3: build_branching(k, m, trunks=6, length=0.7, radius=0.04, depth=4, planar=True, width=0.5)
        elif kind == 4: build_bubbles(k, m, n=rnd.randint(30, 70))
        else: build_brain(k, m); cam = dict(h=1.8, look=(0, 0, 0.3), dist=4.6)
    return cam, lit

def fit(margin=1.25):
    pts = []
    for o in bpy.context.scene.objects:
        if o.type in ('MESH', 'CURVE'):
            mn = o.active_material.name.split('.')[0] if o.active_material else ''
            if mn in ('rock', 'sand', 'speck', 'haze') or o.dimensions.length > 25: continue
            for c in o.bound_box: pts.append(o.matrix_world @ Vector(c))
    pts = [p for p in pts if p.z > -0.2 and abs(p.x) < 4 and abs(p.y) < 4]
    if not pts: return
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), max(-0.2, min(p.z for p in pts))))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    ctr = (lo + hi) / 2; ctr.z = lo.z + (hi.z - lo.z) * 0.45
    size = max(hi.x - lo.x, hi.z - lo.z + 0.6) * margin
    c = bpy.context.scene.camera; lens = c.data.lens
    dist = size / 2 / math.tan(math.atan(18 / lens))
    dirv = Vector((0, -1, 0.28)).normalized()
    c.location = ctr + dirv * dist
    d = ctr - c.location; c.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler(); c.data.dof.focus_distance = d.length

def render(sid, seed=1, res=512, samples=40):
    sc = reset(); sc.render.resolution_x = sc.render.resolution_y = res; sc.cycles.samples = samples
    cam, lit = species(sid, seed)
    rock(seed)
    scene_lights(**lit)
    camera(**cam)
    fit()
    path = os.path.join(OUT, sid + '.png'); sc.render.filepath = path
    bpy.ops.render.render(write_still=True)
    return path
