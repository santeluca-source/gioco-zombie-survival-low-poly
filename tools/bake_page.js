// Gira nella pagina del vecchio prototipo (senza main.js): produce geometrie, mondo, icone, suoni e dati.
window.bake=async()=>{
const chunks=[];let off=0;const MI={};
const srgb=v=>{v=Math.min(1,Math.max(0,v));return v<=.0031308?v*12.92:1.055*Math.pow(v,1/2.4)-.055};
const push=a=>{const b=new Uint8Array(a.buffer,a.byteOffset,a.byteLength);chunks.push(b.slice());off+=b.length};
// three.js: fronte antiorario; Godot: orario. inner=facce viste da dentro
function put(name,P,N,Cc,inner){const n=P.length/3;const p=new Float32Array(n*3),q=new Float32Array(n*3),c=new Float32Array(n*4);
  for(let i=0;i<n;i+=3)for(let k=0;k<3;k++){const s=i+(inner?k:[0,2,1][k]),d=i+k;for(let a=0;a<3;a++){p[d*3+a]=P[s*3+a];q[d*3+a]=N[s*3+a]*(inner?-1:1);c[d*4+a]=srgb(Cc[s*3+a])}c[d*4+3]=1}
  MI[name]=[off,n];push(p);push(q);push(c)}
const arr=g=>g.build?[g.p,g.n,g.c]:[g.attributes.position.array,g.attributes.normal.array,g.attributes.color.array];
const add=(name,g,inner)=>{const a=arr(g);if(a[0].length)put(name,...a,inner)};
// triangoli con chiave di posizione
const tris=g=>{const[p,n,c]=arr(g),o=[];for(let i=0;i<p.length;i+=9){let k='';for(let j=0;j<9;j++)k+=Math.round(p[i+j]*500)+',';o.push([k,Array.from(p.slice(i,i+9)),Array.from(n.slice(i,i+9)),Array.from(c.slice(i,i+9))])}return o};
const fromTris=(name,t,inner)=>{if(t.length)put(name,t.flatMap(q=>q[1]),t.flatMap(q=>q[2]),t.flatMap(q=>q[3]),inner)};
const W={};
initGfx($('c'));
// azioni registrate invece che eseguite
let rec=null;openCont=i=>rec=['cont',i];pickUp=t=>rec=['pick',t.id];altar=()=>rec=['altar'];openShop=()=>rec=['shop'];climb=(L,d)=>rec=['climb',L,!!d];openStore=(k,n,s)=>rec=['store',k,n,s];squirrel=()=>rec=['squirrel'];openShelter=i=>rec=['shelter',i];
const iaOut=i=>{rec=null;i.a();return{x:i.x,y:i.y,z:i.z,r:i.r,a:rec}};
S={sh:{},structs:[],picked:{},cut:{},cont:{},bags:[],w:{rain:0}};for(const id in SHELTERS)S.sh[id]={own:false,ups:[],hp:300};
buildTerrainMap();const n0=scene.children.length;makeTerrain();add('terrain',scene.children[n0].geometry);
buildTown();buildFarm();buildMil();buildFantasy();plant();
const zones=[];for(const[k,g]of SG){add('zone_'+k,g);zones.push('zone_'+k)}W.zones=zones;
W.houses=HOUSES.map((h,i)=>{h.walls.forEach((w,j)=>add(`h${i}_w${j}`,w.m.geometry));add(`h${i}_r`,h.roof.geometry);return{x:h.x,z:h.z,w:h.w,d:h.d,y:h.y,h:h.h,door:h.door,kind:h.kind,dx:h.dx,dz:h.dz,dn:h.dn,outs:h.walls.map(w=>w.out)}});
add('fox',W3.fox.geometry);W.fox=[W3.fox.position.x,W3.fox.position.y,W3.fox.position.z,W3.fox.rotation.y];
W.heights=Array.from(HMAP).map(v=>+v.toFixed(4));
const vg=vegGeos();for(const k in vg)add('v_'+k,vg[k]);
W.veg={};for(const k in VEG)W.veg[k]=VEG[k].userData.tmp.map(t=>[+t.x.toFixed(3),+t.y.toFixed(3),+t.z.toFixed(3),+t.s.toFixed(3),+t.ry.toFixed(3),typeof t.c==='number'?t.c:-1,t.id===undefined?-1:t.id]);
const seen=new Set(),colOut=c=>{const o={k:c.k};for(const q of['x','z','r','r0','r1','th','x0','x1','y0','y1','z0','z1','a0','a1','ax','rev','nostand','thin','shell','zonly','off','sh'])if(c[q]!==undefined)o[q]=c[q]===true?1:c[q];if(c.gaps)o.gaps=c.gaps;if(c.hole)o.hole=c.hole;if(c.tree)o.tree=c.tree.id;if(c.house)o.house=HOUSES.indexOf(c.house);if(c.roofOf)o.roof=HOUSES.indexOf(c.roofOf);return o};
W.cols=[];for(const a of C.cells.values())for(const c of a)if(!seen.has(c)){seen.add(c);W.cols.push(colOut(c))}
W.ia=IA.map(iaOut);W.cont=CONT.map(c=>({n:c.n,tbl:c.tbl,q:c.q,x:c.x,y:c.y,z:c.z}));W.lamps=LAMPS.map(l=>({...l}));W.initial=INITIAL;W.glow=NIGHTGLOW;
// rifugi: ogni triangolo sa in quali combinazioni di potenziamenti esiste
const matN=new Map(Object.entries(MAT).map(([k,v])=>[v,k]));W.sh={};
for(const id in SHELTERS){const ups=SHELTERS[id].ups.map(u=>u.id),N=1<<ups.length,T_=new Map(),C_=new Map(),I_=new Map(),L_=new Map();const mark=(M,k,v,m)=>{let e=M.get(k);if(!e)M.set(k,e={v,b:new Uint8Array(N/8<1?1:N/8)});e.b[m>>3]|=1<<(m&7)};let s;
  const reqOk=m=>SHELTERS[id].ups.every((u,i)=>!(m>>i&1)||!u.req||(m>>ups.indexOf(u.req)&1));
  for(let m=0;m<N;m++){if(!reqOk(m))continue;S.sh[id].ups=ups.filter((_,i)=>m>>i&1);_jr=rng(4242);buildShelter(id);s=SH[id];
    s.meshes.slice(0,-1).forEach(q=>{const mk=matN.get(q.m.material),tag=mk+'|'+(q.shell?1:0)+'|'+(q.fy===undefined?'':q.fy.toFixed(2));for(const t of tris(q.m.geometry))mark(T_,tag+'#'+t[0],t,m)});
    s.cols.forEach(c=>{const o=colOut(c);if(o.sh)delete o.off;const k=JSON.stringify(o);mark(C_,k,o,m)});s.ias.forEach(i=>{const o=iaOut(i);mark(I_,JSON.stringify(o),o,m)});s.lamps.forEach(l=>mark(L_,JSON.stringify(l),{...l},m))}
  const hex=b=>Array.from(b,v=>v.toString(16).padStart(2,'0')).join('');
  const groups=new Map();for(const[k,e]of T_){const tag=k.split('#')[0]+'@'+hex(e.b);let g=groups.get(tag);if(!g)groups.set(tag,g=[]);g.push(e.v)}
  const parts=[];let gi=0;for(const[tag,t]of groups){const[h,b]=tag.split('@'),[mat,shell,fy]=h.split('|'),name=`sh_${id}_${gi++}`;fromTris(name,t,mat==='inner');parts.push({m:name,mat,shell:+shell,fy:fy===''?null:+fy,b})}
  for(const own of[0,1]){S.sh[id].own=!!own;_jr=rng(4242);buildShelter(id);add(`sign_${id}_${own}`,SH[id].meshes.at(-1).m.geometry)}S.sh[id].own=false;s=SH[id];
  const L=M=>[...M.values()].map(e=>({...e.v,b:hex(e.b)}));
  W.sh[id]={x:s.x,y:s.y,z:s.z,R:s.R,shell:s.shell,spot:s.spot,base:s.base,spawn:s.spawn,ladder:s.ladder||null,ups,parts,cols:L(C_),ia:L(I_),lamps:L(L_)}}
// strutture
for(const t in SM){const v=t==='muro_porta'||t==='porta_casa'?[['',{open:false}],['_open',{open:true}]]:t==='barile'?[['',{w:0}],['_full',{w:9}]]:[['',{}]];for(const[sfx_,st]of v){_jr=rng(18);const g=new Geo();SM[t](g,t==='pavimento'?null:{x:0,y:0,z:0,st});add('st_'+t+sfx_,g)}}
W.scol=SCOL;
const STG=[.05,.2,.35,.5,.65,.8,.95,1];for(const c in CROPS)STG.forEach((g,i)=>{for(const dry of[0,1]){_jr=rng(3);const s={st:{p:[{c,g,w:dry?0:50},null,null,null]},mesh:new T.Object3D()};plotMesh(s);const a=s.pm.geometry.attributes.position.array;for(let q=0;q<a.length;q+=3)a[q]+=.7;add(`crop_${c}_${i}_${dry}`,s.pm.geometry)}});
// personaggi
rigGeos();for(const k in RIG)add('rig_'+k,RIG[k].geometry);add('rabbit',W3.rab.geometry);
{const g=new Geo(0);for(let i=0;i<5;i++)g.cone(0,0,.14,.05,.32,i%2?0xffe070:0xfff6c8,4,Math.PI/2+(i-2)*.16,(i%3-1)*.35);add('mflash',g)}
for(const[n,b]of[['sack',{}],['sack_body',{body:1}]]){const g=new Geo();g.sph(0,.2,0,.32,b.body?0x3a78b4:0xa8834f,1,.75,1,1);g.cyl(0,.42,0,.12,.07,.14,b.body?0x2f649a:0x8a6a3e,7);g.torus(0,.37,0,.09,.02,ROPE,Math.PI/2);add(n,g)}
{const g=new Geo();CTYPE.cassa_mil.g(g);g.box(0,.75,0,.3,.2,.3,0xd8402f);add('sack_big',g)}
makeFar();add('far',W3.far.geometry);
// armi scomposte: corpo, parti di serie, moduli
W.wpn={};for(const id in ITEMS){const it=ITEMS[id];if(!it.gun&&!it.melee){continue}const B=m=>{_jr=rng(9);return itemGeo(id,{mods:m})};const g0=B({}),t0=tris(g0),k0=new Set(t0.map(t=>t[0]));const o={tip:g0.tip,mods:{},defs:{}},defK=new Set();
  for(const s of it.slots){let rem=null;for(const m of Object.values(ITEMS)){if(m.slot!==s||m.only&&!m.only.includes(id))continue;const g=B({[s]:m.id}),t=tris(g),k=new Set(t.map(q=>q[0]));fromTris(`w_${id}_${m.id}`,t.filter(q=>!k0.has(q[0])));o.mods[m.id]={tip:g.tip};const gone=t0.filter(q=>!k.has(q[0]));if(gone.length&&!rem){rem=gone;gone.forEach(q=>defK.add(q[0]))}}if(rem){fromTris(`w_${id}_def_${s}`,rem);o.defs[s]=1}}
  fromTris(`w_${id}`,t0.filter(q=>!defK.has(q[0])));W.wpn[id]=o}
// icone e mappa
const icons={};for(const id in ITEMS){icons[id]=icon(id,ITEMS[id].gun||ITEMS[id].melee?{mods:{}}:null,96);for(const k in ICONS)delete ICONS[k]}
P={x:0,z:0,y:0};S.bags=[];S.drop=null;for(const id in SHELTERS)S.sh[id].own=false;const cv=document.createElement('canvas');cv.width=cv.height=1440;drawMap(cv);const map=mapBase.toDataURL();
// suoni
const audio={};const wav=(b)=>{const d=b.getChannelData(0);let mx=0;for(const v of d)mx=Math.max(mx,Math.abs(v));const o=new Int16Array(d.length),k=mx>.98?.98/mx:1;for(let i=0;i<d.length;i++)o[i]=d[i]*k*32767;const u=new Uint8Array(o.buffer);let s='';for(let i=0;i<u.length;i+=8192)s+=String.fromCharCode(...u.subarray(i,i+8192));return btoa(s)};
const SR=44100;const offl=async(dur,f)=>{const c=new OfflineAudioContext(1,Math.ceil(dur*SR),SR);let t0=0;const px=new Proxy(c,{get(o,k){if(k==='currentTime')return t0;const v=o[k];return typeof v==='function'?v.bind(o):v}});AC=px;master=c.createGain();master.connect(c.destination);noiseBuf=c.createBuffer(1,SR*2,SR);const d=noiseBuf.getChannelData(0);for(let i=0;i<d.length;i++)d[i]=Math.random()*2-1;const st=window.setTimeout;window.setTimeout=(g,ms)=>{const q=t0;t0=ms/1000;g();t0=q};try{f(c)}finally{window.setTimeout=st}return wav(await c.startRendering())};
const DUR={shot:1.1,silshot:.25,bow:.3,dry:.08,reload:.5,swing:.3,hit:.25,bonk:.25,chop:.3,fall:1.6,build:.35,step:.15,moan:1.2,scream:1.2,hurt:.3,eat:.6,drink:.6,pick:.15,open:.4,click:.06,no:.2,good:.9,magic:1.2,water:.6,boom:1.2,plane:9,owl:1.2,bird:.9,cricket:.4,thunder:3};
const VAR={shot:['pistola','pompa','carabina','caccia'],step:['','wood','water']};
for(const n in DUR){const ks=VAR[n]||[''];for(const k of ks)for(let v=0;v<(['step','moan','bird','hit','chop','swing','cricket'].includes(n)?4:1);v++)audio[n+(k?'_'+k:'')+'_'+v]=await offl(DUR[n],()=>SFX[n](1,k))}
const loopN=(type,f,q)=>offl(6,c=>{const b=c.createBuffer(1,6*SR,SR),d=b.getChannelData(0),X=SR;const raw=new Float32Array(7*SR);for(let i=0;i<raw.length;i++)raw[i]=Math.random()*2-1;for(let i=0;i<d.length;i++)d[i]=i<X?raw[i]*Math.sqrt(i/X)+raw[6*SR+i]*Math.sqrt(1-i/X):raw[i];const s=c.createBufferSource();s.buffer=b;s.loop=true;const fl=c.createBiquadFilter();fl.type=type;fl.frequency.value=f;fl.Q.value=q;s.connect(fl);fl.connect(master);s.start()});
audio.loop_wind=await loopN('lowpass',320,.6);audio.loop_rain=await loopN('highpass',1800,.3);audio.loop_fire=await loopN('bandpass',500,1.5);audio.loop_sea=await loopN('lowpass',500,.4);
// musica: due letti sonori in anello
const music=(ch,bar,mel,low)=>offl(ch.length*bar,c=>{const D=ch.length*bar;const note=(f,t,d,v,ty,cut)=>{for(const w of[0,-D]){const o=c.createOscillator(),g=c.createGain(),l=c.createBiquadFilter();const s=t+w;if(s+d<0)continue;const a=Math.min(d*.4,2);o.type=ty;o.frequency.value=f;l.type='lowpass';l.frequency.value=cut;const at=Math.max(0,s);g.gain.setValueAtTime(s<0?v*Math.max(0,Math.min(1,(d+s)/a)):0,at);if(s>=0){g.gain.linearRampToValueAtTime(v,s+a);g.gain.setValueAtTime(v,s+d-a);}g.gain.linearRampToValueAtTime(0,s+d);o.connect(l);l.connect(g);g.connect(master);o.start(at);o.stop(s+d)}};
  const hz=m=>440*Math.pow(2,(m-69)/12);ch.forEach((k,i)=>{k.forEach((m,j)=>{note(hz(m)*1.003,i*bar,bar+2,.05,'sawtooth',low?420:760);note(hz(m)*.997,i*bar,bar+2,.05,'triangle',1200)});note(hz(k[0]-12),i*bar,bar+1,.1,'sine',400)});
  mel.forEach(([b,m,d])=>{const t=b*bar,o=c.createOscillator(),g=c.createGain();o.type='triangle';o.frequency.value=hz(m);g.gain.setValueAtTime(0,t);g.gain.linearRampToValueAtTime(.09,t+.01);g.gain.exponentialRampToValueAtTime(.0005,Math.min(D,t+d));o.connect(g);g.connect(master);o.start(t);o.stop(Math.min(D,t+d))});
  if(low)for(let t=0;t<D-.4;t+=bar/4)for(const q of[0,.28]){const o=c.createOscillator(),g=c.createGain();o.frequency.setValueAtTime(70,t+q);o.frequency.exponentialRampToValueAtTime(38,t+q+.2);g.gain.setValueAtTime(q?.12:.2,t+q);g.gain.exponentialRampToValueAtTime(.001,t+q+.3);o.connect(g);g.connect(master);o.start(t+q);o.stop(t+q+.32)}});
audio.music_calm=await music([[50,57,62,65],[46,53,58,62],[53,57,60,65],[48,55,60,64],[50,57,62,65],[43,50,58,62],[45,52,57,61],[45,52,57,64]],6,[[0,74,3],[.25,77,3],[.5,76,3],[1,74,3],[1.5,70,3],[2,72,3],[2.25,77,3],[2.5,81,4],[3,79,3],[3.5,76,3],[4,74,3],[4.25,77,3],[4.5,81,3],[5,82,3],[5.5,79,3],[6,76,3],[6.5,73,4],[7.25,69,3]]);
audio.music_tense=await music([[38,45,50,53],[38,45,51,54],[36,43,50,53],[37,44,49,52]],4.8,[],1);
let bin=new Uint8Array(off),o=0;for(const c of chunks){bin.set(c,o);o+=c.length}
window.__bin=bin;const data={ITEMS,POCKETS,SLOT_N,CROPS,RECIPES,STRUCTS,LOOT,SHOP,VALUE,VALUE_OVR,SKILLS,SHELTERS,QUESTS,PARTS,KIND,CLOTH,PANT,FLATS,PATHS};
return{W,MI,icons,map,audio,data,size:off}};
window.binPart=(a,b)=>{const u=window.__bin.subarray(a,b);let s='';for(let i=0;i<u.length;i+=32768)s+=String.fromCharCode(...u.subarray(i,i+32768));return btoa(s)};
