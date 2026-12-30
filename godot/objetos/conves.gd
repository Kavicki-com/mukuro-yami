extends AnimatableBody2D
## Convés de barco que balança: o piso inclina de um lado para o outro e quem está em cima escorrega para baixo.
## A posição do nó é o meio do convés, na altura em que se pisa.

@export var largura := 2816.0
## inclinação máxima, em graus
@export var graus := 2.6
## segundos de um balanço completo
@export var ciclo := 7.0
## empurrão na inclinação máxima, em pixels por segundo
@export var escorrega := 150.0

const CHAO := preload("res://assets/pecas/mi_chao.png")      # os mesmos blocos de chão da região
const ALTO := 224.0      # do piso ao fundo do casco

var _t := 0.0
var _mk: CharacterBody2D


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	sync_to_physics = false
	z_index = -1
	var n := int(largura / 64.0)
	for i in n:
		for l in 5:      # a linha 0 é a beira de cima da pedra; as outras, o corpo do bloco
			var c := Vector2i(1 + i % 8, l)
			if i == 0:
				c = Vector2i(17, l) if l < 3 else Vector2i(15, 9)
			elif i == n - 1:
				c = Vector2i(12, l) if l < 3 else Vector2i(16, 9)
			var s := Sprite2D.new()
			s.texture = CHAO
			s.centered = false
			s.region_enabled = true
			s.region_rect = Rect2(Vector2(c) * 64.0, Vector2(64, 64))
			s.position = Vector2(-largura / 2.0 + i * 64, (l - 1) * 64)
			add_child(s)
	var r := RectangleShape2D.new()
	r.size = Vector2(largura, ALTO)
	var f := CollisionShape2D.new()
	f.shape = r
	f.position = Vector2(0, ALTO / 2.0)
	add_child(f)


## altura do piso naquele x
func piso(x: float) -> float:
	return global_position.y + (x - global_position.x) * tan(rotation)


func _em_cima(p: Vector2, folga: float) -> bool:
	return absf(p.x - global_position.x) < largura / 2.0 and absf(p.y - piso(p.x)) < folga


func _physics_process(delta: float) -> void:
	var antes := rotation
	_t += Impacto.dt(delta)
	var levados: Array[Node2D] = []
	for e: Node2D in get_tree().get_nodes_in_group("inimigos"):
		if _em_cima(e.global_position, 9.0):
			levados.append(e)
	rotation = deg_to_rad(graus) * sin(_t * TAU / ciclo)
	# os inimigos andam pela posição, não pela física: sobem e descem junto com o piso
	for e in levados:
		e.global_position.y = piso(e.global_position.x)
	if _mk == null:
		_mk = get_tree().get_first_node_in_group("mukuro")
	if _mk != null and _mk.is_on_floor() and _em_cima(_mk.global_position, 24.0) and antes != rotation:
		_mk.vento += escorrega * sin(_t * TAU / ciclo)
