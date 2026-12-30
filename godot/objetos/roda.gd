extends Sprite2D
## Roda d'água: gira devagar e espirra onde as pás entram na água.

@export var giro := 0.22       # radianos por segundo
## distância do eixo até a água (0 = sem respingo)
@export var agua := 0.0
## quantas pás servem de plataforma (0 = nenhuma): sobem e descem com a roda, sempre deitadas
@export var pas := 0

const RAIO := 440.0

var _t := 0.0
var _pas: Array[AnimatableBody2D] = []


func _ready() -> void:
	texture = preload("res://assets/cenario/vi_roda.webp")
	z_index = 2      # na frente dos postes, das plataformas e do Mukuro; a água (3) cobre a parte de baixo
	for i in pas:
		_criar_pa.call_deferred()


func _criar_pa() -> void:
	var c := AnimatableBody2D.new()
	c.set_script(preload("res://objetos/pa_roda.gd"))
	c.position = _lugar(_pas.size())
	_pas.append(c)
	get_parent().add_child(c)


func _lugar(i: int) -> Vector2:
	return position + Vector2.from_angle(rotation + TAU * i / pas) * RAIO


func _physics_process(delta: float) -> void:
	rotation += giro * Impacto.dt(delta)
	for i in _pas.size():
		_pas[i].position = _lugar(i)


func _process(delta: float) -> void:
	var dt := Impacto.dt(delta)
	_t -= dt
	if agua > 0.0 and _t <= 0.0:
		_t = 0.3
		var meia := sqrt(maxf(0.0, 440.0 * 440.0 - agua * agua))
		Efeitos.de(self).faiscas(global_position + Vector2(randf_range(-meia, meia), agua), 3, Color("8fc3c9"), 160, 0.5, 4, 700)
