extends AnimatableBody2D
## Pá da roda d'água que serve de plataforma (criada e movida por objetos/roda.gd). O nó fica no meio dela.

const LARG := 320.0


func _ready() -> void:
	collision_layer = 32
	collision_mask = 0
	sync_to_physics = true
	z_index = -1
	add_to_group("barcos")
	for i in 5:
		var s := Sprite2D.new()
		s.texture = preload("res://assets/pecas/vi_plataformas.png")
		s.centered = false
		s.region_enabled = true
		s.region_rect = Rect2((8 + i) * 64, 20 * 64, 64, 64)
		s.position = Vector2(i * 64 - LARG / 2.0, -10)
		add_child(s)
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(LARG, 24)
	f.shape = r
	f.position = Vector2(0, 12)
	f.one_way_collision = true
	add_child(f)


func leva(mk: Node2D) -> bool:
	return absf(mk.global_position.y - global_position.y) < 16.0 and absf(mk.global_position.x - global_position.x) < LARG / 2.0 + 30.0
