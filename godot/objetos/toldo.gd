extends StaticBody2D
## Toldo de barraca: afunda com o peso do Mukuro e o lança para cima, mais alto que o pulo.
## Segurando ↓ ele não lança. A posição do nó é a ponta esquerda, na altura em que se pisa.

@export var lanca := 1.55          # quantas vezes a altura do pulo
@export var pe := 0.0              # quanto descem as estacas, em pixels

const LARG := 320.0
const TEX := preload("res://assets/pecas/on_plataformas.png")
const FUNDO := 26.0                # quanto afunda
const TEMPO := 0.2

var _t := -1.0
var _solta := 0.0
var _pano := Node2D.new()
var _forma := CollisionShape2D.new()


func _ready() -> void:
	z_index = -1
	if pe > 0.0:
		for x: float in [40.0, LARG - 40.0]:
			var c := Node2D.new()
			c.set_script(preload("res://objetos/apoio.gd"))
			c.tipo = "bambu"
			c.altura = pe
			c.position = Vector2(x, 14)
			c.modulate = Color(0.75, 0.77, 0.82)
			c.z_index = -2
			add_child(c)
	add_child(_pano)
	for i in 5:
		var s := Sprite2D.new()
		s.texture = TEX
		s.centered = false
		s.region_enabled = true
		s.region_rect = Rect2((11 + i) * 64, 16 * 64, 64, 64)
		s.position = Vector2(i * 64, -10)
		_pano.add_child(s)
	var r := RectangleShape2D.new()
	r.size = Vector2(LARG, 24)
	_forma.shape = r
	_forma.position = Vector2(LARG / 2.0, 12)
	_forma.one_way_collision = true
	add_child(_forma)


func _physics_process(delta: float) -> void:
	var dt := Impacto.dt(delta)
	var mk := get_tree().get_first_node_in_group("mukuro") as CharacterBody2D
	var em_cima := mk != null and mk.is_on_floor() and absf(mk.global_position.y - global_position.y - _pano.position.y) < 16.0 \
		and mk.global_position.x > global_position.x - 24.0 and mk.global_position.x < global_position.x + LARG + 24.0
	if _t < 0.0:
		_solta = maxf(0.0, _solta - dt * 3.0)
		_pano.position.y = -sin(_solta * 18.0) * 12.0 * _solta
		if em_cima and not Input.is_action_pressed("baixo"):
			_t = 0.0
			Sons.tocar("kCloth1", 0.6, 40, 0.8)
		return
	_t += dt
	_pano.position.y = FUNDO * sin(minf(1.0, _t / TEMPO) * PI / 2.0)
	if _t < TEMPO:
		return
	_t = -1.0
	_solta = 1.0
	if em_cima or (mk != null and mk.is_on_floor() and absf(mk.global_position.y - global_position.y) < 16.0 and absf(mk.global_position.x - global_position.x - LARG / 2.0) < LARG / 2.0 + 24.0):
		mk.velocity.y = -mk.PULO * sqrt(lanca) if "PULO" in mk else -1500.0 * sqrt(lanca)
		Sons.tocar("kCloth3", 0.7, 40, 1.1)
		Efeitos.de(self).desenho("poeira", mk.global_position, 0.5)
