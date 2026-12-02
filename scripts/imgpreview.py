from PIL import Image
import os
base = r'D:/LAB/实验室/xygo-admin/flt/assets/images/'
out = r'D:/LAB/实验室/xygo-admin/artifacts/screenshots/'
pairs = [('logo.webp','icon-logo.png'),('ic_web.webp','icon-web.png'),('ic_launcher_foreground.png','icon-fg.png'),('ic_launcher_background.png','icon-bg.png')]
for name, dst in pairs:
    im = Image.open(base + name).convert('RGBA')
    im = im.resize((240,240), Image.NEAREST)
    im.save(out + dst)
    print(dst, 'ok')