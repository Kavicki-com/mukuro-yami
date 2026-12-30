extends SceneTree
# As 4 passagens entre regiões, andando de verdade. Troca de sala GRAVA o jogo: rodar com APPDATA em outra pasta.
# godot --headless --path godot --script C:/.../testa_passagens.gd -- a|b|c
func diz(c: bool, t: String) -> void: print(("OK   " if c else "MAL  ") + t)
func _initialize() -> void:
	if not "mukuro_teste" in OS.get_user_data_dir():
		print("ABORTADO: usaria o jogo salvo de verdade")
		quit()
		return
	_rodar()
var minimo := 999.0
var afogou := false
func solta() -> void:
	for a in ["esquerda", "direita", "pular", "baixo"]: Input.action_release(a)
func mapa() -> Node: return root.get_node("Mapa")
func eu() -> CharacterBody2D: return get_first_node_in_group("mukuro")
func abre(id: String, x: float, l: float, pod: Array) -> void:
	solta()
	while mapa().trocando: await physics_frame
	mapa().feito.clear()
	for k in 9: mapa().feito["%s/Fala%d" % [id, k]] = true
	mapa().feito["cena/bb7_raposa"] = true
	var p := {}
	for k in pod: p[k] = true
	root.get_node("Progresso").poderes = p
	change_scene_to_file("res://salas/%s.tscn" % id)
	await process_frame
	while eu() == null or mapa().sala() != id: await process_frame
	for i in 6: await physics_frame
	limpa()
	eu().global_position = Vector2(x * 64, l * 64 + 8)
	eu().velocity = Vector2.ZERO
	for i in 30: await physics_frame
func limpa() -> void:
	for e in get_nodes_in_group("inimigos"): e.queue_free()
	eu().inv = 9999.0
# segura a direção até trocar de sala
func anda(d: String, quadros: int, pula := 0) -> bool:
	var de: String = mapa().sala()
	minimo = 999.0
	afogou = false
	Input.action_press(d)
	for i in quadros:
		if pula > 0 and i % pula == 0: Input.action_press("pular")
		elif pula > 0 and i % pula == 18: Input.action_release("pular")
		elif pula == 0 and eu().is_on_wall() and eu().is_on_floor(): Input.action_press("pular")
		elif pula == 0 and i % 20 == 0: Input.action_release("pular")
		await physics_frame
		if paused:
			print("PAUSA em ", mapa().sala(), " bloco ", snappedf(eu().global_position.x / 64, 0.1), " quadro ", i)
			paused = false
		minimo = minf(minimo, eu().folego)
		if eu().afogando: afogou = true
		if mapa().trocando or mapa().sala() != de:
			solta()
			while mapa().trocando: await physics_frame
			for k in 40: await physics_frame
			limpa()
			return true
	solta()
	return false
func passa(id: String, x: float, l: float, d: String, dest: String, pod: Array, q := 500) -> void:
	await abre(id, x, l, pod)
	var foi := await anda(d, q)
	var s: String = mapa().sala()
	diz(foi and s == dest and eu().is_on_floor() and not afogou, "%s -> %s (chegou em %s, bloco %.1f,%.1f, no chao %s, folego minimo %d, afogou %s)" % [id, dest, s, eu().global_position.x / 64, eu().global_position.y / 64, eu().is_on_floor(), minimo, afogou])
func barra(id: String, x: float, l: float, d: String, pod: Array, nome: String, pula := 0) -> void:
	await abre(id, x, l, pod)
	var foi := await anda(d, 360, pula)
	diz(not foi, "%s: %s (parou no bloco %.1f)" % [id, nome, eu().global_position.x / 64])
func _rodar() -> void:
	var sem := ["pulo_duplo", "ar", "parede", "veu"]
	var com := sem + ["garca"]
	match OS.get_cmdline_user_args()[0]:
		"a":
			await passa("ky7", 40, 8, "direita", "bb7", ["pulo_duplo"])
			await passa("bb7", 10, 10, "esquerda", "ky7", ["pulo_duplo"])
			await passa("on9", 64, 23, "direita", "iw9", com)
			await passa("iw9", 5, 10, "esquerda", "on9", com)
			await passa("on9", 12, 23, "direita", "iw9", com, 900)
			await passa("iw9", 40, 10, "esquerda", "on9", com, 900)
		"b":
			await passa("vi4", 4, 63, "direita", "po8", com, 900)
			await passa("po8", 36, 23, "esquerda", "vi4", com, 900)
			await barra("po8", 5.3, 23, "esquerda", sem, "sem garca o portao segura")
			await barra("po8", 9, 10, "esquerda", sem, "sem garca, do andaime alto", 45)
			await abre("vi4", 22, 63, sem)
			var foi := await anda("direita", 200)
			diz(foi and mapa().sala() == "po8", "VI4 sem garca chega na antessala da PO8")
			foi = await anda("direita", 200, 45)
			diz(not foi and eu().global_position.x < 4 * 64, "PO8: a antessala nao deixa entrar (bloco %.1f)" % (eu().global_position.x / 64))
			foi = await anda("esquerda", 200)
			diz(foi and mapa().sala() == "vi4", "PO8: da para voltar para a VI4")
			for i in 900: await physics_frame
			diz(mapa().sala() == "vi4" and eu().is_on_floor() and eu().global_position.x > 21 * 64, "VI4: 15 s parado na margem, a roda nao atrapalha (bloco %.1f,%.1f)" % [eu().global_position.x / 64, eu().global_position.y / 64])
		"c":
			await passa("os8", 18, 23, "esquerda", "mi8", com, 700)
			await passa("mi8", 7, 10, "esquerda", "os8", com)
			await passa("mi8", 40, 10, "esquerda", "os8", com, 1200)
			await barra("os8", 4.6, 23, "esquerda", sem, "sem garca o portao segura")
			await barra("os8", 13, 14, "esquerda", sem, "sem garca, do conves de cima", 45)
			await abre("mi8", 1.8, 10, com)
			var foi := await anda("direita", 1200)
			diz(foi and mapa().sala() == "mi2", "MI8: atravessa vindo de Osaka (%s, bloco %.1f)" % [mapa().sala(), eu().global_position.x / 64])
	solta()
	quit()
