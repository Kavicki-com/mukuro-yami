@tool
extends Node2D
## Casa atrás de um telhado em que se anda: o telhado inteiro, a parede de tábuas e os postes até o chão.
## A origem é o meio da cumeeira; "largura" é a parte reta de cima, "altura" vai até o chão.

const TELHA := preload("res://assets/cenario/rv_telhado_telha.webp")
const PALHA := preload("res://assets/cenario/rv_telhado_palha.webp")
const TABUA := preload("res://assets/pecas/vi_madeira.png")
const POSTES := preload("res://assets/cenario/rv_apoios.webp")

@export var largura := 320.0:
	set(v): largura = v; queue_redraw()
@export var altura := 400.0:
	set(v): altura = v; queue_redraw()
@export var palha := false:
	set(v): palha = v; queue_redraw()


func _draw() -> void:
	var tex: Texture2D = PALHA if palha else TELHA
	var k := (largura + 16.0) / (1030.0 if palha else 875.0)
	var tam := tex.get_size() * k
	var x0 := -tam.x / 2.0 + 102.0 * k
	var x1 := -tam.x / 2.0 + 1174.0 * k
	var topo := tam.y - 6.0
	var y := topo
	while y < altura:
		var h := minf(512.0, altura - y)
		var x := x0
		while x < x1:
			var w := minf(512.0, x1 - x)
			draw_texture_rect_region(TABUA, Rect2(x, y, w, h), Rect2(0, 0, w, h), Color(0.62, 0.62, 0.68))
			x += w
		for i in 3:
			var px := lerpf(x0 + 14.0, x1 - 14.0, i / 2.0)
			draw_texture_rect_region(POSTES, Rect2(px - 14, y, 28, h), Rect2(40, 80, 42, minf(250.0, h)))
		y += h
	draw_texture_rect(tex, Rect2(Vector2(-tam.x / 2.0, 0), tam), false)
