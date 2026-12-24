extends "res://objetos/luta.gd"
## Luta em que os inimigos ficam escondidos no alto e caem quando o Mukuro passa do gatilho.

@export var gatilho := 0.0

var _armada := false


func _ready() -> void:
	super()
	if _acabou:
		return
	_armada = true
	for e: Node2D in get_children():
		e.visible = false
		e.process_mode = Node.PROCESS_MODE_DISABLED
		e.remove_from_group("alvos")
		e.remove_from_group("inimigos")


func _process(dt: float) -> void:
	if not _armada:
		super(dt)
		return
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	if mk == null or mk.global_position.x < gatilho:
		return
	_armada = false
	Sons.tocar("kCloth3", 0.7, 40, 0.8)
	var espera := 0.0
	for e: Node2D in get_children():
		if not "leva" in e or e.dorme or e.leva > 1:
			continue
		var chao := e.position.y
		e.position.y = chao - 900.0
		e.lado = 1 if mk.global_position.x > e.global_position.x else -1
		e.visible = true
		e.reset_physics_interpolation()
		var tw := create_tween()
		tw.tween_interval(espera)
		tw.tween_property(e, "position:y", chao, 0.42).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tw.tween_callback(_pousar.bind(e))
		espera += 0.22
