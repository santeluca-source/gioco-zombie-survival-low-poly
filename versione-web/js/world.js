// Mondo: collisioni, terreno, borgo, bosco, rifugi speciali, strutture costruite
/* ---------- collisioni ---------- */
const CS=6;
const C={cells:new Map(),
  key:(i,j)=>i*4096+j,
  each(c,f){let x0,x1,z0,z1;if(c.k==='box'||c.k==='ramp'){x0=c.x0;x1=c.x1;z0=c.z0;z1=c.z1}else{const r=c.r1||c.r+(c.th||0);x0=c.x-r;x1=c.x+r;z0=c.z-r;z1=c.z+r}
    for(let i=Math.floor((x0-.7)/CS);i<=Math.floor((x1+.7)/CS);i++)for(let j=Math.floor((z0-.7)/CS);j<=Math.floor((z1+.7)/CS);j++)f(this.key(i,j))},
  add(c){this.each(c,k=>{let a=this.cells.get(k);if(!a)this.cells.set(k,a=[]);a.push(c)});return c},
  del(c){this.each(c,k=>{const a=this.cells.get(k);if(a){const i=a.indexOf(c);if(i>=0)a.splice(i,1)}})},
  near(x,z){return this.cells.get(this.key(Math.floor(x/CS),Math.floor(z/CS)))||NONE},
  box(x0,y0,z0,x1,y1,z1,o){return this.add({k:'box',x0,x1,y0,y1,z0,z1,...o})},
  cyl(x,z,r,y0,y1,o){return this.add({k:'cyl',x,z,r,y0,y1,...o})},
};
const NONE=[];
const inArc=(a,a0,a1)=>{let d=(a-a0)%TAU;if(d<0)d+=TAU;return d<=a1-a0};
function surfY(c,x,z){ // quota calpestabile del collisore in (x,z) oppure null
  if(c.nostand)return null;
  if(c.k==='box')return x>c.x0-.12&&x<c.x1+.12&&z>c.z0-.12&&z<c.z1+.12?c.y1:null;
  if(c.k==='ramp'){if(x<c.x0||x>c.x1||z<c.z0||z>c.z1)return null;const t=c.ax==='x'?(x-c.x0)/(c.x1-c.x0):(z-c.z0)/(c.z1-c.z0);return lerp(c.y0,c.y1,c.rev?1-t:t)}
  const dx=x-c.x,dz=z-c.z,d=hyp(dx,dz);
  if(c.k==='cyl')return d<c.r?c.y1:null;
  if(c.k==='disc'){if(d<c.r0||d>c.r1)return null;const a=Math.atan2(dz,dx);if(c.a0!==undefined&&!inArc(a,c.a0,c.a1))return null;if(c.hole&&d>c.hole.r&&inArc(a,c.hole.a0,c.hole.a1))return null;return c.y1}
  if(c.k==='helix'){if(d<c.r0||d>c.r1)return null;const a=Math.atan2(dz,dx);if(!inArc(a,c.a0,c.a1))return null;let t=(a-c.a0)%TAU;if(t<0)t+=TAU;return lerp(c.y0,c.y1,Math.min(1,t/(c.a1-c.a0-.12)))}
  return null;
}
function supportY(x,z,feet,step=.55){let y=groundH(x,z);const n=C.near(x,z);for(const c of n){const s=surfY(c,x,z);if(s!==null&&s<=feet+step&&s>y)y=s}return y}
function ceilHit(x,z,y0,y1){for(const c of C.near(x,z)){if(c.k!=='disc'&&c.k!=='box')continue;const s=surfY(c,x,z);if(s===null)continue;const b=c.k==='disc'?c.y1-.25:c.y0;if(b>=y0&&b<=y1)return true}return false}
let lastHit=null;
function resolve(p,rad,feet,h,zomb){ // p {x,z}; spinge fuori dagli ostacoli
  lastHit=null;
  for(let it=0;it<2;it++)for(const c of C.near(p.x,p.z)){
    if(c.zonly&&!zomb||c.k==='disc'||c.k==='ramp'||c.k==='helix'||c.off)continue;
    if(feet+.5>=c.y1||feet+h<=c.y0)continue;
    if(c.k==='box'){const nx=clamp(p.x,c.x0,c.x1),nz=clamp(p.z,c.z0,c.z1);let dx=p.x-nx,dz=p.z-nz,d=dx*dx+dz*dz;if(d>=rad*rad)continue;lastHit=lastHit&&lastHit.s?lastHit:c;
      if(d>1e-6){d=Math.sqrt(d);p.x=nx+dx/d*rad;p.z=nz+dz/d*rad}else{const a=p.x-c.x0,b=c.x1-p.x,e=p.z-c.z0,f=c.z1-p.z,m=Math.min(a,b,e,f);if(m===a)p.x=c.x0-rad;else if(m===b)p.x=c.x1+rad;else if(m===e)p.z=c.z0-rad;else p.z=c.z1+rad}}
    else if(c.k==='cyl'){const dx=p.x-c.x,dz=p.z-c.z,d=hyp(dx,dz)||.001,R=c.r+rad;if(d<R){p.x=c.x+dx/d*R;p.z=c.z+dz/d*R;lastHit=lastHit&&lastHit.s?lastHit:c}}
    else if(c.k==='ring'){const dx=p.x-c.x,dz=p.z-c.z,d=hyp(dx,dz)||.001;if(Math.abs(d-c.r)>=c.th+rad)continue;let a=Math.atan2(dz,dx),done=false;if(c.a0!==undefined&&!inArc(a,c.a0,c.a1))continue;
      for(const g of c.gaps||NONE){if(feet<g.y0-.7||feet+1.2>g.y1)continue;const s=angDiff(a,g.a)*c.r,lim=g.hw-rad*.7;if(Math.abs(s)<lim){done=true;break}if(Math.abs(s)<g.hw+.15&&Math.abs(d-c.r)<c.th){a=g.a+Math.sign(s)*lim/c.r;p.x=c.x+Math.cos(a)*d;p.z=c.z+Math.sin(a)*d;done=true;break}}
      if(done)continue;const R=d<c.r?c.r-c.th-rad:c.r+c.th+rad;p.x=c.x+dx/d*R;p.z=c.z+dz/d*R;lastHit=lastHit&&lastHit.s?lastHit:c}
  }
}
function solidAt(x,y,z,cam){for(const c of C.near(x,z)){if(c.off||c.zonly||(cam&&(c.thin||c.k==='cyl'&&c.r<.8)))continue;if(c.k==='box'){if(y>c.y0&&y<c.y1&&x>c.x0&&x<c.x1&&z>c.z0&&z<c.z1)return c}
  else if(c.k==='cyl'){if(y>c.y0&&y<c.y1&&hyp(x-c.x,z-c.z)<c.r)return c}
  else if(c.k==='ring'){if(y<c.y0||y>c.y1)continue;const d=hyp(x-c.x,z-c.z);if(Math.abs(d-c.r)>Math.max(.16,c.th))continue;const a=Math.atan2(z-c.z,x-c.x);if(c.a0!==undefined&&!inArc(a,c.a0,c.a1))continue;if((c.gaps||NONE).some(g=>y>g.y0&&y<g.y1&&Math.abs(angDiff(a,g.a))*c.r<g.hw))continue;return c}
  else if(c.k==='disc'){if(Math.abs(y-c.y1+.12)<.16&&surfY(c,x,z)!==null)return c}}
  return null}
let rayHit=null;
function ray(ox,oy,oz,dx,dy,dz,max,step=.22,cam){rayHit=null;for(let t=.05;t<max;t+=step){const x=ox+dx*t,y=oy+dy*t,z=oz+dz*t;if(y<groundH(x,z)){rayHit='terra';return t}const c=solidAt(x,y,z,cam);if(c){rayHit=c;return t}}return max}
const los=(x,y,z,X,Y,Z)=>{const dx=X-x,dy=Y-y,dz=Z-z,d=hyp(dx,dy,dz);return d<.5||ray(x,y,z,dx/d,dy/d,dz/d,d-.3,.5)>=d-.3};

/* ---------- terreno ---------- */
const WS=480,TN=160,TC=WS/TN,HMAP=new Float32Array((TN+1)*(TN+1));
const FLATS=[ // x,z,r,sfumatura,quota
  {rx:33,rz:74,hx:96,hz:62,b:22,y:2},{x:-118,z:-92,r:19,b:16,y:4.2},{x:-130,z:75,r:34,b:18,y:2.6},{x:70,z:-130,r:28,b:18,y:4.6},{x:-44,z:-28,r:11,b:12,y:3.4},{x:-30,z:-172,r:17,b:14,y:6},
  {cap:1,x:150,z:-46,x2:196,r:6,b:10,y:2.4},{x:196,z:-46,r:12,b:9,y:3.2}];
function rawH(x,z){
  let h=3.2+2.3*Math.sin(x*.021+1)*Math.cos(z*.018)+1.2*Math.sin(x*.05+z*.043)+.5*Math.sin(x*.13)*Math.cos(z*.11);
  h=Math.max(h,1.1);h+=22*smooth(205,240,Math.max(-x,-z))+(smooth(-60,-170,z)*2.5);
  h=lerp(h,-5,smooth(146,182,x+9*Math.sin(z*.045)));
  for(const f of FLATS){let d;if(f.hx)d=Math.max(Math.abs(x-f.rx)-f.hx,Math.abs(z-f.rz)-f.hz);else if(f.cap){const cx=clamp(x,f.x,f.x2);d=hyp(x-cx,z-f.z)-f.r}else d=hyp(x-f.x,z-f.z)-f.r;h=lerp(f.y,h,smooth(0,f.b,d))}
  return h}
function buildTerrainMap(){for(let j=0;j<=TN;j++)for(let i=0;i<=TN;i++)HMAP[j*(TN+1)+i]=rawH(i*TC-WS/2,j*TC-WS/2)}
function groundH(x,z){let u=(x+WS/2)/TC,v=(z+WS/2)/TC;u=clamp(u,0,TN-.001);v=clamp(v,0,TN-.001);const i=u|0,j=v|0,fx=u-i,fz=v-j,W=TN+1,a=HMAP[j*W+i],b=HMAP[j*W+i+1],c=HMAP[(j+1)*W+i],d=HMAP[(j+1)*W+i+1];return fx+fz<1?a+(b-a)*fx+(c-a)*fz:d+(c-d)*(1-fx)+(b-d)*(1-fz)}
const PATHS=[[-44,-28,-10,20],[-44,-28,-118,-70],[-118,-70,-30,-155],[-60,75,-100,75],[-44,-28,40,20],[70,-104,40,20],[125,40,150,-46],[150,-46,190,-46],[-118,-70,-130,42]];
const segD=(x,z,s)=>{const dx=s[2]-s[0],dz=s[3]-s[1],t=clamp(((x-s[0])*dx+(z-s[1])*dz)/(dx*dx+dz*dz),0,1);return hyp(x-s[0]-dx*t,z-s[1]-dz*t)};
const pathD=(x,z)=>{let m=99;const wx=x+2*Math.sin(z*.17),wz=z+2*Math.sin(x*.15);for(const s of PATHS)m=Math.min(m,segD(wx,wz,s));return m};
const isTown=(x,z)=>x>-68&&x<134&&z>8&&z<140;
const forestK=(x,z)=>clamp(smooth(12,-14,z)+smooth(-66,-88,x),0,1)*(1-smooth(120,150,x));
function makeTerrain(){
  const g=new Geo(.035),R=rng(5);
  for(let j=0;j<TN;j++)for(let i=0;i<TN;i++){
    const x=i*TC-WS/2,z=j*TC-WS/2,X=x+TC,Z=z+TC,W=TN+1,a=HMAP[j*W+i],b=HMAP[j*W+i+1],c=HMAP[(j+1)*W+i],d=HMAP[(j+1)*W+i+1];
    for(const t of[0,1]){const cx=x+TC*(t?.67:.33),cz=z+TC*(t?.67:.33),h=(b+c)/2,sl=Math.max(Math.abs(a-b),Math.abs(a-c),Math.abs(d-b));let col;const f=forestK(cx,cz),pd=pathD(cx,cz)+R()*1.2;
      if(h<.75)col=0xd9bd84;else if(h<1.0&&cx>120)col=0xcdb87a;else if(sl>2.6)col=0x8d8268;else if(pd<2.6)col=0xb98c52;
      else if(f>.5)col=pick2(R,[0x6e9440,0x678c3c,0x769a45,0x5f843a]);else col=pick2(R,[0xb8a95e,0xb3a55a,0xbdaf64,0xafa157]);
      if(hyp(cx+130,cz-88)<12&&h<4)col=0x8a5f38;if(hyp(cx+30,cz+172)<13)col=0x7f8f6a;
      _jr=R;t?g.tri([X,b,z],[x,c,Z],[X,d,Z],col):g.tri([x,a,z],[x,c,Z],[X,b,z],col)}
  }
  _jr=rng(77);const m=mesh(g,MAT.world,false);m.frustumCulled=false;scene.add(m);
  const wm=new T.MeshToonMaterial({color:0x4fa3b8,transparent:true,opacity:.86,gradientMap:GRAD});wm.onBeforeCompile=s=>{s.uniforms.uTime=U.time;s.vertexShader='uniform float uTime;varying vec2 vq;\n'+s.vertexShader.replace('#include <begin_vertex>','#include <begin_vertex>\nvq=position.xz;transformed.y+=sin(uTime*.9+position.x*.12+position.z*.07)*.12;');s.fragmentShader='uniform float uTime;varying vec2 vq;\n'+s.fragmentShader.replace('#include <color_fragment>','#include <color_fragment>\nfloat wv=sin(vq.x*.5+sin(vq.y*.21+uTime*.4)*3.+uTime*.7)*sin(vq.y*.43+uTime*.5);diffuseColor.rgb=mix(diffuseColor.rgb,vec3(.75,.9,.88),smoothstep(.86,.95,wv)*.7);')};
  const wg=new T.PlaneGeometry(700,900,60,60);wg.rotateX(-Math.PI/2);const w=new T.Mesh(wg,wm);w.position.set(400,0,0);w.receiveShadow=true;scene.add(w);
}
const pick2=(R,a)=>a[Math.floor(R()*a.length)];

/* ---------- registri ---------- */
const CONT=[],IA=[],HOUSES=[],TREES=[],PICK=[],LAMPS=[],NIGHTGLOW=[];
const SG=new Map(); // geometria statica per zona
const stat=(x,z)=>{const k=Math.floor(x/60)+','+Math.floor(z/60);let g=SG.get(k);if(!g)SG.set(k,g=new Geo());return g};
function flushStatic(){for(const g of SG.values())scene.add(mesh(g));SG.clear()}
const rotq=(x,z,r)=>r===0?[x,z]:r===1?[z,-x]:r===2?[-x,-z]:[-z,x];
const ryOf=r=>r*Math.PI/2;

const CTYPE={
  credenza:{s:[1.4,1,.6],g(g){g.box(0,.5,0,1.4,1,.6,0xb98250);g.box(0,1.03,0,1.5,.08,.66,0xe6d6b4);for(const x of[-.35,.35]){g.box(x,.5,.31,.6,.8,.03,0xd09a62);g.sph(x+.2*Math.sign(-x),.55,.35,.03,DARK)}}},
  frigo:{s:[.8,1.9,.7],g(g){g.box(0,.95,0,.8,1.9,.7,0xdfe6e0);g.box(0,1.3,.36,.74,1.1,.03,0xf2f5ee);g.box(0,.4,.36,.74,.62,.03,0xf2f5ee);g.box(.28,1.2,.4,.04,.4,.04,IRON)}},
  armadio:{s:[1.4,2.1,.6],g(g){g.box(0,1.05,0,1.4,2.1,.6,0x8a5a34);for(const x of[-.35,.35])g.box(x,1.05,.31,.62,1.9,.03,0xa36c40);g.box(0,1,.34,.1,.1,.04,0xd8b04a)}},
  cassa:{s:[1,.8,.8],g(g){g.box(0,.4,0,1,.8,.8,0xb5834c);for(const y of[.1,.7])g.box(0,y,.41,1.04,.12,.04,0x8a5c30);g.box(0,.82,0,1.06,.05,.86,0x9a6a38)}},
  cassa_mil:{s:[1.3,.6,.7],g(g){g.box(0,.3,0,1.3,.6,.7,0x5f6b42);g.box(0,.62,0,1.34,.06,.74,0x4d5836);g.box(0,.34,.36,.4,.16,.02,0xe8dca8);for(const x of[-.5,.5])g.box(x,.55,.37,.1,.14,.04,DARK)}},
  armadietto:{s:[1.2,2,.5],g(g){for(const x of[-.4,0,.4]){g.box(x,1,0,.39,2,.5,0x5f86a0);g.box(x,1.55,.26,.2,.16,.02,0x3f5f78);g.box(x+.12,1,.27,.04,.14,.04,STEEL)}}},
  scaffale:{s:[2.2,1.9,.6],g(g){for(const x of[-1.05,1.05])g.box(x,.95,0,.08,1.9,.6,IRON);const cs=[0xc8402f,0xf0a030,0x3f7fae,0x7fb648,0xf6ecd2];for(let i=0;i<4;i++){g.box(0,.25+i*.5,0,2.1,.05,.6,STEEL);if(i<3)for(let k=0;k<7;k++)if((k*7+i*3)%5)g.cyl(-.85+k*.28,.4+i*.5,.08,.09,.09,.24,cs[(k+i*2)%5],8)}}},
  medicine:{s:[1.1,1.7,.4],g(g){g.box(0,.85,0,1.1,1.7,.4,0xf0f0e6);g.box(0,1.1,.21,.94,1.0,.02,0xbfe0e6);g.box(0,1.2,.23,.3,.1,.02,0xd8352f);g.box(0,1.2,.23,.1,.3,.02,0xd8352f)}},
  forziere:{s:[1.1,.8,.7],g(g){g.box(0,.35,0,1.1,.6,.7,0x6d4526);g.cyl(0,.62,0,.35,.35,1.1,0x7d5230,10,0,0,Math.PI/2);for(const x of[-.4,.4])g.box(x,.45,0,.1,.95,.76,0xffa628);g.box(0,.55,.37,.16,.2,.06,0xffc85a)}},
  botte:{s:[.8,1.1,.8],g(g){g.cyl(0,.55,0,.4,.36,1.1,0x9a6236,10);for(const y of[.2,.55,.9])g.cyl(0,y,0,.42,.42,.06,IRON,10)}},
};
function container(x,y,z,r,type,name,tbl,n=[2,4]){
  const t=CTYPE[type],id=CONT.length;if(t){stat(x,z).at(x,y,z,ryOf(r),g=>t.g(g));const[w,h,d]=t.s,W=r%2?d:w,D=r%2?w:d;C.box(x-W/2,y,z-D/2,x+W/2,y+h,z+D/2)}
  CONT.push({id,x,y,z,n:name,tbl,q:n});IA.push({x,y:y+.7,z,r:1.9,l:()=>contLabel(id),a:()=>openCont(id)});return id}

/* ---------- case ---------- */
const WALLC=[0xe9d9b0,0xcfd8c0,0xd9a58a,0xb9ccd0,0xe6c98a,0xc4b49a],ROOFC=[0xb5563c,0x7d5a44,0x8c4a38,0x5f6a70,0x9a5a34];
function house(o){
  const {x,z,w,d,door=0,h=3.1,kind='casa',col=WALLC[HOUSES.length%6],roof=ROOFC[HOUSES.length%5],flat}=o,y=groundH(x,z)+.02,R=rng(HOUSES.length*31+7),H={x,z,w,d,y,door,h,walls:[],kind};
  const st=stat(x,z);st.box(x,y+.03,z,w,.1,d,kind==='casa'?0xa87646:0xb9b2a0);
  if(kind==='casa')for(let i=0;i<w/1.1;i++)st.box(x-w/2+.55+i*1.1,y+.085,z,1.02,.02,d-.3,i%2?0xb5834e:0x9f6f40);
  const th=.2;H.y=y+.09;C.box(x-w/2,y-.5,z-d/2,x+w/2,y+.09,z+d/2);
  for(let s=0;s<4;s++){
    const g=new Geo(),len=s%2?d:w,off=s%2?w/2:d/2;const out=[[0,1],[1,0],[0,-1],[-1,0]][s];
    // tratti lungo la parete, con finestre e porta
    const doors=(s===door)?[{c:o.dc||0,w:o.dw||1.36}]:[];const wins=[];const nw=Math.floor(len/3.6);for(let i=0;i<nw;i++){const c=-len/2+(i+.5)*len/nw;if(!doors.some(q=>Math.abs(q.c-c)<1.9))wins.push({c,w:o.shop&&s===door?2.6:1.2})}
    const cuts=[...doors.map(q=>({...q,door:1})),...wins].sort((a,b)=>a.c-b.c);let p=-len/2;
    const put=(a,b,y0,y1,c=col,t=th,push=0)=>{if(b-a<.02)return;const m=(a+b)/2;const px=x+out[0]*(off+push)+(s%2?0:m),pz=z+out[1]*(off+push)+(s%2?m:0);g.box(px,y+(y0+y1)/2,pz,s%2?t:b-a,y1-y0,s%2?b-a:t,c)};
    const colr=(a,b,y0,y1,oo)=>{const px=x+out[0]*off,pz=z+out[1]*off;const c=s%2?C.box(px-th/2,y+y0,pz+a,px+th/2,y+y1,pz+b,oo):C.box(px+a,y+y0,pz-th/2,px+b,y+y1,pz+th/2,oo);c.house=H};
    for(const c of cuts){const a=c.c-c.w/2,b=c.c+c.w/2;put(p,a,0,h);colr(p,a,0,h);
      if(c.door){put(a,b,2.4,h);colr(a,b,2.4,h,{nostand:1});put(a-.12,a,0,2.5,0xf4ead0,.3);put(b,b+.12,0,2.5,0xf4ead0,.3);put(a-.12,b+.12,2.4,2.55,0xf4ead0,.3)}
      else{const lo=o.shop&&s===door?.5:.95,hi=2.15;put(a,b,0,lo);put(a,b,hi,h);colr(a,b,0,h);put(a,b,lo,hi,R()<.3?0x3c4a4a:0x9fc6c8,.05);put(a-.08,b+.08,lo-.08,lo,0xf4ead0,.32);put(a-.08,b+.08,hi,hi+.08,0xf4ead0,.3);put(a-.08,a,lo,hi,0xf4ead0,.3);put(b,b+.08,lo,hi,0xf4ead0,.3);put(c.c-.03,c.c+.03,lo,hi,0xf4ead0,.12);
        if(R()<.35){put(a-.1,b+.1,1.2,1.4,WOOD2,.06,.16);put(a-.15,b+.05,1.7,1.88,WOOD,.06,.16)}}
      p=b}
    put(p,len/2,0,h);colr(p,len/2,0,h);
    for(const e of[-len/2,len/2-.18])put(e,e+.18,0,h,0xf4ead0,.28);put(-len/2,len/2,0,.28,0x9a8c74,.27);
    if(o.sign&&s===door){put(-w*.32,w*.32,2.65,3.6,o.sign,.3,.12)}
    const m=mesh(g);scene.add(m);H.walls.push({m,out})}
  const rg=new Geo();if(flat){rg.box(x,y+h+.12,z,w+.5,.26,d+.5,0xa79f8c);rg.box(x,y+h+.4,z+d/2+.1,w+.5,.4,.2,col);rg.box(x,y+h+.4,z-d/2-.1,w+.5,.4,.2,col);rg.box(x+w/2+.1,y+h+.4,z,.2,.4,d,col);rg.box(x-w/2-.1,y+h+.4,z,.2,.4,d,col);C.box(x-w/2-.2,y+h,z-d/2-.2,x+w/2+.2,y+h+.25,z+d/2+.2,{roofOf:H})}
  else{const al=w>=d;const L=al?w:d,B=al?d:w,rh=B*.36;rg.gable(x,y+h,z,L+.9,rh,B+1.1,roof,al?0:Math.PI/2);rg.box(x+(al?w*.25:0),y+h+rh*.7,z+(al?0:d*.25),.6,1.7,.6,0xa3654a);
    for(let i=1;i<4;i++){const q=i/4;for(const sg of[-1,1]){const oy=y+h+rh*(1-q)+.04,of=sg*(B+1.1)/2*q;al?rg.box(x,oy,z+of,L+.95,.05,.08,0x6d3a2a):rg.box(x+of,oy,z,.08,.05,L+.95,0x6d3a2a)}}
    C.box(x-w/2,y+h,z-d/2,x+w/2,y+h+.15,z+d/2,{roofOf:H})}
  const rm=mesh(rg);scene.add(rm);H.roof=rm;H.ghost=new Set();
  const D=[[0,1],[1,0],[0,-1],[-1,0]][door],off=door%2?w/2:d/2,dc=o.dc||0;H.dx=x+D[0]*off+(door%2?0:dc);H.dz=z+D[1]*off+(door%2?dc:0);H.dn=D;HOUSES.push(H);
  if(!o.nodoor)INITIAL.push({t:'porta_casa',x:H.dx,y:H.y,z:H.dz,r:door%2?1:0,st:{open:R()<.25}});
  // arredi
  const put=(lx,lz,r,...a)=>container(x+lx,H.y,z+lz,r,...a),W=w/2-.55,Dd=d/2-.55;
  const dOK=(lx,lz)=>hyp(x+lx-H.dx,z+lz-H.dz)>1.8;
  const slots=[[-W+.5,-Dd,0],[W-.5,-Dd,0],[-W,Dd-.6,1],[W,Dd-.6,3],[-W,0,1],[W,0,3],[-W+.6,Dd,2],[W-.6,Dd,2]].filter(s=>dOK(s[0],s[1]));
  const F={casa:[['frigo','Frigorifero','cucina'],['credenza','Credenza','cucina'],['armadio','Armadio','camera'],['credenza','Cassettone','camera']],
    polizia:[['armadietto','Armadietto di servizio','polizia'],['armadietto','Armadietto di servizio','polizia'],['cassa_mil','Cassa sequestri','polizia'],['credenza','Scrivania','camera'],['medicine','Pronto soccorso','clinica']],
    clinica:[['medicine','Armadio medicinali','clinica'],['medicine','Armadio medicinali','clinica'],['medicine','Farmacia','clinica'],['credenza','Banco accettazione','clinica'],['frigo','Frigo dei vaccini','clinica']],
    garage:[['scaffale','Scaffale attrezzi','garage'],['cassa','Cassa di ricambi','garage'],['cassa','Cassa','garage'],['botte','Bidone','garage'],['armadietto','Armadietto','garage']],
    fienile:[['cassa','Cassa della fattoria','fattoria'],['botte','Botte','fattoria'],['cassa','Attrezzi','garage'],['armadietto','Armadio dei fucili','fattoria']]}[kind]||[];
  F.forEach((f,i)=>{const s=slots[i];if(s)put(s[0],s[1],s[2],f[0],f[1],f[2])});
  if(kind==='casa'){st.box(x+.4,H.y+.72,z+.3,1.3,.08,.8,0xc28a50);for(const[a,b]of[[-.55,-.3],[.55,-.3],[-.55,.3],[.55,.3]])st.box(x+.4+a,H.y+.35,z+.3+b,.08,.7,.08,WOOD);C.box(x-.25,H.y,z-.1,x+1.05,H.y+.76,z+.7);st.cyl(x+.4,H.y+.01,z+.2,1.9,1.9,.03,pick2(R,[0xc8553c,0x3f7f8e,0xd8a03c]),14);
    if(dOK(-W+1.2,-.3)){} }
  if(kind==='market'){for(let i=0;i<4;i++)for(let k=0;k<3;k++)container(x-w/2+5+i*4,H.y,z-d/2+3+k*4.6,1,'scaffale','Scaffale','market',[2,5]);container(x-w/2+2,H.y,z+d/2-2.4,1,'credenza','Cassa','camera');container(x+w/2-.6,H.y,z-3,3,'frigo','Cella frigo','cucina',[3,5]);container(x+w/2-.6,H.y,z+3,3,'frigo','Cella frigo','cucina',[3,5])}
  return H}
const INITIAL=[];

function car(x,z,ry,c,lootable=true){const y=groundH(x,z);stat(x,z).at(x,y,z,ry,g=>{g.box(0,.62,0,1.8,.6,4.1,c);g.box(0,1.18,-.2,1.6,.62,2.1,0x7fa3aa);g.box(0,1.5,-.2,1.62,.08,2.0,c);for(const s of[-1,1])for(const q of[.86,-.7])g.box(s*.78,1.18,q,.08,.62,.08,c);for(const s of[-1,1])for(const q of[1.3,-1.3])g.cyl(s*.85,.34,q,.36,.36,.24,DARK,10,0,0,Math.PI/2);g.box(0,.5,2.08,1.84,.2,.14,STEEL);g.box(0,.5,-2.08,1.84,.2,.14,STEEL);for(const s of[-1,1])g.box(s*.66,.75,2.06,.3,.18,.05,0xfff0c0);g.box(.5,.94,1.4,.5,.03,.6,0xa05a34)});
  const c0=Math.abs(Math.cos(ry)),s0=Math.abs(Math.sin(ry)),W=c0*.9+s0*2.05,D=s0*.9+c0*2.05;C.box(x-W,y,z-D,x+W,y+1.4,z+D);if(lootable){const id=container(x-Math.sin(ry)*2.2,y,z-Math.cos(ry)*2.2,0,'','Bagagliaio','auto',[1,3]);}}
function fence(x1,z1,x2,z2,c=0xc7ab7c){const L=hyp(x2-x1,z2-z1),n=Math.max(1,Math.round(L/.45));for(let i=0;i<=n;i++){const t=i/n,x=lerp(x1,x2,t),z=lerp(z1,z2,t);if(_jr()<.08)continue;stat(x,z).box(x,groundH(x,z)+.6+_jr()*.1,z,x1===x2?.07:.3,1.3,x1===x2?.3:.07,c,0,(_jr()-.5)*.12,(_jr()-.5)*.12)}
  const g=stat((x1+x2)/2,(z1+z2)/2),y=groundH((x1+x2)/2,(z1+z2)/2);if(x1===x2)g.box(x1,y+.9,(z1+z2)/2,.05,.12,L,c);else g.box((x1+x2)/2,y+.9,z1,L,.12,.05,c);C.box(Math.min(x1,x2)-.08,y-.5,Math.min(z1,z2)-.08,Math.max(x1,x2)+.08,y+1.25,Math.max(z1,z2)+.08,{thin:1})}

function buildTown(){
  const Y=2,g=stat(33,74),RD=0x8e8878,LN=0xf0e2b0;
  const road=(x0,z0,x1,z1)=>{for(let x=x0;x<x1;x+=10)for(let z=z0;z<z1;z+=10){const X=Math.min(x+10,x1),Z=Math.min(z+10,z1);stat(x,z).box((x+X)/2,Y+.0,(z+Z)/2,X-x,.08,Z-z,RD)}};
  road(-60,71,126,79);road(36,16,44,71);road(36,79,44,134);
  for(let x=-56;x<124;x+=6)if(Math.abs(x-40)>6)stat(x,75).box(x,Y+.05,75,2.4,.02,.22,LN);for(let z=20;z<132;z+=6)if(Math.abs(z-75)>6)stat(40,z).box(40,Y+.05,z,.22,.02,2.4,LN);
  for(const z of[70.2,79.8])for(let x=-60;x<126;x+=8)if(Math.abs(x+4-40)>7)stat(x,z).box(x+4,Y+.05,z,7.9,.16,1.4,0xcfc4aa);
  for(const x of[-6,12,62,80,98,116])house({x,z:57,w:10.5,d:9,door:0,dc:-2});
  for(const x of[-42,-22,-3,16,63,81,99])house({x,z:93,w:10.5,d:9,door:2,dc:2});
  house({x:62,z:32,w:24,d:16,door:3,kind:'market',flat:1,h:3.8,col:0xe9dcc0,sign:0xd8402f,shop:1,dw:2.2,nodoor:1});
  house({x:20,z:32,w:13,d:10,door:1,kind:'polizia',flat:1,col:0xa9bccb,sign:0x2f5f9a});
  house({x:20,z:117,w:13,d:10,door:1,kind:'clinica',flat:1,col:0xf0ece0,sign:0x3f9a6a});
  house({x:60,z:117,w:13,d:11,door:3,kind:'garage',flat:1,col:0xc79a66,sign:0xe0902c,dw:3,nodoor:1});
  // steccati e giardini
  for(const x of[-15,3,21,53,71,89,107])fence(x,47,x,60);for(const x of[-32,-12.5,6.5,26,53,72,90])fence(x,91,x,104);fence(-15,47,21,47);fence(53,47,125,47);fence(-50,104,26,104);fence(53,104,108,104);
  // scuolabus di traverso
  stat(-46,72).at(-46,Y,72,.5,g=>{g.box(0,1.55,0,2.5,2.1,9,0xf0a81e);g.box(0,2.7,0,2.3,.25,8.7,0xf6bb3c);g.box(0,1.0,5,2.3,1.1,1.4,0xf0a81e);g.box(0,1.0,0,2.56,.16,9.1,DARK);for(let i=0;i<6;i++)for(const s of[-1,1])g.box(s*1.24,2.05,-3.4+i*1.35,.06,.75,.95,0x4a5a5c);g.box(0,2.05,4.5,2,.8,.06,0x4a5a5c);for(const s of[-1,1])for(const z of[-2.9,3.6])g.cyl(s*1.15,.5,z,.52,.52,.3,DARK,10,0,0,Math.PI/2);g.box(0,1.4,-4.52,.9,1.7,.06,0xd89018)});
  for(let i=-4;i<5;i++)C.cyl(-46+Math.sin(.5)*i,72+Math.cos(.5)*i*1.05,1.35,Y,Y+2.8);container(-46-Math.sin(.5)*5,Y,72-Math.cos(.5)*5,0,'','Retro dello scuolabus','auto',[3,5]);
  const cc=[0x4d86a8,0xc8553c,0xe3d9c0,0x6f8a56,0x8a5a78,0xd8a03c];[[6,72.8,1.5],[27,77.5,1.7],[52,73,1.35],[88,77,1.62],[110,72.6,1.5],[37.8,48,.05],[42.4,98,3.0],[38,122,.2],[73,46,1.57],[-20,77.4,1.4],[46.5,30,.02],[46.5,36,.06]].forEach((c,i)=>car(c[0],c[1],c[2],cc[i%6]));
  // lampioni, bidoni, alberi del viale
  for(let x=-50;x<124;x+=22)if(Math.abs(x-40)>8){stat(x,69).cyl(x,Y+2.6,69.4,.07,.1,5.2,IRON,6);stat(x,69).box(x,Y+5.2,70.1,.12,.1,1.5,IRON);stat(x,69).box(x,Y+5.1,70.8,.3,.14,.5,0xfff0c0);C.cyl(x,69.4,.12,Y,Y+5,{thin:1})}
  for(const[x,z]of[[2,70],[47,68],[70,81],[-30,81],[105,81]])container(x,Y,z,0,'botte','Bidone','auto',[1,3]);
  // orologio nella piazza
  const cg=stat(48,86);
  cg.box(49,Y+.3,86,5,.6,5,0xc2b596);C.box(46.5,Y-.2,83.5,51.5,Y+.6,88.5,{nostand:0});cg.box(49,Y+6.5,86,3,12,3,0xd9c79c);C.box(47.5,Y,84.5,50.5,Y+13,87.5);cg.box(49,Y+13,86,3.6,.5,3.6,0xb39f74);cg.cone(49,Y+15.4,86,2.9,4.4,0x9a4a34,4,0,Math.PI/4);for(const s of[-1,1]){cg.cyl(49,Y+10.8,86+s*1.52,1.15,1.15,.08,0xfaf3dc,16,Math.PI/2);cg.box(49.12,Y+11.05,86+s*1.6,.1,.65,.04,DARK);cg.box(49.3,Y+10.75,86+s*1.6,.6,.1,.04,DARK)}
}
function buildFarm(){
  const y=2.6;house({x:-118,z:58,w:10.5,d:9,door:0});house({x:-146,z:64,w:16,d:12,door:1,dw:3.4,kind:'fienile',col:0xb4402e,roof:0x6d5a4a,h:4.2,nodoor:1});
  const g=stat(-130,90);g.cyl(-150,y+5,82,2.4,2.4,10,0xb9c0bc,12);g.sph(-150,y+10,82,2.4,0x9aa3a0,1,.6,1,1);C.cyl(-150,82,2.5,y,y+11);
  fence(-143,76,-118,76);fence(-143,100,-118,100);fence(-143,76,-143,100);
  for(let r=0;r<7;r++)for(let i=0;i<9;i++){const x=-140+i*2.5,z=79+r*3,j=_jr();if(j<.25)continue;if(j<.6){g.sph(x,y+.18,z,.32,0xe2801f,1,.75,1,1);g.cyl(x,y+.45,z,.03,.05,.12,0x4f8a34,5)}else{g.beam(x,y,z,x+.1,y+1.6,z,.04,0xb7a24a,5);for(let k=0;k<4;k++)g.beam(x,y+.5+k*.3,z,x+Math.cos(k*2)*.4,y+.8+k*.3,z+Math.sin(k*2)*.4,.03,0x9aa83c,4)}}
  g.beam(-130,y,88,-130,y+2.2,88,.07,WOOD,6);g.beam(-131,y+1.6,88,-129,y+1.6,88,.05,WOOD,6);g.box(-130,y+1.4,88,.7,.8,.3,0x4d86a8);g.sph(-130,y+2.2,88,.28,0xe8c88a);g.cone(-130,y+2.6,88,.45,.5,0xb98a4c,8);
  container(-123,y,72,1,'botte','Mangiatoia','fattoria');container(-136,y,70,2,'cassa','Cassa di sementi','fattoria',[3,5]);car(-112,72,1.2,0xc8553c);
}
function buildMil(){
  const y=4.6,cx=70,cz=-130,g=stat(cx,cz);
  for(const[x,z]of[[60,-140],[60,-128],[82,-142]]){g.gable(x,y+1.1,z,6.6,1.6,5,0x6c7848);for(const s of[-1,1]){g.box(x,y+.6,z+s*2.4,6.4,1.2,.08,0x5f6b42)}C.box(x-3.2,y,z-2.5,x+3.2,y+1.2,z-2.3);C.box(x-3.2,y,z+2.3,x+3.2,y+1.2,z+2.5);container(x-2.4,y,z,1,'cassa_mil','Cassa militare','militare',[2,4]);container(x+1,y,z-1.7,0,'cassa_mil','Cassa di munizioni','militare',[2,4])}
  for(let k=0;k<4;k++){const a=k*1.57+.78;for(let i=-3;i<4;i++)for(let r=0;r<2;r++){const aa=a+i*.055,x=cx+Math.cos(aa)*22,z=cz+Math.sin(aa)*22;g.sph(x,groundH(x,z)+.2+r*.36,z,.55,0xc9b184,1,.42,.7,1)}for(let i=-3;i<4;i+=2)C.cyl(cx+Math.cos(a+i*.055)*22,cz+Math.sin(a+i*.055)*22,1,y-1,y+.95)}
  // elicottero abbattuto
  g.at(80,y,-122,.7,g=>{g.sph(0,1.1,0,1.7,0x57653e,.85,.8,1.6,1);g.box(0,1.5,1.9,1.5,.9,.8,0x7fa3aa,0,.5);g.beam(0,1.3,-2,0.4,2,-7.5,.45,0x57653e,7,.18);g.box(.4,2.7,-7.4,.12,1.6,.9,0x57653e,0,.3);g.box(0,2.7,0,.3,.6,.3,DARK);for(let i=0;i<3;i++)g.box(Math.cos(i*2.1+.3)*2.4,2.95-i*.15,Math.sin(i*2.1+.3)*2.4,4.8,.05,.32,DARK,-(i*2.1+.3),0,-.06*i)});
  C.cyl(80,-122,1.9,y,y+2.6);C.cyl(77,-125.4,1,y,y+2.4);container(82.4,y,-120,0,'cassa_mil','Carico dell\'elicottero','militare',[4,6]);
  g.cyl(66,groundH(66,-118)+3,-118,.12,.16,6,IRON,6);g.box(66,y+5.4,-118,1.6,.9,.1,0xc8402f);C.cyl(66,-118,.2,y,y+6)
}
function buildFantasy(){
  // cerchio di pietre
  const y=6,cx=-30,cz=-172,g=stat(cx,cz);
  for(let i=0;i<9;i++){const a=i/9*TAU,x=cx+Math.cos(a)*9,z=cz+Math.sin(a)*9,h=3+_jr()*1.6;g.box(x,y+h/2-.2,z,1.3,h,.8,0x8f938c,-a+Math.PI/2,(_jr()-.5)*.15,(_jr()-.5)*.15);C.cyl(x,z,.75,y-1,y+h);NIGHTGLOW.push([x-Math.cos(a)*.5,y+h*.6,z-Math.sin(a)*.5,.16,0x7ff0e0])}
  g.cyl(cx,y+.4,cz,1.3,1.6,.8,0x9a9f96,9);C.cyl(cx,cz,1.5,y,y+.8);NIGHTGLOW.push([cx,y+1.1,cz,.35,0xffa628]);
  IA.push({x:cx,y:y+1,z:cz,r:2.6,l:()=>altarLabel(),a:()=>altar()});container(cx+4,y,cz-3,1,'forziere','Forziere delle radici','arcano',[3,5]);
  container(-128,groundH(-128,-110),-110,1,'forziere','Forziere coperto di muschio','arcano',[2,4]);container(-172,groundH(-172,-40),-40,1,'forziere','Forziere coperto di muschio','arcano',[2,4]);container(20,groundH(20,-190),-190,0,'forziere','Forziere coperto di muschio','arcano',[2,4]);container(-190,groundH(-190,-150),-150,0,'forziere','Forziere coperto di muschio','arcano',[3,4]);
  // carro della Volpe
  const fx=-44,fz=-28,fy=3.4,f=stat(fx,fz);
  f.at(fx,fy,fz,.5,g=>{g.box(0,1.5,0,4,2,2.3,0xc8553c);g.box(0,.6,0,4.2,.2,2.5,WOOD);g.cyl(0,2.5,0,1.25,1.25,4.3,0xe9c23e,12,0,0,Math.PI/2);g.box(0,1.7,1.17,1.7,1,.08,0x5a3a24);g.box(0,1.15,1.5,2,.1,.7,WOOD2);for(const s of[-1,1])for(const x of[-1.3,1.3])g.torus(x,.55,s*1.25,.5,.09,WOOD);for(let i=0;i<5;i++)g.box(-.8+i*.4,2.35,1.5,.38,.08,.8,i%2?0xf6ecd2:0xd8402f,0,.35);g.sph(-.5,1.3,1.5,.12,0xffa628);g.sph(0,1.32,1.5,.13,0xb48cf2);g.box(.5,1.32,1.5,.24,.24,.2,0x3f7fae)});
  C.cyl(fx-.9,fz+.5,1.5,fy,fy+3.4);C.cyl(fx+.9,fz-.5,1.5,fy,fy+3.4);
  const F=new Geo(.02);F.sph(0,.55,0,.36,0xe06a24,.85,1.1,.8,1);F.sph(0,.5,.2,.24,0xfbeedb,.8,1.1,.6,1);F.sph(0,1.08,.05,.3,0xe06a24,1,.85,.95,1);F.cone(0,1.0,.38,.12,.3,0xfbeedb,6,Math.PI/2);F.sph(0,1.02,.53,.045,0x1d120c);for(const s of[-1,1]){F.cone(s*.19,1.4,0,.1,.26,0xe06a24,4);F.sph(s*.13,1.14,.29,.045,0x1d120c);F.beam(s*.22,.75,.1,s*.3,.45,.3,.07,0x5a2c14,5)}F.beam(0,.3,-.25,.25,.75,-.7,.12,0xe06a24,6,.17);F.sph(.27,.85,-.74,.17,0xfbeedb);F.cyl(0,.83,0,.27,.27,.1,0x2f7a6a,9);F.box(.15,.7,.2,.12,.26,.05,0x2f7a6a);
  const fox=mesh(F,MAT.char);fox.position.set(fx+1.15,fy,fz+2.1);fox.rotation.y=.5;scene.add(fox);W3.fox=fox;C.cyl(fx+1.15,fz+2.1,.4,fy,fy+1.3);IA.push({x:fx+1.15,y:fy+1,z:fz+2.1,r:3,l:()=>'Parla con la Volpe',a:()=>openShop()});LAMPS.push({x:fx+2,y:fy+2.2,z:fz+2,c:0xffb050,i:14})}
const W3={};

/* ---------- vegetazione ---------- */
const VEG={};
function vegGeos(){
  const pine=new Geo();pine.cyl(0,1.2,0,.18,.28,2.6,0x7a4a2c,7);[[2.6,1.9,2.6],[4.1,1.55,2.4],[5.5,1.15,2.2],[6.8,.7,1.9]].forEach(([y,r,h],i)=>pine.cone(0,y+.4,0,r,h,[0x3f6e3a,0x47793f,0x508645,0x5a924c][i],8,0,i));
  const oak=new Geo();oak.cyl(0,1.3,0,.2,.34,2.8,0x7d5230,7);oak.beam(0,2,0,1,3.3,.3,.14,0x7d5230,5);[[0,4.2,0,1.6],[1.2,3.8,.4,1.1],[-1.1,3.7,-.3,1.15],[.2,3.6,-1.1,1.05],[-.2,3.7,1.1,1.05]].forEach(([x,y,z,r],i)=>oak.sph(x,y,z,r,[0x7da24a,0x6f9643,0x88ad52,0x638a3c,0x769c48][i],1,.85,1,1));
  const gold=new Geo();gold.cyl(0,1.2,0,.18,.3,2.6,0x8a6340,7);[[0,3.9,0,1.5],[1,3.5,.3,1],[-1,3.4,-.4,1.1],[0,3.4,1,.9]].forEach(([x,y,z,r],i)=>gold.sph(x,y,z,r,[0xd3a045,0xc99440,0xdcae54,0xbf8a3a][i],1,.88,1,1));
  const red=new Geo();{const c=[0x9c4a2c,0x8c4027,0xa9532f];for(let i=0;i<10;i++){const a=i/10*TAU;red.beam(Math.cos(a)*1.25,-.3,Math.sin(a)*1.25,Math.cos(a)*.72,14,Math.sin(a)*.72,.5,c[i%3],5,.34);}red.cyl(0,20,0,.5,1,14,c[0],9);red.cyl(0,6,0,.95,1.2,13,0x7a3820,8);[[17,2.6],[20,3.1],[23,2.7],[26,2],[28.5,1.2]].forEach(([y,r],i)=>{for(let k=0;k<4;k++){const a=k*1.57+i;red.sph(Math.cos(a)*r*.6,y+k*.3,Math.sin(a)*r*.6,r*.62,[0x4c7a3c,0x568644,0x619149,0x456f36][k],1.2,.7,1.2,1)}})}
  const bush=new Geo();[[0,.4,0,.6],[.45,.3,.2,.42],[-.4,.32,-.15,.45]].forEach(([x,y,z,r],i)=>bush.sph(x,y,z,r,[0x6f9643,0x7da24a,0x638a3c][i],1,.85,1,1));
  const rock=new Geo();rock.sph(0,.4,0,.9,0x9a978c,1.2,.75,1,0);rock.sph(.8,.2,.3,.45,0x8b887e,1,.8,1,0);
  const fern=new Geo();for(let i=0;i<7;i++){const a=i/7*TAU,c=Math.cos(a),s=Math.sin(a);fern.quad([0,.05,0],[c*.35-s*.12,.45,s*.35+c*.12],[c*.75,.2,s*.75],[c*.35+s*.12,.45,s*.35-c*.12],i%2?0x4f8a45:0x5b9a4e)}
  const grass=new Geo(.12);for(let i=0;i<5;i++){const a=i*1.3,c=Math.cos(a)*.18,s=Math.sin(a)*.18,h=.35+(i%3)*.14;grass.tri([c-.05,0,s],[c+.05,0,s],[c*1.8,h,s*1.8],0xffffff)}
  const flw=new Geo(.05);for(let i=0;i<3;i++){const x=Math.cos(i*2.1)*.22,z=Math.sin(i*2.1)*.22;flw.beam(x,0,z,x*1.1,.35,z*1.1,.012,0x5f8a3c,3);flw.sph(x*1.1,.38,z*1.1,.07,0xffffff,1,.6,1,0)}
  const shr=new Geo();for(const[x,z,s]of[[0,0,1],[.35,.15,.65],[-.25,.25,.5]]){shr.cyl(x,.18*s,z,.05*s,.07*s,.36*s,0xf0e6d0,6);shr.sph(x,.38*s,z,.2*s,0xffffff,1,.6,1,1)}
  const pebble=new Geo();pebble.sph(0,.1,0,.2,0xa5a196,1.2,.7,1,0);pebble.sph(.22,.07,.1,.12,0x8f8c82,1,.8,1,0);
  const stick=new Geo();stick.beam(-.5,.08,0,.5,.1,.1,.05,0x8a5a34,5);stick.beam(-.3,.08,.3,.4,.12,-.2,.04,0x9a6a3e,5);
  return{pine,oak,gold,red,bush,rock,fern,grass,flw,shr,pebble,stick}}
function plant(){
  const G=vegGeos(),R=rng(1234),L={};for(const k in G)L[k]=[];
  const clear=(x,z,m=0)=>{if(m>=1&&hyp(x+118,z+92)<34&&inArc(Math.atan2(z+92,x+118),.45,1.9))return false;for(const f of FLATS){if(f.hx){if(Math.abs(x-f.rx)<f.hx&&Math.abs(z-f.rz)<f.hz)return false}else if(!f.cap&&hyp(x-f.x,z-f.z)<f.r-3+m)return false}return pathD(x,z)>2.4+m};
  const grid={};const far=(x,z,d)=>{const i=Math.floor(x/8),j=Math.floor(z/8);for(let a=-1;a<2;a++)for(let b=-1;b<2;b++)for(const q of grid[(i+a)+','+(j+b)]||NONE)if(hyp(q[0]-x,q[1]-z)<d+q[2])return false;(grid[i+','+j]||(grid[i+','+j]=[])).push([x,z,d]);return true};
  const add=(k,x,z,s,c)=>L[k].push({x,z,y:groundH(x,z),s,ry:R()*TAU,c});
  for(let i=0;i<150;i++){const x=-225+R()*330,z=-225+R()*240;if(forestK(x,z)>.6&&clear(x,z,3)&&groundH(x,z)>1.4&&far(x,z,3.4))add('red',x,z,.75+R()*.6)}
  for(let i=0;i<2600&&L.pine.length+L.oak.length+L.gold.length<760;i++){const x=-228+R()*400,z=-225+R()*445;const h=groundH(x,z);if(h<1.5||!clear(x,z,1)||R()>.28+forestK(x,z)*.72||!far(x,z,1.5))continue;const f=forestK(x,z);add(f>.5?(R()<.62?'pine':'oak'):(R()<.72?'gold':'oak'),x,z,.75+R()*.55)}
  // alberi in paese
  for(const[x,z]of[[-52,50],[3.5,45],[28,55],[71,52],[-33,100],[7,101],[90,99],[108,60],[29,88],[118,92],[-12,46],[70,18],[24,20],[118,22],[100,30],[-50,112],[-20,120],[95,122]])if(far(x,z,2))add(R()<.7?'gold':'oak',x,z,.9+R()*.4);
  for(let i=0;i<420;i++){const x=-225+R()*380,z=-220+R()*440;if(groundH(x,z)>1.3&&clear(x,z)&&far(x,z,.8))add(R()<.72?'bush':'rock',x,z,.6+R()*.8)}
  for(let i=0;i<650;i++){const x=-225+R()*340,z=-220+R()*250;if(forestK(x,z)>.6&&clear(x,z,.5))add(R()<.75?'fern':'shr',x,z,.7+R()*.8,R()<.5?0xd8402f:0x5fe0d0)}
  for(let i=0;i<9000;i++){const x=-215+R()*380,z=-200+R()*400;if(groundH(x,z)<1.2||pathD(x,z)<2.2)continue;if(isTown(x,z)&&(Math.abs(z-75)<6.5||Math.abs(x-40)<5.5&&z>14||HOUSES.some(h=>Math.abs(x-h.x)<h.w/2+.3&&Math.abs(z-h.z)<h.d/2+.3)))continue;const f=forestK(x,z);if(hyp(x+118,z+92)<9)continue;R()<.93?add('grass',x,z,.7+R()*.9,pick2(R,f>.5?[0x7ea64a,0x6f9740,0x8db554]:[0xc9b964,0xbcae58,0xa9a552])):add('flw',x,z,.8+R()*.5,pick2(R,[0xf4ead0,0xf0c040,0xe88a9a,0x9ab8f0]))}
  for(let i=0;i<260;i++){const x=-215+R()*370,z=-200+R()*400;if(groundH(x,z)>1.2&&pathD(x,z)>1&&!(isTown(x,z)&&HOUSES.some(h=>Math.abs(x-h.x)<h.w/2+1&&Math.abs(z-h.z)<h.d/2+1))&&hyp(x+118,z+92)>11&&hyp(x+28,z-58)>8)add(R()<.55?'pebble':'stick',x,z,1)}
  const o=new T.Object3D(),col=new T.Color();
  for(const k in L){const mat=k==='grass'||k==='flw'?MAT.grass:(['fern'].includes(k)?MAT.dbl:(['pine','oak','gold','bush'].includes(k)?MAT.leaf:MAT.world));const im=new T.InstancedMesh(G[k].build(),mat,L[k].length);im.castShadow=!['grass','flw','fern','pebble'].includes(k);im.receiveShadow=true;im.frustumCulled=false;
    L[k].forEach((t,i)=>{o.position.set(t.x,t.y-.05,t.z);o.rotation.set(0,t.ry,0);o.scale.setScalar(t.s);o.updateMatrix();im.setMatrixAt(i,o.matrix);if(t.c!==undefined)im.setColorAt(i,col.setHex(t.c));
      const T0={k,i,...t,im,m:o.matrix.clone(),col:t.c!==undefined?new T.Color(t.c):null};(im.userData.tmp||(im.userData.tmp=[])).push(T0);
      if(['pine','oak','gold'].includes(k)){T0.id=TREES.length;T0.hp=100;T0.c=C.cyl(t.x,t.z,.34*t.s,t.y-1,t.y+4*t.s,{tree:T0,nostand:1});TREES.push(T0)}
      if(k==='red')C.cyl(t.x,t.z,1.35*t.s,t.y-1,t.y+30,{nostand:1});if(k==='rock')C.cyl(t.x,t.z,.85*t.s,t.y-1,t.y+.75*t.s);
      if(k==='pebble'||k==='stick'||k==='shr'){T0.id=PICK.length;PICK.push(T0);IA.push({x:t.x,y:t.y+.3,z:t.z,r:1.6,l:()=>S.picked[T0.id]!==undefined?null:'Raccogli '+(k==='pebble'?'pietra':k==='stick'?'ramo':'funghi'),a:()=>pickUp(T0)})}
    });
    VEG[k]=im;im.instanceMatrix.needsUpdate=true;if(k==='grass'||k==='flw')im.userData.full=L[k].length;else{im.userData.list=im.userData.tmp;if(im.castShadow){im.castShadow=false;const sh=new T.InstancedMesh(im.geometry,GHOST,L[k].length);sh.castShadow=true;sh.frustumCulled=false;im.userData.sh=sh;scene.add(sh)}}scene.add(im)}
}
function setTree(t,vis){t.gone=!vis;vegDirty=true;if(t.c&&t.c.k)t.c.off=!vis}
// tiene solo le piante entro la nebbia, e le ombre solo vicino al giocatore
let vegDirty=true,vegX=1e9,vegZ=0,vegR=0;
function cullVeg(x,z,R){if(!vegDirty&&hyp(x-vegX,z-vegZ)<6&&R===vegR)return;vegDirty=false;vegX=x;vegZ=z;vegR=R;
  for(const k in VEG){const im=VEG[k],l=im.userData.list;if(!l)continue;const sh=im.userData.sh;let n=0,m=0;for(const t of l){if(t.gone)continue;const d=hyp(t.x-x,t.z-z);if(d>R)continue;if(t.col)im.setColorAt(n,t.col);im.setMatrixAt(n++,t.m);if(sh&&d<62)sh.setMatrixAt(m++,t.m)}im.count=n;im.instanceMatrix.needsUpdate=true;if(im.instanceColor)im.instanceColor.needsUpdate=true;if(sh){sh.count=m;sh.visible=m>0;sh.instanceMatrix.needsUpdate=true}}}

/* ---------- rifugi speciali ---------- */
const SH={}; // runtime: {def,y,meshes,cols,ias,spots}
const has=(id,u)=>S&&S.sh[id]&&S.sh[id].ups.includes(u);
function shellSurf(o){ // superficie di rivoluzione con scanalature e aperture
  const{x,y,z,rows,rad,seg,col,skip,jit=.05}=o,g=new Geo(jit);const P=(i,r)=>{const a=i/seg*TAU,R=rad(a,r);return[x+Math.cos(a)*R,y+r,z+Math.sin(a)*R]};
  for(let j=0;j<rows.length-1;j++)for(let i=0;i<seg;i++){if(skip&&skip(i,rows[j]))continue;g.quad(P(i,rows[j]),P(i,rows[j+1]),P(i+1,rows[j+1]),P(i+1,rows[j]),col(i,rows[j]))}return g}
function buildShelter(id){
  const D=SHELTERS[id],old=SH[id];if(old){old.meshes.forEach(m=>{scene.remove(m.m);m.m.geometry.dispose()});old.cols.forEach(c=>C.del(c));for(const i of old.ias){const k=IA.indexOf(i);if(k>=0)IA.splice(k,1)}for(const l of old.lamps){const k=LAMPS.indexOf(l);if(k>=0)LAMPS.splice(k,1)}}
  const y=groundH(D.x,D.z),s=SH[id]={id,def:D,x:D.x,y,z:D.z,meshes:[],cols:[],ias:[],lamps:[]};
  const add=(g,mat,o={})=>{const m=mesh(g,mat);scene.add(m);s.meshes.push({m,...o});return m},col=c=>{C.add(c);s.cols.push(c);return c},ia=o=>{IA.push(o);s.ias.push(o)};
  const lamp=(x,y,z,c,i)=>{const l={x,y,z,c,i};LAMPS.push(l);s.lamps.push(l)};
  const lad=(x,z,y0,y1,out,ex,ez)=>{ia({x,y:y0+1,z,r:1.7,l:()=>'Sali la scala',a:()=>climb({x,z,y0,y1,out,ex,ez})});ia({x:ex,y:y1+.6,z:ez,r:1.5,l:()=>'Scendi la scala',a:()=>climb({x,z,y0,y1,out,ex,ez},true)});s.ladder={x,z,y0,y1,out,ex,ez}};
  ({torre(){const X=D.x,Z=D.z,F=13,g=new Geo();s.R=5;s.floors=[y+F];s.shell=[4.95,y+F-.5,y+F+6];
      for(let k=0;k<4;k++){const a=k*Math.PI/2+.785,bx=X+Math.cos(a)*5.6,bz=Z+Math.sin(a)*5.6,tx=X+Math.cos(a)*4.5,tz=Z+Math.sin(a)*4.5;g.box(bx,y+.15,bz,1.4,.5,1.4,0xc2b8a2);g.beam(bx,y,bz,tx,y+F,tz,.26,0x8b979a,8,.22);col({k:'cyl',x:bx,z:bz,r:.42,y0:y-1,y1:y+4});
        const b=a+Math.PI/2;for(const[h0,h1]of[[.5,4.5],[4.5,8.7],[8.7,12.6]]){const r=h=>lerp(5.6,4.5,h/F),p=(q,h)=>[X+Math.cos(q)*r(h),y+h,Z+Math.sin(q)*r(h)];g.beam(...p(a,h0),...p(b,h1),.07,0x9aa6a8,5);g.beam(...p(b,h0),...p(a,h1),.07,0x9aa6a8,5);g.beam(...p(a,h1),...p(b,h1),.1,0x7f8b8e,5)}}
      g.cyl(X,y+F-.9,Z,5,1.2,1.4,0x7d8a86,20);g.cyl(X,y+4,Z,.4,.4,9,0x8b5a40,8);col({k:'cyl',x:X,z:Z,r:.45,y0:y,y1:y+F-1});
      g.torus(X,y+F-.1,Z,5.05,.16,0xa5553a,Math.PI/2,0,TAU,24);
      if(has(id,'bal')){g.sector(X,y+F,Z,5,6.95,0,TAU,.16,0xc28f56,36);col({k:'disc',x:X,z:Z,r0:4.8,r1:7.05,r:7.05,y1:y+F});for(let i=0;i<24;i++){const a=i/24*TAU+.13;if(Math.abs(angDiff(a,Math.PI/2))<.16)continue;const c=Math.cos(a),q=Math.sin(a);g.beam(X+c*6.85,y+F,Z+q*6.85,X+c*6.85,y+F+1.1,Z+q*6.85,.06,WOOD,5);if(i%2)g.beam(X+c*5,y+F-1,Z+q*5,X+c*6.8,y+F-.1,Z+q*6.8,.07,WOOD,5)}for(const h of[.55,1.08])for(let i=0;i<30;i++){const a=Math.PI/2+.13+i*(TAU-.26)/30,b=a+(TAU-.26)/30;g.beam(X+Math.cos(a)*6.85,y+F+h,Z+Math.sin(a)*6.85,X+Math.cos(b)*6.85,y+F+h,Z+Math.sin(b)*6.85,.045,WOOD2,5)}col({k:'ring',x:X,z:Z,r:6.95,th:.06,y0:y+F,y1:y+F+1.1,gaps:[{a:Math.PI/2,hw:.7,y0:y+F,y1:y+F+3}],thin:1})}
      else{g.sector(X,y+F,Z,4.9,6.95,Math.PI/2-.3,Math.PI/2+.3,.14,0x8b979a,3);col({k:'disc',x:X,z:Z,r0:4.8,r1:7.05,r:7.05,a0:Math.PI/2-.3,a1:Math.PI/2+.3,y1:y+F});for(const q of[-.29,.29]){const a=Math.PI/2+q;g.beam(X+Math.cos(a)*6.9,y+F,Z+Math.sin(a)*6.9,X+Math.cos(a)*6.9,y+F+1.1,Z+Math.sin(a)*6.9,.05,0x8b979a,5);g.beam(X+Math.cos(a)*5,y+F+1.05,Z+Math.sin(a)*5,X+Math.cos(a)*6.9,y+F+1.05,Z+Math.sin(a)*6.9,.04,0x8b979a,5);for(let i=0;i<4;i++)col({k:'cyl',x:X+Math.cos(a)*(5.3+i*.5),z:Z+Math.sin(a)*(5.3+i*.5),r:.12,y0:y+F,y1:y+F+1.1,thin:1})}}
      // scala
      const lz=Z+7.15;for(const q of[-.28,.28])g.beam(X+q,y+(has(id,'ret')?3:0),lz,X+q,y+F+1.1,lz,.04,0x7f8b8e,5);for(let i=has(id,'ret')?8:0;i<32;i++)g.beam(X-.28,y+.4+i*.4,lz,X+.28,y+.4+i*.4,lz,.028,0x9aa6a8,4);if(has(id,'ret')){for(let i=0;i<7;i++)g.beam(X-.25,y+.5+i*.4,lz+.12,X+.25,y+.5+i*.4,lz+.12,.03,ROPE,4);g.beam(X-.25,y,lz+.12,X-.25,y+3.2,lz+.12,.02,ROPE,4);g.beam(X+.25,y,lz+.12,X+.25,y+3.2,lz+.12,.02,ROPE,4)}
      lad(X,lz,y,y+F,[0,1],X,Z+6.05);
      if(has(id,'gro')){for(let i=0;i<24;i++){const a=i/24*TAU,b=(i+1)/24*TAU;g.beam(X+Math.cos(a)*5.75,y+F+5.8,Z+Math.sin(a)*5.75,X+Math.cos(b)*5.75,y+F+5.8,Z+Math.sin(b)*5.75,.11,0x5fa8c8,5)}g.beam(X+5.7,y+F+5.7,Z-.8,X+5.9,y+F+1.5,Z-.8,.1,0x5fa8c8,6);if(!has(id,'bal')){g.sector(X,y+F,Z,4.9,6.95,-.4,.16,.14,WOOD2,2);col({k:'disc',x:X,z:Z,r0:4.8,r1:7,r:7,a0:-.4,a1:.16,y1:y+F})}}
      if(has(id,'car')){const a=Math.PI/2+.62,c=Math.cos(a),q=Math.sin(a),px=X+c*8,pz=Z+q*8;g.beam(X+c*5,y+F+4,Z+q*5,px,y+F+4.4,pz,.12,WOOD,5);g.beam(X+c*5,y+F+2.6,Z+q*5,X+c*7,y+F+4.2,Z+q*7,.08,WOOD,5);g.torus(px,y+F+4.1,pz,.26,.08,0xe0a83c);g.beam(px,y+F+4,pz,px,y+1.3,pz,.03,ROPE,4);g.cyl(px,y+.5,pz,.62,.45,.7,0xc99a52,10);g.torus(px,y+.85,pz,.62,.06,0xa87a3c,Math.PI/2);g.beam(px-.5,y+.85,pz,px,y+1.5,pz,.02,ROPE,4);g.beam(px+.5,y+.85,pz,px,y+1.5,pz,.02,ROPE,4);col({k:'cyl',x:px,z:pz,r:.55,y0:y,y1:y+.85});
        ia({x:px,y:y+.8,z:pz,r:2,l:()=>'Apri il cesto della carrucola',a:()=>openStore('sh_'+id,'Cesto della carrucola',[8,8])});ia({x:X+c*6,y:y+F+1,z:Z+q*6,r:1.9,l:()=>'Issa il cesto',a:()=>openStore('sh_'+id,'Cesto della carrucola',[8,8])});ia({x:X+c*4.2,y:y+F+1,z:Z+q*4.2,r:1.7,l:()=>'Issa il cesto',a:()=>openStore('sh_'+id,'Cesto della carrucola',[8,8])})}
      add(g);
      // serbatoio
      const fin=has(id,'fin'),seg=36,wins=[2,3,16,17,26,27],skip=(i,h)=>(h>=F&&h<F+2.2&&(i===8||i===9))||(fin&&wins.includes(i)&&h>=F+1&&h<F+2.2);const rows=[F,F+1,F+2.2,F+3.6,F+4.8,F+6];
      const cc=(i,h)=>h>=F+3.6&&h<F+4.8?((i*7)%11<9?0xc96a55:0xaebfb4):((i*5+Math.floor(h))%9===0?0xa88a70:0xaebfb4);
      add(shellSurf({x:X,y,z:Z,rows,seg,rad:()=>5.08,col:cc,skip}),MAT.world,{shell:1});
      const rf=new Geo();rf.cone(X,y+F+7.8,Z,5.9,3.6,0xc2583f,12);for(let i=0;i<12;i++){const a=i/12*TAU+.0;rf.beam(X+Math.sin(a)*5.9,y+F+6.02,Z+Math.cos(a)*5.9,X,y+F+9.65,Z,.06,0x9a4330,4)}rf.sph(X,y+F+9.7,Z,.25,0x9a4330);
      for(const h of[1,3.6,4.8])rf.torus(X,y+F+h,Z,5.1,.045,0x7f938c,Math.PI/2,0,TAU,36);for(let i=0;i<36;i++)for(const h of[.5,2.9,4.2])if(!skip(i,F+h))rf.sph(X+Math.cos((i+.5)/36*TAU)*5.1,y+F+h,Z+Math.sin((i+.5)/36*TAU)*5.1,.045,0x6d7f79,1,1,1,0);
      add(rf,MAT.world,{shell:1});
      add(shellSurf({x:X,y,z:Z,rows,seg,rad:()=>4.94,col:(i,h)=>(i*5+Math.floor(h))%7===0?0xaa8260:0xb59a78,skip}),MAT.inner,{});
      if(fin){const wf=new Geo();for(const i of[3,17,27]){const a=i/36*TAU,c=Math.cos(a),q=Math.sin(a);wf.at(X+c*5,y+F+1.6,Z+q*5,-a+Math.PI/2,g=>{for(const s2 of[-1,1]){g.box(s2*.88,0,0,.14,1.4,.3,WOOD2);g.box(0,s2*.64,0,1.9,.14,.3,WOOD2)}g.box(0,0,0,.07,1.2,.1,WOOD2);g.box(0,0,0,1.7,.07,.1,WOOD2)})}add(wf)}
      const fl=new Geo();if(has(id,'pav'))for(let i=0;i<14;i++){const xx=-4.55+i*.7,L=2*Math.sqrt(Math.max(.2,4.93**2-xx*xx));fl.box(X+xx,y+F-.06,Z,.66,.12,L,i%2?0xb9824c:0xa87444)}else fl.cyl(X,y+F-.07,Z,4.93,4.93,.12,0xa08568,24);add(fl);
      col({k:'disc',x:X,z:Z,r0:0,r1:4.95,r:5,y1:y+F});col({k:'ring',x:X,z:Z,r:5.02,th:.12,y0:y+F-.2,y1:y+F+6,gaps:[{a:Math.PI/2,hw:.87,y0:y+F-.1,y1:y+F+2.2}],shell:1});
      s.spot=[X,y+F,Z];s.base=[X,Z+8.4];s.spawn={gro:[{t:'barile',x:X+5.9,y:y+F,z:Z-.8,r:0}],bal:[],ort:[{t:'fioriera',x:X-5.95,y:y+F,z:Z,r:1},{t:'fioriera',x:X,y:y+F,z:Z-5.95,r:0}],pav:[{t:'lanterna',x:X-2.4,y:y+F,z:Z-3.4,r:0}]};
      if(!has(id,'pav'))lamp(X,y+F+3,Z,0xffc070,3)},
    sequoia(){const X=D.x,Z=D.z,g=new Geo(),dA=Math.PI/2;s.R=5.95;s.shell=[5.95,y-1,y+14];const B1=4.5,B2=9;
      const bal=has(id,'bal'),skip=(i,h)=>(h<3&&(i===11||i===12))||(bal&&h>=B1&&h<7&&(i===16||i===17));
      const rad=(a,h)=>7.35+.75*Math.exp(-h/1.4)-h*.028+.24*Math.sin(a*11)+.12*Math.sin(a*23+h*.15),rows=[0,1,3,4.5,7,11,17,26,38,52,66];
      const cs=[0xa94f2c,0x9a4527,0xb55a34,0x8c3d24];
      add(shellSurf({x:X,y:y-.3,z:Z,rows,seg:48,rad,col:(i,h)=>cs[(i*3+(i>>2))%4],skip,jit:.06}),MAT.dbl,{shell:1});
      const top=new Geo();for(let i=0;i<34;i++){const a=i*2.4,h=30+i*1.15,r=2.5+4.5*Math.sin((i+2)/38*Math.PI);top.beam(X+Math.cos(a)*4,y+h-2,Z+Math.sin(a)*4,X+Math.cos(a)*(r+3),y+h,Z+Math.sin(a)*(r+3),.35,0x8c3d24,5,.15);top.sph(X+Math.cos(a)*(r+3),y+h+.6,Z+Math.sin(a)*(r+3),2.6,[0x4c7a3c,0x568644,0x619149][i%3],1.2,.75,1.2,1)}top.sph(X,y+70,Z,4,0x619149,1,1.2,1,1);add(top,MAT.leaf);
      // interno
      add(shellSurf({x:X,y:y-.3,z:Z,rows:[0,1,3,4.5,7,9.3,11.5,14.3],seg:48,rad:a=>5.98+.07*Math.sin(a*11),col:(i,h)=>[0x94663e,0x8d6039,0x996b42,0x885a35][(i*5)%4],skip}),MAT.inner,{});
      const jm=new Geo();for(const q of[-1,1]){const a=dA+q*TAU/48;jm.quad([X+Math.cos(a)*5.9,y-.3,Z+Math.sin(a)*5.9],[X+Math.cos(a)*8.1,y-.3,Z+Math.sin(a)*8.1],[X+Math.cos(a)*7.5,y+2.7,Z+Math.sin(a)*7.5],[X+Math.cos(a)*5.9,y+2.7,Z+Math.sin(a)*5.9],0x6a3a20)}jm.quad([X-1,y+2.7,Z+5.9],[X+1,y+2.7,Z+5.9],[X+1,y+2.7,Z+7.5],[X-1,y+2.7,Z+7.5],0x5a3018);
      if(bal)for(const q of[-1,1]){const a=17/48*TAU+q*TAU/48;jm.quad([X+Math.cos(a)*5.9,y+4.2,Z+Math.sin(a)*5.9],[X+Math.cos(a)*7.6,y+4.2,Z+Math.sin(a)*7.6],[X+Math.cos(a)*7.4,y+6.7,Z+Math.sin(a)*7.4],[X+Math.cos(a)*5.9,y+6.7,Z+Math.sin(a)*5.9],0x6a3a20)}add(jm,MAT.dbl);
      g.cyl(X,y+.02,Z,6,6,.1,0x5a3b26,20);for(let i=0;i<9;i++)if(i!==4||1)g.box(X-3.6+i*.9,y+.09,Z+_jr()*.6,.82,.06,7+_jr()*1.6-Math.abs(i-4)*.8,i%2?0xb07a46:0x9c6a3c);
      if(!has(id,'por'))g.box(X+1.9,y+1.2,Z+8.2,1.8,2.6,.2,0x8c3d24,.3,-.25);else{g.at(X-1.5,y,Z+7.9,-.9,g=>{for(let i=0;i<4;i++)g.box(-.7+i*.46,1.35,0,.42,2.7,.18,cs[i],0,0,.0);g.box(0,.7,-.12,1.8,.14,.06,ROPE);g.box(0,2,-.12,1.8,.14,.06,ROPE)});col({k:'box',x0:X-1.1,x1:X+1.1,y0:y,y1:y+2.7,z0:Z+6.6,z1:Z+7.1,zonly:1,sh:id,off:S.sh[id].hp<=0})}
      for(let i=0;i<6;i++){const a=i*1.05+.3;if(Math.abs(angDiff(a,dA))<.5)continue;g.beam(X+Math.cos(a)*7.6,y+1.1,Z+Math.sin(a)*7.6,X+Math.cos(a+.1)*11.5,y-.3,Z+Math.sin(a+.1)*11.5,.7,cs[i%4],6,.2)}
      add(g);
      const inner=5.98,stair=(a0,a1,y0,y1)=>{const q=new Geo(),n=13;for(let i=0;i<n;i++){const a=lerp(a0,a1,(i+.5)/n),h=lerp(y0,y1,(i+1)/n),c=Math.cos(a),k=Math.sin(a);q.beam(X+c*3.9,h-.12,Z+k*3.9,X+c*5.95,h-.12,Z+k*5.95,.15,i%2?0xa8703e:0x94602f,7);q.cyl(X+c*3.88,h-.12,Z+k*3.88,.13,.13,.04,0xe8c088,7,Math.PI/2,0,0);q.beam(X+c*4,h-.02,Z+k*4,X+c*4,h+.9,Z+k*4,.035,WOOD,4)}for(let i=0;i<n-1;i++){const a=lerp(a0,a1,(i+.5)/n),b=lerp(a0,a1,(i+1.5)/n),h=lerp(y0,y1,(i+1)/n),k=lerp(y0,y1,(i+2)/n);q.beam(X+Math.cos(a)*4,h+.85,Z+Math.sin(a)*4,X+Math.cos(b)*4,k+.85,Z+Math.sin(b)*4,.035,ROPE,4)}add(q,MAT.world,{fy:y0});col({k:'helix',x:X,z:Z,r0:3.8,r1:6.3,r:6.3,a0,a1,y0,y1})};
      const floor=(fy,hole)=>{const q=new Geo();const n=24;for(let i=0;i<n;i++){const a=i/n*TAU,b=(i+1)/n*TAU,m=(a+b)/2;const inH=inArc(m,hole.a0,hole.a1);q.sector(X,fy,Z,0.02,inH?hole.r:inner,a,b,.18,i%2?0xb17a46:0xab7543)}for(let i=0;i<8;i++){const a=i/8*TAU;if(!inArc(a,hole.a0,hole.a1))q.beam(X,fy-.3,Z,X+Math.cos(a)*5.9,fy-.3,Z+Math.sin(a)*5.9,.13,0x8a5a34,6)}add(q,MAT.world,{fy});col({k:'disc',x:X,z:Z,r0:0,r1:6.3,r:6.3,y1:fy,hole})};
      s.floors=[y+.1];col({k:'disc',x:X,z:Z,r0:0,r1:7.9,r:7.9,y1:y+.1});
      if(has(id,'sc1')){stair(3.3,5.2,y+.1,y+B1);floor(y+B1,{r:3.85,a0:3.55,a1:5.2});s.floors.push(y+B1);lamp(X,y+B1+2.9,Z,0xffc27a,9);col({k:'cyl',x:X+Math.cos(3.62)*3.9,z:Z+Math.sin(3.62)*3.9,r:.1,y0:y+B1,y1:y+B1+1,thin:1})}
      if(has(id,'sc2')){stair(5.5,7.4,y+B1,y+B2);floor(y+B2,{r:3.85,a0:5.75,a1:7.4});s.floors.push(y+B2);lamp(X,y+B2+2.9,Z,0xffc88a,9)}
      if(bal){const a0=1.75,a1=3.6,fy=y+B1,q=new Geo();q.sector(X,fy,Z,6,10.3,a0,a1,.18,0xc28f56,12);for(let i=0;i<=12;i++){const a=lerp(a0,a1,i/12),c=Math.cos(a),k=Math.sin(a);q.beam(X+c*10.15,fy,Z+k*10.15,X+c*10.15,fy+1.1,Z+k*10.15,.07,WOOD,5);if(i%3===0){q.beam(X+c*10,groundH(X+c*10,Z+k*10),Z+k*10,X+c*10,fy,Z+k*10,.14,0x8a5a34,6);col({k:'cyl',x:X+c*10,z:Z+k*10,r:.2,y0:y-1,y1:fy-.3})}if(i<12){const b=lerp(a0,a1,(i+1)/12);for(const h of[.55,1.08])q.beam(X+c*10.15,fy+h,Z+k*10.15,X+Math.cos(b)*10.15,fy+h,Z+Math.sin(b)*10.15,.05,WOOD2,5)}}
        for(const a of[a0,a1])for(let r=7.9;r<10.1;r+=.6){col({k:'cyl',x:X+Math.cos(a)*r,z:Z+Math.sin(a)*r,r:.22,y0:fy,y1:fy+1.1,thin:1});}for(const a of[a0,a1])q.beam(X+Math.cos(a)*7.6,fy+1.08,Z+Math.sin(a)*7.6,X+Math.cos(a)*10.15,fy+1.08,Z+Math.sin(a)*10.15,.05,WOOD2,5);
        for(const h of[2.9]){for(let i=0;i<8;i++){const a=lerp(a0,a1,i/7);q.sph(X+Math.cos(a)*9.9,fy+h-.3*Math.sin(i/7*Math.PI),Z+Math.sin(a)*9.9,.09,[0xffd060,0xff7a50,0x8fe0c0][i%3])}q.beam(X+Math.cos(a0)*9.9,fy,Z+Math.sin(a0)*9.9,X+Math.cos(a0)*9.9,fy+h+.2,Z+Math.sin(a0)*9.9,.05,WOOD,5);q.beam(X+Math.cos(a1)*9.9,fy,Z+Math.sin(a1)*9.9,X+Math.cos(a1)*9.9,fy+h+.2,Z+Math.sin(a1)*9.9,.05,WOOD,5)}
        add(q);col({k:'disc',x:X,z:Z,r0:5.8,r1:10.4,r:10.4,a0,a1,y1:fy});col({k:'ring',x:X,z:Z,r:10.2,th:.07,a0,a1,y0:fy,y1:fy+1.1,thin:1})}
      if(has(id,'cis')){const q=new Geo(),fx=X+9.5,fz=Z+4.2;for(const[a,b,h]of[[-1.4,-1.4,3.6],[1.6,-1.4,3.2],[-1.4,1.6,3.2],[1.6,1.6,2.9]]){q.beam(fx+a,y-.2,fz+b,fx+a,y+h,fz+b,.08,WOOD,5);col({k:'cyl',x:fx+a,z:fz+b,r:.14,y0:y-1,y1:y+3,thin:1})}q.quad([fx-1.5,y+3.6,fz-1.5],[fx-1.5,y+3.2,fz+1.7],[fx+1.7,y+2.9,fz+1.7],[fx+1.7,y+3.2,fz-1.5],0x2f7aa8);q.beam(fx+1,y+2.9,fz+1,fx,y+1.6,fz,.07,0x5fa8c8,5);add(q,MAT.dbl)}
      if(has(id,'sco')){const q=new Geo(),a=.45,hx=X+Math.cos(a)*5.4,hz=Z+Math.sin(a)*5.4;q.at(hx,y+1.7,hz,-a-Math.PI/2,g=>{g.box(0,0,0,.8,.8,.5,0xc28a50);g.gable(0,.4,0,1,.4,.8,0xb5563c);g.cyl(0,.05,.26,.2,.2,.03,0x2c1a10,10,Math.PI/2);g.box(0,-.42,.3,.7,.05,.4,WOOD);g.sph(.2,-.26,.3,.13,0xe2661c,1,1,1,1);g.sph(.2,-.08,.36,.1,0xe2661c);g.sph(.34,-.12,.2,.13,0xf08030,1,1.6,1,1);for(const s2 of[-1,1]){g.cone(.2+s2*.05,.04,.35,.03,.09,0xe2661c,4);g.sph(.2+s2*.04,-.06,.45,.018,0x1d120c)}});add(q);ia({x:hx,y:y+1.4,z:hz,r:2,l:()=>S.sh[id].gift>=1?'Prendi il regalo dello scoiattolo':'Lo scoiattolo ti osserva',a:()=>squirrel()})}
      if(has(id,'cuo')){const q=new Geo();q.sph(X,y+11.5,Z,.7,0xffa628,.8,1.3,.8,0);for(let i=0;i<8;i++){const a=i*.785;q.beam(X,y+12.4,Z,X+Math.cos(a)*5.9,y+13.8,Z+Math.sin(a)*5.9,.07,0xffa628,4,.03)}add(q,MAT.glow);lamp(X,y+11,Z,0xffa628,20)}
      const gaps=[{a:dA,hw:.98,y0:y-.5,y1:y+2.7}];if(bal)gaps.push({a:17/48*TAU,hw:.98,y0:y+B1,y1:y+B1+2.5});
      col({k:'ring',x:X,z:Z,r:6.95,th:.95,y0:y-1,y1:y+66,gaps,shell:1});
      s.spot=[X,y+.1,Z+1];s.base=[X,Z+9.6];s.spawn={stu:[{t:'stufa',x:X-4,y:y+.1,z:Z-1.6,r:1}],por:[{t:'lanterna',x:X+3.4,y:y+.1,z:Z+3,r:0}],cis:[{t:'barile',x:X+9.5,y:groundH(X+9.5,Z+4.2),z:Z+4.2,r:0}],sc2:[{t:'baule',x:X-3.2,y:y+B2,z:Z+1.5,r:1}],
        bal:[2.55,2.95,3.3].map(a=>({t:'fioriera',x:X+Math.cos(a)*8.9,y:y+B1,z:Z+Math.sin(a)*8.9,r:1,seed:'fragola'}))};
      lamp(X,y+3.2,Z,0xffc27a,has(id,'por')?7:4)},
    faro(){const X=D.x,Z=D.z,g=new Geo(),dA=Math.PI,In=4.2;s.R=In;s.shell=[In,y-1,y+15];const Fh=[0,5,10,15];
      const rows=[0,2.6,5,7.5,10,12.5,15],rad=(a,h)=>5.15-h*.028,skip=(i,h)=>h<2.6&&(i===17||i===18);
      add(shellSurf({x:X,y,z:Z,rows,seg:36,rad,col:(i,h)=>Math.floor(h/2.5+.01)%2?0xc9452f:0xf2ead6,skip,jit:.03}),MAT.world,{shell:1});
      add(shellSurf({x:X,y,z:Z,rows,seg:36,rad:()=>In+.02,col:(i,h)=>(i+Math.floor(h/2.5))%2?0xcdbf9e:0xc2b28e,skip}),MAT.inner,{});
      const jm=new Geo();for(const q of[-1,1]){const a=dA+q*TAU/36;jm.quad([X+Math.cos(a)*4.2,y,Z+Math.sin(a)*4.2],[X+Math.cos(a)*5.15,y,Z+Math.sin(a)*5.15],[X+Math.cos(a)*5.1,y+2.6,Z+Math.sin(a)*5.1],[X+Math.cos(a)*4.2,y+2.6,Z+Math.sin(a)*4.2],0x9a8c74)}add(jm,MAT.dbl);
      g.cyl(X,y-.5,Z,5.8,6.6,1,0x9a978c,14);g.cyl(X,y+.03,Z,4.25,4.25,.12,0xa89878,20);
      for(let i=0;i<14;i++){const a=i*.45+.8,r=9+_jr()*4;if(Math.abs(angDiff(a,dA))<.6)continue;const xx=X+Math.cos(a)*r,zz=Z+Math.sin(a)*r;g.sph(xx,groundH(xx,zz)+.2,zz,.8+_jr()*.9,0x8b887e,1.2,.8,1,0)}
      col({k:'disc',x:X,z:Z,r0:0,r1:5.9,r:5.9,y1:y+.09});
      const st=[[3.68,6.28],[.4,3.0],[3.4,6.0]];
      st.forEach(([a0,a1],k)=>{const y0=y+Fh[k]+(k?0:.09),y1=y+Fh[k+1],q=new Geo(),n=16;for(let i=0;i<n;i++){const a=lerp(a0,a1,i/n),b=lerp(a0,a1,(i+1)/n),h=lerp(y0,y1,(i+1)/n);q.sector(X,h,Z,2.75,In,a,b,.18,i%2?0x9a978c:0x8b887e);q.beam(X+Math.cos(a)*2.8,h,Z+Math.sin(a)*2.8,X+Math.cos(a)*2.8,h+.9,Z+Math.sin(a)*2.8,.03,DARK,4)}add(q,MAT.world,{fy:y0});col({k:'helix',x:X,z:Z,r0:2.6,r1:4.6,r:4.6,a0,a1,y0,y1});
        const hole={r:2.7,a0:a0+.5,a1},f=new Geo(),top=k===2,N=24;for(let i=0;i<N;i++){const a=i/N*TAU,b=(i+1)/N*TAU,m=(a+b)/2,h=inArc(m,hole.a0,hole.a1);if(h){f.sector(X,y1,Z,.02,2.7,a,b,.2,0xa87444);if(top)f.sector(X,y1,Z,In,6.4,a,b,.2,0x9aa0a0)}else f.sector(X,y1,Z,.02,top?6.4:In,a,b,.2,top?0x9aa0a0:(i%2?0xb9824c:0xa87444))}add(f,MAT.world,{fy:y1});
        if(top){col({k:'disc',x:X,z:Z,r0:0,r1:In+.1,r:In+.1,y1,hole});col({k:'disc',x:X,z:Z,r0:In,r1:6.45,r:6.45,y1})}else col({k:'disc',x:X,z:Z,r0:0,r1:4.6,r:4.6,y1,hole})});
      s.floors=Fh.map(f=>y+f);const T1=y+15,lit=has(id,'luc');const t=new Geo();t.cyl(X,T1+.5,Z,1.7,1.7,1,0xf2ead6,12);for(let i=0;i<8;i++){const a=i*.785;t.beam(X+Math.cos(a)*1.65,T1+1,Z+Math.sin(a)*1.65,X+Math.cos(a)*1.65,T1+3.2,Z+Math.sin(a)*1.65,.06,DARK,4)}t.cone(X,T1+4,Z,2.6,1.7,0xc9452f,10);t.sph(X,T1+5,Z,.25,DARK);t.beam(X,T1+5,Z,X,T1+6.4,Z,.04,DARK,4);
      for(let i=0;i<24;i++){const a=i/24*TAU,b=(i+1)/24*TAU;t.beam(X+Math.cos(a)*6.3,T1,Z+Math.sin(a)*6.3,X+Math.cos(a)*6.3,T1+1.1,Z+Math.sin(a)*6.3,.045,DARK,4);for(const h of[.55,1.1])t.beam(X+Math.cos(a)*6.3,T1+h,Z+Math.sin(a)*6.3,X+Math.cos(b)*6.3,T1+h,Z+Math.sin(b)*6.3,.04,DARK,4)}add(t);
      const lg=new Geo();lg.sph(X,T1+2.1,Z,.75,lit?0xfff2b0:0x7f8f90,1,1.2,1,1);add(lg,lit?MAT.glow:MAT.world);if(lit)lamp(X,T1+2.1,Z,0xffe6a0,40);
      col({k:'cyl',x:X,z:Z,r:1.75,y0:T1,y1:T1+4});col({k:'ring',x:X,z:Z,r:6.35,th:.06,y0:T1,y1:T1+1.1,thin:1});
      col({k:'ring',x:X,z:Z,r:4.67,th:.45,y0:y-1,y1:T1-.4,gaps:[{a:dA,hw:.85,y0:y-.3,y1:y+2.6}],shell:1});
      if(has(id,'por')){g.at(X-5.2,y,Z+1.5,.4,g=>{g.box(0,1.25,0,.16,2.5,1.6,0x5f7a86);for(const h of[.5,1.25,2])g.box(-.1,h,0,.06,.16,1.6,DARK)});col({k:'box',x0:X-4.9,x1:X-4.4,y0:y,y1:y+2.6,z0:Z-1,z1:Z+1,zonly:1,sh:id,off:S.sh[id].hp<=0})}
      if(has(id,'cis')){g.cyl(X+1,y+1.4,Z+7.6,1,1,2.6,0x5fa8c8,12);for(const h of[.4,1.4,2.4])g.torus(X+1,y+h,Z+7.6,1.02,.05,0x3f7f9e,Math.PI/2)}
      add(g);lamp(X,y+3,Z,0xffb860,8);lamp(X,y+8,Z,0xffb860,8);
      s.spot=[X,y+.1,Z];s.base=[X-7.4,Z];s.spawn={cam:[{t:'letto',x:X-.6,y:y+5,z:Z-.9,r:1},{t:'scaffale',x:X+.2,y:y+5,z:Z+1.6,r:2},{t:'lanterna',x:X+1.6,y:y+5,z:Z-.3,r:0}],cis:[{t:'barile',x:X-1.6,y:groundH(X-1.6,Z+7.4),z:Z+7.4,r:0}],ort:[{t:'fioriera',x:X+5.4,y:T1,z:Z,r:1},{t:'fioriera',x:X,y:T1,z:Z+5.4,r:0},{t:'fioriera',x:X-5.4,y:T1,z:Z,r:1}]}}
  })[id]();
  ia({x:s.base[0]+(id==='torre'?-3:id==='sequoia'?2.6:0),y:y+1.2,z:s.base[1]+(id==='faro'?2.4:0),r:2.4,l:()=>(S.sh[id].own?'Gestisci: ':'Rivendica: ')+D.n,a:()=>openShelter(id)});
  if(s.floors)for(const f of s.floors.slice(0,1))ia({x:s.spot[0],y:f+1,z:s.spot[2],r:1.6,l:()=>S.sh[id].own?'Gestisci: '+D.n:'Rivendica: '+D.n,a:()=>openShelter(id)});
  // tabellone di legno
  const bx=s.ias[s.ias.length-(s.floors?2:1)],sg=new Geo();sg.beam(bx.x,y-.3,bx.z,bx.x,y+1.5,bx.z,.08,WOOD,5);sg.box(bx.x,y+1.45,bx.z,id==='faro'?.12:1.3,.7,id==='faro'?1.3:.12,WOOD2,0,0,.04);sg.box(bx.x+(id==='faro'?-.08:0),y+1.45,bx.z+(id==='faro'?0:.08),id==='faro'?.02:.9,.12,id==='faro'?.9:.02,S&&S.sh[id].own?0x5fa040:0xd8402f);add(sg);
}

/* ---------- strutture costruite ---------- */
const PORTA=(g,open,W)=>{g.at(-W/2,0,0,open?-1.5:0,g=>{for(let i=0;i<3;i++)g.box(W*(.17+i*.33),1.15,0,W*.32,2.26,.1,[0x9a6236,0xa86e3e,0x8f5a30][i]);g.box(W/2,.5,.06,W*.95,.14,.05,0x6d4526);g.box(W/2,1.8,.06,W*.95,.14,.05,0x6d4526);g.sph(W*.85,1.05,.1,.05,0xd8b04a)})};
const plankWall=(g,cuts)=>{for(let i=0;i<7;i++){const y=.2+i*.4;if(cuts){for(const[a,b,y0,y1]of cuts)if(y>y0&&y<y1){if(a>-1.5)g.cyl((-1.5+a)/2,y,0,.19,.19,a+1.5,i%2?0xa8703e:0x94602f,7,0,0,Math.PI/2);if(b<1.5)g.cyl((b+1.5)/2,y,0,.19,.19,1.5-b,i%2?0xa8703e:0x94602f,7,0,0,Math.PI/2);y1&&0}const hit=cuts.some(c=>y>c[2]&&y<c[3]);if(hit)continue}g.cyl(0,y,0,.19,.19,3.04,i%2?0xa8703e:0x94602f,7,0,0,Math.PI/2)}for(const s of[-1,1])for(let i=0;i<3;i++)g.torus(s*1.35,.4+i*.9,0,.23,.035,ROPE,0,Math.PI/2)};
const SM={
  pavimento(g,s){for(let i=0;i<5;i++)g.box(-1.2+i*.6,-.08,0,.57,.16,3,i%2?0xb9824c:0xa87444);g.box(0,-.22,-1.2,3,.14,.16,WOOD);g.box(0,-.22,1.2,3,.14,.16,WOOD);const gy=s?s.y-groundH(s.x,s.z):0;if(s&&gy>.5){const[ax,az]=[1.35,1.35];for(const a of[-1,1])for(const b of[-1,1]){const h=s.y-groundH(s.x+a*ax,s.z+b*az)+.3;g.cyl(a*ax,-h/2-.1,b*az,.12,.14,h,0x8a5a34,7)}if(gy>1.8){g.beam(-1.35,-.3,1.35,1.35,-Math.min(gy,3),1.35,.05,WOOD,4);g.beam(1.35,-.3,-1.35,-1.35,-Math.min(gy,3),-1.35,.05,WOOD,4)}}},
  muro(g){plankWall(g)},muro_finestra(g){plankWall(g,[[-.7,.7,1.1,1.9]]);g.box(0,1.12,0,1.5,.1,.5,WOOD2)},
  muro_porta(g,s){plankWall(g,[[-.7,.7,0,2.3]]);PORTA(g,s&&s.st.open,1.36)},porta_casa(g,s){PORTA(g,s&&s.st.open,1.36)},
  tetto(g){for(let i=0;i<4;i++)for(const s of[-1,1])g.box(0,.98-i*.28,s*(.2+i*.42),3.3,.08,.5,i%2?0xb5563c:0xa34a34,0,s*.58);g.cyl(0,1.12,0,.09,.09,3.3,0x7a3624,6,0,0,Math.PI/2)},
  scala(g){for(let i=0;i<9;i++)g.cyl(0,.18+i*.333,1.35-i*.333,.17,.17,1.55,i%2?0xa8703e:0x94602f,7,0,0,Math.PI/2);for(const s of[-1,1]){g.beam(s*.72,0,1.5,s*.72,2.9,-1.4,.1,WOOD,5);g.beam(s*.72,.9,1.4,s*.72,3.8,-1.4,.045,ROPE,4);for(let i=0;i<4;i++)g.beam(s*.72,.1+i*.9,1.4-i*.93,s*.72,1+i*.9,1.4-i*.93,.05,WOOD,4)}},
  pioli(g){for(const s of[-1,1])g.beam(s*.3,0,.12,s*.3,3.9,0,.05,WOOD,5);for(let i=0;i<9;i++)g.beam(-.32,.3+i*.4,.1-i*.01,.32,.3+i*.4,.1-i*.01,.035,WOOD2,5)},
  ringhiera(g){for(const x of[-1.45,-.5,.5,1.45])g.beam(x,0,0,x,1.1,0,.06,WOOD,5);for(const h of[.55,1.05])g.beam(-1.5,h,0,1.5,h,0,.05,WOOD2,5)},
  palizzata(g){for(let i=0;i<8;i++){const h=2.3+((i*7)%3)*.14;g.cyl(-1.32+i*.377,h/2,0,.17,.19,h,i%2?0x9a6236:0x8a5630,7);g.cone(-1.32+i*.377,h+.2,0,.17,.42,0xd9ab72,7)}g.box(0,1.7,.2,3,.1,.06,ROPE);g.box(0,.7,.2,3,.1,.06,ROPE)},
  spuntoni(g){g.cyl(0,.25,0,.12,.12,2.6,0x8a5a34,6,0,0,Math.PI/2);for(let i=0;i<7;i++){const x=-1.1+i*.37,s=i%2?1:-1;g.beam(x,.05,-s*.4,x,1,s*.5,.07,0xb0793f,5,.01)}},
  totem(g){g.cyl(0,1,0,.24,.3,2,0x7a4a2c,8);g.sph(0,1.5,.2,.2,0x8f5a34,1,1,.6,1);for(const s of[-1,1]){g.sph(s*.1,1.56,.31,.05,0xb48cf2);g.beam(s*.2,1.8,0,s*.6,2.4,0,.06,0x8a5a34,5,.02)}g.torus(0,2.35,0,.28,.06,0xd9c8ff,0,0,Math.PI*1.35);for(let i=0;i<3;i++)g.torus(0,.4+i*.3,0,.3,.03,i%2?0xffa628:0xb48cf2,Math.PI/2)},
  banco(g){g.box(0,.92,0,2,.12,.9,0xc28a50);for(const a of[-.88,.88])for(const b of[-.35,.35])g.box(a,.45,b,.12,.9,.12,WOOD);g.box(0,.3,0,1.8,.06,.7,WOOD);g.box(-.6,1.05,.1,.3,.16,.22,IRON);g.box(-.6,1.18,.1,.12,.12,.3,DARK);g.box(.4,1.0,-.1,.4,.04,.1,STEEL,.4);g.box(.7,1.02,.2,.2,.08,.3,0xc8402f);g.box(0,1.5,-.42,2,.9,.06,0xa87444);g.box(-.4,1.55,-.36,.06,.5,.05,WOOD2,0,0,.3);g.box(.3,1.6,-.36,.4,.12,.04,STEEL);g.torus(.75,1.6,-.36,.12,.02,ROPE)},
  letto(g){g.box(0,.25,0,1.2,.25,2.2,WOOD);g.box(0,.45,0,1.1,.2,2.1,0xf2e8d0);const q=[0xc8553c,0x3f7f8e,0xe0a83c,0x6f8a56];for(let i=0;i<4;i++)for(let k=0;k<4;k++)g.box(-.42+i*.28,.57,-.05+k*.28,.28,.08,.28,q[(i+k*3)%4]);g.box(0,.6,-.8,.8,.16,.4,0xffffff);g.box(0,.6,-1.08,1.2,.9,.1,WOOD)},
  baule(g){CTYPE.forziere.g(g)},scaffale(g){for(const x of[-.85,.85])for(const z of[-.2,.2])g.box(x,1,z,.08,2,.08,WOOD);for(let i=0;i<4;i++)g.box(0,.2+i*.58,0,1.8,.06,.5,WOOD2);const c=[0xc8402f,0xf0a030,0x3f7fae,0x7fb648];for(let i=0;i<9;i++)g.cyl(-.7+(i%5)*.33,.36+Math.floor(i/5)*.58,.03,.1,.1,.25,c[i%4],8);g.box(.3,1.52,0,.5,.24,.3,0xb5834c)},
  falo(g){for(let i=0;i<8;i++)g.sph(Math.cos(i*.785)*.48,.1,Math.sin(i*.785)*.48,.17,0x8f8c82,1,.8,1,0);for(let i=0;i<4;i++)g.beam(Math.cos(i*1.57)*.35,.05,Math.sin(i*1.57)*.35,-Math.cos(i*1.57)*.05,.42,-Math.sin(i*1.57)*.05,.07,0x7a4a2c,5)},
  stufa(g){g.sph(0,.45,0,.72,0xb5564a,1,1,1,1);g.cyl(0,.1,0,.72,.78,.25,0x9a453b,12);g.cyl(0,1.3,0,.17,.24,.9,0xb5564a,9);g.cyl(0,2.1,0,.13,.13,1.1,0x7f8487,8);g.cyl(0,.5,.58,.27,.27,.2,0x2c1410,12,Math.PI/2);g.torus(0,.5,.68,.28,.05,0x7a342c);for(let i=0;i<9;i++){const a=i*.7;g.sph(Math.cos(a)*.66,.5+Math.sin(i*2)*.22,Math.sin(a)*.62,.07,0xe8c8a8)}g.box(0,.98,0,.5,.05,.5,DARK);g.cyl(.05,1.08,.0,.16,.14,.16,STEEL,9)},
  lanterna(g){g.beam(0,0,0,0,1.6,0,.035,WOOD,5);g.beam(0,1.55,0,.22,1.55,0,.025,WOOD,4);g.cyl(0,.03,0,.14,.18,.06,WOOD,7);g.cone(.22,1.5,0,.13,.1,0x9a3a30,6);g.cyl(.22,1.2,0,.13,.13,.05,0x9a3a30,6)},
  barile(g,s){g.cyl(0,.6,0,.45,.45,1.2,0x3f86b8,12);for(const y of[.12,.45,.8,1.12])g.torus(0,y,0,.455,.04,0x2f6a96,Math.PI/2);if(s&&s.st.w>0)g.cyl(0,1.19,0,.42,.42,.04,0x8fd8f4,12);g.torus(0,1.24,0,.46,.03,0xe8d060,Math.PI/2)},
  fioriera(g){for(const z of[-.46,.46])g.box(0,.27,z,2,.5,.08,WOOD2);for(const x of[-.96,.96])g.box(x,.27,0,.08,.5,1,WOOD);g.box(0,.42,0,1.86,.1,.88,0x5a3a22)},
  pollaio(g){for(const a of[-.9,.9])for(const b of[-.6,.6])g.box(a,.3,b,.12,.6,.12,WOOD);g.box(0,1.05,0,2,.95,1.4,0xc8553c);g.gable(0,1.5,0,2.4,.7,1.8,0x7d5a44);g.box(-.4,.95,.71,.5,.6,.04,0x2c1a10);g.box(.5,1.1,.71,.5,.4,.04,0xf4ead0);g.box(-.4,.4,1.05,.4,.05,.95,WOOD2,0,.6);
    for(const[x,z,r]of[[.7,1.1,.4],[-.9,1.2,2],[1.3,.3,1]])g.at(x,0,z,r,g=>{g.sph(0,.24,0,.17,0xfbf3e2,.9,.9,1.2,1);g.sph(0,.45,.14,.09,0xfbf3e2);g.cone(0,.44,.25,.03,.08,0xf0a030,4,Math.PI/2);g.box(0,.55,.14,.02,.07,.09,0xd8352f);g.cone(0,.36,-.2,.09,.2,0xe8dcc0,5,-.7);for(const s of[-1,1])g.beam(s*.06,.1,0,s*.06,0,.03,.015,0xf0a030,3)})},
};
const SCOL={ // riquadri locali [x0,y0,z0,x1,y1,z1]
  pavimento:[[-1.5,-.16,-1.5,1.5,0,1.5]],muro:[[-1.5,0,-.18,1.5,2.8,.18]],muro_finestra:[[-1.5,0,-.18,1.5,1.1,.18],[-1.5,1.9,-.18,1.5,2.8,.18],[-1.5,1.1,-.18,-.7,1.9,.18],[.7,1.1,-.18,1.5,1.9,.18]],
  muro_porta:[[-1.5,0,-.18,-.68,2.8,.18],[.68,0,-.18,1.5,2.8,.18],[-.68,2.35,-.18,.68,2.8,.18]],tetto:[[-1.6,.2,-1.5,1.6,1,1.5]],ringhiera:[[-1.5,0,-.08,1.5,1.1,.08]],palizzata:[[-1.5,0,-.2,1.5,2.7,.2]],totem:[[-.3,0,-.3,.3,2.3,.3]],banco:[[-1,0,-.45,1,1,.45]],letto:[[-.6,0,-1.1,.6,.6,1.1]],baule:[[-.55,0,-.35,.55,.85,.35]],scaffale:[[-.9,0,-.25,.9,2,.25]],stufa:[[-.65,0,-.65,.65,1.3,.65]],barile:[[-.45,0,-.45,.45,1.25,.45]],fioriera:[[-1,0,-.5,1,.5,.5]],pollaio:[[-1,0,-.7,1,1.9,.7]],lanterna:[[-.1,0,-.1,.1,1.6,.1]],
};
function rotBox(s,b){const[a,c]=rotq(b[0],b[2],s.r%4),[d,e]=rotq(b[3],b[5],s.r%4);return[s.x+Math.min(a,d),s.y+b[1],s.z+Math.min(c,e),s.x+Math.max(a,d),s.y+b[4],s.z+Math.max(c,e)]}
function structMesh(s){if(s.mesh){scene.remove(s.mesh);s.mesh.geometry.dispose()}const g=new Geo();_jr=rng(s.id*13+5);SM[s.t](g,s);const m=mesh(g);m.position.set(s.x,s.y,s.z);m.rotation.y=ryOf(s.r);scene.add(m);s.mesh=m}
function addStruct(o){ // o {t,x,y,z,r,st,hp,id}
  const d=STRUCTS[o.t],s={st:{},hp:d.hp,...o};s.id=o.id||S.nid++;s.st=s.st||{};S.structs.push(s);structMesh(s);s.cols=[];s.ias=[];
  if(o.t==='fioriera'&&!s.st.p){s.st.p=[null,null,null,null];if(o.seed)s.st.p=s.st.p.map(()=>({c:o.seed,g:.55,w:70}))}if(o.t==='barile'&&s.st.w===undefined)s.st.w=6;
  const col=c=>{C.add(c);s.cols.push(c);return c};
  for(const b of SCOL[o.t]||NONE){const q=rotBox(s,b);col({k:'box',x0:q[0],y0:q[1],z0:q[2],x1:q[3],y1:q[4],z1:q[5],s,thin:!['pavimento','muro','palizzata','tetto'].includes(o.t),nostand:o.t==='tetto'?1:0})}
  if(o.t==='scala'){const q=rotBox(s,[-.8,0,-1.5,.8,3,1.5]),r=s.r%4;col({k:'ramp',x0:q[0],x1:q[3],z0:q[2],z1:q[5],y0:s.y,y1:s.y+3,ax:r%2?'x':'z',rev:r===0||r===1})}
  if(o.t==='muro_porta'||o.t==='porta_casa'){const q=rotBox(s,[-.68,0,-.1,.68,2.35,.1]);s.dcol=col({k:'box',x0:q[0],y0:q[1],z0:q[2],x1:q[3],y1:q[4],z1:q[5],s,nostand:1,off:!!s.st.open})}
  const ia=(l,a,r=2,x=s.x,y=s.y+.9,z=s.z)=>{const i={x,y,z,r,l,a,s};IA.push(i);s.ias.push(i)};
  const t=o.t;
  if(s.dcol)ia(()=>s.st.open?'Chiudi la porta':'Apri la porta',()=>toggleDoor(s),1.9,s.x,s.y+1.1,s.z);
  if(t==='pioli'){const[ox,oz]=rotq(0,.45,s.r%4),[ex,ez]=rotq(0,-.75,s.r%4);const L={x:s.x+ox,z:s.z+oz,y0:s.y,y1:s.y+3.2,out:rotq(0,1,s.r%4),ex:s.x+ex,ez:s.z+ez};ia(()=>'Sali la scala',()=>climb(L),1.6,s.x+ox,s.y+1,s.z+oz);ia(()=>'Scendi la scala',()=>climb(L,true),1.5,s.x+ex,s.y+3.8,s.z+ez)}
  if(d.store)ia(()=>'Apri '+d.n.toLowerCase(),()=>openStore('st_'+s.id,d.n,d.store));
  if(t==='letto')ia(()=>'Dormi',()=>trySleep(s));if(t==='banco')ia(()=>'Usa il banco da lavoro',()=>openPanel('crea'));
  if(d.fire)ia(()=>'Cucina',()=>openPanel('crea'));if(t==='barile')ia(()=>`Barile: ${Math.floor(s.st.w)}/30`,()=>useBarrel(s));if(t==='pollaio')ia(()=>coopLabel(s),()=>useCoop(s));
  if(t==='fioriera')for(let i=0;i<4;i++){const[a,b]=rotq(-.7+i*.46,0,s.r%4);ia(()=>plotLabel(s,i),()=>usePlot(s,i),1.7,s.x+a,s.y+.7,s.z+b)}
  if(d.fire)s.lamp={x:s.x,y:s.y+.9,z:s.z,c:0xff9a4a,i:10,fire:1};if(t==='lanterna'){const[a,b]=rotq(.22,0,s.r%4);s.lamp={x:s.x+a,y:s.y+1.4,z:s.z+b,c:0xffc27a,i:9};s.gl=[s.x+a,s.y+1.36,s.z+b,.11,0xffe08a]}
  if(t==='totem')s.lamp={x:s.x,y:s.y+2,z:s.z,c:0xb48cf2,i:9};
  if(s.lamp)LAMPS.push(s.lamp);if(t==='fioriera')plotMesh(s);glowDirty=true;return s}
function delStruct(s){const i=S.structs.indexOf(s);if(i<0)return;S.structs.splice(i,1);scene.remove(s.mesh);s.mesh.geometry.dispose();if(s.pm)scene.remove(s.pm);s.cols.forEach(c=>C.del(c));for(const a of s.ias){const k=IA.indexOf(a);if(k>=0)IA.splice(k,1)}if(s.lamp){const k=LAMPS.indexOf(s.lamp);if(k>=0)LAMPS.splice(k,1)}glowDirty=true}
function plotMesh(s){if(s.pm){scene.remove(s.pm);s.pm.geometry.dispose()}const g=new Geo();
  s.st.p.forEach((p,i)=>{if(!p)return;const x=-.7+i*.46,c=CROPS[p.c],k=clamp(p.g,0,1),ripe=p.g>=1,G=p.w<8&&!ripe?0xa9a04a:0x5f9a3c,y=.47;
    if(k<.15){g.sph(x,y+.03,0,.07,0x7a5232,1,.5,1,0);g.beam(x,y,0,x,y+.1,0,.012,G,4);return}
    if(c.kind==='bush'){const h=.3+k*1;g.beam(x,y,0,x,y+h,0,.025,0x6f8a3c,4);for(let q=0;q<5;q++){const a=q*2.4,yy=y+h*(.3+q*.15);g.sph(x+Math.cos(a)*.14*k,yy,Math.sin(a)*.14*k,.15*k,G,1.2,.6,1,0);if(ripe)g.sph(x+Math.cos(a+1)*.18,yy-.05,Math.sin(a+1)*.18,.075,c.col)}}
    else if(c.kind==='cab'){g.sph(x,y+.12*k,0,.22*k,c.col,1,.8,1,1);for(let q=0;q<5;q++)g.sph(x+Math.cos(q*1.26)*.17*k,y+.07,Math.sin(q*1.26)*.17*k,.12*k,G,1.1,.5,1.1,0)}
    else if(c.kind==='straw'){for(let q=0;q<5;q++){const a=q*1.26;g.sph(x+Math.cos(a)*.14*k,y+.12*k+.03,Math.sin(a)*.14*k,.12*k,G,1.2,.45,1.2,0);if(k>.6)g.cone(x+Math.cos(a+.6)*.19,y+.07,Math.sin(a+.6)*.19,.05,.1,ripe?c.col:0xf4f0d8,5,Math.PI)}}
    else if(c.kind==='moon'){g.beam(x,y,0,x,y+.6*k,0,.018,0x5a9a7a,4);for(let q=0;q<3;q++)g.sph(x+Math.cos(q*2.1)*.09,y+.08,Math.sin(q*2.1)*.09,.09*k,0x5f9a7a,1.2,.4,1.2,0);if(k>.5){for(let q=0;q<5;q++)g.sph(x+Math.cos(q*1.26)*.08,y+.62*k,Math.sin(q*1.26)*.08,.07*k,c.col,1,.5,1,0);g.sph(x,y+.65*k,0,.045,0xfff3b0)}}
    else{for(let q=0;q<6;q++){const a=q*1.05;g.beam(x,y,0,x+Math.cos(a)*.16*k,y+.38*k,Math.sin(a)*.16*k,.02,G,4,.04*k)}if(ripe)g.sph(x,y+.02,0,.08,c.col)}});
  s.pm=null;if(g.empty)return;const m=mesh(g);m.position.copy(s.mesh.position);m.rotation.copy(s.mesh.rotation);scene.add(m);s.pm=m}
let glowDirty=true,glowM,nightGlowM;
function rebuildGlow(){glowDirty=false;if(glowM){scene.remove(glowM);glowM.geometry.dispose()}const g=new Geo(0);g.sph(0,-50,0,.1,0);for(const s of S.structs)if(s.gl)g.sph(...s.gl.slice(0,3),s.gl[3],s.gl[4],1,1.3,1,1);glowM=mesh(g,MAT.glow,false);scene.add(glowM)}
function makeNightGlow(){const g=new Geo(0);for(const n of NIGHTGLOW)g.sph(n[0],n[1],n[2],n[3],n[4],1,1,1,1);nightGlowM=mesh(g,MAT.glow,false);scene.add(nightGlowM)}
function makeFar(){const g=new Geo(.04),R=rng(9);for(let i=0;i<26;i++){const x=-260+i*20+R()*8,h=20+R()*55;g.box(x,h/2-6,300+R()*30,10+R()*10,h,8,0xffffff)}for(let i=0;i<10;i++)g.sph(-80+Math.sin(i)*4+i*2.5,50+i*13,315,7+i*2.6,0xbbbbbb,1,1,1,1);const m=new T.Mesh(g.build(),new T.MeshBasicMaterial({vertexColors:true,fog:false}));W3.far=m;scene.add(m)}
function buildWorld(){buildTerrainMap();makeTerrain();buildTown();buildFarm();buildMil();buildFantasy();plant();flushStatic();makeNightGlow();makeFar()}
