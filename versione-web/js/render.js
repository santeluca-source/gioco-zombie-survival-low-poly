// Personaggi animati, effetti, camera, luce e meteo
const RIG={},MAXR=170;
function rigGeos(){const G={};const W=0xffffff;
  let g=G.torso=new Geo(.01);g.cyl(0,.27,0,.2,.17,.5,W,10);g.cyl(0,.02,0,.175,.18,.08,0xcfcfcf,10);g.sph(0,.5,0,.2,W,1,.42,.9,1,1);for(const s of[-1,1])g.sph(s*.2,.47,0,.095,W,1,1,1,1,1);g.box(0,.27,.168,.012,.42,.02,0x9a9a9a);g.box(.085,.36,.155,.075,.075,.03,0xd8d8d8);for(const s of[-1,1])g.box(s*.05,.52,.12,.07,.035,.09,0xeeeeee,s*.4,.5);
  g=G.head=new Geo(.01);g.sph(0,.17,0,.17,W,.95,1.1,1,2,1);g.cyl(0,-.02,0,.065,.075,.12,0xe2e2e2,8);for(const s of[-1,1])g.sph(s*.165,.16,0,.042,W,.5,1,.8,1,1);g.sph(0,.14,.175,.032,0xe8e8e8,.8,1,1,1,1);
  g=G.faceH=new Geo(0);for(const s of[-1,1]){g.sph(s*.066,.2,.142,.036,0xffffff,1,1.15,.6,1,1);g.sph(s*.062,.2,.163,.017,0x2a1a12,1,1.1,.6,1,1);g.box(s*.068,.256,.158,.07,.014,.02,0x3a2416,0,0,s*-.12)}g.box(0,.075,.158,.07,.014,.02,0x7a2a20);
  g=G.faceZ=new Geo(0);for(const s of[-1,1]){g.sph(s*.07,.205,.138,s>0?.05:.042,0xfaf6da,1,1.1,.7,1,1);g.sph(s*.07+(s>0?.012:-.008),.2+(s>0?.012:-.01),.172,.013,0x1d120c,1,1,.6,1,1)}g.sph(0,.07,.145,.055,0x3a1a1a,1.1,.7,.5,1,1);g.box(-.025,.093,.17,.02,.022,.015,0xf0e8c0);g.box(.03,.05,.17,.02,.02,.015,0xf0e8c0);
  g=G.hair=new Geo(.03);g.sph(0,.215,-.022,.178,W,1,.98,1,1);for(let i=0;i<5;i++)g.cone(-.1+i*.05,.27,.13,.045,.1,0xe6e6e6,4,2.4,0,(i-2)*.2);for(const s of[-1,1])g.box(s*.155,.18,.03,.03,.12,.08,0xe6e6e6);
  g=G.hat=new Geo(.01);g.sph(0,.25,-.012,.204,W,1,.84,1.02,2,1);g.torus(0,.24,-.006,.182,.04,0xd8d8d8,Math.PI/2);
  g=G.armU=new Geo(.01);g.cyl(0,-.13,0,.08,.07,.27,W,8);g.cyl(0,-.265,0,.076,.076,.04,0xdadada,8);
  g=G.armL=new Geo(.01);g.sph(0,0,0,.055,W,1,1,1,1,1);g.cyl(0,-.12,0,.052,.043,.24,W,7);g.sph(0,-.27,.005,.055,W,.8,1.1,.95,1,1);g.beam(.03,-.26,.03,.045,-.3,.06,.018,W,4);
  g=G.legU=new Geo(.01);g.cyl(0,-.21,0,.1,.08,.45,W,8);g.sph(0,0,0,.105,W,1,1,1,1,1);
  g=G.legL=new Geo(.01);g.sph(0,0,0,.078,W,1,1,1,1,1);g.cyl(0,-.18,0,.078,.075,.36,W,8);g.cyl(0,-.35,0,.082,.082,.04,0xd0d0d0,8);
  g=G.shoe=new Geo(.01);g.box(0,-.4,.045,.12,.085,.25,0x5a3420);g.box(0,-.44,.045,.13,.025,.27,0x2c1c14);
  g=G.skirt=new Geo(.02);g.cyl(0,-.2,0,.17,.32,.5,W,9);
  g=G.twig=new Geo();for(let i=0;i<6;i++){const a=i*1.05;g.beam(Math.cos(a)*.1,.3,Math.sin(a)*.08,Math.cos(a)*.26,.52+(i%3)*.08,Math.sin(a)*.2,.03,0x6a4428,4,.008)}for(let i=0;i<4;i++)g.sph(Math.cos(i*1.6)*.22,.55+(i%2)*.1,Math.sin(i*1.6)*.16,.08,0x6f9643,1.2,.6,1,0);g.box(0,-.3,.17,.3,.4,.05,0x7a4a2c);
  g=G.spore=new Geo(0);for(const[x,y,z,r]of[[.12,.45,-.16,.13],[-.1,.3,-.18,.11],[.05,.14,-.17,.08],[-.17,.52,-.05,.08],[.02,.95,-.02,.13]])g.sph(x,y,z,r,0x6ff0d8,1,.6,1,1);
  g=G.pack=new Geo(.02);g.box(0,.27,-.25,.32,.38,.18,W);g.box(0,.44,-.25,.3,.07,.2,0xe0e0e0);g.box(0,.2,-.35,.22,.17,.05,0xd8d8d8);g.cyl(0,.52,-.24,.05,.05,.34,0x4d7a9a,7,0,0,Math.PI/2);for(const s of[-1,1])g.box(s*.11,.32,.01,.035,.36,.38,0xbcbcbc);
  g=G.vest=new Geo(.02);g.cyl(0,.27,0,.225,.2,.42,W,10);for(const s of[-1,0,1])g.box(s*.11,.14,.2,.09,.13,.06,0xcccccc);
  g=G.gun=gunGeo('carabina');
  const M={};for(const k in G)M[k]=k==='spore'?MAT.glow:MAT.char;
  for(const k in G){const im=new T.InstancedMesh(G[k].build(),M[k],MAXR);im.castShadow=k!=='faceH'&&k!=='faceZ';im.receiveShadow=true;im.frustumCulled=false;im.count=0;im.setColorAt(0,new T.Color(1,1,1));RIG[k]=im;scene.add(im)}
  const rb=new Geo();rb.sph(0,.14,0,.13,0xb08a62,.9,.9,1.3,1);rb.sph(0,.25,.14,.085,0xb99470);for(const s of[-1,1])rb.box(s*.035,.38,.12,.03,.16,.02,0xc9a688,0,-.2);rb.sph(0,.17,-.17,.05,0xf6efe0);for(const s of[-1,1])rb.sph(s*.05,.27,.2,.012,0x1d120c);W3.rab=new T.InstancedMesh(rb.build(),MAT.char,12);W3.rab.castShadow=true;W3.rab.frustumCulled=false;scene.add(W3.rab)}
const mA=()=>new T.Matrix4(),Mt={root:mA(),torso:mA(),head:mA(),aL:mA(),aR:mA(),bL:mA(),bR:mA(),lL:mA(),lR:mA(),kL:mA(),kR:mA()},_loc=mA(),HAND=mA();
const jt=(o,p,x,y,z,rx=0,ry=0,rz=0,s=1)=>o.multiplyMatrices(p,_loc.compose(_v.set(x,y,z),_q.setFromEuler(_e.set(rx,ry,rz,'YXZ')),_s.set(s,s,s)));
let _white=new T.Color(1,1,1),_col=new T.Color();
function part(k,m,c){const im=RIG[k];if(im.count>=MAXR)return;const i=im.count++;im.setMatrixAt(i,m);im.setColorAt(i,c===undefined?_white:_col.setHex(c))}
// a: {x,y,z,yaw,s,c{},tilt,hip,lean,legL,legR,kL,kR,aL[rx,rz,elb],aR[...],hx,hz,tw}
function rig(a){const c=a.c;_loc.identity();Mt.root.compose(_v.set(a.x,a.y,a.z),_q.setFromEuler(_e.set(a.tilt||0,a.yaw,0,'YXZ')),_s.set(a.s,a.s,a.s));
  const h=a.hip;jt(Mt.torso,Mt.root,0,h,0,a.lean||0,a.tw||0,a.rl||0);jt(Mt.head,Mt.torso,0,.58,0,a.hx||0,a.hy||0,a.hz||0);
  jt(Mt.aL,Mt.torso,.245,.47,0,a.aL[0],0,a.aL[1]);jt(Mt.aR,Mt.torso,-.245,.47,0,a.aR[0],0,a.aR[1]);jt(Mt.bL,Mt.aL,0,-.27,0,a.aL[2]);jt(Mt.bR,Mt.aR,0,-.27,0,a.aR[2]);
  jt(Mt.lL,Mt.root,.1,h,0,a.lL,0,.03);jt(Mt.lR,Mt.root,-.1,h,0,a.lR,0,-.03);jt(Mt.kL,Mt.lL,0,-.43,0,a.kL);jt(Mt.kR,Mt.lR,0,-.43,0,a.kR);
  part('torso',Mt.torso,c.shirt);part('head',Mt.head,c.skin);part(a.zf?'faceZ':'faceH',Mt.head);if(!c.bald)part('hair',Mt.head,c.hair);if(c.hat)part('hat',Mt.head,c.hat);
  part('armU',Mt.aL,c.shirt);part('armU',Mt.aR,c.shirt);part('armL',Mt.bL,c.skin);part('armL',Mt.bR,c.skin);
  if(c.skirt)part('skirt',Mt.torso,c.shirt);const lc=c.skirt?c.skin:c.pant;part('legU',Mt.lL,lc);part('legU',Mt.lR,lc);part('legL',Mt.kL,lc);part('legL',Mt.kR,lc);part('shoe',Mt.kL);part('shoe',Mt.kR);
  if(c.pack)part('pack',Mt.torso,c.pack);if(c.vest)part('vest',Mt.torso,c.vest)}
const A={aL:[0,0,0],aR:[0,0,0]};
function drawEnemies(dt){for(const e of EN){const d=hyp(e.x-camera.position.x,e.z-camera.position.z);if(d>120)continue;const a=A,sn=Math.sin(e.ph),cs=Math.cos(e.ph),mv=clamp(e.mv||0,0,5);a.x=e.x;a.y=e.y;a.z=e.z;a.yaw=e.yaw;a.s=e.s;a.c=e.c;a.zf=e.k!=='predone';a.rl=0;a.hy=0;
    if(e.dead){const t=Math.min(1,e.dt*2.6),k=t*t;a.tilt=e.fa*k*1.5;a.y+=k*.16*e.s;a.hip=.86;a.lean=0;a.tw=0;a.lL=.15;a.lR=-.1;a.kL=.2;a.kR=.35;a.aL=[-.4*k,.5*k+.1,-.3];a.aR=[-.2*k,-.9*k-.1,-.5];a.hx=0;a.hz=.3*k;rig(a)}
    else if(e.k==='predone'){a.tilt=0;const w=mv>.1?.5:0;a.hip=.87;a.lean=.06;a.tw=0;a.lL=sn*w;a.lR=-sn*w;a.kL=Math.max(0,-cs)*w*1.4;a.kR=Math.max(0,cs)*w*1.4;const ai=e.st==='shoot';a.aR=ai?[-1.5,.12,-.08]:[-.7,.1,-1.0];a.aL=ai?[-1.35,-.45,-.3]:[-.8,-.5,-.9];a.hx=a.hz=0;rig(a);jt(HAND,Mt.bR,0,-.28,.02,Math.PI/2);if(!ai)jt(HAND,Mt.torso,-.1,.12,.27,.15,1.2);part('gun',HAND);part('vest',Mt.torso,0x3f4632);if(e.fl>0&&W3.mf2){W3.mf2.position.setFromMatrixPosition(HAND);W3.mf2.t=.05}}
    else{const w=Math.min(.75,.22+mv*.14)*(mv>.08?1:0);a.tilt=0;a.hip=.86+Math.abs(sn)*.03*w;a.lean=.16+(e.k==='corr'?.22:0)+(e.hitT>0?-.35*e.hitT:0);a.rl=Math.sin(e.ph*.5)*.09;a.tw=sn*.16*w;a.lL=sn*w;a.lR=-sn*w*(e.k==='zomb'?.65:1);a.kL=Math.max(0,-cs)*w*1.5;a.kR=Math.max(0,cs)*w*1.2;
      const at=e.anim>0?Math.sin(clamp(e.anim/.55,0,1)*Math.PI):0,ch=e.st==='chase'||e.st==='hear';const up=e.climb?-2.5:e.up?-2.75:0;const b=Math.sin(e.ph*1.3)*.13;
      if(up){a.aL=[up+Math.sin(e.ph*2.2)*.3,-.2,-.15];a.aR=[up+Math.cos(e.ph*2.4)*.3,.2,-.15];a.hx=-.55;if(e.climb){a.lL=-.8+sn*.4;a.lR=-.8-sn*.4;a.kL=1.1;a.kR=1.1}}else if(ch){a.aL=[-1.35+b-at*.9,-.08,-.15-at*.3];a.aR=[-1.2-b-at*.9,.08,-.3];a.hx=-.12}else{a.aL=[-.15+sn*w*.5,.1,-.25];a.aR=[-.1-sn*w*.5,-.1,-.4];a.hx=.1}
      a.hz=Math.sin(e.ph*.37+e.s*40)*.22;rig(a);if(e.k==='cort')part('twig',Mt.head);if(e.k==='spora')part('spore',Mt.torso);if(e.burn>0&&Math.random()<.5)burst(e.x,e.y+rand(.4,1.6),e.z,0xff8a24,1,.7)}}}
const held=new T.Group();let heldKey='';
function refreshHeld(){const w=actW(),k=w?w.id+JSON.stringify(w.st&&w.st.mods)+Q:'';if(k===heldKey)return;heldKey=k;while(held.children.length){const m=held.children.pop();m.geometry.dispose()}held.userData={};if(!w)return;const g=itemGeo(w.id,w.st);const m=mesh(g,MAT.char);held.add(m);held.userData.tip=g.tip||.5;held.userData.gun=!!ITEMS[w.id].gun}
function drawPlayer(dt){const a=A,p=PL_,c={skin:0xeab48a,shirt:0xe9a51c,pant:0x3f6f9c,hair:0x4a2a18,bald:false};if(S.eq.testa)c.hat=S.eq.testa.id==='casco'?0x5c6844:0xe0301e;if(S.eq.corpo){if(S.eq.corpo.id==='giacca')c.shirt=0xa3532c;else c.vest=S.eq.corpo.id==='gilet'?0x55603f:0x7a4a2a}if(S.eq.zaino)c.pack=ITEMS[S.eq.zaino.id].m[1];
  a.x=P.x;a.y=P.y;a.z=P.z;a.yaw=P.yaw;a.s=1;a.c=c;a.zf=false;a.rl=0;a.hy=0;a.hz=0;a.tilt=0;const sn=Math.sin(p.ph),cs=Math.cos(p.ph),mv=p.moving&&!p.ladder?1:0,w=mv*(p.run?.95:.55)*(p.crouch?.7:1);p.cr=lerp(p.cr||0,p.crouch?1:0,Math.min(1,dt*10));const cr=p.cr;
  a.hip=.86-cr*.27+Math.abs(sn)*.035*w;a.lean=(p.run&&mv?.24:.03)+cr*.35;a.tw=sn*.14*w;a.lL=sn*w-cr*.95;a.lR=-sn*w-cr*.75;a.kL=Math.max(0,-cs)*w*1.6+cr*1.35;a.kR=Math.max(0,cs)*w*1.6+cr*1.3;a.hx=clamp(CAM.pitch*.5,-.4,.4)-cr*.25;
  const W=actW(),gun=W&&ITEMS[W.id].gun,long=gun&&!ITEMS[W.id].side,face=p.aim||p.shotT>0||IN.fire;a.aL=[-sn*w*.9,.1,-.25-(p.run?.8:0)];a.aR=[sn*w*.9,-.1,-.25-(p.run?.8:0)];let hold='hand';
  if(gun){if(face&&!p.rel){const pt=clamp(CAM.pitch,-.9,.9)-a.lean;a.aR=[-1.5+pt-p.recoil*.05,long?.12:.2,-.06];a.aL=[-1.38+pt,long?-.42:-.32,-.25]}else if(p.rel){const q=Math.sin(p.rel*9)*.25;a.aR=[-.9,.15,-.75];a.aL=[-.9+q,-.45,-.9+q]}else if(long){hold='chest';a.aR=[-.55,.12,-1.05];a.aL=[-.75,-.45,-.85]}else a.aR=[-.35+sn*w*.4,0,-.7]}
  else if(W&&ITEMS[W.id].melee&&!p.atk){a.aR=[-.35+sn*w*.4,-.08,-.75]}
  if(p.atk>0&&!gun){const t=1-p.atk/p.atkM,alt=p.swing%2;const k=t<.35?-t/.35:t<.6?lerp(-1,1.2,(t-.35)/.25):lerp(1.2,0,(t-.6)/.4);if(W&&W.id==='lancia'){a.aR=[-1.35,.1,-.9+Math.max(0,k)*.85];a.aL=[-1.2,-.5,-.6+Math.max(0,k)*.4];a.lean+=Math.max(0,k)*.3}else{a.aR=[k<0?lerp(-.4,-2.9,-k):lerp(-2.4,-.5,clamp(k,0,1)),alt?-.35:.3,k<0?-.9:-.2];a.tw=k*(alt?.5:-.5);if(W&&(W.id==='ascia'||W.id==='mazza'))a.aL=[a.aR[0]*.95,-.5,-.6];a.lean+=Math.max(0,k)*.28}}
  if(p.ladder){a.lean=.05;a.hip=.86;a.lL=-.8+sn*.55;a.lR=-.8-sn*.55;a.kL=1.1-sn*.4;a.kR=1.1+sn*.4;a.aL=[-2.3-sn*.45,0,-.5];a.aR=[-2.3+sn*.45,0,-.5]}
  if(p.use){const q=Math.sin(p.ph=p.ph+dt*6)*.2;a.aL=[-1,-.3,-.9+q];a.aR=[-1,.3,-.9-q];a.hx=.3}
  if(!p.ground&&!p.ladder){a.lL=-.5;a.lR=.2;a.kL=.8;a.kR=.6;a.aL[1]=.5}
  if(p.dead){p.dt=(p.dt||0)+dt;const k=Math.min(1,p.dt*2)**2;a.tilt=-1.5*k;a.y+=.16*k;a.lL=a.lR=.1;a.kL=a.kR=.2;a.lean=0;a.aL=[-.2,1*k,-.2];a.aR=[-.2,-1*k,-.2]}else p.dt=0;
  if(p.fp){held.visible=false;return}rig(a);held.visible=!!W&&!p.ladder&&!p.use&&!p.dead;
  if(W){if(hold==='chest')jt(HAND,Mt.torso,-.13,.13,.26,.12,1.15,-.1);else jt(HAND,Mt.bR,0,-.28,.02,gun||W.id==='lancia'&&P&&PL_.atk>0?Math.PI/2:.3);held.matrixAutoUpdate=false;held.matrix.copy(HAND);held.matrixWorldNeedsUpdate=true;W3.muzzle.set(0,.05,held.userData.tip||.4).applyMatrix4(HAND)}else W3.muzzle.set(P.x,P.y+1.3,P.z)}
W3.muzzle=new T.Vector3();
/* ---------- effetti ---------- */
const FXP=[],TR=[];let fxM,rainM,fireflyM,mflash;
function initFx(){const g=new Geo(0);g.sph(0,0,0,1,0xffffff,1,1,1,0);fxM=new T.InstancedMesh(g.build(),new T.MeshBasicMaterial({color:0xffffff}),420);fxM.frustumCulled=false;fxM.count=0;fxM.setColorAt(0,_white);scene.add(fxM);
  const n=1100,pos=new Float32Array(n*6);for(let i=0;i<n;i++){const x=rand(-22,22),y=rand(0,22),z=rand(-22,22);pos.set([x,y,z,x+.05,y-.75,z],i*6)}const rg=new T.BufferGeometry();rg.setAttribute('position',new T.BufferAttribute(pos,3));rainM=new T.LineSegments(rg,new T.LineBasicMaterial({color:0xcfe6f2,transparent:true,opacity:.6,depthWrite:false}));rainM.frustumCulled=false;rainM.visible=false;scene.add(rainM);
  const fg=new T.BufferGeometry(),fp=new Float32Array(150*3);fg.setAttribute('position',new T.BufferAttribute(fp,3));fireflyM=new T.Points(fg,new T.PointsMaterial({color:0xe8ff8a,size:.11,transparent:true,depthWrite:false}));fireflyM.frustumCulled=false;scene.add(fireflyM);W3.ff=Array.from({length:150},()=>({x:rand(-26,26),y:rand(.4,4.5),z:rand(-26,26),p:rand(TAU)}));
  const mg=new Geo(0);for(let i=0;i<5;i++)mg.cone(0,0,.14,.05,.32,i%2?0xffe070:0xfff6c8,4,Math.PI/2+(i-2)*.16,(i%3-1)*.35);mflash=mesh(mg,MAT.glow,false);mflash.visible=false;scene.add(mflash);W3.mf2=mesh(mg,MAT.glow,false);W3.mf2.visible=false;W3.mf2.t=0;scene.add(W3.mf2);scene.add(held);
  for(let i=0;i<10;i++){const m=new T.Mesh(new T.CylinderGeometry(.012,.012,1,4),new T.MeshBasicMaterial({color:0xfff0a8,transparent:true}));m.visible=false;scene.add(m);TR.push({m,t:0})}}
function burst(x,y,z,c,n,v){for(let i=0;i<n&&FXP.length<400;i++)FXP.push({x:x+rand(-.15,.15),y:y+rand(-.15,.15),z:z+rand(-.15,.15),vx:rand(-v,v),vy:rand(.4,v*1.6),vz:rand(-v,v),r:rand(.025,.07),t:rand(.4,1),c})}
const blood=(x,y,z,c)=>burst(x,y,z,c,9,1.7);
function tracer(x,y,z,X,Y,Z){const t=TR.sort((a,b)=>a.t-b.t)[0],d=hyp(X-x,Y-y,Z-z);if(d<.5)return;t.t=.07;t.m.visible=true;t.m.position.set((x+X)/2,(y+Y)/2,(z+Z)/2);t.m.scale.set(1,d,1);t.m.quaternion.setFromUnitVectors(_n.set(0,1,0),_v.set((X-x)/d,(Y-y)/d,(Z-z)/d))}
const _fo=new T.Object3D();
function updFx(dt){let n=0;for(let i=FXP.length-1;i>=0;i--){const p=FXP[i];p.t-=dt;if(p.t<=0){FXP.splice(i,1);continue}p.vy-=dt*7;p.x+=p.vx*dt;p.y+=p.vy*dt;p.z+=p.vz*dt;const g=groundH(p.x,p.z)+.03;if(p.y<g&&P.y<g+4){p.y=g;p.vx*=.8;p.vz*=.8}_fo.position.set(p.x,p.y,p.z);_fo.scale.setScalar(p.r*Math.min(1,p.t*3));_fo.updateMatrix();fxM.setMatrixAt(n,_fo.matrix);fxM.setColorAt(n++,_col.setHex(p.c))}fxM.count=n;fxM.instanceMatrix.needsUpdate=true;if(fxM.instanceColor)fxM.instanceColor.needsUpdate=true;
  for(const t of TR){if(t.t>0){t.t-=dt;t.m.material.opacity=clamp(t.t/.07,0,1)*.8}else t.m.visible=false}
  for(let i=W3.fall.length-1;i>=0;i--){const f=W3.fall[i];f.t+=dt;const k=Math.min(1,(f.t/1.1)**2)*1.5;f.m.quaternion.setFromAxisAngle(_v.set(Math.cos(f.a),0,-Math.sin(f.a)),k).multiply(_q.setFromAxisAngle(_n.set(0,1,0),f.ry));if(f.t>3){scene.remove(f.m);f.m.geometry.dispose();W3.fall.splice(i,1)}}
  W3.flashT=(W3.flashT||0)-dt;mflash.visible=W3.flashT>0;if(mflash.visible){mflash.position.copy(W3.muzzle);camera.getWorldDirection(_v);mflash.lookAt(_v.add(mflash.position));mflash.scale.setScalar(rand(.8,1.4))}
  W3.mf2.t-=dt;W3.mf2.visible=W3.mf2.t>0;
  let i=0;_fo.rotation.set(0,0,0);for(const r of RAB){if(r.dead)continue;_fo.position.set(r.x,r.y+Math.abs(Math.sin(r.h))*.22,r.z);_fo.rotation.y=r.yaw;_fo.scale.setScalar(1);_fo.updateMatrix();W3.rab.setMatrixAt(i++,_fo.matrix)}_fo.rotation.y=0;W3.rab.count=i;W3.rab.instanceMatrix.needsUpdate=true;
  const R=S.w.rain;rainM.visible=R>.05&&!(PL_.inside&&!PL_.inside.roof);if(rainM.visible){const cp=camera.position;rainM.position.set(cp.x,cp.y-12-((U.time.value*17)%7.3),cp.z);rainM.rotation.y=Math.floor(U.time.value*17/7.3)*1.7;rainM.material.opacity=.25+R*.4;rainM.geometry.setDrawRange(0,Math.floor(1100*R)*2)}
  const nk=nightK(),fk=Math.max(forestK(P.x,P.z),.15)*nk*(1-R);fireflyM.visible=fk>.1;if(fireflyM.visible){const a=fireflyM.geometry.attributes.position,t=U.time.value;W3.ff.forEach((f,i)=>{const x=f.x+Math.sin(t*.5+f.p)*2,z=f.z+Math.cos(t*.4+f.p*2)*2;const X=Math.floor(P.x/52)*52+((x+P.x*0)%26),wx=P.x+(((f.x-P.x)%52)+78)%52-26+Math.sin(t*.5+f.p)*1.5,wz=P.z+(((f.z-P.z)%52)+78)%52-26+Math.cos(t*.4+f.p)*1.5;a.setXYZ(i,wx,(Math.sin(t*2+f.p*5)>-.2?groundH(wx,wz)+f.y:-50),wz)});a.needsUpdate=true;fireflyM.material.opacity=fk}}
/* ---------- luce, cielo ---------- */
const cc=h=>new T.Color(h),PAL={dT:cc(0xb9b893),dB:cc(0xe2d2a6),fT:cc(0x6fa3b4),fB:cc(0xc3d6b8),nT:cc(0x0d1634),nB:cc(0x35386a),sT:cc(0x7a6a9a),sB:cc(0xf09a58),rT:cc(0x5f6a68),rB:cc(0x9aa292),mT:cc(0x2a0a14),mB:cc(0x7a2a28)},_a=new T.Color(),_b=new T.Color();
function updEnv(dt){const h=S.t%24,n=nightK(),rm=redMoon(),f=forestK(P.x,P.z),R=Math.max(S.w.cloud-.35,0)/.65;W3.fk=lerp(W3.fk??f,f,Math.min(1,dt*.8));
  const a=(h-6)/12*Math.PI,el=Math.sin(a),dusk=Math.max(0,1-Math.abs(el)/.38)*(1-n*.75);_a.copy(PAL.dT).lerp(PAL.fT,W3.fk);_b.copy(PAL.dB).lerp(PAL.fB,W3.fk);_a.lerp(PAL.rT,R*.8);_b.lerp(PAL.rB,R*.8);_a.lerp(PAL.sT,dusk*.7*(1-R*.6));_b.lerp(PAL.sB,dusk*.8*(1-R*.6));_a.lerp(rm?PAL.mT:PAL.nT,n);_b.lerp(rm?PAL.mB:PAL.nB,n);
  const u=sky.material.uniforms;u.top.value.copy(_a);u.bot.value.copy(_b);u.night.value=n;u.cloud.value=S.w.cloud;const sd=u.sunD.value.set(-Math.cos(a)*.85,Math.max(el,-.3),.42).normalize();u.sunC.value.setHex(dusk>.3?0xffa860:0xfff0c0).multiplyScalar(1-R*.8);u.moonC.value.setHex(rm?0xff5a40:0xf6f0d8);
  const ins=PL_.inside&&!PL_.inside.roof?1:0;W3.ins=lerp(W3.ins||0,ins,Math.min(1,dt*3));
  scene.fog.color.copy(_b);const fq=Q==='bassa'?.68:1;cullVeg(P.x,P.z,Q==='bassa'?150:230);scene.fog.near=fq*lerp(lerp(45,26,n),18,R*.7);scene.fog.far=fq*lerp(lerp(215,135,n),110,R*.7);postMat.uniforms.fogD.value=scene.fog.far;W3.far.material.color.copy(_b).multiplyScalar(.86);
  const nd=n>.5;const L=nd?_v.set(-sd.x,.75,-sd.z).normalize():_v.set(sd.x,Math.max(.25,sd.y),sd.z).normalize();const k=nd?(n-.5)*2:(1-n*2);sun.color.setHex(nd?(rm?0xff6a50:0x9ab4f0):dusk>.35?0xffb878:0xffecc4);sun.intensity=k*(nd?1.0:lerp(3.1,.9,R));
  const st=.5,sx=Math.round(P.x/st)*st,sz=Math.round(P.z/st)*st;sun.target.position.set(sx,P.y,sz);sun.position.set(sx+L.x*110,P.y+L.y*110,sz+L.z*110);
  hemi.intensity=lerp(lerp(1.55,1.35,R),.8,n)*(1-W3.ins*.28);hemi.color.copy(_a).lerp(_white,lerp(.6,.18,n));hemi.groundColor.setHex(n>.5?0x2a3048:0x8a7f58);
  // luci puntiformi piu vicine
  const ls=LAMPS.filter(l=>Math.abs(l.x-P.x)<45&&Math.abs(l.z-P.z)<45).sort((a,b)=>(hyp(a.x-P.x,a.z-P.z)+Math.abs(a.y-P.y-1)*1.2)-(hyp(b.x-P.x,b.z-P.z)+Math.abs(b.y-P.y-1)*1.2));PL.forEach((p,i)=>{const l=ls[i];if(!l){p.intensity=0;return}p.position.set(l.x,l.y+.3,l.z);p.color.setHex(l.c);p.distance=l.i>25?30:13;p.intensity=l.i*(l.fire?.85+Math.sin(U.time.value*11+i)*.1+Math.random()*.1:1)*lerp(.45,1,Math.max(n,W3.ins*.6));if(l.fire&&Math.random()<.12)burst(l.x,l.y-.2,l.z,0xff8a24,1,.5)});
  if(W3.flashT>0){PL[3].position.copy(W3.muzzle);PL[3].color.setHex(0xffd070);PL[3].intensity=30;PL[3].distance=16}
  const w=actW(),wl=w&&w.st&&w.st.mods&&Object.values(w.st.mods).includes('torcia_arma');PL_.wl=wl&&PL_.light;const on=PL_.light&&!PL_.dead;flash.intensity=on?(wl?90:46):0;flash.distance=wl?46:30;if(on){flash.position.set(P.x,P.y+1.5,P.z);flash.target.position.set(P.x+Math.sin(CAM.yaw)*8*Math.cos(CAM.pitch),P.y+1.4-Math.sin(CAM.pitch)*8,P.z+Math.cos(CAM.yaw)*8*Math.cos(CAM.pitch))}
  if(nightGlowM)nightGlowM.visible=true;
  if(AC&&amb.wind){const t=AC.currentTime;amb.wind.g.setTargetAtTime((.05+R*.05+(P.y>10?.08:0))*(ins?.5:1),t,.5);amb.rain.g.setTargetAtTime(S.w.rain*(ins?.05:.13),t,.5);amb.fire.g.setTargetAtTime(PL_.nearFire?.12:0,t,.4);amb.sea.g.setTargetAtTime(smooth(110,190,P.x)*.12,t,.5);if(Math.random()<dt*.16&&S.w.rain<.2)n>.5?(Math.random()<.25?sfx('owl'):sfx('cricket')):sfx('bird',f>.5?1:.6);if(n>.5&&Math.random()<dt*.8)sfx('cricket',.7);if(R>.8&&S.w.rain>.6&&Math.random()<dt*.02)sfx('thunder',.6)}}
/* ---------- camera ---------- */
const _t=new T.Vector3();
function cutaway(){const id=PL_.inside&&PL_.inside.sh,cy=camera.position;for(const k in SH){const s=SH[k],on=k===id;for(const m of s.meshes){if(m.shell){if(!m.orig)m.orig=m.m.material;m.m.material=on?GHOST:m.orig}if(m.fy!==undefined)m.m.visible=!on||m.fy<P.y+1.9}}
  for(const h of HOUSES){const on=PL_.inside&&PL_.inside.h===h;if(!on&&!h.cut)continue;h.cut=on;h.roof.material=on?GHOST:MAT.world;for(const w of h.walls){const dx=cy.x-h.x,dz=cy.z-h.z;const o=(dx*w.out[0]+dz*w.out[1]);w.m.material=on&&o>(w.out[0]?h.w:h.d)/2-.4?GHOST:MAT.world}}}
function updCam(dt){const w=actW(),gun=w&&ITEMS[w.id].gun,z=gun&&PL_.aim?wst(w).zoom:PL_.aim?1.15:1,scope=z>4&&PL_.adsT>.75;PL_.fp=scope;postMat.uniforms.scope.value=scope?1:0;
  const k=PL_.adsT,ins=PL_.inside;let want=lerp(ins?Math.min(CAM.dist,ins.sh?7:5.5):CAM.dist,gun?2.3:3.6,k);if(build.on)want=Math.max(want,6.5);if(PL_.dead)want=8;const cp=Math.cos(CAM.pitch),dx=Math.sin(CAM.yaw)*cp,dy=-Math.sin(CAM.pitch),dz=Math.cos(CAM.yaw)*cp;
  const sh=lerp(want>8?0:.42,.72,k),rx=-Math.cos(CAM.yaw)*sh,rz=Math.sin(CAM.yaw)*sh;W3.cy=lerp(W3.cy??P.y,P.y,Math.min(1,dt*14));_t.set(P.x+rx,W3.cy+(PL_.crouch?1.05:1.52)+(k*.08),P.z+rz);
  let d=want;for(let t=.3;t<want;t+=.16){const x=_t.x-dx*t,y=_t.y-dy*t,zz=_t.z-dz*t;if(y<groundH(x,zz)+.25){d=t-.1;break}const c=solidAt(x,y,zz,true);if(c&&!(c.shell&&ins&&ins.sh)&&!(ins&&ins.h&&(c.house===ins.h||c.roofOf===ins.h))&&!c.tree){d=Math.max(.35,t-.25);break}}
  CAM.d=d<CAM.d?d:lerp(CAM.d,d,Math.min(1,dt*7));if(scope){camera.position.set(P.x+dx*.3,W3.cy+(PL_.crouch?1.05:1.6),P.z+dz*.3)}else camera.position.set(_t.x-dx*CAM.d,_t.y-dy*CAM.d,_t.z-dz*CAM.d);
  const sw=(k*(P.panic*.00005+(P.stam<30?.0014:.0004))*(P.body.braccioD.frac?3:1)),tt=U.time.value,q=PL_.shake*.012;camera.lookAt(camera.position.x+dx+Math.sin(tt*1.3)*sw*4+rand(-q,q),camera.position.y+dy+Math.cos(tt*1.7)*sw*4+rand(-q,q),camera.position.z+dz+rand(-q,q));
  const fov=62/lerp(1,z,k)*(PL_.run?1.06:1);CAM.fov=lerp(CAM.fov,fov,Math.min(1,dt*12));if(Math.abs(camera.fov-CAM.fov)>.02){camera.fov=CAM.fov;camera.updateProjectionMatrix()}
  const u=postMat.uniforms;u.hurt.value=Math.max(PL_.hurtT*.8,clamp(1-P.body.torace.hp/40,0,.8)*(.7+.3*Math.sin(tt*4)));u.panic.value=P.panic/100;u.sick.value=clamp((P.sick-35)/80+(P.inf>50?(P.inf-50)/90:0),0,1);u.sat.value=lerp(1.08,.55,clamp(P.inf/100+(PL_.dead?.6:0),0,1))}
function drawChars(dt){for(const k in RIG)RIG[k].count=0;drawPlayer(dt);drawEnemies(dt);for(const k in RIG){RIG[k].instanceMatrix.needsUpdate=true;RIG[k].instanceColor.needsUpdate=true;RIG[k].visible=RIG[k].count>0}}
