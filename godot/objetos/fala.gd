extends Node2D
## Fala da Hotaru: aparece em cima dela quando o Mukuro passa por este ponto, uma vez só.
## Letra simples e provisória; o balão de verdade entra com a UI.

@export_multiline var texto := ""
@export var tempo := 4.0

var _t := -1.0
var _l: Label


func _ready() -> void:
	if Mapa.feito.has(Mapa.chave(self)):
		queue_free()


func _process(delta: float) -> void:
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	var ho := get_tree().get_first_node_in_group("hotaru") as Node2D
	if mk == null or ho == null:
		return
	if _t < 0.0:
		if mk.global_position.x < global_position.x:
			return
		_t = 0.0
		Mapa.feito[Mapa.chave(self)] = true
		get_tree().call_group("falas", "queue_free")
		_l = Label.new()
		_l.add_to_group("falas")
		_l.text = texto
		_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_l.add_theme_font_size_override("font_size", 24)
		_l.add_theme_color_override("font_color", Color("e9ffd0"))
		_l.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.08))
		_l.add_theme_constant_override("outline_size", 10)
		_l.z_index = 30
		get_parent().add_child(_l)
	_t += delta
	if not is_instance_valid(_l) or _l.is_queued_for_deletion():
		queue_free()
		return
	var x := maxf(ho.global_position.x - _l.size.x / 2.0, 24.0)
	_l.global_position = Vector2(x, minf(ho.global_position.y, mk.global_position.y) - 318 - _l.size.y)
	_l.modulate.a = clampf(minf(_t / 0.25, (tempo - _t) / 0.4), 0.0, 1.0)
	if _t >= tempo:
		_l.queue_free()
		queue_free()
