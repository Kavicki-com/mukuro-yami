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
func _rodar() -> void:
	var parte := OS.get_cmdline_user_args()[0]
	var s
	var mk
	if parte == "a":
		s = await sala("ko9")
		var bau = s.get_node("BauCabaca")
		diz(not bau.visible, "KO9: bau escondido")
		s.get_node("Lanterna1").levar_golpe(10.0, 1, false, Vector2.ZERO)
		await espera(90)
		diz(not bau.visible, "KO9: lanterna errada nao abre")
		s.get_node("Lanterna4").levar_golpe(10.0, 1, false, Vector2.ZERO)
		await espera(90)
		diz(bau.visible, "KO9: lanterna certa mostra o bau")
		s = await sala("ko12")
		diz(s.has_node("Tampa1") and s.has_node("Tampa4"), "KO12: chao fechado antes da Kagero")
		root.get_node("Mapa").feito["chefe_kagero"] = true
		await espera(80)
		diz(not s.has_node("Tampa1") and not s.has_node("Tampa4"), "KO12: chao abre depois dela")
		s = await sala("ko6")
		diz(s.get_node("Luta").get_child_count() == 6 and s.get_node("Luta").gatilho > 1000.0, "KO6: emboscada com seis")
		mk = get_first_node_in_group("mukuro")
		mk.global_position.x = 1700
		await espera(160)
		var vis = s.get_node("Luta").get_children().filter(func(e): return e.visible).size()
		diz(vis >= 3, "KO6: a primeira leva desce (%d)" % vis)
	else:
		s = await sala("ko8")
		for c in ["CenaAntes", "CenaDepois"]: s.get_node(c).free()
		mk = get_first_node_in_group("mukuro")
		var vida0: float = mk.vida
		mk.global_position = Vector2(24.5 * 64, 20 * 64)
		mk.velocity = Vector2.ZERO
		for i in 150:
			await physics_frame
		diz(mk.global_position.x > 26 * 64 and mk.global_position.y < 20 * 64, "KO8: caiu no vao e voltou (%s)" % mk.global_position)
		diz(mk.vida < vida0, "KO8: a queda custou vida (%d -> %d)" % [vida0, mk.vida])
		var k = s.get_node("Luta/Kagero")
		var luta = s.get_node("Luta")
		k.visible = true
		k.process_mode = Node.PROCESS_MODE_INHERIT
		k.add_to_group("inimigos")
		k.soltar_cena()
		k.espera_cena = false
		k.mk = mk
		k.estado = "persegue"
		var telhados := {}
		var caiu := false
		for i in 1500:
			await physics_frame
			mk.inv = 9999.0
			if i % 400 == 0:
				mk.global_position = Vector2([10, 60, 36, 62][i / 400] * 64, 17 * 64)
				mk.velocity = Vector2.ZERO
			k.cd = 5.0        # sem especiais: so o salto
			var x: float = k.global_position.x / 64.0
			telhados[0 if x < 23 else (1 if x < 46 else 2)] = true
			if k.global_position.y > 1700.0: caiu = true
		diz(telhados.size() == 3, "KO8: Kagero passa pelos telhados saltando (%s)" % [telhados.keys()])
		diz(not caiu and is_instance_valid(k), "KO8: ela nao cai no vao")
	print("FIM ", parte)
	quit()
