extends Sprite2D
## Riacho fundo, com correnteza. Quem cai perde vida e volta para o último lugar firme em que pisou.
## Com o passo da garça (Ryūga, Iwakuni) o Mukuro anda em cima enquanto tiver fôlego; ↓ mergulha.

@export var largura := 640.0
@export var fundura := 230.0
@export var dano := 15.0
## mar agitado: o passo da garça gasta mais fôlego (1 = água calma)
@export var esforco := 1.0

const AFUNDA := 95.0       # quanto os pés passam da superfície até contar como queda
const FORA := 0.95         # tempo afundando
const ESPUMA := Color("bfe3e4")
const CAMADA := 32           # só o Mukuro pisa na água
const GASTO_CORRE := 12.0   # fôlego por segundo (docs/mapa/mecanicas_poderes.csv)
const GASTO_PARADO := 6.0
const PASSO := 0.2          # tempo entre os círculos de luz

var _firme := Vector2.ZERO
var _t := 0.0
var _mk: CharacterBody2D
var _piso: CollisionShape2D
var _cansou := false
var _passo_t := 0.0
var _bolha := 0.0
var _anel_t := 0.0
var _aneis: Aneis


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
	var corpo := StaticBody2D.new()
	corpo.collision_layer = CAMADA
	corpo.collision_mask = 0
	_piso = CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(largura, 60)
	_piso.shape = r
	_piso.position = Vector2(largura / 2.0, 42)   # topo 12 px abaixo da superfície
	_piso.disabled = true
	corpo.add_child(_piso)
	add_child(corpo)
	_aneis = Aneis.new()
	add_child(_aneis)


func _dentro(p: Vector2) -> bool:
	return p.x > global_position.x and p.x < global_position.x + largura and p.y > global_position.y + AFUNDA


func _physics_process(dt: float) -> void:
	if _mk == null:
		_mk = get_tree().get_first_node_in_group("mukuro")
		if _mk == null:
			return
		_firme = _mk.global_position
		_mk.collision_mask |= CAMADA
	_garca(dt)
	if _t > 0.0:
		_t -= dt
		_afundando(dt)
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
			e.afogar()


func _garca(dt: float) -> void:
	var p := _mk.global_position
	var firme := _mk.is_on_floor() and _chao(0.0)
	if firme:
		_cansou = false
	var pode: bool = Progresso.poderes.get("garca", false) and _t <= 0.0 and not _mk.morto
	_piso.disabled = not pode or _cansou or Input.is_action_pressed("baixo") or p.y > global_position.y + 20.0
	if _piso.disabled or firme or not _mk.is_on_floor() or p.x < global_position.x or p.x > global_position.x + largura:
		return
	var corre := absf(_mk.velocity.x) > 60.0
	_mk.folego = maxf(0.0, _mk.folego - (GASTO_CORRE if corre else GASTO_PARADO) * esforco * dt)
	_mk.folego_t = maxf(_mk.folego_t, 0.3)
	if _mk.folego <= 0.0:
		_cansou = true
		_mk.sem_folego = 0.5
	_passo_t -= dt
	if _passo_t <= 0.0:
		_passo_t = PASSO if corre else PASSO * 3.0
		_aneis.lista.append([p.x - global_position.x, 0.0])
		if corre:
			Efeitos.de(self).faiscas(p, 4, ESPUMA, 200, 0.35, 4, 900)


func _chao(dx: float) -> bool:
	var de := _mk.global_position + Vector2(dx, -20)
	var q := PhysicsRayQueryParameters2D.create(de, de + Vector2(0, 45))
	q.collision_mask = 1
	q.exclude = [_mk.get_rid()]
	return not get_world_2d().direct_space_state.intersect_ray(q).is_empty()


func _espirrar(x: float) -> void:
	var p := Vector2(x, global_position.y + 10.0)
	Efeitos.de(self).faiscas(p, 26, ESPUMA, 620, 0.6, 7, 1500)
	Efeitos.de(self).faiscas(p, 14, Color("4f9aa3"), 380, 0.5, 9, 1300)
	# coroa de água: jatos dos dois lados
	for d in [-1.0, 1.0]:
		for k in 5:
			Efeitos.de(self).faiscas(p + Vector2(d * (12.0 + k * 11.0), -k * 16.0), 5, ESPUMA, 260.0 + k * 60.0, 0.7, 8 - k, 1500)
	Sons.tocar("impSoft", 0.7, 60, 0.55)


func _afundar() -> void:
	_espirrar(_mk.global_position.x)
	_t = FORA
	_bolha = 0.0
	_mk.atk = null
	_mk.dash = 0.0
	_mk.afogando = true
	_aneis.lista.append([_mk.global_position.x - global_position.x, 0.0])
	Sons.tocar("impDeep", 0.45, 40, 0.6)
	_mk.velocity = Vector2.ZERO
	_mk.set_physics_process(false)


## o corpo desce girando devagar, escurece e solta bolhas; os braços somem por último
func _afundando(dt: float) -> void:
	var q := 1.0 - _t / FORA
	_mk.global_position.y += lerpf(420.0, 170.0, q) * dt
	_mk.tempo += dt
	_mk._mostrar(_mk._quadro())
	_mk.sprite.rotation = -0.18 * smoothstep(0.0, 1.0, q) * _mk.lado
	_mk.modulate = Color(0.55, 0.8, 0.95, 1.0 - smoothstep(0.65, 1.0, q))
	_bolha -= dt
	if _bolha <= 0.0:
		_bolha = 0.07
		var x := _mk.global_position.x + randf_range(-45, 45)
		Efeitos.de(self).faiscas(Vector2(x, global_position.y + randf_range(20, 90)), 2, Color(0.85, 0.97, 1.0, 0.8), 40, 0.6, 5, -260)
	if _anel_t <= 0.0:
		_anel_t = 0.22
		_aneis.lista.append([_mk.global_position.x - global_position.x, 0.0])
	_anel_t -= dt


func _devolver() -> void:
	_mk.afogando = false
	_mk.sprite.rotation = 0.0
	_mk.modulate = Color.WHITE
	_mk.global_position = _firme
	_mk.reset_physics_interpolation()
	_mk.visible = true
	_mk.set_physics_process(true)
	if not _mk.morto:
		_mk.ferir(dano, 0)
		_mk.velocity = Vector2.ZERO
		_mk.inv = 1.2


## Círculos de luz que o passo da garça deixa na água.
class Aneis extends Node2D:
	const DURA := 0.9
	var lista := []

	func _process(dt: float) -> void:
		if lista.is_empty():
			return
		for a in lista:
			a[1] += dt
		lista = lista.filter(func(a): return a[1] < DURA)
		queue_redraw()

	func _draw() -> void:
		for a in lista:
			var q: float = a[1] / DURA
			draw_set_transform(Vector2(a[0], 13), 0.0, Vector2(1.0, 0.22))
			draw_arc(Vector2.ZERO, 14.0 + 74.0 * q, 0.0, TAU, 40, Color(0.78, 1.0, 0.62, 0.85 * (1.0 - q)), 5.0)
			draw_arc(Vector2.ZERO, 6.0 + 40.0 * q, 0.0, TAU, 32, Color(0.9, 1.0, 0.85, 0.6 * (1.0 - q)), 3.0)
