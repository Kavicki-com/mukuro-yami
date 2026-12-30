extends Node2D
## Raiz de cada sala do mapa.

const DISCRETO := preload("res://efeitos/cenario_discreto.gdshader")
const MEIO := preload("res://efeitos/cenario_meio.gdshader")
# linha em que a arte de cada camada do meio acaba (de 864)
const CORTE := {"bb_meio": 729.0, "ky_meio": 647.0, "meio_cemiterio": 743.0, "meio_ponte": 751.0, "meio_vila": 663.0, "meio_santuario": 751.0, "vi_meio": 718.0}

@export var nome := ""
## quantos dos inimigos soltos aparecem (mínimo, máximo); sorteado de novo a cada descanso. Zero = todos
@export var sorteio := Vector2i.ZERO


var _firme := Vector2.INF     # último chão em que o Mukuro pisou dentro da sala
var _area := Rect2()


func _ready() -> void:
	var p := $Pecas as TileMapLayer
	var t := Vector2(p.tile_set.tile_size)
	_area = Rect2(Vector2(p.get_used_rect().position) * t, Vector2(p.get_used_rect().size) * t)
	_amenizar()
	_completar_fundo()
	_um_quadro()
	_completar_bordas()
	var miolo := preload("res://objetos/miolo.gd").new()
	add_child(miolo)
	move_child(miolo, p.get_index() + 1)
	miolo.montar(p, _gruta_tapada(p))
	_sortear()
	if Mapa.descanso.is_empty():
		# antes da primeira lanterna, morrer volta para onde o jogo começou
		Mapa.descanso = {"sala": Mapa.sala(), "pos": ($Mukuro as Node2D).global_position}
	# a prata que ficou aqui quando ele morreu
	if not Mapa.alma.is_empty() and Mapa.alma.sala == Mapa.sala():
		var alma := Node2D.new()
		alma.set_script(preload("res://objetos/alma.gd"))
		alma.position = Vector2(Mapa.alma.x, Mapa.alma.y)
		add_child(alma)
	var k := "visitou/" + str(name)
	if not Mapa.feito.has(k):
		Mapa.feito[k] = true
		get_tree().call_group.call_deferred("hud", "titulo", nome)


## gruta secreta de terra (objetos/esconderijo.gd): enquanto a parede não quebra, a terra passa por cima do buraco
func _gruta_tapada(p: TileMapLayer) -> Dictionary:
	var e := get_node_or_null("Esconderijo")
	var gruta := {}
	if e == null or not e.has_node("Teto") or get_node(NodePath(str(e.parede).trim_prefix("../"))).vida <= 0:
		return gruta
	for s in e.get_children():
		var r: Rect2 = Rect2(e.position + s.position, s.region_rect.size)
		for y in range(roundi(r.position.y / 64.0), roundi(r.end.y / 64.0)):
			for x in range(roundi(r.position.x / 64.0), roundi(r.end.x / 64.0)):
				var c := Vector2i(x, y)
				if p.get_cell_source_id(c) != 0:
					gruta[c] = Vector2i(1 + x % 8, 3)
		s.visible = false
	# as pedras que contornam o buraco também viram terra lisa; só a face de fora continua de pedra
	var terra := func(c: Vector2i) -> bool:      # as linhas 0 e 6 da folha são só o capim
		return gruta.has(c) or (p.get_cell_source_id(c) == 0 and not p.get_cell_atlas_coords(c).y in [0, 6])
	var lisa := {}
	var u := p.get_used_rect()
	for y in range(u.position.y, u.end.y):
		for x in range(u.position.x, u.end.x):
			var c := Vector2i(x, y)
			var perto := false
			for dy in range(-2, 2):
				for dx in range(-1, 2):
					perto = perto or gruta.has(c + Vector2i(dx, dy))
			if perto and (gruta.has(c) or p.get_cell_source_id(c) == 0) and (terra.call(c + Vector2i.UP) or lisa.has(c + Vector2i.UP)):
				lisa[c] = Vector2i(1 + x % 8, 2 + y % 3) if terra.call(c + Vector2i.LEFT) or lisa.has(c + Vector2i.LEFT) else Vector2i(17, 2)
	gruta.merge(lisa, true)
	var m := preload("res://objetos/miolo.gd").new()
	m.name = "Terra"
	e.add_child(m)
	m.position = -e.position
	m.montar(p, gruta, true)
	m.z_index = 0
	return gruta


## ninguém cai para sempre: saiu do mapa, volta para o último chão firme
func _physics_process(_dt: float) -> void:
	var mk = get_tree().get_first_node_in_group("mukuro")
	if mk == null or mk.morto or mk.afogando or Mapa.trocando:
		return
	var p: Vector2 = mk.global_position
	if _firme == Vector2.INF:
		_firme = p
	var no_barco := get_tree().get_nodes_in_group("barcos").any(func(b): return b.leva(mk))
	if mk.is_on_floor() and not no_barco and p.y < _area.end.y and p.x > _area.position.x + 100.0 and p.x < _area.end.x - 100.0:
		_firme = p
	var caiu := p.y > _area.end.y + 500.0
	if caiu or p.x < _area.position.x - 160.0 or p.x > _area.end.x + 160.0:
		mk.global_position = _firme
		mk.velocity = Vector2.ZERO
		mk.reset_physics_interpolation()
		mk.camera.reset_smoothing()
		if caiu:
			mk.ferir(15.0, 0)
			mk.velocity = Vector2.ZERO


## a pintura do fundo tem o tamanho da tela: em sala alta ela não é esticada, fica no tamanho natural
## e acompanha a câmera, andando só a sobra. (o zoom é o mesmo do personagens/mukuro.gd)
func _fundo_natural() -> void:
	var ve := Vector2(1536, 864) / clampf(1536.0 / _area.size.x, 0.86, 1.0)
	var anda := _area.size.y - ve.y
	if anda < 200.0:
		return
	for n in get_children():
		if not n is Parallax2D:
			continue
		if str(n.name).begins_with("Meio"):
			_meio_natural(n, ve.y)
			continue
		if not str(n.name).begins_with("Fundo"):
			continue
		for s in n.get_children():
			if not s is Sprite2D or s.texture == null or s.centered:
				continue
			var e: float = ve.y / s.texture.get_height() * 1.1
			if s.scale.y <= e * 1.03:
				continue
			var sobra: float = s.texture.get_height() * e - ve.y - 50.0
			n.scroll_scale.y = sobra / anda
			n.set_meta("natural", true)
			s.position = Vector2(s.position.x * e / s.scale.x, _area.position.y * n.scroll_scale.y - 40.0)
			s.scale = Vector2(e, e)


## casas e árvores do meio: mesmo tamanho natural, com o pé onde estava; quem sobe deixa elas para baixo,
## e o alto do desenho some aos poucos em vez de acabar num corte
func _meio_natural(n: Node, alto: float) -> void:
	for s in n.get_children():
		if not s is Sprite2D or s.texture == null or s.centered:
			continue
		var e: float = alto / s.texture.get_height() * 1.07
		if s.scale.y <= e * 1.03:
			continue
		var corte: float = CORTE.get(s.texture.resource_path.get_file().get_basename(), 864.0)
		s.position = Vector2(s.position.x * e / s.scale.x, s.position.y + corte * (s.scale.y - e))
		s.scale = Vector2(e, e)
		if s.material is ShaderMaterial:
			s.material.set_shader_parameter("some", 0.22)
		n.set_meta("natural", true)


## a câmera vê mais do que a altura das salas baixas: o fundo cresce a partir do pé até cobrir
## o que aparece, e ganha mais uma parte à direita se faltar
func _completar_fundo() -> void:
	var visao := Vector2(1536, 864) / 0.78
	_fundo_natural()
	var alto := minf(_area.position.y, _area.end.y - visao.y) - 60.0
	for n in get_children():
		if not n is Parallax2D or not (str(n.name).begins_with("Fundo") or str(n.name).begins_with("Meio")):
			continue
		var partes: Array = n.get_children().filter(func(s): return s is Sprite2D and s.texture != null and not s.centered)
		if partes.is_empty():
			continue
		var topo := INF
		var pe := -INF
		for s: Sprite2D in partes:
			topo = minf(topo, s.position.y)
			pe = maxf(pe, s.position.y + s.get_rect().size.y * s.scale.y)
		# numa casa de vários andares só a pintura mais alta sobe até o teto; as de baixo ficam no tamanho delas
		if topo > alto and pe > topo and not n.has_meta("natural") and n == _fundo_de_cima():
			var f := (pe - alto) / (pe - topo)
			for s: Sprite2D in partes:
				s.position = Vector2(s.position.x * f, pe - (pe - s.position.y) * f)
				s.scale *= f
		var ult: Sprite2D = partes[0]
		for s: Sprite2D in partes:
			if s.position.x > ult.position.x:
				ult = s
		var larg := ult.get_rect().size.x * ult.scale.x
		var precisa: float = maxf(0.0, _area.end.x - visao.x) * n.scroll_scale.x + visao.x + 60.0
		while larg > 0.0 and ult.position.x + larg < precisa:
			var novo := ult.duplicate() as Sprite2D
			novo.position.x += larg
			novo.flip_h = not ult.flip_h
			n.add_child(novo)
			ult = novo


func _fundo_de_cima() -> Node:
	var melhor: Node = null
	var y := INF
	for n in get_children():
		if n is Parallax2D and str(n.name).begins_with("Fundo"):
			for s in n.get_children():
				if s is Sprite2D and s.position.y < y:
					y = s.position.y
					melhor = n
	return melhor


## uma pintura só por fundo, sem emenda nem espelho: ela anda mais devagar, na medida do que sobra dos lados
func _um_quadro() -> void:
	var ve := 1536.0 / clampf(1536.0 / _area.size.x, 0.86, 1.0)
	var andares := get_children().filter(func(n): return n is Parallax2D and str(n.name).begins_with("Fundo")).size()
	for n in get_children():
		if not n is Parallax2D or not (str(n.name).begins_with("Fundo") or str(n.name).begins_with("Meio")):
			continue
		var partes: Array = n.get_children().filter(func(s): return s is Sprite2D and s.texture != null and not s.centered)
		if partes.is_empty():
			continue
		var s: Sprite2D = partes[0]
		for o: Sprite2D in partes.slice(1):
			n.remove_child(o)
			o.queue_free()
		var tam := s.get_rect().size
		var f := maxf(1.0, (ve + 180.0) / (tam.x * s.scale.x))
		s.position.y -= tam.y * s.scale.y * (f - 1.0) * (0.5 if n.has_meta("natural") else (0.865 if andares > 1 else 1.0))
		s.scale *= f
		s.flip_h = false
		if andares > 1:   # casa de vários andares: sai a frente escura do assoalho, que virava faixa preta entre um andar e outro
			s.region_enabled = true
			s.region_rect = Rect2(0, 0, tam.x, tam.y * 0.865)
		s.position.x = _area.position.x * n.scroll_scale.x - 40.0 - (ve - 1536.0) / 2.0   # a vista mais aberta mostra um pouco antes da borda
		var sobra := tam.x * s.scale.x - ve - 80.0
		n.scroll_scale.x = clampf(sobra / maxf(1.0, _area.size.x - ve), 0.0, n.scroll_scale.x)


## o mesmo para o teto: a última fileira de peças se repete para fora da sala, só no desenho
func _completar_bordas() -> void:
	var p := $Pecas as TileMapLayer
	var u := p.get_used_rect()
	var t := Vector2(p.tile_set.tile_size)
	var b := TileMapLayer.new()
	b.name = "Bordas"
	b.tile_set = p.tile_set
	b.collision_enabled = false
	b.z_index = p.z_index
	b.modulate = p.modulate
	b.material = p.material
	var copia := func(de: Vector2i, para: Vector2i) -> void:
		b.set_cell(para, p.get_cell_source_id(de), p.get_cell_atlas_coords(de), p.get_cell_alternative_tile(de))
	if u.size.y * t.y < 864.0 / 0.8:
		for x in range(u.position.x, u.end.x):
			var c := Vector2i(x, u.position.y)
			if p.get_cell_source_id(c) >= 0 and p.get_cell_source_id(c + Vector2i.DOWN) >= 0:
				for k in range(1, 5):
					copia.call(c, c - Vector2i(0, k))
	add_child(b)


## os que ficam de fora contam como vencidos até o próximo descanso
func _sortear() -> void:
	if sorteio == Vector2i.ZERO or Mapa.sorteadas.has(name):
		return
	Mapa.sorteadas[name] = true
	var soltos := get_children().filter(func(e): return "casa_id" in e and e.casa_id != "")
	soltos.shuffle()
	for e in soltos.slice(randi_range(sorteio.x, sorteio.y)):
		Mapa.vencidos[e.casa_id] = true
		e._dormir()


## o cenário é complemento: fundo apagado, enfeites um pouco mais escuros que o chão
func _amenizar() -> void:
	var m := ShaderMaterial.new()
	m.shader = DISCRETO
	for n in get_children():
		var nm := str(n.name)
		if nm.begins_with("Meio"):
			_vestir_meio(n)
		elif nm.begins_with("Fundo") or nm == "Tras":
			_vestir(n, m)
		elif nm == "Enfeites":
			(n as CanvasItem).modulate *= Color(0.86, 0.88, 0.92)


func _vestir_meio(n: Node) -> void:
	for s in n.get_children():
		if not s is Sprite2D or s.texture == null or s.material != null:
			continue
		var corte: float = CORTE.get(s.texture.resource_path.get_file().get_basename(), 864.0)
		var m := ShaderMaterial.new()
		m.shader = MEIO
		m.set_shader_parameter("corte", corte / 864.0)
		s.material = m


func _vestir(n: Node, m: ShaderMaterial) -> void:
	if (n is Sprite2D or n is TileMapLayer or n is TextureRect) and n.material == null:
		n.material = m
	for c in n.get_children():
		_vestir(c, m)
