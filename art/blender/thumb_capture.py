"""Miniature 3 : Prise de chantier, une équipe tient la zone, l'autre charge."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit

out = sys.argv[-1] if sys.argv[-1].endswith(".png") else "/tmp/art/thumb_capture_raw.png"
kit.reset()
kit.sky(top=kit.rgb(80, 150, 230), bottom=kit.rgb(255, 225, 180))
kit.sun((0.55, -0.45, -0.6))
kit.ground((0, -0.25, 20), (220, 0.5, 140), kit.rgb(210, 180, 130), name="Sol_Terre")
kit.capture_zone((0, 0, 12), radius=8, color=kit.RED)
kit.crane((-30, 0, 60), h=26)
kit.scaffold((16, 0, 30), w=10, h=13, d=3)
kit.box("Mur_Brique", (12, 6, 1.2), (15, 3, 33), kit.rgb(200, 95, 65), bevel=0.1)
kit.bricks((-10, 0, 20))
kit.bricks((-12.5, 0, 22), n=2)
kit.barrel((9, 0, 6), color=kit.rgb(80, 120, 170), hoop=kit.YELLOW)
kit.crate((-13, 0, 8), 3.6, rot=25)
for x, z in ((-7, 3), (7.5, 1), (-4, -1)):
    kit.traffic_cone((x, 0, z))
for (x, y, z, s) in ((-35, 30, 110, 2.0), (30, 38, 120, 2.4), (60, 24, 90, 1.5), (5, 46, 150, 1.8)):
    kit.cloud((x, y, z), s)
R, B = (kit.RED, kit.CREAM), (kit.BLUE, kit.MUSTARD)
cast = [
    ("GrosCalibre", "Manivelle", R, (-2.5, 0, 14), -15, "aim", "grin", 1.25),
    ("DocteurRustine", "Pansements", R, (4.0, 0, 16.5), 15, "cheer", "grin", 1.25),
    ("Pistonneur", "Piston", R, (14.5, 6.85, 29.5), 25, "aim", "grin", 1.2),
    ("Boumboum", "Petards", B, (-11.5, 7.0, 9), -55, "jump", "o", 1.3),
    ("Fouine", "Bouchons", B, (9.5, 0, 5), 70, "run", "grin", 1.3),
    ("Bagarreur", "Rivets", B, (-7.5, 0, 3.5), -70, "aim", "grin", 1.3),
]
for cls, wk, (tc, ac), pos, rot, pose, mood, hs in cast:
    root, g = kit.character(cls, tc, ac, pos=pos, rot=(0, 0, rot), pose=pose, mood=mood, head_scale=hs)
    kit.weapon(wk, g["arms"]["D"], tc)
kit.explosion((-11.5, 5.2, 9.6), 0.8)
kit.explosion((1.5, 4.2, 10.5), 0.5)
kit.camera((1.5, 5.5, -13), (-0.5, 6.5, 14), lens=28)
kit.render(out, 1920, 1080, samples=24)
