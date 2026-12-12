"""Miniature 2 : pousser la Bétonnière dans les rues de Port-Frites."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit

out = sys.argv[-1] if sys.argv[-1].endswith(".png") else "/tmp/art/thumb_payload_raw.png"
kit.reset()
kit.sky()
kit.sun((-0.6, -0.4, -0.65))
kit.ground((0, -0.25, 20), (200, 0.5, 120), kit.rgb(205, 195, 175))
kit.ground((0, -0.2, 20), (16, 0.5, 120), kit.rgb(150, 145, 140), name="Route_Bitume")
for z in range(-10, 80, 8):
    kit.box("Ligne_Peinture", (0.5, 0.1, 3.5), (0, 0.06, z), kit.WHITE, outline=False, bevel=0)
kit.house((-17, 0, 22), color=kit.rgb(250, 225, 180), roof=kit.RED, rot=8)
kit.house((-19, 0, 38), color=kit.rgb(190, 220, 240), roof=kit.rgb(90, 80, 120), rot=8)
kit.house((18, 0, 26), color=kit.rgb(240, 200, 200), roof=kit.rgb(80, 140, 90), rot=-8)
kit.lighthouse((-10, 0, 110))
for (x, y, z, s) in ((-30, 34, 110, 2.0), (25, 42, 130, 2.6), (55, 30, 100, 1.5)):
    kit.cloud((x, y, z), s)
kit.mixer_truck((-0.5, 0, 13), rot=68, cab_color=kit.YELLOW)
R, B = (kit.RED, kit.CREAM), (kit.BLUE, kit.MUSTARD)
cast = [
    ("Bagarreur", "Rivets", R, (8.0, 0, 7.0), 45, "aim", "grin", 1.3),
    ("GrosCalibre", "Manivelle", R, (11.5, 0, 13.5), 50, "aim", "grin", 1.25),
    ("DocteurRustine", "Pansements", R, (7.0, 0, 19.5), 20, "cheer", "grin", 1.25),
    ("Fouine", "Bouchons", B, (-10.0, 0, 7.0), -50, "aim", "o", 1.3),
    ("Pistonneur", "Piston", B, (-11.5, 3.2, 17), -40, "aim", "grin", 1.25),
]
for cls, wk, (tc, ac), pos, rot, pose, mood, hs in cast:
    root, g = kit.character(cls, tc, ac, pos=pos, rot=(0, 0, rot), pose=pose, mood=mood, head_scale=hs)
    kit.weapon(wk, g["arms"]["D"], tc)
kit.crate((-11.5, 0, 17), 3.2, rot=10)
kit.barrel((-8, 0, 21))
kit.explosion((-6.5, 5.0, 8.0), 0.6)
kit.traffic_cone((9.5, 0, 1))
kit.camera((4.0, 6.0, -16), (0.5, 4.5, 12), lens=27)
kit.render(out, 1920, 1080, samples=24)
