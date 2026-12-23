extends Node2D
## Névoa sobre a sala: só se vê de perto. Os vaga-lumes da Hotaru voam em volta de quem está escondido nela.

@export var tamanho := Vector2(3072, 900)
@export var densa := 0.8
@export var raio := 330.0
@export var denuncia := 900.0

const VAGA := Color(0.75, 1.0, 0.45)

var _m := ShaderMaterial.new()
var _t := 0.0


func _ready() -> void:
	z_index = 5
	var r := ColorRect.new()
	r.size = tamanho
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.show_behind_parent = true      # os vaga-lumes ficam na frente
	_m.shader = preload("res://objetos/nevoa.gdshader")
	_m.set_shader_parameter("tam", tamanho)
	_m.set_shader_parameter("raio", raio)
	_m.set_shader_parameter("densa", densa)
	r.material = _m
	add_child(r)


func _process(dt: float) -> void:
	_t += dt
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	if mk != null:
		_m.set_shader_parameter("claro", mk.global_position + Vector2(0, -130) - global_position)
	queue_redraw()


func _draw() -> void:
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	if mk == null:
		return
	for e in get_tree().get_nodes_in_group("inimigos"):
		var d: float = e.global_position.distance_to(mk.global_position)
		if e.vida <= 0.0 or d > denuncia:
			continue
		var forca := smoothstep(raio * 0.7, raio * 1.3, d) * (1.0 - smoothstep(denuncia * 0.8, denuncia, d))
		var s: float = e.get_instance_id() % 97
		for i in 5:
			var f := _t * (0.9 + i * 0.17) + i * 1.9 + s
			var p: Vector2 = e.global_position - global_position + Vector2(cos(f) * (55 + i * 9), -150 + sin(f * 1.3) * (70 + i * 7))
			var a := forca * (0.55 + 0.45 * sin(_t * 4.0 + i * 2.1))
			draw_circle(p, 13.0, Color(VAGA, a * 0.16))
			draw_circle(p, 6.5, Color(VAGA, a * 0.4))
			draw_circle(p, 3.0, Color(1.0, 1.0, 0.8, a))
