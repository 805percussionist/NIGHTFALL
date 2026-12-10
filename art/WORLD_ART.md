# NIGHTFALL environment art

Original Nightfall art, created as vector shapes for this build. No downloaded
buildings, fonts, franchise art, or asset-pack dependencies are embedded in these
five runtime textures. Existing terrain lighting, weather effects and infected
art are retained. Runtime world art is under 100 KB PNG combined.

- `village_facades.png`: 2×2 atlas, 192×144 cells. Tiled house, lime-plaster
  storehouse, slate-roof home, and curtained shop. Four modules in 14 placements.
- `village_rooms.png`: matching cutaways for homes, a crate store, quarters
  with bedding and a furnished shop. The same roof toggle reveals them.
- `compound_rooms.png` and `compound_roof.png`: matching base and removable roof
  masks. The cutaway keeps the furnished tatami room, supplies, workshop,
  carpentry, windows and lanterns.
- `courtyard_props.png`: 4×2 atlas, 96px cells. Planks, pond, vegetable bed,
  pots, barrels, hanging lanterns, cedar and stepping stones.
- `scripts/world_art.gd`: dormant scene dressing only. It creates no collision
  shapes, physics actors or interactables. It adds terraced shoulders, hillside paths and cedar groups around the
  combat lane. It retains the established combat
  geometry, visual perimeter radius, roof control and foreground silhouettes.

Regenerate from the original editable source recipe:

```sh
python3 art/make_world_art.py
for f in assets/world/*.svg; do inkscape "$f" --export-filename="${f%.svg}.png"; done
```

Only the PNG files are loaded in-game; the matching SVGs may be regenerated
when needed.
