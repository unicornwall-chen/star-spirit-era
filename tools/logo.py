"""標題 logo：python3 tools/logo.py 鈴鐺圖 輸出.webp"""
import sys
from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
W,H=1060,420;S=2;f=ImageFont.truetype('/usr/share/fonts/opentype/noto/NotoSerifCJK-Bold.ttc',236*S,index=3)
def layer(stroke):
    m=Image.new('L',(W*S,H*S));d=ImageDraw.Draw(m)
    for i,c in enumerate('喚名之森'): d.text(((62+i*234+117)*S,(232+(-10,8,8,-10)[i])*S),c,font=f,fill=255,anchor='mm',stroke_width=stroke*S)
    return m
o=Image.new('RGBA',(W*S,H*S))
sh=layer(20).filter(ImageFilter.GaussianBlur(14*S));o.paste((8,34,32,255),(0,8*S),sh.point(lambda v:int(v*.7)))
o.paste((224,176,74,255),(0,0),layer(19));o.paste((18,82,72,255),(0,0),layer(14))
g=Image.new('RGBA',(1,H*S));
for y in range(H*S):
    t=min(1,max(0,(y/S-120)/220));g.putpixel((0,y),(255,int(252-34*t),int(238-92*t),255))
o.paste(g.resize((W*S,H*S)),(0,0),layer(2))
b=Image.open(sys.argv[1]).convert('RGBA');b=b.crop(b.getbbox());h=int(128*S);b=b.resize((b.width*h//b.height,h),Image.LANCZOS)
gl=Image.new('RGBA',o.size);gl.paste((255,226,140,255),(0,0),Image.new('L',o.size));x=(W*S-b.width)//2;y=2*S
hm=Image.new('L',o.size);hm.paste(b.getchannel('A'),(x,y));hm=hm.filter(ImageFilter.GaussianBlur(12*S));o.alpha_composite(Image.merge('RGBA',[Image.new('L',o.size,v) for v in (255,232,160)]+[hm.point(lambda v:int(v*.75))]))
o.alpha_composite(b,(x,y));o=o.resize((W,H),Image.LANCZOS);o.save(sys.argv[2],quality=92)
