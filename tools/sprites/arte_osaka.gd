extends SceneTree
## Arte de Osaka: separa os objetos que saíram encostados na folha e prepara os fundos. Rodar depois do recortar_regiao.gd.
func _init():
	var f := "godot/assets/cenario/os_objetos.webp"; var i := Image.load_from_file(f); i.convert(Image.FORMAT_RGBA8)
	if i.get_width() < 1500:   # ainda no arranjo da folha
		var o := Image.create(1700, 405, false, Image.FORMAT_RGBA8)
		var x := 0
		for q in [["guindaste", Rect2i(0, 0, 316, 405)], ["barris", Rect2i(216, 246, 180, 159)], ["barraca", Rect2i(399, 0, 309, 263)], ["caixotes", Rect2i(709, 90, 193, 173)], ["barco", Rect2i(906, 0, 330, 139)], ["amarra", Rect2i(1240, 0, 154, 153)]]:
			var p := i.get_region(q[1])
			if q[0] == "guindaste": p.fill_rect(Rect2i(212, 242, 104, 163), Color(0, 0, 0, 0))

			p = p.get_region(p.get_used_rect()); o.blit_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), Vector2i(x, 0))
			print(q[0], ":[", x, ",0,", p.get_width(), ",", p.get_height(), "]"); x += p.get_width() + 6
		o.save_webp(f, false)
	var c := Image.load_from_file("game/assets/cena_osaka.webp"); c.resize(1536, 864, Image.INTERPOLATE_LANCZOS); c.adjust_bcs(0.8, 0.92, 0.9); c.save_webp("godot/assets/cenario/os_fundo.webp", false)
	c = Image.load_from_file("game/assets/dbg_osaka-arena.webp"); c.save_webp("godot/assets/cenario/os_arena.webp", false)
	# terra do mesmo tom em qualquer altura: sem degrau de cor embaixo dos degraus do chão nem na base dos blocos
	var o2 := Image.load_from_file("godot/assets/pecas/os_chao.png"); o2.convert(Image.FORMAT_RGBA8)
	var alvo := _media(o2, Rect2i(64, 4 * 64, 512, 64)); var fator := []
	for y in range(64, 5 * 64): fator.append(1.0 if y < 64 + 40 else alvo / _media(o2, Rect2i(64, maxi(64 + 40, y - 8), 512, mini(17, 5 * 64 - y + 8))))
	if absf(fator[60] - 1.0) > 0.03:
		for y in range(64, 5 * 64):
			for x in o2.get_width(): _escala(o2, x, y, lerpf(1.0, fator[y - 64], clampf((y - 64 - 34) / 12.0, 0, 1)))
		var base := alvo / _media(o2, Rect2i(4 * 64, 8 * 64, 256, 14))
		for y in range(8 * 64, 9 * 64):
			for x in range(4 * 64, 8 * 64): _escala(o2, x, y, lerpf(base, 1.0, clampf((y - 8 * 64 - 22) / 14.0, 0, 1)))
		o2.save_png("godot/assets/pecas/os_chao.png"); print("tom: ", fator[60], " base ", base)
	quit()


func _media(i: Image, r: Rect2i) -> float:
	var s := 0.0; var n := 0
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x): s += i.get_pixel(x, y).get_luminance(); n += 1
	return s / n


func _escala(i: Image, x: int, y: int, k: float) -> void:
	var c := i.get_pixel(x, y); i.set_pixel(x, y, Color(c.r * k, c.g * k, c.b * k, c.a))
