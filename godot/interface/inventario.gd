extends CanvasLayer
## Inventário: um rolo de papel aberto com três etiquetas na lateral: 武器 armas, 御守 amuletos, 持物 itens.
## Abre e fecha com I, Tab ou o botão − do controle. O Mapa cria esta tela (como a pausa).
## A arma troca a qualquer hora; os amuletos só trocam com o Mukuro descansando numa lanterna.
## Papel, suporte, cordão, bandeja, selo, armas, amuletos e miúdos são pintados (assets/interface/inv);
## o pincel, as etiquetas e os textos são desenhados aqui.

const BOTOES := preload("res://sistema/botoes.gd")
const ARMAS := preload("res://personagens/armas.gd")
const DIR := "res://assets/interface/"
const INV := "res://assets/interface/inv/"   # figuras pintadas do inventário (PNG com transparência)

const PAPEL_CLARO := Color("f4ead2")
const SUMI := Color("1d1410")
const SUMI_FRACO := Color(0.11, 0.08, 0.06, 0.55)
const VERMELHAO := Color("b7282e")
const CREME := Color("efe2c4")

const ABAS := [
	{"kj": "武器", "nome": "Armas"},
	{"kj": "御守", "nome": "Amuletos"},
	{"kj": "持物", "nome": "Itens"},
]
const PAINEL := Rect2(96, 30, 1214, 764)

# o suporte pintado (608x753): os montantes têm 81 px de largura; a 1ª linha de ganchos fica a 100 px do alto
# e há uma a cada 62,8 px. Na tela ele é uma moldura parada com 4 armas à vista, uma a cada dois pares de
# ganchos, e a lista de armas rola por dentro dele. Da figura entram o alto (até depois do 8º par de ganchos)
# e o pé (travessa e cantoneiras de baixo); dos lados entram os montantes inteiros e, entre eles, só o trecho
# do meio das travessas, sem esticar, para as armas deitadas alcançarem os dois ganchos.
const SUP_ESCALA := 0.96
const SUP_MONTANTE := 81.0
const SUP_LINHA0 := 100.0
const SUP_PASSO := 62.8
const SUP_VAO := 150.0           # espaço entre os montantes, na tela
const SUP_ALTO := 571.0          # a figura entra do alto até aqui...
const SUP_PE := 697.0            # ...e daqui até a base (pula dois pares de ganchos)
const SUP_TRAVESSA := 30.0       # alto da travessa de cima, na figura: daí para cima as armas não aparecem
const ARMAS_VISIVEIS := 4        # linhas de armas à vista; o resto rola
const ARMAS_MEIO := 397.0        # x do meio do suporte e das armas
const ARMAS_TOPO := 157.0        # alto do suporte
const ARMAS_NOMES := 636.0       # coluna dos nomes
# cada arma deitada no suporte: largura na tela (a altura sai da figura), altura do ponto de apoio dentro da
# figura (0 = alto, 1 = base; é o que fica na linha dos ganchos) e deslocamento para o lado
const ARMA_NO_SUPORTE := {"katana": [330.0, 0.36, 8.0], "kanabo": [350.0, 0.5, 14.0], "yari": [430.0, 0.52, 0.0],
	"kusarigama": [218.0, 0.21, 0.0], "nodachi": [430.0, 0.55, 0.0], "naginata": [430.0, 0.6, 0.0],
	"tessen": [214.0, 0.5, 0.0], "tanto": [222.0, 0.44, 0.0], "yumi": [300.0, 0.38, 0.0], "kekkai": [330.0, 0.4, 0.0]}
const AMULETO_ESCALA := 0.74     # os amuletos pintados têm ~200 px de altura, todos na mesma escala
const PODERES := [["pulo_duplo", "Pulo duplo"], ["ar", "Esquiva no ar"], ["parede", "Garra do corvo"], ["veu", "Corte do véu"], ["garca", "Passo da garça"]]
const ATRIBUTOS := [["d", "Dano"], ["r", "Alcance"], ["v", "Velocidade"], ["f", "Desgaste do fio"]]
const COLUNAS := 7               # plaquinhas de amuleto por fileira
const JIZOS := 11

var mapa: Node
var aba := 0
var sel_arma := 0
var sel_amuleto := 0
var aviso := ""
var aviso_t := 0.0
var _mudou := false
var _fechando := false
var _eixo := Vector2.ZERO        # direção já contada do analógico
var _tela: Control
var _lista: Control             # as armas e os nomes: recortados na altura do suporte, rolam por dentro dele
var _alvo: CanvasItem           # onde _txt, _pincel e _caber desenham (a tela; a lista enquanto ela se desenha)
var _rol := 0                   # 1ª arma à vista no suporte
var _rol_vis := 0.0             # a mesma, andando aos poucos até _rol
var _f: Font
var _tex := {}
var _hud_escondida := []        # a HUD some enquanto o rolo está aberto (aparecia cortada pela borda do papel)


func _ready() -> void:
	layer = 30
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tela = Control.new()
	_tela.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tela)
	_tela.draw.connect(_desenhar)
	_alvo = _tela
	_lista = Control.new()
	_lista.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lista.clip_contents = true
	_lista.visible = false
	# o lugar e o tamanho ficam postos desde já: o recorte usa o tamanho que a lista tem ao começar a se desenhar
	var jan := _armas_janela()
	_lista.position = jan.position
	_lista.size = jan.size
	_tela.add_child(_lista)
	_lista.draw.connect(_desenhar_lista)
	# a letra do jogo, embutida (igual em qualquer computador)
	_f = preload("res://sistema/fonte.gd").tela()


func _figura(nome: String) -> Texture2D:
	if not _tex.has(nome):
		_tex[nome] = load(nome if nome.begins_with("res://") else DIR + nome + ".webp")
	return _tex[nome]


## figura pintada do inventário
func _pintura(nome: String) -> Texture2D:
	return _figura(INV + nome + ".png")


## figura inteira dentro de uma caixa, sem esticar; ancora = 0 encosta no alto, 0.5 centra, 1 encosta embaixo
func _caber(tex: Texture2D, r: Rect2, cor := Color.WHITE, ancora := 0.5) -> Rect2:
	var s := tex.get_size()
	var e := minf(r.size.x / s.x, r.size.y / s.y)
	var d := Rect2(r.position.x + (r.size.x - s.x * e) / 2.0, r.position.y + (r.size.y - s.y * e) * ancora, s.x * e, s.y * e)
	_alvo.draw_texture_rect(tex, d, false, cor)
	return d


func _mukuro() -> Node:
	return get_tree().get_first_node_in_group("mukuro")


## só dentro de uma sala, com o jogo andando e o Mukuro vivo; nunca por cima de outra tela
func pode_abrir() -> bool:
	if visible or _fechando or get_tree().paused or mapa.trocando:
		return false
	var s: String = mapa.sala()
	if not mapa.SALAS.has(s) and s != "sala_teste":
		return false
	var mk := _mukuro()
	return mk != null and not mk.morto


func abrir() -> void:
	if not pode_abrir():
		return
	sel_arma = maxi(0, ARMAS.ORDEM.find(Progresso.arma))
	# a arma em uso já aparece no suporte, com uma linha acima dela quando dá
	_rol = clampi(sel_arma - 1, 0, _rol_max())
	_rol_vis = _rol
	sel_amuleto = clampi(sel_amuleto, 0, Progresso.AMULETOS.size() - 1)
	aviso_t = 0.0
	_mudou = false
	visible = true
	_hud_escondida.clear()
	for h in get_tree().get_nodes_in_group("hud"):
		if h.visible:
			h.visible = false
			_hud_escondida.append(h)
	get_tree().paused = true
	Sons.tocar("kCloth1", 0.35, 40, 1.1)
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
	Sons.tocar("kCloth3", 0.3, 40, 1.0)
	# o botão que fechou a tela não pode virar esquiva ou golpe quando o jogo volta
	for i in 2:
		await get_tree().physics_frame
	get_tree().paused = false
	_fechando = false
	if _mudou:
		_mudou = false
		Salvar.gravar()


## no descanso da lanterna os amuletos podem ser trocados
func na_lanterna() -> bool:
	var mk := _mukuro()
	return mk != null and mk.sentado


func _process(dt: float) -> void:
	if visible and _rol_vis != float(_rol):
		# a lista escorrega até a linha certa
		_rol_vis = lerpf(_rol_vis, _rol, 1.0 - exp(-dt * 16.0))
		if absf(_rol_vis - _rol) < 0.004:
			_rol_vis = _rol
		_tela.queue_redraw()
	if visible and aviso_t > 0.0:
		aviso_t = maxf(0.0, aviso_t - dt)
		if aviso_t == 0.0:
			_tela.queue_redraw()


# ---------- comandos ----------
# As teclas e os botões são lidos direto (não pelas ações do jogo), para Enter, Espaço e o botão
# de baixo não valerem duas vezes.

func _comando(e: InputEvent) -> String:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_I, KEY_TAB: return "abre"
			KEY_ESCAPE, KEY_K, KEY_BACKSPACE: return "fecha"
			KEY_J, KEY_X, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE: return "ok"
			KEY_Q: return "aba-"
			KEY_E: return "aba+"
			KEY_LEFT, KEY_A: return "esq"
			KEY_RIGHT, KEY_D: return "dir"
			KEY_UP, KEY_W: return "cima"
			KEY_DOWN, KEY_S: return "baixo"
	elif e is InputEventMouseButton and e.pressed:
		# a roda do mouse rola o suporte das armas
		match e.button_index:
			MOUSE_BUTTON_WHEEL_UP: return "roda-"
			MOUSE_BUTTON_WHEEL_DOWN: return "roda+"
	elif e is InputEventJoypadButton and e.pressed:
		match e.button_index:
			JOY_BUTTON_BACK: return "abre"
			# regra do Jorge: o botão da direita (A da Nintendo) confirma; o de baixo volta
			JOY_BUTTON_A, JOY_BUTTON_START: return "fecha"
			JOY_BUTTON_B, JOY_BUTTON_X: return "ok"
			JOY_BUTTON_LEFT_SHOULDER: return "aba-"
			JOY_BUTTON_RIGHT_SHOULDER: return "aba+"
			JOY_BUTTON_DPAD_LEFT: return "esq"
			JOY_BUTTON_DPAD_RIGHT: return "dir"
			JOY_BUTTON_DPAD_UP: return "cima"
			JOY_BUTTON_DPAD_DOWN: return "baixo"
	elif e is InputEventJoypadMotion and (e.axis == JOY_AXIS_LEFT_X or e.axis == JOY_AXIS_LEFT_Y):
		# o analógico conta uma vez por empurrão; é seguido também com a tela fechada,
		# para o analógico já empurrado ao abrir não contar como empurrão novo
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
	if c.begins_with("roda"):
		if visible and aba == 0:
			get_viewport().set_input_as_handled()
			_rolar(1 if c == "roda+" else -1)
			_tela.queue_redraw()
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
		"aba-":
			_trocar_aba(-1)
		"aba+":
			_trocar_aba(1)
		"ok":
			_confirmar()
		_:
			_mover(c)
	_tela.queue_redraw()


func _trocar_aba(d: int) -> void:
	aba = posmod(aba + d, ABAS.size())
	aviso_t = 0.0
	Sons.tocar("kFlip", 0.4, 40)


func _mover(c: String) -> void:
	var som := true
	if aba == 0:
		var n: int = ARMAS.ORDEM.size()
		match c:
			"cima": sel_arma = posmod(sel_arma - 1, n); _seguir_arma()
			"baixo": sel_arma = posmod(sel_arma + 1, n); _seguir_arma()
			"esq": _trocar_aba(-1); som = false
			"dir": _trocar_aba(1); som = false
	elif aba == 1:
		var n: int = Progresso.AMULETOS.size()
		match c:
			"esq": sel_amuleto = posmod(sel_amuleto - 1, n)
			"dir": sel_amuleto = posmod(sel_amuleto + 1, n)
			"cima", "baixo": sel_amuleto = posmod(sel_amuleto + COLUNAS, n)
	else:
		som = false
		if c == "esq":
			_trocar_aba(-1)
		elif c == "dir":
			_trocar_aba(1)
	if som:
		aviso_t = 0.0
		Sons.tocar("kCloth1", 0.2, 60, 1.4)


## última posição de rolagem do suporte (0 quando todas as armas cabem)
func _rol_max() -> int:
	return maxi(0, ARMAS.ORDEM.size() - ARMAS_VISIVEIS)


## o suporte rola só o que falta para a arma escolhida ficar à vista
func _seguir_arma() -> void:
	_rol = clampi(_rol, maxi(0, sel_arma - ARMAS_VISIVEIS + 1), mini(sel_arma, _rol_max()))


## roda do mouse: o suporte anda uma linha e a escolha acompanha, sem sair da vista
func _rolar(d: int) -> void:
	_rol = clampi(_rol + d, 0, _rol_max())
	var antes := sel_arma
	sel_arma = clampi(sel_arma, _rol, mini(_rol + ARMAS_VISIVEIS, ARMAS.ORDEM.size()) - 1)
	if sel_arma != antes:
		aviso_t = 0.0


func _confirmar() -> void:
	if aba == 0:
		_empunhar(ARMAS.ORDEM[sel_arma])
	elif aba == 1:
		_alternar_amuleto(Progresso.AMULETOS.keys()[sel_amuleto])


func _empunhar(k: String) -> void:
	if not Progresso.armas.has(k):
		_avisar("Arma ainda não encontrada")
		return
	if Progresso.arma == k:
		return
	Progresso.arma = k
	var mk := _mukuro()
	if mk != null:
		mk.trocou_arma()
	_mudou = true
	Sons.tocar("kLatch", 0.45, 40, 1.2)


func _alternar_amuleto(k: String) -> void:
	if not Progresso.amuletos.has(k):
		_avisar("Amuleto ainda não encontrado")
		return
	if not na_lanterna():
		_avisar("Troque os amuletos descansando numa lanterna")
		return
	var mk := _mukuro()
	var ho := get_tree().get_first_node_in_group("hotaru")
	var ho_antes: int = ho.VIDA_MAX if ho != null else 0
	var falta: String = Progresso.alternar_amuleto(k)
	if falta != "":
		_avisar(falta)
		return
	# os amuletos podem mudar a vida máxima dos dois; tirar um nunca mata
	if mk != null:
		mk.aplicar_amuletos()
		mk.vida = clampf(mk.vida, 1.0, mk.VIDA_MAX)
	if ho != null:
		ho.vida = clampi(ho.vida + ho.VIDA_MAX - ho_antes, 1, ho.VIDA_MAX)
	_mudou = true
	Sons.tocar("kLatch", 0.45, 40, 1.2)


func _avisar(txt: String) -> void:
	aviso = txt
	aviso_t = 3.0
	Sons.tocar("impSoft", 0.45, 40, 1.2)


# ---------- desenho ----------

func _txt(p: Vector2, s: String, tam: int, cor: Color, larg := -1.0, alinha := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	_alvo.draw_string(_f, p, s, alinha, larg, tam, cor)


func _txt_linhas(p: Vector2, s: String, tam: int, cor: Color, larg: float, linhas := 4) -> void:
	_tela.draw_multiline_string(_f, p, s, HORIZONTAL_ALIGNMENT_LEFT, larg, tam, linhas, cor)


## kanji um embaixo do outro; p é o meio do alto da coluna
func _kanji_em_pe(p: Vector2, s: String, tam: int, cor: Color) -> void:
	for i in s.length():
		var l := s[i]
		var w := _f.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
		_tela.draw_string(_f, p + Vector2(-w / 2.0, tam * 0.88 + i * tam * 1.08), l, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)


## traço de pincel de a até b: grosso no começo, afina e falha no fim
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
	_alvo.draw_colored_polygon(cima, cor)
	# fios secos na ponta
	var u := v.normalized()
	for i in 3:
		var d := n * (i - 1) * larg * 0.22
		_alvo.draw_line(b - u * larg * 1.2 + d, b + u * larg * (0.5 + 0.35 * i) + d, Color(cor, cor.a * 0.6), maxf(1.0, larg * 0.09), true)


## selo vermelho pequeno com um kanji, feito aqui (o 用 dos amuletos em uso; o 骸 do título é pintado)
func _selo(c: Vector2, lado: float, kj: String) -> void:
	var r := Rect2(c - Vector2.ONE * lado / 2.0, Vector2.ONE * lado)
	_tela.draw_rect(r, VERMELHAO)
	_tela.draw_rect(r.grow(-lado * 0.09), Color(PAPEL_CLARO, 0.85), false, maxf(1.5, lado * 0.045))
	var tam := int(lado * 0.62)
	var w := _f.get_string_size(kj, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	_tela.draw_string(_f, c + Vector2(-w / 2.0, tam * 0.36), kj, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, PAPEL_CLARO)


## volta de pincel (ensō) em torno do que está escolhido
func _enso(c: Vector2, r: float, cor: Color) -> void:
	_tela.draw_arc(c, r, -PI * 0.42, PI * 1.38, 48, cor, 5.0, true)
	_tela.draw_arc(c, r - 2.0, -PI * 0.2, PI * 0.9, 32, cor, 3.0, true)


func _desenhar() -> void:
	var tam := _tela.get_viewport_rect().size
	_tela.draw_rect(Rect2(Vector2.ZERO, tam), Color(0.02, 0.016, 0.04, 0.78))
	_desenhar_etiquetas()
	# folha de washi pintada, com a sombra dela por baixo; sem moldura, a borda rasgada fica à mostra
	var papel := _pintura("papel")
	_tela.draw_texture_rect(papel, Rect2(PAINEL.position + Vector2(5, 8), PAINEL.size), false, Color(0, 0, 0, 0.45))
	_tela.draw_texture_rect(papel, PAINEL, false)
	# título da aba, com o traço e o selo do jogo
	var a: Dictionary = ABAS[aba]
	_txt(Vector2(168, 128), a.kj, 46, SUMI)
	_txt(Vector2(276, 126), a.nome, 32, SUMI)
	_pincel(Vector2(164, 146), Vector2(640, 146), 9.0, SUMI)
	_tela.draw_texture_rect(_pintura("selo"), Rect2(1182, 82, 62, 62), false)
	# as armas e os nomes ficam na lista recortada, por cima do suporte
	_lista.visible = aba == 0
	_lista.queue_redraw()
	match aba:
		0: _desenhar_armas()
		1: _desenhar_amuletos()
		2: _desenhar_itens()
	if aviso_t > 0.0:
		_txt(Vector2(870.0 if aba == 0 else 168.0, 742), aviso, 22, VERMELHAO)
	_desenhar_rodape(tam)


## as três etiquetas saem de trás do rolo, à direita; a da aba aberta é vermelha
func _desenhar_etiquetas() -> void:
	var nomes := BOTOES.nomes()
	_txt(Vector2(1300, 92), "Q · %s" % nomes.l, 18, CREME, 112, HORIZONTAL_ALIGNMENT_CENTER)
	for i in ABAS.size():
		var ativa: bool = i == aba
		var r := Rect2(1286, 106 + i * 208, 126 if ativa else 112, 196)
		_tela.draw_rect(Rect2(r.position + Vector2(4, 5), r.size), Color(0, 0, 0, 0.45))
		_tela.draw_rect(r, VERMELHAO if ativa else Color("cdbb92"))
		_tela.draw_rect(r.grow(-5), Color(PAPEL_CLARO, 0.55) if ativa else Color(SUMI, 0.35), false, 1.5)
		var cor := PAPEL_CLARO if ativa else SUMI
		var meio := r.position.x + 22 + (r.size.x - 22) / 2.0
		_kanji_em_pe(Vector2(meio, r.position.y + 14), ABAS[i].kj, 54, cor)
		_txt(Vector2(r.position.x + 22, r.position.y + 180), ABAS[i].nome, 18, cor, r.size.x - 22, HORIZONTAL_ALIGNMENT_CENTER)
	_txt(Vector2(1300, 752), "E · %s" % nomes.r, 18, CREME, 112, HORIZONTAL_ALIGNMENT_CENTER)


func _desenhar_rodape(tam: Vector2) -> void:
	var n := BOTOES.nomes()
	var acao := ""
	if aba == 0:
		acao = "↑ ↓: escolher    J ou %s: empunhar    " % n.direita
	elif aba == 1:
		acao = "Setas: escolher    J ou %s: pôr / tirar    " % n.direita
	_txt(Vector2(0, tam.y - 28), acao + "Q / E ou %s / %s: trocar de aba    I, Tab, K ou %s / %s: fechar" % [n.l, n.r, n.baixo, n.menos], 20, CREME, tam.x, HORIZONTAL_ALIGNMENT_CENTER)


# ---------- 武器 armas ----------

## arma deitada no suporte: meio é o x do meio do suporte, y a linha dos ganchos;
## a não encontrada vira silhueta escura e apagada. força: 1 = inteira, 0 = sumida (entrando ou saindo da lista)
func _arma_deitada(meio: float, y: float, k: String, tem: bool, forca := 1.0) -> void:
	var t := _pintura("arma_" + k)
	var m: Array = ARMA_NO_SUPORTE[k]
	var larg: float = m[0]
	var apoio: float = m[1]
	var lado: float = m[2]
	var s := t.get_size() * larg / t.get_size().x
	var cor := Color.WHITE if tem else Color(0.1, 0.07, 0.05, 0.3)
	_alvo.draw_texture_rect(t, Rect2(meio + lado - s.x / 2.0, y - s.y * apoio, s.x, s.y), false, Color(cor, cor.a * forca))


## distância entre duas armas no suporte: dois pares de ganchos
func _armas_passo() -> float:
	return SUP_PASSO * 2.0 * SUP_ESCALA


## linha dos ganchos da arma i, com a rolagem do momento
func _arma_y(i: int) -> float:
	return ARMAS_TOPO + SUP_LINHA0 * SUP_ESCALA + (i - _rol_vis) * _armas_passo()


## a janela por onde as armas e os nomes aparecem: da travessa de cima à de baixo do suporte
func _armas_janela() -> Rect2:
	var y0 := ARMAS_TOPO + SUP_TRAVESSA * SUP_ESCALA
	return Rect2(150, y0, 676, ARMAS_TOPO + SUP_ALTO * SUP_ESCALA - y0)


## seta de pincel (dois traços a partir da ponta); sentido -1 aponta para cima, 1 para baixo
func _seta(ponta: Vector2, sentido: float, cor: Color) -> void:
	_pincel(ponta, ponta + Vector2(-11, -9 * sentido), 4.5, cor)
	_pincel(ponta, ponta + Vector2(11, -9 * sentido), 4.5, cor)


func _desenhar_armas() -> void:
	var n: int = ARMAS.ORDEM.size()
	var sup := _pintura("suporte")
	var ts := sup.get_size()
	var e := SUP_ESCALA
	var larg := SUP_MONTANTE * 2.0 * e + SUP_VAO
	var x0 := ARMAS_MEIO - larg / 2.0
	var passo := _armas_passo()
	var jan := _armas_janela()
	# faixa da arma escolhida, por baixo de tudo, cortada na janela
	var faixa := Rect2(166, _arma_y(sel_arma) - passo * 0.4, 656, passo).intersection(jan)
	if faixa.size.y > 0.0:
		_tela.draw_rect(faixa, Color(VERMELHAO, 0.13))
	# o suporte: em cada pedaço de altura (o alto e o pé), os dois montantes inteiros e, entre eles,
	# o trecho do meio das travessas (um pedaço só da figura, sem esticar)
	var mont := SUP_MONTANTE * e
	var vao_fig := SUP_VAO / e
	var y := ARMAS_TOPO
	for p in [[0.0, SUP_ALTO], [SUP_PE, ts.y - SUP_PE]]:
		var h: float = p[1] * e
		_tela.draw_texture_rect_region(sup, Rect2(x0 + mont, y, SUP_VAO, h), Rect2((ts.x - vao_fig) / 2.0, p[0], vao_fig, p[1]))
		_tela.draw_texture_rect_region(sup, Rect2(x0, y, mont, h), Rect2(0, p[0], SUP_MONTANTE, p[1]))
		_tela.draw_texture_rect_region(sup, Rect2(x0 + mont + SUP_VAO, y, mont, h), Rect2(ts.x - SUP_MONTANTE, p[0], SUP_MONTANTE, p[1]))
		y += h
	# rolagem: trilho fino com a marca de onde a lista está, e uma seta de pincel de cada lado em que há mais
	if _rol_max() > 0:
		var xb := 838.0
		var tr := Rect2(xb, jan.position.y + 22.0, 2.0, jan.size.y - 44.0)
		_tela.draw_rect(tr, Color(SUMI, 0.16))
		var hm := tr.size.y * ARMAS_VISIVEIS / float(n)
		_tela.draw_rect(Rect2(xb - 1.5, tr.position.y + (tr.size.y - hm) * _rol_vis / _rol_max(), 5.0, hm), Color(SUMI, 0.6))
		if _rol > 0:
			_seta(Vector2(xb + 1.0, jan.position.y - 2.0), -1.0, SUMI)
		if _rol < _rol_max():
			_seta(Vector2(xb + 1.0, jan.end.y + 4.0), 1.0, SUMI)
	_desenhar_arma_escolhida()


## as armas no suporte e os nomes ao lado; desenhados na lista recortada, que rola
func _desenhar_lista() -> void:
	if aba != 0:
		return
	var jan := _armas_janela()
	_alvo = _lista
	_lista.draw_set_transform(-jan.position)
	var n: int = ARMAS.ORDEM.size()
	var passo := _armas_passo()
	var xn := ARMAS_NOMES
	# de baixo para cima, para o que pende de uma arma ficar por cima da arma de baixo
	for j in n:
		var i := n - 1 - j
		# fora das linhas à vista a arma some; só aparece (apagada) enquanto entra ou sai rolando
		var fora := maxf(_rol_vis - i, i - (_rol_vis + ARMAS_VISIVEIS - 1))
		if fora >= 1.0:
			continue
		var f := 1.0 - clampf(fora, 0.0, 1.0)
		var k: String = ARMAS.ORDEM[i]
		var tem: bool = Progresso.armas.has(k)
		var y := _arma_y(i)
		_arma_deitada(ARMAS_MEIO, y - 2.0, k, tem, f)
		var sumi := Color(SUMI, f)
		var fraco := Color(SUMI_FRACO, SUMI_FRACO.a * f)
		if tem:
			if Progresso.arma == k:
				# nó vermelho na arma que está com o Mukuro; tudo acima do traço da arma escolhida
				_txt(Vector2(xn, y - 8.0), ARMAS.ARMAS[k].nome, 20, sumi)
				_caber(_pintura("no"), Rect2(xn - 2, y - 5, 16, 20), Color(1, 1, 1, f))
				_txt(Vector2(xn + 20, y + 11.0), "em uso", 17, Color(VERMELHAO, f))
			else:
				_txt(Vector2(xn, y + 5.0), ARMAS.ARMAS[k].nome, 20, sumi)
		else:
			_txt(Vector2(xn, y + 5.0), "ainda não encontrada", 18, fraco)
		if i == sel_arma:
			_pincel(Vector2(xn, y + 26.0), Vector2(xn + 196, y + 26.0), 5.0, Color(VERMELHAO, f))
	_lista.draw_set_transform(Vector2.ZERO)
	_alvo = _tela


## a arma escolhida, à direita: grande e deitada, com o nome, o texto e os atributos
func _desenhar_arma_escolhida() -> void:
	var k: String = ARMAS.ORDEM[sel_arma]
	var a: Dictionary = ARMAS.ARMAS[k]
	var tem: bool = Progresso.armas.has(k)
	var x := 870.0
	var lx := 372.0
	_caber(_pintura("arma_" + k), Rect2(x, 166, lx, 150), Color.WHITE if tem else Color(0.1, 0.07, 0.05, 0.3))
	if not tem:
		_txt(Vector2(x, 362), "？？？", 32, SUMI_FRACO)
		_txt_linhas(Vector2(x, 400), "Ainda não encontrada.", 21, SUMI_FRACO, lx)
		return
	_txt(Vector2(x, 362), a.nome, 32, SUMI)
	if Progresso.arma == k:
		_txt(Vector2(x, 392), "Com o Mukuro", 20, VERMELHAO)
	else:
		_txt(Vector2(x, 392), "Guardada", 20, SUMI_FRACO)
	_txt_linhas(Vector2(x, 426), a.txt, 21, SUMI, lx, 3)
	# atributos: um traço de pincel por linha; o risco fino marca a katana (100%)
	var cem := 205.0
	var ya := 516.0
	var pa := 52.0
	_tela.draw_line(Vector2(x + cem, ya - 6), Vector2(x + cem, ya + 3 * pa + 48), Color(SUMI, 0.45), 1.5)
	_txt(Vector2(x + cem - 60, ya - 10), "katana", 17, SUMI_FRACO, 120, HORIZONTAL_ALIGNMENT_CENTER)
	for i in ATRIBUTOS.size():
		var v: float = a[ATRIBUTOS[i][0]]
		var y := ya + i * pa
		_txt(Vector2(x, y + 20), ATRIBUTOS[i][1], 20, SUMI)
		_txt(Vector2(x + lx - 126, y + 20), "%d%%" % roundi(v * 100.0), 20, SUMI, 126, HORIZONTAL_ALIGNMENT_RIGHT)
		_pincel(Vector2(x, y + 36), Vector2(x + cem * v, y + 36), 13.0, VERMELHAO if i == 3 else SUMI)
	_txt_linhas(Vector2(x, 736), "Desgaste do fio: quanto menor, mais a lâmina dura.", 17, SUMI_FRACO, lx, 2)


# ---------- 御守 amuletos ----------

## amuleto pintado (já vem com o cordão dele), pendurado pelo alto em p
func _amuleto_pendurado(p: Vector2, k: String, escala: float) -> void:
	var t := _pintura("amuleto_" + k)
	var s := t.get_size() * escala
	_tela.draw_texture_rect(t, Rect2(p.x - s.x / 2.0, p.y, s.x, s.y), false)


## amuleto pintado dentro de uma caixa; o que ainda não foi achado é uma silhueta apagada com "?"
func _amuleto_na_caixa(r: Rect2, k: String, tem: bool) -> void:
	if tem:
		_caber(_pintura("amuleto_" + k), r)
	else:
		_caber(_pintura("amuleto_" + k), r, Color(0.1, 0.07, 0.05, 0.2))
		_txt(Vector2(r.position.x, r.get_center().y + r.size.y * 0.28), "?", int(r.size.y * 0.36), Color(SUMI, 0.5), r.size.x, HORIZONTAL_ALIGNMENT_CENTER)


func _desenhar_amuletos() -> void:
	var chaves: Array = Progresso.AMULETOS.keys()
	# os que estão com o Mukuro pendem do cordão; nó sem amuleto é espaço vazio
	_txt(Vector2(172, 180), "Com o Mukuro: %d de %d" % [Progresso.usados.size(), Progresso.MAX_AMULETOS], 21, SUMI)
	# cordão pintado: 1456x90, reto a 46 px do alto, com os nós em 250, 729 e 1208
	var corda := _pintura("cordao")
	var ec := 728.0 / corda.get_size().x
	var xa := 172.0
	var yc := 196.0
	var nos := [250.0, 729.0, 1208.0]
	var ponta := _pintura("cordao_ponta")
	for i in Progresso.MAX_AMULETOS:
		var c := Vector2(xa + nos[i % nos.size()] * ec, yc + 46.0 * ec)
		if i < Progresso.usados.size() and Progresso.AMULETOS.has(Progresso.usados[i]):
			var k: String = Progresso.usados[i]
			_amuleto_pendurado(c + Vector2(0, 16), k, AMULETO_ESCALA)
			_txt(Vector2(c.x - 120, c.y + 190), Progresso.AMULETOS[k].nome, 19, SUMI, 240, HORIZONTAL_ALIGNMENT_CENTER)
		else:
			# nó sem amuleto: só a ponta solta do cordão
			var sp := ponta.get_size() * ec
			_tela.draw_texture_rect(ponta, Rect2(c.x - sp.x / 2.0, c.y + 19.0, sp.x, sp.y), false)
			_txt(Vector2(c.x - 120, c.y + 96), "vazio", 19, SUMI_FRACO, 240, HORIZONTAL_ALIGNMENT_CENTER)
	_tela.draw_texture_rect(corda, Rect2(xa, yc, 728.0, corda.get_size().y * ec), false)
	# todos os amuletos do jogo, em duas fileiras
	var gx := 176.0
	var gy := 458.0
	var passo := Vector2(106, 116)
	_txt(Vector2(172, 444), "Achados: %d de %d" % [Progresso.amuletos.size(), chaves.size()], 21, SUMI)
	_pincel(Vector2(400, 437), Vector2(900, 437), 4.0, Color(SUMI, 0.5))
	for i in chaves.size():
		var k: String = chaves[i]
		var r := Rect2(gx + (i % COLUNAS) * passo.x, gy + (i / COLUNAS) * passo.y, 96, 104)
		_amuleto_na_caixa(r.grow(-4), k, Progresso.amuletos.has(k))
		if i == sel_amuleto:
			_enso(r.get_center(), 52.0, VERMELHAO)
		if Progresso.usa(k):
			# no canto de cima, ao lado do cordãozinho, para não tapar a figura
			_selo(r.position + Vector2(82, 15), 22.0, "用")
	# o amuleto escolhido, à direita
	var k: String = chaves[sel_amuleto]
	var a: Dictionary = Progresso.AMULETOS[k]
	var tem: bool = Progresso.amuletos.has(k)
	var x := 938.0
	var larg := 300.0
	_tela.draw_line(Vector2(x - 16, 176), Vector2(x - 16, 690), Color(SUMI, 0.3), 1.5)
	if tem:
		_caber(_pintura("amuleto_" + k), Rect2(x, 170, larg, 150))
		_txt_linhas(Vector2(x, 350), a.nome, 26, SUMI, larg, 2)
		var y := 350.0 + (34.0 if _f.get_string_size(a.nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x > larg else 0.0)
		if Progresso.usa(k):
			_txt(Vector2(x, y + 32), "Com o Mukuro", 20, VERMELHAO)
		else:
			_txt(Vector2(x, y + 32), "Guardado", 20, SUMI_FRACO)
		_txt_linhas(Vector2(x, y + 70), a.efeito, 21, SUMI, larg, 6)
	else:
		_amuleto_na_caixa(Rect2(x, 170, larg, 150), k, false)
		_txt(Vector2(x, 350), "Ainda não encontrado", 24, SUMI_FRACO)
		_txt_linhas(Vector2(x, 388), "Os amuletos ficam em baús escondidos.", 21, SUMI_FRACO, larg, 3)
	if aviso_t <= 0.0:
		if na_lanterna():
			_txt(Vector2(172, 724), "Na lanterna: escolha quais amuletos o Mukuro leva (selo vermelho = em uso).", 20, SUMI)
		else:
			_txt(Vector2(172, 724), "Troque os amuletos descansando numa lanterna", 21, VERMELHAO)


# ---------- 持物 itens ----------

func _contar(prefixo: String) -> Array:
	var out := []
	for c in mapa.feito:
		if str(c).begins_with(prefixo):
			out.append(str(c))
	return out


## uma coisa na bandeja: figura, quantidade e nome
func _item(p: Vector2, tex: Texture2D, conta: String, nome: String) -> void:
	_caber(tex, Rect2(p, Vector2(64, 64)))
	_txt(p + Vector2(82, 30), conta, 30, Color("e8c877"))
	_txt(p + Vector2(82, 58), nome, 20, CREME)


func _desenhar_itens() -> void:
	# bandeja de laca pintada
	var b := Rect2(164, 166, 676, 400)
	_tela.draw_texture_rect(_pintura("bandeja"), Rect2(b.position + Vector2(5, 8), b.size), false, Color(0, 0, 0, 0.35))
	_tela.draw_texture_rect(_pintura("bandeja"), b, false)
	var itens := []
	itens.append([_pintura("item_onigiri"), "%d / %d" % [Progresso.onigiri, Progresso.ONIGIRI_MAX], "Onigiri"])
	if Progresso.tem_arco():
		itens.append([_pintura("item_flecha"), "%d / %d" % [Progresso.flechas, Progresso.flechas_max], "Flechas"])
	itens.append([_pintura("item_ouro"), str(mapa.prata / 100), "Ouro"])
	itens.append([_pintura("item_prata"), str(mapa.prata % 100), "Prata"])
	itens.append([_pintura("item_vida"), "%d / 4" % (Progresso.fragmentos.vida % 4), "Fragmentos de vida"])
	itens.append([_pintura("item_folego"), "%d / 4" % (Progresso.fragmentos.folego % 4), "Fragmentos de fôlego"])
	var chaves := _contar("chave_")
	itens.append([_pintura("item_chave"), str(chaves.size()), "Chaves"])
	itens.append([_pintura("item_jizo"), "%d / %d" % [_contar("jizo/").size(), JIZOS], "Jizō rezados"])
	for i in itens.size():
		var it: Array = itens[i]
		_item(b.position + Vector2(52 + (i % 2) * 300, 38 + (i / 2) * 82), it[0], it[1], it[2])
	# como o Mukuro está
	var mk := _mukuro()
	var ho := get_tree().get_first_node_in_group("hotaru")
	if mk != null:
		var linha := "Vida %d / %d    Fôlego %d    Fio %d%%" % [maxi(0, roundi(mk.vida)), roundi(mk.VIDA_MAX), roundi(mk.FOLEGO_MAX), roundi(mk.fio * 100.0)]
		if ho != null:
			linha += "    Hotaru aguenta %d golpes" % ho.VIDA_MAX
		_txt(Vector2(172, 628), linha, 21, SUMI)
	var conj: int = Progresso.fragmentos.vida / 4 + Progresso.fragmentos.folego / 4
	_txt(Vector2(172, 662), "4 fragmentos iguais aumentam o máximo em 25. Conjuntos completos: %d" % conj, 19, SUMI_FRACO)
	if not chaves.is_empty():
		var nomes := []
		for c in chaves:
			nomes.append("Chave d" + ("e " + c.substr(6) if c.substr(6) != "porto" else "o porto"))
		_txt_linhas(Vector2(172, 696), "Chaves: " + ", ".join(nomes), 19, SUMI, 640, 2)
	# à direita: poderes e golpes, escritos a pincel
	var x := 872.0
	var y := 196.0
	_txt(Vector2(x, y), "Poderes", 26, SUMI)
	_pincel(Vector2(x, y + 12), Vector2(x + 366, y + 12), 5.0, SUMI)
	y += 46.0
	for p in PODERES:
		if Progresso.poderes.get(p[0], false):
			_tela.draw_circle(Vector2(x + 8, y - 7), 5.0, VERMELHAO)
			_txt(Vector2(x + 26, y), p[1], 21, SUMI)
		else:
			_tela.draw_arc(Vector2(x + 8, y - 7), 5.0, 0, TAU, 16, Color(SUMI, 0.4), 1.5, true)
			_txt(Vector2(x + 26, y), "ainda não aprendido", 20, SUMI_FRACO)
		y += 32.0
	y += 30.0
	_txt(Vector2(x, y), "Golpes em uso", 26, SUMI)
	_pincel(Vector2(x, y + 12), Vector2(x + 366, y + 12), 5.0, SUMI)
	y += 46.0
	var golpes: Array = Progresso.equipados.duplicate()
	if Progresso.liberados.has("kaeshi"):
		golpes.append("kaeshi")
	if golpes.is_empty():
		_txt_linhas(Vector2(x, y), "Nenhum. O sensei da Vila ensina as técnicas.", 20, SUMI_FRACO, 366, 2)
	for k in golpes:
		var g: Dictionary = Progresso.ARVORE[k]
		_txt(Vector2(x, y), g.kj, 22, VERMELHAO)
		_txt(Vector2(x + 96, y), g.nome, 21, SUMI, 270)
		y += 32.0
	_txt_linhas(Vector2(x, 690), "Os golpes são trocados na lanterna.", 19, SUMI_FRACO, 366, 2)
