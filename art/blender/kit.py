"""
Kit de rendu cartoon des Pétaradeurs (Blender 5 / module bpy).

Toutes les formes sont créées en code : pas d'asset externe. Les unités sont des
studs Roblox, avec Y vers le haut comme dans Roblox (converti en Z-haut pour Blender).
Chaque objet porte un nom « Objet_Matériau » (ex. Caisse_Bois, Caisse_Metal) :
c'est la même convention que les pièces du jeu, une texture par matériau.
"""

import math

import bpy
from mathutils import Euler, Matrix, Vector

OUTLINE = 0.06  # épaisseur du contour noir, en studs


def rgb(r, g, b):
    """Couleur sRGB 0-255 → linéaire (Blender travaille en linéaire)."""

    def lin(c):
        c = c / 255
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4

    return (lin(r), lin(g), lin(b), 1.0)


# Palette commune avec src/shared/Config.luau et CharacterService
SKIN = rgb(255, 205, 160)
DARK = rgb(60, 55, 60)
RED = rgb(226, 72, 52)
CREAM = rgb(245, 232, 205)
BLUE = rgb(70, 160, 235)
MUSTARD = rgb(232, 184, 60)
YELLOW = rgb(250, 200, 40)
WOOD = rgb(176, 120, 70)
DARKWOOD = rgb(120, 78, 48)
METAL = rgb(150, 155, 165)
WHITE = rgb(245, 245, 245)
BLACK = rgb(20, 18, 22)


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    scene.render.film_transparent = False
    try:
        scene.eevee.taa_render_samples = 16
    except AttributeError:
        pass
    world = bpy.data.worlds.new("Ciel")
    world.use_nodes = True
    scene.world = world
    return scene


def rb(x, y, z):
    """Coordonnées Roblox (Y haut, -Z devant) → Blender (Z haut)."""
    return Vector((x, -z, y))


# ----------------------------------------------------------------------------
# Matériaux cel-shading : 3 tons nets, plus un contour noir par coque inversée
# ----------------------------------------------------------------------------
_materials = {}


def toon(name, color, emit=False):
    key = (name, tuple(round(c, 4) for c in color), emit)
    if key in _materials:
        return _materials[key]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    for n in list(nt.nodes):
        nt.nodes.remove(n)
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    emission = nt.nodes.new("ShaderNodeEmission")
    nt.links.new(emission.outputs[0], out.inputs[0])
    if emit:
        emission.inputs["Color"].default_value = color
        emission.inputs["Strength"].default_value = 1.0
    else:
        diffuse = nt.nodes.new("ShaderNodeBsdfDiffuse")
        diffuse.inputs["Color"].default_value = (1, 1, 1, 1)
        to_rgb = nt.nodes.new("ShaderNodeShaderToRGB")
        bw = nt.nodes.new("ShaderNodeRGBToBW")
        ramp = nt.nodes.new("ShaderNodeValToRGB")
        ramp.color_ramp.interpolation = "CONSTANT"
        els = ramp.color_ramp.elements
        els[0].position = 0.0
        els[0].color = (0.55, 0.52, 0.68, 1)  # ombre légèrement bleutée
        els[1].position = 0.36
        els[1].color = (0.8, 0.79, 0.88, 1)
        e = els.new(0.6)
        e.color = (1.0, 1.0, 1.0, 1)
        e2 = els.new(0.93)
        e2.color = (1.1, 1.08, 1.03, 1)  # reflet
        mix = nt.nodes.new("ShaderNodeMix")
        mix.data_type = "RGBA"
        mix.blend_type = "MULTIPLY"
        mix.inputs["Factor"].default_value = 1.0
        mix.inputs[6].default_value = color  # A
        nt.links.new(diffuse.outputs[0], to_rgb.inputs[0])
        nt.links.new(to_rgb.outputs[0], bw.inputs[0])
        nt.links.new(bw.outputs[0], ramp.inputs[0])
        nt.links.new(ramp.outputs[0], mix.inputs[7])  # B
        nt.links.new(mix.outputs[2], emission.inputs["Color"])
        emission.inputs["Strength"].default_value = 1.0
    _materials[key] = m
    return m


def outline_material():
    if "Contour" in bpy.data.materials:
        return bpy.data.materials["Contour"]
    m = bpy.data.materials.new("Contour")
    m.use_nodes = True
    nt = m.node_tree
    for n in list(nt.nodes):
        nt.nodes.remove(n)
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs["Color"].default_value = BLACK
    nt.links.new(em.outputs[0], out.inputs[0])
    m.use_backface_culling = True
    return m


def finish(obj, color, name=None, outline=True, emit=False, bevel=0.0, smooth=False, thickness=None):
    if name:
        obj.name = name
    obj.data.materials.clear()
    obj.data.materials.append(toon(obj.name.split(".")[0], color, emit))
    if bevel > 0:
        mod = obj.modifiers.new("Arrondi", "BEVEL")
        mod.width = bevel
        mod.segments = 3
        mod.limit_method = "ANGLE"
    if smooth:
        for poly in obj.data.polygons:
            poly.use_smooth = True
    if outline:
        obj.data.materials.append(outline_material())
        sol = obj.modifiers.new("Contour", "SOLIDIFY")
        sol.thickness = -(thickness or OUTLINE)
        sol.use_flip_normals = True
        sol.use_rim = False
        sol.material_offset = 1
        sol.offset = 1
    return obj


def _place(obj, pos, rot, parent):
    obj.location = pos
    if rot:
        obj.rotation_euler = Euler([math.radians(a) for a in rot], "XYZ")
    if parent:
        obj.parent = parent
    return obj


def box(name, size, pos, color, rot=None, parent=None, bevel=0.08, **kw):
    """size et pos en studs Roblox (X, Y haut, Z)."""
    bpy.ops.mesh.primitive_cube_add(size=1)
    obj = bpy.context.active_object
    obj.scale = (size[0], size[2], size[1])
    bpy.ops.object.transform_apply(scale=True)
    _place(obj, rb(*pos), rot, parent)
    return finish(obj, color, name, bevel=bevel, **kw)


def cyl(name, radius, depth, pos, color, rot=None, parent=None, verts=32, bevel=0.05, **kw):
    """Cylindre vertical (axe Y Roblox)."""
    bpy.ops.mesh.primitive_cylinder_add(radius=radius, depth=depth, vertices=verts)
    obj = bpy.context.active_object
    _place(obj, rb(*pos), rot, parent)
    for poly in obj.data.polygons:
        poly.use_smooth = abs(poly.normal.z) < 0.5
    return finish(obj, color, name, bevel=bevel, **kw)


def prism(name, size, pos, color, rot=None, parent=None, **kw):
    """Prisme triangulaire (toit à deux pans) : base size[0] x size[2], faîte à size[1]."""
    w, h, d = size[0] / 2, size[1], size[2] / 2
    verts = [(-w, -d, 0), (w, -d, 0), (0, -d, h), (-w, d, 0), (w, d, 0), (0, d, h)]
    faces = [(0, 1, 2), (3, 5, 4), (0, 3, 4, 1), (1, 4, 5, 2), (2, 5, 3, 0)]
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    _place(obj, rb(*pos), rot, parent)
    return finish(obj, color, name, **kw)


def ring(name, radius, thick, pos, color, rot=None, parent=None, **kw):
    bpy.ops.mesh.primitive_torus_add(major_radius=radius, minor_radius=thick, major_segments=32, minor_segments=8)
    obj = bpy.context.active_object
    _place(obj, rb(*pos), rot, parent)
    return finish(obj, color, name, smooth=True, outline=False, **kw)


def ball(name, radius, pos, color, scale=(1, 1, 1), parent=None, **kw):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=radius, segments=32, ring_count=16)
    obj = bpy.context.active_object
    obj.scale = (scale[0], scale[2], scale[1])
    bpy.ops.object.transform_apply(scale=True)
    _place(obj, rb(*pos), None, parent)
    return finish(obj, color, name, smooth=True, **kw)


def cone(name, r1, r2, depth, pos, color, rot=None, parent=None, verts=24, **kw):
    bpy.ops.mesh.primitive_cone_add(radius1=r1, radius2=r2, depth=depth, vertices=verts)
    obj = bpy.context.active_object
    _place(obj, rb(*pos), rot, parent)
    return finish(obj, color, name, smooth=True, **kw)


def empty(name, pos=(0, 0, 0), rot=None, parent=None, scale=1.0):
    obj = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(obj)
    obj.scale = (scale, scale, scale)
    return _place(obj, rb(*pos), rot, parent)


# ----------------------------------------------------------------------------
# Personnages : même silhouette en blocs que dans le jeu, version « finie »
# ----------------------------------------------------------------------------
def face(head_parent, mood="grin"):
    """Yeux et bouche cartoon sur la face avant d'une tête de 1,2 stud."""
    for x in (-0.24, 0.24):
        ball("Oeil_Blanc", 0.17, (x, 0.12, -0.6), WHITE, scale=(1, 1.25, 0.45), parent=head_parent, thickness=0.03)
        ball("Oeil_Pupille", 0.085, (x + 0.02, 0.1, -0.68), BLACK, scale=(1, 1.3, 0.5), parent=head_parent, outline=False)
        box("Sourcil", (0.3, 0.07, 0.06), (x, 0.38, -0.63), DARK, rot=(0, (-12 if x < 0 else 12), 0),
            parent=head_parent, outline=False, bevel=0.02)
    if mood == "grin":
        box("Bouche", (0.55, 0.2, 0.06), (0, -0.27, -0.62), rgb(90, 30, 35), parent=head_parent, thickness=0.03,
            bevel=0.06)
        box("Dents", (0.45, 0.07, 0.04), (0, -0.21, -0.655), WHITE, parent=head_parent, outline=False, bevel=0.02)
    else:  # « o » de surprise / cri
        ball("Bouche", 0.14, (0, -0.28, -0.6), rgb(90, 30, 35), scale=(1, 1.2, 0.4), parent=head_parent,
             thickness=0.03)


def character(cls, team_color, accent, pos=(0, 0, 0), rot=(0, 0, 0), pose="idle", mood="grin", scale=1.0,
              head_scale=1.0):
    """Personnage en blocs (proportions R15 du jeu). pos = pieds au sol."""
    root = empty(cls, pos, rot, scale=scale)
    legs_h = 2.0
    # Jambes
    for side, x in (("G", -0.5), ("D", 0.5)):
        swing = {"run": (-30 if x < 0 else 35), "jump": (35 if x < 0 else -15)}.get(pose, 0)
        hip = empty("Hanche" + side, (x, legs_h, 0), (swing, 0, 0), parent=root)
        box("Jambe" + side + "_Tissu", (0.95, 2.0, 0.95), (0, -1.0, 0), DARK, parent=hip, bevel=0.12)
        box("Chaussure" + side + "_Cuir", (1.0, 0.45, 1.25), (0, -1.85, -0.12), rgb(90, 60, 45), parent=hip,
            bevel=0.15)
    # Torse
    torso = empty("Torse", (0, legs_h + 1.0, 0), parent=root)
    box("Torse_Tissu", (2.0, 2.0, 1.0), (0, 0, 0), team_color, parent=torso, bevel=0.15)
    box("Ceinture_Cuir", (2.05, 0.3, 1.05), (0, -0.85, 0), DARK, parent=torso, bevel=0.06)
    box("Boucle_Metal", (0.4, 0.3, 0.1), (0, -0.85, -0.55), YELLOW, parent=torso, bevel=0.04)
    # Bras : le droit tient l'arme vers l'avant
    arms = {}
    for side, x in (("G", -1.5), ("D", 1.5)):
        if pose == "aim" or pose == "run":
            r = (85 if side == "D" else 75, (0 if side == "D" else -10), (-35 if side == "G" else 0))
        elif pose == "cheer":
            r = (0, (150 if side == "G" else -150), 0)
        else:
            r = (8, (12 if side == "G" else -12), 0)
        shoulder = empty("Epaule" + side, (x, 0.75, 0), r, parent=torso)
        box("Bras" + side + "_Tissu", (0.95, 1.4, 0.95), (0, -0.55, 0), team_color, parent=shoulder, bevel=0.12)
        ball("Main" + side + "_Peau", 0.5, (0, -1.45, 0), SKIN, parent=shoulder)
        arms[side] = shoulder
    # Tête
    head = empty("Tete", (0, 1.0 + 0.7 * head_scale, 0), parent=torso, scale=head_scale)
    cyl("Tete_Peau", 0.68, 1.25, (0, 0, 0), SKIN, parent=head, bevel=0.28)
    face(head, mood)
    gear = {"head": head, "torso": torso, "root": root, "arms": arms}
    dress(cls, gear, team_color, accent)
    return root, gear


def dress(cls, g, color, accent):
    head, torso = g["head"], g["torso"]
    if cls == "Bagarreur":
        ball("Casque_Plastique", 0.8, (0, 0.5, 0), YELLOW, scale=(1, 0.85, 1), parent=head)
        cyl("Visiere_Plastique", 1.02, 0.1, (0, 0.44, -0.1), YELLOW, parent=head, bevel=0.04)
        box("SacADos_Toile", (1.8, 2.0, 1.0), (0, 0.1, 1.05), accent, parent=torso, bevel=0.2)
        box("SacADos_Sangle", (1.9, 0.25, 1.1), (0, 0.4, 1.0), DARK, parent=torso, bevel=0.05)
    elif cls == "Pistonneur":
        cyl("Chapeau_Feutre", 0.66, 2.2, (0, 1.4, 0), DARK, parent=head, bevel=0.06)
        cyl("Chapeau_Bord", 1.0, 0.12, (0, 0.38, 0), DARK, parent=head, bevel=0.03)
        cyl("Ruban_Tissu", 0.68, 0.3, (0, 0.6, 0), color, parent=head, bevel=0.02)
        cyl("LongueVue_Laiton", 0.15, 0.9, (0.25, 0.12, -1.05), rgb(200, 170, 60), rot=(90, 0, 0), parent=head)
    elif cls == "GrosCalibre":
        ball("Ventre_Tissu", 1.7, (0, -0.4, -0.6), color, parent=torso)
        box("Epaulettes_Cuir", (4.2, 0.8, 1.6), (0, 0.9, 0), accent, parent=torso, bevel=0.25)
        cyl("Bonnet_Laine", 0.62, 0.7, (0, 0.6, 0), accent, parent=head, bevel=0.25)
        ball("Pompon_Laine", 0.28, (0, 1.05, 0), WHITE, parent=head)
    elif cls == "DocteurRustine":
        box("Blouse_Tissu", (2.3, 2.6, 1.3), (0, -0.3, 0), WHITE, parent=torso, bevel=0.15)
        box("Croix_Tissu", (0.9, 0.3, 0.08), (0.5, 0.5, -0.68), color, parent=torso, bevel=0.03)
        box("Croix2_Tissu", (0.3, 0.9, 0.08), (0.5, 0.5, -0.68), color, parent=torso, bevel=0.03)
        cyl("Seringue_Verre", 0.45, 4.0, (0, 0.6, 1.0), rgb(200, 230, 255), rot=(0, 20, 0), parent=torso)
        for x in (-0.25, 0.25):
            ring("Lunette_Metal", 0.22, 0.045, (x, 0.12, -0.7), BLACK, rot=(90, 0, 0), parent=head)
    elif cls == "Boumboum":
        cyl("Tonneau_Bois", 1.6, 3.2, (0, -0.3, 0), rgb(150, 100, 60), parent=torso, bevel=0.2)
        for y in (-1.2, 0.6):
            cyl("Cerclage_Metal", 1.65, 0.3, (0, y, 0), color, parent=torso, bevel=0.05)
        box("Meche_Corde", (0.25, 1.6, 0.25), (0.2, 1.3, 0), DARK, rot=(0, 0, -15), parent=head, bevel=0.05)
        ball("Etincelle_Feu", 0.32, (0.42, 2.15, 0), rgb(255, 210, 60), parent=head, emit=True)
    elif cls == "Fouine":
        box("Echarpe_Laine", (1.6, 0.5, 1.3), (0, 1.1, -0.1), color, parent=torso, bevel=0.15)
        box("BoutEcharpe_Laine", (0.5, 0.25, 3.2), (0.4, 1.0, 2.0), color, rot=(-15, 0, 10), parent=torso, bevel=0.08)
        box("Casquette_Toile", (1.3, 0.5, 1.5), (0, 0.6, 0.1), DARK, parent=head, bevel=0.2)
        box("Casquette_Visiere", (1.2, 0.12, 0.7), (0, 0.42, 0.85), DARK, parent=head, bevel=0.05)


def weapon(kind, parent_arm, team_color):
    """Arme tenue dans la main droite (bras levé vers l'avant)."""
    grip = empty("Arme", (0, -1.6, 0), (-90, 0, 0), parent=parent_arm)
    if kind == "Rivets":
        box("Fusil_Bois", (0.6, 0.7, 3.0), (0, 0.3, -0.9), WOOD, parent=grip, bevel=0.12)
        cyl("Canon_Metal", 0.22, 2.0, (0, 0.45, -2.9), METAL, rot=(90, 0, 0), parent=grip)
        box("Bande_Peinture", (0.65, 0.2, 1.8), (0, 0.7, -0.9), team_color, parent=grip, bevel=0.05)
        cyl("Rivets_Metal", 0.24, 0.45, (0, 0.8, -2.3), YELLOW, parent=grip)
    elif kind == "Piston":
        box("Canon_Metal", (0.7, 0.8, 4.2), (0, 0.35, -1.6), rgb(90, 90, 110), parent=grip, bevel=0.15)
        cyl("Piston_Laiton", 0.35, 1.2, (0, 0.4, -3.9), rgb(200, 170, 60), rot=(90, 0, 0), parent=grip)
        box("Bande_Peinture", (0.75, 0.2, 2.5), (0, 0.8, -1.4), team_color, parent=grip, bevel=0.05)
    elif kind == "Manivelle":
        box("Corps_Metal", (1.0, 1.0, 2.4), (0, 0.4, -1.2), rgb(110, 110, 100), parent=grip, bevel=0.2)
        for a in range(6):
            ang = a * math.pi / 3
            cyl("Canons_Metal", 0.14, 1.8, (0.32 * math.cos(ang), 0.4 + 0.32 * math.sin(ang), -3.2), METAL,
                rot=(90, 0, 0), parent=grip, verts=12, thickness=0.03)
        box("Manivelle_Bois", (0.2, 0.9, 0.2), (0.65, 0.6, -0.9), WOOD, parent=grip, bevel=0.04)
    elif kind == "Petards":
        cyl("Tube_Carton", 0.5, 3.2, (0, 0.5, -1.4), rgb(180, 60, 50), rot=(90, 0, 0), parent=grip)
        cyl("Bague_Metal", 0.55, 0.3, (0, 0.5, -2.8), MUSTARD, rot=(90, 0, 0), parent=grip)
    elif kind == "Bouchons":
        box("Pistolet_Plastique", (0.5, 0.6, 1.6), (0, 0.3, -0.6), rgb(230, 120, 160), parent=grip, bevel=0.15)
        cyl("Bouchon_Liege", 0.2, 0.35, (0, 0.38, -1.55), rgb(200, 160, 110), rot=(90, 0, 0), parent=grip)
    elif kind == "Pansements":
        cyl("Lanceur_Plastique", 0.4, 2.6, (0, 0.45, -1.2), WHITE, rot=(90, 0, 0), parent=grip)
        box("Croix_Peinture", (0.15, 0.5, 0.5), (0.42, 0.45, -1.0), RED, parent=grip, bevel=0.03)
    return grip


# ----------------------------------------------------------------------------
# Décor de Port-Frites (chaque pièce nommée par matériau)
# ----------------------------------------------------------------------------
def crate(pos, size=4.0, rot=0, name="Caisse"):
    root = empty(name, pos, (0, 0, rot))
    s = size
    box(name + "_Bois", (s * 0.94, s * 0.94, s * 0.94), (0, s / 2, 0), WOOD, parent=root, bevel=0.1)
    for y in (0.08, 0.92):  # renforts métal haut et bas
        for (w, d, x, z) in ((s, 0.18, 0, -s / 2), (s, 0.18, 0, s / 2), (0.18, s, -s / 2, 0), (0.18, s, s / 2, 0)):
            box(name + "_Metal", (w, s * 0.12, d), (x, s * y, z), METAL, parent=root, bevel=0.04, thickness=0.04)
    for x in (-1, 1):  # montants
        for z in (-1, 1):
            box(name + "_Metal", (0.2, s, 0.2), (x * s / 2, s / 2, z * s / 2), METAL, parent=root, bevel=0.04,
                thickness=0.04)
    box(name + "_Planche", (s * 1.25, s * 0.14, 0.06), (0, s / 2, -s * 0.48), DARKWOOD, rot=(0, 0, 45),
        parent=root, outline=False, bevel=0.02)
    return root


def barrel(pos, color=rgb(150, 100, 60), hoop=METAL, h=3.2, r=1.25):
    root = empty("Tonneau", pos)
    cyl("Tonneau_Bois", r, h, (0, h / 2, 0), color, parent=root, bevel=0.25)
    for y in (0.18, 0.82):
        cyl("Tonneau_Metal", r * 1.04, 0.22, (0, h * y, 0), hoop, parent=root, bevel=0.04, thickness=0.04)
    return root


def fries_stand(pos, rot=0):
    root = empty("BaraqueAFrites", pos, (0, 0, rot))
    box("Baraque_Bois", (8, 4.5, 5), (0, 2.25, 0), rgb(240, 225, 190), parent=root, bevel=0.15)
    box("Comptoir_Bois", (8.4, 0.4, 1.4), (0, 3.2, -2.9), DARKWOOD, parent=root, bevel=0.08)
    for i in range(5):  # store rayé
        box("Store_Toile", (1.7, 0.25, 2.2), (-3.4 + i * 1.7, 5.4, -2.6), RED if i % 2 == 0 else WHITE,
            rot=(-20, 0, 0), parent=root, bevel=0.04)
    box("Toit_Bois", (8.6, 0.6, 5.6), (0, 4.9, 0), DARKWOOD, parent=root, bevel=0.1)
    # Cornet géant sur le toit
    cone("Cornet_Carton", 1.0, 1.8, 3.0, (0, 6.9, 0), RED, parent=root, rot=(180, 0, 0))
    for i, (x, z, t) in enumerate(((-0.8, 0, 8), (-0.3, 0.4, -6), (0.2, -0.3, 4), (0.7, 0.2, -10), (0.1, 0.6, 12),
                                    (-0.5, -0.5, -3), (0.5, -0.6, 7))):
        box("Frite_Patate", (0.42, 3.2 + (i % 3) * 0.5, 0.42), (x, 9.3 + (i % 3) * 0.25, z), rgb(250, 205, 70),
            rot=(t, 0, t * 0.6), parent=root, bevel=0.08)
    return root


def dock(pos, length=40, width=14):
    root = empty("Quai", pos)
    n = int(length / 1.6)
    for i in range(n):
        box("Quai_Bois", (width, 0.5, 1.45), (0, 0, -length / 2 + i * 1.6), WOOD if i % 2 else DARKWOOD,
            parent=root, bevel=0.06, thickness=0.04)
    for x in (-width / 2, width / 2):
        for i in range(0, n, 4):
            cyl("Pilier_Bois", 0.45, 6, (x, -3, -length / 2 + i * 1.6), DARKWOOD, parent=root, bevel=0.1)
    return root


def lighthouse(pos, h=26):
    root = empty("Phare", pos)
    for i in range(6):
        y = i * h / 6
        cyl("Phare_Pierre", 2.6 - i * 0.18, h / 6, (0, y + h / 12, 0), RED if i % 2 == 0 else WHITE, parent=root,
            bevel=0.05)
    cyl("Lanterne_Verre", 1.4, 2.4, (0, h + 1.2, 0), rgb(255, 230, 120), parent=root, emit=True)
    cone("Toit_Metal", 2.0, 0.2, 2.0, (0, h + 3.4, 0), DARK, parent=root)
    return root


def cloud(pos, s=1.0):
    root = empty("Nuage", pos, scale=s)
    for (x, y, z, r) in ((0, 0, 0, 3), (3, -0.6, 0.5, 2.3), (-3.2, -0.8, 0.2, 2.1), (1.2, 1.5, 0.3, 2.2),
                         (-1.5, 1.0, -0.4, 2.0)):
        ball("Nuage_Vapeur", r, (x, y, z), rgb(235, 242, 250), parent=root, thickness=0.12, emit=True)
    return root


def explosion(pos, s=1.0, word=None):
    """Nuage de pétard cartoon : boules jaunes/orange/blanches et éclats."""
    root = empty("Pouf", pos, scale=s)
    cols = (rgb(255, 220, 60), rgb(255, 130, 30), rgb(255, 250, 220))
    pts = ((0, 0, 0, 1.6), (1.3, 0.5, 0.3, 1.1), (-1.2, 0.7, -0.2, 1.2), (0.3, 1.4, 0.2, 1.0), (-0.4, -0.9, 0.4, 0.9),
           (1.0, -0.8, -0.3, 0.8), (-1.5, -0.4, 0.5, 0.7))
    for i, (x, y, z, r) in enumerate(pts):
        ball("Pouf_Feu", r, (x, y, z), cols[i % 3], parent=root, emit=True, thickness=0.1)
    for a in range(8):
        ang = a * math.pi / 4 + 0.3
        box("Eclat_Feu", (0.35, 1.6, 0.35), (2.6 * math.cos(ang), 2.6 * math.sin(ang), 0), rgb(255, 150, 40),
            rot=(0, 90 - math.degrees(ang), 0), parent=root, emit=True, bevel=0.1, thickness=0.06)
    return root


def sardine(pos, rot=(0, 0, 0), s=1.0):
    root = empty("Sardine", pos, rot, scale=s)
    ball("Sardine_Or", 0.9, (0, 0, 0), rgb(255, 200, 50), scale=(1.8, 0.75, 0.45), parent=root)
    cone("Queue_Or", 0.6, 0.0, 0.8, (1.9, 0, 0), rgb(240, 170, 30), rot=(0, 90, 0), parent=root)
    ball("Oeil_Blanc", 0.18, (-1.05, 0.12, -0.32), WHITE, parent=root, thickness=0.03)
    ball("Oeil_Pupille", 0.09, (-1.1, 0.12, -0.42), BLACK, parent=root, outline=False)
    return root


# ----------------------------------------------------------------------------
# Lumière, ciel, caméra, rendu
# ----------------------------------------------------------------------------
def sky(top=rgb(70, 160, 235), bottom=rgb(200, 235, 255)):
    world = bpy.context.scene.world
    nt = world.node_tree
    for n in list(nt.nodes):
        nt.nodes.remove(n)
    out = nt.nodes.new("ShaderNodeOutputWorld")
    bg = nt.nodes.new("ShaderNodeBackground")
    tex = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].position = 0.4
    ramp.color_ramp.elements[0].color = bottom
    ramp.color_ramp.elements[1].position = 0.95
    ramp.color_ramp.elements[1].color = top
    nt.links.new(tex.outputs["Window"], sep.inputs[0])
    nt.links.new(sep.outputs[1], ramp.inputs[0])
    nt.links.new(ramp.outputs[0], bg.inputs[0])
    bg.inputs[1].default_value = 1.0
    # Le ciel se voit à la caméra mais éclaire peu : les tons du cel-shading restent nets.
    ambient = nt.nodes.new("ShaderNodeBackground")
    ambient.inputs[0].default_value = (0.3, 0.32, 0.4, 1)
    ambient.inputs[1].default_value = 1.0
    path = nt.nodes.new("ShaderNodeLightPath")
    mix = nt.nodes.new("ShaderNodeMixShader")
    nt.links.new(path.outputs["Is Camera Ray"], mix.inputs[0])
    nt.links.new(ambient.outputs[0], mix.inputs[1])
    nt.links.new(bg.outputs[0], mix.inputs[2])
    nt.links.new(mix.outputs[0], out.inputs[0])


def sun(direction=(-0.5, -0.7, -0.6), strength=2.1):
    """direction : sens de propagation de la lumière, en axes Blender."""
    data = bpy.data.lights.new("Soleil", "SUN")
    data.energy = strength
    data.angle = math.radians(2)
    try:
        data.use_shadow = True
    except AttributeError:
        pass
    obj = bpy.data.objects.new("Soleil", data)
    bpy.context.collection.objects.link(obj)
    obj.rotation_euler = Vector(direction).to_track_quat("-Z", "Y").to_euler()
    return obj


def water(pos=(0, -1.5, 0), size=600):
    bpy.ops.mesh.primitive_plane_add(size=size)
    obj = bpy.context.active_object
    obj.location = rb(*pos)
    return finish(obj, rgb(60, 150, 210), "Mer_Eau", outline=False)


def ground(pos, size, color, name="Sol_Pave"):
    return box(name, size, pos, color, outline=False, bevel=0)


def camera(pos, target, lens=35):
    data = bpy.data.cameras.new("Camera")
    data.lens = lens
    obj = bpy.data.objects.new("Camera", data)
    bpy.context.collection.objects.link(obj)
    obj.location = rb(*pos)
    direction = rb(*target) - obj.location
    obj.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    bpy.context.scene.camera = obj
    return obj


def render(path, w, h, samples=16):
    s = bpy.context.scene
    s.render.resolution_x = w
    s.render.resolution_y = h
    s.render.resolution_percentage = 100
    s.render.image_settings.file_format = "PNG"
    s.render.filepath = path
    try:
        s.eevee.taa_render_samples = samples
    except AttributeError:
        pass
    bpy.ops.render.render(write_still=True)


__all__ = ["Matrix"]


# ----------------------------------------------------------------------------
# Bétonnière (charge utile) et chantier
# ----------------------------------------------------------------------------
def mixer_truck(pos, rot=0, cab_color=YELLOW):
    root = empty("Betonniere", pos, (0, 0, rot))
    box("Chassis_Metal", (3.6, 0.8, 11), (0, 1.6, 0), DARK, parent=root, bevel=0.1)
    for z in (-3.6, 1.2, 3.6):
        for x in (-1.9, 1.9):
            cyl("Roue_Caoutchouc", 1.15, 0.9, (x, 1.15, z), BLACK, rot=(0, 90, 0), parent=root, bevel=0.2)
            cyl("Jante_Metal", 0.55, 0.95, (x, 1.15, z), METAL, rot=(0, 90, 0), parent=root, bevel=0.08,
                thickness=0.03)
    box("Cabine_Metal", (3.8, 3.4, 3.2), (0, 3.6, -3.9), cab_color, parent=root, bevel=0.35)
    box("Vitre_Verre", (3.4, 1.4, 0.1), (0, 4.4, -5.52), rgb(170, 225, 255), parent=root, bevel=0.1, emit=True,
        thickness=0.03)
    box("ParChoc_Metal", (4.0, 0.6, 0.5), (0, 1.6, -5.6), METAL, parent=root, bevel=0.15)
    for x in (-1.3, 1.3):
        ball("Phare_Verre", 0.35, (x, 2.5, -5.55), rgb(255, 245, 190), scale=(1, 1, 0.5), parent=root, emit=True)
    # Cuve tournante, rayée, inclinée vers l'arrière
    drum = empty("Cuve", (0, 4.5, 1.6), (-12, 0, 0), parent=root)
    for i in range(6):
        cyl("Cuve_Metal", 2.05 - abs(i - 2.2) * 0.22, 1.1, (0, 0, -2.7 + i * 1.08), ORANGE if i % 2 == 0 else WHITE,
            rot=(90, 0, 0), parent=drum, bevel=0.08)
    cyl("Goulotte_Metal", 0.5, 1.6, (0, 0.5, 3.9), METAL, rot=(110, 0, 0), parent=drum)
    return root


ORANGE = rgb(255, 140, 40)


def traffic_cone(pos, s=1.0):
    root = empty("Plot", pos, scale=s)
    box("Plot_Base", (1.4, 0.2, 1.4), (0, 0.1, 0), ORANGE, parent=root, bevel=0.05)
    cone("Plot_Plastique", 0.6, 0.12, 2.0, (0, 1.1, 0), ORANGE, parent=root)
    cyl("Plot_Bande", 0.42, 0.3, (0, 1.05, 0), WHITE, parent=root, outline=False)
    return root


def capture_zone(pos, radius=7, color=RED, letter_color=WHITE):
    root = empty("Zone", pos)
    cyl("Zone_Peinture", radius, 0.2, (0, 0.1, 0), color, parent=root, verts=48, bevel=0.05)
    cyl("Zone_Centre", radius * 0.8, 0.22, (0, 0.11, 0), rgb(235, 225, 205), parent=root, verts=48, outline=False)
    cyl("Mat_Metal", 0.2, 9, (0, 4.5, 0), METAL, parent=root)
    box("Drapeau_Tissu", (3.4, 2.2, 0.12), (1.8, 7.8, 0), color, rot=(0, 0, 0), parent=root, bevel=0.05)
    ball("Pommeau_Laiton", 0.35, (0, 9.1, 0), YELLOW, parent=root)
    return root


def scaffold(pos, w=8, h=10, d=3):
    root = empty("Echafaudage", pos)
    for x in (-w / 2, w / 2):
        for z in (-d / 2, d / 2):
            cyl("Echafaudage_Metal", 0.15, h, (x, h / 2, z), METAL, parent=root, verts=12, thickness=0.04)
    for y in range(1, int(h / 3.3) + 1):
        box("Planche_Bois", (w + 0.6, 0.25, d + 0.4), (0, y * 3.3, 0), WOOD, parent=root, bevel=0.05,
            thickness=0.04)
        box("Barre_Metal", (w, 0.15, 0.15), (0, y * 3.3 + 1.0, -d / 2), METAL, parent=root, bevel=0.03,
            outline=False)
    return root


def crane(pos, h=34, arm=26):
    root = empty("Grue", pos)
    box("Mat_Metal", (1.6, h, 1.6), (0, h / 2, 0), YELLOW, parent=root, bevel=0.1)
    box("Fleche_Metal", (arm, 1.2, 1.2), (arm * 0.35, h + 0.6, 0), YELLOW, parent=root, bevel=0.1)
    box("Contrepoids_Beton", (3, 2, 2), (-arm * 0.12, h - 0.6, 0), rgb(160, 160, 160), parent=root, bevel=0.1)
    box("Cabine_Metal", (2, 2, 2), (1.6, h - 1.2, 0), RED, parent=root, bevel=0.2)
    return root


def bricks(pos, n=3):
    root = empty("Briques", pos)
    for row in range(n):
        for i in range(3):
            box("Brique_Terre", (1.8, 0.8, 0.9), (i * 1.9 - 1.9 + (0.5 if row % 2 else 0), 0.4 + row * 0.82, 0),
                rgb(200, 90, 60), parent=root, bevel=0.06, thickness=0.04)
    return root


def house(pos, w=10, h=9, color=CREAM, roof=RED, rot=0):
    root = empty("Maison", pos, (0, 0, rot))
    box("Maison_Enduit", (w, h, 8), (0, h / 2, 0), color, parent=root, bevel=0.1)
    prism("Toit_Tuile", (w + 1.2, 4.0, 9.0), (0, h, 0), roof, parent=root)
    for x in (-w / 4, w / 4):
        box("Fenetre_Verre", (1.8, 2.2, 0.1), (x, h * 0.62, -4.02), rgb(170, 225, 255), parent=root, emit=True,
            bevel=0.05, thickness=0.03)
        box("Volet_Bois", (0.6, 2.3, 0.12), (x - 1.25, h * 0.62, -4.05), BLUE, parent=root, bevel=0.03,
            thickness=0.03)
        box("Volet_Bois", (0.6, 2.3, 0.12), (x + 1.25, h * 0.62, -4.05), BLUE, parent=root, bevel=0.03,
            thickness=0.03)
    box("Porte_Bois", (1.8, 3.2, 0.12), (0, 1.6, -4.04), DARKWOOD, parent=root, bevel=0.05, thickness=0.03)
    return root
