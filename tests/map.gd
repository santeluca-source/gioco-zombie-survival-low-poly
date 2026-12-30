extends Node
## Rende la mappa del pannello dall'alto, dal mondo vero.
func _ready() -> void:
	await get_tree().create_timer(1).timeout
	for e in G.EN.duplicate(): G.rm_en(e)
	for id in W.SH: pass
	get_parent().ready_ = false; UI.root.visible = false; var v := SubViewport.new(); v.size = Vector2i(2048, 2048); v.msaa_3d = Viewport.MSAA_4X; v.world_3d = get_viewport().world_3d; add_child(v); var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 480; c.far = 600; c.near = 1; v.add_child(c); c.position = Vector3(0, 300, 0); c.rotation = Vector3(-PI / 2, 0, 0); c.make_current()
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("5f8f98"); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ambient_light_energy = 0.75; c.environment = e; V.sun.light_energy = 0.9; V.sun.light_color = Color(1, 0.96, 0.88); V.sun.rotation = Vector3(-0.95, 0.7, 0); V.sun.directional_shadow_max_distance = 600
	for n in W.grass_nodes: n.visible = false
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for i in 6: await get_tree().process_frame
	await RenderingServer.frame_post_draw; var im := v.get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.resize(1600, 1600, Image.INTERPOLATE_LANCZOS); im.save_png(ProjectSettings.globalize_path("res://build/prove/map.png")); print("ok"); get_tree().quit()
