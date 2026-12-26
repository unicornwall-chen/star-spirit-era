// ---------- 戰鬥 ----------
const SM=n=>n>=0?(2+n)/2:2/(2-n),AM=n=>n>=0?(3+n)/3:3/(3-n);
const eff=(t,d)=>{let k=1;for(const x of D[d].ty)k*=C[t][x];return k>=4?3:k<=.25?.33:k};
const xpGain=(foe,m)=>Math.max(3,Math.floor(D[foe.no].tt/5*foe.lv/5*((2*foe.lv+10)/(foe.lv+m.lv+10))**2.5));
let B=null;
const msg=async(t,w=780)=>{$('bmsg').textContent=t;$('bc').innerHTML='';const p=sleep(S.opt.spd===2?w*.55:w);let k;const q=new Promise(r=>{k=r;$('bmsg').onclick=()=>r()});await Promise.race([p,q])};
const card=(el,m,me)=>{const h=mx(m);$(el).innerHTML=`<div class="r"><b>${esc(nm(m))}</b><span>Lv.${m.lv}</span></div><div class="r"><span>${D[m.no].ty.map(ty).join('')}</span>${m.st?`<span class="stt">${STN[m.st]}</span>`:''}${me?`<span>${m.hp}／${h}</span>`:S.caught[m.no]&&!B?.tr?'<span title="已結伴">★</span>':''}</div>${hpBar(m.hp,h)}${me?`<div class="bar xp"><i style="width:${clamp((m.xp-m.lv**3)/((m.lv+1)**3-m.lv**3)*100,0,100)}%"></i></div>`:''}`};
const cards=()=>{card('fc',B.foe);card('mc',B.me,1)};
const setMon=async(el,m)=>{const e=$(el),i=e.firstElementChild;await load(mImg(m.no));i.src=mImg(m.no);e.className='mo in idle';await sleep(40);e.className='mo idle';AU.cry(m.no);await sleep(300)};
const fx=async(t,el)=>{const f=$('fx'),r=$(el).getBoundingClientRect(),k=1.35;await load(`img/fx${t}.webp`);f.src=`img/fx${t}.webp`;f.style.cssText=`width:${r.width*k}px;height:${r.width*k}px;left:${r.left+r.width/2-r.width*k/2}px;top:${r.top+r.height/2-r.width*k/2}px`;f.classList.remove('go');f.offsetWidth;f.classList.add('go');await sleep(300)};
const cls=async(el,c,ms)=>{$(el).classList.add(c);await sleep(ms);$(el).classList.remove(c)};
const newSt=()=>({atk:0,matk:0,def:0,res:0,spd:0,acc:0});
const bst=(m,b,k)=>{const s=stats(m),i={atk:1,matk:2,def:3,res:4,spd:5}[k];let v=s[i]*SM(b[k]);if(k==='spd'&&m.st==='par')v*=.5;return v};
const dmg=(a,ab,d,db,v,crit,r)=>{const p=v.c==='p',A=bst(a,ab,p?'atk':'matk'),F=bst(d,db,p?'def':'res'),st=D[a.no].ty.includes(v.t)?1.5:1;let x=((2*a.lv/5+2)*v.w*A/F/85+2)*st*eff(v.t,d.no)*(crit?1.5:1)*r;if(p&&a.st==='brn')x*=.5;return Math.max(1,Math.floor(x))};
const STR={atk:'物攻',matk:'法攻',def:'物防',res:'法防',spd:'速度',acc:'命中'};
const stage=async(me,k,n)=>{const b=me?B.mb:B.fb,m=me?B.me:B.foe;const o=b[k];b[k]=clamp(o+n,-4,4);AU.se(n>0?'buff':'down');await msg(o===b[k]?`${nm(m)}的${STR[k]}不能再${n>0?'提高':'降低'}了。`:`${nm(m)}的${STR[k]}${Math.abs(n)>1?'大幅':''}${n>0?'提高':'降低'}了！`,620)};
const inflict=async(me,s)=>{const m=me?B.me:B.foe;if(m.st){await msg('可是沒有效果。',600);return}m.st=s;if(s==='slp')m.sl=1+rnd(3);cards();await msg({brn:`${nm(m)}被灼傷了！`,par:`${nm(m)}麻痺了，可能會動不了！`,slp:`${nm(m)}睡著了。`}[s])};
const useMove=async(me,slot)=>{const a=me?B.me:B.foe,d=me?B.foe:B.me,ab=me?B.mb:B.fb,db=me?B.fb:B.mb,ae=me?'mm':'fm',de=me?'fm':'mm';if(a.hp<=0||d.hp<=0)return;const who=(me?'':B.tr?B.tr.n+'的':'野生的')+nm(a);
 if(a.st==='slp'){if(a.sl-->0){await msg(`${who}睡得很熟。`);return}a.st=0;cards();await msg(`${who}醒過來了！`)}
 if(a.st==='par'&&Math.random()<.22){await msg(`${who}身體麻麻的，動不了！`);return}
 const w=a.mv[slot],v=w?M[w[0]]:{n:'掙扎',t:D[a.no].ty[0],c:'p',w:30,a:100,k:'x'};if(w&&w[1]>0)w[1]--;
 await msg(`${who}使出了${v.n}！`,640);
 if(v.a&&v.k!=='buff'&&v.k!=='heal'&&Math.random()*100>v.a*AM(ab.acc)){await msg('可是沒有打中。',620);return}
 if(v.c!=='s'){await cls(ae,'lunge',190);const e=eff(v.t,d.no),cr=Math.random()<.042;let x=dmg(a,ab,d,db,v,cr,.85+Math.random()*.15);if(!me&&S.opt.story)x=Math.max(1,Math.floor(x*.7));
  await fx(v.t,de);AU.se(e>1?'sup':e<1?'weak':'hit');d.hp=Math.max(0,d.hp-x);cards();await cls(de,'hurt',170);await sleep(330);
  if(cr)await msg('擊中要害！',560);if(e>1)await msg('效果絕佳！',620);else if(e<1)await msg('效果不太好……',620);
  if(d.hp>0&&(v.k==='p2'||v.k==='m2')&&Math.random()<.15)await stage(!me,v.k==='p2'?'def':'res',-1)}
 else if(v.k==='buff'){await fx(7,ae);await stage(me,D[a.no].ph?'atk':'matk',1)}
 else if(v.k==='heal'){const h=mx(a);if(a.hp>=h){await msg('體力已經是滿的了。',600);return}a.hp=Math.min(h,a.hp+Math.floor(h*.4));AU.se('heal');cards();await msg(`${who}恢復了體力！`,700)}
 else if(v.k==='debuff'){await fx(v.t,de);await stage(!me,'def',-1);await stage(!me,'res',-1)}
 else if(v.k==='ctrl'){await fx(v.t,de);if(['brn','par','slp'].includes(v.e))await inflict(!me,v.e);else if(v.e==='spd2')await stage(!me,'spd',-2);else if(v.e==='atk'){await stage(!me,'atk',-1);await stage(!me,'matk',-1)}else await stage(!me,'acc',-1)}};
const foeMove=()=>{const f=B.foe,L=f.mv.map((w,i)=>({i,v:M[w[0]],p:w[1]})).filter(x=>x.p>0);if(!L.length)return -1;const sc=L.map(({v})=>{if(v.c!=='s')return dmg(f,B.fb,B.me,B.mb,v,0,.92)*(v.a/100)*(B.tr?1.2:1);const b=B.me.hp*.16;if(v.k==='heal')return f.hp<mx(f)*.45?b*2.2:0;if(v.k==='ctrl')return ['brn','par','slp'].includes(v.e)&&B.me.st?0:b;return B.fs>1?b*.3:b});B.fs=(B.fs||0)+1;if(!B.tr&&Math.random()<.35)return pick(L).i;let s=0;sc.forEach(x=>s+=x*x);let r=Math.random()*s;for(let i=0;i<L.length;i++)if((r-=sc[i]*sc[i])<=0)return L[i].i;return L[0].i};
const chance=(m,ball=1)=>{const h=m.hp/mx(m);return clamp((3-2*h)/3*D[m.no].r*ball*(m.st?1.5:1)/255+B.pity,0,1)};
const throwOrb=async()=>{const o=$('ob'),f=$('fm').getBoundingClientRect(),me=$('mm').getBoundingClientRect(),m=B.foe;S.bag.orb--;$('bmsg').textContent='丟出了星露球！';$('bc').innerHTML='';AU.se('thr');o.className='';o.style.transition='none';o.style.left=me.left+me.width/2+'px';o.style.top=me.top+'px';o.hidden=false;o.offsetWidth;o.style.transition='';o.style.left=f.left+f.width/2-32+'px';o.style.top=f.top+f.height*.3+'px';await sleep(520);$('fm').classList.add('in');AU.se('find');await sleep(320);o.style.top=f.bottom-58+'px';await sleep(520);
 const p=B.sure?1:chance(m),ok=Math.random()<p,n=ok?3:Math.random()<p+.2?2:1;for(let i=0;i<n;i++){o.classList.add('sh');AU.se('shk');await sleep(520);o.classList.remove('sh');await sleep(260)}
 if(!ok){o.hidden=true;$('fm').className='mo idle';AU.cry(m.no);B.pity+=.05;await msg(n>1?'只差一點點！牠還沒準備好。':'牠跑出來了！牠還不想走。',1100);return false}
 $('bmsg').textContent='球停下來了。';await holdCall(`叫牠的名字\n「${D[m.no].n}」`);AU.se('got');await msg(`${D[m.no].n}回應了你！`,1500);o.hidden=true;return true};
const learnMoves=async(m,from)=>{for(const[l,id]of D[m.no].L){if(l<=from||l>m.lv||m.mv.some(v=>v[0]===id))continue;if(m.mv.length<4){m.mv.push([id,M[id].pp]);AU.se('up');await msg(`${nm(m)}學會了${M[id].n}！`,1100)}else{await msg(`${nm(m)}想學${M[id].n}。`,900);const i=await grid(m.mv.map(v=>({h:`換掉 ${M[v[0]].n}`,s:mvs(M[v[0]])})).concat({h:'不學',s:mvs(M[id])+'（新招式）'}));if(i<m.mv.length){const o=M[m.mv[i][0]].n;m.mv[i]=[id,M[id].pp];await msg(`忘記了${o}，學會了${M[id].n}！`,1200)}}}};
const mvs=v=>`${T[v.t]}・${v.w?'威力 '+v.w:'變化'}`;
const addXp=async(m,x,show)=>{m.xp+=x;while(m.lv<100&&m.xp>=(m.lv+1)**3){const o=stats(m),f=m.lv;m.lv++;const n=stats(m);m.hp=Math.min(n[0],m.hp+n[0]-o[0]);if(B&&m===B.me)cards();AU.se('up');await msg(`${nm(m)}升到 ${m.lv} 級！體力 +${n[0]-o[0]}，速度 +${n[5]-o[5]}`,1250);await learnMoves(m,f);m.evq=1}if(show&&B)cards()};
const award=async f=>{const live=S.party.filter(m=>m.hp>0);for(const m of S.party){if(m.hp<=0)continue;const full=B.used.has(m.id),x=Math.floor(xpGain(f,m)*(full?1:.6)*(B.tr?1.5:1));m.bond=Math.min(100,m.bond+(full?2:1));if(m===B.me)await msg(`${nm(m)}得到 ${x} 點經驗！`,800);await addXp(m,x,m===B.me)}if(live.length>1)await msg('隊伍裡的夥伴也得到了經驗。',700)};
const grid=a=>new Promise(r=>{$('bc').innerHTML=a.map((b,i)=>`<button data-i="${i}" class="${b.c||''}" ${b.off?'disabled':''} ${b.st?`style="${b.st}"`:''}><span>${b.i||''}${esc(b.h)}</span>${b.s?`<small>${b.s}</small>`:''}</button>`).join('');$('bc').onclick=e=>{const b=e.target.closest('[data-i]');if(b){AU.se('tap');r(+b.dataset.i)}}});
const pickMon=(title,ok,cancel=true)=>new Promise(r=>{panel(title,`<div class="g">${S.party.map((m,i)=>monCard(m,i)).join('')}</div>`,b=>{const i=+b.dataset.i;const w=ok(S.party[i],i);if(w){toast(w);return}closeP();r(i)},()=>r(-1),cancel)});
const askAct=async()=>{for(;;){const low=B.me.st||B.me.hp<mx(B.me)*.5,can=!B.called&&low;$('bmsg').textContent=B.tut&&!B.tr?(B.foe.hp>mx(B.foe)*.55?'卡魯：先用招式，讓牠的體力少一點。':'卡魯：就是現在，打開背包丟星露球！'):`${nm(B.me)}要怎麼做？`;
 const a=await grid([{h:'招式',c:'c1 pri'},{h:'背包',c:'c1'},{h:'星靈',c:'c1'},can?{h:'呼喚名字',c:'c1',s:'解除異常、恢復體力'}:{h:B.tr?'不能逃跑':'逃跑',c:'c1',off:!!B.tr||B.tut}].concat(can&&!B.tr&&!B.tut?[{h:'逃跑',c:'c1'}]:[]));
 if(a===0){if(!B.me.mv.some(v=>v[1]>0))return{t:'m',i:-1};const i=await grid(B.me.mv.map(w=>{const v=M[w[0]],e=v.w?eff(v.t,B.foe.no):1;return{h:v.n,i:ty(v.t)+' ',s:`${v.w?'威力 '+v.w:'變化'}　剩 ${w[1]} 次${e>1?' <b class="good">▲絕佳</b>':e<1?' <b class="bad">▼不佳</b>':''}`,off:w[1]<=0}}).concat({h:'返回',c:'c1 full'}));if(i<B.me.mv.length)return{t:'m',i}}
 else if(a===1){const r=await new Promise(res=>{const L=[['orb','星露球','等牠體力少一點再丟，比較容易成功。',!!B.tr],['potion','星果回復藥','恢復 30 點體力。'],['cure','晨露解毒劑','解除灼傷、麻痺、睡眠。'],['soup','梅花星靈湯','體力全滿，異常全消。']];panel('背包',L.map(([k,n,d,x])=>`<div class="it"><img src="img/it_${k}.webp" alt=""><div><b>${n} × ${S.bag[k]}</b><p>${x?'這是別人的夥伴，不能丟。':d}</p></div><button data-k="${k}" ${S.bag[k]&&!x?'':'disabled'}>使用</button></div>`).join(''),b=>{closeP();res(b.dataset.k)},()=>res(null))});if(r==='orb')return{t:'orb'};if(r){const i=await pickMon('要給誰用？',m=>itemNo(r,m));if(i>=0)return{t:'item',k:r,i}}}
 else if(a===2){const i=await pickMon('換誰上場？',m=>m===B.me?'牠已經在場上了。':m.hp<=0?'牠需要休息。':'');if(i>=0)return{t:'sw',i}}
 else if(a===3&&can){B.called=1;await holdCall(`呼喚\n「${nm(B.me)}」`);B.me.st=0;const h=Math.floor(mx(B.me)*(.1+.15*Math.min(1,B.me.bond/40)));B.me.hp=Math.min(mx(B.me),B.me.hp+h);AU.se('heal');cards();await msg(`${nm(B.me)}聽見了你的聲音！體力恢復 ${h}。`,1200)}
 else return{t:'run'}}};
const itemNo=(k,m)=>k==='potion'?(m.hp<=0?'牠需要到梅花婆婆那裡休息。':m.hp>=mx(m)?'牠的體力是滿的。':''):k==='cure'?(m.st?'':'牠沒有異常狀態。'):(m.hp<=0?'牠需要到梅花婆婆那裡休息。':m.hp>=mx(m)&&!m.st?'牠現在很好。':'');
const useItem=(k,m)=>{S.bag[k]--;m.bond=Math.min(100,m.bond+1);AU.se('heal');if(k==='potion')m.hp=Math.min(mx(m),m.hp+30);else if(k==='cure')m.st=0;else{m.hp=mx(m);m.st=0}};
const swap=async i=>{const m=S.party[i];$('mm').classList.add('gone');await sleep(260);B.me=m;B.mb=newSt();B.used.add(m.id);cards();await setMon('mm',m);await msg(`去吧，${nm(m)}！`,600)};
const battle=async o=>{busy++;const lead=S.party.find(m=>m.hp>0);if(!lead){busy--;return'lose'}
 B={foes:o.foe,foe:o.foe[0],me:lead,mb:newSt(),fb:newSt(),tr:o.tr,used:new Set([lead.id]),pity:0,tut:o.tut,sure:o.tut,called:0};let res=null;const old=MAPS[S.map].bgm;
 AU.play(o.tr?'rival':'battle');$('fade').style.background='#fff8e0';await fade(true);$('bt').hidden=false;$('hud').hidden=true;$('fm').className=$('mm').className='mo in';$('bc').innerHTML='';$('bmsg').textContent='';$('ob').hidden=true;cards();see(B.foe.no);await fade(false);$('fade').style.background='';
 await setMon('fm',B.foe);await msg(o.tr?`${o.tr.n}派出了${nm(B.foe)}！`:`野生的${nm(B.foe)}出現了！`,1000);await setMon('mm',B.me);await msg(`去吧，${nm(B.me)}！`,650);
 while(!res){const a=await askAct(),fi=foeMove();
  if(a.t==='run'){const p=bst(B.me,B.mb,'spd')/bst(B.foe,B.fb,'spd')*.6+.35;if(Math.random()<p){AU.se('run');await msg('順利離開了。',800);res='run';break}await msg('被攔下來了！',800)}
  else if(a.t==='orb'){if(await throwOrb()){res='catch';break}}
  else if(a.t==='item'){const m=S.party[a.i];useItem(a.k,m);cards();await msg(`${nm(m)}用了${{potion:'星果回復藥',cure:'晨露解毒劑',soup:'梅花星靈湯'}[a.k]}。`,900)}
  else if(a.t==='sw')await swap(a.i);
  if(a.t==='m'){const pv=i=>i>=0,q=(m,i)=>pv(i)&&M[m.mv[i][0]].k==='prio'?1:0,pm=q(B.me,a.i),pf=q(B.foe,fi),sm=bst(B.me,B.mb,'spd'),sf=bst(B.foe,B.fb,'spd'),first=pm!==pf?pm>pf:sm===sf?Math.random()<.5:sm>sf;if(first){await useMove(true,a.i);await useMove(false,fi)}else{await useMove(false,fi);await useMove(true,a.i)}}
  else await useMove(false,fi);
  for(const me of[true,false]){const m=me?B.me:B.foe;if(m.hp>0&&m.st==='brn'){m.hp=Math.max(0,m.hp-Math.max(1,Math.floor(mx(m)/14)));cards();await msg(`${nm(m)}因為灼傷有點痛。`,620)}}
  if(B.foe.hp<=0){if(B.tut){B.foe.hp=1;cards();await msg('卡魯：差一點就太用力了！現在丟球。',1200);continue}AU.se('faint');$('fm').classList.add('gone');await msg(`${B.tr?nm(B.foe)+'沒有力氣了。':`野生的${nm(B.foe)}跑回草叢裡了。`}`,1000);await award(B.foe);const n=B.foes.findIndex(f=>f.hp>0);if(n<0){res='win';break}B.foe=B.foes[n];B.fb=newSt();see(B.foe.no);cards();await setMon('fm',B.foe);await msg(`${B.tr.n}派出了${nm(B.foe)}！`)}
  if(B.me.hp<=0){AU.se('faint');$('mm').classList.add('gone');B.me.st=0;await msg(`${nm(B.me)}累倒了，先回來休息。`,1100);if(!S.party.some(m=>m.hp>0)){res='lose';break}const i=await pickMon('換誰上場？',m=>m.hp<=0?'牠需要休息。':'',false);await swap(i)}}
 if(res==='win'){const c=B.foes.reduce((a,f)=>a+f.lv*(B.tr?20:4),0);S.coin+=c;AU.se('got');await msg(`獲得 ${c} 枚星幣。`,900)}
 let cat=null;if(res==='catch'){cat=B.foe;await award(cat)}
 await fade(true);$('bt').hidden=true;$('ob').hidden=true;$('hud').hidden=false;AU.play(old);B=null;S.party.forEach(m=>{if(m.st==='slp')m.st=0});await fade(false);
 if(cat)await caught(cat);
 for(const m of S.party)if(m.evq){m.evq=0;if(m.hp>0&&D[m.no].to&&m.lv>=D[m.no].ev&&!m.noev)await evolve(m)}
 busy--;return res};
const caught=async m=>{const neu=!S.caught[m.no];own(m.no);m.bond=5;m.st=0;S.f.catches=(S.f.catches||0)+1;m.nick=await askName(m,neu);
 if(S.party.length<6){S.party.push(m);toast(`${nm(m)}加入了隊伍`)}else{const i=await new Promise(r=>panel('隊伍已經有 6 隻了',`<p>${esc(nm(m))}要去哪裡？</p><div class="row"><button class="pri" data-r="1">送去星靈牧場</button></div><p>或是跟隊伍裡的一隻交換：</p><div class="g">${S.party.map((q,i)=>monCard(q,i)).join('')}</div>`,b=>{closeP();r(b.dataset.r?-1:+b.dataset.i)},()=>r(-1)));if(i<0){heal(m);S.ranch.push(m);toast(`${nm(m)}去了星靈牧場`)}else{const o=S.party[i];S.party[i]=m;heal(o);S.ranch.push(o);toast(`${nm(o)}去了星靈牧場`)}}};
const askName=(m,neu)=>new Promise(r=>{const n=D[m.no].n;panel(neu?'新的夥伴':'又遇見了',`<div class="big"><img src="${mImg(m.no)}" alt=""><div><h3>${n}</h3><p>${D[m.no].ty.map(ty).join('')} ${D[m.no].ty.map(t=>T[t]).join('・')}　Lv.${m.lv}</p><p>${D[m.no].lo}</p></div></div><p style="margin:10px 0 4px"><label for="ni">要替牠取名字嗎？可以不取。</label></p><input id="ni" maxlength="6" placeholder="${n}" autocomplete="off"><p><button class="pri" data-ok="1" style="width:100%">決定了</button></p>`,()=>{const v=$('ni').value.trim().slice(0,6);closeP();r(v===n?'':v)},()=>r(''))});
const evolve=async(m,force)=>{busy++;const e=$('ev'),[im,p,b]=e.children,o=nm(m),to=D[m.no].to;let stop=false;await load(mImg(to));im.src=mImg(m.no);im.className='';p.textContent=`咦？${o}的樣子……`;b.hidden=false;b.onclick=()=>stop=true;e.hidden=false;AU.play('story');await sleep(1500);im.className='fl';AU.se('evo');for(let i=0;i<14&&!stop;i++)await sleep(220);b.hidden=true;im.className='';
 if(stop){m.noev=1;p.textContent=`${o}停下來了，牠願意再等等。之後可以在隊伍畫面讓牠進化。`;await sleep(2200)}else{const f=stats(m)[0];m.no=to;m.noev=0;m.hp=Math.max(1,m.hp+stats(m)[0]-f);own(to);im.src=mImg(to);AU.cry(to);AU.se('got');p.textContent=`恭喜！${o}進化成${D[to].n}了！`;m.bond=Math.min(100,m.bond+5);await sleep(2600)}
 e.hidden=true;AU.play(MAPS[S.map].bgm);busy--};
const lost=async()=>{await fade(true,'夥伴們都累了。\n你抱著牠們，跑回梅花婆婆那裡。');await sleep(1600);healAll();const[m,x,y]=S.heal;await setMap(m,x,y,0);await fade(false);await say('meihua','先別說話，把湯喝完。輸了沒關係，跑回來了就好。','calm');AU.se('heal');await nar('【夥伴們的體力都恢復了。】');hush()};
