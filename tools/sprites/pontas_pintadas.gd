extends SceneTree
## Põe as pontas pintadas (docs/gemini/para_gerar_pontas/pt_pontas.png) nas plataformas que acabavam cortadas.
## Nas folhas de peças, as linhas 0-11 são as peças inteiras (para emendar) e as 12-23 as mesmas com ponta:
## só as linhas 12-23 são refeitas, a partir das 0-11. Substitui o acabamento de pontas_plataformas.gd.
const R := ["ky", "bb", "vi", "ch", "po", "os", "ko", "on", "iw", "mi", "fu"]
const PADRAO := [[1, 0, 6], [9, 0, 11], [1, 3, 8], [11, 3, 5], [1, 7, 5], [8, 7, 5], [15, 7, 5]]
const BB := [[1, 0, 3], [5, 0, 6], [12, 0, 4], [1, 3, 5], [7, 3, 3], [11, 3, 3], [15, 3, 3]]
# ponta na folha: x inicial, x do corte, linha de pisar, pé (medidas da folha a 1360 px de largura; o arquivo tem o dobro)
const PONTA := {"corda": [51, 161, 181, 277], "cinta": [383, 466, 181, 274], "bronze": [705, 791, 182, 277], "pedra": [1034, 1119, 181, 277],
	"telha": [38, 214, 464, 591], "ferro": [379, 455, 490, 577], "bambu": [706, 787, 496, 571], "muro": [1033, 1105, 476, 589]}
# peça -> ponta ("" = a peça já termina bem do jeito que está)
const QUAL := {"ky8,7": "redonda", "bb1,0": "bambu", "bb5,0": "bambu", "bb12,0": "pedra", "bb1,3": "redonda", "bb7,3": "corda", "bb11,3": "redonda", "bb15,3": "bambu",
	"vi1,0": "ferro", "vi1,3": "telha", "vi11,3": "cinta", "vi8,7": "ferro", "vi15,7": "cinta",
	"ch1,0": "corda", "ch9,0": "telha", "ch1,3": "ferro", "ch11,3": "", "ch15,7": "corda",
	"po1,0": "corda", "po9,0": "bronze", "po1,3": "corda", "po11,3": "", "po1,7": "cinta", "po8,7": "ferro", "po15,7": "pedra",
	"os1,0": "ferro", "os9,0": "telha", "os1,3": "corda", "os11,3": "ferro", "os1,7": "redonda", "os15,7": "bambu",
	"ko1,0": "ferro", "ko1,3": "ferro", "ko11,3": "muro", "ko1,7": "ferro", "ko15,7": "pedra",
	"on1,0": "ferro", "on1,7": "pedra", "on8,7": "pedra", "iw1,0": "", "iw9,0": "", "iw1,3": "pedra", "iw11,3": "", "iw1,7": "pedra",
	"mi1,0": "bronze", "mi9,0": "bronze", "mi11,3": "bronze", "mi1,7": "pedra", "mi8,7": "ferro", "mi15,7": "corda",
	"fu1,0": "ferro", "fu11,3": "pedra", "fu1,7": "pedra", "fu15,7": "telha"}
# peças em que só um lado já tinha acabamento: recebem a mesma ponta dos dois lados
const DOIS := ["on1,0", "fu1,0", "fu11,3", "fu15,7", "iw1,7"]
# borda direita da amarra (corda ou cinta), do topo ao pé: dali para a direita continua a peça original
const BORDA := {"corda": [[181, 161], [277, 123]], "cinta": [[181, 466], [207, 431], [277, 431]], "ferro": [[490, 455], [512, 436], [577, 436]], "bambu": [[496, 786], [571, 775]]}
var folha: Image

func _init() -> void:
	folha = Image.load_from_file(ProjectSettings.globalize_path("res://").path_join("../docs/gemini/para_gerar_pontas/pt_pontas.png"))
	folha.convert(Image.FORMAT_RGBA8)
	for r: String in R:
		var f := ProjectSettings.globalize_path("res://assets/pecas/%s_plataformas.png" % r)
		var o := Image.load_from_file(f)
		o.convert(Image.FORMAT_RGBA8)
		var a := o.get_region(Rect2i(0, 0, o.get_width(), 768))
		var s := ""
		for p: Array in (BB if r == "bb" else PADRAO):
			var k := "%s%d,%d" % [r, p[0], p[1]]
			var q: String = QUAL.get(k, "?")
			for lado in 2:
				s += " " + k + _ponta(a, p, lado, q, k)
		o.blit_rect(a, Rect2i(0, 0, a.get_width(), 768), Vector2i(0, 768))
		o.save_png(f)
		print(s)
	quit()

func _media(im: Image, r: Rect2i) -> Vector3:
	var m := Vector3.ZERO
	var n := 0
	for y in range(r.position.y, r.end.y, 2):
		for x in range(r.position.x, r.end.x, 2):
			var c := im.get_pixel(x, y)
			if c.a > 0.8:
				m += Vector3(c.r, c.g, c.b)
				n += 1
	return m / maxf(n, 1.0)

func _ponta(a: Image, p: Array, lado: int, qual: String, nome: String) -> String:
	var x0: int = p[0] * 64
	var x1: int = mini((p[0] + p[2]) * 64, a.get_width()) - 1
	var y0: int = p[1] * 64
	var y1: int = mini(y0 + 192, a.get_height()) - 1
	var s := 1 if lado == 0 else -1
	var b := x0 if lado == 0 else x1
	var topo := -1
	var base := -1
	for y in range(y0, y1 + 1):
		if a.get_pixel(b + s * 40, y).a > 0.5:
			if topo < 0: topo = y
			base = y
	if topo < 0: return "-vazia"
	var cheio := 0
	for y in range(topo, base + 1): cheio += int(a.get_pixel(b + s, y).a > 0.5)
	if qual == "redonda": return _redonda(a, b, s, topo, base)
	if (cheio < (base - topo) * 0.6 and not DOIS.has(nome)) or qual in ["", "?"]:
		return "-propria" + ("(?)" if qual == "?" and cheio >= (base - topo) * 0.6 else "")
	var q: Array = PONTA[qual]
	var e: float = float(base - topo + 1) / ((q[3] - q[2]) * 2.0)
	var larg := mini(62, roundi((q[1] - q[0]) * 2.0 * e))
	var ex: float = (q[1] - q[0]) * 2.0 / larg       # quanto da folha cabe em cada pixel, na horizontal
	var sobe := 34.0 if qual == "telha" else 5.0
	var acima := clampi(roundi(sobe * 2.0 * e), 1, 9)   # o que passa da linha de pisar é achatado para caber na peça
	var mp := _media(a, Rect2i(b if lado == 0 else b - 95, topo, 96, base - topo + 1))
	var mc := _media(folha, Rect2i(q[0] * 2, q[2] * 2, (q[1] - q[0]) * 2, (q[3] - q[2]) * 2))
	var g := Vector3(mp.x / mc.x, mp.y / mc.y, mp.z / mc.z)
	if qual in ["cinta", "bronze", "ferro"]:
		g = Vector3.ONE * ((mp.x + mp.y + mp.z) / (mc.x + mc.y + mc.z))
	g = g.clamp(Vector3.ONE * 0.55, Vector3.ONE * 1.5)
	for i in larg:
		for y in range(y0, y1 + 1):
			if q[0] + i * ex / 2.0 <= _borda(qual, q[2] + (y - topo) / e / 2.0, q[1]): a.set_pixel(b + s * i, y, Color(0, 0, 0, 0))
		for y in range(maxi(y0, topo - acima), mini(y1, base + 3) + 1):
			var fy0: float = q[2] * 2.0 + (y - topo) / e
			var fy1: float = fy0 + 1.0 / e
			if y < topo:
				fy0 = q[2] * 2.0 - (topo - y) * sobe * 2.0 / acima
				fy1 = fy0 + sobe * 2.0 / acima
			if q[0] + i * ex / 2.0 > _borda(qual, fy0 / 2.0, q[1]): continue
			a.set_pixel(b + s * i, y, _amostra(q[0] * 2.0 + i * ex, fy0, q[0] * 2.0 + (i + 1) * ex, fy1, g))
	return "=" + qual + str(larg)

func _amostra(xa: float, ya: float, xb: float, yb: float, g: Vector3) -> Color:
	var m := Vector3.ZERO
	var al := 0.0
	var n := 0
	for y in range(int(ya), maxi(int(ya) + 1, int(ceilf(yb)))):
		for x in range(int(xa), maxi(int(xa) + 1, int(ceilf(xb)))):
			var c := folha.get_pixel(x, y)
			m += Vector3(c.r, c.g, c.b) * c.a
			al += c.a
			n += 1
	if al <= 0.001: return Color(0, 0, 0, 0)
	m = m / al * g
	return Color(minf(m.x, 1.0), minf(m.y, 1.0), minf(m.z, 1.0), al / n)

func _borda(qual: String, y: float, reto: float) -> float:
	if not BORDA.has(qual): return reto
	var l: Array = BORDA[qual]
	for i in range(1, l.size()):
		if y <= l[i][0]: return remap(maxf(y, l[i - 1][0]), l[i - 1][0], l[i][0], l[i - 1][1], l[i][1])
	return l[-1][1]

## cantos arredondados e contorno fino, para peças de forma própria (raiz, bambu grosso)
func _redonda(a: Image, b: int, s: int, topo: int, base: int) -> String:
	for y in range(topo - 8, base + 12):
		if y < 0 or y >= a.get_height(): continue
		var d := clampf(minf(y - topo, base - y), 0.0, 14.0)
		var rec := 1 + int(14.0 - sqrt(maxf(0.0, 196.0 - (14.0 - d) * (14.0 - d))))
		for i in range(-3, rec):
			if b + s * i >= 0 and b + s * i < a.get_width(): a.set_pixel(b + s * i, y, Color(0, 0, 0, 0))
		for i in 2:
			var c := a.get_pixel(b + s * (rec + i), y)
			if c.a > 0.3: a.set_pixel(b + s * (rec + i), y, Color(c.lerp(Color(0.075, 0.06, 0.07), 0.9 if i == 0 else 0.5), c.a))
	return "=redonda"
