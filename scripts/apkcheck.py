import zipfile
from PIL import Image
import io
apk = r'D:/LAB/实验室/xygo-admin/flt/build/app/outputs/flutter-apk/app-debug.apk'
z = zipfile.ZipFile(apk)
names = [n for n in z.namelist() if 'ic_launcher' in n]
for n in names[:14]:
    print(n)
target = [n for n in names if 'mipmap-xxxhdpi' in n and n.endswith('.png')]
print('target:', target)
if target:
    data = z.read(target[0])
    im = Image.open(io.BytesIO(data)).convert('RGBA')
    im.resize((192,192), Image.LANCZOS).save(r'D:/LAB/实验室/xygo-admin/artifacts/screenshots/apk-icon.png')
    print('icon size:', im.size)