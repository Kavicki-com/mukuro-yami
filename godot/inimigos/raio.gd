extends Node2D
## Raio do Yomikage (BOLTS no HTML): marca no chão por 0,75 s, depois cai e acerta quem estiver a 85 px.
## Desenho: docs/gemini/chefes/chefe_yomikage_raio_efeito.png (0 marca no chão, 1 fio no céu, 2-4 raio, 5-8 some).

var dano := 29.0
var t := 0.0
var caiu := false
var mk: CharacterBody2D
var marca: Sprite2D
var raio: Sprite2D

const TEX := preload("res://assets/objetos/at_raio.webp")
# [x, y, largura, altura, apoio x, chão y]
const QUADROS := [[0, 0, 257, 190, 129, 154], [261, 0, 75, 531, 37, 904], [340, 0, 126, 914, 64, 906], [470, 0, 235, 936, 122, 908], [709, 0, 313, 958, 158, 912], [1026, 0, 246, 925, 122, 901], [1276, 0, 202, 905, 100, 891], [1482, 0, 183, 297, 81, 289], [1669, 0, 76, 45, 46, 39]]
const ESCALA := 1.15
const QUEDA := [[0.03, 2], [0.07, 3], [0.19, 4], [0.27, 5], [0.35, 6], [0.44, 7], [0.54, 8]]   # [até quando, quadro]


func _ready() -> void:
	mk = get_tree().get_first_node_in_group("mukuro")
	z_index = 5
	marca = _novo(0)
	raio = _novo(1)
	raio.visible = false
	visible = t >= 0.0


func _novo(i: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = TEX
	s.centered = false
	s.region_enabled = true
	s.scale = Vector2.ONE * ESCALA
	add_child(s)
	_por(s, i)
	return s


func _por(s: Sprite2D, i: int) -> void:
	var q: Array = QUADROS[i]
	s.region_rect = Rect2(q[0], q[1], q[2], q[3])
	s.offset = Vector2(-q[4], -q[5])


func _process(delta: float) -> void:
	var dt := Impacto.dt(delta)
	if dt <= 0.0:
		return
	t += dt
	visible = t >= 0.0
	if t >= 0.75 and not caiu:
		caiu = true
		Impacto.tremer(12.0)
		Impacto.clarao(Color("dfe8ff"), 0.25, 0.12)
		Sons.tocar("slamBig", 0.5, 40, 1.4)
		Efeitos.de(self).faiscas(global_position, 26, Color("e6eeff"), 700, 0.4, 5, 500)
		if mk != null and absf(mk.global_position.x - global_position.x) < 85.0 and absf(mk.global_position.y - global_position.y) < 400.0:
			mk.golpe_chefe(dano, int(signf(mk.global_position.x - global_position.x)) if mk.global_position.x != global_position.x else 1, null)
	_desenhar()
	if t >= 0.75 + QUEDA[-1][0]:
		queue_free()


func _desenhar() -> void:
	if t < 0.75:
		# a marca pisca cada vez mais forte; no fim aparece o fio de luz no céu
		marca.modulate.a = clampf(0.35 + 0.65 * t / 0.75 + sin(t * 40.0) * 0.12, 0.0, 1.0)
		raio.visible = t > 0.55
		return
	marca.visible = false
	raio.visible = true
	for q in QUEDA:
		if t - 0.75 < q[0]:
			_por(raio, q[1])
			return
