extends Node
## Regole di gioco: stato, inventario, corpo, combattimento, nemici, tempo, fattoria, salvataggi.

class Item:
	var id: String; var n := 1; var x := 0; var y := 0; var r := 0; var st: Dictionary = {}; var hid := false
	func d() -> Dictionary: return D.ITEMS[id]
	func w() -> int: return D.ITEMS[id].h if r else D.ITEMS[id].w
	func h() -> int: return D.ITEMS[id].w if r else D.ITEMS[id].h
	func pack() -> Dictionary: return {"id": id, "n": n, "x": x, "y": y, "r": r, "st": st.duplicate(true), "hid": hid}
class Grid:
	var w: int; var h: int; var items: Array[Item] = []
	func _init(a := 6, b := 4) -> void: w = a; h = b
	func pack() -> Dictionary: return {"w": w, "h": h, "items": items.map(func(i: Item) -> Dictionary: return i.pack())}
class Bag:
	var x: float; var y: float; var z: float; var c: Grid; var body := false; var big := false; var t := 0.0; var node: Node3D; var ia: W.IAct
class Player:
	var x := -52.0; var y := 0.0; var z := 24.0; var yaw := 0.61; var body: Dictionary = {}
	var food := 80.0; var water := 78.0; var energy := 92.0; var stam := 100.0; var panic := 0.0; var inf := 0.0; var sick := 0.0; var wet := 0.0; var pain := 0.0; var cold := 0.0
	var kills := 0; var born := 0.0
	const F := ["x", "y", "z", "yaw", "body", "food", "water", "energy", "stam", "panic", "inf", "sick", "wet", "pain", "cold", "kills", "born"]
	func v() -> Vector3: return Vector3(x, y, z)
class Run: ## stato momentaneo del giocatore
	var dead := false; var why := ""; var vy := 0.0; var ph := 0.0; var moving := false; var run := false; var crouch := false; var aim := false; var atk := 0.0; var atk_m := 1.0; var hit_at := 0.0; var rel := 0.0; var rel_m := 1.0; var cd := 0.0
	var recoil := 0.0; var ladder = null; var ground := true; var fall_y := 0.0; var hurt_t := 0.0; var shake := 0.0; var light := false; var wl := false; var ads := 0.0; var step := 0.0; var spd := 0.0; var jam := false; var shot_t := 0.0; var siege := 0.0; var hm := 0.0
	var in_sh := ""; var in_h: W.House = null; var in_roof := false; var near_fire := false; var held := false; var swing := 0; var mw: Dictionary; var mi: Item; var stop := 0.0; var fp := false; var sleep := false; var cr := 0.0; var dead_t := 0.0; var fr := 0
	func inside() -> bool: return in_sh != "" or in_h != null or in_roof
class En:
	var k: String; var K: Dictionary; var x: float; var y: float; var z: float; var yaw: float; var hp: float; var st := "idle"; var mem := 0.0; var tx: float; var tz: float; var ph: float; var spd: float; var s: float
	var atk := 0.0; var stun := 0.0; var hit_t := 0.0; var blk := 0.0; var side := 0.0; var side_t := 0.0; var vy := 0.0; var moan := 5.0; var kx := 0.0; var kz := 0.0
	var burn := 0.0; var bleed := 0.0; var slow := 0.0; var climb = null; var siege := ""; var sa := INF; var up := false; var mv := 0.0; var anim := 0.0; var wind := 0.0; var dead := false; var dt := 0.0; var fa := 1.0
	var skin: Color; var shirt: Color; var pant: Color; var hair: Color; var hat := Color(0, 0, 0, 0); var skirt := false; var bald := false
	var home = null; var loot: Grid; var ia: W.IAct; var stuck: Grid; var t2 := 0.0; var burst := 0; var fl := 0.0; var s_t := -1.0; var sd := 0; var acc := 0.0
	# umani: predoni, scav e il loro capo
	var hum := false; var w := ""; var foe: En = null; var see := false; var healed := false; var flee := 0.0; var wary := false; var warned := 0.0; var search := 0.0; var pick := 0.0; var pack_c := Color(0, 0, 0, 0); var vest_c := Color(0, 0, 0, 0)
class Rab:
	var x: float; var y: float; var z: float; var yaw := 0.0; var t := 0.0; var h := 0.0; var v := 0.0; var dead := false

const VERSION := 1
const DIFF := [{"n": "Racconto", "d": "Meno morti, ferite più lievi. Per esplorare e costruire.", "en": 0.6, "dmg": 0.55, "bite": 0.4}, {"n": "Sopravvissuto", "d": "L'esperienza prevista.", "en": 1.0, "dmg": 1.0, "bite": 1.0}, {"n": "Incubo", "d": "Orde fitte, morsi facili, nessuna pietà.", "en": 1.35, "dmg": 1.35, "bite": 1.7}]
var S: Dictionary = {}
var P := Player.new()
var pl := Run.new()
var structs: Array[W.St] = []
var EN: Array[En] = []
var RAB: Array[Rab] = []
var slot := 1
var running := false
var paused := true
var grass_low := false
var near_ia: W.IAct = null
var near_txt := ""
# comandi
var i_mx := 0.0; var i_mz := 0.0; var i_run := false; var i_fire := false; var i_aim := false; var i_jump := false
# costruzione
var b_on := false; var b_t := ""; var b_r := 0; var b_lvl := 0.0; var b_ok := false; var b_pay := false; var b_pos := Vector3.ZERO; var b_sel: W.St = null; var b_node: MeshInstance3D = null
var pop_t := 0.0

static func ad(a: float, b: float) -> float: return angle_difference(b, a)
static func hyp(a: float, b: float) -> float: return sqrt(a * a + b * b)
func rnd(a: float, b: float) -> float: return randf_range(a, b)
func say(t: String) -> void: UI.say(t)
func caption(t: String) -> void: UI.caption(t)
func sfx(n: String, v := 1.0, x := INF, z := INF, k := "") -> void: Snd.play(n, v, x, z, k)
func it(id: String) -> Dictionary: return D.ITEMS[id]

func mk(id: String, n := 1, st := {}) -> Item:
	var d := it(id); var o := Item.new(); o.id = id; o.n = n; o.st = st.duplicate(true)
	if d.has("gun"): o.st.merge({"dur": 100.0, "ammo": 0, "mods": {}})
	elif d.has("melee"): o.st.merge({"dur": 100.0, "mods": {}})
	if d.has("water"): o.st.merge({"water": d.water})
	if d.has("uses"): o.st.merge({"uses": d.uses})
	return o
func new_body() -> Dictionary:
	var b := {}
	for k: String in D.PARTS: b[k] = {"hp": float(D.PARTS[k][1]), "bleed": 0, "bite": 0, "frac": 0, "dirty": 0}
	return b
func clear_world() -> void:
	for s in structs.duplicate(): W.del_struct(s)
	for e in EN.duplicate(): rm_en(e)
	RAB.clear()
	if not S.is_empty():
		for b: Bag in S.bags.duplicate(): _rm_bag(b)
	for t in W.TREES: if t.gone: W.set_tree(t, true)
	for t in W.PICK: if t.gone: W.set_tree(t, true)
func blank() -> Dictionary:
	var s := {"t": 9.0, "nid": 1, "cont": {}, "stores": {}, "sh": {}, "cut": {}, "picked": {}, "clear": {}, "sk": {}, "done": [], "qc": {}, "rain": 0.0, "rain_to": 0.0, "rain_next": 22.0, "cloud": 0.35, "bags": [], "drop": null, "air": null, "drop_guard": false, "bless": 0.0, "deaths": 0, "beacon": 0.0, "last_day": 0, "raid_t": 0.0, "scav_t": 10.0, "boss_t": 0.0, "diff": 1, "eq": {}, "tas": null, "zai": null, "act": "mel", "tip_build": false}
	for k: String in D.SKILLS: s.sk[k] = {"l": 0, "x": 0.0}
	for id: String in D.SHELTERS: s.sh[id] = {"own": false, "ups": [], "hp": 300.0, "gift": false}
	return s
func new_game(diff := 1) -> void:
	clear_world(); S = blank(); S.diff = diff
	fresh_player(-52, 24)
	S.eq.mel = mk("mazza"); S.eq.testa = mk("berretto"); S.eq.zaino = mk("zainetto"); S.zai = Grid.new(7, 6)
	autoplace(S.tas, mk("coltello")); give("benda", 2); give("fagioli"); give("acqua"); give("stoffa", 2)
	for o: Dictionary in W.DATA.initial: W.add_struct(o)
	for id: String in D.SHELTERS: W.build_shelter(id)
func fresh_player(x: float, z: float) -> void:
	P = Player.new(); P.x = x; P.z = z; P.y = W.ground(x, z); P.body = new_body(); P.born = S.t
	S.eq = {"prim": null, "sec": null, "mel": null, "testa": null, "corpo": null, "zaino": null}; S.tas = Grid.new(D.POCKETS[0], D.POCKETS[1]); S.zai = null; S.act = "mel"

# ---------- salvataggi ----------
func path(n: int) -> String: return "user://partita_%d.sav" % n
func _pg(g) -> Variant: return g.pack() if g else null
func _ug(d) -> Grid:
	if d == null: return null
	var g := Grid.new(d.w, d.h)
	for q in d["items"]: g.items.append(_ui(q))
	return g
func _ui(q) -> Item:
	if q == null: return null
	var i := Item.new(); i.id = q.id; i.n = q.n; i.x = q.x; i.y = q.y; i.r = q.r; i.st = q.st; i.hid = q.hid; return i
func pack() -> Dictionary:
	var o := S.duplicate(); o.v = VERSION; o.when = Time.get_datetime_string_from_system(false, true)
	o.p = {}
	for f: String in Player.F: o.p[f] = P.get(f)
	o.structs = structs.map(func(s: W.St) -> Dictionary: return s.pack())
	o.tas = _pg(S.tas); o.zai = _pg(S.zai); o.eq = {}
	for k: String in S.eq: o.eq[k] = _pg(S.eq[k])
	o.stores = {}; for k: String in S.stores: o.stores[k] = _pg(S.stores[k])
	o.cont = {}; for k in S.cont: o.cont[k] = {"t": S.cont[k].t, "g": _pg(S.cont[k].g)}
	o.bags = S.bags.map(func(b: Bag) -> Dictionary: return {"x": b.x, "y": b.y, "z": b.z, "c": b.c.pack(), "body": b.body, "big": b.big, "t": b.t})
	return o
func save() -> bool:
	if not running or pl.dead or S.is_empty(): return false
	var tmp := path(slot) + ".tmp"; var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null: say("Salvataggio non riuscito: disco pieno o protetto"); return false
	f.store_var(pack()); f.close()
	if FileAccess.file_exists(path(slot)): DirAccess.copy_absolute(path(slot), path(slot) + ".bak")
	return DirAccess.rename_absolute(tmp, path(slot)) == OK
func read_slot(n: int) -> Variant:
	for p in [path(n), path(n) + ".bak"]:
		if not FileAccess.file_exists(p): continue
		var f := FileAccess.open(p, FileAccess.READ)
		if f and f.get_length() > 4:
			var o = f.get_var()
			if o is Dictionary and o.get("v") == VERSION: return o
	return null
func delete_slot(n: int) -> void:
	for p in [path(n), path(n) + ".bak"]: if FileAccess.file_exists(p): DirAccess.remove_absolute(p)
func load_game(o: Dictionary) -> void:
	clear_world(); S = blank()
	for k: String in S: if o.has(k): S[k] = o[k]
	P = Player.new()
	for f: String in Player.F: P.set(f, o.p[f])
	S.tas = _ug(o.tas); S.zai = _ug(o.zai); S.eq = {}
	for k: String in o.eq: S.eq[k] = _ui(o.eq[k])
	S.stores = {}; for k: String in o.stores: S.stores[k] = _ug(o.stores[k])
	S.cont = {}; for k in o.cont: S.cont[k] = {"t": o.cont[k].t, "g": _ug(o.cont[k].g)}
	S.bags = []
	for b: Dictionary in o.bags: _add_bag(b.x, b.y, b.z, _ug(b.c), b.body, b.big, b.t)
	for s: Dictionary in o.structs: W.add_struct(s)
	for id: String in D.SHELTERS: W.build_shelter(id)
	for i in S.cut: W.set_tree(W.TREES[i], false)
	for i in S.picked: W.set_tree(W.PICK[i], false)

# ---------- inventario a griglia ----------
func fits(c: Grid, i: Item, x: int, y: int, r := -1) -> bool:
	if r < 0: r = i.r
	var d := i.d(); var w: int = d.h if r else d.w; var h: int = d.w if r else d.h
	if x < 0 or y < 0 or x + w > c.w or y + h > c.h: return false
	for o in c.items:
		if o != i and x < o.x + o.w() and x + w > o.x and y < o.y + o.h() and y + h > o.y: return false
	return true
func autoplace(c: Grid, i: Item) -> bool:
	if c == null: return false
	var m: int = i.d().st
	if m > 1 and not i.st.has("uses"):
		for o in c.items:
			if o.id == i.id and o.n < m and o != i:
				var d := mini(m - o.n, i.n); o.n += d; i.n -= d
				if i.n <= 0: return true
	for r in [i.r, 1 - i.r]:
		for y in c.h:
			for x in c.w:
				if fits(c, i, x, y, r): i.x = x; i.y = y; i.r = r; c.items.append(i); return true
	return false
func bags() -> Array[Grid]:
	var a: Array[Grid] = []
	if S.zai: a.append(S.zai)
	a.append(S.tas); return a
func give(id: String, n := 1, st := {}) -> void:
	var m: int = it(id).st
	while n > 0:
		var k := mini(n, m); var i := mk(id, k, st)
		if not give_item(i): drop_item(i); say("Zaino pieno: " + it(id).n + " a terra")
		n -= k
func give_item(i: Item) -> bool:
	for b in bags(): if autoplace(b, i): return true
	return false
func sources(near: bool) -> Array[Grid]:
	var a := bags()
	if not near: return a
	for s in structs: if D.STRUCTS[s.t].has("store") and S.stores.has("st_%d" % s.id) and hyp(s.x - P.x, s.z - P.z) < 12 and absf(s.y - P.y) < 14: a.append(S.stores["st_%d" % s.id])
	for id in W.SH: if S.stores.has("sh_" + id) and hyp(W.SH[id].x - P.x, W.SH[id].z - P.z) < 14: a.append(S.stores["sh_" + id])
	return a
func count(id: String, near := false) -> int:
	var n := 0
	for b in sources(near): for i in b.items: if i.id == id: n += i.n
	return n
func take(id: String, n: int, near := false) -> void:
	for b in sources(near):
		for i: Item in b.items.duplicate():
			if i.id == id and n > 0:
				var d := mini(n, i.n); i.n -= d; n -= d
				if i.n <= 0: b.items.erase(i)
func can_pay(c: Dictionary) -> bool:
	for k: String in c: if count(k, true) < c[k]: return false
	return true
func pay(c: Dictionary) -> void:
	for k: String in c: take(k, c[k], true)
func weight() -> float:
	var w := 0.0
	for b in bags():
		for i in b.items:
			w += i.d().kg * i.n
			for m in i.st.get("mods", {}).values(): w += it(m).kg
	for i in S.eq.values(): if i: w += i.d().kg * (1.0 if i.d().c == "arma" else 0.5)
	return w
func max_w() -> float: return 20.0 + S.sk.forza.l * 1.6 + (S.eq.zaino.d().get("carry", 0) if S.eq.zaino else 0) + (6 if S.bless > S.t else 0)
func _add_bag(x: float, y: float, z: float, c: Grid, body := false, big := false, t := 0.0) -> Bag:
	var b := Bag.new(); b.x = x; b.y = y; b.z = z; b.c = c; b.body = body; b.big = big; b.t = t
	b.node = W.mi("sack_big" if big else "sack_body" if body else "sack"); b.node.position = Vector3(x, y, z)
	b.ia = W.IAct.new(); b.ia.x = x; b.ia.y = y + 0.3; b.ia.z = z; b.ia.r = 1.9; b.ia.a = ["bag"]; b.ia.e = b; W.IA.append(b.ia); S.bags.append(b); return b
func _rm_bag(b: Bag) -> void: b.node.queue_free(); W.IA.erase(b.ia); b.ia.e = null; S.bags.erase(b)
func drop_item(i: Item) -> void:
	for b: Bag in S.bags: if hyp(b.x - P.x, b.z - P.z) < 2 and absf(b.y - P.y) < 1 and autoplace(b.c, i): return
	autoplace(_add_bag(P.x + sin(P.yaw) * 0.7, P.y, P.z + cos(P.yaw) * 0.7, Grid.new(8, 10), false, false, S.t).c, i)
func clean_bags() -> void:
	for b: Bag in S.bags.duplicate(): if b.c.items.is_empty() and UI.ext != b.c: _rm_bag(b)

# ---------- bottino ----------
func roll(tbl: String, n: int, c: Grid) -> void:
	var T: Array = D.LOOT[tbl]; var tot := 0.0
	for e: Array in T: tot += e[1]
	for q in n:
		var r := randf() * tot; var e: Array = T[0]
		for a: Array in T:
			r -= a[1]
			if r <= 0: e = a; break
		var d := it(e[0]); var o := mk(e[0], mini(d.st, randi_range(e[2], e[3])))
		if d.has("gun"):
			o.st.dur = float(randi_range(35, 85)); o.st.ammo = randi_range(0, d.gun.mag)
			if randf() < 0.3:
				var ms := D.ITEMS.values().filter(func(m: Dictionary) -> bool: return m.has("slot") and m.slot in d.slots and m.slot != "runa" and (not m.has("only") or d.id in m.only))
				var m: Dictionary = ms.pick_random(); o.st.mods[m.slot] = m.id
		elif d.has("melee"): o.st.dur = float(randi_range(45, 95))
		o.hid = true; autoplace(c, o)
func open_cont(id: int) -> void:
	var d: Dictionary = W.DATA.cont[id]; var fresh: bool = not S.cont.has(id)
	if fresh or S.t - S.cont[id].t > 120 and S.cont[id].g.items.is_empty():
		var g := Grid.new(7, 6); roll(d.tbl, randi_range(int(d.q[0]), int(d.q[1])), g); S.cont[id] = {"g": g, "t": S.t}
	if fresh: qc("searched"); noise(P.x, P.z, 5)
	sfx("open", 0.6); UI.open_grid(d.n, S.cont[id].g)
func open_store(k: String, n: String, sz: Array) -> void:
	if not S.stores.has(k): S.stores[k] = Grid.new(int(sz[0]), int(sz[1]))
	sfx("open", 0.6); UI.open_grid(n, S.stores[k])
func pick_up(id: int) -> void:
	if S.picked.has(id): return
	var t := W.PICK[id]; S.picked[id] = S.t; W.set_tree(t, false)
	give({"pebble": "pietra", "stick": "asse", "shr": "funghi"}[t.k], 2 if t.k == "shr" else 1); sfx("pick")
	V.floater(Vector3(t.x, t.y + 1, t.z), {"pebble": "+1 pietra", "stick": "+1 asse", "shr": "+2 funghi"}[t.k], "sm")

# ---------- abilità e obiettivi ----------
func sk(k: String) -> int: return S.sk[k].l
func xp(k: String, n: float) -> void:
	var s: Dictionary = S.sk[k]
	if s.l >= 10: return
	s.x += n; var need: float = 30.0 * (s.l + 1)
	if s.x >= need: s.x -= need; s.l += 1; say("*%s* sale al livello %d" % [D.SKILLS[k], s.l]); sfx("good", 0.6)
func qc(k: String, n := 1) -> void:
	S.qc[k] = S.qc.get(k, 0) + n
	for q: Dictionary in D.QUESTS:
		if q.id in S.done or S.qc.get(q.k, 0) < q.q: continue
		S.done.append(q.id)
		for i: String in q.r: give(i, q.r[i])
		sfx("good"); caption("Obiettivo completato: *%s*" % q.n)
		say("Ricompensa: " + ", ".join(q.r.keys().map(func(i: String) -> String: return "%d× %s" % [q.r[i], it(i).n])))

# ---------- statistiche arma ----------
func wst(i: Item) -> Dictionary:
	var d := i.d(); var b: Dictionary = d.gun if d.has("gun") else d.get("melee", {}); var o := b.duplicate()
	o.zoom = 1.25; o.hip = 1.0
	for m: String in i.st.get("mods", {}).values():
		var k: Dictionary = it(m).k
		for p: String in k:
			if p == "ergo": o.ergo = o.get("ergo", 50) + k[p]
			elif p in ["zoom", "hip", "bleed", "burn", "slow", "leech", "light"]: o[p] = k[p]
			elif p == "mag": o.mag = roundi(o.mag * k[p])
			else: o[p] = o.get(p, 1.0) * k[p]
	return o
func act_w() -> Item: return S.eq[S.act]
func is_gun(i: Item) -> bool: return i != null and i.d().has("gun")

# ---------- corpo ----------
func armor(p: String) -> float:
	if p == "testa" and S.eq.testa: return S.eq.testa.d().arm
	if (p == "torace" or p.begins_with("braccio")) and S.eq.corpo: return S.eq.corpo.d().arm * (1.0 if p == "torace" else 0.6)
	return 0.0
func hurt(dmg: float, o := {}) -> void:
	if pl.dead: return
	var r := randf(); var p: String = o.get("part", "testa" if r < 0.1 else "torace" if r < 0.42 else "braccioS" if r < 0.6 else "braccioD" if r < 0.78 else "gambaS" if r < 0.89 else "gambaD")
	var b: Dictionary = P.body[p]; var a := 0.0 if o.has("raw") else armor(p); dmg *= (1 - a) * DIFF[S.diff].dmg; b.hp -= dmg
	if b.hp < 0:
		var x: float = -b.hp; b.hp = 0.0
		if p != "torace" and p != "testa": P.body.torace.hp -= x * 0.7
	if not o.has("no_bleed") and randf() < (0.6 if o.has("bullet") else 0.3) * (1 - a): b.bleed = mini(3, b.bleed + 1); b.dirty = 1
	if o.has("bite") and randf() < 0.16 * (1 - a) * DIFF[S.diff].bite:
		b.bite = 1
		if P.inf <= 0: P.inf = 1.0; caption("Ti ha *morso*. L'infezione è cominciata: serve un infuso di *Fiordiluna*.")
	if dmg > 22 and randf() < 0.25 and (p.begins_with("braccio") or p.begins_with("gamba")): b.frac = 1
	P.pain = minf(100, P.pain + dmg * 1.3); pl.hurt_t = 1; pl.shake = minf(1, pl.shake + dmg * 0.02); sfx("hurt"); V.rumble(0.5, 0.3)
	if P.body.testa.hp <= 0 or P.body.torace.hp <= 0: die(o.get("why", "I morti ti hanno raggiunto"))
func die(why: String) -> void:
	if pl.dead: return
	pl.dead = true; pl.why = why; pl.ladder = null; var b := _add_bag(P.x, W.support(P.x, P.z, P.y + 0.2), P.z, Grid.new(10, 14), true, false, S.t)
	for g in bags(): for i in g.items: autoplace(b.c, i)
	for k: String in S.eq: if S.eq[k] and k != "zaino": autoplace(b.c, S.eq[k])
	S.tas = Grid.new(6, 4); S.zai = null; for k: String in S.eq: S.eq[k] = null
	S.deaths += 1; set_build(""); UI.close(true)
	get_tree().create_timer(1.8).timeout.connect(func() -> void: UI.death(why))
func respawn() -> void:
	var x := -52.0; var z := 24.0; var y := INF
	for k: String in S.sh: if S.sh[k].own: x = W.SH[k].spot[0]; y = W.SH[k].spot[1]; z = W.SH[k].spot[2]; break
	for k: String in S.sk: S.sk[k].x = 0.0; S.sk[k].l = int(S.sk[k].l * 0.6)
	fresh_player(x, z); if y != INF: P.y = y
	S.eq.mel = mk("mazza"); S.eq.testa = mk("berretto"); give("benda", 2); give("acqua"); give("fagioli"); pl = Run.new()
	for e in EN.duplicate(): if hyp(e.x - x, e.z - z) < 25: rm_en(e)
	V.refresh_held(); save()
func _worst(f: Callable) -> String:
	var bk := ""; var bv := 0.0
	for k: String in P.body:
		var v := float(f.call(P.body[k], k))
		if v > bv: bv = v; bk = k
	return bk
func heal(k: String, n: float) -> void: P.body[k].hp = minf(D.PARTS[k][1], P.body[k].hp + n)
func use_med(kind: String, i: Item) -> bool:
	var b := P.body; var ok := false; var bon := 1 + sk("medicina") * 0.08
	match kind:
		"benda":
			var k := _worst(func(q: Dictionary, _k: String) -> float: return q.bleed)
			if k == "": k = _worst(func(q: Dictionary, n: String) -> float: return D.PARTS[n][1] - q.hp if D.PARTS[n][1] - q.hp > 8 else 0.0)
			if k != "": b[k].bleed = 0; heal(k, 8 * bon); ok = true; say("Bendi: " + D.PARTS[k][0].to_lower())
		"disinf":
			for k: String in b: if b[k].dirty: b[k].dirty = 0; ok = true
			if P.sick > 20: ok = true
			if ok: P.sick = maxf(0, P.sick - 10); say("Ferite pulite")
		"stecca":
			var k := _worst(func(q: Dictionary, _k: String) -> float: return q.frac)
			if k != "": b[k].frac = 0; heal(k, 12); ok = true; say("Frattura immobilizzata")
		"dolore": P.pain = 0; ok = true
		"antib": P.sick = maxf(0, P.sick - 60); P.inf = maxf(1, P.inf - 15) if P.inf > 0 else 0.0; ok = true; say("Febbre in calo")
		"luna":
			if P.inf > 0: P.inf = 0; caption("La *Fiordiluna* spegne l'infezione.")
			for k: String in b: b[k].bite = 0; heal(k, 15)
			P.panic = 0; P.sick = 0; sfx("magic"); ok = true
		"kit":
			for k: String in b: b[k].bleed = 0; b[k].dirty = 0; heal(k, 22 * bon)
			ok = true
	if not ok: say("Non ti serve ora"); return false
	xp("medicina", 6); sfx("swing", 0.4)
	if i.st.get("uses", 1) > 1: i.st.uses -= 1; return false
	return true
func eat(i: Item) -> bool:
	var d := i.d()
	if d.f > 0 and P.food > 97 and d.get("s", 0) <= 0: say("Sei sazio"); return false
	P.food = clampf(P.food + d.f, 0, 100); P.water = clampf(P.water + d.get("s", 0), 0, 100); P.panic = clampf(P.panic + d.get("panic", 0), 0, 100)
	if randf() < d.get("ill", 0.0) * (1 - sk("cucina") * 0.05): P.sick = minf(100, P.sick + 30); say("Lo stomaco si ribella…")
	sfx("eat" if d.f >= d.get("s", 0) else "drink")
	if d.has("ret"): give.call_deferred(d.ret)
	return true
func use_item(i: Item, c: Grid) -> void:
	var d := i.d(); var used := false
	if d.has("med"): used = use_med(d.med, i)
	elif d.c == "cibo": used = eat(i)
	elif i.id == "kit_pulizia":
		var w := act_w()
		if w == null or not w.st.has("dur"): say("Impugna l'arma da sistemare"); return
		w.st.dur = 100.0; pl.jam = false; used = true; say(w.d().n + " come nuova")
	if used:
		i.n -= 1
		if i.n <= 0: c.items.erase(i)
func any_b(k: String) -> bool:
	for b: Dictionary in P.body.values(): if b[k]: return true
	return false
func quick_use(kind: String) -> void:
	var f: Array
	if kind == "med": f = ["benda", "kit_medico"] if any_b("bleed") else ["stecca"] if any_b("frac") else ["infuso_luna", "antibiotici"] if P.inf > 0 else ["benda", "kit_medico"]
	elif kind == "food": f = ["stufato", "carne_cotta", "patate_forno", "frittata", "fagioli", "pesche", "zuppa", "cavolo", "pomodoro", "fragola", "carota", "cioccolato"]
	else: f = ["acqua", "pesche", "fragola", "zuppa"]
	for id: String in f: for b in bags(): for i in b.items: if i.id == id: use_item(i, b); return
	say({"med": "Niente per curarti", "food": "Niente da mangiare", "water": "Niente da bere"}[kind])
func survive(h: float) -> void: ## h ore di gioco
	P.food = maxf(0, P.food - h * 2.5); P.water = maxf(0, P.water - h * (3.6 + (2 if pl.run else 0)))
	if not pl.sleep: P.energy = maxf(0, P.energy - h * 3.4)
	var hr := fmod(S.t, 24.0); var ins := pl.inside(); var amb: float = 13 + 8 * cos((hr - 14) / 24 * TAU) - S.rain * 5 - P.wet / 100 * 7
	var warm: float = (S.eq.corpo.d().warm if S.eq.corpo else 0) + (S.eq.testa.d().warm if S.eq.testa else 0) + (6 if ins else 0) + (14 if pl.near_fire else 0) + (4 if S.bless > S.t else 0)
	P.cold = clampf((9 - amb - warm) * 8, 0, 100)
	if S.rain > 0.2 and not ins: P.wet = minf(100, P.wet + h * 120)
	else: P.wet = maxf(0, P.wet - h * (160 if pl.near_fire else 35))
	P.sick = clampf(P.sick + h * (3 if P.cold > 40 else -3), 0, 100)
	var b := P.body; var dr := 0
	for k: String in b:
		var q: Dictionary = b[k]
		if q.bleed: dr += q.bleed; q.hp = maxf(1 if k == "testa" else 0, q.hp - h * 22 * q.bleed); b.torace.hp -= h * 9 * q.bleed
		if q.dirty and not q.bleed: P.sick = minf(100, P.sick + h * 2.2)
	if P.food <= 0 or P.water <= 0: b.torace.hp -= h * (7 if P.water <= 0 else 3.5)
	if P.sick > 75: b.torace.hp -= h * 2.5
	if P.inf > 0:
		P.inf += h * 2.1
		if P.inf > 60: b.torace.hp -= h * 1.5
		if P.inf >= 100: die("L'infezione ha vinto"); return
	if dr == 0 and P.food > 30 and P.water > 30 and P.sick < 50 and P.inf < 60:
		for k: String in b: heal(k, h * (4.5 if pl.sleep else 1.3) * (1.5 if P.food > 70 else 1.0))
	P.pain = maxf(0, P.pain - h * 28)
	if b.torace.hp <= 0: die("Dissanguamento" if dr else "Disidratazione" if P.water <= 0 else "Fame" if P.food <= 0 else "Le tue condizioni sono peggiorate")

# ---------- tempo ----------
func hour() -> float: return fmod(S.t, 24.0)
func is_night() -> bool: return hour() < 5.6 or hour() > 20.4
func night_k() -> float: return W.smooth(18.6, 21, hour()) if hour() > 12 else 1 - W.smooth(4.8, 7, hour())
func day_n() -> int: return int(S.t / 24) + 1
func red_moon() -> bool: var d := day_n(); return d % 7 == 0 and hour() > 19.5 or d > 1 and (d - 1) % 7 == 0 and hour() < 5.5

# ---------- nemici ----------
func noise(x: float, z: float, r: float) -> void:
	for e in EN:
		if e.dead or e.st == "chase": continue
		if hyp(e.x - x, e.z - z) >= r: continue
		if not e.hum: e.st = "hear"; e.tx = x + rnd(-2, 2); e.tz = z + rnd(-2, 2); e.mem = 12 + randf() * 6
		elif e.st == "idle": e.st = "alert"; e.tx = x; e.tz = z; e.mem = 10
func spawn(k: String, x: float, z: float) -> En:
	var K: Dictionary = D.KIND[k]; var e := En.new(); e.k = k; e.K = K; e.x = x; e.z = z; e.y = W.ground(x, z); e.yaw = randf() * TAU; e.hp = K.hp * (1 + minf(1, S.t / 24 / 40)); e.tx = x; e.tz = z; e.ph = randf() * 9
	e.spd = K.spd * rnd(0.8, 1.2) * (1.6 if k == "zomb" and randf() < 0.2 else 1.0); e.s = K.s * rnd(0.94, 1.06); e.moan = rnd(3, 12)
	e.skin = W.hx(K.skin.pick_random()); e.shirt = W.hx(D.CLOTH.pick_random()); e.pant = W.hx(D.PANT.pick_random()); e.hair = W.hx([0x3a2a1c, 0x6a4020, 0x1e1a18, 0xb98a4c, 0x8a8a88].pick_random())
	if randf() < 0.22: e.hat = W.hx(D.CLOTH.pick_random())
	e.skirt = randf() < 0.2; e.bald = randf() < 0.2
	match k:
		"bruto": e.shirt = W.hx(0x55603f); e.skirt = false
		"cort": e.shirt = W.hx(0x6a4428); e.pant = W.hx(0x5a3a24); e.bald = true; e.hat = Color(0, 0, 0, 0); e.skirt = false
		"spora": e.shirt = W.hx(0x4a7a74)
		"predone": e.shirt = W.hx([0x55603f, 0x6a5a42, 0x4a4a48].pick_random()); e.hat = W.hx([0x3a4030, 0x2c2c2e, 0x8a3a2a].pick_random()); e.skirt = false; e.home = Vector2(x, z)
		"scav", "capo": _dress_scav(e, k == "capo")
	e.hum = k in ["predone", "scav", "capo"]
	if k == "predone": e.w = "carabina" if randf() < 0.8 else "caccia"; e.vest_c = W.hx(0x3f4632)
	EN.append(e); return e
func cell(x: float, z: float) -> Vector2i: return Vector2i(floori(x / 40), floori(z / 40))
func population(dt: float) -> void:
	pop_t -= dt
	if pop_t > 0: return
	pop_t = 0.7; var d := day_n(); var nk := night_k(); var rm := red_moon(); var alive := 0
	for e in EN.duplicate():
		if not e.dead and e.home == null:
			if hyp(e.x - P.x, e.z - P.z) > 105: rm_en(e)
			else: alive += 1
	var cl := minf(0.8, S.clear.get(cell(P.x, P.z), 0) * 0.02)
	var want := minf(80 if grass_low else 125, (((34 if W.is_town(P.x, P.z) else 12) + d * 1.2) * (1 + nk * 0.8) * (1 - cl) + (45 if rm else 0)) * DIFF[S.diff].en)
	for q in mini(5 if rm else 3, ceili(want - alive)):
		var a := randf() * TAU; var r := rnd(46, 82); var x := P.x + cos(a) * r; var z := P.z + sin(a) * r
		if absf(x) > 215 or absf(z) > 205 or W.ground(x, z) < 0.9 or d == 1 and S.t < 11 and r < 56: continue
		var inh := false
		for h in W.HOUSES: if absf(x - h.x) < h.w / 2 + 0.6 and absf(z - h.z) < h.d / 2 + 0.6 and randf() < 0.7: inh = true; break
		if inh: continue
		var u := randf(); var f := W.forest(x, z) > 0.5; var k := "zomb"
		if u < 0.03 + nk * 0.09 + d * 0.004: k = "corr"
		elif u < 0.05 + d * 0.006 and d > 1: k = "urla"
		elif u < 0.075 + d * 0.008 and d > 2: k = "bruto"
		elif f and u < 0.3 + nk * 0.2 and d > 1: k = "cort"
		elif f and nk > 0.5 and u < 0.65: k = "spora"
		var e := spawn(k, x, z)
		if rm or nk > 0.6 and randf() < 0.2: e.st = "hear"; e.tx = P.x + rnd(-8, 8); e.tz = P.z + rnd(-8, 8); e.mem = 40
	_scavs()
	var md := hyp(P.x - 70, P.z + 130)
	if S.raid_t < S.t and md < 110 and md > 40:
		S.raid_t = S.t + 72
		for i in 4: spawn("predone", 70 + rnd(-9, 9), -130 + rnd(-9, 9))
func has(id: String, u: String) -> bool: return u in S.sh[id].ups
func _in_house(x: float, z: float) -> W.House:
	for h in W.HOUSES: if absf(x - h.x) < h.w / 2 and absf(z - h.z) < h.d / 2: return h
	return null
func _nav(e: En) -> Variant: ## punto verso cui andare, o null se è già al suo posto
	if e.st != "chase": return Vector2(e.tx, e.tz)
	for id in W.SH:
		var s := W.SH[id]; var R := 8.6 if id == "torre" else 8.0 if id == "sequoia" else 5.6; var pd := hyp(P.x - s.x, P.z - s.z); var up := P.y - s.y
		if not (pd < (8.5 if id == "torre" else 11.0) and (up > 2.6 or id != "torre" and pd < R)): continue
		var ed := hyp(e.x - s.x, e.z - s.z)
		if id == "torre":
			if e.y > s.y + 8: return Vector2(e.tx, e.tz)
			if S.sh[id].hp <= 0 and not has(id, "ret"):
				if hyp(e.x - s.ladder.x, e.z - s.ladder.z) < 1.1: e.climb = s.ladder
				return Vector2(s.ladder.x, s.ladder.z + 0.3)
			e.siege = id
			if e.sa == INF: e.sa = randf() * TAU
			return null if ed < R - 1.2 else Vector2(s.x + cos(e.sa) * (R - 1.6), s.z + sin(e.sa) * (R - 1.6))
		var da := PI / 2 if id == "sequoia" else PI; var ea := atan2(e.z - s.z, e.x - s.x)
		if ed < s.R:
			if up > e.y - s.y + 1.6 or P.y > e.y + 1.6:
				for c in s.cols:
					if c.k == W.HELIX and e.y >= c.y0 - 0.8 and e.y < c.y1 - 0.3:
						var t := fposmod(ea - c.a0, TAU); var on := ed > c.r0 and t < c.a1 - c.a0; var r := (c.r0 + minf(c.r1, s.R)) / 2; var a := ea + 0.5 if on else c.a0 + 0.12
						if not on and hyp(s.x + cos(a) * r - e.x, s.z + sin(a) * r - e.z) > 1 and ed > r - 1 and t < PI: return Vector2(s.x + cos(ea - 0.6) * 2, s.z + sin(ea - 0.6) * 2)
						return Vector2(s.x + cos(a) * r, s.z + sin(a) * r)
			return Vector2(e.tx, e.tz)
		e.siege = id; var df := absf(ad(ea, da)); var rr := s.R + 4 if ed > s.R + 4.5 or df > 0.25 else s.R - 1.5
		if df > 0.6 and ed < s.R + 6: var g := ea + clampf(ad(da, ea), -0.6, 0.6); return Vector2(s.x + cos(g) * (s.R + 4.4), s.z + sin(g) * (s.R + 4.4))
		return Vector2(s.x + cos(da) * rr, s.z + sin(da) * rr)
	var a := pl.in_h; var b := _in_house(e.x, e.z)
	if a != b:
		var h := b if b else a; var inn := b != null
		var al := absf(e.z - h.dz) if h.dn.x != 0 else absf(e.x - h.dx)
		if al > 0.45:
			if not inn:
				var ax := h.dn.x != 0; var s := (e.x - h.x) * h.dn.x + (e.z - h.z) * h.dn.y; var half := (h.w if ax else h.d) / 2; var side := (h.d if ax else h.w) / 2
				if s < half + 0.5:
					var lat := e.z - h.z if ax else e.x - h.x; var sd := 1.0 if lat >= 0 else -1.0; var l := half + 2.2 if absf(lat) > side + 0.7 else s; var L := sd * (side + 1.3)
					return Vector2(h.x + h.dn.x * l, h.z + L) if ax else Vector2(h.x + L, h.z + h.dn.y * l)
			var q := -1.0 if inn else 1.3; return Vector2(h.dx + h.dn.x * q, h.dz + h.dn.y * q)
		var q := 0.9 if inn else -0.9; return Vector2(h.dx + h.dn.x * q, h.dz + h.dn.y * q)
	return Vector2(e.tx, e.tz)
func _totem(x: float, z: float) -> bool:
	for s in structs: if s.t == "totem" and hyp(s.x - x, s.z - z) < 9: return true
	return false
func can_see(e: En, far: float) -> bool:
	var dx := P.x - e.x; var dz := P.z - e.z; var d := hyp(dx, dz)
	if d > far or absf(ad(atan2(dx, dz), e.yaw)) > 1.25 and d > 3: return false
	return W.los(Vector3(e.x, e.y + 1.55 * e.s, e.z), Vector3(P.x, P.y + (0.8 if pl.crouch else 1.4), P.z))
func upd_enemies(dt: float) -> void:
	var nk := night_k(); var rm := red_moon(); var seen := 0; pl.fr += 1
	var sneak := (0.45 if pl.crouch else 1.35 if pl.run else 1.0) * (1 - sk("furtivita") * 0.05) * (1 + nk * 0.7 if pl.light else 1.0)
	var totems := structs.any(func(s: W.St) -> bool: return s.t == "totem"); var spikes: Array[W.St] = structs.filter(func(s: W.St) -> bool: return s.t == "spuntoni")
	var i := EN.size()
	while i > 0:
		i -= 1
		if i >= EN.size(): continue
		var e := EN[i]
		if e.dead:
			e.dt += dt
			if e.dt < 3: var g := W.support(e.x, e.z, e.y); if e.y > g: e.y = maxf(g, e.y - dt * 7)
			if e.dt > 150 or e.dt > 25 and hyp(e.x - P.x, e.z - P.z) > 50: rm_en(e)
			continue
		# i lontani si aggiornano meno spesso
		var fd := absf(e.x - P.x) + absf(e.z - P.z); var every := 1 if fd < 38 else 2 if fd < 70 else 4
		e.acc += dt
		if (pl.fr + i) % every: continue
		_enemy(e, i, minf(e.acc, 0.12), nk, rm, sneak, totems, spikes); e.acc = 0
		if not e.dead and e.st == "chase" and not e.hum: seen += 1
	P.panic = clampf(P.panic + (minf(seen, 8) * 1.6 if seen else -5.0) * dt * (0.5 if S.bless > S.t else 1.0), 0, 100)
func _enemy(e: En, i: int, dt: float, nk: float, rm: bool, sneak: float, totems: bool, spikes: Array[W.St]) -> void:
	var dx := P.x - e.x; var dz := P.z - e.z; var d := hyp(dx, dz); var dy := P.y - e.y
	e.hit_t = maxf(0, e.hit_t - dt * 4); e.atk = maxf(0, e.atk - dt)
	if e.burn > 0: e.burn -= dt; e.hp -= dt * (55 if e.k == "cort" else 22)
	if e.bleed > 0: e.bleed -= dt; e.hp -= dt * 9
	if e.hp <= 0: kill(e); return
	if e.slow > 0: e.slow -= dt
	if e.stun > 0:
		e.stun -= dt; var q := W.resolve(Vector2(e.x + e.kx * dt, e.z + e.kz * dt), 0.35 * e.s, e.y, 1.6, true); e.x = q.x; e.z = q.y; e.kx *= 0.9; e.kz *= 0.9
		e.y = maxf(W.support(e.x, e.z, e.y), e.y - dt * 8); return
	if e.climb != null:
		var L = e.climb; e.x = lerpf(e.x, L.x, 0.1); e.z = lerpf(e.z, L.z, 0.1); e.yaw = atan2(L.ex - L.x, L.ez - L.z); e.y += dt * 0.95; e.ph += dt * 5
		if e.y >= L.y1: e.x = L.ex; e.z = L.ez; e.y = L.y1 + 0.05; e.climb = null
		return
	if e.hum: _human(e, dt, d); return
	if _bite_human(e, dt, i): return
	if (pl.fr + i * 3) % 8 < 2 and not pl.dead and e.st != "chase" or e.st == "chase" and (pl.fr + i) % 12 == 0:
		var far := (11.0 if pl.inside() else lerpf(26, 15, nk)) * sneak * (1.6 if rm else 1.0)
		if not pl.dead and (d < 1.6 + (1.6 * sneak if pl.moving else 0.0) and absf(dy) < 2.5 or can_see(e, far)):
			if e.st != "chase":
				if e.st != "hear" and d < 30 and randf() < 0.6: sfx("moan", 0.8, e.x, e.z)
				if e.k == "urla": sfx("scream", 1, e.x, e.z); noise(e.x, e.z, 60); V.floater(Vector3(e.x, e.y + 2.2, e.z), "IIIIH!", "red")
			e.st = "chase"; e.mem = 10 + randf() * 5
	e.mem -= dt
	if e.st == "chase":
		e.tx = P.x; e.tz = P.z
		if e.mem <= 0 or pl.dead: e.st = "hear"; e.mem = 8
	elif e.st == "hear":
		if e.mem <= 0 or hyp(e.tx - e.x, e.tz - e.z) < 1.2: e.st = "idle"
	elif e.mem <= 0:
		e.mem = rnd(4, 11)
		if randf() < 0.6: e.tx = e.x + rnd(-9, 9); e.tz = e.z + rnd(-9, 9)
		else: e.tx = e.x; e.tz = e.z
	e.siege = ""; var nt = _nav(e)
	var spd := e.spd * (1.0 if e.st == "chase" else 0.8 if e.st == "hear" else 0.42) * (1 + nk * 0.3) * (1.25 if rm else 1.0) * (0.4 if e.slow > 0 else 1.0)
	if totems and (e.k == "zomb" or e.k == "corr") and i % 3 and _totem(e.x, e.z) or e.siege == "sequoia" and has("sequoia", "cuo"): spd *= 0.3
	e.up = e.st == "chase" and dy > 1.8 and d < 14; var mv := 0.0
	if nt != null:
		var ax: float = nt.x - e.x; var az: float = nt.y - e.z; var l := hyp(ax, az)
		if l > 0.4 and not (e.st == "chase" and d < 0.95 and absf(dy) < 1.5):
			var a := atan2(ax, az)
			if e.side != 0:
				a += e.side; e.side_t -= dt
				if e.side_t <= 0: e.side = 0
			e.yaw += clampf(ad(a, e.yaw), -dt * 5, dt * 5); var st := minf(spd * dt, l); var ox := e.x; var oz := e.z; var p := Vector2(e.x + sin(e.yaw) * st, e.z + cos(e.yaw) * st)
			if d < 45:
				for j in range(maxi(0, i - 30), i):
					var o := EN[j]
					if o.dead: continue
					var qx := p.x - o.x; var qz := p.y - o.z; var q := qx * qx + qz * qz; var m := 0.42 * (e.s + o.s)
					if q < m * m and q > 1e-5 and absf(o.y - e.y) < 1.5: var w := sqrt(q); var f := (m - w) * 0.35; p.x += qx / w * f; p.y += qz / w * f; o.x -= qx / w * f * 0.6; o.z -= qz / w * f * 0.6
			p = W.resolve(p, 0.34 * e.s, e.y, 1.6, true); var hit := W.last_hit
			if W.ground(p.x, p.y) > -0.7: e.x = p.x; e.z = p.y
			mv = hyp(e.x - ox, e.z - oz) / maxf(dt, 0.001)
			if mv < spd * 0.35: e.blk += dt
			else: e.blk = maxf(0, e.blk - dt * 2)
			if e.blk > 0.35 and hit:
				if hit.s and e.st != "idle":
					if e.atk <= 0: _bash(e, hit.s)
				elif hit.sh != "": e.siege = hit.sh
				elif hit.thin and hit.k == W.BOX and hit.y1 - e.y < 1.7:
					if hit.x1 - hit.x0 < hit.z1 - hit.z0: e.x = hit.x1 + 0.5 if e.x < hit.x0 else hit.x0 - 0.5
					else: e.z = hit.z1 + 0.5 if e.z < hit.z0 else hit.z0 - 0.5
					e.stun = 0.7; e.kx = 0; e.kz = 0; e.blk = 0
				elif e.side == 0: e.side = (1 if randf() < 0.5 else -1) * rnd(0.9, 1.7); e.side_t = rnd(0.7, 1.8); e.blk = 0
	if e.siege != "":
		var sh := W.SH[e.siege]; var s: Dictionary = S.sh[e.siege]
		if s.hp > 0 and e.atk <= 0 and (nt == null or hyp(e.x - sh.x, e.z - sh.z) < sh.R + (2.8 if e.siege == "torre" else 4.2)):
			e.atk = 1.7; e.anim = 0.5; s.hp -= (5 if e.k == "bruto" else 1) * (1.3 if rm else 1.0) * 0.8; pl.siege = 2
			if randf() < 0.35: sfx("chop", 0.5, e.x, e.z)
			if s.hp <= 0:
				s.hp = 0.0; caption(("Le gambe della torre *cedono*: riparala!" if has("torre", "ret") else "La base ha ceduto: i morti si *arrampicano*!") if e.siege == "torre" else "La porta è *sfondata*!"); sfx("boom"); V.floater(Vector3(sh.x, sh.y + 2.5, sh.z), "CRASH!", "red"); W.build_shelter(e.siege)
	var g := W.support(e.x, e.z, e.y)
	if e.y > g + 0.02: e.vy -= dt * 18; e.y = maxf(g, e.y + e.vy * dt)
	else: e.y = g; e.vy = 0
	if not spikes.is_empty() and (pl.fr + i) % 20 == 0:
		for s in spikes:
			if hyp(s.x - e.x, s.z - e.z) < 1.35 and absf(s.y - e.y) < 1:
				s.hp -= 5; e.slow = 1; hit_en(e, 24, {})
				if s.hp <= 0: W.del_struct(s)
				break
		if e.dead: return
	e.ph += dt * (minf(9, 2.4 + mv * 2.2) if mv > 0.1 else 0.8); e.mv = mv
	if e.anim > 0: e.anim -= dt
	if d < 1.15 * e.s and absf(dy) < 1.4 and e.st == "chase" and not pl.dead and e.atk <= 0: e.atk = 1.35; e.anim = 0.55; e.wind = 0.32
	if e.wind > 0:
		e.wind -= dt
		if e.wind <= 0 and d < 1.45 * e.s and absf(dy) < 1.4: hurt(e.K.dmg * rnd(0.75, 1.25), {"bite": 1, "why": e.K.n + " ti ha abbattuto"}); e.wind = 0
	e.moan -= dt
	if e.moan < 0:
		e.moan = rnd(5, 16)
		if d < 40: sfx("moan", 0.55, e.x, e.z)
func _bash(e: En, s: W.St) -> void:
	e.atk = 1.2; e.anim = 0.5; s.hp -= e.K.dmg * (2.4 if e.k == "bruto" else 1.1); sfx("chop", 0.7, e.x, e.z); noise(e.x, e.z, 9); V.shake_struct(s)
	if s.hp <= 0:
		V.floater(Vector3(s.x, s.y + 1.5, s.z), "CRACK!", "red"); V.burst(Vector3(s.x, s.y + 1, s.z), W.hx(0x9a6236), 24, 2.5); sfx("fall", 0.7, s.x, s.z); var k := "st_%d" % s.id
		if S.stores.has(k) and not S.stores[k].items.is_empty(): _add_bag(s.x, s.y, s.z, S.stores[k], false, false, S.t); S.stores.erase(k)
		W.del_struct(s)
# ---------- umani: predoni, scav, il Rottamaio ----------
const GUNS := {"pistola": {"dmg": 11.0, "b": [1, 3], "gap": 0.28, "cd": [0.9, 1.8], "r": 27.0, "acc": 0.55, "n": 42.0}, "pompa": {"dmg": 30.0, "b": [1, 1], "gap": 0.0, "cd": [1.3, 2.1], "r": 15.0, "acc": 0.72, "n": 62.0}, "carabina": {"dmg": 13.0, "b": [2, 4], "gap": 0.16, "cd": [1.1, 2.2], "r": 40.0, "acc": 0.6, "n": 66.0}, "caccia": {"dmg": 40.0, "b": [1, 1], "gap": 0.0, "cd": [2.6, 3.8], "r": 58.0, "acc": 0.66, "n": 78.0}}
const AMMO := {"pistola": "m9", "pompa": "cal12", "carabina": "c556", "caccia": "c308"}
const POI := [Vector2(62, 24), Vector2(20, 24), Vector2(20, 108), Vector2(62, 108), Vector2(-14, 70), Vector2(40, 74), Vector2(100, 74), Vector2(-60, 74), Vector2(-112, 70), Vector2(-52, 14), Vector2(-36, -20), Vector2(-6, 14), Vector2(66, -96), Vector2(-90, -74), Vector2(150, -46), Vector2(120, 40)]
const TALK := {"see": ["Contatto!", "Eccolo!", "Laggiù!", "Fuoco, fuoco!", "Quello zaino è mio!"], "zomb": ["Morti!", "Ne arrivano!", "Buttali giù!"], "hurt": ["Mi hanno preso!", "Sanguino!", "Copritemi!"], "hear": ["Hai sentito?", "Chi va là?", "Vado a vedere"], "warn": ["Stai alla larga!", "Un altro passo e sparo!", "Questa zona è nostra!"], "loot": ["Niente, solo ruggine", "Questo lo tengo", "Guarda qui…"], "lost": ["L'ho perso", "Sarà scappato"]}
func talk(e: En, k: String, p := 1.0) -> void:
	if randf() < p and hyp(e.x - P.x, e.z - P.z) < 38: V.floater(Vector3(e.x, e.y + 2.15 * e.s, e.z), TALK[k].pick_random(), "sm")
func _dress_scav(e: En, boss: bool) -> void:
	e.skirt = false; e.bald = false; e.wary = not boss and randf() < 0.3; e.home = Vector2(e.x, e.z)
	if boss: e.w = "pompa"; e.shirt = W.hx(0x3b3430); e.pant = W.hx(0x2c2c2e); e.vest_c = W.hx(0x8a4a24); e.pack_c = W.hx(0x55432c); e.hat = W.hx(0x9a5a2a); return
	var u := randf() + day_n() * 0.012; e.w = "coltello" if u < 0.08 else "mazza" if u < 0.18 else "ascia" if u < 0.25 else "pistola" if u < 0.62 else "pompa" if u < 0.83 else "caccia" if u < 0.9 else "carabina"
	e.shirt = W.hx([0x4a5560, 0x6b5a44, 0x5a3f3a, 0x3f4a3c, 0x77705f, 0x2f3b4a].pick_random()); e.pant = W.hx([0x39404a, 0x4a4438, 0x2f3230].pick_random()); e.hat = W.hx([0x23262a, 0x4a3a30, 0x5a6048, 0x7a2f26].pick_random()) if randf() < 0.8 else Color(0, 0, 0, 0)
	if randf() < 0.65: e.pack_c = W.hx([0x5a4a34, 0x40503e, 0x6a3f2a, 0x3a4450].pick_random())
	if randf() < 0.3: e.vest_c = W.hx([0x4a4f3a, 0x33363a].pick_random())
func _scavs() -> void: ## gruppi che girano tra i luoghi, frugano e se ne vanno; il capo sta al garage
	var n := 0; var boss := false
	for e in EN.duplicate():
		if e.dead or not e.k in ["scav", "capo"]: continue
		if hyp(e.x - P.x, e.z - P.z) > 150: rm_en(e); continue
		n += 1; boss = boss or e.k == "capo"
	var bd := hyp(P.x - 62, P.z - 117)
	if not boss and S.t >= S.boss_t and day_n() > 1 and bd < 95 and bd > 34:
		S.boss_t = S.t + 24; var b := spawn("capo", 62, 107); b.home = Vector2(62, 107)
		for i in 2: var g := spawn("scav", 62 + rnd(-6, 6), 106 + rnd(-3, 3)); g.w = ["pompa", "carabina"][i]; g.wary = false; g.home = Vector2(62, 107); g.search = 9999
		if bd < 90: caption("Al garage c'è il *Rottamaio* con le sue guardie.")
	if S.t < S.scav_t: return
	S.scav_t = S.t + rnd(1.6, 4.0) / DIFF[S.diff].en * (1.6 if is_night() else 1.0)
	if n >= 3 + mini(5, day_n()): return
	var o := []
	for p: Vector2 in POI: var d := hyp(p.x - P.x, p.y - P.z); if d > 48 and d < 115: o.append(p)
	if o.is_empty(): return
	var c: Vector2 = o.pick_random(); var k := randi_range(1, 2 if day_n() < 3 else 3)
	for i in k: var e := spawn("scav", c.x + rnd(-3, 3), c.y + rnd(-3, 3)); e.home = c
func _pick_foe(e: En) -> void: ## il bersaglio: il giocatore se visibile, altrimenti il morto o il rivale più vicino
	var G0: Dictionary = GUNS.get(e.w, {"r": 24.0}); var far := maxf(30.0, G0.r) * (0.7 if pl.crouch else 1.0) * (0.6 if is_night() and not pl.light else 1.0)
	e.see = not pl.dead and can_see(e, far); var pd := hyp(P.x - e.x, P.z - e.z); var b: En = null; var bd := 20.0
	for o in EN:
		if o == e or o.dead or o.hum and (o.k == "predone") == (e.k == "predone"): continue
		var d := hyp(o.x - e.x, o.z - e.z)
		if d < bd and absf(o.y - e.y) < 5: bd = d; b = o
	if b and (not e.see or bd < pd * 0.45) and W.los(Vector3(e.x, e.y + 1.5, e.z), Vector3(b.x, b.y + 1.2, b.z)):
		if e.foe == null: talk(e, "zomb", 0.35)
		e.foe = b; e.see = false
	else: e.foe = null
func _human(e: En, dt: float, d: float) -> void:
	if e.foe and e.foe.dead: e.foe = null
	e.pick -= dt
	if e.pick <= 0: e.pick = rnd(0.1, 0.16); _pick_foe(e) # a tempo, non a fotogrammi: i lontani ne saltano
	e.t2 -= dt; e.ph += dt * (minf(10, 2.5 + e.mv * 2.4) if e.mv > 0.1 else 1.0); var gun: Dictionary = GUNS.get(e.w, {}); var melee := gun.is_empty()
	# gli scav diffidenti avvertono prima di sparare
	var hold := false
	if e.see and e.wary and e.foe == null:
		hold = d > 9 and e.warned < 9 and not (pl.aim and d < 25)
		if e.warned == 0: talk(e, "warn")
		e.warned += dt; if not hold: e.wary = false
	var tgt := e.foe != null or e.see and not pl.dead; var tp := Vector3(e.foe.x, e.foe.y, e.foe.z) if e.foe else P.v(); var td := hyp(tp.x - e.x, tp.z - e.z)
	if tgt:
		if e.st != "shoot":
			e.st = "shoot"; e.t2 = rnd(0.7, 1.4)
			if e.see and not hold: talk(e, "see", 0.8); _alert_mates(e)
		e.mem = 7; e.tx = tp.x; e.tz = tp.z
	elif e.st == "shoot":
		e.mem -= dt
		if e.mem < 0 or pl.dead and e.foe == null: e.st = "alert"; e.mem = 8; talk(e, "lost", 0.6)
	# ferito: arretra una volta e si fascia
	if e.hp < e.K.hp * 0.38 and not e.healed: e.healed = true; e.flee = 5.5; talk(e, "hurt")
	if e.flee > 0:
		e.flee -= dt
		if e.flee <= 0: e.hp = minf(e.K.hp, e.hp + e.K.hp * 0.4)
	if e.st in ["shoot", "alert"] and e.flee <= 0: e.yaw += clampf(ad(atan2(e.tx - e.x, e.tz - e.z), e.yaw), -dt * 6, dt * 6)
	if e.atk > 0 and e.wind > 0:
		e.wind -= dt
		if e.wind <= 0 and tgt and td < 1.9 and absf(tp.y - e.y) < 1.5: _human_hits(e, 17.0 if e.w == "coltello" else 22.0, false)
	if e.anim > 0: e.anim -= dt
	if tgt and not hold and e.flee <= 0 and absf(ad(atan2(e.tx - e.x, e.tz - e.z), e.yaw)) < 0.4:
		if melee or td < 1.5:
			if td < 1.7 and e.atk <= 0: e.atk = 1.1; e.anim = 0.55; e.wind = 0.3; sfx("swing", 0.8, e.x, e.z)
		elif e.t2 <= 0 and td < gun.r * 1.15:
			if e.burst <= 0: e.burst = randi_range(gun.b[0], gun.b[1])
			e.burst -= 1; e.t2 = gun.gap if e.burst > 0 else rnd(gun.cd[0], gun.cd[1]); e.fl = 0.06; sfx("shot", 1, e.x, e.z, e.w)
			var c := clampf(gun.acc - td / gun.r * 0.4 - (0.18 if e.foe == null and pl.spd > 3 else 0.0) - (0.12 if e.foe == null and pl.crouch else 0.0), 0.05, 0.75); var h := randf() < c
			V.tracer(Vector3(e.x + sin(e.yaw) * 0.8, e.y + 1.35 * e.s, e.z + cos(e.yaw) * 0.8), tp + Vector3(0, 1.2, 0) + (Vector3.ZERO if h else Vector3(rnd(-1.2, 1.2), rnd(-0.6, 0.8), rnd(-1.2, 1.2)))); noise(e.x, e.z, gun.n)
			if h: _human_hits(e, gun.dmg * (clampf(1.3 - td / gun.r, 0.3, 1.0) if e.w == "pompa" else 1.0), true)
	# movimento
	var a := INF; var v := 1.35
	if e.flee > 0: a = atan2(e.x - e.tx, e.z - e.tz); v = 3.9
	elif e.st == "shoot":
		e.s_t -= dt; v = 2.5
		if e.s_t < 0: e.s_t = rnd(1, 2.6); e.sd = [-1, 0, 1].pick_random()
		if hold: pass
		elif melee: a = atan2(e.tx - e.x, e.tz - e.z) if td > 1.2 else INF; v = 4.1
		else:
			if e.sd: a = e.yaw + e.sd * 1.4
			if not tgt or td > gun.r * 0.75: a = atan2(e.tx - e.x, e.tz - e.z); v = 3.2
			elif td < (4.0 if e.w == "pompa" else 7.0): a = e.yaw + PI
	elif e.st == "alert":
		a = atan2(e.tx - e.x, e.tz - e.z); e.mem -= dt; v = 2.2
		if e.mem < 0 or hyp(e.tx - e.x, e.tz - e.z) < 3: e.st = "idle"; e.mem = 0
	elif e.search > 0:
		e.search -= dt
		if e.search > 900: # guardie: restano attorno al posto
			e.mem -= dt
			if e.mem < 0: e.mem = rnd(4, 9); e.tx = e.home.x + rnd(-8, 8); e.tz = e.home.y + rnd(-4, 5)
			if hyp(e.tx - e.x, e.tz - e.z) > 1: a = atan2(e.tx - e.x, e.tz - e.z)
	else:
		if e.k == "scav":
			if hyp(e.tx - e.x, e.tz - e.z) < 2.5 or e.mem <= 0: # arrivato: fruga, poi un altro luogo
				var o := POI.filter(func(p: Vector2) -> bool: var q := hyp(p.x - e.x, p.y - e.z); return q > 12 and q < 95); var c: Vector2 = o.pick_random() if not o.is_empty() else e.home
				if hyp(e.tx - e.x, e.tz - e.z) < 2.5: e.search = rnd(5, 13); talk(e, "loot", 0.3)
				e.home = c; e.tx = c.x + rnd(-5, 5); e.tz = c.y + rnd(-5, 5); e.mem = 90
		elif e.mem <= 0: e.mem = rnd(4, 9); e.tx = e.home.x + rnd(-8, 8); e.tz = e.home.y + rnd(-8, 8)
		e.mem -= dt
		if hyp(e.tx - e.x, e.tz - e.z) > 1: a = atan2(e.tx - e.x, e.tz - e.z)
	var mv := 0.0
	if a != INF:
		if e.side != 0:
			a += e.side; e.side_t -= dt
			if e.side_t <= 0: e.side = 0
		if e.st == "idle" or e.flee > 0: e.yaw += clampf(ad(a, e.yaw), -dt * 5, dt * 5)
		v *= 0.4 if e.slow > 0 else 1.0; var p := W.resolve(Vector2(e.x + sin(a) * v * dt, e.z + cos(a) * v * dt), 0.35, e.y, 1.7, true); var hit := W.last_hit
		if W.ground(p.x, p.y) > 0.2: mv = hyp(p.x - e.x, p.y - e.z) / maxf(dt, 0.001); e.x = p.x; e.z = p.y
		if mv < v * 0.35: e.blk += dt
		else: e.blk = maxf(0, e.blk - dt * 2)
		if e.blk > 0.35:
			e.blk = 0
			if hit and hit.s and hit.s.dcol == hit and hit.s.st.has("open"): hit.s.st.open = true; hit.off = true; W.struct_mesh(hit.s); sfx("open", 0.8, e.x, e.z) # gli umani aprono le porte
			elif hit and hit.thin and hit.k == W.BOX and hit.y1 - e.y < 1.7:
				if hit.x1 - hit.x0 < hit.z1 - hit.z0: e.x = hit.x1 + 0.5 if e.x < hit.x0 else hit.x0 - 0.5
				else: e.z = hit.z1 + 0.5 if e.z < hit.z0 else hit.z0 - 0.5
			else: e.side = (1 if randf() < 0.5 else -1) * rnd(0.8, 1.7); e.side_t = rnd(0.8, 2.0)
	e.mv = mv; var g := W.support(e.x, e.z, e.y); e.y = maxf(g, e.y - dt * 7)
	if e.fl > 0: e.fl -= dt
func _human_hits(e: En, dmg: float, bullet: bool) -> void:
	dmg *= rnd(0.8, 1.25)
	if e.foe:
		hit_en(e.foe, dmg * 1.9, {"npc": true, "head": randf() < 0.12, "dx": sin(e.yaw), "dz": cos(e.yaw), "push": 0.6})
		if e.foe and e.foe.hum and not e.foe.dead and e.foe.foe == null: e.foe.foe = e
		return
	hurt(dmg, {"bullet" if bullet else "blade": 1, "why": {"predone": "Un predone ti ha colpito", "scav": "Uno scav ti ha abbattuto", "capo": "Il Rottamaio ti ha smontato"}[e.k]})
func _alert_mates(e: En) -> void:
	for o in EN: if o != e and o.hum and not o.dead and (o.k == "predone") == (e.k == "predone") and o.st != "shoot" and hyp(o.x - e.x, o.z - e.z) < 28: o.st = "alert"; o.tx = e.tx; o.tz = e.tz; o.mem = 10; o.search = minf(o.search, 0) if o.search < 900 else o.search; o.wary = false
func _human_dead(e: En, npc: bool) -> void:
	if not npc and e.k != "predone": _alert_mates(e)
	if e.k == "capo" and not npc: S.boss_t = S.t + 96; caption("Il *Rottamaio* è a terra. Gli scav resteranno senza capo per qualche giorno.")
func _bite_human(e: En, dt: float, i: int) -> bool: ## i morti attaccano anche gli umani
	if e.st == "chase": e.foe = null; return false
	if (pl.fr + i) % 14 < 2:
		var b: En = null; var bd := 11.0
		for o in EN: if o.hum and not o.dead: var d := hyp(o.x - e.x, o.z - e.z); if d < bd and absf(o.y - e.y) < 2: bd = d; b = o
		e.foe = b
	if e.foe == null or e.foe.dead: e.foe = null; return false
	var d := hyp(e.foe.x - e.x, e.foe.z - e.z); e.st = "hear"; e.mem = 5; e.tx = e.foe.x; e.tz = e.foe.z
	if d > 1.25: return false
	e.yaw += clampf(ad(atan2(e.tx - e.x, e.tz - e.z), e.yaw), -dt * 5, dt * 5); e.mv = 0; e.ph += dt
	if e.anim > 0: e.anim -= dt
	if e.atk <= 0: e.atk = 1.35; e.anim = 0.55; hit_en(e.foe, e.K.dmg * 1.3, {"npc": true})
	return true
func hit_en(e: En, dmg: float, o: Dictionary) -> void:
	if e.dead: return
	if e.k == "cort": dmg *= 1.8 if o.get("axe") or o.get("burn") else 0.5 if o.get("bullet") else 0.8
	if o.get("head"): dmg *= 2 if e.k == "bruto" else 3
	if o.get("back") and e.st != "chase": dmg *= o.back
	e.hp -= dmg; e.hit_t = 1
	if o.get("burn"): e.burn = 4
	if o.get("slow"): e.slow = 3
	if o.get("bleed"): e.bleed = 5
	var kb: float = o.get("push", 1.0) * (0.3 if e.k == "bruto" else 1.0)
	if o.has("dx") and (dmg > 18 or randf() < 0.4): e.stun = 0.28 * kb + 0.1; e.kx = o.dx * 3.2 * kb; e.kz = o.dz * 3.2 * kb
	if o.get("npc"): pass
	elif not e.hum:
		if e.st != "chase": e.st = "chase"; e.mem = 12
	elif e.st == "idle": e.st = "alert"; e.tx = P.x; e.tz = P.z; e.mem = 9
	V.burst(Vector3(e.x, e.y + (1.6 if o.get("head") else 1.1) * e.s, e.z), W.hx(0x8a5a34 if e.k == "cort" else 0xb02a20 if e.hum else 0x5f7a2a), 10, 1.8)
	if e.hp <= 0:
		kill(e, o)
		if o.get("leech"): for k: String in P.body: heal(k, 3)
func kill(e: En, o := {}) -> void:
	e.dead = true; e.dt = 0; e.fa = -1.0 if randf() < 0.6 else 1.0; e.up = false; e.climb = null; var npc: bool = o.get("npc", false)
	if not npc: P.kills += 1; qc("kills" if not e.hum else "scav" if e.k == "scav" else "capo" if e.k == "capo" else "raider")
	if e.hum: _human_dead(e, npc)
	var c := cell(e.x, e.z); S.clear[c] = S.clear.get(c, 0) + 1
	if o.has("dx"): e.yaw = atan2(-o.dx, -o.dz)
	if e.k == "spora":
		V.floater(Vector3(e.x, e.y + 1.6, e.z), "PUFF", "green"); V.burst(Vector3(e.x, e.y + 1.2, e.z), W.hx(0x7ff0d0), 26, 2.2)
		if hyp(e.x - P.x, e.z - P.z) < 3.5: P.sick = minf(100, P.sick + 22); say("Spore nei polmoni")
	var g := e.stuck if e.stuck else Grid.new(7, 6); g.w = 7; g.h = 8 if e.k == "capo" else 6
	if randf() < 0.55 or e.hum or e.k in ["bruto", "cort"]: roll("scav" if e.k in ["scav", "capo"] else "predone" if e.k == "predone" else "arcano" if e.k == "cort" else "morto", (5 if e.k == "capo" else randi_range(2, 4)) if e.hum else 3 if e.k == "bruto" else randi_range(1, 2), g)
	if e.hum and e.w != "":
		var wi := mk(e.w); wi.st.dur = float(randi_range(30, 80)); var ms := D.ITEMS.values().filter(func(m: Dictionary) -> bool: return m.has("slot") and m.slot in it(e.w).slots and m.slot != "runa" and (not m.has("only") or e.w in m.only))
		if randf() < 0.3 or e.k == "capo": var m: Dictionary = ms.pick_random(); wi.st.mods[m.slot] = m.id
		if AMMO.has(e.w): wi.st.ammo = randi_range(0, it(e.w).gun.mag); autoplace(g, mk(AMMO[e.w], randi_range(4, 12)))
		autoplace(g, wi)
		if e.k == "capo": for q in ["gilet", "acog", "kit_medico"]: autoplace(g, mk(q))
	if e.k == "cort":
		for i: Item in g.items.duplicate(): if i.id.begins_with("runa") and randf() > 0.3: g.items.erase(i)
		if not g.items.any(func(i: Item) -> bool: return i.id == "ambra"): autoplace(g, mk("ambra"))
	e.loot = g
	if not g.items.is_empty(): e.ia = W.IAct.new(); e.ia.x = e.x; e.ia.y = e.y + 0.3; e.ia.z = e.z; e.ia.r = 1.8; e.ia.a = ["corpse"]; e.ia.e = e; W.IA.append(e.ia)
func rm_en(e: En) -> void:
	EN.erase(e)
	if e.ia: W.IA.erase(e.ia); e.ia.e = null; e.ia = null

# ---------- combattimento ----------
func ray_en(o: Vector3, d: Vector3, mx: float) -> Dictionary:
	var best := {}; var bt := mx
	for e in EN:
		if e.dead: continue
		var c := Vector3(e.x, e.y + 0.9 * e.s, e.z) - o; var tc := c.dot(d)
		if tc < -1 or tc > bt + 1 or c.length_squared() - tc * tc > 1.7 * e.s * e.s: continue
		var lean := 0.0 if e.hum else 0.12
		for q in [[1.66, 0.21, lean], [1.25, 0.31, 0.0], [0.95, 0.28, 0.0], [0.6, 0.24, 0.0], [0.25, 0.22, 0.0]]:
			var l := Vector3(e.x + sin(e.yaw) * q[2], e.y + q[0] * e.s, e.z + cos(e.yaw) * q[2]) - o; var t := l.dot(d)
			if t > 0 and t < bt and l.length_squared() - t * t < pow(q[1] * e.s, 2): bt = t; best = {"e": e, "t": t, "head": q[2] > 0 or e.hum and q[0] > 1.5}; break
	for r in RAB:
		if r.dead: continue
		var l := Vector3(r.x, r.y + 0.15, r.z) - o; var t := l.dot(d)
		if t > 0 and t < bt and l.length_squared() - t * t < 0.07: bt = t; best = {"r": r, "t": t}
	return best
func fire() -> void:
	var w := act_w()
	if not is_gun(w) or pl.cd > 0 or pl.rel > 0: return
	var s := wst(w)
	if pl.jam: pl.jam = false; pl.cd = 0.7; sfx("reload", 0.8); say("Sblocchi l'arma"); return
	if w.st.ammo <= 0: sfx("dry"); pl.cd = 0.25; reload(); return
	if w.st.dur < 50 and randf() < (50 - w.st.dur) * 0.0022: pl.jam = true; sfx("dry"); say("Inceppata! Premi di nuovo per sbloccare"); pl.cd = 0.3; return
	w.st.ammo -= 1; pl.cd = 60.0 / s.rpm; w.st.dur = maxf(3, w.st.dur - 100.0 / (s.dur * 3)); pl.shot_t = 1
	var dir := V.cam_dir(); var o := V.cam.global_position; o += dir * maxf(0.1, (Vector3(P.x, P.y + 1.4, P.z) - o).dot(dir))
	var arm := (1.8 if P.body.braccioD.hp < 20 else 1.0) * (1.8 if P.body.braccioD.frac or P.body.braccioS.frac else 1.0)
	var sp: float = s.spread * (1.0 if pl.aim else 4.5 * s.hip) * (1 + pl.spd * 0.22) * (0.7 if pl.crouch else 1.0) * (1 + P.panic * 0.012) * arm * (1 - sk("mira") * 0.055) * (1 + pl.recoil * 1.4)
	var sil: bool = s.noise < 30; sfx("bow" if w.id == "balestra" else "silshot" if sil else "shot", 1, INF, INF, w.id); noise(P.x, P.z, s.noise); var any := false
	for i in int(s.get("pel", 1)):
		var X := (dir + Vector3(rnd(-sp, sp), rnd(-sp, sp), rnd(-sp, sp))).normalized(); var wall := W.ray(o, X, 140, 0.2); var st := W.ray_hit; var h := ray_en(o, X, wall); var t: float = h.t if not h.is_empty() else wall; var q := o + X * t
		if i < 3: V.tracer(V.muzzle, q)
		if h.has("r"): any = true; kill_rab(h.r)
		elif h.has("e"):
			any = true; var e: En = h.e; var fall := clampf(1.15 - t / (26.0 if w.id == "pompa" else 130.0), 0.35, 1)
			if w.id == "balestra" and randf() < 0.6:
				if e.stuck == null: e.stuck = Grid.new(3, 3)
				autoplace(e.stuck, mk("dardo"))
			hit_en(e, s.dmg * fall * (1 + sk("mira") * 0.03), {"head": h.head, "dx": X.x, "dz": X.z, "bullet": 1, "burn": s.get("burn"), "slow": s.get("slow"), "leech": s.get("leech"), "push": 0.6}); pl.hm = 2 if h.head else maxf(1, pl.hm)
			if h.head and i == 0: V.floater(Vector3(e.x, e.y + 2 * e.s, e.z), ["BONK!", "CRACK!", "SPLAT!"].pick_random())
		elif t < 139: V.burst(q, W.hx(0xc9b88a) if W.ray_ground or st == null else W.hx(0xa8a090), 5, 1.2)
	if any: xp("mira", 2.2)
	pl.recoil = minf(2.2, pl.recoil + s.recoil * 0.38); var rk: float = s.recoil * (0.011 if pl.aim else 0.016) * (1 - sk("mira") * 0.04); V.pitch -= rk; V.yaw += rnd(-rk, rk) * 0.5; pl.shake = minf(1, pl.shake + s.recoil * 0.1); V.rumble(0.2 + s.recoil * 0.2, 0.12)
	if not sil: V.flash_t = 0.05
	V.eject()
func reload() -> void:
	var w := act_w()
	if not is_gun(w) or pl.rel > 0: return
	var s := wst(w)
	if w.st.ammo >= s.mag: return
	if count(s.ammo) == 0: say("Finite: " + it(s.ammo).n); return
	pl.rel_m = s.rel * (1.6 if P.body.braccioS.frac else 1.0) * (1 - sk("mira") * 0.03); pl.rel = pl.rel_m; sfx("reload")
func _reloaded() -> void:
	var w := act_w()
	if not is_gun(w): return
	var s := wst(w); var n := mini(s.mag - w.st.ammo, count(s.ammo)); take(s.ammo, n); w.st.ammo += n; sfx("reload", 0.7)
func melee() -> void:
	if pl.cd > 0 or pl.rel > 0: return
	var w := act_w(); var M := wst(w) if w and w.d().has("melee") else {"dmg": 12, "range": 1.3, "rate": 0.5, "sta": 5, "noise": 3, "dur": 1e9, "push": 1.2}
	pl.cd = M.rate * (1.7 if P.stam < M.sta else 1.0); pl.atk_m = M.rate * 0.85; pl.atk = pl.atk_m; P.stam = maxf(0, P.stam - M.sta * (1 - sk("forza") * 0.04)); pl.hit_at = M.rate * 0.42; pl.mw = M; pl.mi = w; sfx("swing"); pl.swing += 1
func _melee_hit() -> void:
	var M := pl.mw; var w := pl.mi; var fx := sin(V.yaw); var fz := cos(V.yaw); var n := 0; var dm: float = M.dmg * (1 + sk("forza") * 0.06) * (0.55 if P.stam < 8 else 1.0) * (0.5 if P.body.braccioD.frac else 1.0) * (0.6 + 0.4 * (w.st.dur / 100.0 if w else 1.0)); var wid := w.id if w else ""
	var c := []
	for e in EN:
		if e.dead or absf(e.y - P.y) > 1.6: continue
		var d := hyp(e.x - P.x, e.z - P.z)
		if d < M.range + 0.25 * e.s and (d < 0.8 or absf(ad(atan2(e.x - P.x, e.z - P.z), V.yaw)) < 0.8): c.append([d, e])
	c.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for q: Array in c.slice(0, 1 if wid == "lancia" else 3):
		var e: En = q[1]; var head := randf() < 0.22 + sk("forza") * 0.02
		hit_en(e, dm * (0.6 if n else 1.0), {"head": head and n == 0, "dx": fx, "dz": fz, "push": M.get("push", 1.1), "burn": M.get("burn"), "slow": M.get("slow"), "bleed": M.get("bleed"), "leech": M.get("leech"), "axe": wid == "ascia", "back": M.get("back")}); n += 1
		if head: V.floater(Vector3(e.x, e.y + 2 * e.s, e.z), ["BONK!", "SBAM!", "CRACK!"].pick_random())
	for r in RAB: if not r.dead and hyp(r.x - P.x, r.z - P.z) < M.range + 0.4: kill_rab(r); n += 1
	if n: sfx("bonk" if wid == "mazza" else "hit"); noise(P.x, P.z, M.noise + 3); xp("forza", 3); pl.shake += 0.12; pl.stop = 0.05; pl.hm = 1; V.rumble(0.4, 0.1)
	else:
		var t: W.Tree3 = null; var bd := 9.0
		for k in W.near(P.x + fx, P.z + fz):
			if k.tree < 0 or k.off: continue
			var q := W.TREES[k.tree]; var d := hyp(q.x - P.x, q.z - P.z)
			if d < M.range + 0.6 and d < bd and absf(ad(atan2(q.x - P.x, q.z - P.z), V.yaw)) < 0.9 and absf(q.y - P.y) < 2: bd = d; t = q
		if t:
			t.hp -= 20 + sk("forza") * 3 if wid == "ascia" else 8 if wid == "machete" else 3; sfx("chop"); noise(P.x, P.z, 14); V.burst(Vector3(lerpf(P.x, t.x, 0.75), P.y + 1.1, lerpf(P.z, t.z, 0.75)), W.hx(0xd9ab72), 8, 1.5); n = 1; pl.shake += 0.1
			if t.hp <= 0:
				S.cut[t.id] = S.t; W.set_tree(t, false); t.hp = 100; V.fall_tree(t); give("legno", 3 if t.s > 1 else 2); if randf() < 0.15: give("ambra")
				qc("chopped"); xp("forza", 8); V.floater(Vector3(t.x, t.y + 2.5, t.z), "CADE!")
	if n and w:
		w.st.dur -= 100.0 / M.dur
		if w.st.dur <= 0: say(w.d().n + " si è rotta"); S.eq[S.act] = null; V.refresh_held(); sfx("chop")

# ---------- conigli ----------
func upd_rab(dt: float) -> void:
	while RAB.size() < 9:
		var r := Rab.new(); r.x = P.x + rnd(-60, 60); r.z = P.z + rnd(-60, 60); r.y = W.ground(r.x, r.z); r.dead = r.y < 1.2; RAB.append(r)
	for r: Rab in RAB.duplicate():
		var d := hyp(r.x - P.x, r.z - P.z)
		if r.dead or d > 85: RAB.erase(r); continue
		r.t -= dt
		if d < (3.5 if pl.crouch else 9.0): r.yaw = atan2(r.x - P.x, r.z - P.z) + sin(r.t * 3) * 0.5; r.v = 6
		elif r.t < 0: r.t = rnd(1, 5); r.yaw = randf() * TAU; r.v = 1.5 if randf() < 0.5 else 0.0
		if r.v == 0: continue
		r.h += dt * (14 if r.v > 3 else 8); var p := W.resolve(Vector2(r.x + sin(r.yaw) * r.v * dt, r.z + cos(r.yaw) * r.v * dt), 0.2, r.y, 0.4, true); r.x = p.x; r.z = p.y; r.y = W.ground(r.x, r.z)
func kill_rab(r: Rab) -> void:
	r.dead = true; give("carne_cruda"); V.burst(Vector3(r.x, r.y + 0.2, r.z), W.hx(0xb02a20), 8, 1); V.floater(Vector3(r.x, r.y + 0.8, r.z), "+1 carne", "sm"); sfx("hit", 0.6)

# ---------- giocatore ----------
func climb(L: Dictionary, down: bool) -> void:
	pl.ladder = L; P.x = L.x; P.z = L.z; P.y = L.y1 - 0.4 if down else L.y0 + 0.1; P.yaw = atan2(-L.out[0], -L.out[1]); V.yaw = P.yaw; pl.vy = 0; sfx("step", 1, INF, INF, "wood")
func upd_player(dt: float) -> void:
	if pl.dead: P.y = maxf(W.support(P.x, P.z, P.y), P.y - dt * 8); return
	pl.hurt_t = maxf(0, pl.hurt_t - dt * 1.6); pl.shake = maxf(0, pl.shake - dt * 2.4); pl.recoil = maxf(0, pl.recoil - dt * 3.4); pl.cd = maxf(0, pl.cd - dt); pl.shot_t = maxf(0, pl.shot_t - dt * 1.4); pl.siege = maxf(0, pl.siege - dt); pl.hm = maxf(0, pl.hm - dt * 5)
	if pl.rel > 0:
		pl.rel -= dt
		if pl.rel <= 0: pl.rel = 0; _reloaded()
	if pl.atk > 0:
		pl.atk -= dt
		if pl.hit_at > 0:
			pl.hit_at -= dt
			if pl.hit_at <= 0: _melee_hit()
	var w := act_w(); var gun := is_gun(w); pl.aim = i_aim and pl.ladder == null and not b_on
	pl.ads = lerpf(pl.ads, 1.0 if pl.aim else 0.0, minf(1, dt * (wst(w).get("ergo", 50) * 0.16 if gun else 10.0)))
	if i_fire and not b_on and pl.ladder == null:
		if gun:
			if w.d().gun.has("auto") or not pl.held: fire()
		elif not pl.held or pl.cd <= 0: melee()
		pl.held = true
	if not i_fire: pl.held = false
	if pl.ladder != null:
		var L: Dictionary = pl.ladder; var v := i_mz * (2.3 if P.stam > 5 else 1.2); P.y += v * dt; pl.ph += v * dt * 3.4; pl.spd = absf(v); pl.step += absf(v) * dt
		if pl.step > 0.75: pl.step = 0; sfx("step", 0.8, INF, INF, "wood")
		if P.y >= L.y1: P.x = L.ex; P.z = L.ez; P.y = L.y1 + 0.05; pl.ladder = null
		elif P.y <= L.y0: P.y = L.y0; P.x = L.x + L.out[0] * 0.3; P.z = L.z + L.out[1] * 0.3; pl.ladder = null
		elif i_jump: pl.ladder = null; P.x += L.out[0] * 0.4; P.z += L.out[1] * 0.4; i_jump = false
		pl.ground = false; pl.fall_y = P.y; pl.vy = 0; return
	var mx := i_mx; var mz := i_mz; var ml := hyp(mx, mz)
	if ml > 1: mx /= ml; mz /= ml; ml = 1
	var over := weight() / max_w(); var b := P.body; var leg := 0.5 if b.gambaS.frac or b.gambaD.frac else 0.7 if b.gambaS.hp < 15 or b.gambaD.hp < 15 else 1.0
	if i_run and pl.crouch and ml > 0.3: pl.crouch = false
	pl.run = i_run and ml > 0.3 and mz > -0.2 and P.stam > 1 and not pl.aim and not pl.crouch and leg == 1 and over < 1.25
	var sp := (1.55 if pl.crouch else 5.7 if pl.run else 3.1) * leg * (0.6 if pl.aim else 1.0) * (maxf(0.35, 1.6 - over * 0.7) if over > 1 else 1.0) * (0.8 if P.energy < 15 else 1.0) * (0.6 if pl.atk > 0 else 1.0)
	var wat := W.ground(P.x, P.z) < -0.05 and P.y < 0.2
	if wat: sp *= 0.55
	if pl.run: P.stam = maxf(0, P.stam - dt * (7 - sk("forza") * 0.35) * (1.6 if over > 1 else 1.0))
	else: P.stam = minf(100 * (0.6 if P.energy < 25 else 1.0), P.stam + dt * (7 if ml > 0.1 else 13) * (0.5 if P.food < 20 or P.water < 20 else 1.0))
	var fx := sin(V.yaw); var fz := cos(V.yaw); var vx := (fx * mz - fz * mx) * sp; var vz := (fz * mz + fx * mx) * sp
	var p := W.resolve(Vector2(P.x + vx * dt, P.z + vz * dt), 0.32, P.y, 1.1 if pl.crouch else 1.7)
	for e in EN:
		if e.dead or absf(e.x - p.x) > 1.2 or absf(e.y - P.y) > 1.4: continue
		var dx := p.x - e.x; var dz := p.y - e.z; var d := hyp(dx, dz); var m := 0.33 + 0.3 * e.s
		if d < m and d > 0.01: p.x += dx / d * (m - d) * 0.7; p.y += dz / d * (m - d) * 0.7
	if W.ground(p.x, p.y) > -1.05 or P.y > 1.5: P.x = clampf(p.x, -212, 226); P.z = clampf(p.y, -212, 228)
	pl.spd = ml * sp; pl.moving = ml > 0.1
	if pl.moving:
		pl.ph += dt * sp * (1.75 if pl.run else 2.35); pl.step += dt * sp
		if pl.step > (2.1 if pl.run else 1.35) and pl.ground:
			pl.step = 0; var wd := P.y > W.ground(P.x, P.z) + 0.06; sfx("step", 0.25 if pl.crouch else 1.0 if pl.run else 0.6, INF, INF, "water" if wat else "wood" if wd else ""); noise(P.x, P.z, (1.5 if pl.crouch else 11.0 if pl.run else 4.5) * (1 - sk("furtivita") * 0.05))
			if wat: V.burst(Vector3(P.x, 0.1, P.z), Color(0.75, 0.9, 0.95), 5, 1.2)
			if pl.crouch: for e in EN: if not e.dead and hyp(e.x - P.x, e.z - P.z) < 9: xp("furtivita", 1); break
	var face := pl.aim or pl.atk > 0 or pl.shot_t > 0 or i_fire or b_on; var ty := V.yaw if face else atan2(vx, vz) if ml > 0.1 else P.yaw
	P.yaw += ad(ty, P.yaw) * minf(1, dt * (18 if face else 10)); var g := W.support(P.x, P.z, P.y)
	if i_jump and pl.ground and P.stam > 10: pl.vy = 6.1; P.stam -= 9; pl.ground = false; pl.crouch = false; pl.fall_y = P.y
	i_jump = false
	if pl.ground and P.y - g < 0.5 and pl.vy <= 0: P.y = lerpf(P.y, g, minf(1, dt * 16))
	else:
		if pl.ground: pl.fall_y = P.y
		pl.ground = false; pl.vy -= dt * 17; var ny := P.y + pl.vy * dt; pl.fall_y = maxf(pl.fall_y, P.y)
		if pl.vy > 0 and W.ceil_hit(P.x, P.z, P.y + 1.5, ny + 1.75): pl.vy = 0; ny = P.y
		var g2 := W.support(P.x, P.z, maxf(P.y, ny), 0.12)
		if ny <= g2:
			ny = g2; var f := pl.fall_y - g2; pl.ground = true; pl.vy = 0; pl.fall_y = g2
			if f > 3.2:
				hurt((f - 2.6) * 8.5, {"part": ["gambaS", "gambaD"].pick_random(), "no_bleed": 1, "raw": 1, "why": "Una caduta di troppo"}); if f > 5: P.body.gambaS.frac = 1
				V.floater(Vector3(P.x, P.y + 1.5, P.z), "CRACK!", "red")
			else: sfx("step", 0.8)
		P.y = ny
	if absf(P.y - g) < 0.03: P.y = g; pl.ground = true
	pl.in_sh = ""; pl.in_h = null; pl.in_roof = false
	for id in W.SH: var s := W.SH[id]; if hyp(P.x - s.x, P.z - s.z) < s.shell[0] and P.y > s.shell[1] - 0.4 and P.y < s.shell[2] - (1 if id == "faro" else 0): pl.in_sh = id
	if pl.in_sh == "": for h in W.HOUSES: if absf(P.x - h.x) < h.w / 2 and absf(P.z - h.z) < h.d / 2 and P.y < h.y + h.h - 0.3: pl.in_h = h; break
	pl.near_fire = false
	for s in structs:
		if s.t == "tetto" and not pl.inside() and absf(s.x - P.x) < 1.7 and absf(s.z - P.z) < 1.7 and s.y > P.y + 1: pl.in_roof = true
		if D.STRUCTS[s.t].has("fire") and hyp(s.x - P.x, s.z - P.z) < 4.5 and absf(s.y - P.y) < 2: pl.near_fire = true
func set_act(k: String) -> void:
	if S.act == k: return
	if S.eq[k] == null and k != "mel": say("Nessuna arma lunga equipaggiata" if k == "prim" else "Nessuna pistola equipaggiata"); return
	S.act = k; pl.rel = 0; pl.cd = 0.35; pl.jam = false; V.refresh_held(); sfx("click")
func cycle_act(d: int) -> void:
	var o := ["prim", "sec", "mel"]; var i := o.find(S.act)
	for k in range(1, 4): var n: String = o[posmod(i + k * d, 3)]; if S.eq[n] or n == "mel": set_act(n); return

# ---------- interazione ----------
func label(i: W.IAct) -> String:
	var s := i.s
	match i.a[0]:
		"cont":
			var id := int(i.a[1]); var n: String = W.DATA.cont[id].n
			return ("Fruga: " if not S.cont.has(id) else "Vuoto: " if S.cont[id].g.items.is_empty() else "Apri: ") + n
		"pick": var id := int(i.a[1]); return "" if S.picked.has(id) else "Raccogli " + {"pebble": "pietra", "stick": "ramo", "shr": "funghi"}[W.PICK[id].k]
		"altar": return "Benedizione delle radici: attiva" if S.bless > S.t else "Offri 3 ambre alle radici"
		"shop": return "Parla con la Volpe"
		"climb": return "Scendi la scala" if i.a[2] else "Sali la scala"
		"store": return "Apri il cesto della carrucola"
		"squirrel": return "Prendi il regalo dello scoiattolo" if S.sh.sequoia.gift else "Lo scoiattolo ti osserva"
		"shelter": return ("Gestisci: " if S.sh[i.a[1]].own else "Rivendica: ") + D.SHELTERS[i.a[1]].n
		"bag": return "Apri la cassa lanciata" if i.e.big else "Fruga il tuo vecchio zaino" if i.e.body else "Raccogli da terra"
		"corpse": return "" if i.e.loot.items.is_empty() else "Fruga: " + i.e.K.n
		"door": return "Chiudi la porta" if s.st.get("open") else "Apri la porta"
		"ststore": return "Apri " + D.STRUCTS[s.t].n.to_lower()
		"bed": return "Dormi"
		"bench": return "Usa il banco da lavoro"
		"cook": return "Cucina"
		"barrel": return "Barile: %d/30" % int(s.st.w)
		"coop": return "Prendi %d uova" % s.st.egg if s.st.get("egg", 0) else "Le galline razzolano" if s.st.get("feed", 0) > 0 else "Dai da mangiare alle galline"
		"plot":
			var p = s.st.p[i.a[1]]
			if p == null: return "Semina"
			if p.g >= 1: return "Raccogli: " + D.CROPS[p.c].n
			return "%s %d%%, acqua %d%%%s" % [D.CROPS[p.c].n, int(p.g * 100), int(p.w), " (annaffia)" if p.w < 60 else ""]
	return ""
func find_ia() -> void:
	near_ia = null; near_txt = ""
	if pl.dead or pl.ladder != null: return
	var bs := INF; var cx := sin(V.yaw); var cz := cos(V.yaw)
	for i in W.IA:
		var dx := i.x - P.x
		if dx > 3.2 or dx < -3.2: continue
		var dz := i.z - P.z; var d := dx * dx + dz * dz
		if d > i.r * i.r + 0.6: continue
		var dy := absf(i.y - P.y - 1)
		if dy > 1.7: continue
		var l := sqrt(d); var s := l + dy * 0.5 - ((dx * cx + dz * cz) / l if l > 0.3 else 1.0) * 1.1
		if s < bs:
			var t := label(i)
			if t != "": bs = s; near_ia = i; near_txt = t
	if near_ia == null and W.ground(P.x, P.z) < 0.55 and P.y < 1: near_txt = "Raccogli acqua"
func interact() -> void:
	var i := near_ia
	if i == null:
		if near_txt != "": fill_water(false)
		return
	var s := i.s
	match i.a[0]:
		"cont": open_cont(int(i.a[1]))
		"pick": pick_up(int(i.a[1]))
		"altar": altar()
		"shop":
			if not S.qc.has("fox"): qc("fox")
			UI.shop()
		"climb": climb(i.a[1], i.a[2])
		"store": open_store(i.a[1], i.a[2], i.a[3])
		"squirrel": squirrel()
		"shelter": UI.shelter(i.a[1])
		"bag": sfx("open", 0.4); UI.open_grid("Lancio di rifornimenti" if i.e.big else "A terra", i.e.c)
		"corpse": sfx("open", 0.4); UI.open_grid(i.e.K.n, i.e.loot)
		"door": s.st.open = not s.st.get("open", false); s.dcol.off = s.st.open; W.struct_mesh(s); sfx("open", 0.8, s.x, s.z); noise(P.x, P.z, 5)
		"ststore": open_store("st_%d" % s.id, D.STRUCTS[s.t].n, D.STRUCTS[s.t].store)
		"bed": try_sleep()
		"bench", "cook": UI.open_tab("crea")
		"barrel":
			if s.st.w < 1: say("Vuoto. Aspetta la pioggia"); return
			s.st.w -= 1; fill_water(true); if s.st.w < 1: W.struct_mesh(s)
		"coop": _coop(s)
		"plot": _plot(s, i.a[1])
func fill_water(clean: bool) -> void:
	var done := false
	if count("bottiglia"): take("bottiglia", 1); give("acqua" if clean else "acqua_sporca"); done = true
	for b in bags(): for i in b.items: if i.id == "annaffiatoio" and i.st.water < 10: i.st.water = 10; done = true
	if done: sfx("water"); say("Acqua pulita" if clean else "Acqua di lago: va bollita"); return
	P.water = minf(100, P.water + 15); sfx("drink")
	if not clean and randf() < 0.5: P.sick = minf(100, P.sick + 25); say("Sa di fango…")
	else: say("Bevi con le mani")
func _plot(s: W.St, i: int) -> void:
	var p = s.st.p[i]
	if p == null: UI.seeds(s, i); return
	var c: Dictionary = D.CROPS[p.c]
	if p.g >= 1:
		var n := randi_range(c.y[0], c.y[1]) + (1 if randf() < sk("agricoltura") * 0.12 else 0) + (1 if p.get("fert") else 0); give(p.c, n)
		if randf() < 0.65: give("semi_luna" if p.c == "fiordiluna" else "semi_" + p.c, randi_range(1, 2))
		s.st.p[i] = null; qc("harvest", n); xp("agricoltura", 10); sfx("pick"); V.floater(Vector3(s.x, s.y + 1.4, s.z), "+%d %s" % [n, c.n.to_lower()], "green"); W.plot_mesh(s); return
	if p.w < 60:
		for b in bags(): for q in b.items:
			if q.id == "annaffiatoio" and q.st.water > 0:
				for o in s.st.p: if o != null and o.w < 80: o.w = 100.0
				q.st.water -= 1; sfx("water"); V.burst(Vector3(s.x, s.y + 0.9, s.z), Color(0.5, 0.8, 0.95), 14, 0.8); xp("agricoltura", 3); W.plot_mesh(s); say("Annaffiato (%d/10)" % q.st.water); return
		for id: String in ["acqua_sporca", "acqua"]:
			if count(id):
				take(id, 1); give("bottiglia"); for o in s.st.p: if o != null: o.w = minf(100, o.w + 50)
				sfx("water"); xp("agricoltura", 3); W.plot_mesh(s); return
		say("Serve acqua: annaffiatoio o bottiglia"); return
	if count("concime") and not p.get("fert"):
		take("concime", 1); for o in s.st.p: if o != null: o.fert = 1
		say("Concimato: cresce più in fretta"); return
	say("Cresce bene")
func sow(s: W.St, i: int, seed_id: String) -> void: take(seed_id, 1); s.st.p[i] = {"c": it(seed_id).crop, "g": 0.0, "w": 55.0}; xp("agricoltura", 4); sfx("pick"); W.plot_mesh(s)
func _coop(s: W.St) -> void:
	if s.st.get("egg", 0): give("uovo", s.st.egg); s.st.egg = 0; sfx("pick"); return
	if s.st.get("feed", 0) > 0: say("Mangime per %d giorni" % s.st.feed); return
	for id: String in ["cavolo", "carota", "patata", "pomodoro"]: if count(id): take(id, 1); s.st.feed = 2; s.st.next = S.t + 14; say("Coccodè! Uova in arrivo"); return
	say("Servono ortaggi")
func squirrel() -> void:
	if not S.sh.sequoia.gift: say("Torna domani"); return
	S.sh.sequoia.gift = false; var r: Array = [["ghianda", randi_range(4, 12)], ["ambra", randi_range(1, 2)], ["semi_fragola", 3], ["semi_luna", 1], ["m9", 8], ["funghi", 4], ["nastro", 1]].pick_random(); give(r[0], r[1]); sfx("magic"); caption("Lo *scoiattolo* ti ha portato: " + it(r[0]).n.to_lower())
func altar() -> void:
	if S.bless > S.t: say("Senti ancora la linfa nelle vene"); return
	if count("ambra") < 3: say("Servono 3 ambre vive"); return
	take("ambra", 3); S.bless = S.t + 24; sfx("magic"); caption("Le *radici* ti riconoscono: per un giorno pesi meno, tremi meno, senti meno freddo."); V.burst(P.v() + Vector3(0, 1, 0), W.hx(0xffa628), 40, 3)

# ---------- rifugi ----------
func sh_max(id: String) -> float: return 300.0 + S.sh[id].ups.size() * 80
func claim(id: String) -> void:
	var s: Dictionary = S.sh[id]
	if s.own: return
	var n := 0
	for e in EN: if not e.dead and hyp(e.x - W.SH[id].x, e.z - W.SH[id].z) < 9: n += 1
	if n: say("Prima libera la base: %d morti vicini" % n); return
	s.own = true; s.hp = sh_max(id); sfx("good"); W.build_shelter(id); qc("claimed"); caption("%s: adesso è il tuo *rifugio*." % D.SHELTERS[id].n); save()
func upgrade(id: String, u: String) -> bool:
	var s: Dictionary = S.sh[id]; var d: Dictionary = {}
	for q: Dictionary in D.SHELTERS[id].ups: if q.id == u: d = q
	if not s.own or u in s.ups or d.has("req") and not d.req in s.ups: return false
	if not can_pay(d.cost): say("Materiali insufficienti"); return false
	pay(d.cost); s.ups.append(u); s.hp = sh_max(id); W.build_shelter(id)
	for o: Dictionary in W.SH[id].spawn.get(u, []): W.add_struct(o)
	sfx("build"); sfx("good", 0.5); V.floater(Vector3(P.x + sin(V.yaw) * 3, P.y + 2.2, P.z + cos(V.yaw) * 3), d.n.to_upper(), "big"); caption(d.cap); qc("upgrades"); xp("costruzione", 14)
	if u == "luc": S.beacon = S.t; qc("beacon"); get_tree().create_timer(3.5).timeout.connect(UI.ending)
	save(); return true
func repair(id: String) -> void:
	var c := {"asse": 2, "chiodi": 4}
	if not can_pay(c): say("Servono 2 assi e 4 chiodi"); return
	pay(c); var s: Dictionary = S.sh[id]; var b: bool = s.hp <= 0; s.hp = minf(sh_max(id), s.hp + 120); if b: W.build_shelter(id)
	sfx("build"); xp("costruzione", 4)

# ---------- costruzione libera ----------
const WALLS := ["muro", "muro_finestra", "muro_porta", "ringhiera", "palizzata"]
func set_build(t: String) -> void:
	if b_node: b_node.queue_free(); b_node = null
	b_on = t != ""; b_t = t; b_lvl = 0; b_sel = null
	if b_on and t != "rimuovi": b_node = W.mi("st_" + t, "ok", null, false)
func level(d: int) -> void:
	if b_on: b_lvl = clampf(b_lvl + d * (1.4 if b_t in ["pavimento", "tetto"] else 2.8), -2.8, 28); if absf(b_lvl) < 0.01: b_lvl = 0
func upd_build() -> void:
	if not b_on: return
	var sx := sin(V.yaw); var sz := cos(V.yaw)
	if b_t == "rimuovi":
		b_sel = null; var bd := 2.0
		for s in structs: var q := hyp(s.x - P.x - sx * 1.9, s.z - P.z - sz * 1.9); if q < bd and absf(s.y - P.y) < 3.5: bd = q; b_sel = s
		return
	var d: Dictionary = D.STRUCTS[b_t]; var reach := 3.3 if b_t in ["pavimento", "tetto"] else 2.3; var x := P.x + sx * reach; var z := P.z + sz * reach; var y := W.support(x, z, P.y, 1.2); var wall := b_t in WALLS; var r := b_r % 2
	var fl: Array[W.St] = structs.filter(func(s: W.St) -> bool: return s.t == "pavimento" and hyp(s.x - x, s.z - z) < 4.6)
	if b_t == "pavimento":
		var found := false; var bd := 2.4; var bp := Vector3.ZERO
		for f in fl:
			for o in [Vector2(3, 0), Vector2(-3, 0), Vector2(0, 3), Vector2(0, -3)]:
				var X: float = f.x + o.x; var Z: float = f.z + o.y; var q := hyp(X - x, Z - z)
				if q < bd and not structs.any(func(s: W.St) -> bool: return s.t == "pavimento" and hyp(s.x - X, s.z - Z) < 0.5 and absf(s.y - f.y) < 0.5): bd = q; bp = Vector3(X, f.y, Z); found = true
		if found and b_lvl == 0: x = bp.x; y = bp.y; z = bp.z
		elif not fl.is_empty() and b_lvl != 0:
			var s := fl[0]; for f in fl: if hyp(f.x - x, f.z - z) < hyp(s.x - x, s.z - z): s = f
			x = s.x + roundf((x - s.x) / 3) * 3; z = s.z + roundf((z - s.z) / 3) * 3; y = s.y + b_lvl
		else:
			y = -INF; for q in [Vector2.ZERO, Vector2(1.4, 1.4), Vector2(-1.4, 1.4), Vector2(1.4, -1.4), Vector2(-1.4, -1.4)]: y = maxf(y, W.ground(x + q.x, z + q.y))
			y = maxf(y, y if P.y - 0.3 < y + 2 else P.y) + 0.22 + b_lvl
	elif wall or b_t in ["scala", "tetto"]:
		var f: W.St = null; var bv := INF
		for s in fl:
			if absf(s.y - y) < 1.3 or b_t in ["tetto", "scala"]: var v := hyp(s.x - x, s.z - z) + absf(s.y - P.y) * 0.6; if v < bv: bv = v; f = s
		if f:
			if b_t == "tetto": x = f.x; z = f.z; y = f.y + 2.8 + b_lvl
			elif b_t == "scala": x = f.x + roundf((x - f.x) / 1.5) * 1.5; z = f.z + roundf((z - f.z) / 1.5) * 1.5
			else:
				if r: x = f.x + (1.4 if x > f.x else -1.4); z = f.z
				else: z = f.z + (1.4 if z > f.z else -1.4); x = f.x
				y = f.y + b_lvl
		else:
			var bd := 1.6; var bp := Vector2(x, z)
			for s in structs:
				if s.t in ["muro", "muro_finestra", "muro_porta", "palizzata"] and s.r % 2 == r and absf(s.y - y) < 1.2:
					for q in [-3, 3]: var X: float = s.x + (0 if r else q); var Z: float = s.z + (q if r else 0); var e := hyp(X - x, Z - z); if e < bd: bd = e; bp = Vector2(X, Z)
			x = bp.x; z = bp.y; y = W.support(x, z, P.y, 1.2)
			if b_t == "tetto": y += 2.8 + b_lvl
	b_pos = Vector3(x, y, z); var ok := true
	if b_t != "scala" and b_t != "spuntoni":
		for q: Array in W.DATA.scol.get(b_t, [[-d.s[0] / 2.0, 0, -d.s[2] / 2.0, d.s[0] / 2.0, d.s[1], d.s[2] / 2.0]]):
			var a := W.rot_box(x, y, z, b_r, q)
			for s in structs:
				if absf(s.x - x) > 4 or absf(s.z - z) > 4: continue
				for c in s.cols:
					if c.k != W.BOX: continue
					var ox := minf(a[3], c.x1) - maxf(a[0], c.x0); var oy := minf(a[4], c.y1) - maxf(a[1], c.y0); var oz := minf(a[5], c.z1) - maxf(a[2], c.z0)
					if ox > 0.3 and oy > 0.25 and oz > 0.3 or ox > 0.05 and oy > 0.05 and oz > 0.05 and s.t == b_t and hyp(s.x - x, s.z - z) < 0.5: ok = false
			if not wall and not b_t in ["pavimento", "tetto"] and P.x > a[0] - 0.3 and P.x < a[3] + 0.3 and P.z > a[2] - 0.3 and P.z < a[5] + 0.3 and P.y < a[4] and P.y + 1.5 > a[1]: ok = false
	if W.ground(x, z) < -0.8 or hyp(x - P.x, z - P.z) > 6: ok = false
	b_ok = ok; b_pay = can_pay(d.cost) and has_hammer(); b_node.material_override = W.mats["ok" if ok and b_pay else "no"]; b_node.position = b_pos + Vector3(0, 0.01, 0); b_node.rotation.y = b_r * PI / 2
func has_hammer() -> bool: return count("martello") > 0 or S.eq.mel != null and S.eq.mel.id == "martello"
func place() -> void:
	if not b_on: return
	if b_t == "rimuovi":
		var s := b_sel
		if s == null: say("Avvicinati a una struttura"); return
		var k := "st_%d" % s.id
		if S.stores.has(k) and not S.stores[k].items.is_empty(): say("Prima svuotalo"); return
		var c: Dictionary = D.STRUCTS[s.t].cost
		for q: String in c: if int(c[q] * 0.6): give(q, int(c[q] * 0.6))
		W.del_struct(s); b_sel = null; sfx("chop"); return
	var d: Dictionary = D.STRUCTS[b_t]
	if not b_ok or not b_pay: say("Qui non ci sta" if not b_ok else "Ti serve un martello" if not has_hammer() else "Materiali insufficienti"); sfx("no"); return
	pay(d.cost); W.add_struct({"t": b_t, "x": b_pos.x, "y": b_pos.y, "z": b_pos.z, "r": b_r, "hp": d.hp * (1 + sk("costruzione") * 0.08)}); sfx("build"); noise(P.x, P.z, 16); qc("b_" + b_t); xp("costruzione", 6); V.burst(b_pos + Vector3(0, 0.4, 0), W.hx(0xd9c9a0), 14, 1.6)

# ---------- riposo e tempo ----------
func try_sleep() -> void:
	if P.energy > 70 and not is_night(): say("Non hai sonno"); return
	for e in EN: if not e.dead and e.st == "chase" and hyp(e.x - P.x, e.z - P.z) < 30 and absf(e.y - P.y) < 4: say("Non puoi dormire: ti cercano"); return
	UI.sleep_dlg()
func do_sleep(h: int) -> void:
	pl.sleep = true; var woke := ""; var safe: bool = pl.in_sh != "" and S.sh[pl.in_sh].own
	for i in h * 6:
		S.t += 1 / 6.0; world_tick(1 / 6.0); survive(1 / 6.0); P.energy = minf(100, P.energy + 2)
		if pl.dead: break
		if i > 6 and (randf() < (0.0012 if safe else 0.008) * (1.6 if is_night() else 0.6) or red_moon() and randf() < 0.03): woke = "Ti svegliano dei graffi contro il rifugio" if safe else "Un rumore ti sveglia di colpo"; break
	pl.sleep = false; P.panic = 0
	for e in EN.duplicate(): if e.dead or hyp(e.x - P.x, e.z - P.z) > 16: rm_en(e)
	if woke != "":
		caption(woke + ".")
		for i in (22 if red_moon() else 7): var a := randf() * TAU; var r := rnd(22, 34); var e := spawn("corr" if i == 3 else "zomb", P.x + cos(a) * r, P.z + sin(a) * r); e.st = "hear"; e.tx = P.x; e.tz = P.z; e.mem = 40
	save()
func world_tick(h: float) -> void: ## colture, meteo, animali, ricrescita
	S.rain_next -= h
	if S.rain_next <= 0:
		if S.rain_to > 0: S.rain_to = 0.0; S.rain_next = rnd(14, 34)
		else: S.rain_to = rnd(0.45, 1); S.rain_next = rnd(2.5, 6); if not pl.sleep: say("Arriva la pioggia")
	var k := clampf(h * 4, 0, 1); S.rain = lerpf(S.rain, S.rain_to, k); if S.rain < 0.01: S.rain = 0.0
	S.cloud = lerpf(S.cloud, 1.0 if S.rain_to > 0 else 0.3, k)
	for s in structs:
		if s.t == "fioriera":
			var ch := false
			for p in s.st.p:
				if p == null or p.g >= 1: continue
				var g0: float = p.g; var w0: float = p.w; p.w = clampf(p.w - h * 2.6 + S.rain * h * 40, 0, 100)
				if p.w > 4: p.g = minf(1, p.g + h / D.CROPS[p.c].h * (1 + sk("agricoltura") * 0.05) * (1.4 if p.get("fert") else 1.0) * ((1.8 if is_night() else 0.4) if p.c == "fiordiluna" else 1.0))
				if int(g0 * 20) != int(p.g * 20) or (w0 < 8) != (p.w < 8): ch = true
			if ch: W.plot_mesh(s)
		elif s.t == "barile" and S.rain > 0.1:
			var a: float = s.st.w; s.st.w = minf(30, a + S.rain * h * 9); if a <= 0 and s.st.w > 0: W.struct_mesh(s)
		elif s.t == "pollaio" and s.st.get("feed", 0) > 0 and S.t >= s.st.next: s.st.egg = s.st.get("egg", 0) + 3; s.st.feed -= 1; s.st.next = S.t + 24
	for id in S.cut.keys():
		if S.t - S.cut[id] > 216:
			var t := W.TREES[id]
			if hyp(t.x - P.x, t.z - P.z) > 25 and not structs.any(func(s: W.St) -> bool: return hyp(s.x - t.x, s.z - t.z) < 2.5): S.cut.erase(id); W.set_tree(t, true)
			else: S.cut[id] = S.t
	for id in S.picked.keys(): if S.t - S.picked[id] > 96 and hyp(W.PICK[id].x - P.x, W.PICK[id].z - P.z) > 20: S.picked.erase(id); W.set_tree(W.PICK[id], true)
	if has("sequoia", "cuo"): S.sh.sequoia.hp = minf(sh_max("sequoia"), S.sh.sequoia.hp + h * 12)
	var d := day_n()
	if d != S.last_day:
		if S.last_day and d > S.last_day:
			if has("sequoia", "sco"): S.sh.sequoia.gift = true
			for c in S.clear: S.clear[c] *= 0.88
			if (d - 1) % 7 == 0: qc("redmoon")
			UI.day(d)
			if d % 2 == 0:
				for i in 60:
					var x := rnd(-170, 110); var z := rnd(-170, 130)
					if W.ground(x, z) < 1.5 or W.near(x, z).any(func(c: W.Col) -> bool: return c.k == W.BOX or c.k == W.RING or hyp(c.x - x, c.z - z) < 2.5): continue
					S.air = {"x": x, "z": z, "t": S.t + rnd(3, 8)}; break
		S.last_day = d
	if S.air != null and S.t >= S.air.t:
		var x: float = S.air.x; var z: float = S.air.z; var c := Grid.new(9, 8); roll("militare", 6, c); roll("clinica", 2, c); roll("market", 2, c); _add_bag(x, W.ground(x, z), z, c, false, true, S.t)
		S.drop = {"x": x, "z": z, "t": S.t + 20}; S.air = null; S.drop_guard = true; sfx("plane"); caption("Un aereo ha lanciato una *cassa di rifornimenti*. Segnata sulla mappa. Non sarai il solo a cercarla.")
	if S.drop_guard and S.drop != null and hyp(S.drop.x - P.x, S.drop.z - P.z) < 80 and not pl.sleep:
		S.drop_guard = false; for i in 3: spawn("predone", S.drop.x + rnd(-6, 6), S.drop.z + rnd(-6, 6))
	if S.drop != null and S.t > S.drop.t: S.drop = null
func attach(w: Item, m: Item, src: Grid) -> bool:
	var d := m.d(); var W0 := w.d()
	if not d.slot in W0.slots or d.has("only") and not w.id in d.only: sfx("no"); say("Non compatibile"); return false
	var old = w.st.mods.get(d.slot); w.st.mods[d.slot] = m.id; if src: src.items.erase(m)
	if old: give(old)
	sfx("reload"); qc("modded"); V.refresh_held(); return true
func detach(w: Item, slot_id: String) -> void:
	var m: String = w.st.mods[slot_id]; w.st.mods.erase(slot_id); var s := wst(w)
	if w.st.get("ammo", 0) > s.get("mag", 999): give(s.ammo, w.st.ammo - s.mag); w.st.ammo = s.mag
	give(m); sfx("reload"); V.refresh_held()
func price(i: Item) -> int:
	var v: float = D.VALUE_OVR.get(i.id, D.VALUE.get(i.d().c, 1)) * i.n
	if i.st.has("dur"): v *= 0.3 + i.st.dur / 140
	return int(v * 0.8)
func tick(dt: float) -> void:
	if pl.stop > 0: pl.stop -= dt; dt *= 0.25
	var n := ceili(dt / 0.034)
	for i in n: upd_player(dt / n)
	upd_enemies(dt); upd_rab(dt)
	if not pl.dead: S.t += dt * 0.02; survive(dt * 0.02); if not pl.dead: world_tick(dt * 0.02); population(dt)
	find_ia(); upd_build(); clean_bags()
