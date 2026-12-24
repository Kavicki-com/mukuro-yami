extends SceneTree
## Objetos do cenário em fundo magenta -> atlas de quadros em godot/assets/cenario.
## O desenho não tem roxo: o que é meio rosado continua opaco e só perde o rosa.
## Uso: Godot --headless --script tools/sprites/recortar_objetos.gd -- <nome sem extensão> <quadros> <escala> <linha do chão na folha>
## Escreve no terminal os quadros [x, largura, altura, apoio x, apoio y], já na escala nova.

func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var n := int(a[1]); var e := float(a[2])
	var im := Image.load_from_file("docs/gemini/cenario/%s.jpeg" % a[0])
	im.convert(Image.FORMAT_RGBA8)
	var w := im.get_width(); var h := im.get_height()
	for y in h:
		for x in w:
			var c := im.get_pixel(x, y)
			var s := minf(c.r, c.b) - c.g
			var al := 1.0 - clampf((s - 0.36) / 0.2, 0.0, 1.0)
			if s > 0.0: c.r -= s; c.b -= s
			# terra, folha seca e poeira que pegaram o rosa do fundo voltam para o marrom (o torii é vermelho de verdade)
			if a[0] != "ky_torii" and c.r > c.g * 1.2 and c.b > c.g * 0.75:
				c.g = maxf(c.g, c.r * 0.76)
				c.b = minf(c.b, c.r * 0.56)
			c.a = al
			im.set_pixel(x, y, c if al > 0.3 else Color(0, 0, 0, 0))
	# divisa: a coluna mais limpa perto de cada célula igual
	var lim := [0]
	for i in range(1, n):
		var melhor := 0; var menos := 1 << 30
		for d in 61:
			for x in [i * w / n - d, i * w / n + d]:
				var k := 0
				for y in range(0, h, 2):
					if im.get_pixel(x, y).a > 0.3: k += 1
				if k < menos: menos = k; melhor = x
		if menos > 0: print("divisa ", i, " corta ", menos)
		lim.append(melhor)
	lim.append(w)
	var ps := []; var larg := 0; var alt := 0
	for i in n:
		var cel := Rect2i(lim[i], 0, lim[i + 1] - lim[i], h)
		var cp := im.get_region(cel)
		if a[0] == "ky_parede_rachada" and i in [3, 4]:
			# o 4º e o 5º quadro se cruzam: em cima são pedras do 4º, embaixo é poeira do 5º
			cel = Rect2i(1480, 0, 560, h) if i == 3 else Rect2i(1970, 0, 530, h)
			cp = im.get_region(cel)
			if i == 3: cp.fill_rect(Rect2i(1970 - 1480, 922, 70, h - 922), Color(0, 0, 0, 0))
			else: cp.fill_rect(Rect2i(0, 0, 70, 922), Color(0, 0, 0, 0))
		var u := cp.get_used_rect()
		var p := cp.get_region(u); u.position += cel.position
		p.fix_alpha_edges(); p.resize(roundi(u.size.x * e), roundi(u.size.y * e), Image.INTERPOLATE_LANCZOS)
		var meio := (i + 0.5) * w / n
		ps.append([p, roundi((meio - u.position.x) * e), roundi((int(a[3]) - u.position.y) * e)])
		larg += p.get_width() + 4; alt = maxi(alt, p.get_height())
	var o := Image.create(larg, alt, false, Image.FORMAT_RGBA8); var x := 0; var l := []
	for p in ps:
		o.blit_rect(p[0], Rect2i(Vector2i.ZERO, p[0].get_size()), Vector2i(x, 0))
		l.append("[%d, %d, %d, %d, %d]" % [x, p[0].get_width(), p[0].get_height(), p[1], p[2]]); x += p[0].get_width() + 4
	o.save_webp("godot/assets/cenario/%s.webp" % a[0], false)
	print(a[0], " [", ", ".join(l), "]"); quit()
