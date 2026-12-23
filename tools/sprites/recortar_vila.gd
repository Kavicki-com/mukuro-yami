extends SceneTree
## Folhas da Vila dos arrozais (docs/gemini/cenario/vi_*.jpeg) -> peças do jogo.
## Uso: Godot --headless --script tools/sprites/recortar_vila.gd -- chao|plataformas|objetos|roda|dojo|madeira|parede|fundos
## chao: rodar antes o recortar_pecas.gd; aqui a terra só escurece com a fundura, para as emendas sumirem.

# barra na folha (x, y, largura, altura) e onde vai no atlas em blocos (x, y, largura)
const BARRAS := [
	[Rect2i(126, 186, 772, 78), Vector3i(1, 1, 6)],       # jirau
	[Rect2i(1130, 170, 1452, 114), Vector3i(9, 1, 11)],   # palha
	[Rect2i(126, 620, 1028, 96), Vector3i(1, 4, 8)],      # telha
	[Rect2i(1406, 628, 643, 84), Vector3i(11, 4, 5)],     # ponte
	[Rect2i(126, 1064, 644, 84), Vector3i(1, 8, 5)],      # fardo
	[Rect2i(1022, 1068, 644, 74), Vector3i(8, 8, 5)],     # pá da roda
	[Rect2i(1918, 1068, 644, 72), Vector3i(15, 8, 5)],    # tábuas
]
const NOMES := ["espantalho", "varal", "fardos", "poco", "cerca", "arroz"]


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		call("_" + a)
	quit()


func _folha(nome: String) -> Image:
	var im := Image.load_from_file("docs/gemini/cenario/%s.jpeg" % nome)
	im.convert(Image.FORMAT_RGBA8)
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			var s := minf(c.r, c.b) - c.g
			# palha e poeira que pegaram o rosa do fundo voltam para o marrom
			if s <= 0.0:
				if c.r > c.g * 1.14 and c.b > c.g * 0.8 and nome != "vi_roda":
					im.set_pixel(x, y, Color(c.r, maxf(c.g, c.r * 0.86), minf(c.b, c.r * 0.72)))
				continue
			var al := 1.0 - clampf((s - 0.22) / 0.2, 0.0, 1.0)
			c.r -= s; c.b -= s; c.a = al
			if c.r > c.g * 1.14 and c.b > c.g * 0.8:
				c.g = maxf(c.g, c.r * 0.86); c.b = minf(c.b, c.r * 0.72)
			im.set_pixel(x, y, c if al > 0.35 else Color(0, 0, 0, 0))
	return im


func _menor(p: Image, e: float) -> Image:
	p.fix_alpha_edges()
	p.resize(roundi(p.get_width() * e), roundi(p.get_height() * e), Image.INTERPOLATE_LANCZOS)
	return p


func _chao() -> void:
	var f := "godot/assets/pecas/vi_chao.png"
	var i := Image.load_from_file(f); i.convert(Image.FORMAT_RGBA8)
	var fundo := Color(0.125, 0.108, 0.09)
	for r: Rect2i in [Rect2i(1, 1, 19, 4), Rect2i(1, 7, 10, 4), Rect2i(12, 7, 2, 4)]:
		for x in range(r.position.x * 64, r.end.x * 64):
			var topo := 192 if r.position.y == 1 and x >= 13 * 64 and x < 17 * 64 else r.position.y * 64
			for y in range(topo, r.end.y * 64):
				var c := i.get_pixel(x, y)
				if c.a < 0.9: continue
				# as pedras da beirada são cinza e continuam claras
				var cinza := clampf((c.g + c.b - c.r * 1.55) * 9.0, 0.0, 1.0)
				var n := c.lerp(fundo, clampf((y - topo - 30) / 60.0, 0.0, 1.0) * 0.6 * (1.0 - cinza * 0.7)); n.a = c.a
				i.set_pixel(x, y, n)
	_miolo(i)
	i.save_png(f)


## nesta folha a estaca e a pedra da beirada ficam dentro dos blocos que se repetem (1, 8, 10 e 19):
## eles recebem a terra vizinha, passando de um lado ao outro aos poucos
func _miolo(i: Image) -> void:
	var o := i.duplicate() as Image
	for y in 320:
		for k in 128:   # blocos 8 e 1, um depois do outro: do fim do 7 para o começo do 2
			var c := o.get_pixel(511 - k, y).lerp(o.get_pixel(128 + 127 - k, y), smoothstep(0.3, 0.7, k / 127.0))
			i.set_pixel(512 + k if k < 64 else k, y, c)
		for k in 64:
			var p := smoothstep(0.1, 0.9, k / 63.0)
			i.set_pixel(1216 + k, y, o.get_pixel(1215 - k, y).lerp(o.get_pixel(192 + k, y), p))
			i.set_pixel(640 + k, y, o.get_pixel(255 - 64 - k, y).lerp(o.get_pixel(704 + 63 - k, y), p))


func _plataformas() -> void:
	var im := _folha("vi_plataformas")
	var o := Image.create(1344, 768, false, Image.FORMAT_RGBA8)
	for b in BARRAS:
		var p := im.get_region(b[0]); var u := p.get_used_rect(); p = p.get_region(u)
		var l: int = b[1].z * 64
		p.fix_alpha_edges(); p.resize(l, roundi(p.get_height() * 0.5), Image.INTERPOLATE_LANCZOS)
		o.blit_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), Vector2i(b[1].x * 64, b[1].y * 64 + 3))
		print("barra ", b[1], " espessura ", p.get_height())
	o.save_png("godot/assets/pecas/vi_plataformas.png")


func _objetos() -> void:
	var im := _folha("vi_objetos")
	var faixas := []; var ini := -1
	for x in im.get_width():
		var n := 0
		for y in im.get_height():
			if im.get_pixel(x, y).a > 0.5: n += 1
		if n > 1 and ini < 0: ini = x
		elif n <= 1 and ini >= 0:
			if x - ini > 60: faixas.append(Vector2i(ini, x))
			ini = -1
	print(faixas)
	var ps := []; var larg := 0; var alt := 0
	for f in faixas:
		var p := im.get_region(Rect2i(f.x, 0, f.y - f.x, im.get_height())); p = _menor(p.get_region(p.get_used_rect()), 0.65)
		ps.append(p); larg += p.get_width() + 4; alt = maxi(alt, p.get_height())
	var o := Image.create(larg, alt, false, Image.FORMAT_RGBA8); var x := 0
	for k in ps.size():
		o.blit_rect(ps[k], Rect2i(Vector2i.ZERO, ps[k].get_size()), Vector2i(x, 0))
		print(NOMES[k] if k < 6 else "?", " [", x, ",0,", ps[k].get_width(), ",", ps[k].get_height(), "]"); x += ps[k].get_width() + 4
	o = _separar(o)
	o.save_webp("godot/assets/cenario/vi_objetos.webp", false)


## o telhado do poço passa por cima dos fardos e da cerca: cada um sai com o seu pedaço
func _separar(o: Image) -> Image:
	var n := Image.create(o.get_width() + 60, o.get_height(), false, Image.FORMAT_RGBA8); var x := 0
	for q in [[0, 205, 0, 0], [209, 423, 0, 0], [636, 249, 1, 0], [871, 288, 2, 0], [1151, 231, 3, 0], [1385, 256, 0, 0]]:
		var p := o.get_region(Rect2i(q[0], 0, q[1], o.get_height()))
		for y in p.get_height():
			for k in p.get_width():
				var fora: bool = (q[2] == 1 and k > 228 and y < 130) or (q[2] == 2 and y >= 130 and (k < 16 or k > 278)) or (q[2] == 3 and y < 130)
				if fora: p.set_pixel(k, y, Color(0, 0, 0, 0))
		p = p.get_region(p.get_used_rect())
		n.blit_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), Vector2i(x, 0)); print("final [", x, ",0,", p.get_width(), ",", p.get_height(), "]"); x += p.get_width() + 4
	return n


func _roda() -> void:
	var p := _menor(_folha("vi_roda"), 0.45)
	print("roda ", p.get_size(), " desenho ", p.get_used_rect())
	p.save_webp("godot/assets/cenario/vi_roda.webp", false)


func _dojo() -> void:
	var p := _folha("vi_dojo"); p = _menor(p.get_region(p.get_used_rect()), 0.66)
	print("dojo ", p.get_size()); p.save_webp("godot/assets/cenario/vi_dojo.webp", false)


## 8 tábuas = 8 blocos: cada bloco é uma tábua, e as colunas 8 a 15 são o espelho, para o prego não repetir
func _madeira() -> void:
	var i := Image.load_from_file("docs/gemini/cenario/vi_madeira.jpeg"); i.convert(Image.FORMAT_RGBA8)
	i.resize(512, 512, Image.INTERPOLATE_LANCZOS)
	i.adjust_bcs(0.82, 1.0, 1.0)
	var o := Image.create(1024, 512, false, Image.FORMAT_RGBA8)
	o.blit_rect(i, Rect2i(0, 0, 512, 512), Vector2i.ZERO)
	i.flip_x(); o.blit_rect(i, Rect2i(0, 0, 512, 512), Vector2i(512, 0))
	o.save_png("godot/assets/pecas/vi_madeira.png")


## parede que quebra: ficam só as 6 tábuas de baixo (6 blocos de altura)
func _parede() -> void:
	var im := _folha("vi_parede_quebra"); var k := 2688.0 / 2576.0; var e := 384.0 / (726.0 * k)
	var lim := [30, 430, 868, 1282, 1765, 2163, 2576]; var meio := [217, 645, 1072, 1500, 1928, 2350]
	var ps := []; var larg := 0
	for f in 6:
		var x0 := int((1690 if f == 4 else lim[f]) * k); var x1 := int(lim[f + 1] * k)
		var p := im.get_region(Rect2i(x0, int(484 * k), x1 - x0, int(752 * k)))
		if f == 4:   # a poeira do quadro 3 invade esta coluna em cima
			for y in int(516 * k):
				for x in int(75 * k): p.set_pixel(x, y, Color(0, 0, 0, 0))
		if f == 3:   # e a do 4 invade a do 3 embaixo
			for y in range(int(516 * k), p.get_height()):
				for x in range(int((1692 - 1282) * k), p.get_width()): p.set_pixel(x, y, Color(0, 0, 0, 0))
		p = _menor(p, e); p.adjust_bcs(0.82, 1.0, 1.0)
		ps.append([p, (meio[f] * k - x0) * e]); larg += p.get_width() + 4
	var o := Image.create(larg, ps[0][0].get_height(), false, Image.FORMAT_RGBA8); var x := 0
	for q in ps:
		o.blit_rect(q[0], Rect2i(Vector2i.ZERO, q[0].get_size()), Vector2i(x, 0))
		print("PackedFloat32Array(%d, %d, %d, %d, 384, 1)" % [x, q[0].get_width(), q[0].get_height(), q[1]]); x += q[0].get_width() + 4
	o.save_webp("godot/assets/cenario/vi_parede_quebra.webp", false)


func _fundos() -> void:
	for f in [["game/assets/bg_rice.webp", "vi_arrozal"], ["game/assets/nbg_vila.webp", "vi_fundo"], ["game/assets/npx_vila_mid.webp", "vi_meio"]]:
		var i := Image.load_from_file(f[0]); i.convert(Image.FORMAT_RGBA8)
		if f[1] == "vi_meio":
			for y in i.get_height():
				for x in i.get_width():
					var c := i.get_pixel(x, y); var s := minf(c.r, c.b) - c.g
					if s > 0.0: c.r -= s; c.b -= s
					# árvores roxas viram azul-esverdeado de noite, como o resto do fundo
					if c.b > c.g * 1.08: c.g = lerpf(c.g, c.b, 0.75); c.r *= 0.85
					i.set_pixel(x, y, c)
			print("meio ", i.get_used_rect())
		i.save_webp("godot/assets/cenario/%s.webp" % f[1], false)
	var c := Image.load_from_file("docs/gemini/cenario/vi_celeiro.jpeg"); c.resize(1536, 864, Image.INTERPOLATE_LANCZOS)
	c.save_webp("godot/assets/cenario/vi_celeiro.webp", false)
