extends SceneTree
## Folha de peças do Gemini (gabarito de 21x12 células de 128 px) -> atlas de blocos de 64 px, sem o fundo magenta.
## Uso: godot --headless --script tools/sprites/recortar_pecas.gd -- entrada saida chao|plataformas
func _init():
	var a := OS.get_cmdline_user_args()
	var i := Image.load_from_file(a[0]); i.convert(Image.FORMAT_RGBA8)
	for y in i.get_height():
		for x in i.get_width():
			var c := i.get_pixel(x, y)
			var m := minf(c.r, c.b) - c.g
			var al := 1.0 - clampf((m - 0.10) / 0.55, 0.0, 1.0)
			if al < 1.0 and al > 0.0:
				# tira o magenta misturado na borda
				c = Color(clampf((c.r - (1.0 - al)) / al, 0, 1), clampf(c.g / al, 0, 1), clampf((c.b - (1.0 - al)) / al, 0, 1))
			var s := maxf(minf(c.r, c.b) - c.g, 0.0)
			c.r -= s; c.b -= s; c.a = 0.0 if al < 0.12 else al
			i.set_pixel(x, y, c if c.a > 0 else Color(0, 0, 0, 0))
	i.resize(1344, 768, Image.INTERPOLATE_LANCZOS)
	# blocos que repetem: as beiradas ganham o espelho do desenho de dentro, sem o fio do fundo magenta (x, y, largura, altura em células)
	if a[2] == "chao":
		for r: Rect2i in [Rect2i(1, 1, 8, 4), Rect2i(10, 1, 10, 4), Rect2i(1, 7, 10, 4), Rect2i(12, 7, 2, 4), Rect2i(15, 7, 5, 1)]:
			var x0 := r.position.x * 64; var x1 := r.end.x * 64; var y0 := r.position.y * 64; var y1 := r.end.y * 64
			for k in 7:
				for y in range(y0 - 32, y1):
					i.set_pixel(x0 + k, y, i.get_pixel(x0 + 13 - k, y))
					i.set_pixel(x1 - 1 - k, y, i.get_pixel(x1 - 14 + k, y))
			for k in 4:
				for x in range(x0, x1):
					var c := i.get_pixel(x, y1 - 8 + k)
					if c.a > 0.9: i.set_pixel(x, y1 - 1 - k, c)
			# nada passa da beirada
			for y in range(y0 - 32, y1 + 3):
				for k in 3: i.set_pixel(x0 - 1 - k, y, Color(0, 0, 0, 0)); i.set_pixel(x1 + k, y, Color(0, 0, 0, 0))
			for x in range(x0, x1):
				for k in 3: i.set_pixel(x, y1 + k, Color(0, 0, 0, 0))
	var o := Image.create(1344, 768, false, Image.FORMAT_RGBA8)
	if a[2] == "plataformas":
		# as barras do gabarito começam em 1,5 / 5 / 8,5 células; aqui passam para as linhas 1 / 4 / 8
		o.blit_rect(i, Rect2i(0, 32, 1344, 192), Vector2i(0, 0))
		o.blit_rect(i, Rect2i(0, 256, 1344, 192), Vector2i(0, 192))
		o.blit_rect(i, Rect2i(0, 480, 1344, 192), Vector2i(0, 448))
	else:
		o.blit_rect(i, Rect2i(0, 0, 1344, 768), Vector2i.ZERO)
	o.save_png(a[1]); quit()
