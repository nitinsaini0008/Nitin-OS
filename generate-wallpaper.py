from PIL import Image, ImageDraw, ImageFont
import sys
W,H=1920,1080
img=Image.new('RGB',(W,H),(10,12,20))
d=ImageDraw.Draw(img,'RGBA')
for r in range(420,0,-4):
    d.ellipse([W//2-r,H//2-r,W//2+r,H//2+r],outline=(60,90,140,40),width=2)
for i in range(-8,9):
    d.line([W//2+i*90,H//2-420,W//2+i*40,H//2+420],fill=(50,80,120,35),width=1)
    d.line([W//2-420,H//2+i*55,W//2+420,H//2+i*55],fill=(50,80,120,35),width=1)
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',150)
small=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',44)
d.text((W//2,H//2-90),'NITIN OS',font=font,fill=(240,245,255),anchor='mm')
d.text((W//2,H//2+40),'by Nitin Saini',font=small,fill=(140,180,230),anchor='mm')
img.save(sys.argv[1])
