extends AnimatableBody2D
## Barco de pescador: vai e volta na água levando quem estiver em cima (plataforma móvel).
## A posição do nó é a ponta esquerda do convés; a água (objetos/agua.gd) passa na frente do casco.
## Fica na camada da água: não conta como chão firme para onde o Mukuro volta depois de cair.

## até onde a ponta esquerda vai, em pixels da sala
@export var ate := 0.0
@export var velocidade := 85.0
@export var espera := 1.1
## começa na outra ponta
@export var invertido := false
## água em que ele boia (só quando ela sobe e desce)
@export var agua: NodePath
## casco furado: segundos com o Mukuro em cima até ir para o fundo (0 = não afunda). Volta a boiar quando ele sai
@export var afunda := 0.0

const LARG := 320.0

var _de := 0.0
var _y := 0.0
var _t := 0.0
var _ida := 1
var _parado := 0.0
var _agua: Node2D
var _peso := 0.0
var _fundo := 0.0
var _borda := 0.0      # altura do convés em relação à água


func _ready() -> void:
	add_to_group("barcos")
	collision_layer = 32
	collision_mask = 0
	sync_to_physics = true
	z_index = -1
	_de = position.x
	_y = position.y
	if not agua.is_empty():
		_agua = get_node(agua)
		_borda = _y - (_agua._baixa if _agua.is_node_ready() else _agua.position.y)
	if invertido:
		position.x = ate
		_ida = -1
	for i in 5:
		var s := Sprite2D.new()
		s.texture = preload("res://assets/pecas/po_plataformas.png")
		s.centered = false
		s.region_enabled = true
		s.region_rect = Rect2((8 + i) * 64, 20 * 64, 64, 64)
		s.position = Vector2(i * 64, -10)
		add_child(s)
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(LARG, 24)
	f.shape = r
	f.position = Vector2(LARG / 2.0, 12)
	f.one_way_collision = true
	add_child(f)


func leva(mk: Node2D) -> bool:
	return absf(mk.global_position.y - global_position.y) < 14.0 and mk.global_position.x > global_position.x - 30.0 \
		and mk.global_position.x < global_position.x + LARG + 30.0


func _physics_process(delta: float) -> void:
	var dt := Impacto.dt(delta)
	_t += dt
	var x := position.x
	if _parado > 0.0:
		_parado -= dt
	else:
		var fim := ate if _ida > 0 else _de
		var resta := absf(fim - x)
		# freia chegando na ponta e ganha velocidade saindo dela
		var v := velocidade * clampf(minf(resta, LARG * 0.02 + absf(x - (_de if _ida > 0 else ate))) / 60.0, 0.15, 1.0)
		x = move_toward(x, fim, v * dt)
		if is_equal_approx(x, fim):
			_ida = -_ida
			_parado = espera
	if _agua != null:
		_y = _agua.position.y + _borda
	if afunda > 0.0:
		_afundar(dt)
	position = Vector2(x, _y + _fundo + sin(_t * 1.7) * 2.5)


func _afundar(dt: float) -> void:
	var mk := get_tree().get_first_node_in_group("mukuro") as CharacterBody2D
	if mk != null and mk.is_on_floor() and leva(mk):
		_peso = minf(afunda, _peso + dt)
	else:
		_peso = maxf(0.0, _peso - dt * 0.6)
	_fundo = 170.0 * pow(_peso / afunda, 2.2)
