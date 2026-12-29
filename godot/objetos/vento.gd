extends Node2D
## Rajada: empurra o Mukuro enquanto ele está na faixa. A posição do nó é o canto de cima à esquerda.
## Sopra e para, em ciclos; os riscos no ar engrossam um pouco antes de ela começar. A esquiva passa por ela.

@export var tamanho := Vector2(1536, 864)
## pixels por segundo (negativo = para a esquerda); a corrida do Mukuro é 560
@export var forca := -330.0
@export var sopra := 2.4
@export var para := 2.0
@export var comeco := 0.0

const RISCOS := 46

var _t := 0.0
var _v := 0.0                 # força agora (0 a 1)
var _p := PackedVector3Array()     # x, y, comprimento
var _mk: CharacterBody2D


func _ready() -> void:
	z_index = 5
	_t = comeco
	for i in RISCOS:
		_p.append(Vector3(randf() * tamanho.x, randf() * tamanho.y, randf_range(60, 190)))


func _physics_process(delta: float) -> void:
	var dt := Impacto.dt(delta)
	_t = fmod(_t + dt, sopra + para)
	var soprando := _t > para
	_v = move_toward(_v, 1.0 if soprando else 0.0, dt / 0.35)
	if _mk == null:
		_mk = get_tree().get_first_node_in_group("mukuro")
		if _mk == null:
			return
	if _v > 0.0 and Rect2(global_position, tamanho).has_point(_mk.global_position + Vector2(0, -60)) and not _mk.afogando:
		# no chão ele se firma: a rajada pega mais em quem está no ar
		_mk.vento += forca * _v * (0.45 if _mk.is_on_floor() else 1.0)


func _process(delta: float) -> void:
	var aviso := clampf(1.0 - (para - _t) / 0.7, 0.0, 1.0) * 0.35 if _t <= para else 0.0
	var f := maxf(_v, aviso)
	for i in _p.size():
		var r := _p[i]
		r.x += signf(forca) * (120.0 + 1500.0 * f) * delta
		if r.x < 0.0 or r.x > tamanho.x:
			r.x = tamanho.x if r.x < 0.0 else 0.0
			r.y = randf() * tamanho.y
		_p[i] = r
	modulate.a = 0.06 + 0.5 * f
	queue_redraw()


func _draw() -> void:
	for r in _p:
		var fim := clampf(r.x - signf(forca) * r.z, 0.0, tamanho.x)
		draw_line(Vector2(r.x, r.y), Vector2(fim, r.y + 5.0), Color(0.82, 0.9, 0.95, 0.7), 2.5, true)
