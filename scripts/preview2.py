from PIL import Image
out = r'D:/LAB/实验室/xygo-admin/artifacts/screenshots/'
res = r'D:/LAB/实验室/xygo-admin/flt/android/app/src/main/res'
pairs = [
  (res + '/mipmap-xxxhdpi/ic_launcher.png', 'preview-app-icon.png'),
  (res + '/drawable-xxxhdpi/ic_launcher_foreground.png', 'preview-adaptive.png'),
  (r'D:/LAB/实验室/xygo-admin/flt/assets/images/logo.webp', 'preview-flt-logo.png'),
  (r'D:/LAB/实验室/xygo-admin/web/src/assets/images/common/logo.webp', 'preview-web-logo.png'),
]
for src, dst in pairs:
    im = Image.open(src).convert('RGBA')
    im = im.resize((200,200), Image.LANCZOS)
    im.save(out + dst)
    print(dst)