extends StaticBody2D
## Moita de bambu que fecha a estrada: só passa quem corta com a espada (2 golpes, 1 se for pesado).

## altura do corpo para o golpe acertar (do chão para cima)
var altura := 380.0
var vida := 2
var _t := 0.0

@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	if Mapa.feito.has(Mapa.chave(self)):
		queue_free()
		return
	add_to_group("alvos")


func levar_golpe(_dano: float, dir: int, pesado: bool, ponto: Vector2) -> void:
	if vida <= 0:
		return
	vida -= 2 if pesado else 1
	_t = 0.25
	Efeitos.de(self).desenho("corte_impacto", ponto, 0.52 if pesado else 0.38, dir)
	Sons.acerto(pesado)
	if vida <= 0:
		_cair(dir)


func _process(delta: float) -> void:
	_t = maxf(0.0, _t - Impacto.dt(delta))
	if vida > 0:
		sprite.rotation = sin(_t * 50.0) * 0.05 * (_t / 0.25)


func _cair(dir: int) -> void:
	Mapa.feito[Mapa.chave(self)] = true
	remove_from_group("alvos")
	($Corpo as CollisionShape2D).set_deferred("disabled", true)
	Efeitos.de(self).desenho("poeira", global_position, 0.7, dir)
	var tw := create_tween().set_parallel()
	tw.tween_property(sprite, "rotation", dir * 1.45, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(sprite, "modulate:a", 0.0, 0.35).set_delay(0.55)
	tw.chain().tween_callback(queue_free)
