extends Node
## Mondo: collisioni, terreno, case, vegetazione, rifugi speciali, strutture costruite.

enum {BOX, CYL, RING, DISC, RAMP, HELIX}
const CS := 6.0
const WS := 480.0
const TN := 160
const TC := 3.0

class Col:
	var k: int
	var x := 0.0; var z := 0.0; var r := 0.0; var r0 := 0.0; var r1 := 0.0; var th := 0.0
	var x0 := 0.0; var x1 := 0.0; var y0 := 0.0; var y1 := 0.0; var z0 := 0.0; var z1 := 0.0
	var arc := false; var a0 := 0.0; var a1 := 0.0
	var ax_x := false; var rev := false; var nostand := false; var thin := false; var shell := false; var zonly := false; var off := false
	var sh := ""; var gaps: Array = []; var hole = null
	var tree := -1; var house := -1; var roof := -1
	var s: St = null

class IAct:
	var x: float; var y: float; var z: float; var r: float
	var a: Array
	var s: St = null
	var e = null

class Lamp:
	var x: float; var y: float; var z: float; var c: Color; var i: float; var fire := false

class St: ## struttura costruita
	var id: int; var t: String; var x: float; var y: float; var z: float; var r: int; var hp: float; var st: Dictionary = {}
	var node: Node3D; var plants: Node3D; var cols: Array[Col] = []; var ias: Array[IAct] = []; var dcol: Col; var lamp: Lamp
	func pack() -> Dictionary: return {"id": id, "t": t, "x": x, "y": y, "z": z, "r": r, "hp": hp, "st": st.duplicate(true)}

class Tree3:
	var id: int; var k: String; var x: float; var y: float; var z: float; var s: float; var ry: float; var hp := 100.0; var c: Col; var gone := false
	var mm: MultiMesh; var i: int; var tr: Transform3D

class House:
	var x: float; var z: float; var w: float; var d: float; var y: float; var h: float; var kind: String; var dx: float; var dz: float; var dn: Vector2
	var walls: Array[MeshInstance3D] = []; var outs: Array[Vector2] = []; var roof: MeshInstance3D; var cut := false

class Shelter:
	var id: String; var x: float; var y: float; var z: float; var R: float; var shell: Array; var spot: Array; var base: Array; var spawn: Dictionary; var ladder = null
	var ups: Array; var parts: Array = []; var defs: Dictionary; var cols: Array[Col] = []; var ias: Array[IAct] = []; var lamps: Array[Lamp] = []; var signs: Array[MeshInstance3D] = []

var root: Node3D
var ML: Dictionary[String, ArrayMesh]
var DATA: Dictionary
var cells: Dictionary = {}
var none: Array[Col] = []
var HM := PackedFloat32Array()
var IA: Array[IAct] = []
var HOUSES: Array[House] = []
var TREES: Array[Tree3] = []
var PICK: Array[Tree3] = []
var LAMPS: Array[Lamp] = []
var SH: Dictionary[String, Shelter] = {}
var mats: Dictionary = {}
var fox: MeshInstance3D
var far_mi: MeshInstance3D
var far_mat: StandardMaterial3D
var last_hit: Col = null
var ray_hit: Col = null
var ray_ground := false
var grass_nodes: Array[MultiMeshInstance3D] = []
var _cc: Dictionary = {}

func hx(c: int) -> Color:
	var v = _cc.get(c)
	if v == null: v = Color.hex((c << 8) | 255); _cc[c] = v
	return v

# ---------- collisioni ----------
func _keys(c: Col) -> Array[int]:
	var X0: float; var X1: float; var Z0: float; var Z1: float
	if c.k == BOX or c.k == RAMP: X0 = c.x0; X1 = c.x1; Z0 = c.z0; Z1 = c.z1
	else:
		var r := c.r1 if c.r1 > 0 else c.r + c.th
		X0 = c.x - r; X1 = c.x + r; Z0 = c.z - r; Z1 = c.z + r
	var o: Array[int] = []
	for i in range(floori((X0 - 0.7) / CS), floori((X1 + 0.7) / CS) + 1):
		for j in range(floori((Z0 - 0.7) / CS), floori((Z1 + 0.7) / CS) + 1): o.append(i * 4096 + j)
	return o
func add_col(c: Col) -> Col:
	for k in _keys(c):
		var a = cells.get(k)
		if a == null: a = [] as Array[Col]; cells[k] = a
		a.append(c)
	return c
func del_col(c: Col) -> void:
	for k in _keys(c):
		if cells.has(k): cells[k].erase(c)
func near(x: float, z: float) -> Array[Col]:
	return cells.get(floori(x / CS) * 4096 + floori(z / CS), none)
func box(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float) -> Col:
	var c := Col.new(); c.k = BOX; c.x0 = x0; c.x1 = x1; c.y0 = y0; c.y1 = y1; c.z0 = z0; c.z1 = z1; return c
func col_from(d: Dictionary) -> Col:
	var c := Col.new()
	c.k = {"box": BOX, "cyl": CYL, "ring": RING, "disc": DISC, "ramp": RAMP, "helix": HELIX}[d.k]
	for q: String in ["x", "z", "r", "r0", "r1", "th", "x0", "x1", "y0", "y1", "z0", "z1"]: if d.has(q): c.set(q, float(d[q]))
	if d.has("a0"): c.arc = true; c.a0 = d.a0; c.a1 = d.a1
	c.nostand = bool(d.get("nostand", 0)); c.thin = bool(d.get("thin", 0)); c.shell = bool(d.get("shell", 0)); c.zonly = bool(d.get("zonly", 0)); c.off = bool(d.get("off", 0))
	c.sh = d.get("sh", ""); c.gaps = d.get("gaps", []); c.hole = d.get("hole"); c.tree = int(d.get("tree", -1)); c.house = int(d.get("house", -1)); c.roof = int(d.get("roof", -1))
	return c

static func in_arc(a: float, a0: float, a1: float) -> bool: return fposmod(a - a0, TAU) <= a1 - a0
func surf(c: Col, x: float, z: float) -> float: ## quota calpestabile in (x,z) oppure -INF
	if c.nostand: return -INF
	if c.k == BOX: return c.y1 if x > c.x0 - 0.12 and x < c.x1 + 0.12 and z > c.z0 - 0.12 and z < c.z1 + 0.12 else -INF
	if c.k == RAMP:
		if x < c.x0 or x > c.x1 or z < c.z0 or z > c.z1: return -INF
		var t := (x - c.x0) / (c.x1 - c.x0) if c.ax_x else (z - c.z0) / (c.z1 - c.z0)
		return lerpf(c.y0, c.y1, 1.0 - t if c.rev else t)
	var dx := x - c.x; var dz := z - c.z; var d := sqrt(dx * dx + dz * dz)
	if c.k == CYL: return c.y1 if d < c.r else -INF
	if c.k == DISC:
		if d < c.r0 or d > c.r1: return -INF
		var a := atan2(dz, dx)
		if c.arc and not in_arc(a, c.a0, c.a1): return -INF
		if c.hole != null and d > c.hole.r and in_arc(a, c.hole.a0, c.hole.a1): return -INF
		return c.y1
	if c.k == HELIX:
		if d < c.r0 or d > c.r1: return -INF
		var t := fposmod(atan2(dz, dx) - c.a0, TAU)
		if t > c.a1 - c.a0: return -INF
		return lerpf(c.y0, c.y1, minf(1.0, t / (c.a1 - c.a0 - 0.12)))
	return -INF
func support(x: float, z: float, feet: float, step := 0.55) -> float:
	var y := ground(x, z)
	for c in near(x, z):
		if c.k == RING or c.nostand: continue
		var s := surf(c, x, z)
		if s > y and s <= feet + step: y = s
	return y
func ceil_hit(x: float, z: float, y0: float, y1: float) -> bool:
	for c in near(x, z):
		if c.k != DISC and c.k != BOX: continue
		if surf(c, x, z) == -INF: continue
		var b := c.y1 - 0.25 if c.k == DISC else c.y0
		if b >= y0 and b <= y1: return true
	return false
func _hit(c: Col) -> void:
	if last_hit == null or last_hit.s == null: last_hit = c
func resolve(p: Vector2, rad: float, feet: float, h: float, zomb := false) -> Vector2: ## spinge fuori dagli ostacoli
	last_hit = null
	for it in 2:
		for c in near(p.x, p.y):
			if c.k >= DISC or c.off or c.zonly and not zomb: continue
			if feet + 0.5 >= c.y1 or feet + h <= c.y0: continue
			if c.k == BOX:
				var nx := clampf(p.x, c.x0, c.x1); var nz := clampf(p.y, c.z0, c.z1)
				var dx := p.x - nx; var dz := p.y - nz; var d := dx * dx + dz * dz
				if d >= rad * rad: continue
				_hit(c)
				if d > 1e-6: d = sqrt(d); p.x = nx + dx / d * rad; p.y = nz + dz / d * rad
				else:
					var a := p.x - c.x0; var b := c.x1 - p.x; var e := p.y - c.z0; var f := c.z1 - p.y; var m := minf(minf(a, b), minf(e, f))
					if m == a: p.x = c.x0 - rad
					elif m == b: p.x = c.x1 + rad
					elif m == e: p.y = c.z0 - rad
					else: p.y = c.z1 + rad
			elif c.k == CYL:
				var dx := p.x - c.x; var dz := p.y - c.z; var d := maxf(0.001, sqrt(dx * dx + dz * dz)); var R := c.r + rad
				if d < R: p.x = c.x + dx / d * R; p.y = c.z + dz / d * R; _hit(c)
			else:
				var dx := p.x - c.x; var dz := p.y - c.z; var d := maxf(0.001, sqrt(dx * dx + dz * dz))
				if absf(d - c.r) >= c.th + rad: continue
				var a := atan2(dz, dx); var done := false
				if c.arc and not in_arc(a, c.a0, c.a1): continue
				for g in c.gaps:
					if feet < g.y0 - 0.7 or feet + 1.2 > g.y1: continue
					var s: float = angle_difference(g.a, a) * c.r; var lim: float = g.hw - rad * 0.7
					if absf(s) < lim: done = true; break
					if absf(s) < g.hw + 0.15 and absf(d - c.r) < c.th:
						a = g.a + signf(s) * lim / c.r; p.x = c.x + cos(a) * d; p.y = c.z + sin(a) * d; done = true; break
				if done: continue
				var R := c.r - c.th - rad if d < c.r else c.r + c.th + rad
				p.x = c.x + dx / d * R; p.y = c.z + dz / d * R; _hit(c)
	return p
func solid(x: float, y: float, z: float, cam := false) -> Col:
	for c in near(x, z):
		if c.off or c.zonly or y < c.y0 and c.k != DISC or y > c.y1 + 0.2: continue
		if cam and (c.thin or c.k == CYL and c.r < 0.8): continue
		if c.k == BOX:
			if y < c.y1 and x > c.x0 and x < c.x1 and z > c.z0 and z < c.z1: return c
		elif c.k == CYL:
			if y < c.y1 and (x - c.x) * (x - c.x) + (z - c.z) * (z - c.z) < c.r * c.r: return c
		elif c.k == RING:
			if y > c.y1: continue
			var d := sqrt((x - c.x) * (x - c.x) + (z - c.z) * (z - c.z))
			if absf(d - c.r) > maxf(0.16, c.th): continue
			var a := atan2(z - c.z, x - c.x)
			if c.arc and not in_arc(a, c.a0, c.a1): continue
			var gap := false
			for g in c.gaps:
				if y > g.y0 and y < g.y1 and absf(angle_difference(g.a, a)) * c.r < g.hw: gap = true; break
			if not gap: return c
		elif c.k == DISC:
			if absf(y - c.y1 + 0.12) < 0.16 and surf(c, x, z) != -INF: return c
	return null
func ray(o: Vector3, d: Vector3, mx: float, step := 0.22, cam := false) -> float:
	ray_hit = null; ray_ground = false
	var t := 0.05
	while t < mx:
		var p := o + d * t
		if p.y < 26.0 and p.y < ground(p.x, p.z): ray_ground = true; return t
		if not near(p.x, p.z).is_empty():
			var c := solid(p.x, p.y, p.z, cam)
			if c: ray_hit = c; return t
		t += step
	return mx
func los(a: Vector3, b: Vector3) -> bool:
	var d := a.distance_to(b)
	return d < 0.5 or ray(a, (b - a) / d, d - 0.3, 0.5) >= d - 0.3

# ---------- terreno ----------
func ground(x: float, z: float) -> float:
	var u := clampf((x + 240.0) / TC, 0.0, 159.999); var v := clampf((z + 240.0) / TC, 0.0, 159.999)
	var i := int(u); var j := int(v); var fx := u - i; var fz := v - j; var k := j * 161 + i
	if fx + fz < 1.0:
		var a := HM[k]; return a + (HM[k + 1] - a) * fx + (HM[k + 161] - a) * fz
	var d := HM[k + 162]; return d + (HM[k + 161] - d) * (1.0 - fx) + (HM[k + 1] - d) * (1.0 - fz)
static func smooth(a: float, b: float, x: float) -> float:
	x = clampf((x - a) / (b - a), 0.0, 1.0); return x * x * (3.0 - 2.0 * x)
func is_town(x: float, z: float) -> bool: return x > -68 and x < 134 and z > 8 and z < 140
func forest(x: float, z: float) -> float: return clampf(smooth(12, -14, z) + smooth(-66, -88, x), 0, 1) * (1.0 - smooth(120, 150, x))
static func rotq(x: float, z: float, r: int) -> Vector2:
	match r % 4:
		0: return Vector2(x, z)
		1: return Vector2(z, -x)
		2: return Vector2(-x, -z)
	return Vector2(-z, x)

# ---------- costruzione della scena ----------
func _mat(shader: String, p := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % shader)
	for k: String in p: m.set_shader_parameter(k, p[k])
	return m
func mi(name: String, mat := "world", parent: Node = null, shadow := true) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = ML.get(name); m.material_override = mats[mat]
	if not shadow: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(parent if parent else root).add_child(m); return m
func load_assets() -> void:
	ML = (load("res://assets/meshes.res") as MeshLib).m
	DATA = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world.json"))
	mats = {"world": _mat("toon"), "inner": _mat("toon"), "char": _mat("toon", {"brush": 0.04}), "leaf": _mat("toon", {"sway": 0.012}), "dbl": _mat("toon_dbl"), "fern": _mat("toon_dbl", {"sway": 0.05, "push": 1.0}),
		"grass": _mat("toon_dbl", {"sway": 0.16, "brush": 0.1, "push": 1.0}), "glow": _mat("glow")}
	for q in [["ok", Color(0.35, 1.0, 0.45, 0.4)], ["no", Color(1.0, 0.25, 0.18, 0.4)]]:
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = q[1]; mats[q[0]] = m
	HM = PackedFloat32Array(DATA.heights)
func build(r: Node3D) -> void:
	root = r
	mi("terrain", "world", null, false).set_layer_mask_value(2, true)
	var wm := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(900, 1100); pm.subdivide_width = 90; pm.subdivide_depth = 110; wm.mesh = pm; wm.position = Vector3(480, 0, 0); wm.material_override = _mat("water"); wm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(wm)
	for k: String in DATA.zones: mi(k)
	for i in DATA.houses.size():
		var d: Dictionary = DATA.houses[i]; var h := House.new()
		h.x = d.x; h.z = d.z; h.w = d.w; h.d = d.d; h.y = d.y; h.h = d.h; h.kind = d.kind; h.dx = d.dx; h.dz = d.dz; h.dn = Vector2(d.dn[0], d.dn[1])
		for j in 4: h.walls.append(mi("h%d_w%d" % [i, j])); h.outs.append(Vector2(d.outs[j][0], d.outs[j][1]))
		h.roof = mi("h%d_r" % i); HOUSES.append(h)
	fox = mi("fox", "char"); fox.position = Vector3(DATA.fox[0], DATA.fox[1], DATA.fox[2]); fox.rotation.y = DATA.fox[3]
	far_mi = mi("far", "world", null, false); far_mat = StandardMaterial3D.new(); far_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; far_mat.vertex_color_use_as_albedo = true; far_mat.vertex_color_is_srgb = true; far_mat.disable_fog = true; far_mi.material_override = far_mat
	for c: Dictionary in DATA.cols: add_col(col_from(c))
	for d: Dictionary in DATA.ia: IA.append(ia_from(d))
	for l: Dictionary in DATA.lamps: LAMPS.append(lamp_from(l))
	for g: Array in DATA.glow: root.add_child(_glow_ball(Vector3(g[0], g[1], g[2]), g[3], hx(int(g[4]))))
	_plant()
	for id: String in D.SHELTERS: _init_shelter(id)
	DATA.erase("cols"); DATA.erase("ia"); DATA.erase("veg"); DATA.erase("heights")
func _glow_ball(p: Vector3, r: float, c: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = r; s.height = r * 2.2; s.radial_segments = 10; s.rings = 6; m.mesh = s; m.position = p
	var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color(c.r * 2.2, c.g * 2.2, c.b * 2.2); m.material_override = mt; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return m
func ia_from(d: Dictionary) -> IAct:
	var i := IAct.new(); i.x = d.x; i.y = d.y; i.z = d.z; i.r = d.r; i.a = d.a; return i
func lamp_from(l: Dictionary) -> Lamp:
	var o := Lamp.new(); o.x = l.x; o.y = l.y; o.z = l.z; o.c = hx(int(l.c)); o.i = l.i; o.fire = bool(l.get("fire", 0)); return o

func _plant() -> void:
	var VR := {"grass": 85.0, "flw": 85.0, "pebble": 70.0, "stick": 70.0, "fern": 110.0, "shr": 110.0, "bush": 170.0, "rock": 200.0}
	for k: String in DATA.veg:
		var ch: Dictionary = {}; var sz := 32.0 if VR.get(k, 999.0) < 120 else 60.0
		for t: Array in DATA.veg[k]:
			var key := Vector2i(floori(t[0] / sz), floori(t[2] / sz))
			if not ch.has(key): ch[key] = []
			ch[key].append(t)
		var mat := "grass" if k in ["grass", "flw"] else "fern" if k == "fern" else "leaf" if k in ["pine", "oak", "gold", "bush"] else "world"
		for key: Vector2i in ch:
			var L: Array = ch[key]; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = ML["v_" + k]; mm.instance_count = L.size()
			var org := Vector3((key.x + 0.5) * sz, 0, (key.y + 0.5) * sz)
			for i in L.size():
				var t: Array = L[i]; var s: float = t[3]
				var tr := Transform3D(Basis(Vector3.UP, t[4]).scaled(Vector3(s, s, s)), Vector3(t[0], t[1] - 0.05, t[2]) - org)
				mm.set_instance_transform(i, tr); mm.set_instance_color(i, Color.WHITE if t[5] < 0 else hx(int(t[5])))
				if int(t[6]) >= 0:
					var T := Tree3.new(); T.id = int(t[6]); T.k = k; T.x = t[0]; T.y = t[1]; T.z = t[2]; T.s = s; T.ry = t[4]; T.mm = mm; T.i = i; T.tr = tr
					(TREES if k in ["pine", "oak", "gold"] else PICK).append(T)
			var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.position = org; n.material_override = mats[mat]
			if VR.has(k): n.visibility_range_end = VR[k] + sz * 0.7; n.set_meta("vr", VR[k] + sz * 0.7)
			if k in ["grass", "flw", "fern", "pebble"]: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if k in ["grass", "flw"]: grass_nodes.append(n)
			root.add_child(n)
	TREES.sort_custom(func(a: Tree3, b: Tree3) -> bool: return a.id < b.id); PICK.sort_custom(func(a: Tree3, b: Tree3) -> bool: return a.id < b.id)
	for a: Array in cells.values():
		for c: Col in a:
			if c.tree >= 0: TREES[c.tree].c = c
func set_tree(t: Tree3, vis: bool) -> void:
	t.gone = not vis; t.mm.set_instance_transform(t.i, t.tr if vis else Transform3D(Basis.from_scale(Vector3(0.0001, 0.0001, 0.0001)), t.tr.origin - Vector3(0, 50, 0)))
	if t.c: t.c.off = not vis

# ---------- rifugi speciali ----------
func _init_shelter(id: String) -> void:
	var d: Dictionary = DATA.sh[id]; var s := Shelter.new(); s.id = id; s.x = d.x; s.y = d.y; s.z = d.z; s.R = d.R; s.shell = d.shell; s.spot = d.spot; s.base = d.base; s.spawn = d.spawn; s.ladder = d.ladder; s.ups = d.ups; s.defs = d
	for p: Dictionary in d.parts: s.parts.append({"n": mi(p.m, p.mat), "shell": p.shell > 0, "fy": p.fy, "b": p.b, "on": false})
	for o in 2: s.signs.append(mi("sign_%s_%d" % [id, o]))
	SH[id] = s
func build_shelter(id: String) -> void:
	var s := SH[id]; var g: Dictionary = G.S.sh[id]; var m := 0
	for i in s.ups.size(): if s.ups[i] in g.ups: m |= 1 << i
	var on := func(b: String) -> bool: return (b.substr((m >> 3) * 2, 2).hex_to_int() >> (m & 7)) & 1 == 1
	for c in s.cols: del_col(c)
	for i in s.ias: IA.erase(i)
	for l in s.lamps: LAMPS.erase(l)
	s.cols.clear(); s.ias.clear(); s.lamps.clear()
	for p: Dictionary in s.parts: p.on = on.call(p.b); p.n.visible = p.on
	for c: Dictionary in s.defs.cols:
		if on.call(c.b):
			var q := col_from(c)
			if q.sh != "": q.off = g.hp <= 0
			s.cols.append(add_col(q))
	for i: Dictionary in s.defs.ia: if on.call(i.b): var q := ia_from(i); IA.append(q); s.ias.append(q)
	for l: Dictionary in s.defs.lamps: if on.call(l.b): var q := lamp_from(l); LAMPS.append(q); s.lamps.append(q)
	s.signs[0].visible = not g.own; s.signs[1].visible = g.own

# ---------- strutture ----------
func struct_mesh(s: St) -> void:
	if s.node: s.node.queue_free()
	s.node = Node3D.new(); s.node.position = Vector3(s.x, s.y, s.z); s.node.rotation.y = s.r * PI / 2; root.add_child(s.node)
	var v := ""
	if s.st.get("open", false): v = "_open"
	if s.t == "barile" and s.st.get("w", 0) > 0: v = "_full"
	mi("st_" + s.t + v, "world", s.node)
	if s.t == "pavimento":
		for a in [-1, 1]:
			for b in [-1, 1]:
				var q := rotq(a * 1.35, b * 1.35, s.r); var h: float = s.y - ground(s.x + q.x, s.z + q.y) + 0.3
				if h < 0.6: continue
				var m := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 0.12; cy.bottom_radius = 0.14; cy.height = h; cy.radial_segments = 7; m.mesh = cy; m.position = Vector3(a * 1.35, -h / 2 - 0.1, b * 1.35)
				var mt := StandardMaterial3D.new(); mt.albedo_color = hx(0x7a4e2c); mt.roughness = 1; m.material_override = mt; s.node.add_child(m)
	if s.t == "lanterna": s.node.add_child(_glow_ball(Vector3(0.22, 1.36, 0), 0.11, hx(0xffe08a)))
static func rot_box(x: float, y: float, z: float, r: int, b: Array) -> Array[float]:
	var p := rotq(b[0], b[2], r); var q := rotq(b[3], b[5], r)
	return [x + minf(p.x, q.x), y + b[1], z + minf(p.y, q.y), x + maxf(p.x, q.x), y + b[4], z + maxf(p.y, q.y)]
func _sbox(s: St, b: Array) -> Col:
	var q := rot_box(s.x, s.y, s.z, s.r, b); var c := box(q[0], q[1], q[2], q[3], q[4], q[5]); c.s = s; s.cols.append(add_col(c)); return c
func _sia(s: St, kind: Array, r := 2.0, x := INF, y := INF, z := INF) -> void:
	var i := IAct.new(); i.x = s.x if x == INF else x; i.y = s.y + 0.9 if y == INF else y; i.z = s.z if z == INF else z; i.r = r; i.a = kind; i.s = s; IA.append(i); s.ias.append(i)
func add_struct(o: Dictionary) -> St:
	var d: Dictionary = D.STRUCTS[o.t]; var s := St.new()
	s.t = o.t; s.x = o.x; s.y = o.y; s.z = o.z; s.r = int(o.get("r", 0)); s.hp = o.get("hp", d.hp); s.st = o.get("st", {}).duplicate(true)
	if o.has("id"): s.id = int(o.id)
	else: s.id = G.S.nid; G.S.nid += 1
	var t := s.t
	if t == "fioriera" and not s.st.has("p"):
		s.st.p = [null, null, null, null]
		if o.has("seed"): for i in 4: s.st.p[i] = {"c": o.seed, "g": 0.55, "w": 70.0}
	if t == "barile" and not s.st.has("w"): s.st.w = 6.0
	G.structs.append(s); struct_mesh(s)
	for b: Array in DATA.scol.get(t, []):
		var c := _sbox(s, b); c.thin = not t in ["pavimento", "muro", "palizzata", "tetto"]; c.nostand = t == "tetto"
	if t == "scala":
		var q := rot_box(s.x, s.y, s.z, s.r, [-0.8, 0, -1.5, 0.8, 3, 1.5]); var c := box(q[0], s.y, q[2], q[3], s.y + 3, q[5]); c.k = RAMP; c.ax_x = s.r % 2 == 1; c.rev = s.r % 4 < 2; c.s = s; s.cols.append(add_col(c))
	if t == "muro_porta" or t == "porta_casa":
		s.dcol = _sbox(s, [-0.68, 0, -0.1, 0.68, 2.35, 0.1]); s.dcol.nostand = true; s.dcol.off = s.st.get("open", false); _sia(s, ["door"], 1.9, INF, s.y + 1.1)
	if t == "pioli":
		var o1 := rotq(0, 0.45, s.r); var e := rotq(0, -0.75, s.r); var u := rotq(0, 1, s.r)
		var L := {"x": s.x + o1.x, "z": s.z + o1.y, "y0": s.y, "y1": s.y + 3.2, "out": [u.x, u.y], "ex": s.x + e.x, "ez": s.z + e.y}
		_sia(s, ["climb", L, false], 1.6, L.x, s.y + 1, L.z); _sia(s, ["climb", L, true], 1.5, L.ex, s.y + 3.8, L.ez)
	if d.has("store"): _sia(s, ["ststore"])
	if t == "letto": _sia(s, ["bed"])
	if t == "banco": _sia(s, ["bench"])
	if d.has("fire"): _sia(s, ["cook"])
	if t == "barile": _sia(s, ["barrel"])
	if t == "pollaio": _sia(s, ["coop"])
	if t == "fioriera":
		for i in 4: var q := rotq(-0.7 + i * 0.46, 0, s.r); _sia(s, ["plot", i], 1.7, s.x + q.x, s.y + 0.7, s.z + q.y)
	if d.has("fire"): s.lamp = lamp_from({"x": s.x, "y": s.y + 0.9, "z": s.z, "c": 0xff9a4a, "i": 10, "fire": 1})
	elif t == "lanterna": var q := rotq(0.22, 0, s.r); s.lamp = lamp_from({"x": s.x + q.x, "y": s.y + 1.4, "z": s.z + q.y, "c": 0xffc27a, "i": 9})
	elif t == "totem": s.lamp = lamp_from({"x": s.x, "y": s.y + 2, "z": s.z, "c": 0xb48cf2, "i": 9})
	if s.lamp: LAMPS.append(s.lamp)
	if t == "fioriera": plot_mesh(s)
	return s
func del_struct(s: St) -> void:
	if not G.structs.has(s): return
	G.structs.erase(s); s.node.queue_free()
	for c in s.cols: del_col(c)
	for i in s.ias: IA.erase(i)
	if s.lamp: LAMPS.erase(s.lamp)
	s.ias.clear(); s.cols.clear(); s.dcol = null
const STAGES := [0.05, 0.2, 0.35, 0.5, 0.65, 0.8, 0.95, 1.0]
func plot_mesh(s: St) -> void:
	if s.plants and is_instance_valid(s.plants): s.plants.queue_free()
	s.plants = Node3D.new(); s.node.add_child(s.plants)
	for i in 4:
		var p = s.st.p[i]
		if p == null: continue
		var k := 0
		for j in 8: if p.g >= STAGES[j]: k = j
		var m := mi("crop_%s_%d_%d" % [p.c, k, 1 if p.w < 8 and p.g < 1 else 0], "dbl", s.plants); m.position.x = -0.7 + i * 0.46
