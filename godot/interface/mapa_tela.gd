extends CanvasLayer
## Mapa 地図: abre e fecha com M ou com o clique do analógico direito (R3). O Mapa cria esta tela.
## Duas visões: 日本 a pintura do Japão com as 11 regiões, e 現地 as salas da região na grade.
## Só aparece o que foi visitado (Mapa.feito["visitou/<sala>"]); a alma perdida fica marcada nas duas.
## O mapa comprado do cartógrafo (Mapa.feito["mapa_<região>"]) mostra as outras salas da região, menos as
## secretas, só no contorno, com a lanterna e as lojas.
## A planta vem de sistema/planta.gd (gerado por tools/planta_godot.js). Papel, pincel e selo como no inventário.

const BOTOES := preload("res://sistema/botoes.gd")
const PLANTA := preload("res://sistema/planta.gd")
const DIR := "res://assets/interface/"
const CHAMA := preload("res://assets/efeitos/alma_chama.png")

const PAPEL := Color("e9dcbc")
const PAPEL_CLARO := Color("f4ead2")
const SUMI := Color("1d1410")
const SUMI_FRACO := Color(0.11, 0.08, 0.06, 0.55)
const VERMELHAO := Color("b7282e")
const OURO := Color("ffd36b")
const CREME := Color("efe2c4")
const AZUL_ALMA := Color("bfe0ff")
const CAIXA := Color(0.07, 0.045, 0.03, 0.82)

const PAINEL := Rect2(56, 18, 1424, 800)
const MOLDURA := 0.45
const QUADRO := Rect2(262, 92, 1110, 624)     # onde fica a pintura do Japão
const GRADE := Rect2(262, 176, 1110, 470)     # onde ficam as salas da região
const MARGEM := 92.0                           # de cada lado da grade, para o nome da região vizinha
const VISOES := [{"kj": "日本", "nome": "Japão"}, {"kj": "現地", "nome": "Local"}]
const LEGENDA := [["lanterna", "Lanterna"], ["jizo", "Jizō"], ["chefe", "Chefe"], ["sensei", "Sensei"],
	["ferreiro", "Ferreiro"], ["cha", "Casa de chá"], ["cartografo", "Cartógrafo"]]
const DO_MAPA := ["lanterna", "sensei", "ferreiro", "cha", "cartografo"]   # o que o mapa comprado marca
const KANJI := {"chefe": "鬼", "sensei": "道", "ferreiro": "鍛", "cha": "茶", "cartografo": "図"}

var mapa: Node
var visao := 0                   # 0 = Japão, 1 = Local
var regiao := 0                  # região escolhida
var cursor := ""                 # sala escolhida na visão Local
var _t := 0.0
var _fechando := false
var _pausou := false            # foi esta tela que pausou o jogo
var _hud_escondida := []        # a HUD some enquanto o mapa está aberto (sobrava para fora da moldura)
var _eixo := Vector2.ZERO
var _tela: Control
var _f: Font
var _tex := {}
var _moldura: StyleBoxTexture


func _init() -> void:
	name = "MapaTela"


func _ready() -> void:
	if mapa == null:
		mapa = get_parent()
	layer = 31
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tela = Control.new()
	_tela.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tela)
	_tela.draw.connect(_desenhar)
	_f = preload("res://sistema/fonte.gd").tela()   # a letra do jogo, embutida
	_moldura = StyleBoxTexture.new()
	_moldura.texture = _figura("ui_panel")
	_moldura.texture_margin_left = 200
	_moldura.texture_margin_right = 200
	_moldura.texture_margin_top = 190
	_moldura.texture_margin_bottom = 190


func _figura(nome: String) -> Texture2D:
	if not _tex.has(nome):
		_tex[nome] = load(DIR + nome + ".webp")
	return _tex[nome]


func _mukuro() -> Node:
	return get_tree().get_first_node_in_group("mukuro")


# ---------- o que já foi visto ----------

func visitou(s: String) -> bool:
	return PLANTA.SALAS.has(s) and mapa.feito.has("visitou/" + PLANTA.SALAS[s].no)


## o cartógrafo vendeu o mapa desta região
func tem_mapa(r: int) -> bool:
	return r >= 0 and r < PLANTA.REGIOES.size() and mapa.feito.has("mapa_" + str(PLANTA.REGIOES[r].id))


## sala que aparece no mapa: a visitada e, com o mapa da região comprado, as outras que não são secretas
func conhece(s: String) -> bool:
	if visitou(s):
		return true
	return PLANTA.SALAS.has(s) and not PLANTA.SALAS[s].secreta and tem_mapa(PLANTA.SALAS[s].r)


func regiao_vista(r: int) -> bool:
	if tem_mapa(r):
		return true
	for s in PLANTA.SALAS:
		if PLANTA.SALAS[s].r == r and visitou(s):
			return true
	return false


func _regiao_de(s: String) -> int:
	return PLANTA.SALAS[s].r if PLANTA.SALAS.has(s) else -1


func _alma_sala() -> String:
	var a: Dictionary = mapa.alma
	return "" if a.is_empty() else str(a.get("sala", ""))


# ---------- abrir e fechar ----------

## só dentro de uma sala do mapa, com o jogo andando e o Mukuro vivo. por_cima = verdadeiro é para outra tela
## que já pausou o jogo (a aba do inventário): aí esta tela não pausa nem despausa.
func pode_abrir(por_cima := false) -> bool:
	if visible or _fechando or mapa.trocando or (get_tree().paused and not por_cima):
		return false
	if not PLANTA.SALAS.has(mapa.sala()):
		return false
	var mk := _mukuro()
	return mk != null and not mk.morto


func abrir(por_cima := false) -> void:
	if not pode_abrir(por_cima):
		return
	cursor = mapa.sala()
	regiao = _regiao_de(cursor)
	_t = 0.0
	visible = true
	_hud_escondida.clear()
	for h in get_tree().get_nodes_in_group("hud"):
		if h.visible:
			h.visible = false
			_hud_escondida.append(h)
	_pausou = not get_tree().paused
	get_tree().paused = true
	Sons.cena("ui_abre")
	_tela.queue_redraw()


func fechar() -> void:
	if not visible or _fechando:
		return
	_fechando = true
	visible = false
	for h in _hud_escondida:
		if is_instance_valid(h):
			h.visible = true
	_hud_escondida.clear()
	Sons.cena("ui_fecha")
	# o botão que fechou a tela não pode virar esquiva ou golpe quando o jogo volta
	for i in 2:
		await get_tree().physics_frame
	if _pausou:
		get_tree().paused = false
	_pausou = false
	_fechando = false


func _process(dt: float) -> void:
	if visible:
		_t += dt
		_tela.queue_redraw()      # o marcador pulsa e a chama se mexe


# ---------- comandos ----------

func _comando(e: InputEvent) -> String:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_M: return "abre"
			KEY_ESCAPE, KEY_K, KEY_BACKSPACE: return "fecha"
			KEY_J, KEY_X, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_Z, KEY_V: return "ok"
			KEY_Q: return "reg-"
			KEY_E: return "reg+"
			KEY_LEFT, KEY_A: return "esq"
			KEY_RIGHT, KEY_D: return "dir"
			KEY_UP, KEY_W: return "cima"
			KEY_DOWN, KEY_S: return "baixo"
	elif e is InputEventJoypadButton and e.pressed:
		match e.button_index:
			JOY_BUTTON_RIGHT_STICK: return "abre"
			# como no inventário: o botão da direita confirma; o de baixo volta
			JOY_BUTTON_A, JOY_BUTTON_START: return "fecha"
			JOY_BUTTON_B, JOY_BUTTON_X: return "ok"
			JOY_BUTTON_LEFT_SHOULDER: return "reg-"
			JOY_BUTTON_RIGHT_SHOULDER: return "reg+"
			JOY_BUTTON_DPAD_LEFT: return "esq"
			JOY_BUTTON_DPAD_RIGHT: return "dir"
			JOY_BUTTON_DPAD_UP: return "cima"
			JOY_BUTTON_DPAD_DOWN: return "baixo"
	elif e is InputEventJoypadMotion and (e.axis == JOY_AXIS_LEFT_X or e.axis == JOY_AXIS_LEFT_Y):
		# o analógico conta uma vez por empurrão (seguido também com a tela fechada)
		var horizontal: bool = e.axis == JOY_AXIS_LEFT_X
		var antes: float = _eixo.x if horizontal else _eixo.y
		var agora := 0.0 if absf(e.axis_value) < 0.35 else (signf(e.axis_value) if absf(e.axis_value) > 0.6 else antes)
		if horizontal:
			_eixo.x = agora
		else:
			_eixo.y = agora
		if visible and agora != 0.0 and agora != antes:
			if horizontal:
				return "dir" if agora > 0.0 else "esq"
			return "baixo" if agora > 0.0 else "cima"
	return ""


func _input(e: InputEvent) -> void:
	var c := _comando(e)
	if c == "":
		return
	if not visible:
		if c == "abre" and pode_abrir():
			abrir()
			get_viewport().set_input_as_handled()
		return
	get_viewport().set_input_as_handled()
	match c:
		"abre", "fecha":
			fechar()
			return
		"ok":
			trocar_visao()
		"reg-":
			trocar_regiao(-1)
		"reg+":
			trocar_regiao(1)
		_:
			_mover(c)
	_tela.queue_redraw()


func trocar_visao() -> void:
	visao = 1 - visao
	Sons.cena("ui_vira")


## passa para a região visitada seguinte (d = 1) ou anterior (d = -1); falso se não há outra
func trocar_regiao(d: int) -> bool:
	var n: int = PLANTA.REGIOES.size()
	for i in range(1, n):
		var r := posmod(regiao + d * i, n)
		if regiao_vista(r):
			regiao = r
			cursor = _sala_de_entrada(r, d)
			Sons.cena("ui_vira")
			return true
	return false


## ao chegar numa região: a sala onde o Mukuro está; senão, a visitada mais perto do lado por onde se chega
func _sala_de_entrada(r: int, d: int) -> String:
	if _regiao_de(mapa.sala()) == r:
		return mapa.sala()
	var melhor := ""
	var nota := INF
	for s in PLANTA.SALAS:
		var q: Dictionary = PLANTA.SALAS[s]
		if q.r != r or not conhece(s):
			continue
		var v: float = q.x * d + q.y * 0.01
		if v < nota:
			nota = v
			melhor = s
	return melhor


func _mover(c: String) -> void:
	var dir := Vector2.ZERO
	match c:
		"esq": dir = Vector2.LEFT
		"dir": dir = Vector2.RIGHT
		"cima": dir = Vector2.UP
		"baixo": dir = Vector2.DOWN
	if visao == 0:
		# no Japão as setas seguem a pintura: a região visitada mais perto para o lado apertado, sem dar a volta
		var de_r: Vector2 = PLANTA.REGIOES[regiao].ponto
		var melhor_r := -1
		var nota_r := INF
		for r in PLANTA.REGIOES.size():
			if r == regiao or not regiao_vista(r):
				continue
			var v: Vector2 = PLANTA.REGIOES[r].ponto - de_r
			var frente := v.dot(dir)
			var lado := absf(v.dot(dir.orthogonal()))
			if frente < 8.0 or lado > frente * 2.5 + 20.0:
				continue
			var n := frente + lado * 2.0
			if n < nota_r:
				nota_r = n
				melhor_r = r
		if melhor_r >= 0:
			regiao = melhor_r
			cursor = _sala_de_entrada(melhor_r, 1)
			Sons.cena("ui_move")
		return
	if not PLANTA.SALAS.has(cursor) or PLANTA.SALAS[cursor].r != regiao:
		cursor = _sala_de_entrada(regiao, 1)
		return
	var de := _centro_grade(cursor)
	var melhor := ""
	var nota := INF
	for s in PLANTA.SALAS:
		if s == cursor or PLANTA.SALAS[s].r != regiao or not conhece(s):
			continue
		var v := _centro_grade(s) - de
		var frente := v.dot(dir)
		var lado := absf(v.dot(dir.orthogonal()))
		if frente < 0.4 or lado > frente * 2.5 + 1.0:
			continue
		var n := frente + lado * 2.0
		if n < nota:
			nota = n
			melhor = s
	if melhor != "":
		cursor = melhor
		Sons.cena("ui_move")
	elif dir.x != 0.0:
		# acabou a região para esse lado: só passa adiante se a sala do cursor tem saída para lá,
		# e para a região que essa saída nomeia, se já foi visitada (a volta completa fica no Q / E)
		for sd in PLANTA.SAIDAS:
			if sd[0] != cursor or sd[1] != ("L" if dir.x > 0.0 else "O"):
				continue
			for r in PLANTA.REGIOES.size():
				if PLANTA.REGIOES[r].id == sd[2] and regiao_vista(r):
					regiao = r
					cursor = _sala_de_entrada(r, int(dir.x))
					Sons.cena("ui_move")
					return


func _centro_grade(s: String) -> Vector2:
	var q: Dictionary = PLANTA.SALAS[s]
	return Vector2(q.x + q.w / 2.0, q.y + q.h / 2.0)


# ---------- pincel, selo e letras (como no inventário) ----------

func _txt(p: Vector2, s: String, tam: int, cor: Color, larg := -1.0, alinha := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	_tela.draw_string(_f, p, s, alinha, larg, tam, cor)


func _larg(s: String, tam: int) -> float:
	return _f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x


func _kanji_em_pe(p: Vector2, s: String, tam: int, cor: Color) -> void:
	for i in s.length():
		var l := s[i]
		_tela.draw_string(_f, p + Vector2(-_larg(l, tam) / 2.0, tam * 0.88 + i * tam * 1.08), l, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)


func _pincel(a: Vector2, b: Vector2, larg: float, cor: Color) -> void:
	var v := b - a
	if v.length() < 2.0:
		return
	var n := v.orthogonal().normalized()
	var cima := PackedVector2Array()
	var baixo := PackedVector2Array()
	var passos := 14
	for i in passos + 1:
		var t := float(i) / passos
		var g := larg * 0.5 * (0.55 + 0.45 * sin(minf(t * 5.0, 1.0) * PI * 0.5)) * (1.0 - pow(t, 4.0) * 0.8)
		var treme := sin(i * 12.9898 + larg) * larg * 0.06
		cima.append(a + v * t + n * (g + treme))
		baixo.append(a + v * t - n * (g * 0.85 - treme))
	baixo.reverse()
	cima.append_array(baixo)
	_tela.draw_colored_polygon(cima, cor)


func _selo(c: Vector2, lado: float, kj: String, cor := VERMELHAO) -> void:
	var r := Rect2(c - Vector2.ONE * lado / 2.0, Vector2.ONE * lado)
	_tela.draw_rect(r, cor)
	_tela.draw_rect(r.grow(-lado * 0.09), Color(PAPEL_CLARO, 0.85), false, maxf(1.0, lado * 0.045))
	var tam := int(lado * 0.62)
	_tela.draw_string(_f, c + Vector2(-_larg(kj, tam) / 2.0, tam * 0.36), kj, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, PAPEL_CLARO)


func _enso(c: Vector2, r: float, cor: Color, larg := 4.0) -> void:
	_tela.draw_arc(c, r, -PI * 0.42, PI * 1.38, 48, cor, larg, true)
	_tela.draw_arc(c, r - 1.5, -PI * 0.2, PI * 0.9, 32, cor, larg * 0.6, true)


## letreiro escuro com o texto no meio; devolve o retângulo
func _letreiro(centro: Vector2, s: String, tam: int, cor: Color, dentro := Rect2()) -> Rect2:
	var w := _larg(s, tam) + 16.0
	var r := Rect2(centro - Vector2(w / 2.0, tam * 0.72), Vector2(w, tam * 1.44))
	if dentro.size.x > 0.0:
		r.position.x = clampf(r.position.x, dentro.position.x + 4.0, dentro.end.x - r.size.x - 4.0)
		r.position.y = clampf(r.position.y, dentro.position.y + 4.0, dentro.end.y - r.size.y - 4.0)
	_tela.draw_rect(r, CAIXA)
	_tela.draw_rect(r, Color(CREME, 0.35), false, 1.0)
	_txt(Vector2(r.position.x + 8.0, r.position.y + tam * 1.06), s, tam, cor)
	return r


## chama azul da alma perdida (a mesma do jogo, pequena); p é o pé da chama
func _chama(p: Vector2, lado: float) -> void:
	var q := int(_t * 9.0) % 7
	_tela.draw_circle(p + Vector2(0, -lado * 0.42), lado * 0.42, Color(0.04, 0.07, 0.16, 0.55))
	_tela.draw_texture_rect_region(CHAMA, Rect2(p + Vector2(-lado / 2.0, -lado), Vector2(lado, lado)), Rect2(q * 176, 0, 176, 176))


func _tracejado(r: Rect2, cor: Color, larg: float) -> void:
	var c := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in 4:
		_tela.draw_dashed_line(c[i], c[(i + 1) % 4], cor, larg, 6.0)


# ---------- desenho ----------

func _desenhar() -> void:
	var tam := _tela.get_viewport_rect().size
	_tela.draw_rect(Rect2(Vector2.ZERO, tam), Color(0.02, 0.016, 0.04, 0.82))
	# papel washi: creme, mais escuro nas bordas, com fibras
	var papel := PAINEL.grow(-22)
	_tela.draw_rect(papel, PAPEL)
	for i in 14:
		_tela.draw_rect(papel.grow(-i * 7.0 - 3.5), Color(0.42, 0.3, 0.14, 0.05 * (1.0 - i / 14.0)), false, 7.0)
	var sorte := RandomNumberGenerator.new()
	sorte.seed = 11
	for i in 170:
		var p := papel.position + Vector2(sorte.randf() * papel.size.x, sorte.randf() * papel.size.y)
		var d := Vector2.from_angle(sorte.randf() * TAU) * sorte.randf_range(8.0, 26.0)
		_tela.draw_line(p, p + d, Color(0.45, 0.33, 0.18, sorte.randf_range(0.05, 0.13)), 1.0, true)
	if visao == 0:
		_desenhar_japao()
	else:
		_desenhar_local()
	_desenhar_coluna()
	# moldura por cima de tudo
	_tela.draw_set_transform(PAINEL.position, 0.0, Vector2.ONE * MOLDURA)
	_tela.draw_style_box(_moldura, Rect2(Vector2.ZERO, PAINEL.size / MOLDURA))
	_tela.draw_set_transform(Vector2.ZERO)
	_desenhar_rodape(tam)


## à esquerda: 地図 em pé, "Mapa", as duas visões e o selo
func _desenhar_coluna() -> void:
	var x := 188.0
	_kanji_em_pe(Vector2(x, 100), "地図", 56, SUMI)
	_txt(Vector2(x - 50, 250), "Mapa", 22, SUMI, 100, HORIZONTAL_ALIGNMENT_CENTER)
	_pincel(Vector2(x - 40, 262), Vector2(x + 44, 262), 6.0, SUMI)
	for i in VISOES.size():
		var ativa: bool = i == visao
		var r := Rect2(x - 38, 292 + i * 172, 76, 156)
		_tela.draw_rect(Rect2(r.position + Vector2(3, 4), r.size), Color(0, 0, 0, 0.3))
		_tela.draw_rect(r, VERMELHAO if ativa else Color("cdbb92"))
		_tela.draw_rect(r.grow(-4), Color(PAPEL_CLARO, 0.55) if ativa else Color(SUMI, 0.35), false, 1.5)
		var cor := PAPEL_CLARO if ativa else SUMI
		_kanji_em_pe(Vector2(x, r.position.y + 10), VISOES[i].kj, 44, cor)
		_txt(Vector2(r.position.x, r.end.y - 14), VISOES[i].nome, 18, cor, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	_selo(Vector2(x, 690), 50.0, "骸")


func _desenhar_rodape(tam: Vector2) -> void:
	var n := BOTOES.nomes()
	var s := "J ou %s: trocar de visão    " % n.direita
	if visao == 0:
		s += "Setas ou %s / %s: escolher região    " % [n.l, n.r]
	else:
		s += "Setas: escolher sala    Q / E ou %s / %s: outra região    " % [n.l, n.r]
	_txt(Vector2(0, tam.y - 20), s + "M, K ou R3 / %s: fechar" % n.baixo, 20, CREME, tam.x, HORIZONTAL_ALIGNMENT_CENTER)


## linha de baixo do papel: o que está escolhido, à esquerda; a alma perdida, à direita
func _desenhar_linha(esquerda: String) -> void:
	var y := 748.0
	_txt(Vector2(QUADRO.position.x, y), esquerda, 21, SUMI)
	var a := _alma_sala()
	if a == "" or not PLANTA.SALAS.has(a):
		return
	var q: Dictionary = PLANTA.SALAS[a]
	var s := "Alma perdida: %s (%s) · %s" % [q.nome, PLANTA.REGIOES[q.r].nome, Progresso.dinheiro(int(mapa.alma.prata))]
	var w := _larg(s, 19)
	var x := QUADRO.end.x - w
	_chama(Vector2(x - 20, y + 5), 30.0)
	_txt(Vector2(x, y), s, 19, Color("1f3f66"))


# ---------- 日本 a pintura ----------

func _desenhar_japao() -> void:
	var arte: Vector2 = PLANTA.ARTE
	var e := minf(QUADRO.size.x / arte.x, QUADRO.size.y / arte.y)
	var o := QUADRO.position + (QUADRO.size - arte * e) / 2.0
	var area := Rect2(o, arte * e)
	_tela.draw_rect(Rect2(area.position + Vector2(4, 5), area.size), Color(0, 0, 0, 0.3))
	_tela.draw_texture_rect(_figura("art_map"), area, false)
	_tela.draw_rect(area, SUMI, false, 2.5)
	# a rota: pontos de vermelhão de região em região, na ordem da viagem (como no mapa do HTML)
	var passo := 13.0
	var resto := 0.0
	for i in PLANTA.ROTA.size() - 1:
		var a: Vector2 = o + PLANTA.ROTA[i] * e
		var b: Vector2 = o + PLANTA.ROTA[i + 1] * e
		var comp := a.distance_to(b)
		var d := resto
		while d < comp:
			var p := a.lerp(b, d / comp)
			_tela.draw_circle(p, 3.4, Color(0.12, 0.05, 0.03, 0.55))
			_tela.draw_circle(p, 2.5, VERMELHAO)
			d += passo
		resto = d - comp
	var aqui := _regiao_de(mapa.sala())
	var alma_r := _regiao_de(_alma_sala())
	# primeiro os riscos, depois os nomes e por último os pontos: na ponta de Kyoto as regiões ficam
	# juntas, e um ponto nunca pode sumir debaixo do nome de outra
	var nomes: Array = []
	for r in PLANTA.REGIOES.size():
		var reg: Dictionary = PLANTA.REGIOES[r]
		if regiao_vista(r):
			var p: Vector2 = o + reg.ponto * e
			_tela.draw_line(p, p + reg.etiqueta, Color(0.07, 0.045, 0.03, 0.8), 2.0, true)
			nomes.append([r, p + reg.etiqueta])
	for par in nomes:
		var r: int = par[0]
		var reg: Dictionary = PLANTA.REGIOES[r]
		var lr := _letreiro(par[1], reg.nome, 18, OURO if r == regiao else CREME, area)
		if r == regiao:
			_tela.draw_rect(lr.grow(2), VERMELHAO, false, 2.5)
		# o selo do Mukuro antes do nome da região onde ele está
		if r == aqui:
			_selo(Vector2(lr.position.x - 14, lr.get_center().y), 26.0, "骸")
		# chefe vencido: selo 討 colado ao nome
		if reg.chefe != "" and mapa.feito.has(reg.chefe):
			_selo(Vector2(lr.end.x + 14, lr.get_center().y), 26.0, "討")
	for r in PLANTA.REGIOES.size():
		var p: Vector2 = o + PLANTA.REGIOES[r].ponto * e
		if regiao_vista(r):
			_tela.draw_circle(p, 10.5, PAPEL_CLARO)
			_tela.draw_circle(p, 8.0, VERMELHAO)
		else:
			_tela.draw_circle(p, 6.5, Color(PAPEL_CLARO, 0.55))
			_tela.draw_circle(p, 5.0, Color(0.16, 0.12, 0.12, 0.7))
	# onde o Mukuro está: anel que pulsa (o selo dele fica junto do nome)
	if aqui >= 0:
		var p: Vector2 = o + PLANTA.REGIOES[aqui].ponto * e
		var pulso := sin(_t * 4.0)
		_tela.draw_arc(p, 17.0 + pulso * 4.0, 0, TAU, 40, Color(0.1, 0.04, 0.02, 0.6), 5.5, true)
		_tela.draw_arc(p, 17.0 + pulso * 4.0, 0, TAU, 40, OURO, 3.0, true)
	# a alma perdida: chama azul ao lado do ponto da região onde ela ficou (o valor está na linha de baixo)
	if alma_r >= 0:
		var p: Vector2 = o + PLANTA.REGIOES[alma_r].ponto * e
		_chama(p + Vector2(-18, -6), 36.0)
	_desenhar_linha(PLANTA.REGIOES[regiao].nome)


# ---------- 現地 as salas da região ----------

func _desenhar_local() -> void:
	var reg: Dictionary = PLANTA.REGIOES[regiao]
	_txt(Vector2(GRADE.position.x, 134), reg.nome, 40, SUMI)
	if tem_mapa(regiao):
		_txt(Vector2(GRADE.position.x, 134), "mapa comprado", 22, SUMI, GRADE.size.x, HORIZONTAL_ALIGNMENT_RIGHT)
	_pincel(Vector2(GRADE.position.x - 4, 152), Vector2(GRADE.end.x, 152), 8.0, SUMI)
	# tamanho da casa: a região inteira cabe sempre, visitada ou não, para o desenho não mudar de lugar
	var gw := 1.0
	var gh := 1.0
	for s in PLANTA.SALAS:
		var q: Dictionary = PLANTA.SALAS[s]
		if q.r == regiao:
			gw = maxf(gw, q.x + q.w)
			gh = maxf(gh, q.y + q.h)
	var cw := minf((GRADE.size.x - 2.0 * MARGEM) / gw, 96.0)
	var casa := Vector2(cw, minf(GRADE.size.y / gh, cw * 0.9))
	var o := GRADE.position + (GRADE.size - Vector2(gw, gh) * casa) / 2.0
	var aqui: String = mapa.sala()
	var cor_reg := Color.from_hsv(0.06 + regiao * 0.05, 0.2, 0.9)
	# vizinhas ainda não visitadas: só o contorno tracejado (as secretas não se anunciam)
	var vizinhas := {}
	for l in PLANTA.LIGACOES:
		for k in 2:
			var a: String = l[k]
			var b: String = l[1 - k]
			if visitou(a) and not conhece(b) and not PLANTA.SALAS[b].secreta:
				vizinhas[b] = true
	for s in vizinhas:
		if PLANTA.SALAS[s].r == regiao:
			_tracejado(_ret(s, o, casa).grow(-3), Color(SUMI, 0.5), 2.0)
	# salas do mapa comprado ainda não visitadas: papel claro e contorno fino, sem a cor da região
	for s in PLANTA.SALAS:
		if PLANTA.SALAS[s].r != regiao or visitou(s) or not conhece(s):
			continue
		var rm := _ret(s, o, casa).grow(-3)
		_tela.draw_rect(rm, Color(PAPEL_CLARO, 0.6))
		_tela.draw_rect(rm, Color(SUMI, 0.6), false, 1.5)
	# salas visitadas
	for s in PLANTA.SALAS:
		if PLANTA.SALAS[s].r != regiao or not visitou(s):
			continue
		var r := _ret(s, o, casa).grow(-2)
		_tela.draw_rect(r, Color(cor_reg, 0.85))
		if s == aqui:
			_tela.draw_rect(r, Color(VERMELHAO, 0.2))
		_tela.draw_rect(r, SUMI, false, 2.5)
	# ligações: porta na parede comum, ou um risco quando as salas não se encostam
	for l in PLANTA.LIGACOES:
		var a: String = l[0]
		var b: String = l[1]
		if PLANTA.SALAS[a].r != regiao:
			continue
		var va := conhece(a)
		var vb := conhece(b)
		if not va and not vb:
			continue
		if (not va and PLANTA.SALAS[a].secreta) or (not vb and PLANTA.SALAS[b].secreta):
			continue
		var p1: Vector2 = o + l[2] * casa
		var p2: Vector2 = o + l[3] * casa
		var ida: bool = l[4]
		if p1.distance_to(p2) > 1.0:
			_tela.draw_dashed_line(p1, p2, VERMELHAO if ida else SUMI, 2.5, 5.0)
			_tela.draw_circle(p1, 4.0, SUMI)
			_tela.draw_circle(p2, 4.0, SUMI)
		else:
			_tela.draw_circle(p1, 6.0, SUMI)
			_tela.draw_circle(p1, 4.0, VERMELHAO if ida else PAPEL_CLARO)
	# saídas para as outras regiões
	for sd in PLANTA.SAIDAS:
		var s: String = sd[0]
		if PLANTA.SALAS[s].r != regiao or not conhece(s):
			continue
		var r := _ret(s, o, casa)
		var leste: bool = sd[1] == "L"
		var p := Vector2(r.end.x if leste else r.position.x, r.get_center().y)
		var v := Vector2(1 if leste else -1, 0)
		_tela.draw_colored_polygon(PackedVector2Array([p + v * 16, p + v * 3 + Vector2(0, -8), p + v * 3 + Vector2(0, 8)]), VERMELHAO)
		var nome := ""
		for rg in PLANTA.REGIOES:
			if rg.id == sd[2]:
				nome = rg.nome
		# nome em até duas linhas, ao lado da seta
		var linhas := [nome]
		var corte := nome.find(" ", nome.length() / 2 - 2)
		if nome.length() > 9 and corte > 0:
			linhas = [nome.substr(0, corte), nome.substr(corte + 1)]
		for i in linhas.size():
			var w := _larg(linhas[i], 16)
			var y := p.y + 6 + (i - (linhas.size() - 1) / 2.0) * 19.0
			_txt(Vector2(p.x + 21 if leste else p.x - 21 - w, y), linhas[i], 16, VERMELHAO.darkened(0.25))
	# ícones do que há em cada sala visitada; na sala só mapeada, a lanterna e as lojas
	for s in PLANTA.SALAS:
		if PLANTA.SALAS[s].r == regiao and conhece(s):
			_icones(s, _ret(s, o, casa), casa.y, not visitou(s))
	# cursor
	if PLANTA.SALAS.has(cursor) and PLANTA.SALAS[cursor].r == regiao:
		var r := _ret(cursor, o, casa)
		_tela.draw_rect(r.grow(2), VERMELHAO, false, 4.0)
	# o Mukuro no lugar exato da sala
	if PLANTA.SALAS.has(aqui) and PLANTA.SALAS[aqui].r == regiao:
		var mk := _mukuro() as Node2D
		var p := _ponto(aqui, mk.global_position if mk != null else PLANTA.SALAS[aqui].px.get_center(), o, casa)
		var pulso := sin(_t * 4.0)
		_tela.draw_arc(p, 18.0 + pulso * 3.0, 0, TAU, 32, VERMELHAO, 2.5, true)
		_selo(p, 26.0, "骸")
	# a alma perdida na sala exata, com o valor
	var al := _alma_sala()
	if PLANTA.SALAS.has(al) and PLANTA.SALAS[al].r == regiao:
		var p := _ponto(al, Vector2(mapa.alma.x, mapa.alma.y), o, casa)
		_chama(p + Vector2(0, 8), 34.0)
		_letreiro(p + Vector2(0, -40), Progresso.dinheiro(int(mapa.alma.prata)), 16, AZUL_ALMA)
	_desenhar_legenda()
	var nome_sala := ""
	if PLANTA.SALAS.has(cursor) and PLANTA.SALAS[cursor].r == regiao:
		nome_sala = PLANTA.SALAS[cursor].nome + ("  (você está aqui)" if cursor == aqui else ("" if visitou(cursor) else "  (ainda não visitada)"))
	_desenhar_linha(nome_sala)


func _ret(s: String, o: Vector2, casa: Vector2) -> Rect2:
	var q: Dictionary = PLANTA.SALAS[s]
	return Rect2(o + Vector2(q.x, q.y) * casa, Vector2(q.w, q.h) * casa)


## lugar da sala (em pixels do jogo) levado para o retângulo dela no mapa. As casas da grade não têm a proporção
## exata das salas: o ponto é corrigido pelas portas, para o marcador estar na bolinha quando ele está na porta.
func _ponto(s: String, lugar: Vector2, o: Vector2, casa: Vector2) -> Vector2:
	var q: Dictionary = PLANTA.SALAS[s]
	var px: Rect2 = q.px
	var f := (lugar - px.position) / px.size
	var g := Vector2(q.x, q.y) + f.clamp(Vector2.ZERO, Vector2.ONE) * Vector2(q.w, q.h)
	var soma := Vector2.ZERO
	var peso := 0.0
	for a in PLANTA.PORTAS.get(s, []):
		var fa: Vector2 = ((a[0] - px.position) / px.size).clamp(Vector2.ZERO, Vector2.ONE)
		var w := 1.0 / maxf(lugar.distance_squared_to(a[0]), 1.0)
		soma += (a[1] - Vector2(q.x, q.y) - fa * Vector2(q.w, q.h)) * w
		peso += w
	if peso > 0.0:
		g += soma / peso
	var r := _ret(s, o, casa).grow(-4)
	return (o + g * casa).clamp(r.position, r.end)


func _icones(s: String, r: Rect2, alto: float, so_lojas := false) -> void:
	var tem: Dictionary = PLANTA.SALAS[s].tem
	if so_lojas:
		# sala do mapa comprado, ainda não visitada: Jizō e chefe continuam por descobrir
		tem = {}
		for k in PLANTA.SALAS[s].tem:
			if k in DO_MAPA:
				tem[k] = PLANTA.SALAS[s].tem[k]
	if tem.is_empty():
		return
	var lado := clampf(alto * 0.5, 18.0, 26.0)
	var n := tem.size()
	var x := r.get_center().x - (n * (lado + 3.0) - 3.0) / 2.0 + lado / 2.0
	var y := r.position.y + minf(r.size.y / 2.0, alto * 0.5)
	for k in tem:
		_icone(k, Vector2(x, y), lado, s)
		x += lado + 3.0


## ícone pequeno, com centro em c. Sem arte própria: lanterna desenhada, Jizō da figura do inventário, o resto em kanji.
func _icone(k: String, c: Vector2, lado: float, s: String) -> void:
	match k:
		"lanterna":
			var acesa: bool = s != "" and str(mapa.descanso.get("sala", "")) == s
			var cor := Color("c9821e") if acesa else Color("5c4d3c")
			var u := lado / 24.0
			if acesa:
				_tela.draw_circle(c, lado * 0.72, Color(1.0, 0.8, 0.35, 0.4 + 0.12 * sin(_t * 5.0)))
			_tela.draw_colored_polygon(PackedVector2Array([c + Vector2(-9, -5) * u, c + Vector2(0, -12) * u, c + Vector2(9, -5) * u]), cor)
			_tela.draw_rect(Rect2(c + Vector2(-6, -5) * u, Vector2(12, 9) * u), cor)
			_tela.draw_rect(Rect2(c + Vector2(-3, -3) * u, Vector2(6, 5) * u), OURO if acesa else PAPEL)
			_tela.draw_rect(Rect2(c + Vector2(-2.5, 4) * u, Vector2(5, 5) * u), cor)
			_tela.draw_rect(Rect2(c + Vector2(-8, 9) * u, Vector2(16, 3) * u), cor)
		"jizo":
			var rezou: bool = s == "" or mapa.feito.has(PLANTA.SALAS[s].tem.jizo)
			var r := Rect2(c - Vector2.ONE * lado * 0.62, Vector2.ONE * lado * 1.24)
			_tela.draw_texture_rect(_figura("ui_ic_jizo"), r, false, Color.WHITE if rezou else Color(0.25, 0.22, 0.2, 0.5))
		"chefe":
			var vencido: bool = s != "" and mapa.feito.has(PLANTA.SALAS[s].tem.chefe)
			_selo(c, lado, "鬼", Color("6f6257") if vencido else VERMELHAO)
			if vencido:
				for d in [Vector2(1, 1), Vector2(1, -1)]:
					_tela.draw_line(c - d * lado * 0.62, c + d * lado * 0.62, VERMELHAO, 3.0, true)
		_:
			_tela.draw_circle(c, lado * 0.52, SUMI)
			var t := int(lado * 0.62)
			var kj: String = KANJI.get(k, "?")
			_tela.draw_string(_f, c + Vector2(-_larg(kj, t) / 2.0, t * 0.36), kj, HORIZONTAL_ALIGNMENT_LEFT, -1, t, PAPEL_CLARO)


func _desenhar_legenda() -> void:
	var y := 690.0
	_tela.draw_line(Vector2(GRADE.position.x, y - 26), Vector2(GRADE.end.x, y - 26), Color(SUMI, 0.25), 1.5)
	var x := GRADE.position.x + 12.0
	_selo(Vector2(x, y), 22.0, "骸")
	_txt(Vector2(x + 17, y + 6), "Você", 16, SUMI)
	x += 17.0 + _larg("Você", 16) + 24.0
	_chama(Vector2(x, y + 13), 26.0)
	_txt(Vector2(x + 15, y + 6), "Alma", 16, SUMI)
	x += 15.0 + _larg("Alma", 16) + 26.0
	for par in LEGENDA:
		_icone(par[0], Vector2(x, y), 22.0, "")
		_txt(Vector2(x + 17, y + 6), par[1], 16, SUMI)
		x += 17.0 + _larg(par[1], 16) + 22.0
	_tela.draw_circle(Vector2(x - 4, y), 6.0, SUMI)
	_tela.draw_circle(Vector2(x - 4, y), 4.0, VERMELHAO)
	_txt(Vector2(x + 8, y + 6), "Queda", 16, SUMI)
	x += 8.0 + _larg("Queda", 16) + 26.0
	_tracejado(Rect2(x - 8, y - 10, 28, 20), Color(SUMI, 0.5), 2.0)
	_txt(Vector2(x + 28, y + 6), "Não visitada", 16, SUMI)
	x += 28.0 + _larg("Não visitada", 16) + 26.0
	var rm := Rect2(x - 8, y - 10, 28, 20)
	_tela.draw_rect(rm, Color(PAPEL_CLARO, 0.6))
	_tela.draw_rect(rm, Color(SUMI, 0.6), false, 1.5)
	_txt(Vector2(x + 28, y + 6), "Do mapa", 16, SUMI)
