extends SceneTree
## Dá acabamento às pontas das plataformas que o recorte deixou retas no meio da tábua.
## A folha dobra de altura: em cima as peças inteiras (para emendar), embaixo as mesmas com as pontas prontas.
const R := ["ky", "bb", "vi", "ch", "po", "os", "ko", "on", "iw", "mi", "fu"]
const PADRAO := [[1, 0, 6], [9, 0, 11], [1, 3, 8], [11, 3, 5], [1, 7, 5], [8, 7, 5], [15, 7, 5]]
const BB := [[1, 0, 3], [5, 0, 6], [12, 0, 4], [1, 3, 5], [7, 3, 3], [11, 3, 3], [15, 3, 3]]
const TABUAS := ["bb5,0", "bb7,3", "po1,0", "po11,3", "po1,7", "mi1,0", "mi9,0", "mi11,3", "mi15,7", "vi15,7", "vi8,7", "ch1,0", "ch15,7", "os1,3"]
const TINTA := Color(0.075, 0.06, 0.07)

func _init() -> void:
	for r: String in R:
		var f := "res://assets/pecas/%s_plataformas.png" % r
		var a := Image.load_from_file(ProjectSettings.globalize_path(f)); a.convert(Image.FORMAT_RGBA8)
		var linhas := 12
		if a.get_height() > linhas * 64: a = a.get_region(Rect2i(0, 0, a.get_width(), linhas * 64))
		var o := Image.create(a.get_width(), linhas * 128, false, Image.FORMAT_RGBA8)
		o.blit_rect(a, Rect2i(Vector2i.ZERO, a.get_size()), Vector2i.ZERO)
		var n := 0
		for p: Array in (BB if r == "bb" else PADRAO):
			for lado in [0, 1]:
				n += int(_ponta(a, p, lado, TABUAS.has("%s%d,%d" % [r, p[0], p[1]])))
		o.blit_rect(a, Rect2i(Vector2i.ZERO, a.get_size()), Vector2i(0, linhas * 64))
		o.save_png(ProjectSettings.globalize_path(f))
		print(r, " pontas ", n)
	quit()

func _ponta(a: Image, p: Array, lado: int, tabua: bool) -> bool:
	var x0: int = p[0] * 64; var x1: int = mini((p[0] + p[2]) * 64, a.get_width()) - 1
	var y0: int = p[1] * 64; var y1: int = mini(y0 + 192, a.get_height()) - 1
	var s := 1 if lado == 0 else -1
	var b := x0 if lado == 0 else x1
	var topo := -1; var base := -1
	for y in range(y0, y1 + 1):
		if a.get_pixel(b + s * 24, y).a > 0.5:
			if topo < 0: topo = y
			base = y
	if topo < 0: return false
	var cheio := 0
	for y in range(topo, base + 1): cheio += int(a.get_pixel(b + s, y).a > 0.5)
	if cheio < (base - topo) * 0.6: return false   # já tem ponta própria
	var h := float(base - topo + 1)
	for y in range(y0, y1 + 1):
		var t := (y - topo) / h
		var rec := 2
		if tabua and t < 0.55: rec = 2 + int(15.0 * (1.0 - maxf(t, 0.0) / 0.55))
		else:
			var d := minf(y - topo, base - y) if not tabua else float(base - y)
			if d < 9.0: rec = 2 + int(9.0 - sqrt(maxf(0.0, 81.0 - (9.0 - d) * (9.0 - d))))
		for i in rec: a.set_pixel(b + s * i, y, Color(0, 0, 0, 0))
		for i in 4:
			var c := a.get_pixel(b + s * (rec + i), y)
			if c.a > 0.3: a.set_pixel(b + s * (rec + i), y, Color(c.lerp(TINTA, 0.95 if i < 3 else 0.5), c.a))
	return true
