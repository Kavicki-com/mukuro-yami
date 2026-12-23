extends SceneTree
## Fukuoka: fundos, parede do castelo quebrando e o ferreiro. Rodar depois do recortar_regiao.gd.
func _init():
	for f in [["dbg_fukuoka-castelo", "fu_castelo", 0.9], ["dbg_fukuoka-arena", "fu_trono", 0.85], ["int_castelo_feiticeiro", "fu_interior", 1.2], ["dbg_fukuoka-passo", "fu_passo", 0.8]]:
		var c := Image.load_from_file("game/assets/%s.webp" % f[0]); c.convert(Image.FORMAT_RGB8); c.adjust_bcs(f[2], 1.0, 0.95); c.save_webp("godot/assets/cenario/%s.webp" % f[1], false)
	Image.load_from_file("game/assets/at_NFerr.webp").save_webp("godot/assets/cenario/fu_ferreiro.webp", false)
	_quebra(); quit()


## folha 2720x1530, parede de 12 fiadas; o jogo usa as 6 de baixo. Os quadros 4 e 5 se cruzam na largura: separa pela altura
func _quebra() -> void:
	var im := Image.load_from_file("docs/gemini/cenario/fu_parede_quebra.jpeg"); im.convert(Image.FORMAT_RGBA8)
	var x0 := -1; var x1 := 0; var y0 := -1; var y1 := 0
	for x in 460:
		if not _rosa(im.get_pixel(x, 1250)): x0 = x if x0 < 0 else x0; x1 = x
	for y in im.get_height():
		if not _rosa(im.get_pixel((x0 + x1) / 2 - 40, y)): y0 = y if y0 < 0 else y0; y1 = y
	var larg := x1 - x0; var alto := (y1 - y0) / 2; var topo := y1 - alto; print("parede x ", x0, "-", x1, " y ", y0, "-", y1)
	var esc := Vector2(130.0 / larg, 384.0 / alto); var passo := 452.0
	var k := _lum(Image.load_from_file("godot/assets/pecas/fu_parede.png"), Rect2i(0, 0, 512, 512)) / _lum(im, Rect2i(x0 + 10, topo, larg - 20, alto)); print("brilho ", k)
	var saida := []; var total := 0
	for q in [[0, 470, 0], [470, 910, 1], [910, 1338, 2], [1338, 1891, 3], [1800, 2283, -1], [2283, 2720, -1]]:
		var i := im.get_region(Rect2i(q[0], topo, q[1] - q[0], alto + 26)); i.convert(Image.FORMAT_RGBA8)
		for y in i.get_height():
			for x in i.get_width():
				var c := i.get_pixel(x, y); var s := maxf(minf(c.r, c.b) - c.g, 0.0); var fora: bool = (q[2] == 3 and x + q[0] > 1800 and y + topo > 1100) or (q[0] == 1800 and x + q[0] < 1891 and y + topo < 1100)
				i.set_pixel(x, y, Color(0, 0, 0, 0) if s > 0.12 or fora else Color((c.r - s) * k, c.g * k, (c.b - s) * k))
		var u := i.get_used_rect(); i = i.get_region(Rect2i(u.position.x, 0, u.size.x, i.get_height()))
		var ax: float = (x0 + larg / 2.0 + passo * q[2] - q[0] - u.position.x) if q[2] >= 0 else u.size.x / 2.0
		i.fix_alpha_edges(); i.resize(roundi(i.get_width() * esc.x), roundi(i.get_height() * esc.y), Image.INTERPOLATE_LANCZOS)
		saida.append([i, roundi(ax * esc.x)]); total += i.get_width() + 4
	var o := Image.create(total, saida[0][0].get_height(), false, Image.FORMAT_RGBA8); var x := 0; var t := []
	for q in saida:
		o.blit_rect(q[0], Rect2i(Vector2i.ZERO, q[0].get_size()), Vector2i(x, 0))
		t.append("PackedFloat32Array(%d, %d, %d, %d, 384, 1)" % [x, q[0].get_width(), q[0].get_height(), q[1]]); x += q[0].get_width() + 4
	o.save_webp("godot/assets/cenario/fu_parede_quebra.webp", false); print("QUADROS ", ", ".join(t))


func _rosa(c: Color) -> bool: return minf(c.r, c.b) - c.g > 0.2


func _lum(i: Image, r: Rect2i) -> float:
	var s := 0.0; var n := 0
	for y in range(r.position.y, r.end.y, 3):
		for x in range(r.position.x, r.end.x, 3): s += i.get_pixel(x, y).get_luminance(); n += 1
	return s / n
