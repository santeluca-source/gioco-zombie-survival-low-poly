extends Node
## Prova OpenGL: cambia un elemento alla volta e misura la luminosità media al centro dell'immagine.
func grab(n: String) -> void:
	for i in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image(); im.save_png(OS.get_environment("OUT") + "/gl_" + n.replace(" ", "_") + ".png"); im.resize(64, 36, Image.INTERPOLATE_BILINEAR); var s := 0.0
	for y in range(10, 26): for x in range(20, 44): s += im.get_pixel(x, y).get_luminance()
	print("LUM %s %.3f" % [n, s / 384])
func _ready() -> void:
	get_parent().new_game(3, 1); UI.visible = false; await grab("tutto")
	var cr: Array = get_tree().root.find_children("*", "ColorRect", true, false).filter(func(c) -> bool: return c.material == V.post)
	print("post trovati ", cr.size())
	for c in cr: c.visible = false
	await grab("senza post")
	var vp := get_viewport(); vp.msaa_3d = Viewport.MSAA_DISABLED; await grab("senza msaa")
	for c in cr: c.visible = true
	await grab("post senza msaa")
	for m in V.find_children("*", "MeshInstance3D", true, false) + get_tree().root.find_children("*", "MeshInstance3D", true, false): if m.material_override == V.ink: m.visible = false; print("contorno spento")
	await grab("post senza contorno")
	for c in cr: c.visible = false
	await grab("niente contorno niente post"); V.env.glow_enabled = false; await grab("anche senza glow"); V.env.adjustment_enabled = false; await grab("anche senza correzione")
	get_tree().quit()
