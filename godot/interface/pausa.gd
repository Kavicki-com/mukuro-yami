extends CanvasLayer
## Pausa: Esc ou Start (+ no controle da Nintendo). O Mapa cria este menu.
## O menu de áreas de teste continua no F4 e também abre daqui.

const MENU := preload("res://interface/menu.gd")

var mapa: Node
var _primeiro: Button
var _b_ajustes: Button
var _tela_ajustes: CanvasLayer


func _ready() -> void:
	layer = 85
	_tela_ajustes = preload("res://interface/ajustes_tela.gd").new()
	add_child(_tela_ajustes)
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	var fundo := ColorRect.new()
	fundo.color = Color(0.02, 0.02, 0.04, 0.82)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var caixa := VBoxContainer.new()
	caixa.set_anchors_preset(Control.PRESET_FULL_RECT)
	caixa.alignment = BoxContainer.ALIGNMENT_CENTER
	caixa.add_theme_constant_override("separation", 14)
	add_child(caixa)
	var t := Label.new()
	t.text = "PAUSA"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", 54)
	t.add_theme_color_override("font_color", MENU.DOURADO)
	caixa.add_child(t)
	var nota := Label.new()
	nota.text = "O jogo é salvo ao descansar e ao trocar de sala.\nContinuar volta para a última lanterna."
	nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nota.add_theme_font_size_override("font_size", 18)
	nota.add_theme_color_override("font_color", Color(0.65, 0.63, 0.7))
	caixa.add_child(nota)
	_primeiro = MENU.botao(caixa, "Voltar ao jogo", fechar)
	_b_ajustes = MENU.botao(caixa, "Configurações", _ajustes)
	# os menus de teste não entram no jogo exportado
	if OS.is_debug_build():
		MENU.botao(caixa, "Escolher área (teste)", _areas)
		MENU.botao(caixa, "Invocar inimigo (teste)", _invocar)
	MENU.botao(caixa, "Sair para o título", _titulo)
	MENU.botao(caixa, "Fechar o jogo", _sair)


func _input(e: InputEvent) -> void:
	if _tela_ajustes.visible:
		return
	if visible and MENU.confirma(self, e):
		return
	var tecla: bool = e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_ESCAPE
	tecla = tecla or (e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_START)
	# o B do controle (botão de baixo) cancela: fecha a pausa
	tecla = tecla or (visible and e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_A)
	if not tecla:
		return
	if visible:
		fechar()
		get_viewport().set_input_as_handled()
	elif not get_tree().paused and not mapa.trocando and Mapa.SALAS.has(Mapa.sala()):
		visible = true
		get_tree().paused = true
		_primeiro.grab_focus()
		Sons.cena("ui_abre")
		get_viewport().set_input_as_handled()


func fechar() -> void:
	visible = false
	# o botão que fechou a pausa não pode virar pulo ou golpe quando o jogo volta
	for i in 2:
		await get_tree().physics_frame
	get_tree().paused = false


func _ajustes() -> void:
	_tela_ajustes.abrir(_b_ajustes)


func _areas() -> void:
	visible = false
	mapa.menu_areas.abrir()


func _invocar() -> void:
	if get_tree().get_first_node_in_group("invocar") == null:
		return
	visible = false
	get_tree().call_group("invocar", "abrir")


func _titulo() -> void:
	Salvar.gravar()
	visible = false
	get_tree().paused = false
	get_tree().change_scene_to_file("res://interface/titulo.tscn")


func _sair() -> void:
	Salvar.gravar()
	get_tree().quit()
