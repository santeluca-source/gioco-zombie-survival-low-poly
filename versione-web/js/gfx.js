// Grafica: geometrie low poly con colori per vertice, materiali cartoon, contorni a inchiostro, icone
const T = THREE;
const clamp=(v,a,b)=>v<a?a:v>b?b:v, lerp=(a,b,t)=>a+(b-a)*t, TAU=Math.PI*2, rand=(a=1,b)=>b===undefined?Math.random()*a:a+Math.random()*(b-a);
const irand=(a,b)=>Math.floor(rand(a,b+1)), pick=a=>a[Math.floor(Math.random()*a.length)], hyp=Math.hypot;
const smooth=(a,b,x)=>{x=clamp((x-a)/(b-a),0,1);return x*x*(3-2*x)};
const angDiff=(a,b)=>{let d=(a-b)%TAU;if(d>Math.PI)d-=TAU;if(d<-Math.PI)d+=TAU;return d};
function rng(seed){return ()=>{seed|=0;seed=seed+0x6D2B79F5|0;let t=Math.imul(seed^seed>>>15,1|seed);t=t+Math.imul(t^t>>>7,61|t)^t;return((t^t>>>14)>>>0)/4294967296}}

/* ---------- costruttore di geometria ---------- */
const _gc={};
function baseGeo(k,make){ if(!_gc[k]){let g=make(); if(g.index)g=g.toNonIndexed(); _gc[k]=g;} return _gc[k]; }
const _m=new T.Matrix4(),_q=new T.Quaternion(),_e=new T.Euler(),_v=new T.Vector3(),_s=new T.Vector3(),_n=new T.Vector3(),_c=new T.Color(),_nm=new T.Matrix3();
let _jr=rng(77);
class Geo{
  constructor(jit=.05){this.p=[];this.n=[];this.c=[];this.jit=jit;this.base=null}
  put(g,m,col,flat=true){
    if(this.base)m=_m2.multiplyMatrices(this.base,m);
    const P=g.attributes.position,N=g.attributes.normal,cnt=P.count,j=1+(_jr()-.5)*2*this.jit; _nm.getNormalMatrix(m);
    _c.setHex(col); const r=_c.r*j,gg=_c.g*j,b=_c.b*j;
    for(let i=0;i<cnt;i++){_v.fromBufferAttribute(P,i).applyMatrix4(m);this.p.push(_v.x,_v.y,_v.z);_n.fromBufferAttribute(N,i).applyMatrix3(_nm).normalize();this.n.push(_n.x,_n.y,_n.z);this.c.push(r,gg,b)}
    return this;
  }
  mt(x,y,z,sx,sy,sz,rx=0,ry=0,rz=0){return _m.compose(_v.set(x,y,z),_q.setFromEuler(_e.set(rx,ry,rz,'YXZ')),_s.set(sx,sy,sz))}
  box(x,y,z,w,h,d,c,ry=0,rx=0,rz=0){return this.put(baseGeo('b',()=>new T.BoxGeometry(1,1,1)),this.mt(x,y,z,w,h,d,rx,ry,rz),c)}
  // cilindro: raggio alto rt, basso rb
  cyl(x,y,z,rt,rb,h,c,seg=8,rx=0,ry=0,rz=0,open=false){const k=rb?rt/rb:0,inv=!rb;const g=baseGeo('c'+k.toFixed(3)+'_'+seg+open+inv,()=>{const q=new T.CylinderGeometry(inv?1:k,inv?0:1,1,seg,1,open);const f=q.toNonIndexed();f.computeVertexNormals();return f});const R=inv?rt:rb;return this.put(g,this.mt(x,y,z,R,h,R,rx,ry,rz),c)}
  cone(x,y,z,r,h,c,seg=8,rx=0,ry=0,rz=0){return this.cyl(x,y,z,0.0001*r,r,h,c,seg,rx,ry,rz)}
  sph(x,y,z,r,c,sx=1,sy=1,sz=1,det=1,sm=false){const g=baseGeo('s'+det+sm,()=>{if(sm)return new T.SphereGeometry(1,det*8,det*6);return new T.IcosahedronGeometry(1,det)});return this.put(g,this.mt(x,y,z,r*sx,r*sy,r*sz),c)}
  torus(x,y,z,r,t,c,rx=0,ry=0,arc=TAU,seg=16){const g=baseGeo('t'+(t/r).toFixed(3)+arc.toFixed(2)+seg,()=>new T.TorusGeometry(1,t/r,5,seg,arc));return this.put(g,this.mt(x,y,z,r,r,r,rx,ry,0),c)}
  beam(x1,y1,z1,x2,y2,z2,r,c,seg=6,r2){const dx=x2-x1,dy=y2-y1,dz=z2-z1,L=hyp(dx,dy,dz);const m=new T.Matrix4().compose(new T.Vector3((x1+x2)/2,(y1+y2)/2,(z1+z2)/2),new T.Quaternion().setFromUnitVectors(new T.Vector3(0,1,0),new T.Vector3(dx/L,dy/L,dz/L)),new T.Vector3(r,L,r));const k=(r2===undefined?1:r2/r);const g=baseGeo('c'+k.toFixed(3)+'_'+seg+'falsefalse',()=>{const f=new T.CylinderGeometry(k,1,1,seg,1).toNonIndexed();f.computeVertexNormals();return f});return this.put(g,m,c)}
  tri(a,b,c,col){_c.setHex(col);const u=new T.Vector3(b[0]-a[0],b[1]-a[1],b[2]-a[2]),w=new T.Vector3(c[0]-a[0],c[1]-a[1],c[2]-a[2]);const n=u.cross(w).normalize();for(const q of[a,b,c]){this.p.push(...q);this.n.push(n.x,n.y,n.z);this.c.push(_c.r,_c.g,_c.b)}return this}
  quad(a,b,c,d,col){this.tri(a,b,c,col);return this.tri(a,c,d,col)}
  // tetto a due falde, colmo lungo x
  gable(x,y,z,w,h,d,c,ry=0){const W=w/2,D=d/2;const R=(px,py,pz)=>{const cs=Math.cos(ry),sn=Math.sin(ry);return[x+px*cs+pz*sn,y+py,z-px*sn+pz*cs]};
    const a=R(-W,0,D),b=R(W,0,D),e=R(W,h,0),f=R(-W,h,0),g=R(-W,0,-D),i=R(W,0,-D);this.quad(a,b,e,f,c);this.quad(i,g,f,e,c);this.tri(b,i,e,c);this.tri(g,a,f,c);return this.quad(g,i,b,a,c)}
  // settore di corona circolare spesso: ang da a0 ad a1
  sector(cx,y,cz,r0,r1,a0,a1,h,c,seg=1){for(let i=0;i<seg;i++){const p=lerp(a0,a1,i/seg),q=lerp(a0,a1,(i+1)/seg);const P=(r,a,yy)=>[cx+Math.cos(a)*r,yy,cz+Math.sin(a)*r];const t=y,b=y-h;
    this.quad(P(r0,q,t),P(r1,q,t),P(r1,p,t),P(r0,p,t),c);this.quad(P(r0,p,b),P(r1,p,b),P(r1,q,b),P(r0,q,b),c);this.quad(P(r1,p,b),P(r1,p,t),P(r1,q,t),P(r1,q,b),c);
    if(r0>.05)this.quad(P(r0,q,b),P(r0,q,t),P(r0,p,t),P(r0,p,b),c);
    if(i==0)this.quad(P(r0,p,b),P(r0,p,t),P(r1,p,t),P(r1,p,b),c);if(i==seg-1)this.quad(P(r1,q,b),P(r1,q,t),P(r0,q,t),P(r0,q,b),c)}return this}
  append(g){for(const k of'pnc')for(const v of g[k])this[k].push(v);return this}
  at(x,y,z,ry,fn){const old=this.base,m=new T.Matrix4().compose(new T.Vector3(x,y,z),new T.Quaternion().setFromAxisAngle(new T.Vector3(0,1,0),ry||0),new T.Vector3(1,1,1));this.base=old?old.clone().multiply(m):m;fn(this);this.base=old;return this}
  build(){const g=new T.BufferGeometry();g.setAttribute('position',new T.Float32BufferAttribute(this.p,3));g.setAttribute('normal',new T.Float32BufferAttribute(this.n,3));g.setAttribute('color',new T.Float32BufferAttribute(this.c,3));g.computeBoundingSphere();return g}
  get empty(){return !this.p.length}
}
const _m2=new T.Matrix4();

/* ---------- materiali ---------- */
const GRAD=(()=>{const d=new Uint8Array([105,105,175,235,255]);const t=new T.DataTexture(d,5,1,T.RedFormat);t.minFilter=t.magFilter=T.NearestFilter;t.needsUpdate=true;return t})();
const U={time:{value:0},wind:{value:1}};
function toon(o={}){
  const {brush=.13,sway=0,...mo}=o;
  const m=new T.MeshToonMaterial({gradientMap:GRAD,vertexColors:true,...mo});
  m.onBeforeCompile=s=>{
    s.uniforms.uTime=U.time;s.uniforms.uWind=U.wind;
    s.vertexShader='varying vec3 vWp;uniform float uTime,uWind;\n'+s.vertexShader.replace('#include <project_vertex>',`
      #ifdef USE_INSTANCING
      vec4 wq=modelMatrix*instanceMatrix*vec4(transformed,1.);
      #else
      vec4 wq=modelMatrix*vec4(transformed,1.);
      #endif
      ${sway?`float sw=max(0.,position.y)*${sway.toFixed(3)}*uWind;wq.x+=sin(uTime*1.7+wq.x*.35+wq.z*.2)*sw;wq.z+=cos(uTime*1.3+wq.z*.3)*sw*.6;`:''}
      vWp=wq.xyz;
      vec4 mvPosition=viewMatrix*wq;gl_Position=projectionMatrix*mvPosition;`);
    s.fragmentShader=`varying vec3 vWp;
      float h3(vec3 p){return fract(sin(dot(p,vec3(12.99,78.23,37.72)))*43758.5);}
      float n3(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(mix(h3(i),h3(i+vec3(1,0,0)),f.x),mix(h3(i+vec3(0,1,0)),h3(i+vec3(1,1,0)),f.x),f.y),mix(mix(h3(i+vec3(0,0,1)),h3(i+vec3(1,0,1)),f.x),mix(h3(i+vec3(0,1,1)),h3(i+vec3(1,1,1)),f.x),f.y),f.z);}
      `+s.fragmentShader.replace('#include <color_fragment>',`#include <color_fragment>
      float br=n3(vWp*vec3(2.2,.55,2.2))*.65+n3(vWp*vec3(.35,.3,.35))*.35; diffuseColor.rgb*=1.+(br-.5)*${(brush*2).toFixed(3)};`);
  };
  m.customProgramCacheKey=()=>'toon'+brush+'_'+sway;
  return m;
}
const MAT={}, GHOST=new T.MeshBasicMaterial({colorWrite:false,depthWrite:false});
function initMats(){
  MAT.world=toon();MAT.char=toon({brush:.04});MAT.leaf=toon({sway:.012});MAT.grass=toon({sway:.16,side:T.DoubleSide,brush:.1});
  MAT.inner=toon({side:T.BackSide});MAT.dbl=toon({side:T.DoubleSide});
  MAT.glow=new T.MeshBasicMaterial({vertexColors:true});MAT.ghostOk=new T.MeshBasicMaterial({color:0x6dff8a,transparent:true,opacity:.45,depthWrite:false});MAT.ghostNo=new T.MeshBasicMaterial({color:0xff4a3a,transparent:true,opacity:.45,depthWrite:false});
}
function mesh(geo,mat=MAT.world,cast=true){const m=new T.Mesh(geo.build?geo.build():geo,mat);m.castShadow=cast;m.receiveShadow=true;return m}

/* ---------- renderer, luci, postprocesso ---------- */
let renderer,scene,camera,sun,hemi,sky,rt,postScene,postCam,postMat,flash,PL=[];
const QUAL={bassa:{pr:.8,sh:1024,sam:0,grass:.35},media:{pr:1,sh:2048,sam:2,grass:.7},alta:{pr:1.6,sh:3072,sam:4,grass:1}};
let Q='media',dynRes=1;
function initGfx(canvas){
  renderer=new T.WebGLRenderer({canvas,antialias:false,powerPreference:'high-performance'});
  renderer.shadowMap.enabled=true;renderer.shadowMap.type=T.PCFShadowMap;
  scene=new T.Scene();scene.fog=new T.Fog(0xcdbb94,40,190);
  camera=new T.PerspectiveCamera(62,1,.12,520);
  initMats();
  hemi=new T.HemisphereLight(0xfff0d0,0x5a6a44,1.4);scene.add(hemi);
  sun=new T.DirectionalLight(0xffe6b8,2.6);sun.castShadow=true;const c=sun.shadow.camera;c.left=c.bottom=-46;c.right=c.top=46;c.near=1;c.far=230;sun.shadow.bias=-.0006;sun.shadow.normalBias=.13;scene.add(sun,sun.target);
  for(let i=0;i<4;i++){const p=new T.PointLight(0xffa94d,0,15,1.6);scene.add(p);PL.push(p)}
  flash=new T.SpotLight(0xfff2cc,0,34,.5,.55,1.1);scene.add(flash,flash.target);
  sky=new T.Mesh(new T.SphereGeometry(480,24,12),new T.ShaderMaterial({side:T.BackSide,depthWrite:false,fog:false,uniforms:{top:{value:new T.Color()},bot:{value:new T.Color()},sunD:{value:new T.Vector3()},sunC:{value:new T.Color()},night:{value:0},cloud:{value:.4},time:U.time,moonC:{value:new T.Color(0xf6f0d8)}},
    vertexShader:'varying vec3 d;void main(){d=normalize(position);gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',
    fragmentShader:`varying vec3 d;uniform vec3 top,bot,sunD,sunC,moonC;uniform float night,cloud,time;
    float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5);}float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
    void main(){vec3 v=normalize(d);float y=max(0.,v.y);vec3 c=mix(bot,top,smoothstep(0.,.55,y));
      float a=max(0.,dot(v,sunD));c+=sunC*(smoothstep(.9975,.9982,a)*1.1+pow(a,24.)*.22)*(1.-night);
      float m=dot(v,-sunD*vec3(1.,-1.,1.));m=dot(v,normalize(vec3(-sunD.x,.55,-sunD.z)));c=mix(c,moonC,smoothstep(.9978,.9984,m)*night);c+=moonC*pow(max(0.,m),60.)*.12*night;
      if(night>.05){vec2 q=vec2(atan(v.z,v.x)*60.,v.y*70.);float s=step(.985,h(floor(q)));vec2 f=fract(q)-.5;c+=s*night*smoothstep(.22,.0,length(f))*step(.08,v.y);}
      vec2 cp=v.xz/(v.y+.18)*1.6+time*.006;float k=n(cp)*.6+n(cp*2.3)*.3+n(cp*5.)*.1;k=smoothstep(.62-cloud*.35,.66-cloud*.33,k)*smoothstep(.02,.16,v.y);c=mix(c,mix(bot*1.16,top*.6+bot*.5,cloud*.5),k*.62);
      gl_FragColor=vec4(c,1.);}`}));sky.frustumCulled=false;sky.renderOrder=-10;scene.add(sky);
  postScene=new T.Scene();postCam=new T.OrthographicCamera(-1,1,1,-1,0,1);
  postMat=new T.ShaderMaterial({depthTest:false,depthWrite:false,uniforms:{tC:{value:null},tD:{value:null},px:{value:new T.Vector2()},near:{value:.12},far:{value:520},hurt:{value:0},panic:{value:0},sick:{value:0},time:U.time,sat:{value:1},fogD:{value:120},scope:{value:0},asp:{value:1},ink:{value:1}},
    vertexShader:'varying vec2 u;void main(){u=uv;gl_Position=vec4(position.xy,0.,1.);}',
    fragmentShader:`varying vec2 u;uniform sampler2D tC,tD;uniform vec2 px;uniform float near,far,hurt,panic,sick,time,sat,fogD,scope,asp,ink;
    float iz(vec2 p){float d=texture2D(tD,p).x;return (1./near)+d*(1./far-1./near);}
    void main(){vec2 p=u;p+=vec2(sin(u.y*9.+time*2.),cos(u.x*8.+time*1.7))*.006*sick;
      vec3 c=texture2D(tC,p).rgb;float z=iz(p);vec2 o=px*1.15;
      float l=iz(p-vec2(o.x,0.)),r=iz(p+vec2(o.x,0.)),t=iz(p+vec2(0.,o.y)),b=iz(p-vec2(0.,o.y));
      float dist=1./z;float e=(abs(l+r-2.*z)+abs(t+b-2.*z))/z;
      float w=px.y*2.2;float k=smoothstep(.9*w+.0012*dist*.05,2.6*w+.02+dist*.0004,e);
      k*=1.-smoothstep(fogD*.45,fogD*1.05,dist);k*=ink;
      c=mix(c,c*vec3(.13,.09,.08),k*.86);
      float g=dot(c,vec3(.3,.59,.11));c=mix(vec3(g),c,sat);
      c=c/(c*.22+.86);
      c=pow(max(c,0.),vec3(1./2.2));
      vec2 q=(u-.5);float vg=dot(q,q);c*=1.-vg*(.42+panic*.9);
      c=mix(c,vec3(.62,.05,.03),hurt*smoothstep(.08,.5,vg));
      if(scope>.5){vec2 s=q*vec2(asp,1.);float d=length(s);float m=smoothstep(.405,.41,d);c=mix(c,vec3(.02,.018,.015),m);float cr=(step(abs(s.x),.0011)+step(abs(s.y),.0011))*step(d,.4)*step(.012,d);c=mix(c,vec3(.03),clamp(cr,0.,1.));c=mix(c,vec3(.9,.1,.05),step(d,.0028));}
      gl_FragColor=vec4(c,1.);}`});
  postScene.add(new T.Mesh(new T.PlaneGeometry(2,2),postMat));
  resize();addEventListener('resize',resize);
}
function resize(){
  const w=innerWidth||800,h=innerHeight||600,q=QUAL[Q],pr=Math.min(devicePixelRatio||1,q.pr)*dynRes;
  renderer.setPixelRatio(pr);renderer.setSize(w,h,false);camera.aspect=w/h;camera.updateProjectionMatrix();
  const W=Math.max(2,Math.floor(w*pr)),H=Math.max(2,Math.floor(h*pr));
  if(rt){rt.depthTexture.dispose();rt.dispose()}
  const dt=new T.DepthTexture(W,H,T.UnsignedIntType);
  rt=new T.WebGLRenderTarget(W,H,{type:T.HalfFloatType,samples:q.sam,depthTexture:dt,minFilter:T.LinearFilter,magFilter:T.LinearFilter});
  const u=postMat.uniforms;u.tC.value=rt.texture;u.tD.value=dt;u.px.value.set(1/W,1/H).multiplyScalar(Math.max(1,H/900));u.asp.value=w/h;
  if(sun.shadow.mapSize.x!==q.sh){sun.shadow.mapSize.set(q.sh,q.sh);if(sun.shadow.map){sun.shadow.map.dispose();sun.shadow.map=null}}
}
function renderFrame(){sky.position.copy(camera.position);renderer.setRenderTarget(rt);renderer.render(scene,camera);renderer.setRenderTarget(null);renderer.render(postScene,postCam)}

/* ---------- modelli degli oggetti ---------- */
const WOOD=0x9a6236,WOOD2=0xc28a50,IRON=0x6d767a,DARK=0x33363a,STEEL=0xb8c0c2,ROPE=0xd9b777;
function gunGeo(id,mods={},g=new Geo(.02)){
  const D=0x3c4145,D2=0x565d62,W=0x8a5530; const has=k=>Object.values(mods||{}).includes(k);
  const P={pistola:{rec:[.045,.075,.26,.06],bar:.06,top:.1,tip:.2,ry:.055,magz:0,stz:0},pompa:{rec:[.06,.1,.3,.05],bar:.5,top:.105,tip:.72,ry:.05,stz:-.12},carabina:{rec:[.06,.11,.36,.08],bar:.3,top:.115,tip:.66,ry:.05,magz:.14,stz:-.12},caccia:{rec:[.055,.08,.34,.08],bar:.55,top:.1,tip:.86,ry:.05,magz:.12,stz:-.1},balestra:{rec:[.06,.06,.62,.2],bar:0,top:.08,tip:.5,ry:.04,stz:-.12}}[id];
  const [w,h,d,z]=P.rec;
  g.box(0,P.ry,z,w,h,d,id==='balestra'?W:D);
  g.box(0,-.045,-.03,w*.75,.13,.055,id==='pistola'?DARK:(id==='carabina'?DARK:W),0,-.25);
  g.box(0,-.012,.055,.012,.012,.09,D2);
  if(P.bar){const bl=P.tip-(z+d/2);g.cyl(0,P.ry+.015,z+d/2+bl/2,.016,.016,bl,D2,8,Math.PI/2)}
  if(id==='pistola'){g.box(0,.082,.075,.047,.03,.27,D2);g.box(0,.1,.19,.01,.015,.015,DARK)}
  if(id==='pompa'){g.cyl(0,.03,.42,.018,.018,.42,DARK,8,Math.PI/2);g.box(0,.03,.4,.055,.05,.18,W)}
  if(id==='carabina'){g.box(0,.055,.38,.06,.075,.26,D2);g.box(0,.115,.1,.03,.02,.3,DARK);g.box(0,.105,.56,.014,.09,.02,DARK)}
  if(id==='caccia'){g.box(0,.025,.36,.05,.05,.4,W);g.cyl(.045,.07,.0,.01,.01,.07,STEEL,6,0,0,Math.PI/2);g.sph(.085,.06,0,.015,STEEL)}
  if(id==='balestra'){for(const s of[-1,1]){g.beam(0,.06,.46,s*.24,.06,.4,.018,WOOD2,5,.014);g.beam(s*.24,.06,.4,s*.34,.06,.28,.014,WOOD2,5,.008);g.beam(s*.34,.06,.28,0,.075,.12,.004,0xf1e6cf,4)}g.cyl(0,.085,.3,.008,.008,.42,0xd8c08a,5,Math.PI/2);g.cone(0,.085,.53,.016,.05,STEEL,5,Math.PI/2);g.sph(0,.06,.44,.03,0xffa628)}
  // calcio
  if(id!=='pistola'){const s=P.stz;if(has('calcio_tattico')){g.box(0,.03,s-.1,.05,.05,.16,DARK);g.box(0,0,s-.2,.055,.15,.07,D2);g.box(0,.06,s-.13,.05,.03,.12,D2)}
    else if(has('calcio_leggero')){g.beam(0,.06,s,0,.05,s-.22,.011,D2);g.beam(0,.02,s,0,-.05,s-.22,.011,D2);g.box(0,0,s-.225,.035,.14,.02,DARK)}
    else{g.box(0,.02,s-.09,.05,.07,.2,W,0,.12);g.box(0,-.005,s-.19,.052,.12,.06,W)}}
  // caricatore
  if(P.magz!==undefined){const mz=P.magz;if(has('car_tamburo')){g.cyl(0,-.06-(id==='pistola'?.08:0),mz||-.03,.075,.075,.06,DARK,10,0,0,Math.PI/2)}else{const L=(has('car_esteso')?.2:.12)*(id==='caccia'?.5:1);if(id==='pistola'){if(has('car_esteso'))g.box(0,-.14,-.055,.03,.09,.045,D2,0,-.25)}else g.box(0,-L/2,mz+.01,.035,L,.065,D2,0,.18)}}
  if(has('mirino_rosso')){g.box(0,P.top+.012,.04,.04,.02,.07,DARK);g.torus(0,P.top+.045,.05,.026,.006,DARK);g.sph(0,P.top+.045,.05,.006,0xff3020)}
  if(has('acog')){g.cyl(0,P.top+.045,.05,.03,.024,.15,DARK,8,Math.PI/2);g.box(0,P.top+.012,.05,.025,.03,.08,D2);g.cyl(0,P.top+.045,.126,.024,.024,.004,0x79c6e8,8,Math.PI/2)}
  if(has('cannocchiale')){g.cyl(0,P.top+.05,.06,.02,.02,.32,DARK,8,Math.PI/2);g.cyl(0,P.top+.05,.23,.034,.024,.08,DARK,8,Math.PI/2);g.cyl(0,P.top+.05,-.1,.022,.028,.06,DARK,8,Math.PI/2);g.box(0,P.top+.015,0,.02,.04,.02,D2);g.box(0,P.top+.015,.13,.02,.04,.02,D2);g.cyl(0,P.top+.05,.272,.028,.028,.004,0x79c6e8,8,Math.PI/2)}
  if(has('silenziatore'))g.cyl(0,P.ry+.015,P.tip+.08,.028,.028,.2,DARK,10,Math.PI/2);
  if(has('compensatore')){g.cyl(0,P.ry+.015,P.tip+.025,.026,.026,.07,D2,6,Math.PI/2);g.box(0,P.ry+.04,P.tip+.025,.012,.012,.04,0xd8b04a)}
  const uz=id==='pistola'?.15:.44,uy=id==='pistola'?.0:-.005;
  if(has('impugnatura'))g.box(0,uy-.06,uz,.032,.12,.04,DARK,0,.12);
  if(has('laser')){g.box(.0,uy-.01,uz,.028,.03,.07,DARK);g.sph(0,uy-.01,uz+.038,.009,0xff3020)}
  if(has('torcia_arma')){g.cyl(0,uy-.015,uz,.02,.016,.1,DARK,8,Math.PI/2);g.cyl(0,uy-.015,uz+.052,.017,.017,.004,0xfff2b0,8,Math.PI/2)}
  const rn=Object.values(mods||{}).find(k=>k&&k.startsWith('runa'));if(rn){const c=ITEMS[rn].m[1];for(const s of[-1,1])g.sph(s*(w/2+.003),P.ry,.02,.02,c,.3,1,1,0)}
  g.tip=P.tip+(has('silenziatore')?.18:0);return g;
}
function meleeGeo(id,mods={},g=new Geo(.02)){ // impugnatura all'origine, testa verso +z
  const has=k=>Object.values(mods||{}).includes(k),R=Math.PI/2;let tip=.7;
  if(id==='ascia'){g.cyl(0,0,.25,.018,.022,.8,WOOD2,6,R);g.box(0,-.09,.58,.03,.2,.12,0xc43c2c);g.box(0,-.2,.58,.014,.06,.16,STEEL);tip=.62}
  if(id==='mazza'){g.cyl(0,0,.35,.042,.02,.85,WOOD2,8,R);g.cyl(0,0,-.09,.028,.028,.03,WOOD,8,R);tip=.7}
  if(id==='machete'){g.box(0,0,0,.03,.035,.14,DARK);g.box(0,-.01,.32,.008,.06,.5,STEEL);g.box(0,-.028,.5,.008,.06,.16,STEEL);tip=.5}
  if(id==='lancia'){g.cyl(0,0,.35,.018,.02,1.7,WOOD2,6,R);g.cone(0,0,1.3,.04,.22,0x8d9088,5,R);g.torus(0,0,1.18,.026,.01,ROPE);tip=1.3}
  if(id==='coltello'){g.box(0,0,0,.025,.03,.11,WOOD);g.box(0,0,.15,.007,.035,.2,STEEL);tip=.2}
  if(id==='martello'){g.cyl(0,0,.13,.015,.018,.4,WOOD2,6,R);g.box(0,0,.33,.04,.17,.045,IRON);tip=.33}
  if(has('chiodi_testa'))for(let i=0;i<14;i++){const a=i*2.4,z=.5+(i%5)*.055;g.beam(0,0,z,Math.cos(a)*.085,Math.sin(a)*.085,z,.005,STEEL,4)}
  if(has('filo_spinato'))for(let i=0;i<5;i++)g.torus(0,0,(id==='lancia'?.9:.48)+i*.055,.046,.006,IRON,.25*(i%2?1:-1));
  if(has('affilatura'))g.box(0,-.232*(id==='ascia'?1:.2),id==='ascia'?.58:tip*.75,.009,.012,id==='ascia'?.18:tip*.5,0xffffff);
  if(has('manico_corda'))for(let i=0;i<4;i++)g.torus(0,0,-.05+i*.035,.024,.009,ROPE);
  const rn=Object.values(mods||{}).find(k=>k&&k.startsWith('runa'));if(rn)g.sph(0,0,tip*.55,.035,ITEMS[rn].m[1],1,1,1,0);
  g.tip=tip;return g;
}
// restituisce geometria circa unitaria centrata, per icone e oggetti a terra
function itemGeo(id,st){
  const it=ITEMS[id],[k,c]=it.m,g=new Geo(.03),R=Math.PI/2;
  if(it.gun)return gunGeo(id,st&&st.mods,g); if(['axe','bat','machete','spear','knife','hammer'].includes(k))return meleeGeo(id,st&&st.mods,g);
  const M={
    can(){g.cyl(0,0,0,.13,.13,.3,c,12);g.cyl(0,.155,0,.135,.135,.02,STEEL,12);g.cyl(0,-.155,0,.135,.135,.02,STEEL,12);g.box(0,.0,.125,.13,.1,.02,0xf6ecd2)},
    box(){g.box(0,0,0,.32,.2,.12,c);g.box(0,.0,.062,.22,.08,.01,0xf2e3c0)},
    meat(){g.sph(0,0,0,.16,c,1.2,.7,.9,1);g.cyl(.24,0,0,.025,.025,.18,0xf3ead8,6,0,0,R);g.sph(.33,0,0,.04,0xf3ead8)},
    egg(){g.sph(0,0,0,.14,c,.85,1.15,.85,1)},
    bowl(){g.cyl(0,-.03,0,.22,.12,.14,0x7a5236,10);g.cyl(0,.05,0,.19,.19,.03,c,10);g.sph(.05,.07,.03,.05,0xfff0d0);g.sph(-.06,.07,-.02,.045,0x7fb648)},
    fruit(){g.sph(0,0,0,.16,c,1.05,.95,1,1);g.cone(0,.17,0,.05,.06,0x4f8a34,5);for(let i=0;i<5;i++)g.box(Math.cos(i*1.26)*.05,.145,Math.sin(i*1.26)*.05,.08,.015,.03,0x4f8a34,-i*1.26)},
    carrot(){g.cone(0,-.05,0,.08,.38,c,7,Math.PI);for(let i=-1;i<2;i++)g.beam(0,.14,0,i*.08,.3,.02*i,.018,0x4f8a34,4)},
    berry(){for(const[x,y,s]of[[-.1,-.02,1],[.1,0,1.1],[0,.12,.9]]){g.cone(x,y-.02,.0,.09*s,.18*s,c,7,Math.PI);g.cyl(x,y+.08*s,0,.05,.07,.03,0x4f8a34,6)}},
    shroom(){for(const[x,s]of[[-.08,1],[.1,.75]]){g.cyl(x,-.06,0,.03*s,.04*s,.2*s,0xe8e4d0,6);g.sph(x,.06*s,0,.12*s,c,1,.6,1,1)}},
    bottle(){g.cyl(0,-.05,0,.1,.1,.3,c,10);g.cyl(0,.15,0,.04,.1,.1,c,10);g.cyl(0,.23,0,.045,.045,.06,0xf2f2ea,8);g.box(0,-.04,.095,.1,.1,.02,0xf6ecd2)},
    roll(){g.cyl(0,0,0,.16,.16,.14,c,14,R);g.cyl(0,0,.0,.06,.06,.15,0x8a6a4a,8,R);if(id==='benda'){g.box(0,.1,.075,.09,.03,.01,0xd8352f);g.box(0,.1,.075,.03,.09,.01,0xd8352f)}},
    splint(){g.box(-.06,0,0,.05,.6,.03,c);g.box(.06,0,0,.05,.6,.03,c);g.box(0,.14,0,.2,.05,.05,0xf3ead8);g.box(0,-.14,0,.2,.05,.05,0xf3ead8)},
    pills(){g.cyl(0,-.02,0,.1,.1,.24,c,10);g.cyl(0,.13,0,.11,.11,.06,0xf6f2e6,10);g.box(0,-.02,.095,.1,.1,.015,0xf6ecd2)},
    kit(){g.box(0,0,0,.42,.3,.16,c);g.box(0,0,.085,.18,.06,.01,0xffffff);g.box(0,0,.085,.06,.18,.01,0xffffff);g.torus(0,.16,0,.07,.015,DARK,0,0,Math.PI)},
    log(){g.cyl(0,0,0,.12,.13,.95,c,9);g.cyl(0,.48,0,.1,.1,.02,0xe2b77c,9);g.cyl(0,.49,0,.05,.05,.02,0xc99456,9)},
    plank(){g.box(0,0,0,.2,.8,.04,c,0,0,.12);g.box(.04,.02,.04,.2,.8,.04,WOOD2,0,0,-.1)},
    nails(){for(let i=0;i<5;i++){const a=(i-2)*.35;g.cyl(Math.sin(a)*.1,0,i*.02,.012,.006,.3,c,5,0,0,a);g.cyl(Math.sin(a)*.1-Math.sin(a)*.15,Math.cos(a)*.15,i*.02,.03,.03,.015,c,6,0,0,a)}},
    scrap(){g.box(0,0,0,.26,.04,.2,c,.4,.5);g.box(.05,.07,.03,.16,.03,.16,0xa8603a,1,.7);g.cyl(-.08,.02,.08,.06,.06,.05,IRON,6,.8)},
    cloth(){g.box(0,-.04,0,.34,.07,.26,c);g.box(.01,.03,0,.31,.07,.24,0xe8dcc0);g.box(-.01,.1,0,.3,.07,.23,c)},
    rope(){for(let i=0;i<3;i++)g.torus(0,-.06+i*.06,0,.15,.035,c,R)},
    stone(){g.sph(0,0,0,.18,c,1.2,.8,1,0);g.sph(.13,-.06,.1,.08,0x86837a,1,.8,1,0)},
    glass(){g.box(0,0,0,.3,.36,.02,c,.4);g.box(.05,-.04,.05,.26,.3,.02,0xe2f6f4,.4)},
    jar(){g.cyl(0,-.02,0,.12,.12,.24,0xdfeaea,10);g.cyl(0,-.05,0,.123,.123,.16,c,10);g.cyl(0,.13,0,.125,.125,.05,IRON,10)},
    gear(){g.cyl(0,0,0,.14,.14,.05,c,12,R);for(let i=0;i<8;i++)g.box(Math.cos(i*.785)*.15,Math.sin(i*.785)*.15,0,.05,.05,.05,c,0,0,i*.785);g.cyl(0,0,.01,.05,.05,.05,STEEL,8,R);g.cyl(.15,-.13,.04,.02,.02,.2,STEEL,6,.6)},
    chip(){g.box(0,0,0,.34,.26,.02,c);g.box(-.05,.02,.02,.12,.12,.03,DARK);g.box(.1,-.05,.02,.06,.08,.04,0xd8b04a);g.cyl(.1,.07,.03,.025,.025,.05,0x3f7fae,6,R)},
    bag(){g.box(0,-.02,0,.28,.36,.16,c);g.box(0,.18,0,.2,.06,.1,0x4a3018);g.box(0,-.02,.085,.18,.16,.01,0xd9c08a);g.cone(0,-.02,.09,.05,.1,0x5fa040,5)},
    gem(){g.sph(0,0,0,.17,c,.8,1.15,.8,0);g.sph(0,.02,0,.08,0xffe28a,1,1,2.2,0)},
    flower(){g.beam(0,-.25,0,0,.05,0,.015,0x5a9a6a,5);for(let i=0;i<6;i++)g.sph(Math.cos(i*1.05)*.1,.08,Math.sin(i*1.05)*.1,.075,c,1,.5,1,0);g.sph(0,.11,0,.05,0xfff3b0)},
    acorn(){g.sph(0,-.04,0,.13,c,.9,1.2,.9,1);g.cyl(0,.07,0,.06,.14,.09,0x8a5a34,9);g.cyl(0,.14,0,.015,.015,.08,0x6a4020,5)},
    packet(){g.box(0,0,0,.24,.34,.03,0xf2e3c0);g.box(0,.14,.005,.24,.06,.035,c);g.sph(0,-.03,.02,.07,c,1,1,.4,1);g.box(0,.06,.02,.03,.05,.02,0x4f8a34)},
    wcan(){g.cyl(0,0,0,.14,.16,.26,c,10);g.beam(.14,-.06,0,.36,.14,0,.025,c);g.cyl(.38,.16,0,.06,.03,.05,STEEL,8,0,0,-.8);g.torus(-.14,.05,0,.1,.018,c)},
    lighter(){g.box(0,-.05,0,.12,.22,.06,c);g.box(0,.09,0,.1,.06,.055,STEEL);g.cone(0,.18,0,.04,.12,0xffb030,6)},
    ammo(){g.box(0,-.06,0,.32,.18,.18,0x6f7a52);for(let i=0;i<4;i++){g.cyl(-.105+i*.07,.07,.02,.026,.026,.14,c,7);g.cone(-.105+i*.07,.17,.02,.026,.07,c===0xc83a30?0xd8b04a:0xc07a3c,7)}},
    bolt(){for(let i=-1;i<2;i++){g.cyl(i*.07,0,0,.01,.01,.62,0xd8c08a,5);g.cone(i*.07,.34,0,.025,.08,STEEL,4);g.box(i*.07,-.27,0,.06,.09,.008,0xc43c2c)}},
    beanie(){g.sph(0,0,0,.2,c,1,.9,1,1);g.cyl(0,-.08,0,.21,.21,.1,0xb82418,12)},
    helmet(){g.sph(0,0,0,.22,c,1,.85,1.1,1);g.box(0,-.1,.02,.42,.05,.46,0x47523a)},
    jacket(){g.box(0,0,0,.34,.44,.16,c);g.box(-.22,.06,0,.1,.32,.14,c,0,0,-.25);g.box(.22,.06,0,.1,.32,.14,c,0,0,.25);g.box(0,0,.085,.02,.42,.01,0x2c241c);if(id!=='giacca'){for(const x of[-.09,.09])g.box(x,-.1,.1,.11,.12,.05,0x3f482f)}},
    pack(){g.box(0,0,0,.34,.42,.18,c);g.box(0,.2,0,.3,.08,.18,c);g.box(0,-.08,.11,.24,.18,.06,c);g.cyl(0,.28,0,.05,.05,.36,0x3f7fae,8,0,0,R);g.torus(0,.27,-.05,.05,.014,DARK)},
    rune(){g.cyl(0,0,0,.17,.17,.05,0x8f8c82,7,R);g.box(0,0,.03,.03,.2,.02,c);g.box(.04,.04,.03,.12,.03,.02,c,0,0,.7);g.box(-.04,-.03,.03,.12,.03,.02,c,0,0,.7)},
    mod(){({rosso(){g.box(0,-.08,0,.14,.06,.24,DARK);g.torus(0,.04,.03,.1,.022,DARK);g.sph(0,.04,.03,.022,0xff3020)},
      acog(){g.cyl(0,.03,0,.1,.08,.36,DARK,10,R);g.box(0,-.09,0,.08,.08,.2,IRON);g.cyl(0,.03,.185,.08,.08,.01,0x79c6e8,10,R)},
      scope(){g.cyl(0,.03,0,.05,.05,.7,DARK,10,R);g.cyl(0,.03,.34,.09,.06,.18,DARK,10,R);g.cyl(0,.03,-.32,.06,.08,.14,DARK,10,R);g.box(0,-.05,-.1,.05,.1,.05,IRON);g.box(0,-.05,.12,.05,.1,.05,IRON);g.cyl(0,.03,.432,.075,.075,.01,0x79c6e8,10,R)},
      silenc(){g.cyl(0,0,0,.075,.075,.6,DARK,12,R);for(let i=0;i<4;i++)g.torus(0,0,-.2+i*.13,.076,.012,IRON)},
      comp(){g.cyl(0,0,0,.09,.09,.26,IRON,6,R);for(let i=0;i<3;i++)g.box(0,.08,-.07+i*.07,.1,.04,.03,DARK)},
      mag(){g.box(0,0,0,.12,.5,.18,DARK,0,.18);g.box(0,-.26,-.045,.14,.04,.2,IRON,0,.18);g.cyl(0,.28,.05,.03,.03,.16,0xd8b04a,6,R)},
      drum(){g.cyl(0,-.04,0,.2,.2,.14,DARK,14,0,0,R);g.box(0,.18,0,.1,.14,.14,IRON);g.cyl(.08,-.04,0,.07,.07,.02,IRON,8,0,0,R)},
      stock(){g.box(0,.04,.1,.09,.1,.3,DARK);g.box(0,0,-.1,.1,.26,.12,IRON);g.box(0,.12,.02,.09,.05,.24,IRON)},
      stockl(){g.beam(0,.08,.25,0,.08,-.2,.022,IRON);g.beam(0,0,.25,0,-.12,-.2,.022,IRON);g.box(0,-.02,-.21,.07,.28,.04,DARK)},
      grip(){g.box(0,.12,0,.12,.06,.2,IRON);g.cyl(0,-.06,0,.05,.06,.3,DARK,8);},
      laser(){g.box(0,0,0,.12,.12,.28,DARK);g.sph(0,0,.15,.035,0xff3020);g.beam(0,0,.15,0,0,.42,.008,0xff3020,4)},
      torch(){g.cyl(0,0,-.03,.06,.06,.3,DARK,10,R);g.cyl(0,0,.16,.1,.06,.1,DARK,10,R);g.cyl(0,0,.215,.085,.085,.01,0xfff2b0,10,R)},
      spikes(){g.cyl(0,0,0,.09,.09,.3,WOOD2,8,R);for(let i=0;i<12;i++){const a=i*2.4;g.beam(0,0,-.12+(i%4)*.08,Math.cos(a)*.18,Math.sin(a)*.18,-.12+(i%4)*.08,.01,STEEL,4)}},
      wire(){for(let i=0;i<3;i++){g.torus(0,0,-.07+i*.07,.15,.012,IRON,.2*(i-1));for(let j=0;j<5;j++){const a=j*1.25+i;g.box(Math.cos(a)*.15,Math.sin(a)*.15,-.07+i*.07,.07,.012,.012,STEEL,0,0,a+.6)}}},
      edge(){g.box(0,0,0,.36,.12,.1,0x8a8f94);g.box(0,.09,0,.3,.05,.03,0xffffff)},
      wrap(){g.cyl(0,0,0,.05,.05,.5,WOOD2,8,0,0,.5);for(let i=0;i<5;i++)g.torus(Math.sin(-.5)*(-.12+i*.06),(-.12+i*.06)*.88,0,.06,.02,ROPE,R+.1)}
    })[c]()},
  };
  (M[k]||M.box)();return g;
}
let icoS,icoC,icoCv,icoR;const ICONS={};
function icon(id,st,px=64){
  const key=px+id+(st&&st.mods?JSON.stringify(st.mods):'');if(ICONS[key])return ICONS[key];
  if(!icoS){icoCv=document.createElement('canvas');icoR=new T.WebGLRenderer({canvas:icoCv,antialias:true,alpha:true,preserveDrawingBuffer:true});icoR.setPixelRatio(1);icoS=new T.Scene();icoS.add(new T.HemisphereLight(0xffffff,0xb08a60,2.1));const l=new T.DirectionalLight(0xffffff,2.6);l.position.set(2,3,4);icoS.add(l);icoC=new T.OrthographicCamera(-1,1,1,-1,.1,20)}
  const it=ITEMS[id],g=itemGeo(id,st).build();g.computeBoundingBox();const C=g.boundingBox.getCenter(new T.Vector3());g.translate(-C.x,-C.y,-C.z);
  const grp=new T.Group(),m=new T.Mesh(g,new T.MeshToonMaterial({gradientMap:GRAD,vertexColors:true}));grp.add(m);
  const long=it.gun||it.melee,W=it.w,H=it.h;if(long){grp.rotation.set(0,Math.PI/2,0);if(H>W){grp.rotation.set(-Math.PI/2+.0,0,0);grp.rotation.order='YXZ';grp.rotation.y=1.2}else grp.rotation.y=1.35}else if(it.m[1]==='scope'||it.m[1]==='silenc')grp.rotation.set(0,1.3,0);else grp.rotation.set(.35,-.5,0);
  icoS.add(grp);grp.updateMatrixWorld(true);const bb=new T.Box3().setFromObject(grp,true),sz=bb.getSize(new T.Vector3()),ct=bb.getCenter(new T.Vector3());
  icoR.setSize(W*px,H*px,false);const k=Math.max(sz.x/W,sz.y/H)*1.2/2;icoC.left=ct.x-k*W;icoC.right=ct.x+k*W;icoC.top=ct.y+k*H;icoC.bottom=ct.y-k*H;icoC.position.z=8;icoC.updateProjectionMatrix();
  // contorno: guscio ingrandito nero in 8 direzioni
  const o=new T.Mesh(g,new T.MeshBasicMaterial({color:0x1d120c}));const off=k*.045;const os=[];for(let i=0;i<8;i++){const q=new T.Group();q.rotation.copy(grp.rotation);q.add(o.clone());q.position.set(Math.cos(i*.785)*off,Math.sin(i*.785)*off,-4);icoS.add(q);os.push(q)}
  icoR.render(icoS,icoC);const url=icoCv.toDataURL();icoS.remove(grp);os.forEach(q=>icoS.remove(q));g.dispose();return ICONS[key]=url;
}
