"""Pack Blender output into a lossless RGBA atlas at Nightfall's overhead scale."""
import argparse
from pathlib import Path
from PIL import Image, ImageEnhance, ImageFilter, ImageOps
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("poses", type=Path)
parser.add_argument("output", type=Path)
args = parser.parse_args()
atlas = Image.new('RGBA',(13*96,4*96))
for row in range(4):
    for col in range(13):
        image = Image.open(args.poses/f'{row}-{col}.png').convert('RGBA')
        image = image.resize((96,96),Image.Resampling.LANCZOS)
        coverage = image.getchannel('A')
        assert coverage.getbbox() is not None
        shade = ImageEnhance.Contrast(image.convert('RGB')).enhance(1.06)
        shade = ImageEnhance.Color(shade).enhance(1.12 if row<2 else 1.06)
        # Give each silhouette a restrained Nightfall palette; retain baked texture detail.
        stops = [("#28333D","#CFBBA2"),("#3D2530","#E0AFAD"),
                 ("#242D43","#BBC9D7"),("#364027","#D4C68B")]
        tinted = ImageOps.colorize(ImageOps.grayscale(shade),*stops[row])
        shade = Image.blend(shade,tinted,0.64 if row>1 else 0.56)
        shade.putalpha(coverage)
        # A small dark ground-facing edge reads against lantern pools and wet paving.
        edge = Image.new('RGBA',image.size,(16,21,31,0))
        edge.putalpha(coverage.filter(ImageFilter.MaxFilter(3)).point(lambda x: int(x*0.48)))
        edge.alpha_composite(shade)
        if row == 3 and col == 12:
            # The falling antlers extend left. Keep the complete pose inside its cell.
            inset = Image.new('RGBA',(96,96))
            inset.alpha_composite(edge,(4,0))
            edge = inset
        atlas.paste(edge,(col*96,row*96))
args.output.parent.mkdir(parents=True,exist_ok=True)
atlas.save(args.output,'WEBP',lossless=True,method=5,exact=True)
