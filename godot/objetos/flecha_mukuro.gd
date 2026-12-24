extends Node2D
## Flecha da Yumi (weapShoot no HTML: sai 120 à frente e 150 acima do pé, 1400 por segundo,
## dano 28, acerta cada inimigo uma vez). O desenho é o da flecha do arqueiro (at_obj2).
## No ar ela sai na diagonal para baixo.

const TEX := preload("res://assets/objetos/at_obj2.webp")
const VIDA := 1.2

var vel := Vector2(1400, 0)
var dano := 28.0
var t := 0.0
var acertou: Array = []


func _ready() -> void:
	dano *= Progresso.dano_ferreiro()   # a têmpera do ferreiro vale para toda arma, o arco também
	z_index = 4
	var s := Sprite2D.new()
	s.texture = TEX
	s.centered = false
	s.region_enabled = true
	s.region_rect = Rect2(0, 350, 420, 66)
	s.offset = Vector2(-210, -33)
	s.scale = Vector2.ONE * 0.35714 * 0.62
	add_child(s)
	rotation = vel.angle()


func _process(delta: float) -> void:
	var dt := Impacto.dt(delta)
	if dt <= 0.0:
		return
	t += dt
	global_position += vel * dt
	for alvo in get_tree().get_nodes_in_group("alvos"):
		if acertou.has(alvo) or not is_instance_valid(alvo):
			continue
		var b: Vector2 = alvo.global_position
		if absf(global_position.x - b.x) < 60.0 and global_position.y > b.y - alvo.altura and global_position.y < b.y + 20.0:
			acertou.append(alvo)
			Sons.golpe_de = "flecha"
			alvo.levar_golpe(dano, int(signf(vel.x)), false, global_position)
			Sons.golpe_de = ""
			queue_free()
			return
	if _bateu_no_chao(dt) or t > VIDA:
		Efeitos.de(self).desenho("poeira", global_position, 0.22)
		queue_free()


func _bateu_no_chao(dt: float) -> bool:
	var q := PhysicsRayQueryParameters2D.create(global_position - vel * dt, global_position)
	q.collision_mask = 1
	var mk := get_tree().get_first_node_in_group("mukuro")
	if mk != null:
		q.exclude = [mk.get_rid()]
	return not get_world_2d().direct_space_state.intersect_ray(q).is_empty()
