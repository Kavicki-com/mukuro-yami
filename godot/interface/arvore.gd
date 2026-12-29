extends CanvasLayer
## Árvore de habilidades: abre depois de descansar na lanterna. Mostra as técnicas dos dojos
## e os golpes de chefe; o Mukuro leva no máximo 2 equipados (regra do Jorge).
## No dojo a mesma tela vira o balcão do sensei (abrir_loja): J aprende a técnica pagando em ouro e prata.
## Desenho no estilo do inventário: folha de washi pintada (assets/interface/inv/papel.png), selo do jogo,
## moedas pintadas; os ramos, os selos das técnicas e os textos são feitos aqui, a pincel.

const BOTOES := preload("res://sistema/botoes.gd")
const INV := "res://assets/interface/inv/"

const PAPEL_CLARO := Color("f4ead2")
const SUMI := Color("1d1410")
const SUMI_FRACO := Color(0.11, 0.08, 0.06, 0.55)
const VERMELHAO := Color("b7282e")
const CREME := Color("efe2c4")
const JADE := Color("2f6e5e")
const ROXO := Color("2a1a33")

const PAINEL := Rect2(146, 10, 1244, 772)
# posição de cada golpe na grade (coluna, linha); a navegação anda por ela
const POS := {
	"tsubame": Vector2(0, 1), "sobe": Vector2(1, 0), "senko": Vector2(1, 2),
	"kabuto": Vector2(2, 0), "batto": Vector2(2, 2), "kaeshi": Vector2(2, 3),
	"kagero": Vector2(4, 0), "mukade": Vector2(4, 1), "ryuga": Vector2(4, 2), "oiwa": Vector2(4, 3),
}
const RAIO := 36.0               # selo de cada técnica
const LINHA0 := 196.0            # meio da 1ª linha de selos
const LINHA := 142.0             # distância entre as linhas
const COLUNA_CHEFES := 814.0     # x da coluna dos golpes de chefe (só na lanterna)
const LADO := 952.0              # x do painel da técnica escolhida
const LADO_LARG := 370.0

@onready var tela: Control = $Tela

var sel := "tsubame"
var aviso := ""
var aviso_t := 0.0
var loja := false
var _acabou_de_abrir := false     # o botão que abriu a tela não pode valer dentro dela
var _f: Font
var _tex := {}
var _hud_escondida := []          # a HUD some enquanto a folha está aberta (como no inventário)

signal fechou(aprendidas: Array)
var _aprendidas := []


func _ready() -> void:
	add_to_group("arvore")
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	# a letra do jogo, embutida (igual em qualquer computador)
	_f = preload("res://sistema/fonte.gd").tela()
	tela.draw.connect(_desenhar)


func abrir_loja() -> void:
	abrir()
	loja = true
	if Progresso.ARVORE[sel].tipo == "chefe":
		sel = "tsubame"


func abrir() -> void:
	loja = false
	_aprendidas = []
	_acabou_de_abrir = true
	visible = true
	aviso = ""
	aviso_t = 0.0
	_mostrar_hud()
	for h in get_tree().get_nodes_in_group("hud"):
		if h.visible:
			h.visible = false
			_hud_escondida.append(h)
	get_tree().paused = true
	Sons.cena("ui_abre")


## devolve a HUD que esta tela escondeu
func _mostrar_hud() -> void:
	for h in _hud_escondida:
		if is_instance_valid(h):
			h.visible = true
	_hud_escondida.clear()


func fechar() -> void:
	visible = false
	_mostrar_hud()
	Sons.cena("ui_fecha")
	# o botão que fechou a tela não pode virar esquiva ou golpe quando o jogo volta
	for i in 2:
		await get_tree().physics_frame
	if visible:
		# a tela foi aberta de novo durante a espera: quem despausa e avisa é o próximo fechar
		return
	get_tree().paused = false
	# a vida máxima dos dois depende dos amuletos (trocados no inventário)
	var mk := get_tree().get_first_node_in_group("mukuro")
	var ho := get_tree().get_first_node_in_group("hotaru")
	if mk != null:
		mk.aplicar_amuletos()
		mk.vida = minf(mk.vida, mk.VIDA_MAX)
	if ho != null:
		ho.vida = mini(ho.vida, ho.VIDA_MAX)
	Salvar.gravar()
	fechou.emit(_aprendidas)


func _process(dt: float) -> void:
	if not visible:
		return
	if _acabou_de_abrir:
		_acabou_de_abrir = false
		tela.queue_redraw()
		return
	aviso_t = maxf(0.0, aviso_t - dt)
	var dir := Vector2.ZERO
	if Input.is_action_just_pressed("ui_right") or Input.is_action_just_pressed("direita"):
		dir = Vector2.RIGHT
	elif Input.is_action_just_pressed("ui_left") or Input.is_action_just_pressed("esquerda"):
		dir = Vector2.LEFT
	elif Input.is_action_just_pressed("ui_up") or Input.is_action_just_pressed("cima"):
		dir = Vector2.UP
	elif Input.is_action_just_pressed("ui_down") or Input.is_action_just_pressed("baixo"):
		dir = Vector2.DOWN
	if dir != Vector2.ZERO:
		_mover(dir)
	if Input.is_action_just_pressed("golpe") or Input.is_action_just_pressed("ui_accept"):
		if loja:
			_comprar()
		else:
			aviso = Progresso.alternar(sel)
			aviso_t = 2.0 if aviso != "" else 0.0
			Sons.cena("ui_ok" if aviso == "" else "ui_nao")
	elif Input.is_action_just_pressed("esquiva") or Input.is_action_just_pressed("ui_cancel") or Input.is_action_just_pressed("usar"):
		fechar()
	tela.queue_redraw()


func _comprar() -> void:
	aviso = Progresso.aprender(sel)
	aviso_t = 3.0
	if aviso == "":
		_aprendidas.append(sel)
		aviso = "Aprendida: " + Progresso.ARVORE[sel].nome
		if Progresso.ARVORE[sel].tipo == "dojo" and not Progresso.equipados.has(sel):
			aviso += ". Você já usa 2 golpes: troque na lanterna"
		Sons.cena("ui_compra")
		Sons.tocar("iBell1", 0.45, 20)
	else:
		Sons.cena("ui_nao")


## vai para o golpe mais perto na direção apertada
func _mover(dir: Vector2) -> void:
	var p: Vector2 = POS[sel]
	var melhor := ""
	var md := INF
	for k in POS:
		if loja and Progresso.ARVORE[k].tipo == "chefe":
			continue
		var d: Vector2 = POS[k] - p
		if d.dot(dir) <= 0.0:
			continue
		var custo := d.dot(dir) + absf(d.dot(Vector2(dir.y, dir.x))) * 2.5
		if custo < md:
			md = custo
			melhor = k
	if melhor != "":
		sel = melhor
		Sons.cena("ui_move")


# ---------- desenho ----------

func _pintura(nome: String) -> Texture2D:
	if not _tex.has(nome):
		_tex[nome] = load(INV + nome + ".png")
	return _tex[nome]


## meio do selo de cada técnica. Na loja os golpes de chefe somem e os ramos do dojo se abrem mais.
func _centro(k: String) -> Vector2:
	var p: Vector2 = POS[k]
	var y := LINHA0 + p.y * LINHA
	if p.x >= 4.0:
		return Vector2(COLUNA_CHEFES, y)
	if loja:
		return Vector2(310.0 + p.x * 215.0, y)
	return Vector2(258.0 + p.x * 175.0, y)


func _txt(p: Vector2, s: String, tam: int, cor: Color, larg := -1.0, alinha := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	tela.draw_string(_f, p, s, alinha, larg, tam, cor)


func _larg(s: String, tam: int) -> float:
	return _f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x


## texto quebrado em linhas; devolve a altura que ocupou
func _txt_linhas(p: Vector2, s: String, tam: int, cor: Color, larg: float, linhas := 4) -> float:
	tela.draw_multiline_string(_f, p, s, HORIZONTAL_ALIGNMENT_LEFT, larg, tam, linhas, cor)
	return _f.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, larg, tam, linhas).y


## kanji no meio de um ponto
func _kanji(c: Vector2, l: String, tam: int, cor: Color) -> void:
	tela.draw_string(_f, c + Vector2(-_larg(l, tam) / 2.0, tam * 0.36), l, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)


## kanji um embaixo do outro; p é o meio do alto da coluna
func _kanji_em_pe(p: Vector2, s: String, tam: int, cor: Color) -> void:
	for i in s.length():
		var l := s[i]
		tela.draw_string(_f, p + Vector2(-_larg(l, tam) / 2.0, tam * 0.88 + i * tam * 1.08), l, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)


## traço de pincel de a até b: grosso no começo, afina e falha no fim (o mesmo do inventário)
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
	tela.draw_colored_polygon(cima, cor)
	var u := v.normalized()
	for i in 3:
		var d := n * (i - 1) * larg * 0.22
		tela.draw_line(b - u * larg * 1.2 + d, b + u * larg * (0.5 + 0.35 * i) + d, Color(cor, cor.a * 0.6), maxf(1.0, larg * 0.09), true)


## ramo: traço de pincel em curva, saindo e chegando deitado. Feito de pedaços lado a lado (sem se cobrirem),
## para a tinta fraca não escurecer nas emendas.
func _ramo(a: Vector2, b: Vector2, larg: float, cor: Color) -> void:
	var dx := (b.x - a.x) * 0.55
	var c0 := a + Vector2(dx, 0)
	var c1 := b - Vector2(dx, 0)
	var passos := 20
	var cima := PackedVector2Array()
	var baixo := PackedVector2Array()
	for i in passos + 1:
		var t := float(i) / passos
		var p := a.bezier_interpolate(c0, c1, b, t)
		var n := a.bezier_derivative(c0, c1, b, t).normalized().orthogonal()
		var g := larg * 0.5 * (0.6 + 0.4 * sin(minf(t * 4.0, 1.0) * PI * 0.5)) * (1.0 - pow(t, 3.0) * 0.55)
		var treme := sin(i * 12.9898 + a.y) * larg * 0.07
		cima.append(p + n * (g + treme))
		baixo.append(p - n * (g * 0.9 - treme))
	for i in passos:
		tela.draw_colored_polygon(PackedVector2Array([cima[i], cima[i + 1], baixo[i + 1], baixo[i]]), cor)
	if cor.a >= 0.99:
		tela.draw_polyline(cima, cor, 1.0, true)
		tela.draw_polyline(baixo, cor, 1.0, true)


## selo vermelho pequeno com um kanji (o 用 do que está em uso), igual ao do inventário
func _selo(c: Vector2, lado: float, kj: String) -> void:
	var r := Rect2(c - Vector2.ONE * lado / 2.0, Vector2.ONE * lado)
	tela.draw_rect(r, VERMELHAO)
	tela.draw_rect(r.grow(-lado * 0.09), Color(PAPEL_CLARO, 0.85), false, maxf(1.5, lado * 0.045))
	_kanji(c, kj, int(lado * 0.62), PAPEL_CLARO)


## volta de pincel (ensō)
func _enso(c: Vector2, r: float, cor: Color, larg := 5.0) -> void:
	tela.draw_arc(c, r, -PI * 0.42, PI * 1.38, 48, cor, larg, true)
	tela.draw_arc(c, r - larg * 0.4, -PI * 0.2, PI * 0.9, 32, cor, larg * 0.6, true)


## carimbo redondo cheio, com o filete claro por dentro
func _carimbo(c: Vector2, r: float, cor: Color) -> void:
	tela.draw_circle(c, r, cor, true, -1.0, true)
	tela.draw_arc(c, r * 0.86, 0.0, TAU, 48, Color(PAPEL_CLARO, 0.8), maxf(1.2, r * 0.045), true)


func _oitavado(c: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 9:
		pts.append(c + Vector2.from_angle(PI / 8.0 + i * PI / 4.0) * r)
	return pts


## carimbo de oito lados (golpe de chefe), com um filete por dentro
func _carimbo_chefe(c: Vector2, r: float, cor: Color, filete: Color) -> void:
	var pts := _oitavado(c, r)
	tela.draw_colored_polygon(pts.slice(0, 8), cor)
	if cor.a >= 0.99:
		tela.draw_polyline(pts, cor, 1.5, true)
	tela.draw_polyline(_oitavado(c, r * 0.84), filete, maxf(1.5, r * 0.05), true)


## largura de um preço escrito com as moedas pintadas (número + ouro, número + prata)
func _moedas_larg(v: int, tam: int) -> float:
	return _moedas(Vector2.ZERO, v, tam, SUMI, false)


## preço com as moedas pintadas; p é o começo da linha de base. Devolve a largura.
func _moedas(p: Vector2, v: int, tam: int, cor: Color, desenha := true) -> float:
	var x := 0.0
	var alt := tam * 1.15
	var partes := []
	if v / 100 > 0:
		partes.append([str(v / 100), "item_ouro"])
	if v % 100 > 0 or v / 100 == 0:
		partes.append([str(v % 100), "item_prata"])
	for i in partes.size():
		var n: String = partes[i][0]
		var t := _pintura(partes[i][1])
		if i > 0:
			x += tam * 0.5
		if desenha:
			_txt(p + Vector2(x, 0), n, tam, cor)
		x += _larg(n, tam) + tam * 0.18
		var w := alt * t.get_size().x / t.get_size().y
		if desenha:
			tela.draw_texture_rect(t, Rect2(p.x + x, p.y - alt * 0.84, w, alt), false)
		x += w
	return x


## como a técnica está: "uso", "livre" (sempre ativa), "aprendida", "pode", "cara", "presa" (falta o galho de antes)
## ou "chefe" (golpe de chefe ainda não vencido)
func _estado(k: String) -> String:
	var a: Dictionary = Progresso.ARVORE[k]
	if Progresso.liberados.has(k):
		if a.tipo == "livre":
			return "livre"
		return "uso" if Progresso.equipados.has(k) else "aprendida"
	if a.tipo == "chefe":
		return "chefe"
	if a.pai != "" and not Progresso.liberados.has(a.pai):
		return "presa"
	return "cara" if Mapa.prata < a.preco else "pode"


## golpe de chefe ainda não vencido: nem o nome, nem o kanji, nem o que ele faz aparecem
func _oculto(k: String) -> bool:
	return _estado(k) == "chefe"


## nome curto para escrever embaixo do selo (o golpe de chefe leva só o nome do chefe)
func _nome_curto(k: String) -> String:
	var a: Dictionary = Progresso.ARVORE[k]
	if _oculto(k):
		return "？？？"
	if a.tipo == "chefe" and a.nome.contains(" de "):
		return a.nome.get_slice(" de ", 1)
	return a.nome


func _desenhar() -> void:
	var tam := tela.get_viewport_rect().size
	tela.draw_rect(Rect2(Vector2.ZERO, tam), Color(0.02, 0.016, 0.04, 0.78))
	# folha de washi pintada, com a sombra dela por baixo
	var papel := _pintura("papel")
	tela.draw_texture_rect(papel, Rect2(PAINEL.position + Vector2(5, 8), PAINEL.size), false, Color(0, 0, 0, 0.45))
	tela.draw_texture_rect(papel, PAINEL, false)
	# título, com o traço e o selo do jogo
	var kj := "道場" if loja else "技"
	_txt(Vector2(218, 110), kj, 46, SUMI)
	_txt(Vector2(218 + _larg(kj, 46) + 18, 108), "Dojo: técnicas do sensei" if loja else "Técnicas", 32, SUMI)
	_pincel(Vector2(214, 128), Vector2(690.0 if loja else 600.0, 128), 9.0, SUMI)
	tela.draw_texture_rect(_pintura("selo"), Rect2(1262, 60, 62, 62), false)
	if not loja:
		# a coluna dos golpes de chefe, à parte
		var titulo := "Ōgi"          # 奥義: a técnica secreta de um mestre (nome escolhido pelo Jorge para os golpes de chefe)
		var lt := _larg("奥義", 30) + 10.0 + _larg(titulo, 21)
		var x0 := COLUNA_CHEFES - lt / 2.0
		_txt(Vector2(x0, 118), "奥義", 30, ROXO)
		_txt(Vector2(x0 + _larg("奥義", 30) + 10.0, 116), titulo, 21, SUMI)
		_txt(Vector2(COLUNA_CHEFES - 110, 140), "↓ + J, só 1 por vez", 16, SUMI_FRACO, 220, HORIZONTAL_ALIGNMENT_CENTER)
		tela.draw_line(Vector2(712, 160), Vector2(712, 716), Color(SUMI, 0.22), 1.5)
	# ramos: tinta cheia até a técnica aprendida, tinta fraca até a que falta
	for k in POS:
		var pai: String = Progresso.ARVORE[k].pai
		if pai != "":
			var a := _centro(pai) + Vector2(RAIO + 12.0, 0)
			var b := _centro(k) - Vector2(RAIO + 14.0, 0)
			_ramo(a, b, 9.0, SUMI if Progresso.liberados.has(k) else Color(SUMI, 0.28))
	for k in POS:
		if loja and Progresso.ARVORE[k].tipo == "chefe":
			continue
		_desenhar_no(k)
	_desenhar_escolhida()
	# embaixo da árvore: o aviso do momento ou, na lanterna, onde se aprende
	if aviso_t > 0.0 and aviso != "":
		_txt(Vector2(218, 746), aviso, 21, VERMELHAO, 700)
	elif not loja:
		_txt(Vector2(218, 746), "As técnicas são ensinadas no dojo da Vila, por ouro e prata.", 19, SUMI_FRACO)
	# rodapé, fora do papel
	var n := BOTOES.nomes()
	if not loja:
		_txt(Vector2(0, tam.y - 54), "Amuletos: saia desta tela e, ainda sentado, abra o inventário (I, Tab ou %s)" % n.menos, 19, CREME, tam.x, HORIZONTAL_ALIGNMENT_CENTER)
	_txt(Vector2(0, tam.y - 26), "Setas: escolher    J ou %s: %s    K, E ou %s: sair" % [n.direita, "aprender" if loja else "pôr / tirar", n.baixo], 20, CREME, tam.x, HORIZONTAL_ALIGNMENT_CENTER)


## o selo de uma técnica na árvore, com o nome e o estado embaixo
func _desenhar_no(k: String) -> void:
	var a: Dictionary = Progresso.ARVORE[k]
	var c := _centro(k)
	var est := _estado(k)
	var cor_kj := PAPEL_CLARO
	if a.tipo == "chefe":
		match est:
			"uso": _carimbo_chefe(c, RAIO + 3.0, VERMELHAO, Color(PAPEL_CLARO, 0.85))
			"aprendida": _carimbo_chefe(c, RAIO + 3.0, ROXO, VERMELHAO)
			_:
				_carimbo_chefe(c, RAIO + 3.0, Color(ROXO, 0.12), Color(ROXO, 0.25))
				cor_kj = Color(SUMI, 0.4)
		# os dois kanji do chefe, em pé
		if _oculto(k):
			_kanji(c, "？", 34, cor_kj)
		else:
			_kanji(c + Vector2(0, -14), a.kj[0], 26, cor_kj)
			_kanji(c + Vector2(0, 14), a.kj[1], 26, cor_kj)
	else:
		match est:
			"uso": _carimbo(c, RAIO, VERMELHAO)
			"aprendida": _carimbo(c, RAIO, SUMI)
			"livre":
				_carimbo(c, RAIO, SUMI)
				tela.draw_arc(c, RAIO + 5.0, 0.0, TAU, 48, JADE, 3.0, true)
			"pode", "cara":
				# volta de pincel vazia: dá para aprender
				_enso(c, RAIO - 3.0, SUMI, 6.0)
				cor_kj = SUMI
			_:
				# mancha desbotada: falta o galho de antes
				tela.draw_circle(c, RAIO, Color(SUMI, 0.1), true, -1.0, true)
				cor_kj = Color(SUMI, 0.38)
		_kanji(c, a.kj[0], 38, cor_kj)
	var escolhido := k == sel
	if escolhido:
		_enso(c, RAIO + 11.0, VERMELHAO, 5.5)
	if est == "uso":
		_selo(c + Vector2(RAIO * 0.82, -RAIO * 0.82), 22.0, "用")
	# nome e, embaixo dele, o estado ou o preço
	var apagado := est == "presa" or est == "chefe"
	_txt(Vector2(c.x - 110, c.y + RAIO + 28.0), _nome_curto(k), 18, SUMI_FRACO if apagado else SUMI, 220, HORIZONTAL_ALIGNMENT_CENTER)
	var ys := c.y + RAIO + 48.0
	match est:
		"uso": _txt(Vector2(c.x - 110, ys), "em uso", 17, VERMELHAO, 220, HORIZONTAL_ALIGNMENT_CENTER)
		"livre": _txt(Vector2(c.x - 110, ys), "sempre ativo", 17, JADE, 220, HORIZONTAL_ALIGNMENT_CENTER)
		"aprendida": _txt(Vector2(c.x - 110, ys), "aprendida", 17, SUMI_FRACO, 220, HORIZONTAL_ALIGNMENT_CENTER)
		"chefe": _txt(Vector2(c.x - 110, ys), "vença o chefe", 17, SUMI_FRACO, 220, HORIZONTAL_ALIGNMENT_CENTER)
		_:
			var cor := VERMELHAO if est == "cara" else (SUMI_FRACO if est == "presa" else SUMI)
			_moedas(Vector2(c.x - _moedas_larg(a.preco, 17) / 2.0, ys), a.preco, 17, cor)
	if escolhido:
		_pincel(Vector2(c.x - 58, ys + 8.0), Vector2(c.x + 62, ys + 8.0), 4.5, VERMELHAO)


## a técnica escolhida, à direita: o kanji inteiro em pé, nome, estado, preço, comando e descrição;
## embaixo, o que o Mukuro leva (lanterna) ou o dinheiro dele (dojo)
func _desenhar_escolhida() -> void:
	var a: Dictionary = Progresso.ARVORE[sel]
	var est := _estado(sel)
	if _oculto(sel):
		a = {"nome": "Golpe desconhecido", "kj": "？", "tipo": "chefe", "pai": "", "preco": 0, "como": "？？？", "desc": "Vença o chefe que guarda este golpe para herdá-lo."}
	var x := LADO
	var lx := LADO_LARG
	tela.draw_line(Vector2(x - 24, 150), Vector2(x - 24, 716), Color(SUMI, 0.3), 1.5)
	var sabe := Progresso.liberados.has(sel)
	_kanji_em_pe(Vector2(x + 34, 150), a.kj, 60, SUMI if sabe else SUMI_FRACO)
	var x2 := x + 88.0
	var l2 := lx - 88.0
	var y := 196.0
	y += _txt_linhas(Vector2(x2, y), a.nome, 28, SUMI, l2, 2) - 6.0
	var linha := ""
	var cor := SUMI_FRACO
	match est:
		"uso":
			linha = "Em uso"
			cor = VERMELHAO
		"livre":
			linha = "Sempre ativo"
			cor = JADE
		"aprendida": linha = "Aprendida"
		"chefe": linha = "Vença o chefe"
		"presa":
			linha = "Aprenda antes: " + Progresso.ARVORE[a.pai].nome
			cor = VERMELHAO
		"cara":
			linha = "Faltam " + Progresso.dinheiro(a.preco - Mapa.prata)
			cor = VERMELHAO
		"pode": linha = "Pronta para aprender" if loja else "Ainda não aprendida"
	y += _txt_linhas(Vector2(x2, y), linha, 20, cor, l2, 2) + 8.0
	if not sabe and a.preco > 0:
		_moedas(Vector2(x2, y + 4.0), a.preco, 26, VERMELHAO if est == "cara" else SUMI)
	# comando e descrição
	y = maxf(y + 44.0, 150.0 + a.kj.length() * 65.0 + 34.0)
	_txt(Vector2(x, y), "Comando", 17, SUMI_FRACO)
	y += 28.0
	y += _txt_linhas(Vector2(x, y), BOTOES.frase(a.como), 21, SUMI, lx, 3) + 6.0
	if a.has("desc"):
		_txt_linhas(Vector2(x, y), a.desc, 20, Color(SUMI, 0.82), lx, 5)
	_pincel(Vector2(x, 602), Vector2(x + lx, 602), 4.0, Color(SUMI, 0.5))
	if loja:
		_txt(Vector2(x, 640), "Você tem", 21, SUMI)
		_moedas(Vector2(x, 686), Mapa.prata, 32, SUMI)
		return
	_txt(Vector2(x, 640), "Em uso: %d de %d" % [Progresso.equipados.size(), Progresso.MAX_EQUIPADOS], 21, SUMI)
	for i in Progresso.MAX_EQUIPADOS:
		var c := Vector2(x + 16, 668.0 + i * 36.0)
		if i < Progresso.equipados.size() and Progresso.ARVORE.has(Progresso.equipados[i]):
			var g: Dictionary = Progresso.ARVORE[Progresso.equipados[i]]
			if g.tipo == "chefe":
				tela.draw_colored_polygon(_oitavado(c, 15.0).slice(0, 8), VERMELHAO)
			else:
				tela.draw_circle(c, 14.0, VERMELHAO, true, -1.0, true)
			_kanji(c, g.kj[0], 17, PAPEL_CLARO)
			_txt(Vector2(x + 42, c.y + 7.0), g.nome, 19, SUMI, lx - 42)
		else:
			tela.draw_arc(c, 13.0, 0.0, TAU, 32, Color(SUMI, 0.4), 1.5, true)
			_txt(Vector2(x + 42, c.y + 7.0), "vazio", 19, SUMI_FRACO)
