extends SceneTree
func diz(c: bool, t: String) -> void: print(("OK   " if c else "MAL  ") + t)
func _initialize() -> void: _rodar()
func espera(n: int) -> void:
	for i in n:
		await physics_frame
		var m = get_first_node_in_group("mukuro")
		if m != null: m.inv = 9999.0
func sala(id: String) -> Node:
	for k in ["feito", "vencidos"]: root.get_node("Mapa").get(k).clear()
	for k in 5: root.get_node("Mapa").feito["%s/Fala%d" % [id, k]] = true
	change_scene_to_file("res://salas/%s.tscn" % id)
	for i in 8: await process_frame
	get_first_node_in_group("mukuro").inv = 9999.0
	return current_scene
func calma(s: Node) -> void:   # tira os inimigos do caminho
	for e in get_nodes_in_group("inimigos"):
		if s.is_ancestor_of(e): e.free()
func _rodar() -> void:
	var parte := OS.get_cmdline_user_args()[0]
	var s
	var mk
	if parte == "a":
		s = await sala("on5")
		calma(s)
		mk = get_first_node_in_group("mukuro")
		mk.global_position = Vector2(16.5 * 64, 17.6 * 64)
		mk.velocity = Vector2.ZERO
		var topo := 9999.0
		for i in 90:
			await physics_frame
			mk.inv = 9999.0
			topo = minf(topo, mk.global_position.y)
		var h := (18.0 * 64 + 10 - topo) / 64.0
		diz(h > 7.0 and h < 11.0, "ON5: toldo lanca %.1f blocos (pulo normal 5,8)" % h)
		Input.action_press("baixo")
		await espera(100)
		topo = 9999.0
		mk.global_position = Vector2(31.5 * 64, 15.6 * 64)
		mk.velocity = Vector2.ZERO
		for i in 60:
			await physics_frame
			topo = minf(topo, mk.global_position.y)
		diz(topo > 15.0 * 64, "ON5: segurando baixo o toldo nao lanca")
		Input.action_release("baixo")
		s = await sala("on10")
		calma(s)
		var v = s.get_node("Veu1")
		v.rasgar()
		await espera(60)
		mk = get_first_node_in_group("mukuro")
		var q := PhysicsRayQueryParameters2D.create(Vector2(10.5 * 64, 9 * 64), Vector2(14.5 * 64, 9 * 64), 1, [mk.get_rid()])
		diz(mk.get_world_2d().direct_space_state.intersect_ray(q).is_empty(), "ON10: veu cortado abre")
		await espera(420)
		diz(not mk.get_world_2d().direct_space_state.intersect_ray(q).is_empty(), "ON10: veu volta a fechar")
	elif parte == "b":
		s = await sala("on7")
		mk = get_first_node_in_group("mukuro")
		var f = null
		for e in get_nodes_in_group("inimigos"):
			if e.tipo == "fantasma" and f == null: f = e
			else: e.process_mode = Node.PROCESS_MODE_DISABLED
		diz(f != null and f.atravessa, "ON7: fantasma marcado para atravessar")
		f.global_position = Vector2(22 * 64, 16 * 64)
		mk.global_position = Vector2(14.8 * 64, 17 * 64)
		mk.velocity = Vector2.ZERO
		var cruzou := false
		for i in 900:
			await physics_frame
			mk.inv = 9999.0
			if f.global_position.x < 17 * 64: cruzou = true
			if cruzou: break
			mk.global_position = Vector2(15.3 * 64, 17 * 64 + 10)
			mk.velocity = Vector2.ZERO
			if i % 100 == 0: print('F ', snapped(f.global_position.x / 64.0, 0.1), ' ', f.estado)
		diz(cruzou, "ON7: fantasma cruza o muro atras do Mukuro")
		s = await sala("on3")
		var normal := true
		for e in get_nodes_in_group("inimigos"):
			if e.atravessa: normal = false
		diz(normal, "ON3: os outros inimigos nao atravessam parede")
	else:
		s = await sala("on11")
		calma(s)
		mk = get_first_node_in_group("mukuro")
		mk.global_position = Vector2(13.5 * 64, 18.7 * 64)
		mk.velocity = Vector2.ZERO
		await espera(20)
		diz(mk.is_on_floor(), "ON11: a telha segura no comeco")
		await espera(45)
		diz(mk.global_position.y > 20 * 64 or current_scene != s, "ON11: parado, a telha cede")
		s = await sala("on12")
		mk = get_first_node_in_group("mukuro")
		mk.global_position = Vector2(52 * 64, 13 * 64)
		mk.velocity = Vector2.ZERO
		var achou := 0
		for i in 600:
			await physics_frame
			mk.inv = 9999.0
			for n in s.get_children():
				if n.get_script() != null and n.get_script().resource_path.ends_with("/barril.gd"): achou = maxi(achou, 1)
		diz(achou > 0, "ON12: barris descem")
		s = await sala("on8")
		calma(s)
		mk = get_first_node_in_group("mukuro")
		diz(s.has_node("PortaoSaida") and s.get_node("PortaoSaida").global_position.x > 66 * 64, "ON8: portoes no lugar")
	print("FIM ", parte)
	quit()
