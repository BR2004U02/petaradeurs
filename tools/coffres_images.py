"""Images 2D des 4 coffres (boutique et Inventaire), rendues depuis leurs modèles 3D.

Les formes viennent de src/shared/ChestModels.luau (même source que la 3D du jeu) :
    lune run tools/export_coffres.luau > coffres.json
    python3 tools/coffres_images.py coffres.json dossier_de_sortie

Rendu « cartoon » : faces à plat, contours sombres, halo de la couleur de rareté.
Deux images par coffre : fermé (Coffre_<id>.png) et grand ouvert
(Coffre_<id>_ouvert.png, montré en fin d'animation d'ouverture).
Images PNG 512 x 512 à fond transparent, à importer dans Roblox (Creator Hub >
Décalques) puis à reporter dans Config.Chests.Types.<Coffre>.Image.
"""

import json
import math
import sys

from PIL import Image, ImageDraw, ImageFilter

SIZE = 512
SS = 2  # suréchantillonnage (anticrénelage)
RARITY = {
    "Petit": (170, 180, 190),
    "Coffre": (70, 150, 255),
    "Tresor": (180, 90, 240),
    "Royal": (255, 170, 30),
}
OPEN = {"Petit": 0, "Coffre": 0, "Tresor": 12, "Royal": 18}  # couvercle entrouvert (degrés)
OPEN_WIDE = 105  # seconde image : coffre grand ouvert (fin de l'animation d'ouverture)


def mat_from_cf(c):
    p = (c[0], c[1], c[2])
    r = ((c[3], c[4], c[5]), (c[6], c[7], c[8]), (c[9], c[10], c[11]))
    return r, p


def mul(a, b):
    ra, pa = a
    rb, pb = b
    r = tuple(tuple(sum(ra[i][k] * rb[k][j] for k in range(3)) for j in range(3)) for i in range(3))
    p = tuple(sum(ra[i][k] * pb[k] for k in range(3)) + pa[i] for i in range(3))
    return r, p


def apply(m, v):
    r, p = m
    return tuple(sum(r[i][k] * v[k] for k in range(3)) + p[i] for i in range(3))


def rot_x(a):
    c, s = math.cos(a), math.sin(a)
    return ((1, 0, 0), (0, c, -s), (0, s, c)), (0, 0, 0)


def mesh(shape, size):
    """Faces (listes de sommets locaux) d'une pièce."""
    sx, sy, sz = size[0] / 2, size[1] / 2, size[2] / 2
    if shape == "Block":
        v = [(x * sx, y * sy, z * sz) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]
        idx = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
        return [[v[i] for i in f] for f in idx]
    if shape == "Cylinder":  # axe X, comme Roblox
        n = 16
        ry, rz = sy, sz
        ring = [(math.cos(2 * math.pi * i / n) * ry, math.sin(2 * math.pi * i / n) * rz) for i in range(n)]
        faces = [[(-sx, a, b) for a, b in ring], [(sx, a, b) for a, b in reversed(ring)]]
        for i in range(n):
            a, b = ring[i], ring[(i + 1) % n]
            faces.append([(-sx, a[0], a[1]), (-sx, b[0], b[1]), (sx, b[0], b[1]), (sx, a[0], a[1])])
        return faces
    # Ball : sphère basse définition
    faces = []
    lat, lon = 6, 10
    for i in range(lat):
        t0, t1 = math.pi * i / lat - math.pi / 2, math.pi * (i + 1) / lat - math.pi / 2
        for j in range(lon):
            p0, p1 = 2 * math.pi * j / lon, 2 * math.pi * (j + 1) / lon

            def pt(t, p):
                return (math.cos(t) * math.cos(p) * sx, math.sin(t) * sy, math.cos(t) * math.sin(p) * sz)

            faces.append([pt(t0, p0), pt(t0, p1), pt(t1, p1), pt(t1, p0)])
    return faces


def normal(face):
    a, b, c = face[0], face[1], face[2]
    u = (b[0] - a[0], b[1] - a[1], b[2] - a[2])
    v = (c[0] - a[0], c[1] - a[1], c[2] - a[2])
    n = (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
    length = math.sqrt(sum(x * x for x in n)) or 1
    return tuple(x / length for x in n)


def look_at(eye, target):
    f = tuple(t - e for t, e in zip(target, eye))
    fl = math.sqrt(sum(x * x for x in f))
    f = tuple(x / fl for x in f)
    up = (0, 1, 0)
    r = (f[1] * up[2] - f[2] * up[1], f[2] * up[0] - f[0] * up[2], f[0] * up[1] - f[1] * up[0])
    rl = math.sqrt(sum(x * x for x in r))
    r = tuple(x / rl for x in r)
    u = (r[1] * f[2] - r[2] * f[1], r[2] * f[0] - r[0] * f[2], r[0] * f[1] - r[1] * f[0])
    return r, u, f


def render(chest_id, model, out_path, open_deg=None):
    W = SIZE * SS
    img = Image.new("RGBA", (W, W), (0, 0, 0, 0))

    # Halo de rareté derrière le coffre (et rayons pour les plus rares)
    color = RARITY[chest_id]
    glow = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    if chest_id in ("Tresor", "Royal"):
        cx, cy = W / 2, W * 0.5
        for i in range(12):
            a = i * math.pi / 6
            w = 0.09
            pts = [
                (cx, cy),
                (cx + math.cos(a - w) * W * 0.62, cy + math.sin(a - w) * W * 0.62),
                (cx + math.cos(a + w) * W * 0.62, cy + math.sin(a + w) * W * 0.62),
            ]
            gd.polygon(pts, fill=color + (70,))
    r0 = W * 0.36
    gd.ellipse((W / 2 - r0, W * 0.5 - r0, W / 2 + r0, W * 0.5 + r0), fill=color + (150,))
    glow = glow.filter(ImageFilter.GaussianBlur(W * 0.05))
    img.alpha_composite(glow)

    eye = (7.4, 6.0, 11.6)
    target = (0, model["height"] * 0.42, 0)
    if open_deg is not None:  # couvercle levé : on recule et on vise plus haut
        target = (0, model["height"] * 0.55, 0)
        eye = tuple(t + (e - t) * 1.18 for e, t in zip(eye, target))
    right, up, fwd = look_at(eye, target)
    fov = math.radians(32)
    scale = (W / 2) / math.tan(fov / 2)
    light = (-0.45, 0.8, 0.55)
    ll = math.sqrt(sum(x * x for x in light))
    light = tuple(x / ll for x in light)

    hinge = mat_from_cf(model["hinge"])
    lid_cf = mul(hinge, rot_x(-math.radians(OPEN[chest_id] if open_deg is None else open_deg)))
    polys = []
    for p in model["pieces"]:
        m = mat_from_cf(p["cf"])
        if p["group"] == "lid":
            m = mul(lid_cf, m)
        base = tuple(int(c * 255) for c in p["color"])
        for face in mesh(p["shape"], p["size"]):
            world = [apply(m, v) for v in face]
            n = normal(world)
            centre = tuple(sum(v[i] for v in world) / len(world) for i in range(3))
            to_eye = tuple(e - c for e, c in zip(eye, centre))
            if sum(a * b for a, b in zip(n, to_eye)) <= 0:
                continue  # face cachée
            pts, depth = [], 0
            for v in world:
                d = tuple(a - b for a, b in zip(v, eye))
                x = sum(a * b for a, b in zip(d, right))
                y = sum(a * b for a, b in zip(d, up))
                z = sum(a * b for a, b in zip(d, fwd))
                depth += z
                pts.append((W / 2 + x / z * scale, W * 0.56 - y / z * scale))
            depth /= len(world)
            if p["material"] == "Neon":
                shade = 1.25
            else:
                lam = max(0.0, sum(a * b for a, b in zip(n, light)))
                shade = 0.55 + 0.55 * lam
                if p["material"] == "Metal":
                    shade += 0.12 * max(0.0, n[1])  # reflets sur le métal
            col = tuple(min(255, int(c * shade)) for c in base)
            outline = tuple(int(c * 0.35) for c in base)
            polys.append((depth, pts, col, outline, p["material"] == "Neon"))

    polys.sort(key=lambda t: -t[0])
    draw = ImageDraw.Draw(img)
    for _, pts, col, outline, _neon in polys:
        draw.polygon(pts, fill=col + (255,), outline=outline + (255,), width=SS * 2)

    # Lueur des gemmes
    gems = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    gdraw = ImageDraw.Draw(gems)
    for _, pts, col, _o, neon in polys:
        if neon:
            gdraw.polygon(pts, fill=col + (200,))
    gems = gems.filter(ImageFilter.GaussianBlur(W * 0.02))
    img.alpha_composite(gems)

    img = img.resize((SIZE, SIZE), Image.LANCZOS)
    img.save(out_path)


def main():
    data = json.load(open(sys.argv[1]))
    out = sys.argv[2]
    for chest_id, model in data.items():
        render(chest_id, model, f"{out}/Coffre_{chest_id}.png")
        render(chest_id, model, f"{out}/Coffre_{chest_id}_ouvert.png", OPEN_WIDE)
        print("écrit", chest_id)


if __name__ == "__main__":
    main()
