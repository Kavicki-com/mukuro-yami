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
	for p in ["garca", "veu", "pulo_duplo", "ar", "parede"]: root.get_node("Progresso").poderes[p] = true
	if parte == "a":
		var s = await sala("fu8")
		for n in ["CenaAntes", "CenaDepois"]:
			if s.has_node(n): s.get_node(n).free()
		var mk = get_first_node_in_group("mukuro")
		mk.global_position = Vector2(60 * 64, 23 * 64 + 8)
		await espera(30)
		var k = s.get_node("Luta/Yomikage")
		k.add_to_group("inimigos")
		if k.has_method("soltar_cena"): k.soltar_cena()
		k.espera_cena = false
		k.mk = mk
		var v1 = s.get_node("VeuTrono1")
		var v2 = s.get_node("VeuTrono2")
		diz(not v1._spr.visible and not v2._spr.visible, "FU8: comeca sem veu")
		k.vida = k.VIDA_MAX * 0.55
		for i in 150:
			await physics_frame
			mk.inv = 9999.0
		diz(v1._spr.visible and v1._rasgou < 0.0 and not v2._spr.visible, "FU8: com 55% da vida sobe o primeiro veu")
		k.vida = k.VIDA_MAX * 0.3
		var lo := 99.0
		var hi := 0.0
		for i in 1500:
			await physics_frame
			mk.inv = 9999.0
			lo = minf(lo, k.global_position.x / 64.0)
			hi = maxf(hi, k.global_position.x / 64.0)
			if i % 300 == 0: print("K ", snapped(k.global_position.x / 64.0, 0.1), " ", k.estado, " mk ", snapped(mk.global_position.x / 64.0, 0.1))
		diz(v2._spr.visible, "FU8: com 30% sobe o segundo")
		print("K yomikage andou de %.1f a %.1f" % [lo, hi])
		k.vida = 0.0
		await espera(90)
		diz(not is_instance_valid(v1) and not is_instance_valid(v2), "FU8: caiu, os veus somem")
	else:
		var s = await sala("fu7")
		calma(s)
		var mk = get_first_node_in_group("mukuro")
		mk.global_position = Vector2(3 * 64, 53 * 64 + 8)
		for n in s.get_children():
			if str(n.name).begins_with("Orbe"): n.free()
		await espera(20)
		var menor := 100.0
		Input.action_press("direita")
		var ok := false
		for i in 200:
			await physics_frame
			menor = minf(menor, mk.folego)
			if mk.is_on_wall() and mk.is_on_floor(): Input.action_press("pular")
			elif i % 40 == 39: Input.action_release("pular")
			if mk.global_position.x > 17.3 * 64:
				ok = mk.global_position.y < 54 * 64
				break
		Input.action_release("direita")
		diz(ok, "FU7: cruza o tanque, sobra %d de folego" % menor)
		s = await sala("fu10")
		calma(s)
		mk = get_first_node_in_group("mukuro")
		mk.global_position = Vector2(41 * 64, 10 * 64 + 8)
		await espera(20)
		menor = 100.0
		ok = false
		Input.action_press("esquerda")
		for i in 400:
			await physics_frame
			menor = minf(menor, mk.folego)
			if mk.is_on_wall() and mk.is_on_floor(): Input.action_press("pular")
			elif i % 40 == 39: Input.action_release("pular")
			if mk.global_position.x < 12.4 * 64:
				ok = true
				break
		Input.action_release("esquerda")
		diz(ok, "FU10: cruza o lago, sobra %d de folego" % menor)
	print("FIM")
	quit()
