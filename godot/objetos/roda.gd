extends Sprite2D
## Roda d'água: gira devagar e espirra onde as pás entram na água.

@export var giro := 0.22       # radianos por segundo
## distância do eixo até a água (0 = sem respingo)
@export var agua := 0.0

var _t := 0.0


func _ready() -> void:
	texture = preload("res://assets/cenario/vi_roda.webp")
	z_index = -6


func _process(delta: float) -> void:
	var dt := Impacto.dt(delta)
	rotation += giro * dt
	_t -= dt
	if agua > 0.0 and _t <= 0.0:
		_t = 0.3
		var meia := sqrt(maxf(0.0, 440.0 * 440.0 - agua * agua))
		Efeitos.de(self).faiscas(global_position + Vector2(randf_range(-meia, meia), agua), 3, Color("8fc3c9"), 160, 0.5, 4, 700)
