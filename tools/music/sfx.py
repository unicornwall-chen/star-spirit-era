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
