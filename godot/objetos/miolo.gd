extends Node2D
## O miolo da terra: longe da beira, o chão escurece aos poucos com uma pintura contínua, sem o quadriculado das peças.
## Só desenho; a sala.gd põe um destes por cima das peças.

const ALCANCE := 5
const T := 64.0

const EMENDA := 34.0       # largura em que uma peça se desmancha na vizinha

var _pecas: TileMapLayer
var _tex: Texture2D
var _cor := Color(0.1, 0.08, 0.07)
var _celulas := {}
var _cheias := {}      # terra de verdade mais a gruta ainda tapada: a sombra não denuncia o buraco
var _tapa := {}        # a gruta que este nó tapa (célula -> peça)


func montar(p: TileMapLayer, gruta := {}, tampa := false) -> void:
	_pecas = p
	z_index = p.z_index
	modulate = p.modulate
	for c in p.get_used_cells():
		if p.get_cell_source_id(c) == 0:
			var a := p.get_cell_atlas_coords(c)
			if a.y > 0 and a.y != 6:      # as linhas 0 e 6 da folha são só o capim que passa para cima
				_celulas[c] = true
	_cheias = _celulas.duplicate()
	for c in gruta:
		_cheias[c] = true
	if tampa:
		_tapa = gruta
		_celulas = gruta
	if _celulas.is_empty():
		return
	var fonte := p.tile_set.get_source(0) as TileSetAtlasSource
	_tex = fonte.texture
	var img := fonte.texture.get_image()
	if img.is_compressed():
		img.decompress()
	var soma := Color(0, 0, 0)
	for i in 64:                          # a cor do fundo da terra desta região
		soma += img.get_pixel(70 + (i % 8) * 62, 262 + (i / 8) * 7)
	_cor = Color(soma.r / 64.0, soma.g / 64.0, soma.b / 64.0).darkened(0.12)
	queue_redraw()


func _livre(c: Vector2i) -> bool:
	if _cheias.has(c):
		return false
	var u := _pecas.get_used_rect()
	return c.y < u.end.y and c.x >= u.position.x and c.x < u.end.x and _pecas.get_cell_source_id(c) != 2


## distância do canto da célula até o ar mais próximo, em blocos
func _fundo(q: Vector2i) -> float:
	var d := float(ALCANCE)
	for y in range(q.y - ALCANCE, q.y + ALCANCE):
		for x in range(q.x - ALCANCE, q.x + ALCANCE):
			if _livre(Vector2i(x, y)):
				var dx := maxf(0.0, maxf(x - q.x, q.x - x - 1.0))
				var dy := maxf(0.0, maxf(y - q.y, q.y - y - 1.0))
				d = minf(d, sqrt(dx * dx + dy * dy))
	return d


## peça lisa de terra, ou só com pedra do lado de fora: dá para desmanchar a emenda por cima dela
func _lisa(a: Vector2i) -> bool:
	return (a.x in [1, 2, 3, 4, 5, 6, 7, 8, 10, 11, 18, 19] and a.y >= 2 and a.y <= 4) or (a.y == 8 and a.x >= 4 and a.x <= 7)


func _peca(c: Vector2i) -> Vector2i:
	return _tapa[c] if _tapa.has(c) else _pecas.get_cell_atlas_coords(c)


## a vizinha entra espelhada na borda e some aos poucos: na linha da emenda as duas ficam iguais
func _emendas() -> void:
	var tam := _tex.get_size()
	var opaco := Color.WHITE
	var nada := Color(1, 1, 1, 0)
	for c: Vector2i in _celulas:
		var b := _peca(c)
		if not _lisa(b):
			continue
		var o := Vector2(c) * T
		for lado: Vector2i in [Vector2i.LEFT, Vector2i.UP]:
			if not _cheias.has(c + lado) or (_tapa.is_empty() and not _celulas.has(c + lado)):
				continue
			var a := _peca(c + lado)
			if not _lisa(a) or a == b + lado or a.y == 8 and lado == Vector2i.UP:
				continue
			var u := Vector2(a) * T
			if lado == Vector2i.LEFT:
				draw_polygon(PackedVector2Array([o, o + Vector2(EMENDA, 0), o + Vector2(EMENDA, T), o + Vector2(0, T)]), PackedColorArray([opaco, nada, nada, opaco]),
					PackedVector2Array([(u + Vector2(T - 0.5, 0)) / tam, (u + Vector2(T - EMENDA, 0)) / tam, (u + Vector2(T - EMENDA, T)) / tam, (u + Vector2(T - 0.5, T)) / tam]), _tex)
			else:
				draw_polygon(PackedVector2Array([o, o + Vector2(T, 0), o + Vector2(T, EMENDA), o + Vector2(0, EMENDA)]), PackedColorArray([opaco, opaco, nada, nada]),
					PackedVector2Array([(u + Vector2(0, T - 0.5)) / tam, (u + Vector2(T, T - 0.5)) / tam, (u + Vector2(T, T - EMENDA)) / tam, (u + Vector2(0, T - EMENDA)) / tam]), _tex)


func _draw() -> void:
	if _celulas.is_empty():      # sala sem terra
		return
	for c: Vector2i in _tapa:
		draw_texture_rect_region(_tex, Rect2(Vector2(c) * T, Vector2(T, T)), Rect2(Vector2(_tapa[c]) * T, Vector2(T, T)))
	_emendas()
	var cantos := {}
	var alfa := func(q: Vector2i) -> Color:
		if not cantos.has(q):
			cantos[q] = Color(_cor, smoothstep(1.0, 4.0, _fundo(q)) * 0.97)
		return cantos[q]
	for c: Vector2i in _celulas:
		var k := [alfa.call(c), alfa.call(c + Vector2i(1, 0)), alfa.call(c + Vector2i(1, 1)), alfa.call(c + Vector2i(0, 1))]
		if k[0].a + k[1].a + k[2].a + k[3].a <= 0.0:
			continue
		var o := Vector2(c) * T
		draw_polygon(PackedVector2Array([o, o + Vector2(T, 0), o + Vector2(T, T), o + Vector2(0, T)]), PackedColorArray(k))
