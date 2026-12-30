extends Node
## Camera, luce, meteo, personaggi animati, effetti.
const MAXR := 260
var cam: Camera3D
var sun: DirectionalLight3D
var torch: SpotLight3D
var env: Environment
var sky: ShaderMaterial
var post: ShaderMaterial
var ink: ShaderMaterial
var pls: Array[OmniLight3D] = []
var yaw := PI * 0.85
var pitch := 0.18
var dist := 5.6
var c_d := 5.6
var fov := 72.0
var base_fov := 72.0
var cy := INF
var muzzle := Vector3.ZERO
var flash_t := 0.0
var rig: Dictionary[String, MultiMesh] = {}
var cnt: Dictionary[String, int] = {}
var held: Node3D
var held_key := "-"
var held_tip := 0.5
var fx: MultiMesh
var parts: Array[Dictionary] = []
var tr: Array[Dictionary] = []
var falls: Array[Dictionary] = []
var shakes: Array[Dictionary] = []
var rab: MultiMesh
var mflash: MeshInstance3D
var mflash2: MeshInstance3D
var mf2_t := 0.0
var rain: GPUParticles3D
var ff: GPUParticles3D
var fk := 0.0
var ins := 0.0
var tt := 0.0
var quality := 2
var pad_rumble := true
var decals: Array[Decal] = []
var dec_i := 0
var menu_a := 0.0
var _lamp_t := 0.0
var _near: Array[W.Lamp] = []
var _amb_t := 0.0

func setup(root: Node3D) -> void:
	cam = Camera3D.new(); cam.near = 0.12; cam.far = 620; cam.fov = fov; root.add_child(cam); cam.make_current()
	var al := AudioListener3D.new(); cam.add_child(al); al.make_current()
	sun = DirectionalLight3D.new(); sun.shadow_enabled = true; sun.directional_shadow_max_distance = 110; sun.directional_shadow_split_1 = 0.08; sun.directional_shadow_split_2 = 0.22; sun.directional_shadow_split_3 = 0.5; sun.directional_shadow_blend_splits = true; sun.shadow_bias = 0.06; sun.shadow_normal_bias = 1.4; sun.light_angular_distance = 0.6; root.add_child(sun)
	torch = SpotLight3D.new(); torch.spot_range = 34; torch.spot_angle = 38; torch.spot_angle_attenuation = 0.7; torch.spot_attenuation = 0.7; torch.shadow_enabled = true; torch.light_color = Color(1, 0.93, 0.78); torch.visible = false; root.add_child(torch)
	for i in 8:
		var o := OmniLight3D.new(); o.light_energy = 0; o.omni_range = 13; o.omni_attenuation = 1.1; o.visible = false; root.add_child(o); pls.append(o)
	env = Environment.new(); sky = ShaderMaterial.new(); sky.shader = load("res://shaders/sky.gdshader"); var s := Sky.new(); s.sky_material = sky; s.radiance_size = Sky.RADIANCE_SIZE_64; s.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env.background_mode = Environment.BG_SKY; env.sky = s; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_white = 5.0
	env.fog_enabled = true; env.fog_mode = Environment.FOG_MODE_DEPTH; env.fog_depth_curve = 1.0; env.fog_sky_affect = 0.0; env.fog_sun_scatter = 0.15
	env.glow_enabled = true; env.glow_intensity = 0.55; env.glow_bloom = 0.04; env.glow_hdr_threshold = 1.1; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.ssao_radius = 1.4; env.ssao_intensity = 2.2; env.ssao_light_affect = 0.15; env.adjustment_enabled = true; env.adjustment_contrast = 1.04; env.adjustment_saturation = 1.08
	env.volumetric_fog_density = 0.006; env.volumetric_fog_length = 90; env.volumetric_fog_anisotropy = 0.55; env.volumetric_fog_ambient_inject = 0.25; env.volumetric_fog_sky_affect = 0.0
	var we := WorldEnvironment.new(); we.environment = env; root.add_child(we)
	# contorno a inchiostro
	var q := MeshInstance3D.new(); var qm := QuadMesh.new(); q.mesh = qm; ink = ShaderMaterial.new(); ink.shader = load("res://shaders/ink.gdshader"); ink.render_priority = 100; q.material_override = ink; q.extra_cull_margin = 16384; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.position = Vector3(0, 0, -1); cam.add_child(q)
	var cl := CanvasLayer.new(); cl.layer = -1; var cr := ColorRect.new(); cr.set_anchors_preset(Control.PRESET_FULL_RECT); cr.mouse_filter = Control.MOUSE_FILTER_IGNORE; post = ShaderMaterial.new(); post.shader = load("res://shaders/post_gl.gdshader" if RenderingServer.get_current_rendering_method() == "gl_compatibility" else "res://shaders/post.gdshader"); cr.material = post; cl.add_child(cr); root.add_child(cl)
	for n: String in W.ML:
		if n.begins_with("rig_"): rig[n.substr(4)] = _mm(root, n, "glow" if n == "rig_spore" else "char", MAXR * (2 if n in ["rig_armU", "rig_armL", "rig_legU", "rig_legL", "rig_shoe"] else 1), not n.begins_with("rig_face")); cnt[n.substr(4)] = 0
	for w in ["pistola", "pompa", "carabina", "caccia", "mazza", "ascia", "coltello"]: _merge(root, w)
	rab = _mm(root, "rabbit", "char", 12)
	held = Node3D.new(); root.add_child(held)
	mflash = W.mi("mflash", "glow", root, false); mflash.visible = false; mflash2 = W.mi("mflash", "glow", root, false); mflash2.visible = false
	fx = MultiMesh.new(); fx.transform_format = MultiMesh.TRANSFORM_3D; fx.use_colors = true; var bm := BoxMesh.new(); bm.size = Vector3(1.5, 1.5, 1.5); fx.mesh = bm; fx.instance_count = 500; fx.visible_instance_count = 0
	var fn := MultiMeshInstance3D.new(); fn.multimesh = fx; fn.custom_aabb = AABB(Vector3(-400, -100, -400), Vector3(800, 300, 800)); var fm := StandardMaterial3D.new(); fm.vertex_color_use_as_albedo = true; fm.vertex_color_is_srgb = true; fm.roughness = 1; fn.material_override = fm; fn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(fn)
	for i in 16:
		var m := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 0.012; cm.bottom_radius = 0.012; cm.height = 1; cm.radial_segments = 4; cm.rings = 1; m.mesh = cm; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color(3, 2.6, 1.4, 0.8); mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.material_override = mt; m.visible = false; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(m); tr.append({"m": m, "mt": mt, "t": 0.0})
	rain = _emitter(root, 2600, 0.55, Vector3(18, 0.5, 18), Vector3(0.7, -26, 0), QuadMesh.new(), Color(0.75, 0.85, 0.92, 0.35)); (rain.draw_pass_1 as QuadMesh).size = Vector2(0.014, 0.75)
	ff = _emitter(root, 130, 6.0, Vector3(26, 2.2, 26), Vector3(0, 0.05, 0), QuadMesh.new(), Color(2.2, 2.8, 0.8, 1)); (ff.draw_pass_1 as QuadMesh).size = Vector2(0.06, 0.06); (ff.process_material as ParticleProcessMaterial).turbulence_enabled = true
	(ff.draw_pass_1.surface_get_material(0) as StandardMaterial3D).billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	var im := Image.create(64, 64, true, Image.FORMAT_RGBA8); var ns := FastNoiseLite.new(); ns.frequency = 0.09
	for y in 64: for x in 64: var l := Vector2(x - 32, y - 32).length() / 32.0 + ns.get_noise_2d(x, y) * 0.7; im.set_pixel(x, y, Color(1, 1, 1, clampf((0.75 - l) * 5, 0, 1)))
	im.generate_mipmaps(); var tx := ImageTexture.create_from_image(im)
	for i in 40: var d := Decal.new(); d.texture_albedo = tx; d.size = Vector3(1, 1.2, 1); d.visible = false; d.distance_fade_enabled = true; d.distance_fade_begin = 30; d.cull_mask = 1048575; root.add_child(d); decals.append(d)
func _emitter(root: Node3D, n: int, life: float, ext: Vector3, vel: Vector3, mesh: Mesh, col: Color) -> GPUParticles3D:
	var p := GPUParticles3D.new(); p.amount = n; p.lifetime = life; p.preprocess = life; p.visibility_aabb = AABB(Vector3(-30, -30, -30), Vector3(60, 60, 60)); var m := ParticleProcessMaterial.new(); m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; m.emission_box_extents = ext; m.direction = vel.normalized(); m.spread = 1; m.initial_velocity_min = vel.length(); m.initial_velocity_max = vel.length() * 1.15; m.gravity = Vector3.ZERO; p.process_material = m
	var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.albedo_color = col; mt.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y; mt.cull_mode = BaseMaterial3D.CULL_DISABLED; mt.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA; mt.distance_fade_min_distance = 1.5; mt.distance_fade_max_distance = 7.0; mesh.surface_set_material(0, mt); (mesh as QuadMesh).material = mt; p.draw_pass_1 = mesh; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; p.emitting = false; root.add_child(p); return p
func _mm(root: Node3D, mesh: String, mat: String, n: int, shadow := true) -> MultiMesh:
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_colors = true; m.mesh = W.ML[mesh]; m.instance_count = n; m.visible_instance_count = 0
	var i := MultiMeshInstance3D.new(); i.multimesh = m; i.material_override = W.mats[mat]; i.custom_aabb = AABB(Vector3(-400, -100, -400), Vector3(800, 300, 800)); if not shadow: i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(i); return m
func _merge(root: Node3D, w: String) -> void: ## arma completa in un solo pezzo, per le mani degli altri
	var st := SurfaceTool.new(); st.append_from(W.ML["w_" + w], 0, Transform3D.IDENTITY)
	for s: String in W.DATA.wpn[w].defs: st.append_from(W.ML["w_%s_def_%s" % [w, s]], 0, Transform3D.IDENTITY)
	W.ML["mano_" + w] = st.commit(); rig["g_" + w] = _mm(root, "mano_" + w, "char", 40); cnt["g_" + w] = 0
func set_quality(q: int) -> void: ## 0 bassa, 1 media, 2 alta, 3 ultra
	quality = q; var vp := get_viewport(); var fw := RenderingServer.get_current_rendering_method() == "forward_plus"
	# Con Vulkan niente MSAA: la profondità letta dal contorno a inchiostro arriverebbe vuota su alcune schede.
	vp.msaa_3d = Viewport.MSAA_DISABLED if fw else [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_2X, Viewport.MSAA_4X][q]
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED if not fw else Viewport.SCREEN_SPACE_AA_FXAA if q == 0 else Viewport.SCREEN_SPACE_AA_SMAA
	env.ssao_enabled = fw and q >= 1; env.volumetric_fog_enabled = fw and q >= 2; env.ssil_enabled = fw and q >= 3; env.glow_enabled = q >= 1
	sun.directional_shadow_max_distance = [55, 80, 110, 160][q]; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if q == 0 else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	RenderingServer.directional_shadow_atlas_set_size([1536, 2048, 4096, 8192][q], true); RenderingServer.directional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, RenderingServer.SHADOW_QUALITY_SOFT_HIGH][q])
	vp.positional_shadow_atlas_size = [1024, 2048, 4096, 4096][q]
	for n in W.grass_nodes: n.visibility_range_end = n.get_meta("vr") * [0.45, 0.7, 1.0, 1.35][q]; n.multimesh.visible_instance_count = int(n.multimesh.instance_count * [0.45, 0.75, 1.0, 1.0][q])
	G.grass_low = q == 0
func rumble(a: float, t: float) -> void:
	if pad_rumble: for j in Input.get_connected_joypads(): Input.start_joy_vibration(j, a * 0.5, a, t)
func cam_dir() -> Vector3: return -cam.global_basis.z

# ---------- effetti ----------
func burst(p: Vector3, c: Color, n: int, v: float) -> void:
	if p.distance_squared_to(cam.global_position) > 3600: return
	for i in n:
		if parts.size() > 480: return
		parts.append({"p": p + Vector3(randf_range(-0.15, 0.15), randf_range(-0.15, 0.15), randf_range(-0.15, 0.15)), "v": Vector3(randf_range(-v, v), randf_range(0.4, v * 1.6), randf_range(-v, v)), "r": randf_range(0.02, 0.055), "t": randf_range(0.4, 1.1), "c": c})
	if c.r < 0.8 and c.g < 0.55 and n == 10: _splat(p, c)
func _splat(p: Vector3, c: Color) -> void:
	var d := decals[dec_i]; dec_i = (dec_i + 1) % decals.size(); var x := p.x + randf_range(-0.5, 0.5); var z := p.z + randf_range(-0.5, 0.5); d.position = Vector3(x, W.support(x, z, p.y - 0.8), z); d.rotation.y = randf() * TAU; var s := randf_range(0.5, 1.2); d.size = Vector3(s, 0.8, s); d.modulate = c.darkened(0.45); d.visible = true
func tracer(a: Vector3, b: Vector3) -> void:
	var t: Dictionary = tr[0]
	for q in tr: if q.t < t.t: t = q
	var d := a.distance_to(b)
	if d < 0.5: return
	t.t = 0.07; var m: MeshInstance3D = t.m; m.visible = true; var y := (b - a) / d; var x := y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized(); m.global_transform = Transform3D(Basis(x, y * d, x.cross(y)), (a + b) / 2)
func floater(p: Vector3, t: String, k := "") -> void: UI.floater(p, t, k)
func shake_struct(s: W.St) -> void: shakes.append({"s": s, "t": 0.3})
func eject() -> void:
	var r := -cam.global_basis.x if G.act_w().id == "balestra" else cam.global_basis.x
	if G.act_w().id != "balestra": parts.append({"p": muzzle - cam_dir() * 0.4, "v": r * randf_range(1.2, 2) + Vector3(0, randf_range(1.5, 2.5), 0), "r": 0.018, "t": 1.6, "c": Color(0.9, 0.7, 0.25)})
func fall_tree(t: W.Tree3) -> void:
	var m := W.mi("v_" + t.k, "world"); m.position = Vector3(t.x, t.y, t.z); m.scale = Vector3.ONE * t.s; falls.append({"m": m, "t": 0.0, "a": atan2(t.x - G.P.x, t.z - G.P.z), "ry": t.ry, "s": t.s}); G.sfx("fall", 1, t.x, t.z)
func upd_fx(dt: float) -> void:
	var n := 0; var P := G.P
	for i in range(parts.size() - 1, -1, -1):
		var q := parts[i]; q.t -= dt
		if q.t <= 0: parts.remove_at(i); continue
		q.v.y -= dt * 7; q.p += q.v * dt; var g := W.ground(q.p.x, q.p.z) + 0.03
		if q.p.y < g and P.y < g + 4: q.p.y = g; q.v.x *= 0.8; q.v.z *= 0.8; q.v.y = absf(q.v.y) * 0.25
		fx.set_instance_transform(n, Transform3D(Basis.from_euler(Vector3(q.t * 7, q.t * 5, 0)) * (q.r * minf(1, q.t * 3)), q.p)); fx.set_instance_color(n, q.c); n += 1
	fx.visible_instance_count = n
	for t in tr:
		if t.t > 0: t.t -= dt; t.mt.albedo_color.a = clampf(t.t / 0.07, 0, 1) * 0.8
		else: t.m.visible = false
	for i in range(falls.size() - 1, -1, -1):
		var f := falls[i]; f.t += dt; var k := minf(1, pow(f.t / 1.1, 2)) * 1.5; f.m.basis = (Basis(Vector3(cos(f.a), 0, -sin(f.a)), k) * Basis(Vector3.UP, f.ry)).scaled(Vector3.ONE * f.s)
		if f.t > 1.05 and not f.has("hit"): f.hit = true; G.pl.shake = minf(1, G.pl.shake + 0.3); for q in 6: burst(f.m.position + Vector3(sin(f.a), 0.1, cos(f.a)) * q, W.hx(0xb9a878), 4, 1.5)
		if f.t > 3: f.m.queue_free(); falls.remove_at(i)
	for i in range(shakes.size() - 1, -1, -1):
		var s := shakes[i]; s.t -= dt
		if not is_instance_valid(s.s.node): shakes.remove_at(i); continue
		s.s.node.position = Vector3(s.s.x, s.s.y, s.s.z) + (Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * 0.04 if s.t > 0 else Vector3.ZERO)
		if s.t <= 0: shakes.remove_at(i)
	flash_t -= dt; mflash.visible = flash_t > 0
	if mflash.visible: mflash.global_transform = Transform3D(Basis.looking_at(-cam_dir()) * randf_range(0.8, 1.4), muzzle)
	mf2_t -= dt; mflash2.visible = mf2_t > 0; n = 0
	for r in G.RAB: if not r.dead and n < 12: rab.set_instance_transform(n, Transform3D(Basis(Vector3.UP, r.yaw), Vector3(r.x, r.y + absf(sin(r.h)) * 0.22, r.z))); rab.set_instance_color(n, Color.WHITE); n += 1
	rab.visible_instance_count = n
	var under := G.pl.in_sh != "" or G.pl.in_h != null; var R: float = G.S.rain
	rain.emitting = R > 0.05 and not under; rain.visible = not under; rain.amount_ratio = clampf(R, 0.05, 1); rain.global_position = cam.global_position + Vector3(0, 9, 0)
	var k2 := maxf(W.forest(P.x, P.z), 0.15) * G.night_k() * (1 - R); ff.emitting = k2 > 0.1; ff.amount_ratio = clampf(k2, 0.05, 1); ff.global_position = Vector3(snappedf(P.x, 8), P.y + 2, snappedf(P.z, 8))

# ---------- personaggi ----------
func jt(p: Transform3D, x: float, y: float, z: float, rx := 0.0, ry := 0.0, rz := 0.0) -> Transform3D: return p * Transform3D(Basis.from_euler(Vector3(rx, ry, rz)), Vector3(x, y, z))
func part(k: String, t: Transform3D, c := Color.WHITE) -> void:
	var m := rig[k]; var i := cnt[k]
	if i >= m.instance_count: return
	m.set_instance_transform(i, t); m.set_instance_color(i, c); cnt[k] = i + 1
var a_tilt := 0.0; var a_hip := 0.86; var a_lean := 0.0; var a_tw := 0.0; var a_rl := 0.0; var a_hx := 0.0; var a_hz := 0.0
var a_lL := 0.0; var a_lR := 0.0; var a_kL := 0.0; var a_kR := 0.0; var a_aL := Vector3.ZERO; var a_aR := Vector3.ZERO
var t_torso: Transform3D; var t_head: Transform3D; var t_hand: Transform3D
func _rig(pos: Vector3, yw: float, s: float, skin: Color, shirt: Color, pant: Color, hair: Color, hat: Color, bald: bool, skirt: bool, zf: bool, pack: Color, vest: Color) -> void:
	var root := Transform3D(Basis.from_euler(Vector3(a_tilt, yw, 0)) * s, pos)
	t_torso = jt(root, 0, a_hip, 0, a_lean, a_tw, a_rl); t_head = jt(t_torso, 0, 0.58, 0, a_hx, 0, a_hz)
	var aL := jt(t_torso, 0.245, 0.47, 0, a_aL.x, 0, a_aL.y); var aR := jt(t_torso, -0.245, 0.47, 0, a_aR.x, 0, a_aR.y); var bL := jt(aL, 0, -0.27, 0, a_aL.z); t_hand = jt(aR, 0, -0.27, 0, a_aR.z)
	var lL := jt(root, 0.1, a_hip, 0, a_lL, 0, 0.03); var lR := jt(root, -0.1, a_hip, 0, a_lR, 0, -0.03); var kL := jt(lL, 0, -0.43, 0, a_kL); var kR := jt(lR, 0, -0.43, 0, a_kR)
	part("torso", t_torso, shirt); part("head", t_head, skin); part("faceZ" if zf else "faceH", t_head)
	if not bald: part("hair", t_head, hair)
	if hat.a > 0: part("hat", t_head, hat)
	part("armU", aL, shirt); part("armU", aR, shirt); part("armL", bL, skin); part("armL", t_hand, skin)
	if skirt: part("skirt", t_torso, shirt)
	var lc := skin if skirt else pant; part("legU", lL, lc); part("legU", lR, lc); part("legL", kL, lc); part("legL", kR, lc); part("shoe", kL); part("shoe", kR)
	if pack.a > 0: part("pack", t_torso, pack)
	if vest.a > 0: part("vest", t_torso, vest)
const NOC := Color(0, 0, 0, 0)
func _enemies() -> void:
	var cp := cam.global_position; var cd := cam_dir()
	for e in G.EN:
		var v := Vector3(e.x, e.y + 1, e.z) - cp; var l := v.length()
		if l > 125 or l > 9 and v.dot(cd) < l * 0.35: continue
		var sn := sin(e.ph); var cs := cos(e.ph); var mv := clampf(e.mv, 0, 5); var y := e.y; a_rl = 0; a_tilt = 0; a_tw = 0; a_hz = 0; a_hx = 0
		if e.dead:
			var k := pow(minf(1, e.dt * 2.6), 2); a_tilt = e.fa * k * 1.5; y += k * 0.16 * e.s - maxf(0, e.dt - 140) * 0.03; a_hip = 0.86; a_lean = 0; a_lL = 0.15; a_lR = -0.1; a_kL = 0.2; a_kR = 0.35; a_aL = Vector3(-0.4 * k, 0.5 * k + 0.1, -0.3); a_aR = Vector3(-0.2 * k, -0.9 * k - 0.1, -0.5); a_hz = 0.3 * k
		elif e.hum:
			var w := (0.85 if mv > 3 else 0.5) if mv > 0.1 else 0.0; var ml := not G.GUNS.has(e.w); var ai := e.st == "shoot" and e.flee <= 0 and not ml; a_hip = 0.87; a_lean = 0.06; a_lL = sn * w; a_lR = -sn * w; a_kL = maxf(0, -cs) * w * 1.4; a_kR = maxf(0, cs) * w * 1.4; a_aR = Vector3(-1.5, 0.12, -0.08) if ai else Vector3(-0.7, 0.1, -1); a_aL = Vector3(-1.35, -0.45, -0.3) if ai else Vector3(-0.8, -0.5, -0.9)
			if ml: var at := sin(clampf(e.anim / 0.55, 0, 1) * PI) if e.anim > 0 else 0.0; a_aR = Vector3(-0.5 - at * 2.1 - sn * w * 0.5, 0.05, -0.7 + at * 0.5); a_aL = Vector3(sn * w * 0.8, 0.1, -0.4)
			if e.st == "idle" and e.search > 0 and e.search < 900 and mv < 0.1: a_hip = 0.6; a_lean = 0.55; a_lL = -0.95; a_lR = -0.75; a_kL = 1.35; a_kR = 1.3; a_hx = 0.25; a_aL = Vector3(-1.0 + sin(tt * 5 + e.s * 90) * 0.25, 0.1, -0.5)
		else:
			var w := minf(0.75, 0.22 + mv * 0.14) if mv > 0.08 else 0.0; a_hip = 0.86 + absf(sn) * 0.03 * w; a_lean = 0.16 + (0.22 if e.k == "corr" else 0.0) - 0.35 * e.hit_t; a_rl = sin(e.ph * 0.5) * 0.09; a_tw = sn * 0.16 * w; a_lL = sn * w; a_lR = -sn * w * (0.65 if e.k == "zomb" else 1.0); a_kL = maxf(0, -cs) * w * 1.5; a_kR = maxf(0, cs) * w * 1.2
			var at := sin(clampf(e.anim / 0.55, 0, 1) * PI) if e.anim > 0 else 0.0; var up := -2.5 if e.climb != null else -2.75 if e.up else 0.0; var b := sin(e.ph * 1.3) * 0.13
			if up != 0:
				a_aL = Vector3(up + sin(e.ph * 2.2) * 0.3, -0.2, -0.15); a_aR = Vector3(up + cos(e.ph * 2.4) * 0.3, 0.2, -0.15); a_hx = -0.55
				if e.climb != null: a_lL = -0.8 + sn * 0.4; a_lR = -0.8 - sn * 0.4; a_kL = 1.1; a_kR = 1.1
			elif e.st == "chase" or e.st == "hear": a_aL = Vector3(-1.35 + b - at * 0.9, -0.08, -0.15 - at * 0.3); a_aR = Vector3(-1.2 - b - at * 0.9, 0.08, -0.3); a_hx = -0.12
			else: a_aL = Vector3(-0.15 + sn * w * 0.5, 0.1, -0.25); a_aR = Vector3(-0.1 - sn * w * 0.5, -0.1, -0.4); a_hx = 0.1
			a_hz = sin(e.ph * 0.37 + e.s * 40) * 0.22
		_rig(Vector3(e.x, y, e.z), e.yaw, e.s, e.skin, e.shirt, e.pant, e.hair, e.hat, e.bald, e.skirt, not e.hum, e.pack_c, e.vest_c)
		if e.hum and not e.dead:
			var ml := not G.GUNS.has(e.w); var h := jt(t_hand, 0, -0.28, 0.02, 0.3) if ml else jt(t_hand, 0, -0.28, 0.02, PI / 2) if e.st == "shoot" and e.flee <= 0 or e.w == "pistola" else jt(t_torso, -0.1, 0.12, 0.27, 0.15, 1.2); part("g_" + e.w, h)
			if e.fl > 0: mf2_t = 0.05; mflash2.global_transform = h * Transform3D(Basis.IDENTITY, Vector3(0, 0.05, W.DATA.wpn[e.w].tip))
		elif e.k == "cort": part("twig", t_head)
		elif e.k == "spora": part("spore", t_torso)
		if e.burn > 0 and not e.dead and randf() < 0.5: burst(Vector3(e.x, e.y + randf_range(0.4, 1.6), e.z), Color(2.5, 1.2, 0.3), 1, 0.7)
func weapon_node(i: G.Item) -> Node3D: ## arma assemblata coi moduli montati
	var n := Node3D.new(); var w: Dictionary = W.DATA.wpn[i.id]; var mods: Dictionary = i.st.get("mods", {}); W.mi("w_" + i.id, "char", n)
	for s: String in w.defs: if not mods.has(s): W.mi("w_%s_def_%s" % [i.id, s], "char", n)
	for m: String in mods.values(): if W.ML.has("w_%s_%s" % [i.id, m]): W.mi("w_%s_%s" % [i.id, m], "char", n)
	return n
func refresh_held() -> void:
	var w := G.act_w(); var k := (w.id + str(w.st.get("mods"))) if w else ""
	if k == held_key: return
	held_key = k
	for c in held.get_children(): c.queue_free()
	if w == null: return
	held.add_child(weapon_node(w)); held_tip = W.DATA.wpn[w.id].tip
	for m: String in w.st.get("mods", {}).values(): held_tip = maxf(held_tip, W.DATA.wpn[w.id].mods.get(m, {"tip": 0}).tip)
func _player(dt: float) -> void:
	var p := G.pl; var P := G.P; var S := G.S; var w: G.Item = G.act_w(); var shirt := W.hx(0xe9a51c); var hat := NOC; var vest := NOC; var pack := NOC
	if S.eq.testa: hat = W.hx(0x5c6844 if S.eq.testa.id == "casco" else 0xe0301e)
	if S.eq.corpo and S.eq.corpo.id == "giacca": shirt = W.hx(0xa3532c)
	if S.eq.corpo and S.eq.corpo.id != "giacca": vest = W.hx(0x55603f if S.eq.corpo.id == "gilet" else 0x7a4a2a)
	if S.eq.zaino: pack = W.hx(S.eq.zaino.d().m[1])
	var y := P.y; a_rl = 0; a_hz = 0; a_tilt = 0; var sn := sin(p.ph); var cs := cos(p.ph); var mv := p.moving and p.ladder == null; var W0 := ((0.95 if p.run else 0.55) * (0.7 if p.crouch else 1.0)) if mv else 0.0
	p.cr = lerpf(p.cr, 1.0 if p.crouch else 0.0, minf(1, dt * 10)); var cr := p.cr; var br := sin(tt * 1.6) * 0.012 * (1 - W0)
	a_hip = 0.86 - cr * 0.27 + absf(sn) * 0.035 * W0; a_lean = (0.24 if p.run and mv else 0.03) + cr * 0.35 + br; a_tw = sn * 0.14 * W0; a_lL = sn * W0 - cr * 0.95; a_lR = -sn * W0 - cr * 0.75; a_kL = maxf(0, -cs) * W0 * 1.6 + cr * 1.35; a_kR = maxf(0, cs) * W0 * 1.6 + cr * 1.3; a_hx = clampf(pitch * 0.5, -0.4, 0.4) - cr * 0.25
	var gun := G.is_gun(w); var long: bool = gun and not w.d().has("side"); var face := p.aim or p.shot_t > 0 or G.i_fire; var rn := 0.8 if p.run else 0.0; a_aL = Vector3(-sn * W0 * 0.9, 0.1, -0.25 - rn); a_aR = Vector3(sn * W0 * 0.9, -0.1, -0.25 - rn); var chest := false
	if gun:
		if face and p.rel <= 0: var pt := clampf(pitch, -0.9, 0.9) - a_lean; a_aR = Vector3(-1.5 + pt - p.recoil * 0.05, 0.12 if long else 0.2, -0.06); a_aL = Vector3(-1.38 + pt, -0.42 if long else -0.32, -0.25)
		elif p.rel > 0: var q := sin(p.rel * 9) * 0.25; a_aR = Vector3(-0.9, 0.15, -0.75); a_aL = Vector3(-0.9 + q, -0.45, -0.9 + q)
		elif long: chest = true; a_aR = Vector3(-0.55, 0.12, -1.05); a_aL = Vector3(-0.75, -0.45, -0.85)
		else: a_aR = Vector3(-0.35 + sn * W0 * 0.4, 0, -0.7)
	elif w and p.atk <= 0: a_aR = Vector3(-0.35 + sn * W0 * 0.4, -0.08, -0.75)
	if p.atk > 0 and not gun:
		var t := 1 - p.atk / p.atk_m; var alt := p.swing % 2 == 1; var k := -t / 0.35 if t < 0.35 else lerpf(-1, 1.2, (t - 0.35) / 0.25) if t < 0.6 else lerpf(1.2, 0, (t - 0.6) / 0.4)
		if w and w.id == "lancia": a_aR = Vector3(-1.35, 0.1, -0.9 + maxf(0, k) * 0.85); a_aL = Vector3(-1.2, -0.5, -0.6 + maxf(0, k) * 0.4)
		else:
			a_aR = Vector3(lerpf(-0.4, -2.9, -k) if k < 0 else lerpf(-2.4, -0.5, clampf(k, 0, 1)), -0.35 if alt else 0.3, -0.9 if k < 0 else -0.2); a_tw = k * (0.5 if alt else -0.5)
			if w and w.id in ["ascia", "mazza"]: a_aL = Vector3(a_aR.x * 0.95, -0.5, -0.6)
		a_lean += maxf(0, k) * 0.28
	if p.ladder != null: a_lean = 0.05; a_hip = 0.86; a_lL = -0.8 + sn * 0.55; a_lR = -0.8 - sn * 0.55; a_kL = 1.1 - sn * 0.4; a_kR = 1.1 + sn * 0.4; a_aL = Vector3(-2.3 - sn * 0.45, 0, -0.5); a_aR = Vector3(-2.3 + sn * 0.45, 0, -0.5)
	elif not p.ground and not p.dead: a_lL = -0.5; a_lR = 0.2; a_kL = 0.8; a_kR = 0.6
	if p.dead: p.dead_t += dt; var k := pow(minf(1, p.dead_t * 2), 2); a_tilt = -1.5 * k; y += 0.16 * k; a_lL = 0.1; a_lR = 0.1; a_kL = 0.2; a_kR = 0.2; a_lean = 0; a_aL = Vector3(-0.2, k, -0.2); a_aR = Vector3(-0.2, -k, -0.2)
	if p.fp: held.visible = false; muzzle = cam.global_position + cam_dir() * 0.6 - Vector3(0, 0.12, 0); return
	_rig(Vector3(P.x, y, P.z), P.yaw, 1, W.hx(0xeab48a), shirt, W.hx(0x3f6f9c), W.hx(0x4a2a18), hat, false, false, false, pack, vest)
	held.visible = w != null and p.ladder == null and not p.dead
	if w: var h := jt(t_torso, -0.13, 0.13, 0.26, 0.12, 1.15, -0.1) if chest else jt(t_hand, 0, -0.28, 0.02, PI / 2 if gun or w.id == "lancia" and p.atk > 0 else 0.3); held.global_transform = h; muzzle = h * Vector3(0, 0.05, held_tip)
func draw_chars(dt: float, player := true) -> void:
	for k in cnt: cnt[k] = 0
	if player: _player(dt)
	else: held.visible = false
	_enemies()
	for k in cnt: rig[k].visible_instance_count = cnt[k]

# ---------- luce, cielo ----------
var PAL := {"dT": 0x8fb0bd, "dB": 0xe0d2ac, "fT": 0x6fa3b4, "fB": 0xbfd2b8, "nT": 0x0a1130, "nB": 0x232747, "sT": 0x6d6096, "sB": 0xee9a5c, "rT": 0x5f6a68, "rB": 0x929a8c, "mT": 0x24070f, "mB": 0x6a2224}
func upd_env(dt: float) -> void:
	tt += dt; var P := G.P; var S := G.S; var h := G.hour(); var n := G.night_k(); var rm := G.red_moon(); var R: float = maxf(S.cloud - 0.35, 0) / 0.65; fk = lerpf(fk, W.forest(P.x, P.z), minf(1, dt * 0.8))
	var a := (h - 6) / 12 * PI; var el := sin(a); var dusk := maxf(0, 1 - absf(el) / 0.38) * (1 - n * 0.75)
	var top := W.hx(PAL.dT).lerp(W.hx(PAL.fT), fk).lerp(W.hx(PAL.rT), R * 0.8).lerp(W.hx(PAL.sT), dusk * 0.7 * (1 - R * 0.6)).lerp(W.hx(PAL.mT if rm else PAL.nT), n)
	var bot := W.hx(PAL.dB).lerp(W.hx(PAL.fB), fk).lerp(W.hx(PAL.rB), R * 0.8).lerp(W.hx(PAL.sB), dusk * 0.8 * (1 - R * 0.6)).lerp(W.hx(PAL.mB if rm else PAL.nB), n)
	var sd := Vector3(-cos(a) * 0.85, maxf(el, -0.3), 0.42).normalized(); var moon := W.hx(0xff5a40 if rm else 0xf6f0d8)
	sky.set_shader_parameter("top", top); sky.set_shader_parameter("bot", bot); sky.set_shader_parameter("night", n); sky.set_shader_parameter("cloud", S.cloud); sky.set_shader_parameter("sun_d", sd); sky.set_shader_parameter("sun_c", (W.hx(0xffa860) if dusk > 0.3 else W.hx(0xfff0c0)) * (1 - R * 0.8)); sky.set_shader_parameter("moon_c", moon)
	var under := G.pl.in_sh != "" or G.pl.in_h != null; ins = lerpf(ins, 1.0 if under else 0.0, minf(1, dt * 3))
	env.fog_light_color = bot; env.fog_depth_begin = lerpf(lerpf(55, 14, n), 12, R * 0.7); env.fog_depth_end = lerpf(lerpf(300, 150, n), 125, R * 0.7); env.volumetric_fog_albedo = bot; env.volumetric_fog_density = lerpf(0.004, 0.014, maxf(maxf(dusk * 0.7, fk * 0.35), maxf(n * 0.6, S.rain))); ink.set_shader_parameter("fog_d", env.fog_depth_end)
	W.far_mat.albedo_color = Color(bot.r * 0.84, bot.g * 0.84, bot.b * 0.86)
	var nd := n > 0.5; var L := Vector3(-sd.x, 0.75, -sd.z).normalized() if nd else Vector3(sd.x, maxf(0.22, sd.y), sd.z).normalized(); var k := (n - 0.5) * 2 if nd else 1 - n * 2
	sun.light_color = (W.hx(0xff6a50) if rm else W.hx(0x9ab4f0)) if nd else W.hx(0xffecc8).lerp(W.hx(0xffa866), clampf(dusk * 1.3, 0, 1)); sun.light_energy = k * (0.34 if nd else lerpf(1.5, 0.35, R)); sun.basis = Basis.looking_at(-L)
	env.ambient_light_color = top.lerp(Color.WHITE, lerpf(0.55, 0.15, n)); env.ambient_light_energy = lerpf(lerpf(0.5, 0.58, R), 0.8, n) * (1 - ins * 0.35)
	var wet: float = clampf(S.rain * 1.3, 0, 1); RenderingServer.global_shader_parameter_set("wet", wet); RenderingServer.global_shader_parameter_set("wind", 1 + S.rain * 1.6); RenderingServer.global_shader_parameter_set("player_pos", P.v())
	_lamp_t -= dt
	if _lamp_t <= 0:
		_lamp_t = 0.25; _near.clear()
		for l in W.LAMPS: if absf(l.x - P.x) < 50 and absf(l.z - P.z) < 50: _near.append(l)
		var f := func(l: W.Lamp) -> float: return G.hyp(l.x - P.x, l.z - P.z) + absf(l.y - P.y - 1) * 1.2
		_near.sort_custom(func(x: W.Lamp, y: W.Lamp) -> bool: return f.call(x) < f.call(y))
	for i in pls.size():
		var o := pls[i]
		if i == 7 and flash_t > 0: o.visible = true; o.position = muzzle; o.light_color = Color(1, 0.8, 0.45); o.light_energy = 4; o.omni_range = 16; o.shadow_enabled = false; continue
		if i >= _near.size(): o.visible = false; continue
		var l := _near[i]; o.visible = true; o.position = Vector3(l.x, l.y + 0.3, l.z); o.light_color = l.c; o.omni_range = 30.0 if l.i > 25 else 13.0; o.shadow_enabled = i < quality
		o.light_energy = l.i * 0.17 * (0.85 + sin(tt * 11 + i) * 0.1 + randf() * 0.1 if l.fire else 1.0) * lerpf(0.45, 1, maxf(n, ins * 0.6))
		if l.fire and randf() < dt * 8: burst(Vector3(l.x, l.y - 0.2, l.z), Color(2.6, 1.2, 0.3), 1, 0.5)
	var w: G.Item = G.act_w(); G.pl.wl = w != null and "torcia_arma" in w.st.get("mods", {}).values(); torch.visible = G.pl.light and not G.pl.dead and G.running
	if torch.visible: torch.light_energy = 26.0 if G.pl.wl else 17.0; torch.spot_range = 58 if G.pl.wl else 40; torch.position = Vector3(P.x + sin(yaw) * 0.35, P.y + (1.0 if G.pl.crouch else 1.45), P.z + cos(yaw) * 0.35); torch.basis = Basis.looking_at(Vector3(sin(yaw) * cos(pitch), -sin(pitch), cos(yaw) * cos(pitch)))
	# ambiente sonoro
	Snd.level("loop_wind", 0.10 + R * 0.12 + (0.14 if P.y > 10 else 0.0), dt); Snd.level("loop_rain", S.rain * (0.12 if under else 0.30), dt); Snd.level("loop_fire", 0.25 if G.pl.near_fire else 0.0, dt); Snd.level("loop_sea", W.smooth(110, 190, P.x) * 0.3, dt)
	var tense := clampf((P.panic - 25) / 40, 0, 1); if rm: tense = maxf(tense, 0.7)
	Snd.level("music_calm", (1 - tense) * (0.5 if not G.running else 0.22), dt, 0.6); Snd.level("music_tense", tense * 0.55 if G.running else 0.0, dt, 0.8)
	_amb_t -= dt
	if _amb_t < 0:
		_amb_t = randf_range(2, 7); var ax := P.x + randf_range(-25, 25); var az := P.z + randf_range(-25, 25); var ay := W.ground(ax, az) + 6
		if n > 0.5: Snd.play("owl" if randf() < 0.2 else "cricket", 1.6, ax, az, "", ay); if randf() < 0.6: _amb_t = 0.8
		elif S.rain < 0.2: Snd.play("bird", 1.6, ax, az, "", ay)
		if S.rain > 0.6 and randf() < 0.12: Snd.play("thunder", 0.6); sun.light_energy += 2.5

# ---------- camera ----------
func cutaway() -> void:
	var id := G.pl.in_sh; var P := G.P; var SO := GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; var ON := GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for k in W.SH:
		var on := k == id
		for p: Dictionary in W.SH[k].parts:
			if not p.on: continue
			if p.shell: p.n.cast_shadow = SO if on else ON
			if p.fy != null: p.n.visible = not on or p.fy < P.y + 1.9
	var c := cam.global_position
	for h in W.HOUSES:
		var on := G.pl.in_h == h
		if not on and not h.cut: continue
		h.cut = on; h.roof.cast_shadow = SO if on else ON
		for i in 4: var o := h.outs[i]; h.walls[i].cast_shadow = SO if on and (c.x - h.x) * o.x + (c.z - h.z) * o.y > (h.w if o.x != 0 else h.d) / 2 - 0.4 else ON
func upd_cam(dt: float) -> void:
	var P := G.P; var p := G.pl; var w: G.Item = G.act_w(); var gun := G.is_gun(w); var z: float = G.wst(w).zoom if gun and p.aim else 1.15 if p.aim else 1.0; var scope := z > 2 and p.ads > 0.75 and gun; p.fp = scope
	var k := p.ads; var inside := p.inside(); var want := lerpf(minf(dist, 7.0 if p.in_sh != "" else 5.5) if inside else dist, 2.0 if gun else 3.4, k)
	if G.b_on: want = maxf(want, 6.5)
	if p.dead: want = 8
	var d3 := Vector3(sin(yaw) * cos(pitch), -sin(pitch), cos(yaw) * cos(pitch)); var sh := lerpf(0.0 if want > 8 else 0.42, 0.72, k); if cy == INF or absf(cy - P.y) > 3: cy = P.y
	cy = lerpf(cy, P.y, minf(1, dt * 14)); var t0 := Vector3(P.x - cos(yaw) * sh, cy + (1.05 if p.crouch else 1.52) + k * 0.08, P.z + sin(yaw) * sh); var d := want; var t := 0.3
	while t < want:
		var q := t0 - d3 * t
		if q.y < W.ground(q.x, q.z) + 0.25: d = t - 0.1; break
		var c := W.solid(q.x, q.y, q.z, true)
		if c and not (c.shell and p.in_sh != "") and not (p.in_h and (c.house >= 0 and W.HOUSES[c.house] == p.in_h or c.roof >= 0 and W.HOUSES[c.roof] == p.in_h)) and c.tree < 0: d = maxf(0.35, t - 0.25); break
		t += 0.16
	c_d = d if d < c_d else lerpf(c_d, d, minf(1, dt * 7))
	var pos := Vector3(P.x + d3.x * 0.3, cy + (1.05 if p.crouch else 1.6), P.z + d3.z * 0.3) if scope else t0 - d3 * c_d
	var sw := k * (P.panic * 0.00005 + (0.0014 if P.stam < 30 else 0.0004)) * (3 if P.body.braccioD.frac else 1) * 4; var q := p.shake * 0.012; var lk := d3 + Vector3(sin(tt * 1.3) * sw + randf_range(-q, q), cos(tt * 1.7) * sw + randf_range(-q, q), randf_range(-q, q))
	cam.look_at_from_position(pos, pos + lk); fov = lerpf(fov, base_fov / lerpf(1, z, k) * (1.06 if p.run else 1.0), minf(1, dt * 12)); cam.fov = fov
	post.set_shader_parameter("scope", 1.0 if scope else 0.0); post.set_shader_parameter("hurt", maxf(p.hurt_t * 0.8, clampf(1 - P.body.torace.hp / 40, 0, 0.8) * (0.7 + 0.3 * sin(tt * 4)))); post.set_shader_parameter("panic", P.panic / 100); post.set_shader_parameter("sick", clampf((P.sick - 35) / 80 + ((P.inf - 50) / 90 if P.inf > 50 else 0.0), 0, 1)); post.set_shader_parameter("sat", lerpf(1.0, 0.5, clampf(P.inf / 100 + (0.6 if p.dead else 0.0), 0, 1)))
func menu_cam(dt: float) -> void:
	menu_a += dt * 0.035; var s := W.SH["sequoia"]; var a := 1.15 + sin(menu_a) * 0.45; cam.fov = 60; cam.look_at_from_position(Vector3(s.x + cos(a) * 25, s.y + 4 + sin(menu_a * 1.7) * 1.1, s.z + sin(a) * 25), Vector3(s.x + 7 * sin(a), s.y + 7, s.z - 7 * cos(a)))
	post.set_shader_parameter("scope", 0.0); post.set_shader_parameter("hurt", 0.0); post.set_shader_parameter("panic", 0.0); post.set_shader_parameter("sick", 0.0); post.set_shader_parameter("sat", 1.0)
	for e in G.EN: e.ph += dt * 1.6
