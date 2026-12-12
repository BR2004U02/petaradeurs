"""Icône 512x512 : le Bagarreur qui vise, pétard qui explose derrière (fond posé ensuite par compose.py)."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit

out = sys.argv[-1] if sys.argv[-1].endswith(".png") else "/tmp/art/icon_raw.png"
kit.reset()
kit.sky()
kit.sun((-0.6, -0.5, -0.65))
root, g = kit.character("Bagarreur", kit.RED, kit.CREAM, pos=(0, 0, 0), rot=(0, 0, 30), pose="aim", mood="grin", head_scale=1.35)
kit.weapon("Rivets", g["arms"]["D"], kit.RED)
kit.explosion((-3.0, 7.6, 5), 0.85)
kit.camera((-0.4, 5.0, -9.5), (-0.6, 5.0, 0), lens=44)
import bpy
bpy.context.scene.render.film_transparent = True
kit.render(out, 1024, 1024, samples=24)
