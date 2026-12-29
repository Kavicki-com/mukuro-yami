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
func poder(p: String) -> void:
	for n in ["Progresso", "Mapa"]:
		var o = root.get_node(n)
		if "poderes" in o:
			if o.poderes is Dictionary: o.poderes[p] = true
			elif not p in o.poderes: o.poderes.append(p)
func poe(mk: Node2D, x: float, l: float) -> void:
	mk.global_position = Vector2(x * 64, l * 64 + 8)
	mk.velocity = Vector2.ZERO
func _rodar() -> void:
	var parte := OS.get_cmdline_user_args()[0]
	var s
	var mk
	if parte == "a":
		s = await sala("iw1")
		calma(s)
		mk = get_first_node_in_group("mukuro")
		var j = s.get_node("Jangada1")
		var ok := false
		var x0 := 0.0
		for i in 900:
			await physics_frame
			if not ok and j.position.x < 14 * 64 and j._t > 0.9 and j._t < 1.6:
				mk.global_position = j.global_position + Vector2(160, -6)
				mk.velocity = Vector2.ZERO
				x0 = mk.global_position.x
				ok = true
				await espera(120)
				diz(mk.global_position.x - x0 > 150.0 and absf(mk.global_position.y - j.global_position.y) < 16.0, "IW1: jangada carrega o Mukuro (%d px)" % (mk.global_position.x - x0))
				break
		diz(ok, "IW1: jangada surge no comeco do rio")
		s = await sala("iw6")
		mk = get_first_node_in_group("mukuro")
		var antes := get_nodes_in_group("inimigos").size()
		poe(mk, 26, 12)
		await espera(40)
		diz(get_nodes_in_group("inimigos").size() == antes, "IW6: por cima o alarme nao toca")
		poe(mk, 29, 23)
		await espera(60)
		diz(get_nodes_in_group("inimigos").size() >= antes + 3, "IW6: por baixo vem mais uma leva (%d -> %d)" % [antes, get_nodes_in_group("inimigos").size()])
	elif parte == "b":
		s = await sala("iw7")
		for c in ["CenaAntes", "CenaDepois"]: s.get_node(c).free()
		mk = get_first_node_in_group("mukuro")
		var k = s.get_node("Luta/Ryuga")
		k.visible = true
		k.process_mode = Node.PROCESS_MODE_INHERIT
		k.add_to_group("inimigos")
		k.soltar_cena()
		k.espera_cena = false
		k.mk = mk
		k.estado = "persegue"
		var lo := 9999.0
		var hi := 0.0
		var fundo := 0.0
		for i in 1500:
			await physics_frame
			mk.inv = 9999.0
			if i % 750 == 0: poe(mk, [66, 6][i / 750], 23)
			if i % 125 == 124: print("K ", snapped(k.global_position.x / 64.0, 0.1), " mk ", snapped(mk.global_position.x / 64.0, 0.1), " ", k.estado)
			k.cd = 5.0
			var x: float = k.global_position.x / 64.0
			lo = minf(lo, x)
			hi = maxf(hi, x)
			fundo = maxf(fundo, k.global_position.y / 64.0)
		diz(lo < 14.0 and hi > 56.0, "IW7: Ryuga atravessa o arco (%.0f a %.0f)" % [lo, hi])
		diz(fundo < 24.0, "IW7: ele nao cai no rio (linha %.1f)" % fundo)
	else:
		s = await sala("iw8")
		calma(s)
		var m = s.get_node("Mare")
		var a := 99999.0
		var b := 0.0
		for i in 1000:
			await physics_frame
			a = minf(a, m.position.y / 64.0)
			b = maxf(b, m.position.y / 64.0)
		diz(a < 19.5 and b > 24.0, "IW8: a agua vai da linha %.1f a %.1f" % [b, a])
		s = await sala("iw10")
		calma(s)
		mk = get_first_node_in_group("mukuro")
		poe(mk, 20, 17)
		var x1: float = mk.global_position.x
		await espera(240)
		diz(mk.global_position.x < x1 - 60.0, "IW10: a rajada empurra (%d px)" % (mk.global_position.x - x1))
		s = await sala("iw5")
		calma(s)
		var n := 0
		for i in 4:
			if s.has_node("Veu%d" % (i + 1)): n += 1
		diz(n == 4, "IW5: quatro veus")
	print("FIM ", parte)
	quit()
