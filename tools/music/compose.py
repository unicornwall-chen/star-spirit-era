"""《星靈紀元》配樂。主題旋律是小笛的歌，其他曲子都引用它。"""
import mido,subprocess,os,sys
SF='/usr/share/sounds/sf2/FluidR3_GM.sf2';TPB=480
N={'c':0,'d':2,'e':4,'f':5,'g':7,'a':9,'b':11}
def pit(s):  # c4 f#5 bb3
    i=1;v=N[s[0]]
    while i<len(s) and s[i] in '#b': v+=1 if s[i]=='#' else -1;i+=1
    return v+12*(int(s[i:])+1)
def ch(name,o=3):  # 和弦名 -> 音
    r=name[0].lower();i=1;v=N[r]
    if len(name)>1 and name[1] in '#b': v+=1 if name[1]=='#' else -1;i=2
    q=name[i:];t={'':(0,4,7),'m':(0,3,7),'7':(0,4,7,10),'M7':(0,4,7,11),'m7':(0,3,7,10),'sus':(0,5,7),'sus2':(0,2,7),'dim':(0,3,6),'add9':(0,4,7,14),'madd9':(0,3,7,14)}[q]
    return [v+x+12*(o+1) for x in t],v
class Song:
    def __init__(s,bpm,beats): s.bpm=bpm;s.beats=beats;s.ev=[];s.prog={};s.len=0
    def inst(s,c,p,vol=90,pan=64,rev=60,cho=0): s.prog[c]=(p,vol,pan,rev,cho)
    def n(s,c,p,t,d,v=80):
        import random
        v=max(1,min(127,int(v+random.uniform(-5,5))));t0=max(0,t+random.uniform(-.012,.012));s.ev.append((t0,1,c,p,v));s.ev.append((t0+d,0,c,p,0));s.len=max(s.len,t+d)
    def mel(s,c,txt,t=0,v=88,tr=0,leg=.96):
        for w in txt.split():
            a,_,d=w.partition(':');d=float(d or 1)
            if a!='-':
                for q in a.split('+'): s.n(c,pit(q)+tr,t,d*leg,v)
            t+=d
        return t
    def pad(s,c,cs,t=0,bar=4,v=55,o=3,inv=True):
        last=None
        for x in cs:
            ps,_=ch(x,o)
            if inv and last:
                m=sum(last)/len(last);ps=[min((p+k*12 for k in(-1,0,1)),key=lambda q:abs(q-m)) for p in ps]
            for p in ps: s.n(c,p,t,bar*.99,v)
            last=ps;t+=bar
    def arp(s,c,cs,pat,t=0,bar=4,v=60,o=3,step=.5,dur=1.2):
        for x in cs:
            ps,_=ch(x,o);full=[p+12*k for k in range(3) for p in ps[:3]]
            for i,k in enumerate(pat):
                if k is not None: s.n(c,full[k],t+i*step,dur*step,v+(6 if i==0 else 0))
            t+=bar
    def bass(s,c,cs,pat,t=0,bar=4,v=78,o=2):
        for x in cs:
            _,r=ch(x,o);r=r+12*(o+1)
            for (b,iv,d) in pat: s.n(c,r+iv,t+b,d*.95,v)
            t+=bar
    def drum(s,bars,pat,t=0,bar=4):
        for b in range(bars):
            for (k,x,v) in pat: s.n(9,k,t+b*bar+x,.2,v)
    def save(s,name,q=2,gain=.55,loop=True):
        m=mido.MidiFile(ticks_per_beat=TPB);tr=mido.MidiTrack();m.tracks.append(tr);tr.append(mido.MetaMessage('set_tempo',tempo=mido.bpm2tempo(s.bpm)))
        for c,(p,vol,pan,rev,cho) in s.prog.items():
            if c!=9: tr.append(mido.Message('program_change',channel=c,program=p))
            for cc,v in((7,vol),(10,pan),(91,rev),(93,cho)): tr.append(mido.Message('control_change',channel=c,control=cc,value=v))
        L=s.beats if loop else s.len+4
        ev=list(s.ev)
        if loop: ev+= [(t+L,on,c,p,v) for t,on,c,p,v in s.ev]   # 演奏兩輪，取第二輪，尾音才會接得起來
        now=0
        for t,on,c,p,v in sorted(ev,key=lambda e:(e[0],e[1])):
            k=int(t*TPB);tr.append(mido.Message('note_on' if on else 'note_off',channel=c,note=min(127,max(0,p)),velocity=v,time=max(0,k-now)));now=max(now,k)
        tr.append(mido.MetaMessage('end_of_track',time=TPB*8));m.save(name+'.mid')
        subprocess.run(['fluidsynth','-ni','-g',str(gain),'-r','44100','-o','synth.reverb.room-size=0.72','-o','synth.reverb.level=0.55','-F',name+'.wav',SF,name+'.mid'],check=True,capture_output=True)
        sec=60/s.bpm*L;cut=['-ss',f'{sec:.4f}','-t',f'{sec:.4f}'] if loop else ['-af',f'afade=t=out:st={max(0.1,60/s.bpm*s.len+.6):.2f}:d=1.6','-t',f'{60/s.bpm*s.len+2.2:.2f}']
        subprocess.run(['ffmpeg','-y','-loglevel','error','-i',name+'.wav']+cut+['-c:a','pcm_s16le',name+'_c.wav'],check=True)
        r=subprocess.run(['ffmpeg','-i',name+'_c.wav','-af','volumedetect,ebur128','-f','null','-'],capture_output=True,text=True).stderr
        I=float(r.split('I:')[-1].split('LUFS')[0]);tp=float(r.split('max_volume:')[1].split('dB')[0]);g=min((-19 if loop else -17)-I,-1.2-tp)
        subprocess.run(['ffmpeg','-y','-loglevel','error','-i',name+'_c.wav','-af',f'volume={g:.2f}dB','-c:a','libvorbis','-q:a',str(q),'-ar','44100','out/'+name+'.ogg'],check=True)
        for e in('.wav','_c.wav','.mid'): os.remove(name+e)
        print(name,f'{sec if loop else 60/s.bpm*s.len+2.2:.1f}s',f'I={I:.1f} g={g:.1f}',os.path.getsize('out/'+name+'.ogg')//1024,'KB',flush=True)
os.makedirs('out',exist_ok=True)
# 音色：0 鋼琴 8 鋼片琴 10 音樂盒 11 顫音琴 12 馬林巴 13 木琴 14 管鐘 24 尼龍吉他 25 鋼弦吉他 32 低音提琴 40 小提琴 42 大提琴 45 撥弦 46 豎琴 47 定音鼓 48 弦樂 49 慢弦 52 合唱 60 法國號 61 銅管 68 雙簧管 71 豎笛 73 長笛 74 直笛 75 排笛 79 陶笛 88 新世紀 89 暖墊 107 古箏 108 卡林巴
# ===== 小笛的歌（主題）=====
A1='e5:1.5 g5:.5 a5:2 g5 e5 d5:2 c5:1.5 d5:.5 e5:2 d5:3 -'
A2='e5:1.5 g5:.5 a5:2 c6 a5 g5:2 e5:1.5 d5:.5 c5:2 c5:3 -'
B1='a5:1.5 g5:.5 e5:2 g5 e5 d5:2 e5 d5 c5:2 a4:3 -'
B2='c5:1.5 d5:.5 e5:2 g5 a5 g5:2 e5 d5 c5 d5 c5:3 -'
want=set(sys.argv[1:]);go=lambda n:not want or n in want
if go('flute'):
    s=Song(72,32);s.inst(0,74,104,64,95);s.inst(1,46,58,50,90)
    s.mel(0,A1,0,84);s.mel(0,A2,16,84);s.arp(1,['C','Am','F','G','C','Am','F','C'],[0,2,3,4,5,4,3,2],0,v=44);s.save('flute')
if go('title'):
    s=Song(84,96);s.inst(0,73,92,72,90);s.inst(1,46,74,44,80);s.inst(2,48,72,70,85);s.inst(3,42,80,80,70);s.inst(4,60,64,40,85);s.inst(5,8,56,30,90);s.inst(6,40,74,54,85)
    c1=['C','Am7','F','G','C','Am7','F','C'];c2=['F','C','Dm7','Am','F','C','Gsus','C'];c3=['C','Em','F','G','Am','F','Gsus','C']
    s.mel(0,A1,0,82);s.mel(0,A2,16,84);s.mel(6,B1,32,76);s.mel(6,B2,48,80);s.mel(0,A1,64,90);s.mel(6,A1,64,74,-12);s.mel(0,A2,80,92);s.mel(6,A2,80,78,-12)
    s.mel(4,'c4:4 e4:4 f4:4 g4:4 a4:4 a4:4 b4:4 c5:4',64,64)
    s.arp(1,c1+c2+c3,[0,2,3,4,5,4,3,2],0,v=52);s.pad(2,c1,0,v=38);s.pad(2,c2,32,v=48);s.pad(2,c3,64,v=56,o=4)
    s.bass(3,c1+c2,[(0,0,4)],0,v=58);s.bass(3,c3,[(0,0,2),(2,7,2)],64,v=66)
    for i in range(8): s.n(5,[84,88,91,96][i%4],67+i*4,1.5,42)
    s.save('title')
if go('village'):
    s=Song(104,96);s.inst(0,71,86,74,62);s.inst(1,24,82,46,50);s.inst(2,32,84,64,40);s.inst(3,73,80,84,70);s.inst(4,45,62,40,60);s.inst(5,8,46,96,80);s.inst(9,0,54,64,40);s.inst(6,48,44,64,80)
    a='g4 c5 e5:1.5 d5:.5 c5 e5 g5:2 a5 g5 e5 c5 d5:3 - g4 c5 e5:1.5 d5:.5 c5 e5 a5:2 g5 e5 d5 e5 c5:3 -'
    b='a5 g5 f5 e5 f5:2 d5:2 g5 f5 e5 d5 e5:2 c5:2 f5 e5 d5 c5 d5 e5 f5 a5 g5:2 b4:2 c5:3 -'
    s.mel(0,a,0,80);s.mel(3,b,32,78);s.mel(0,a,64,78);s.mel(3,'e5:2 g5:2 e5:2 c5:2 f5:2 e5:2 g5:4 e5:2 g5:2 e5:2 f5:2 e5:2 g5:2 e5:4',64,60)
    c=['C','Am','F','G','C','Am','Dm','C'];d=['F','Bb','C','Am','Dm','F','G','C'];e=['C','Am','F','G','C','F','G','C']
    al=c+d+e;s.arp(1,al,[0,3,4,3,2,3,4,3],0,v=60,dur=1.6);s.bass(2,al,[(0,0,1.5),(2,7,1),(3,0,1)],0,v=70);s.arp(4,d,[None,3,None,4,None,3,None,5],32,v=50,dur=.7);s.pad(6,e,64,v=38,o=4)
    s.drum(24,[(70,.5,34),(70,1.5,40),(70,2.5,34),(70,3.5,42),(76,1,26),(77,3,28)],0);s.save('village')
if go('road'):
    s=Song(126,128);s.inst(0,75,92,72,60);s.inst(1,25,80,44,40);s.inst(2,33,88,64,20);s.inst(3,48,56,70,70);s.inst(4,68,82,84,60);s.inst(5,12,60,30,50);s.inst(9,0,66,64,30);s.inst(6,60,60,50,70)
    a='g4 c5 d5 e5:1.5 g5:.5 e5 d5:2 c5 d5 e5 g5:1.5 e5:.5 d5 c5:2 - a4 c5 d5 e5:1.5 d5:.5 c5 a4:2 g4 a4 c5 e5 d5:3 -'.split()
    A='g4 c5 d5 e5 g5:1.5 e5:.5 d5:2 c5 d5 e5 g5 a5:3 - g5 e5 d5 c5 d5:1.5 e5:.5 c5:2 a4 c5 d5 e5 d5:3 -'
    A_='g4 c5 d5 e5 g5:1.5 e5:.5 d5:2 c5 d5 e5 g5 a5:3 - c6 a5 g5 e5 d5:1.5 e5:.5 g5:2 e5 d5 c5 d5 c5:3 -'
    B='a5:1.5 g5:.5 e5 g5 a5:2 c6:2 b5:1.5 a5:.5 g5 e5 g5:4 a5:1.5 g5:.5 e5 c5 d5:2 e5:2 f5 e5 d5 c5 d5:3 -'
    s.mel(0,A,0,86);s.mel(0,A_,32,88);s.mel(4,B,64,82);s.mel(0,A_,96,90);s.mel(6,'c4:4 d4:4 c4:4 a3:4 f4:4 e4:4 g4:4 c4:4',96,60)
    c=['C','G','Am','F','C','Gsus','F','G'];c2=['C','G','Am','F','F','C','Gsus','C'];d=['F','C','Em','Am','F','G','Dm','G'];al=c+c2+d+c2
    s.arp(1,al,[0,3,4,3,5,3,4,3],0,v=58,dur=1.1);s.bass(2,al,[(0,0,1),(1.5,0,.5),(2,7,1),(3,0,1)],0,v=78);s.pad(3,al,0,v=40,o=4);s.arp(5,d,[3,None,4,5,None,4,3,None],64,v=48,dur=.6)
    s.drum(32,[(36,0,78),(36,2,70),(36,2.5,48),(37,1,56),(37,3,60),(42,0,34),(42,.5,26),(42,1,36),(42,1.5,26),(42,2,34),(42,2.5,26),(42,3,36),(46,3.5,30)],0);s.save('road')
if go('moss'):
    s=Song(76,80);s.inst(0,79,86,70,95);s.inst(1,46,66,44,90);s.inst(2,49,58,64,95);s.inst(3,42,74,82,80);s.inst(4,11,48,30,95);s.inst(5,52,34,64,100)
    a='a4:2 c5 e5 d5:2 b4:2 c5 b4 a4 g4 e4:3 - c5:2 e5 g5 f5:2 d5:2 e5 d5 b4:2 a4:3 -'
    b='e5:1.5 g5:.5 a5:2 g5:2 e5:2 d5:1.5 e5:.5 c5:2 a4:3 - f5:2 e5 d5 e5:2 c5:2 d5 c5 b4:2 a4:4'
    s.mel(0,a,0,70);s.mel(0,b,32,72);s.mel(3,'a3:4 f3:4 g3:4 e3:4',64,60);c=['Am','Em','F','C','Am','Dm','Em','Am'];d=['C','G','F','Am','Dm','C','Em','Am'];e=['Am','F','G','Em']
    s.arp(1,c+d+e,[0,2,4,6,5,4,3,2],0,v=50,dur=1.8);s.pad(2,c+d+e,0,v=42);s.pad(5,d+e,32,v=30,o=4)
    for i,t in enumerate(range(2,80,5)): s.n(4,[81,84,88,86,79][i%5],t,2,34)
    s.save('moss')
if go('ruins'):
    s=Song(70,80);s.inst(0,107,76,46,80);s.inst(1,75,78,80,95);s.inst(2,49,56,64,95);s.inst(3,52,44,64,100);s.inst(4,47,60,64,80);s.inst(5,14,40,40,100)
    s.mel(1,'d5:3 e5 f5:2 e5:2 d5:2 c5 a4 d5:4 f5:3 g5 a5:2 g5:2 f5 e5 c5:2 d5:4',0,68);s.mel(1,'a4:1.5 c5:.5 d5:2 c5 a4 g4:2 f4:1.5 g4:.5 a4:2 g4:4 a4:1.5 c5:.5 d5:2 f5 d5 c5:2 a4:2 c5:2 d5:4',32,66)
    c=['Dm','Bb','C','Dm','F','C','F','Dm'];d=['Dm','C','F','C','Dm','Bb','Am','Dm'];e=['Bb','C','Am','Dm']
    s.arp(0,c+d+e,[0,None,2,3,None,4,2,None],0,v=54,dur=2.2);s.pad(2,c+d+e,0,v=44);s.pad(3,d+e,32,v=34,o=4)
    for t in range(0,80,8): s.n(4,38,t,2,44);s.n(5,[62,65,69][t//8%3],t+4,4,34)
    s.save('ruins')
if go('hall'):
    s=Song(80,64);s.inst(0,68,80,74,85);s.inst(1,46,72,46,85);s.inst(2,48,56,64,85);s.inst(3,42,74,80,70);s.inst(4,14,36,40,100);s.inst(5,73,66,90,85)
    s.mel(0,'g4:1.5 a4:.5 b4:2 d5 b4 a4:2 g4 a4 b4 d5 e5:3 - d5:1.5 b4:.5 a4:2 g4 a4 b4:2 a4 g4 e4 f#4 g4:3 -',0,76);s.mel(5,'e5:1.5 d5:.5 b4:2 d5 e5 g5:2 f#5:1.5 e5:.5 d5:2 b4:3 - e5:1.5 g5:.5 a5:2 g5 e5 d5:2 b4 a4 g4 a4 g4:4',32,72)
    c=['G','Em','C','D','G','Em','C','G'];d=['C','G','D','Em','C','Am','Dsus','G'];s.arp(1,c+d,[0,2,3,4,5,4,3,2],0,v=52,dur=1.6);s.pad(2,c+d,0,v=42);s.bass(3,c+d,[(0,0,4)],0,v=54)
    for t in range(0,64,16): s.n(4,67,t,6,38)
    s.save('hall')
if go('fog'):
    s=Song(58,48);s.inst(0,0,70,60,100);s.inst(1,49,58,64,100);s.inst(2,52,42,64,105);s.inst(3,42,66,80,90)
    s.mel(0,'-:4 e5:1.5 g5:.5 a5:2 -:4 g5 e5 d5:2 -:4 c5:1.5 d5:.5 e5:2 -:4 d5:4 -:4 e5:1.5 g5:.5 a5:2 -:4 g5 e5 c5:2',0,54);s.pad(1,['Am','Am','F','F','Dm','Dm','Em','Em','Am','Am','F','Am'],0,v=44);s.pad(2,['Am','F','Dm','Em','Am','F'],0,bar=8,v=34,o=4);s.bass(3,['Am','F','Dm','Em','Am','F'],[(0,0,8)],0,bar=8,v=48);s.save('fog')
if go('story'):
    s=Song(66,64);s.inst(0,0,88,60,75);s.inst(1,48,52,64,90);s.inst(2,42,76,84,80);s.inst(3,40,66,46,90)
    s.mel(0,A1,0,66);s.mel(0,A2,16,68);s.mel(3,B1,32,62);s.mel(0,B2,48,68);c=['Am','F','Dm7','G','Am','F','Gsus','C','F','C','Dm7','Am','F','C','Gsus','C']
    s.arp(0,c,[0,2,3,4,3,2,3,2],0,v=42,dur=2);s.pad(1,c[4:],16,v=40);s.bass(2,c,[(0,0,4)],0,v=54);s.save('story')
def battle(name,bpm,key,mel,mel2,cs,cs2,ld,ld2,hv):
    L=len(cs)*4+len(cs2)*4;s=Song(bpm,L);s.inst(0,ld,94,70,45);s.inst(1,48,72,46,50);s.inst(2,33,92,64,15);s.inst(3,61,72,84,50);s.inst(4,47,78,64,50);s.inst(5,ld2,82,54,50);s.inst(6,45,66,36,40);s.inst(9,0,86,64,25)
    a=len(cs)*4;s.mel(0,mel,0,92);s.mel(5,mel2,a,90);s.mel(0,mel2,a,70,-12)
    s.arp(6,cs+cs2,[0,3,2,3,4,3,2,3],0,v=62,dur=.7);s.bass(2,cs+cs2,[(i*.5,0 if i%4!=3 else 7,.5) for i in range(8)],0,v=84);s.pad(1,cs+cs2,0,v=52,o=4)
    t=0
    for x in cs+cs2:
        ps,r=ch(x,3)
        for b in ((0,1.5,3) if hv else (0,)): [s.n(3,p,t+b,.45,70) for p in ps[:3]]
        if hv: s.n(4,36+r%12,t,1,76);s.n(4,36+r%12,t+2.5,.5,60)
        t+=4
    D=[(36,0,96),(36,1.5,70),(36,2,86),(38,1,92),(38,3,96),(42,0,44),(42,.5,36),(42,1,46),(42,1.5,36),(42,2,44),(42,2.5,36),(42,3,46),(42,3.5,40)]+([(36,2.75,64),(38,3.75,54)] if hv else [])
    s.drum(L//4,D,0)
    for t in range(0,L,16): s.n(9,49,t,1,74);[s.n(9,k,t+14+i*.5,.3,70+i*6) for i,k in enumerate((50,47,45,43))]
    s.save(name)
if go('battle'): battle('battle',152,'Am','a4 c5 e5 a5:1.5 g5:.5 e5 g5 e5 f5 e5 d5 c5 d5:3 - a4 c5 e5 a5:1.5 b5:.5 c6 b5 g5 a5 g5 e5 d5 e5:3 -','f5:1.5 e5:.5 d5 f5 e5:2 c5:2 d5:1.5 c5:.5 b4 d5 c5:2 a4:2 f5:1.5 g5:.5 a5 f5 g5:2 e5:2 f5 e5 d5 b4 a4:3 -',['Am','Am','F','G','Am','C','G','E'],['F','C','G','Am','F','C','Dm','Am'],73,40,False)
if go('rival'): battle('rival',160,'Em','e5 g5 b5:1.5 a5:.5 g5 f#5 e5:2 d5 e5 g5 a5 b5:3 - e5 g5 b5:1.5 d6:.5 c6 b5 a5:2 g5 a5 g5 f#5 e5:3 -','c6:1.5 b5:.5 a5 g5 b5:2 g5:2 a5:1.5 g5:.5 f#5 a5 g5:2 e5:2 c6:1.5 b5:.5 a5 c6 b5:2 e6:2 d#6:2 b5:2 e6:3 -',['Em','C','Dsus','Bm','Em','C','Am','Em'],['C','G','D','Em','C','G','B','Em'],40,60,True)
if go('trial'): battle('trial',148,'G','d5 g5 b5:1.5 a5:.5 g5 a5 b5 d6 e6:1.5 d6:.5 b5 g5 a5:3 - d5 g5 b5:1.5 a5:.5 g5 a5 b5 e6 d6 b5 a5 b5 g5:3 -','e5:1.5 g5:.5 a5:2 b5 a5 g5:2 e5:1.5 d5:.5 e5 g5 a5:4 e5:1.5 g5:.5 a5:2 c6 b5 a5:2 b5 a5 g5 f#5 g5:3 -',['G','Dsus','Em','C','G','Dsus','C','Dsus'],['C','Dsus','G','Em','C','D','Am','Dsus'],68,60,True)
if go('ending'):
    s=Song(88,64);s.inst(0,73,92,70,85);s.inst(1,46,74,44,80);s.inst(2,48,66,64,85);s.inst(3,42,80,80,60);s.inst(4,60,70,50,85);s.inst(5,8,50,90,80)
    s.mel(0,A2,0,86);s.mel(4,A2,0,60,-12);s.mel(0,B2,16,86);s.mel(0,A1,32,82);s.mel(0,A2,48,90);c=['C','Gsus','Am','F','F','C','Gsus','C','C','Em','F','G','Am','F','Gsus','C'];s.arp(1,c,[0,2,3,4,5,4,3,2],0,v=56);s.pad(2,c,0,v=52,o=4);s.bass(3,c,[(0,0,2),(2,7,2)],0,v=62);s.save('ending')
# ===== 第三、四章 =====
if go('mist'):
    s=Song(72,64);s.inst(0,11,80,60,95);s.inst(1,46,60,44,90);s.inst(2,49,52,64,95);s.inst(3,73,70,80,90);s.inst(4,32,72,64,50);s.inst(5,8,40,96,100)
    s.mel(0,'e5:1.5 g5:.5 a5:2 g5 e5 -:2 c5:1.5 d5:.5 e5:2 -:4 e5:1.5 g5:.5 a5:2 c6 a5 -:2 e5:1.5 d5:.5 c5:2 -:4',0,64);s.mel(3,'a5:1.5 g5:.5 e5:2 f5 e5 d5:2 e5 d5 c5:2 a4:4 c5:1.5 d5:.5 e5:2 g5 e5 d5:2 c5 a4 b4:2 a4:4',32,62)
    c=['Am7','F','C','Gsus','Am7','F','Dm7','Am'];d=['F','C','Dm7','Am','Am7','C','G','Am'];s.arp(1,c+d,[0,None,3,None,4,None,2,None],0,v=48,dur=2.4);s.pad(2,c+d,0,v=40);s.bass(4,c+d,[(0,0,3)],0,v=56)
    for i,t in enumerate(range(6,64,8)): s.n(5,[88,84,81,83][i%4],t,2,36)
    s.save('mist')
if go('lake'):
    s=Song(88,96);s.inst(0,73,84,70,90);s.inst(1,46,80,44,85);s.inst(2,48,58,64,85);s.inst(3,42,72,82,70);s.inst(4,40,72,52,85);s.inst(5,12,44,94,80)
    a='c5:1.5 e5:.5 g5:2 a5 g5 e5:2 d5:1.5 e5:.5 c5:2 g4:4 c5:1.5 e5:.5 g5:2 c6 b5 g5:2 a5 g5 e5 d5 c5:4'
    b='a5:2 c6:2 b5:1.5 a5:.5 g5:2 f5 g5 a5 e5 g5:4 a5:2 c6:2 b5 g5 e5:2 f5 e5 d5 c5 d5:4'
    s.mel(0,a,0,74);s.mel(4,b,32,72);s.mel(0,a,64,80);s.mel(4,a,64,56,-12)
    c=['C','Em','Am','G','C','Em','F','C'];d=['F','G','F','C','F','Em','Dm7','Gsus'];al=c+d+c
    s.arp(1,al,[0,2,4,5,7,5,4,2],0,v=56,dur=1.8);s.pad(2,al,0,v=42,o=4);s.bass(3,al,[(0,0,2),(2,7,2)],0,v=56);s.arp(5,d,[None,5,None,6,None,5,None,4],32,v=40,dur=.8);s.save('lake')
if go('canyon'):
    s=Song(108,96);s.inst(0,25,90,48,50);s.inst(1,24,76,80,50);s.inst(2,32,88,64,30);s.inst(3,60,70,56,80);s.inst(4,48,50,64,75);s.inst(5,22,70,78,60);s.inst(9,0,70,64,40)
    a='d5:1.5 f5:.5 a5:2 g5 f5 d5:2 c5:1.5 d5:.5 f5:2 d5:4 d5:1.5 f5:.5 a5:2 c6 a5 g5:2 f5 g5 f5 c5 d5:4'
    b='f5:2 a5:2 g5:1.5 f5:.5 e5:2 d5 e5 f5 a5 g5:4 bb5:2 a5:2 g5 f5 d5:2 e5 f5 e5 c5 d5:4'
    s.mel(5,a,0,70);s.mel(3,b,32,68);s.mel(5,a,64,74);s.mel(3,a,64,54,-12)
    c=['Dm','F','C','Dm','Dm','F','C','Dm'];d=['F','C','Bb','C','Bb','Gm','C','Dm'];al=c+d+c
    s.arp(0,al,[0,3,4,3,2,3,4,3],0,v=62,dur=1.1);s.arp(1,al,[None,None,4,None,None,None,5,None],0,v=52,dur=1.4);s.bass(2,al,[(0,0,1.5),(1.5,0,.5),(2,7,1),(3,0,1)],0,v=74);s.pad(4,d+c,32,v=40)
    s.drum(24,[(77,0,52),(76,1.5,40),(77,2,48),(76,3,42),(70,.5,30),(70,2.5,30),(36,0,54),(36,2.5,40)],0);s.save('canyon')
if go('forge'):
    s=Song(116,64);s.inst(0,60,86,60,65);s.inst(1,48,64,64,65);s.inst(2,33,88,64,20);s.inst(3,58,64,80,60);s.inst(4,47,84,64,60);s.inst(5,14,50,90,90);s.inst(9,0,84,64,45)
    s.mel(0,'d4:1.5 a4:.5 d5:2 c5 a4 f4:2 g4:1.5 a4:.5 bb4:2 a4:4 d4:1.5 a4:.5 d5:2 f5 e5 c5:2 d5 c5 a4 g4 a4:4',0,82);s.mel(0,'f5:2 e5 d5 c5:2 a4:2 bb4 c5 d5 f5 e5:4 f5:2 e5 d5 c5 d5 a4:2 g4 a4 c5 e4 d4:4',32,84)
    c=['Dm','Bb','Gm','A','Dm','F','C','A'];d=['Dm','F','Bb','C','Dm','F','C','Dm'];al=c+d
    s.pad(1,al,0,v=50);s.bass(2,al,[(i*.5,0 if i%4 else 0,.5) for i in range(8)],0,v=76);s.pad(3,d,32,v=44,o=2)
    for t in range(0,64,4): s.n(4,38,t,1,72);s.n(4,45,t+2.5,.5,56)
    s.drum(16,[(36,0,88),(36,2,76),(41,3,60),(41,3.5,66),(56,1,40),(56,3,46),(80,1,60),(80,3,66)],0);s.save('forge')
# ===== 第五、六章 =====
if go('siege'):
    s=Song(92,64);s.inst(0,48,72,60,70);s.inst(1,60,80,50,70);s.inst(2,42,84,80,60);s.inst(3,47,88,64,60);s.inst(4,52,56,64,95);s.inst(5,46,60,40,80);s.inst(9,0,72,64,50)
    s.mel(1,'a3:2 c4 e4 d4:2 b3:2 c4 b3 a3 g3 e3:4 a3:2 c4 e4 f4:2 e4 d4 e4:2 c4 b3 a3:4',0,78);s.mel(0,'a4:2 e5:2 d5:1.5 c5:.5 b4:2 c5 d5 e5 g5 e5:4 f5:2 e5 d5 e5:2 c5:2 d5 c5 b4 g4 a4:4',32,80)
    c=['Am','F','Dm','E','Am','F','E','Am'];d=['Am','G','F','C','Dm','Am','E','Am'];al=c+d;s.pad(0,c,0,v=40);s.pad(4,d,32,v=42,o=4);s.bass(2,al,[(0,0,1.5),(1.5,0,.5),(2,0,1),(3,7,1)],0,v=72);s.arp(5,al,[0,2,3,4,5,4,3,2],0,v=44,dur=1.4)
    for t in range(0,64,4): s.n(3,33,t,1.5,74);s.n(3,33,t+2.5,.5,56);s.n(3,40,t+3,.8,60)
    s.save('siege')
if go('high'):
    s=Song(118,96);s.inst(0,73,88,72,75);s.inst(1,25,80,44,50);s.inst(2,32,84,64,30);s.inst(3,48,54,64,80);s.inst(4,40,74,54,75);s.inst(5,75,70,90,70);s.inst(9,0,56,64,35)
    a='d5 g5 a5 b5:1.5 a5:.5 g5 e5:2 d5 e5 g5:2 a5:4 d5 g5 a5 b5:1.5 d6:.5 b5 a5:2 g5 e5 a5 g5 g5:3 -'
    b='e5:1.5 g5:.5 a5 b5 c6:2 b5:2 a5:1.5 g5:.5 e5 g5 a5:4 e5:1.5 g5:.5 a5 b5 d6:2 b5:2 c6 b5 a5 f#5 g5:3 -'
    s.mel(0,a,0,80);s.mel(4,b,32,76);s.mel(0,a,64,84);s.mel(5,a,64,52)
    c=['G','Em','C','D','G','Em','D','G'];d=['C','G','D','Em','C','G','Dsus','G'];al=c+d+c;s.arp(1,al,[0,3,4,5,3,4,5,4],0,v=58,dur=1.2);s.bass(2,al,[(0,0,1.5),(1.5,0,.5),(2,7,1),(3,0,1)],0,v=70);s.pad(3,al,0,v=40,o=4)
    s.drum(24,[(36,0,54),(70,.5,30),(37,1,36),(70,1.5,32),(36,2,48),(70,2.5,30),(37,3,38),(70,3.5,34)],0);s.save('high')
if go('gear'):
    s=Song(124,64);s.inst(0,12,86,60,45);s.inst(1,45,76,44,40);s.inst(2,32,84,64,25);s.inst(3,71,80,80,50);s.inst(4,13,60,94,45);s.inst(5,58,62,40,45);s.inst(9,0,68,64,30)
    s.mel(0,'c5:.5 e5:.5 g5 e5 c5 d5:.5 f5:.5 a5 f5 d5 e5 g5 c6 b5 g5:3 - c5:.5 e5:.5 g5 e5 c5 f5:.5 a5:.5 c6 a5 f5 g5 e5 d5 b4 c5:3 -',0,84);s.mel(3,'a5:1.5 g5:.5 f5 a5 g5:1.5 e5:.5 c5:2 f5 e5 d5 f5 e5:4 a5:1.5 g5:.5 f5 a5 c6:1.5 b5:.5 g5:2 a5 g5 f5 d5 c5:3 -',32,78)
    c=['C','F','C','G','C','F','G','C'];d=['F','C','Dm','C','F','C','G','C'];al=c+d;s.arp(1,al,[None,3,None,4,None,3,None,5],0,v=58,dur=.6);s.bass(2,al,[(0,0,.8),(1,7,.8),(2,0,.8),(3,7,.8)],0,v=76);s.arp(4,al,[5,None,None,6,None,None,5,None],0,v=40,dur=.5);s.pad(5,d,32,v=34,o=2)
    s.drum(16,[(76,0,48),(77,.5,34),(76,1,40),(77,1.5,36),(76,2,46),(77,2.5,34),(76,3,40),(77,3.5,44),(36,0,56),(36,2,50),(56,3,26)],0);s.save('gear')
if go('storm'):
    s=Song(84,64);s.inst(0,42,86,70,75);s.inst(1,48,70,60,80);s.inst(2,47,90,64,65);s.inst(3,40,80,50,80);s.inst(4,52,54,64,100);s.inst(5,46,60,90,85);s.inst(9,0,60,64,60)
    s.mel(0,'e4:3 g4 b4:2 a4:2 g4 f#4 e4 d4 e4:4 e4:3 g4 c5:2 b4:2 a4 g4 f#4 d#4 e4:4',0,78);s.mel(3,'b5:2 a5 g5 f#5:2 e5:2 g5 f#5 e5 d5 b4:4 c5:2 e5 g5 f#5:2 d5:2 e5 d5 c5 b4 e5:4',32,76)
    c=['Em','C','Am','Em','Em','C','B','Em'];d=['Em','Bm','C','G','Am','D','B','Em'];al=c+d;s.pad(1,al,0,v=46);s.pad(4,d,32,v=34,o=4);s.arp(5,al,[0,3,5,3,6,3,5,3],0,v=40,dur=1.5)
    for t in range(0,64,4): s.n(2,40,t,2,70);s.n(2,40,t+3,.6,50);s.n(2,40,t+3.5,.6,60)
    for t in range(6,64,16): s.n(9,49,t,2,46)
    s.save('storm')
# ===== 第七、八章 =====
if go('snow'):
    s=Song(80,96);s.inst(0,8,74,76,95);s.inst(1,46,74,44,90);s.inst(2,49,54,64,95);s.inst(3,68,70,56,85);s.inst(4,42,66,80,75);s.inst(5,14,40,96,100);s.inst(6,40,66,52,85)
    a='b4:1.5 d5:.5 f#5:2 e5 d5 b4:2 a4:1.5 b4:.5 d5:2 b4:4 b4:1.5 d5:.5 f#5:2 a5 f#5 e5:2 d5 e5 c#5 a4 b4:4'
    b='d5:2 f#5:2 g5:1.5 f#5:.5 d5:2 e5 f#5 g5 b5 a5:4 g5:2 f#5:2 e5 d5 b4:2 c#5 d5 e5 c#5 b4:4'
    s.mel(0,a,0,72,12);s.mel(6,b,32,70);s.mel(3,a,64,72);s.mel(0,a,64,46,12)
    c=['Bm','G','D','A','Bm','G','A','Bm'];d=['D','G','A','D','G','Em','A','Bm'];al=c+d+c
    s.arp(1,al,[0,3,4,5,None,4,3,2],0,v=48,dur=1.9);s.pad(2,al,0,v=42);s.bass(4,al,[(0,0,3),(3,7,1)],0,v=54)
    for i,t in enumerate(range(3,96,8)): s.n(5,[86,90,83,88][i%4],t,2,32)
    s.save('snow')
if go('inn'):
    s=Song(84,64);s.inst(0,0,80,64,60);s.inst(1,24,70,46,55);s.inst(2,48,48,64,80);s.inst(3,32,74,64,40);s.inst(4,71,72,78,65);s.inst(5,10,44,92,80)
    s.mel(0,A1,0,72);s.mel(4,'c5:1.5 e5:.5 g5:2 f5 e5 d5:2 e5 f5 g5 a5 g5:4 a5:2 g5 e5 f5 e5 d5:2 c5 d5 e5 d5 c5:4',32,72)
    c=['C','Am','F','G','C','F','G','C'];al=c+['C','F','Dm','G','F','C','G','C'];s.arp(1,al,[0,2,3,4,2,3,4,3],0,v=48,dur=1.4);s.pad(2,al,0,v=36);s.bass(3,al,[(0,0,2),(2,7,2)],0,v=60);s.arp(5,al[8:],[None,None,5,None,None,None,6,None],32,v=36,dur=1);s.save('inn')
if go('rift'):
    s=Song(76,64);s.inst(0,42,80,70,80);s.inst(1,52,56,64,100);s.inst(2,14,56,40,100);s.inst(3,47,84,64,75);s.inst(4,46,60,90,85);s.inst(5,11,54,50,95);s.inst(6,49,50,64,95)
    s.mel(0,'c3:3 eb3 g3:2 f3:2 eb3 d3 c3 bb2 c3:4 c3:3 eb3 ab3:2 g3:2 f3 eb3 d3 b2 c3:4',0,76);s.mel(5,'g5:1.5 eb5:.5 c5:2 d5 eb5 c5:2 g4:4 -:4 ab5:1.5 g5:.5 eb5:2 f5 eb5 d5:2 b4:4 c5:4',32,58)
    c=['Cm','Ab','Fm','G','Cm','Ab','G','Cm'];s.pad(1,c+c,0,v=36);s.pad(6,c,32,v=38,o=4);s.arp(4,c+c,[0,None,3,None,4,None,3,None],0,v=42,dur=2.2)
    for t in range(0,64,8): s.n(3,36,t,2,66);s.n(3,36,t+.6,1,44);s.n(2,[72,75,67,74][t//8%4],t+4,4,44)
    s.save('rift')
if go('tower'):
    s=Song(66,64);s.inst(0,0,78,60,85);s.inst(1,49,54,64,95);s.inst(2,40,70,50,90);s.inst(3,14,50,92,100);s.inst(4,42,70,80,80);s.inst(5,115,40,30,40)
    s.mel(0,B1.replace('- ',''),0,66);s.mel(2,'a4:1.5 c5:.5 e5:2 d5 c5 b4:2 c5 d5 e5 g5 e5:4 f5:1.5 e5:.5 c5:2 d5 c5 a4:2 b4 c5 d5 b4 a4:4',32,70)
    c=['Am','F','C','G','Am','F','E','Am'];al=c+c;s.arp(0,al,[0,None,3,None,4,None,3,None],0,v=42,dur=2);s.pad(1,al,0,v=38);s.bass(4,al,[(0,0,4)],0,v=52)
    for t in range(0,64,16): s.n(3,69,t,6,46)
    for t in range(64): s.n(5,76 if t%2 else 80,t,.2,26)
    s.save('tower')
# ===== 第九章、終章 =====
if go('sky'):
    s=Song(72,64);s.inst(0,46,76,64,95);s.inst(1,52,50,64,105);s.inst(2,73,64,50,95);s.inst(3,14,40,96,100);s.inst(4,42,56,64,85);s.inst(5,49,48,64,100)
    c=['F','C','Dm','Bb','F','Am','Bb','C'];d=['Dm','Am','Bb','F','Gm','Dm','Bb','C'];al=c+d
    s.arp(0,al,[0,2,3,4,5,4,3,2],0,v=44,dur=2.2);s.pad(1,al,0,v=36);s.pad(5,d,32,v=34,o=4);s.bass(4,al,[(0,0,4)],0,v=46)
    s.mel(2,'a4:3 c5:1 g4:4 f4:2 a4 d5:2 f5 e5 d5:4 c5:3 a4:1 e5:2 c5 d5:3 f5:1 e5:4',0,62);s.mel(2,'f5:3 d5:1 e5:2 c5 d5:3 bb4:1 c5:4 bb4:2 d5 f5:2 a5 g5:2 f5 d5 g5:4',32,66)
    for i,t in enumerate(range(6,64,8)): s.n(3,[84,79,81,86][i%4],t,2,30)
    s.save('sky')
if go('final'):
    s=Song(132,96);s.inst(0,48,86,64,75);s.inst(1,49,60,64,80);s.inst(2,60,80,50,70);s.inst(3,47,96,64,70);s.inst(4,42,84,80,60);s.inst(5,52,62,64,95);s.inst(6,14,48,90,95)
    c=['Dm','Bb','Gm','A','Dm','C','Bb','A'];d=['F','C','Gm','Dm','Bb','F','Gm','A'];al=c+d+c
    s.arp(0,al,[0,0,3,0,2,0,3,2],0,v=50,dur=.45);s.pad(1,al,0,v=40);s.bass(4,al,[(0,0,1),(1,0,.5),(1.5,7,.5),(2,0,1),(3,7,1)],0,v=66);s.pad(5,d+c,32,v=44,o=5)
    a='d4:1.5 f4:.5 a4:2 bb4:1.5 a4:.5 f4:2 g4 bb4 d5:1.5 bb4:.5 a4:4'.replace('g4 bb4','g4:1 bb4:1');b='d5:1.5 e5:.5 f5:2 e5:1.5 d5:.5 c5:2 d5:1.5 c5:.5 bb4:2 a4:4'
    s.mel(2,a+' '+b,0,78);s.mel(2,'f5:2 a5 g5:1.5 f5:.5 e5:2 d5 bb4 a4:4 bb4:2 d5 c5 f5 g5:1.5 f5:.5 d5:2 e5:4',32,82);s.mel(2,a+' '+b,64,84)
    for t in range(0,96,4): s.n(3,38,t,1,84);s.n(3,38,t+1.5,.5,56);s.n(3,43,t+2,1,70);s.n(3,38,t+3.5,.5,60)
    for t in range(0,96,16): s.n(6,74,t,6,48)
    s.save('final')
if go('credits'):
    s=Song(92,136);s.inst(0,0,84,60,75);s.inst(1,48,60,64,90);s.inst(2,73,76,50,85);s.inst(3,42,72,80,75);s.inst(4,46,56,84,85);s.inst(5,52,50,64,100);s.inst(6,60,64,44,80);s.inst(7,14,46,96,95)
    c=['C','G','Am','F','C','G','F','G'];d=['Am','Em','F','C','F','C','Dm','G'];e=['F','G','Em','Am','F','G','C','C'];al=c+d+c+e+['C','C']
    s.arp(0,al,[0,2,3,4,3,2,3,2],0,v=50,dur=1.2);s.pad(1,al[8:],32,v=40);s.bass(3,al,[(0,0,2),(2,7,2)],0,v=58);s.pad(5,c+e,64,v=40,o=5)
    m='g4:1 c5 e5:2 d5:1.5 c5:.5 b4:2 c5:1 b4 a4:2 a4:1 c5 f5:2 e5:1.5 d5:.5 c5:2 d5:1 b4 g4:2 a4:1 c5 f5 e5 d5:4'
    n='e5:2 a5 g5:1.5 e5:.5 b4:2 a4:1 c5 f5:2 e5:4 f5:1.5 e5:.5 c5:2 e5:1.5 d5:.5 c5:2 d5 f5 g5:4';k='a5:2 f5 g5:1.5 f5:.5 d5:2 e5 g5 a5:4 f5:1 a5 g5 f5 d5:2 b4 c5:8'
    s.mel(2,m,0,70);s.mel(6,n,32,70);s.mel(2,m,64,76);s.mel(6,m,64,54);s.mel(2,k,96,80)
    s.arp(4,al[8:],[None,None,5,None,None,None,6,None],32,v=34,dur=1)
    for t in range(0,136,16): s.n(7,79,t,5,36)
    s.save('credits')
# ===== 短曲 =====
def jin(name,bpm,f): 
    if go(name): s=Song(bpm,1);f(s);s.save(name,loop=False)
def f1(s): s.inst(0,56,80,60,60);s.inst(1,48,70,64,70);s.inst(2,47,80,64,50);s.inst(3,8,64,80,80);s.mel(0,'g4:.5 g4:.5 c5 e5 g5:.5 e5:.5 g5:3',0,88);s.mel(3,'g5:.5 g5:.5 c6 e6 g6:.5 e6:.5 g6:3',0,60);s.pad(1,['G'],0,1,70,4);s.pad(1,['C','F'],1,1.5,70,4);s.pad(1,['C'],4,3,74,4);s.n(2,43,0,1,70);s.n(2,36,4,2,86)
def f2(s): s.inst(0,8,90,64,85);s.inst(1,46,80,50,80);s.inst(2,73,80,76,80);s.inst(3,48,60,64,80);s.mel(1,'c4:.25 e4:.25 g4:.25 c5:.25 e5:.25 g5:.25 c6:.5',0,72);s.mel(2,'e5:.75 g5:.25 a5 g5:.5 c6:2.5',2,86);s.mel(0,'e6:.75 g6:.25 a6 g6:.5 c7:2.5',2,60);s.pad(3,['F','C'],2,2.5,56,4)
def f3(s): s.inst(0,46,90,50,85);s.inst(1,48,76,64,85);s.inst(2,52,60,64,95);s.inst(3,8,70,80,90);s.inst(4,60,76,50,80);s.arp(0,['C','Eb','F','G'],[0,1,2,3,4,5,6,7],0,2,74,3,.25,1.2);s.pad(1,['C','Eb','F','G'],0,2,56,4);s.pad(1,['C'],8,4,74,4);s.pad(2,['C'],8,4,60,4);s.mel(4,'g4:.5 c5:.5 e5:.5 g5:2.5',8,80);s.mel(3,'c6:.25 e6:.25 g6:.25 c7:2',8,70)
def f4(s): s.inst(0,46,90,50,85);s.inst(1,49,60,64,90);s.mel(0,'c5:.5 e5:.5 g5:.5 a5:.5 g5:.5 e5:.5 c5:2',0,66);s.pad(1,['F','C'],0,2.5,50,4)
def f5(s): s.inst(0,14,80,60,100);s.inst(1,48,70,64,85);s.inst(2,73,80,70,85);s.inst(3,46,80,50,85);s.mel(3,'c4:.25 g4:.25 c5:.25 e5:.25 g5:.25 c6:.75',0,70);s.mel(2,'e5:1.5 g5:.5 a5 g5 c6:3',2,86);s.pad(1,['F','G','C'],2,2,62,4);s.n(0,60,8,4,60)
jin('j_win',132,f1);jin('j_catch',116,f2);jin('j_evolve',110,f3);jin('j_rest',92,f4);jin('j_chapter',96,f5)
