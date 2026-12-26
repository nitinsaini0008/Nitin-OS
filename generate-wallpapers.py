#!/usr/bin/env python3
"""Generate 12 premium Nitin OS wallpapers with logo (1920x1080)."""
import os, sys, math, random
from PIL import Image, ImageDraw, ImageFont, ImageFilter
out = sys.argv[1] if len(sys.argv) > 1 else "wallpapers"
os.makedirs(out, exist_ok=True)
W,H=1920,1080
FB="/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
FR="/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
themes=[
 ("01-nitin-os-cyan",(3,8,22),(0,220,255),"NITIN OS","by Nitin Saini"),
 ("02-nitin-os-violet",(12,3,30),(170,90,255),"NITIN OS","Cybersecurity - Networking - SOC"),
 ("03-nitin-os-green",(2,16,9),(0,255,150),"NITIN OS","Hack - Learn - Protect"),
 ("04-nitin-os-red",(22,3,8),(255,70,90),"NITIN OS","by Nitin Saini"),
 ("05-nitin-os-gold",(18,12,2),(255,200,60),"NITIN OS","Aspiring Cybersecurity Professional"),
 ("06-nitin-os-blue",(2,7,32),(70,140,255),"NITIN OS","SOC - VAPT - Security Analyst"),
 ("07-nitin-os-teal",(2,20,20),(0,230,210),"NITIN OS","by Nitin Saini"),
 ("08-nitin-os-pink",(24,3,18),(255,90,200),"NITIN OS","Networking - Linux - Security"),
 ("09-nitin-os-orange",(24,10,2),(255,150,40),"NITIN OS","by Nitin Saini"),
 ("10-nitin-os-mono",(9,9,12),(235,240,255),"NITIN OS","Clean - Fast - Secure"),
 ("11-nitin-saini",(5,5,17),(0,220,255),"NITIN SAINI","Nitin OS - Cybersecurity"),
 ("12-nitin-os-matrix",(0,9,4),(0,255,120),"NITIN OS","Terminal - Tools - Labs"),
]
def logo(d,cx,cy,r,accent):
    # hexagon shield with N monogram, premium ring
    pts=[(cx+r*math.cos(math.radians(60*i-90)),cy+r*math.sin(math.radians(60*i-90))) for i in range(6)]
    d.polygon(pts,fill=(8,14,28,235),outline=accent+(255,),width=6)
    pts2=[(cx+(r-18)*math.cos(math.radians(60*i-90)),cy+(r-18)*math.sin(math.radians(60*i-90))) for i in range(6)]
    d.polygon(pts2,outline=accent+(120,),width=2)
    d.text((cx,cy-6),"N",font=ImageFont.truetype(FB,int(r*1.05)),fill=(245,248,255),anchor="mm")
    d.line([cx-r*0.42,cy+r*0.48,cx+r*0.42,cy+r*0.48],fill=accent+(255,),width=5)
for idx,(name,bg,accent,title,sub) in enumerate(themes):
    img=Image.new("RGB",(W,H),bg)
    # vertical gradient + glow
    glow=Image.new("RGB",(W,H),(0,0,0)); gd=ImageDraw.Draw(glow)
    gd.ellipse([W//2-520,H//2-520,W//2+520,H//2+520],fill=tuple(c//3 for c in accent))
    img=Image.blend(img,Image.blend(img,glow.filter(ImageFilter.GaussianBlur(180)),0.8),0.55)
    d=ImageDraw.Draw(img,"RGBA"); random.seed(idx*7+3)
    for r in range(480,300,-8):
        d.ellipse([W//2-r,H//2-60-r,W//2+r,H//2-60+r],outline=accent+(22,),width=2)
    for i in range(110):
        x,y=random.randrange(W),random.randrange(H); s=random.choice([2,3,4])
        d.ellipse([x,y,x+s,y+s],fill=accent+(80,))
    logo(d,W//2,H//2-190,120,accent)
    d.text((W//2,H//2+70),title,font=ImageFont.truetype(FB,138),fill=(245,248,255),anchor="mm")
    d.line([W//2-330,H//2+160,W//2+330,H//2+160],fill=accent+(220,),width=3)
    d.text((W//2,H//2+215),sub,font=ImageFont.truetype(FR,42),fill=accent,anchor="mm")
    d.text((W-44,H-38),"NITIN OS v1.0",font=ImageFont.truetype(FR,27),fill=(200,210,225),anchor="rm")
    img.save(os.path.join(out,name+".png")); print(name+".png")
