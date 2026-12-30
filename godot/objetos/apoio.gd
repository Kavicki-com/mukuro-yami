@tool
extends Node2D
## O que segura uma plataforma: poste, travessa em X, andaime, bambu, pilar de pedra, estaca de píer, corda ou raiz.
## A origem fica embaixo da plataforma e o desenho desce "altura"; a corda e a raiz sobem.

const TEX := preload("res://assets/cenario/rv_apoios.webp")
const RAIZES := preload("res://assets/pecas/ky_plataformas.png")
const RAIZ := Rect2(512, 508, 320, 62)   # galho retorcido
const PARTES := {
	"poste": Rect2(32, 38, 58, 377), "xis": Rect2(120, 38, 108, 377), "andaime": Rect2(248, 62, 126, 353),
	"bambu": Rect2(398, 38, 46, 377), "pedra": Rect2(474, 64, 86, 350), "pier": Rect2(587, 38, 69, 377),
	"corda": Rect2(682, 38, 94, 349),
}

@export_enum("poste", "xis", "andaime", "bambu", "pedra", "pier", "corda", "raiz", "pilha") var tipo := "poste":
	set(v): tipo = v; queue_redraw()
@export var altura := 300.0:
	set(v): altura = v; queue_redraw()
@export var textura: Texture2D       # a pilha repete a própria plataforma, camada por camada
@export var pedaco := Rect2()


func _draw() -> void:
	if tipo == "raiz":
		_raiz()
		return
	if tipo == "pilha":
		var c := 0
		var n := maxi(1, roundi(altura / pedaco.size.y))   # camadas inteiras: a última fecha no chão
		var hp := altura / n
		var yp := 0.0
		while textura != null and c < n:
			draw_texture_rect_region(textura, Rect2(-pedaco.size.x / 2.0 + (6.0 if c % 2 else -6.0), yp, pedaco.size.x, hp), pedaco)
			yp += hp
			c += 1
		return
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


## um pedaço de corda amarrado na ponta de um galho retorcido que desce do alto
func _raiz() -> void:
	var r: Rect2 = PARTES["corda"]
	const CORDA := 150.0
	draw_texture_rect_region(TEX, Rect2(-r.size.x / 2.0, -CORDA, r.size.x, CORDA), Rect2(r.position + Vector2(0, r.size.y - CORDA), Vector2(r.size.x, CORDA)))
	var tam := RAIZES.get_size()
	for lado: float in [-1.0, 1.0]:      # cada perna da corda sai da ponta de um galho
		var antes := []
		var y := CORDA - 34.0
		while y < altura + 24.0:
			var d := y - (CORDA - 34.0)
			var meio := lado * 24.0 + sin(y * 0.0085 + lado * 1.3) * 11.0 * smoothstep(0.0, 160.0, d)
			var larg := lerpf(3.0, 13.0, smoothstep(0.0, 130.0, d))
			# o desenho vai e volta ao longo do galho, sem emenda
			var u := RAIZ.position.x + pingpong(d * 1.3 + (90.0 if lado > 0.0 else 0.0), RAIZ.size.x - 8.0) + 4.0
			var agora := [Vector2(meio - larg, -y), Vector2(meio + larg, -y), Vector2(u, RAIZ.position.y + 3.0) / tam, Vector2(u, RAIZ.end.y - 3.0) / tam]
			if not antes.is_empty():
				draw_primitive(PackedVector2Array([antes[0], antes[1], agora[1], agora[0]]), PackedColorArray([Color(0.85, 0.85, 0.85)]), PackedVector2Array([antes[2], antes[3], agora[3], agora[2]]), RAIZES)
			antes = agora
			y += 16.0
