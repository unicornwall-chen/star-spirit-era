// ---------- 基本工具 ----------
const $=i=>document.getElementById(i),esc=s=>String(s).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const TS=()=>window.__TS||1,sleep=ms=>new Promise(r=>setTimeout(r,ms*TS()));
const rnd=n=>Math.floor(Math.random()*n),pick=a=>a[rnd(a.length)],clamp=(v,a,b)=>Math.max(a,Math.min(b,v));
const {T,C,M,D}=DATA;
const mImg=n=>`mon/${n}.webp`,ty=i=>`<span class="ty" role="img" aria-label="${T[i]}屬性" style="background-position:-${i*22}px 0"></span>`;
let tt;const toast=s=>{$('toast').textContent=s;$('toast').classList.add('on');clearTimeout(tt);tt=setTimeout(()=>$('toast').classList.remove('on'),2200)};
const fade=async(on,txt='')=>{$('fade').firstChild.textContent=txt;$('fade').classList.toggle('on',on);await sleep(420)};
// ---------- 圖片 ----------
const IM={};const load=u=>IM[u]??=new Promise(ok=>{const i=new Image();i.onload=()=>{IM[u]=i;ok(i)};i.onerror=()=>{delete IM[u];ok(null)};i.src=u});
const got=u=>{const i=IM[u];if(i instanceof Image)return i;load(u);return null};
// ---------- 聲音 ----------
const AU=(()=>{let ac,mg,sg,bus,cur=null,timer,pos=0,next=0;
 const init=()=>{if(ac){ac.state!=='running'&&ac.resume();return}const A=window.AudioContext||window.webkitAudioContext;if(!A)return;ac=new A();bus=ac.createDynamicsCompressor();bus.connect(ac.destination);mg=ac.createGain();sg=ac.createGain();mg.connect(bus);sg.connect(bus);vol();if(cur){const c=cur;cur=null;play(c)}};
 const vol=()=>{if(ac){mg.gain.value=S.opt.bgm?.3:0;sg.gain.value=S.opt.se?.5:0}};
 const f=m=>440*2**((m-69)/12);
 const note=(m,t,d,type,v,out)=>{const o=ac.createOscillator(),g=ac.createGain();o.type=type;o.frequency.value=f(m);g.gain.setValueAtTime(0,t);g.gain.linearRampToValueAtTime(v,t+.012);g.gain.exponentialRampToValueAtTime(.0008,t+d);o.connect(g).connect(out);o.start(t);o.stop(t+d+.05)};
 // 每首：速度、旋律、低音、和弦。數字是音高，0 是休止
 const P=(s,k=0)=>s.trim().split(/\s+/).map(x=>{const[a,b]=x.split(':');return[a==='-'?0:+a+k,+(b||1)]});
 const SONG={
  village:{b:96,w:'triangle',m:P('76 79 84:1.5 83:.5 79 76 77 81 79:3 -  74 77 81:1.5 79:.5 77 74 76 79 72:3 - 76 79 84:1.5 86:.5 88 84 81 84 79:3 - 77 76 74:1.5 72:.5 71 74 72:2 67 72:3 -'),l:P('48:2 55:2 52:2 55:2 53:2 57:2 48:2 55:2 50:2 57:2 53:2 57:2 48:2 55:2 52:2 55:2 48:2 55:2 57:2 60:2 53:2 57:2 48:2 55:2 53:2 57:2 55:2 59:2 48:2 55:2 48:4')},
  road:{b:122,w:'square',v:.35,m:P('67 72 74 76:1.5 74:.5 72 74:2 67 69 72 76:1.5 74:.5 72 74:2 - 67 72 74 76 79 76 81:2 79 76 74 72:1.5 74:.5 76 72:3 -'),l:P('48 55 48 55 53 57 53 57 45 52 45 52 55 59 55 59 48 55 48 55 53 57 53 57 55 59 55 59 48 55 48:2')},
  moss:{b:84,w:'sine',m:P('69:2 72 76 74:2 71:2 69 67 64:2 69:3 - 72:2 76 79 77:2 74:2 76 74 71:2 69:3 -'),l:P('45:4 50:4 40:4 45:4 53:4 50:4 52:4 45:4')},
  fog:{b:60,w:'sine',m:P('-:4 69:3 67 -:4 64:3 62 -:4 65:3 64 -:8'),l:P('45:4 45:4 41:4 41:4 38:4 38:4 40:4 40:4')},
  battle:{b:152,w:'square',v:.34,m:P('69 69 72 69 76:1.5 74:.5 72 71 69 69 72 76 77:2 76:2 81 81 79 77 76:1.5 77:.5 76 74 72 74 76 72 71:2 68:2'),l:P('45 57 45 57 45 57 45 57 41 53 41 53 43 55 43 55 45 57 45 57 41 53 41 53 38 50 38 50 40 52 40 52')},
  rival:{b:160,w:'sawtooth',v:.24,m:P('64 67 71 74:1.5 71:.5 67 69 71 64 67 71 76:2 74 71:2 72 71 69 67:1.5 69:.5 71 74 71 76 75 71 67 64:4'),l:P('40 52 40 52 40 52 40 52 36 48 36 48 38 50 38 50 45 57 45 57 40 52 40 52 47 59 47 59 40 52 40:2')},
  story:{b:72,w:'triangle',m:P('72:2 71 67 69:3 - 65:2 67 69 67:3 - 72:2 74 76 74 72 69:2 67:2 65 64 60:3 -'),l:P('48:4 45:4 41:4 43:4 48:4 45:4 41:4 48:4')}};
 const trk=(a,t0,end,fn,st)=>{while(st.t<end){const[n,d]=a[st.i%a.length];if(n)fn(n,st.t,d);st.t+=d*st.q;st.i++}};
 let sm,sl;const tick=()=>{if(!ac||!cur||ac.state!=='running')return;const s=SONG[cur],e=ac.currentTime+.4;
  if(sm.t<ac.currentTime){sm.t=sl.t=Math.max(sm.t,ac.currentTime+.05)}
  trk(s.m,0,e,(n,t,d)=>{const q=60/s.b;note(n,t,Math.max(.35,d*q*1.2),s.w,.22*(s.v||1)*2,mg);if(s.w!=='square'&&s.w!=='sawtooth')note(n+12,t,.5,'sine',.05,mg)},sm);
  trk(s.l,0,e,(n,t,d)=>{const q=60/s.b;note(n,t,d*q*1.05,'triangle',.3,mg)},sl)};
 const play=n=>{if(cur===n)return;cur=n;if(!ac)return;const s=SONG[n],t=ac.currentTime+.1;if(s){sm={t,i:0,q:60/s.b};sl={t,i:0,q:60/s.b}}clearInterval(timer);if(s)timer=setInterval(tick,120)};
 const sw=(a,b,d,type,v,w=0)=>{const t=ac.currentTime+w,o=ac.createOscillator(),g=ac.createGain();o.type=type;o.frequency.setValueAtTime(a,t);o.frequency.exponentialRampToValueAtTime(b,t+d);g.gain.setValueAtTime(v,t);g.gain.exponentialRampToValueAtTime(.001,t+d);o.connect(g).connect(sg);o.start(t);o.stop(t+d)};
 const nz=(d,v,fq,w=0)=>{const t=ac.currentTime+w,b=ac.createBuffer(1,ac.sampleRate*d,ac.sampleRate),x=b.getChannelData(0);for(let i=0;i<x.length;i++)x[i]=(Math.random()*2-1)*(1-i/x.length);const s=ac.createBufferSource(),l=ac.createBiquadFilter(),g=ac.createGain();s.buffer=b;l.type='bandpass';l.frequency.value=fq;g.gain.value=v;s.connect(l).connect(g).connect(sg);s.start(t)};
 const N=(a,g,type='triangle',v=.4)=>a.forEach((m,i)=>m&&note(m,ac.currentTime+i*g,g*2.4,type,v,sg));
 const FX={tap:()=>sw(660,880,.06,'sine',.2),ok:()=>N([76,83],.06),hit:()=>{nz(.18,.9,700);sw(220,70,.16,'square',.25)},sup:()=>{nz(.3,1.2,1100);sw(420,60,.3,'sawtooth',.3)},weak:()=>nz(.1,.5,400),heal:()=>N([72,76,79,84],.08,'sine'),up:()=>N([67,72,76,79,84,88],.07),buff:()=>sw(300,900,.35,'triangle',.3),down:()=>sw(700,220,.35,'triangle',.3),thr:()=>sw(500,1400,.3,'sine',.25),shk:()=>N([64,60],.07,'square',.15),got:()=>N([72,72,72,76,0,74,76,79,84],.11),faint:()=>sw(380,60,.6,'triangle',.35),find:()=>N([88,91,95,100],.07,'sine',.3),run:()=>sw(900,300,.2,'triangle',.2),evo:()=>N([60,64,67,72,76,79,84,88,91,96],.12,'sine',.4)};
 const bell=(v=1)=>{if(!ac||!S.opt.se)return;const t=ac.currentTime;[[1,1],[2.01,.6],[2.76,.45],[5.4,.2]].forEach(([k,a])=>{const o=ac.createOscillator(),g=ac.createGain();o.frequency.value=196*k;g.gain.setValueAtTime(.5*a*v,t);g.gain.exponentialRampToValueAtTime(.0006,t+3.6/k**.4);o.connect(g).connect(sg);o.start(t);o.stop(t+4)})};
 const cry=no=>{if(!ac)return;const d=D[no];if(!d)return;const b=900-d.tt*.9+d.ty[0]*37;sw(b,b*(1.2+no%3*.2),.12,'triangle',.3);sw(b*1.3,b*.8,.18,'triangle',.25,.13)};
 return{init,vol,play,bell,cry,se:n=>{if(ac&&S.opt.se)FX[n]?.()}}})();
addEventListener('pointerdown',()=>AU.init());addEventListener('keydown',()=>AU.init());
document.addEventListener('visibilitychange',()=>{if(document.hidden)save()});
// ---------- 狀態與存檔 ----------
const fresh=()=>({v:1,map:'fog',x:662,y:40,dir:0,ch:0,f:{},party:[],ranch:[],bag:{orb:0,potion:0,cure:0,soup:0},coin:0,seen:{},caught:{},opt:{bgm:1,se:1,story:1,spd:1},heal:['plaza',1060,540],log:[],play:0});
let S=fresh();
const KEY='starspirit-demo';
const save=()=>{if(!S.party.length&&S.ch<2)return;try{localStorage.setItem(KEY,JSON.stringify({...S,log:S.log.slice(-60)}))}catch{}};
const readSave=()=>{try{const s=JSON.parse(localStorage.getItem(KEY));return s?.v===1?s:null}catch{return null}};
const encode=()=>btoa(String.fromCharCode(...new TextEncoder().encode(JSON.stringify({...S,log:[]}))));
const decode=t=>{const s=JSON.parse(new TextDecoder().decode(Uint8Array.from(atob(t.trim()),c=>c.charCodeAt(0))));if(s.v!==1||!Array.isArray(s.party))throw 0;s.party.concat(s.ranch).forEach(m=>{if(!D[m.no])throw 0});return{...fresh(),...s}};
// ---------- 星靈 ----------
const stats=m=>{const d=D[m.no];return d.b.map((b,i)=>Math.floor((2*b+m.iv[i])*m.lv/100)+(i?5:m.lv+10))};
const make=(no,lv,o={})=>{const m={no,lv,xp:lv**3,iv:Array.from({length:6},()=>o.iv??rnd(31)),nick:'',bond:o.bond||0,st:0,sl:0,mv:[],id:Date.now()%1e9*100+rnd(100)};D[no].L.filter(l=>l[0]<=lv).slice(-4).forEach(l=>m.mv.push([l[1],M[l[1]].pp]));m.hp=stats(m)[0];return m};
const nm=m=>m.nick||D[m.no].n,mx=m=>stats(m)[0],heal=m=>{m.hp=mx(m);m.st=0;m.sl=0;m.mv.forEach(v=>v[1]=M[v[0]].pp)};
const healAll=()=>S.party.forEach(heal),see=n=>{S.seen[n]=1},own=n=>{S.seen[n]=1;S.caught[n]=1};
const spc=()=>Object.keys(S.caught).length;
const STN={brn:'灼傷',par:'麻痺',slp:'睡眠'};
const hpBar=(h,m)=>`<div class="bar ${h/m<.22?'r2':h/m<.5?'y':''}"><i style="width:${clamp(h/m*100,0,100)}%"></i></div>`;
// ---------- 對話 ----------
const CH={hero:['星羽','hero',0],kid:['小星羽','kid',0],woman:['女人的聲音',0,1],man:['男人的聲音',0,1],deer:['古木翁','#286',1],baiyu:['白羽婆','baiyu',1],vill:['村民們',0,1],jinglan:['靜蘭','jinglan',1],aran:['阿嵐','aran',1],chenghai:['澄海博士','chenghai',1],kalu:['卡魯','kalu',1],meihua:['梅花婆婆','meihua',1],fox:['星火狐的心聲','#4',1]};
let typing=null,adv=null;
const pt=(el,ch,face)=>{const c=CH[ch];if(!c||!c[1]){return}el.src=c[1][0]==='#'?mImg(c[1].slice(1)):`face/${c[1]}_${face||'calm'}.webp`;el.classList.toggle('mon',c[1][0]==='#');el.dataset.c=ch;el.hidden=false};
const say=async(ch,text,face)=>{busy++;$('dlg').hidden=false;$('ch').hidden=true;const c=CH[ch],L=$('pl'),R=$('pr');
 if(c){$('nm').textContent=c[0];$('nm').hidden=false;$('box').className='';const el=c[2]?R:L;if(cast.includes(ch)){el.hidden=true}else if(c[1])pt(el,ch,face);else if(el.dataset.c)el.hidden=true;L.classList.toggle('dim',!!c[2]);R.classList.toggle('dim',!c[2])}
 else{$('nm').hidden=true;$('box').className='nar';L.classList.add('dim');R.classList.add('dim')}
 S.log.push([c?c[0]:'',text]);if(S.log.length>80)S.log.shift();
 $('nx').hidden=true;const tx=$('tx');tx.textContent='';let done=false;typing=()=>{done=true};
 const sp=S.opt.spd===2?0:26;for(let i=0;i<text.length&&!done&&sp;i++){tx.textContent+=text[i];if(i%3===0&&c)AU.se('');await sleep('。！？…—'.includes(text[i])?sp*4:sp)}
 tx.textContent=text;typing=null;$('nx').hidden=false;await new Promise(r=>adv=r);adv=null;AU.se('tap');busy--};
const nar=t=>say('',t);
const hush=()=>{$('dlg').hidden=true;for(const i of['pl','pr']){$(i).hidden=true;delete $(i).dataset.c}};
const next=()=>{if(typing)typing();else adv?.()};
$('dlg').addEventListener('pointerup',e=>{if(!e.target.closest('#ch'))next()});
const choose=async a=>{busy++;$('dlg').hidden=false;const c=$('ch');c.innerHTML=a.map((t,i)=>`<button data-i="${i}">${esc(t)}</button>`).join('');c.hidden=false;const r=await new Promise(k=>c.onclick=e=>{const b=e.target.closest('[data-i]');if(b)k(+b.dataset.i)});c.hidden=true;AU.se('ok');busy--;return r};
let cast=[];const CGS={mist:['28%','72%',['kid']],deer:['36%','44%',['deer']],roll:['47%','47%',['baiyu','aran']],hanky:['47%','52%',['aran','jinglan']]};
const cg=async n=>{cast=n?CGS[n][2]:[];if(n){const i=$('cg').firstElementChild;await load(`img/cg_${n}.webp`);i.src=`img/cg_${n}.webp`;i.style.setProperty('--a',CGS[n][0]);i.style.setProperty('--b',CGS[n][1]);i.style.animation='none';i.offsetWidth;i.style.animation='';$('cg').hidden=false}else $('cg').hidden=true};
const holdCall=async t=>{busy++;$('ht').textContent=t;$('hold').hidden=false;const b=$('hb');let p=0,on=false,raf;b.style.setProperty('--p',0);
 await new Promise(ok=>{const dn=e=>{e.preventDefault();on=true;AU.se('buff')},up=()=>on=false;b.onpointerdown=dn;b.onpointerup=b.onpointercancel=b.onpointerleave=up;b.onkeydown=e=>{if(e.key==='Enter'||e.key===' ')on=true};b.onkeyup=up;b.oncontextmenu=e=>e.preventDefault();let l=performance.now();const f=n=>{const d=(n-l)/TS();l=n;p=clamp(p+(on?d/11:-d/20),0,100);b.style.setProperty('--p',p);if(p>=100)ok();else raf=requestAnimationFrame(f)};raf=requestAnimationFrame(f)});
 $('hold').hidden=true;AU.se('find');busy--};
// ---------- 地圖 ----------
let busy=0;
const MAPS={
 fog:{n:'大霧夜',h:92,bgm:'fog',walk:[[[600,0],[720,0],[700,90],[640,130],[650,185],[770,235],[910,290],[950,340],[880,380],[840,440],[830,495],[790,530],[700,590],[660,690],[600,756],[270,756],[420,640],[560,580],[690,490],[760,420],[815,365],[790,300],[690,235],[590,200],[545,150],[560,110],[620,60]]],block:[],tint:'fog'},
 plaza:{n:'風鈴村',h:76,bgm:'village',walk:[[[440,250],[470,215],[455,180],[480,140],[430,140],[412,185],[425,215],[380,245],[400,272],[455,300],[480,335],[440,392],[340,392],[240,370],[205,380],[230,402],[330,432],[375,425],[385,470],[425,520],[482,552],[470,590],[400,640],[290,690],[230,756],[400,756],[425,700],[485,655],[555,615],[575,575],[600,556],[700,552],[800,518],[870,522],[935,540],[975,560],[1100,556],[1190,552],[1190,522],[1110,515],[990,512],[930,488],[880,488],[868,440],[850,402],[800,394],[720,400],[640,376],[560,340],[520,300]]],block:[],
  exit:[{lb:'靜蘭家',p:[320,716],r:[200,735,420,760],to:'lane',at:[290,150,0]},{lb:'1 號林道',p:[468,128],r:[420,130,490,168],to:'road',at:[620,700,1],need:()=>S.ch<4?'先去找澄海博士吧。沒有夥伴，走不進林道。':0}]},
 lane:{n:'靜蘭家',h:112,bgm:'village',walk:[[[235,105],[300,105],[400,165],[485,190],[455,215],[440,265],[370,285],[310,312],[325,390],[430,440],[540,490],[600,462],[660,470],[672,500],[640,535],[690,565],[800,602],[830,628],[960,685],[1010,705],[1000,756],[780,756],[700,680],[620,642],[545,662],[480,700],[400,740],[390,756],[270,756],[300,690],[360,620],[370,560],[348,500],[240,440],[180,400],[165,355],[220,310],[300,262],[385,228],[345,196],[290,150]]],block:[],
  exit:[{lb:'風鈴村',p:[285,100],r:[225,95,312,128],to:'plaza',at:[330,705,1]}]},
 road:{n:'1 號林道',h:94,bgm:'road',walk:[[[430,690],[420,655],[500,640],[430,560],[560,515],[640,500],[690,500],[770,450],[820,470],[880,492],[990,442],[1080,442],[1200,455],[1200,490],[1160,492],[1180,560],[1210,640],[1230,745],[900,748],[870,700],[810,735],[780,756],[540,756],[610,712],[560,690]],[[518,398],[612,345],[770,447],[690,505],[668,494]],[[510,402],[618,352],[590,335],[530,310],[490,275],[520,265],[600,302],[700,322],[820,292],[890,260],[880,215],[800,180],[760,100],[660,112],[652,75],[600,45],[608,0],[522,0],[530,40],[580,80],[560,110],[470,165],[400,215],[350,235],[200,235],[168,300],[180,380],[270,442],[440,427]]],block:[[570,605,62,34],[605,552,24,14],[680,606,24,14],[550,665,24,13],[632,652,34,13],[485,566,38,18],[466,632,38,20]],
  grass:[[[930,520],[1000,492],[1150,492],[1175,560],[1200,640],[1200,730],[905,738],[895,690],[918,600]],[[205,245],[345,240],[360,285],[425,315],[460,368],[490,392],[440,418],[275,432],[190,380],[180,300]],[[505,215],[600,182],[660,118],[755,106],[795,180],[875,215],[880,258],[820,285],[700,312],[600,292],[525,258]]],
  mon:[[10,10],[13,9],[16,9],[19,10],[46,9],[103,6],[166,8],[168,7],[192,7],[218,7],[238,4],[250,6],[22,5]],lv:[3,6],max:5,
  exit:[{lb:'風鈴村',p:[600,722],r:[500,735,680,760],to:'plaza',at:[450,205,0]},{lb:'翠影林道',p:[566,66],r:[515,0,615,42],to:'moss',at:[610,700,1],need:()=>S.ch<6?'（前面有人站在路中間。）':0},{lb:'霧鐘鎮',p:[1165,452],r:[1180,450,1205,495],need:()=>'往霧鐘鎮的路還在搶修。（完整版開放）'}]},
 moss:{n:'翠影林道',h:98,bgm:'moss',walk:[[[460,756],[480,690],[520,650],[590,600],[545,560],[480,530],[430,505],[380,440],[365,405],[250,345],[255,318],[345,345],[430,380],[505,480],[560,490],[620,525],[700,505],[765,495],[775,450],[895,440],[945,400],[880,352],[785,322],[900,290],[940,268],[880,248],[960,252],[965,290],[860,322],[965,365],[1000,400],[935,447],[850,470],[815,505],[815,560],[790,600],[830,650],[900,690],[890,756]]],block:[],
  grass:[[[470,740],[500,680],[600,610],[720,560],[810,560],[790,610],[850,680],[860,740]],[[700,500],[780,470],[900,445],[960,400],[930,440],[830,490],[780,530]],[[270,335],[340,352],[420,390],[480,470],[420,470],[380,420]]],
  mon:[[2,2],[14,6],[11,5],[47,4],[23,6],[20,6],[22,8],[1,3],[4,3],[7,3],[168,9],[192,8],[238,6],[250,8],[103,7],[166,7],[16,8]],lv:[7,12],max:5,
  exit:[{lb:'1 號林道',p:[660,722],r:[455,738,900,760],to:'road',at:[590,82,0]},{lb:'第二章',p:[915,238],r:[865,240,970,262],need:()=>'再往前是第二章。（完整版開放）'}]}};
const inP=(p,x,y)=>{let c=false;for(let i=0,j=p.length-1;i<p.length;j=i++){const[a,b]=p[i],[d,e]=p[j];if((b>y)!==(e>y)&&x<(d-a)*(y-b)/(e-b)+a)c=!c}return c};
const free=(m,x,y)=>m.walk.some(p=>inP(p,x,y))&&!m.block.some(([a,b,r,s])=>((x-a)/r)**2+((y-b)/s)**2<1)&&!ents.some(e=>e.solid&&((x-e.x)/(e.solid))**2+((y-e.y)/(e.solid*.5))**2<1);
let ents=[],wild=[],trail=[],cam={x:0,y:0,z:1},step=0,vx=0,vy=0,mv=false,lastT=0,dusk=0,spawnT=0,near=null;
const cv=$('cv'),cx=cv.getContext('2d');
const setMap=async(m,x,y,d)=>{S.map=m;S.x=x;S.y=y;S.dir=d??S.dir;trail=[];wild=[];await load(`img/map_${m}.webp`);refresh();AU.play(MAPS[m].bgm);for(let i=0;i<4;i++)spawn(true)};
const go=async(m,x,y,d)=>{busy++;target=null;joy=null;vx=vy=0;await fade(true);await setMap(m,x,y,d);await fade(false);busy--;const l=$('loc');l.textContent=MAPS[m].n;l.classList.add('on');setTimeout(()=>l.classList.remove('on'),1700);save()};
const refresh=()=>{ents=ENT[S.map]?.()||[];$('goal').innerHTML=GOAL();$('goal').hidden=!GOAL()};
const spawn=first=>{const m=MAPS[S.map];if(!m.mon||S.ch<5||wild.length>=m.max)return;const g=pick(m.grass);let x,y,k=0;do{const xs=g.map(p=>p[0]),ys=g.map(p=>p[1]);x=Math.min(...xs)+rnd(Math.max(...xs)-Math.min(...xs));y=Math.min(...ys)+rnd(Math.max(...ys)-Math.min(...ys));k++}while(k<40&&(!inP(g,x,y)||!free(m,x,y)||Math.hypot(x-S.x,y-S.y)<150||ents.some(e=>Math.hypot(x-e.x,y-e.y)<70)));if(k>=40)return;
 let t=rnd(m.mon.reduce((a,b)=>a+b[1],0)),no;for(const[n,w]of m.mon){if((t-=w)<0){no=n;break}}
 const d=D[no],lo=m.lv[0],hi=m.lv[1];wild.push({no,lv:d.tt>360?hi+rnd(3):lo+rnd(hi-lo+1),x,y,hx:x,hy:y,g,t:Math.random()*3,vx:0,vy:0,a:first?1:0,fl:1,cd:first?0:1.2});load(mImg(no))};
// ---------- 操作 ----------
let joy=null,target=null;const keys={};
cv.addEventListener('pointerdown',e=>{if(busy)return;joy={id:e.pointerId,x:e.clientX,y:e.clientY,dx:0,dy:0,t:performance.now(),mv:false};target=null;cv.setPointerCapture(e.pointerId)});
cv.addEventListener('pointermove',e=>{if(!joy||e.pointerId!==joy.id)return;const dx=e.clientX-joy.x,dy=e.clientY-joy.y,l=Math.hypot(dx,dy);if(l>12)joy.mv=true;const k=l>54?54/l:1;joy.dx=dx*k;joy.dy=dy*k});
const pu=e=>{if(!joy||e.pointerId!==joy.id)return;if(!joy.mv&&performance.now()-joy.t<350&&!busy){const x=e.clientX/cam.z+cam.x,y=e.clientY/cam.z+cam.y;const h=MAPS[S.map].h;const t=ents.find(q=>q.act&&Math.abs(q.x-x)<h*.55&&y<q.y+16&&y>q.y-h*(q.r||1.2));if(t&&Math.hypot(t.x-S.x,t.y-S.y)<(t.near||70)+30){joy=null;act(t);return}const gx=t?t.x:x,gy=t?t.y+(t.y<S.y?30:-14):y,P=findPath(gx,gy);target=P.length?{P,x:P[P.length-1][0],y:P[P.length-1][1],e:t,n:0}:null}joy=null};
cv.addEventListener('pointerup',pu);cv.addEventListener('pointercancel',()=>joy=null);
addEventListener('keydown',e=>{if(e.target.matches?.('input,textarea'))return;keys[e.key.toLowerCase()]=1;if(['Enter',' ','z','Z'].includes(e.key)){if(!$('dlg').hidden&&$('ch').hidden){next();e.preventDefault()}else if(!busy&&near&&e.target.tagName!=='BUTTON'){act(near);e.preventDefault()}}if((e.key==='Escape'||e.key==='x')&&!busy)menu();if(e.key.startsWith('Arrow'))e.preventDefault()});
addEventListener('keyup',e=>delete keys[e.key.toLowerCase()]);addEventListener('blur',()=>{for(const k in keys)delete keys[k];joy=null});
// 自動找路：14 像素一格的廣度優先搜尋
const G0=14,findPath=(tx,ty)=>{const m=MAPS[S.map],W=97,H=55,ok=(i,j)=>i>=0&&j>=0&&i<W&&j<H&&free(m,i*G0+7,j*G0+7),id=(i,j)=>j*W+i,prev=new Int32Array(W*H).fill(-2),q=[];
 const si=Math.floor(S.x/G0),sj=Math.floor(S.y/G0);let best=-1,bd=1e9;prev[id(si,sj)]=-1;q.push([si,sj]);
 for(let k=0;k<q.length;k++){const[i,j]=q[k],d=Math.hypot(i*G0+7-tx,j*G0+7-ty);if(d<bd){bd=d;best=id(i,j)}if(d<G0*.75)break;for(const[a,b]of[[1,0],[-1,0],[0,1],[0,-1],[1,1],[1,-1],[-1,1],[-1,-1]]){const x=i+a,y=j+b;if(x<0||y<0||x>=W||y>=H||prev[id(x,y)]!==-2||!ok(x,y))continue;if(a&&b&&!(ok(x,j)&&ok(i,y)))continue;prev[id(x,y)]=id(i,j);q.push([x,y])}}
 const P=[];for(let c=best;c>=0&&prev[c]!==-1;c=prev[c])P.unshift([c%W*G0+7,Math.floor(c/W)*G0+7]);
 // 拉直路線
 const line=(a,b)=>{const n=Math.ceil(Math.hypot(b[0]-a[0],b[1]-a[1])/6);for(let i=1;i<n;i++)if(!free(m,a[0]+(b[0]-a[0])*i/n,a[1]+(b[1]-a[1])*i/n))return false;return true};
 const O=[];let cur=[S.x,S.y],i=0;while(i<P.length){let j=P.length-1;while(j>i&&!line(cur,P[j]))j--;O.push(P[j]);cur=P[j];i=j+1}
 if(free(m,tx,ty)&&line(cur,[tx,ty]))O.push([tx,ty]);return O};
const act=async e=>{if(busy)return;busy++;target=null;AU.se('ok');if(e.npc){S.dir=Math.abs(e.x-S.x)>Math.abs(e.y-S.y)?(e.x<S.x?2:3):(e.y<S.y?1:0)}try{await e.act(e)}finally{hush();busy--;refresh();save()}};
$('act').onclick=()=>near&&act(near);$('bm').onclick=()=>{if(!busy)menu()};
// ---------- 更新 ----------
const move=(dt)=>{const m=MAPS[S.map];let x=0,y=0,exact=0;if(joy?.mv){x=joy.dx/54;y=joy.dy/54}
 if(keys.arrowleft||keys.a)x-=1;if(keys.arrowright||keys.d)x+=1;if(keys.arrowup||keys.w)y-=1;if(keys.arrowdown||keys.s)y+=1;
 if(x||y)target=null;else if(target){while(target.P.length>1&&Math.hypot(target.P[0][0]-S.x,target.P[0][1]-S.y)<9)target.P.shift();const dx=target.P[0][0]-S.x,dy=target.P[0][1]-S.y,l=Math.hypot(dx,dy);if((l<8&&target.P.length<2)||(target.e&&Math.hypot(target.e.x-S.x,target.e.y-S.y)<(target.e.near||70)*.8)){const e=target.e;target=null;if(e)act(e)}else{x=dx/l;y=dy/l;exact=1}}
 const l=Math.hypot(x,y);mv=false;if(l<.18)return;if(l>1){x/=l;y/=l}
 if(S.map==='fog'&&y<-.2&&Math.abs(y)>Math.abs(x)){if(!S.f.back){S.f.back=1;event(async()=>{await nar('（不能回頭。回頭會走錯路。）')})}return}
 const sp=(S.map==='fog'?m.h*1.25:m.h*2.3)*dt,ox=S.x,oy=S.y;if(exact){const l=Math.min(sp,Math.hypot(target.P[0][0]-S.x,target.P[0][1]-S.y));S.x+=x*l;S.y+=y*l}else{if(free(m,S.x+x*sp,S.y))S.x+=x*sp;if(free(m,S.x,S.y+y*sp*.86))S.y+=y*sp*.86}
 // 貼著邊緣時順著滑過去
 if(!exact&&Math.hypot(S.x-ox,S.y-oy)<sp*.15)for(const a of[.6,-.6,1.1,-1.1]){const nx=(x*Math.cos(a)-y*Math.sin(a))*sp*.7,ny=(x*Math.sin(a)+y*Math.cos(a))*sp*.7;if(free(m,S.x+nx,S.y+ny)){S.x+=nx;S.y+=ny;break}}
 if(Math.hypot(S.x-ox,S.y-oy)<sp*.1&&target&&++target.n>25)target=null;
 S.dir=Math.abs(x)>Math.abs(y)*1.05?(x<0?2:3):(y<0?1:0);mv=Math.hypot(S.x-ox,S.y-oy)>.05;step+=dt*(mv?1:0);
 if(mv){const t=trail[trail.length-1];if(!t||Math.hypot(t[0]-S.x,t[1]-S.y)>4){trail.push([S.x,S.y]);if(trail.length>40)trail.shift()}}
 for(const e of m.exit||[]){const[a,b,c,d]=e.r;if(S.x>a&&S.x<c&&S.y>b&&S.y<d){const w=e.need?.();if(w||!e.to){if(!e.said){e.said=1;S.x=ox;S.y=oy;event(()=>nar(w));setTimeout(()=>e.said=0,2500)}else{S.x=ox;S.y=oy}}else go(e.to,...e.at);return}}
 TRIG[S.map]?.()};
const event=async f=>{if(busy)return;busy++;joy=null;target=null;mv=false;try{await f()}finally{hush();busy--;refresh();save()}};
const upd=dt=>{if(!busy){S.play+=dt;move(dt);
 near=null;let b=1e9;for(const e of ents){if(!e.act)continue;const d=Math.hypot(e.x-S.x,(e.y-S.y)*1.2);if(d<(e.near||70)&&d<b){b=d;near=e}}
 const a=$('act');a.hidden=!near;if(near&&a.textContent!==near.lb)a.textContent=near.lb;
 spawnT+=dt;if(spawnT>5){spawnT=0;spawn()}
 const h=MAPS[S.map].h;for(const w of wild){w.a=Math.min(1,w.a+dt*2);w.t-=dt;w.cd-=dt;const d=Math.hypot(w.x-S.x,w.y-S.y);if(w.t<0){w.t=1+Math.random()*2.5;const r=Math.random()<.45;const an=Math.random()*6.3;w.vx=r?0:Math.cos(an)*h*.3;w.vy=r?0:Math.sin(an)*h*.2}
  const nx=w.x+w.vx*dt,ny=w.y+w.vy*dt;if(inP(w.g,nx,ny)){w.x=nx;w.y=ny}else w.t=0;if(w.vx)w.fl=w.vx<0?1:-1;
  if(d<h*.42&&w.cd<=0){wild=wild.filter(q=>q!==w);meet(w);break}}}
 else{$('act').hidden=true}};
const meet=w=>event(async()=>{AU.se('find');const r=await battle({foe:[make(w.no,w.lv)]});for(const q of wild)q.cd=Math.max(q.cd,1.6);if(r==='lose')await lost()});
// ---------- 繪圖 ----------
const fogs=Array.from({length:9},(_,i)=>({x:Math.random(),y:Math.random(),r:.35+Math.random()*.4,s:.01+Math.random()*.02}));
const spr=(im,x,y,h,sx,sy,sw,sh,fl)=>{const w=h*sw/sh;cx.save();cx.translate(x,y);if(fl)cx.scale(-1,1);cx.drawImage(im,sx,sy,sw,sh,-w/2,-h,w,h);cx.restore()};
const shd=(x,y,r)=>{cx.fillStyle='rgba(30,40,20,.3)';cx.beginPath();cx.ellipse(x,y,r,r*.36,0,0,7);cx.fill()};
const draw=t=>{const dp=Math.min(devicePixelRatio||1,2),W=cv.clientWidth,H=cv.clientHeight;if(cv.width!==Math.round(W*dp)||cv.height!==Math.round(H*dp)){cv.width=Math.round(W*dp);cv.height=Math.round(H*dp)}
 const m=MAPS[S.map],bg=got(`img/map_${S.map}.webp`);if(!bg)return;const z=Math.max(W/1344,H/756,64/m.h);cam.z=z;const tx=clamp(S.x-W/z/2,0,Math.max(0,1344-W/z)),t0=S.y-m.h*.4-H/z*(H>W?.44:.5),tyy=m.tint?t0:clamp(t0,0,Math.max(0,756-H/z));cam.x=tx;cam.y=tyy;
 if(m.tint){cx.setTransform(1,0,0,1,0,0);cx.fillStyle='#8e9c8c';cx.fillRect(0,0,cv.width,cv.height)}cx.setTransform(dp*z,0,0,dp*z,-tx*dp*z,-tyy*dp*z);cx.imageSmoothingQuality='high';cx.drawImage(bg,0,0,1344,756);if(m.tint)for(const[a,b]of[[0,200],[756,620]]){const g=cx.createLinearGradient(0,a,0,b);g.addColorStop(0,'#8e9c8c');g.addColorStop(1,'#8e9c8c00');cx.fillStyle=g;cx.fillRect(-9,Math.min(a,b)-1,1362,Math.abs(a-b)+2)}
 const L=[];const hs=got(S.map==='fog'?'img/walk_kid.webp':'img/walk_hero.webp');if(!S.f.hide)L.push([S.y,()=>{shd(S.x,S.y,m.h*.24);if(hs){const f=mv?Math.floor(step*7)%4:0;spr(hs,S.x,S.y+m.h*.03,m.h*1.07*(S.map==='fog'?.95:1),f*256,S.dir*256,256,256)}}]);
 for(const e of ents)L.push([e.y,()=>{const im=e.im&&got(e.im);if(!im)return;const h=m.h*(e.r||1);if(!e.flat)shd(e.x,e.y,h*.22);const br=e.npc?1+Math.sin(t/700+e.x)*.008:1;spr(im,e.x,e.y+h*.02,h*br,0,0,im.width,im.height,e.fl);if(e.mk){cx.font=`700 ${m.h*.34}px "Noto Sans TC",sans-serif`;cx.textAlign='center';cx.lineWidth=5;cx.strokeStyle='#3a2a1c';cx.fillStyle='#ffd75e';const y=e.y-h*1.06+Math.sin(t/260)*4;cx.strokeText(e.mk,e.x,y);cx.fillText(e.mk,e.x,y)}}]);
 for(const w of wild)L.push([w.y,()=>{const im=got(mImg(w.no));if(!im)return;const h=m.h*(D[w.no].tt>360?.86:.66),hop=(w.vx||w.vy)?Math.abs(Math.sin(t/130))*5:0;cx.globalAlpha=w.a;shd(w.x,w.y,h*.3);spr(im,w.x,w.y-hop+3,h,0,0,im.width,im.height,w.fl<0);cx.globalAlpha=1}]);
 const p=S.party[0];if(p&&S.map!=='fog'&&!S.f.hide&&trail.length>8){const q=trail[Math.max(0,trail.length-Math.round(m.h/4.5))],im=got(mImg(p.no));if(im&&Math.hypot(q[0]-S.x,q[1]-S.y)>m.h*.2){const h=m.h*.58,hop=mv?Math.abs(Math.sin(step*11))*4:0;L.push([q[1]-.5,()=>{shd(q[0],q[1],h*.3);spr(im,q[0],q[1]-hop+2,h,0,0,im.width,im.height,q[0]<S.x-4)}])}}
 L.sort((a,b)=>a[0]-b[0]).forEach(l=>l[1]());
 if(S.ch>1)for(const e of m.exit||[])if(e.lb){const d=Math.hypot(e.p[0]-S.x,e.p[1]-S.y);cx.globalAlpha=clamp(1.7-d/330,0,1);cx.font='700 17px "Noto Sans TC",sans-serif';cx.textAlign='center';cx.textBaseline='middle';const w=cx.measureText(e.lb).width+22;cx.fillStyle='#fbf4e2f0';cx.strokeStyle='#8a5a33';cx.lineWidth=2;cx.beginPath();cx.roundRect(e.p[0]-w/2,e.p[1]-14,w,28,8);cx.fill();cx.stroke();cx.fillStyle='#3a2a1c';cx.fillText(e.lb,e.p[0],e.p[1]+1);cx.textBaseline='alphabetic';cx.globalAlpha=1}
 if(target&&!target.e){cx.strokeStyle='rgba(255,240,170,.9)';cx.lineWidth=3;cx.beginPath();cx.ellipse(target.x,target.y,12+Math.sin(t/120)*3,6,0,0,7);cx.stroke()}
 if(dusk){cx.globalCompositeOperation='multiply';cx.fillStyle='rgba(255,168,112,.75)';cx.fillRect(0,0,1344,756);cx.globalCompositeOperation='source-over'}
 cx.setTransform(dp,0,0,dp,0,0);
 if(m.tint==='fog'){cx.fillStyle='rgba(104,122,136,.42)';cx.fillRect(0,0,W,H);const R=Math.max(W,H);for(const f of fogs){f.x+=f.s*.016;if(f.x>1.5)f.x=-.5;const x=f.x*W,y=f.y*H,r=f.r*R,g=cx.createRadialGradient(x,y,0,x,y,r);g.addColorStop(0,'rgba(226,232,236,.2)');g.addColorStop(1,'rgba(226,232,236,0)');cx.fillStyle=g;cx.fillRect(x-r,y-r,r*2,r*2)}const px=(S.x-tx)*z,py=(S.y-m.h*.45-tyy)*z,g=cx.createRadialGradient(px,py,m.h*z*1.1,px,py,R*.62);g.addColorStop(0,'rgba(200,210,216,0)');g.addColorStop(1,'rgba(200,210,216,.92)');cx.fillStyle=g;cx.fillRect(0,0,W,H);if(hs){cx.save();cx.translate(-tx*z,-tyy*z);cx.scale(z,z);cx.globalAlpha=.72;spr(hs,S.x,S.y+m.h*.03,m.h*1.02,(mv?Math.floor(step*7)%4:0)*256,S.dir*256,256,256);cx.restore()}}
 if(joy?.mv){cx.fillStyle='rgba(255,255,255,.22)';cx.strokeStyle='rgba(255,255,255,.6)';cx.lineWidth=2;cx.beginPath();cx.arc(joy.x,joy.y,54,0,7);cx.fill();cx.stroke();cx.fillStyle='rgba(255,255,255,.75)';cx.beginPath();cx.arc(joy.x+joy.dx,joy.y+joy.dy,24,0,7);cx.fill()}};
const loop=t=>{const dt=Math.min(.05,(t-lastT)/1000)*(window.__SP||1);lastT=t;if($('ti').hidden){upd(dt);if($('bt').hidden&&$('cg').hidden)draw(t)}requestAnimationFrame(loop)};
