extends CanvasLayer
## HUD no estilo do inventário: tira de papel washi com a vida (traço vermelhão) e o fôlego (traço índigo),
## chamas do especial, luzes da Hotaru, a arma com o fio, selos dos golpes, amuletos e, no canto direito,
## onigiri, ouro, prata e flechas. As figuras são as pintadas do inventário (assets/interface/inv) e a tira
## de papel recortada do papel dele (assets/interface/hud); traços, chamas, luzes e selos são feitos aqui.

const FONTES := preload("res://sistema/fonte.gd")   # a letra do jogo
const BOTOES := preload("res://sistema/botoes.gd")
const INV := "res://assets/interface/inv/"
const HUD := "res://assets/interface/hud/"
const PAPEL_CLARO := Color("f4ead2")
const SUMI := Color("1d1410")
const VERMELHAO := Color("b7282e")
const VERMELHAO_VIVO := Color("e8483a")   # o vermelhão fora do papel, para aparecer em fundo escuro
const CREME := Color("efe2c4")
const INDIGO := Color("3d5a80")
const ROXO_SUMI := Color("2a1a33")
const AMBAR := Color("ffb347")
const LILAS := Color("b48cff")
const VERDE := Color("c9ff8a")
const MARGEM := Vector2(20, 14)

@onready var painel: Control = $Painel
@onready var msg: Label = $Mensagem

var _msg_t := 0.0
var _vida_vista := 100.0
var _vida_pronta := false   # a tira começa na vida que o Mukuro traz, sem rastro de dano que não houve
var _f: Font
var _tex := {}


func _ready() -> void:
	add_to_group("hud")
	msg.visible = false
	_f = FONTES.tela()
	msg.add_theme_font_override("font", _f)
	painel.draw.connect(_desenhar)


func mensagem(txt: String, tempo: float) -> void:
	msg.add_theme_font_override("font", FONTES.tela())
	msg.text = txt
	msg.visible = true
	_msg_t = tempo


## nome da sala, no alto da tela, na primeira visita
func titulo(txt: String) -> void:
	var l := Label.new()
	l.text = txt
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	l.offset_top = 70.0
	l.add_theme_font_override("font", FONTES.tela())
	l.add_theme_font_size_override("font_size", 30)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 10)
	l.modulate.a = 0.0
	add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "modulate:a", 1.0, 0.4)
	tw.tween_interval(1.8)
	tw.tween_property(l, "modulate:a", 0.0, 0.6)
	tw.tween_callback(l.queue_free)


## arma nova (Progresso.ganhar_arma): faixa no meio da tela com o kanji, o nome e o que a arma faz
func arma_nova(kj: String, nome: String, txt: String) -> void:
	var caixa := VBoxContainer.new()
	caixa.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	caixa.offset_top = 150.0
	caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caixa.add_theme_constant_override("separation", 2)
	for linha in [["Nova arma", 26, Color("e9dfc8")], [kj, 96, Color("ffd36b")], [nome, 46, Color("ffd36b")], [txt, 24, Color("e9dfc8")],
			[_dica_arma(), 18, Color(0.86, 0.8, 0.68)]]:
		if linha[0] == "":
			continue
		var l := Label.new()
		l.text = linha[0]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_override("font", FONTES.tela())
		l.add_theme_font_size_override("font_size", linha[1])
		l.add_theme_color_override("font_color", linha[2])
		l.add_theme_color_override("font_outline_color", Color.BLACK)
		l.add_theme_constant_override("outline_size", 10)
		caixa.add_child(l)
	caixa.modulate.a = 0.0
	add_child(caixa)
	var tw := caixa.create_tween()
	tw.tween_property(caixa, "modulate:a", 1.0, 0.35)
	tw.tween_interval(4.6)
	tw.tween_property(caixa, "modulate:a", 0.0, 0.8)
	tw.tween_callback(caixa.queue_free)


## teclas da faixa de arma nova; com controle ligado, também o botão que abre a bolsa (F3 não tem botão)
func _dica_arma() -> String:
	var bolsa := "I"
	if not Input.get_connected_joypads().is_empty():
		bolsa = "%s · I" % BOTOES.nomes().menos
	return "%s: abrir a bolsa para empunhar   ·   F3: trocar de arma" % bolsa


## cada sala cria um HUD novo: na primeira vez que acha o Mukuro, o resto da vida já começa igual à vida dele
func _acertar_vida(mk: Node) -> void:
	if not _vida_pronta:
		_vida_pronta = true
		_vida_vista = mk.vida


func _process(dt: float) -> void:
	if _msg_t > 0.0:
		_msg_t -= dt
		if _msg_t <= 0.0:
			msg.visible = false
	var mk := get_tree().get_first_node_in_group("mukuro")
	if mk != null:
		_acertar_vida(mk)
		_vida_vista = move_toward(_vida_vista, mk.vida, dt * 60.0)
	painel.queue_redraw()


func _desenhar() -> void:
	var mk := get_tree().get_first_node_in_group("mukuro")
	var ho := get_tree().get_first_node_in_group("hotaru")
	if mk == null:
		return
	_acertar_vida(mk)
	var agora := Time.get_ticks_msec() / 1000.0
	var x := MARGEM.x
	var y := MARGEM.y
	_desenhar_vida(mk, x, y, agora)
	_desenhar_almas(mk, ho, x + 6.0, y + 52.0, agora)
	_desenhar_cinto(mk, x, y + 94.0, agora)
	_desenhar_contadores(painel.size.x - MARGEM.x, y)


# ---------- peças ----------

func _figura(caminho: String) -> Texture2D:
	if not _tex.has(caminho):
		_tex[caminho] = load(caminho) if ResourceLoader.exists(caminho) else null
	return _tex[caminho]


## figura inteira dentro de uma caixa, sem esticar, com uma sombra curta para não sumir em fundo claro ou escuro
func _caber(tex: Texture2D, r: Rect2, ancora := Vector2(0.5, 0.5), cor := Color.WHITE) -> Rect2:
	if tex == null:
		return Rect2(r.position, Vector2.ZERO)
	var s := tex.get_size()
	var e := minf(r.size.x / s.x, r.size.y / s.y)
	var d := Rect2(r.position + (r.size - s * e) * ancora, s * e)
	painel.draw_texture_rect(tex, Rect2(d.position + Vector2(1.5, 2.5), d.size), false, Color(0, 0, 0, 0.5 * cor.a))
	painel.draw_texture_rect(tex, d, false, cor)
	return d


## texto com contorno de tinta sumi; devolve a largura
func _txt(p: Vector2, s: String, tam: int, cor: Color) -> float:
	painel.draw_string_outline(_f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 6, Color(SUMI, 0.9 * cor.a))
	painel.draw_string(_f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)
	return _f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x


## traço de pincel deitado, de x até x + comp * parte: cabeça cheia à esquerda, beiradas irregulares e ponta
## seca à direita. O desenho é o do traço inteiro (comp); "parte" só corta onde ele para, como uma barra.
func _traco(x: float, y: float, comp: float, parte: float, larg: float, cor: Color) -> void:
	var fim := comp * clampf(parte, 0.0, 1.0)
	if fim < 1.0:
		return
	var n := maxi(2, ceili(fim / 5.0))
	var antes_c := Vector2.ZERO
	var antes_b := Vector2.ZERO
	for i in n + 1:
		var px := fim * i / n
		var t := px / comp
		# engrossa logo no começo e afina no último décimo do traço inteiro
		var g := larg * 0.5 * (0.6 + 0.4 * minf(px / (larg * 0.6), 1.0)) * (1.0 - 0.6 * pow(clampf((t - 0.9) / 0.1, 0.0, 1.0), 2.0))
		# o corte da barra termina em bisel, não em parede reta
		g *= 0.45 + 0.55 * minf((fim - px) / 4.0, 1.0)
		var c := Vector2(x + px, y - g - sin(px * 0.13 + larg) * larg * 0.05 - sin(px * 0.037) * larg * 0.04)
		var b := Vector2(x + px + 1.5, y + g * 0.9 + sin(px * 0.09 + 2.0) * larg * 0.06)
		if i > 0:
			painel.draw_primitive(PackedVector2Array([antes_c, c, b, antes_b]), PackedColorArray([cor, cor, cor, cor]), PackedVector2Array())
		antes_c = c
		antes_b = b


# ---------- vida e fôlego ----------

## tira de papel washi com dois traços: a vida em vermelhão (com o resto que cai devagar) e o fôlego em índigo
func _desenhar_vida(mk: Node, x: float, y: float, agora: float) -> void:
	# o traço cresce com a vida máxima e com o fôlego máximo
	# (2,4 px por ponto até 100 e 1,2 daí em diante: a vida máxima do jogo, 250, dá os 420 do teto)
	var comp := clampf(minf(mk.VIDA_MAX, 100.0) * 2.4 + maxf(mk.VIDA_MAX - 100.0, 0.0) * 1.2, 120.0, 420.0)
	var comp_f := clampf(mk.FOLEGO_MAX * 2.0, 100.0, 420.0)
	var papel := _figura(HUD + "hud_faixa.webp")
	var larg := maxf(comp, comp_f) + 40.0
	if papel != null:
		# as duas pontas rasgadas inteiras; só o miolo encolhe ou estica
		var s := papel.get_size()
		var ponta := 40.0
		for d: Vector2 in [Vector2(2, 3), Vector2.ZERO]:
			var cor := Color(0, 0, 0, 0.45) if d != Vector2.ZERO else Color.WHITE
			var o := Vector2(x, y) + d
			painel.draw_texture_rect_region(papel, Rect2(o, Vector2(ponta, s.y)), Rect2(0, 0, ponta, s.y), cor)
			painel.draw_texture_rect_region(papel, Rect2(o + Vector2(ponta, 0), Vector2(larg - ponta * 2.0, s.y)), Rect2(ponta, 0, s.x - ponta * 2.0, s.y), cor)
			painel.draw_texture_rect_region(papel, Rect2(o + Vector2(larg - ponta, 0), Vector2(ponta, s.y)), Rect2(s.x - ponta, 0, ponta, s.y), cor)
	else:
		painel.draw_rect(Rect2(x, y + 4, larg, 36), PAPEL_CLARO)
	var tx := x + 20.0
	var vida: float = clampf(mk.vida, 0.0, mk.VIDA_MAX)
	# rastro de tinta rala por baixo: mostra até onde a vida vai
	_traco(tx, y + 16.0, comp, 1.0, 14.0, Color(SUMI, 0.22))
	if _vida_vista > vida:
		_traco(tx, y + 16.0, comp, _vida_vista / mk.VIDA_MAX, 14.0, Color(VERMELHAO, 0.38))
	var cv := VERMELHAO
	if vida <= mk.VIDA_MAX * 0.3:
		# vida baixa: o traço pulsa (como no HTML)
		cv = VERMELHAO.lerp(Color("ff6a3c"), 0.5 + 0.5 * sin(agora * 9.0))
	_traco(tx, y + 16.0, comp, vida / mk.VIDA_MAX, 14.0, cv)
	# fôlego: traço fino; pisca em vermelhão quando falta
	var cf := INDIGO
	if mk.sem_folego > 0.0 and int(mk.sem_folego * 12.0) % 2 == 0:
		cf = VERMELHAO
	_traco(tx, y + 29.5, comp_f, 1.0, 5.0, Color(SUMI, 0.18))
	_traco(tx, y + 29.5, comp_f, clampf(mk.folego / mk.FOLEGO_MAX, 0.0, 1.0), 5.0, cf)


# ---------- especial e Hotaru ----------

## contorno de uma chama de alma (hitodama): gota com a ponta virada para cima
func _chama_pontos(c: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 28:
		var a := TAU * i / 28.0
		var rho := r * (1.0 + 1.15 * pow(maxf(0.0, cos(a + PI * 0.5)), 7.0))
		var p := Vector2(cos(a), sin(a)) * rho
		# a ponta enrola para a direita
		var alto := maxf(0.0, -p.y - r * 0.8)
		p.x += alto * 0.5
		pts.append(c + p)
	return pts


func _chama(c: Vector2, r: float, acesa: bool, pulso: float) -> void:
	if acesa:
		if pulso > 0.0:
			painel.draw_circle(c, r * (1.7 + 0.25 * pulso), Color(LILAS, 0.16 + 0.14 * pulso))
		var pts := _chama_pontos(c, r * (1.0 + 0.07 * pulso))
		painel.draw_colored_polygon(pts, LILAS)
		painel.draw_colored_polygon(_chama_pontos(c + Vector2(0, r * 0.22), r * 0.52), Color("f1e6ff"))
		pts.append(pts[0])
		painel.draw_polyline(pts, SUMI, 2.0, true)
	else:
		var pts := _chama_pontos(c, r)
		painel.draw_colored_polygon(pts, Color(0.13, 0.1, 0.17, 0.72))
		pts.append(pts[0])
		painel.draw_polyline(pts, Color(CREME, 0.62), 1.5, true)


func _vagalume(c: Vector2, aceso: bool, cor: Color, pulso: float) -> void:
	if aceso:
		painel.draw_circle(c, 13.0 + 2.0 * pulso, Color(cor, 0.16 + 0.1 * pulso))
		painel.draw_circle(c, 9.5, Color(cor, 0.3))
		painel.draw_circle(c, 7.2, SUMI)
		painel.draw_circle(c, 5.2, cor)
		painel.draw_circle(c + Vector2(-1.2, -1.4), 2.0, Color(1, 1, 0.92, 0.9))
	else:
		painel.draw_circle(c, 6.0, Color(0.1, 0.13, 0.1, 0.72))
		painel.draw_arc(c, 6.0, 0.0, TAU, 20, Color(CREME, 0.5), 1.5, true)


## três chamas do especial e, ao lado, uma luz por golpe que a Hotaru aguenta
func _desenhar_almas(mk: Node, ho: Node, x: float, y: float, agora: float) -> void:
	var cheio: bool = mk.especial >= 3
	var pulso := 0.5 + 0.5 * sin(agora * 7.0) if cheio else 0.0
	for i in 3:
		_chama(Vector2(x + 12.0 + i * 30.0, y + 22.0), 10.0, i < mk.especial, pulso)
	var fim := x + 92.0
	var botao := _botao("fantasma")
	if cheio:
		# especial cheio: o botão que o solta
		_txt(Vector2(fim + 2.0, y + 29.0), botao, 19, Color("d8c2ff"))
	if ho == null:
		return
	# o lugar do nome do botão fica guardado sempre, para as luzes não pularem quando o especial enche
	var xh := maxf(fim + 6.0 + _f.get_string_size(botao, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 14.0, x + 136.0)
	var vida: int = 0 if ho.sumiu else ho.vida
	for i in ho.VIDA_MAX:   # a Lanterna de vaga-lume dá a quarta luz
		var aceso: bool = i < vida
		# no último golpe a luz que resta pulsa em âmbar
		var fraca: bool = aceso and vida <= 1
		_vagalume(Vector2(xh + 12.0 + i * 30.0, y + 19.0), aceso, AMBAR if fraca else VERDE, 0.5 + 0.5 * sin(agora * 8.0) if fraca else 0.0)


## nome da tecla e, com controle ligado, do botão de um comando do jogo
func _botao(acao: String) -> String:
	var tecla := ""
	var botao := ""
	var n := BOTOES.nomes()
	var por_indice := {JOY_BUTTON_A: n.baixo, JOY_BUTTON_B: n.direita, JOY_BUTTON_X: n.esquerda, JOY_BUTTON_Y: n.cima,
		JOY_BUTTON_LEFT_SHOULDER: n.l, JOY_BUTTON_RIGHT_SHOULDER: n.r, JOY_BUTTON_START: n.start, JOY_BUTTON_BACK: n.menos}
	if InputMap.has_action(acao):
		for e in InputMap.action_get_events(acao):
			if e is InputEventKey and tecla == "":
				tecla = OS.get_keycode_string(e.physical_keycode if e.physical_keycode != 0 else e.keycode)
			elif e is InputEventJoypadButton and botao == "":
				botao = por_indice.get(e.button_index, "")
			elif e is InputEventJoypadMotion and botao == "" and e.axis == JOY_AXIS_TRIGGER_LEFT:
				botao = n.zl
	if Input.get_connected_joypads().is_empty() or botao == "":
		return tecla
	return botao if tecla == "" else "%s · %s" % [botao, tecla]


# ---------- arma, golpes e amuletos ----------

## selo redondo de um golpe em uso, com o primeiro kanji do nome
func _selo_golpe(c: Vector2, r: float, k: String, mk: Node) -> void:
	var g: Dictionary = Progresso.ARVORE[k]
	var chefe: bool = g.tipo == "chefe"
	var espera: float = mk.bm_cd if chefe else 0.0
	painel.draw_circle(c + Vector2(1.5, 2.5), r, Color(0, 0, 0, 0.45))
	painel.draw_circle(c, r, ROXO_SUMI if chefe else VERMELHAO)
	painel.draw_arc(c, r - 3.0, 0.0, TAU, 32, VERMELHAO if chefe else Color(PAPEL_CLARO, 0.7), 1.5, true)
	var kj: String = str(g.kj).substr(0, 1)
	var tam := int(r * 1.15)
	var w := _f.get_string_size(kj, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	painel.draw_string(_f, c + Vector2(-w / 2.0, tam * 0.36), kj, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, Color(PAPEL_CLARO, 0.35 if espera > 0.0 else 1.0))
	if espera > 0.0:
		# golpe de chefe recarregando: o selo fica escuro e a volta enche
		painel.draw_circle(c, r, Color(0, 0, 0, 0.4))
		painel.draw_arc(c, r - 1.5, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - espera / mk.BM_ESPERA), 32, Color("d8b4ff"), 3.0, true)


func _desenhar_cinto(mk: Node, x: float, y: float, _agora: float) -> void:
	# a arma na mão, deitada
	_caber(_figura(INV + "arma_%s.png" % Progresso.arma), Rect2(x, y, 150, 44), Vector2(0.0, 0.5))
	# o fio: traço que encurta com o desgaste e avermelha abaixo de 70%
	var yf := y + 53.0
	_traco(x - 1.0, yf + 0.5, 153.0, 1.0, 9.0, Color(SUMI, 0.62))
	_traco(x, yf, 150.0, clampf(mk.fio, 0.0, 1.0), 5.0, VERMELHAO_VIVO if mk.fio < 0.7 else CREME)
	# têmpera do ferreiro: um ponto por nível
	for i in Progresso.tempera:
		var c := Vector2(x + 162.0 + i * 11.0, yf)
		painel.draw_circle(c, 4.5, SUMI)
		painel.draw_circle(c, 3.2, VERMELHAO_VIVO)
	# golpes em uso: dois lugares; o vazio é só uma volta fraca de pincel
	var xs := x + 186.0
	for i in Progresso.MAX_EQUIPADOS:
		var c := Vector2(xs + i * 40.0, y + 22.0)
		if i < Progresso.equipados.size() and Progresso.ARVORE.has(Progresso.equipados[i]):
			_selo_golpe(c, 17.0, Progresso.equipados[i], mk)
		else:
			painel.draw_arc(c, 14.0, -PI * 0.42, PI * 1.38, 28, Color(0, 0, 0, 0.4), 4.0, true)
			painel.draw_arc(c, 14.0, -PI * 0.42, PI * 1.38, 28, Color(CREME, 0.45), 2.0, true)
	# amuletos que o Mukuro leva
	var xa := xs + Progresso.MAX_EQUIPADOS * 40.0 - 8.0
	for k in Progresso.usados:
		if not Progresso.AMULETOS.has(k):
			continue
		var d := _caber(_figura(INV + "amuleto_%s.png" % k), Rect2(xa, y - 2.0, 30, 48), Vector2(0.0, 0.5))
		xa += d.size.x + 7.0


# ---------- contadores ----------

## onigiri, ouro, prata e flechas: figura pintada e número, encostados no canto de cima à direita
func _desenhar_contadores(direita: float, y: float) -> void:
	var itens := [["item_onigiri", Progresso.onigiri, Progresso.onigiri_max, true],
		["item_ouro", Mapa.prata / 100, -1, false], ["item_prata", Mapa.prata % 100, -1, false]]
	if Progresso.tem_arco():
		itens.append(["item_flecha", Progresso.flechas, Progresso.flechas_max, true])
	# da direita para a esquerda, para a fileira crescer para dentro da tela
	var x := direita
	for j in itens.size():
		var it: Array = itens[itens.size() - 1 - j]
		var num := str(it[1])
		var resto := "/%d" % it[2] if it[2] >= 0 else ""
		var w := _f.get_string_size(num, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		var wr := _f.get_string_size(resto, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x if resto != "" else 0.0
		x -= w + wr
		var cor := VERMELHAO_VIVO if it[3] and it[1] <= 0 else CREME
		_txt(Vector2(x, y + 25.0), num, 24, cor)
		if resto != "":
			_txt(Vector2(x + w + 1.0, y + 25.0), resto, 15, Color(CREME, 0.8))
		x -= 36.0
		_caber(_figura(INV + it[0] + ".png"), Rect2(x, y, 32, 32))
		x -= 18.0


## recado pequeno e discreto no pé da tela (porta trancada, portão selado, barreira): não tapa o jogo
var _aviso: Label

func aviso(txt: String, tempo := 2.8) -> void:
	if not is_instance_valid(_aviso):
		_aviso = Label.new()
		_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_aviso.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		_aviso.offset_top = -64.0
		_aviso.offset_bottom = -30.0
		_aviso.add_theme_font_override("font", FONTES.tela())
		_aviso.add_theme_font_size_override("font_size", 18)
		_aviso.add_theme_color_override("font_color", Color("d8d2c4"))
		_aviso.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		_aviso.add_theme_constant_override("outline_size", 6)
		_aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_aviso)
	_aviso.text = txt.replace("\n", " ")
	_aviso.modulate.a = 0.0
	var tw := _aviso.create_tween()
	tw.tween_property(_aviso, "modulate:a", 0.9, 0.25)
	tw.tween_interval(tempo)
	tw.tween_property(_aviso, "modulate:a", 0.0, 0.5)
