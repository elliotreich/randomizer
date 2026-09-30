from PIL import Image, ImageDraw
from pathlib import Path
import math

out = Path('/Users/elliot.reich/Projects/Randomizer/Randomizer/Resources/Assets.xcassets/AppIcon.appiconset')
for size, name in [(16,'icon_16.png'),(32,'icon_32.png'),(64,'icon_64.png'),(128,'icon_128.png'),(256,'icon_256.png'),(512,'icon_512.png'),(1024,'icon_1024.png')]:
    im=Image.new('RGBA',(size,size),(0,0,0,0)); d=ImageDraw.Draw(im)
    s=size; pad=max(1,int(s*.06)); r=max(2,int(s*.22))
    # blue-to-purple rounded tile
    for y in range(s):
        t=y/max(1,s-1); c=(int(45+70*t),int(125-55*t),int(235-5*t),255)
        d.line((pad,y,s-pad,y),fill=c,width=1)
    mask=Image.new('L',(s,s),0); md=ImageDraw.Draw(mask); md.rounded_rectangle((pad,pad,s-pad-1,s-pad-1),radius=r,fill=255)
    im.putalpha(mask)
    d=ImageDraw.Draw(im)
    # white die
    q=int(s*.19); box=(q,q,s-q-1,s-q-1); d.rounded_rectangle(box,radius=max(2,int(s*.12)),fill=(250,252,255,245))
    dot=max(1,int(s*.055)); pts=[(.32,.32),(.68,.32),(.32,.68),(.68,.68),(.5,.5)]
    for x,y in pts:
        cx=int(q+(s-2*q)*x); cy=int(q+(s-2*q)*y); d.ellipse((cx-dot,cy-dot,cx+dot,cy+dot),fill=(61,91,190,255))
    # sparkle accent
    cx,cy=int(s*.78),int(s*.22); arm=max(1,int(s*.035)); length=max(2,int(s*.1))
    d.line((cx-length,cy,cx+length,cy),fill=(255,255,255,230),width=arm); d.line((cx,cy-length,cx,cy+length),fill=(255,255,255,230),width=arm)
    im.save(out/name)
