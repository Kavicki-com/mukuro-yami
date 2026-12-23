extends Node2D
## Névoa sobre a sala: só se vê de perto. Nada denuncia quem está escondido nela.

@export var tamanho := Vector2(3072, 900)
@export var densa := 0.8
@export var raio := 330.0

var _m := ShaderMaterial.new()


func _ready() -> void:
	z_index = 5
	var r := ColorRect.new()
	r.size = tamanho
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_m.shader = preload("res://objetos/nevoa.gdshader")
	_m.set_shader_parameter("tam", tamanho)
	_m.set_shader_parameter("raio", raio)
	_m.set_shader_parameter("densa", densa)
	r.material = _m
	add_child(r)


func _process(_dt: float) -> void:
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	if mk != null:
		_m.set_shader_parameter("claro", mk.global_position + Vector2(0, -130) - global_position)
