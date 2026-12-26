import numpy as np,os,wave
R=44100;os.makedirs('sfx',exist_ok=True)
def env(n,a=.004,d=6): t=np.arange(n)/R;return np.minimum(1,t/a)*np.exp(-d*t)
def T(f,d,k=6,h=(1,.35,.12),a=.004): n=int(R*d);t=np.arange(n)/R;return sum(v*np.sin(2*np.pi*f*(i+1)*t) for i,v in enumerate(h))*env(n,a,k)
def sw(f0,f1,d,k=5,h=(1,.4,.2)): n=int(R*d);f=f0*(f1/f0)**(np.arange(n)/n);p=2*np.pi*np.cumsum(f)/R;return sum(v*np.sin(p*(i+1)) for i,v in enumerate(h))*env(n,.004,k)
def nz(d,lo,hi,k=9,s=1): n=int(R*d);x=np.random.default_rng(s).normal(size=n);F=np.fft.rfft(x);q=np.fft.rfftfreq(n,1/R);F*=np.exp(-((np.log(q+1)-np.log((lo*hi)**.5))/(np.log(hi/lo)/2))**2);x=np.fft.irfft(F,n);return x/abs(x).max()*env(n,.002,k)
def mix(*P):
    L=max(int(R*t)+len(x) for t,x,_ in P);o=np.zeros(L)
    for t,x,v in P: i=int(R*t);o[i:i+len(x)]+=x*v
    return o
m=lambda n:440*2**((n-69)/12)
bell=lambda n,d=.9,k=5:T(m(n),d,k,(1,.0,.25,0,.12))+T(m(n)*2.76,d,k*1.8,(.22,))
def sv(n,x,g=.8):
    x=x/np.abs(x).max()*g;f=int(R*.01);x[-f:]*=np.linspace(1,0,f)
    # 小空間感
    y=np.concatenate([x,np.zeros(int(R*.18))])
    for d,v in((.031,.16),(.047,.11),(.071,.07)): k=int(R*d);y[k:k+len(x)]+=x*v
    y=y/np.abs(y).max()*g
    w=wave.open(f'sfx/{n}.wav','wb');w.setnchannels(1);w.setsampwidth(2);w.setframerate(R);w.writeframes((y*32767).astype('<i2').tobytes());w.close()
sv('tap',mix((0,bell(84,.16,26),1),(0,nz(.02,2000,6000,90),.25)),.35)
sv('ok',mix((0,bell(79,.3,14),1),(.07,bell(84,.45,10),1)),.5)
sv('hit',mix((0,nz(.2,250,2200,22),1),(0,sw(210,60,.18,16),1)),.8)
sv('sup',mix((0,nz(.35,300,5000,12),1),(0,sw(320,45,.34,9),1),(.05,nz(.2,900,6000,18,2),.6)),.95)
sv('weak',mix((0,nz(.1,300,1200,34),1),(0,sw(260,150,.09,28),.6)),.5)
sv('heal',mix(*[(i*.09,bell(n,.8,5),.8) for i,n in enumerate((72,76,79,84,88))]),.55)
sv('up',mix(*[(i*.075,bell(n,.7,6),.8) for i,n in enumerate((67,72,76,79,84,88))]),.7)
sv('buff',mix((0,sw(260,1040,.42,4,(1,.2)),1),(.1,bell(88,.5,8),.35)),.5)
sv('down',mix((0,sw(760,190,.45,4,(1,.3)),1)),.5)
sv('thr',mix((0,nz(.32,600,3800,7),.8),(0,sw(420,1300,.28,7,(1,.1)),.5)),.55)
sv('shk',mix((0,nz(.05,300,1500,50),.8),(0,T(m(60),.16,24),.8),(.11,T(m(55),.18,22),.8),(.11,bell(84,.2,18),.25)),.6)
sv('faint',mix((0,sw(430,55,.7,4,(1,.5,.3)),1),(.05,nz(.5,150,700,7),.3)),.65)
sv('find',mix(*[(i*.065,bell(n,.5,8),.8) for i,n in enumerate((88,91,95,100))]),.5)
sv('run',mix(*[(i*.09,nz(.07,350,1600,40,i),.8) for i in range(4)]),.5)
sv('coin',mix((0,bell(95,.25,12),1),(.06,bell(100,.6,7),1)),.45)
sv('step',nz(.06,250,1100,55),.25)
t=np.arange(int(R*5.2))/R;b=sum(a*np.sin(2*np.pi*174.6*k*t+k)*np.exp(-t*d) for k,a,d in((.5,.5,.55),(1,1,.7),(1.19,.55,1),(1.5,.4,1.3),(2,.5,1.5),(2.74,.3,2.3),(3.76,.2,3.4),(5.1,.12,5)))*np.minimum(1,t/.003);sv('bell',b,.85)
# 叫聲：四種底音，播放時再依星靈大小變調
def cry(seq,fm,ns): 
    P=[]
    for t0,f0,f1,d in seq:
        n=int(R*d);f=f0*(f1/f0)**(np.arange(n)/n)*(1+fm*np.sin(2*np.pi*28*np.arange(n)/R));p=2*np.pi*np.cumsum(f)/R;e=np.sin(np.pi*np.minimum(1,np.arange(n)/n))**.6
        x=(np.sin(p)+.5*np.sin(2*p)+.28*np.sin(3*p)+.14*np.sin(4*p))*e;P.append((t0,x,1))
        if ns: P.append((t0,nz(d,800,4000,6)*ns,1))
    return mix(*P)
sv('cry0',cry([(0,620,980,.13),(.15,980,760,.2)],.02,0),.6);sv('cry1',cry([(0,900,1300,.07),(.09,1250,1500,.07),(.19,1400,1000,.16)],.03,0),.55);sv('cry2',cry([(0,380,520,.18),(.17,500,330,.32)],.05,.12),.7);sv('cry3',cry([(0,700,560,.1),(.12,760,1150,.26)],.06,.04),.6)
print(len(os.listdir('sfx')))
# 十二屬性的招式聲音
def shp(x,a=.01,r=.05): n=len(x);e=np.ones(n);A=int(R*a);r=int(R*r);e[:A]=np.linspace(0,1,A);e[-r:]=np.linspace(1,0,r);return x*e
sv('t0',mix((0,nz(.55,120,900,5,3),1),(.02,nz(.4,900,4000,8,4),.35),(0,sw(140,60,.4,6),.5)),.75)
sv('t1',mix((0,nz(.45,500,3000,7,5),.7),*[(.04+i*.05,sw(500+i*130,1100+i*150,.12,14,(1,)),.35) for i in range(6)]),.6)
sv('t2',mix(*[(i*.045,nz(.12,2200,8000,28,i+9),.7) for i in range(6)],(.1,sw(700,1300,.2,9,(1,.1)),.25)),.55)
z_=np.sign(np.sin(2*np.pi*90*np.arange(int(R*.4))/R))*np.random.default_rng(1).choice([0,1],int(R*.4)//200+1).repeat(200)[:int(R*.4)]
sv('t3',mix((0,z_*env(len(z_),.002,7),.5),(0,nz(.35,1500,9000,9,7),.8)),.6)
sv('t4',mix((0,shp(nz(.6,400,2400,2,8),.2,.25),1),(.1,sw(500,1500,.4,4,(1,.05)),.15)),.6)
sv('t5',mix((0,nz(.6,60,420,5,9),1.2),(0,sw(110,40,.5,6),1),*[(.08+i*.07,nz(.09,300,1400,38,i+20),.5) for i in range(4)]),.85)
sv('t6',mix(*[(i*.05,bell(n,.7,8),.7) for i,n in enumerate((96,91,99,94,103))],(0,nz(.2,4000,12000,18,6),.35)),.5)
sv('t7',mix(*[(i*.03,bell(n,1.0,4),.6) for i,n in enumerate((72,79,84,88,91))],(0,sw(600,1800,.4,4,(1,.1)),.25)),.6)
sv('t8',mix((0,sw(180,48,.8,3,(1,.6,.4,.2)),1),(0,shp(nz(.7,100,600,3,11),.15,.2),.5)),.75)
sv('t9',mix(*[(0,T(f,.7,k_,(1,)),v) for f,k_,v in((820,6,.6),(1370,8,.5),(2210,10,.4),(3480,14,.3))],(0,nz(.05,2000,9000,60,12),.8)),.55)
sv('t10',mix(*[(i*.04,bell(n,.6,9),.6) for i,n in enumerate((100,103,107,98,105,110))]),.5)
sv('t11',mix((0,bell(76,1.3,3),.8),(.12,bell(83,1.2,3),.6),(.24,bell(88,1.2,3),.5)),.55)
