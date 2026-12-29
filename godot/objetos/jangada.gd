extends AnimatableBody2D
## Jangada solta na correnteza: desce o rio num sentido só, afunda no fim e surge de novo no começo.
## A posição do nó é a ponta esquerda, na altura em que se pisa. Não conta como chão firme para voltar depois de cair.

## onde ela some, em pixels da sala (ponta esquerda)
@export var ate := 0.0
@export var velocidade := 130.0
## ponto do trajeto em que começa (0 a 1), para desencontrar jangadas do mesmo rio
@export var comeco := 0.0

const LARG := 320.0
const TEX := preload("res://assets/pecas/iw_plataformas.png")
const SOBE := 0.7        # segundos para surgir e para afundar
const FUNDO := 150.0

var _de := 0.0
var _y := 0.0
var _t := 0.0
var _dura := 1.0
var _forma := CollisionShape2D.new()


func _ready() -> void:
	add_to_group("barcos")
	collision_layer = 32
	collision_mask = 0
	sync_to_physics = true
	z_index = -1
	_de = position.x
	_y = position.y
	_dura = maxf(0.1, absf(ate - _de) / velocidade)
	_t = comeco * _dura
	for i in 5:
		var s := Sprite2D.new()
		s.texture = TEX
		s.centered = false
		s.region_enabled = true
		s.region_rect = Rect2((15 + i) * 64, 20 * 64, 64, 64)
		s.position = Vector2(i * 64, -10)
		add_child(s)
	var r := RectangleShape2D.new()
	r.size = Vector2(LARG, 24)
	_forma.shape = r
	_forma.position = Vector2(LARG / 2.0, 12)
	_forma.one_way_collision = true
	add_child(_forma)


func leva(mk: Node2D) -> bool:
	return absf(mk.global_position.y - global_position.y) < 14.0 and mk.global_position.x > global_position.x - 30.0 \
		and mk.global_position.x < global_position.x + LARG + 30.0


func _physics_process(delta: float) -> void:
	_t += Impacto.dt(delta)
	var total := _dura + SOBE * 2.0
	if _t >= total:
		_t -= total
		position = Vector2(_de, _y + FUNDO)
		reset_physics_interpolation()
	var anda := clampf((_t - SOBE * 0.5) / _dura, 0.0, 1.0)
	var fundo := 0.0
	if _t < SOBE:
		fundo = FUNDO * pow(1.0 - _t / SOBE, 2.0)
	elif _t > total - SOBE:
		fundo = FUNDO * pow(1.0 - (total - _t) / SOBE, 2.0)
	_forma.disabled = fundo > FUNDO * 0.6
	position = Vector2(lerpf(_de, ate, anda), _y + fundo + sin(_t * 1.9) * 2.5)
