"""Build the word atlas and local font files from OFL fonts installed by npm."""
from pathlib import Path
from fontTools.ttLib import TTFont
from PIL import Image, ImageDraw, ImageFont
import shutil
root = Path(__file__).resolve().parents[1]
work = root / '.work'
assets = root / 'assets'
def font(family, kind, name):
    base = work / 'node_modules/@fontsource' / family
    path = base / f'files/{family}-latin-{kind}.woff2'
    ttf = TTFont(path)
    ttf.flavor = None
    ttf.save(work / f'{name}.ttf')
    if name in ['signature','letter']:
        shutil.copy(path,assets / f'{name}.woff2')
    shutil.copy(base / 'LICENSE',assets / f'{family}-license.txt')
font('cormorant-garamond','500-italic','letter')
font('great-vibes','400-normal','signature')
font('ibm-plex-mono','600-normal','mono')
glyph=ImageFont.truetype(str(work/'mono.ttf'),48)
rows = ['lotus','Minaye','love','cherish','forever','bloom','gold','fly','morpho','light','dream','petal']
atlas=Image.new('L',(32*120,56*len(rows)))
draw=ImageDraw.Draw(atlas)
for j,word in enumerate(rows):
    for i in range(120):
        ch=word[i%len(word)]
        x=i*32+16
        draw.text((x,j*56+43),ch,font=glyph,anchor='ms',fill=255,stroke_width=0)
atlas.save(assets / 'words.png',optimize=True)
