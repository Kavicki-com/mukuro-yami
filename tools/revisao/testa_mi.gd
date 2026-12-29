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
	var parte: String = OS.get_cmdline_user_args()[0]
	root.get_node("Progresso").poderes["garca"] = true
	if parte == "a":
		# MI4: de baixo, a maré leva até a boca do corredor
		var s = await sala("mi4")
		calma(s)
		var mk = get_first_node_in_group("mukuro")
		mk.global_position = Vector2(8 * 64, 50 * 64 + 8)
		mk.velocity = Vector2.ZERO
		var topo := 99.0
		for i in 1300:
			await physics_frame
			topo = minf(topo, mk.global_position.y / 64.0)
			if i % 130 == 0: print("A ", i, " y=", snapped(mk.global_position.y / 64.0, 0.1), " f=", snapped(mk.folego, 1), " agua=", snapped(s.get_node("Mare").global_position.y / 64.0, 0.1), " vida=", mk.vida)
		diz(topo < 25.5, "MI4: a mare leva o Mukuro do fundo ate a linha %.1f" % topo)
		# MI8: corrida contra a maré
		s = await sala("mi8")
		calma(s)
		mk = get_first_node_in_group("mukuro")
		mk.global_position = Vector2(39 * 64, 10 * 64 + 8)
		await espera(20)
		var menor := 100.0
		var chegou := false
		Input.action_press("esquerda")
		for i in 420:
			await physics_frame
			menor = minf(menor, mk.folego)
			if mk.is_on_wall() and mk.is_on_floor(): Input.action_press("pular")
			elif i % 40 == 39: Input.action_release("pular")
			if mk.global_position.x < 7.4 * 64:
				chegou = true
				break
		Input.action_release("esquerda")
		diz(chegou, "MI8: chega ao bau contra a mare, sobra %d de folego" % menor)
	elif parte == "b":
		var s = await sala("mi6")
		var mk = get_first_node_in_group("mukuro")
		mk.inv = 9999.0
		mk.global_position = Vector2(34 * 64, 22 * 64)
		var c = s.get_node("Conves")
		var caiu := 0
		var pior := 0.0
		var lo := 99.0
		var hi := 0.0
		for i in 1500:
			await physics_frame
			mk.inv = 9999.0
			lo = minf(lo, mk.global_position.x / 64.0)
			hi = maxf(hi, mk.global_position.x / 64.0)
			for e in get_nodes_in_group("inimigos"):
				if e.vida > 0 and e.is_inside_tree() and e.visible:
					var d: float = e.global_position.y - c.piso(e.global_position.x)
					if d > 60.0: caiu += 1
					if e.estado != "ar" and absf(d) < 60.0: pior = maxf(pior, absf(d))
			if i == 700:
				for e in get_nodes_in_group("inimigos"): print("E ", e.tipo, " x=", snapped(e.global_position.x / 64.0, 0.1), " ", e.estado)
		diz(caiu == 0, "MI6: nenhum inimigo afunda no conves (folga maior %d px)" % pior)
		print("K mukuro parado escorregou de ", snapped(lo, 0.1), " a ", snapped(hi, 0.1))
	else:
		var s = await sala("mi10")
		calma(s)
		var a = s.get_node("Mare1")
		var l = s.get_node("Lampiao1")
		var apagou := -1
		var subiu := -1
		for i in 700:
			await physics_frame
			if apagou < 0 and l._luz.modulate.a < 0.05: apagou = i
			if subiu < 0 and a._nivel > 0.02: subiu = i
		diz(apagou > 0 and subiu > apagou + 50, "MI10: apaga %.1f s antes de a agua vir" % ((subiu - apagou) / 60.0))
		# MI2: a maré não chega no palco
		s = await sala("mi2")
		var alto := 99.0
		for i in 700:
			await physics_frame
			alto = minf(alto, s.get_node("Mare").global_position.y / 64.0)
		diz(alto > 35.0, "MI2: a mare para na linha %.1f, o palco fica na 28" % alto)
	print("FIM")
	quit()
