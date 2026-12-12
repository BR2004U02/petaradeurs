# Art des Pétaradeurs

- `blender/kit.py` : kit de rendu cartoon (Blender 5, module `bpy`). Personnages des six classes,
  armes, décor de Port-Frites, Bétonnière, chantier. Chaque objet est nommé `Objet_Matériau`
  (ex. `Caisse_Bois`, `Caisse_Metal`) : une texture par matériau, même convention que dans le jeu.
- `blender/icon.py`, `thumb_classes.py`, `thumb_payload.py`, `thumb_capture.py` : les scènes.
- `blender/compose.py` : fonds, titres et versions FR/EN (police Luckiest Guy, licence OFL).
- `marketing/` : icône 512x512 et miniatures 1920x1080 prêtes à envoyer sur Roblox.

Refaire les images (environ 30 s par scène, sans GPU) :

```sh
python3 -m venv /tmp/bvenv && /tmp/bvenv/bin/pip install bpy==5.3.1
# libEGL nécessaire sans écran : apt-get install libegl1 libgl1-mesa-dri
# polices : Luckiest Guy dans /tmp/fonts (Google Fonts)
/tmp/bvenv/bin/python art/blender/icon.py /tmp/art/icon_raw.png
/tmp/bvenv/bin/python art/blender/thumb_classes.py /tmp/art/thumb_classes_raw.png
/tmp/bvenv/bin/python art/blender/thumb_payload.py /tmp/art/thumb_payload_raw.png
/tmp/bvenv/bin/python art/blender/thumb_capture.py /tmp/art/thumb_capture_raw.png
python3 art/blender/compose.py icon art/marketing/icone_512.png
python3 art/blender/compose.py thumbs /tmp/art art/marketing
```
