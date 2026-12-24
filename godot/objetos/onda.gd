extends Node2D
## Onda de Ryūga: corre pelo chão e acerta cada inimigo uma vez (pwave no HTML).

const VEL := 980.0
const VIDA := 1.3
const DANO := 45.0

var lado := 1
var t := 0.0
var acertou: Array = []
var inimiga := false        # onda do Ryūga chefe: vai contra o Mukuro (k 'wave' no HTML)
var dano := DANO
var vel := VEL
var dura := VIDA


# folha onda_energia (Gemini, docs/gemini/onda_energia.jpeg): 6 quadros em fileira, fundo preto
# (desenhada somando cor, o preto some). Início de cada quadro no atlas; todos com 490 de largura,
# a ponta da frente em x 480 e a linha do chão em y 321.
const QUADROS_X := [-8, 489, 994, 1495, 2000, 2481]
const LARGURA := 490
const ALTURA := 326
const ESCALA := 0.75


func _ready() -> void:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	$Sprite.material = m
	$Sprite.scale = Vector2(ESCALA * lado, ESCALA)
	# ponta da frente uns 60 px adiante do centro de acerto
	$Sprite.offset = Vector2(-(480.0 - 60.0 / ESCALA), -321.0)
	_quadro()


func _quadro() -> void:
	var k := int(t * 12.0) % QUADROS_X.size()
	$Sprite.region_rect = Rect2(maxi(0, QUADROS_X[k]), 0, LARGURA, ALTURA)


func _process(delta: float) -> void:
	var dt := Impacto.dt(delta)
	if dt <= 0.0:
		return
	t += dt
	global_position.x += lado * vel * dt
	if inimiga:
		_contra_mukuro()
	else:
		_contra_alvos()
	if randf() < 0.8:
		Efeitos.de(self).faiscas(global_position + Vector2(0, -randf() * 20.0), 1, Color(0.59, 0.82, 1, 0.6), 200, 0.4, 8, -80)
	_quadro()
	modulate.a = clampf((dura - t) / 0.25, 0.0, 1.0)
	if t > dura:
		queue_free()


## a onda do chefe acerta uma vez; aparar desfaz; pulando bem alto passa por cima
func _contra_mukuro() -> void:
	var mk := get_tree().get_first_node_in_group("mukuro")
	if mk == null or mk.morto or mk.agarrado != null:
		return
	var d: Vector2 = mk.global_position - global_position
	if absf(d.x) < 70.0 and d.y > -150.0 and d.y < 60.0:
		if mk.imune_projeteis():
			Efeitos.de(self).numero(mk.global_position + Vector2(0, -320), "Barreira", Color("d9c2ff"))
		elif not mk.aparar_golpe(null):
			mk.golpe_chefe(dano, lado, null)
		queue_free()


func _contra_alvos() -> void:
	for a in get_tree().get_nodes_in_group("alvos"):
		if acertou.has(a):
			continue
		var d: Vector2 = a.global_position - global_position
		if absf(d.x) < 90.0 and absf(d.y) < 160.0:
			acertou.append(a)
			a.levar_golpe(DANO, lado, true, a.global_position + Vector2(0, -130))
