"""《喚名之森》標題字：底字 Kaisei Decol（SIL OFL），部件重新設計。輸出每個字一張圖＋會搖的鈴一張。"""
import sys,math,numpy as np,cv2
from fontTools.ttLib import TTFont
from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from playwright.sync_api import sync_playwright
OUT=sys.argv[1];N=1240;O=120
t=TTFont('kaisei-decol.ttf');gs=t.getGlyphSet();cm=t.getBestCmap()
def path(ch,drop=()):
    r=DecomposingRecordingPen(gs);gs[cm[ord(ch)]].draw(r);cs=[];c=[]
    for op in r.value:
        c.append(op)
        if op[0]=='closePath': cs.append(c);c=[]
    d=''
    for n,c in enumerate(cs):
        if n in drop: continue
        p=SVGPathPen(gs);q=TransformPen(p,(1,0,0,-1,0,880))
        for op,a in c: getattr(q,op)(*a)
        d+=p.getCommands()
    return d
DEFS='''<defs>
<radialGradient id="au" cx=".36" cy=".28" r=".85"><stop offset="0" stop-color="#fffbe0"/><stop offset=".28" stop-color="#ffdf7e"/><stop offset=".62" stop-color="#eaa92f"/><stop offset="1" stop-color="#a7640f"/></radialGradient>
<linearGradient id="bell" x1="0" x2="1"><stop offset="0" stop-color="#b8740f"/><stop offset=".2" stop-color="#f7c548"/><stop offset=".36" stop-color="#fff4bd"/><stop offset=".55" stop-color="#f9c94f"/><stop offset=".82" stop-color="#d38d1c"/><stop offset="1" stop-color="#93560a"/></linearGradient>
<radialGradient id="gl" cx=".38" cy=".3" r=".8"><stop offset="0" stop-color="#ffffff"/><stop offset=".3" stop-color="#d4f6ff"/><stop offset=".7" stop-color="#7cc9e6"/><stop offset="1" stop-color="#2f82ad"/></radialGradient>
<linearGradient id="lf" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#d5f07a"/><stop offset=".55" stop-color="#6fbd45"/><stop offset="1" stop-color="#2d7d3c"/></linearGradient>
<linearGradient id="lf2" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#a8dd68"/><stop offset="1" stop-color="#1f6b3a"/></linearGradient></defs>'''
K='#123f35'
def jingle(x,y,r):   # 小鈴鐺
    return f'''<g transform="translate({x} {y})"><circle r="{r}" fill="url(#au)" stroke="{K}" stroke-width="7"/><path d="M{-r*.97} {-r*.02}Q0 {r*.3} {r*.97} {-r*.02}" fill="none" stroke="#8a4f0a" stroke-width="{r*.13}"/><circle cy="{r*.36}" r="{r*.17}" fill="#5a3006"/><path d="M0 {r*.4}V{r*.9}" stroke="#5a3006" stroke-width="{r*.13}" stroke-linecap="round"/><ellipse cx="{-r*.36}" cy="{-r*.45}" rx="{r*.26}" ry="{r*.15}" transform="rotate(-35 {-r*.36} {-r*.45})" fill="#fff" opacity=".9"/></g>'''
def leaf(x,y,a,L,g='lf',w=.36):
    return f'''<g transform="translate({x} {y}) rotate({a})"><path d="M0 0C{L*.2} {-L*w} {L*.68} {-L*w} {L} 0C{L*.68} {L*w} {L*.2} {L*w} 0 0Z" fill="url(#{g})" stroke="{K}" stroke-width="7" stroke-linejoin="round"/><path d="M{L*.06} 0Q{L*.5} {-L*.05} {L*.88} 0M{L*.32} 0L{L*.46} {-L*.17}M{L*.54} 0L{L*.68} {-L*.14}M{L*.38} 0L{L*.52} {L*.16}M{L*.6} 0L{L*.73} {L*.12}" fill="none" stroke="#eaf9b0" stroke-width="{max(3.5,L*.028)}" stroke-linecap="round" opacity=".85"/></g>'''
def lily(x,y,a,s): # 鈴蘭
    return f'''<g transform="translate({x} {y}) rotate({a}) scale({s})"><path d="M0 -30V-6" stroke="#3e8a3f" stroke-width="7" stroke-linecap="round"/><path d="M-30 34C-34 -2 -18 -14 0 -14S34 -2 30 34Q21 24 15 38Q8 28 0 40Q-8 28 -15 38Q-21 24 -30 34Z" fill="#fff" stroke="{K}" stroke-width="7" stroke-linejoin="round"/><path d="M-17 18C-18 4 -10 -4 -3 -5" fill="none" stroke="#cfe9d8" stroke-width="6" stroke-linecap="round"/><circle cy="42" r="6" fill="#f6c33f"/></g>'''
def star(x,y,r,f='#ffd65a',st='#a7640f',sw=6):
    p=' '.join(f'{x+(r if i%2==0 else r*.46)*math.sin(i*math.pi/5):.1f},{y-(r if i%2==0 else r*.46)*math.cos(i*math.pi/5):.1f}' for i in range(10))
    return f'<polygon points="{p}" fill="{f}" stroke="{st}" stroke-width="{sw}" stroke-linejoin="round"/>'
orb=f'''<g><path d="M188 196c-34 0-34-52 0-52s34 52 0 52" fill="none" stroke="{K}" stroke-width="30"/><path d="M188 196c-34 0-34-52 0-52s34 52 0 52" fill="none" stroke="#f3bd45" stroke-width="16"/>
<rect x="42" y="232" width="292" height="372" rx="146" fill="url(#gl)" stroke="{K}" stroke-width="10"/><rect x="58" y="248" width="260" height="340" rx="130" fill="none" stroke="#e9f9ff" stroke-width="7" opacity=".75"/>
<path d="M132 238Q188 186 244 238L262 268Q188 238 114 268Z" fill="url(#bell)" stroke="{K}" stroke-width="8" stroke-linejoin="round"/>
<path d="M42 424Q188 476 334 424V462Q188 516 42 462Z" fill="url(#bell)" stroke="{K}" stroke-width="7" stroke-linejoin="round"/>{star(188,418,82)}
<path d="M88 330Q100 280 146 268" stroke="#fff" stroke-width="20" stroke-linecap="round" fill="none" opacity=".95"/><circle cx="82" cy="366" r="10" fill="#fff"/><path d="M286 520Q262 556 226 566" stroke="#fff" stroke-width="10" stroke-linecap="round" fill="none" opacity=".7"/></g>'''
BX,BY=579,628
Z=.7
bell=f'''<g transform="translate({BX} {BY}) scale({Z})"><path d="M0 22c-40 0-40-66 0-66s40 66 0 66" fill="none" stroke="{K}" stroke-width="38"/><path d="M0 22c-40 0-40-66 0-66s40 66 0 66" fill="none" stroke="#f3bd45" stroke-width="20"/>
<ellipse cx="0" cy="352" rx="52" ry="46" fill="url(#au)" stroke="{K}" stroke-width="10"/>
<path d="M-62 34C-168 56-176 180-196 248C-204 276-238 288-246 312Q-250 338-220 340Q0 372 220 340Q250 338 246 312C238 288 204 276 196 248C176 180 168 56 62 34Q0 18-62 34Z" fill="url(#bell)" stroke="{K}" stroke-width="11" stroke-linejoin="round"/>
<path d="M-196 250Q0 288 196 250M-160 110Q0 142 160 110" fill="none" stroke="#8f530a" stroke-width="9"/><path d="M-196 262Q0 300 196 262M-158 122Q0 154 158 122" fill="none" stroke="#fff2b4" stroke-width="5" opacity=".9"/>
{star(0,194,52,'#fff6c8','#8f530a',7)}<path d="M-112 92Q-142 150-150 226" stroke="#fffbe2" stroke-width="20" stroke-linecap="round" fill="none" opacity=".85"/></g>'''
CH={
 '喚':dict(d=path('喚',(0,4)),cut='',art=orb+jingle(944,634,52)+jingle(923,912,54)+leaf(505,42,-150,120)+leaf(512,46,-62,96,'lf2'),col=0),
 '名':dict(d=path('名'),cut='',art=leaf(386,46,-158,120,'lf2')+leaf(392,44,-88,100)+lily(800,226,-10,1.75),col=0),
 '之':dict(d=path('之'),cut='330,0 700,0 700,279 330,279',art=leaf(496,292,-112,262,'lf',.34)+leaf(500,290,-30,150,'lf2')+jingle(913,778,60)+lily(192,372,8,1.7)+leaf(610,926,164,120,'lf2')+leaf(616,926,-160,96),col=0),
 '森':dict(d=path('森'),cut='',art=''.join(leaf(490+dx,70+dy,a,L,g) for dx,dy,a,L,g in [(-16,40,-168,176,'lf2'),(16,40,-14,170,'lf2'),(-14,20,-142,180,'lf'),(14,18,-40,176,'lf'),(-6,6,-112,176,'lf2'),(6,6,-68,176,'lf2'),(0,20,-90,150,'lf')])+jingle(800,142,58)+jingle(850,366,48)+jingle(410,524,45)+jingle(897,520,54)+jingle(951,872,46)+leaf(130,166,-160,110)+leaf(130,168,150,86,'lf2')+leaf(50,550,-165,96,'lf2')+lily(70,640,10,1.5)+leaf(284,962,-160,110)+leaf(284,962,-25,90,'lf2')+leaf(664,962,-155,96,'lf2')+leaf(664,962,-22,112),col=1)}
def svg(body): return f'<svg xmlns="http://www.w3.org/2000/svg" width="{N}" height="{N}" viewBox="{-O} {-O} {N} {N}">{DEFS}{body}</svg>'
pw=sync_playwright().start();br=pw.chromium.launch();pg=br.new_page(viewport={'width':N,'height':N})
def shot(body):
    pg.set_content('<style>body{margin:0;background:transparent}svg{display:block}</style>'+svg(body));b=pg.screenshot(omit_background=True)
    return cv2.imdecode(np.frombuffer(b,np.uint8),cv2.IMREAD_UNCHANGED).astype(np.float32)/255   # BGRA
hx=lambda h:np.array([int(h[i:i+2],16)/255 for i in(5,3,1)],np.float32)
def over(dst,rgb,a):   # dst 為預乘
    a=a[...,None] if a.ndim==2 else a;dst[...,:3]=rgb*a+dst[...,:3]*(1-a);dst[...,3:]=a+dst[...,3:]*(1-a)
def grow(m,r): # 往外長 r 像素，邊緣平滑
    d=cv2.distanceTransform((m<.5).astype(np.uint8),cv2.DIST_L2,5);return np.clip(r-d+.5,0,1).astype(np.float32)
PAL=[[(0,'#fffef6'),(.42,'#fff3cc'),(.72,'#ffd98a'),(1,'#f2ac3e')],[(0,'#f4ffd8'),(.4,'#c9ee8d'),(.72,'#7cc75a'),(1,'#2f8f4d')]]
def body(m,art,col,edge=True):
    im=np.zeros((N,N,4),np.float32);sil=np.maximum(m,art[...,3]);
    sh=cv2.GaussianBlur(np.roll(grow(sil,30),14,0),(0,0),13);over(im,hx('#08241f'),sh*.55)
    over(im,hx('#f0c35a'),grow(sil,31));over(im,hx('#8b5a12'),grow(sil,24)*0.9);over(im,hx('#134a3e'),grow(sil,21))
    if m.max()>0:
        y=np.clip((np.arange(N)-O-30)/920,0,1);st=PAL[col];g=np.stack([np.interp(y,[s[0] for s in st],[hx(s[1])[k] for s in st]) for k in range(3)],1)[:,None,:].repeat(N,1).astype(np.float32)
        d=cv2.distanceTransform((m>.5).astype(np.uint8),cv2.DIST_L2,5);h=np.minimum(d,20)/20;h=cv2.GaussianBlur(np.sqrt(np.clip(1-(1-h)**2,0,1)).astype(np.float32),(0,0),2.2)
        gx=cv2.Sobel(h,cv2.CV_32F,1,0,ksize=3);gy=cv2.Sobel(h,cv2.CV_32F,0,1,ksize=3);L=(gx*.55+gy*.85)*2.4
        g=g+np.clip(L,0,1)[...,None]*.5*(1-g);g=g*(1-np.clip(-L,0,1)[...,None]*np.array([.62,.5,.36],np.float32));over(im,np.clip(g,0,1),m)
    a=art[...,3:];over(im,art[...,:3],art[...,3]);return im
def save(n,im,box=None,s=.4):
    a=im[...,3:];o=np.concatenate([np.where(a>0,im[...,:3]/np.maximum(a,1e-4),0),a],2)
    # 先預乘縮小再還原，邊緣才不會髒
    q=im if box is None else im[box[1]:box[3],box[0]:box[2]]
    q=cv2.resize(q,None,fx=s,fy=s,interpolation=cv2.INTER_AREA);a=q[...,3:];o=np.concatenate([np.where(a>0,q[...,:3]/np.maximum(a,1e-4),0),a],2)
    from PIL import Image
    Image.fromarray((np.clip(o,0,1)*255+.5).astype(np.uint8)[...,[2,1,0,3]]).save(f'{OUT}/{n}.webp',quality=92,alpha_quality=95,method=6);print(n,o.shape)
for i,(c,v) in enumerate(CH.items()):
    m=shot(f'<mask id="k"><rect x="-200" y="-200" width="1600" height="1600" fill="#fff"/>'+(f'<polygon points="{v["cut"]}" fill="#000"/>' if v['cut'] else '')+f'</mask><path d="{v["d"]}" fill="#000" mask="url(#k)"/>')[...,3]
    save(f't{i+1}',body(m,shot(v['art']),v['col']))
save('bell',body(np.zeros((N,N),np.float32),shot(bell),0),(O+BX-240,O+BY-90,O+BX+240,O+BY+330))
