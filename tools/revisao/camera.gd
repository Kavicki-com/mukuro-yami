extends SceneTree
# foto pela camera do jogo: sala:entrada-ou-x,linha
func _initialize() -> void: _rodar()
func _rodar() -> void:
	var n := 0
	for a in OS.get_cmdline_user_args():
		if not ":" in a: continue
		var p := a.split(":")
		for k in 5: root.get_node("Mapa").feito["%s/Fala%d" % [p[0], k]] = true
		change_scene_to_file("res://salas/%s.tscn" % p[0])
		for i in 6: await process_frame
		var mk = get_first_node_in_group("mukuro")
		mk.inv = 9999.0
		var q := p[1].split(",")
		mk.global_position = Vector2(float(q[0]) * 64.0, float(q[1]) * 64.0)
		for i in 70: await process_frame
		root.get_texture().get_image().save_png("C:/Users/aluga.com/Documents/mukuro-yami/build/revisao/cam%d.png" % n)
		n += 1
	quit()
