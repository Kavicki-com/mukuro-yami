extends CanvasLayer
## Configurações, abertas pela pausa e pela tela de título: folha de papel com os ajustes à esquerda e a lista
## de controles à direita. Setas escolhem e mudam; Esc (ou o botão de cancelar) fecha.

const FONTES := preload("res://sistema/fonte.gd")
const BOTOES := preload("res://sistema/botoes.gd")
const MENU := preload("res://interface/menu.gd")
const SUMI := Color("1d1410")
const VERMELHAO := Color("b7282e")
const PAINEL := Rect2(168, 72, 1200, 720)
const CONTROLES := [["Andar", ["esquerda", "direita"]], ["Agachar", ["baixo"]], ["Pular", ["pular"]],
	["Descer da plataforma", ["baixo", "pular"]], ["Cortar", ["golpe"]], ["Esquivar", ["esquiva"]], ["Aparar", ["aparar"]],
	["Comer onigiri", ["curar"]], ["Chamar a Hotaru", ["fantasma"]]]

var _volta: Control
var _primeiro: Control
var _lista: VBoxContainer
var _f: Font


func _ready() -> void:
	layer = 120
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_f = FONTES.tela()
	var fundo := ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.72)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var papel := TextureRect.new()
	papel.texture = load("res://assets/interface/inv/papel.png")
	papel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	papel.position = PAINEL.position
	papel.size = PAINEL.size
	add_child(papel)
	_letra(papel, Vector2(110, 62), "Configurações", 44, SUMI)
	_letra(papel, Vector2(680, 72), "Controles", 34, SUMI)
	var caixa := VBoxContainer.new()
	caixa.position = Vector2(110, 150)
	caixa.size = Vector2(480, 0)
	caixa.add_theme_constant_override("separation", 10)
	papel.add_child(caixa)
	_primeiro = _barra(caixa, "Música", Ajustes.musica, func(v: float): Ajustes.musica = v)
	_barra(caixa, "Efeitos sonoros", Ajustes.efeitos, func(v: float):
		Ajustes.efeitos = v
		Sons.tocar("kCloth1", 0.5, 60))
	_barra(caixa, "Tremor da tela", Ajustes.tremor, func(v: float): Ajustes.tremor = v)
	_chave(caixa, "Reduzir clarões", Ajustes.menos_clarao, func(v: bool): Ajustes.menos_clarao = v)
	_chave(caixa, "Tela cheia", Ajustes.tela_cheia, func(v: bool):
		Ajustes.tela_cheia = v
		Ajustes.aplicar_tela())
	MENU.botao(caixa, "Voltar", fechar)
	_lista = VBoxContainer.new()
	_lista.position = Vector2(680, 140)
	_lista.size = Vector2(410, 0)
	_lista.add_theme_constant_override("separation", 5)
	papel.add_child(_lista)


func abrir(volta: Control) -> void:
	_volta = volta
	for c in _lista.get_children():
		c.queue_free()
	_linha("", "Teclado", "Controle", 18)
	for par in CONTROLES:
		var entre := " + " if par[0].begins_with("Descer") else "  "
		_linha(par[0], entre.join(par[1].map(BOTOES.so_tecla)), entre.join(par[1].map(BOTOES.botao)))
	_linha("Usar, falar, descansar", "↑ ou E", BOTOES.nomes().direita)
	_linha("Mapa", "M", "R3")
	_linha("Bolsa", "I", BOTOES.nomes().menos)
	_linha("Passar a fala", "J ou clique", BOTOES.nomes().direita)
	visible = true
	_primeiro.grab_focus()


func fechar() -> void:
	Ajustes.gravar()
	visible = false
	if is_instance_valid(_volta):
		_volta.grab_focus()


func _input(e: InputEvent) -> void:
	if not visible:
		return
	if e.is_action_pressed("ui_cancel") or (e is InputEventJoypadButton and e.pressed and e.button_index in [JOY_BUTTON_A, JOY_BUTTON_START]):
		get_viewport().set_input_as_handled()
		fechar()
	else:
		MENU.confirma(self, e)


func _letra(pai: Node, p: Vector2, txt: String, tam: int, cor: Color) -> Label:
	var l := Label.new()
	l.text = txt
	l.position = p
	l.add_theme_font_override("font", _f)
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	pai.add_child(l)
	return l


func _linha(nome: String, teclas: String, botao: String, tam := 22) -> void:
	var h := HBoxContainer.new()
	_lista.add_child(h)
	var a := _letra(h, Vector2.ZERO, nome, tam, SUMI)
	a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for par in [[teclas, 110, VERMELHAO], [botao, 80, SUMI]]:
		var l := _letra(h, Vector2.ZERO, par[0], tam, par[2])
		l.custom_minimum_size.x = par[1]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


## o nome fica vermelhão quando a linha está escolhida
func _marcar(c: Control, l: Label) -> void:
	c.focus_entered.connect(func(): l.add_theme_color_override("font_color", VERMELHAO))
	c.focus_exited.connect(func(): l.add_theme_color_override("font_color", SUMI))
	c.mouse_entered.connect(c.grab_focus)


func _caixa(cor: Color, alto: float) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = cor
	s.set_corner_radius_all(4)
	s.content_margin_top = alto
	s.content_margin_bottom = alto
	return s


func _barra(pai: Node, nome: String, valor: float, muda: Callable) -> HSlider:
	var topo := HBoxContainer.new()
	pai.add_child(topo)
	var l := _letra(topo, Vector2.ZERO, nome, 26, SUMI)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var n := _letra(topo, Vector2.ZERO, "%d%%" % roundi(valor * 100.0), 24, SUMI)
	var s := HSlider.new()
	s.max_value = 100
	s.step = 5
	s.value = roundf(valor * 100.0)
	s.custom_minimum_size = Vector2(480, 30)
	s.add_theme_stylebox_override("slider", _caixa(Color(SUMI, 0.28), 4))
	s.add_theme_stylebox_override("grabber_area", _caixa(VERMELHAO, 4))
	s.add_theme_stylebox_override("grabber_area_highlight", _caixa(VERMELHAO, 4))
	s.value_changed.connect(func(v: float):
		n.text = "%d%%" % roundi(v)
		muda.call(v / 100.0)
		Ajustes.aplicar())
	pai.add_child(s)
	_marcar(s, l)
	return s


func _chave(pai: Node, nome: String, valor: bool, muda: Callable) -> void:
	var b := Button.new()
	b.toggle_mode = true
	b.button_pressed = valor
	b.flat = true
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(480, 44)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	pai.add_child(b)
	var l := _letra(b, Vector2(0, 2), nome, 26, SUMI)
	var n := _letra(b, Vector2(400, 4), "sim" if valor else "não", 24, SUMI)
	n.size.x = 80
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	b.toggled.connect(func(v: bool):
		n.text = "sim" if v else "não"
		muda.call(v))
	_marcar(b, l)
