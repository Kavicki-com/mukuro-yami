extends Node2D
## Desenho da maldição roxa em pé, do chão até o teto: repete o quadro (um direito, um de ponta-cabeça, para a
## emenda casar) em vez de esticar. Usada pelo véu (veu.gd) e pela barreira da luta (barreira_luta.gd).

const TEX := preload("res://assets/cenario/on_veu.webp")
const QUADRO := Vector2(216, 378)


## altura do pé (ponto global) até o teto: a primeira peça maciça acima ou, a céu aberto, o topo da sala.
## Plataforma que se atravessa por baixo não conta. Devolve [altura, se achou teto].
static func ate_o_teto(no: Node, pe: Vector2) -> Array:
	var pai := no.get_parent()
	var p := pai.get_node_or_null("Pecas") as TileMapLayer
	if p == null:
		return [560.0, false]
	var t := p.tile_set.tile_size
	var c := p.local_to_map(p.to_local(pe + Vector2(0, -90)))
	var topo := p.get_used_rect().position.y
	while c.y >= topo:
		var d := p.get_cell_tile_data(c)
		if d != null and d.get_collision_polygons_count(0) > 0 and not d.is_collision_polygon_one_way(0, 0):
			return [pe.y - p.to_global(Vector2(0, (c.y + 1) * t.y)).y, true]
		c.y -= 1
	return [pe.y - p.to_global(Vector2(0, topo * t.y)).y, false]


func montar(altura: float) -> void:
	var y := 0.0
	var i := 0
	while y < altura:
		var h := minf(QUADRO.y, altura - y)
		var s := Sprite2D.new()
		s.texture = TEX
		s.region_enabled = true
		s.flip_v = i % 2 == 1
		s.position = Vector2(0, -y - h / 2.0)
		s.set_meta("h", h)
		add_child(s)
		y += h
		i += 1
	quadro(0)


func quadro(i: int) -> void:
	for s: Sprite2D in get_children():
		var h: float = s.get_meta("h")
		s.region_rect = Rect2(i * QUADRO.x, 0.0 if s.flip_v else QUADRO.y - h, QUADRO.x, h)
