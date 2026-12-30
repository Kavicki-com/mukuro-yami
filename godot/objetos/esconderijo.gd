extends Node2D
## Terra que tapa uma gruta secreta e a parede que se quebra, igual ao barranco em volta.
## O primeiro golpe derruba a Frente e mostra a rachadura; quebrou a parede, o Resto some.

@export var parede: NodePath
## o que está lá dentro: só aparece quando a parede quebra
@export var tesouro: NodePath

var _p: Node
var _vida := 0
var _t := 1.5


func _ready() -> void:
	_p = get_node(parede)
	_vida = _p.vida
	if _vida <= 0:
		queue_free()
	else:
		get_node(tesouro).visible = false


func _process(dt: float) -> void:
	if _p.vida < _vida:
		_vida = _p.vida
		_soltar()
		if _vida <= 0:
			set_process(false)
			get_node(tesouro).visible = true
			var tw := create_tween()
			tw.tween_property(self, "modulate:a", 0.0, 0.35)
			tw.tween_callback(queue_free)
		return
	# única pista: um pouco de pó que escorre quando ele está perto
	_t -= dt
	if _t <= 0.0:
		_t = randf_range(2.2, 3.8)
		var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
		if mk != null and absf(mk.global_position.x - _p.global_position.x) < 420.0:
			Efeitos.de(self).faiscas(_p.global_position + Vector2(-48, -randf_range(150, 280)), 4, Color("8d7a60"), 45, 0.8, 4, 420)


func _soltar() -> void:
	if has_node("Casa"):      # a fachada de madeira cai e mostra a parede rachada
		var tw := create_tween()
		tw.tween_property($Casa, "modulate:a", 0.0, 0.3)
		tw.tween_callback($Casa.queue_free)
	if has_node("Terra"):     # a terra solta cai; volta o desenho em partes
		$Terra.free()
		for s: Sprite2D in get_children():
			s.visible = true
	var f := $Frente as Sprite2D
	if not f.visible:
		return
	f.visible = false
	var r := f.region_rect.size
	for s in [-1, 1]:
		Efeitos.de(self).desenho(_p.voa if _p.voa != "" else "fx_pedras", f.global_position + Vector2(r.x / 2.0, r.y / 2.0), 1.1, s)
