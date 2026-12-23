extends SceneTree
## Folhas de uma região (docs/gemini/cenario/<p>_*.jpeg) -> peças do jogo. Serve da Casa de chá em diante.
## Uso: Godot --headless --script tools/sprites/recortar_regiao.gd -- <p> chao|plataformas|objetos|parede|quebra|velhinha
## chao: rodar antes o recortar_pecas.gd.

# onde o gabarito põe cada barra na folha, e onde ela vai no atlas em blocos (x, y, largura)
const BARRAS := [
	[Rect2i(100, 100, 850, 330), Vector3i(1, 1, 6)], [Rect2i(1080, 100, 1560, 330), Vector3i(9, 1, 11)],
	[Rect2i(100, 560, 1130, 330), Vector3i(1, 4, 8)], [Rect2i(1340, 560, 800, 330), Vector3i(11, 4, 5)],
	[Rect2i(100, 1000, 750, 330), Vector3i(1, 8, 5)], [Rect2i(960, 1000, 780, 330), Vector3i(8, 8, 5)],
	[Rect2i(1840, 1000, 800, 330), Vector3i(15, 8, 5)],
]
# cor do fundo da terra e escala dos objetos
const TERRA := {"ch": Color(0.125, 0.112, 0.095), "po": Color(0.105, 0.13, 0.15), "os": Color(0.115, 0.115, 0.11), "ko": Color(0.12, 0.122, 0.13), "on": Color(0.135, 0.115, 0.09), "iw": Color(0.1, 0.115, 0.125), "mi": Color(0.13, 0.115, 0.095), "fu": Color(0.085, 0.093, 0.108)}
const OBJ := {"ch": 0.5, "po": 0.55, "os": 0.55, "ko": 0.55, "on": 0.6, "iw": 0.58, "mi": 0.6, "fu": 0.55}

var p := ""


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	p = a[0]
	for k in a.slice(1):
		call("_" + k)
	quit()


func _folha(nome: String, corrige := true) -> Image:
	var im := Image.load_from_file("docs/gemini/cenario/%s_%s.jpeg" % [p, nome])
	if im.get_width() != 2688: im.resize(2688, 1512, Image.INTERPOLATE_LANCZOS)   # algumas folhas vieram 1% maiores
	im.convert(Image.FORMAT_RGBA8)
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			var s := minf(c.r, c.b) - c.g
			if s <= 0.0:
				continue
			var al := 1.0 - clampf((s - 0.22) / 0.2, 0.0, 1.0)
			c.r -= s; c.b -= s; c.a = al
			if corrige and (p != "mi" or s > 0.1) and c.r > c.g * 1.14 and c.b > c.g * 0.8:
				c.g = maxf(c.g, c.r * 0.86); c.b = minf(c.b, c.r * 0.72)
			im.set_pixel(x, y, c if al > 0.35 else Color(0, 0, 0, 0))
	return im


func _menor(i: Image, e: float) -> Image:
	i.fix_alpha_edges()
	i.resize(roundi(i.get_width() * e), roundi(i.get_height() * e), Image.INTERPOLATE_LANCZOS)
	return i


## a terra escurece com a fundura, para as emendas sumirem; as pedras da beirada continuam claras
func _chao() -> void:
	var f := "godot/assets/pecas/%s_chao.png" % p
	var i := Image.load_from_file(f); i.convert(Image.FORMAT_RGBA8)
	_miolo(i)
	var fundo: Color = TERRA[p]
	for r: Rect2i in [Rect2i(1, 1, 19, 4), Rect2i(1, 7, 10, 4), Rect2i(12, 7, 2, 4)]:
		for x in range(r.position.x * 64, r.end.x * 64):
			var topo := 192 if r.position.y == 1 and x >= 13 * 64 and x < 17 * 64 else r.position.y * 64
			for y in range(topo, r.end.y * 64):
				var c := i.get_pixel(x, y)
				if c.a < 0.9: continue
				var cinza := clampf((c.g + c.b - c.r * 1.7) * 9.0, 0.0, 1.0)
				var n := c.lerp(fundo, clampf((y - topo - 42) / 50.0, 0.0, 1.0) * 0.7 * (1.0 - cinza * 0.7)); n.a = c.a
				i.set_pixel(x, y, n)
	_beirada_funda(i, 17, 18, 15, false)
	_beirada_funda(i, 12, 11, 16, true)
	i.save_png(f)


## cópia do 2º bloco da beirada com a terra já escura e igual à vizinha: é ela que se repete para baixo (15,9 e 16,9)
func _beirada_funda(i: Image, col: int, viz: int, alvo: int, direita: bool) -> void:
	var fundo: Color = TERRA[p]
	for y in 64:
		for x in 64:
			var c := i.get_pixel(col * 64 + x, 128 + y)
			if c.a >= 0.9:
				var d := 63 - x if direita else x   # distância da borda de fora
				if d > 44:
					c = c.lerp(i.get_pixel(viz * 64 + 63 - x, 256 + y), smoothstep(44.0, 56.0, d))
				elif (c.g + c.b - c.r * 1.7) * 9.0 < 0.5:
					c = c.lerp(fundo, 0.45)
				c.a = 1.0
			i.set_pixel(alvo * 64 + x, 9 * 64 + y, c)


## a pedra da beirada fica dentro dos blocos que se repetem (1, 8, 10 e 19): eles recebem a terra vizinha
func _miolo(i: Image) -> void:
	var o := i.duplicate() as Image
	for y in range(108 if p == "mi" else 0, 320):   # Miyajima: a calçada já emenda sozinha
		for k in 128:
			var c := o.get_pixel(511 - k, y).lerp(o.get_pixel(128 + 127 - k, y), smoothstep(0.42, 0.58, k / 127.0))
			i.set_pixel(512 + k if k < 64 else k, y, c)
		for k in 64:
			var q := smoothstep(0.3, 0.7, k / 63.0)
			i.set_pixel(1216 + k, y, o.get_pixel(1215 - k, y).lerp(o.get_pixel(192 + k, y), q))
			i.set_pixel(640 + k, y, o.get_pixel(255 - 64 - k, y).lerp(o.get_pixel(704 + 63 - k, y), q))


func _plataformas() -> void:
	var im := _folha("plataformas")
	var o := Image.create(1344, 768, false, Image.FORMAT_RGBA8)
	for b in BARRAS:
		var q := im.get_region(b[0]); q = q.get_region(q.get_used_rect())
		q.fix_alpha_edges(); q.resize(b[1].z * 64, roundi(q.get_height() * 0.5), Image.INTERPOLATE_LANCZOS)
		o.blit_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), Vector2i(b[1].x * 64, b[1].y * 64 + 3))
		print("barra ", b[1], " espessura ", q.get_height())
	o.save_png("godot/assets/pecas/%s_plataformas.png" % p)


func _objetos() -> void:
	var im := _folha("objetos"); var faixas := []; var ini := -1
	for x in im.get_width():
		var n := 0
		for y in range(0, im.get_height(), 2):
			if im.get_pixel(x, y).a > 0.5: n += 1
		if n > 2 and ini < 0: ini = x
		elif n <= 2 and ini >= 0:
			if x - ini > 60: faixas.append(Vector2i(ini, x))
			ini = -1
	if p == "on": faixas = [faixas[0], faixas[1], Vector2i(faixas[2].x, faixas[5].y)] + faixas.slice(6)   # varal: a corda é fina demais para contar
	var ps := []; var larg := 0; var alt := 0
	var soltos := _ilhas(im) if p in ["mi", "fu"] else []   # objetos que se cruzam na largura sem se tocar
	if not soltos.is_empty(): faixas = range(soltos.size())
	for f in faixas:
		var q: Image = soltos[f] if not soltos.is_empty() else im.get_region(Rect2i(f.x, 0, f.y - f.x, im.get_height()))
		q = _menor(q.get_region(q.get_used_rect()), OBJ[p])
		if p == "ch" and ps.size() in [1, 2, 3, 4]: _menos_verde(q)   # móveis de dentro: sem limo vivo
		ps.append(q); larg += q.get_width() + 4; alt = maxi(alt, q.get_height())
	var o := Image.create(larg, alt, false, Image.FORMAT_RGBA8); var x := 0
	for q in ps:
		o.blit_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), Vector2i(x, 0))
		print("objeto [", x, ",0,", q.get_width(), ",", q.get_height(), "]"); x += q.get_width() + 4
	o.save_webp("godot/assets/cenario/%s_objetos.webp" % p, false)


## cada desenho ligado vira uma imagem, da esquerda para a direita; pedacinhos soltos vão com o desenho que os cerca
func _ilhas(im: Image) -> Array:
	var w := im.get_width() / 2; var h := im.get_height() / 2; var dono := PackedInt32Array(); dono.resize(w * h); var ret := []; var tam := []
	for y0 in h:
		for x0 in w:
			if dono[y0 * w + x0] != 0 or im.get_pixel(x0 * 2, y0 * 2).a < 0.35: continue
			var id := ret.size() + 1; var pilha := PackedInt32Array([y0 * w + x0]); dono[y0 * w + x0] = id; var a := Vector2i(x0, y0); var b := a; var n := 0
			while not pilha.is_empty():
				var k := pilha[-1]; pilha.resize(pilha.size() - 1); var x := k % w; var y := k / w; n += 1
				a = Vector2i(mini(a.x, x), mini(a.y, y)); b = Vector2i(maxi(b.x, x), maxi(b.y, y))
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
					var u := x + d.x; var v := y + d.y
					if u < 0 or v < 0 or u >= w or v >= h or dono[v * w + u] != 0 or im.get_pixel(u * 2, v * 2).a < 0.35: continue
					dono[v * w + u] = id; pilha.append(v * w + u)
			ret.append(Rect2i(a, b - a + Vector2i.ONE)); tam.append(n)
	var grandes := range(ret.size()).filter(func(i): return tam[i] > 4000)
	grandes.sort_custom(func(i, j): return ret[i].position.x < ret[j].position.x)
	var saida := []
	for g in grandes:
		var r: Rect2i = ret[g]; var o := Image.create(r.size.x * 2, r.size.y * 2, false, Image.FORMAT_RGBA8)
		for y in o.get_height():
			for x in o.get_width():
				var d := dono[(r.position.y + y / 2) * w + r.position.x + x / 2]
				if d == g + 1 or (d > 0 and tam[d - 1] <= 4000 and r.encloses(ret[d - 1])): o.set_pixel(x, y, im.get_pixel(r.position.x * 2 + x, r.position.y * 2 + y))
		saida.append(o)
	return saida


func _menos_verde(q: Image) -> void:
	for y in q.get_height():
		for x in q.get_width():
			var c := q.get_pixel(x, y)
			if c.g > c.r: c.g = lerpf(c.r, c.g, 0.25); q.set_pixel(x, y, c)


## 8 fiadas = 8 blocos; as colunas 8 a 15 são o espelho das outras
func _parede() -> void:
	var i := Image.load_from_file("docs/gemini/cenario/%s_parede.jpeg" % p); i.convert(Image.FORMAT_RGBA8)
	i.resize(512, 512, Image.INTERPOLATE_LANCZOS); i.adjust_bcs(0.72, 1.0, 1.0)
	var o := Image.create(1024, 512, false, Image.FORMAT_RGBA8)
	o.blit_rect(i, Rect2i(0, 0, 512, 512), Vector2i.ZERO)
	i.flip_x(); o.blit_rect(i, Rect2i(0, 0, 512, 512), Vector2i(512, 0))
	o.save_png("godot/assets/pecas/%s_parede.png" % p)


func _velhinha() -> void:
	var im := _folha("velhinha", false); var o := Image.create(2560, 324, false, Image.FORMAT_RGBA8); var x := 0
	for r: Rect2i in [Rect2i(88, 300, 328, 996), Rect2i(492, 300, 328, 996), Rect2i(900, 300, 328, 996), Rect2i(1304, 300, 328, 996), Rect2i(1716, 300, 420, 996), Rect2i(2196, 300, 424, 996)]:
		var q := _menor(im.get_region(r), 0.325)
		o.blit_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), Vector2i(x, 0)); print("quadro [", x, ", ", q.get_width(), ", ", q.get_height(), "]"); x += q.get_width() + 4
	o.get_region(Rect2i(0, 0, x, 324)).save_webp("godot/assets/cenario/ch_velhinha.webp", false)


## parede da adega quebrando (ch_parede_quebra.png, 3840x2160): 6 quadros de 640 em 640, parede de 240x718 = 2x6 blocos
func _quebra() -> void:
	var im := Image.load_from_file("docs/gemini/cenario/%s_parede_quebra.png" % p); im.convert(Image.FORMAT_RGBA8)
	var e := 384.0 / 718.0; var alvo := _media(Image.load_from_file("godot/assets/pecas/%s_parede.png" % p), Rect2i(0, 0, 512, 512))
	var m := _media(im, Rect2i(160, 660, 210, 690)); var k := alvo / m; print("brilho x", k)
	var ps := []; var larg := 0
	for f: Vector2i in [Vector2i(146, 387), Vector2i(774, 1077), Vector2i(1424, 1753), Vector2i(2064, 2444), Vector2i(2711, 3058), Vector2i(3345, 3694)]:
		var q := im.get_region(Rect2i(f.x, 600, f.y - f.x, 769))
		for y in q.get_height():
			for x in q.get_width():
				var c := q.get_pixel(x, y); var s := minf(c.r, c.b) - c.g
				if s > 0.12: q.set_pixel(x, y, Color(0, 0, 0, 0))
				else: q.set_pixel(x, y, Color((c.r - maxf(s, 0)) * k, c.g * k, (c.b - maxf(s, 0)) * k))
		q = _menor(q, e); ps.append([q, (266 + 640 * ps.size() - f.x) * e]); larg += q.get_width() + 4
	var o := Image.create(larg, ps[0][0].get_height(), false, Image.FORMAT_RGBA8); var x := 0; var t := []
	for q in ps:
		o.blit_rect(q[0], Rect2i(Vector2i.ZERO, q[0].get_size()), Vector2i(x, 0))
		t.append("PackedFloat32Array(%d, %d, %d, %d, %d, 1)" % [x, q[0].get_width(), q[0].get_height(), roundi(q[1]), q[0].get_height()]); x += q[0].get_width() + 4
	o.save_webp("godot/assets/cenario/%s_parede_quebra.webp" % p, false); print("QUADROS ", ", ".join(t))


func _media(i: Image, r: Rect2i) -> float:
	var s := 0.0; var n := 0
	for y in range(r.position.y, r.end.y, 3):
		for x in range(r.position.x, r.end.x, 3): s += i.get_pixel(x, y).get_luminance(); n += 1
	return s / n


## terra do mesmo tom em qualquer altura: sem degrau de cor embaixo dos degraus do chão nem na base dos blocos. Rodar uma vez, depois do chao
func _tom() -> void:
	var f := "godot/assets/pecas/%s_chao.png" % p
	var o := Image.load_from_file(f); o.convert(Image.FORMAT_RGBA8)
	var alvo := _media(o, Rect2i(64, 4 * 64, 512, 64)); var fator := []
	for y in range(64, 5 * 64): fator.append(1.0 if y < 64 + 40 else alvo / _media(o, Rect2i(64, maxi(64 + 40, y - 8), 512, mini(17, 5 * 64 - y + 8))))
	for y in range(64, 5 * 64):
		for x in o.get_width(): _escala(o, x, y, lerpf(1.0, fator[y - 64], clampf((y - 64 - 34) / 12.0, 0, 1)))
	var base := alvo / _media(o, Rect2i(4 * 64, 8 * 64, 256, 14))
	for y in range(8 * 64, 9 * 64):
		for x in range(4 * 64, 8 * 64): _escala(o, x, y, lerpf(base, 1.0, clampf((y - 8 * 64 - 22) / 14.0, 0, 1)))
	o.save_png(f); print("tom: ", fator[60], " base ", base)


func _escala(i: Image, x: int, y: int, k: float) -> void:
	var c := i.get_pixel(x, y); i.set_pixel(x, y, Color(c.r * k, c.g * k, c.b * k, c.a))
