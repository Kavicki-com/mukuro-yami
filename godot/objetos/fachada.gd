@tool
extends Node2D
## Construção de madeira em volta de um bloco maciço: tábuas escuras, postes e vigas; com "telhado", o beiral de telha
## inteiro em cima. A origem é o meio do topo; "largura" e "altura" são as do bloco.

const TELHA := preload("res://assets/cenario/rv_telhado_telha.webp")
const TABUA := preload("res://assets/pecas/vi_madeira.png")
const APOIOS := preload("res://assets/cenario/rv_apoios.webp")
const POSTE := Rect2(36, 110, 50, 230)
const K := 0.42           # tamanho do telhado: a mesma telha para qualquer largura
const PONTA := 330.0      # pedaço da pintura que é ponta de telhado; o resto se repete
const TINTA := Color(0.07, 0.055, 0.05)

@export var largura := 640.0:
	set(v): largura = v; queue_redraw()
@export var altura := 256.0:
	set(v): altura = v; queue_redraw()
## quanto sobe por baixo do assoalho, para a viga encostar nas tábuas e a ponta do piso fechar
@export var sobe := 0.0:
	set(v): sobe = v; queue_redraw()
@export var telhado := false:
	set(v): telhado = v; queue_redraw()


func _draw() -> void:
	var x0 := -largura / 2.0
	var topo := 226.0 * K if telhado else -sobe
	var y := topo
	while y < altura:
		var h := minf(512.0, altura - y)
		var x := x0
		while x < -x0:
			var w := minf(1024.0, -x0 - x)
			draw_texture_rect_region(TABUA, Rect2(x, y, w, h), Rect2(0, 0, w, h), Color(0.66, 0.64, 0.68))
			x += w
		y += h
	var alt := altura - topo
	if alt > 20.0:
		var vaos := maxi(1, roundi(largura / 256.0))
		for i in vaos + 1:
			_viga(Vector2(lerpf(x0 + 13.0, -x0 - 13.0, float(i) / vaos), topo), alt, 26.0, false)
		var andares := maxi(1, roundi(alt / 288.0))
		for i in andares + 1:
			_viga(Vector2(x0, lerpf(topo + 11.0, altura - 11.0, float(i) / andares)), largura, 22.0, true)
	if telhado:
		_telhado(x0)


## pedaço de poste em pé ou deitado; a emenda vai e volta para não aparecer
func _viga(p: Vector2, comp: float, grossa: float, deitada: bool) -> void:
	draw_set_transform(p, -PI / 2.0 if deitada else 0.0, Vector2(1, 1))
	var d := 0.0
	var k := grossa / POSTE.size.x
	var vira := false
	while d < comp:
		var c := minf(POSTE.size.y * k, comp - d)
		var r := Rect2(-grossa / 2.0, d, grossa, c)
		var de := Rect2(POSTE.position, Vector2(POSTE.size.x, c / k))
		if vira:
			de.position.y = POSTE.end.y - c / k
		draw_texture_rect_region(APOIOS, r, de, Color(0.86, 0.84, 0.86))
		d += c
		vira = not vira
	draw_set_transform(Vector2.ZERO)


func _telhado(x0: float) -> void:
	var tam := TELHA.get_size()
	var fora := 105.0 * K        # a parede da pintura fica 105 para dentro do beiral
	var e := x0 - fora
	var d := -x0 + fora
	var p := minf(PONTA * K, (d - e) / 2.0)
	var h := tam.y * K
	draw_texture_rect_region(TELHA, Rect2(e, 0, p, h), Rect2(0, 0, p / K, tam.y))
	draw_texture_rect_region(TELHA, Rect2(d - p, 0, p, h), Rect2(tam.x - p / K, 0, p / K, tam.y))
	var meio := (tam.x - PONTA * 2.0)
	var vao := d - e - p * 2.0
	if vao <= 0.0:
		return
	var n := maxi(1, roundi(vao / (meio * K)))
	for i in n:
		draw_texture_rect_region(TELHA, Rect2(e + p + vao * i / n, 0, vao / n, h), Rect2(PONTA, 0, meio, tam.y))
