"""Miniature 1 (1920x1080) : les six classes sur le quai de Port-Frites."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit

out = sys.argv[-1] if sys.argv[-1].endswith(".png") else "/tmp/art/thumb_classes_raw.png"
kit.reset()
kit.sky()
kit.sun((-0.55, -0.55, -0.62))
kit.water()
kit.dock((0, -0.25, 6), length=34, width=36)
# Décor du fond
kit.fries_stand((14, 0, 14), rot=-15)
kit.lighthouse((38, 0, 95))
kit.crate((-15, 0, 9), 4, rot=20)
kit.crate((-15.5, 4, 9.5), 3, rot=-10)
kit.barrel((-11, 0, 12))
kit.barrel((19, 0, 4), color=kit.rgb(150, 100, 60), hoop=kit.RED)
for (x, y, z, s) in ((-40, 34, 110, 2.2), (30, 40, 130, 2.6), (60, 26, 90, 1.6), (-8, 44, 150, 2.0)):
    kit.cloud((x, y, z), s)
# Les six classes, équipes mélangées
R, B = (kit.RED, kit.CREAM), (kit.BLUE, kit.MUSTARD)
cast = [
    ("Fouine", "Bouchons", R, (12, 0, 1.5), 40, "run", "grin"),
    ("Pistonneur", "Piston", R, (6.5, 0, 3), 32, "aim", "grin"),
    ("Bagarreur", "Rivets", R, (0.5, 0, -1), 30, "aim", "grin"),
    ("GrosCalibre", "Manivelle", B, (-6.0, 0, 1.5), -32, "aim", "grin"),
    ("DocteurRustine", "Pansements", B, (-13, 0, 3.5), -30, "cheer", "grin"),
    ("Boumboum", "Petards", B, (-12.5, 8.0, 11), -20, "jump", "o"),
]
for cls, wk, (tc, ac), pos, rot, pose, mood in cast:
    root, g = kit.character(cls, tc, ac, pos=pos, rot=(0, 0, rot), pose=pose, mood=mood, head_scale=1.3)
    kit.weapon(wk, g["arms"]["D"], tc)
kit.explosion((-12.5, 6.4, 11.5), 1.0)
kit.explosion((-3.0, 4.2, 4.0), 0.55)
kit.sardine((5, 12.5, 6), rot=(0, 20, -25), s=0.8)
kit.camera((0, 4.6, -24), (0, 7.6, 4), lens=30)
kit.render(out, 1920, 1080, samples=24)
