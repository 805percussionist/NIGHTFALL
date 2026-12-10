"""Rebuild Nightfall's runtime alpha atlas from CC0 Unity Labs ZIPs."""
import argparse
import io
from pathlib import Path
from zipfile import ZipFile
from PIL import Image, ImageOps

SOURCES = (
    ("WispySmoke03b", 8, 8, "mist"),
    ("WispySmoke01", 8, 8, "mist"),
    ("WispySmoke02", 8, 8, "mist"),
    ("WispySmoke03", 8, 8, "mist"),
    ("Flame03", 16, 4, "rgba"),
    ("Flame02-temperature", 16, 4, "light"),
    ("FireBall03", 8, 8, "fire"),
    ("Cloud01", 8, 8, "mist"),
    ("Cloud02", 8, 8, "mist"),
    ("Cloud03", 8, 8, "mist"),
    ("Cloud04", 8, 8, "mist"),
)
CELL, COLS, FRAMES = 48, 8, 24

p = argparse.ArgumentParser()
p.add_argument("archives", nargs="+", type=Path)
p.add_argument("--output", type=Path, default=Path("assets/effects/unity_labs_flipbooks.webp"))
args = p.parse_args()
atlas = Image.new("RGBA", (CELL * COLS, CELL * (FRAMES // COLS) * len(SOURCES)))
paths = {p.name.removesuffix("-flipbooks.zip"): p for p in args.archives}
for si, (name, cols, rows, mode) in enumerate(SOURCES):
    with ZipFile(paths[name]) as archive:
        tga = next(n for n in archive.namelist() if n.endswith(".tga"))
        src = Image.open(io.BytesIO(archive.read(tga))).convert("RGBA")
    w, h = src.width // cols, src.height // rows
    for i in range(FRAMES):
        j = round(i * (cols * rows - 1) / (FRAMES - 1))
        x, y = j % cols * w, j // cols * h
        cell = src.crop((x, y, x+w, y+h))
        if mode == "mist":
            opacity = cell.getchannel("A").point(lambda n: round(255*(n/255)**0.87))
            cell = Image.new("RGBA", cell.size, (255, 255, 255))
            cell.putalpha(opacity)
        elif mode in ("light", "fire"):
            intensity = ImageOps.grayscale(cell).point(lambda n: min(255, round(n*1.15)))
            if mode == "light":
                cell = Image.new("RGBA", cell.size, (255, 255, 255))
            else:
                # Remove the black premultiplied background without a black fringe.
                data = [(min(255, round(r*255/a)), min(255, round(g*255/a)),
                         min(255, round(b*255/a)), a) if a else (0,0,0,0)
                        for (r,g,b,_), a in zip(cell.getdata(), intensity.getdata())]
                cell.putdata(data)
            cell.putalpha(intensity)
        cell.thumbnail((CELL-4, CELL-4), Image.Resampling.LANCZOS)
        dx = i % COLS * CELL + (CELL-cell.width)//2
        dy = (si * (FRAMES // COLS) + i // COLS) * CELL + (CELL-cell.height)//2
        atlas.paste(cell,(dx,dy))
args.output.parent.mkdir(parents=True,exist_ok=True)
atlas.save(args.output,lossless=True,method=6)
