from PIL import Image
import os
paths = [
 r"D:\LAB\实验室\xygo-admin\flt\assets\images\logo.webp",
 r"D:\LAB\实验室\xygo-admin\flt\assets\images\ic_web.webp",
 r"D:\LAB\实验室\xygo-admin\flt\assets\images\ic_launcher_background.png",
 r"D:\LAB\实验室\xygo-admin\flt\assets\images\ic_launcher_foreground.png",
 r"D:\LAB\实验室\xygo-admin\web\src\assets\images\ic_web.webp",
 r"D:\LAB\实验室\xygo-admin\web\src\assets\images\common\logo.webp",
 r"D:\LAB\实验室\xygo-admin\web\src\assets\images\favicon.ico",
]
for p in paths:
    try:
        im = Image.open(p)
        print(os.path.basename(p), im.size, im.mode, os.path.getsize(p))
    except Exception as e:
        print(p, "ERR", e)
