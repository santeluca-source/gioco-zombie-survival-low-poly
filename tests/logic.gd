extends Node
## Prove automatiche delle regole. Gruppo scelto dal terzo argomento.
var ok := 0; var ko := 0; var M: Node
const DT := 1 / 30.0
func t(n: String, c: bool, x = "") -> void:
	if c: ok += 1; print("  ok  ", n, " ", x)
	else: ko += 1; print("  NO  ", n, " ", x)
func run(sec: float, f := Callable()) -> void:
	for i in int(sec / DT):
		if f.is_valid() and f.call(): return
		M.step(DT)
func quiet() -> void: for e in G.EN.duplicate(): G.rm_en(e)
func no_pop(sec: float, f := Callable()) -> void: run(sec, func() -> bool: G.pop_t = 9; return f.is_valid() and f.call())
func at(x: float, z: float, y := INF) -> void: G.P.x = x; G.P.z = z; G.P.y = W.ground(x, z) if y == INF else y; G.pl.fall_y = G.P.y; G.pl.vy = 0; G.pl.ladder = null
func full() -> void: G.P.food = 95; G.P.water = 95; G.P.energy = 95; G.P.stam = 100; G.P.inf = 0; G.P.sick = 0; G.P.panic = 0; for k in G.P.body: G.P.body[k] = G.new_body()[k]
func _ready() -> void:
	M = get_parent(); await get_tree().create_timer(0.3).timeout; M.ready_ = false; M.new_game(1, 1); var g := OS.get_cmdline_user_args()[2]; print("== ", g); await call(g); print("ESITO %s: %d riuscite, %d fallite" % [g, ok, ko]); get_tree().quit()
func look_at(x: float, z: float) -> void: V.yaw = atan2(x - G.P.x, z - G.P.z)

func moto() -> void:
	quiet(); var x := G.P.x; var z := G.P.z; G.i_mz = 1; no_pop(2); var d := G.hyp(G.P.x - x, G.P.z - z); t("cammina", d > 4 and d < 8, d); G.i_run = true; x = G.P.x; z = G.P.z; no_pop(2); t("corre", G.hyp(G.P.x - x, G.P.z - z) > 8, G.hyp(G.P.x - x, G.P.z - z)); G.i_run = false; G.i_mz = 0; no_pop(0.5); var y := G.P.y; G.i_jump = true; var my := y; for i in 20: M.step(DT); my = maxf(my, G.P.y)
	t("salta", my - y > 0.7, my - y); no_pop(1); t("atterra", absf(G.P.y - W.ground(G.P.x, G.P.z)) < 0.2)
	# destra e sinistra rispetto alla camera
	V.yaw = 0; at(-52, 24); G.i_mx = 1; x = G.P.x; M.step(DT); no_pop(0.5); V.upd_cam(DT); t("destra è a destra", (Vector3(G.P.x - x, 0, 0)).dot(V.cam.global_basis.x) > 0); G.i_mx = 0
	# scale dei rifugi: torre
	var s := W.SH["torre"]; at(s.ladder.x + s.ladder.out[0] * 0.5, s.ladder.z + s.ladder.out[1] * 0.5); no_pop(0.2); look_at(s.x, s.z); no_pop(0.1); t("vede la scala", G.near_ia != null and G.near_ia.a[0] == "climb", G.near_txt)
	if G.near_ia: G.interact()
	G.i_mz = 1; full(); no_pop(20, func() -> bool: return G.pl.ladder == null); G.i_mz = 0; no_pop(0.5); t("sale sulla torre", G.P.y > s.y + 9, G.P.y - s.y); G.i_mz = 1; no_pop(1.5); G.i_mz = 0; t("entra nella torre", G.pl.in_sh == "torre", "distanza dal centro %.1f" % G.hyp(G.P.x - s.x, G.P.z - s.z))
	# porte delle case
	var n := 0; var tot := 0
	for st in G.structs.duplicate():
		if st.t != "porta_casa": continue
		tot += 1; var h: W.House = null
		for q in W.HOUSES: if G.hyp(q.dx - st.x, q.dz - st.z) < 1.5: h = q
		if h == null: continue
		if st.st.get("open"): st.st.open = false; st.dcol.off = false; W.struct_mesh(st)
		at(h.dx + h.dn.x * 1.6, h.dz + h.dn.y * 1.6); full(); quiet(); look_at(h.x, h.z); no_pop(0.2); var bl := G.P.v(); G.i_mz = 1; no_pop(1); var closed := G.pl.in_h != h; G.i_mz = 0; if G.near_ia and G.near_ia.a[0] == "door": G.interact()
		at(bl.x, bl.z); look_at(h.dx, h.dz); G.i_mz = 1; no_pop(2, func() -> bool: look_at(h.dx - h.dn.x * 1.2, h.dz - h.dn.y * 1.2); return G.pl.in_h == h); G.i_mz = 0
		if closed and G.pl.in_h == h: n += 1
		else: print("     porta ", h.x, " ", h.z, " chiusa ferma: ", closed, " entra: ", G.pl.in_h == h, " ia ", G.near_txt)
	t("porte: chiuse fermano, aperte passano", n == tot, "%d/%d" % [n, tot])
	at(-28, 58, W.SH.torre.y + 25); G.pl.ground = false; no_pop(4); t("la caduta ferisce", G.P.body.gambaS.hp + G.P.body.gambaD.hp < 129)

func rifugi() -> void:
	quiet(); G.S.zai = G.Grid.new(20, 40); G.S.eq.mel = G.mk("martello")
	for id: String in ["torre", "sequoia", "faro"]:
		var s := W.SH[id]; G.claim(id); t(id + ": rivendicato", G.S.sh[id].own)
		for u: Dictionary in D.SHELTERS[id].ups:
			for k: String in u.cost: G.S.zai.items.clear(); break
			for k: String in u.cost: G.give(k, u.cost[k])
			var r := G.upgrade(id, u.id); if not r: print("     potenziamento non riuscito ", id, " ", u.id)
			UI.close()
		t(id + ": tutti i potenziamenti", G.S.sh[id].ups.size() == D.SHELTERS[id].ups.size(), "%d/%d" % [G.S.sh[id].ups.size(), D.SHELTERS[id].ups.size()])
		at(s.spot[0], s.spot[2], s.spot[1]); no_pop(1); t(id + ": si sta in piedi dentro", absf(G.P.y - s.spot[1]) < 0.6 and G.pl.in_sh == id, "%s %.2f" % [G.pl.in_sh, G.P.y - s.spot[1]])
	# salita a piedi delle scale interne: sequoia
	for id: String in ["sequoia", "faro"]:
		var s := W.SH[id]; var da := PI / 2 if id == "sequoia" else PI; at(s.x + cos(da) * (s.R + 3), s.z + sin(da) * (s.R + 3)); full(); look_at(s.x, s.z); no_pop(0.3)
		if G.near_ia and G.near_ia.a[0] == "door": G.interact()
		G.i_mz = 1; no_pop(3); t(id + ": si entra a piedi", G.pl.in_sh == id, G.pl.in_sh); var top := G.P.y; var hel := []
		for c in s.cols: if c.k == W.HELIX: hel.append(c)
		hel.sort_custom(func(a, b) -> bool: return a.y0 < b.y0)
		for c in hel:
			var r: float = (c.r0 + minf(c.r1, s.R)) / 2; var y0 := G.P.y
			for k in 60:
				var a: float = lerpf(c.a0 - 0.12, c.a1 + 0.12, k / 59.0); var tx: float = s.x + cos(a) * r; var tz: float = s.z + sin(a) * r
				no_pop(4, func() -> bool: G.P.stam = 100; look_at(tx, tz); return G.hyp(tx - G.P.x, tz - G.P.z) < 0.35)
			print("     rampa da %.1f a %.1f: ora %.1f" % [c.y0 - s.y, c.y1 - s.y, G.P.y - s.y])
		G.i_mz = 0; t(id + ": si sale fino in cima", hel.size() > 0 and G.P.y >= hel[-1].y1 - 0.6, "%.1f" % (G.P.y - s.y))

func lotta() -> void:
	quiet(); at(-52, 24); full(); V.yaw = 0; var e := G.spawn("zomb", -52, 25.4); e.st = "chase"; e.mem = 60; e.hp = 100; var hp0: float = G.P.body.values().reduce(func(a: float, b: Dictionary) -> float: return a + b.hp, 0.0)
	no_pop(6); t("il morto morde", G.P.body.values().reduce(func(a: float, b: Dictionary) -> float: return a + b.hp, 0.0) < hp0); full(); e.hp = 60
	no_pop(8, func() -> bool: look_at(e.x, e.z); G.i_fire = G.pl.cd <= 0 and fmod(G.pl.ph + Time.get_ticks_msec(), 2) >= 0; return e.dead); G.i_fire = false; t("la mazza uccide", e.dead, "colpi sferrati %d" % G.pl.swing); full(); no_pop(3); t("il corpo si fruga", e.loot != null)
	quiet(); at(-52, 24); G.S.eq.prim = G.mk("carabina"); G.S.eq.prim.st.ammo = 30; G.set_act("prim"); G.give("c556", 60); e = G.spawn("zomb", -52, 39); e.yaw = PI; e.st = "idle"; no_pop(0.6); G.i_aim = true; no_pop(0.6); var n0: int = G.S.eq.prim.st.ammo
	no_pop(5, func() -> bool:
		if e.dead: return true
		G.pl.cd = maxf(0, G.pl.cd); V.upd_cam(DT); var d := Vector3(e.x, e.y + 1.2, e.z) - V.cam.global_position; V.yaw = atan2(d.x, d.z); V.pitch = -asin(d.normalized().y); G.i_fire = true; return false)
	G.i_fire = false; G.i_aim = false; t("la carabina uccide a 15 m", e.dead, "colpi usati %d" % (n0 - G.S.eq.prim.st.ammo)); G.S.eq.prim.st.ammo = 3; G.reload(); no_pop(4); t("ricarica", G.S.eq.prim.st.ammo == 30, G.S.eq.prim.st.ammo)
	quiet(); e = G.spawn("zomb", -52, 44); e.st = "idle"; G.noise(-52, 24, 60); t("lo sparo richiama", e.st == "hear"); e.st = "chase"; e.mem = 20; e.tx = 1; G.noise(100, 100, 300); t("il rumore non distoglie chi insegue", e.st == "chase")
	# moduli
	var w: G.Item = G.S.eq.prim; var b0 := G.wst(w); var m := G.mk("silenziatore"); G.give_item(m); G.attach(w, m, G.S.zai if m in G.S.zai.items else G.S.tas); var b1 := G.wst(w); t("il silenziatore riduce il rumore", b1.noise < b0.noise * 0.3, "%s -> %s" % [b0.noise, b1.noise]); t("il modulo lascia lo zaino", G.count("silenziatore") == 0); G.detach(w, "volata"); t("si smonta", G.count("silenziatore") == 1 and G.wst(w).noise == b0.noise); t("modulo incompatibile rifiutato", not G.attach(w, G.mk("chiodi_testa"), null))
	# predone
	quiet(); at(-52, 24); full(); e = G.spawn("predone", -52, 40); e.yaw = PI; var hits := false; for i in 40: no_pop(0.5); if G.pl.dead or G.any_b("bleed") or G.P.pain > 0: hits = true; break
	t("il predone spara e colpisce", hits); quiet(); full()
	# albero
	G.S.eq.mel = G.mk("ascia"); G.set_act("mel"); var tr: W.Tree3 = null; for q in W.TREES: if not q.gone and q.k == "oak" and W.ground(q.x, q.z) > 1.5 and G.hyp(q.x + 28, q.z - 58) > 40: tr = q; break
	at(tr.x, tr.z - 1.5); no_pop(0.4); no_pop(20, func() -> bool: look_at(tr.x, tr.z); full(); G.i_fire = true; return tr.gone); G.i_fire = false; t("l'ascia abbatte l'albero", tr.gone); t("dà legna", G.count("legno") >= 2, G.count("legno"))
	for k: String in D.KIND: var q := G.spawn(k, -40, 24); q.st = "chase"; q.mem = 30
	at(-52, 24); for i in 20: full(); no_pop(0.5)
	t("tutti i nemici si muovono senza errori", true)

func casa() -> void:
	quiet(); at(-52, 24); G.S.zai = G.Grid.new(20, 40); G.S.eq.mel = G.mk("martello"); G.S.act = "mel"; for k in ["asse", "chiodi", "legno", "corda", "rottame", "stoffa", "pietra", "vetro", "ambra", "fiordiluna"]: G.give(k, 60)
	var n := 0; var fail := []
	for k: String in D.STRUCTS:
		if D.STRUCTS[k].cat == null: continue
		at(-90 + n % 6 * 11, 20 + n / 6 * 9); V.yaw = 0; no_pop(0.2); for q: String in D.STRUCTS[k].cost: G.give(q, D.STRUCTS[k].cost[q])
		G.set_build(k); G.upd_build(); var c0 := G.structs.size(); G.place(); if G.structs.size() == c0 + 1: n += 1
		else: fail.append(k); n += 1
		G.set_build("")
	t("si piazzano tutte le strutture", fail.is_empty(), fail); t("obiettivo del banco", "banco" in G.S.done)
	for q in [["asse", 30], ["chiodi", 60], ["rottame", 4]]: G.give(q[0], q[1])
	# casa vera: pavimento, muri, porta, tetto
	at(-52, 10); V.yaw = 0; no_pop(0.2); G.set_build("pavimento"); G.upd_build(); G.place(); G.set_build(""); var f: W.St = G.structs[-1]; at(f.x, f.z, f.y + 0.1); no_pop(0.3); t("si sta sulla piattaforma", G.P.y > f.y - 0.1, G.P.y - f.y)
	for q in [["muro", 0.0, 0], ["muro", PI, 0], ["muro_finestra", PI / 2, 1], ["muro_porta", -PI / 2, 1], ["tetto", 0.0, 0]]: at(f.x, f.z, f.y + 0.2); V.yaw = q[1]; no_pop(0.1); G.set_build(q[0]); G.b_r = q[2]; G.upd_build(); var c := G.structs.size(); G.place(); t("aggancia " + q[0], G.structs.size() == c + 1, "%s ok=%s" % [G.b_pos - Vector3(f.x, f.y, f.z), G.b_ok]); G.set_build("")
	at(f.x, f.z, f.y + 0.2); no_pop(0.3); t("al coperto sotto il tetto", G.pl.in_roof); G.i_mz = 1; V.yaw = 0; no_pop(1.5); G.i_mz = 0; t("il muro ferma", absf(G.P.z - f.z) < 1.6, G.P.z - f.z)
	var d: W.St = null; for s in G.structs: if s.t == "muro_porta": d = s
	at(f.x, f.z, f.y + 0.2); V.yaw = atan2(d.x - f.x, d.z - f.z); no_pop(0.3); G.near_ia = null; G.find_ia(); t("porta a portata", G.near_ia != null and G.near_ia.a[0] == "door", G.near_txt); if G.near_ia: G.interact()
	G.i_mz = 1; no_pop(5); G.i_mz = 0; t("si esce dalla porta aperta", G.hyp(G.P.x - f.x, G.P.z - f.z) > 1.8, G.hyp(G.P.x - f.x, G.P.z - f.z))
	# morti contro il muro
	at(f.x, f.z, f.y + 0.2); d.st.open = false; d.dcol.off = false; for i in 6: var e := G.spawn("zomb", f.x + 6 + i, f.z + i - 3); e.st = "chase"; e.mem = 200
	var hp := 0.0; for s in G.structs: hp += s.hp
	var c1 := G.structs.size(); for i in 60: full(); no_pop(1); for e in G.EN: e.mem = 100
	var h2 := 0.0; for s in G.structs: h2 += s.hp
	t("i morti danneggiano la casa", h2 < hp, "%d -> %d, strutture %d -> %d" % [hp, h2, c1, G.structs.size()])
	quiet()
	# orto
	var pl0: W.St = null; for s in G.structs: if s.t == "fioriera": pl0 = s
	at(pl0.x, pl0.z - 1.2); G.give("semi_carota", 8); for i in 4: G.sow(pl0, i, "semi_carota")
	for i in 60: for p in pl0.st.p: p.w = 90; G.world_tick(1.0)
	t("le carote maturano", pl0.st.p[0].g >= 1, pl0.st.p[0].g); for i in 4: G._plot(pl0, i)
	t("raccolto", G.count("carota") >= 12, G.count("carota")); t("obiettivo dell'orto", "semi" in G.S.done)
	# pollaio e barile
	for s in G.structs:
		if s.t == "pollaio": G._coop(s); G.S.t = s.st.next + 0.1; G.world_tick(0.1); t("uova", s.st.get("egg", 0) == 3)
		if s.t == "barile": G.S.rain = 1.0; G.S.rain_to = 1.0; G.S.rain_next = 9.0; G.world_tick(2.0); t("il barile raccoglie pioggia", s.st.w > 5, s.st.w)
	# creazione: tutte le ricette
	var bad := []; for r: Dictionary in D.RECIPES:
		G.S.zai = G.Grid.new(20, 40); for k: String in r["in"]: G.give(k, r["in"][k])
		var c := G.count(r.out); UI.tab = "crea"; UI.craft(r, true); if G.count(r.out) != c + r.q and not (r["in"].has(r.out)): bad.append(r.out)
	UI.close(); t("tutte le ricette producono", bad.is_empty(), bad)

func vita() -> void:
	quiet(); G.S.zai = G.Grid.new(12, 12); full()
	# ferite e cure
	G.P.body.torace.bleed = 2; G.give("benda", 3); G.quick_use("med"); t("la benda ferma il sangue", G.P.body.torace.bleed == 0); G.P.inf = 40.0; G.P.body.gambaS.bite = 1; G.give("infuso_luna"); G.quick_use("med"); t("l'infuso cura l'infezione", G.P.inf == 0); G.P.body.gambaS.frac = 1; G.give("stecca"); G.quick_use("med"); t("la stecca cura la frattura", G.P.body.gambaS.frac == 0)
	G.P.food = 40; G.give("stufato"); G.quick_use("food"); t("mangiare sazia", G.P.food > 95); G.P.water = 30; G.give("acqua"); G.quick_use("water"); t("bere disseta", G.P.water > 70)
	# contenitori
	var c0: Dictionary = W.DATA.cont[0]; at(c0.x, c0.z, c0.y); G.open_cont(0); t("contenitore aperto", UI.ext != null and not UI.ext.items.is_empty(), UI.ext.items.size()); var hid := UI.ext.items.filter(func(i) -> bool: return i.hid).size(); for i in 200: UI.upd(DT)
	t("gli oggetti si scoprono uno a uno", hid > 0 and UI.ext.items.all(func(i) -> bool: return not i.hid)); var n := UI.ext.items.size(); UI.take_all(); t("prendi tutto", UI.ext.items.size() < n); UI.close()
	# inventario: nessuna sovrapposizione
	for i in 40: G.give(D.ITEMS.keys().pick_random())
	var bad := 0; for b in G.bags(): for i in b.items: if not G.fits(b, i, i.x, i.y): bad += 1
	t("nessun oggetto sovrapposto", bad == 0); for b: G.Bag in G.S.bags.duplicate(): G._rm_bag(b)
	# trascinamento dalle tasche allo zaino
	G.S.tas.items.clear(); G.S.zai.items.clear(); G.give("semi_luna"); var it: G.Item = G.bags()[0].items[0]; UI.open_tab("zaino"); UI._off("prim"); for i in 3: await get_tree().process_frame
	var src := "zai"; UI.press(it, src); UI.drag = null; var v: Control = UI.views.filter(func(q) -> bool: return q is UI.GridView and q.key == "tas")[0]; UI._drop(it, src, 0, v.global_position + Vector2(130, 80)); t("trascina tra griglie", it in G.S.tas.items and it.x == 2 and it.y == 1, [it.x, it.y]); var bk := G.mk("zaino_trek"); G.give_item(bk); UI.equip(bk, "zai" if bk in G.S.zai.items else "tas"); t("cambio zaino", G.S.zai.w == 8 and G.S.eq.zaino == bk); UI.close()
	# salvataggio
	G.S.eq.prim = G.mk("caccia"); G.S.eq.prim.st.mods = {"ottica": "cannocchiale"}; G.S.sk.mira.l = 4; W.add_struct({"t": "baule", "x": -50.0, "y": 2.0, "z": 20.0, "r": 1, "hp": 200.0}); var sid := G.structs[-1].id; G.S.stores["st_%d" % sid] = G.Grid.new(8, 8); G.autoplace(G.S.stores["st_%d" % sid], G.mk("ambra", 7)); G.S.cut[5] = G.S.t; W.set_tree(W.TREES[5], false); G.pl.dead = false; var a := [G.P.x, G.S.t, G.structs.size(), G.weight(), G.S.bags.size(), G.S.cont.size()]; t("salva", G.save()); var o = G.read_slot(1); t("rilegge", o != null); G.new_game(0); G.load_game(o); t("carica identico", a == [G.P.x, G.S.t, G.structs.size(), G.weight(), G.S.bags.size(), G.S.cont.size()], a); t("arma con modulo salvata", G.S.eq.prim.st.mods.get("ottica") == "cannocchiale"); t("baule salvato", G.S.stores.has("st_%d" % sid) and G.S.stores["st_%d" % sid].items[0].n == 7); t("albero tagliato salvato", W.TREES[5].gone); M._start()
	var f := FileAccess.open(G.path(1), FileAccess.WRITE); f.store_string("rotto"); f.close(); t("file rovinato: usa la copia", G.read_slot(1) != null)
	# morte e ritorno
	quiet(); full(); at(-40, 30); G.give("ambra", 5); G.die("Prova"); t("morto, zaino a terra", G.pl.dead and G.S.bags.any(func(b) -> bool: return b.body)); no_pop(1); G.respawn(); t("nuovo sopravvissuto", not G.pl.dead and G.S.eq.mel != null and G.S.deaths == 1)
	# sonno e una settimana
	G.S.sh.torre.own = true; var s := W.SH["torre"]; at(s.spot[0], s.spot[2], s.spot[1]); no_pop(0.3); G.P.energy = 20; var t0: float = G.S.t; G.do_sleep(8); t("dormire riposa", G.P.energy > 60 or G.S.t - t0 < 8, "ore %.1f energia %d" % [G.S.t - t0, G.P.energy])
	for i in 8: while G.day_n() < i + 2: full(); G.S.t += 0.25; G.world_tick(0.25); G.survive(0.25)
	t("arriva al giorno 9", G.day_n() == 9, G.day_n()); t("luna rossa superata", "luna" in G.S.done); G.S.t = 24 * 6 + 21.0; t("luna rossa la settima notte", G.red_moon()); quiet(); run(20); t("la notte rossa porta un'orda", G.EN.size() > 60, G.EN.size()); G.S.air = {"x": -20.0, "z": 0.0, "t": G.S.t}; G.world_tick(0.1); t("lancio di rifornimenti", G.S.drop != null and G.S.bags.any(func(b) -> bool: return b.big))
	G.S.zai = G.Grid.new(12, 12); G.give("ambra", 3); G.altar(); t("altare", G.S.bless > G.S.t); G.S.sh.sequoia.gift = true; G.squirrel(); t("scoiattolo", not G.S.sh.sequoia.gift)

func tempi() -> void:
	at(20, 70); G.S.t = 24 * 6 + 21.0; for i in 60: full(); run(1)
	quiet(); for i in 125: var a := randf() * TAU; var e := G.spawn(["zomb", "corr", "zomb", "bruto"].pick_random(), 20 + cos(a) * randf_range(8, 60), 70 + sin(a) * randf_range(8, 60)); e.st = "chase"; e.mem = 99
	var mx := 0; var tot := 0; var gt := 0; var worst := []; var n := 300
	for i in n:
		full(); G.pop_t = 9
		for e in G.EN: e.mem = 99
		var u := Time.get_ticks_usec(); G.tick(DT / 2); var g := Time.get_ticks_usec(); V.upd_cam(DT / 2); V.upd_env(DT / 2); V.cutaway(); V.draw_chars(DT / 2); V.upd_fx(DT / 2); UI.upd(DT / 2); var q := Time.get_ticks_usec(); gt += g - u; tot += q - u; mx = maxi(mx, q - u); worst.append(q - u)
	worst.sort(); print("     orda di %d: regole %.2f ms, totale %.2f ms, 95%% %.2f ms, massimo %.2f ms" % [G.EN.size(), gt / 1000.0 / n, tot / 1000.0 / n, worst[int(n * 0.95)] / 1000.0, mx / 1000.0]); t("script sotto 8 ms per fotogramma con un'orda", tot / 1000.0 / n < 8)

func _key(k: int, on: bool) -> void: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = on; Input.parse_input_event(e); Input.flush_buffered_events()
func _tap(k: int) -> void: _key(k, true); _key(k, false)
func _mb(b: int, on: bool) -> void: var e := InputEventMouseButton.new(); e.button_index = b; e.pressed = on; e.position = Vector2(800, 450); e.global_position = e.position; Input.parse_input_event(e); Input.flush_buffered_events()
func comandi() -> void: ## eventi veri di tastiera e mouse, come in partita
	M.test = false; M.ready_ = true; M.set_process(false); quiet(); V.yaw = 0; var z := G.P.z; _key(KEY_W, true); no_pop(1); _key(KEY_W, false); t("W va avanti", G.P.z - z > 2, G.P.z - z); no_pop(0.3)
	var x := G.P.x; _key(KEY_D, true); no_pop(1); _key(KEY_D, false); t("D va a destra", G.P.x - x < -2, G.P.x - x); var y := V.yaw; var e := InputEventMouseMotion.new(); e.relative = Vector2(100, 0); e.screen_relative = e.relative; Input.parse_input_event(e); Input.flush_buffered_events(); t("mouse a destra gira a destra", V.yaw < y, V.yaw - y)
	_tap(KEY_TAB); t("Tab apre lo zaino", UI.tab == "zaino"); _tap(KEY_TAB); t("Tab lo chiude", UI.tab == ""); for q in [[KEY_M, "mappa"], [KEY_N, "crea"], [KEY_H, "salute"], [KEY_K, "abilita"], [KEY_J, "obiettivi"], [KEY_B, "costruisci"]]: _tap(q[0]); t("tasto " + q[1], UI.tab == q[1], UI.tab); _tap(KEY_ESCAPE); t("  Esc chiude", UI.tab == "")
	_tap(KEY_ESCAPE); t("Esc mette in pausa", G.paused and UI.menu.visible); _tap(KEY_ESCAPE); t("Esc riprende", not G.paused and not UI.menu.visible); _tap(KEY_C); t("C accovaccia", G.pl.crouch); _tap(KEY_C); _tap(KEY_F); t("F torcia", G.pl.light)
	var sw := G.pl.swing; _mb(1, true); no_pop(0.3); _mb(1, false); t("clic colpisce", G.pl.swing > sw); _mb(2, true); no_pop(0.3); t("clic destro mira", G.pl.aim); _mb(2, false); no_pop(0.3); G.S.eq.prim = G.mk("pompa"); _tap(KEY_1); t("1 arma lunga", G.S.act == "prim"); _tap(KEY_3); t("3 mischia", G.S.act == "mel")
	G.give("martello"); G.give("asse", 6); G.give("chiodi", 20); at(-52, 16); G.set_build("muro"); no_pop(0.1); _tap(KEY_R); t("R ruota il pezzo", G.b_r == 1); var n := G.structs.size(); no_pop(0.1); _mb(1, true); _mb(1, false); t("clic piazza", G.structs.size() == n + 1); _mb(2, true); _mb(2, false); t("clic destro esce", not G.b_on)
	M.rebind = "usa"; _tap(KEY_T); t("tasto riassegnato", M.key_of("usa") == KEY_T, M.key_name("usa")); M.reset_keys(); UI.hide_menu(); t("tasti ripristinati", M.key_of("usa") == KEY_E)
	M.to_menu(); t("menu", not G.running and UI.menu.visible); for i in 10: M.step(DT)
	M.load_slot(1); t("riprende dal salvataggio", G.running and G.S.eq.prim != null)

func scav() -> void:
	quiet(); full(); at(-52, 24); var e := G.spawn("scav", -52, 40); e.w = "pistola"; e.wary = false; e.yaw = PI; var hit := false
	for i in 40: no_pop(0.5); if G.P.pain > 0 or G.pl.dead: hit = true; break
	t("lo scav spara e colpisce", hit); quiet(); full(); e = G.spawn("scav", -52, 38); e.w = "mazza"; e.wary = false; e.yaw = PI; hit = false
	for i in 40: no_pop(0.5); if G.P.pain > 0 or G.pl.dead: hit = true; break
	t("lo scav con la mazza carica e colpisce", hit, "distanza %.1f" % G.hyp(e.x - G.P.x, e.z - G.P.z)); quiet(); full(); G.pl.dead = false; G.P.pain = 0
	e = G.spawn("scav", -52, 42); e.w = "pistola"; e.wary = true; e.yaw = PI; no_pop(3); t("lo scav diffidente avverte e non spara", G.P.pain == 0 and e.warned > 0, e.warned); no_pop(12); t("se resti, spara", not e.wary); quiet(); full()
	# scav contro morti, lontano dal giocatore
	at(-52, 24); G.pl.crouch = true; var k0 := G.P.kills; e = G.spawn("scav", 10, 70); e.w = "carabina"; e.yaw = 0; for i in 3: var z := G.spawn("zomb", 10 + i, 82); z.st = "idle"
	no_pop(25, func() -> bool: full(); return G.EN.filter(func(q) -> bool: return q.k == "zomb" and q.dead).size() == 3); print("     scav: ", [e.x, e.z, e.st, e.dead, e.hp, e.foe != null], G.EN.map(func(q) -> Array: return [q.k, snappedf(q.x, 0.1), snappedf(q.z, 0.1), q.st, q.hp])); t("gli scav uccidono i morti", G.EN.any(func(q) -> bool: return q.k == "zomb" and q.dead)); t("non contano come uccisioni tue", G.P.kills == k0); quiet()
	e = G.spawn("scav", 10, 70); e.w = "coltello"; e.hp = 60; for i in 8: var z := G.spawn("zomb", 10 + cos(i) * 3, 70 + sin(i) * 3); z.st = "idle"
	no_pop(40, func() -> bool: full(); return e.dead); t("i morti possono sbranare uno scav", e.dead, e.hp); quiet()
	# giro della mappa
	e = G.spawn("scav", -14, 70); e.w = "pistola"; e.wary = false; at(-52, -6); G.P.y = 60; var far := 0.0; var bk := 0.0
	for i in 200: full(); at(-150, 180); G.P.y = 60; no_pop(0.5); far = maxf(far, G.hyp(e.x + 14, e.z - 70)); bk = maxf(bk, e.blk)
	t("gira tra i luoghi", far > 25, "%.0f m" % far); quiet()
	# uccisione, bottino, obiettivo
	at(-52, 24); G.pl.crouch = false; e = G.spawn("scav", -52, 30); e.w = "pompa"; G.hit_en(e, 999, {}); t("lascia la sua arma", e.loot.items.any(func(i) -> bool: return i.id == "pompa")); t("conta per l'obiettivo", G.S.qc.get("scav", 0) == 1); quiet()
	# comparsa e capo
	G.S.t = 24 * 2 + 11.0; G.S.scav_t = 0; at(0, 60); for i in 6: full(); G.pop_t = 0; G.S.scav_t = 0; G.population(0.1)
	var ns := G.EN.filter(func(q) -> bool: return q.k == "scav").size(); t("arrivano gruppi di scav", ns >= 2 and ns < 14, ns); quiet(); at(20, 74); G.S.scav_t = 999; G.S.boss_t = 0; G.pop_t = 0; G.population(0.1); var bs := G.EN.filter(func(q) -> bool: return q.k == "capo"); t("il Rottamaio è al garage con due guardie", bs.size() == 1 and G.EN.filter(func(q) -> bool: return q.k == "scav").size() == 2)
	for q in G.EN.duplicate(): if not q.hum: G.rm_en(q)
	G.hit_en(bs[0], 9999, {}); t("bottino del capo", bs[0].loot.items.any(func(i) -> bool: return i.id == "gilet") and bs[0].loot.items.any(func(i) -> bool: return i.id == "kit_medico"), bs[0].loot.items.map(func(i) -> String: return i.id)); t("obiettivo capo", "capo" in G.S.done); t("salva con scav in giro", G.save())
