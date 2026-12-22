extends SceneTree
## Efeitos roxos do Yomikage (bola de caveira e raio) em fundo magenta. O recorte dos personagens
## apaga roxo junto com o fundo; aqui só some o que é quase magenta puro, e a borda volta à cor do desenho.
## Os quadros têm espaço limpo entre eles: cortes = divisas em x; meios e chao = ponto de apoio na folha.
## Cortes vazios = 9 células iguais, com a divisa na coluna mais limpa por perto; meios vazios = meio de cada célula.
## "preto" = folha de luz em fundo preto (aura): o brilho do ponto vira a transparência.
## "neutro" = desenho sem roxo: desconta todo o magenta da borda, que senão fica com um fio rosa.
## Uso: Godot --headless --script tools/sprites/recortar_efeitos.gd -- <pasta das folhas> <pasta de saída> [nome de uma folha]
## Escreve no terminal os quadros [x, y, largura, altura, apoio x, apoio y].

const FOLHAS := [
	["chefe_yomikage_orbe_efeito.png", "at_orbe_caveira", [316, 646, 978, 1307, 1654, 1982, 2309, 2645],
		[218, 548, 883, 1215, 1539, 1878, 2208, 2536, 2869], 647],
	["chefe_yomikage_raio_efeito.png", "at_raio", [382, 649, 962, 1307, 1675, 2002, 2330, 2677],
		[165, 499, 827, 1162, 1495, 1820, 2158, 2483, 2817], 1092],
	# docs/gemini/efeitos (22/12/2026)
	["fx_bola_impacto.jpeg", "fx_bola_impacto", [], [], 643],
	["fx_bola_cortada.jpeg", "fx_bola_cortada", [], [195, 498, 830, 1161, 1493, 1825, 2157, 2489, 2820], 649],
	["fx_corte_impacto.jpeg", "fx_corte_impacto", [], [145, 429, 719, 1072, 1404, 1736, 2068, 2400, 2731], 651, "neutro"],
	["fx_aparar.jpeg", "fx_aparar", [], [], 643, "neutro"],
	["fx_poeira.jpeg", "fx_poeira", [], [], 1095, "neutro"],
	["fx_morte_sombra.jpeg", "fx_morte_sombra", [], [], 1090, "neutro"],
	["fx_espirito_verde.jpeg", "fx_espirito_verde", [], [], 997, "neutro"],
	["fx_barril_quebra.jpeg", "fx_barril_quebra", [], [], 770, "neutro"],
	["fx_aura_kekkai.jpeg", "fx_aura_kekkai", [], [], 1084, "preto"],
]


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	for f in FOLHAS:
		if a.size() > 2 and a[2] != f[1]:
			continue
		var modo: String = f[5] if f.size() > 5 else ""
		var chave: Callable = {"preto": tirar_preto, "neutro": tirar_neutro}.get(modo, tirar_fundo)
		var im := Image.load_from_file(a[0].path_join(f[0]))
		im.convert(Image.FORMAT_RGBA8)
		for y in im.get_height():
			for x in im.get_width():
				im.set_pixel(x, y, chave.call(im.get_pixel(x, y)))
		var meios: Array = f[3].duplicate()
		if meios.is_empty():
			for i in 9:
				meios.append(roundi((i + 0.5) * im.get_width() / 9.0))
		var lim: Array = [0] + (f[2] if not f[2].is_empty() else divisas(im)) + [im.get_width()]
		var qs := []
		var larg := 0
		var alt := 0
		for i in 9:
			var cel := Rect2i(lim[i], 0, lim[i + 1] - lim[i], im.get_height())
			var u := im.get_region(cel).get_used_rect()
			qs.append(Rect2i(u.position + cel.position, u.size))
			larg += u.size.x + 4
			alt = maxi(alt, u.size.y)
		var at := Image.create(larg, alt, false, Image.FORMAT_RGBA8)
		var x := 0
		var l := []
		for i in 9:
			var q: Rect2i = qs[i]
			at.blit_rect(im, q, Vector2i(x, 0))
			l.append("[%d, 0, %d, %d, %d, %d]" % [x, q.size.x, q.size.y, meios[i] - q.position.x, f[4] - q.position.y])
			x += q.size.x + 4
		at.fix_alpha_edges()
		at.save_webp(a[1].path_join(f[1] + ".webp"), false, 0.9)
		print(f[1], " ", at.get_size(), "\n[", ", ".join(l), "]")
	quit()


## a coluna com menos desenho perto de cada divisa das 9 células; avisa quando nenhuma está limpa
static func divisas(im: Image) -> Array:
	var r := []
	for i in range(1, 9):
		var c := roundi(i * im.get_width() / 9.0)
		var melhor := c
		var menos := 1 << 30
		for d in 31:
			for x in [c - d, c + d]:
				var n := 0
				for y in im.get_height():
					if im.get_pixel(x, y).a > 0.15:
						n += 1
				if n < menos:
					menos = n
					melhor = x
		if menos > 0:
			print("  divisa ", i, " com ", menos, " px de desenho")
		r.append(melhor)
	return r


static func tirar_neutro(c: Color) -> Color:
	var fundo := clampf(minf(c.r, c.b) - c.g, 0.0, 1.0)
	var al := 1.0 - fundo
	if al < 0.3:
		return Color(0, 0, 0, 0)
	return Color(clampf((c.r - fundo) / al, 0.0, 1.0), clampf(c.g / al, 0.0, 1.0), clampf((c.b - fundo) / al, 0.0, 1.0),
		1.0 if al > 0.92 else (al - 0.3) / 0.62)


static func tirar_preto(c: Color) -> Color:
	var al := maxf(c.r, maxf(c.g, c.b))
	if al < 0.06:
		return Color(0, 0, 0, 0)
	return Color(c.r / al, c.g / al, c.b / al, al)


static func tirar_fundo(c: Color) -> Color:
	var mg := minf(c.r, c.b) - c.g
	var al := 1.0 - clampf((mg - 0.40) / 0.28, 0.0, 1.0)
	if al < 0.06:
		return Color(0, 0, 0, 0)
	if al < 1.0:
		c.r = clampf((c.r - (1.0 - al)) / al, 0.0, 1.0)
		c.g = clampf(c.g / al, 0.0, 1.0)
		c.b = clampf((c.b - (1.0 - al)) / al, 0.0, 1.0)
		c.g = minf(c.g, minf(c.r, c.b))   # fumaça fraca não fica esverdeada
	c.a = al
	return c
