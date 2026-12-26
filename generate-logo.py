#!/usr/bin/env python3
import sys, math
from PIL import Image, ImageDraw, ImageFont
S=512; img=Image.new("RGBA",(S,S),(0,0,0,0)); d=ImageDraw.Draw(img)
cx=cy=S//2; r=210; accent=(0,220,255)
pts=[(cx+r*math.cos(math.radians(60*i-90)),cy+r*math.sin(math.radians(60*i-90))) for i in range(6)]
d.polygon(pts,fill=(8,14,28,255),outline=accent+(255,),width=10)
pts2=[(cx+(r-26)*math.cos(math.radians(60*i-90)),cy+(r-26)*math.sin(math.radians(60*i-90))) for i in range(6)]
d.polygon(pts2,outline=accent+(130,),width=3)
d.text((cx,cy-14),"N",font=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",230),fill=(245,248,255),anchor="mm")
d.line([cx-88,cy+102,cx+88,cy+102],fill=accent+(255,),width=9)
img.save(sys.argv[1])
