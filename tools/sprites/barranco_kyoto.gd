extends SceneTree
## Face do barranco da gruta (KY6) numa peça só, sem emenda, feita com a terra de ky_chao.png.
## godot --headless --script tools/sprites/barranco_kyoto.gd   (na raiz do repositório)

const L := 640
const A := 448
var src: Image


func _init() -> void:
	src = Image.load_from_file("godot/assets/pecas/ky_chao.png")
	src.convert(Image.FORMAT_RGBA8)
	var o := Image.create(L, A, false, Image.FORMAT_RGBA8)
	# quatro linhas de cima: canto de pedra e, a partir dele, o chão comprido
	for y in 256:
		for x in L:
			var c := _chao(x - 144, y)
			if x < 192:
				c = src.get_pixel(1088 + x, 64 + y).lerp(c, smoothstep(144.0, 191.0, x))
			o.set_pixel(x, y, c)
	# daí para baixo: só a textura da terra funda, com o tom de cada linha igualado
	var media := []
	for y in 256:
		var m := Vector3.ZERO
		for x in 512:
			var c := src.get_pixel(64 + x, 64 + y)
			m += Vector3(c.r, c.g, c.b)
		media.append(m / 512.0)
	var fundo := Vector3.ZERO
	for y in range(216, 250):
		fundo += media[y] / 34.0
	const PASSO := 84
	for y in range(200, A):
		for x in L:
			var v := Vector3.ZERO
			var peso := 0.0
			for n in 4:
				var ly := y - 190 - n * PASSO
				if ly < 0 or ly >= 122:
					continue
				var w := smoothstep(0.0, 38.0, ly) * (1.0 - smoothstep(84.0, 122.0, ly)) + 0.0001
				var sx: int = x * (1 if n % 2 == 0 else -1) + [230, 610, 60, 400][n]
				var c := _chao(sx, 130 + ly)
				v += (Vector3(c.r, c.g, c.b) - media[130 + ly]) * w
				peso += w
			v = fundo + v / maxf(peso, 0.0001)
			var novo := Color(v.x, v.y, v.z)
			o.set_pixel(x, y, o.get_pixel(x, y).lerp(novo, smoothstep(200.0, 252.0, y)) if y < 256 else novo)
	# coluna de pedras da beirada, até embaixo
	for y in range(64, A):
		for x in 44:
			var p := src.get_pixel(1088 + x, 128 + (y - 64) % 64)
			o.set_pixel(x, y, o.get_pixel(x, y).lerp(p, 1.0 - smoothstep(30.0, 43.0, x)))
	o.save_webp("godot/assets/cenario/ky_barranco.webp", false)
	# parte fixa: tudo menos o pedaço que tapa a gruta, esfumada onde encosta na moldura de pedra
	for y in range(64, A):
		for x in 384:
			var c := o.get_pixel(x, y)
			c.a = maxf(smoothstep(356.0, 383.0, x), 1.0 - smoothstep(64.0, 76.0, y))
			o.set_pixel(x, y, c)
	o.save_webp("godot/assets/cenario/ky_barranco_fixo.webp", false)
	quit()


## chão comprido (8 blocos) repetido com a passagem esfumada
func _chao(x: int, y: int) -> Color:
	const P := 464
	var i := posmod(x, P)
	var c := src.get_pixel(64 + i, 64 + y)
	if i < 48:
		c = src.get_pixel(64 + i + P, 64 + y).lerp(c, smoothstep(0.0, 47.0, i))
	return c
