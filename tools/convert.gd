extends SceneTree
## godot --headless -s tools/convert.gd : trasforma assets/raw.* in assets/meshes.res
func _init() -> void:
	var idx: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/raw.json"))
	var bin := FileAccess.get_file_as_bytes("res://assets/raw.bin")
	var lib = load("res://scripts/mesh_lib.gd").new()
	for k: String in idx:
		var o := int(idx[k][0]); var n := int(idx[k][1])
		var a := []; a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = bin.slice(o, o + n * 12).to_vector3_array()
		a[Mesh.ARRAY_NORMAL] = bin.slice(o + n * 12, o + n * 24).to_vector3_array()
		a[Mesh.ARRAY_COLOR] = bin.slice(o + n * 24, o + n * 40).to_color_array()
		if k == "terrain": _biome(a)
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		lib.m[k] = am
	print("meshes ", lib.m.size(), " err ", ResourceSaver.save(lib, "res://assets/meshes.res", ResourceSaver.FLAG_COMPRESS))
	quit()

## Confine naturale tra bosco e pianura: rumore al posto delle linee dritte, tinte che si mescolano.
func _biome(a: Array) -> void:
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var n := FastNoiseLite.new(); n.seed = 7; n.frequency = 0.022; n.fractal_octaves = 3; var m := FastNoiseLite.new(); m.seed = 21; m.frequency = 0.012; var rng := RandomNumberGenerator.new(); rng.seed = 5
	var G := [Color("6e9440"), Color("678c3c"), Color("769a45"), Color("5f843a")]; var Y := [Color("b8a95e"), Color("b3a55a"), Color("bdaf64"), Color("afa157")]; var hit := 0
	for i in range(0, v.size(), 3):
		var q := c[i]; var ok := false
		for z: Color in G + Y: if absf(q.r - z.r) + absf(q.g - z.g) + absf(q.b - z.b) < 0.13: ok = true
		if not ok: continue
		hit += 1; var p := (v[i] + v[i + 1] + v[i + 2]) / 3.0; var f := 0.0; var s := 0.0
		var x := p.x + n.get_noise_2d(p.x, p.z) * 42; var z := p.z + n.get_noise_2d(p.x + 500, p.z - 300) * 42
		f = clampf(clampf((14 - z) / 34, 0, 1) + clampf((-60 - x) / 34, 0, 1), 0, 1) * (1 - clampf((x - 116) / 34, 0, 1)); s = clampf(f + rng.randf_range(-0.16, 0.16), 0, 1)
		var o: Color = Y[rng.randi() % 4].lerp(G[rng.randi() % 4], smoothstep(0.2, 0.8, s)); var t := m.get_noise_2d(p.x, p.z); o = o.lerp(Color("4d7434") if t < 0 else Color("93a24a"), minf(0.45, absf(t) * 1.1) * (0.4 + 0.6 * s))
		for j in 3: c[i + j] = o
	a[Mesh.ARRAY_COLOR] = c; print("terreno: triangoli ricolorati ", hit, " su ", v.size() / 3)
