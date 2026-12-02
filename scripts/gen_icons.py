from PIL import Image
import os

SRC = r'D:/LAB/实验室/xygo-admin/flt/assets/images'
RES = r'D:/LAB/实验室/xygo-admin/flt/android/app/src/main/res'
WEB = r'D:/LAB/实验室/xygo-admin/web/src/assets/images'

fg = Image.open(os.path.join(SRC, 'ic_launcher_foreground.png')).convert('RGBA')
web_icon = Image.open(os.path.join(SRC, 'ic_web.webp')).convert('RGBA')

# 1) 合成主图标：白底 + 前景，放大到 1024 再缩，减少模糊
BIG = 1024
fg_big = fg.resize((BIG, BIG), Image.LANCZOS)
canvas = Image.new('RGBA', (BIG, BIG), (255, 255, 255, 255))
canvas.alpha_composite(fg_big)

sizes = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}
for d, s in sizes.items():
    d1 = os.path.join(RES, 'mipmap-' + d)
    os.makedirs(d1, exist_ok=True)
    canvas.resize((s, s), Image.LANCZOS).save(os.path.join(d1, 'ic_launcher.png'))
    print('legacy', d, s)

# 2) 自适应图标前景：内容缩到 70% 居中，留安全边距
for d, s in sizes.items():
    inner = int(s * 0.70)
    layer = Image.new('RGBA', (s, s), (0, 0, 0, 0))
    icon = canvas.resize((inner, inner), Image.LANCZOS)
    off = (s - inner) // 2
    layer.alpha_composite(icon, (off, off))
    d2 = os.path.join(RES, 'drawable-' + d)
    os.makedirs(d2, exist_ok=True)
    layer.save(os.path.join(d2, 'ic_launcher_foreground.png'))
    print('adaptive fg', d, s)

# 3) adaptive icon xml + 背景色
anydpi = os.path.join(RES, 'mipmap-anydpi-v26')
os.makedirs(anydpi, exist_ok=True)
xml = '''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
'''
open(os.path.join(anydpi, 'ic_launcher.xml'), 'w', encoding='utf-8').write(xml)
vals = os.path.join(RES, 'values')
os.makedirs(vals, exist_ok=True)
colors = '''<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#FFFFFF</color>
</resources>
'''
open(os.path.join(vals, 'ic_launcher_background.xml'), 'w', encoding='utf-8').write(colors)
print('adaptive xml ok')

# 4) App logo：用玖合一图替换 flt/assets/images/logo.webp
logo = web_icon.resize((512, 512), Image.LANCZOS)
logo.save(os.path.join(SRC, 'logo.webp'), 'WEBP', quality=92)
print('flt logo.webp replaced')

# 5) Web logo
web_logo = web_icon.resize((240, 240), Image.LANCZOS)
web_logo.save(os.path.join(WEB, 'common', 'logo.webp'), 'WEBP', quality=92)
print('web logo.webp replaced')

# 6) favicon：多尺寸 ico
ico = web_icon.resize((256, 256), Image.LANCZOS)
ico.save(os.path.join(WEB, 'favicon.ico'), format='ICO', sizes=[(16,16),(32,32),(48,48),(64,64),(128,128),(256,256)])
ico.save(r'D:/LAB/实验室/xygo-admin/web/public/favicon.ico', format='ICO', sizes=[(16,16),(32,32),(48,48),(64,64),(128,128),(256,256)])
print('favicon replaced')