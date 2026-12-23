extends Node2D
## Moeda que cai de um inimigo: pula, quica no chão e voa para o Mukuro. Não existe moeda parada no cenário.
## Prata vale 1; ouro vale 100. Comum deixa 2 de prata, grande 10 de prata, chefe 1 de ouro.

const TEX_P := preload("res://assets/cenario/at_NCoinS.webp")
const TEX_O := preload("res://assets/cenario/at_NCoinG.webp")
const QP := [[0, 81, 40.3], [83, 71, 35.5], [156, 47, 23.6], [205, 14, 7.1], [221, 53, 26.5], [276, 78, 38.7]]
const QO := [[0, 52, 26.0], [54, 47, 23.4], [103, 33, 16.7], [138, 12, 5.9], [152, 37, 18.5], [191, 49, 24.6]]
const OURO := 100
const ESPERA := 0.8          # tempo no chão antes de voar

var ouro := false
var vel := Vector2.ZERO
var t := randf()
var _vida := 0.0
var _puxa := 0.0
var spr := Sprite2D.new()


## solta as moedas de um inimigo vencido
static func soltar(pai: Node, onde: Vector2, quantas: int, de_ouro: bool) -> void:
	for i in quantas:
		var m := Node2D.new()
		m.set_script(load("res://objetos/moeda.gd"))
		m.ouro = de_ouro
		m.vel = Vector2(randf_range(-160.0, 160.0) if quantas > 1 else randf_range(-70.0, 70.0), randf_range(-620.0, -460.0))
		pai.add_child(m)
		m.global_position = onde


func _ready() -> void:
	z_index = 3
	spr.texture = TEX_O if ouro else TEX_P
	spr.centered = false
	spr.region_enabled = true
	spr.scale = Vector2.ONE * (0.74 if ouro else 0.5)
	add_child(spr)
	# o dinheiro já é do Mukuro: sair da sala no meio do voo não perde nada
	Mapa.ganhar_prata(OURO if ouro else 1)


func _process(delta: float) -> void:
	var dt := Impacto.dt(delta)
	t += dt
	_vida += dt
	var q: Array = (QO if ouro else QP)[int(t * 12.0) % 6]
	spr.region_rect = Rect2(q[0], 0, q[1], 75)
	spr.offset = Vector2(-q[2], -37)
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	if _vida < ESPERA or mk == null:
		vel.y += 1900.0 * dt
		var para := global_position + vel * dt
		var r := PhysicsRayQueryParameters2D.create(global_position, para + Vector2(0, 20))
		r.collision_mask = 1
		if vel.y > 0.0 and not get_world_2d().direct_space_state.intersect_ray(r).is_empty():
			if vel.y > 200.0:
				Sons.tocar("kLatch", 0.18, 60, 1.7)
			vel = Vector2(vel.x * 0.5, -vel.y * 0.38)
			para = global_position
		global_position = para
		return
	_puxa += dt
	var alvo := mk.global_position + Vector2(0, -140)
	global_position = global_position.lerp(alvo, clampf(_puxa * _puxa * 6.0 * dt * 8.0, 0.0, 1.0))
	if global_position.distance_to(alvo) < 50.0 or _puxa > 2.0:
		Sons.tocar("kCoins", 0.4, 80, 1.2)
		Efeitos.de(self).numero(alvo + Vector2(0, -190), "+1 ouro" if ouro else "+1 prata", Color("ffd36b") if ouro else Color("e4e8f0"))
		queue_free()
