import cv2,numpy as np,math
from PIL import Image,ImageDraw
im=cv2.imread('bg.png');H,W=im.shape[:2]
# ---- 擦掉會被取代的東西：風車葉片、天空裡靜止的飄絮 ----
m=np.zeros((H,W),np.uint8)
def poly(ox,oy,s,pts): cv2.fillPoly(m,[np.int32([(ox+x/s,oy+y/s) for x,y in pts])],255)
L=(300,740,1.5625);R=(1080,860,2.2727)
for q in [[(130,104),(158,70),(246,160),(250,190),(228,208)],[(332,72),(357,97),(272,212),(246,205)],[(250,200),(360,298),(332,331),(250,248),(236,215)],[(130,303),(162,343),(254,238),(232,200)]]: poly(*L,q)
for q in [[(182,108),(205,94),(285,185),(296,215),(280,240)],[(366,98),(391,118),(322,224),(290,215)],[(296,220),(394,318),(374,346),(290,262)],[(182,335),(212,367),(306,250),(278,225)]]: poly(*R,q)
cv2.circle(m,(454,873),20,255,-1);cv2.circle(m,(1208,965),14,255,-1)
m=cv2.dilate(m,np.ones((5,5),np.uint8))
sm=cv2.resize(im,None,fx=.5,fy=.5,interpolation=cv2.INTER_AREA);mm=cv2.resize(m,(W//2,H//2),interpolation=cv2.INTER_NEAREST)
f=cv2.inpaint(sm,mm,4,cv2.INPAINT_TELEA);f=cv2.resize(f,(W,H),interpolation=cv2.INTER_CUBIC)
a=cv2.GaussianBlur(cv2.dilate(m,np.ones((3,3),np.uint8)),(0,0),2)[...,None]/255.;im=(im*(1-a)+f*a).astype(np.uint8)
m[:]=0
for x,y,r in [(72,72,34),(120,42,15),(192,31,13),(286,45,13),(145,142,18),(303,75,16),(330,108,17),(268,120,14),(266,172,12),(318,72,10),(222,210,12),(108,468,16),(330,25,10),(60,95,14)]: cv2.circle(m,(x*2,y*2),r*2,255,-1)
f=cv2.inpaint(cv2.resize(im,None,fx=.25,fy=.25,interpolation=cv2.INTER_AREA),cv2.resize(m,(W//4,H//4),interpolation=cv2.INTER_NEAREST),5,cv2.INPAINT_TELEA);f=cv2.resize(f,(W,H),interpolation=cv2.INTER_CUBIC)
a=cv2.GaussianBlur(m,(0,0),9)[...,None]/255.;im=(im*(1-a)+f*a).astype(np.uint8);
# 風車塔身：葉片擋住過的地方重新畫好
P=Image.fromarray(im[...,::-1]).convert('RGBA');T=Image.new('RGBA',(W*2,H*2));d=ImageDraw.Draw(T)
def tw(ox,oy,k,roof,wall,win):
    q=lambda p:[((ox+x/k)*2,(oy+y/k)*2) for x,y in p]
    d.polygon(q(wall),fill=(226,211,188,255));a,b,c,e=wall;d.polygon(q([a,((a[0]*2+b[0])/3,a[1]),((e[0]*2+c[0])/3,e[1]),e]),fill=(196,180,162,255));d.line(q([a,e]),fill=(92,70,60,255),width=5);d.line(q([b,c]),fill=(92,70,60,255),width=5)
    d.polygon(q(roof),fill=(158,92,74,255));d.polygon(q([roof[0],roof[1],((roof[0][0]+roof[2][0])/2-6,roof[0][1]+4)]),fill=(134,74,62,255));d.line(q(roof+roof[:1]),fill=(78,44,38,255),width=5,joint='curve');x,y,z=win;d.ellipse(q([(x-z*.6,y-z),(x+z*.6,y+z)])[0]+q([(x-z*.6,y-z),(x+z*.6,y+z)])[1],fill=(118,98,86,255))
tw(300,740,1.25,[(117,181),(158,120),(202,183)],[(129,183),(195,183),(212,272),(121,272)],(190,196,7));tw(1080,860,1.818,[(152,193),(196,139),(240,192)],[(163,194),(233,194),(252,290),(162,290)],(228,232,0))
P.alpha_composite(T.resize((W,H),Image.LANCZOS));im=np.array(P.convert('RGB'))[...,::-1].copy();cv2.imwrite('bg2.png',im)
# ---- 動態遮罩（1344×756 座標） ----
w,h=1344,756
def M(items,blur,cut=()):
    I=Image.new('L',(w,h));d=ImageDraw.Draw(I)
    for v,p in items: (d.ellipse(p,fill=v) if len(p)==4 and not isinstance(p[0],tuple) else d.polygon(p,fill=v))
    a=cv2.GaussianBlur(np.array(I),(0,0),blur)
    if cut:
        C=Image.new('L',(w,h));d=ImageDraw.Draw(C)
        for p in cut: (d.ellipse(p,fill=255) if len(p)==4 and not isinstance(p[0],tuple) else d.polygon(p,fill=255))
        k=cv2.GaussianBlur(np.array(C),(0,0),5).astype(np.float32)/255;a=(a*np.clip(1-k*1.6,0,1)).astype(np.uint8)
    return a
hero=[(425,350),(500,350),(500,425),(515,470),(525,560),(505,600),(515,700),(460,705),(410,695),(415,600),(400,540),(400,430),(425,415)]
fawn=[(228,545),(300,470),(385,470),(395,535),(372,565),(365,690),(230,696),(228,620)];fence=[(0,540),(195,540),(195,605),(125,618),(45,628),(0,612)]
tree=[(596,195),(625,148),(670,105),(690,65),(740,40),(800,10),(880,16),(935,62),(990,95),(1005,130),(1055,168),(1080,200),(1045,245),(960,270),(905,255),(890,190),(765,190),(755,270),(690,255),(618,228)]
sway=M([(150,tree),(235,[(0,640),(230,620),(400,620),(500,650),(700,690),(770,756),(0,756)]),(150,[(1150,756),(1165,650),(1205,575),(1344,565),(1344,756)]),(150,[(765,756),(768,690),(830,645),(895,680),(890,756)]),(70,[(1040,560),(1080,500),(1180,480),(1344,400),(1344,570),(1180,565)]),(110,[(0,480),(60,475),(98,520),(95,590),(0,590)]),(60,[(20,440),(40,385),(100,370),(150,430),(150,470),(20,470)]),(90,[(640,540),(650,490),(700,490),(712,540)])],7,[hero,fawn,fence])
hair=M([(120,(428,342,500,396))],5);sway=np.maximum(sway,hair)
water=M([(255,[(268,447),(392,406),(520,404),(575,432),(690,446),(702,456),(872,456),(872,441),(1050,445),(1006,470),(1186,488),(1062,520),(990,552),(945,585),(885,548),(800,536),(722,545),(690,470),(600,470),(545,505),(505,470),(420,445),(400,470),(340,468)]),(255,[(640,648),(758,604),(872,628),(850,662),(780,682),(730,694),(690,690)])],3,[hero])
sky=M([(255,[(0,0),(1344,0),(1344,222),(1240,215),(1160,240),(1080,245),(1000,262),(760,262),(560,262),(450,250),(360,255),(300,240),(262,190),(240,225),(150,205),(60,235),(0,240)])],10,[tree,(310,70,445,238),(270,140,310,180),(435,155,485,215),(308,185,335,225),(238,195,290,260),[(755,180),(895,180),(915,285),(735,285)]])
mist=M([(90,[(90,300),(180,320),(200,360),(100,370)]),(110,[(1090,300),(1200,320),(1330,310),(1300,390),(1150,400),(1060,350)]),(90,[(900,330),(1000,300),(1060,330),(960,380)])],14)
isle=M([(255,[(312,175),(330,100),(350,75),(410,75),(425,110),(445,165),(400,230),(380,238),(355,225)]),(255,(440,158,482,216)),(255,(272,142,306,178)),(255,(312,190,330,222)),(255,(418,198,440,228))],7)
tail=M([(255,(228,545,256,580))],4);ear=M([(255,(310,503,338,528)),(200,(345,498,366,526))],3)
Z=np.zeros_like(sway);s=lambda a:cv2.resize(a,(672,378),interpolation=cv2.INTER_AREA)
Image.fromarray(np.dstack([s(sway),s(water),s(np.maximum(sky,mist))])).save('m1.png');Image.fromarray(np.dstack([s(isle),s(tail),s(ear)])).save('m2.png')
# ---- 風車葉片 ----
S=4;n=112;o=Image.new('RGBA',(n*2*S,n*2*S));
for k in range(4):
    t=Image.new('RGBA',o.size);d=ImageDraw.Draw(t);c=n*S;q=lambda x0,y0,x1,y1:[c+x0*S,c+y0*S,c+x1*S,c+y1*S]
    d.rectangle(q(1,-100,25,-22),fill=(243,232,205,255),outline=(74,52,42,255),width=2*S)
    for y in range(-90,-24,9): d.line(q(3,y,23,y+1),fill=(188,166,132,255),width=int(1.3*S))
    d.rectangle(q(1,-100,8,-22),fill=(255,248,226,150));d.rectangle(q(-4,-102,3,0),fill=(140,98,68,255),outline=(66,44,34,255),width=int(1.5*S))
    o.alpha_composite(t.rotate(-90*k,resample=Image.BICUBIC))
d=ImageDraw.Draw(o);c=n*S;d.ellipse([c-9*S,c-9*S,c+9*S,c+9*S],fill=(124,84,58,255),outline=(60,40,32,255),width=2*S);o.resize((n*2,n*2),Image.LANCZOS).save('rotor.png')
b=Image.open('bg2.png');v=b.copy().convert('RGBA');r=Image.open('rotor.png');v.alpha_composite(r.rotate(20,resample=Image.BICUBIC),(454-112,873-112));r2=r.resize((146,146),Image.LANCZOS);v.alpha_composite(r2.rotate(40,resample=Image.BICUBIC),(1208-73,965-73))
O=Image.new('RGB',(1600,1200));O.paste(b.crop((300,740,620,1060)).resize((400,400)),(0,0));O.paste(b.crop((1080,860,1300,1080)).resize((400,400)),(400,0));O.paste(v.convert('RGB').crop((300,740,620,1060)).resize((400,400)),(800,0));O.paste(v.convert('RGB').crop((1080,860,1300,1080)).resize((400,400)),(1200,0));O.paste(b.crop((0,0,1100,560)).resize((785,400)),(0,400));
x=np.array(b.resize((672,378)));y=np.array(Image.open('m1.png'));O.paste(Image.fromarray((x*.45+y*.55).astype(np.uint8)).resize((800,450)),(800,400));y=np.array(Image.open('m2.png'));O.paste(Image.fromarray((x*.6+y*.4).astype(np.uint8)).resize((620,349)),(0,820));O.save('/tmp/o.jpg')
