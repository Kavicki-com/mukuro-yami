extends Node2D
## Flecha caída de um inimigo (regra do Jorge, 22/12: as flechas da Yumi caem de inimigos).
## Cai até o chão; o Mukuro pega ao passar por cima, se ainda couber na aljava.
## Some depois de 20 s (pisca nos últimos 3).

const TEX := preload("res://assets/objetos/at_obj2.webp")
const DURA := 20.0

var t := 0.0
var vy := -500.0
var no_chao := false


func _ready() -> void:
	z_index = 3
	var s := Sprite2D.new()
	s.texture = TEX
	s.centered = false
	s.region_enabled = true
	s.region_rect = Rect2(0, 350, 420, 66)
	s.offset = Vector2(-210, -33)
	s.scale = Vector2.ONE * 0.35714 * 0.62
	s.rotation = -0.25
	add_child(s)


func _process(delta: float) -> void:
	var dt := Impacto.dt(delta)
	if dt <= 0.0:
		return
	t += dt
	if not no_chao:
		vy += 2400.0 * dt
		var q := PhysicsRayQueryParameters2D.create(global_position, global_position + Vector2(0, vy * dt + 12.0))
		q.collision_mask = 1
		var mk := get_tree().get_first_node_in_group("mukuro")
		if mk != null:
			q.exclude = [mk.get_rid()]
		var r := get_world_2d().direct_space_state.intersect_ray(q)
		if vy > 0.0 and not r.is_empty():
			global_position.y = r.position.y - 10.0
			no_chao = true
		else:
			global_position.y += vy * dt
	# brilho leve para ser vista
	modulate = Color(1.0, 0.95, 0.8) * (1.0 + 0.25 * sin(t * 5.0))
	if t > DURA - 3.0:
		modulate.a = 0.3 if int(t * 8.0) % 2 == 0 else 1.0
	if t > DURA:
		queue_free()
		return
	var mk := get_tree().get_first_node_in_group("mukuro")
	if mk == null or mk.morto:
		return
	var d: Vector2 = mk.global_position - global_position
	if absf(d.x) < 70.0 and d.y > -40.0 and d.y < 200.0 and Progresso.pegar_flecha():
		Efeitos.de(self).numero(global_position + Vector2(0, -60), "Flecha %d/%d" % [Progresso.flechas, Progresso.flechas_max], Color("ffd36b"))
		Sons.tocar("kCloth3", 0.4, 60, 1.5)
		queue_free()
