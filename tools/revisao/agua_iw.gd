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
	for q in [["iw11", 19, 23, 38, "direita"], ["iw9", 37, 10, 6, "esquerda"]]:
		var s = await sala(q[0])
		calma(s)
		root.get_node("Progresso").poderes["garca"] = true
		var mk = get_first_node_in_group("mukuro")
		mk.global_position = Vector2(q[1] * 64, q[2] * 64 + 8)
		mk.velocity = Vector2.ZERO
		await espera(20)
		var menor := 100.0
		Input.action_press(q[4])
		var chegou := false
		for i in 400:
			await physics_frame
			if mk.is_on_wall() and mk.is_on_floor(): Input.action_press("pular")
			elif i % 40 == 39: Input.action_release("pular")
			if not is_instance_valid(mk) or current_scene != s: break
			menor = minf(menor, mk.folego)
			if i % 25 == 0: print("A ", snapped(mk.global_position.x / 64.0, 0.1), ",", snapped(mk.global_position.y / 64.0, 0.1), " f=", snapped(mk.folego, 1))
			if (q[4] == "direita" and mk.global_position.x > q[3] * 64 + 40) or (q[4] == "esquerda" and mk.global_position.x < q[3] * 64 - 40):
				chegou = true
				break
		Input.action_release(q[4])
		diz(chegou, "%s: atravessa correndo, sobra %d de folego" % [q[0], menor])
	print("FIM")
	quit()
