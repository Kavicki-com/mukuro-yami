extends Node2D
## Barril do carregador: rola pelo chão, cai de beirada e quebra em parede, no Mukuro ou na espada.
## Escapa quem pula por cima ou esquiva; aparar também quebra.

const TEX := preload("res://assets/objetos/at_barril.webp")
# recortes do atlas at_barril: [x, largura, âncora x]; altura única
const ALTURA := 133
const CHAO := 124         # onde o barril encosta no chão; o nó da corda passa um pouco disso
# quadros 6 a 8 da folha ficam de fora: o 6 e o 7 estão virados para o outro lado e o 8 repete o 0
const QUADROS := [[0, 156, 78], [158, 156, 78], [316, 157, 78], [475, 157, 78], [634, 157, 78], [793, 157, 78]]
const ESCALA := 0.78        # do tamanho do barril que ele carrega no ombro
const GRAV := 3400.0
const VEL := 640.0

var lado := 1
var dura := 5.0            # segundos rolando até sumir
var dano := 22.0
var t := 0.0
var vy := 0.0
var rodou := 0.0
var mk: CharacterBody2D
var sprite: Sprite2D
var _bateu := []


func _ready() -> void:
	z_index = 3
	mk = get_tree().get_first_node_in_group("mukuro")
	sprite = Sprite2D.new()
	sprite.texture = TEX
	sprite.centered = false
	sprite.region_enabled = true
	sprite.scale = Vector2(ESCALA * lado, ESCALA)
	add_child(sprite)
	_quadro()


func _quadro() -> void:
	var q: Array = QUADROS[int(rodou / 34.0) % QUADROS.size()]
	sprite.region_rect = Rect2(q[0], 0, q[1], ALTURA)
	sprite.offset = Vector2(-q[2], -CHAO)


func _raio(de: Vector2, ate: Vector2) -> Dictionary:
	var q := PhysicsRayQueryParameters2D.create(de, ate)
	q.collision_mask = 1
	if mk != null:
		q.exclude = [mk.get_rid()]
	return get_world_2d().direct_space_state.intersect_ray(q)


func _process(delta: float) -> void:
	var dt := Impacto.dt(delta)
	if dt <= 0.0:
		return
	t += dt
	var p := global_position
	if not _raio(p + Vector2(0, -45), p + Vector2(lado * (VEL * dt + 55.0), -45)).is_empty():
		_quebrar()
		return
	vy += GRAV * dt
	var chao := _raio(p + Vector2(0, -30), p + Vector2(0, vy * dt + 2.0))
	p.x += lado * VEL * dt
	if chao.is_empty():
		p.y += vy * dt
	else:
		if vy > 500.0:   # caiu do alto: quica
			Sons.tocar("impSoft", 0.5, 60, 0.7)
			Efeitos.de(self).desenho("poeira", p, 0.4)
		p.y = chao.position.y
		vy = -vy * 0.3 if vy > 500.0 else 0.0
	global_position = p
	rodou += VEL * dt
	_quadro()
	if randf() < 0.3 and vy == 0.0:
		Efeitos.de(self).faiscas(p - Vector2(lado * 40, 0), 1, Color("b9a58a"), 120, 0.3, 4, 200)
	_contra_mukuro()
	_contra_inimigos()
	if t > dura or p.y > Mapa.fundo():
		queue_free()


func _contra_mukuro() -> void:
	if mk == null or mk.morto or mk.agarrado != null or is_queued_for_deletion():
		return
	var d: Vector2 = global_position - mk.global_position
	var fx := Efeitos.de(self)
	if mk.cortando() and absf(d.x - mk.lado * 130.0) < 120.0 and absf(d.y) < 140.0:
		fx.numero(global_position + Vector2(0, -120), "Quebrou!", Color("e9dfc8"))
		_quebrar()
		return
	if absf(d.x) > 70.0 or d.y < -230.0 or d.y > 85.0:   # d.y > 85: os pés dele estão acima do barril
		return
	if mk.imune_projeteis():   # aura do Kekkai-maru
		fx.numero(global_position + Vector2(0, -120), "Barreira", Color("d9c2ff"))
	elif mk.aparar_golpe(null):
		pass
	elif mk.inv > 0.0:
		return   # esquivou: o barril passa
	else:
		mk.ferir(dano, lado)
		Impacto.tremer(12.0)
	_quebrar()


## também atropela inimigo comum que estiver no caminho (só com o Mukuro por perto, para ninguém cair sozinho longe dele)
func _contra_inimigos() -> void:
	if t < 0.5 or mk == null or absf(mk.global_position.x - global_position.x) > 1100.0:
		return
	for e: Node2D in get_tree().get_nodes_in_group("inimigos"):
		if e in _bateu or e.estado == "morto" or e.VIDA_MAX > 160.0 or e.tipo == "carregador" or e.T.get("float", false):
			continue
		var d := global_position - e.global_position
		if absf(d.x) < 60.0 and d.y > -200.0 and d.y < 40.0:
			_bateu.append(e)
			e.levar_golpe(35.0, lado, true, global_position + Vector2(0, -60))


func _quebrar() -> void:
	var fx := Efeitos.de(self)
	fx.desenho("barril_quebra", global_position, 0.44, lado)
	Sons.cena("barril")
	queue_free()
