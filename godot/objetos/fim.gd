extends CanvasLayer
## Fim do jogo: vencido o Yomikage, a tela escurece e mostra o encerramento. Um botão devolve o controle.

@export var chave := ""
@export var espera := 5.0
@export var titulo := "Fim da estrada"
@export_multiline var texto := ""

var _t := 0.0
var _tela: Control
var _pronto := false


func _ready() -> void:
	layer = 70
	process_mode = Node.PROCESS_MODE_ALWAYS
	if Mapa.feito.has(chave):
		queue_free()


func _process(dt: float) -> void:
	if _tela == null:
		if not get_tree().paused and Mapa.feito.has(chave):
			_t += dt
			if _t >= espera:
				_mostrar()
		return
	if _pronto and (Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("golpe") or Input.is_action_just_pressed("pular")):
		_pronto = false
		get_tree().paused = false
		var tw := create_tween()
		tw.tween_property(_tela, "modulate:a", 0.0, 0.8)
		tw.tween_callback(queue_free)


func _mostrar() -> void:
	get_tree().paused = true
	_tela = ColorRect.new()
	_tela.color = Color(0.02, 0.015, 0.03)
	_tela.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tela.modulate.a = 0.0
	add_child(_tela)
	var caixa := VBoxContainer.new()
	caixa.set_anchors_preset(Control.PRESET_FULL_RECT)
	caixa.alignment = BoxContainer.ALIGNMENT_CENTER
	caixa.add_theme_constant_override("separation", 28)
	_tela.add_child(caixa)
	for l in [[titulo, 64, Color("f3e6c8")], [texto, 28, Color("cfc6d8")], ["Enter · voltar ao castelo", 22, Color("8f86a0")]]:
		var r := Label.new()
		r.text = l[0]
		r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		r.add_theme_font_size_override("font_size", l[1])
		r.add_theme_color_override("font_color", l[2])
		caixa.add_child(r)
	Sons.tocar("iBell0", 0.6, 20)
	var tw := create_tween()
	tw.tween_property(_tela, "modulate:a", 1.0, 1.6)
	tw.tween_interval(0.8)
	tw.tween_callback(func(): _pronto = true)
