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
	root.get_node("Progresso").poderes["garca"] = true
	var s = await sala("mi4")
	calma(s)
	var x0 := float(OS.get_cmdline_user_args()[0])
	var mk = get_first_node_in_group("mukuro")
	mk.global_position = Vector2(x0 * 64, 50 * 64 + 8)
	mk.velocity = Vector2.ZERO
	var a = s.get_node("Mare")
	var topo := 99.0
	var v0: float = mk.vida
	for i in 1000:
		await physics_frame
		if mk.vida < v0:
			print("A afogou em ", i, " y=", snapped(mk.global_position.y / 64.0, 0.1), " agua=", snapped(a.global_position.y / 64.0, 0.1))
			break
		topo = minf(topo, mk.global_position.y / 64.0)
		if i > 380 and i % 12 == 0 and i < 700: print("A ", i, " y-agua=", int(mk.global_position.y - a.global_position.y), " y=", snapped(mk.global_position.y / 64.0, 0.1), " f=", int(mk.folego), " chao=", mk.is_on_floor(), " cansou=", a._cansou)
	diz(mk.vida >= v0 and topo < 25.5, "x %d: a mare leva ate a linha %.1f, folego %d" % [int(x0), topo, mk.folego])
	print("FIM")
	quit()
