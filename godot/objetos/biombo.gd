extends StaticBody2D
## Biombo de papel: serve de cobertura (segura flecha e gente) até ser rasgado a golpes. Volta depois do descanso.
## A posição do nó é o pé, no meio.

@export var aguenta := 2

const TEX := preload("res://assets/cenario/ch_objetos.webp")
const REG := Rect2(746, 0, 247, 237)
const ESC := 1.15

var altura := 260.0         # para o golpe do Mukuro acertar
var _treme := 0.0
var _spr := Sprite2D.new()
var _forma := CollisionShape2D.new()


func _ready() -> void:
	z_index = -1
	_spr.texture = TEX
	_spr.region_enabled = true
	_spr.region_rect = REG
	_spr.centered = false
	_spr.offset = Vector2(-REG.size.x / 2.0, -REG.size.y + 6)
	_spr.scale = Vector2.ONE * ESC
	add_child(_spr)
	var r := RectangleShape2D.new()
	r.size = Vector2(70, 262)
	_forma.shape = r
	_forma.position = Vector2(0, -131)
	add_child(_forma)
	add_to_group("alvos")


func _process(dt: float) -> void:
	_treme = maxf(0.0, _treme - dt)
	_spr.position.x = sin(_treme * 70.0) * 9.0 * _treme / 0.25


func levar_golpe(_dano: float, dir: int, pesado: bool, ponto: Vector2) -> void:
	if aguenta <= 0:
		return
	aguenta -= 2 if pesado else 1
	_treme = 0.25
	var fx := Efeitos.de(self)
	fx.desenho("corte_impacto", ponto, 0.4, dir)
	fx.desenho("fx_lascas", ponto, 0.7, dir)
	Sons.tocar("impWood", 0.5, 40, 1.2)
	if aguenta <= 0:
		_rasgar(dir)


## as duas metades tombam e somem
func _rasgar(dir: int) -> void:
	remove_from_group("alvos")
	_forma.set_deferred("disabled", true)
	_spr.visible = false
	Sons.tocar("kCloth1", 0.7, 40, 0.8)
	for i in 2:
		var m := Sprite2D.new()
		m.texture = TEX
		m.region_enabled = true
		m.region_rect = Rect2(REG.position.x + i * REG.size.x / 2.0, 0, REG.size.x / 2.0, REG.size.y)
		m.centered = false
		m.offset = Vector2(-REG.size.x / 4.0, -REG.size.y + 6)
		m.scale = _spr.scale
		m.position.x = (i - 0.5) * REG.size.x / 2.0 * ESC
		add_child(m)
		var tw := create_tween().set_parallel()
		tw.tween_property(m, "rotation", (0.5 + i * 0.35) * PI / 2.0 * dir, 0.45).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(m, "position:x", m.position.x + dir * (40.0 + 50.0 * i), 0.45)
		tw.tween_property(m, "modulate:a", 0.0, 0.5).set_delay(0.6)
		tw.chain().tween_callback(m.queue_free)
