extends CanvasLayer
## Loja: uma folha de papel com a lista do que o vendedor tem, à esquerda, e o que está escolhido, à direita.
## Serve ao cartógrafo (地図屋: o mapa da região e a bolsa de onigiri maior) e ao ferreiro (鍛冶: a têmpera,
## que aumenta o dano base de todas as armas). Quem abre é o próprio vendedor (objetos/cartografo.gd e
## objetos/ferreiro.gd); o Mapa cria esta tela (Mapa/Loja), como o inventário e o mapa.
## Papel, selo e figuras são os pintados do inventário; o pincel e os textos são desenhados aqui.
## Preços em prata (100 = 1 ouro), tirados do HTML (MVCART e SHOP).

signal fechou(comprou: Array)

const BOTOES := preload("res://sistema/botoes.gd")
const PLANTA := preload("res://sistema/planta.gd")
const DIR := "res://assets/interface/"
const INV := "res://assets/interface/inv/"

const PAPEL_CLARO := Color("f4ead2")
const SUMI := Color("1d1410")
const SUMI_FRACO := Color(0.11, 0.08, 0.06, 0.55)
const VERMELHAO := Color("b7282e")
const CREME := Color("efe2c4")
const PAINEL := Rect2(161, 30, 1214, 764)

const VENDEDORES := {
	"cartografo": {"kj": "地図屋", "nome": "Cartógrafo"},
	"ferreiro": {"kj": "鍛冶", "nome": "Ferreiro"},
}
# mapa de cada região (MVCART do HTML)
const MAPA_PRECO := {"ky": 75, "bb": 75, "vi": 75, "ch": 75, "po": 150, "os": 150, "ko": 150, "on": 225, "iw": 225, "mi": 300, "fu": 300}
# o nome do mapa com o artigo certo ("Mapa da Estrada de Kyoto"); sem entrada aqui, "Mapa de <nome>"
const MAPA_DE := {"ky": "da Estrada de Kyoto", "bb": "do Bambuzal", "vi": "da Vila dos arrozais", "ch": "da Casa de chá", "po": "da Ponte da névoa"}
# bolsa de onigiri maior: [máximo novo, preço] (HTML: 4 em Osaka, 5 em Himeji, 6 em Miyajima; aqui todo
# cartógrafo vende a próxima)
const BOLSAS := [[4, 700], [5, 1100], [6, 1700]]
# têmpera do ferreiro, um preço por nível (a "espada reforçada" do HTML); o bônus está em Progresso.TEMPERA
const TEMPERA_PRECO := [1100, 2200, 3600]
const LINHA := 96.0               # altura de cada item da lista
const LISTA := Rect2(226, 236, 560, 480)

var mapa: Node
var quem := "cartografo"
var regiao := ""                 # id da região do cartógrafo ("" fora do mapa: não há mapa para vender)
var niveis := 3                  # até que nível de têmpera este ferreiro faz
var sel := 0
var aviso := ""
var aviso_t := 0.0
var aviso_bom := false
var _itens: Array = []
var _comprou: Array = []
var _fechando := false
var _eixo := Vector2.ZERO
var _tela: Control
var _f: Font
var _tex := {}
var _hud_escondida := []


func _init() -> void:
	name = "Loja"


func _ready() -> void:
	if mapa == null:
		mapa = get_parent()
	layer = 32
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tela = Control.new()
	_tela.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tela)
	_tela.draw.connect(_desenhar)
	_f = preload("res://sistema/fonte.gd").tela()   # a letra do jogo, embutida


func _figura(caminho: String) -> Texture2D:
	if not _tex.has(caminho):
		_tex[caminho] = load(caminho)
	return _tex[caminho]


func _mukuro() -> Node:
	return get_tree().get_first_node_in_group("mukuro")


# ---------- o que está à venda ----------

## a lista do vendedor, refeita a cada compra. Cada item: id, fig, nome, preco, desc, efeito,
## comprado e trava (por que ainda não dá para comprar; "" = dá)
func itens() -> Array:
	var out: Array = []
	if quem == "cartografo":
		if MAPA_PRECO.has(regiao):
			var nome_reg := regiao
			for r in PLANTA.REGIOES:
				if r.id == regiao:
					nome_reg = r.nome
			out.append({"id": "mapa_" + regiao, "fig": DIR + "ui_ic_mapa.webp", "nome": "Mapa " + str(MAPA_DE.get(regiao, "de " + nome_reg)), "preco": MAPA_PRECO[regiao],
				"desc": "A forma da região no mapa: todas as salas, com a lanterna e as lojas. As secretas não aparecem.",
				"efeito": "Aperte M ou R3 para ver o mapa.", "comprado": mapa.feito.has("mapa_" + regiao), "trava": ""})
		for i in BOLSAS.size():
			var n: int = BOLSAS[i][0]
			out.append({"id": "bolsa_%d" % n, "fig": DIR + "ui_ic_bolsa.webp", "nome": "Bolsa de %d onigiri" % n, "preco": BOLSAS[i][1],
				"desc": "+1 onigiri máximo (teto 6). A lanterna enche a bolsa inteira.",
				"efeito": "Onigiri máximo: %d → %d. Vem com 1 onigiri." % [n - 1, n], "marca": str(n),
				"comprado": Progresso.onigiri_max >= n,
				"trava": "" if Progresso.onigiri_max >= n - 1 else "Compre antes a bolsa de %d onigiri" % (n - 1)})
	else:
		for i in TEMPERA_PRECO.size():
			var n := i + 1
			var pct := roundi(float(Progresso.TEMPERA[n]) * 100.0)
			var trava := ""
			if n > niveis:
				trava = "Só o ferreiro de Fukuoka faz esta têmpera"
			elif Progresso.tempera < n - 1:
				trava = "Faça antes a têmpera nível %d" % (n - 1)
			out.append({"id": "tempera_%d" % n, "fig": INV + "arma_katana.png", "fig_lista": DIR + "ui_ic_espadas.webp", "nome": "Têmpera nível %d" % n, "preco": TEMPERA_PRECO[i],
				"desc": "O ferreiro refaz o aço. Aumenta o dano base de todas as armas, para sempre. Os golpes de chefe (↓ + J) não mudam.",
				"efeito": "Dano +%d%%%s. Corte da katana: 20 → %d." % [pct, "" if n == 1 else " no total", roundi(20.0 * (1.0 + float(Progresso.TEMPERA[n])))],
				"marca": str(n), "comprado": Progresso.tempera >= n, "trava": trava})
	return out


## por que não dá para comprar agora ("" = dá)
func falta(it: Dictionary) -> String:
	if it.comprado:
		return "Você já tem isto"
	if it.trava != "":
		return it.trava
	if mapa.prata < int(it.preco):
		return "Faltam " + Progresso.dinheiro(int(it.preco) - mapa.prata)
	return ""


## paga e leva. Devolve o aviso de recusa, ou "" se comprou.
func comprar(it: Dictionary) -> String:
	# confere pelo estado de agora, não pelo dicionário recebido (que pode ser de antes de outra compra)
	for novo in itens():
		if novo.id == it.id:
			it = novo
	var f := falta(it)
	if f != "":
		return f
	mapa.prata -= int(it.preco)
	var id: String = it.id
	if id.begins_with("mapa_"):
		mapa.feito[id] = true
	elif id.begins_with("bolsa_"):
		Progresso.onigiri_max = int(id.trim_prefix("bolsa_"))
		Progresso.onigiri = mini(Progresso.onigiri_max, Progresso.onigiri + 1)
	elif id.begins_with("tempera_"):
		Progresso.tempera = int(id.trim_prefix("tempera_"))
	_comprou.append(id)
	return ""


func _aviso_de_compra(it: Dictionary) -> String:
	var id: String = it.id
	if id.begins_with("mapa_"):
		return it.nome + " comprado. Aperte M ou R3."
	if id.begins_with("bolsa_"):
		return "Onigiri máximo: %d" % Progresso.onigiri_max
	return "Têmpera nível %d: dano +%d%%" % [Progresso.tempera, roundi((Progresso.dano_ferreiro() - 1.0) * 100.0)]


# ---------- abrir e fechar ----------

func pode_abrir() -> bool:
	if visible or _fechando or get_tree().paused or mapa.trocando:
		return false
	var mk := _mukuro()
	return mk != null and not mk.morto


## vendedor: "cartografo" ou "ferreiro". ate_nivel: até que têmpera este ferreiro faz.
func abrir(vendedor: String, ate_nivel := 3) -> bool:
	if not pode_abrir() or not VENDEDORES.has(vendedor):
		return false
	quem = vendedor
	niveis = ate_nivel
	var s: String = mapa.sala()
	regiao = PLANTA.REGIOES[PLANTA.SALAS[s].r].id if PLANTA.SALAS.has(s) else ""
	_comprou = []
	_itens = itens()
	# começa no primeiro item que ainda falta
	sel = 0
	for i in _itens.size():
		if not _itens[i].comprado:
			sel = i
			break
	aviso_t = 0.0
	visible = true
	_hud_escondida.clear()
	for h in get_tree().get_nodes_in_group("hud"):
		if h.visible:
			h.visible = false
			_hud_escondida.append(h)
	get_tree().paused = true
	Sons.tocar("kCloth1", 0.35, 40, 1.1)
	_tela.queue_redraw()
	return true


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
	# o ↑ que abriu a loja também é pulo: o pulo guardado antes da pausa não pode sair agora
	var mk := _mukuro()
	if mk != null:
		mk.buf = 0.0
		mk._apertos.clear()
	get_tree().paused = false
	_fechando = false
	if not _comprou.is_empty():
		Salvar.gravar()
	fechou.emit(_comprou)


func _process(dt: float) -> void:
	if visible and aviso_t > 0.0:
		aviso_t = maxf(0.0, aviso_t - dt)
		if aviso_t == 0.0:
			_tela.queue_redraw()


# ---------- comandos (lidos direto, como no inventário: o botão da direita confirma, o de baixo volta) ----------

func _comando(e: InputEvent) -> String:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_ESCAPE, KEY_K, KEY_BACKSPACE: return "fecha"
			KEY_J, KEY_X, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE: return "ok"
			KEY_UP, KEY_W: return "cima"
			KEY_DOWN, KEY_S: return "baixo"
	elif e is InputEventJoypadButton and e.pressed:
		match e.button_index:
			JOY_BUTTON_A, JOY_BUTTON_START: return "fecha"
			JOY_BUTTON_B, JOY_BUTTON_X: return "ok"
			JOY_BUTTON_DPAD_UP: return "cima"
			JOY_BUTTON_DPAD_DOWN: return "baixo"
	elif e is InputEventJoypadMotion and e.axis == JOY_AXIS_LEFT_Y:
		# o analógico conta uma vez por empurrão; é seguido também com a tela fechada
		var antes := _eixo.y
		var agora := 0.0 if absf(e.axis_value) < 0.35 else (signf(e.axis_value) if absf(e.axis_value) > 0.6 else antes)
		_eixo.y = agora
		if visible and agora != 0.0 and agora != antes:
			return "baixo" if agora > 0.0 else "cima"
	return ""


func _input(e: InputEvent) -> void:
	if not visible:
		_comando(e)      # só para acompanhar o analógico
		return
	# com a loja aberta nenhuma tecla ou botão passa para as outras telas (pausa, inventário, mapa)
	if e is InputEventKey or e is InputEventJoypadButton:
		get_viewport().set_input_as_handled()
	var c := _comando(e)
	match c:
		"fecha":
			fechar()
			return
		"ok":
			_confirmar()
		"cima", "baixo":
			if _itens.size() > 1:
				sel = posmod(sel + (1 if c == "baixo" else -1), _itens.size())
				aviso_t = 0.0
				Sons.tocar("kCloth1", 0.2, 60, 1.4)
		_:
			return
	_tela.queue_redraw()


func _confirmar() -> void:
	if _itens.is_empty():
		return
	var it: Dictionary = _itens[sel]
	var recusa := comprar(it)
	if recusa != "":
		_avisar(recusa, false)
		Sons.tocar("impSoft", 0.45, 40, 1.2)
		return
	Sons.tocar("kCoins", 0.5, 40)
	if quem == "ferreiro":
		Sons.variacao("iMetH", 3, 0.6, 40)
	else:
		Sons.tocar("iBell1", 0.45, 20)
	_avisar(_aviso_de_compra(it), true)
	_itens = itens()


func _avisar(txt: String, bom: bool) -> void:
	aviso = txt
	aviso_bom = bom
	aviso_t = 4.0


# ---------- pincel, selo e letras (como no inventário) ----------

func _txt(p: Vector2, s: String, tam: int, cor: Color, larg := -1.0, alinha := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	_tela.draw_string(_f, p, s, alinha, larg, tam, cor)


func _txt_linhas(p: Vector2, s: String, tam: int, cor: Color, larg: float, linhas := 4) -> void:
	_tela.draw_multiline_string(_f, p, s, HORIZONTAL_ALIGNMENT_LEFT, larg, tam, linhas, cor)


func _larg(s: String, tam: int) -> float:
	return _f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x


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
	var u := v.normalized()
	for i in 3:
		var d := n * (i - 1) * larg * 0.22
		_tela.draw_line(b - u * larg * 1.2 + d, b + u * larg * (0.5 + 0.35 * i) + d, Color(cor, cor.a * 0.6), maxf(1.0, larg * 0.09), true)


## selo vermelho pequeno com um kanji (済 = pago)
func _selo(c: Vector2, lado: float, kj: String) -> void:
	var r := Rect2(c - Vector2.ONE * lado / 2.0, Vector2.ONE * lado)
	_tela.draw_rect(r, VERMELHAO)
	_tela.draw_rect(r.grow(-lado * 0.09), Color(PAPEL_CLARO, 0.85), false, maxf(1.5, lado * 0.045))
	var tam := int(lado * 0.62)
	_tela.draw_string(_f, c + Vector2(-_larg(kj, tam) / 2.0, tam * 0.36), kj, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, PAPEL_CLARO)


## figura inteira dentro de uma caixa, sem esticar; devolve onde ela ficou
func _caber(tex: Texture2D, r: Rect2, cor := Color.WHITE) -> Rect2:
	var s := tex.get_size()
	var e := minf(r.size.x / s.x, r.size.y / s.y)
	var d := Rect2(r.position + (r.size - s * e) / 2.0, s * e)
	_tela.draw_texture_rect(tex, d, false, cor)
	return d


## a figura do item (na lista, a pequena, se houver); a bolsa e a têmpera levam o número do nível num
## círculo de tinta, no canto de baixo da figura
func _figura_do_item(it: Dictionary, r: Rect2, apagada: bool, na_lista := false) -> void:
	var fig: String = it.get("fig_lista", it.fig) if na_lista else it.fig
	var d := _caber(_figura(fig), r, Color(1, 1, 1, 0.4) if apagada else Color.WHITE)
	if it.has("marca"):
		var raio := clampf(r.size.y * 0.2, 13.0, 26.0)
		var c := Vector2(minf(d.end.x, r.end.x - raio), maxf(d.end.y, r.get_center().y + raio) - raio * 0.6)
		var tam := int(raio * 1.25)
		_tela.draw_circle(c, raio, Color(SUMI, 0.45 if apagada else 0.92))
		_tela.draw_string(_f, c + Vector2(-_larg(it.marca, tam) / 2.0, tam * 0.35), it.marca, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, PAPEL_CLARO)


# ---------- desenho ----------

func _desenhar() -> void:
	var tam := _tela.get_viewport_rect().size
	_tela.draw_rect(Rect2(Vector2.ZERO, tam), Color(0.02, 0.016, 0.04, 0.78))
	var papel := _figura(INV + "papel.png")
	_tela.draw_texture_rect(papel, Rect2(PAINEL.position + Vector2(5, 8), PAINEL.size), false, Color(0, 0, 0, 0.45))
	_tela.draw_texture_rect(papel, PAINEL, false)
	# título: kanji, leitura, traço e selo
	var v: Dictionary = VENDEDORES[quem]
	var x0 := PAINEL.position.x + 72.0
	_txt(Vector2(x0, 128), v.kj, 46, SUMI)
	_txt(Vector2(x0 + _larg(v.kj, 46) + 16.0, 126), v.nome, 32, SUMI)
	_pincel(Vector2(x0 - 4, 146), Vector2(x0 + 472, 146), 9.0, SUMI)
	_tela.draw_texture_rect(_figura(INV + "selo.png"), Rect2(PAINEL.end.x - 128, 82, 62, 62), false)
	_desenhar_bolso()
	_txt(Vector2(x0, 196), _linha_do_vendedor(), 21, SUMI_FRACO)
	_desenhar_lista()
	if not _itens.is_empty():
		_desenhar_escolhido(_itens[sel])
	if aviso_t > 0.0:
		_txt(Vector2(x0, 752), aviso, 23, SUMI if aviso_bom else VERMELHAO)
	var n := BOTOES.nomes()
	_txt(Vector2(0, tam.y - 28), "↑ ↓: escolher    J ou %s: comprar    K ou %s: sair" % [n.direita, n.baixo], 20, CREME, tam.x, HORIZONTAL_ALIGNMENT_CENTER)


## o que o Mukuro tem: ouro e prata, sempre à vista, ao lado do selo
func _desenhar_bolso() -> void:
	var x := PAINEL.end.x - 500.0
	_txt(Vector2(x, 122), "Você tem", 20, SUMI_FRACO)
	x += _larg("Você tem", 20) + 16.0
	for par in [["item_ouro", mapa.prata / 100, "ouro"], ["item_prata", mapa.prata % 100, "prata"]]:
		_caber(_figura(INV + par[0] + ".png"), Rect2(x, 90, 42, 42))
		var s := str(par[1])
		_txt(Vector2(x + 48, 124), s, 30, SUMI)
		_txt(Vector2(x + 54 + _larg(s, 30), 124), par[2], 18, SUMI_FRACO)
		x += 54.0 + _larg(s, 30) + _larg(par[2], 18) + 22.0


func _linha_do_vendedor() -> String:
	if quem == "ferreiro":
		if Progresso.tempera <= 0:
			return "Sua lâmina ainda não foi temperada."
		return "Têmpera nível %d: dano +%d%% em todas as armas." % [Progresso.tempera, roundi((Progresso.dano_ferreiro() - 1.0) * 100.0)]
	return "Onigiri: %d de %d." % [Progresso.onigiri, Progresso.onigiri_max]


func _desenhar_lista() -> void:
	for i in _itens.size():
		var it: Dictionary = _itens[i]
		var y := LISTA.position.y + i * LINHA
		var caro: bool = not it.comprado and (it.trava != "" or mapa.prata < int(it.preco))
		if i == sel:
			_tela.draw_rect(Rect2(LISTA.position.x - 14, y + 2, LISTA.size.x + 28, LINHA - 10), Color(VERMELHAO, 0.13))
			_pincel(Vector2(LISTA.position.x + 92, y + LINHA - 14), Vector2(LISTA.end.x, y + LINHA - 14), 5.0, VERMELHAO)
		_figura_do_item(it, Rect2(LISTA.position.x, y + 8, 76, 68), it.trava != "" and not it.comprado, true)
		var cor_nome := SUMI_FRACO if it.trava != "" and not it.comprado else SUMI
		_txt(Vector2(LISTA.position.x + 92, y + 38), it.nome, 24, cor_nome)
		if it.comprado:
			# já é do Mukuro: selo de pago, sem preço
			_selo(Vector2(LISTA.end.x - 22, y + 36), 34.0, "済")
			_txt(Vector2(LISTA.position.x + 92, y + 66), "Comprado", 19, VERMELHAO)
		else:
			_txt(Vector2(LISTA.position.x + 92, y + 66), Progresso.dinheiro(int(it.preco)), 21, SUMI_FRACO if caro else SUMI)
			if it.trava != "":
				_txt(Vector2(LISTA.end.x - 200, y + 66), "ainda não", 19, SUMI_FRACO, 200, HORIZONTAL_ALIGNMENT_RIGHT)
			elif caro:
				_txt(Vector2(LISTA.end.x - 200, y + 66), "caro demais", 19, SUMI_FRACO, 200, HORIZONTAL_ALIGNMENT_RIGHT)


## o item escolhido, à direita: figura grande, nome, preço, o que é e o que muda em números
func _desenhar_escolhido(it: Dictionary) -> void:
	var x := 846.0
	var larg := 450.0
	_tela.draw_line(Vector2(x - 26, 232), Vector2(x - 26, 716), Color(SUMI, 0.3), 1.5)
	_figura_do_item(it, Rect2(x, 232, larg, 150), false)
	_txt(Vector2(x, 426), it.nome, 30, SUMI)
	if it.comprado:
		_txt(Vector2(x, 458), "Comprado", 21, VERMELHAO)
	else:
		var caro: bool = it.trava != "" or mapa.prata < int(it.preco)
		_txt(Vector2(x, 458), Progresso.dinheiro(int(it.preco)), 22, SUMI_FRACO if caro else SUMI)
	_txt_linhas(Vector2(x, 500), it.desc, 21, SUMI, larg, 4)
	_pincel(Vector2(x, 606), Vector2(x + larg, 606), 4.0, Color(SUMI, 0.5))
	_txt_linhas(Vector2(x, 640), it.efeito, 22, VERMELHAO.darkened(0.15), larg, 3)
	if not it.comprado and it.trava != "":
		_txt_linhas(Vector2(x, 706), it.trava + ".", 19, SUMI_FRACO, larg, 2)
