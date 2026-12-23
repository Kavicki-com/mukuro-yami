extends Sprite2D
## Riacho fundo, com correnteza. Quem cai perde vida e volta para o último lugar firme em que pisou.

@export var largura := 640.0
@export var fundura := 230.0
@export var dano := 15.0

const AFUNDA := 95.0       # quanto os pés passam da superfície até contar como queda
const FORA := 0.45         # tempo embaixo d'água
const ESPUMA := Color("bfe3e4")

var _firme := Vector2.ZERO
var _t := 0.0
var _mk: CharacterBody2D


func _ready() -> void:
	texture = preload("res://assets/cenario/bb_agua.webp")
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	centered = false
	region_enabled = true
	region_rect = Rect2(0, 0, largura, fundura)
	z_index = 3
	var m := ShaderMaterial.new()
	m.shader = preload("res://objetos/agua.gdshader")
	m.set_shader_parameter("altura", fundura)
	material = m


func _dentro(p: Vector2) -> bool:
	return p.x > global_position.x and p.x < global_position.x + largura and p.y > global_position.y + AFUNDA


func _physics_process(dt: float) -> void:
	if _mk == null:
		_mk = get_tree().get_first_node_in_group("mukuro")
		if _mk == null:
			return
		_firme = _mk.global_position
	if _t > 0.0:
		_t -= dt
		if _t <= 0.0:
			_devolver()
		return
	if _dentro(_mk.global_position):
		_afundar()
	elif _mk.is_on_floor() and _chao(-45.0) and _chao(45.0):
		_firme = _mk.global_position
	for e in get_tree().get_nodes_in_group("inimigos"):
		if _dentro(e.global_position):
			_espirrar(e.global_position.x)
			e.queue_free()


func _chao(dx: float) -> bool:
	var de := _mk.global_position + Vector2(dx, -20)
	var q := PhysicsRayQueryParameters2D.create(de, de + Vector2(0, 45))
	q.exclude = [_mk.get_rid()]
	return not get_world_2d().direct_space_state.intersect_ray(q).is_empty()


func _espirrar(x: float) -> void:
	var p := Vector2(x, global_position.y + 10.0)
	Efeitos.de(self).faiscas(p, 26, ESPUMA, 620, 0.6, 7, 1500)
	Efeitos.de(self).faiscas(p, 14, Color("4f9aa3"), 380, 0.5, 9, 1300)
	Sons.tocar("impSoft", 0.7, 60, 0.55)


func _afundar() -> void:
	_espirrar(_mk.global_position.x)
	_t = FORA
	_mk.visible = false
	_mk.velocity = Vector2.ZERO
	_mk.set_physics_process(false)


func _devolver() -> void:
	_mk.global_position = _firme
	_mk.reset_physics_interpolation()
	_mk.visible = true
	_mk.set_physics_process(true)
	if not _mk.morto:
		_mk.ferir(dano, 0)
		_mk.velocity = Vector2.ZERO
		_mk.inv = 1.2
