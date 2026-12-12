"""Pose les rendus 3D (fond transparent) sur des fonds dessinés et ajoute les titres."""
import math
import sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont

FONTS = "/tmp/fonts"


def sunburst(w, h, center, c1, c2, rays=20, inner=None):
    img = Image.new("RGB", (w, h), c1)
    d = ImageDraw.Draw(img)
    cx, cy = center
    r = math.hypot(w, h)
    for i in range(rays):
        a0 = 2 * math.pi * i / rays
        a1 = a0 + math.pi / rays
        d.polygon([(cx, cy), (cx + r * math.cos(a0), cy + r * math.sin(a0)), (cx + r * math.cos(a1), cy + r * math.sin(a1))], fill=c2)
    if inner:
        glow = Image.new("L", (w, h), 0)
        gd = ImageDraw.Draw(glow)
        rr = min(w, h) * 0.45
        gd.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=255)
        glow = glow.filter(ImageFilter.GaussianBlur(rr * 0.5))
        img = Image.composite(Image.new("RGB", (w, h), inner), img, glow)
    return img


def vignette(img, strength=0.35):
    w, h = img.size
    mask = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(mask)
    d.ellipse([-w * 0.25, -h * 0.25, w * 1.25, h * 1.25], fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(min(w, h) * 0.15))
    dark = Image.new("RGB", (w, h), (10, 20, 50))
    inv = mask.point(lambda v: int((255 - v) * strength))
    return Image.composite(dark, img, inv)


def title(img, text, xy, size, fill=(255, 214, 60), stroke=(30, 20, 30), sw=None, font="LuckiestGuy.ttf",
          anchor="mm", shadow=True, rotate=0):
    f = ImageFont.truetype(f"{FONTS}/{font}", size)
    sw = sw or max(4, size // 9)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    if shadow:
        d.text((xy[0] + sw * 0.6, xy[1] + sw * 0.9), text, font=f, fill=(20, 10, 20, 200), anchor=anchor,
               stroke_width=sw, stroke_fill=(20, 10, 20, 200))
    d.text(xy, text, font=f, fill=fill, anchor=anchor, stroke_width=sw, stroke_fill=stroke)
    if rotate:
        layer = layer.rotate(rotate, center=xy, resample=Image.BICUBIC)
    img.alpha_composite(layer)
    return img


def paste(bg, fg_path, offset=(0, 0), size=None):
    fg = Image.open(fg_path).convert("RGBA")
    if size:
        fg = fg.resize(size, Image.LANCZOS)
    out = bg.convert("RGBA")
    out.alpha_composite(fg, offset)
    return out


if __name__ == "__main__":
    job = sys.argv[1]
    if job == "icon":
        bg = sunburst(1024, 1024, (700, 330), (70, 160, 235), (100, 185, 250), rays=18, inner=(150, 215, 255))
        bg = vignette(bg, 0.45)
        out = paste(bg, "/tmp/art/icon_raw.png")
        out = out.resize((512, 512), Image.LANCZOS)
        out.convert("RGB").save(sys.argv[2])
    if job == "thumbs":
        # Une version par langue : Roblox affiche les miniatures traduites selon la langue du joueur.
        src, dst = sys.argv[2], sys.argv[3]
        texts = {
            "classes": {"fr": "6 CLASSES LOUFOQUES !", "en": "6 WACKY CLASSES!"},
            "payload": {"fr": "POUSSE LA BÉTONNIÈRE !", "en": "PUSH THE CEMENT MIXER!"},
            "capture": {"fr": "PRENDS LE CHANTIER !", "en": "CAPTURE THE BUILDING SITE!"},
        }
        for name, langs in texts.items():
            for lang, text in langs.items():
                img = Image.open(f"{src}/thumb_{name}_raw.png").convert("RGBA")
                if name == "classes":
                    title(img, "LES PÉTARADEURS", (960, 150), 170)
                    title(img, text, (960, 285), 72, fill=(255, 255, 255))
                elif name == "payload":
                    title(img, text, (960, 930), 120, rotate=2)
                    title(img, "LES PÉTARADEURS", (250, 60), 54, fill=(255, 255, 255))
                else:
                    title(img, text, (960, 110), 112, rotate=-2)
                    title(img, "LES PÉTARADEURS", (1670, 1030), 54, fill=(255, 255, 255))
                img.convert("RGB").save(f"{dst}/miniature_{name}_{lang}.png")
