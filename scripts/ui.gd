extends CanvasLayer
## Interfaccia: HUD, pannelli, inventario a griglia, officina, mappa, finestre, menu.
const INK := Color("12100e"); const PAN := Color(0.075, 0.066, 0.058, 0.94); const PAN2 := Color(0.13, 0.115, 0.1, 0.95); const LINE := Color(0.95, 0.88, 0.74, 0.14); const TXT := Color("f2e8d5"); const DIM := Color("b3a792"); const ACC := Color("e0a13a"); const RED := Color("e2583c"); const GRN := Color("93b95a")
const CS := 50
var ext: G.Grid = null
var ext_n := ""
var tab := ""
var modal := false
var sel: G.Item = null
var sel_g := ""
var mod_it: G.Item = null
var fb: FontVariation; var fm: FontVariation; var fr: FontVariation
var theme: Theme
var hud: Hud; var root: Control; var panel: PanelContainer; var tabs: HBoxContainer; var body: MarginContainer; var dlg: CenterContainer; var dlg_box: VBoxContainer; var over: Over; var menu: Control; var menu_box: VBoxContainer; var menu_r: MarginContainer; var logo: Control
var cap: RichTextLabel; var logv: VBoxContainer; var big: Label; var fade: ColorRect; var info_box: VBoxContainer; var fps: Label
var cap_q: Array[String] = []; var cap_t := 0.0
var fl: Array[Dictionary] = []
var views: Array[Control] = []
var drag: G.Item = null; var drag_g := ""; var drag_r := 0; var drag_on := false; var drag_p := Vector2.ZERO
var rev_t := 0.0; var map_tex: Texture2D
var icons: Dictionary = {}; var big_t := 0.0; var log_t: Array = []
var wv: SubViewport; var wpiv: Node3D; var wspin := true
var main: Node ## scripts/main.gd
var comic := true

class Over extends Control:
	func _draw() -> void:
		if UI.drag and UI.drag_on:
			var i := UI.drag; var d := i.d(); var r := UI.drag_r; var w: int = (d.h if r else d.w) * CS; var h: int = (d.w if r else d.h) * CS; UI.draw_item(self, i, Rect2(get_local_mouse_position() - Vector2(CS, CS) / 2, Vector2(w, h)), r, Color(1, 1, 1, 0.85))
class GridView extends Control:
	var c: G.Grid; var key: String
	func _init(g: G.Grid, k: String) -> void: c = g; key = k; custom_minimum_size = Vector2(g.w, g.h) * CS; size_flags_horizontal = SIZE_SHRINK_BEGIN; size_flags_vertical = SIZE_SHRINK_BEGIN
	func at(p: Vector2) -> G.Item:
		var x := int(p.x / CS); var y := int(p.y / CS)
		for i in c.items: if x >= i.x and x < i.x + i.w() and y >= i.y and y < i.y + i.h(): return i
		return null
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, custom_minimum_size), Color(0, 0, 0, 0.34))
		for x in c.w + 1: draw_line(Vector2(x * CS, 0), Vector2(x * CS, c.h * CS), LINE)
		for y in c.h + 1: draw_line(Vector2(0, y * CS), Vector2(c.w * CS, y * CS), LINE)
		for i in c.items:
			var r := Rect2(Vector2(i.x, i.y) * CS, Vector2(i.w(), i.h()) * CS).grow(-1.5)
			if i.hid: draw_rect(r, Color(0.2, 0.18, 0.16, 0.9)); draw_string(UI.fb, r.get_center() + Vector2(-14, 8), "?", HORIZONTAL_ALIGNMENT_CENTER, 28, 22, DIM); continue
			if i == UI.drag and UI.drag_on: continue
			var hov := r.has_point(get_local_mouse_position()); draw_rect(r, UI.cat_col(i.d().c, 0.34 if hov else 0.2))
			if UI.sel == i: draw_rect(r, ACC, false, 2)
			UI.draw_item(self, i, r, i.r)
		if UI.drag and UI.drag_on and get_global_rect().has_point(get_global_mouse_position()):
			var p := get_local_mouse_position(); var x := int(p.x / CS); var y := int(p.y / CS); var d := UI.drag.d(); var w: int = d.h if UI.drag_r else d.w; var h: int = d.w if UI.drag_r else d.h; draw_rect(Rect2(x * CS, y * CS, mini(w, c.w - x) * CS, mini(h, c.h - y) * CS), Color(GRN if G.fits(c, UI.drag, x, y, UI.drag_r) else RED, 0.35))
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseMotion: queue_redraw()
		if e is InputEventMouseButton and e.pressed:
			var i := at(e.position)
			if i == null or i.hid: return
			if e.button_index == MOUSE_BUTTON_LEFT:
				if e.double_click or e.ctrl_pressed: UI.quick(i, key)
				else: UI.press(i, key)
			elif e.button_index == MOUSE_BUTTON_RIGHT: UI.quick(i, key)
			accept_event()
	func _get_tooltip(p: Vector2) -> String: var i := at(p); return "" if i == null else "Non ancora esaminato" if i.hid else i.d().n
class SlotView extends Control:
	var key: String; var n: String
	func _init(k: String, name_: String, s: Vector2) -> void: key = k; n = name_; custom_minimum_size = s
	func _draw() -> void:
		var i: G.Item = G.S.eq[key]; var r := Rect2(Vector2.ZERO, size); draw_rect(r, Color(0, 0, 0, 0.34)); draw_rect(r, ACC if i and UI.sel == i else LINE, false, 2 if i and UI.sel == i else 1)
		if i and not (UI.drag == i and UI.drag_on): UI.draw_item(self, i, r.grow_individual(-6, -20, -6, -6), 0)
		draw_string(UI.fm, Vector2(8, 16), n, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, DIM)
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and G.S.eq[key]: UI.press(G.S.eq[key], "eq:" + key); accept_event()
class DropView extends Control:
	func _init() -> void: custom_minimum_size = Vector2(400, 200)
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.25)); draw_rect(Rect2(Vector2.ZERO, size), LINE, false, 1); draw_string(UI.fm, Vector2(0, size.y / 2 + 5), "Trascina qui per lasciare a terra", HORIZONTAL_ALIGNMENT_CENTER, size.x, 15, DIM)
class MapView extends Control:
	var z := 1.0; var o := Vector2.ZERO; var dr := false
	func _init() -> void: custom_minimum_size = Vector2(700, 660); size_flags_horizontal = SIZE_EXPAND_FILL; size_flags_vertical = SIZE_EXPAND_FILL; clip_contents = true
	func px(x: float, y: float) -> Vector2: var s := minf(size.x, size.y) * z; return size / 2 + o + Vector2(x, y) / 480.0 * s
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton:
			if e.button_index == MOUSE_BUTTON_LEFT: dr = e.pressed
			elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: var z0 := z; z = clampf(z * (1.2 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 0.83), 1, 5); o = (o - (e.position - size / 2)) * z / z0 + e.position - size / 2; lim(); accept_event()
		elif e is InputEventMouseMotion and dr: o += e.relative; lim()
	func lim() -> void: var m := size * (z - 1) / 2 + Vector2(1, 1) * 40 * (z - 1); o = o.clamp(-m, m); queue_redraw()
	func mk(x: float, y: float, n: String, c: Color, r := 7.0) -> void:
		var p := px(x, y); draw_circle(p, r + 2, INK); draw_circle(p, r, c); draw_string_outline(UI.fb, p + Vector2(-100, -13), n, HORIZONTAL_ALIGNMENT_CENTER, 200, 14, 6, INK); draw_string(UI.fb, p + Vector2(-100, -13), n, HORIZONTAL_ALIGNMENT_CENTER, 200, 14, TXT)
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("4d7078")); var a := px(-240, -240); draw_texture_rect(UI.map_tex, Rect2(a, px(240, 240) - a), false, Color(0.93, 0.89, 0.82))
		for id: String in D.SHELTERS: var s: Dictionary = D.SHELTERS[id]; mk(s.x, s.z, s.n, GRN if G.S.sh[id].own else ACC, 8)
		mk(70, -130, "Campo militare", RED); mk(-130, 75, "Fattoria", Color("c98434")); mk(-44, -28, "La Volpe", Color("e06a24")); mk(-30, -172, "Cerchio di pietre", Color("7fd8cc")); mk(62, 32, "Market", Color("c25a40"), 4); mk(20, 32, "Polizia", Color("5b86b5"), 4); mk(20, 117, "Clinica", Color("4e9c74"), 4); mk(62, 117, "Garage", Color("c98434"), 4)
		if G.S.drop != null: mk(G.S.drop.x, G.S.drop.z, "Rifornimenti", RED, 9)
		for b: G.Bag in G.S.bags: if b.body: mk(b.x, b.z, "Il tuo zaino", Color("5b86b5"), 6)
		var p := px(G.P.x, G.P.z); var t := Transform2D(-V.yaw + PI, p); draw_colored_polygon(t * PackedVector2Array([Vector2(0, -16), Vector2(10, 11), Vector2(0, 5), Vector2(-10, 11)]), INK); draw_colored_polygon(t * PackedVector2Array([Vector2(0, -12), Vector2(7, 8), Vector2(0, 3), Vector2(-7, 8)]), Color.WHITE)
class Hud extends Control:
	var slow := 0.0; var mood: Array = []; var quest := ""; var ammo := 0
	func bar(x: float, y: float, w: float, v: float, c: Color, n: String) -> void:
		draw_string_outline(UI.fm, Vector2(x, y + 9), n, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 4, Color(INK, 0.8)); draw_string(UI.fm, Vector2(x, y + 9), n, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, RED if v < 22 else TXT); draw_rect(Rect2(x + 66, y, w, 9), Color(INK, 0.7)); draw_rect(Rect2(x + 67, y + 1, (w - 2) * v / 100, 7), RED if v < 22 else c)
	func txt(p: Vector2, t: String, s: int, c := TXT, f: Font = null, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0) -> void:
		if f == null: f = UI.fb
		draw_string_outline(f, p, t, al, w, s, 6, Color(INK, 0.75)); draw_string(f, p, t, al, w, s, c)
	func _draw() -> void:
		var P := G.P; var p := G.pl; var sz := size
		for f in UI.fl: # scritte nel mondo
			var wp: Vector3 = f.p + Vector3(0, (1 - f.t / f.m) * 0.5, 0)
			if V.cam.is_position_behind(wp): continue
			var q := V.cam.unproject_position(wp); var k: float = 1 - f.t / f.m; var s := int(f.s * (k / 0.12 if k < 0.12 else 1.0)); if s < 4: continue
			draw_set_transform(q, f.r); var c: Color = f.c; c.a = minf(1, f.t * 4); draw_string_outline(UI.fb, Vector2(-200, 0), f.x, HORIZONTAL_ALIGNMENT_CENTER, 400, s, 8, Color(INK, c.a)); draw_string(UI.fb, Vector2(-200, 0), f.x, HORIZONTAL_ALIGNMENT_CENTER, 400, s, c); draw_set_transform(Vector2.ZERO)
		var w: G.Item = G.act_w(); var gun := G.is_gun(w); var c := sz / 2
		if not UI.is_open() and not p.fp and not p.dead and not G.b_on:
			if gun:
				var W0 := G.wst(w); var s: float = 6 + (W0.spread * 160 if p.aim else W0.spread * 600 * W0.hip) + p.recoil * 9 + p.spd * 1.8
				for d: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: draw_line(c + d * s, c + d * (s + 10), Color(INK, 0.7), 5); draw_line(c + d * (s + 1), c + d * (s + 9), TXT, 2)
			draw_circle(c, 3, Color(INK, 0.7)); draw_circle(c, 1.8, TXT)
		if p.hm > 0:
			for d: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]: draw_line(c + d * 9, c + d * 17, RED if p.hm > 1 else TXT, 2.5)
		if UI.is_open(): return
		# bussola
		var cx := sz.x / 2; var put := func(a: float, t: String, col: Color, y: float, s: int) -> void:
			var d := G.ad(V.yaw, a)
			if absf(d) < 1.05: col.a = 1 - absf(d) / 1.1; draw_string_outline(UI.fb, Vector2(cx + d * 260 - 100, y), t, HORIZONTAL_ALIGNMENT_CENTER, 200, s, 6, Color(INK, col.a * 0.8)); draw_string(UI.fb, Vector2(cx + d * 260 - 100, y), t, HORIZONTAL_ALIGNMENT_CENTER, 200, s, col)
		for i in 24: var d := G.ad(V.yaw, i * PI / 12); if absf(d) < 1.05: draw_line(Vector2(cx + d * 260, 18), Vector2(cx + d * 260, 26 if i % 6 else 18), Color(TXT, 0.5 - absf(d) * 0.45), 2)
		for q in [[PI, "N"], [PI / 2, "E"], [0.0, "S"], [-PI / 2, "O"]]: put.call(q[0], q[1], TXT, 34, 20)
		var mk := func(X: float, Z: float, n: String, col: Color) -> void: var d := G.hyp(X - P.x, Z - P.z); if d > 12: put.call(atan2(X - P.x, Z - P.z), "%s %d m" % [n, d], col, 56, 13)
		var own := false; var nr := ""; var nd := INF
		for id: String in D.SHELTERS:
			var s: Dictionary = D.SHELTERS[id]; var d := G.hyp(s.x - P.x, s.z - P.z)
			if G.S.sh[id].own: own = true; mk.call(s.x, s.z, s.n, GRN)
			if d < nd: nd = d; nr = id
		if not own: mk.call(D.SHELTERS[nr].x, D.SHELTERS[nr].z, D.SHELTERS[nr].n, ACC)
		if G.S.drop != null: mk.call(G.S.drop.x, G.S.drop.z, "Rifornimenti", RED)
		# tempo e obiettivo
		var rm := G.red_moon(); txt(Vector2(28, 44), "Giorno %d" % G.day_n(), 24, RED if rm else TXT); txt(Vector2(28, 66), UI.clock() + "  " + ("pioggia" if G.S.rain > 0.15 else "luna rossa" if rm else "notte" if G.is_night() else "coperto" if G.S.cloud > 0.6 else "sereno"), 15, DIM, UI.fm)
		if quest != "": txt(Vector2(28, 96), quest, 15, ACC, UI.fm)
		# corpo e bisogni
		var y := sz.y - 128; UI.draw_body(self, Vector2(28, y), 1.0); bar(104, y + 32, 120, P.food, Color("d18a34"), "Fame"); bar(104, y + 50, 120, P.water, Color("5aa0c4"), "Sete"); bar(104, y + 68, 120, P.energy, Color("9486c6"), "Riposo"); bar(104, y + 86, 120, P.stam, Color("c9c19c"), "Fiato")
		var my := y - 12
		for m: Array in mood: txt(Vector2(28, my), m[0], 15, m[1], UI.fm); my -= 21
		# arma
		if w:
			var ic := UI.icon(w); var ts := ic.get_size(); var k := minf(190 / ts.x, 80 / ts.y); var r := Rect2(sz - Vector2(28, 62) - ts * k, ts * k); draw_texture_rect(ic, Rect2(r.position + Vector2(2, 3), r.size), false, Color(0, 0, 0, 0.5)); draw_texture_rect(ic, r, false)
			if gun: txt(Vector2(sz.x - 228, sz.y - 28), "%d" % w.st.ammo, 30, RED if w.st.ammo == 0 else TXT, null, HORIZONTAL_ALIGNMENT_RIGHT, 140); txt(Vector2(sz.x - 82, sz.y - 28), "/ %d" % ammo, 17, DIM)
			else: txt(Vector2(sz.x - 328, sz.y - 28), w.d().n, 17, TXT, null, HORIZONTAL_ALIGNMENT_RIGHT, 300)
			if gun and p.jam: txt(Vector2(sz.x - 328, sz.y - 160), "INCEPPATA", 18, RED, null, HORIZONTAL_ALIGNMENT_RIGHT, 300)
			if w.st.has("dur"): draw_rect(Rect2(sz.x - 188, sz.y - 20, 160, 3), Color(INK, 0.7)); draw_rect(Rect2(sz.x - 188, sz.y - 20, 1.6 * w.st.dur, 3), UI.hp_col(w.st.dur / 100))
		else: txt(Vector2(sz.x - 328, sz.y - 28), "A mani nude", 17, DIM, null, HORIZONTAL_ALIGNMENT_RIGHT, 300)
		# azione disponibile
		var t := ""; var key := ""
		if G.b_on:
			if G.b_t == "rimuovi": t = "Smonta: " + D.STRUCTS[G.b_sel.t].n if G.b_sel else "Avvicinati a una struttura da smontare"
			else: t = D.STRUCTS[G.b_t].n + ("" if G.b_ok and G.b_pay else ": materiali o martello mancanti" if G.b_ok else ": qui non ci sta")
			txt(Vector2(0, sz.y - 60), "%s piazza   %s ruota   Rotella altezza   Clic destro esci" % ["Clic", UI.main.key_name("ricarica")], 13, DIM, UI.fm, HORIZONTAL_ALIGNMENT_CENTER, sz.x)
		elif p.ladder != null: t = "Avanti: sali. Indietro: scendi"
		elif G.near_txt != "" and not p.dead: t = G.near_txt; key = UI.main.key_name("usa")
		if t != "":
			var tw := UI.fm.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x; var kw := UI.fb.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 18 if key != "" else 0.0; var x := sz.x / 2 - (tw + kw + 10) / 2; var yy := sz.y - 96
			draw_style_box(UI.sb_prompt, Rect2(x - 14, yy - 25, tw + kw + 38, 38))
			if key != "": draw_rect(Rect2(x, yy - 18, kw, 24), ACC); draw_string(UI.fb, Vector2(x, yy), key, HORIZONTAL_ALIGNMENT_CENTER, kw, 15, INK)
			draw_string(UI.fm, Vector2(x + kw + 10, yy + 1), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, TXT)
		if p.rel > 0: draw_arc(c, 26, -PI / 2, -PI / 2 + TAU * (1 - p.rel / p.rel_m), 40, ACC, 4, true)

var sb_prompt := StyleBoxFlat.new()
func sb(c: Color, m := 10.0, border := LINE, bw := 1, rad := 3) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = c; s.border_color = border; s.set_border_width_all(bw); s.set_corner_radius_all(rad); s.set_content_margin_all(m); return s
func font(w: int) -> FontVariation: var f := FontVariation.new(); f.base_font = load("res://assets/Montserrat.ttf"); f.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): w}; return f
func _ready() -> void:
	layer = 5; process_mode = Node.PROCESS_MODE_ALWAYS; fb = font(750); fm = font(600); fr = font(480); sb_prompt = sb(Color(PAN, 0.78), 0); map_tex = load("res://assets/map.png")
	theme = Theme.new(); theme.default_font = fr; theme.default_font_size = 16
	for t in ["Button", "OptionButton", "CheckButton"]:
		theme.set_stylebox("normal", t, sb(PAN2, 10)); theme.set_stylebox("hover", t, sb(Color("3a3025"), 10, ACC)); theme.set_stylebox("pressed", t, sb(Color("4b3a22"), 10, ACC)); theme.set_stylebox("disabled", t, sb(Color(0.1, 0.09, 0.08, 0.7), 10)); theme.set_stylebox("focus", t, sb(Color(0, 0, 0, 0), 10, ACC, 2)); theme.set_color("font_color", t, TXT); theme.set_color("font_hover_color", t, Color.WHITE); theme.set_color("font_pressed_color", t, ACC); theme.set_color("font_disabled_color", t, Color(DIM, 0.5)); theme.set_color("font_focus_color", t, TXT); theme.set_font("font", t, fm)
	theme.set_color("font_color", "Label", TXT); theme.set_color("default_color", "RichTextLabel", TXT); theme.set_font("bold_font", "RichTextLabel", fb); theme.set_font("normal_font", "RichTextLabel", fr)
	theme.set_stylebox("panel", "TooltipPanel", sb(PAN, 8)); theme.set_color("font_color", "TooltipLabel", TXT); theme.set_stylebox("panel", "PopupMenu", sb(PAN2, 6)); theme.set_stylebox("slider", "HSlider", sb(Color(0, 0, 0, 0.5), 3, LINE)); theme.set_stylebox("grabber_area", "HSlider", sb(ACC, 3)); theme.set_stylebox("grabber_area_highlight", "HSlider", sb(ACC, 3))
	theme.set_stylebox("scroll", "VScrollBar", sb(Color(0, 0, 0, 0.25), 4, Color(0, 0, 0, 0))); theme.set_stylebox("grabber", "VScrollBar", sb(Color(0.6, 0.54, 0.44, 0.5), 4, Color(0, 0, 0, 0)))
	root = Control.new(); root.set_anchors_preset(Control.PRESET_FULL_RECT); root.theme = theme; root.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(root)
	hud = Hud.new(); full(hud); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.visible = false
	logv = VBoxContainer.new(); logv.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); logv.offset_left = -460; logv.offset_right = -28; logv.offset_top = 30; logv.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(logv)
	cap = rich("", 21); cap.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); cap.offset_left = -430; cap.offset_right = 430; cap.offset_top = -218; cap.offset_bottom = -146; cap.add_theme_constant_override("outline_size", 8); cap.add_theme_color_override("font_outline_color", Color(INK, 0.85)); cap.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM; cap.fit_content = false; cap.modulate.a = 0; root.add_child(cap)
	big = lab("", 84, TXT, fb); big.set_anchors_preset(Control.PRESET_HCENTER_WIDE); big.anchor_top = 0.3; big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; big.add_theme_constant_override("outline_size", 14); big.add_theme_color_override("font_outline_color", Color(INK, 0.8)); big.modulate.a = 0; big.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(big)
	panel = PanelContainer.new(); panel.set_anchors_preset(Control.PRESET_FULL_RECT); panel.offset_left = 60; panel.offset_right = -60; panel.offset_top = 36; panel.offset_bottom = -36; panel.add_theme_stylebox_override("panel", sb(PAN, 0, LINE, 1, 4)); panel.visible = false; root.add_child(panel)
	var pv := VBoxContainer.new(); pv.add_theme_constant_override("separation", 0); panel.add_child(pv); tabs = HBoxContainer.new(); tabs.add_theme_constant_override("separation", 0); pv.add_child(tabs); body = MarginContainer.new(); body.size_flags_vertical = Control.SIZE_EXPAND_FILL; for m in ["left", "right", "top", "bottom"]: body.add_theme_constant_override("margin_" + m, 22)
	pv.add_child(body)
	dlg = CenterContainer.new(); full(dlg); dlg.visible = false; var dp := PanelContainer.new(); dp.add_theme_stylebox_override("panel", sb(PAN, 30, LINE, 1, 4)); dp.custom_minimum_size.x = 860; dlg.add_child(dp); dlg_box = vb(14); dp.add_child(dlg_box)
	menu = Control.new(); full(menu); var gr := TextureRect.new(); var gt := GradientTexture2D.new(); var g := Gradient.new(); g.set_color(0, Color(0.03, 0.025, 0.02, 0.93)); g.set_color(1, Color(0.03, 0.025, 0.02, 0)); g.set_offset(0, 0.12); g.set_offset(1, 0.62); gt.gradient = g; gr.texture = gt; gr.set_anchors_preset(Control.PRESET_FULL_RECT); gr.mouse_filter = Control.MOUSE_FILTER_IGNORE; menu.add_child(gr)
	menu_box = vb(10); menu_box.set_anchors_preset(Control.PRESET_LEFT_WIDE); menu_box.offset_left = 90; menu_box.offset_right = 430; menu_box.alignment = BoxContainer.ALIGNMENT_CENTER; menu.add_child(menu_box)
	menu_r = MarginContainer.new(); menu_r.set_anchors_preset(Control.PRESET_FULL_RECT); menu_r.offset_left = 500; menu_r.offset_right = -70; menu_r.offset_top = 60; menu_r.offset_bottom = -60; menu_r.mouse_filter = Control.MOUSE_FILTER_IGNORE; menu.add_child(menu_r); menu.visible = false
	over = Over.new(); full(over); over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade = ColorRect.new(); full(fade); fade.color = Color(0.02, 0.015, 0.012); fade.modulate.a = 1; fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fps = lab("", 13, DIM); fps.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT); fps.offset_left = 8; fps.offset_top = -20; fps.visible = false; root.add_child(fps)
	_workshop_view()
func full(c: Control) -> void: c.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_child(c)
func lab(t: String, s := 16, c := TXT, f: Font = null, wrap := false) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", s); l.add_theme_color_override("font_color", c); if f: l.add_theme_font_override("font", f)
	if wrap: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l
func h2(t: String) -> Label: return lab(t, 28, TXT, fb)
func h3(t: String) -> Label: return lab(t, 17, ACC, fb)
func hl(t: String) -> String:
	var a := t.replace("[", "[lb]").split("*"); var o := ""
	for i in a.size(): o += a[i] if i % 2 == 0 else "[color=#e9b357][b]" + a[i] + "[/b][/color]"
	return o
func rich(t: String, s := 16, center := true) -> RichTextLabel:
	var r := RichTextLabel.new(); r.bbcode_enabled = true; r.fit_content = true; r.scroll_active = false; r.mouse_filter = Control.MOUSE_FILTER_IGNORE; r.add_theme_font_size_override("normal_font_size", s); r.add_theme_font_size_override("bold_font_size", s); r.text = t
	if center: r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return r
func vb(s := 8) -> VBoxContainer: var v := VBoxContainer.new(); v.add_theme_constant_override("separation", s); return v
func hb(s := 8) -> HBoxContainer: var v := HBoxContainer.new(); v.add_theme_constant_override("separation", s); return v
func btn(t: String, cb: Callable, pri := false) -> Button:
	var b := Button.new(); b.text = t; b.pressed.connect(func() -> void: Snd.play("click", 0.5); cb.call())
	if pri: b.add_theme_stylebox_override("normal", sb(ACC, 10, ACC)); b.add_theme_stylebox_override("hover", sb(Color("f2b952"), 10, TXT)); b.add_theme_color_override("font_color", INK); b.add_theme_color_override("font_hover_color", INK); b.add_theme_color_override("font_focus_color", INK)
	return b
func scroll(c: Control) -> ScrollContainer: var s := ScrollContainer.new(); s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s.size_flags_vertical = Control.SIZE_EXPAND_FILL; c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s.add_child(c); return s
func meter(n: String, v: float, c: Color, t := "", w := 150) -> HBoxContainer:
	var h := hb(12); var l := lab(n, 15); l.custom_minimum_size.x = w; h.add_child(l); var p := ProgressBar.new(); p.show_percentage = false; p.value = v; p.custom_minimum_size.y = 12; p.size_flags_horizontal = Control.SIZE_EXPAND_FILL; p.size_flags_vertical = Control.SIZE_SHRINK_CENTER; p.add_theme_stylebox_override("background", sb(Color(0, 0, 0, 0.45), 0, LINE, 1, 2)); p.add_theme_stylebox_override("fill", sb(c, 0, c, 0, 2)); h.add_child(p); var q := lab(t if t != "" else "%d" % roundi(v), 15, TXT, fm); q.custom_minimum_size.x = 74; q.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; h.add_child(q); return h
func card(tex: Texture2D, title: String, sub: String, bb: String, dim: bool, cb: Callable) -> Button:
	var b := btn("", cb); b.custom_minimum_size = Vector2(300, 92); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.clip_contents = true; var h := hb(12); h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 10); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(h)
	if tex: var t := TextureRect.new(); t.texture = tex; t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.custom_minimum_size = Vector2(68, 68); t.mouse_filter = Control.MOUSE_FILTER_IGNORE; h.add_child(t)
	var v := vb(2); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; v.mouse_filter = Control.MOUSE_FILTER_IGNORE; h.add_child(v); v.add_child(lab(title, 16, TXT, fb))
	if sub != "": var s := lab(sub, 12, DIM, null, true); v.add_child(s)
	if bb != "": v.add_child(rich(bb, 13, false))
	if dim: h.modulate.a = 0.55
	h.sort_children.connect(func() -> void: b.set_deferred("custom_minimum_size", Vector2(300, maxf(92, v.get_combined_minimum_size().y + 20)))); return b
func cards(n := 3) -> GridContainer: var g := GridContainer.new(); g.columns = n; g.add_theme_constant_override("h_separation", 10); g.add_theme_constant_override("v_separation", 10); return g
func clear(n: Node) -> void: for c in n.get_children(): n.remove_child(c); c.queue_free()
func hp_col(k: float) -> Color: return Color("86a854") if k > 0.75 else Color("d9ae42") if k > 0.45 else Color("cf7430") if k > 0.15 else Color("b1301f")
func cat_col(c: String, a: float) -> Color: return Color({"cibo": Color("c98434"), "medicina": Color("5f9e6e"), "arma": Color("b3523a"), "munizioni": Color("a88a3a"), "modulo": Color("5b86b5"), "arcano": Color("9a6ab8"), "semi": Color("7fa04e"), "vestiario": Color("6f7f8c")}.get(c, Color("8c8478")), a)
func draw_body(ci: Control, o: Vector2, k: float) -> void:
	var b := G.P.body; var f := func(p: String, r: Rect2) -> void:
		var q: Dictionary = b[p]; var s := StyleBoxFlat.new(); s.bg_color = hp_col(q.hp / D.PARTS[p][1]); s.set_corner_radius_all(int(6 * k)); s.set_border_width_all(2); s.border_color = Color("ff4a30") if q.bleed else Color.WHITE if q.frac else Color(INK, 0.9); ci.draw_style_box(s, Rect2(o + r.position * k, r.size * k))
	f.call("testa", Rect2(21, 2, 18, 20)); f.call("torace", Rect2(17, 25, 26, 36)); f.call("braccioD", Rect2(5, 26, 10, 36)); f.call("braccioS", Rect2(45, 26, 10, 36)); f.call("gambaD", Rect2(17, 64, 12, 42)); f.call("gambaS", Rect2(31, 64, 12, 42))

# ---------- icone ----------
func icon(i: G.Item) -> Texture2D:
	if i.st.get("mods", {}).is_empty(): return icon_id(i.id)
	var k := i.id + str(i.st.mods)
	if not icons.has(k): icons[k] = _shot(i)
	return icons[k]
func icon_id(id: String) -> Texture2D:
	if not icons.has(id): icons[id] = load("res://assets/icons/%s.png" % id)
	return icons[id]
func _light(v: Node) -> void:
	var s := DirectionalLight3D.new(); s.rotation = Vector3(-0.8, 2.2, 0); s.light_energy = 1.6; v.add_child(s); var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ambient_light_energy = 0.75; we.environment = e; v.add_child(we)
func _aabb(n: Node3D) -> AABB:
	var a := AABB(); var first := true
	for m: MeshInstance3D in n.get_children(): a = m.mesh.get_aabb() if first else a.merge(m.mesh.get_aabb()); first = false
	return a
func _shot(i: G.Item) -> Texture2D:
	var d := i.d(); var v := SubViewport.new(); v.own_world_3d = true; v.transparent_bg = true; v.size = Vector2i(d.w * 96, d.h * 96); v.msaa_3d = Viewport.MSAA_4X; v.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(v); _light(v); var n := V.weapon_node(i); v.add_child(n); var a := _aabb(n); var c := Camera3D.new(); v.add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; var ct := a.get_center(); var gun: bool = d.has("gun"); var asp: float = float(d.w) / d.h
	if gun: c.look_at_from_position(ct + Vector3(-4, 0.5, 0), ct, Vector3.UP); c.size = maxf(a.size.y, a.size.z / asp) * 1.12
	else: c.look_at_from_position(ct + Vector3(-4, 0, 0), ct, Vector3(0, 0, 1)); c.size = maxf(a.size.z, a.size.y / asp) * 1.12
	_expose(v); return v.get_texture()
func _expose(v: SubViewport) -> void: ## lo scatto parte quando camera e pezzi sono al loro posto
	await get_tree().process_frame; await get_tree().process_frame; v.render_target_update_mode = SubViewport.UPDATE_ONCE
func draw_item(ci: Control, i: G.Item, r: Rect2, rot: int, m := Color.WHITE) -> void:
	var t := icon(i); var s := t.get_size(); var box := Vector2(r.size.y, r.size.x) if rot else r.size; var k := minf((box.x - 6) / s.x, (box.y - 6) / s.y); s *= k; ci.draw_set_transform(r.get_center(), PI / 2 if rot else 0.0); ci.draw_texture_rect(t, Rect2(-s / 2, s), false, m); ci.draw_set_transform(Vector2.ZERO); var e := r.end
	if i.n > 1 or G.is_gun(i): var q := str(i.st.ammo if G.is_gun(i) else i.n); ci.draw_string_outline(fb, Vector2(e.x - 60, e.y - 6), q, HORIZONTAL_ALIGNMENT_RIGHT, 56, 13, 5, INK); ci.draw_string(fb, Vector2(e.x - 60, e.y - 6), q, HORIZONTAL_ALIGNMENT_RIGHT, 56, 13, ACC if G.is_gun(i) else TXT)
	if i.st.has("dur"): ci.draw_rect(Rect2(r.position.x + 3, e.y - 4, (r.size.x - 6) * i.st.dur / 100, 3), hp_col(i.st.dur / 100))

# ---------- messaggi ----------
func say(t: String) -> void:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", sb(Color(PAN, 0.72), 8)); p.size_flags_horizontal = Control.SIZE_SHRINK_END; p.mouse_filter = Control.MOUSE_FILTER_IGNORE; var r := rich(hl(t), 15, false); r.autowrap_mode = TextServer.AUTOWRAP_OFF; p.add_child(r); logv.add_child(p); log_t.append([p, 4.5])
	if log_t.size() > 5: log_t.pop_front()[0].queue_free()
func caption(t: String) -> void: if cap_q.size() < 5: cap_q.append(t)
func floater(p: Vector3, t: String, k := "") -> void:
	if not comic and k != "sm" and k != "green": return
	var m := 2.4 if k == "big" else 1.2 if k == "sm" else 0.9; fl.append({"p": p, "x": t, "t": m, "m": m, "r": randf_range(-0.12, 0.12) if k == "" or k == "red" else 0.0, "s": {"big": 38, "sm": 18, "green": 22}.get(k, 28), "c": {"red": RED, "green": GRN, "sm": TXT}.get(k, Color("f0c04e"))}); if fl.size() > 24: fl.pop_front()
func day(d: int) -> void:
	big.text = "Giorno %d" % d; big_t = 4.0
	if d % 7 == 0: caption("Stanotte sale la *Luna Rossa*. Chiudi tutto, vai in alto.")
	elif d % 7 == 6: caption("L'aria sa di ferro. Domani notte: *Luna Rossa*.")
func clock() -> String: var h := G.hour(); return "%02d:%02d" % [int(h), int(fmod(h, 1.0) * 6) * 10]
func upd(dt: float) -> void:
	hud.visible = G.running and not G.paused; logv.visible = G.running and not menu.visible; cap.visible = G.running and not is_open() and not G.paused
	for i in range(log_t.size() - 1, -1, -1):
		log_t[i][1] -= dt; log_t[i][0].modulate.a = minf(1, log_t[i][1] * 2)
		if log_t[i][1] <= 0: log_t[i][0].queue_free(); log_t.remove_at(i)
	big_t = maxf(0, big_t - dt); big.modulate.a = minf(1, minf(big_t, (4 - big_t) * 2))
	if not G.running: return
	cap_t -= dt
	if cap_t <= 0 and not cap_q.is_empty() and not is_open(): var t: String = cap_q.pop_front(); cap.text = hl(t); cap_t = 2.4 + t.length() * 0.045
	cap.modulate.a = move_toward(cap.modulate.a, 1.0 if cap_t > 0.3 else 0.0, dt * 4)
	for i in range(fl.size() - 1, -1, -1): fl[i].t -= dt; if fl[i].t <= 0: fl.remove_at(i)
	if ext and tab == "zaino" and mod_it == null and not (drag and drag_on):
		rev_t -= dt
		if rev_t <= 0:
			for i in ext.items: if i.hid: i.hid = false; rev_t = 0.32; Snd.play("click", 0.4); for v in views: if is_instance_valid(v): v.queue_redraw(); break
	hud.slow -= dt
	if hud.slow <= 0: hud.slow = 0.2; _slow_hud()
	hud.queue_redraw()
func _slow_hud() -> void:
	var P := G.P; var m := []; hud.quest = ""; var w := G.act_w(); hud.ammo = G.count(w.d().gun.ammo) if G.is_gun(w) else 0
	for q: Dictionary in D.QUESTS: if not q.id in G.S.done: hud.quest = q.n + ("" if q.q == 1 else "  %d/%d" % [mini(q.q, G.S.qc.get(q.k, 0)), q.q]); break
	if G.any_b("bleed"): m.append(["Sanguini", RED])
	if P.inf > 0: m.append(["Infetto %d%%" % P.inf, RED])
	if G.any_b("frac"): m.append(["Frattura", RED])
	if P.food < 25: m.append(["Fame", RED if P.food < 8 else ACC])
	if P.water < 25: m.append(["Sete", RED if P.water < 8 else ACC])
	for q in [[P.energy < 25, "Stanchezza"], [P.cold > 40, "Freddo"], [P.wet > 50, "Fradicio"], [P.sick > 30, "Malessere"], [P.panic > 45, "Panico"]]: if q[0]: m.append([q[1], ACC])
	if G.weight() > G.max_w(): m.append(["Sovraccarico", RED])
	if G.S.bless > G.S.t: m.append(["Radici benedette", GRN])
	if G.pl.crouch: m.append(["Furtivo", GRN])
	if G.pl.siege > 0: m.append(["Rifugio sotto assedio", RED])
	hud.mood = m

# ---------- pannelli ----------
func is_open() -> bool: return tab != "" or modal
func _show() -> void: G.i_fire = false; G.i_aim = false; main.mouse()
func close(_quiet := false) -> void:
	tab = ""; ext = null; mod_it = null; sel = null; modal = false; drag = null; panel.visible = false; dlg.visible = false; wv.render_target_update_mode = SubViewport.UPDATE_DISABLED; views.clear(); over.queue_redraw(); if main: main.mouse()
func open_grid(n: String, c: G.Grid) -> void: ext = c; ext_n = n; tab = "zaino"; sel = null; mod_it = null; rev_t = 0.35; draw(); _show()
func open_tab(t: String) -> void:
	modal = false; dlg.visible = false
	if t != "zaino": ext = null
	tab = t; mod_it = null; sel = null; draw(); _show()
const TABS := [["zaino", "Zaino"], ["salute", "Salute"], ["crea", "Creazione"], ["costruisci", "Costruisci"], ["abilita", "Abilità"], ["mappa", "Mappa"], ["obiettivi", "Obiettivi"]]
func draw() -> void:
	if tab == "": return
	panel.visible = true; clear(tabs); views.clear(); wv.render_target_update_mode = SubViewport.UPDATE_DISABLED
	for t: Array in TABS:
		var b := btn(t[1], func() -> void: ext = null; open_tab(t[0])); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.focus_mode = Control.FOCUS_NONE; var on: bool = t[0] == tab; var s := sb(PAN2 if on else Color(0, 0, 0, 0.3), 13, LINE, 0, 0); if on: s.border_width_bottom = 3; s.border_color = ACC
		b.add_theme_stylebox_override("normal", s); if on: b.add_theme_color_override("font_color", ACC)
		tabs.add_child(b)
	var x := btn("Chiudi", close); x.focus_mode = Control.FOCUS_NONE; x.add_theme_stylebox_override("normal", sb(Color(0, 0, 0, 0.3), 13, LINE, 0, 0)); tabs.add_child(x)
	clear(body); if mod_it: _t_mod()
	else: call("_t_" + tab)
func _title(v: Container, t: String) -> void: v.add_child(h3(t))
func _t_zaino() -> void:
	var row := hb(34); body.add_child(row); var L := vb(10); L.custom_minimum_size.x = 440; row.add_child(L); _title(L, "Equipaggiamento")
	var g1 := hb(8); L.add_child(g1); var g2 := hb(8); L.add_child(g2)
	for q: Array in [["prim", "Arma lunga", g1, 290], ["sec", "Pistola", g1, 142], ["mel", "Mischia", g2, 104], ["testa", "Testa", g2, 104], ["corpo", "Corpo", g2, 104], ["zaino", "Zaino", g2, 104]]: var s := SlotView.new(q[0], q[1], Vector2(q[3], 108)); q[2].add_child(s); views.append(s)
	var w := G.weight(); var m := G.max_w(); L.add_child(meter("Peso", minf(100, w / m * 100), RED if w > m else ACC, "%.1f / %d" % [w, m], 60)); info_box = vb(8); L.add_child(info_box); _info()
	var M := vb(10); _title(M, "Tasche"); _grid(M, G.S.tas, "tas")
	if G.S.zai: _title(M, G.S.eq.zaino.d().n); _grid(M, G.S.zai, "zai")
	else: M.add_child(lab("Nessuno zaino addosso.", 15, DIM))
	var ms := scroll(M); ms.size_flags_stretch_ratio = 1.05; row.add_child(ms)
	var R := vb(10)
	if ext: _title(R, ext_n); _grid(R, ext, "ext"); var ba := btn("Prendi tutto", take_all, true); ba.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; R.add_child(ba)
	else: _title(R, "Attorno a te"); var d := DropView.new(); R.add_child(d); views.append(d)
	row.add_child(scroll(R))
func _grid(v: Container, g: G.Grid, k: String) -> void: var q := GridView.new(g, k); v.add_child(q); views.append(q)
func cont(k: String) -> G.Grid: return G.S.tas if k == "tas" else G.S.zai if k == "zai" else ext if k == "ext" else null
func take_all() -> void:
	var n := 0
	for i: G.Item in ext.items.duplicate():
		if i.hid: continue
		ext.items.erase(i)
		if G.give_item(i): n += 1
		else: ext.items.append(i)
	Snd.play("pick" if n else "no"); draw()
func eq_slot(d: Dictionary) -> String: return d.eq if d.has("eq") else ("sec" if d.has("side") else "prim") if d.has("gun") else "mel" if d.has("melee") else ""
func pct(v: float) -> String: return "%s%d%%" % ["+" if v > 1 else "", roundi((v - 1) * 100)]
func mod_lines(k: Dictionary) -> Array:
	var N := {"spread": "Dispersione", "recoil": "Rinculo", "noise": "Rumore", "dmg": "Danno", "mag": "Caricatore", "rel": "Tempo di ricarica", "dur": "Resistenza", "sta": "Fatica"}; var o := []
	for p: String in k:
		if N.has(p): o.append([N[p], pct(k[p])])
		elif p == "ergo": o.append(["Maneggevolezza", "%+d" % k[p]])
		elif p == "zoom": o.append(["Ingrandimento", "%s×" % k[p]])
		elif p == "hip": o.append(["Mira dal fianco", "più stretta"])
		else: o.append([{"burn": "Incendia", "slow": "Rallenta", "leech": "Risana uccidendo", "bleed": "Fa sanguinare", "light": "Fascio di luce lungo"}[p], ""])
	return o
func _info() -> void:
	clear(info_box); var i := sel
	if i == null: info_box.add_child(lab("Clic per le azioni, doppio clic o clic destro per spostare al volo. Trascina e premi %s per ruotare." % main.key_name("ricarica"), 14, DIM, null, true)); return
	var d := i.d(); info_box.add_child(lab(d.n + (" ×%d" % i.n if i.n > 1 else ""), 20, TXT, fb)); if d.has("d"): info_box.add_child(lab(d.d, 14, DIM, null, true))
	var s := [["Peso", "%.2f kg" % (d.kg * i.n)]]
	if d.get("f"): s.append(["Sazietà", "%+d" % d.f])
	if d.get("s"): s.append(["Idratazione", "%+d" % d.s])
	if d.has("ill"): s.append(["Rischio malessere", "%d%%" % (d.ill * 100)])
	if d.has("arm"): s.append(["Protezione", "%d%%" % (d.arm * 100)])
	if d.has("warm"): s.append(["Calore", "+%d" % d.warm])
	if d.has("bag"): s.append(["Capienza", "%d×%d" % d.bag])
	if d.has("carry"): s.append(["Portata", "+%d kg" % d.carry])
	if d.has("gun") or d.has("melee"):
		var W0 := G.wst(i); s.append(["Danno", "%d" % roundi(W0.dmg) + (" × %d" % W0.pel if W0.has("pel") else "")])
		if d.has("gun"): s.append(["Colpi", "%d / %d" % [i.st.ammo, W0.mag]]); s.append(["Munizioni", D.ITEMS[W0.ammo].n])
		s.append(["Condizione", "%d%%" % i.st.dur])
	if i.st.has("water"): s.append(["Acqua", "%d / 10" % i.st.water])
	if i.st.has("uses"): s.append(["Usi", str(i.st.uses)])
	if d.has("k"): s.append_array(mod_lines(d.k))
	var gr := GridContainer.new(); gr.columns = 2; gr.add_theme_constant_override("h_separation", 22); info_box.add_child(gr); for q: Array in s: var a := lab(q[0], 14, DIM); a.custom_minimum_size.x = 160; gr.add_child(a); gr.add_child(lab(q[1], 14, TXT, fm))
	var f := HFlowContainer.new(); f.add_theme_constant_override("h_separation", 6); f.add_theme_constant_override("v_separation", 6); info_box.add_child(f); var eq := sel_g.begins_with("eq")
	var add := func(n: String, cb: Callable) -> void: var b := btn(n, cb); b.add_theme_font_size_override("font_size", 14); f.add_child(b)
	if d.has("med") or d.c == "cibo" or i.id == "kit_pulizia":
		add.call("Usa" if d.c != "cibo" else "Mangia" if d.f else "Bevi", _use.bind(i))
	if eq_slot(d) != "" and not eq: add.call("Equipaggia", func() -> void: equip(i, sel_g); draw())
	if eq: add.call("Togli", func() -> void: unequip(sel_g.substr(3)); draw())
	if d.has("slots"): add.call("Modifica", func() -> void: mod_it = i; draw())
	if not eq: add.call("Prendi" if sel_g == "ext" else "Deposita" if ext else "Lascia a terra", func() -> void: quick(i, sel_g))
	if i.n > 1: add.call("Dividi", split)
func _use(i: G.Item) -> void:
	var c := cont(sel_g); G.use_item(i, c if c else G.S.tas)
	if c and not i in c.items: sel = null
	draw()
func split() -> void:
	var i := sel; var c := cont(sel_g); if c == null: return
	var o := G.mk(i.id, i.n / 2)
	for y in c.h: for x in c.w: if G.fits(c, o, x, y): o.x = x; o.y = y; c.items.append(o); i.n -= o.n; draw(); return
	say("Manca spazio")
func quick(i: G.Item, g: String) -> void:
	var c := cont(g); if c == null: return
	c.items.erase(i); var ok := true
	if g == "ext": ok = G.give_item(i)
	elif ext: ok = G.autoplace(ext, i)
	else: G.drop_item(i)
	if ok: Snd.play("pick", 0.6); sel = null
	else: c.items.append(i); Snd.play("no"); say("Non c'è spazio")
	drag = null; draw()
func equip(i: G.Item, g: String) -> void:
	var k := eq_slot(i.d()); var c := cont(g); if k == "" or c == null: return
	var S := G.S; var old: G.Item = S.eq[k]; c.items.erase(i); S.eq[k] = i
	if k == "zaino":
		var ng := G.Grid.new(i.d().bag[0], i.d().bag[1]); var prev: G.Grid = S.zai; S.zai = ng
		if prev: for q in prev.items: if not G.autoplace(ng, q) and not G.autoplace(S.tas, q): G.drop_item(q)
	elif k in ["prim", "sec", "mel"]: S.act = k
	if old and not G.give_item(old): G.drop_item(old)
	sel = null; V.refresh_held(); Snd.play("pick")
func _off(k: String) -> bool:
	if k == "zaino":
		if not G.S.zai.items.is_empty(): say("Prima svuota lo zaino"); return false
		G.S.zai = null
	G.S.eq[k] = null; if G.S.act == k: G.S.act = "mel"
	V.refresh_held(); return true
func unequip(k: String) -> void: var i: G.Item = G.S.eq[k]; if i and _off(k): sel = null; if not G.give_item(i): G.drop_item(i)
func press(i: G.Item, g: String) -> void: drag = i; drag_g = g; drag_r = i.r; drag_on = false; drag_p = root.get_global_mouse_position()
func rot_drag() -> void: drag_r = 1 - drag_r; _redraw()
func _redraw() -> void: over.queue_redraw(); for v in views: if is_instance_valid(v): v.queue_redraw()
func _input(e: InputEvent) -> void:
	if drag == null: return
	if e is InputEventMouseMotion:
		if not drag_on and root.get_global_mouse_position().distance_to(drag_p) > 7: drag_on = true
		if drag_on: _redraw()
	elif e is InputEventMouseButton and not e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var i := drag; var on := drag_on; drag = null; drag_on = false; over.queue_redraw()
		if not on: sel = i; sel_g = drag_g; Snd.play("click", 0.5); _info(); _redraw(); return
		_drop(i, drag_g, drag_r, root.get_global_mouse_position()); draw()
func _drop(i: G.Item, g: String, r: int, m: Vector2) -> void:
	var src := cont(g); var rm := func() -> bool:
		if src: src.items.erase(i); return true
		return _off(g.substr(3))
	for v in views:
		if not is_instance_valid(v) or not v.get_global_rect().has_point(m): continue
		if v is SlotView:
			if src and eq_slot(i.d()) == v.key: equip(i, g)
			else: Snd.play("no")
			return
		if v is DropView:
			if rm.call(): G.drop_item(i)
			return
		var c: G.Grid = v.c; var p := (m - v.global_position) / CS; var o: G.Item = v.at(m - v.global_position); var d := i.d()
		if o and o != i and o.id == i.id and d.st > 1 and not o.hid and not i.st.has("uses"): 
			var n := mini(d.st - o.n, i.n); o.n += n; i.n -= n
			if i.n <= 0: rm.call()
			return
		if o and o != i and o.d().has("slots") and d.has("slot"): G.attach(o, i, src); return
		if g == "eq:zaino": say("Prima svuota lo zaino") if not G.S.zai.items.is_empty() else null
		if g == "eq:zaino" and (c == G.S.zai or not G.S.zai.items.is_empty()): return
		if G.fits(c, i, int(p.x), int(p.y), r) and rm.call(): i.x = int(p.x); i.y = int(p.y); i.r = r; c.items.append(i); Snd.play("click")
		else: Snd.play("no")
		return
# ---------- officina ----------
func _workshop_view() -> void:
	wv = SubViewport.new(); wv.own_world_3d = true; wv.transparent_bg = true; wv.size = Vector2i(1100, 520); wv.msaa_3d = Viewport.MSAA_4X; wv.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(wv); _light(wv); wpiv = Node3D.new(); wv.add_child(wpiv); var c := Camera3D.new(); c.name = "cam"; c.fov = 28; wv.add_child(c)
func _process(dt: float) -> void: if mod_it and wspin: wpiv.rotation.y += dt * 0.35
func _t_mod() -> void:
	var i := mod_it; var d := i.d(); var row := hb(30); body.add_child(row); var L := vb(12); L.size_flags_horizontal = Control.SIZE_EXPAND_FILL; L.size_flags_stretch_ratio = 1.5; row.add_child(L); var hd := hb(18); L.add_child(hd); hd.add_child(btn("Torna allo zaino", func() -> void: mod_it = null; draw())); hd.add_child(h2(d.n))
	clear(wpiv); var n := V.weapon_node(i); var a := _aabb(n); n.position = -a.get_center(); var pv := Node3D.new(); pv.add_child(n); if not d.has("gun"): pv.rotation.x = PI / 2
	wpiv.add_child(pv); var ln := maxf(a.size.z, a.size.y); var cm: Camera3D = wv.get_node("cam"); cm.look_at_from_position(Vector3(-ln * 1.25 - 0.12, ln * 0.22, 0), Vector3.ZERO); wv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var t := TextureRect.new(); t.texture = wv.get_texture(); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.size_flags_vertical = Control.SIZE_EXPAND_FILL; t.custom_minimum_size.y = 300; t.tooltip_text = "Trascina per ruotare"; t.gui_input.connect(func(e: InputEvent) -> void: if e is InputEventMouseMotion and e.button_mask & 1: wspin = false; wpiv.rotation.y += e.relative.x * 0.01; wpiv.rotation.z = clampf(wpiv.rotation.z + e.relative.y * 0.006, -0.9, 0.9)); L.add_child(t)
	var sl := cards(3); L.add_child(sl)
	for s: String in d.slots: var m = i.st.mods.get(s); sl.add_child(card(icon_id(m) if m else null, D.ITEMS[m].n if m else "Vuoto", D.SLOT_N[s] + (": clic per smontare" if m else ""), "", m == null, func() -> void: if m: G.detach(i, s); draw()))
	var R := vb(8); var base := G.wst(G.mk(i.id)); var W0 := G.wst(i); _title(R, "Prestazioni")
	var bar := func(nm: String, k: String, mx: float, inv := false, mul := 1.0) -> void:
		var b: float = base[k] * mul; var v: float = W0[k] * mul; var up := v < b - 1e-4 if inv else v > b + 1e-4; var dn := v > b + 1e-4 if inv else v < b - 1e-4; var col := GRN if up else RED if dn else Color("a89c86"); R.add_child(meter(nm, clampf(v / mx, 0, 1) * 100, col, ("%d" % roundi(v) if v >= 10 else "%.2f" % v)))
	if d.has("gun"): bar.call("Danno", "dmg", 130.0); bar.call("Dispersione", "spread", 6.0, true, 100.0); bar.call("Rinculo", "recoil", 3.4, true); bar.call("Rumore (m)", "noise", 85.0, true); bar.call("Caricatore", "mag", 72.0); bar.call("Maneggevolezza", "ergo", 105.0); bar.call("Ricarica (s)", "rel", 3.8, true)
	else: bar.call("Danno", "dmg", 90.0); bar.call("Portata (m)", "range", 3.2); bar.call("Resistenza", "dur", 260.0); bar.call("Fatica", "sta", 14.0, true)
	_title(R, "Moduli compatibili nello zaino"); var any := false
	for b in G.bags():
		for q: G.Item in b.items:
			var m := q.d(); if not m.has("slot") or not m.slot in d.slots or m.has("only") and not i.id in m.only: continue
			any = true; R.add_child(card(icon_id(q.id), m.n, D.SLOT_N[m.slot], "   ".join(mod_lines(m.k).map(func(z: Array) -> String: return "%s [b]%s[/b]" % z)), false, func() -> void: G.attach(i, q, b); draw()))
	if not any: R.add_child(lab("Nessuno. Cerca alla polizia, al campo militare o creali al banco da lavoro.", 15, DIM, null, true))
	row.add_child(scroll(R))
# ---------- altri pannelli ----------
func _t_salute() -> void:
	var P := G.P; var row := hb(50); body.add_child(row); var L := vb(9); L.custom_minimum_size.x = 640; row.add_child(L); _title(L, "Corpo"); var r1 := hb(30); L.add_child(r1); var c := Control.new(); c.custom_minimum_size = Vector2(270, 480); c.draw.connect(func() -> void: draw_body(c, Vector2(0, 0), 4.3)); r1.add_child(c); var pv := vb(14); pv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r1.add_child(pv)
	for k: String in D.PARTS:
		var b: Dictionary = P.body[k]; var o := []; if b.bleed: o.append("sanguina molto" if b.bleed > 1 else "sanguina")
		if b.frac: o.append("fratturato")
		if b.bite: o.append("morso")
		if b.dirty: o.append("ferita sporca")
		var v := vb(2); v.add_child(meter(D.PARTS[k][0], b.hp / D.PARTS[k][1] * 100, hp_col(b.hp / D.PARTS[k][1]), "%d/%d" % [ceili(b.hp), D.PARTS[k][1]], 110)); v.add_child(lab(", ".join(o) if o else "integro", 13, RED if o else DIM)); pv.add_child(v)
	var R := vb(9); _title(R, "Condizioni")
	for q in [["Sazietà", P.food, "d18a34"], ["Idratazione", P.water, "5aa0c4"], ["Riposo", P.energy, "9486c6"], ["Dolore", P.pain, "b3523a"], ["Panico", P.panic, "c8502f"], ["Malessere", P.sick, "8a9a3a"], ["Freddo", P.cold, "7fb8d8"], ["Bagnato", P.wet, "5f8fc0"]]: R.add_child(meter(q[0], q[1], Color(q[2])))
	if P.inf > 0: R.add_child(meter("Infezione", P.inf, RED)); R.add_child(lab("Il morso ti sta cambiando. Solo l'infuso di Fiordiluna (2 Fiordiluna, 1 ambra, 1 acqua pulita, sul fuoco) ferma l'infezione.", 15, RED, null, true))
	_title(R, "Medicine"); var g := cards(2); R.add_child(g)
	for b in G.bags(): for i: G.Item in b.items: if i.d().has("med"): g.add_child(card(icon_id(i.id), i.d().n, "×%d" % (i.st.uses if i.st.has("uses") else i.n), "", false, func() -> void: G.use_item(i, b); draw()))
	if g.get_child_count() == 0: R.add_child(lab("Nessuna medicina.", 15, DIM))
	row.add_child(scroll(R))
func cost(c: Dictionary) -> String: return "   ".join(c.keys().map(func(k: String) -> String: var n := G.count(k, true); return "[color=#%s]%s %d/%d[/color]" % ["b3a792" if n >= c[k] else "e2583c", D.ITEMS[k].n, mini(n, 999), c[k]]))
func bench() -> bool: return G.structs.any(func(s: W.St) -> bool: return s.t == "banco" and G.hyp(s.x - G.P.x, s.z - G.P.z) < 3.5 and absf(s.y - G.P.y) < 2)
func _t_crea() -> void:
	var nb := bench(); var nf := G.pl.near_fire; var v := vb(12); v.add_child(lab(("Banco da lavoro disponibile. " if nb else "Avvicinati a un banco da lavoro per le ricette da banco. ") + ("Fuoco acceso. " if nf else "Serve un fuoco per cucinare. ") + "Valgono anche i materiali nei bauli vicini.", 15, DIM)); var g := cards(3); v.add_child(g); var rows := []
	for r: Dictionary in D.RECIPES: var st: bool = r.st == "" or r.st == "banco" and nb or r.st == "fuoco" and nf; var c := G.can_pay(r["in"]); rows.append([(0 if st and c else 1 if st else 2) * 100 + rows.size(), r, st, c])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for q: Array in rows: var r: Dictionary = q[1]; g.add_child(card(icon_id(r.out), D.ITEMS[r.out].n + (" ×%d" % r.q if r.q > 1 else ""), {"": "A mani nude", "banco": "Banco da lavoro", "fuoco": "Fuoco"}[r.st], cost(r["in"]), not (q[2] and q[3]), craft.bind(r, q[2])))
	body.add_child(scroll(v))
func craft(r: Dictionary, st: bool) -> void:
	if not st or not G.can_pay(r["in"]): Snd.play("no"); say("Materiali insufficienti" if st else "Serve un banco da lavoro" if r.st == "banco" else "Serve un fuoco"); return
	G.pay(r["in"]); G.give(r.out, r.q); if r["in"].has("acqua") and r.out != "infuso_luna": G.give("bottiglia")
	G.xp(r.sk, 5); Snd.play("water" if r.st == "fuoco" else "build"); _keep(draw)
func _keep(f: Callable) -> void: ## ridisegna senza perdere lo scorrimento
	var s := body.get_child(0) if body.get_child_count() else null; var y: int = s.scroll_vertical if s is ScrollContainer else 0; f.call(); var n := body.get_child(0); if n is ScrollContainer: n.set_deferred.call_deferred("scroll_vertical", y)
func _t_costruisci() -> void:
	var v := vb(12); var hm := G.has_hammer(); v.add_child(lab("Scegli un pezzo: segue lo sguardo e si aggancia agli altri. Le piattaforme si alzano a ogni altezza, anche attorno agli alberi." if hm else "Ti serve un martello: asse, pietra e stoffa, a mani nude.", 15, DIM if hm else RED)); var rb := btn("Smonta una struttura (recuperi il 60%)", func() -> void: close(); G.set_build("rimuovi")); rb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; v.add_child(rb); var cats := {}
	for s: Dictionary in D.STRUCTS.values(): if s.cat: cats.get_or_add(s.cat, []).append(s)
	for c: String in cats:
		_title(v, c); var g := cards(3); v.add_child(g)
		for s: Dictionary in cats[c]: g.add_child(card(null, s.n, s.get("d", ""), cost(s.cost), not G.can_pay(s.cost), func() -> void: close(); G.set_build(s.id); if not G.S.tip_build: G.S.tip_build = true; caption("Clic: *piazza*. %s: ruota. Rotella: altezza. Clic destro: esci." % main.key_name("ricarica"))))
	body.add_child(scroll(v))
func _t_abilita() -> void:
	var v := vb(16); _title(v, "Si impara facendo")
	for k: String in D.SKILLS: var s: Dictionary = G.S.sk[k]; v.add_child(meter(D.SKILLS[k], 100.0 if s.l >= 10 else s.x / (30.0 * (s.l + 1)) * 100, ACC, "Livello %d" % s.l, 230))
	v.add_child(lab("Morti abbattuti: %d. Giorni con questo sopravvissuto: %d. Sopravvissuti perduti: %d. Difficoltà: %s." % [G.P.kills, G.day_n() - int(G.P.born / 24), G.S.deaths, G.DIFF[G.S.diff].n], 15, DIM)); body.add_child(v)
func _t_obiettivi() -> void:
	var v := vb(14)
	for q: Dictionary in D.QUESTS: var d: bool = q.id in G.S.done; var n := mini(q.q, G.S.qc.get(q.k, 0)); var m := meter(q.n, 100.0 if d else 100.0 * n / q.q, GRN if d else ACC, "Fatto" if d else "%d/%d" % [n, q.q], 520); v.add_child(m); v.add_child(lab("Ricompensa: " + ", ".join(q.r.keys().map(func(k: String) -> String: return "%d× %s" % [q.r[k], D.ITEMS[k].n])), 13, DIM)); if d: m.modulate.a = 0.6
	body.add_child(scroll(v))
func _t_mappa() -> void: body.add_child(MapView.new())

# ---------- finestre ----------
func dialog(title: String, text := "") -> VBoxContainer:
	tab = ""; panel.visible = false; ext = null; modal = true; clear(dlg_box); dlg.visible = true; dlg_box.add_child(h2(title)); if text != "": var l := lab(text, 17, DIM, null, true); l.custom_minimum_size.x = 780; dlg_box.add_child(l)
	_show(); return dlg_box
func acts(b: Container, a: Array) -> void: var h := hb(10); b.add_child(h); for q: Array in a: h.add_child(btn(q[0], q[1], q.size() > 2))
func tall(b: Container, c: Control, hh := 480) -> void: var s := scroll(c); s.custom_minimum_size = Vector2(920, hh); b.add_child(s)
func seeds(s: W.St, _i: int) -> void:
	var a := D.ITEMS.values().filter(func(t: Dictionary) -> bool: return t.has("crop") and G.count(t.id) > 0)
	if a.is_empty(): say("Nessun seme: cercali nelle cucine, al market o alla fattoria"); return
	var b := dialog("Cosa semini?"); var g := cards(2); b.add_child(g)
	for t: Dictionary in a: g.add_child(card(icon_id(t.id), D.CROPS[t.crop].n, "%d semi, matura in %.1f giorni" % [G.count(t.id), D.CROPS[t.crop].h / 24.0], "", false, func() -> void: G.sow(s, _i, t.id); close()))
	acts(b, [["Annulla", close]])
func sleep_dlg() -> void:
	var h := G.hour(); var m := roundi(ceilf(24 - h + 6.5 if h > 16 else 6.5 - h if h < 6 else 4.0)); var b := dialog("Dormire", "Sono le %s. %s" % [clock(), "Fuori la luna è rossa: è una pessima idea." if G.red_moon() else "Il rifugio tiene fuori quasi tutto." if G.pl.in_sh != "" else "Qui qualcosa potrebbe svegliarti."]); var a := []
	for q: int in [2, 4, 8].filter(func(q: int) -> bool: return q < m) + [m]: a.append(["Fino al mattino" if q == m and (h > 16 or h < 6) else "%d ore" % q, _sleep.bind(q)])
	a.append(["Resta sveglio", close]); acts(b, a)
func _sleep(n: int) -> void:
	close(); G.paused = true; var t := create_tween(); t.tween_property(fade, "modulate:a", 1.0, 0.7); t.tween_callback(func() -> void: G.do_sleep(n); G.paused = false); t.tween_interval(0.4); t.tween_property(fade, "modulate:a", 0.0, 0.9)
func shelter(id: String) -> void:
	var s: Dictionary = G.S.sh[id]; var d: Dictionary = D.SHELTERS[id]
	if not s.own:
		var b := dialog(d.n, {"torre": "Una scala, tredici metri di vuoto, un serbatoio asciutto. Nessuno di loro sa arrampicarsi.", "sequoia": "L'albero più grande della foresta è cavo. Dentro è caldo, e la linfa brilla.", "faro": "Tre piani di pietra sul mare. La lente è spenta da anni."}[id] + "\n\nRivendicalo per potenziarlo, dormirci e ripartire da qui se muori."); acts(b, [["Rivendica il rifugio", func() -> void: close(); G.claim(id), 1], ["Non ora", close]]); return
	var m := G.sh_max(id); var b := dialog(d.n); b.add_child(meter("Integrità", s.hp / m * 100, hp_col(s.hp / m), "%d/%d" % [s.hp, m])); var rb := btn("Ripara (2 assi, 4 chiodi)", func() -> void: G.repair(id); shelter(id)); rb.disabled = s.hp >= m; rb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; b.add_child(rb); b.add_child(h3("Potenziamenti %d/%d" % [s.ups.size(), d.ups.size()])); var g := cards(2)
	for u: Dictionary in d.ups:
		var hv: bool = u.id in s.ups; var lk: bool = u.has("req") and not u.req in s.ups; var pre := ""
		if lk: for q: Dictionary in d.ups: if q.id == u.req: pre = "Prima: " + q.n
		var c := card(null, u.n, pre if lk else u.get("d", ""), "Costruito" if hv else cost(u.cost), hv or lk or not G.can_pay(u.cost), _upg.bind(id, u.id)); c.disabled = hv; g.add_child(c)
	tall(b, g, 440); acts(b, [["Chiudi", close]])
func _upg(id: String, u: String) -> void:
	if G.upgrade(id, u): close()
	else: Snd.play("no")
func _buy(o: Array) -> void:
	if G.count("ghianda") < o[1]: Snd.play("no"); return
	G.take("ghianda", o[1]); G.give(o[0], o[2]); Snd.play("pick"); shop("compra")
func shop(m := "compra") -> void:
	var g := G.count("ghianda"); var b := dialog("La Volpe", "«" + ["Ferro per ghiande, ghiande per ferro. La foresta non chiede scontrini.", "Il faro? Chi lo accende si fa vedere da tutti. Anche da chi non vorresti.", "I Cortecciati hanno paura del fuoco e delle asce. Io, solo del conto.", "La settima notte, resta in alto. La luna rossa conta i passi."][G.day_n() % 4] + "»"); b.add_child(lab("Hai %d ghiande" % g, 18, ACC, fb)); acts(b, [["Compra", shop.bind("compra")] + ([1] if m == "compra" else []), ["Vendi", shop.bind("vendi")] + ([1] if m == "vendi" else []), ["Arrivederci", close]]); var c := cards(2)
	if m == "compra":
		for i in D.SHOP.size():
			if (i * 7 + G.day_n() * 3) % 5 >= 4: continue
			var o: Array = D.SHOP[i]; c.add_child(card(icon_id(o[0]), D.ITEMS[o[0]].n + (" ×%d" % o[2] if o[2] > 1 else ""), "", "%d ghiande" % o[1], g < o[1], _buy.bind(o)))
	else:
		for bg in G.bags(): for i: G.Item in bg.items: var v := G.price(i); if v > 0: c.add_child(card(icon(i), i.d().n + (" ×%d" % i.n if i.n > 1 else ""), "", "%d ghiande" % v, false, func() -> void: bg.items.erase(i); G.give("ghianda", v); Snd.play("pick"); shop(m)))
		if c.get_child_count() == 0: c.add_child(lab("Non hai nulla che le interessi.", 16, DIM))
	tall(b, c, 430)
func death(why: String) -> void:
	var d := maxi(1, ceili((G.S.t - G.P.born) / 24)); var b := dialog("Questa è la storia di come sei morto", "%s. Hai resistito %d %s e abbattuto %d morti.\n\nIl mondo continua. Rifugi e provviste restano dove sono, e il tuo zaino ti aspetta dove sei caduto." % [why, d, "giorno" if d == 1 else "giorni", G.P.kills]); acts(b, [["Nuovo sopravvissuto", func() -> void: G.respawn(); V.yaw = G.P.yaw; close(), 1], ["Menu", func() -> void: G.respawn(); close(); main.to_menu()]])
func ending() -> void:
	var b := dialog("Il faro è acceso", "Per la prima volta da quando tutto è crollato, una luce gira sul mare. All'alba del giorno %d, dall'altra parte dell'acqua, un'altra luce risponde.\n\nHai finito la storia. Il mondo resta tuo." % (G.day_n() + 1)); Snd.play("good"); acts(b, [["Continua a sopravvivere", close, 1]])

# ---------- menu ----------
func show_menu(pause: bool) -> void:
	menu.visible = true; clear(menu_box); clear(menu_r); var t := lab("Radici\ne Ruggine" if not pause else "In pausa", 58 if not pause else 44, TXT, fb); t.add_theme_constant_override("line_spacing", -12); menu_box.add_child(t); if not pause: menu_box.add_child(lab("I morti non sanno arrampicarsi. Per ora.", 16, DIM))
	var sp := Control.new(); sp.custom_minimum_size.y = 26; menu_box.add_child(sp); var first: Button
	if pause: first = btn("Riprendi", func() -> void: main.pause(false), true); menu_box.add_child(first); menu_box.add_child(btn("Salva", func() -> void: say("Partita salvata") if G.save() else null; main.pause(false)))
	else:
		var last := 0; var lw := ""
		for i in [1, 2, 3]: var o = G.read_slot(i); if o and str(o.when) > lw: lw = o.when; last = i
		if last: first = btn("Continua", func() -> void: main.load_slot(last), true); menu_box.add_child(first)
		var nb := btn("Nuova partita", slots.bind(true), last == 0); menu_box.add_child(nb); if not first: first = nb
		if last: menu_box.add_child(btn("Carica partita", slots.bind(false)))
	menu_box.add_child(btn("Impostazioni", settings)); menu_box.add_child(btn("Comandi", keys))
	if pause: menu_box.add_child(btn("Torna al menu", main.to_menu))
	menu_box.add_child(btn("Salva ed esci dal gioco" if pause else "Esci dal gioco", main.quit)); for b in menu_box.get_children(): if b is Button: b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_size_override("font_size", 19)
	first.grab_focus()
func hide_menu() -> void: menu.visible = false; clear(menu_r)
func _side(t: String) -> VBoxContainer:
	clear(menu_r); var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", sb(PAN, 28, LINE, 1, 4)); menu_r.add_child(p); var v := vb(14); p.add_child(v); v.add_child(h2(t)); return v
func slots(new: bool) -> void:
	var v := _side("Nuova partita: scegli uno spazio" if new else "Carica partita")
	for i in [1, 2, 3]:
		var o = G.read_slot(i); var h := hb(10); v.add_child(h); var sub := "Vuoto" if o == null else "%s, %d morti abbattuti, difficoltà %s" % [o.when, o.p.kills, G.DIFF[o.diff].n]; var c := card(null, "Spazio %d" % i + ("" if o == null else ": giorno %d" % (int(o.t / 24) + 1)), sub, "[color=#e2583c]Verrà sovrascritto[/color]" if new and o else "", not new and o == null, func() -> void: diff(i) if new else main.load_slot(i)); h.add_child(c); c.disabled = not new and o == null
		if o: h.add_child(btn("Elimina", func() -> void: _confirm("Eliminare la partita nello spazio %d? Non si può annullare." % i, func() -> void: G.delete_slot(i); show_menu(false); slots(new), slots.bind(new))))
func _confirm(t: String, yes: Callable, no: Callable) -> void: var v := _side("Conferma"); v.add_child(lab(t, 17, TXT, null, true)); acts(v, [["Elimina", yes], ["Annulla", no, 1]])
func diff(sl: int) -> void:
	var v := _side("Difficoltà"); for i in G.DIFF.size(): v.add_child(card(null, G.DIFF[i].n, G.DIFF[i].d, "", false, func() -> void: main.new_game(sl, i)))
func settings() -> void:
	var v := _side("Impostazioni"); var l := vb(12); var C: Dictionary = main.cfg
	var row := func(n: String, c: Control) -> void: var h := hb(20); var q := lab(n, 16); q.custom_minimum_size.x = 300; h.add_child(q); c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(c); l.add_child(h)
	var chk := func(n: String, k: String) -> void: var b := CheckButton.new(); b.text = "Attivo" if C[k] else "Spento"; b.button_pressed = C[k]; b.toggled.connect(func(x: bool) -> void: C[k] = x; b.text = "Attivo" if x else "Spento"; main.apply()); row.call(n, b)
	var opt := func(n: String, k: String, a: Array) -> void:
		var b := OptionButton.new(); for q: String in a: b.add_item(q)
		b.selected = C[k]; b.item_selected.connect(func(x: int) -> void: C[k] = x; main.apply()); row.call(n, b)
	var sli := func(n: String, k: String, a: float, z: float, st: float, f: String) -> void: var h := hb(14); var s := HSlider.new(); s.min_value = a; s.max_value = z; s.step = st; s.value = C[k]; s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s.size_flags_vertical = Control.SIZE_SHRINK_CENTER; var q := lab(f % C[k], 15, TXT, fm); q.custom_minimum_size.x = 70; s.value_changed.connect(func(x: float) -> void: C[k] = x; q.text = f % x; main.apply()); h.add_child(s); h.add_child(q); row.call(n, h)
	l.add_child(h3("Schermo")); opt.call("Finestra", "win", ["Finestra", "Schermo intero"]); chk.call("Sincronia verticale", "vsync"); opt.call("Limite fotogrammi", "cap", ["Nessuno", "30", "60", "120", "144"]); opt.call("Qualità grafica", "quality", ["Bassa", "Media", "Alta", "Ultra"]); sli.call("Risoluzione 3D", "scale", 50, 100, 5, "%d%%"); sli.call("Campo visivo", "fov", 55, 95, 1, "%d°"); chk.call("Contorni a inchiostro", "ink"); chk.call("Scritte a fumetto", "comic"); chk.call("Mostra fotogrammi al secondo", "fps")
	l.add_child(h3("Audio")); sli.call("Generale", "v0", 0, 100, 1, "%d%%"); sli.call("Musica", "v1", 0, 100, 1, "%d%%"); sli.call("Effetti", "v2", 0, 100, 1, "%d%%"); sli.call("Ambiente", "v3", 0, 100, 1, "%d%%")
	l.add_child(h3("Controlli")); sli.call("Sensibilità mouse", "sens", 20, 300, 5, "%d%%"); sli.call("Sensibilità gamepad", "psens", 20, 300, 5, "%d%%"); chk.call("Inverti asse verticale", "inv"); chk.call("Vibrazione", "rumble"); v.add_child(scroll(l))
func keys() -> void:
	var v := _side("Comandi"); v.add_child(lab("Clic su un tasto, poi premi quello nuovo. Esc annulla.", 15, DIM)); var g := GridContainer.new(); g.columns = 4; g.add_theme_constant_override("h_separation", 20); g.add_theme_constant_override("v_separation", 8)
	for a: Array in main.ACTS: var q := lab(a[1], 15); q.custom_minimum_size.x = 200; g.add_child(q); var b := Button.new(); b.text = main.key_name(a[0]); b.custom_minimum_size.x = 150; b.pressed.connect(func() -> void: b.text = "Premi un tasto"; main.rebind = a[0]); g.add_child(b)
	v.add_child(scroll(g)); v.add_child(lab("Gamepad: levette per muoverti e guardare, grilletti per mirare e colpire, A salta, B accovacciati, X usa, Y zaino, dorsali per cambiare arma e ricaricare. Nei pannelli la levetta sinistra muove il cursore e A fa clic.", 14, DIM, null, true)); var rb := btn("Ripristina i tasti", func() -> void: main.reset_keys(); keys()); rb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; v.add_child(rb)
