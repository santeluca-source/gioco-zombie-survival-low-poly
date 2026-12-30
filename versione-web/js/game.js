// Regole di gioco: stato, inventario, corpo, combattimento, nemici, tempo, fattoria
let S=null,P=null,paused=true,running=false,ui=null; // P=S.p
const PARTS={testa:['Testa',35],torace:['Torace',85],braccioS:['Braccio sx',60],braccioD:['Braccio dx',60],gambaS:['Gamba sx',65],gambaD:['Gamba dx',65]};
const newBody=()=>{const b={};for(const k in PARTS)b[k]={hp:PARTS[k][1],bleed:0,bite:0,frac:0,dirty:0};return b};
const grid=(w,h)=>({w,h,items:[]});
let UID=Date.now()%1e9;
const mk=(id,n=1,st)=>{const it=ITEMS[id],o={id,n,x:0,y:0,r:0,k:++UID};const s={...(st||{})};if(it.gun){s.dur??=100;s.ammo??=0;s.mods??={}}else if(it.melee){s.dur??=100;s.mods??={}}if(it.water&&s.water===undefined)s.water=it.water;if(it.uses)s.uses??=it.uses;if(Object.keys(s).length)o.st=s;return o};
function newGame(){
  if(S)for(const s of [...S.structs])delStruct(s);
  S={v:1,t:9,day0:1,nid:1,p:null,cont:{},stores:{},structs:[],sh:{},cut:{},picked:{},clear:{},sk:{},q:{done:[],c:{}},w:{rain:0,to:0,next:22,cloud:.35},log:0,bags:[],drop:null,bless:0,deaths:0,tut:{},beacon:0};
  for(const k in SKILLS)S.sk[k]={l:0,x:0};for(const id in SHELTERS)S.sh[id]={own:false,ups:[],hp:300,gift:0};
  freshPlayer(-52,24);
  const g=mk('coltello');S.eq.mel=mk('mazza');give('benda',2);give('fagioli',1);give('acqua',1);give('stoffa',2);autoplace(S.tas,g);S.eq.testa=mk('berretto');S.eq.zaino=mk('zainetto');S.zai=grid(...ITEMS.zainetto.bag);
  for(const o of INITIAL)addStruct({...o,st:{...o.st}});
  for(const id in SHELTERS)buildShelter(id);
}
function freshPlayer(x,z){S.p=P={x,z,y:groundH(x,z),yaw:.61,body:newBody(),food:80,water:78,energy:92,stam:100,panic:0,inf:0,sick:0,wet:0,pain:0,cold:0,kills:0,born:S.t};S.eq={prim:null,sec:null,mel:null,testa:null,corpo:null,zaino:null};S.tas=grid(...POCKETS);S.zai=null;S.act='mel'}
/* ---------- salvataggio ---------- */
const SKEY='radici-ruggine-1';
function packSave(){const o={...S};o.structs=S.structs.map(({id,t,x,y,z,r,hp,st})=>({id,t,x,y,z,r,hp,st}));return o}
function save(){if(!S||PL_.dead)return false;try{localStorage.setItem(SKEY,JSON.stringify(packSave()));return true}catch(e){return false}}
function loadRaw(){try{return JSON.parse(localStorage.getItem(SKEY))}catch(e){return null}}
function loadGame(o){
  if(S)for(const s of [...S.structs])delStruct(s);
  for(const t of TREES)if(t.cutNow){setTree(t,true);t.cutNow=0}
  const st=o.structs;S=o;S.structs=[];P=S.p;for(const s of st)addStruct(s);for(const id in SHELTERS)buildShelter(id);
  for(const id in S.cut){const t=TREES[id];if(t){setTree(t,false);t.cutNow=1}}for(const id in S.picked){const t=PICK[id];if(t)setTree(t,false)}
}
/* ---------- inventario a griglia ---------- */
const iw=i=>i.r?ITEMS[i.id].h:ITEMS[i.id].w,ih=i=>i.r?ITEMS[i.id].w:ITEMS[i.id].h;
function fits(c,i,x,y,r=i.r){const w=r?ITEMS[i.id].h:ITEMS[i.id].w,h=r?ITEMS[i.id].w:ITEMS[i.id].h;if(x<0||y<0||x+w>c.w||y+h>c.h)return false;for(const o of c.items){if(o===i)continue;if(x<o.x+iw(o)&&x+w>o.x&&y<o.y+ih(o)&&y+h>o.y)return false}return true}
function autoplace(c,i){if(!c)return false;const m=ITEMS[i.id].st;if(m>1&&!(i.st&&i.st.uses))for(const o of c.items)if(o.id===i.id&&o.n<m&&o!==i){const d=Math.min(m-o.n,i.n);o.n+=d;i.n-=d;if(i.n<=0)return true}
  for(const r of[i.r,i.r?0:1])for(let y=0;y<c.h;y++)for(let x=0;x<c.w;x++)if(fits(c,i,x,y,r)){i.x=x;i.y=y;i.r=r;c.items.push(i);return true}return false}
const bags=()=>S.zai?[S.zai,S.tas]:[S.tas];
function give(id,n=1,st){const m=ITEMS[id].st;while(n>0){const k=Math.min(n,m),i=mk(id,k,st);let ok=false;for(const b of bags())if(autoplace(b,i)){ok=true;break}if(!ok){dropItem(i);say('Zaino pieno: '+ITEMS[id].n+' a terra')}n-=k}return true}
const giveItem=i=>{for(const b of bags())if(autoplace(b,i))return true;return false};
function count(id,near){let n=0;for(const b of near?allSrc():bags())for(const i of b.items)if(i.id===id)n+=i.n;return n}
function allSrc(){const a=[...bags()];for(const s of S.structs)if(STRUCTS[s.t].store&&S.stores['st_'+s.id]&&hyp(s.x-P.x,s.z-P.z)<12&&Math.abs(s.y-P.y)<14)a.push(S.stores['st_'+s.id]);for(const id in SH)if(S.stores['sh_'+id]&&hyp(SH[id].x-P.x,SH[id].z-P.z)<14)a.push(S.stores['sh_'+id]);return a}
function take(id,n,near){for(const b of near?allSrc():bags())for(const i of[...b.items])if(i.id===id&&n>0){const d=Math.min(n,i.n);i.n-=d;n-=d;if(i.n<=0)b.items.splice(b.items.indexOf(i),1)}return n<=0}
const canPay=c=>Object.entries(c).every(([k,n])=>count(k,1)>=n),pay=c=>{for(const k in c)take(k,c[k],1)};
function weight(){let w=0;const ad=i=>{if(!i)return;w+=ITEMS[i.id].kg*i.n;if(i.st&&i.st.mods)for(const m of Object.values(i.st.mods))if(m)w+=ITEMS[m].kg};for(const b of bags())b.items.forEach(ad);Object.values(S.eq).forEach(i=>i&&(w+=ITEMS[i.id].kg*(i.st?1:.5)));return w}
const maxW=()=>20+S.sk.forza.l*1.6+(S.eq.zaino?ITEMS[S.eq.zaino.id].carry||0:0)+(S.bless>S.t?6:0);
function dropItem(i){let b=S.bags.find(b=>hyp(b.x-P.x,b.z-P.z)<2&&Math.abs(b.y-P.y)<1);if(!b){b={id:'g'+(++UID),x:P.x+Math.sin(P.yaw)*.7,y:P.y,z:P.z+Math.cos(P.yaw)*.7,c:grid(8,10),t:S.t};S.bags.push(b)}if(!autoplace(b.c,i)){b={id:'g'+(++UID),x:P.x-.6,y:P.y,z:P.z,c:grid(8,10),t:S.t};S.bags.push(b);autoplace(b.c,i)}}
function bagMeshes(){ // sacchi a terra
  const live=new Set();for(const b of[...S.bags]){if(!b.c.items.length&&!(ui&&ui.ext===b.c)){S.bags.splice(S.bags.indexOf(b),1);continue}live.add(b.id);if(!W3.bm[b.id]){const g=new Geo();if(b.big){CTYPE.cassa_mil.g(g);g.box(0,.75,0,.3,.2,.3,0xd8402f)}else{g.sph(0,.2,0,.32,b.body?0x3a78b4:0xa8834f,1,.75,1,1);g.cyl(0,.42,0,.12,.07,.14,b.body?0x2f649a:0x8a6a3e,7);g.torus(0,.37,0,.09,.02,ROPE,Math.PI/2)}const m=mesh(g);m.position.set(b.x,b.y,b.z);scene.add(m);const ia={x:b.x,y:b.y+.3,z:b.z,r:1.9,l:()=>b.big?'Apri la cassa lanciata':b.body?'Fruga il tuo vecchio zaino':'Raccogli da terra',a:()=>ui.openGrid(b.big?'Lancio di rifornimenti':'A terra',b.c)};IA.push(ia);W3.bm[b.id]={m,ia}}}
  for(const k in W3.bm)if(!live.has(k)){scene.remove(W3.bm[k].m);IA.splice(IA.indexOf(W3.bm[k].ia),1);delete W3.bm[k]}}
W3.bm={};
/* ---------- bottino ---------- */
function rollLoot(tbl,n,c){const T0=LOOT[tbl],tot=T0.reduce((a,b)=>a+b[1],0);for(let i=0;i<n;i++){let r=Math.random()*tot,e=T0[0];for(const q of T0){r-=q[1];if(r<=0){e=q;break}}const it=ITEMS[e[0]],o=mk(e[0],Math.min(it.st,irand(e[2],e[3])));if(it.gun){o.st.dur=irand(35,85);o.st.ammo=irand(0,it.gun.mag);if(Math.random()<.3){const ms=Object.values(ITEMS).filter(m=>m.slot&&it.slots.includes(m.slot)&&m.slot!=='runa'&&(!m.only||m.only.includes(it.id)));const m=pick(ms);if(m)o.st.mods[m.slot]=m.id}}else if(it.melee)o.st.dur=irand(45,95);o.hid=1;autoplace(c,o)}}
function getCont(id){let c=S.cont[id];const d=CONT[id];if(!c||S.t-c.t>120&&!c.items.length){c=S.cont[id]={...grid(7,6),t:S.t};rollLoot(d.tbl,irand(d.q[0],d.q[1]),c)}return c}
const contLabel=id=>{const c=S.cont[id];return(c?(c.items.length?'Apri: ':'Vuoto: '):'Fruga: ')+CONT[id].n};
function openCont(id){const n=!S.cont[id],c=getCont(id);if(n){qc('searched');noise(P.x,P.z,5)}sfx('open',.6);ui.openGrid(CONT[id].n,c)}
function openStore(k,n,sz){if(!S.stores[k])S.stores[k]=grid(...sz);sfx('open',.6);ui.openGrid(n,S.stores[k])}
function pickUp(t){if(S.picked[t.id]!==undefined)return;S.picked[t.id]=S.t;setTree(t,false);give(t.k==='pebble'?'pietra':t.k==='stick'?'asse':'funghi',t.k==='shr'?2:1);sfx('pick');float(t.x,t.y+1,t.z,t.k==='pebble'?'+1 pietra':t.k==='stick'?'+1 asse':'+2 funghi','sm')}

/* ---------- abilità e obiettivi ---------- */
const sk=k=>S.sk[k].l;
function xp(k,n){const s=S.sk[k];if(s.l>=10)return;s.x+=n;const need=30*(s.l+1);if(s.x>=need){s.x-=need;s.l++;say(`*${SKILLS[k]}* sale al livello ${s.l}`);sfx('good',.6)}}
function qc(k,n=1){S.q.c[k]=(S.q.c[k]||0)+n;checkQ()}
function checkQ(){for(const q of QUESTS){if(S.q.done.includes(q.id)||(S.q.c[q.k]||0)<q.q)continue;S.q.done.push(q.id);for(const i in q.r)give(i,q.r[i]);sfx('good');caption(`Obiettivo completato: *${q.n}*`);ui&&ui.toastQ(q)}}

/* ---------- statistiche arma ---------- */
function wst(it){const d=ITEMS[it.id],b=d.gun||d.melee,o={...b,zoom:1.25,hip:1,name:d.n};if(!b)return o;for(const s in it.st.mods){const m=it.st.mods[s];if(!m)continue;const k=ITEMS[m].k;for(const p in k){if(p==='ergo')o.ergo=(o.ergo||50)+k[p];else if(p==='zoom'||p==='hip'||p==='bleed'||p==='burn'||p==='slow'||p==='leech'||p==='light')o[p]=k[p];else if(p==='mag')o.mag=Math.round(o.mag*k[p]);else o[p]=(o[p]||1)*k[p]}}return o}
const actW=()=>S.eq[S.act];

/* ---------- corpo e danni ---------- */
const PL_={dead:false,vy:0,ph:0,moving:0,run:0,crouch:0,aim:0,atk:0,atkT:0,rel:0,cd:0,recoil:0,ladder:null,ground:true,hurtT:0,shake:0,invul:0,light:false,adsT:0,step:0,use:null,inside:null,spd:0,jam:false,gas:0};
function armorOf(p){let a=0;if(p==='testa'&&S.eq.testa)a=ITEMS[S.eq.testa.id].arm;if((p==='torace'||p.startsWith('braccio'))&&S.eq.corpo)a=ITEMS[S.eq.corpo.id].arm*(p==='torace'?1:.6);return a}
function hurt(dmg,o={}){if(PL_.dead||PL_.invul>0)return;const r=Math.random(),p=o.part||(r<.1?'testa':r<.42?'torace':r<.6?'braccioS':r<.78?'braccioD':r<.89?'gambaS':'gambaD');const b=P.body[p],a=o.raw?0:armorOf(p);dmg*=1-a;b.hp-=dmg;if(b.hp<0){const x=-b.hp;b.hp=0;if(p!=='torace'&&p!=='testa')P.body.torace.hp-=x*.7}
  if(!o.noBleed&&Math.random()<(o.bullet?.6:.3)*(1-a)){b.bleed=Math.min(3,b.bleed+1);b.dirty=1}if(o.bite&&Math.random()<.16*(1-a)){b.bite=1;if(!P.inf){P.inf=1;caption('Ti ha *morso*. L\'infezione è cominciata: serve un infuso di *Fiordiluna*.')}}if(dmg>22&&Math.random()<.25&&p.match(/braccio|gamba/))b.frac=1;
  P.pain=Math.min(100,P.pain+dmg*1.3);PL_.hurtT=1;PL_.shake=Math.min(1,PL_.shake+dmg*.02);sfx('hurt');PL_.use=null;if(P.body.testa.hp<=0||P.body.torace.hp<=0)die(o.why||'I morti ti hanno raggiunto')}
function die(why){if(PL_.dead)return;PL_.dead=true;PL_.why=why;document.exitPointerLock&&document.exitPointerLock();const b={id:'g'+(++UID),x:P.x,y:supportY(P.x,P.z,P.y+.2),z:P.z,c:grid(10,14),body:1,t:S.t};for(const g of bags())for(const i of g.items)autoplace(b.c,i);for(const k in S.eq)if(S.eq[k]&&k!=='zaino')autoplace(b.c,S.eq[k]);S.bags.push(b);S.deaths++;setTimeout(()=>ui.death(why),1600)}
function respawn(){let id=Object.keys(S.sh).find(k=>S.sh[k].own),x=-52,z=24,y;if(id){const s=SH[id];x=s.spot[0];z=s.spot[2];y=s.spot[1]}const k=S.sk;for(const q in k){k[q].x=0;k[q].l=Math.floor(k[q].l*.6)}freshPlayer(x,z);if(y)P.y=y;S.eq.mel=mk('mazza');S.eq.testa=mk('berretto');give('benda',2);give('acqua',1);give('fagioli',1);Object.assign(PL_,{dead:false,vy:0,ladder:null,hurtT:0,rel:0,atk:0});for(const e of[...EN])if(hyp(e.x-x,e.z-z)<25)EN.splice(EN.indexOf(e),1);save()}
function useMed(it,i){const b=P.body;const worst=f=>Object.keys(b).filter(k=>f(b[k])).sort((a,c)=>f(b[c])-f(b[a]))[0];let ok=false;const bon=1+sk('medicina')*.08;
  if(it==='benda'){const k=worst(q=>q.bleed)||worst(q=>PARTS[Object.keys(b).find(n=>b[n]===q)][1]-q.hp>8?1:0);if(k){b[k].bleed=0;b[k].hp=Math.min(PARTS[k][1],b[k].hp+8*bon);ok=1;say('Bendi: '+PARTS[k][0].toLowerCase())}}
  if(it==='disinf'){for(const k in b)if(b[k].dirty){b[k].dirty=0;ok=1}P.sick=Math.max(0,P.sick-10);ok&&say('Ferite pulite')}
  if(it==='stecca'){const k=worst(q=>q.frac);if(k){b[k].frac=0;b[k].hp=Math.min(PARTS[k][1],b[k].hp+12);ok=1;say('Frattura immobilizzata')}}
  if(it==='dolore'){P.pain=0;P.noPain=S.t+4;ok=1}if(it==='antib'){P.sick=Math.max(0,P.sick-60);P.inf=P.inf?Math.max(1,P.inf-15):0;ok=1;say('Febbre in calo')}
  if(it==='luna'){if(P.inf){P.inf=0;for(const k in b)b[k].bite=0;caption('La *Fiordiluna* spegne l\'infezione.')}P.panic=0;P.sick=0;for(const k in b)b[k].hp=Math.min(PARTS[k][1],b[k].hp+15);sfx('magic');ok=1}
  if(it==='kit'){for(const k in b){b[k].bleed=0;b[k].dirty=0;b[k].hp=Math.min(PARTS[k][1],b[k].hp+22*bon)}ok=1}
  if(!ok){say('Non ti serve ora');return false}xp('medicina',6);sfx('swing',.4);if(i.st&&i.st.uses>1){i.st.uses--;return false}return true}
function eat(i){const d=ITEMS[i.id];if(d.f>0&&P.food>97&&d.s<=0){say('Sei sazio');return false}P.food=clamp(P.food+d.f,0,100);P.water=clamp(P.water+(d.s||0),0,100);if(d.panic)P.panic=clamp(P.panic+d.panic,0,100);if(d.ill&&Math.random()<d.ill*(1-sk('cucina')*.05)){P.sick=Math.min(100,P.sick+30);say('Lo stomaco si ribella…')}sfx(d.f>=(d.s||0)?'eat':'drink');if(d.ret)setTimeout(()=>give(d.ret,1),0);return true}
function useItem(i,c){const d=ITEMS[i.id];let used=false;if(d.med)used=useMed(d.med,i);else if(d.c==='cibo')used=eat(i);else if(i.id==='kit_pulizia'){const w=actW();if(!w||!w.st)return say('Impugna l\'arma da sistemare');w.st.dur=100;PL_.jam=false;used=true;say(ITEMS[w.id].n+' come nuova')}
  if(used){i.n--;if(i.n<=0){const k=c.items.indexOf(i);if(k>=0)c.items.splice(k,1)}}}
function quickUse(kind){const src=bags();const f=kind==='med'?(anyBleed()?['benda','kit_medico']:Object.values(P.body).some(b=>b.frac)?['stecca']:P.inf?['infuso_luna','antibiotici']:['benda','kit_medico']):kind==='food'?['stufato','carne_cotta','patate_forno','frittata','fagioli','pesche','zuppa','cavolo','pomodoro','fragola','carota','cioccolato']:['acqua','pesche','fragola','zuppa'];for(const id of f)for(const b of src){const i=b.items.find(q=>q.id===id);if(i){useItem(i,b);return}}say(kind==='med'?'Niente per curarti':kind==='food'?'Niente da mangiare':'Niente da bere')}
const anyBleed=()=>Object.values(P.body).some(b=>b.bleed);
function survive(h){ // h ore di gioco
  P.food=Math.max(0,P.food-h*2.5);P.water=Math.max(0,P.water-h*(3.6+PL_.run*2));if(!PL_.sleep)P.energy=Math.max(0,P.energy-h*3.4);
  const hr=S.t%24,amb=13+8*Math.cos((hr-14)/24*TAU)-S.w.rain*5-(P.wet/100)*7,warm=(S.eq.corpo?ITEMS[S.eq.corpo.id].warm:0)+(S.eq.testa?ITEMS[S.eq.testa.id].warm:0)+(PL_.inside?6:0)+(PL_.nearFire?14:0)+(S.bless>S.t?4:0);P.cold=clamp((9-amb-warm)*8,0,100);
  if(S.w.rain>.2&&!PL_.inside)P.wet=Math.min(100,P.wet+h*120);else P.wet=Math.max(0,P.wet-h*(PL_.nearFire?160:35));
  if(P.cold>40)P.sick=Math.min(100,P.sick+h*3);else P.sick=Math.max(0,P.sick-h*3);
  const b=P.body;let dr=0;for(const k in b){const q=b[k];if(q.bleed){dr+=q.bleed;q.hp=Math.max(k==='testa'?1:0,q.hp-h*22*q.bleed);b.torace.hp-=h*9*q.bleed}if(q.dirty&&!q.bleed)P.sick=Math.min(100,P.sick+h*2.2)}
  if(P.food<=0||P.water<=0)b.torace.hp-=h*(P.water<=0?7:3.5);if(P.sick>75)b.torace.hp-=h*2.5;
  if(P.inf){P.inf+=h*2.1;if(P.inf>60)b.torace.hp-=h*1.5;if(P.inf>=100)return die('L\'infezione ha vinto')}
  if(!dr&&P.food>30&&P.water>30&&P.sick<50&&P.inf<60)for(const k in b)b[k].hp=Math.min(PARTS[k][1],b[k].hp+h*(PL_.sleep?4.5:1.3)*(P.food>70?1.5:1));
  P.pain=Math.max(0,P.pain-h*28);if(b.torace.hp<=0)die(dr?'Dissanguamento':P.water<=0?'Disidratazione':P.food<=0?'Fame':'Le tue condizioni sono peggiorate')}

/* ---------- eventi sonori per i nemici ---------- */
const EN=[],CORP=[];let hordeT=0;
function noise(x,z,r){for(const e of EN){if(e.dead)continue;const d=hyp(e.x-x,e.z-z);if(d<r&&e.k!=='predone'){if(e.st!=='chase'){e.st='hear';e.tx=x+rand(-2,2);e.tz=z+rand(-2,2);e.mem=12+rand(6)}}else if(d<r&&e.st==='idle'){e.st='alert';e.tx=x;e.tz=z;e.mem=10}}}
const KIND={
  zomb:{n:'Barcollante',hp:100,spd:1.15,dmg:9,s:1,skin:[0x8fb45a,0x9dbd68,0x7fa64e,0xa5b878]},corr:{n:'Corridore',hp:75,spd:4.3,dmg:8,s:.97,skin:[0xb4b85a,0xa8a04e]},
  bruto:{n:'Bruto',hp:520,spd:1.35,dmg:26,s:1.5,skin:[0x6f9450]},urla:{n:'Urlatore',hp:70,spd:1.6,dmg:6,s:1.02,skin:[0xc3cfa0]},
  cort:{n:'Cortecciato',hp:300,spd:1.0,dmg:18,s:1.18,skin:[0x7a5230,0x6d4a2c]},spora:{n:'Sporoso',hp:90,spd:1.05,dmg:7,s:1.05,skin:[0x5fa89a]},
  predone:{n:'Predone',hp:120,spd:2.6,dmg:13,s:1,skin:[0xe0ac7c,0xb98258,0x8d5f3e]}};
const CLOTH=[0xf2ead8,0x3f9f94,0x7a4a9a,0xe0902c,0xc8402f,0x4d86b8,0x6f8a3c,0xd8b04a,0x3a3f4a,0xe88a9a,0x55b86a,0x8a5a34],PANT=[0x3f4f6a,0x4a4640,0x5a4a3a,0x6a7078,0x2f4a4a,0x7a3a3a];
function spawnEnemy(k,x,z,o={}){const d=KIND[k],e={k,x,z,y:o.y??groundH(x,z),yaw:rand(TAU),hp:d.hp*(1+Math.min(1,(S.t/24)/40)),max:d.hp,st:'idle',mem:0,tx:x,tz:z,ph:rand(9),spd:d.spd*rand(.8,1.2)*(k==='zomb'&&Math.random()<.2?1.6:1),s:d.s*rand(.94,1.06),atk:0,stun:0,hitT:0,blk:0,side:0,vy:0,moan:rand(3,12),
  c:{skin:pick(d.skin),shirt:pick(CLOTH),pant:pick(PANT),hair:pick([0x3a2a1c,0x6a4020,0x1e1a18,0xb98a4c,0x8a8a88]),hat:Math.random()<.22?pick(CLOTH):0,skirt:Math.random()<.2,bald:Math.random()<.2},...o};
  if(k==='bruto'){e.c.shirt=0x55603f;e.c.skirt=false}if(k==='cort'){e.c.shirt=0x6a4428;e.c.pant=0x5a3a24;e.c.bald=true;e.c.hat=0;e.c.skirt=false}if(k==='spora'){e.c.shirt=0x4a7a74}if(k==='predone'){e.c.shirt=pick([0x55603f,0x6a5a42,0x4a4a48]);e.c.hat=pick([0x3a4030,0x2c2c2e,0x8a3a2a]);e.c.skirt=false;e.home=[x,z]}EN.push(e);return e}
const cell=(x,z)=>Math.floor((x+240)/40)+'_'+Math.floor((z+240)/40);
const isNight=()=>{const h=S.t%24;return h<5.6||h>20.4},nightK=()=>{const h=S.t%24;return h>12?smooth(18.6,21,h):1-smooth(4.8,7,h)};
const dayN=()=>Math.floor(S.t/24)+1,redMoon=()=>{const d=dayN(),h=S.t%24;return d%7===0&&h>19.5||d>1&&(d-1)%7===0&&h<5.5};
let popT=0;
function population(dt){popT-=dt;if(popT>0)return;popT=.7;const d=dayN(),nk=nightK(),rm=redMoon();
  for(let i=EN.length-1;i>=0;i--){const e=EN[i];if(!e.dead&&hyp(e.x-P.x,e.z-P.z)>105&&!e.home)EN.splice(i,1)}
  const alive=EN.reduce((a,e)=>a+(!e.dead&&!e.home?1:0),0),town=isTown(P.x,P.z);const cl=Math.min(.8,(S.clear[cell(P.x,P.z)]||0)*.02);
  const want=Math.min(QUAL[Q].grass<.5?70:115,((town?34:12)+d*1.2)*(1+nk*.8)*(1-cl)+(rm?45:0));
  let n=Math.min(rm?5:3,Math.ceil(want-alive));while(n-->0){const a=rand(TAU),r=rand(46,82),x=P.x+Math.cos(a)*r,z=P.z+Math.sin(a)*r;if(Math.abs(x)>215||Math.abs(z)>205||groundH(x,z)<.9)continue;if(HOUSES.some(h=>Math.abs(x-h.x)<h.w/2+.6&&Math.abs(z-h.z)<h.d/2+.6&&Math.random()<.7))continue;
    if(d===1&&S.t<11&&r<56)continue;const q=Math.random(),f=forestK(x,z)>.5;let k='zomb';if(q<.03+nk*.09+d*.004)k='corr';else if(q<.05+d*.006&&d>1)k='urla';else if(q<.075+d*.008&&d>2)k='bruto';else if(f&&q<.3+nk*.2)k='cort';else if(f&&nk>.5&&q<.65)k='spora';if(k==='cort'&&d<2)k='zomb';
    const e=spawnEnemy(k,x,z);if(rm||nk>.6&&Math.random()<.2){e.st='hear';e.tx=P.x+rand(-8,8);e.tz=P.z+rand(-8,8);e.mem=40}}
  // predoni al campo militare
  if((S.raidT||0)<S.t&&hyp(P.x-70,P.z+130)<110&&hyp(P.x-70,P.z+130)>40){S.raidT=S.t+72;for(let i=0;i<4;i++)spawnEnemy('predone',70+rand(-9,9),-130+rand(-9,9))}}

/* ---------- orientamento dei nemici ---------- */
function navTarget(e){ // restituisce punto [x,z] verso cui andare
  const tx=e.tx,tz=e.tz;if(e.st!=='chase')return[tx,tz];
  for(const id in SH){const s=SH[id],R=id==='torre'?8.6:id==='sequoia'?8:5.6,pd=hyp(P.x-s.x,P.z-s.z),up=P.y-s.y;if(pd<(id==='torre'?8.5:11)&&(up>2.6||id!=='torre'&&pd<R)){const ed=hyp(e.x-s.x,e.z-s.z);
      if(id==='torre'){if(e.y>s.y+8)return[tx,tz];const br=S.sh[id].hp<=0&&!has(id,'ret');if(br){if(hyp(e.x-s.ladder.x,e.z-s.ladder.z)<1.1&&!e.climb){e.climb=s.ladder}return[s.ladder.x,s.ladder.z+.3]}e.siege=id;const a=(e.sa??=rand(TAU));return ed<R-1.2?null:[s.x+Math.cos(a)*(R-1.6),s.z+Math.sin(a)*(R-1.6)]}
      const da=id==='sequoia'?Math.PI/2:Math.PI,ea=Math.atan2(e.z-s.z,e.x-s.x);if(ed<s.R){ // già dentro: scale
        if(up>e.y-s.y+1.6||P.y>e.y+1.6){for(const c of s.cols)if(c.k==='helix'&&e.y>=c.y0-.8&&e.y<c.y1-.3){let t=(ea-c.a0)%TAU;if(t<0)t+=TAU;const on=ed>c.r0&&t<c.a1-c.a0,r=(c.r0+Math.min(c.r1,s.R))/2;const a=on?ea+.5:c.a0+.12;if(!on&&hyp(s.x+Math.cos(a)*r-e.x,s.z+Math.sin(a)*r-e.z)>1&&ed>r-1&&t<Math.PI)return[s.x+Math.cos(ea-.6)*2,s.z+Math.sin(ea-.6)*2];return[s.x+Math.cos(a)*r,s.z+Math.sin(a)*r]}}return[tx,tz]}
      e.siege=id;const rr=ed>s.R+4.5||Math.abs(angDiff(ea,da))>.25?s.R+4:s.R-1.5;if(Math.abs(angDiff(ea,da))>.6&&ed<s.R+6){const g=ea+clamp(angDiff(da,ea),-.6,.6);return[s.x+Math.cos(g)*(s.R+4.4),s.z+Math.sin(g)*(s.R+4.4)]}return[s.x+Math.cos(da)*rr,s.z+Math.sin(da)*rr]}}
  const inH=(x,z)=>HOUSES.find(h=>Math.abs(x-h.x)<h.w/2&&Math.abs(z-h.z)<h.d/2);const a=inH(P.x,P.z),b=inH(e.x,e.z);
  if(a!==b){const h=a||b,inn=b?1:0,px=h.dx+h.dn[0]*(inn?.9:-.9),pz=h.dz+h.dn[1]*(inn?.9:-.9),fx=h.dx+h.dn[0]*(inn?-1:1.3),fz=h.dz+h.dn[1]*(inn?-1:1.3);const al=h.dn[0]?Math.abs(e.z-h.dz):Math.abs(e.x-h.dx);
    if(al>.45){if(!inn){const ax=h.dn[0]?1:0,s=(e.x-h.x)*h.dn[0]+(e.z-h.z)*h.dn[1],half=(ax?h.w:h.d)/2,side=(ax?h.d:h.w)/2;if(s<half+.5){const lat=ax?e.z-h.z:e.x-h.x,sd=Math.sign(lat)||1,l=Math.abs(lat)>side+.7?half+2.2:s,L=sd*(side+1.3);return ax?[h.x+h.dn[0]*l,h.z+L]:[h.x+L,h.z+h.dn[1]*l]}}return[fx,fz]}return[px,pz]}
  return[tx,tz]}
const totemNear=(x,z)=>S.structs.some(s=>s.t==='totem'&&hyp(s.x-x,s.z-z)<9);
function canSee(e,far){const dx=P.x-e.x,dz=P.z-e.z,d=hyp(dx,dz);if(d>far)return false;const a=Math.abs(angDiff(Math.atan2(dx,dz),e.yaw));if(a>1.25&&d>3)return false;return los(e.x,e.y+1.55*e.s,e.z,P.x,P.y+(PL_.crouch?.8:1.4),P.z)}
function updEnemies(dt){
  const nk=nightK(),rm=redMoon(),sneak=(PL_.crouch?.45:PL_.run?1.35:1)*(1-sk('furtivita')*.05)*(PL_.light||PL_.wl?1+nk*.7:1);let seen=0,frame=PL_.fr=(PL_.fr||0)+1;
  for(let i=EN.length-1;i>=0;i--){const e=EN[i],K=KIND[e.k];
    if(e.dead){e.dt+=dt;const g=supportY(e.x,e.z,e.y);if(e.y>g)e.y=Math.max(g,e.y-dt*7);if(e.dt>150||e.dt>25&&hyp(e.x-P.x,e.z-P.z)>50)rmCorpse(e,i);continue}
    const dx=P.x-e.x,dz=P.z-e.z,d=hyp(dx,dz),dy=P.y-e.y;e.hitT=Math.max(0,e.hitT-dt*4);e.atk=Math.max(0,e.atk-dt);if(e.burn>0){e.burn-=dt;e.hp-=dt*(e.k==='cort'?55:22);if(e.hp<=0){killE(e);continue}}if(e.bleed>0){e.bleed-=dt;e.hp-=dt*9;if(e.hp<=0){killE(e);continue}}if(e.slow>0)e.slow-=dt;
    if(e.stun>0){e.stun-=dt;e.x+=(e.kx||0)*dt;e.z+=(e.kz||0)*dt;e.kx*=.9;e.kz*=.9;const p={x:e.x,z:e.z};resolve(p,.35*e.s,e.y,1.6,1);e.x=p.x;e.z=p.z;e.y=Math.max(supportY(e.x,e.z,e.y),e.y-dt*8);continue}
    if(e.climb){const L=e.climb;e.x=lerp(e.x,L.x,.1);e.z=lerp(e.z,L.z,.1);e.yaw=Math.atan2(L.ex-L.x,L.ez-L.z);e.y+=dt*.95;e.ph+=dt*5;if(e.y>=L.y1){e.x=L.ex;e.z=L.ez;e.y=L.y1+.05;e.climb=null}continue}
    if(e.k==='predone'){raider(e,dt,d);continue}
    if((frame+i)%7===0&&!PL_.dead){const far=(PL_.inside?11:lerp(26,15,nk))*sneak*(rm?1.6:1);if(canSee(e,far)||d<1.6+(PL_.moving?1.6*sneak:0)&&Math.abs(dy)<2.5){if(e.st!=='chase'&&e.st!=='hear'&&d<30&&Math.random()<.6)sfx('moan',.8,e.x,e.z);if(e.k==='urla'&&e.st!=='chase'){sfx('scream',1,e.x,e.z);noise(e.x,e.z,60);float(e.x,e.y+2.2,e.z,'IIIIH!','red')}e.st='chase';e.mem=10+rand(5)}}
    if(e.st==='chase'){seen++;e.mem-=dt;e.tx=P.x;e.tz=P.z;if(e.mem<=0){e.st='hear';e.mem=8}}else if(e.st==='hear'){e.mem-=dt;if(e.mem<=0||hyp(e.tx-e.x,e.tz-e.z)<1.2)e.st='idle'}else{e.mem-=dt;if(e.mem<=0){e.mem=rand(4,11);if(Math.random()<.6){e.tx=e.x+rand(-9,9);e.tz=e.z+rand(-9,9)}else{e.tx=e.x;e.tz=e.z}}}
    e.siege=null;let nt=navTarget(e),spd=e.spd*(e.st==='chase'?1:e.st==='hear'?.8:.42)*(1+nk*.3)*(rm?1.25:1)*(e.slow>0?.4:1);
    if((e.k==='zomb'||e.k==='corr')&&(e.x*7+e.z*3|0)%3&&totemNear(e.x,e.z)||e.siege==='sequoia'&&has('sequoia','cuo'))spd*=.3;
    e.up=e.st==='chase'&&dy>1.8&&d<14;let mv=0;
    if(nt){let ax=nt[0]-e.x,az=nt[1]-e.z,l=hyp(ax,az);if(l>.4&&!(e.st==='chase'&&d<.95&&Math.abs(dy)<1.5)){let a=Math.atan2(ax,az);if(e.side){a+=e.side;e.sideT-=dt;if(e.sideT<=0)e.side=0}e.yaw+=clamp(angDiff(a,e.yaw),-dt*5,dt*5);const st=Math.min(spd*dt,l);const ox=e.x,oz=e.z,p={x:e.x+Math.sin(e.yaw)*st,z:e.z+Math.cos(e.yaw)*st};
        for(let j=i-1;j>=0&&j>i-40;j--){const o=EN[j];if(o.dead)continue;const qx=p.x-o.x,qz=p.z-o.z,q=qx*qx+qz*qz,m=.42*(e.s+o.s);if(q<m*m&&q>1e-5&&Math.abs(o.y-e.y)<1.5){const w=Math.sqrt(q),f=(m-w)*.35;p.x+=qx/w*f;p.z+=qz/w*f;o.x-=qx/w*f*.6;o.z-=qz/w*f*.6}}
        resolve(p,.34*e.s,e.y,1.6,1);const hit=lastHit;if(groundH(p.x,p.z)>-.7){e.x=p.x;e.z=p.z}mv=hyp(e.x-ox,e.z-oz)/Math.max(dt,.001);
        if(mv<spd*.35)e.blk+=dt;else e.blk=Math.max(0,e.blk-dt*2);
        if(e.blk>.35&&hit){const s=hit.s;if(s&&s.hp!==undefined&&e.st!=='idle'){if(e.atk<=0){e.atk=1.2;e.anim=.5;s.hp-=K.dmg*(e.k==='bruto'?2.4:1.1);s.shake=.3;sfx('chop',.7,e.x,e.z);noise(e.x,e.z,9);if(s.hp<=0){float(s.x,s.y+1.5,s.z,'CRACK!','red');sfx('fall',.7,s.x,s.z);if(STRUCTS[s.t].store){const c=S.stores['st_'+s.id];if(c&&c.items.length)S.bags.push({id:'g'+(++UID),x:s.x,y:s.y,z:s.z,c,t:S.t})}delStruct(s)}}}
          else if(hit.sh)e.siege=hit.sh;else if(hit.thin&&hit.k==='box'&&hit.y1-e.y<1.7){if(hit.x1-hit.x0<hit.z1-hit.z0)e.x=e.x<hit.x0?hit.x1+.5:hit.x0-.5;else e.z=e.z<hit.z0?hit.z1+.5:hit.z0-.5;e.stun=.7;e.kx=e.kz=0;e.blk=0}else if(!e.side){e.side=(Math.random()<.5?1:-1)*rand(.9,1.7);e.sideT=rand(.7,1.8);e.blk=0}}}}
    // assedio del rifugio
    if(e.siege&&(!nt||hyp(e.x-SH[e.siege].x,e.z-SH[e.siege].z)<SH[e.siege].R+(e.siege==='torre'?2.8:4.2))&&S.sh[e.siege].hp>0){const s=S.sh[e.siege];if(e.atk<=0){e.atk=1.7;e.anim=.5;s.hp-=(e.k==='bruto'?5:1)*(rm?1.3:1)*.8;PL_.siege=2;if(Math.random()<.35)sfx('chop',.5,e.x,e.z);if(s.hp<=0){s.hp=0;caption(e.siege==='torre'?(has('torre','ret')?'Le gambe della torre *cedono*: riparala!':'La base ha ceduto: i morti si *arrampicano*!'):'La porta è *sfondata*!');sfx('boom');float(SH[e.siege].x,SH[e.siege].y+2.5,SH[e.siege].z,'CRASH!','red');buildShelter(e.siege)}}}
    const g=supportY(e.x,e.z,e.y);if(e.y>g+.02){e.vy-=dt*18;e.y=Math.max(g,e.y+e.vy*dt)}else{e.y=g;e.vy=0}
    // spuntoni
    if((frame+i)%20===0)for(const s of S.structs)if(s.t==='spuntoni'&&hyp(s.x-e.x,s.z-e.z)<1.35&&Math.abs(s.y-e.y)<1){hitE(e,24,{});s.hp-=5;e.slow=1;if(s.hp<=0)delStruct(s);break}
    e.ph+=dt*(mv>.1?Math.min(9,2.4+mv*2.2):.8);e.mv=mv;if(e.anim>0)e.anim-=dt;
    // attacco
    if(d<1.15*e.s&&Math.abs(dy)<1.4&&e.st==='chase'&&!PL_.dead){if(e.atk<=0){e.atk=1.35;e.anim=.55;e.wind=.32}}if(e.wind>0){e.wind-=dt;if(e.wind<=0&&d<1.45*e.s&&Math.abs(dy)<1.4){hurt(K.dmg*rand(.75,1.25),{bite:1,why:K.n+' ti ha abbattuto'});e.wind=0}}
    e.moan-=dt;if(e.moan<0){e.moan=rand(5,16);if(d<40)sfx('moan',.55,e.x,e.z)}
  }
  P.panic=clamp(P.panic+(seen?Math.min(seen,8)*1.6:-5)*dt*(S.bless>S.t?.5:1),0,100)}
function raider(e,dt,d){const s=canSee(e,42*(PL_.crouch?.7:1));e.t2=(e.t2||0)-dt;e.ph+=dt*(e.mv>.1?7:1);
  if(s&&!PL_.dead){if(e.st!=='shoot'){e.st='shoot';e.t2=.9+rand(.7);float(e.x,e.y+2.2,e.z,'!','red')}e.mem=8;e.tx=P.x;e.tz=P.z}else if(e.st==='shoot'){e.mem-=dt;if(e.mem<0)e.st='idle'}
  if(e.st==='shoot'||e.st==='alert')e.yaw+=clamp(angDiff(Math.atan2(e.tx-e.x,e.tz-e.z),e.yaw),-dt*6,dt*6);
  if(e.st==='shoot'&&s&&e.t2<=0){e.burst=(e.burst||irand(2,4))-1;e.t2=e.burst>0?.16:rand(1.1,2.2);if(e.burst<=0)e.burst=0;e.fl=.06;sfx('shot',1,e.x,e.z,'carabina');const mx=e.x+Math.sin(e.yaw)*.8,mz=e.z+Math.cos(e.yaw)*.8;const c=clamp(.62-d*.011-(PL_.spd>3?.2:0)-(PL_.crouch?.12:0),.05,.6);const hit=Math.random()<c;tracer(mx,e.y+1.35,mz,P.x+(hit?0:rand(-1.2,1.2)),P.y+1.2+(hit?0:rand(-.6,.8)),P.z+(hit?0:rand(-1.2,1.2)));if(hit)hurt(KIND.predone.dmg*rand(.8,1.3),{bullet:1,why:'Un predone ti ha colpito'});noise(e.x,e.z,50)}
  let mv=0,a=null;if(e.st==='shoot'){if(e.sT===undefined||(e.sT-=dt)<0){e.sT=rand(1,2.6);e.sd=pick([-1,0,1])}if(e.sd)a=e.yaw+e.sd*1.4;if(!s||d>30)a=Math.atan2(e.tx-e.x,e.tz-e.z);if(d<7)a=e.yaw+Math.PI}else if(e.st==='alert'){a=Math.atan2(e.tx-e.x,e.tz-e.z);e.mem-=dt;if(e.mem<0||hyp(e.tx-e.x,e.tz-e.z)<3)e.st='idle'}else{e.mem-=dt;if(e.mem<0){e.mem=rand(4,9);e.tx=e.home[0]+rand(-8,8);e.tz=e.home[1]+rand(-8,8)}if(hyp(e.tx-e.x,e.tz-e.z)>1){a=Math.atan2(e.tx-e.x,e.tz-e.z);e.yaw+=clamp(angDiff(a,e.yaw),-dt*4,dt*4)}}
  if(a!==null){const v=(e.st==='idle'?1.2:2.4)*(e.slow>0?.4:1),p={x:e.x+Math.sin(a)*v*dt,z:e.z+Math.cos(a)*v*dt};resolve(p,.35,e.y,1.7,1);mv=hyp(p.x-e.x,p.z-e.z)/Math.max(dt,.001);e.x=p.x;e.z=p.z}e.mv=mv;e.y=supportY(e.x,e.z,e.y);if(e.fl>0)e.fl-=dt}
function hitE(e,dmg,o){if(e.dead)return;if(e.k==='cort')dmg*=o.axe||o.burn?1.8:o.bullet?.5:.8;if(o.head)dmg*=e.k==='bruto'?2:3;const back=o.back&&e.st!=='chase';if(back)dmg*=o.back;e.hp-=dmg;e.hitT=1;if(o.burn)e.burn=4;if(o.slow)e.slow=3;if(o.bleed)e.bleed=5;
  const kb=(o.push||1)*(e.k==='bruto'?.3:1);if(o.dx!==undefined&&(dmg>18||Math.random()<.4)){e.stun=.28*kb+.1;e.kx=o.dx*3.2*kb;e.kz=o.dz*3.2*kb}if(e.st!=='chase'&&e.k!=='predone'){e.st='chase';e.mem=12}else if(e.k==='predone'&&e.st==='idle'){e.st='alert';e.tx=P.x;e.tz=P.z;e.mem=9}
  blood(e.x,e.y+(o.head?1.6:1.1)*e.s,e.z,e.k==='cort'?0x8a5a34:e.k==='predone'?0xb02a20:0x5f7a2a);if(e.hp<=0){killE(e,o);if(o.leech)for(const k in P.body)P.body[k].hp=Math.min(PARTS[k][1],P.body[k].hp+3)}}
function killE(e,o={}){e.dead=true;e.dt=0;e.fa=Math.random()<.6?-1:1;e.up=false;P.kills++;qc('kills');const c=cell(e.x,e.z);S.clear[c]=(S.clear[c]||0)+1;if(o.dx!==undefined)e.yaw=Math.atan2(-o.dx,-o.dz);
  if(e.k==='spora'){float(e.x,e.y+1.6,e.z,'PUFF','green');burst(e.x,e.y+1.2,e.z,0x7ff0d0,26,2.2);if(hyp(e.x-P.x,e.z-P.z)<3.5){P.sick=Math.min(100,P.sick+22);say('Spore nei polmoni')}}
  const g=grid(7,6);if(Math.random()<.55||e.k==='predone'||e.k==='bruto'||e.k==='cort')rollLoot(e.k==='predone'?'predone':e.k==='cort'?'arcano':'morto',e.k==='predone'?irand(2,4):e.k==='bruto'?3:irand(1,2),g);if(e.k==='cort'){g.items=g.items.filter(i=>!i.id.startsWith('runa')||Math.random()<.3);if(!g.items.some(i=>i.id==='ambra'))autoplace(g,mk('ambra',1))}e.loot=g;
  if(g.items.length){e.ia={get x(){return e.x},get z(){return e.z},get y(){return e.y+.3},r:1.8,l:()=>g.items.length?'Fruga: '+KIND[e.k].n:null,a:()=>{sfx('open',.4);ui.openGrid(KIND[e.k].n,g)}};IA.push(e.ia)}}
function rmCorpse(e,i){EN.splice(i,1);if(e.ia){const k=IA.indexOf(e.ia);if(k>=0)IA.splice(k,1)}}

/* ---------- combattimento del giocatore ---------- */
function rayEnemies(ox,oy,oz,dx,dy,dz,max){let best=null,bt=max;for(const e of EN){if(e.dead)continue;const s=e.s;const test=(cx,cy,cz,r)=>{const lx=cx-ox,ly=cy-oy,lz=cz-oz,t=lx*dx+ly*dy+lz*dz;if(t<0||t>bt)return 0;const q=lx*lx+ly*ly+lz*lz-t*t;return q<r*r?t:0};const lean=e.k==='predone'?0:.12;const fx=Math.sin(e.yaw)*lean,fz=Math.cos(e.yaw)*lean;let t=test(e.x+fx,e.y+1.66*s,e.z+fz,.21*s);if(t){bt=t;best={e,t,head:true};continue}for(const[h,r]of[[1.25,.31],[.95,.28],[.6,.24],[.25,.22]]){t=test(e.x,e.y+h*s,e.z,r*s);if(t){bt=t;best={e,t,head:false};break}}}
  for(const r of RAB){if(r.dead)continue;const lx=r.x-ox,ly=r.y+.15-oy,lz=r.z-oz,t=lx*dx+ly*dy+lz*dz;if(t>0&&t<bt&&lx*lx+ly*ly+lz*lz-t*t<.07){bt=t;best={r,t}}}return best}
const _d=new T.Vector3(),_o=new T.Vector3();
function fire(){const w=actW();if(!w)return;const d=ITEMS[w.id],W=wst(w);if(!d.gun||PL_.cd>0||PL_.rel>0)return;
  if(PL_.jam){PL_.jam=false;PL_.cd=.7;sfx('reload',.8);say('Sblocchi l\'arma');return}if(w.st.ammo<=0){sfx('dry');PL_.cd=.25;reload();return}
  if(w.st.dur<50&&Math.random()<(50-w.st.dur)*.0022){PL_.jam=true;sfx('dry');say('Inceppata! Premi di nuovo per sbloccare');PL_.cd=.3;return}
  w.st.ammo--;PL_.cd=60/W.rpm;w.st.dur=Math.max(3,w.st.dur-100/(W.dur*3));PL_.shotT=1;
  camera.getWorldDirection(_d);_o.copy(camera.position);const pd=Math.max(.1,(P.x-_o.x)*_d.x+(P.y+1.4-_o.y)*_d.y+(P.z-_o.z)*_d.z);_o.addScaledVector(_d,pd);
  const arm=(P.body.braccioD.hp<20?1.8:1)*(P.body.braccioD.frac||P.body.braccioS.frac?1.8:1),pan=1+P.panic*.012,sp=W.spread*(PL_.aim?1:(4.5*W.hip))*(1+PL_.spd*.22)*(PL_.crouch?.7:1)*pan*arm*(1-sk('mira')*.055)*(1+PL_.recoil*1.4);
  const sil=W.noise<30;sfx(w.id==='balestra'?'bow':sil?'silshot':'shot',1,undefined,undefined,w.id);noise(P.x,P.z,W.noise);
  const mz=W3.muzzle;let any=false;for(let i=0;i<(W.pel||1);i++){const dx=_d.x+rand(-sp,sp)*1.0,dy=_d.y+rand(-sp,sp),dz=_d.z+rand(-sp,sp),l=hyp(dx,dy,dz),X=dx/l,Y=dy/l,Z=dz/l;const wall=ray(_o.x,_o.y,_o.z,X,Y,Z,140,.25);const h=rayEnemies(_o.x,_o.y,_o.z,X,Y,Z,wall);const t=h?h.t:wall;if(i<3)tracer(mz.x,mz.y,mz.z,_o.x+X*t,_o.y+Y*t,_o.z+Z*t);
    if(h){any=true;if(h.r){killRab(h.r);continue}const fall=clamp(1.15-t/(w.id==='pompa'?26:130),.35,1);hitE(h.e,W.dmg*fall*(1+sk('mira')*.03),{head:h.head,dx:X,dz:Z,bullet:1,burn:W.burn,slow:W.slow,leech:W.leech,push:w.id==='pompa'?.6:.7});PL_.hm=h.head?2:1;if(h.head&&i===0)float(h.e.x,h.e.y+2*h.e.s,h.e.z,pick(['BONK!','CRACK!','SPLAT!']),'');if(w.id==='balestra'&&Math.random()<.6)autoplace(h.e.loot||(h.e.stuck=h.e.stuck||grid(3,3)),mk('dardo',1))}else if(t<139)burst(_o.x+X*t,_o.y+Y*t,_o.z+Z*t,0xc9b88a,4,1)}
  if(any)xp('mira',2.2);PL_.recoil=Math.min(2.2,PL_.recoil+W.recoil*.38);const rk=W.recoil*(PL_.aim?.011:.016)*(1-sk('mira')*.04);CAM.pitch-=rk;CAM.yaw+=rand(-rk,rk)*.5;PL_.shake=Math.min(1,PL_.shake+W.recoil*.1);W3.flashT=sil?0:.05}
function reload(){const w=actW();if(!w||!ITEMS[w.id].gun||PL_.rel>0)return;const W=wst(w);if(w.st.ammo>=W.mag)return;if(!count(W.ammo)){say('Finite: '+ITEMS[W.ammo].n);return}PL_.rel=PL_.relM=W.rel*(P.body.braccioS.frac?1.6:1)*(1-sk('mira')*.03);sfx('reload')}
function finishReload(){const w=actW();if(!w||!ITEMS[w.id].gun)return;const W=wst(w),n=Math.min(W.mag-w.st.ammo,count(W.ammo));take(W.ammo,n);w.st.ammo+=n;sfx('reload',.7)}
function melee(){const w=S.eq[S.act];const M=w&&ITEMS[w.id].melee?wst(w):{dmg:12,range:1.3,rate:.5,sta:5,noise:3,dur:1e9,push:1.2};if(PL_.cd>0||PL_.rel>0)return;const tired=P.stam<M.sta;PL_.cd=M.rate*(tired?1.7:1);PL_.atk=PL_.atkM=M.rate*.85;P.stam=Math.max(0,P.stam-M.sta*(1-sk('forza')*.04));PL_.hitAt=M.rate*.42;PL_.mw=M;PL_.mi=w;sfx('swing');PL_.swing=(PL_.swing||0)+1}
function meleeHit(){const M=PL_.mw,w=PL_.mi,fx=Math.sin(CAM.yaw),fz=Math.cos(CAM.yaw);let n=0;const dm=M.dmg*(1+sk('forza')*.06)*(P.stam<8?.55:1)*(P.body.braccioD.frac?.5:1)*(.6+.4*(w?w.st.dur/100:1));
  const c=EN.filter(e=>!e.dead&&Math.abs(e.y-P.y)<1.6).map(e=>({e,d:hyp(e.x-P.x,e.z-P.z),a:Math.abs(angDiff(Math.atan2(e.x-P.x,e.z-P.z),CAM.yaw))})).filter(q=>q.d<M.range+.25*q.e.s&&(q.a<.8||q.d<.8)).sort((a,b)=>a.d-b.d).slice(0,w&&w.id==='lancia'?1:3);
  for(const{e}of c){const head=Math.random()<.22+sk('forza')*.02;hitE(e,dm*(n?.6:1),{head:head&&!n,dx:fx,dz:fz,push:M.push||1.1,burn:M.burn,slow:M.slow,bleed:M.bleed,leech:M.leech,axe:w&&w.id==='ascia',back:M.back});n++;if(head)float(e.x,e.y+2*e.s,e.z,pick(['BONK!','SBAM!','CRACK!']),'')}
  for(const r of RAB)if(!r.dead&&hyp(r.x-P.x,r.z-P.z)<M.range+.4){killRab(r);n++}
  if(n){sfx(w&&w.id==='mazza'?'bonk':'hit');noise(P.x,P.z,M.noise+3);xp('forza',3);PL_.shake+=.12;PL_.stop=.05}
  else{ // alberi e strutture
    let t=null,bd=9;for(const q of TREES){if(q.c.off)continue;const d=hyp(q.x-P.x,q.z-P.z);if(d<M.range+.6&&d<bd&&Math.abs(angDiff(Math.atan2(q.x-P.x,q.z-P.z),CAM.yaw))<.9&&Math.abs(q.y-P.y)<2){bd=d;t=q}}
    if(t){t.hp-=w&&w.id==='ascia'?20+sk('forza')*3:w&&w.id==='machete'?8:3;sfx('chop');noise(P.x,P.z,14);burst(lerp(P.x,t.x,.75),P.y+1.1,lerp(P.z,t.z,.75),0xd9ab72,6,1.4);n=1;if(t.hp<=0){S.cut[t.id]=S.t;t.cutNow=1;setTree(t,false);t.hp=100;fallTree(t);give('legno',t.s>1?3:2);if(Math.random()<.15)give('ambra',1);qc('chopped');xp('forza',8);float(t.x,t.y+2.5,t.z,'CADE!','')}}}
  if(n&&w){w.st.dur-=100/M.dur;if(w.st.dur<=0){say(ITEMS[w.id].n+' si è rotta');S.eq[S.act]=null;refreshHeld();sfx('chop')}}}
function fallTree(t){const g=t.im.geometry.clone(),m=new T.Mesh(g,t.im.material);m.castShadow=true;m.position.set(t.x,t.y,t.z);m.scale.setScalar(t.s);scene.add(m);const a=Math.atan2(t.x-P.x,t.z-P.z);W3.fall.push({m,t:0,a,ry:t.ry});sfx('fall')}
W3.fall=[];

/* ---------- conigli ---------- */
const RAB=[];function updRab(dt){while(RAB.length<9){const x=P.x+rand(-60,60),z=P.z+rand(-60,60);RAB.push({x,z,y:groundH(x,z),yaw:0,t:0,h:0,dead:groundH(x,z)<1.2,dt:0})}for(let i=RAB.length-1;i>=0;i--){const r=RAB[i],d=hyp(r.x-P.x,r.z-P.z);if(r.dead){r.dt+=dt;if(r.dt>.1){RAB.splice(i,1)}continue}if(d>85){RAB.splice(i,1);continue}r.t-=dt;const fl=d<(PL_.crouch?3.5:9);if(fl){r.yaw=Math.atan2(r.x-P.x,r.z-P.z)+Math.sin(r.t*3)*.5;r.v=6}else if(r.t<0){r.t=rand(1,5);r.yaw=rand(TAU);r.v=Math.random()<.5?1.5:0}r.h+=dt*(r.v>3?14:8)*(r.v?1:0);const p={x:r.x+Math.sin(r.yaw)*r.v*dt,z:r.z+Math.cos(r.yaw)*r.v*dt};resolve(p,.2,r.y,.4,1);r.x=p.x;r.z=p.z;r.y=groundH(r.x,r.z)}}
function killRab(r){r.dead=true;give('carne_cruda',1);burst(r.x,r.y+.2,r.z,0xb02a20,8,1);float(r.x,r.y+.8,r.z,'+1 carne','sm');sfx('hit',.6)}

/* ---------- giocatore ---------- */
const CAM={yaw:Math.PI*.85,pitch:.18,dist:5.6,d:5.6,fov:62},IN={mx:0,mz:0,run:0,fire:0,aim:0,jump:0};
function climb(L,down){PL_.ladder={...L};P.x=L.x;P.z=L.z;P.y=down?L.y1-.4:L.y0+.1;P.yaw=CAM.yaw=Math.atan2(-L.out[0],-L.out[1]);PL_.vy=0;sfx('step',1,undefined,undefined,'wood')}
function updPlayer(dt){
  if(PL_.dead){P.y=Math.max(supportY(P.x,P.z,P.y),P.y-dt*8);return}
  PL_.hurtT=Math.max(0,PL_.hurtT-dt*1.6);PL_.shake=Math.max(0,PL_.shake-dt*2.4);PL_.recoil=Math.max(0,PL_.recoil-dt*3.4);PL_.cd=Math.max(0,PL_.cd-dt);PL_.invul=Math.max(0,PL_.invul-dt);PL_.shotT=Math.max(0,(PL_.shotT||0)-dt*9);PL_.siege=Math.max(0,(PL_.siege||0)-dt);PL_.hm=Math.max(0,(PL_.hm||0)-dt*5);
  if(PL_.rel>0){PL_.rel-=dt;if(PL_.rel<=0){PL_.rel=0;finishReload()}}
  if(PL_.atk>0){PL_.atk-=dt;if(PL_.hitAt>0){PL_.hitAt-=dt;if(PL_.hitAt<=0)meleeHit()}}
  if(PL_.use){PL_.use.t-=dt;if(PL_.use.t<=0){const u=PL_.use;PL_.use=null;u.f()}}
  const w=actW(),gun=w&&ITEMS[w.id].gun;PL_.aim=IN.aim&&!PL_.ladder&&!build.on;PL_.adsT=lerp(PL_.adsT,PL_.aim?1:0,Math.min(1,dt*(gun?(wst(w).ergo||50)*.16:10)));
  if(IN.fire&&!build.on&&!PL_.ladder){if(gun){if(ITEMS[w.id].gun.auto||!PL_.held)fire()}else if(!PL_.held||PL_.cd<=0)melee();PL_.held=true}if(!IN.fire)PL_.held=false;
  if(PL_.ladder){const L=PL_.ladder,v=IN.mz*(P.stam>5?2.3:1.2);P.y+=v*dt;PL_.ph+=v*dt*3.4;PL_.spd=Math.abs(v);if(v&&(PL_.step+=Math.abs(v)*dt)>.75){PL_.step=0;sfx('step',.8,undefined,undefined,'wood')}if(P.y>=L.y1){P.x=L.ex;P.z=L.ez;P.y=L.y1+.05;PL_.ladder=null}else if(P.y<=L.y0){P.y=L.y0;P.x=L.x+L.out[0]*.3;P.z=L.z+L.out[1]*.3;PL_.ladder=null}else if(IN.jump){PL_.ladder=null;P.x+=L.out[0]*.4;P.z+=L.out[1]*.4;IN.jump=0}return}
  let mx=IN.mx,mz=IN.mz,ml=hyp(mx,mz);if(ml>1){mx/=ml;mz/=ml;ml=1}const over=weight()/maxW(),leg=P.body.gambaS.frac||P.body.gambaD.frac?.5:(P.body.gambaS.hp<15||P.body.gambaD.hp<15?.7:1);
  PL_.run=IN.run&&ml>.3&&mz>-.2&&P.stam>1&&!PL_.aim&&!PL_.crouch&&leg===1&&over<1.25?1:0;
  let sp=(PL_.crouch?1.55:PL_.run?5.7:3.1)*leg*(PL_.aim?.6:1)*(over>1?Math.max(.35,1.6-over*.7):1)*(P.energy<15?.8:1)*(PL_.atk>0?.6:1)*(build.on?1.1:1);const wat=groundH(P.x,P.z)<-.05&&P.y<.2;if(wat)sp*=.55;
  if(PL_.run)P.stam=Math.max(0,P.stam-dt*(7-sk('forza')*.35)*(over>1?1.6:1));else P.stam=Math.min(100*(P.energy<25?.6:1),P.stam+dt*(ml>.1?7:13)*(P.food<20||P.water<20?.5:1));
  const fx=Math.sin(CAM.yaw),fz=Math.cos(CAM.yaw),vx=(fx*mz-fz*mx)*sp,vz=(fz*mz+fx*mx)*sp;const p={x:P.x+vx*dt,z:P.z+vz*dt};resolve(p,.32,P.y,PL_.crouch?1.1:1.7,0);
  for(const e of EN)if(!e.dead&&Math.abs(e.y-P.y)<1.4){const dx=p.x-e.x,dz=p.z-e.z,d=hyp(dx,dz),m=.33+.3*e.s;if(d<m&&d>.01){p.x+=dx/d*(m-d)*.7;p.z+=dz/d*(m-d)*.7}}
  if(groundH(p.x,p.z)>-1.05||P.y>1.5){P.x=clamp(p.x,-212,226);P.z=clamp(p.z,-212,228)}
  PL_.spd=ml*sp;PL_.moving=ml>.1;if(PL_.moving){const st=PL_.run?2.1:1.35;PL_.ph+=dt*sp*(PL_.run?1.75:2.35);PL_.step+=dt*sp;if(PL_.step>st&&PL_.ground){PL_.step=0;const wd=P.y>groundH(P.x,P.z)+.06;sfx('step',PL_.crouch?.25:PL_.run?1:.6,undefined,undefined,wat?'water':wd?'wood':'');noise(P.x,P.z,(PL_.crouch?1.5:PL_.run?11:4.5)*(1-sk('furtivita')*.05));if(PL_.crouch&&EN.some(e=>!e.dead&&hyp(e.x-P.x,e.z-P.z)<9))xp('furtivita',1)}}
  const face=PL_.aim||PL_.atk>0||PL_.shotT>0||IN.fire||build.on;const ty=face?CAM.yaw:ml>.1?Math.atan2(vx,vz):P.yaw;P.yaw+=angDiff(ty,P.yaw)*Math.min(1,dt*(face?18:10));
  const g=supportY(P.x,P.z,P.y);if(IN.jump&&PL_.ground&&P.stam>10){PL_.vy=6.1;P.stam-=9;PL_.ground=false;PL_.crouch=0;PL_.fallY=P.y}IN.jump=0;
  if(PL_.ground&&P.y-g<.5&&PL_.vy<=0)P.y=lerp(P.y,g,Math.min(1,dt*16));else{if(PL_.ground)PL_.fallY=P.y;PL_.ground=false;PL_.vy-=dt*17;let ny=P.y+PL_.vy*dt;PL_.fallY=Math.max(PL_.fallY||P.y,P.y);if(PL_.vy>0&&ceilHit(P.x,P.z,P.y+1.5,ny+1.75)){PL_.vy=0;ny=P.y}const g2=supportY(P.x,P.z,Math.max(P.y,ny),.12);if(ny<=g2){ny=g2;const f=PL_.fallY-g2;PL_.ground=true;PL_.vy=0;PL_.fallY=g2;if(f>3.2){hurt((f-2.6)*8.5,{part:pick(['gambaS','gambaD']),noBleed:1,raw:1,why:'Una caduta di troppo'});if(f>5)P.body.gambaS.frac=1;float(P.x,P.y+1.5,P.z,'CRACK!','red')}else sfx('step',1)}P.y=ny}
  if(Math.abs(P.y-g)<.03){P.y=g;PL_.ground=true}
  // interni
  PL_.inside=null;for(const id in SH){const s=SH[id];if(hyp(P.x-s.x,P.z-s.z)<s.shell[0]&&P.y>s.shell[1]-.4&&P.y<s.shell[2]+(id==='faro'?-1:0))PL_.inside={sh:id}}
  if(!PL_.inside)for(const h of HOUSES)if(Math.abs(P.x-h.x)<h.w/2&&Math.abs(P.z-h.z)<h.d/2&&P.y<h.y+h.h-.3){PL_.inside={h};break}
  if(!PL_.inside&&S.structs.some(s=>s.t==='tetto'&&Math.abs(s.x-P.x)<1.7&&Math.abs(s.z-P.z)<1.7&&s.y>P.y+1))PL_.inside={roof:1};
  PL_.nearFire=S.structs.some(s=>STRUCTS[s.t].fire&&hyp(s.x-P.x,s.z-P.z)<4.5&&Math.abs(s.y-P.y)<2)}
function setAct(k){if(S.act===k&&k!=='mel')return;if(!S.eq[k]&&k!=='mel'){say(k==='prim'?'Nessuna arma lunga equipaggiata':'Nessuna pistola equipaggiata');return}S.act=k;PL_.rel=0;PL_.cd=.35;refreshHeld();sfx('click')}

/* ---------- interazione ---------- */
let near=null;
function findIA(){near=null;if(PL_.dead||PL_.ladder)return;let bs=1e9;const cx=Math.sin(CAM.yaw),cz=Math.cos(CAM.yaw);for(const i of IA){const dx=i.x-P.x,dz=i.z-P.z,d=dx*dx+dz*dz;if(d>i.r*i.r+.6)continue;const dy=i.y-(P.y+1);if(Math.abs(dy)>1.7)continue;const l=Math.sqrt(d),f=l>.3?(dx*cx+dz*cz)/l:1;const s=l+Math.abs(dy)*.5-f*1.1;if(s<bs){const t=i.l();if(!t)continue;bs=s;near=i;near.txt=t}}}
function interact(){if(near){near.a();return}if(groundH(P.x,P.z)<.55&&P.y<1){fillWater('sporca')}}
function toggleDoor(s){s.st.open=!s.st.open;s.dcol.off=s.st.open;structMesh(s);sfx('open',.8);noise(P.x,P.z,5)}
function fillWater(k){let done=false;if(count('bottiglia')){take('bottiglia',1);give(k==='pulita'?'acqua':'acqua_sporca',1);done=true}for(const b of bags())for(const i of b.items)if(i.id==='annaffiatoio'&&i.st.water<10){i.st.water=10;done=true}if(done){sfx('water');say(k==='pulita'?'Acqua pulita':'Acqua di lago: va bollita')}else{P.water=Math.min(100,P.water+15);sfx('drink');if(k!=='pulita'&&Math.random()<.5){P.sick=Math.min(100,P.sick+25);say('Sa di fango…')}else say('Bevi con le mani')}return done}
function useBarrel(s){if(s.st.w<1)return say('Vuoto. Aspetta la pioggia');s.st.w-=1;fillWater('pulita');structMesh(s)}
const plotLabel=(s,i)=>{const p=s.st.p[i];if(!p)return'Semina';const c=CROPS[p.c];if(p.g>=1)return'Raccogli: '+c.n;return`${c.n} ${Math.floor(p.g*100)}% · acqua ${Math.floor(p.w)}%${p.w<60?' · Annaffia':''}`};
function usePlot(s,i){const p=s.st.p[i];if(!p){ui.seedMenu(s,i);return}const c=CROPS[p.c];
  if(p.g>=1){const n=irand(c.y[0],c.y[1])+(Math.random()<sk('agricoltura')*.12?1:0)+(p.fert?1:0);give(p.c,n);if(Math.random()<.65)give(p.c==='fiordiluna'?'semi_luna':'semi_'+p.c,irand(1,2));s.st.p[i]=null;qc('harvest',n);xp('agricoltura',10);sfx('pick');float(s.x,s.y+1.4,s.z,`+${n} ${c.n.toLowerCase()}`,'green');plotMesh(s);return}
  if(p.w<60){for(const b of bags())for(const q of b.items)if(q.id==='annaffiatoio'&&q.st.water>0){for(const o of s.st.p)if(o&&o.w<80)o.w=100;q.st.water--;sfx('water');burst(s.x,s.y+.9,s.z,0x8fd8f4,12,.7);xp('agricoltura',3);plotMesh(s);return say(`Annaffiato (${q.st.water}/10)`)}for(const id of['acqua_sporca','acqua'])if(count(id)){take(id,1);give('bottiglia',1);for(const o of s.st.p)if(o)o.w=Math.min(100,o.w+50);sfx('water');xp('agricoltura',3);plotMesh(s);return}return say('Serve acqua: annaffiatoio o bottiglia')}
  if(count('concime')&&!p.fert){take('concime',1);s.st.p.forEach(o=>o&&(o.fert=1));say('Concimato: cresce più in fretta');return}say('Cresce bene')}
function sow(s,i,seed){take(seed,1);s.st.p[i]={c:ITEMS[seed].crop,g:0,w:55};xp('agricoltura',4);sfx('pick');plotMesh(s)}
const coopLabel=s=>s.st.egg?`Prendi ${s.st.egg} uova`:(s.st.feed>0?'Le galline razzolano':'Dai da mangiare alle galline');
function useCoop(s){if(s.st.egg){give('uovo',s.st.egg);s.st.egg=0;sfx('pick');return}if(s.st.feed>0)return say(`Mangime per ${s.st.feed} giorni`);for(const id of['cavolo','carota','patata','pomodoro'])if(count(id)){take(id,1);s.st.feed=2;s.st.next=S.t+14;say('Coccodè! Uova in arrivo');return}say('Servono ortaggi')}
function squirrel(){const s=S.sh.sequoia;if(s.gift>=1){s.gift=0;const r=pick([['ghianda',irand(4,12)],['ambra',irand(1,2)],['semi_fragola',3],['semi_luna',1],['m9',8],['funghi',4],['nastro',1]]);give(r[0],r[1]);sfx('magic');caption(`Lo *scoiattolo* ti ha portato: ${ITEMS[r[0]].n.toLowerCase()}`)}else say('Torna domani')}
const altarLabel=()=>S.bless>S.t?'Benedizione delle radici: attiva':'Offri 3 ambre alle radici';
function altar(){if(S.bless>S.t)return say('Senti ancora la linfa nelle vene');if(count('ambra')<3)return say('Servono 3 ambre vive');take('ambra',3);S.bless=S.t+24;sfx('magic');caption('Le *radici* ti riconoscono: per un giorno pesi meno, tremi meno, senti meno freddo.');burst(P.x,P.y+1,P.z,0xffa628,40,3)}
function openShop(){if(!S.q.c.fox)qc('fox');ui.openShop()}
/* ---------- rifugi ---------- */
const shMax=id=>300+S.sh[id].ups.length*80;
function claimShelter(id){const s=S.sh[id];if(s.own)return;const n=EN.filter(e=>!e.dead&&hyp(e.x-SH[id].x,e.z-SH[id].z)<9).length;if(n)return say(`Prima libera la base: ${n} morti vicini`);s.own=true;s.hp=shMax(id);sfx('good');buildShelter(id);qc('claimed');caption(`${SHELTERS[id].n}: adesso è il tuo *rifugio*.`);save()}
function upgradeShelter(id,u){const s=S.sh[id],d=SHELTERS[id].ups.find(q=>q.id===u);if(!s.own||s.ups.includes(u)||d.req&&!s.ups.includes(d.req))return;if(!canPay(d.cost))return say('Materiali insufficienti');pay(d.cost);s.ups.push(u);s.hp=shMax(id);buildShelter(id);for(const o of SH[id].spawn[u]||NONE)addStruct({...o,fixed:1});sfx('build');sfx('good',.5);const y=PL_.inside?P.y:SH[id].y;float(P.x+Math.sin(CAM.yaw)*3,P.y+2.2,P.z+Math.cos(CAM.yaw)*3,d.n.toUpperCase(),'big');caption(d.cap);qc('upgrades');xp('costruzione',14);if(u==='luc'){S.beacon=S.t;qc('beacon');setTimeout(()=>ui.ending(),3500)}save()}
function repairShelter(id){const c={asse:2,chiodi:4};if(!canPay(c))return say('Servono 2 assi e 4 chiodi');pay(c);const s=S.sh[id],b=s.hp<=0;s.hp=Math.min(shMax(id),s.hp+120);if(b)buildShelter(id);sfx('build');xp('costruzione',4)}
/* ---------- costruzione libera ---------- */
const build={on:false,t:null,r:0,lvl:0,ok:false,x:0,y:0,z:0,m:null};
function setBuild(t){if(build.m){scene.remove(build.m);build.m.geometry.dispose();build.m=null}build.on=!!t;build.t=t;build.lvl=0;if(t&&t!=='rimuovi'){const g=new Geo();SM[t](g,null);build.m=new T.Mesh(g.build(),MAT.ghostOk);scene.add(build.m)}}
function updBuild(){if(!build.on||build.t==='rimuovi'){if(build.on){build.sel=S.structs.filter(s=>hyp(s.x-P.x-Math.sin(CAM.yaw)*2,s.z-P.z-Math.cos(CAM.yaw)*2)<2&&Math.abs(s.y-P.y)<3.5).sort((a,b)=>hyp(a.x-P.x-Math.sin(CAM.yaw)*1.8,a.z-P.z-Math.cos(CAM.yaw)*1.8)-hyp(b.x-P.x-Math.sin(CAM.yaw)*1.8,b.z-P.z-Math.cos(CAM.yaw)*1.8))[0]}return}
  const d=STRUCTS[build.t],reach=build.t==='pavimento'||build.t==='tetto'?3.3:2.3;let x=P.x+Math.sin(CAM.yaw)*reach,z=P.z+Math.cos(CAM.yaw)*reach,y=supportY(x,z,P.y,1.2);const wall=['muro','muro_finestra','muro_porta','ringhiera','palizzata'].includes(build.t),r=build.r%2;
  const fl=S.structs.filter(s=>s.t==='pavimento'&&hyp(s.x-x,s.z-z)<4.6);
  if(build.t==='pavimento'){let b=null,bd=2.4;for(const f of fl)for(const[a,c]of[[3,0],[-3,0],[0,3],[0,-3]]){const q=hyp(f.x+a-x,f.z+c-z);if(q<bd&&!S.structs.some(o=>o.t==='pavimento'&&hyp(o.x-f.x-a,o.z-f.z-c)<.5&&Math.abs(o.y-f.y)<.5)){bd=q;b=[f.x+a,f.z+c,f.y]}}if(b&&!build.lvl){[x,z,y]=b}else{const s=fl.sort((a,b)=>hyp(a.x-x,a.z-z)-hyp(b.x-x,b.z-z))[0];if(s&&build.lvl){x=s.x+Math.round((x-s.x)/3)*3;z=s.z+Math.round((z-s.z)/3)*3;y=s.y+build.lvl}else{y=Math.max(...[[0,0],[1.4,1.4],[-1.4,1.4],[1.4,-1.4],[-1.4,-1.4]].map(q=>groundH(x+q[0],z+q[1])));y=Math.max(y,P.y-.3<y+2?y:P.y)+.22+build.lvl}}}
  else if(wall||build.t==='scala'||build.t==='tetto'){const f=fl.filter(s=>Math.abs(s.y-y)<1.3||build.t==='tetto'||build.t==='scala').sort((a,b)=>hyp(a.x-x,a.z-z)+Math.abs(a.y-P.y)*.6-hyp(b.x-x,b.z-z)-Math.abs(b.y-P.y)*.6)[0];
    if(f){if(build.t==='tetto'){x=f.x;z=f.z;y=f.y+2.8+build.lvl}else if(build.t==='scala'){x=f.x+Math.round((x-f.x)/1.5)*1.5;z=f.z+Math.round((z-f.z)/1.5)*1.5}else{y=f.y;if(r){z=f.z;x=f.x+(x>f.x?1.4:-1.4)}else{x=f.x;z=f.z+(z>f.z?1.4:-1.4)}y+=build.lvl}}
    else{let b=null,bd=1.6;for(const s of S.structs)if((['muro','muro_finestra','muro_porta','palizzata'].includes(s.t))&&s.r%2===r&&Math.abs(s.y-y)<1.2)for(const q of[-3,3]){const X=s.x+(r?0:q),Z=s.z+(r?q:0),e=hyp(X-x,Z-z);if(e<bd){bd=e;b=[X,Z]}}if(b){[x,z]=b;y=supportY(x,z,P.y,1.2)}if(build.t==='tetto')y+=2.8+build.lvl}}
  Object.assign(build,{x,y,z});const b=(SCOL[build.t]||[[-d.s[0]/2,0,-d.s[2]/2,d.s[0]/2,d.s[1],d.s[2]/2]]);let ok=true;const tmp={x,y,z,r:build.r};
  if(build.t!=='scala'&&build.t!=='spuntoni')for(const q of b){const a=rotBox(tmp,q);for(const s of S.structs){if(!s.cols||Math.abs(s.x-x)>4||Math.abs(s.z-z)>4)continue;for(const c of s.cols){if(c.k!=='box')continue;const ox=Math.min(a[3],c.x1)-Math.max(a[0],c.x0),oy=Math.min(a[4],c.y1)-Math.max(a[1],c.y0),oz=Math.min(a[5],c.z1)-Math.max(a[2],c.z0);if(ox>.3&&oy>.25&&oz>.3||ox>.05&&oy>.05&&oz>.05&&s.t===build.t&&hyp(s.x-x,s.z-z)<.5)ok=false}}if(!wall&&build.t!=='pavimento'&&build.t!=='tetto'&&P.x>a[0]-.3&&P.x<a[3]+.3&&P.z>a[2]-.3&&P.z<a[5]+.3&&P.y<a[4]&&P.y+1.5>a[1])ok=false}
  if(groundH(x,z)<-.8||hyp(x-P.x,z-P.z)>6)ok=false;build.ok=ok;build.pay=canPay(d.cost)&&count('martello')+(S.eq.mel&&S.eq.mel.id==='martello'?1:0)>0;build.m.material=ok&&build.pay?MAT.ghostOk:MAT.ghostNo;build.m.position.set(x,y+.01,z);build.m.rotation.y=ryOf(build.r)}
function placeBuild(){if(!build.on)return;if(build.t==='rimuovi'){const s=build.sel;if(!s)return say('Avvicinati a una struttura');if(STRUCTS[s.t].store&&S.stores['st_'+s.id]&&S.stores['st_'+s.id].items.length)return say('Prima svuotalo');for(const k in STRUCTS[s.t].cost){const n=Math.floor(STRUCTS[s.t].cost[k]*.6);n&&give(k,n)}delStruct(s);sfx('chop');return}
  const d=STRUCTS[build.t];if(!build.ok)return say('Qui non ci sta'),sfx('no');if(!canPay(d.cost))return say('Materiali insufficienti'),sfx('no');if(!build.pay)return say('Ti serve un martello'),sfx('no');
  pay(d.cost);addStruct({t:build.t,x:build.x,y:build.y,z:build.z,r:build.r,hp:d.hp*(1+sk('costruzione')*.08)});sfx('build');noise(P.x,P.z,16);qc('b_'+build.t);xp('costruzione',6);if(!build.first){build.first=1}}
/* ---------- riposo e tempo ---------- */
function trySleep(b){if(P.energy>70&&!isNight())return say('Non hai sonno');if(EN.some(e=>!e.dead&&e.st==='chase'&&hyp(e.x-P.x,e.z-P.z)<30&&Math.abs(e.y-P.y)<4))return say('Non puoi dormire: ti cercano');ui.sleep(b)}
function doSleep(h){PL_.sleep=true;let woke=null;const safe=PL_.inside&&PL_.inside.sh&&S.sh[PL_.inside.sh].own;for(let i=0;i<h*6;i++){S.t+=1/6;worldTick(1/6);survive(1/6);P.energy=Math.min(100,P.energy+1/6*12);if(PL_.dead)break;if(i>6&&(Math.random()<(safe?.0012:.008)*(isNight()?1.6:.6)||redMoon()&&Math.random()<.03)){woke=safe?'Ti svegliano dei graffi contro il rifugio':'Un rumore ti sveglia di colpo';break}}PL_.sleep=false;P.panic=0;
  for(let i=EN.length-1;i>=0;i--)if(EN[i].dead||hyp(EN[i].x-P.x,EN[i].z-P.z)>16)EN[i].dead?rmCorpse(EN[i],i):EN.splice(i,1);if(woke){caption(woke+'.');for(let i=0;i<(redMoon()?22:7);i++){const a=rand(TAU),r=rand(22,34),e=spawnEnemy(i===3?'corr':'zomb',P.x+Math.cos(a)*r,P.z+Math.sin(a)*r);e.st='hear';e.tx=P.x;e.tz=P.z;e.mem=40}}save()}
let lastDay=0;
function worldTick(h){ // h ore: coltivazioni, meteo, animali, ricrescita
  S.w.next-=h;if(S.w.next<=0){if(S.w.to>0){S.w.to=0;S.w.next=rand(14,34)}else{S.w.to=rand(.45,1);S.w.next=rand(2.5,6);if(running&&!PL_.sleep)say('Arriva la pioggia')}}const k=clamp(h*4,0,1);S.w.rain=lerp(S.w.rain,S.w.to,k);if(S.w.rain<.01)S.w.rain=0;S.w.cloud=lerp(S.w.cloud,S.w.to?1:.3,k);
  for(const s of S.structs){if(s.t==='fioriera'){let ch=false;for(const p of s.st.p){if(!p||p.g>=1)continue;const g0=p.g;p.w=clamp(p.w-h*2.6+S.w.rain*h*40,0,100);if(p.w>4)p.g=Math.min(1,p.g+h/CROPS[p.c].h*(1+sk('agricoltura')*.05)*(p.fert?1.4:1)*(p.c==='fiordiluna'?(isNight()?1.8:.4):1));if(Math.floor(g0*8)!==Math.floor(p.g*8))ch=true}if(ch)plotMesh(s)}
    else if(s.t==='barile'&&S.w.rain>.1){const a=s.st.w;s.st.w=Math.min(30,s.st.w+S.w.rain*h*9);if(!a&&s.st.w)structMesh(s)}
    else if(s.t==='pollaio'&&s.st.feed>0&&S.t>=s.st.next){s.st.egg=(s.st.egg||0)+3;s.st.feed--;s.st.next=S.t+24}}
  for(const id in S.cut)if(S.t-S.cut[id]>24*9){delete S.cut[id];const t=TREES[id];if(hyp(t.x-P.x,t.z-P.z)>25&&!S.structs.some(s=>hyp(s.x-t.x,s.z-t.z)<2.5)){setTree(t,true);t.cutNow=0}else S.cut[id]=S.t}
  for(const id in S.picked)if(S.t-S.picked[id]>24*4&&hyp(PICK[id].x-P.x,PICK[id].z-P.z)>20){delete S.picked[id];setTree(PICK[id],true)}
  if(has('sequoia','cuo'))S.sh.sequoia.hp=Math.min(shMax('sequoia'),S.sh.sequoia.hp+h*12);
  const d=dayN();if(d!==S.lastDay){if(S.lastDay&&d>S.lastDay){if(has('sequoia','sco'))S.sh.sequoia.gift=1;for(const c in S.clear)S.clear[c]*=.88;if((d-1)%7===0&&d>1)qc('redmoon');if(ui)ui.day(d);if(d%2===0){let x,z,i=0;do{x=rand(-170,110);z=rand(-170,130)}while((groundH(x,z)<1.5||C.near(x,z).some(c=>c.k==='box'||c.k==='ring'||c.k==='cyl'&&hyp(c.x-x,c.z-z)<2.5))&&i++<60);S.air={x,z,t:S.t+rand(3,8)}}}S.lastDay=d}
  if(S.air&&S.t>=S.air.t){const{x,z}=S.air,c=grid(9,8);rollLoot('militare',6,c);rollLoot('clinica',2,c);rollLoot('market',2,c);c.items.forEach(i=>i.hid=1);S.bags.push({id:'g'+(++UID),x,y:groundH(x,z),z,c,big:1,t:S.t});S.drop={x,z,t:S.t+20};S.air=null;sfx('plane');caption('Un aereo ha lanciato una *cassa di rifornimenti*. Segnata sulla mappa. Non sarai il solo a cercarla.');S.dropGuard=1}
  if(S.dropGuard&&S.drop&&hyp(S.drop.x-P.x,S.drop.z-P.z)<80&&!PL_.sleep){S.dropGuard=0;for(let i=0;i<3;i++)spawnEnemy('predone',S.drop.x+rand(-6,6),S.drop.z+rand(-6,6))}
  if(S.drop&&S.t>S.drop.t)S.drop=null}
