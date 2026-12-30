// Radici e Ruggine: dati di gioco (oggetti, armi, moduli, ricette, strutture, bottino)
// Campi oggetto: n nome, w/h celle in griglia, kg peso, st pila massima, c categoria, m modello [forma, colore...]
const ITEMS = {
  // --- cibo e acqua: f fame, s sete, ill rischio malessere
  fagioli:{n:'Fagioli in scatola',w:1,h:1,kg:.4,st:4,c:'cibo',m:['can',0xc8402f],f:28,s:4},
  pesche:{n:'Pesche sciroppate',w:1,h:1,kg:.4,st:4,c:'cibo',m:['can',0xf0a030],f:20,s:14},
  zuppa:{n:'Zuppa in lattina',w:1,h:1,kg:.4,st:4,c:'cibo',m:['can',0x3f7fae],f:24,s:12},
  cioccolato:{n:'Cioccolato',w:1,h:1,kg:.1,st:5,c:'cibo',m:['box',0x6b3a1e],f:14,s:-4,panic:-20},
  carne_cruda:{n:'Carne cruda',w:1,h:1,kg:.4,st:4,c:'cibo',m:['meat',0xd8545a],f:14,s:2,ill:.6},
  carne_cotta:{n:'Carne arrosto',w:1,h:1,kg:.35,st:4,c:'cibo',m:['meat',0x9a5228],f:42,s:-3},
  uovo:{n:'Uovo',w:1,h:1,kg:.06,st:8,c:'cibo',m:['egg',0xf5e4c8],f:8,s:2,ill:.15},
  frittata:{n:'Frittata',w:1,h:1,kg:.2,st:4,c:'cibo',m:['bowl',0xf4c63c],f:34,s:2},
  pomodoro:{n:'Pomodoro',w:1,h:1,kg:.12,st:8,c:'cibo',m:['fruit',0xdc3a28],f:9,s:9},
  patata:{n:'Patata',w:1,h:1,kg:.18,st:8,c:'cibo',m:['fruit',0xb98a4c],f:7,s:0},
  cavolo:{n:'Cavolo',w:1,h:1,kg:.4,st:5,c:'cibo',m:['fruit',0x7fb648],f:13,s:7},
  carota:{n:'Carota',w:1,h:1,kg:.1,st:8,c:'cibo',m:['carrot',0xee7f22],f:9,s:4},
  fragola:{n:'Fragole',w:1,h:1,kg:.08,st:10,c:'cibo',m:['berry',0xe22f3c],f:7,s:8,panic:-8},
  patate_forno:{n:'Patate al forno',w:1,h:1,kg:.3,st:4,c:'cibo',m:['bowl',0xd9a648],f:36,s:-2},
  stufato:{n:'Stufato del rifugio',w:1,h:1,kg:.5,st:3,c:'cibo',m:['bowl',0xa8552a],f:65,s:25,panic:-25},
  funghi:{n:'Funghi luminosi',w:1,h:1,kg:.05,st:10,c:'cibo',m:['shroom',0x55e0d0],f:6,s:3,ill:.25},
  acqua:{n:'Acqua pulita',w:1,h:1,kg:.6,st:3,c:'cibo',m:['bottle',0x58b8e8],f:0,s:42,ret:'bottiglia'},
  acqua_sporca:{n:'Acqua sporca',w:1,h:1,kg:.6,st:3,c:'cibo',m:['bottle',0x8a8a4a],f:0,s:34,ill:.7,ret:'bottiglia'},
  bottiglia:{n:'Bottiglia vuota',w:1,h:1,kg:.1,st:5,c:'materiale',m:['bottle',0xd5e4e2]},
  // --- medicina
  benda:{n:'Benda',w:1,h:1,kg:.05,st:6,c:'medicina',m:['roll',0xf3ead8],med:'benda'},
  disinfettante:{n:'Disinfettante',w:1,h:1,kg:.2,st:3,c:'medicina',m:['bottle',0xd87a3a],med:'disinf'},
  stecca:{n:'Stecca',w:1,h:2,kg:.3,st:2,c:'medicina',m:['splint',0xc99a5a],med:'stecca'},
  antidolorifici:{n:'Antidolorifici',w:1,h:1,kg:.05,st:4,c:'medicina',m:['pills',0xf08030],med:'dolore'},
  antibiotici:{n:'Antibiotici',w:1,h:1,kg:.05,st:4,c:'medicina',m:['pills',0x4f8fd0],med:'antib'},
  kit_medico:{n:'Kit medico',w:2,h:2,kg:1,st:1,c:'medicina',m:['kit',0xd8352f],med:'kit',uses:4},
  infuso_luna:{n:'Infuso di Fiordiluna',w:1,h:1,kg:.3,st:3,c:'medicina',m:['bottle',0xb48cf2],med:'luna',d:'L\'unica cosa che ferma l\'infezione dei morsi.'},
  // --- materiali
  legno:{n:'Tronco',w:1,h:3,kg:2.2,st:3,c:'materiale',m:['log',0x8a5a34]},
  asse:{n:'Asse',w:1,h:2,kg:.7,st:8,c:'materiale',m:['plank',0xc98f52]},
  chiodi:{n:'Chiodi',w:1,h:1,kg:.01,st:80,c:'materiale',m:['nails',0x9aa3a8]},
  rottame:{n:'Rottami',w:1,h:1,kg:.35,st:12,c:'materiale',m:['scrap',0x8c9698]},
  stoffa:{n:'Stoffa',w:1,h:1,kg:.08,st:12,c:'materiale',m:['cloth',0x4d86b8]},
  corda:{n:'Corda',w:1,h:1,kg:.4,st:4,c:'materiale',m:['rope',0xd9b777]},
  pietra:{n:'Pietra',w:1,h:1,kg:.8,st:8,c:'materiale',m:['stone',0x9a978c]},
  nastro:{n:'Nastro adesivo',w:1,h:1,kg:.1,st:4,c:'materiale',m:['roll',0x9aa0a4]},
  vetro:{n:'Vetro',w:1,h:1,kg:.4,st:6,c:'materiale',m:['glass',0xbfe6ea]},
  polvere:{n:'Polvere da sparo',w:1,h:1,kg:.1,st:10,c:'materiale',m:['jar',0x3b3a3c]},
  parti_arma:{n:'Parti d\'arma',w:1,h:1,kg:.4,st:6,c:'materiale',m:['gear',0x606a70]},
  elettronica:{n:'Elettronica',w:1,h:1,kg:.15,st:6,c:'materiale',m:['chip',0x2f8a58]},
  concime:{n:'Concime',w:1,h:1,kg:.5,st:5,c:'materiale',m:['bag',0x6e4a2a]},
  ambra:{n:'Ambra viva',w:1,h:1,kg:.1,st:10,c:'arcano',m:['gem',0xffa628],d:'Linfa di sequoia che non smette di brillare.'},
  fiordiluna:{n:'Fiordiluna',w:1,h:1,kg:.03,st:10,c:'arcano',m:['flower',0xb48cf2],d:'Sboccia solo di notte, vicino alle radici antiche.'},
  ghianda:{n:'Ghianda dorata',w:1,h:1,kg:.01,st:200,c:'arcano',m:['acorn',0xf2be3e],d:'La moneta della Volpe.'},
  // --- semi
  semi_pomodoro:{n:'Semi di pomodoro',w:1,h:1,kg:.01,st:20,c:'semi',m:['packet',0xdc3a28],crop:'pomodoro'},
  semi_patata:{n:'Patate da semina',w:1,h:1,kg:.01,st:20,c:'semi',m:['packet',0xb98a4c],crop:'patata'},
  semi_cavolo:{n:'Semi di cavolo',w:1,h:1,kg:.01,st:20,c:'semi',m:['packet',0x7fb648],crop:'cavolo'},
  semi_carota:{n:'Semi di carota',w:1,h:1,kg:.01,st:20,c:'semi',m:['packet',0xee7f22],crop:'carota'},
  semi_fragola:{n:'Semi di fragola',w:1,h:1,kg:.01,st:20,c:'semi',m:['packet',0xe22f3c],crop:'fragola'},
  semi_luna:{n:'Bulbi di Fiordiluna',w:1,h:1,kg:.01,st:20,c:'semi',m:['packet',0xb48cf2],crop:'fiordiluna'},
  // --- attrezzi
  martello:{n:'Martello',w:1,h:2,kg:.8,st:1,c:'attrezzo',m:['hammer'],melee:{dmg:26,range:1.7,rate:.6,sta:7,noise:6,dur:140},slots:['manico'],d:'Serve per costruire.'},
  annaffiatoio:{n:'Annaffiatoio',w:2,h:2,kg:1.2,st:1,c:'attrezzo',m:['wcan',0x4f9a6a],water:10,d:'10 annaffiature. Si riempie da barili e lago.'},
  accendino:{n:'Accendino',w:1,h:1,kg:.05,st:1,c:'attrezzo',m:['lighter',0xd84030]},
  kit_pulizia:{n:'Kit pulizia armi',w:2,h:1,kg:.5,st:3,c:'attrezzo',m:['box',0x4a5a3a],d:'Riporta un\'arma al 100% di condizione.'},
  // --- mischia
  ascia:{n:'Ascia',w:1,h:3,kg:1.8,st:1,c:'arma',m:['axe'],melee:{dmg:58,range:2,rate:.85,sta:12,noise:8,dur:160,chop:1},slots:['testa','manico','runa']},
  mazza:{n:'Mazza da baseball',w:1,h:3,kg:1,st:1,c:'arma',m:['bat'],melee:{dmg:44,range:2.1,rate:.65,sta:8,noise:8,dur:130,push:1.6},slots:['testa','manico','runa']},
  machete:{n:'Machete',w:1,h:2,kg:.7,st:1,c:'arma',m:['machete'],melee:{dmg:50,range:1.8,rate:.5,sta:7,noise:5,dur:110},slots:['testa','manico','runa']},
  lancia:{n:'Lancia di fortuna',w:1,h:4,kg:1.4,st:1,c:'arma',m:['spear'],melee:{dmg:62,range:2.9,rate:.8,sta:9,noise:4,dur:60},slots:['testa','manico','runa']},
  coltello:{n:'Coltello',w:1,h:1,kg:.2,st:1,c:'arma',m:['knife'],melee:{dmg:30,range:1.4,rate:.35,sta:4,noise:2,dur:90,back:4},slots:['testa','runa'],d:'Alle spalle uccide in silenzio.'},
  // --- armi da fuoco
  pistola:{n:'Pistola M9',w:2,h:1,kg:.9,st:1,c:'arma',m:['gun','pistola'],side:1,gun:{dmg:36,rpm:320,mag:12,spread:.016,recoil:1,noise:42,ammo:'m9',rel:1.4,ergo:85,dur:400},slots:['ottica','volata','caricatore','sotto','runa']},
  pompa:{n:'Fucile a pompa',w:4,h:1,kg:3.2,st:1,c:'arma',m:['gun','pompa'],gun:{dmg:15,pel:8,rpm:70,mag:6,spread:.055,recoil:3.2,noise:62,ammo:'cal12',rel:2.6,ergo:50,dur:260},slots:['ottica','volata','calcio','sotto','runa']},
  carabina:{n:'Carabina KR-7',w:4,h:2,kg:3.4,st:1,c:'arma',m:['gun','carabina'],gun:{dmg:40,rpm:620,auto:1,mag:30,spread:.012,recoil:.95,noise:66,ammo:'c556',rel:2.1,ergo:55,dur:600},slots:['ottica','volata','caricatore','calcio','sotto','runa']},
  caccia:{n:'Fucile da caccia',w:5,h:1,kg:3.8,st:1,c:'arma',m:['gun','caccia'],gun:{dmg:125,rpm:46,mag:5,spread:.004,recoil:3,noise:78,ammo:'c308',rel:2.8,ergo:40,dur:240},slots:['ottica','volata','caricatore','calcio','runa']},
  balestra:{n:'Balestra di corteccia',w:3,h:2,kg:2.4,st:1,c:'arma',m:['gun','balestra'],gun:{dmg:105,rpm:40,mag:1,spread:.008,recoil:.5,noise:6,ammo:'dardo',rel:1.9,ergo:60,dur:200},slots:['ottica','calcio','runa'],d:'Silenziosa. Molti dardi si recuperano.'},
  // --- munizioni
  m9:{n:'Munizioni 9 mm',w:1,h:1,kg:.008,st:60,c:'munizioni',m:['ammo',0xd8b04a]},
  cal12:{n:'Cartucce cal. 12',w:1,h:1,kg:.03,st:24,c:'munizioni',m:['ammo',0xc83a30]},
  c556:{n:'Munizioni 5.56',w:1,h:1,kg:.01,st:60,c:'munizioni',m:['ammo',0x5f8a48]},
  c308:{n:'Munizioni .308',w:1,h:1,kg:.02,st:20,c:'munizioni',m:['ammo',0x3f6f9e]},
  dardo:{n:'Dardi',w:1,h:2,kg:.05,st:20,c:'munizioni',m:['bolt']},
  // --- moduli arma: slot, only armi compatibili, k moltiplicatori
  mirino_rosso:{n:'Mirino a punto rosso',w:1,h:1,kg:.15,st:1,c:'modulo',m:['mod','rosso'],slot:'ottica',k:{spread:.75,zoom:1.35}},
  acog:{n:'Ottica 3×',w:1,h:1,kg:.35,st:1,c:'modulo',m:['mod','acog'],slot:'ottica',k:{spread:.6,zoom:2.4,ergo:-6}},
  cannocchiale:{n:'Cannocchiale 6×',w:2,h:1,kg:.6,st:1,c:'modulo',m:['mod','scope'],slot:'ottica',only:['carabina','caccia','balestra'],k:{spread:.4,zoom:4.6,ergo:-12}},
  silenziatore:{n:'Silenziatore',w:2,h:1,kg:.4,st:1,c:'modulo',m:['mod','silenc'],slot:'volata',k:{noise:.28,dmg:.95,ergo:-6}},
  compensatore:{n:'Compensatore',w:1,h:1,kg:.2,st:1,c:'modulo',m:['mod','comp'],slot:'volata',k:{recoil:.62,noise:1.1}},
  car_esteso:{n:'Caricatore esteso',w:1,h:2,kg:.3,st:1,c:'modulo',m:['mod','mag'],slot:'caricatore',k:{mag:1.5,ergo:-4}},
  car_tamburo:{n:'Caricatore a tamburo',w:2,h:2,kg:.9,st:1,c:'modulo',m:['mod','drum'],slot:'caricatore',only:['carabina','pistola'],k:{mag:2.4,ergo:-14,rel:1.35}},
  calcio_tattico:{n:'Calcio tattico',w:2,h:1,kg:.5,st:1,c:'modulo',m:['mod','stock'],slot:'calcio',k:{recoil:.68,spread:.9}},
  calcio_leggero:{n:'Calcio scheletrato',w:2,h:1,kg:.25,st:1,c:'modulo',m:['mod','stockl'],slot:'calcio',k:{ergo:18,rel:.85}},
  impugnatura:{n:'Impugnatura verticale',w:1,h:1,kg:.2,st:1,c:'modulo',m:['mod','grip'],slot:'sotto',k:{recoil:.74,ergo:6}},
  laser:{n:'Puntatore laser',w:1,h:1,kg:.1,st:1,c:'modulo',m:['mod','laser'],slot:'sotto',k:{hip:.45}},
  torcia_arma:{n:'Torcia da arma',w:1,h:1,kg:.15,st:1,c:'modulo',m:['mod','torch'],slot:'sotto',k:{light:1}},
  chiodi_testa:{n:'Testa chiodata',w:1,h:1,kg:.2,st:1,c:'modulo',m:['mod','spikes'],slot:'testa',only:['mazza'],k:{dmg:1.4,dur:.85}},
  filo_spinato:{n:'Filo spinato',w:1,h:1,kg:.2,st:1,c:'modulo',m:['mod','wire'],slot:'testa',only:['mazza','lancia'],k:{dmg:1.25,bleed:1}},
  affilatura:{n:'Filo da rasoio',w:1,h:1,kg:.1,st:1,c:'modulo',m:['mod','edge'],slot:'testa',only:['ascia','machete','coltello','lancia'],k:{dmg:1.3}},
  manico_corda:{n:'Manico fasciato',w:1,h:1,kg:.1,st:1,c:'modulo',m:['mod','wrap'],slot:'manico',k:{dur:1.6,sta:.75}},
  runa_brace:{n:'Runa di Brace',w:1,h:1,kg:.05,st:1,c:'modulo',m:['rune',0xff6a24],slot:'runa',k:{burn:1},d:'I colpi incendiano. I Cortecciati la temono.'},
  runa_luna:{n:'Runa di Luna',w:1,h:1,kg:.05,st:1,c:'modulo',m:['rune',0x9a7cf5],slot:'runa',k:{slow:1},d:'I colpi rallentano i morti.'},
  runa_linfa:{n:'Runa di Linfa',w:1,h:1,kg:.05,st:1,c:'modulo',m:['rune',0x5fd46a],slot:'runa',k:{leech:1},d:'Ogni uccisione risana le ferite.'},
  // --- abbigliamento: arm protezione, warm calore, bag griglia
  berretto:{n:'Berretto rosso',w:1,h:1,kg:.1,st:1,c:'vestiario',m:['beanie',0xe0301e],eq:'testa',arm:.05,warm:3},
  casco:{n:'Casco balistico',w:2,h:2,kg:1.3,st:1,c:'vestiario',m:['helmet',0x5c6844],eq:'testa',arm:.55,warm:1},
  giacca:{n:'Giacca imbottita',w:2,h:2,kg:1.2,st:1,c:'vestiario',m:['jacket',0xa3532c],eq:'corpo',arm:.2,warm:9},
  gilet:{n:'Gilet tattico',w:2,h:3,kg:4,st:1,c:'vestiario',m:['jacket',0x55603f],eq:'corpo',arm:.5,warm:4},
  corazza:{n:'Corazza di corteccia',w:2,h:3,kg:2.6,st:1,c:'vestiario',m:['jacket',0x7a4a2a],eq:'corpo',arm:.42,warm:7},
  zainetto:{n:'Zainetto di scuola',w:2,h:2,kg:.5,st:1,c:'vestiario',m:['pack',0x3a78b4],eq:'zaino',bag:[7,6]},
  zaino_trek:{n:'Zaino da trekking',w:3,h:3,kg:1.4,st:1,c:'vestiario',m:['pack',0xd0692a],eq:'zaino',bag:[8,8],carry:6},
  zaino_mil:{n:'Zaino militare',w:3,h:3,kg:2,st:1,c:'vestiario',m:['pack',0x55603f],eq:'zaino',bag:[9,10],carry:12},
};
for (const k in ITEMS) ITEMS[k].id = k;
const POCKETS = [6,4];
const SLOT_N = {ottica:'Ottica',volata:'Volata',caricatore:'Caricatore',calcio:'Calcio',sotto:'Sottocanna',runa:'Runa',testa:'Testa',manico:'Manico'};

const CROPS = {
  pomodoro:{n:'Pomodoro',h:60,y:[3,6],col:0xdc3a28,kind:'bush'},
  patata:{n:'Patata',h:48,y:[3,6],col:0xb98a4c,kind:'low'},
  cavolo:{n:'Cavolo',h:66,y:[2,3],col:0x8cc452,kind:'cab'},
  carota:{n:'Carota',h:40,y:[3,5],col:0xee7f22,kind:'low'},
  fragola:{n:'Fragola',h:52,y:[4,8],col:0xe22f3c,kind:'straw'},
  fiordiluna:{n:'Fiordiluna',h:84,y:[1,3],col:0xb48cf2,kind:'moon'},
};

// Ricette: st stazione ('' ovunque, 'banco', 'fuoco'), out, q quantità, in ingredienti, tool attrezzo non consumato
const RECIPES = [
  {st:'',out:'asse',q:3,in:{legno:1},sk:'costruzione'},
  {st:'',out:'benda',q:2,in:{stoffa:2},sk:'medicina'},
  {st:'',out:'stecca',q:1,in:{asse:1,stoffa:1},sk:'medicina'},
  {st:'',out:'corda',q:1,in:{stoffa:4},sk:'costruzione'},
  {st:'',out:'lancia',q:1,in:{legno:1,pietra:1,stoffa:1},sk:'costruzione'},
  {st:'',out:'martello',q:1,in:{asse:1,pietra:1,stoffa:1},sk:'costruzione'},
  {st:'',out:'ascia',q:1,in:{asse:1,pietra:2,corda:1},sk:'costruzione'},
  {st:'banco',out:'chiodi',q:20,in:{rottame:1},sk:'costruzione'},
  {st:'banco',out:'mazza',q:1,in:{legno:1,stoffa:1},sk:'costruzione'},
  {st:'banco',out:'machete',q:1,in:{rottame:4,asse:1,nastro:1},sk:'costruzione'},
  {st:'banco',out:'balestra',q:1,in:{legno:2,corda:2,rottame:3,ambra:1},sk:'costruzione'},
  {st:'banco',out:'dardo',q:6,in:{asse:1,rottame:1},sk:'costruzione'},
  {st:'banco',out:'m9',q:15,in:{polvere:1,rottame:1},sk:'mira'},
  {st:'banco',out:'cal12',q:6,in:{polvere:1,rottame:1},sk:'mira'},
  {st:'banco',out:'c556',q:15,in:{polvere:2,rottame:1},sk:'mira'},
  {st:'banco',out:'c308',q:5,in:{polvere:2,rottame:1},sk:'mira'},
  {st:'banco',out:'silenziatore',q:1,in:{rottame:4,stoffa:2,parti_arma:1},sk:'mira'},
  {st:'banco',out:'compensatore',q:1,in:{rottame:3,parti_arma:1},sk:'mira'},
  {st:'banco',out:'mirino_rosso',q:1,in:{vetro:1,elettronica:1,parti_arma:1},sk:'mira'},
  {st:'banco',out:'cannocchiale',q:1,in:{vetro:3,rottame:2,parti_arma:2},sk:'mira'},
  {st:'banco',out:'car_esteso',q:1,in:{rottame:3,parti_arma:1},sk:'mira'},
  {st:'banco',out:'impugnatura',q:1,in:{asse:1,parti_arma:1},sk:'mira'},
  {st:'banco',out:'torcia_arma',q:1,in:{elettronica:1,vetro:1,nastro:1},sk:'mira'},
  {st:'banco',out:'chiodi_testa',q:1,in:{chiodi:15,nastro:1},sk:'costruzione'},
  {st:'banco',out:'affilatura',q:1,in:{pietra:2,rottame:1},sk:'costruzione'},
  {st:'banco',out:'manico_corda',q:1,in:{corda:1,nastro:1},sk:'costruzione'},
  {st:'banco',out:'runa_brace',q:1,in:{ambra:3,pietra:1,polvere:2},sk:'medicina'},
  {st:'banco',out:'runa_luna',q:1,in:{ambra:2,pietra:1,fiordiluna:2},sk:'medicina'},
  {st:'banco',out:'runa_linfa',q:1,in:{ambra:3,pietra:1,funghi:4},sk:'medicina'},
  {st:'banco',out:'corazza',q:1,in:{legno:2,corda:2,ambra:1},sk:'costruzione'},
  {st:'banco',out:'zaino_trek',q:1,in:{stoffa:10,corda:2},sk:'costruzione'},
  {st:'banco',out:'annaffiatoio',q:1,in:{rottame:4},sk:'agricoltura'},
  {st:'banco',out:'kit_pulizia',q:1,in:{stoffa:2,rottame:1},sk:'mira'},
  {st:'banco',out:'concime',q:2,in:{cavolo:1,legno:1},sk:'agricoltura'},
  {st:'fuoco',out:'acqua',q:1,in:{acqua_sporca:1},sk:'cucina'},
  {st:'fuoco',out:'carne_cotta',q:1,in:{carne_cruda:1},sk:'cucina'},
  {st:'fuoco',out:'frittata',q:1,in:{uovo:3},sk:'cucina'},
  {st:'fuoco',out:'patate_forno',q:1,in:{patata:2},sk:'cucina'},
  {st:'fuoco',out:'stufato',q:1,in:{carne_cruda:1,patata:1,carota:1,acqua:1},sk:'cucina'},
  {st:'fuoco',out:'infuso_luna',q:1,in:{fiordiluna:2,acqua:1,ambra:1},sk:'medicina'},
];

// Strutture costruibili. s: [larghezza, altezza, profondità]
const STRUCTS = {
  pavimento:{n:'Piattaforma',cat:'Struttura',cost:{asse:3,chiodi:4},hp:300,s:[3,.2,3],d:'Rotella o +/− per alzarla: i pali si allungano da soli.'},
  muro:{n:'Muro di tronchi',cat:'Struttura',cost:{asse:3,chiodi:4},hp:420,s:[3,2.8,.24]},
  muro_finestra:{n:'Muro con feritoia',cat:'Struttura',cost:{asse:3,chiodi:4},hp:340,s:[3,2.8,.24]},
  muro_porta:{n:'Muro con porta',cat:'Struttura',cost:{asse:4,chiodi:6,rottame:1},hp:360,s:[3,2.8,.24]},
  tetto:{n:'Tetto',cat:'Struttura',cost:{asse:3,chiodi:4},hp:200,s:[3.3,1.2,3.3]},
  scala:{n:'Scala di tronchi',cat:'Struttura',cost:{asse:4,corda:1},hp:260,s:[1.6,3,3]},
  pioli:{n:'Scala a pioli',cat:'Struttura',cost:{asse:2,corda:1},hp:160,s:[.8,3.2,.3],d:'I morti non sanno salirla.'},
  ringhiera:{n:'Ringhiera',cat:'Struttura',cost:{asse:1,chiodi:2},hp:120,s:[3,1.1,.15]},
  palizzata:{n:'Palizzata',cat:'Difesa',cost:{legno:2,corda:1},hp:620,s:[3,2.6,.4]},
  spuntoni:{n:'Spuntoni',cat:'Difesa',cost:{legno:1},hp:200,s:[2.6,1,1],d:'Feriscono chi ci cammina sopra.'},
  totem:{n:'Totem di Luna',cat:'Difesa',cost:{legno:2,ambra:3,fiordiluna:2},hp:300,s:[.7,2.4,.7],d:'I morti comuni esitano entro 9 metri.'},
  banco:{n:'Banco da lavoro',cat:'Casa',cost:{asse:4,chiodi:8,rottame:2},hp:200,s:[2,1,.9]},
  letto:{n:'Letto',cat:'Casa',cost:{asse:3,stoffa:4,chiodi:4},hp:120,s:[1.2,.7,2.2]},
  baule:{n:'Baule',cat:'Casa',cost:{asse:3,chiodi:6},hp:200,s:[1.2,.8,.7],store:[8,8]},
  scaffale:{n:'Scaffale',cat:'Casa',cost:{asse:4,chiodi:6},hp:160,s:[1.8,2,.5],store:[8,10]},
  falo:{n:'Falò',cat:'Casa',cost:{legno:1,pietra:3},hp:100,s:[1,.4,1],fire:1},
  stufa:{n:'Stufa di mattoni',cat:'Casa',cost:{pietra:8,rottame:4},hp:400,s:[1.3,2.6,1.3],fire:1,d:'Cucina e scalda, senza fumo visibile.'},
  lanterna:{n:'Lanterna',cat:'Casa',cost:{rottame:1,vetro:1},hp:40,s:[.4,1.7,.4]},
  barile:{n:'Barile per la pioggia',cat:'Coltivazione',cost:{rottame:4,stoffa:1},hp:150,s:[.9,1.3,.9],d:'La rete tiene fuori le foglie: acqua pulita quando piove.'},
  fioriera:{n:'Aiuola rialzata',cat:'Coltivazione',cost:{asse:3,chiodi:4},hp:120,s:[2,.55,1],d:'Quattro piante. Semina, annaffia, raccogli.'},
  pollaio:{n:'Pollaio',cat:'Coltivazione',cost:{asse:6,chiodi:10,stoffa:1},hp:200,s:[2.2,1.8,1.6],d:'Dai ortaggi alle galline: ogni giorno 3 uova.'},
  porta_casa:{n:'Porta',cat:null,cost:{asse:2,chiodi:4},hp:220,s:[1.3,2.3,.14]},
};
for (const k in STRUCTS) STRUCTS[k].id = k;

// Tabelle del bottino: [oggetto, peso, min, max]
const LOOT = {
  cucina:[['fagioli',10,1,2],['pesche',7,1,1],['zuppa',8,1,2],['acqua',8,1,1],['bottiglia',5,1,2],['cioccolato',5,1,2],['coltello',2,1,1],['accendino',2,1,1],['semi_pomodoro',2,2,4],['semi_carota',2,2,4],['semi_patata',2,2,4]],
  camera:[['stoffa',14,2,4],['benda',5,1,2],['antidolorifici',4,1,1],['giacca',2,1,1],['berretto',2,1,1],['zainetto',2,1,1],['cioccolato',3,1,1],['mazza',2,1,1],['pistola',1,1,1],['m9',3,6,15],['ghianda',3,2,8]],
  garage:[['chiodi',14,8,20],['rottame',12,1,4],['asse',9,2,4],['nastro',7,1,1],['corda',6,1,1],['martello',5,1,1],['ascia',3,1,1],['vetro',4,1,2],['machete',2,1,1],['elettronica',3,1,1],['kit_pulizia',2,1,1],['annaffiatoio',3,1,1]],
  auto:[['rottame',10,1,3],['stoffa',5,1,2],['benda',3,1,1],['nastro',4,1,1],['cioccolato',4,1,1],['bottiglia',4,1,1],['acqua',3,1,1],['m9',2,5,12],['zaino_trek',.6,1,1]],
  polizia:[['m9',14,10,24],['pistola',6,1,1],['cal12',9,4,10],['pompa',4,1,1],['parti_arma',7,1,2],['mirino_rosso',3,1,1],['torcia_arma',3,1,1],['laser',2,1,1],['car_esteso',3,1,1],['gilet',1.6,1,1],['compensatore',2,1,1],['calcio_leggero',2,1,1]],
  clinica:[['benda',14,1,4],['disinfettante',9,1,1],['antidolorifici',9,1,2],['antibiotici',7,1,1],['stecca',6,1,1],['kit_medico',3,1,1]],
  market:[['fagioli',12,1,4],['pesche',9,1,3],['zuppa',9,1,3],['acqua',10,1,2],['cioccolato',7,1,3],['nastro',4,1,2],['accendino',3,1,1],['bottiglia',5,1,3],['semi_fragola',4,2,5],['semi_cavolo',4,2,5],['semi_pomodoro',4,2,5]],
  militare:[['c556',14,15,40],['carabina',4,1,1],['c308',7,5,10],['caccia',2,1,1],['parti_arma',9,1,3],['acog',3,1,1],['cannocchiale',2,1,1],['silenziatore',3,1,1],['car_esteso',4,1,1],['car_tamburo',2,1,1],['calcio_tattico',3,1,1],['impugnatura',4,1,1],['casco',2.5,1,1],['gilet',2,1,1],['zaino_mil',1.6,1,1],['polvere',6,2,4],['kit_medico',3,1,1],['elettronica',4,1,2]],
  fattoria:[['semi_pomodoro',9,3,6],['semi_patata',9,3,6],['semi_cavolo',7,3,6],['semi_carota',9,3,6],['semi_fragola',5,3,6],['concime',9,1,2],['annaffiatoio',5,1,1],['corda',6,1,2],['cal12',5,3,8],['pompa',1.4,1,1],['ascia',4,1,1],['uovo',7,2,4],['caccia',.8,1,1],['c308',3,3,6]],
  arcano:[['ambra',12,1,3],['fiordiluna',9,1,2],['semi_luna',6,1,3],['ghianda',12,5,20],['funghi',7,1,4],['runa_brace',1.2,1,1],['runa_luna',1.2,1,1],['runa_linfa',1.2,1,1]],
  morto:[['stoffa',10,1,2],['ghianda',7,1,4],['m9',4,3,8],['benda',4,1,1],['cioccolato',4,1,1],['chiodi',5,3,8],['bottiglia',4,1,1],['accendino',2,1,1],['rottame',5,1,1],['cal12',2,2,4]],
  predone:[['c556',9,10,25],['m9',9,8,20],['benda',8,1,2],['fagioli',8,1,1],['acqua',8,1,1],['ghianda',10,4,14],['pistola',4,1,1],['carabina',1.6,1,1],['parti_arma',6,1,2],['mirino_rosso',2,1,1],['compensatore',2,1,1],['gilet',1,1,1],['polvere',5,1,3]],
};

// La Volpe: [oggetto, prezzo in ghiande]
const SHOP = [['m9',14,15],['cal12',16,8],['c556',24,20],['c308',22,8],['dardo',12,6],['disinfettante',12,1],['antibiotici',18,1],['infuso_luna',45,1],['semi_luna',14,2],['semi_fragola',8,4],['corda',10,1],['silenziatore',60,1],['acog',55,1],['calcio_tattico',45,1],['carabina',140,1],['zaino_trek',60,1],['runa_luna',80,1],['runa_brace',90,1]];
const VALUE = {cibo:3,medicina:6,materiale:2,arcano:10,semi:1,attrezzo:8,arma:30,munizioni:.4,modulo:22,vestiario:14};
const VALUE_OVR = {ambra:12,fiordiluna:9,ghianda:0,chiodi:.1,carabina:70,caccia:60,pompa:45,legno:2,asse:1,stoffa:1,bottiglia:.5};

const SKILLS = {
  forza:'Forza e mischia',mira:'Mira',furtivita:'Furtività',costruzione:'Costruzione',agricoltura:'Agricoltura',cucina:'Cucina',medicina:'Medicina ed erbe',
};

// Rifugi speciali: potenziamenti in ordine
const SHELTERS = {
  torre:{n:'Torre d\'acqua',cost:{},x:-28,z:58,ups:[
    {id:'pav',n:'Pavimento in legno',cost:{asse:8,chiodi:16},cap:'Il metallo freddo ora è *pavimento*.'},
    {id:'fin',n:'Finestre ritagliate',cost:{vetro:2,asse:3},cap:'Tagli le pareti: entra *luce*.'},
    {id:'gro',n:'Grondaia e barile',cost:{rottame:6,stoffa:1},cap:'Una *grondaia* raccoglie la pioggia.'},
    {id:'car',n:'Carrucola col cesto',cost:{corda:3,asse:3},cap:'La *corda* solleva il bottino al posto tuo.',d:'Un baule condiviso: raggiungibile da terra e dalla torre.'},
    {id:'bal',n:'Ballatoio',cost:{asse:14,chiodi:28},cap:'Un *ballatoio* tutto intorno alla torre.'},
    {id:'ort',n:'Orto sospeso',cost:{asse:8,chiodi:12},req:'bal',cap:'Ecco il *cibo* che non finisce.'},
    {id:'ret',n:'Scala ritraibile',cost:{corda:2,rottame:6},cap:'Nessuno sale più senza *permesso*.',d:'I morti non possono più arrampicarsi, neanche a integrità zero.'}]},
  sequoia:{n:'Sequoia cava',cost:{},x:-118,z:-92,ups:[
    {id:'por',n:'Porta di corteccia',cost:{legno:3,corda:1},cap:'La *corteccia* chiude l\'ingresso.'},
    {id:'stu',n:'Stufa',cost:{pietra:6,rottame:3},cap:'Ora il tronco ha un cuore caldo: la *stufa*.'},
    {id:'sc1',n:'Scala e primo piano',cost:{legno:6,corda:2},cap:'Leghi i tronchi: nasce una *scala*.'},
    {id:'cis',n:'Telo per la pioggia',cost:{stoffa:6,asse:2},cap:'Una *grondaia* porta la pioggia dentro.'},
    {id:'sc2',n:'Secondo piano',cost:{legno:6,corda:2,chiodi:10},req:'sc1',cap:'Più in *alto* di qualunque mano.'},
    {id:'bal',n:'Balcone delle fragole',cost:{asse:12,chiodi:24},req:'sc1',cap:'E le *fragole* crescono sul balcone.'},
    {id:'sco',n:'Casetta dello scoiattolo',cost:{asse:4,ghianda:10},cap:'Uno *scoiattolo* si è trasferito da te.',d:'Ogni giorno porta un regalo nel suo nido.'},
    {id:'cuo',n:'Cuore d\'ambra',cost:{ambra:8,fiordiluna:4},cap:'La sequoia si *risveglia*.',d:'La corteccia si ripara da sola e i morti comuni esitano.'}]},
  faro:{n:'Vecchio faro',cost:{},x:196,z:-46,ups:[
    {id:'por',n:'Portone rinforzato',cost:{rottame:6,asse:4},cap:'Un *portone* che regge le ondate.'},
    {id:'cam',n:'Camera del guardiano',cost:{asse:10,stoffa:6,chiodi:16},cap:'Letto, scaffale, silenzio: *casa*.'},
    {id:'cis',n:'Cisterna',cost:{rottame:8},cap:'La *cisterna* si riempie a ogni temporale.'},
    {id:'ort',n:'Orto in cima',cost:{asse:8,concime:2},cap:'Pomodori con *vista* mare.'},
    {id:'luc',n:'Accendi la grande luce',cost:{elettronica:8,vetro:6,ambra:6},cap:'Il *faro* è acceso. Qualcuno, là fuori, lo vedrà.',d:'Il segnale che ogni sopravvissuto aspetta.'}]},
};

const QUESTS = [
  {id:'fruga',n:'Fruga in 3 contenitori',k:'searched',q:3,r:{ghianda:5}},
  {id:'legna',n:'Abbatti un albero con l\'ascia',k:'chopped',q:1,r:{chiodi:20}},
  {id:'rif',n:'Rivendica un rifugio: torre, sequoia o faro',k:'claimed',q:1,r:{asse:6,chiodi:16}},
  {id:'pot',n:'Costruisci 2 potenziamenti del rifugio',k:'upgrades',q:2,r:{corda:2,vetro:2}},
  {id:'banco',n:'Costruisci un banco da lavoro',k:'b_banco',q:1,r:{parti_arma:2}},
  {id:'mod',n:'Monta un modulo su un\'arma',k:'modded',q:1,r:{m9:20,mirino_rosso:1}},
  {id:'semi',n:'Raccogli 6 ortaggi dal tuo orto',k:'harvest',q:6,r:{semi_fragola:4,concime:2}},
  {id:'volpe',n:'Trova la Volpe nella radura a nord del borgo',k:'fox',q:1,r:{ghianda:20}},
  {id:'kill',n:'Abbatti 40 morti',k:'kills',q:40,r:{c556:30,parti_arma:2}},
  {id:'luna',n:'Sopravvivi alla Luna Rossa (notte 7)',k:'redmoon',q:1,r:{ambra:4,semi_luna:3}},
  {id:'faro',n:'Riaccendi il vecchio faro a est',k:'beacon',q:1,r:{ghianda:100}},
];
