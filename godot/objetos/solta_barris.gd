extends Node2D
## De tempos em tempos solta um barril que rola (objetos/barril.gd). A posição do nó é o chão onde ele aparece.
## Um barril de pé treme antes de tombar: é o aviso.

@export_enum("Direita:1", "Esquerda:-1") var lado := 1
@export var intervalo := 3.4
@export var comeco := 0.0
@export var dano := 22.0
## segundos que cada barril rola antes de sumir
@export var dura := 9.0
## só solta com o Mukuro a esta distância (em pixels)
@export var alcance := 2200.0

const BARRIL := preload("res://objetos/barril.gd")

var _t := 0.0
var _spr: Sprite2D
var _mk: Node2D


func _ready() -> void:
	z_index = -1
	_t = comeco
	_spr = Sprite2D.new()
	_spr.texture = BARRIL.TEX
	_spr.centered = false
	_spr.region_enabled = true
	_spr.region_rect = Rect2(0, 0, 156, BARRIL.ALTURA)
	_spr.offset = Vector2(-78, -BARRIL.CHAO)
	_spr.scale = Vector2(BARRIL.ESCALA * lado, BARRIL.ESCALA)
	add_child(_spr)


func _process(delta: float) -> void:
	var dt := Impacto.dt(delta)
	if _mk == null:
		_mk = get_tree().get_first_node_in_group("mukuro")
		return
	_t += dt
	var falta := intervalo - _t
	_spr.position.x = sin(_t * 60.0) * 3.0 if falta < 0.6 else 0.0
	_spr.modulate.a = minf(1.0, _t / 0.5)      # o próximo aparece aos poucos
	if falta > 0.0:
		return
	if _mk.global_position.distance_to(global_position) > alcance:
		_t = minf(_t, intervalo)
		return
	_t = 0.0
	var b := Node2D.new()
	b.set_script(BARRIL)
	b.lado = lado
	b.dano = dano
	b.dura = dura
	b.position = position
	get_parent().add_child(b)
	Sons.tocar("iWoodM0", 0.4, 60, 0.8)
