class_name D
extends RefCounted
## (Generato una volta da tools/bake.js, poi esteso a mano: non rigenerarlo sopra.)
## Dati di gioco: oggetti, armi, moduli, ricette, strutture, bottino, rifugi, obiettivi.

const ITEMS = {
	"fagioli": {"n":"Fagioli in scatola","w":1,"h":1,"kg":0.4,"st":4,"c":"cibo","m":["can",13123631],"f":28,"s":4,"id":"fagioli"},
	"pesche": {"n":"Pesche sciroppate","w":1,"h":1,"kg":0.4,"st":4,"c":"cibo","m":["can",15769648],"f":20,"s":14,"id":"pesche"},
	"zuppa": {"n":"Zuppa in lattina","w":1,"h":1,"kg":0.4,"st":4,"c":"cibo","m":["can",4161454],"f":24,"s":12,"id":"zuppa"},
	"cioccolato": {"n":"Cioccolato","w":1,"h":1,"kg":0.1,"st":5,"c":"cibo","m":["box",7027230],"f":14,"s":-4,"panic":-20,"id":"cioccolato"},
	"carne_cruda": {"n":"Carne cruda","w":1,"h":1,"kg":0.4,"st":4,"c":"cibo","m":["meat",14177370],"f":14,"s":2,"ill":0.6,"id":"carne_cruda"},
	"carne_cotta": {"n":"Carne arrosto","w":1,"h":1,"kg":0.35,"st":4,"c":"cibo","m":["meat",10113576],"f":42,"s":-3,"id":"carne_cotta"},
	"uovo": {"n":"Uovo","w":1,"h":1,"kg":0.06,"st":8,"c":"cibo","m":["egg",16114888],"f":8,"s":2,"ill":0.15,"id":"uovo"},
	"frittata": {"n":"Frittata","w":1,"h":1,"kg":0.2,"st":4,"c":"cibo","m":["bowl",16041532],"f":34,"s":2,"id":"frittata"},
	"pomodoro": {"n":"Pomodoro","w":1,"h":1,"kg":0.12,"st":8,"c":"cibo","m":["fruit",14432808],"f":9,"s":9,"id":"pomodoro"},
	"patata": {"n":"Patata","w":1,"h":1,"kg":0.18,"st":8,"c":"cibo","m":["fruit",12159564],"f":7,"s":0,"id":"patata"},
	"cavolo": {"n":"Cavolo","w":1,"h":1,"kg":0.4,"st":5,"c":"cibo","m":["fruit",8369736],"f":13,"s":7,"id":"cavolo"},
	"carota": {"n":"Carota","w":1,"h":1,"kg":0.1,"st":8,"c":"cibo","m":["carrot",15630114],"f":9,"s":4,"id":"carota"},
	"fragola": {"n":"Fragole","w":1,"h":1,"kg":0.08,"st":10,"c":"cibo","m":["berry",14823228],"f":7,"s":8,"panic":-8,"id":"fragola"},
	"patate_forno": {"n":"Patate al forno","w":1,"h":1,"kg":0.3,"st":4,"c":"cibo","m":["bowl",14263880],"f":36,"s":-2,"id":"patate_forno"},
	"stufato": {"n":"Stufato del rifugio","w":1,"h":1,"kg":0.5,"st":3,"c":"cibo","m":["bowl",11031850],"f":65,"s":25,"panic":-25,"id":"stufato"},
	"funghi": {"n":"Funghi luminosi","w":1,"h":1,"kg":0.05,"st":10,"c":"cibo","m":["shroom",5628112],"f":6,"s":3,"ill":0.25,"id":"funghi"},
	"acqua": {"n":"Acqua pulita","w":1,"h":1,"kg":0.6,"st":3,"c":"cibo","m":["bottle",5814504],"f":0,"s":42,"ret":"bottiglia","id":"acqua"},
	"acqua_sporca": {"n":"Acqua sporca","w":1,"h":1,"kg":0.6,"st":3,"c":"cibo","m":["bottle",9079370],"f":0,"s":34,"ill":0.7,"ret":"bottiglia","id":"acqua_sporca"},
	"bottiglia": {"n":"Bottiglia vuota","w":1,"h":1,"kg":0.1,"st":5,"c":"materiale","m":["bottle",14017762],"id":"bottiglia"},
	"benda": {"n":"Benda","w":1,"h":1,"kg":0.05,"st":6,"c":"medicina","m":["roll",15985368],"med":"benda","id":"benda"},
	"disinfettante": {"n":"Disinfettante","w":1,"h":1,"kg":0.2,"st":3,"c":"medicina","m":["bottle",14187066],"med":"disinf","id":"disinfettante"},
	"stecca": {"n":"Stecca","w":1,"h":2,"kg":0.3,"st":2,"c":"medicina","m":["splint",13212250],"med":"stecca","id":"stecca"},
	"antidolorifici": {"n":"Antidolorifici","w":1,"h":1,"kg":0.05,"st":4,"c":"medicina","m":["pills",15761456],"med":"dolore","id":"antidolorifici"},
	"antibiotici": {"n":"Antibiotici","w":1,"h":1,"kg":0.05,"st":4,"c":"medicina","m":["pills",5214160],"med":"antib","id":"antibiotici"},
	"kit_medico": {"n":"Kit medico","w":2,"h":2,"kg":1,"st":1,"c":"medicina","m":["kit",14169391],"med":"kit","uses":4,"id":"kit_medico"},
	"infuso_luna": {"n":"Infuso di Fiordiluna","w":1,"h":1,"kg":0.3,"st":3,"c":"medicina","m":["bottle",11832562],"med":"luna","d":"L'unica cosa che ferma l'infezione dei morsi.","id":"infuso_luna"},
	"legno": {"n":"Tronco","w":1,"h":3,"kg":2.2,"st":3,"c":"materiale","m":["log",9067060],"id":"legno"},
	"asse": {"n":"Asse","w":1,"h":2,"kg":0.7,"st":8,"c":"materiale","m":["plank",13209426],"id":"asse"},
	"chiodi": {"n":"Chiodi","w":1,"h":1,"kg":0.01,"st":80,"c":"materiale","m":["nails",10134440],"id":"chiodi"},
	"rottame": {"n":"Rottami","w":1,"h":1,"kg":0.35,"st":12,"c":"materiale","m":["scrap",9213592],"id":"rottame"},
	"stoffa": {"n":"Stoffa","w":1,"h":1,"kg":0.08,"st":12,"c":"materiale","m":["cloth",5080760],"id":"stoffa"},
	"corda": {"n":"Corda","w":1,"h":1,"kg":0.4,"st":4,"c":"materiale","m":["rope",14268279],"id":"corda"},
	"pietra": {"n":"Pietra","w":1,"h":1,"kg":0.8,"st":8,"c":"materiale","m":["stone",10131340],"id":"pietra"},
	"nastro": {"n":"Nastro adesivo","w":1,"h":1,"kg":0.1,"st":4,"c":"materiale","m":["roll",10133668],"id":"nastro"},
	"vetro": {"n":"Vetro","w":1,"h":1,"kg":0.4,"st":6,"c":"materiale","m":["glass",12576490],"id":"vetro"},
	"polvere": {"n":"Polvere da sparo","w":1,"h":1,"kg":0.1,"st":10,"c":"materiale","m":["jar",3881532],"id":"polvere"},
	"parti_arma": {"n":"Parti d'arma","w":1,"h":1,"kg":0.4,"st":6,"c":"materiale","m":["gear",6318704],"id":"parti_arma"},
	"elettronica": {"n":"Elettronica","w":1,"h":1,"kg":0.15,"st":6,"c":"materiale","m":["chip",3115608],"id":"elettronica"},
	"concime": {"n":"Concime","w":1,"h":1,"kg":0.5,"st":5,"c":"materiale","m":["bag",7227946],"id":"concime"},
	"ambra": {"n":"Ambra viva","w":1,"h":1,"kg":0.1,"st":10,"c":"arcano","m":["gem",16754216],"d":"Linfa di sequoia che non smette di brillare.","id":"ambra"},
	"fiordiluna": {"n":"Fiordiluna","w":1,"h":1,"kg":0.03,"st":10,"c":"arcano","m":["flower",11832562],"d":"Sboccia solo di notte, vicino alle radici antiche.","id":"fiordiluna"},
	"ghianda": {"n":"Ghianda dorata","w":1,"h":1,"kg":0.01,"st":200,"c":"arcano","m":["acorn",15908414],"d":"La moneta della Volpe.","id":"ghianda"},
	"semi_pomodoro": {"n":"Semi di pomodoro","w":1,"h":1,"kg":0.01,"st":20,"c":"semi","m":["packet",14432808],"crop":"pomodoro","id":"semi_pomodoro"},
	"semi_patata": {"n":"Patate da semina","w":1,"h":1,"kg":0.01,"st":20,"c":"semi","m":["packet",12159564],"crop":"patata","id":"semi_patata"},
	"semi_cavolo": {"n":"Semi di cavolo","w":1,"h":1,"kg":0.01,"st":20,"c":"semi","m":["packet",8369736],"crop":"cavolo","id":"semi_cavolo"},
	"semi_carota": {"n":"Semi di carota","w":1,"h":1,"kg":0.01,"st":20,"c":"semi","m":["packet",15630114],"crop":"carota","id":"semi_carota"},
	"semi_fragola": {"n":"Semi di fragola","w":1,"h":1,"kg":0.01,"st":20,"c":"semi","m":["packet",14823228],"crop":"fragola","id":"semi_fragola"},
	"semi_luna": {"n":"Bulbi di Fiordiluna","w":1,"h":1,"kg":0.01,"st":20,"c":"semi","m":["packet",11832562],"crop":"fiordiluna","id":"semi_luna"},
	"martello": {"n":"Martello","w":1,"h":2,"kg":0.8,"st":1,"c":"attrezzo","m":["hammer"],"melee":{"dmg":26,"range":1.7,"rate":0.6,"sta":7,"noise":6,"dur":140},"slots":["manico"],"d":"Serve per costruire.","id":"martello"},
	"annaffiatoio": {"n":"Annaffiatoio","w":2,"h":2,"kg":1.2,"st":1,"c":"attrezzo","m":["wcan",5216874],"water":10,"d":"10 annaffiature. Si riempie da barili e lago.","id":"annaffiatoio"},
	"accendino": {"n":"Accendino","w":1,"h":1,"kg":0.05,"st":1,"c":"attrezzo","m":["lighter",14172208],"id":"accendino"},
	"kit_pulizia": {"n":"Kit pulizia armi","w":2,"h":1,"kg":0.5,"st":3,"c":"attrezzo","m":["box",4872762],"d":"Riporta un'arma al 100% di condizione.","id":"kit_pulizia"},
	"ascia": {"n":"Ascia","w":1,"h":3,"kg":1.8,"st":1,"c":"arma","m":["axe"],"melee":{"dmg":58,"range":2,"rate":0.85,"sta":12,"noise":8,"dur":160,"chop":1},"slots":["testa","manico","runa"],"id":"ascia"},
	"mazza": {"n":"Mazza da baseball","w":1,"h":3,"kg":1,"st":1,"c":"arma","m":["bat"],"melee":{"dmg":44,"range":2.1,"rate":0.65,"sta":8,"noise":8,"dur":130,"push":1.6},"slots":["testa","manico","runa"],"id":"mazza"},
	"machete": {"n":"Machete","w":1,"h":2,"kg":0.7,"st":1,"c":"arma","m":["machete"],"melee":{"dmg":50,"range":1.8,"rate":0.5,"sta":7,"noise":5,"dur":110},"slots":["testa","manico","runa"],"id":"machete"},
	"lancia": {"n":"Lancia di fortuna","w":1,"h":4,"kg":1.4,"st":1,"c":"arma","m":["spear"],"melee":{"dmg":62,"range":2.9,"rate":0.8,"sta":9,"noise":4,"dur":60},"slots":["testa","manico","runa"],"id":"lancia"},
	"coltello": {"n":"Coltello","w":1,"h":1,"kg":0.2,"st":1,"c":"arma","m":["knife"],"melee":{"dmg":30,"range":1.4,"rate":0.35,"sta":4,"noise":2,"dur":90,"back":4},"slots":["testa","runa"],"d":"Alle spalle uccide in silenzio.","id":"coltello"},
	"pistola": {"n":"Pistola M9","w":2,"h":1,"kg":0.9,"st":1,"c":"arma","m":["gun","pistola"],"side":1,"gun":{"dmg":36,"rpm":320,"mag":12,"spread":0.016,"recoil":1,"noise":42,"ammo":"m9","rel":1.4,"ergo":85,"dur":400},"slots":["ottica","volata","caricatore","sotto","runa"],"id":"pistola"},
	"pompa": {"n":"Fucile a pompa","w":4,"h":1,"kg":3.2,"st":1,"c":"arma","m":["gun","pompa"],"gun":{"dmg":15,"pel":8,"rpm":70,"mag":6,"spread":0.055,"recoil":3.2,"noise":62,"ammo":"cal12","rel":2.6,"ergo":50,"dur":260},"slots":["ottica","volata","calcio","sotto","runa"],"id":"pompa"},
	"carabina": {"n":"Carabina KR-7","w":4,"h":2,"kg":3.4,"st":1,"c":"arma","m":["gun","carabina"],"gun":{"dmg":40,"rpm":620,"auto":1,"mag":30,"spread":0.012,"recoil":0.95,"noise":66,"ammo":"c556","rel":2.1,"ergo":55,"dur":600},"slots":["ottica","volata","caricatore","calcio","sotto","runa"],"id":"carabina"},
	"caccia": {"n":"Fucile da caccia","w":5,"h":1,"kg":3.8,"st":1,"c":"arma","m":["gun","caccia"],"gun":{"dmg":125,"rpm":46,"mag":5,"spread":0.004,"recoil":3,"noise":78,"ammo":"c308","rel":2.8,"ergo":40,"dur":240},"slots":["ottica","volata","caricatore","calcio","runa"],"id":"caccia"},
	"balestra": {"n":"Balestra di corteccia","w":3,"h":2,"kg":2.4,"st":1,"c":"arma","m":["gun","balestra"],"gun":{"dmg":105,"rpm":40,"mag":1,"spread":0.008,"recoil":0.5,"noise":6,"ammo":"dardo","rel":1.9,"ergo":60,"dur":200},"slots":["ottica","calcio","runa"],"d":"Silenziosa. Molti dardi si recuperano.","id":"balestra"},
	"m9": {"n":"Munizioni 9 mm","w":1,"h":1,"kg":0.008,"st":60,"c":"munizioni","m":["ammo",14200906],"id":"m9"},
	"cal12": {"n":"Cartucce cal. 12","w":1,"h":1,"kg":0.03,"st":24,"c":"munizioni","m":["ammo",13122096],"id":"cal12"},
	"c556": {"n":"Munizioni 5.56","w":1,"h":1,"kg":0.01,"st":60,"c":"munizioni","m":["ammo",6261320],"id":"c556"},
	"c308": {"n":"Munizioni .308","w":1,"h":1,"kg":0.02,"st":20,"c":"munizioni","m":["ammo",4157342],"id":"c308"},
	"dardo": {"n":"Dardi","w":1,"h":2,"kg":0.05,"st":20,"c":"munizioni","m":["bolt"],"id":"dardo"},
	"mirino_rosso": {"n":"Mirino a punto rosso","w":1,"h":1,"kg":0.15,"st":1,"c":"modulo","m":["mod","rosso"],"slot":"ottica","k":{"spread":0.75,"zoom":1.35},"id":"mirino_rosso"},
	"acog": {"n":"Ottica 3×","w":1,"h":1,"kg":0.35,"st":1,"c":"modulo","m":["mod","acog"],"slot":"ottica","k":{"spread":0.6,"zoom":2.4,"ergo":-6},"id":"acog"},
	"cannocchiale": {"n":"Cannocchiale 6×","w":2,"h":1,"kg":0.6,"st":1,"c":"modulo","m":["mod","scope"],"slot":"ottica","only":["carabina","caccia","balestra"],"k":{"spread":0.4,"zoom":4.6,"ergo":-12},"id":"cannocchiale"},
	"silenziatore": {"n":"Silenziatore","w":2,"h":1,"kg":0.4,"st":1,"c":"modulo","m":["mod","silenc"],"slot":"volata","k":{"noise":0.28,"dmg":0.95,"ergo":-6},"id":"silenziatore"},
	"compensatore": {"n":"Compensatore","w":1,"h":1,"kg":0.2,"st":1,"c":"modulo","m":["mod","comp"],"slot":"volata","k":{"recoil":0.62,"noise":1.1},"id":"compensatore"},
	"car_esteso": {"n":"Caricatore esteso","w":1,"h":2,"kg":0.3,"st":1,"c":"modulo","m":["mod","mag"],"slot":"caricatore","k":{"mag":1.5,"ergo":-4},"id":"car_esteso"},
	"car_tamburo": {"n":"Caricatore a tamburo","w":2,"h":2,"kg":0.9,"st":1,"c":"modulo","m":["mod","drum"],"slot":"caricatore","only":["carabina","pistola"],"k":{"mag":2.4,"ergo":-14,"rel":1.35},"id":"car_tamburo"},
	"calcio_tattico": {"n":"Calcio tattico","w":2,"h":1,"kg":0.5,"st":1,"c":"modulo","m":["mod","stock"],"slot":"calcio","k":{"recoil":0.68,"spread":0.9},"id":"calcio_tattico"},
	"calcio_leggero": {"n":"Calcio scheletrato","w":2,"h":1,"kg":0.25,"st":1,"c":"modulo","m":["mod","stockl"],"slot":"calcio","k":{"ergo":18,"rel":0.85},"id":"calcio_leggero"},
	"impugnatura": {"n":"Impugnatura verticale","w":1,"h":1,"kg":0.2,"st":1,"c":"modulo","m":["mod","grip"],"slot":"sotto","k":{"recoil":0.74,"ergo":6},"id":"impugnatura"},
	"laser": {"n":"Puntatore laser","w":1,"h":1,"kg":0.1,"st":1,"c":"modulo","m":["mod","laser"],"slot":"sotto","k":{"hip":0.45},"id":"laser"},
	"torcia_arma": {"n":"Torcia da arma","w":1,"h":1,"kg":0.15,"st":1,"c":"modulo","m":["mod","torch"],"slot":"sotto","k":{"light":1},"id":"torcia_arma"},
	"chiodi_testa": {"n":"Testa chiodata","w":1,"h":1,"kg":0.2,"st":1,"c":"modulo","m":["mod","spikes"],"slot":"testa","only":["mazza"],"k":{"dmg":1.4,"dur":0.85},"id":"chiodi_testa"},
	"filo_spinato": {"n":"Filo spinato","w":1,"h":1,"kg":0.2,"st":1,"c":"modulo","m":["mod","wire"],"slot":"testa","only":["mazza","lancia"],"k":{"dmg":1.25,"bleed":1},"id":"filo_spinato"},
	"affilatura": {"n":"Filo da rasoio","w":1,"h":1,"kg":0.1,"st":1,"c":"modulo","m":["mod","edge"],"slot":"testa","only":["ascia","machete","coltello","lancia"],"k":{"dmg":1.3},"id":"affilatura"},
	"manico_corda": {"n":"Manico fasciato","w":1,"h":1,"kg":0.1,"st":1,"c":"modulo","m":["mod","wrap"],"slot":"manico","k":{"dur":1.6,"sta":0.75},"id":"manico_corda"},
	"runa_brace": {"n":"Runa di Brace","w":1,"h":1,"kg":0.05,"st":1,"c":"modulo","m":["rune",16738852],"slot":"runa","k":{"burn":1},"d":"I colpi incendiano. I Cortecciati la temono.","id":"runa_brace"},
	"runa_luna": {"n":"Runa di Luna","w":1,"h":1,"kg":0.05,"st":1,"c":"modulo","m":["rune",10124533],"slot":"runa","k":{"slow":1},"d":"I colpi rallentano i morti.","id":"runa_luna"},
	"runa_linfa": {"n":"Runa di Linfa","w":1,"h":1,"kg":0.05,"st":1,"c":"modulo","m":["rune",6280298],"slot":"runa","k":{"leech":1},"d":"Ogni uccisione risana le ferite.","id":"runa_linfa"},
	"berretto": {"n":"Berretto rosso","w":1,"h":1,"kg":0.1,"st":1,"c":"vestiario","m":["beanie",14692382],"eq":"testa","arm":0.05,"warm":3,"id":"berretto"},
	"casco": {"n":"Casco balistico","w":2,"h":2,"kg":1.3,"st":1,"c":"vestiario","m":["helmet",6056004],"eq":"testa","arm":0.55,"warm":1,"id":"casco"},
	"giacca": {"n":"Giacca imbottita","w":2,"h":2,"kg":1.2,"st":1,"c":"vestiario","m":["jacket",10703660],"eq":"corpo","arm":0.2,"warm":9,"id":"giacca"},
	"gilet": {"n":"Gilet tattico","w":2,"h":3,"kg":4,"st":1,"c":"vestiario","m":["jacket",5595199],"eq":"corpo","arm":0.5,"warm":4,"id":"gilet"},
	"corazza": {"n":"Corazza di corteccia","w":2,"h":3,"kg":2.6,"st":1,"c":"vestiario","m":["jacket",8014378],"eq":"corpo","arm":0.42,"warm":7,"id":"corazza"},
	"zainetto": {"n":"Zainetto di scuola","w":2,"h":2,"kg":0.5,"st":1,"c":"vestiario","m":["pack",3831988],"eq":"zaino","bag":[7,6],"id":"zainetto"},
	"zaino_trek": {"n":"Zaino da trekking","w":3,"h":3,"kg":1.4,"st":1,"c":"vestiario","m":["pack",13658410],"eq":"zaino","bag":[8,8],"carry":6,"id":"zaino_trek"},
	"zaino_mil": {"n":"Zaino militare","w":3,"h":3,"kg":2,"st":1,"c":"vestiario","m":["pack",5595199],"eq":"zaino","bag":[9,10],"carry":12,"id":"zaino_mil"}
}

const POCKETS = [
	6,
	4
]

const SLOT_N = {
	"ottica": "Ottica",
	"volata": "Volata",
	"caricatore": "Caricatore",
	"calcio": "Calcio",
	"sotto": "Sottocanna",
	"runa": "Runa",
	"testa": "Testa",
	"manico": "Manico"
}

const CROPS = {
	"pomodoro": {"n":"Pomodoro","h":60,"y":[3,6],"col":14432808,"kind":"bush"},
	"patata": {"n":"Patata","h":48,"y":[3,6],"col":12159564,"kind":"low"},
	"cavolo": {"n":"Cavolo","h":66,"y":[2,3],"col":9225298,"kind":"cab"},
	"carota": {"n":"Carota","h":40,"y":[3,5],"col":15630114,"kind":"low"},
	"fragola": {"n":"Fragola","h":52,"y":[4,8],"col":14823228,"kind":"straw"},
	"fiordiluna": {"n":"Fiordiluna","h":84,"y":[1,3],"col":11832562,"kind":"moon"}
}

const RECIPES = [
	{"st":"","out":"asse","q":3,"in":{"legno":1},"sk":"costruzione"},
	{"st":"","out":"benda","q":2,"in":{"stoffa":2},"sk":"medicina"},
	{"st":"","out":"stecca","q":1,"in":{"asse":1,"stoffa":1},"sk":"medicina"},
	{"st":"","out":"corda","q":1,"in":{"stoffa":4},"sk":"costruzione"},
	{"st":"","out":"lancia","q":1,"in":{"legno":1,"pietra":1,"stoffa":1},"sk":"costruzione"},
	{"st":"","out":"martello","q":1,"in":{"asse":1,"pietra":1,"stoffa":1},"sk":"costruzione"},
	{"st":"","out":"ascia","q":1,"in":{"asse":1,"pietra":2,"corda":1},"sk":"costruzione"},
	{"st":"banco","out":"chiodi","q":20,"in":{"rottame":1},"sk":"costruzione"},
	{"st":"banco","out":"mazza","q":1,"in":{"legno":1,"stoffa":1},"sk":"costruzione"},
	{"st":"banco","out":"machete","q":1,"in":{"rottame":4,"asse":1,"nastro":1},"sk":"costruzione"},
	{"st":"banco","out":"balestra","q":1,"in":{"legno":2,"corda":2,"rottame":3,"ambra":1},"sk":"costruzione"},
	{"st":"banco","out":"dardo","q":6,"in":{"asse":1,"rottame":1},"sk":"costruzione"},
	{"st":"banco","out":"m9","q":15,"in":{"polvere":1,"rottame":1},"sk":"mira"},
	{"st":"banco","out":"cal12","q":6,"in":{"polvere":1,"rottame":1},"sk":"mira"},
	{"st":"banco","out":"c556","q":15,"in":{"polvere":2,"rottame":1},"sk":"mira"},
	{"st":"banco","out":"c308","q":5,"in":{"polvere":2,"rottame":1},"sk":"mira"},
	{"st":"banco","out":"silenziatore","q":1,"in":{"rottame":4,"stoffa":2,"parti_arma":1},"sk":"mira"},
	{"st":"banco","out":"compensatore","q":1,"in":{"rottame":3,"parti_arma":1},"sk":"mira"},
	{"st":"banco","out":"mirino_rosso","q":1,"in":{"vetro":1,"elettronica":1,"parti_arma":1},"sk":"mira"},
	{"st":"banco","out":"cannocchiale","q":1,"in":{"vetro":3,"rottame":2,"parti_arma":2},"sk":"mira"},
	{"st":"banco","out":"car_esteso","q":1,"in":{"rottame":3,"parti_arma":1},"sk":"mira"},
	{"st":"banco","out":"impugnatura","q":1,"in":{"asse":1,"parti_arma":1},"sk":"mira"},
	{"st":"banco","out":"torcia_arma","q":1,"in":{"elettronica":1,"vetro":1,"nastro":1},"sk":"mira"},
	{"st":"banco","out":"chiodi_testa","q":1,"in":{"chiodi":15,"nastro":1},"sk":"costruzione"},
	{"st":"banco","out":"affilatura","q":1,"in":{"pietra":2,"rottame":1},"sk":"costruzione"},
	{"st":"banco","out":"manico_corda","q":1,"in":{"corda":1,"nastro":1},"sk":"costruzione"},
	{"st":"banco","out":"runa_brace","q":1,"in":{"ambra":3,"pietra":1,"polvere":2},"sk":"medicina"},
	{"st":"banco","out":"runa_luna","q":1,"in":{"ambra":2,"pietra":1,"fiordiluna":2},"sk":"medicina"},
	{"st":"banco","out":"runa_linfa","q":1,"in":{"ambra":3,"pietra":1,"funghi":4},"sk":"medicina"},
	{"st":"banco","out":"corazza","q":1,"in":{"legno":2,"corda":2,"ambra":1},"sk":"costruzione"},
	{"st":"banco","out":"zaino_trek","q":1,"in":{"stoffa":10,"corda":2},"sk":"costruzione"},
	{"st":"banco","out":"annaffiatoio","q":1,"in":{"rottame":4},"sk":"agricoltura"},
	{"st":"banco","out":"kit_pulizia","q":1,"in":{"stoffa":2,"rottame":1},"sk":"mira"},
	{"st":"banco","out":"concime","q":2,"in":{"cavolo":1,"legno":1},"sk":"agricoltura"},
	{"st":"fuoco","out":"acqua","q":1,"in":{"acqua_sporca":1},"sk":"cucina"},
	{"st":"fuoco","out":"carne_cotta","q":1,"in":{"carne_cruda":1},"sk":"cucina"},
	{"st":"fuoco","out":"frittata","q":1,"in":{"uovo":3},"sk":"cucina"},
	{"st":"fuoco","out":"patate_forno","q":1,"in":{"patata":2},"sk":"cucina"},
	{"st":"fuoco","out":"stufato","q":1,"in":{"carne_cruda":1,"patata":1,"carota":1,"acqua":1},"sk":"cucina"},
	{"st":"fuoco","out":"infuso_luna","q":1,"in":{"fiordiluna":2,"acqua":1,"ambra":1},"sk":"medicina"}
]

const STRUCTS = {
	"pavimento": {"n":"Piattaforma","cat":"Struttura","cost":{"asse":3,"chiodi":4},"hp":300,"s":[3,0.2,3],"d":"Rotella o +/− per alzarla: i pali si allungano da soli.","id":"pavimento"},
	"muro": {"n":"Muro di tronchi","cat":"Struttura","cost":{"asse":3,"chiodi":4},"hp":420,"s":[3,2.8,0.24],"id":"muro"},
	"muro_finestra": {"n":"Muro con feritoia","cat":"Struttura","cost":{"asse":3,"chiodi":4},"hp":340,"s":[3,2.8,0.24],"id":"muro_finestra"},
	"muro_porta": {"n":"Muro con porta","cat":"Struttura","cost":{"asse":4,"chiodi":6,"rottame":1},"hp":360,"s":[3,2.8,0.24],"id":"muro_porta"},
	"tetto": {"n":"Tetto","cat":"Struttura","cost":{"asse":3,"chiodi":4},"hp":200,"s":[3.3,1.2,3.3],"id":"tetto"},
	"scala": {"n":"Scala di tronchi","cat":"Struttura","cost":{"asse":4,"corda":1},"hp":260,"s":[1.6,3,3],"id":"scala"},
	"pioli": {"n":"Scala a pioli","cat":"Struttura","cost":{"asse":2,"corda":1},"hp":160,"s":[0.8,3.2,0.3],"d":"I morti non sanno salirla.","id":"pioli"},
	"ringhiera": {"n":"Ringhiera","cat":"Struttura","cost":{"asse":1,"chiodi":2},"hp":120,"s":[3,1.1,0.15],"id":"ringhiera"},
	"palizzata": {"n":"Palizzata","cat":"Difesa","cost":{"legno":2,"corda":1},"hp":620,"s":[3,2.6,0.4],"id":"palizzata"},
	"spuntoni": {"n":"Spuntoni","cat":"Difesa","cost":{"legno":1},"hp":200,"s":[2.6,1,1],"d":"Feriscono chi ci cammina sopra.","id":"spuntoni"},
	"totem": {"n":"Totem di Luna","cat":"Difesa","cost":{"legno":2,"ambra":3,"fiordiluna":2},"hp":300,"s":[0.7,2.4,0.7],"d":"I morti comuni esitano entro 9 metri.","id":"totem"},
	"banco": {"n":"Banco da lavoro","cat":"Casa","cost":{"asse":4,"chiodi":8,"rottame":2},"hp":200,"s":[2,1,0.9],"id":"banco"},
	"letto": {"n":"Letto","cat":"Casa","cost":{"asse":3,"stoffa":4,"chiodi":4},"hp":120,"s":[1.2,0.7,2.2],"id":"letto"},
	"baule": {"n":"Baule","cat":"Casa","cost":{"asse":3,"chiodi":6},"hp":200,"s":[1.2,0.8,0.7],"store":[8,8],"id":"baule"},
	"scaffale": {"n":"Scaffale","cat":"Casa","cost":{"asse":4,"chiodi":6},"hp":160,"s":[1.8,2,0.5],"store":[8,10],"id":"scaffale"},
	"falo": {"n":"Falò","cat":"Casa","cost":{"legno":1,"pietra":3},"hp":100,"s":[1,0.4,1],"fire":1,"id":"falo"},
	"stufa": {"n":"Stufa di mattoni","cat":"Casa","cost":{"pietra":8,"rottame":4},"hp":400,"s":[1.3,2.6,1.3],"fire":1,"d":"Cucina e scalda, senza fumo visibile.","id":"stufa"},
	"lanterna": {"n":"Lanterna","cat":"Casa","cost":{"rottame":1,"vetro":1},"hp":40,"s":[0.4,1.7,0.4],"id":"lanterna"},
	"barile": {"n":"Barile per la pioggia","cat":"Coltivazione","cost":{"rottame":4,"stoffa":1},"hp":150,"s":[0.9,1.3,0.9],"d":"La rete tiene fuori le foglie: acqua pulita quando piove.","id":"barile"},
	"fioriera": {"n":"Aiuola rialzata","cat":"Coltivazione","cost":{"asse":3,"chiodi":4},"hp":120,"s":[2,0.55,1],"d":"Quattro piante. Semina, annaffia, raccogli.","id":"fioriera"},
	"pollaio": {"n":"Pollaio","cat":"Coltivazione","cost":{"asse":6,"chiodi":10,"stoffa":1},"hp":200,"s":[2.2,1.8,1.6],"d":"Dai ortaggi alle galline: ogni giorno 3 uova.","id":"pollaio"},
	"porta_casa": {"n":"Porta","cat":null,"cost":{"asse":2,"chiodi":4},"hp":220,"s":[1.3,2.3,0.14],"id":"porta_casa"}
}

const LOOT = {
	"cucina": [["fagioli",10,1,2],["pesche",7,1,1],["zuppa",8,1,2],["acqua",8,1,1],["bottiglia",5,1,2],["cioccolato",5,1,2],["coltello",2,1,1],["accendino",2,1,1],["semi_pomodoro",2,2,4],["semi_carota",2,2,4],["semi_patata",2,2,4]],
	"camera": [["stoffa",14,2,4],["benda",5,1,2],["antidolorifici",4,1,1],["giacca",2,1,1],["berretto",2,1,1],["zainetto",2,1,1],["cioccolato",3,1,1],["mazza",2,1,1],["pistola",1,1,1],["m9",3,6,15],["ghianda",3,2,8]],
	"garage": [["chiodi",14,8,20],["rottame",12,1,4],["asse",9,2,4],["nastro",7,1,1],["corda",6,1,1],["martello",5,1,1],["ascia",3,1,1],["vetro",4,1,2],["machete",2,1,1],["elettronica",3,1,1],["kit_pulizia",2,1,1],["annaffiatoio",3,1,1]],
	"auto": [["rottame",10,1,3],["stoffa",5,1,2],["benda",3,1,1],["nastro",4,1,1],["cioccolato",4,1,1],["bottiglia",4,1,1],["acqua",3,1,1],["m9",2,5,12],["zaino_trek",0.6,1,1]],
	"polizia": [["m9",14,10,24],["pistola",6,1,1],["cal12",9,4,10],["pompa",4,1,1],["parti_arma",7,1,2],["mirino_rosso",3,1,1],["torcia_arma",3,1,1],["laser",2,1,1],["car_esteso",3,1,1],["gilet",1.6,1,1],["compensatore",2,1,1],["calcio_leggero",2,1,1]],
	"clinica": [["benda",14,1,4],["disinfettante",9,1,1],["antidolorifici",9,1,2],["antibiotici",7,1,1],["stecca",6,1,1],["kit_medico",3,1,1]],
	"market": [["fagioli",12,1,4],["pesche",9,1,3],["zuppa",9,1,3],["acqua",10,1,2],["cioccolato",7,1,3],["nastro",4,1,2],["accendino",3,1,1],["bottiglia",5,1,3],["semi_fragola",4,2,5],["semi_cavolo",4,2,5],["semi_pomodoro",4,2,5]],
	"militare": [["c556",14,15,40],["carabina",4,1,1],["c308",7,5,10],["caccia",2,1,1],["parti_arma",9,1,3],["acog",3,1,1],["cannocchiale",2,1,1],["silenziatore",3,1,1],["car_esteso",4,1,1],["car_tamburo",2,1,1],["calcio_tattico",3,1,1],["impugnatura",4,1,1],["casco",2.5,1,1],["gilet",2,1,1],["zaino_mil",1.6,1,1],["polvere",6,2,4],["kit_medico",3,1,1],["elettronica",4,1,2]],
	"fattoria": [["semi_pomodoro",9,3,6],["semi_patata",9,3,6],["semi_cavolo",7,3,6],["semi_carota",9,3,6],["semi_fragola",5,3,6],["concime",9,1,2],["annaffiatoio",5,1,1],["corda",6,1,2],["cal12",5,3,8],["pompa",1.4,1,1],["ascia",4,1,1],["uovo",7,2,4],["caccia",0.8,1,1],["c308",3,3,6]],
	"arcano": [["ambra",12,1,3],["fiordiluna",9,1,2],["semi_luna",6,1,3],["ghianda",12,5,20],["funghi",7,1,4],["runa_brace",1.2,1,1],["runa_luna",1.2,1,1],["runa_linfa",1.2,1,1]],
	"morto": [["stoffa",10,1,2],["ghianda",7,1,4],["m9",4,3,8],["benda",4,1,1],["cioccolato",4,1,1],["chiodi",5,3,8],["bottiglia",4,1,1],["accendino",2,1,1],["rottame",5,1,1],["cal12",2,2,4]],
	"scav": [["m9",9,5,14],["cal12",5,2,6],["benda",9,1,2],["fagioli",7,1,1],["acqua",8,1,1],["ghianda",11,3,12],["rottame",7,1,3],["chiodi",6,5,12],["nastro",4,1,1],["stoffa",5,1,2],["antidolorifici",4,1,1],["parti_arma",3,1,1],["cioccolato",4,1,1],["berretto",1.5,1,1],["laser",0.8,1,1],["torcia_arma",0.8,1,1],["impugnatura",0.8,1,1]],
	"predone": [["c556",9,10,25],["m9",9,8,20],["benda",8,1,2],["fagioli",8,1,1],["acqua",8,1,1],["ghianda",10,4,14],["pistola",4,1,1],["carabina",1.6,1,1],["parti_arma",6,1,2],["mirino_rosso",2,1,1],["compensatore",2,1,1],["gilet",1,1,1],["polvere",5,1,3]]
}

const SHOP = [
	["m9",14,15],
	["cal12",16,8],
	["c556",24,20],
	["c308",22,8],
	["dardo",12,6],
	["disinfettante",12,1],
	["antibiotici",18,1],
	["infuso_luna",45,1],
	["semi_luna",14,2],
	["semi_fragola",8,4],
	["corda",10,1],
	["silenziatore",60,1],
	["acog",55,1],
	["calcio_tattico",45,1],
	["carabina",140,1],
	["zaino_trek",60,1],
	["runa_luna",80,1],
	["runa_brace",90,1]
]

const VALUE = {
	"cibo": 3,
	"medicina": 6,
	"materiale": 2,
	"arcano": 10,
	"semi": 1,
	"attrezzo": 8,
	"arma": 30,
	"munizioni": 0.4,
	"modulo": 22,
	"vestiario": 14
}

const VALUE_OVR = {
	"ambra": 12,
	"fiordiluna": 9,
	"ghianda": 0,
	"chiodi": 0.1,
	"carabina": 70,
	"caccia": 60,
	"pompa": 45,
	"legno": 2,
	"asse": 1,
	"stoffa": 1,
	"bottiglia": 0.5
}

const SKILLS = {
	"forza": "Forza e mischia",
	"mira": "Mira",
	"furtivita": "Furtività",
	"costruzione": "Costruzione",
	"agricoltura": "Agricoltura",
	"cucina": "Cucina",
	"medicina": "Medicina ed erbe"
}

const SHELTERS = {
	"torre": {"n":"Torre d'acqua","cost":{},"x":-28,"z":58,"ups":[{"id":"pav","n":"Pavimento in legno","cost":{"asse":8,"chiodi":16},"cap":"Il metallo freddo ora è *pavimento*."},{"id":"fin","n":"Finestre ritagliate","cost":{"vetro":2,"asse":3},"cap":"Tagli le pareti: entra *luce*."},{"id":"gro","n":"Grondaia e barile","cost":{"rottame":6,"stoffa":1},"cap":"Una *grondaia* raccoglie la pioggia."},{"id":"car","n":"Carrucola col cesto","cost":{"corda":3,"asse":3},"cap":"La *corda* solleva il bottino al posto tuo.","d":"Un baule condiviso: raggiungibile da terra e dalla torre."},{"id":"bal","n":"Ballatoio","cost":{"asse":14,"chiodi":28},"cap":"Un *ballatoio* tutto intorno alla torre."},{"id":"ort","n":"Orto sospeso","cost":{"asse":8,"chiodi":12},"req":"bal","cap":"Ecco il *cibo* che non finisce."},{"id":"ret","n":"Scala ritraibile","cost":{"corda":2,"rottame":6},"cap":"Nessuno sale più senza *permesso*.","d":"I morti non possono più arrampicarsi, neanche a integrità zero."}]},
	"sequoia": {"n":"Sequoia cava","cost":{},"x":-118,"z":-92,"ups":[{"id":"por","n":"Porta di corteccia","cost":{"legno":3,"corda":1},"cap":"La *corteccia* chiude l'ingresso."},{"id":"stu","n":"Stufa","cost":{"pietra":6,"rottame":3},"cap":"Ora il tronco ha un cuore caldo: la *stufa*."},{"id":"sc1","n":"Scala e primo piano","cost":{"legno":6,"corda":2},"cap":"Leghi i tronchi: nasce una *scala*."},{"id":"cis","n":"Telo per la pioggia","cost":{"stoffa":6,"asse":2},"cap":"Una *grondaia* porta la pioggia dentro."},{"id":"sc2","n":"Secondo piano","cost":{"legno":6,"corda":2,"chiodi":10},"req":"sc1","cap":"Più in *alto* di qualunque mano."},{"id":"bal","n":"Balcone delle fragole","cost":{"asse":12,"chiodi":24},"req":"sc1","cap":"E le *fragole* crescono sul balcone."},{"id":"sco","n":"Casetta dello scoiattolo","cost":{"asse":4,"ghianda":10},"cap":"Uno *scoiattolo* si è trasferito da te.","d":"Ogni giorno porta un regalo nel suo nido."},{"id":"cuo","n":"Cuore d'ambra","cost":{"ambra":8,"fiordiluna":4},"cap":"La sequoia si *risveglia*.","d":"La corteccia si ripara da sola e i morti comuni esitano."}]},
	"faro": {"n":"Vecchio faro","cost":{},"x":196,"z":-46,"ups":[{"id":"por","n":"Portone rinforzato","cost":{"rottame":6,"asse":4},"cap":"Un *portone* che regge le ondate."},{"id":"cam","n":"Camera del guardiano","cost":{"asse":10,"stoffa":6,"chiodi":16},"cap":"Letto, scaffale, silenzio: *casa*."},{"id":"cis","n":"Cisterna","cost":{"rottame":8},"cap":"La *cisterna* si riempie a ogni temporale."},{"id":"ort","n":"Orto in cima","cost":{"asse":8,"concime":2},"cap":"Pomodori con *vista* mare."},{"id":"luc","n":"Accendi la grande luce","cost":{"elettronica":8,"vetro":6,"ambra":6},"cap":"Il *faro* è acceso. Qualcuno, là fuori, lo vedrà.","d":"Il segnale che ogni sopravvissuto aspetta."}]}
}

const QUESTS = [
	{"id":"fruga","n":"Fruga in 3 contenitori","k":"searched","q":3,"r":{"ghianda":5}},
	{"id":"legna","n":"Abbatti un albero con l'ascia","k":"chopped","q":1,"r":{"chiodi":20}},
	{"id":"rif","n":"Rivendica un rifugio: torre, sequoia o faro","k":"claimed","q":1,"r":{"asse":6,"chiodi":16}},
	{"id":"pot","n":"Costruisci 2 potenziamenti del rifugio","k":"upgrades","q":2,"r":{"corda":2,"vetro":2}},
	{"id":"banco","n":"Costruisci un banco da lavoro","k":"b_banco","q":1,"r":{"parti_arma":2}},
	{"id":"mod","n":"Monta un modulo su un'arma","k":"modded","q":1,"r":{"m9":20,"mirino_rosso":1}},
	{"id":"semi","n":"Raccogli 6 ortaggi dal tuo orto","k":"harvest","q":6,"r":{"semi_fragola":4,"concime":2}},
	{"id":"volpe","n":"Trova la Volpe nella radura a nord del borgo","k":"fox","q":1,"r":{"ghianda":20}},
	{"id":"kill","n":"Abbatti 40 morti","k":"kills","q":40,"r":{"c556":30,"parti_arma":2}},
	{"id":"scav","n":"Elimina 6 scav","k":"scav","q":6,"r":{"kit_medico":1,"m9":30}},
	{"id":"capo","n":"Elimina il Rottamaio, il capo degli scav, al garage","k":"capo","q":1,"r":{"silenziatore":1,"ghianda":60}},
	{"id":"luna","n":"Sopravvivi alla Luna Rossa (notte 7)","k":"redmoon","q":1,"r":{"ambra":4,"semi_luna":3}},
	{"id":"faro","n":"Riaccendi il vecchio faro a est","k":"beacon","q":1,"r":{"ghianda":100}}
]

const PARTS = {
	"testa": ["Testa",35],
	"torace": ["Torace",85],
	"braccioS": ["Braccio sx",60],
	"braccioD": ["Braccio dx",60],
	"gambaS": ["Gamba sx",65],
	"gambaD": ["Gamba dx",65]
}

const KIND = {
	"zomb": {"n":"Barcollante","hp":100,"spd":1.15,"dmg":9,"s":1,"skin":[9417818,10337640,8365646,10860664]},
	"corr": {"n":"Corridore","hp":75,"spd":4.3,"dmg":8,"s":0.97,"skin":[11843674,11051086]},
	"bruto": {"n":"Bruto","hp":520,"spd":1.35,"dmg":26,"s":1.5,"skin":[7312464]},
	"urla": {"n":"Urlatore","hp":70,"spd":1.6,"dmg":6,"s":1.02,"skin":[12832672]},
	"cort": {"n":"Cortecciato","hp":300,"spd":1,"dmg":18,"s":1.18,"skin":[8016432,7162412]},
	"spora": {"n":"Sporoso","hp":90,"spd":1.05,"dmg":7,"s":1.05,"skin":[6269082]},
	"predone": {"n":"Predone","hp":120,"spd":2.6,"dmg":13,"s":1,"skin":[14724220,12157528,9264958]},
	"scav": {"n":"Scav","hp":95,"spd":2.5,"dmg":11,"s":1,"skin":[14724220,12157528,9264958,15188650]},
	"capo": {"n":"Il Rottamaio","hp":420,"spd":2.3,"dmg":15,"s":1.14,"skin":[12157528]}
}

const CLOTH = [
	15919832,
	4169620,
	8014490,
	14716972,
	13123631,
	5080760,
	7309884,
	14200906,
	3817290,
	15239834,
	5617770,
	9067060
]

const PANT = [
	4149098,
	4867648,
	5917242,
	6975608,
	3099210,
	8010298
]

const FLATS = [
	{"rx":33,"rz":74,"hx":96,"hz":62,"b":22,"y":2},
	{"x":-118,"z":-92,"r":19,"b":16,"y":4.2},
	{"x":-130,"z":75,"r":34,"b":18,"y":2.6},
	{"x":70,"z":-130,"r":28,"b":18,"y":4.6},
	{"x":-44,"z":-28,"r":11,"b":12,"y":3.4},
	{"x":-30,"z":-172,"r":17,"b":14,"y":6},
	{"cap":1,"x":150,"z":-46,"x2":196,"r":6,"b":10,"y":2.4},
	{"x":196,"z":-46,"r":12,"b":9,"y":3.2}
]

const PATHS = [
	[-44,-28,-10,20],
	[-44,-28,-118,-70],
	[-118,-70,-30,-155],
	[-60,75,-100,75],
	[-44,-28,40,20],
	[70,-104,40,20],
	[125,40,150,-46],
	[150,-46,190,-46],
	[-118,-70,-130,42]
]
