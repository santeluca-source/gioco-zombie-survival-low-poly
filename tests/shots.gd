extends Node
## Scatta le schermate di controllo.
var out := ProjectSettings.globalize_path("res://build/prove/")
func shot(n: String, w := 6) -> void:
	for i in w: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(out + n + ".jpg", 0.85); print("foto ", n)
func at(x: float, z: float, yaw: float, t := 14.0, y := INF) -> void: G.P.x = x; G.P.z = z; G.P.y = W.ground(x, z) if y == INF else y; V.yaw = yaw; G.P.yaw = yaw; V.pitch = 0.12; G.S.t = t; V.cy = INF; V.c_d = 5.6; UI.big_t = 0; UI.cap_q.clear(); UI.cap_t = 0
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(out); var M := get_parent(); await get_tree().create_timer(0.6).timeout; UI.fade.modulate.a = 0; call(OS.get_cmdline_user_args()[2])
func end() -> void: print("fine"); get_tree().quit()
func mondo() -> void:
	await shot("00_menu", 6); get_parent().new_game(3, 1); await shot("01_inizio", 8)
	at(-28, 78, PI); await shot("02_torre", 8); at(-118, -60, PI); await shot("03_sequoia", 8); at(40, 60, 2.4); await shot("04_borgo", 8)
	at(-52, 24, 0.6, 22.5); G.pl.light = true; await shot("05_notte", 8); G.pl.light = false; at(150, -40, 1.7, 18.4); await shot("06_faro", 8); end()
func pannelli() -> void:
	get_parent().new_game(3, 1); at(-40, 40, 0.6, 12); G.S.eq.prim = G.mk("carabina", 1, {}); G.S.eq.prim.st.mods = {"ottica": "acog", "volata": "silenziatore", "sotto": "impugnatura", "calcio": "calcio_tattico"}; G.S.eq.prim.st.ammo = 30; G.S.act = "prim"; V.refresh_held(); G.give("c556", 60); G.give("asse", 8); G.give("laser"); G.give("pistola")
	UI.open_tab("zaino"); UI.sel = G.S.eq.prim; UI.sel_g = "eq:prim"; UI.draw(); await shot("10_zaino", 6); UI.mod_it = G.S.eq.prim; UI.draw(); await shot("11_officina", 6)
	for t in ["salute", "crea", "costruisci", "abilita", "mappa", "obiettivi"]: UI.open_tab(t); await shot("12_" + t, 4)
	G.S.sh.torre.own = true; UI.shelter("torre"); await shot("14_potenz", 4); UI.shop(); await shot("15_volpe", 4); UI.sleep_dlg(); await shot("15b_sonno", 4); UI.close()
	get_parent().pause(true); UI.settings(); await shot("16_impost", 4); UI.slots(true); await shot("18_spazi", 4); end()
func azione() -> void:
	get_parent().new_game(3, 1); at(-40, 40, 0.6, 15); G.S.eq.prim = G.mk("carabina"); G.S.eq.prim.st.ammo = 30; G.S.act = "prim"; V.refresh_held()
	for i in 34: var e := G.spawn(["zomb", "zomb", "corr", "bruto", "cort", "spora", "predone"][i % 7], -40 + randf_range(-7, 9), 40 + randf_range(5, 22)); e.yaw = PI; e.st = "idle"; e.mem = 9
	G.i_aim = true; await shot("20_mira", 10); G.i_aim = false; at(32, 70, -2.3, 20.2); for e in G.EN: e.x = 32 + randf_range(-14, -3); e.z = 70 + randf_range(-14, -3); e.st = "chase"; e.mem = 50; e.y = W.ground(e.x, e.z)
	G.P.body.torace.hp = 85; await shot("21_orda", 6); for e in G.EN.duplicate(): G.rm_en(e)
	at(-52, 20, 0.5, 16); G.S.rain = 0.9; G.S.rain_to = 0.9; G.S.cloud = 1; await shot("22_pioggia", 20); G.S.rain = 0.0; G.S.rain_to = 0.0; G.S.cloud = 0.3
	for q in [["pavimento", -60, 20], ["pavimento", -57, 20]]: W.add_struct({"t": q[0], "x": float(q[1]), "y": 2.4, "z": float(q[2]), "r": 0, "hp": 300.0})
	for q in [["muro", -60, 21.4, 0], ["muro_finestra", -57, 21.4, 0], ["muro_porta", -55.6, 20, 1], ["tetto", -60, 20, 0], ["fioriera", -52, 20, 0], ["pollaio", -52, 23, 0], ["banco", -57, 19.5, 0], ["lanterna", -58.5, 18, 0], ["palizzata", -60, 25, 0], ["spuntoni", -56, 25, 0], ["falo", -54, 16, 0], ["baule", -59, 20.6, 0]]: W.add_struct({"t": q[0], "x": float(q[1]), "y": 5.2 if q[0] == "tetto" else 2.4 if q[2] > 18.5 and q[1] < -55 else W.ground(q[1], q[2]), "z": float(q[2]), "r": q[3], "hp": 300.0})
	var f: W.St = G.structs.filter(func(s) -> bool: return s.t == "fioriera")[0]; for i in 4: f.st.p[i] = {"c": ["pomodoro", "cavolo", "carota", "fiordiluna"][i], "g": 1.0, "w": 90.0}
	W.plot_mesh(f); at(-55, 12, 0.0, 17.2); await shot("23_base", 8); G.give("martello"); G.give("asse", 16); G.give("chiodi", 40); at(-50, 12, 0.0, 12); G.set_build("muro"); await shot("24_costruisci", 8); end()
func interni() -> void:
	get_parent().new_game(3, 1)
	for id: String in ["torre", "sequoia", "faro"]:
		var s := W.SH[id]; G.S.sh[id].own = true; for u: Dictionary in D.SHELTERS[id].ups: G.S.sh[id].ups.append(u.id)
		W.build_shelter(id); for u in s.spawn: for o in s.spawn[u]: W.add_struct(o)
		at(s.x, s.z + s.R + 22, PI, 16.5); V.pitch = -0.15; await shot("30_%s_fuori" % id, 8); at(s.spot[0], s.spot[2], atan2(s.x - s.spot[0], s.z - s.spot[2]), 16.5, s.spot[1]); V.pitch = 0.35; await shot("31_%s_dentro" % id, 12)
	end()
func luoghi() -> void:
	get_parent().new_game(3, 1)
	at(-6, 57, PI, 13); V.pitch = 0.3; await shot("32_casa", 10); at(-44, -24, PI, 11); await shot("33_volpe", 6); at(66, -112, PI, 11); await shot("34_campo", 6); at(-30, -158, PI, 21.5); await shot("35_cerchio", 6); at(-118, 80, 0.5 + PI, 10); await shot("36_fattoria", 6); end()
func icone() -> void:
	get_parent().new_game(3, 1); G.S.eq.prim = G.mk("caccia"); G.S.eq.prim.st.mods = {"ottica": "cannocchiale", "volata": "silenziatore"}; UI.open_tab("zaino"); await shot("40_icone", 10); end()
func scav() -> void:
	get_parent().new_game(3, 1); G.pop_t = 999; at(-40, 40, 0.6, 15); V.dist = 4; var ws := ["pistola", "pompa", "carabina", "mazza", "caccia", "coltello"]
	for i in 6: var e := G.spawn("scav", -40 + 2.2 + i * 1.3, 40 + 6.5 - i * 0.8); e.w = ws[i]; e.yaw = PI + 0.6; e.wary = true; e.st = "shoot" if i % 2 == 0 else "idle"; e.search = 0.0 if i != 3 else 900.0
	var b := G.spawn("capo", -40 + 6.5, 40 + 8.0); b.yaw = PI + 0.6; G.i_aim = true; get_parent().set_process(false); V.pitch = 0.1
	G.pl.ads = 0; for i in 30: V.upd_cam(0.03)
	V.upd_env(0.03); V.draw_chars(0.03); G.talk(b, "warn"); UI.upd(0.02); await shot("50_scav", 6); end()
