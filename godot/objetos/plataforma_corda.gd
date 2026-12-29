extends AnimatableBody2D
## Plataforma pendurada em duas cordas. A posição do nó é a ponta esquerda, na altura em que se pisa.
## Sozinha, sobe e desce sem parar; com "peso", só anda com o Mukuro em cima; com "par", as duas são um contrapeso:
## a que ele pisa desce e a outra sobe.
## Fica na camada da água e no grupo dos barcos: não conta como chão firme para onde o Mukuro volta depois de cair.

## quantos pixels ela anda (negativo = sobe)
@export var ate := -384.0
@export var velocidade := 130.0
@export var espera := 1.0
@export var peso := false
@export var par: NodePath
## até onde a corda sobe, em pixels acima do ponto mais alto: tem que chegar no teto, num galho ou fora da tela
@export var corda := 700.0
## de qual folha vem a tábua
@export var regiao := "os"
## começo do vai e volta (0 a 1), para desencontrar plataformas vizinhas
@export var comeco := 0.0

const LARG := 320.0
const CAMADA := 32

var _de := 0.0
var _q := 0.0          # 0 = onde foi posta, 1 = na outra ponta
var _ida := 1
var _parado := 0.0
var _outra: Node2D
var _cordas: Array[Node2D] = []
var _mk: CharacterBody2D
var _rangeu := 0.0


func _ready() -> void:
	add_to_group("barcos")
	collision_layer = CAMADA
	collision_mask = 0
	sync_to_physics = true
	z_index = -1
	_de = position.y
	_q = comeco
	if not par.is_empty():
		_outra = get_node(par)
	for x: float in [40.0, LARG - 40.0]:
		var c := Node2D.new()
		c.set_script(preload("res://objetos/apoio.gd"))
		c.tipo = "corda"
		c.position = Vector2(x, 16)
		c.modulate = Color(0.72, 0.74, 0.8)
		c.z_index = -1
		add_child(c)
		_cordas.append(c)
	for i in 5:
		var s := Sprite2D.new()
		s.texture = load("res://assets/pecas/%s_plataformas.png" % regiao)
		s.centered = false
		s.region_enabled = true
		s.region_rect = Rect2((15 + i) * 64, 20 * 64, 64, 64)
		s.position = Vector2(i * 64, -10)
		add_child(s)
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(LARG, 24)
	f.shape = r
	f.position = Vector2(LARG / 2.0, 12)
	f.one_way_collision = true
	add_child(f)
	position.y = _de + ate * _q
	_esticar()


func leva(mk: Node2D) -> bool:
	return absf(mk.global_position.y - global_position.y) < 14.0 and mk.global_position.x > global_position.x - 30.0 \
		and mk.global_position.x < global_position.x + LARG + 30.0


func _pisada() -> bool:
	return _mk != null and _mk.is_on_floor() and leva(_mk)


func _esticar() -> void:
	var topo := minf(_de, _de + ate) - corda
	for c in _cordas:
		c.altura = maxf(60.0, position.y - topo)


func _physics_process(delta: float) -> void:
	var dt := Impacto.dt(delta)
	if _mk == null:
		_mk = get_tree().get_first_node_in_group("mukuro")
		if _mk == null:
			return
		_mk.collision_mask |= CAMADA
	var passo := velocidade * dt / maxf(1.0, absf(ate))
	var antes := _q
	if _outra != null:
		var eu := _pisada()
		var ela: bool = _outra._pisada()
		if eu != ela:
			# desce a que tem o peso; "ate" positivo = descer
			_q = move_toward(_q, 1.0 if eu == (ate > 0.0) else 0.0, passo)
	elif peso:
		_q = move_toward(_q, 1.0 if _pisada() else 0.0, passo)
	elif _parado > 0.0:
		_parado -= dt
	else:
		_q = move_toward(_q, 1.0 if _ida > 0 else 0.0, passo)
		if _q == (1.0 if _ida > 0 else 0.0):
			_ida = -_ida
			_parado = espera
	position.y = _de + ate * _q
	_esticar()
	_rangeu -= dt
	if _q != antes and _rangeu <= 0.0 and _pisada():
		_rangeu = 1.1
		Sons.tocar("kCreak", 0.3, 80, 0.7)
