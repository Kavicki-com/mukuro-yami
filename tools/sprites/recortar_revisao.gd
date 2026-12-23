extends SceneTree
## Revisão 1: portão de lado, apoios das plataformas, telhados inteiros e fundo do dojo (docs/gemini/cenario/rv_*.jpeg).
const D := "docs/gemini/cenario/"
const S := "godot/assets/cenario/"
func _init():
	var dj := Image.load_from_file(D + "rv_dojo.jpeg"); dj.convert(Image.FORMAT_RGB8); dj.resize(1536, 864, Image.INTERPOLATE_LANCZOS); dj.save_webp(S + "rv_dojo.webp", false)
	# portão: 4 quadros, mesmo pilar no mesmo lugar (âncora = meio da base do pilar)
	var p := _limpa("rv_portao_lateral"); var fs := _colunas(p, 30); print("portao ", fs)
	var q := []; var tot := 0
	for f in fs:
		var i := p.get_region(f); var x0 := 9999; var x1 := 0
		for x in range(0, mini(260, i.get_width())):
			for y in range(i.get_height() - 40, i.get_height() - 8):
				if i.get_pixel(x, y).a > 0.5: x0 = mini(x0, x); x1 = maxi(x1, x)
		var k := 0.32; var ax := (x0 + x1) / 2.0 * k
		i.resize(roundi(i.get_width() * k), roundi(i.get_height() * k), Image.INTERPOLATE_LANCZOS); q.append([i, ax]); tot += i.get_width() + 4
	var o := Image.create(tot, q[0][0].get_height() + 4, false, Image.FORMAT_RGBA8); var x := 0; var t := []
	for e in q:
		o.blit_rect(e[0], Rect2i(Vector2i.ZERO, e[0].get_size()), Vector2i(x, 0)); t.append("[%d, %d, %d, %.1f]" % [x, e[0].get_width(), e[0].get_height(), e[1]]); x += e[0].get_width() + 4
	o.save_webp(S + "rv_portao.webp", false); print("QUADROS ", ", ".join(t))
	# apoios: 7 objetos (o 2 e o 7 são dois pedaços cada)
	var a := _limpa("rv_apoios"); var c := _colunas(a, 6); print("colunas ", c)
	a.resize(roundi(a.get_width() * 0.3), roundi(a.get_height() * 0.3), Image.INTERPOLATE_LANCZOS); a.save_webp(S + "rv_apoios.webp", false)
	# telhados
	var r := _limpa("rv_telhados"); var meio := r.get_height() / 2
	for z in [[0, "telha"], [1, "palha"]]:
		var i := r.get_region(Rect2i(0, meio * z[0], r.get_width(), meio)); i = i.get_region(i.get_used_rect()); print(z[1], " ", i.get_size())
		i.resize(i.get_width() / 2, i.get_height() / 2, Image.INTERPOLATE_LANCZOS); i.save_webp(S + "rv_telhado_%s.webp" % z[1], false)
	quit()


func _limpa(n: String) -> Image:
	var i := Image.load_from_file(D + n + ".jpeg"); i.convert(Image.FORMAT_RGBA8)
	for y in i.get_height():
		for x in i.get_width():
			var c := i.get_pixel(x, y); var s := maxf(minf(c.r, c.b) - c.g, 0.0)
			if s > 0.3: i.set_pixel(x, y, Color(0, 0, 0, 0))
			elif s > 0.03: i.set_pixel(x, y, Color(c.r - s, c.g, c.b - s, 1.0 - s / 0.3 * 0.7))
	i.fix_alpha_edges(); return i


func _colunas(i: Image, folga: int) -> Array:
	var fs := []; var ini := -1; var vazio := 0
	for x in i.get_width() + folga + 1:
		var tem := false
		if x < i.get_width():
			for y in range(0, i.get_height(), 3):
				if i.get_pixel(x, y).a > 0.5: tem = true; break
		if tem:
			if ini < 0: ini = x
			vazio = 0
		elif ini >= 0:
			vazio += 1
			if vazio > folga:
				var f := i.get_region(Rect2i(ini, 0, x - vazio + 1 - ini, i.get_height())).get_used_rect()
				if f.size.x > 12: fs.append(Rect2i(ini + f.position.x, f.position.y, f.size.x, f.size.y))
				ini = -1; vazio = 0
	return fs
