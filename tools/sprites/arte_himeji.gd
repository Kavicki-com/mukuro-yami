extends SceneTree
## Himeji: fundos, parede do castelo quebrando e o véu roxo (folha de Onomichi). Rodar depois do recortar_regiao.gd.
func _init():
	for f in [["cena_himeji", "ko_fundo", 0.82], ["dbg_himeji-telhados", "ko_telhados", 0.9], ["int_castelo_himeji", "ko_torre", 1.15]]:
		var c := Image.load_from_file("game/assets/%s.webp" % f[0]); c.resize(1536, 864, Image.INTERPOLATE_LANCZOS); c.adjust_bcs(f[2], 1.0, 0.92); c.save_webp("godot/assets/cenario/%s.webp" % f[1], false)
	_quebra(); _veu(); _cantos(); quit()


## folha 2688x1512, parede de 10 fiadas; o jogo usa as 6 de baixo. Os quadros 4 e 5 se encostam: o recorte separa pela altura
func _quebra() -> void:
	var im := Image.load_from_file("docs/gemini/cenario/ko_parede_quebra.jpeg"); im.convert(Image.FORMAT_RGBA8)
	var col := []
	for x in range(0, 460):
		var c := im.get_pixel(x, 1250)
		if minf(c.r, c.b) - c.g < 0.2: col.append(x)
	var ym := 0
	for y in range(1200, 1512):
		var c := im.get_pixel(int((col[0] + col[-1]) / 2.0), y)
		if minf(c.r, c.b) - c.g < 0.2: ym = y
	var larg_p: int = col[-1] - col[0]; print("parede x ", col[0], "-", col[-1], " base ", ym)
	var alto := 707; var esc := Vector2(130.0 / larg_p, 384.0 / alto); var topo := ym - alto
	var k := _lum(Image.load_from_file("godot/assets/pecas/ko_parede.png"), Rect2i(0, 0, 512, 512)) / _lum(im, Rect2i(col[0] + 10, topo, larg_p - 20, alto)); print("brilho ", k)
	var saida := []; var total := 0; var passo := 431.0
	for q in [[60, 420, 0], [440, 860, 1], [880, 1265, 2], [1290, 1850, 3], [1720, 2214, -1], [2214, 2688, -1]]:
		var i := im.get_region(Rect2i(q[0], topo, q[1] - q[0], alto + 22)); i.convert(Image.FORMAT_RGBA8)
		for y in i.get_height():
			for x in i.get_width():
				var c := i.get_pixel(x, y); var s := minf(c.r, c.b) - c.g; var fora := false
				if q[0] == 1290 and x + 1290 > 1715 and y + topo > 805: fora = true
				if q[0] == 1720 and y + topo < 805: fora = true
				if s > 0.12 or fora: i.set_pixel(x, y, Color(0, 0, 0, 0))
				else: i.set_pixel(x, y, Color((c.r - maxf(s, 0)) * k, c.g * k, (c.b - maxf(s, 0)) * k))
		var u := i.get_used_rect(); i = i.get_region(Rect2i(u.position.x, 0, u.size.x, i.get_height()))
		var ax: float = (col[0] + larg_p / 2.0 + passo * q[2] - q[0] - u.position.x) if q[2] >= 0 else u.size.x / 2.0
		i.fix_alpha_edges(); i.resize(roundi(i.get_width() * esc.x), roundi(i.get_height() * esc.y), Image.INTERPOLATE_LANCZOS)
		saida.append([i, roundi(ax * esc.x)]); total += i.get_width() + 4
	var o := Image.create(total, saida[0][0].get_height(), false, Image.FORMAT_RGBA8); var x := 0; var t := []
	for q in saida:
		o.blit_rect(q[0], Rect2i(Vector2i.ZERO, q[0].get_size()), Vector2i(x, 0))
		t.append("PackedFloat32Array(%d, %d, %d, %d, %d, 1)" % [x, q[0].get_width(), q[0].get_height(), q[1], 384]); x += q[0].get_width() + 4
	o.save_webp("godot/assets/cenario/ko_parede_quebra.webp", false); print("QUADROS ", ", ".join(t))


## fundo preto vira transparência: o brilho da cor é a opacidade
func _veu() -> void:
	var im := Image.load_from_file("docs/gemini/cenario/on_veu.jpeg"); im.convert(Image.FORMAT_RGBA8); var o := Image.create(1296, 378, false, Image.FORMAT_RGBA8)
	for n in 6:
		var i := im.get_region(Rect2i(264 + 432 * n - 216, 378, 432, 756)); i.resize(216, 378, Image.INTERPOLATE_LANCZOS)
		for y in 378:
			for x in 216:
				var c := i.get_pixel(x, y); var a := clampf(maxf(c.r, maxf(c.g, c.b)) * 1.5 - 0.05, 0.0, 1.0)
				a *= smoothstep(0.0, 8.0, minf(x, 215 - x))
				o.set_pixel(n * 216 + x, y, Color(minf(1, c.r * 1.5 / maxf(a, 0.05)), minf(1, c.g * 1.5 / maxf(a, 0.05)), minf(1, c.b * 1.5 / maxf(a, 0.05)), a))
	o.save_webp("godot/assets/cenario/on_veu.webp", false)


func _lum(i: Image, r: Rect2i) -> float:
	var s := 0.0; var n := 0
	for y in range(r.position.y, r.end.y, 3):
		for x in range(r.position.x, r.end.x, 3): s += i.get_pixel(x, y).get_luminance(); n += 1
	return s / n


## cinza que sobrou do fundo em volta do telhado e do andaime: apaga da borda para dentro
func _cantos() -> void:
	var f := "godot/assets/pecas/ko_plataformas.png"; var i := Image.load_from_file(f); i.convert(Image.FORMAT_RGBA8); var n := 0
	for r: Rect2i in [Rect2i(9 * 64, 64, 11 * 64, 64), Rect2i(8 * 64, 8 * 64, 5 * 64, 64)]:
		var u := i.get_region(r).get_used_rect(); r = Rect2i(r.position + u.position, u.size)
		var ref := i.get_pixel(r.position.x + 3, r.position.y + 2)
		if ref.a < 0.5: ref = Color(0.5, 0.5, 0.46)
		var fila := []; var visto := {}
		for x in range(r.position.x, r.end.x): fila.append(Vector2i(x, r.position.y)); fila.append(Vector2i(x, r.end.y - 1))
		for y in range(r.position.y, r.end.y): fila.append(Vector2i(r.position.x, y)); fila.append(Vector2i(r.end.x - 1, y))
		while not fila.is_empty():
			var q: Vector2i = fila.pop_back()
			if visto.has(q) or not r.has_point(q): continue
			visto[q] = true; var c := i.get_pixelv(q)
			if c.a > 0.1 and maxf(absf(c.r - ref.r), maxf(absf(c.g - ref.g), absf(c.b - ref.b))) > 0.13: continue
			i.set_pixelv(q, Color(0, 0, 0, 0)); n += 1
			for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]: fila.append(q + d)
	i.save_png(f); print("cantos ", n)
