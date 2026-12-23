extends Node2D
## Orbe de maldição que vai e volta no caminho. Encostar machuca. A espada desfaz por um tempo; o corte do véu, de vez.

const TEX := preload("res://assets/objetos/at_orbe_caveira.webp")
const QUADROS := [[0, 0, 249, 188, 184, 94], [253, 0, 267, 204, 197, 101], [524, 0, 277, 219, 208, 110], [805, 0, 286, 246, 210, 125], [1095, 0, 305, 255, 213, 131], [1404, 0, 278, 241, 200, 127], [1686, 0, 269, 220, 197, 109], [1959, 0, 267, 208, 196, 103]]
const TAM := 0.62

## até onde ele vai, a partir de onde está
@export var ate := Vector2(400, 0)
@export var tempo := 3.2
@export var comeco := 0.0
@export var dano := 14.0
@export var volta := 5.0

var _t := 0.0
var _fora := 0.0
var _ini := Vector2.ZERO
var _spr := Sprite2D.new()
var _mk: CharacterBody2D


func _ready() -> void:
	add_to_group("orbes")
	z_index = 2
	_ini = position
	_t = comeco * tempo
	_spr.texture = TEX
	_spr.centered = false
	_spr.region_enabled = true
	add_child(_spr)


func _process(delta: float) -> void:
	var dt := Impacto.dt(delta)
	if dt <= 0.0:
		return
	if _mk == null:
		_mk = get_tree().get_first_node_in_group("mukuro")
	_t += dt
	var antes := position
	position = _ini + ate * (0.5 - 0.5 * cos(_t / tempo * TAU))
	var v := position - antes
	var q: Array = QUADROS[int(_t * 14.0) % QUADROS.size()]
	_spr.region_rect = Rect2(q[0], q[1], q[2], q[3])
	_spr.offset = Vector2(-q[4], -q[5])
	if v.length() > 0.05:
		_spr.rotation = v.angle()
		_spr.scale = Vector2(TAM, -TAM if v.x < 0.0 else TAM)
	if _fora > 0.0:
		_fora -= dt
		# volta aparecendo aos poucos, sem machucar enquanto isso
		_spr.modulate.a = clampf((0.8 - _fora) / 0.8, 0.0, 1.0) * 0.6
		return
	_spr.modulate.a = 1.0
	if _mk == null or _mk.morto:
		return
	var p: Vector2 = _mk.global_position
	if _mk.cortando() and absf(global_position.x - (p.x + _mk.lado * 160.0)) < 130.0 and absf(global_position.y - (p.y - 170.0)) < 160.0:
		Efeitos.de(self).desenho("bola_cortada", global_position, TAM * 1.1, _mk.lado)
		Sons.variacao("iMetH", 3, 0.6, 40)
		_fora = volta
		return
	if absf(global_position.x - p.x) < 60.0 and absf(global_position.y - (p.y - 140.0)) < 140.0 and _mk.inv <= 0.0:
		if _mk.imune_projeteis():
			return
		_mk.ferir(dano, 1 if p.x >= global_position.x else -1)
		Efeitos.de(self).desenho("bola_impacto", global_position, TAM * 1.4)
		_fora = volta


## corte do véu: não volta enquanto ele estiver na sala
func desfazer() -> void:
	Efeitos.de(self).desenho("bola_cortada", global_position, TAM * 1.3)
	queue_free()
