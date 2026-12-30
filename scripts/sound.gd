extends Node
## Suoni: effetti 3D, ambiente e musica.
var bank: Dictionary = {}
var p3: Array[AudioStreamPlayer3D] = []
var p2: Array[AudioStreamPlayer] = []
var i3 := 0
var i2 := 0
var loops: Dictionary = {}
const NAMES := ["bird","bonk","boom","bow","build","chop","click","cricket","drink","dry","eat","fall","good","hit","hurt","magic","moan","no","open","owl","pick","plane","reload","scream","shot_caccia","shot_carabina","shot_pistola","shot_pompa","silshot","step","step_water","step_wood","swing","thunder","water"]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for b in ["Musica", "Effetti", "Ambiente"]:
		AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, b); AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	var lim := AudioEffectHardLimiter.new(); AudioServer.add_bus_effect(0, lim)
	var rv := AudioEffectReverb.new(); rv.room_size = 0.55; rv.damping = 0.7; rv.wet = 0.10; rv.dry = 1.0; rv.hipass = 0.2
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Effetti"), rv)
	for n: String in NAMES:
		var a: Array[AudioStream] = []
		for v in 4:
			var f := "res://assets/audio/%s_%d.wav" % [n, v]
			if ResourceLoader.exists(f): a.append(load(f))
		bank[n] = a
	for i in 28:
		var p := AudioStreamPlayer3D.new(); p.bus = "Effetti"; p.max_distance = 95; p.unit_size = 9; p.attenuation_filter_cutoff_hz = 6000; add_child(p); p3.append(p)
	for i in 14:
		var p := AudioStreamPlayer.new(); p.bus = "Effetti"; add_child(p); p2.append(p)
	for n: String in ["loop_wind", "loop_rain", "loop_fire", "loop_sea", "music_calm", "music_tense"]:
		var s: AudioStreamWAV = load("res://assets/audio/%s.wav" % n)
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_end = int(s.get_length() * s.mix_rate)
		var p := AudioStreamPlayer.new(); p.stream = s; p.volume_db = -60; p.bus = "Musica" if n.begins_with("music") else "Ambiente"; add_child(p); p.play(); loops[n] = p

func room(on: bool) -> void:
	var r: AudioEffectReverb = AudioServer.get_bus_effect(AudioServer.get_bus_index("Effetti"), 0)
	r.wet = 0.24 if on else 0.10; r.room_size = 0.35 if on else 0.6

func level(n: String, v: float, dt: float, sp := 2.0) -> void:
	var p: AudioStreamPlayer = loops[n]
	p.volume_db = linear_to_db(maxf(0.0008, lerpf(db_to_linear(p.volume_db), v, minf(1.0, dt * sp))))

func play(n: String, v := 1.0, x := INF, z := INF, k := "", y := INF) -> void:
	var key := n
	if k != "" and bank.has(n + "_" + k): key = n + "_" + k
	elif n == "shot": key = "shot_pistola"
	var a: Array = bank.get(key, [])
	if a.is_empty(): return
	var s: AudioStream = a[randi() % a.size()]
	if x == INF:
		var p := p2[i2]; i2 = (i2 + 1) % p2.size(); p.stream = s; p.volume_db = linear_to_db(maxf(0.001, v)); p.pitch_scale = randf_range(0.95, 1.05); p.play()
	else:
		var p := p3[i3]; i3 = (i3 + 1) % p3.size(); p.stream = s; p.volume_db = linear_to_db(maxf(0.001, v)); p.unit_size = 22.0 if n == "shot" or n == "scream" else 9.0
		p.global_position = Vector3(x, (W.ground(x, z) + 1.4) if y == INF else y, z); p.pitch_scale = randf_range(0.93, 1.07); p.play()
