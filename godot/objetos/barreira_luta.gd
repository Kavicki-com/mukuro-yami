extends StaticBody2D
## Barreira de maldição roxa da luta do mini chefe (inimigos/mini_chefe.gd): fecha os dois lados da arena
## enquanto a luta dura. O desenho é o do véu (objetos/veu.gd), mas esta é parede de luta: não entra em
## "alvos" nem em "veus", então a espada e o Corte do véu não fazem nada nela. Quem a põe e a desfaz é o mini chefe.
## A posição é o pé dela, no chão.

const COLUNA := preload("res://objetos/coluna_roxa.gd")

var _t := 0.0
var _some := -1.0
var _spr: Node2D


func _ready() -> void:
	z_index = 1
	var teto := COLUNA.ate_o_teto(self, global_position)
	var altura: float = teto[0]
	_spr = COLUNA.new()
	_spr.montar(altura)
	_spr.modulate.a = 0.0
	add_child(_spr)
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	# a céu aberto a parede passa do topo da sala, para ninguém pular por cima
	var parede := altura if teto[1] else maxf(altura + 400.0, 1600.0)
	r.size = Vector2(90, parede)
	f.shape = r
	f.position = Vector2(0, -parede / 2.0)
	add_child(f)
	_quadro(0)


func _quadro(i: int) -> void:
	_spr.quadro(i)


func _process(dt: float) -> void:
	_t += dt
	if _some >= 0.0:
		_some += dt
		_quadro(mini(5, 3 + int(_some / 0.14)))
		_spr.modulate.a = 1.0 - clampf((_some - 0.4) / 0.35, 0.0, 1.0)
		if _some > 0.75:
			queue_free()
		return
	_spr.modulate.a = clampf(_t / 0.3, 0.0, 1.0)
	_quadro([0, 1, 2, 1][int(_t * 5.0) % 4])


## a luta acabou (mini chefe vencido ou Mukuro morto): para de barrar na hora e some rasgando
func desfazer() -> void:
	if _some >= 0.0:
		return
	_some = 0.0
	for f in get_children():
		if f is CollisionShape2D:
			f.set_deferred("disabled", true)
