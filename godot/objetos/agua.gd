extends Sprite2D
## Riacho fundo, com correnteza. Quem cai perde vida e volta para o último lugar firme em que pisou.
## Com o passo da garça (Ryūga, Iwakuni) o Mukuro anda em cima enquanto tiver fôlego; ↓ mergulha.

@export var largura := 640.0
@export var fundura := 230.0
@export var dano := 15.0
## mar agitado: o passo da garça gasta mais fôlego (1 = água calma)
@export var esforco := 1.0
@export_group("Sobe e desce")
## quantos pixels a água sobe a partir de onde o nó está (0 = parada)
@export var sobe := 0.0
## segundos para ir de um nível ao outro, e quanto espera em cada um
@export var leva := 4.0
@export var espera := 5.0
## começa cheia
@export var cheia := false
## com chave, não vai e volta sozinha: muda de nível quando a chave (Mapa.feito) aparece
@export var chave := ""
## valeta com chão: a água só é desenhada até ele. O nó fica 29 px abaixo do chão, que assim aparece seco na baixa
@export var raso := false
## vão sem água: não se vê nada, mas quem cai também perde vida e volta para o último lugar firme
@export var abismo := false
@export_group("")

const AFUNDA := 95.0       # quanto os pés passam da superfície até contar como queda
const FORA := 1.2          # tempo afundando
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
var _z := 0
var _baixa := 0.0        # altura do nó com a água baixa
var _nivel := 0.0        # 0 = baixa, 1 = cheia
var _mare := 0.0         # relógio do vai e volta


func _ready() -> void:
	texture = preload("res://assets/cenario/bb_agua.webp")
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	centered = false
	region_enabled = true
	region_rect = Rect2(0, 0, largura, fundura)
	z_index = 3
	_baixa = position.y
	fundura += sobe           # cheia, ela ainda alcança o fundo
	region_rect.size.y = fundura
	_nivel = 1.0 if cheia != (chave != "" and Mapa.feito.has(chave)) else 0.0
	_mare = 0.0 if _nivel == 0.0 else espera + leva
	position.y = _baixa - sobe * _nivel
	_cortar()
	if abismo:
		visible = false
	add_to_group("aguas")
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


func _dentro(p: Vector2) -> bool:
	return p.x > global_position.x and p.x < global_position.x + largura and p.y > global_position.y + AFUNDA


## a maré: espera baixa, enche, espera cheia, esvazia. Com chave, vai para o nível pedido e fica.
func _correr_mare(dt: float) -> void:
	if sobe <= 0.0:
		return
	if chave != "":
		_nivel = move_toward(_nivel, 1.0 if cheia != Mapa.feito.has(chave) else 0.0, dt / leva)
	else:
		_mare = fmod(_mare + dt, 2.0 * (espera + leva))
		var m := _mare
		if m < espera:
			_nivel = 0.0
		elif m < espera + leva:
			_nivel = (m - espera) / leva
		elif m < 2.0 * espera + leva:
			_nivel = 1.0
		else:
			_nivel = 1.0 - (m - 2.0 * espera - leva) / leva
	var antes := position.y
	position.y = _baixa - sobe * smoothstep(0.0, 1.0, _nivel)
	_cortar()
	if position.y < antes:
		_erguer(antes - position.y)


## enchendo, quem corre por cima com a garça sobe junto com a água
func _erguer(dy: float) -> void:
	if _mk == null or _piso.disabled or not _mk.is_on_floor():
		return
	var p := _mk.global_position
	if p.x > global_position.x and p.x < global_position.x + largura and absf(p.y - (global_position.y + dy + 12.0)) < 18.0:
		_mk.move_and_collide(Vector2(0, -dy))


func _cortar() -> void:
	if raso:
		region_rect.size.y = maxf(0.0, _baixa - 24.0 - position.y)
		visible = region_rect.size.y > 6.0


## chão que a água nunca cobre: só ele serve de lugar para onde voltar
func _seco(p: Vector2) -> bool:
	if sobe <= 0.0 or p.x < global_position.x or p.x > global_position.x + largura:
		return true
	return p.y < global_position.y - position.y + _baixa - sobe + AFUNDA


func _physics_process(dt: float) -> void:
	_correr_mare(Impacto.dt(dt))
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
	elif _mk.is_on_floor() and _seco(_mk.global_position) and _chao(-45.0) and _chao(45.0):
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
	_piso.disabled = abismo or not pode or _cansou or Input.is_action_pressed("baixo") or p.y > global_position.y + 20.0
	if _piso.disabled or firme or not _mk.is_on_floor() or p.y < global_position.y or p.x < global_position.x or p.x > global_position.x + largura:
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
		Efeitos.de(self).desenho("fx_agua_passo", Vector2(p.x, global_position.y + 13.0), 0.55)
		Sons.cena("ag_passo", 0.83 if corre else 0.5)


func _chao(dx: float) -> bool:
	var de := _mk.global_position + Vector2(dx, -20)
	var q := PhysicsRayQueryParameters2D.create(de, de + Vector2(0, 45))
	q.collision_mask = 1
	q.exclude = [_mk.get_rid()]
	return not get_world_2d().direct_space_state.intersect_ray(q).is_empty()


func _espirrar(x: float) -> void:
	if abismo:
		return
	var p := Vector2(x, global_position.y + 10.0)
	Efeitos.de(self).desenho("fx_agua_queda", p, 0.9)
	Sons.cena("ag_cai")


func _afundar() -> void:
	_espirrar(_mk.global_position.x)
	_t = FORA
	_bolha = 0.0
	_mk.atk = null
	_mk.dash = 0.0
	_mk.afogando = true
	_mk.afogo = 0.0
	_z = _mk.z_index
	_mk.z_index = z_index + 1   # na frente da água, senão ela esconde o corpo
	_mk.bau_t = 0.0
	if not abismo:
		get_tree().create_timer(0.25).timeout.connect(func() -> void: Sons.cena("ag_af"))
	_mk.velocity = Vector2.ZERO
	_mk.set_physics_process(false)


## o corpo desce inclinando para trás, escurece e solta bolhas
func _afundando(dt: float) -> void:
	var q := 1.0 - _t / FORA
	_mk.global_position.y += (900.0 if abismo else lerpf(300.0, 90.0, q)) * dt
	_mk.tempo += dt
	_mk.afogo = q
	_mk._mostrar(_mk._quadro())
	_mk.modulate = Color(0.55, 0.8, 0.95, 1.0 - smoothstep(0.65, 1.0, q))
	_bolha -= dt
	if _bolha <= 0.0 and not abismo:
		_bolha = 0.07
		var x := _mk.global_position.x + randf_range(-45, 45)
		Efeitos.de(self).faiscas(Vector2(x, global_position.y + randf_range(20, 90)), 2, Color(0.85, 0.97, 1.0, 0.8), 40, 0.6, 5, -260)


func _devolver() -> void:
	_mk.afogando = false
	_mk.z_index = _z
	_mk.modulate = Color.WHITE
	_mk.global_position = _firme
	_mk.reset_physics_interpolation()
	_mk.visible = true
	_mk.set_physics_process(true)
	if not _mk.morto:
		_mk.ferir(dano, 0)
		_mk.velocity = Vector2.ZERO
		_mk.inv = 1.2
