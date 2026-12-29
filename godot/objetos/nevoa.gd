extends Node2D
## Névoa sobre a sala: só se vê de perto. Nada denuncia quem está escondido nela.

@export var tamanho := Vector2(3072, 900)
@export var densa := 0.8
@export var raio := 330.0
## o guizo de quem está escondido toca de tempos em tempos e um anel fraco mostra de onde veio
@export var sinos := false

var _sino := 1.5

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


func _process(dt: float) -> void:
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	if mk != null:
		_m.set_shader_parameter("claro", mk.global_position + Vector2(0, -130) - global_position)
	_sino -= Impacto.dt(dt)
	if sinos and mk != null and _sino <= 0.0:
		_sino = 1.7
		_tocar_sino(mk)


## o inimigo escondido mais próximo: quanto mais perto, mais alto
func _tocar_sino(mk: Node2D) -> void:
	var quem: Node2D = null
	var d := 1500.0
	for e: Node2D in get_tree().get_nodes_in_group("inimigos"):
		var k := e.global_position.distance_to(mk.global_position)
		if k > raio and k < d:
			d = k
			quem = e
	if quem == null:
		return
	Sons.tocar("iBell1", lerpf(0.4, 0.07, d / 1500.0), 30, 1.35)
	var l := Line2D.new()
	for i in 25:
		l.add_point(Vector2.from_angle(TAU * i / 24.0) * 34.0)
	l.width = 3.0
	l.default_color = Color(0.95, 0.86, 0.6, 0.55)
	l.position = quem.global_position + Vector2(0, -150) - global_position
	add_child(l)
	var tw := create_tween().set_parallel()
	tw.tween_property(l, "scale", Vector2.ONE * 3.0, 1.0)
	tw.tween_property(l, "modulate:a", 0.0, 1.0)
	tw.chain().tween_callback(l.queue_free)
