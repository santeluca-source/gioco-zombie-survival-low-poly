// Avvio, comandi e ciclo principale
let locked=false,lastT=0,saveT=0,fpsA=60,fpsT=0,menuA=0,sens=1;
const canvas=$('c');
function lock(){if(TOUCH||!running)return;try{const r=canvas.requestPointerLock();r&&r.catch&&r.catch(()=>{})}catch(e){}}
function toMenu(){running=false;paused=true;save();document.body.classList.add('menu');document.body.classList.remove('play');$('menu').hidden=false;$('pause').hidden=true;$('b-cont').hidden=!loadRaw();document.exitPointerLock&&document.exitPointerLock();S.t=17.6+Math.floor(S.t/24)*24;S.w.rain=S.w.to=0;S.w.cloud=.4;menuCrowd()}
function start(isNew,data){audioInit();const raw=data||(!isNew&&loadRaw());for(let i=EN.length-1;i>=0;i--)rmCorpse(EN[i],i);RAB.length=0;try{if(raw)loadGame(raw);else newGame()}catch(e){console.error(e);newGame()}
  Object.assign(PL_,{dead:false,vy:0,ladder:null,hurtT:0,rel:0,atk:0,aim:0,crouch:0,use:null,panic:0,ground:true,fp:false});CAM.yaw=P.yaw;CAM.pitch=.16;running=true;paused=false;ui.close(1);$('menu').hidden=true;$('pause').hidden=true;document.body.classList.remove('menu');document.body.classList.add('play');heldKey='-';refreshHeld();lock();hudK={};
  if(!raw){ui.day(1);caption('Sono finiti i giorni normali. Ne è rimasto *uno alla volta*.');caption('La *torre d\'acqua* è a pochi passi. A nord-ovest, l\'albero più grande della foresta.');caption(TOUCH?'Cammina con la *leva*, guarda trascinando a destra.':'*WASD* muovi, *E* interagisci, *TAB* zaino, *B* costruisci.');caption('Fanno rumore i passi, le porte, *gli spari*. Loro ascoltano.')}save()}
function pause(on){if(!running||PL_.dead)return;paused=on;$('pause').hidden=!on;if(on){save();document.exitPointerLock&&document.exitPointerLock()}else lock()}
/* ---------- tastiera e mouse ---------- */
const KEY={};
addEventListener('keydown',e=>{if(!running)return;const k=e.code;if(['Tab','Space','ArrowUp','ArrowDown'].includes(k))e.preventDefault();if(e.repeat)return;KEY[k]=1;
  if(ui.drag&&k==='KeyR'){ui.drag.rot();return}
  if(k==='Escape'||k==='KeyP'){if(ui.open()&&!PL_.dead)ui.close();else if(build.on)setBuild(null);else pause(!paused);return}
  if(paused||PL_.dead)return;const tab={Tab:'zaino',KeyI:'zaino',KeyB:'costruisci',KeyM:'mappa',KeyK:'abilita',KeyH:'salute',KeyN:'crea',KeyJ:'obiettivi'}[k];
  if(tab){if(k==='KeyB'&&build.on){setBuild(null);return}if(ui.open())(ui.tab===tab||k==='Tab')?ui.close():openPanel(tab);else openPanel(tab);return}
  if(ui.open()){if(k==='KeyE')ui.close();return}
  if(k==='KeyE')interact();if(k==='KeyR'){if(build.on)build.r=(build.r+1)%4;else reload()}if(k==='Space')IN.jump=1;if(k==='KeyC')PL_.crouch=PL_.crouch?0:1;if(k==='KeyF'){PL_.light=!PL_.light;sfx('click')}if(k==='Digit1')setAct('prim');if(k==='Digit2')setAct('sec');if(k==='Digit3')setAct('mel');if(k==='KeyQ')quickUse('med');if(k==='KeyZ')quickUse('food');if(k==='KeyX')quickUse('water');if(k==='Equal'||k==='NumpadAdd'||k==='BracketRight')lvl(1);if(k==='Minus'||k==='NumpadSubtract'||k==='Slash')lvl(-1)});
addEventListener('keyup',e=>{KEY[e.code]=0});addEventListener('blur',()=>{for(const k in KEY)KEY[k]=0;IN.fire=IN.aim=0});
const lvl=d=>{if(build.on){const s=build.t==='pavimento'?1.4:build.t==='tetto'?1.4:2.8;build.lvl=clamp(build.lvl+d*s,-2.8,28);build.lvl=Math.abs(build.lvl)<.01?0:build.lvl}};
document.addEventListener('pointerlockchange',()=>{locked=document.pointerLockElement===canvas;if(!locked&&running&&!ui.open()&&!PL_.dead&&!paused&&!TOUCH)pause(true)});
const look=(dx,dy)=>{const k=.0023*sens*(camera.fov/62);CAM.yaw-=dx*k;CAM.pitch=clamp(CAM.pitch+dy*k,-1.15,1.25)};
let edge=0;addEventListener('mousemove',e=>{if(!running||paused||ui.open()||TOUCH)return;look(clamp(e.movementX,-200,200),clamp(e.movementY,-200,200));edge=locked?0:e.clientX<innerWidth*.05?-1:e.clientX>innerWidth*.95?1:0});
canvas.addEventListener('mousedown',e=>{if(TOUCH||!running||paused||ui.open())return;audioInit();if(!locked)lock();if(build.on){if(e.button===0)placeBuild();if(e.button===2)setBuild(null);return}if(e.button===0){IN.fire=1}if(e.button===2)IN.aim=1});
addEventListener('mouseup',e=>{if(TOUCH)return;if(e.button===0)IN.fire=0;if(e.button===2)IN.aim=0});addEventListener('contextmenu',e=>e.preventDefault());
addEventListener('wheel',e=>{if(!running||paused||ui.open())return;if(build.on)lvl(e.deltaY<0?1:-1);else CAM.dist=clamp(CAM.dist*(e.deltaY>0?1.12:.89),2.6,15)},{passive:true});
/* ---------- comandi a tocco ---------- */
function touchInit(){document.body.classList.add('touch');let jid=null,jx=0,jy=0,lid=null,lx=0,ly=0;const st=$('stick'),kn=st.firstElementChild;
  canvas.addEventListener('pointerdown',e=>{if(!running||paused||ui.open())return;audioInit();if(e.clientX<innerWidth*.42&&jid===null){jid=e.pointerId;jx=e.clientX;jy=e.clientY;st.style.left=jx+'px';st.style.top=jy+'px';st.classList.add('on')}else if(lid===null){lid=e.pointerId;lx=e.clientX;ly=e.clientY}});
  addEventListener('pointermove',e=>{if(e.pointerId===jid){let dx=e.clientX-jx,dy=e.clientY-jy,l=hyp(dx,dy),m=52;if(l>m){dx*=m/l;dy*=m/l}IN.mx=dx/m;IN.mz=-dy/m;IN.run=l>m*1.35&&dy<0;kn.style.transform=`translate(${dx}px,${dy}px)`}else if(e.pointerId===lid){look((e.clientX-lx)*2.6,(e.clientY-ly)*2.6);lx=e.clientX;ly=e.clientY}});
  const end=e=>{if(e.pointerId===jid){jid=null;IN.mx=IN.mz=IN.run=0;st.classList.remove('on');kn.style.transform=''}if(e.pointerId===lid)lid=null};addEventListener('pointerup',end);addEventListener('pointercancel',end);
  const A={fire:[()=>{if(build.on)placeBuild();else IN.fire=1},()=>IN.fire=0],aim:[()=>IN.aim=IN.aim?0:1],use:[()=>interact()],rel:[()=>build.on?build.r=(build.r+1)%4:reload()],jump:[()=>build.on?lvl(1):IN.jump=1],crouch:[()=>build.on?lvl(-1):PL_.crouch=PL_.crouch?0:1],bag:[()=>openPanel('zaino')],build:[()=>build.on?setBuild(null):openPanel('costruisci')],light:[()=>PL_.light=!PL_.light],swap:[()=>{const o=['prim','sec','mel'],i=o.indexOf(S.act);for(let k=1;k<4;k++){const n=o[(i+k)%3];if(S.eq[n]){setAct(n);break}}}],heal:[()=>quickUse('med')],pause:[()=>pause(true)]};
  document.querySelectorAll('#tc button').forEach(b=>{const a=A[b.dataset.b];b.addEventListener('pointerdown',e=>{e.preventDefault();e.stopPropagation();audioInit();if(running&&!paused&&!ui.open()&&!PL_.dead)a[0]()});if(a[1])for(const v of['pointerup','pointercancel','pointerleave'])b.addEventListener(v,a[1])})}
/* ---------- ciclo ---------- */
function menuCrowd(){for(let i=EN.length-1;i>=0;i--)rmCorpse(EN[i],i);const s=SH[W3.mshot||'sequoia'];for(let i=0;i<46;i++){const a=rand(.2,2.9),r=rand(9.5,20),e=spawnEnemy(Math.random()<.08?'bruto':'zomb',s.x+Math.cos(a)*r,s.z+Math.sin(a)*r);e.yaw=Math.atan2(s.x-e.x,s.z-e.z);e.st='chase';e.up=Math.random()<.7}}
function step(dt){U.time.value+=dt;
  if(!running){menuA+=dt*.035;const s=SH.sequoia,a=1.15+Math.sin(menuA)*.45;camera.position.set(s.x+Math.cos(a)*25,s.y+5+Math.sin(menuA*1.7)*1.1,s.z+Math.sin(a)*25);const wide=innerWidth>innerHeight;camera.lookAt(s.x+(wide?-5*Math.sin(a)*-1:0),s.y+(wide?7:11),s.z+(wide?-5*Math.cos(a):0));if(camera.fov!==62){camera.fov=62;camera.updateProjectionMatrix()}for(const e of EN)e.ph+=dt*1.6;P.x=s.x;P.z=s.z+9;P.y=s.y;PL_.inside=null;PL_.fp=true;postMat.uniforms.scope.value=0;postMat.uniforms.hurt.value=0;updEnv(dt);for(const id in SH)for(const m of SH[id].meshes){if(m.orig)m.m.material=m.orig;m.m.visible=true}drawChars(dt);updFx(dt);if(glowDirty)rebuildGlow();return}
  if(!paused){
    if(PL_.stop>0){PL_.stop-=dt;dt*=.25}
    if(!TOUCH){IN.mz=ui.open()?0:(KEY.KeyW||KEY.ArrowUp?1:0)-(KEY.KeyS||KEY.ArrowDown?1:0);IN.mx=ui.open()?0:(KEY.KeyA||KEY.ArrowLeft?1:0)-(KEY.KeyD||KEY.ArrowRight?1:0);IN.mx=-IN.mx;IN.run=KEY.ShiftLeft||KEY.ShiftRight;if(edge&&!ui.open())CAM.yaw-=edge*dt*1.8}
    const n=Math.ceil(dt/.034),h=dt/n;for(let i=0;i<n;i++){updPlayer(h);updEnemies(h);updRab(h)}
    if(!PL_.dead){S.t+=dt*.02;survive(dt*.02);worldTick(dt*.02);population(dt)}findIA();updBuild();bagMeshes();
    if(near===null&&!ui.open()){}saveT+=dt;if(saveT>25){saveT=0;save()}
    if(ui.ext&&ui.tab==='zaino'&&ui.ref){}}
  updCam(dt);updEnv(dt);cutaway();drawChars(dt);updFx(dt);if(glowDirty)rebuildGlow();updHud(dt)}
function loop(t){requestAnimationFrame(loop);const raw=(t-lastT)/1000,dt=Math.min(.1,raw);lastT=t;if(document.hidden)return;try{step(dt);renderFrame()}catch(e){if(!W3.err){W3.err=e;console.error(e)}}
  fpsA=lerp(fpsA,1/Math.max(raw,.001),.05);fpsT+=dt;if(fpsT>4&&!W3.noDyn){fpsT=0;if(fpsA<34&&dynRes>.55){dynRes-=.15;resize()}else if(fpsA>57&&dynRes<1){dynRes=Math.min(1,dynRes+.1);resize()}}}
function setQ(q){Q=q;dynRes=1;for(const k of['grass','flw'])if(VEG[k])VEG[k].count=Math.floor(VEG[k].userData.full*QUAL[q].grass);resize();document.querySelectorAll('[data-q]').forEach(b=>b.classList.toggle('on',b.dataset.q===q));try{localStorage.setItem('radici-q',q)}catch(e){}}
function boot(hot){
  try{initGfx(canvas)}catch(e){$('load').innerHTML='<p>Questo browser non riesce ad avviare la grafica 3D (WebGL 2). Prova con Chrome, Edge o Firefox aggiornati.</p>';return}
  let q=TOUCH?'bassa':'media';try{const s=localStorage.getItem('radici-q');if(QUAL[s])q=s}catch(e){}Q=q;
  buildWorld();rigGeos();initFx();setQ(q);newGame();refreshHeld();if(TOUCH)touchInit();
  $('hbody').innerHTML=BODY_SVG;$('b-new').onclick=()=>{if(loadRaw()&&!$('b-new').dataset.sure){$('b-new').dataset.sure=1;$('b-new').textContent='Cancella e ricomincia?';return}start(true)};$('b-cont').onclick=()=>start(false);$('b-res').onclick=()=>pause(false);$('b-menu').onclick=()=>toMenu();document.querySelectorAll('[data-q]').forEach(b=>b.onclick=()=>setQ(b.dataset.q));$('vol').oninput=e=>{vol=e.target.value/100;if(master)master.gain.value=vol};$('sens').oninput=e=>{sens=e.target.value/100};
  $('b-cont').hidden=!loadRaw();$('load').hidden=true;$('menu').hidden=false;document.body.classList.add('menu');S.t=17.6;S.w.cloud=.4;menuCrowd();document.addEventListener('visibilitychange',()=>{if(document.hidden&&running&&!paused&&!PL_.dead)pause(true)});addEventListener('pagehide',()=>running&&save());requestAnimationFrame(loop);if(hot&&hot.g){start(false,hot.g);pause(true)}}
const HOT=window.claude&&window.claude.hot;if(HOT&&HOT.snapshot)HOT.snapshot(()=>running&&S?JSON.parse(JSON.stringify({g:packSave()})):{});
const go=d=>setTimeout(()=>boot(d),60);HOT&&HOT.ready?HOT.ready(go):go(HOT&&HOT.data||{});
