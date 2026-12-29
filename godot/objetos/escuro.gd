extends Node2D
## Sala sem luz: quase nada se vê fora do clarão da Hotaru. O Mukuro e as lanternas de papel abrem um círculo pequeno.
## A posição do nó é o canto de cima à esquerda. O que machuca só aparece perto da luz.

@export var tamanho := Vector2(3072, 1728)
@export var densa := 0.94
## raio do clarão da Hotaru e do Mukuro, em pixels
@export var raio := 430.0
@export var raio_mukuro := 190.0
## outras luzes da sala: posição (x, y) e raio (z), em pixels da sala
@export var luzes: Array[Vector3] = []

var _m := ShaderMaterial.new()


func _ready() -> void:
	z_index = 4
	var r := ColorRect.new()
	r.position = Vector2(-400, -400)      # passa da borda, para a tela inteira escurecer
	r.size = tamanho + Vector2(800, 800)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_m.shader = preload("res://objetos/escuro.gdshader")
	_m.set_shader_parameter("tam", r.size)
	_m.set_shader_parameter("densa", densa)
	r.material = _m
	add_child(r)


func _process(_dt: float) -> void:
	var a := PackedVector3Array()
	var de := global_position - Vector2(400, 400)
	var ho := get_tree().get_first_node_in_group("hotaru") as Node2D
	if ho != null:
		var p := ho.global_position + Vector2(0, -90) - de
		a.append(Vector3(p.x, p.y, raio))
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	if mk != null:
		var p := mk.global_position + Vector2(0, -110) - de
		a.append(Vector3(p.x, p.y, raio_mukuro))
	for l in luzes:
		if a.size() < 12:
			a.append(Vector3(l.x + 400.0, l.y + 400.0, l.z))
	_m.set_shader_parameter("quantas", a.size())
	while a.size() < 12:
		a.append(Vector3.ZERO)
	_m.set_shader_parameter("luz", a)
