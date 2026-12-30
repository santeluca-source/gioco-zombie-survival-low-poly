extends Node3D
## Avvio, impostazioni, comandi e ciclo principale.
const ACTS := [["avanti", "Avanti", KEY_W], ["indietro", "Indietro", KEY_S], ["sinistra", "Sinistra", KEY_A], ["destra", "Destra", KEY_D], ["corri", "Corri", KEY_SHIFT, JOY_BUTTON_LEFT_STICK], ["salta", "Salta", KEY_SPACE, JOY_BUTTON_A], ["accovacciati", "Accovacciati", KEY_C, JOY_BUTTON_B], ["usa", "Usa, raccogli", KEY_E, JOY_BUTTON_X], ["ricarica", "Ricarica, ruota", KEY_R, JOY_BUTTON_RIGHT_SHOULDER], ["torcia", "Torcia", KEY_F, JOY_BUTTON_RIGHT_STICK], ["arma1", "Arma lunga", KEY_1], ["arma2", "Pistola", KEY_2], ["arma3", "Mischia", KEY_3], ["cambia", "Cambia arma", KEY_G, JOY_BUTTON_LEFT_SHOULDER], ["cura", "Cura rapida", KEY_Q, JOY_BUTTON_DPAD_UP], ["mangia", "Mangia", KEY_Z, JOY_BUTTON_DPAD_LEFT], ["bevi", "Bevi", KEY_X, JOY_BUTTON_DPAD_RIGHT], ["zaino", "Zaino", KEY_TAB, JOY_BUTTON_Y], ["salute", "Salute", KEY_H], ["crea", "Creazione", KEY_N], ["costruisci", "Costruisci", KEY_B, JOY_BUTTON_DPAD_DOWN], ["abilita", "Abilità", KEY_K], ["mappa", "Mappa", KEY_M, JOY_BUTTON_BACK], ["obiettivi", "Obiettivi", KEY_J], ["alza", "Alza pezzo", KEY_EQUAL], ["abbassa", "Abbassa pezzo", KEY_MINUS]]
const CFG := {"win": 1, "vsync": true, "cap": 0, "quality": 2, "scale": 100.0, "fov": 72.0, "ink": true, "comic": true, "fps": false, "v0": 90.0, "v1": 70.0, "v2": 100.0, "v3": 80.0, "sens": 100.0, "psens": 100.0, "inv": false, "rumble": true}
var cfg: Dictionary = CFG.duplicate()
var rebind := ""
var save_t := 0.0
var ready_ := false
var test := false ## avvio per le prove automatiche: niente finestre a schermo intero né cattura del mouse
var click := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; UI.main = self; get_tree().auto_accept_quit = false; randomize(); test = OS.get_cmdline_user_args().has("--prova") and ResourceLoader.exists("res://tests/logic.gd")
	_keys(); _load_cfg(); var l := UI.lab("Preparo la foresta", 20, UI.DIM); l.set_anchors_and_offsets_preset(Control.PRESET_CENTER); UI.root.add_child(l); await get_tree().process_frame; await get_tree().process_frame
	W.load_assets(); W.build(self); V.setup(self); G.new_game(); apply(); V.refresh_held(); l.queue_free(); to_menu(); ready_ = true; create_tween().tween_property(UI.fade, "modulate:a", 0.0, 1.2)
	if test: var t: Node = load(OS.get_cmdline_user_args()[1]).new(); add_child(t)
func _notification(w: int) -> void:
	if w == NOTIFICATION_WM_CLOSE_REQUEST: quit()
	elif w == NOTIFICATION_APPLICATION_FOCUS_OUT and G.running and not G.paused and not G.pl.dead and not test and not UI.is_open(): pause(true)
func quit() -> void: G.save(); get_tree().quit()

# ---------- impostazioni ----------
func _keys(saved := {}) -> void:
	for a: Array in ACTS:
		if not InputMap.has_action(a[0]): InputMap.add_action(a[0], 0.3)
		InputMap.action_erase_events(a[0]); var e := InputEventKey.new(); e.physical_keycode = saved.get(a[0], a[2]); InputMap.action_add_event(a[0], e)
		if a.size() > 3: var j := InputEventJoypadButton.new(); j.button_index = a[3]; j.device = -1; InputMap.action_add_event(a[0], j)
func reset_keys() -> void: _keys(); apply()
func key_of(a: String) -> int: return InputMap.action_get_events(a)[0].physical_keycode
func key_name(a: String) -> String:
	var k := key_of(a) as Key; var n := {KEY_SPACE: "Spazio", KEY_SHIFT: "Maiusc", KEY_CTRL: "Ctrl", KEY_ENTER: "Invio", KEY_TAB: "Tab"}
	return n[k] if n.has(k) else OS.get_keycode_string(DisplayServer.keyboard_get_keycode_from_physical(k) if DisplayServer.get_name() != "headless" else k)
func _load_cfg() -> void:
	var f := ConfigFile.new(); if f.load("user://impostazioni.cfg") != OK: return
	for k: String in cfg: var v = f.get_value("gioco", k, cfg[k]); if typeof(v) == typeof(cfg[k]): cfg[k] = v
	var s := {}; for a: Array in ACTS: s[a[0]] = f.get_value("tasti", a[0], a[2])
	_keys(s)
func apply() -> void:
	var f := ConfigFile.new(); for k: String in cfg: f.set_value("gioco", k, cfg[k])
	for a: Array in ACTS: f.set_value("tasti", a[0], key_of(a[0]))
	f.save("user://impostazioni.cfg")
	if not test:
		var m := DisplayServer.WINDOW_MODE_FULLSCREEN if cfg.win else DisplayServer.WINDOW_MODE_WINDOWED; if DisplayServer.window_get_mode() != m and not (m == DisplayServer.WINDOW_MODE_WINDOWED and DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MAXIMIZED): DisplayServer.window_set_mode(m)
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if cfg.vsync else DisplayServer.VSYNC_DISABLED); Engine.max_fps = [0, 30, 60, 120, 144][cfg.cap]
	if V.env and V.get_meta("q", -1) != cfg.quality: V.set_quality(cfg.quality); V.set_meta("q", cfg.quality)
	get_viewport().scaling_3d_scale = cfg.scale / 100.0; V.base_fov = cfg.fov; V.pad_rumble = cfg.rumble; UI.comic = cfg.comic; UI.fps.visible = cfg.fps; if V.ink: V.ink.set_shader_parameter("ink", 0.8 if cfg.ink else 0.0)
	var i := 0; for b in ["Master", "Musica", "Effetti", "Ambiente"]: AudioServer.set_bus_volume_db(AudioServer.get_bus_index(b), linear_to_db(maxf(0.0001, cfg["v%d" % i] / 100.0))); i += 1

# ---------- stati ----------
func mouse() -> void: if not test: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if G.running and not G.paused and not UI.is_open() else Input.MOUSE_MODE_VISIBLE
func to_menu() -> void:
	if G.running: G.save()
	G.running = false; G.paused = true; get_tree().paused = false; UI.close(true); G.set_build(""); G.pl = G.Run.new(); G.S.t = 17.7 + floorf(G.S.t / 24) * 24; G.S.rain = 0.0; G.S.rain_to = 0.0; G.S.cloud = 0.4
	for e in G.EN.duplicate(): G.rm_en(e)
	var s := W.SH["sequoia"]; G.P.x = s.x; G.P.z = s.z + 9; G.P.y = s.y
	for i in 46: var a := randf_range(0.2, 2.9); var r := randf_range(9.5, 20); var e := G.spawn("bruto" if randf() < 0.08 else "zomb", s.x + cos(a) * r, s.z + sin(a) * r); e.yaw = atan2(s.x - e.x, s.z - e.z); e.st = "chase"; e.up = randf() < 0.7
	UI.show_menu(false); mouse()
func _start() -> void:
	for e in G.EN.duplicate(): G.rm_en(e)
	G.pl = G.Run.new(); V.yaw = G.P.yaw; V.pitch = 0.16; V.cy = INF; G.running = true; G.paused = false; G.pop_t = 0; V.held_key = "-"; V.refresh_held(); UI.close(true); UI.hide_menu(); UI.cap_q.clear(); save_t = 0; mouse()
func new_game(slot: int, diff: int) -> void:
	G.slot = slot; G.new_game(diff); _start(); UI.day(1); for t in ["Sono finiti i giorni normali. Ne è rimasto *uno alla volta*.", "La *torre d'acqua* è a pochi passi. A nord-ovest, l'albero più grande della foresta.", "*%s%s%s%s* muovi, *%s* interagisci, *%s* zaino, *%s* costruisci." % [key_name("avanti"), key_name("sinistra"), key_name("indietro"), key_name("destra"), key_name("usa"), key_name("zaino"), key_name("costruisci")], "Fanno rumore i passi, le porte, *gli spari*. Loro ascoltano."]: UI.caption(t)
	G.save()
func load_slot(n: int) -> void:
	var o = G.read_slot(n); if o == null: UI.say("Partita illeggibile"); return
	G.slot = n; G.load_game(o); _start()
func pause(on: bool) -> void:
	if not G.running or G.pl.dead: return
	G.paused = on; get_tree().paused = on
	if on: G.save(); UI.show_menu(true)
	else: UI.hide_menu()
	mouse()

# ---------- comandi ----------
func _input(e: InputEvent) -> void:
	if rebind != "":
		if e is InputEventKey and e.pressed:
			get_viewport().set_input_as_handled()
			if e.physical_keycode != KEY_ESCAPE:
				var s := {}; for a: Array in ACTS: s[a[0]] = key_of(a[0])
				for a: String in s: if s[a] == e.physical_keycode: s[a] = s[rebind] # scambio, così nessun comando resta senza tasto
				s[rebind] = e.physical_keycode; _keys(s); apply()
			rebind = ""; UI.keys()
		return
	if not ready_: return
	# gamepad nei pannelli: A fa clic
	if e is InputEventJoypadButton and e.button_index == JOY_BUTTON_A and UI.is_open(): var m := InputEventMouseButton.new(); m.button_index = MOUSE_BUTTON_LEFT; m.pressed = e.pressed; m.position = get_viewport().get_mouse_position(); m.global_position = m.position; Input.parse_input_event.call_deferred(m); get_viewport().set_input_as_handled(); return
	if e.is_echo(): return
	var esc: bool = e is InputEventKey and e.pressed and e.physical_keycode == KEY_ESCAPE; var st: bool = e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_START
	if not G.running: return
	if esc or st:
		get_viewport().set_input_as_handled()
		if G.pl.dead: return
		if G.paused: pause(false)
		elif UI.is_open(): UI.close()
		elif G.b_on: G.set_build("")
		else: pause(true)
		return
	if G.paused or G.pl.dead: return
	if UI.drag:
		if e.is_action_pressed("ricarica"): UI.rot_drag(); get_viewport().set_input_as_handled()
		return
	for t in ["zaino", "salute", "crea", "costruisci", "abilita", "mappa", "obiettivi"]:
		if e.is_action_pressed(t):
			get_viewport().set_input_as_handled()
			if t == "costruisci" and G.b_on: G.set_build("")
			elif UI.tab != "" and (UI.tab == t or t == "zaino") or UI.modal: UI.close()
			else: UI.ext = null; UI.open_tab(t)
			return
	if UI.is_open():
		if e.is_action_pressed("usa") or e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_B: UI.close(); get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseMotion: look(e.screen_relative * 0.0023 * cfg.sens / 100)
	elif e is InputEventMouseButton:
		if G.b_on:
			if e.pressed:
				match e.button_index:
					MOUSE_BUTTON_LEFT: G.place()
					MOUSE_BUTTON_RIGHT: G.set_build("")
					MOUSE_BUTTON_WHEEL_UP: G.level(1)
					MOUSE_BUTTON_WHEEL_DOWN: G.level(-1)
		elif e.button_index == MOUSE_BUTTON_LEFT: G.i_fire = e.pressed
		elif e.button_index == MOUSE_BUTTON_RIGHT: G.i_aim = e.pressed
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_UP: V.dist = maxf(2.6, V.dist * 0.89)
		elif e.pressed and e.button_index == MOUSE_BUTTON_WHEEL_DOWN: V.dist = minf(15, V.dist * 1.12)
	elif e.is_action_pressed("usa"): G.interact()
	elif e.is_action_pressed("ricarica"):
		if G.b_on: G.b_r = (G.b_r + 1) % 4
		else: G.reload()
	elif e.is_action_pressed("salta"): G.i_jump = true
	elif e.is_action_pressed("accovacciati"):
		if G.b_on and e is InputEventJoypadButton: G.set_build("")
		else: G.pl.crouch = not G.pl.crouch
	elif e.is_action_pressed("torcia"): G.pl.light = not G.pl.light; Snd.play("click")
	elif e.is_action_pressed("arma1"): G.set_act("prim")
	elif e.is_action_pressed("arma2"): G.set_act("sec")
	elif e.is_action_pressed("arma3"): G.set_act("mel")
	elif e.is_action_pressed("cambia"): G.cycle_act(1)
	elif e.is_action_pressed("cura"): G.quick_use("med")
	elif e.is_action_pressed("mangia"):
		if G.b_on: G.level(-1)
		else: G.quick_use("food")
	elif e.is_action_pressed("bevi"):
		if G.b_on: G.level(1)
		else: G.quick_use("water")
	elif e.is_action_pressed("alza"): G.level(1)
	elif e.is_action_pressed("abbassa"): G.level(-1)
func look(d: Vector2) -> void: var k := V.fov / V.base_fov; V.yaw = wrapf(V.yaw - d.x * k, -PI, PI); V.pitch = clampf(V.pitch + d.y * k * (-1 if cfg.inv else 1), -1.15, 1.25)
func _pad(dt: float) -> void:
	var L := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)); var R := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)); var tr := Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) > 0.5; var tl := Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT) > 0.4
	if UI.is_open():
		if L.length() > 0.2: get_viewport().warp_mouse(get_viewport().get_mouse_position() + L * L.length() * 900 * dt)
		return
	if L.length() > 0.2: G.i_mx = L.x; G.i_mz = -L.y
	if R.length() > 0.15: look(R * R.length() * 2.9 * dt * cfg.psens / 100)
	if G.b_on:
		if tr and not click: G.place()
	else:
		if tr != click: G.i_fire = tr
		if tl or has_meta("tl"): G.i_aim = tl
		if tl: set_meta("tl", 1)
		elif has_meta("tl"): remove_meta("tl")
	click = tr
func step(dt: float) -> void:
	if not G.running: V.menu_cam(dt); V.upd_env(dt); V.cutaway(); V.draw_chars(dt, false); V.upd_fx(dt); UI.upd(dt); return
	if G.paused: UI.upd(0.0); return
	if not test:
		var on := not UI.is_open() and not G.pl.dead
		G.i_mx = Input.get_axis("sinistra", "destra") if on else 0.0; G.i_mz = Input.get_axis("indietro", "avanti") if on else 0.0; G.i_run = on and Input.is_action_pressed("corri")
		if not Input.get_connected_joypads().is_empty(): _pad(dt)
	G.tick(dt); save_t += dt
	if save_t > 60: save_t = 0; G.save()
	V.upd_cam(dt); V.upd_env(dt); V.cutaway(); V.draw_chars(dt); V.upd_fx(dt); UI.upd(dt)
func _process(dt: float) -> void:
	if not ready_: return
	if cfg.fps: UI.fps.text = "%d fps" % Engine.get_frames_per_second()
	step(minf(dt, 0.1))
