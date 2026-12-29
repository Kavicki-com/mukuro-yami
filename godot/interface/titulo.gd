extends Control
## Tela de título: Continuar (se há jogo salvo), Novo jogo e Sair.

const MENU := preload("res://interface/menu.gd")

var _b_novo: Button
var _avisou := false
var _abrindo := false
var _b_ajustes: Button
var _tela_ajustes: CanvasLayer


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var fundo := ColorRect.new()
	fundo.color = Color(0.03, 0.02, 0.05)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var caixa := VBoxContainer.new()
	caixa.set_anchors_preset(Control.PRESET_FULL_RECT)
	caixa.alignment = BoxContainer.ALIGNMENT_CENTER
	caixa.add_theme_constant_override("separation", 14)
	add_child(caixa)
	var logo := TextureRect.new()
	logo.texture = load("res://assets/interface/logo.webp")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.custom_minimum_size = Vector2(0, 340)
	caixa.add_child(logo)
	var primeiro: Button = null
	if Salvar.existe():
		primeiro = MENU.botao(caixa, "Continuar", _continuar)
	var novo := MENU.botao(caixa, "Novo jogo", _novo)
	_b_novo = novo
	_b_ajustes = MENU.botao(caixa, "Configurações", func(): _tela_ajustes.abrir(_b_ajustes))
	MENU.botao(caixa, "Sair", get_tree().quit)
	_tela_ajustes = preload("res://interface/ajustes_tela.gd").new()
	add_child(_tela_ajustes)
	(primeiro if primeiro != null else novo).grab_focus()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.8)


func _input(e: InputEvent) -> void:
	if not _tela_ajustes.visible:
		MENU.confirma(self, e)


func _continuar() -> void:
	if _abrindo:
		return
	if not Salvar.ler():
		_avisou = true
		_novo()
		return
	Mapa.comecar(Mapa.descanso.sala, Mapa.descanso.pos)


func _novo() -> void:
	# com jogo salvo, o primeiro aperto só avisa
	if Salvar.existe() and not _avisou:
		_avisou = true
		_b_novo.text = "Apagar o jogo salvo? Aperte de novo"
		return
	if _abrindo:
		return
	_abrindo = true
	Salvar.novo()
	get_viewport().gui_release_focus()
	# jogo novo abre com a cutscene do limbo (roteiro); Continuar não passa por aqui
	Dialogo.cutscene("abertura", self, _entrar)


func _entrar(_completa: bool) -> void:
	# a cena do torii em KY1 ("Você se machucou?") só toca depois da abertura
	Mapa.feito["cena/abertura"] = true
	Mapa.comecar("ky1", Vector2.INF)
