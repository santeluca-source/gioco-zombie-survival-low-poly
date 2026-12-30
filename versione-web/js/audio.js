// Suoni sintetizzati (nessun file esterno)
let AC,master,noiseBuf,amb={},vol=.7;
function audioInit(){if(AC){AC.resume&&AC.resume().catch(()=>{});return}try{AC=new (window.AudioContext||window.webkitAudioContext)();master=AC.createGain();master.gain.value=vol;const c=AC.createDynamicsCompressor();master.connect(c);c.connect(AC.destination);
  noiseBuf=AC.createBuffer(1,AC.sampleRate*2,AC.sampleRate);const d=noiseBuf.getChannelData(0);for(let i=0;i<d.length;i++)d[i]=Math.random()*2-1;
  const loop=(type,f,q)=>{const s=AC.createBufferSource();s.buffer=noiseBuf;s.loop=true;const fl=AC.createBiquadFilter();fl.type=type;fl.frequency.value=f;fl.Q.value=q;const g=AC.createGain();g.gain.value=0;s.connect(fl);fl.connect(g);g.connect(master);s.start();return{g:g.gain,f:fl.frequency}};
  amb.wind=loop('lowpass',320,.6);amb.rain=loop('highpass',1800,.3);amb.fire=loop('bandpass',500,1.5);amb.sea=loop('lowpass',500,.4)}catch(e){AC=null}}
function env(g,a,d,v,t=AC.currentTime){g.gain.setValueAtTime(.0001,t);g.gain.linearRampToValueAtTime(Math.max(v,.0002),t+a);g.gain.exponentialRampToValueAtTime(.0001,t+a+d)}
function nz(type,f,q,a,d,v,f2){const s=AC.createBufferSource();s.buffer=noiseBuf;const fl=AC.createBiquadFilter(),g=AC.createGain();fl.type=type;fl.Q.value=q;const t=AC.currentTime;fl.frequency.setValueAtTime(f,t);if(f2)fl.frequency.exponentialRampToValueAtTime(f2,t+a+d);env(g,a,d,v);s.connect(fl);fl.connect(g);g.connect(master);s.start(t,Math.random());s.stop(t+a+d+.05)}
function osc(type,f,f2,a,d,v,dl=0){const o=AC.createOscillator(),g=AC.createGain(),t=AC.currentTime+dl;o.type=type;o.frequency.setValueAtTime(f,t);if(f2)o.frequency.exponentialRampToValueAtTime(f2,t+a+d);env(g,a,d,v,t);o.connect(g);g.connect(master);o.start(t);o.stop(t+a+d+.05)}
const SFX={
  shot(v,k){nz('lowpass',k==='pompa'||k==='caccia'?2600:3800,.6,.001,k==='pompa'?.4:.22,.9*v,240);osc('triangle',k==='pistola'?190:140,45,.001,.14,.6*v);nz('bandpass',900,.5,.02,.7,.14*v,250)},
  silshot(v){nz('bandpass',1400,1,.001,.09,.35*v,500);osc('square',300,90,.001,.04,.05*v)},bow(v){osc('triangle',240,90,.001,.14,.4*v);nz('highpass',2500,.7,.002,.1,.15*v)},
  dry(v){osc('square',900,600,.001,.03,.12*v)},reload(v){osc('square',420,300,.001,.04,.12*v);nz('bandpass',2400,3,.001,.05,.25*v);setTimeout(()=>AC&&nz('bandpass',1700,3,.001,.06,.3*v),260)},
  swing(v){nz('bandpass',700,1.2,.05,.16,.3*v,1500)},hit(v){nz('lowpass',700,1,.001,.13,.8*v,120);osc('sine',150,50,.001,.12,.6*v)},bonk(v){osc('triangle',420,150,.001,.16,.5*v);nz('lowpass',900,1,.001,.08,.5*v)},
  chop(v){nz('bandpass',520,2,.001,.12,.9*v,180);osc('triangle',170,80,.001,.1,.5*v)},fall(v){nz('lowpass',500,.8,.3,1.1,.9*v,70)},build(v){osc('triangle',520,300,.001,.06,.4*v);nz('bandpass',1500,3,.001,.05,.4*v);setTimeout(()=>AC&&(osc('triangle',520,300,.001,.06,.4*v),nz('bandpass',1500,3,.001,.05,.4*v)),130)},
  step(v,k){nz('lowpass',k==='wood'?420:k==='water'?1300:700,.8,.004,k==='wood'?.09:.07,(k==='wood'?.3:.17)*v,150)},
  moan(v){const f=rand(75,130);osc('sawtooth',f,f*.72,.18,.8,.1*v);osc('sawtooth',f*1.51,f*1.1,.2,.7,.05*v);nz('bandpass',420,4,.15,.6,.12*v)},scream(v){osc('sawtooth',700,1250,.08,1,.2*v);osc('square',730,1180,.08,1,.1*v);nz('bandpass',1900,2,.05,.9,.3*v)},
  hurt(v){osc('sawtooth',260,130,.01,.2,.2*v);nz('lowpass',500,1,.001,.12,.6*v)},eat(v){for(let i=0;i<3;i++)setTimeout(()=>AC&&nz('bandpass',1300,1.6,.005,.07,.25*v),i*170)},drink(v){for(let i=0;i<3;i++)osc('sine',320,520,.01,.09,.18*v,i*.17)},
  pick(v){osc('triangle',480,760,.004,.09,.2*v)},open(v){nz('bandpass',500,3,.05,.25,.3*v,900)},click(v){osc('triangle',700,560,.001,.035,.12*v)},no(v){osc('square',190,140,.005,.15,.1*v)},
  good(v){[523,659,784,1047].forEach((f,i)=>osc('triangle',f,f,.01,.3,.2*v,i*.09))},magic(v){[660,880,1175,1568].forEach((f,i)=>osc('sine',f,f*1.01,.02,.6,.12*v,i*.11))},water(v){nz('bandpass',900,1,.05,.4,.3*v,1700)},boom(v){nz('lowpass',900,.6,.005,1,1*v,60);osc('sine',90,30,.005,.6,.8*v)},
  plane(v){osc('sawtooth',62,48,2.5,6,.16*v);nz('lowpass',300,.7,2.5,6,.4*v)},owl(v){osc('sine',420,390,.05,.25,.07*v);osc('sine',400,340,.08,.5,.07*v,.42)},bird(v){for(let i=0;i<irand(2,5);i++)osc('sine',rand(2200,3400),rand(2400,3800),.01,.07,.035*v,i*.12)},cricket(v){for(let i=0;i<4;i++)osc('sine',4300,4300,.01,.03,.018*v,i*.06)},thunder(v){nz('lowpass',240,.5,.1,2.6,.8*v,50)}
};
function sfx(n,v=1,x,z,k){if(!AC||AC.state!=='running')return;if(x!==undefined&&S){const d=hyp(x-S.p.x,z-S.p.z);v*=clamp(1-d/75,0,1)**1.6}if(v<.02)return;try{SFX[n](v,k)}catch(e){}}
