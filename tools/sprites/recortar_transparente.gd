extends SceneTree
## Folhas do Nano Banana 3 (docs/gemini/animacoes), que já vêm com fundo transparente.
## Efeitos: cortes em x (vazios = 9 células, com a divisa na coluna mais limpa por perto) e ponto de apoio.
## Mukuro: cada figura é uma mancha ligada (as figuras se cruzam em x, então não dá para cortar em coluna);
## as manchas soltas (gota, ponta do lenço) vão para a figura mais próxima.
## Uso: Godot --headless --path godot --script <este arquivo> -- <pasta das folhas> <pasta godot/assets> [nome]
## Escreve no terminal os quadros: efeito [x, y, largura, altura, apoio x, apoio y]; Mukuro [x, largura, altura, âncora].

const PRETO := 0.06   # transparência abaixo disso é sujeira da folha

# nome, escala, cortes, x do apoio de cada quadro (vazio = meio das 9 células), y do apoio
const EFEITOS := [
	["fx_pedras", 0.5, [], [416, 1050, 1688, 2300, 2928, 3556, 4184, 4812, 5440], 357],
	["fx_lascas", 0.5, [], [434, 1062, 1696, 2312, 2938, 3564, 4190, 4816], 354],
	["fx_agua_queda", 0.75, [], [], 625],
	["fx_agua_passo", 0.5, [532, 1095, 1658, 2228, 2832, 3507], [278, 845, 1408, 1971, 2534, 3170, 3870], 354, 4224],
	["fx_pulo2", 0.5, [420, 945, 1735, 2471, 3178, 3877], [247, 703, 1343, 2100, 2820, 3523, 4212], 348, 4560],
	["fx_vagalumes", 0.5, [], [], 645],
	["fx_luz_ouro", 0.5, [], [], 353],
	["fx_sangue_sombra", 0.5, [], [87, 690, 1310, 1965, 2591, 3217, 3843, 4469, 5095], 356],
	["fx_fumaca_sombra", 0.75, [], [], 647],
	["fx_palha", 0.75, [], [], 640],
	["fx_anel", 0.8, [607, 1234, 1860, 2481, 3130, 3756, 4386, 5016], [314, 939, 1563, 2190, 2812, 3444, 4068, 4693, 5319], 352],
	["fx_onda_terra", 0.55, [], [], 614, 5632, 622],   # o último: abaixo desta linha é chão, corta
]
# folha, atlas, altura do quadro 0 do chapéu ao pé, no atlas, como achar a âncora
const MUKURO := [
	["mk_bau", "NMbau", 385.0, "pes"],
	["mk_velho", "NMvel", 385.0, "pe_de_tras"],
	["mk_afunda", "NMafu", 375.0, "massa"],
	["ho_chora", "NHcho", 220.0, "pes", "hotaru"],
]


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	for f in EFEITOS:
		if a.size() < 3 or a[2] == f[0]:
			_efeito(f, a[0], a[1].path_join("efeitos"))
	for f in MUKURO:
		if a.size() < 3 or a[2] == f[0]:
			_mukuro(f, a[0], a[1].path_join(f[4] if f.size() > 4 else "mukuro"))
	quit()


func _abrir(p: String) -> Image:
	var im := Image.load_from_file(p)
	im.convert(Image.FORMAT_RGBA8)
	return im


func _efeito(f: Array, de: String, para: String) -> void:
	var im := _abrir(de.path_join(f[0] + ".png"))
	if f.size() > 6:
		im.fill_rect(Rect2i(0, f[6], im.get_width(), im.get_height() - f[6]), Color.TRANSPARENT)
	var e: float = f[1]
	var meios: Array = f[3]
	if meios.is_empty():
		for i in 9:
			meios = meios + [roundi((i + 0.5) * im.get_width() / 9.0)]
	var n := meios.size()
	var lim: Array = [0]
	lim.append_array(f[2] if not f[2].is_empty() else _divisas(im).slice(0, n - 1))
	lim.append(f[5] if f.size() > 5 else (im.get_width() if n == 9 else roundi(n * im.get_width() / 9.0)))
	var partes: Array[Image] = []
	var l := []
	var larg := 0
	var alt := 0
	for i in n:
		var cel := Rect2i(lim[i], 0, lim[i + 1] - lim[i], im.get_height())
		var u := _usado(im, cel)
		var p := im.get_region(u)
		p.fix_alpha_edges()
		p.resize(maxi(1, roundi(u.size.x * e)), maxi(1, roundi(u.size.y * e)), Image.INTERPOLATE_LANCZOS)
		partes.append(p)
		l.append("[%d, 0, %d, %d, %d, %d]" % [larg, p.get_width(), p.get_height(),
			roundi((meios[i] - u.position.x) * e), roundi((f[4] - u.position.y) * e)])
		larg += p.get_width() + 4
		alt = maxi(alt, p.get_height())
	_juntar(partes, larg, alt, para.path_join(f[0] + ".webp"))
	print("Q ", f[0], " [", ", ".join(l), "]")


func _usado(im: Image, cel: Rect2i) -> Rect2i:
	var d := im.get_data()
	var w := im.get_width()
	var a := Vector2i(cel.end.x, cel.end.y)
	var b := Vector2i(cel.position.x, cel.position.y)
	for y in range(cel.position.y, cel.end.y):
		for x in range(cel.position.x, cel.end.x):
			if d[(y * w + x) * 4 + 3] > PRETO * 255.0:
				a = Vector2i(mini(a.x, x), mini(a.y, y))
				b = Vector2i(maxi(b.x, x), maxi(b.y, y))
	return Rect2i(a, b - a + Vector2i.ONE) if b.x >= a.x else Rect2i(cel.position, Vector2i.ONE)


func _divisas(im: Image) -> Array:
	var r := []
	for i in range(1, 9):
		var c := roundi(i * im.get_width() / 9.0)
		var melhor := c
		var menos := 1 << 30
		for d in 60:
			for x in [c - d, c + d]:
				var n := 0
				for y in im.get_height():
					if im.get_pixel(x, y).a > PRETO:
						n += 1
				if n < menos:
					menos = n
					melhor = x
		if menos > 0:
			print("  divisa ", i, " com ", menos, " px de desenho")
		r.append(melhor)
	return r


func _mukuro(f: Array, de: String, para: String) -> void:
	var im := _abrir(de.path_join(f[0] + ".png"))
	var w := im.get_width()
	var h := im.get_height()
	var d := im.get_data()
	# manchas ligadas (vizinhos de lado e em diagonal)
	var dono := PackedInt32Array()
	dono.resize(w * h)
	var manchas := []   # [tamanho, x mín, x máx, y mín, y máx]
	for ini in w * h:
		if dono[ini] != 0 or d[ini * 4 + 3] <= PRETO * 255.0:
			continue
		var id := manchas.size() + 1
		var m := [0, w, 0, h, 0]
		var pilha := PackedInt32Array([ini])
		dono[ini] = id
		while not pilha.is_empty():
			var p := pilha[pilha.size() - 1]
			pilha.remove_at(pilha.size() - 1)
			var x := p % w
			var y := p / w
			m[0] += 1
			m[1] = mini(m[1], x)
			m[2] = maxi(m[2], x)
			m[3] = mini(m[3], y)
			m[4] = maxi(m[4], y)
			for dy in range(maxi(0, y - 1), mini(h, y + 2)):
				for dx in range(maxi(0, x - 1), mini(w, x + 2)):
					var v := dy * w + dx
					if dono[v] == 0 and d[v * 4 + 3] > PRETO * 255.0:
						dono[v] = id
						pilha.append(v)
		manchas.append(m)
	var ordem := range(manchas.size())
	ordem.sort_custom(func(p, q): return manchas[p][0] > manchas[q][0])
	var figs: Array = ordem.slice(0, 9)
	figs.sort_custom(func(p, q): return manchas[p][1] + manchas[p][2] < manchas[q][1] + manchas[q][2])
	print("  ", f[0], ": ", manchas.size(), " manchas; as 9 figuras têm ", figs.map(func(i): return manchas[i][0]))
	var de_quem := {}
	for i in manchas.size():
		if manchas[i][0] < 12:
			continue   # sujeira
		var melhor := 0
		var perto := INF
		for k in 9:
			var g: Array = manchas[figs[k]]
			var dist: float = absf((manchas[i][1] + manchas[i][2]) / 2.0 - (g[1] + g[2]) / 2.0)
			if figs[k] == i:
				dist = -1.0
			if dist < perto:
				perto = dist
				melhor = k
		de_quem[i + 1] = melhor
	var topo := h
	var pe := 0
	for k in 9:
		topo = mini(topo, manchas[figs[k]][3])
		pe = maxi(pe, manchas[figs[k]][4] + 1)
	# escala pelo quadro 0: do topo do chapéu (primeira linha larga) ao pé
	var g0: Array = manchas[figs[0]]
	var chapeu: int = g0[3]
	for y in range(g0[3], g0[4]):
		var corrida := 0
		var maior := 0
		for x in range(g0[1], g0[2] + 1):
			corrida = corrida + 1 if dono[y * w + x] == figs[0] + 1 else 0
			maior = maxi(maior, corrida)
		if maior > 90:
			chapeu = y
			break
	var e: float = f[2] / (g0[4] + 1 - chapeu)
	var alt := roundi((pe - topo) * e)
	var partes: Array[Image] = []
	var l := []
	var larg := 0
	for k in 9:
		var g: Array = manchas[figs[k]]
		var x0: int = maxi(0, g[1] - 2)
		var x1: int = mini(w, g[2] + 3)
		var p := Image.create((x1 - x0), pe - topo, false, Image.FORMAT_RGBA8)
		var soma := 0.0
		var n := 0
		var pe_a := w
		var pe_b := 0
		for y in range(topo, pe):
			for x in range(x0, x1):
				var id := dono[y * w + x]
				if id == 0 or de_quem.get(id, -1) != k:
					continue
				p.set_pixel(x - x0, y - topo, im.get_pixel(x, y))
				soma += x
				n += 1
				if y > g[4] - 45:
					pe_a = mini(pe_a, x)
					pe_b = maxi(pe_b, x)
		var anc := soma / n
		if f[3] == "pes":
			anc = (pe_a + pe_b) / 2.0
		elif f[3] == "pe_de_tras":   # a bengala encosta no chão na frente: conta do pé de trás
			anc = pe_a + 120.0
		p.fix_alpha_edges()
		var nw := maxi(1, roundi((x1 - x0) * e))
		p.resize(nw, alt, Image.INTERPOLATE_LANCZOS)
		partes.append(p)
		l.append("\"%s%d\": [%d, %d, %d, %.1f]" % [f[1], k, larg, nw, alt, (anc - x0) * e])
		larg += nw + 4
	_juntar(partes, larg, alt, para.path_join("at_%s.webp" % f[1]))
	print("M ", ", ".join(l), "   escala %.3f" % e)


func _juntar(partes: Array[Image], larg: int, alt: int, para: String) -> void:
	var at := Image.create(larg, alt, false, Image.FORMAT_RGBA8)
	var x := 0
	for p in partes:
		at.blit_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), Vector2i(x, 0))
		x += p.get_width() + 4
	at.save_webp(para, false, 0.9)
	print(para.get_file(), " ", at.get_size())
