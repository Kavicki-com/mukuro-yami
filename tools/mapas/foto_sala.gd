extends SceneTree
# Fotografa salas inteiras: godot --path godot --script ../tools/mapas/foto_sala.gd -- pasta ky3 ky4 ...
func _initialize() -> void:
	_rodar()
func _rodar() -> void:
	var a := Array(OS.get_cmdline_user_args())
	var pasta: String = a.pop_front()
	for id in a:
		for k in 9: root.get_node("Mapa").feito["%s/Fala%d" % [id, k]] = true
		change_scene_to_file("res://salas/%s.tscn" % id)
		await process_frame
		await process_frame
		var s = current_scene
		var p := s.get_node("Pecas") as TileMapLayer
		var u := p.get_used_rect()
		var r := Rect2(Vector2(u.position) * 64.0, Vector2(u.size) * 64.0)
		for i in 12: await physics_frame
		for n in s.get_children():
			if n is CanvasLayer or n.name in ["Mukuro", "Hotaru"] or (n.get_script() != null and n.get_script().resource_path.get_file() in ["escuro.gd", "nevoa.gd", "vento.gd", "chuva.gd"]): n.visible = false
		root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
		for i in 12: await process_frame
		var tela := root.get_visible_rect().size
		var k := minf(tela.x / r.size.x, tela.y / r.size.y)
		var c := Camera2D.new()
		s.add_child(c)
		c.global_position = r.get_center()
		c.zoom = Vector2.ONE * k
		c.make_current()
		paused = true
		for i in 4: await process_frame
		c.reset_smoothing()
		await process_frame
		var img := root.get_texture().get_image()
		var t2 := Vector2i(r.size * k)
		var ct := root.get_canvas_transform()
		var esc := Vector2(img.get_size()) / tela
		img = img.get_region(Rect2i(Vector2i(ct * r.position * esc), Vector2i(Vector2(t2) * esc)))
		img.save_png("%s/%s.png" % [pasta, id])
		paused = false
	quit()
