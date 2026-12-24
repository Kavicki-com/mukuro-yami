extends SceneTree
## Folhas do Bambuzal (docs/gemini/cenario/bb_*.jpeg) -> atlas do jogo.
## Uso: Godot --headless --script tools/sprites/recortar_bambuzal.gd -- chao|plataformas|objetos|meio|agua
## chao: rodar antes o recortar_pecas.gd; aqui só sai a grama que o Gemini repetiu embaixo da terra.
## plataformas: vieram grossas demais; cada barra diminui por igual até caber em blocos inteiros de 64 px.

# barra na folha (x, y, largura, altura) e onde vai no atlas em blocos (x, y, largura)
const BARRAS := [
	[Rect2i(126, 184, 771, 216), Vector3i(1, 1, 3)],      # bambu verde amarrado
	[Rect2i(1152, 184, 1410, 216), Vector3i(5, 1, 6)],    # passarela
	[Rect2i(126, 628, 1027, 216), Vector3i(12, 1, 4)],    # pedras do riacho
	[Rect2i(1408, 624, 1154, 300), Vector3i(1, 4, 5)],    # passarela quebrada
	[Rect2i(126, 1073, 642, 216), Vector3i(7, 4, 3)],     # tábuas com musgo
	[Rect2i(1023, 1069, 642, 222), Vector3i(11, 4, 3)],   # tronco caído
	[Rect2i(1919, 1073, 643, 216), Vector3i(15, 4, 3)],   # bambu seco
]
# contorno de cada objeto na folha: as folhas de um passam por cima da coluna do outro
const OBJETOS := {
	"bambu_alto": [[0, 0], [735, 0], [735, 688], [638, 688], [638, 808], [588, 808], [588, 1512], [0, 1512]],
	"bambu_medio": [[735, 640], [1035, 640], [1035, 1074], [1010, 1074], [1010, 1512], [588, 1512], [588, 808], [638, 808], [638, 688], [735, 688]],
	"raposa": [[1035, 980], [1291, 980], [1291, 1512], [1010, 1512], [1010, 1074], [1035, 1074]],
	"santuario": [[1291, 820], [1786, 820], [1786, 1168], [1740, 1168], [1740, 1512], [1291, 1512]],
	"samambaia": [[1786, 1130], [2222, 1130], [2222, 1512], [1740, 1512], [1740, 1168], [1786, 1168]],
	"feixe": [[2222, 1230], [2688, 1230], [2688, 1512], [2222, 1512]],
}
const ESCALA := 0.55


func _init() -> void:
	match OS.get_cmdline_user_args()[0]:
		"chao": _chao()
		"plataformas": _plataformas()
		"objetos": _objetos()
		"meio": _meio()
		"agua": _agua()
	quit()


func _folha(nome: String, marrom := false) -> Image:
	var im := Image.load_from_file("docs/gemini/cenario/%s.jpeg" % nome)
	im.convert(Image.FORMAT_RGBA8)
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			var s := minf(c.r, c.b) - c.g
			if s <= 0.0:
				continue
			var al := 1.0 - clampf((s - 0.30) / 0.2, 0.0, 1.0)
			c.r -= s; c.b -= s
			# folha seca que pegou o rosa do fundo volta para o marrom (o babador da raposa é vermelho de verdade)
			if marrom and (x < 1010 or x > 1291) and c.r > c.g * 1.2 and c.b > c.g * 0.75:
				c.g = maxf(c.g, c.r * 0.76)
				c.b = minf(c.b, c.r * 0.56)
			c.a = al
			im.set_pixel(x, y, c if al > 0.3 else Color(0, 0, 0, 0))
	return im


func _chao() -> void:
	var f := "godot/assets/pecas/bb_chao.png"
	var i := Image.load_from_file(f); i.convert(Image.FORMAT_RGBA8)
	# linha 3 = linha 4 de cabeça para baixo: e deslocada para o lado, para não parecer espelho
	for faixa in [[1, 9, 0, 0], [10, 12, 0, 1], [18, 20, 1, 0]]:
		var x0: int = faixa[0] * 64; var x1: int = faixa[1] * 64
		for x in range(x0, x1):
			var p := 1.0
			if faixa[3]: p = clampf((x1 - x) / 24.0, 0.0, 1.0)
			if faixa[2]: p = clampf((x - x0) / 24.0, 0.0, 1.0)
			for y in 64:
				i.set_pixel(x, 192 + y, i.get_pixel(x, 192 + y).lerp(i.get_pixel(64 + (x + 136) % 512, 319 - y), p))
	# quanto mais fundo, mais escura e lisa: as pedras não competem com o caminho e as emendas somem
	var fundo := Color(0.105, 0.078, 0.068)
	for x in range(64, 1280):
		var cel := x / 64
		var topo := 192 if cel >= 13 and cel <= 16 else 64
		for y in range(topo, 320):
			var c := i.get_pixel(x, y)
			if c.a < 0.9: continue
			var q := clampf((y - topo - 22) / 42.0, 0.0, 1.0) * 0.62
			var n := c.lerp(fundo, q); n.a = c.a
			i.set_pixel(x, y, n)
	# o mesmo na peça de baixo da folha, usada nos barrancos suspensos
	for x in range(64, 704):
		for y in range(448, 704):
			var c := i.get_pixel(x, y)
			if c.a < 0.9: continue
			var n := c.lerp(fundo, clampf((y - 448 - 22) / 42.0, 0.0, 1.0) * 0.62); n.a = c.a
			i.set_pixel(x, y, n)
	i.save_png(f)


func _plataformas() -> void:
	var im := _folha("bb_plataformas")
	var o := Image.create(20 * 64, 7 * 64, false, Image.FORMAT_RGBA8)
	for b in BARRAS:
		var p := im.get_region(b[0]); var l: int = b[1].z * 64
		var e := float(l) / p.get_width()
		p.fix_alpha_edges()
		p.resize(l, roundi(p.get_height() * e), Image.INTERPOLATE_LANCZOS)
		var u := p.get_used_rect()
		o.blit_rect(p, Rect2i(0, u.position.y, l, p.get_height() - u.position.y), Vector2i(b[1].x * 64, b[1].y * 64))
		print("barra ", b[1], " espessura ", u.size.y)
	o.save_png("godot/assets/pecas/bb_plataformas.png")


## água: a faixa e o espelho dela lado a lado, para repetir sem emenda
func _agua() -> void:
	var i := Image.load_from_file("docs/gemini/cenario/bb_agua.jpeg"); i.convert(Image.FORMAT_RGBA8)
	i = i.get_region(Rect2i(0, 633, 2688, 372)); i.resize(1344, 186, Image.INTERPOLATE_LANCZOS)
	var o := Image.create(2688, 186, false, Image.FORMAT_RGBA8)
	o.blit_rect(i, Rect2i(0, 0, 1344, 186), Vector2i.ZERO)
	i.flip_x(); o.blit_rect(i, Rect2i(0, 0, 1344, 186), Vector2i(1344, 0))
	o.save_webp("godot/assets/cenario/bb_agua.webp", false)


## camada do meio do HTML: tira o roxo que sobrou nas folhas
func _meio() -> void:
	var i := Image.load_from_file("game/assets/dmid_kobe-bambuzal.webp"); i.convert(Image.FORMAT_RGBA8)
	for y in i.get_height():
		for x in i.get_width():
			var c := i.get_pixel(x, y); var s := minf(c.r, c.b) - c.g
			if s > 0.0:
				c.r -= s; c.b -= s
				i.set_pixel(x, y, c)
	i.save_webp("godot/assets/cenario/bb_meio.webp", false)


func _objetos() -> void:
	var im := _folha("bb_objetos", true)
	var ps := []; var larg := 0; var alt := 0
	for n in OBJETOS:
		var pol := PackedVector2Array()
		for v in OBJETOS[n]: pol.append(Vector2(v[0], v[1]))
		var r := Rect2(pol[0], Vector2.ZERO)
		for v in pol: r = r.expand(v)
		var ri := Rect2i(r)
		var p := im.get_region(ri)
		for y in p.get_height():
			for x in p.get_width():
				if p.get_pixel(x, y).a > 0.0 and not Geometry2D.is_point_in_polygon(Vector2(ri.position) + Vector2(x + 0.5, y + 0.5), pol):
					p.set_pixel(x, y, Color(0, 0, 0, 0))
		p = p.get_region(p.get_used_rect())
		p.fix_alpha_edges()
		p.resize(roundi(p.get_width() * ESCALA), roundi(p.get_height() * ESCALA), Image.INTERPOLATE_LANCZOS)
		ps.append([n, p]); larg += p.get_width() + 4; alt = maxi(alt, p.get_height())
	var o := Image.create(larg, alt, false, Image.FORMAT_RGBA8); var x := 0
	for q in ps:
		o.blit_rect(q[1], Rect2i(Vector2i.ZERO, q[1].get_size()), Vector2i(x, 0))
		print(q[0], " [", x, ", 0, ", q[1].get_width(), ", ", q[1].get_height(), "]"); x += q[1].get_width() + 4
	o.save_webp("godot/assets/cenario/bb_objetos.webp", false)
