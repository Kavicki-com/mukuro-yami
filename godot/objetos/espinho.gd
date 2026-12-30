class_name Espinho
extends Node2D
## Estacas no chão (mvDrawObs e mvObs no HTML): tiram 12% da vida máxima e empurram. Pula-se por cima.
## Inimigo não pisa por vontade própria, mas se machuca quando é empurrado.
## O nó fica na ponta esquerda, na linha do chão.

const ESTACAS := preload("res://assets/cenario/at_obj3.webp")
const PEIXES := preload("res://assets/cenario/at_fish.webp")
# x, y, largura, altura na folha; escala do HTML vezes 1,15
const Q := {
	"bambu": [[697, 0, 345, 420, 0.3]],
	"madeira": [[1044, 0, 398, 420, 0.3]],
	"peixe": [[0, 0, 97, 200, 0.63], [99, 0, 155, 200, 0.63], [256, 0, 154, 200, 0.63]],
}
const PASSO := {"bambu": 90.0, "madeira": 96.0, "peixe": 76.0}
const DANO := 0.12
const DANO_INIMIGO := 15.0

@export var largura := 192.0
@export_enum("bambu", "madeira", "peixe") var tipo := "madeira"

var _feridos := {}


func _ready() -> void:
	z_index = 1
	add_to_group("espinhos")
	var n := maxi(1 if largura < 100.0 else 2, roundi(largura / PASSO[tipo]))
	for i in n:
		var q: Array = Q[tipo][i % Q[tipo].size()]
		var s := Sprite2D.new()
		s.texture = PEIXES if tipo == "peixe" else ESTACAS
		s.centered = false
		s.region_enabled = true
		s.region_rect = Rect2(q[0], q[1], q[2], q[3])
		s.scale = Vector2(-q[4] if i % 2 else q[4], q[4])
		s.offset = Vector2(-q[2] / 2.0, -q[3])
		s.position = Vector2((i + 0.5) * largura / n, 10)
		s.modulate = Color(0.86, 0.88, 0.92)
		add_child(s)


## o ponto está em cima das estacas?
func pega(p: Vector2, folga := 14.0) -> bool:
	if _na_parede():
		return false
	return absf(p.y - global_position.y) < 14.0 and p.x > global_position.x + folga and p.x < global_position.x + largura - folga


## virado 90 graus: as estacas saem da parede e pegam quem encosta de lado, no ar também
func _na_parede() -> bool:
	return absf(sin(rotation)) > 0.7


func _espeta(pe: Vector2) -> bool:
	for alto: float in [20.0, 80.0, 140.0, 200.0]:
		var q := to_local(pe - Vector2(0, alto))
		if q.x > 6.0 and q.x < largura - 6.0 and q.y < 10.0 and q.y > -118.0:
			return true
	return false


## algum espinho da sala neste ponto
static func em(no: Node, p: Vector2) -> bool:
	for e in no.get_tree().get_nodes_in_group("espinhos"):
		if e.pega(p, 0.0):
			return true
	return false


func _physics_process(dt: float) -> void:
	var mk = get_tree().get_first_node_in_group("mukuro")
	if mk != null and not mk.morto and mk.inv <= 0.0 and mk.is_on_floor() and pega(mk.global_position):
		mk.ferir(roundf(mk.VIDA_MAX * DANO), -1 if mk.global_position.x < global_position.x + largura / 2.0 else 1)
		mk.velocity.y = -760.0
		mk.inv = 1.1   # dá tempo de sair das estacas largas
		Efeitos.de(self).numero(mk.global_position + Vector2(0, -300), "Espinhas!" if tipo == "peixe" else "Espinhos!", Color("ff9b7a"))
	if _na_parede() and mk != null and not mk.morto and mk.inv <= 0.0 and _espeta(mk.global_position):
		var fora := 1 if sin(rotation) > 0.0 else -1
		mk.ferir(roundf(mk.VIDA_MAX * DANO), fora)
		mk.inv = 1.1
		Efeitos.de(self).numero(mk.global_position + Vector2(0, -300), "Espinhos!", Color("ff9b7a"))
	for k in _feridos.keys():
		_feridos[k] -= dt
		if _feridos[k] <= 0.0:
			_feridos.erase(k)
	for e in get_tree().get_nodes_in_group("inimigos"):
		if e.estado == "morto" or e.no_ar or e.T.get("float", false) or _feridos.has(e.get_instance_id()) or not pega(e.global_position):
			continue
		_feridos[e.get_instance_id()] = 0.9
		e.levar_golpe(DANO_INIMIGO, -1 if e.global_position.x < global_position.x + largura / 2.0 else 1, false, e.global_position + Vector2(0, -60))
