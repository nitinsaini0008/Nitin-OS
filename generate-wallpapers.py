#!/usr/bin/env python3
"""Generate 12 Nitin OS wallpapers (1920x1080) into the given folder."""
import os, sys, math, random
from PIL import Image, ImageDraw, ImageFont
out = sys.argv[1] if len(sys.argv) > 1 else "wallpapers"
os.makedirs(out, exist_ok=True)
W, H = 1920, 1080
FB = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
FR = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
themes = [
    ("01-nitin-os-cyan",   (4,10,24),  (0,220,255),  "NITIN OS", "by Nitin Saini"),
    ("02-nitin-os-violet", (14,4,32),  (170,90,255), "NITIN OS", "Cybersecurity • Networking • SOC"),
    ("03-nitin-os-green",  (2,18,10),  (0,255,150),  "NITIN OS", "Hack • Learn • Protect"),
    ("04-nitin-os-red",    (24,4,8),   (255,70,90),  "NITIN OS", "by Nitin Saini"),
    ("05-nitin-os-gold",   (20,14,2),  (255,200,60), "NITIN OS", "Aspiring Cybersecurity Professional"),
    ("06-nitin-os-blue",   (2,8,34),   (70,140,255), "NITIN OS", "SOC • VAPT • Security Analyst"),
    ("07-nitin-os-teal",   (2,22,22),  (0,230,210),  "NITIN OS", "by Nitin Saini"),
    ("08-nitin-os-pink",   (26,4,20),  (255,90,200), "NITIN OS", "Networking • Linux • Security"),
    ("09-nitin-os-orange", (26,12,2),  (255,150,40), "NITIN OS", "by Nitin Saini"),
    ("10-nitin-os-mono",   (10,10,12), (235,240,255),"NITIN OS", "Clean • Fast • Secure"),
    ("11-nitin-saini",     (6,6,18),   (0,220,255),  "NITIN SAINI", "Nitin OS • Cybersecurity"),
    ("12-nitin-os-matrix", (0,10,4),   (0,255,120),  "NITIN OS", "Terminal • Tools • Labs"),
]
for idx, (name, bg, accent, title, sub) in enumerate(themes):
    img = Image.new("RGB", (W, H), bg); d = ImageDraw.Draw(img, "RGBA")
    random.seed(idx * 7 + 3)
    for r in range(460, 0, -6):
        d.ellipse([W//2-r, H//2-r, W//2+r, H//2+r], outline=accent+(28,), width=2)
    for i in range(90):
        x, y = random.randrange(W), random.randrange(H); s = random.choice([2,3,4])
        d.ellipse([x, y, x+s, y+s], fill=accent+(90,))
    for i in range(-8, 9):
        d.line([W//2+i*110, H-180, W//2+i*45, H//2+200], fill=accent+(36,), width=1)
    d.line([W//2-340, H//2+105, W//2+340, H//2+105], fill=accent+(200,), width=3)
    d.text((W//2, H//2-40), title, font=ImageFont.truetype(FB, 150), fill=(245,248,255), anchor="mm")
    d.text((W//2, H//2+165), sub, font=ImageFont.truetype(FR, 44), fill=accent, anchor="mm")
    d.text((W-40, H-36), "Nitin OS", font=ImageFont.truetype(FR, 28), fill=(200,210,225), anchor="rm")
    img.save(os.path.join(out, name + ".png"))
    print(name + ".png")
