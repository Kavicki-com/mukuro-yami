extends Node2D
## Projéteis dos inimigos (updProj no HTML):
## flecha (arqueiro), lança (arremessador), shuriken (Kagerō e Mukade), orbe (Yomikage).
## O Mukuro rebate com a espada no meio do corte, apara, agacha (flecha e lança) ou esquiva.
## Orbe aparado volta e acerta o chefe.

var tipo := "flecha"
var g := 520.0
var vel := Vector2.ZERO
var dano := 14.0
var t := 0.0
var espera := 0.0           # orbes saem um depois do outro
var segue := false          # orbe que persegue o Mukuro no começo
var meu := false            # orbe rebatido: agora é do Mukuro
var mk: CharacterBody2D

const ROXO := Color("c88cff")
# bola de caveira (docs/gemini/chefes/chefe_yomikage_orbe_efeito.png): [x, y, largura, altura, centro x, centro y].
# Do Yomikage e do monge. O 9º quadro repete o 1º e fica de fora.
const TEX_ORBE := preload("res://assets/objetos/at_orbe_caveira.webp")
const ORBE := [[0, 0, 249, 188, 184, 94], [253, 0, 267, 204, 197, 101], [524, 0, 277, 219, 208, 110], [805, 0, 286, 246, 210, 125], [1095, 0, 305, 255, 213, 131], [1404, 0, 278, 241, 200, 127], [1686, 0, 269, 220, 197, 109], [1959, 0, 267, 208, 196, 103]]
var tamanho := 0.62         # o monge usa menor


func _ready() -> void:
	mk = get_tree().get_first_node_in_group("mukuro")
	var s: Sprite2D = $Sprite
	match tipo:
		"lanca":
			s.region_rect = Rect2(422, 382, 420, 34)
			s.offset = Vector2(-210, -17)
			s.scale = Vector2.ONE * 0.64286
		"shuriken":
			s.region_rect = Rect2(844, 95, 301, 321)
			s.offset = Vector2(-150.5, -160.5)
			s.scale = Vector2.ONE * 0.17445
		"orbe":
			add_to_group("orbes")
			s.texture = TEX_ORBE
			_quadro_orbe()
		_:
			s.region_rect = Rect2(0, 350, 420, 66)
			s.offset = Vector2(-210, -33)
			s.scale = Vector2.ONE * 0.35714 * 0.62
	if tipo != "shuriken":
		rotation = vel.angle()
	visible = espera <= 0.0


## a chama fica para trás: a bola vira para onde vai, sem ficar de cabeça para baixo indo para a esquerda
func _quadro_orbe() -> void:
	var s: Sprite2D = $Sprite
	var q: Array = ORBE[int(t * 14.0) % ORBE.size()]
	s.region_rect = Rect2(q[0], q[1], q[2], q[3])
	s.offset = Vector2(-q[4], -q[5])
	rotation = vel.angle()
	s.scale = Vector2(tamanho, -tamanho if vel.x < 0.0 else tamanho)
	s.modulate = Color(1.25, 1.2, 1.3) if meu else Color.WHITE


func _process(delta: float) -> void:
	var dt := Impacto.dt(delta)
	if dt <= 0.0:
		return
	if espera > 0.0:
		espera -= dt
		visible = espera <= 0.0
		return
	t += dt
	var fx := Efeitos.de(self)
	if tipo == "orbe":
		_orbe(dt, fx)
		return
	vel.y += g * dt
	global_position += vel * dt
	if tipo == "shuriken":
		rotation = t * 24.0
	else:
		rotation = vel.angle()
	if _bateu_no_chao(dt):
		fx.desenho("poeira", global_position, 0.22)
		Sons.tocar("impSoft", 0.3, 60, 1.4)
		queue_free()
		return
	if mk != null and not mk.morto and mk.agarrado == null:
		var p: Vector2 = mk.global_position
		# rebatida com a espada no meio do corte
		if mk.cortando() and absf(global_position.x - (p.x + mk.lado * 140.0)) < 130.0 and absf(global_position.y - (p.y - 170.0)) < 150.0:
			fx.desenho("aparar", global_position, 0.4)
			fx.numero(global_position + Vector2(0, -40), "Rebatida!", Color("e9d0ff"))
			Sons.variacao("iMetH", 3, 0.6, 40)
			queue_free()
			return
		var acerta: bool
		if mk.agachado:
			acerta = global_position.y > p.y - 105.0 and global_position.y < p.y + 10.0
		else:
			acerta = absf((p.y - 150.0) - global_position.y) < 120.0
		if absf(global_position.x - p.x) < 50.0 and acerta:
			if mk.imune_projeteis():   # aura do Kekkai-maru
				fx.desenho("aparar", global_position, 0.3)
				fx.numero(global_position + Vector2(0, -40), "Barreira", Color("d9c2ff"))
			elif mk.aparar_golpe(null):
				fx.numero(global_position + Vector2(0, -40), "Rebatida!", Color("9fd3cf"))
			elif mk.inv > 0.0:
				if mk.dash > 0.0:
					fx.numero(p + Vector2(0, -300), "Esquiva", Color("9fd3cf"))
			else:
				mk.ferir(dano, int(signf(vel.x)))
			queue_free()
			return
	if t > 3.0:
		queue_free()


func _bateu_no_chao(dt: float) -> bool:
	var q := PhysicsRayQueryParameters2D.create(global_position - vel * dt, global_position)
	q.collision_mask = 1
	if mk != null:
		q.exclude = [mk.get_rid()]
	return not get_world_2d().direct_space_state.intersect_ray(q).is_empty()


## a bola bateu: a caveira explode
func _estourar(fx: Node) -> void:
	fx.desenho("bola_impacto", global_position, tamanho * 1.4, -1 if vel.x < 0.0 else 1)


## corte do véu do Mukuro
func desfazer() -> void:
	if meu or espera > 0.0:
		return
	Efeitos.de(self).desenho("bola_cortada", global_position, tamanho * 1.1, -1 if vel.x < 0.0 else 1)
	queue_free()


## bola de energia do Yomikage
func _orbe(dt: float, fx: Node) -> void:
	if segue and t < 0.9 and mk != null:
		var alvo: Vector2 = mk.global_position + Vector2(0, -150)
		var a := (alvo - global_position).angle()
		var c := vel.angle()
		var d := wrapf(a - c, -PI, PI)
		vel = Vector2.from_angle(c + d * minf(1.0, dt * 1.6)) * vel.length()
	global_position += vel * dt
	if vel.y == 0.0:
		global_position.y += sin(t * 6.0) * 0.6
	if randf() < 0.6:
		fx.faiscas(global_position, 1, ROXO, 60, 0.3, 4, 0)
	_quadro_orbe()
	if _bateu_no_chao(dt):
		global_position -= vel.normalized() * 110.0 * tamanho   # estoura encostada, não enterrada
		_estourar(fx)
		queue_free()
		return
	if meu:
		for e in get_tree().get_nodes_in_group("chefes"):
			if e.estado != "morto" and absf(global_position.x - e.global_position.x) < 80.0 and absf(global_position.y - (e.global_position.y - 150.0)) < 160.0:
				e.levar_golpe(45.0, int(signf(vel.x)) if vel.x != 0.0 else 1, true, global_position)
				_estourar(fx)
				queue_free()
				return
		if t > 4.0:
			queue_free()
		return
	if mk == null or mk.morto or mk.agarrado != null:
		if t > 4.0:
			queue_free()
		return
	var p: Vector2 = mk.global_position
	var perto: bool = absf(global_position.x - p.x) < 55.0 and absf((p.y - 150.0) - global_position.y) < 110.0
	# aparar devolve o orbe
	if perto and mk.aparar_golpe(null):
		meu = true
		segue = false
		vel = Vector2(-vel.x * 1.3, -vel.y * 0.3)
		t = 0.0
		return
	if perto:
		if mk.imune_projeteis():   # aura do Kekkai-maru
			fx.numero(global_position + Vector2(0, -40), "Barreira", Color("d9c2ff"))
		elif mk.inv > 0.0:
			if mk.dash > 0.0:
				fx.numero(p + Vector2(0, -300), "Esquiva", Color("9fd3cf"))
		else:
			mk.ferir(dano, int(signf(vel.x)))
		_estourar(fx)
		queue_free()
		return
	if mk.cortando() and absf(global_position.x - (p.x + mk.lado * 160.0)) < 120.0 and absf(global_position.y - (p.y - 170.0)) < 140.0:
		fx.desenho("bola_cortada", global_position, tamanho * 1.1, -1 if vel.x < 0.0 else 1)
		fx.numero(global_position + Vector2(0, -40), "Rebatido!", Color("e9d0ff"))
		Sons.variacao("iMetH", 3, 0.6, 40)
		queue_free()
		return
	if t > 4.0:
		queue_free()
