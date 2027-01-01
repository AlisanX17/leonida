"""Writes every app logo from one square PNG: python tool/leonida_icons.py logo.png"""
import base64, io, sys, glob
from pathlib import Path
from PIL import Image, ImageDraw, ImageOps
src = Image.open(sys.argv[1]).convert('RGBA')
sq = lambda n, i=src: ImageOps.pad(i, (n, n), color=(0, 0, 0, 0))
R = 'android/app/src/main/res/'
for f in glob.glob(R + 'mipmap-*/ic_launcher*.webp') + glob.glob('ios/Runner/AppIcon.icon/Assets/art*.png') \
    + glob.glob('macos/Runner/AppIcon.icon/Assets/art*.png') + glob.glob('ohos/**/media/*_icon.png', recursive=True) \
    + ['android/app/src/main/ic_launcher-playstore.png', 'site/icon.png', 'assets/images/icon.png']:
    sq(Image.open(f).width).save(f)
for f in ['assets/images/icon.ico', 'windows/runner/resources/app_icon.ico']:
    sq(256).save(f, sizes=[(s, s) for s in (16, 24, 32, 48, 64, 128, 256)])
b = Image.open(R + 'mipmap-xhdpi/ic_banner.png'); c = Image.new('RGBA', b.size, (12, 12, 13, 255))
c.alpha_composite(sq(b.height), ((b.width - b.height) // 2, 0)); c.save(R + 'mipmap-xhdpi/ic_banner.png')
for f in glob.glob('assets/images/tray/**/status_*', recursive=True):
    n = int(Path(f).stem[-1]); size = 256 if f.endswith('.ico') else Image.open(f).width
    im = sq(size)
    if n == 1:
        g = ImageOps.grayscale(im).convert('RGBA'); g.putalpha(im.getchannel('A')); im = g
    else:
        ImageDraw.Draw(im).ellipse((size * .6, size * .6, size - 1, size - 1),
            fill={2: '#34C759', 3: '#0A84FF', 4: '#FF9F0A'}[n])
    im.save(f, sizes=[(s, s) for s in (16, 24, 32, 48)]) if f.endswith('.ico') else im.save(f)
Path(R + 'drawable-nodpi').mkdir(exist_ok=True)
sq(512).save(R + 'drawable-nodpi/leonida.png')
m = Image.new('RGBA', (512, 512), 'white'); m.putalpha(sq(512).getchannel('A')); m.save(R + 'drawable-nodpi/leonida_mono.png')
ns = 'xmlns:android="http://schemas.android.com/apk/res/android"'
for name, art in [('art', 'leonida'), ('glyph', 'leonida'), ('monochrome', 'leonida_mono')]:
    Path(R + f'drawable/ic_launcher_{name}.xml').write_text(f'<bitmap {ns} android:src="@drawable/{art}" />\n')
Path(R + 'drawable/ic_splash_glyph.xml').write_text(f'<inset {ns} android:drawable="@drawable/leonida" android:inset="20%" />\n')
buf = io.BytesIO(); sq(512).save(buf, 'PNG'); data = base64.b64encode(buf.getvalue()).decode()
for f in glob.glob('assets_source/images/icon/*.svg'):
    Path(f).write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024"><title>Leonida</title><image width="1024" height="1024" href="data:image/png;base64,{data}"/></svg>\n')
