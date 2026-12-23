extends StaticBody2D
## Tábua solta: treme quando o Mukuro pisa, cai logo depois e volta depois de um tempo.

@export var aguenta := 0.55
@export var volta := 3.0
@export var regiao := "po"      # de qual folha vem a tábua

const LARG := 320.0

var _t := -1.0        # tempo pisado (-1 = ninguém pisou)
var _fora := 0.0      # tempo até voltar
var _vy := 0.0
var _spr: Sprite2D
var _forma: CollisionShape2D


func _ready() -> void:
	_spr = Sprite2D.new()
	_spr.texture = load("res://assets/pecas/%s_plataformas.png" % regiao)
	_spr.centered = false
	_spr.region_enabled = true
	_spr.region_rect = Rect2(704, 256, LARG, 64)
	_spr.position.y = -10
	_spr.z_index = -1
	add_child(_spr)
	_forma = CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(LARG, 24)
	_forma.shape = r
	_forma.position = Vector2(LARG / 2.0, 12)
	_forma.one_way_collision = true
	add_child(_forma)


func _physics_process(dt: float) -> void:
	if _fora > 0.0:
		_fora -= dt
		_vy += 2200.0 * dt
		_spr.position.y += _vy * dt
		_spr.modulate.a = maxf(0.0, _spr.modulate.a - dt * 1.6)
		if _fora <= 0.0:
			_voltar()
		return
	if _t < 0.0:
		var mk := get_tree().get_first_node_in_group("mukuro") as CharacterBody2D
		if mk != null and mk.is_on_floor() and absf(mk.global_position.y - global_position.y) < 12.0 \
				and mk.global_position.x > global_position.x - 24.0 and mk.global_position.x < global_position.x + LARG + 24.0:
			_t = 0.0
			Sons.tocar("kCreak", 0.5, 40, 1.3)
		return
	_t += dt
	_spr.position = Vector2(sin(_t * 70.0) * 3.0, -10.0 + absf(sin(_t * 52.0)) * 3.0)
	if _t >= aguenta:
		_fora = volta
		_vy = 60.0
		_forma.set_deferred("disabled", true)
		Sons.tocar("impSoft", 0.6, 40, 0.8)
		for i in 6:
			Efeitos.de(self).faiscas(global_position + Vector2(randf() * LARG, 8), 3, Color("7a5c3c"), 220, 0.6, 8, 1300)


func _voltar() -> void:
	_t = -1.0
	_vy = 0.0
	_spr.position = Vector2(0, -10)
	_forma.set_deferred("disabled", false)
	create_tween().tween_property(_spr, "modulate:a", 1.0, 0.25)
