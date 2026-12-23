@tool
extends Node2D
## O que segura uma plataforma: poste, travessa em X, andaime, bambu, pilar de pedra, estaca de píer ou corda.
## A origem fica embaixo da plataforma e o desenho desce "altura"; a corda sobe.

const TEX := preload("res://assets/cenario/rv_apoios.webp")
const PARTES := {
	"poste": Rect2(32, 38, 58, 377), "xis": Rect2(120, 38, 108, 377), "andaime": Rect2(248, 62, 126, 353),
	"bambu": Rect2(398, 38, 46, 377), "pedra": Rect2(474, 64, 86, 350), "pier": Rect2(587, 38, 69, 377),
	"corda": Rect2(682, 38, 94, 349),
}

@export_enum("poste", "xis", "andaime", "bambu", "pedra", "pier", "corda") var tipo := "poste":
	set(v): tipo = v; queue_redraw()
@export var altura := 300.0:
	set(v): altura = v; queue_redraw()


func _draw() -> void:
	var r: Rect2 = PARTES[tipo]
	var y := 0.0
	var vira := false
	while y < altura:
		var h := minf(r.size.y, altura - y)
		if tipo == "corda":   # do anel para cima; a argola só aparece embaixo
			var de := r if y == 0.0 else Rect2(r.position, Vector2(r.size.x, 240))
			h = minf(de.size.y, altura - y)
			draw_texture_rect_region(TEX, Rect2(-r.size.x / 2.0, -y - h, r.size.x, h), Rect2(de.position + Vector2(0, de.size.y - h), Vector2(r.size.x, h)))
		elif vira:            # emenda espelhada, para não aparecer degrau
			draw_set_transform(Vector2(0, y + h), 0.0, Vector2(1, -1))
			draw_texture_rect_region(TEX, Rect2(-r.size.x / 2.0, 0, r.size.x, h), Rect2(r.position + Vector2(0, r.size.y - h), Vector2(r.size.x, h)))
			draw_set_transform(Vector2.ZERO)
		else:
			draw_texture_rect_region(TEX, Rect2(-r.size.x / 2.0, y, r.size.x, h), Rect2(r.position, Vector2(r.size.x, h)))
		y += h
		vira = not vira
