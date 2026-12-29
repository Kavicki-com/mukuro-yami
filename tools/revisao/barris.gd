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
	var s = await sala("os1")
	for e in get_nodes_in_group("inimigos"):
		if e.tipo != "carregador": e.queue_free()
	var mk = get_first_node_in_group("mukuro")
	mk.global_position = Vector2(42 * 64, 18 * 64)
	mk.inv = 9999.0
	var posto = s.get_node("Barris")
	await espera(2)
	var q = posto._quem
	print("quem ", q)
	var n := 0
	var vistos := {}
	for i in 900:
		await physics_frame
		mk.inv = 9999.0
		for b in s.get_children():
			if b.get_script() != null and b.get_script().resource_path.ends_with("barril.gd") and not vistos.has(b):
				vistos[b] = true
				n += 1
	diz(n >= 2, "OS1: o carregador joga %d barris em 15 s, no posto x=%.1f" % [n, q.global_position.x / 64.0])
	q.levar_golpe(999.0, 1, true, q.global_position)
	await espera(200)
	var antes := n
	for i in 600:
		await physics_frame
		for b in s.get_children():
			if b.get_script() != null and b.get_script().resource_path.ends_with("barril.gd") and not vistos.has(b):
				vistos[b] = true
				n += 1
	diz(n == antes, "OS1: morto o carregador, acabam os barris")
	print("FIM")
	quit()
